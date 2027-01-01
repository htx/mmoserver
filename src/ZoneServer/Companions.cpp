/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "Companions.h"
#include "CompanionMenu.h"

#include "BuildingCollision.h"
#include "CellObject.h"
#include "Faction.h"
#include "Followers.h"
#include "Heightmap.h"
#include "HouseObject.h"
#include "NpcManager.h"
#include "PlayerObject.h"
#include "RegionObject.h"
#include "Sight.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

#include "Common/OutOfBand.h"
#include "Common/VendorRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

#include <algorithm>
#include <cmath>

namespace {
// "There is a 15 second delay after calling your pet, mount or vehicle before it will appear", "a 30 second delay after combat"
// (notes of publish 7), "logged out for longer than 2 minutes" (publish 5).
const uint64 kCallTakes = 15000;
const uint64 kAfterFight = 30000;
const uint64 kWaitsForMaster = 120000;

const uint64 kPeriod = 500;

const float kColumnBehind = 2.5f;		// reconstructed, with the next one
const float kWedgeBehind = 6.0f;

const size_t kPatrolPoints = 10;		// "up to 10 patrol points", "up to 50 meters apart"
const float kPatrolApart = 50.0f;
const float kPatrolSpeed = 1.5f;		// reconstructed

const float kFights = 64.0f;			// as far as it goes from its master

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(const PlayerObject* player, const char* key, int number = 0)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("pet/pet_menu", key, 0, 0, 0, number), player);
}

CreatureObject* creatureOf(uint64 id)
{
    return dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(id));
}

PlayerObject* playerOf(uint64 id)
{
    return dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
}

float apart(const Object* a, const Object* b)
{
    return glm::distance(a->getWorldPosition(), b->getWorldPosition());
}

bool isDown(CreatureObject* creature)
{
    return creature->isDead() || creature->isIncapacitated();
}
}

//=============================================================================

Companions& Companions::Instance()
{
    static Companions instance;
    return instance;
}

void Companions::init(Database* database)
{
    const std::string galaxy = std::string(database->galaxy()) + ".";
    eachRow(database, "SELECT LOWER(name) FROM " + galaxy + "name_profane UNION SELECT LOWER(name) FROM " + galaxy + "name_reserved",
        [this] (const sql::ResultSet& row) { mRefusedNames.insert(row.getString(1).c_str()); });
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &Companions::_process), 7, kPeriod, NULL);
}

//=============================================================================
//
// Calling.

// "If not in a town, public building or camp, then there is a 15 second timer" (swganh wiki, Initializing Creature Pets).
bool Companions::_atOnce(PlayerObject* player) const
{
    return player->getParentId() || NpcManager::Instance()->distanceToNearestCity(player->mPosition) <= 0.0f
        || gSpatialIndexManager->findRegionAt(player->getWorldPosition(), Region_Camp) != nullptr;
}

// In somebody else's house, without the keys to it.
bool Companions::_mayNotIn(PlayerObject* player) const
{
    CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
    HouseObject* house = cell ? dynamic_cast<HouseObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
    return house && !house->hasAdminRights(player->getId());
}

bool Companions::mayAppear(PlayerObject* player) const
{
    return player->isConnected() && !isDown(player) && !player->checkIfMounted() && !player->states.checkState(CreatureState_Combat) && !_mayNotIn(player);
}

std::string Companions::_whyNot(PlayerObject* player, Kind kind, const Check& check, int& seconds) const
{
    const bool vehicle = kind == Kind_Vehicle;
    if (player->checkIfMounted())
    {
        return "mounted_call_warning";
    }
    if (player->states.checkState(CreatureState_Combat))
    {
        return vehicle ? "cant_call_vehicle" : "cant_call";
    }
    const auto fought = mFoughtAt.find(player->getId());
    if (fought != mFoughtAt.end() && now() - fought->second < kAfterFight)
    {
        seconds = static_cast<int>((kAfterFight - (now() - fought->second)) / 1000) + 1;
        return vehicle ? "prose_cant_generate_yet" : seconds == 1 ? "cant_call_1sec" : "prose_cant_call_yet";
    }
    if (vehicle && player->getParentId())
    {
        return "cant_call_vehicle";
    }
    if (_mayNotIn(player))
    {
        return "private_house";
    }
    return check(player);
}

bool Companions::mayCall(PlayerObject* player, Kind kind, const Check& check) const
{
    int seconds = 0;
    const std::string refusal = _whyNot(player, kind, check, seconds);
    if (!refusal.empty() && refusal != "-")
    {
        say(player, refusal.c_str(), seconds);
    }
    return refusal.empty();
}

void Companions::call(PlayerObject* player, uint64 device, Kind kind, const Check& check, const Arrival& arrival)
{
    if (!player->isConnected() || isDown(player))
    {
        return;
    }
    const auto calling = mCalling.find(player->getId());
    if (calling != mCalling.end())
    {
        const uint64 left = calling->second.at > now() ? calling->second.at - now() : 0;
        say(player, calling->second.kind == Kind_Vehicle ? "call_delay_finish_vehicle" : "call_delay_finish_pet", static_cast<int>(left / 1000) + 1);
        return;
    }
    if (!mayCall(player, kind, check))
    {
        return;
    }
    if (kind == Kind_Helper || _atOnce(player))
    {
        arrival(player);
        return;
    }
    mCalling[player->getId()] = Calling{device, now() + kCallTakes, kind, check, arrival};
    say(player, kind == Kind_Vehicle ? "call_vehicle_delay" : "call_pet_delay", static_cast<int>(kCallTakes / 1000));
}

bool Companions::isCalling(uint64 playerId, uint64 device) const
{
    const auto calling = mCalling.find(playerId);
    return calling != mCalling.end() && calling->second.device == device;
}

void Companions::forget(uint64 playerId)
{
    mCalling.erase(playerId);
    mFoughtAt.erase(playerId);
}

bool Companions::_process(uint64 callTime, void* ref)
{
    const uint64 time = now();
    for (const auto& entry : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* player = const_cast<PlayerObject*>(entry.second);
        if (player && player->states.checkState(CreatureState_Combat))
        {
            mFoughtAt[player->getId()] = time;
        }
    }

    // Who has gone or got away unhurt since.
    for (auto it = mHits.begin(); it != mHits.end();)
    {
        CreatureObject* target = creatureOf(it->first);
        it = target && !target->isDead() ? std::next(it) : mHits.erase(it);
    }

    for (auto it = mCalling.begin(); it != mCalling.end();)
    {
        PlayerObject* player = playerOf(it->first);
        const bool gone = !player || !player->isConnected() || isDown(player) || !gWorldManager->getObjectById(it->second.device);
        const bool fights = !gone && player->states.checkState(CreatureState_Combat);
        if (!gone && !fights && time < it->second.at)
        {
            ++it;
            continue;
        }
        const Calling calling = it->second;
        it = mCalling.erase(it);
        if (gone)
        {
            continue;
        }
        int seconds = 0;
        const std::string refusal = _whyNot(player, calling.kind, calling.check, seconds);
        if (refusal.empty())
        {
            calling.arrival(player);
        }
        else if (refusal != "-")
        {
            say(player, refusal.c_str(), seconds);
        }
    }
    return true;
}

bool Companions::mayStore(PlayerObject* player, bool fighting, uint64 foughtAt) const
{
    if (player->states.checkState(CreatureState_Combat) || fighting)
    {
        say(player, "prose_cant_store_yet", static_cast<int>(kAfterFight / 1000));
        return false;
    }
    if (foughtAt && now() - foughtAt < kAfterFight)
    {
        const int seconds = static_cast<int>((kAfterFight - (now() - foughtAt)) / 1000) + 1;
        say(player, seconds == 1 ? "cant_store_1sec" : "prose_cant_store_yet", seconds);
        return false;
    }
    return true;
}

// Ahead of him at his right, where he sees it, or at his left, or right ahead; where there is no room for it, at his own place.
void Companions::placeBeside(CreatureObject* body, PlayerObject* player) const
{
    const uint64 room = player->getParentId();
    body->setParentId(room);
    CellObject* cell = room ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(room)) : NULL;
    Object* building = cell ? gWorldManager->getObjectById(cell->getParentId()) : NULL;
    bool free = false;
    for (float side : { 50.0f, -50.0f, 0.0f })
    {
        body->mDirection = player->mDirection;
        body->mPosition = player->mPosition;
        body->rotateRight(side);
        body->moveForward(2.0f);
        glm::vec3 there;
        free = room ? building && gBuildingCollision->nextStepInCell(building, BuildingCollision::cellIndex(building, room), player->mPosition, body->mPosition, &there)
                && glm::distance(there, body->mPosition) <= 0.5f
            : gBuildingCollision->straightWay(player->mPosition, body->mPosition);
        if (free)
        {
            break;
        }
    }
    body->mDirection = player->mDirection;
    if (!free)
    {
        body->mPosition = player->mPosition;
    }
    if (!room)
    {
        const float ground = !gHeightmap ? player->mPosition.y : gHeightmap->getCachedHeight(body->mPosition.x, body->mPosition.z);
        body->mPosition.y = std::fabs(ground - player->mPosition.y) < 3.0f ? ground : player->mPosition.y;
    }
}

//=============================================================================

bool Companions::waitsFor(CompanionObject* companion, uint64 time) const
{
    PlayerObject* master = playerOf(companion->owner());
    if (master && master->isConnected())
    {
        companion->masterLeftAt = 0;
        return true;
    }
    companion->masterLeftAt = companion->masterLeftAt ? companion->masterLeftAt : time;
    return time - companion->masterLeftAt <= kWaitsForMaster;
}

bool Companions::settle(CompanionObject* companion, uint64 time, bool powerless)
{
    bool over = false;
    if (companion->states.checkState(CreatureState_Combat) || companion->isFighting())
    {
        companion->foughtAt = time;
    }
    if (companion->isFighting())
    {
        companion->fought = true;
        // out of power; or a duel or its enemy's part in the war is over
        PlayerObject* master = playerOf(companion->owner());
        CreatureObject* enemy = creatureOf(companion->getTargetId());
        CompanionObject* other = dynamic_cast<CompanionObject*>(enemy);
        PlayerObject* player = other ? playerOf(other->owner()) : dynamic_cast<PlayerObject*>(enemy);
        const bool peace = (player || other) && (!master || !player || !playersMayFight(master, player));
        if (powerless || peace)
        {
            companion->breakOff();
        }
        if (peace)
        {
            companion->leaveCombat(false);
            gStateManager.endCombat(companion);
        }
    }
    else if (companion->fought)
    {
        companion->fought = false;
        companion->breakOff();
        carryOn(companion);
        over = true;
    }

    if (!companion->states.checkState(CreatureState_Combat))
    {
        companion->heldBack = false;
    }

    // Its enemies are gone, or have given up: it wasn't in the fight itself.
    if (!companion->isFighting() && companion->states.checkState(CreatureState_Combat))
    {
        const ObjectIDList* enemies = companion->getDefenders();
        const bool left = std::any_of(enemies->begin(), enemies->end(), [companion] (uint64 id) {
            CreatureObject* enemy = creatureOf(id);
            return enemy && !isDown(enemy) && enemy->checkDefenderList(companion->getId());
        });
        if (!left)
        {
            companion->leaveCombat(false);
            gStateManager.endCombat(companion);
        }
    }
    return over;
}

void Companions::hits(CompanionObject* companion, CreatureObject* target, int32 damage)
{
    NPCObject* npc = dynamic_cast<NPCObject*>(target);
    PlayerObject* master = playerOf(companion->owner());
    if (!npc || npc->masterId() || !master)
    {
        return;
    }
    npc->updateDamage(master->getId(), master->getGroupId(), damage, master->states.getPosture(), apart(target, master));
    mHits[target->getId()].insert(companion->getId());
}

void Companions::isOut(CompanionObject* companion, bool out)
{
    if (out)
    {
        mOut.insert(companion);
    }
    else
    {
        mOut.erase(companion);
    }
}

CompanionObject* Companions::prey(AttackableCreature* hunter, float range) const
{
    CompanionObject* nearest = NULL;
    for (CompanionObject* companion : mOut)
    {
        const float distance = companion->isPrey() ? apart(hunter, companion) : range;
        if (distance < range && companion->isSpawned() && !isDown(companion) && companion->getRootParent() == (companion->getParentId() ? hunter->getRootParent() : companion)
            && Sight::canSee(hunter, companion))
        {
            nearest = companion;
            range = distance;
        }
    }
    return nearest;
}

bool Companions::defend(CompanionObject* companion)
{
    if (companion->heldBack || companion->isFighting() || !companion->states.checkState(CreatureState_Combat))
    {
        return false;
    }
    const ObjectIDList enemies = *companion->getDefenders();
    return std::any_of(enemies.begin(), enemies.end(), [this, companion] (uint64 id) {
        CreatureObject* enemy = creatureOf(id);
        return enemy && !isDown(enemy) && enemy->getTargetId() == companion->getId() && attack(companion, id);
    });
}

bool Companions::helped(CompanionObject* companion, uint64 targetId)
{
    const auto hits = mHits.find(targetId);
    return hits != mHits.end() && hits->second.erase(companion->getId()) != 0;
}

//=============================================================================
//
// Orders.

void Companions::showConfused(CompanionObject* companion) const
{
    gMessageLib->sendFlyText(companion, "npc_reaction/flytext", "confused", 204, 204, 0, 0);
}

void Companions::showLearning(CompanionObject* companion) const
{
    gMessageLib->sendFlyText(companion, "npc_reaction/flytext", "alert", 204, 204, 0, 0);
}

void Companions::showUnderstood(CompanionObject* companion) const
{
    gMessageLib->sendFlyText(companion, "npc_reaction/flytext", "threaten", 0, 204, 0, 0);
}

// The list of refused names is for players' names, and good enough for theirs.
bool Companions::mayBeNamed(const std::string& name) const
{
    return name.size() <= 20 && !::common::IsObscene(name, mRefusedNames);
}

void Companions::named(CompanionObject* companion, const std::string& name) const
{
    companion->setFirstName(name.c_str());
    gMessageLib->SendSpatialChat(companion, std::wstring(name.begin(), name.end()) + L"?");
    for (PlayerObject* watcher : *companion->getRegisteredWatchers())
    {
        gMessageLib->sendCreatureName(companion, watcher);
    }
}

void Companions::follow(CompanionObject* companion, uint64 leader)
{
    companion->task = CompanionTask_Follow;
    companion->leader = leader;
    gFollowers.follow(companion, leader, 0, companion->behind, companion->fastest(), companion->beside());
}

void Companions::carryOn(CompanionObject* companion)
{
    if (companion->isIncapacitated())
    {
        return;
    }
    if (companion->task == CompanionTask_Follow)
    {
        follow(companion, companion->leader);
        return;
    }
    gFollowers.stop(companion->getId());		// the next look sends it on its patrol
}

bool Companions::obey(CompanionObject* companion, PlayerObject* player, int command, uint64 targetId)
{
    PlayerObject* target = playerOf(targetId);
    switch (command)
    {
    case ::common::DroidCommand_Follow:
    case ::common::DroidCommand_FollowOther:
    {
        PlayerObject* leader = command == ::common::DroidCommand_Follow ? player : target;
        if (!leader)
        {
            showConfused(companion);
            return true;
        }
        companion->breakOff();
        companion->fought = false;
        companion->heldBack = true;
        follow(companion, leader->getId());
    }
    return true;

    case ::common::DroidCommand_Stay:
    {
        companion->breakOff();
        companion->fought = false;
        companion->heldBack = true;
        companion->task = CompanionTask_Stay;
        carryOn(companion);
    }
    return true;

    case ::common::DroidCommand_Friend:
    {
        if (!target || companion->owner() != player->getId() || target == player)
        {
            showConfused(companion);
            return true;
        }
        companion->friendId = target->getId();
    }
    return true;

    case ::common::DroidCommand_Column:
    case ::common::DroidCommand_Wedge:
    {
        companion->behind = command == ::common::DroidCommand_Column ? kColumnBehind : kWedgeBehind;
        if (gFollowers.leaderOf(companion->getId()))
        {
            follow(companion, companion->leader);
        }
    }
    return true;

    case ::common::DroidCommand_GetPatrol:
    {
        const CompanionPlace place = {player->getParentId(), player->mPosition, player->getWorldPosition()};
        if (companion->patrol.size() >= kPatrolPoints || (!companion->patrol.empty() && glm::distance(companion->patrol.back().world, place.world) > kPatrolApart))
        {
            showConfused(companion);
            return true;
        }
        companion->patrol.push_back(place);
        say(player, "patrol_added");
    }
    return true;

    case ::common::DroidCommand_ClearPatrol:
    {
        companion->patrol.clear();
        say(player, "patrol_removed");
        if (companion->task == CompanionTask_Patrol)
        {
            companion->task = CompanionTask_Stay;
            carryOn(companion);
        }
    }
    return true;

    case ::common::DroidCommand_Patrol:
    {
        if (companion->patrol.empty())
        {
            showConfused(companion);
            return true;
        }
        companion->breakOff();
        companion->fought = false;
        companion->task = CompanionTask_Patrol;
        companion->patrolNext = 0;
        carryOn(companion);
    }
    return true;

    case ::common::DroidCommand_Guard:
    {
        // Again with nobody chosen, or with an enemy: its master, or no longer.
        const uint64 guards = target && !playersMayFight(player, target) ? target->getId() : player->getId();
        companion->guards = companion->guards == guards ? 0 : guards;
    }
    return true;

    default:
        return false;
    }
}

void Companions::patrol(CompanionObject* companion)
{
    if (companion->task != CompanionTask_Patrol || companion->patrol.empty() || gFollowers.isWalking(companion->getId()))
    {
        return;
    }
    const CompanionPlace& place = companion->patrol[companion->patrolNext % companion->patrol.size()];
    companion->patrolNext = (companion->patrolNext + 1) % companion->patrol.size();
    gFollowers.walk(companion, place.room, place.position, kPatrolSpeed);
}

bool Companions::attack(CompanionObject* companion, uint64 targetId)
{
    CreatureObject* target = creatureOf(targetId);
    PlayerObject* master = playerOf(companion->owner());
    PlayerObject* player = dynamic_cast<PlayerObject*>(target);
    CompanionObject* other = dynamic_cast<CompanionObject*>(target);
    const bool allowed = target && master && target != companion && !isDown(target)
        && (player ? playersMayFight(master, player) : target->attackableFor(master)) && (!other || other->owner() != master->getId());
    if (!allowed || apart(companion, target) > kFights || !companion->attack(target))
    {
        return false;
    }
    companion->fought = true;
    companion->heldBack = false;
    companion->foughtAt = now();
    return true;
}

// "Your pet will attack anyone who attacks the guarded target."
bool Companions::guard(CompanionObject* companion)
{
    if (!companion->guards || companion->isFighting())
    {
        return false;
    }
    PlayerObject* guarded = playerOf(companion->guards);
    PlayerObject* master = playerOf(companion->owner());
    if (!guarded || !master || apart(companion, guarded) > kFights)
    {
        return false;
    }
    for (uint64 id : *guarded->getDefenders())
    {
        CreatureObject* enemy = creatureOf(id);
        if (enemy && !isDown(enemy) && (enemy->getTargetId() == guarded->getId() || enemy->checkDefenderList(guarded->getId())) && attack(companion, id))
        {
            return true;
        }
    }
    return false;
}

//=============================================================================

void sendExamineRows(PlayerObject* player, uint64 id, const ExamineRows& rows)
{
    if (!player->isConnected())
    {
        return;
    }
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAttributeListMessage);
    gMessageFactory->addUint64(id);
    gMessageFactory->addUint32(static_cast<uint32>(rows.size()));
    for (const auto& row : rows)
    {
        gMessageFactory->addString(BString(row.first.c_str()));
        BString value(row.second.c_str());
        value.convert(BSTRType_Unicode16);
        gMessageFactory->addString(value);
    }
    player->getClient()->SendChannelAUnreliable(gMessageFactory->EndMessage(), player->getAccountId(), CR_Client, 9);
}
