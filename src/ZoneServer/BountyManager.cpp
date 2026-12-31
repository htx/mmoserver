/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#include "BountyManager.h"

#include <algorithm>
#include <cmath>
#include <ctime>

#include "AttackableCreature.h"
#include "ContainerManager.h"
#include "Datapad.h"
#include "GroupManager.h"
#include "Heightmap.h"
#include "Item.h"
#include "MissionManager.h"
#include "MissionObject.h"
#include "NonPersistentNpcFactory.h"
#include "NpcManager.h"
#include "PetManager.h"
#include "PetObject.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "StructureManager.h"
#include "Feuds.h"
#include "VisibilityManager.h"
#include "WorldManager.h"
#include "Common/ForceRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/rand.h"

using ::common::OutOfBand;

BountyManager* BountyManager::mSingleton = NULL;

namespace
{
const char* const kTexts = "mission/mission_generic";
const char* const kInformantTexts = "mission/mission_bounty_informant";
const char* const kJediTexts = "mission/mission_bounty_jedi";
const char* const kNovice = "combat_bountyhunter_novice";
const char* const kMaster = "combat_bountyhunter_master";
const char* const kInvestigation[] = { "combat_bountyhunter_investigation_01", "combat_bountyhunter_investigation_02", "combat_bountyhunter_investigation_03",
    "combat_bountyhunter_investigation_04" };

// the crafted ones (item_types)
const uint32 kProbeItem = 1946, kSeekerItem = 1947;
// their bodies (non_persistent_npcs, migration 358)
const uint64 kProbeBody = 24900, kSeekerBody = 24901;

// The probe is announced 20 seconds before it lands, and counts down from 5 (the client's texts).
const int kArrivesIn = 20;
const double kEdge = 7500;		// no mark goes further out

int64 now()
{
    return static_cast<int64>(time(NULL));
}

uint32 dice()
{
    return static_cast<uint32>(gRandom->getRand());
}

double chance()		// 0 to 1
{
    return dice() % 10001 / 10000.0;
}

bool rolls(double percent)
{
    return dice() % 10000 < percent * 100;
}

int64 between(double least, double most)
{
    return static_cast<int64>(least + (most - least) * chance() + 0.5);
}

void tell(PlayerObject* player, const std::string& text)
{
    gMessageLib->SendSystemMessage(OutOfBand(kTexts, text), player);
}

bool knows(CreatureObject* player, const char* skill)
{
    const Skill* found = gSkillManager->getSkillByName(skill);
    return found && player->checkSkill(found->mId);
}

bool can(CreatureObject* player, const char* ability)
{
    return player->verifyAbility(BString(ability).getCrc());
}

float flat(const glm::vec3& a, const glm::vec3& b)
{
    return glm::distance(glm::vec2(a.x, a.z), glm::vec2(b.x, b.z));
}

PlayerObject* playerOf(uint64 id)
{
    return dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
}

AttackableCreature* creatureOf(uint64 id)
{
    return id ? dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(id)) : NULL;
}

double qualityOf(Item* item)
{
    return item->hasAttribute("mechanism_quality") ? item->getAttribute<float>("mechanism_quality") : 0;
}

void useUp(Item* item)
{
    gContainerManager->deleteObject(item, gWorldManager->getObjectById(item->getParentId()));
}
} // namespace

//=============================================================================

void BountyManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new BountyManager(database);
    }
}

BountyManager::BountyManager(Database* database) : mDatabase(database)
{
    const std::string galaxy = database->galaxy();
    eachRow(database, "SELECT name, value FROM " + galaxy + ".bounty_settings", [this] (const sql::ResultSet& row) {
        mRules.set(row.getString(1).c_str(), row.getDouble(2));
    });
    eachRow(database, "SELECT boxes, tier, off_world, moves, level_least, level_most, pay_least, pay_most FROM " + galaxy + ".bounty_levels",
        [this] (const sql::ResultSet& row) {
            common::BountyLevel level;
            level.boxes = row.getInt(1);
            level.tier = std::min(std::max(row.getInt(2), 1), 3);
            level.offWorld = row.getInt(3) != 0;
            level.moves = row.getInt(4) != 0;
            level.levelLeast = row.getInt(5);
            level.levelMost = row.getInt(6);
            level.payLeast = row.getInt(7);
            level.payMost = row.getInt(8);
            mLevels.push_back(level);
        });
    eachRow(database, "SELECT m.npc_id, n.level FROM " + galaxy + ".bounty_marks m JOIN " + galaxy + ".non_persistent_npcs n ON n.id = m.npc_id",
        [this] (const sql::ResultSet& row) { mKinds.push_back(MarkKind{ row.getUInt64(1), row.getInt(2) }); });
    eachRow(database, "SELECT model, tier FROM " + galaxy + ".bounty_bodies", [this] (const sql::ResultSet& row) {
        mLooks.push_back(Looks{ row.getString(1).c_str(), row.getInt(2) });
    });
    eachRow(database, "SELECT planet_id, town, x, z FROM " + galaxy + ".bounty_places", [this] (const sql::ResultSet& row) {
        (row.getInt(2) ? mTowns : mPlaces)[row.getUInt(1)].push_back(glm::vec3(static_cast<float>(row.getDouble(3)), 0.0f, static_cast<float>(row.getDouble(4))));
    });
    if (mRules.empty() || mLevels.empty() || mKinds.empty() || mLooks.empty() || mPlaces.empty())
    {
        LOG(ERR) << "BountyManager: the tables of the bounty hunters are missing or empty (migration 358): no bounties";
        mLevels.clear();
        return;
    }
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &BountyManager::_process), 7, 1000, NULL);
}

//=============================================================================
//
// The terminals. "The bounty mission difficulty modifier also affects the mission payout cap" (swganh wiki, Bounty Hunter Informants).
//

bool BountyManager::isHunter(CreatureObject* player)
{
    return player && knows(player, kNovice);
}

int BountyManager::_boxes(CreatureObject* player) const
{
    int boxes = 0;
    for (const char* skill : kInvestigation)
    {
        boxes += knows(player, skill) ? 1 : 0;
    }
    return knows(player, kMaster) ? 5 : boxes;
}

bool BountyManager::mayUseTerminal(PlayerObject* player) const
{
    if (!isHunter(player))
    {
        tell(player, "not_bounty_hunter_terminal");
        return false;
    }
    return !mLevels.empty();
}

const common::BountyLevel* BountyManager::offer(PlayerObject* player, MissionObject* mission) const
{
    const common::BountyLevel* row = common::BountyLevelFor(mLevels, _boxes(player));
    if (!row)
    {
        return NULL;
    }
    // "Challenge rating of the mission depends on the player and their pet's combined challenge levels. Other players and pets in the group do not
    // affect" it (swganh wiki, Bounty Hunter Missions).
    int pets = 0;
    for (PetObject* pet : gPetManager->calledBy(player->getId()))
    {
        pets += pet->getCL();
    }
    LOG(INFO) << "Bounty: offers for " << player->getId() << ", combat level " << player->getCL() << ", pets " << pets << ", " << row->boxes << " boxes";
    const common::BountyOffer offer = common::OfferBounty(*row, mRules, common::HunterStrength(player->getCL(), pets), chance(), chance());

    std::vector<const Looks*> looks;
    for (const Looks& one : mLooks)
    {
        if (!one.tier || one.tier == row->tier)
        {
            looks.push_back(&one);
        }
    }
    if (looks.empty())
    {
        return NULL;
    }
    const uint32 thrown[8] = { dice(), dice(), dice(), dice(), dice(), dice(), dice(), dice() };
    mission->setDifficulty(offer.level);
    mission->setReward(offer.pay);
    mission->setTarget(common::MarkName(thrown).c_str());
    mission->setTargetModel(BString(looks[dice() % looks.size()]->model.c_str()).getCrc());
    return row;
}

//=============================================================================
//
// Jedi as marks (docs/JEDI.md, "Hunted").
//

void BountyManager::lists(PlayerObject* player)
{
    std::vector<uint64>& listed = mListed[player->getId()];
    listed.clear();
    if (_boxes(player) < mRules["jedi_boxes"])
    {
        return;
    }
    for (const auto& entry : gVisibilityManager->marks())
    {
        const JediMark& jedi = entry.second;
        // Somebody with several characters isn't to hunt himself.
        if (jedi.online && jedi.id != player->getId() && jedi.account != player->getAccountId() && jedi.hunters < mRules["jedi_hunters"]
            && chance() < common::ListedChance(gVisibilityManager->rules(), jedi.visibility))
        {
            listed.insert(listed.begin() + dice() % (listed.size() + 1), jedi.id);
        }
    }
    listed.resize(std::min<size_t>(listed.size(), static_cast<size_t>(mRules["jedi_offers"])));
}

bool BountyManager::offerJedi(PlayerObject* player, MissionObject* mission)
{
    mOffered.erase(mission->getId());
    std::vector<uint64>& listed = mListed[player->getId()];
    const JediMark* jedi = listed.empty() ? NULL : gVisibilityManager->mark(listed.back());
    if (!listed.empty())
    {
        listed.pop_back();
    }
    if (!jedi)
    {
        return false;
    }
    mOffered[mission->getId()] = jedi->id;
    mission->setDifficulty(std::max(jedi->points / 3, 1));
    mission->setReward(common::JediWorth(jedi->points, jedi->rank, now() - jedi->huntedAt < common::kWorthLittle));
    mission->setTarget(jedi->name.c_str());
    mission->setTargetModel(BString(jedi->model.c_str()).getCrc());
    return true;
}

bool BountyManager::hunts(const PlayerObject* hunter, const PlayerObject* jedi) const
{
    const auto bounty = mBounties.find(hunter->getId());
    return bounty != mBounties.end() && bounty->second.targetPlayer && bounty->second.targetPlayer == jedi->getId();
}

// "Once the BH attacks the Jedi the BH TEF will be shared, allowing the Jedi to attack the BH back" (swganh wiki, Player Bounties).
void BountyManager::struck(PlayerObject* attacker, PlayerObject* defender)
{
    if (hunts(attacker, defender))
    {
        gFeuds->allow(defender->getId(), attacker->getId(), static_cast<uint32>(mRules["jedi_strikes_back"]));
    }
    else if (hunts(defender, attacker) && gFeuds->may(attacker->getId(), defender->getId()))
    {
        gFeuds->allow(attacker->getId(), defender->getId(), static_cast<uint32>(mRules["jedi_strikes_back"]));
    }
}

bool BountyManager::isLocked(PlayerObject* player) const
{
    if (!player->states.checkState(CreatureState_Combat) && !player->isIncapacitated())
    {
        return false;
    }
    for (uint64 id : *player->getDefenders())
    {
        const PlayerObject* other = playerOf(id);
        if (other && (hunts(player, other) || hunts(other, player)))
        {
            return true;
        }
    }
    return false;
}

void BountyManager::_fails(PlayerObject* hunter)
{
    if (MissionObject* mission = bountyOf(hunter))
    {
        const uint64 jedi = mBounties[hunter->getId()].targetPlayer;
        LOG(INFO) << "Bounty: " << hunter->getId() << " has failed with the Jedi " << jedi;
        gMissionManager->bountyFailed(hunter, mission);
        gFeuds->end(hunter->getId(), jedi);
        Feuds::show(hunter->getId(), jedi);
    }
}

void BountyManager::killed(PlayerObject* victim, PlayerObject* killer)
{
    if (!killer)
    {
        return;
    }
    if (hunts(victim, killer))
    {
        // "If the Jedi kills the BH, then only that BH will fail the mission."
        gScriptEngine->raiseEvent(ScriptEvent("hunter_beaten", victim->getId(), killer->getId()).set("master", knows(victim, kMaster) ? 1.0 : 0.0));
        _fails(victim);
        return;
    }
    if (!hunts(killer, victim))
    {
        return;
    }
    MissionObject* mission = bountyOf(killer);
    if (!mission)
    {
        return;
    }
    const JediMark* mark = gVisibilityManager->mark(victim->getId());
    const int32 worth = mark ? common::JediWorth(mark->points, -1, now() - mark->huntedAt < common::kWorthLittle) : 25000;
    const int32 loss = common::HuntedLoss(worth);
    const int experience = common::BountyExperience(mRules, mission->getReward());
    LOG(INFO) << "Bounty: " << killer->getId() << " has the Jedi " << victim->getId() << ": " << mission->getReward() << " credits, " << experience << " experience; the Jedi loses " << loss;
    gSkillManager->loseExperience(victim, XpType_jedi_general, loss, common::kDeepestDebt);
    gMessageLib->SendSystemMessage(OutOfBand("base_player", "prose_revoke_xp", "", "", "", "", "exp_n", "jedi_general", loss), victim);
    gVisibilityManager->hunted(victim);
    gScriptEngine->raiseEvent(ScriptEvent("jedi_hunted", victim->getId(), killer->getId()));
    gSkillManager->addExperience(XpType_bountyhunter, experience, killer);
    gMissionManager->bountyDone(killer, mission);
    gFeuds->end(killer->getId(), victim->getId());
    Feuds::show(killer->getId(), victim->getId());
    // "All other BHs with the mission should fail it": those here now, those elsewhere when their zone hears of it (_goJedi).
}

bool BountyManager::_goJedi(PlayerObject* player, Bounty& bounty)
{
    const JediMark* jedi = gVisibilityManager->mark(bounty.targetPlayer);
    if (!jedi)
    {
        // Read at least twice since he took it: there is no such Jedi any more.
        if (gVisibilityManager->knowsMarks() && now() - bounty.seenAt > 60)
        {
            _fails(player);
            return false;
        }
        return true;
    }
    bounty.seenAt = now();
    if (jedi->huntedAt >= bounty.takenAt)
    {
        _fails(player);
        return false;
    }
    bounty.planet = jedi->planet;
    bounty.place = glm::vec3(jedi->x, 0.0f, jedi->z);
    if (PlayerObject* here = playerOf(bounty.targetPlayer))
    {
        bounty.planet = gWorldManager->getZoneId();
        bounty.place = here->getWorldPosition();
    }
    bounty.hides = true;        // no way of its own to go: it is where he is
    return true;
}

bool BountyManager::isBounty(const MissionObject* mission)
{
    return mission && const_cast<MissionObject*>(mission)->getMissionType() == bountry;
}

MissionObject* BountyManager::bountyOf(PlayerObject* player)
{
    if (Datapad* datapad = player->getDataPad())
    {
        for (MissionObject* mission : *datapad->getMissions())
        {
            if (isBounty(mission))
            {
                return mission;
            }
        }
    }
    return NULL;
}

BountyManager::Bounty* BountyManager::_bounty(PlayerObject* player)
{
    const auto bounty = mBounties.find(player->getId());
    return bounty != mBounties.end() ? &bounty->second : NULL;
}

//=============================================================================
//
// The mission's life.
//

const BountyManager::MarkKind* BountyManager::_kindFor(int level) const
{
    int nearest = 1000;
    for (const MarkKind& kind : mKinds)
    {
        nearest = std::min(nearest, std::abs(kind.level - level));
    }
    std::vector<const MarkKind*> fitting;
    for (const MarkKind& kind : mKinds)
    {
        if (std::abs(kind.level - level) == nearest)
        {
            fitting.push_back(&kind);
        }
    }
    return fitting.empty() ? NULL : fitting[dice() % fitting.size()];
}

void BountyManager::accepted(PlayerObject* player, MissionObject* mission)
{
    Bounty bounty;
    bounty.number = mission->getSaveNumber();
    bounty.missionId = mission->getId();
    const auto offered = mOffered.find(mission->getId());
    if (offered != mOffered.end())
    {
        const JediMark* jedi = gVisibilityManager->mark(offered->second);
        bounty.targetPlayer = offered->second;
        bounty.tier = 3;
        bounty.model = jedi ? jedi->model : std::string();
        bounty.takenAt = bounty.seenAt = now();
        LOG(INFO) << "Bounty: " << player->getId() << " takes the Jedi " << bounty.targetPlayer << " for " << mission->getReward();
        mOffered.erase(offered);
        mBounties[player->getId()] = bounty;
        _goJedi(player, mBounties[player->getId()]);
        _save(player->getId(), bounty);
        Feuds::show(player->getId(), bounty.targetPlayer);
        return;
    }
    // The offer may be older than his last box: its text says whose it is.
    const std::string file = mission->getTitleFile().getAnsi();
    bounty.tier = file.find("_hard") != std::string::npos ? 3 : file.find("_medium") != std::string::npos ? 2 : 1;
    // The number on the mission isn't the mark's level: who was after one of "difficulty 17" met one like others of level 29 (docs/BOUNTY_HUNTER.md).
    const common::BountyLevel* row = common::BountyLevelFor(mLevels, _boxes(player));
    const MarkKind* kind = _kindFor(static_cast<int>(mission->getDifficulty() + (bounty.tier > 1 ? mRules["mark_harder"] : 0)));
    if (!row || !kind)
    {
        return;
    }
    bounty.moves = bounty.tier > 1 && row->moves;
    bounty.templateId = kind->templateId;
    bounty.model = mLooks.front().model;
    for (const Looks& looks : mLooks)
    {
        if (BString(looks.model.c_str()).getCrc() == mission->getTargetModel())
        {
            bounty.model = looks.model;
        }
    }

    const uint32 here = gWorldManager->getZoneId();
    if (bounty.tier > 1)
    {
        std::vector<uint32> planets;
        for (const auto& planet : mPlaces)
        {
            planets.push_back(planet.first);
        }
        _settle(bounty, planets[dice() % planets.size()]);
    }
    else
    {
        // "The npc will always be on the same planet ... and will not relocate position". Some stand in a town, some outside.
        const std::vector<glm::vec3>& towns = mTowns[here];
        const std::vector<glm::vec3>& places = mPlaces[here];
        glm::vec3 around = player->getWorldPosition();
        bounty.planet = here;
        bounty.hides = true;
        if (!towns.empty() && rolls(mRules["novice_in_town"]))
        {
            around = towns[dice() % towns.size()];
        }
        else if (!places.empty())
        {
            around = places[dice() % places.size()];
        }
        if (!_spotNear(around, 0, 300, &bounty.place) && !_spotNear(player->getWorldPosition(), 100, 1000, &bounty.place))
        {
            bounty.place = around;
        }
        bounty.way.fromX = bounty.place.x;
        bounty.way.fromZ = bounty.place.z;
    }
    LOG(INFO) << "Bounty: " << player->getId() << " takes one of level " << mission->getDifficulty() << " for " << mission->getReward() << ", tier " << bounty.tier
              << (bounty.moves ? ", moving" : "") << ", planet " << bounty.planet << " at " << bounty.way.fromX << ", " << bounty.way.fromZ;
    mBounties[player->getId()] = bounty;
    _save(player->getId(), bounty);
}

void BountyManager::restored(PlayerObject* player, MissionObject* mission)
{
    if (mLevels.empty() || mBounties.count(player->getId()))
    {
        return;
    }
    const uint64 playerId = player->getId();
    mDatabase->executeAsyncSql(std::string("SELECT * FROM ") + mDatabase->galaxy() + ".character_bounties WHERE character_id = " + std::to_string(playerId),
        [this, playerId] (DatabaseResult* result) { _loaded(playerId, result); });
}

void BountyManager::_loaded(uint64 playerId, DatabaseResult* result)
{
    PlayerObject* player = playerOf(playerId);
    MissionObject* mission = player ? bountyOf(player) : NULL;
    if (!mission || mBounties.count(playerId))
    {
        return;
    }
    if (!result || !result->getResultSet() || !result->getResultSet()->next())
    {
        if (mission->getTitleFile().getAnsi() == std::string(kJediTexts))
        {
            gMissionManager->bountyFailed(player, mission);
            return;
        }
        LOG(WARNING) << "Bounty of player " << playerId << ": nothing is known about the mark, it starts anew";
        accepted(player, mission);
        return;
    }
    const sql::ResultSet& row = *result->getResultSet();
    Bounty bounty;
    bounty.missionId = mission->getId();
    bounty.number = mission->getSaveNumber();
    bounty.tier = row.getInt("tier");
    bounty.moves = row.getInt("moves") != 0;
    bounty.model = row.getString("model").c_str();
    bounty.templateId = row.getUInt64("npc_id");
    bounty.targetPlayer = row.getUInt64("target_player");
    bounty.takenAt = row.getInt64("taken_at");
    bounty.seenAt = now();
    bounty.signature = row.getInt("signature") != 0;
    bounty.planet = row.getUInt("planet_id");
    bounty.way.fromX = row.getDouble("from_x");
    bounty.way.fromZ = row.getDouble("from_z");
    bounty.way.leaves = row.getInt64("leaves");
    bounty.way.turnX = row.getDouble("turn_x");
    bounty.way.turnZ = row.getDouble("turn_z");
    bounty.way.goalX = row.getDouble("goal_x");
    bounty.way.goalZ = row.getDouble("goal_z");
    bounty.way.gone = row.getInt64("gone");
    bounty.found = row.getInt("found") != 0;
    bounty.hides = row.getInt("hides") != 0;
    bounty.place = glm::vec3(static_cast<float>(row.getDouble("place_x")), 0.0f, static_cast<float>(row.getDouble("place_z")));
    bounty.probeDue = row.getInt64("probe_due");
    bounty.probeLost = row.getInt("probe_lost") != 0;
    bounty.seekerDue = row.getInt64("seeker_due");
    bounty.seekerLost = row.getInt("seeker_lost") != 0;
    bounty.seekerStays = row.getInt("seeker_stays") != 0;
    bounty.seekerFirst = row.getInt("seeker_first") != 0;
    bounty.seekerLeft = row.getInt("seeker_left");
    mBounties[playerId] = bounty;
    if (bounty.targetPlayer)
    {
        Feuds::show(playerId, bounty.targetPlayer);
    }
}

void BountyManager::_save(uint64 playerId, const Bounty& bounty) const
{
    const std::vector<std::pair<std::string, std::string> > columns = {
        { "tier", std::to_string(bounty.tier) }, { "moves", std::to_string(bounty.moves) }, { "model", bounty.model }, { "npc_id", std::to_string(bounty.templateId) },
        { "target_player", std::to_string(bounty.targetPlayer) }, { "taken_at", std::to_string(bounty.takenAt) }, { "signature", std::to_string(bounty.signature) }, { "planet_id", std::to_string(bounty.planet) },
        { "from_x", std::to_string(bounty.way.fromX) }, { "from_z", std::to_string(bounty.way.fromZ) }, { "leaves", std::to_string(bounty.way.leaves) },
        { "turn_x", std::to_string(bounty.way.turnX) }, { "turn_z", std::to_string(bounty.way.turnZ) }, { "goal_x", std::to_string(bounty.way.goalX) },
        { "goal_z", std::to_string(bounty.way.goalZ) }, { "gone", std::to_string(bounty.way.gone) }, { "found", std::to_string(bounty.found) },
        { "hides", std::to_string(bounty.hides) }, { "place_x", std::to_string(bounty.place.x) }, { "place_z", std::to_string(bounty.place.z) },
        { "probe_due", std::to_string(bounty.probeDue) }, { "probe_lost", std::to_string(bounty.probeLost) }, { "seeker_due", std::to_string(bounty.seekerDue) },
        { "seeker_lost", std::to_string(bounty.seekerLost) }, { "seeker_stays", std::to_string(bounty.seekerStays) },
        { "seeker_first", std::to_string(bounty.seekerFirst) }, { "seeker_left", std::to_string(bounty.seekerLeft) } };
    std::string names = "character_id", marks = "?", updates;
    DatabaseParams values(1, std::to_string(playerId));
    for (const auto& column : columns)
    {
        names += ", " + column.first;
        marks += ",?";
        updates += (updates.empty() ? "" : ", ") + column.first + " = VALUES(" + column.first + ")";
        values.push_back(column.second);
    }
    mDatabase->executePreparedAsync(static_cast<DatabaseCallback*>(NULL), static_cast<void*>(NULL), std::string("INSERT INTO ") + mDatabase->galaxy() + ".character_bounties (" + names + ") VALUES (" + marks
        + ") ON DUPLICATE KEY UPDATE " + updates, values);
}

void BountyManager::ended(uint64 playerId)
{
    const auto bounty = mBounties.find(playerId);
    if (bounty != mBounties.end())
    {
        const uint64 jedi = bounty->second.targetPlayer;
        _removeProbe(bounty->second);
        _removeBody(bounty->second);
        mBounties.erase(bounty);
        if (jedi)
        {
            // Given up in the middle of a fight, it goes on for the Jedi as long as it would have.
            Feuds::show(playerId, jedi);
        }
    }
    mDatabase->executeAsyncSql(std::string("DELETE FROM ") + mDatabase->galaxy() + ".character_bounties WHERE character_id = " + std::to_string(playerId));
}

void BountyManager::leaves(uint64 playerId)
{
    mListed.erase(playerId);
    const auto bounty = mBounties.find(playerId);
    if (bounty != mBounties.end())
    {
        _removeProbe(bounty->second);
        _removeBody(bounty->second);
        mBounties.erase(bounty);
    }
}

//=============================================================================
//
// Where it is.
//

bool BountyManager::_spotNear(const glm::vec3& around, float least, float most, glm::vec3* spot) const
{
    for (int tries = 0; tries < 80; ++tries)
    {
        const double angle = chance() * 6.2831853, distance = least + (most - least) * chance();
        const glm::vec3 there(around.x + static_cast<float>(std::cos(angle) * distance), 0.0f, around.z + static_cast<float>(std::sin(angle) * distance));
        if (NpcManager::Instance()->wildLairs().isClear(there, NULL, true))
        {
            *spot = there;
            return true;
        }
    }
    return false;
}

bool BountyManager::_offline(const Bounty& bounty) const
{
    const JediMark* jedi = bounty.targetPlayer ? gVisibilityManager->mark(bounty.targetPlayer) : NULL;
    return bounty.targetPlayer && (!jedi || !jedi->online);
}

glm::vec3 BountyManager::_where(const Bounty& bounty, int64 now) const
{
    if (bounty.hides)
    {
        return bounty.place;
    }
    const common::MarkPlace at = common::MarkAt(bounty.way, mRules["mark_speed"], now);
    return glm::vec3(static_cast<float>(at.x), 0.0f, static_cast<float>(at.z));
}

void BountyManager::_settle(Bounty& bounty, uint32 planet) const
{
    const auto places = mPlaces.find(planet);
    const glm::vec3 place = places != mPlaces.end() && !places->second.empty() ? places->second[dice() % places->second.size()] : glm::vec3(0.0f);
    bounty.planet = planet;
    bounty.way = common::MarkWay();
    bounty.way.fromX = place.x;
    bounty.way.fromZ = place.z;
    bounty.found = false;
    bounty.hides = false;
    bounty.place = place;
}

// "Within a random period between 5 to 12 minutes, the bounty mark will begin moving ... The first update will be a random direction 2km from its current
// position. After this initial jump, the target will head in a straight line towards a randomly selected npc city or outpost. The exception to this rule
// applies to lok and endor" (swganh wiki, Bounty Mission Type III): there the places it goes to are in the wilderness.
void BountyManager::_startsToRun(Bounty& bounty, int64 now) const
{
    if (!bounty.moves || bounty.hides || bounty.way.leaves)
    {
        return;
    }
    common::MarkWay& way = bounty.way;
    const double angle = chance() * 6.2831853;
    way.leaves = now + between(mRules["leaves_least"], mRules["leaves_most"]);
    way.turnX = std::min(std::max(way.fromX + std::cos(angle) * mRules["first_jump"], -kEdge), kEdge);
    way.turnZ = std::min(std::max(way.fromZ + std::sin(angle) * mRules["first_jump"], -kEdge), kEdge);
    way.goalX = way.turnX;
    way.goalZ = way.turnZ;
    const auto towns = mTowns.find(bounty.planet);
    if (towns != mTowns.end() && !towns->second.empty())
    {
        // "It may not necessarily be the closest city": one of the three nearest (reconstructed).
        const glm::vec3 turn(static_cast<float>(way.turnX), 0.0f, static_cast<float>(way.turnZ));
        std::vector<glm::vec3> nearest = towns->second;
        std::sort(nearest.begin(), nearest.end(), [&turn] (const glm::vec3& a, const glm::vec3& b) { return flat(a, turn) < flat(b, turn); });
        const glm::vec3 goal = nearest[dice() % std::min<size_t>(nearest.size(), 3)];
        way.goalX = goal.x;
        way.goalZ = goal.z;
    }
    way.gone = way.leaves + static_cast<int64>(common::WalkSeconds(way, mRules["mark_speed"])) + between(mRules["waits_least"], mRules["waits_most"]);
}

// "If a player comes within 500 meters of the mark, the mark's position will stop updating and it will be randomly placed into the 500 meter diameter of
// the last known coordinate" (the same); how near is said by his droids' effectiveness (Common/BountyRules.h).
void BountyManager::_hide(PlayerObject* player, Bounty& bounty, int64 now) const
{
    const glm::vec3 at = _where(bounty, now);
    const float radius = static_cast<float>(common::HidingRadius(mRules, player->getSkillModValue(SMod_droid_track_chance)));
    glm::vec3 spot;
    if (!_spotNear(at, 0, radius, &spot) && !_spotNear(at, radius, radius + 200, &spot) && !_spotNear(at, radius, radius + 600, &spot))
    {
        return;     // in the middle of a lake: it goes on, or he tries again
    }
    bounty.place = spot;
    bounty.hides = true;
    LOG(INFO) << "Bounty: the mark of " << player->getId() << " hides at " << spot.x << ", " << spot.z << ", " << flat(spot, at) << " m from where it was";
    _save(player->getId(), bounty);
}

void BountyManager::_showWaypoint(PlayerObject* player, Bounty& bounty, int64 now) const
{
    if (MissionObject* mission = bountyOf(player))
    {
        glm::vec3 at = _where(bounty, now);
        at.y = bounty.planet == gWorldManager->getZoneId() && gHeightmap ? gHeightmap->getHeight(at.x, at.z) : 0.0f;
        gMissionManager->showWaypoint(player, mission, at, BString(gWorldManager->getPlanetNameById(static_cast<uint8>(bounty.planet))).getCrc());
    }
}

//=============================================================================
//
// Informants: "Bounty hunters are not allowed to use lower or higher tiered spynet operatives than what their current bounty mission difficulty is set
// to" (swganh wiki, Spynet Operative). They say it aloud. Which tier is asked of the mission he has, not of his skills: whoever took an easy one and
// learned more meanwhile can still do it ("get one more easy novice mission ... and then training Inv1", Bounty Hunter 2 (Source)).
//

bool BountyManager::spokenTo(PlayerObject* player, NPCObject* npc)
{
    if (mLevels.empty() || !npc->hasInternalAttribute("informant"))
    {
        return false;
    }
    const int tier = npc->getInternalAttribute<int>("informant");
    const auto says = [&] (const std::string& text) { gMessageLib->SendSpatialChat(npc, OutOfBand(kInformantTexts, text), NULL, player->getId()); };
    Bounty* bounty = _bounty(player);
    if (!isHunter(player))
    {
        gMessageLib->SendSpatialChat(npc, OutOfBand(kTexts, "informant_not_bounty_hunter"), NULL, player->getId());
    }
    else if (!bounty)
    {
        gMessageLib->SendSpatialChat(npc, OutOfBand(kTexts, "informant_no_bounty_mission"), NULL, player->getId());
    }
    else if (bounty->tier != tier)
    {
        says(bounty->tier < tier ? "informant_find_easier" : "informant_find_harder");
    }
    else
    {
        static const char* const kLevels[] = { "easy", "medium", "hard" };
        says(std::string("target_") + kLevels[tier - 1] + "_" + std::to_string(dice() % 5 + 1));
        gMessageLib->SendSystemMessage(OutOfBand(kInformantTexts, tier == 1 ? "target_location_received" : "target_biological_signature"), player);
        LOG(INFO) << "Bounty: " << player->getId() << " has been to the informant " << npc->getId() << " of tier " << tier;
        bounty->signature = true;
        if (tier == 1)
        {
            bounty->found = true;
            _showWaypoint(player, *bounty, now());
        }
        _save(player->getId(), *bounty);
    }
    return true;
}

//=============================================================================
//
// The droids. Both are used from the inventory, with the entries the client has for them.
//

RadialMenuPtr BountyManager::itemMenu(PlayerObject* player, Item* item) const
{
    if (!item || (item->getItemType() != kProbeItem && item->getItemType() != kSeekerItem) || item->getItemFamily() != ItemFamily_Mission)
    {
        return RadialMenuPtr();
    }
    RadialMenuPtr menu(new RadialMenu());
    menu->addItem(1, 0, radId_examine, radAction_Default);
    menu->addItem(2, 0, radId_itemDestroy, radAction_Default);
    menu->addItem(3, 0, radId_serverProbeDroidActivate, radAction_ObjCallback, "@mission/mission_generic:probe_droid_activate");
    menu->addItem(4, 3, radId_serverProbeDroidFindTarget, radAction_ObjCallback, "@mission/mission_generic:probe_droid_find_target");
    if (item->getItemType() == kSeekerItem && can(player, "droid_track"))
    {
        menu->addItem(5, 3, radId_serverProbeDroidTrackTarget, radAction_ObjCallback, "@mission/mission_generic:probe_droid_track_target");
    }
    return menu;
}

bool BountyManager::itemChosen(PlayerObject* player, Item* item, uint8 entry)
{
    const bool probe = item->getItemType() == kProbeItem;
    if ((!probe && item->getItemType() != kSeekerItem) || item->getItemFamily() != ItemFamily_Mission
        || (entry != radId_serverProbeDroidActivate && entry != radId_serverProbeDroidFindTarget && entry != radId_serverProbeDroidTrackTarget))
    {
        return false;
    }
    const bool stays = entry == radId_serverProbeDroidTrackTarget;
    Bounty* bounty = _bounty(player);
    if (gWorldManager->isSpace())
    {
        tell(player, "out_in_space");
    }
    else if (player->isDead() || player->isIncapacitated())
    {
        gMessageLib->SendSystemMessage(OutOfBand("error_message", "wrong_state"), player);
    }
    else if (!can(player, stays ? "droid_track" : "droid_find"))
    {
        tell(player, "bounty_no_ability");
    }
    else if (!bounty)
    {
        tell(player, "bounty_no_mission");
    }
    else if (!bounty->signature)
    {
        tell(player, "bounty_no_signature");
    }
    else if (probe)
    {
        _useProbe(player, *bounty, item);
    }
    else
    {
        _useSeeker(player, *bounty, item, stays);
    }
    return true;
}

// An Arakyd probe droid: called down from orbit outside of a town, told whom to look for, and it searches all planets.
bool BountyManager::_useProbe(PlayerObject* player, Bounty& bounty, Item* item)
{
    if (bounty.launch != Launch_None || bounty.probeDue)
    {
        tell(player, "probe_droid_too_many");
        return false;
    }
    if (player->getParentId() || !gStructureManager->checkCityRadius(player)
        || !_spotNear(player->getWorldPosition(), static_cast<float>(mRules["probe_lands_least"]), static_cast<float>(mRules["probe_lands_most"]), &bounty.landing))
    {
        tell(player, "probe_droid_bad_location");
        return false;
    }
    bounty.probeQuality = qualityOf(item);
    bounty.launch = Launch_Coming;
    bounty.launchAt = now();
    bounty.counted = 0;
    useUp(item);
    tell(player, "probe_droid_launch_prep");
    LOG(INFO) << "Bounty: " << player->getId() << " calls a probe droid to " << bounty.landing.x << ", " << bounty.landing.z;
    return true;
}

void BountyManager::_goLaunch(PlayerObject* player, Bounty& bounty, int64 now)
{
    if (bounty.launch == Launch_Coming)
    {
        const int left = kArrivesIn - static_cast<int>(now - bounty.launchAt);
        for (int number = 5; number >= std::max(left, 1); --number)
        {
            if (bounty.counted < 6 - number)
            {
                bounty.counted = 6 - number;
                tell(player, "probe_droid_arrival_" + std::to_string(number));
            }
        }
        if (left > 0)
        {
            return;
        }
        // He may have gone on meanwhile.
        const float most = static_cast<float>(mRules["probe_lands_most"]);
        if (flat(player->getWorldPosition(), bounty.landing) > most)
        {
            _spotNear(player->getWorldPosition(), static_cast<float>(mRules["probe_lands_least"]), most, &bounty.landing);
        }
        bounty.landing.y = gHeightmap ? gHeightmap->getHeight(bounty.landing.x, bounty.landing.z) : 0.0f;
        for (PlayerObject* watcher : *player->getRegisteredWatchers())
        {
            gMessageLib->sendPlayClientEffectLocMessage("clienteffect/probot_delivery.cef", bounty.landing, watcher);
        }
        gMessageLib->sendPlayClientEffectLocMessage("clienteffect/probot_delivery.cef", bounty.landing, player);
        tell(player, "probe_droid_arrival");
        bounty.launch = Launch_Landed;
        bounty.launchAt = now;
    }
    else if (bounty.launch == Launch_Landed && bounty.counted < 6 && now - bounty.launchAt >= 2)
    {
        // out of the smoke, once the capsule has burst
        bounty.counted = 6;
        _spawn(player->getId(), Body_Probe, kProbeBody, bounty.landing);
    }
    else if (bounty.launch == Launch_Landed && now - bounty.launchAt > mRules["probe_waits"])
    {
        LOG(INFO) << "Bounty: the probe droid of " << player->getId() << " has waited long enough";
        _removeProbe(bounty);
    }
}

RadialMenuPtr BountyManager::probeMenu(PlayerObject* player, AttackableCreature* npc) const
{
    const auto bounty = player ? mBounties.find(player->getId()) : mBounties.end();
    if (bounty == mBounties.end() || !bounty->second.probe || bounty->second.probe != npc->getId())
    {
        return RadialMenuPtr();
    }
    RadialMenuPtr menu(new RadialMenu());
    menu->addItem(1, 0, radId_examine, radAction_Default);
    menu->addItem(2, 0, radId_serverProbeDroidProram, radAction_ObjCallback, "@mission/mission_generic:probe_droid_program");
    return menu;
}

bool BountyManager::probeChosen(PlayerObject* player, AttackableCreature* npc, uint8 entry)
{
    Bounty* bounty = entry == radId_serverProbeDroidProram ? _bounty(player) : NULL;
    if (!bounty || !bounty->probe || bounty->probe != npc->getId() || player->isDead() || player->isIncapacitated())
    {
        return false;
    }
    if (flat(player->getWorldPosition(), npc->getWorldPosition()) > 10)
    {
        gMessageLib->SendSystemMessage(OutOfBand("system_msg", "out_of_range"), player);
        return true;
    }
    _transmit(player, *bounty, npc);
    return true;
}

// "Following the droid taking off, a check is made in 30 seconds to determine if the droid will encounter one of six random events that will destroy it"
// (swganh wiki, Using Arakyd Probe Droids).
void BountyManager::_transmit(PlayerObject* player, Bounty& bounty, AttackableCreature* npc)
{
    tell(player, "probe_droid_takeoff");
    const double loss = common::DroidLossChance(mRules, player->getSkillModValue(SMod_droid_find_chance), bounty.probeQuality);
    bounty.probeLost = rolls(loss);
    bounty.probeDue = now() + static_cast<int64>(bounty.probeLost ? mRules["lost_after"] : common::FindSeconds(mRules, player->getSkillModValue(SMod_droid_find_speed), chance()));
    bounty.launch = Launch_None;
    bounty.probe = 0;
    LOG(INFO) << "Bounty: the probe droid of " << player->getId() << " takes off, " << loss << "% to be lost: " << (bounty.probeLost ? "lost" : "will find it") << " in "
              << bounty.probeDue - now() << " s";
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/droid_vocal/probe_droid_vocalize.cef", "", npc);
    gMessageLib->sendCreatureAnimation(npc, std::string("sp_11"));      // what the client has for its take off
    mGoes[npc->getId()] = now() + 4;
    _save(player->getId(), bounty);
}

void BountyManager::_goProbe(PlayerObject* player, Bounty& bounty, int64 now)
{
    if (!bounty.probeDue || now < bounty.probeDue)
    {
        return;
    }
    bounty.probeDue = 0;
    if (bounty.probeLost)
    {
        tell(player, "target_not_found_" + std::to_string(dice() % 6 + 1));
    }
    else
    {
        if (bounty.targetPlayer && (_offline(bounty) || bounty.planet > 9))
        {
            // Out in space, or not in the game.
            tell(player, _offline(bounty) ? "jedi_not_online" : "target_located_dungeon1");
            _save(player->getId(), bounty);
            return;
        }
        const std::string planet = gWorldManager->getPlanetNameById(static_cast<uint8>(bounty.planet));
        tell(player, "target_located_" + planet);
        bounty.found = true;
        _startsToRun(bounty, now);
        _showWaypoint(player, bounty, now);
        LOG(INFO) << "Bounty: the mark of " << player->getId() << " is on " << planet << (bounty.way.leaves ? ", it leaves in " + std::to_string(bounty.way.leaves - now) + " s" : "");
    }
    _save(player->getId(), bounty);
}

// A seeker droid searches this planet only.
bool BountyManager::_useSeeker(PlayerObject* player, Bounty& bounty, Item* item, bool stays)
{
    if (bounty.seekerDue)
    {
        tell(player, "bounty_already_tracking");
        return false;
    }
    if (_offline(bounty))
    {
        tell(player, "jedi_not_online");
        return false;
    }
    if (bounty.planet != gWorldManager->getZoneId())
    {
        tell(player, "target_not_on_planet");
        return false;
    }
    const double loss = common::DroidLossChance(mRules, player->getSkillModValue(SMod_droid_find_chance), qualityOf(item));
    bounty.seekerLost = rolls(loss);
    bounty.seekerStays = stays;
    bounty.seekerFirst = true;
    bounty.seekerLeft = stays ? common::DroidTracks(mRules, player->getSkillModValue(SMod_droid_tracks)) : 0;
    bounty.seekerDue = now() + static_cast<int64>(bounty.seekerLost ? mRules["lost_after"] : common::FindSeconds(mRules, player->getSkillModValue(SMod_droid_find_speed), chance()));
    if (!stays || mRules["track_uses_up"])
    {
        useUp(item);
    }
    tell(player, "seeker_droid_launched");
    LOG(INFO) << "Bounty: " << player->getId() << " sends a seeker" << (stays ? " that goes on" : "") << ", " << loss << "% to be lost: "
              << (bounty.seekerLost ? "lost" : "will find it") << " in " << bounty.seekerDue - now() << " s, " << bounty.seekerLeft << " more reports";
    if (!player->getParentId())
    {
        // two steps before him, for all to see
        const float heading = 2 * std::atan2(player->mDirection.y, player->mDirection.w);
        _spawn(player->getId(), Body_Seeker, kSeekerBody, player->getWorldPosition() + glm::vec3(std::sin(heading) * 2, 0.0f, std::cos(heading) * 2));
    }
    _save(player->getId(), bounty);
    return true;
}

void BountyManager::_goSeeker(PlayerObject* player, Bounty& bounty, int64 now)
{
    if (!bounty.seekerDue || now < bounty.seekerDue)
    {
        return;
    }
    bounty.seekerDue = 0;
    if (bounty.seekerLost)
    {
        tell(player, "target_not_found_" + std::to_string(dice() % 6 + 1));
    }
    else if (_offline(bounty))
    {
        tell(player, "jedi_not_online");
    }
    else if (bounty.planet != gWorldManager->getZoneId())
    {
        // one of the two has gone to another planet
        tell(player, bounty.seekerFirst ? "target_not_on_planet" : "target_track_lost");
    }
    else if (!bounty.seekerFirst && !rolls(player->getSkillModValue(SMod_droid_track_chance)))
    {
        tell(player, "target_track_lost");
    }
    else
    {
        bounty.found = true;
        _startsToRun(bounty, now);
        _showWaypoint(player, bounty, now);
        tell(player, "target_location_updated");
        if (bounty.seekerStays && bounty.seekerLeft > 0)
        {
            --bounty.seekerLeft;
            bounty.seekerFirst = false;
            bounty.seekerDue = now + static_cast<int64>(common::TrackSeconds(mRules, player->getSkillModValue(SMod_droid_track_speed), chance()));
            tell(player, "target_continue_tracking");
        }
    }
    _save(player->getId(), bounty);
}

//=============================================================================
//
// Every second.
//

bool BountyManager::_process(uint64, void*)
{
    const int64 time = now();
    for (auto it = mRises.begin(); it != mRises.end(); )
    {
        if (time < it->second)
        {
            ++it;
            continue;
        }
        if (AttackableCreature* seeker = creatureOf(it->first))
        {
            gMessageLib->sendCreatureAnimation(seeker, std::string("sp_03"));   // the client's take off for this one
        }
        it = mRises.erase(it);
    }
    for (auto it = mGoes.begin(); it != mGoes.end(); )
    {
        if (time < it->second)
        {
            ++it;
            continue;
        }
        if (Object* droid = gWorldManager->getObjectById(it->first))
        {
            gWorldManager->destroyObject(droid);
        }
        it = mGoes.erase(it);
    }
    std::vector<uint64> hunters;
    for (const auto& bounty : mBounties)
    {
        hunters.push_back(bounty.first);
    }
    for (uint64 hunter : hunters)
    {
        PlayerObject* player = playerOf(hunter);
        const auto bounty = mBounties.find(hunter);
        if (player && player->isConnected() && bounty != mBounties.end())
        {
            _go(player, bounty->second, time);
        }
    }
    return true;
}

void BountyManager::_go(PlayerObject* player, Bounty& bounty, int64 now)
{
    if (bounty.targetPlayer)
    {
        if (_goJedi(player, bounty))
        {
            _goLaunch(player, bounty, now);
            _goProbe(player, bounty, now);
            _goSeeker(player, bounty, now);
        }
        return;
    }
    // In the town it has found a ship: on another planet nobody knows where it is.
    if (!bounty.hides && bounty.way.gone && now >= bounty.way.gone)
    {
        std::vector<uint32> planets;
        for (const auto& planet : mPlaces)
        {
            if (planet.first != bounty.planet)
            {
                planets.push_back(planet.first);
            }
        }
        if (!planets.empty())
        {
            _settle(bounty, planets[dice() % planets.size()]);
            LOG(INFO) << "Bounty: the mark of " << player->getId() << " has fled to planet " << bounty.planet;
            _save(player->getId(), bounty);
        }
    }
    _goLaunch(player, bounty, now);
    _goProbe(player, bounty, now);
    _goSeeker(player, bounty, now);
    _goMark(player, bounty, now);
}

void BountyManager::_goMark(PlayerObject* player, Bounty& bounty, int64 now)
{
    if (!bounty.found || bounty.planet != gWorldManager->getZoneId())
    {
        return;
    }
    const float distance = flat(player->getWorldPosition(), _where(bounty, now));
    if (!bounty.hides)
    {
        if (distance < mRules["hides_within"])
        {
            _hide(player, bounty, now);
        }
        return;
    }
    if (AttackableCreature* body = creatureOf(bounty.body))
    {
        _goBody(player, bounty, body, now);
        return;
    }
    if (!bounty.body && distance < mRules["appears_within"] && !player->isDead())
    {
        // Somebody may have built there since.
        glm::vec3 spot;
        if (NpcManager::Instance()->wildLairs().isBuiltUp(bounty.place) && _spotNear(bounty.place, 20, 200, &spot))
        {
            bounty.place = spot;
            _save(player->getId(), bounty);
            _showWaypoint(player, bounty, now);
        }
        bounty.fought = false;
        bounty.shown.clear();
        bounty.seenAt = now;
        bounty.body = _spawn(player->getId(), Body_Mark, bounty.templateId, bounty.place);
    }
}

void BountyManager::_goBody(PlayerObject* player, Bounty& bounty, AttackableCreature* body, int64 now)
{
    if (body->isDead())
    {
        return;
    }
    if (!bounty.fought && body->isFighting())
    {
        // "This is presumably the message that the mark gives upon being attacked" (swganh wiki, Bounty Hunter Missions)
        bounty.fought = true;
        if (MissionObject* mission = bountyOf(player))
        {
            gMessageLib->SendSpatialChat(body, OutOfBand(mission->getTitleFile().getAnsi(), "m" + std::to_string(mission->getNum()) + "v"), NULL, player->getId());
        }
    }
    // Who is in the hunter's group can attack it once it fights, and who leaves it can't any more.
    for (PlayerObject* watcher : *body->getRegisteredWatchers())
    {
        const bool may = mayAttack(player->getId(), watcher);
        const auto shown = bounty.shown.find(watcher->getId());
        if (shown == bounty.shown.end() || shown->second != may)
        {
            const bool known = shown != bounty.shown.end();
            bounty.shown[watcher->getId()] = may;
            if (known)
            {
                gMessageLib->sendUpdatePvpStatus(body, watcher);
            }
        }
    }
    if (body->isFighting() || flat(player->getWorldPosition(), body->getWorldPosition()) < mRules["hides_within"])
    {
        bounty.seenAt = now;
    }
    else if (now - bounty.seenAt > mRules["body_waits"])
    {
        _removeBody(bounty);
    }
}

//=============================================================================
//
// Bodies.
//

uint64 BountyManager::_spawn(uint64 hunter, Body what, uint64 templateId, const glm::vec3& place)
{
    const uint64 id = gWorldManager->getRandomNpNpcIdSequence();
    if (id)
    {
        mComing[id] = Coming{ hunter, what, place };
        gNonPersistentNpcFactory->requestNpcObject(this, templateId, id, 0, place, glm::angleAxis(static_cast<float>(chance() * 6.2831853), glm::vec3(0.0f, 1.0f, 0.0f)), 0);
    }
    return id;
}

void BountyManager::handleObjectReady(Object* object)
{
    if (!object)
    {
        return;
    }
    const auto wanted = mComing.find(object->getId());
    AttackableCreature* npc = dynamic_cast<AttackableCreature*>(object);
    if (!npc || wanted == mComing.end())
    {
        gWorldManager->destroyObject(object);
        return;
    }
    const Coming coming = wanted->second;
    mComing.erase(wanted);
    PlayerObject* player = playerOf(coming.hunter);
    Bounty* bounty = player ? _bounty(player) : NULL;
    MissionObject* mission = player ? bountyOf(player) : NULL;
    if (!bounty || !mission)
    {
        gWorldManager->destroyObject(object);
        return;
    }

    npc->setParentId(0);
    npc->setCellIdForSpawn(0);
    npc->mPosition = coming.place;
    npc->setSpawnPosition(coming.place);
    npc->mDirection = npc->getSpawnDirection();
    npc->storeDefaultDirection();
    npc->setRespawnDelay(0);
    if (coming.what == Body_Mark)
    {
        npc->setMarkOf(coming.hunter);
        npc->setModelString(bounty->model.c_str());
        npc->setFirstName(mission->getTarget());
        LOG(INFO) << "Bounty: " << mission->getTarget().getAnsi() << " (" << npc->getId() << ", level " << npc->getCL() << ") appears for " << coming.hunter << " at "
                  << coming.place.x << ", " << coming.place.z;
    }
    else
    {
        npc->setCalm(true);
        npc->setTypeOptions(npc->getTypeOptions() & ~0x8u);     // nobody to talk to: the client would have "Converse" for it
    }
    npc->respawn();
    if (coming.what == Body_Probe)
    {
        bounty->probe = npc->getId();
    }
    else if (coming.what == Body_Seeker)
    {
        gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/droid_vocal/probe_droid_scan.cef", "", npc, player);
        mRises[npc->getId()] = now() + 2;
        mGoes[npc->getId()] = now() + 5;
    }
}

void BountyManager::_removeBody(Bounty& bounty)
{
    AttackableCreature* body = creatureOf(bounty.body);
    if (body && !body->isDead())
    {
        body->inPeace();
        gWorldManager->destroyObject(body);
    }
    mComing.erase(bounty.body);
    bounty.body = 0;
}

void BountyManager::_removeProbe(Bounty& bounty)
{
    if (AttackableCreature* probe = creatureOf(bounty.probe))
    {
        gWorldManager->destroyObject(probe);
    }
    bounty.probe = 0;
    bounty.launch = Launch_None;
}

bool BountyManager::mayAttack(uint64 hunterId, PlayerObject* player)
{
    if (!player)
    {
        return false;
    }
    if (player->getId() == hunterId)
    {
        return true;
    }
    // "Normally, you cannot group with other players in order to kill marks ... the mark becomes killable by everyone else in the group after the mark
    // fires at the Bounty Hunter who has the mission" (Bounty Hunter FAQ, 24 September 2003).
    PlayerObject* hunter = playerOf(hunterId);
    const auto bounty = mSingleton->mBounties.find(hunterId);
    return hunter && player->getGroupId() && player->getGroupId() == hunter->getGroupId() && bounty != mSingleton->mBounties.end() && bounty->second.fought;
}

void BountyManager::died(AttackableCreature* npc)
{
    const auto bounty = npc->markOf() ? mBounties.find(npc->markOf()) : mBounties.end();
    if (bounty == mBounties.end() || bounty->second.body != npc->getId())
    {
        return;
    }
    PlayerObject* player = playerOf(bounty->first);
    MissionObject* mission = player ? bountyOf(player) : NULL;
    if (!mission)
    {
        return;
    }
    const int experience = common::BountyExperience(mRules, mission->getReward());
    LOG(INFO) << "Bounty: " << player->getId() << " has it: " << mission->getReward() << " credits, " << experience << " experience";
    // the hunter's own, whoever helped him
    gSkillManager->addExperience(XpType_bountyhunter, experience, player);
    gMissionManager->bountyDone(player, mission);
}
