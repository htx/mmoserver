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

#include "SpaceManager.h"

#include <algorithm>
#include <tuple>

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "CellObject.h"
#include "ContainerManager.h"
#include "ObjectFactory.h"
#include "Item.h"
#include "ResourceContainer.h"
#include "CraftingSession.h"
#include "CraftingSessionFactory.h"
#include "CreatureEnums.h"
#include "CreatureObject.h"
#include "EntertainerManager.h"
#include "Inventory.h"
#include "SkillManager.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerObject.h"
#include "ShipComponent.h"
#include "ShipObject.h"
#include "ShipRooms.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "Trade.h"
#include "TradeManager.h"
#include "TravelMapHandler.h"
#include "WorldManager.h"

using common::OutOfBand;

//=============================================================================
//
// Ships one can walk about in (docs/SPACE.md, "Ships with rooms"). Their rooms are cells, as in a house, and hold what stands in them; places
// are the ship's own, however it flies. One of those aboard has the controls, or nobody: then it stands. Whoever comes along is a guest: for the
// database he is at the starport the ship came from all the time, so that he is never left out here.
//

namespace {

// So near one has to be to what one uses, and so long without a step.
const float kReach = 7.0f;
const uint64 kStill = 700;
// So long after somebody has got up from the turrets it is looked at where his client says he is, and so near to the ladder is on it.
const uint64 kStepsOff = 4000;
const float kLadder = 1.2f;
// So many things a ship holds, those in chests counted ("still hold a maximum of 75 items on board").
const uint32 kMostThings = 75;
// item_types.id of the loot box (migration 342)
const uint32 kLootBox = 9113;
// So near to the terminal somebody has to be who comes along.
const float kComesAlong = 64.0f;

uint64 clockMs() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }
OutOfBand say(const char* key) { return OutOfBand("space/space_interaction", key); }
OutOfBand sayName(const char* key, const std::string& name) { return OutOfBand("player_structure", key, L"", L"", std::wstring(name.begin(), name.end())); }

const uint64 kSeatStates = common::shipSeatState(common::ShipSeat_Fighter) | common::shipSeatState(common::ShipSeat_Operations) | common::shipSeatState(common::ShipSeat_UpperTurret)
    | common::shipSeatState(common::ShipSeat_Pilot) | common::shipSeatState(common::ShipSeat_None);

// What the client calls the place of a part.
std::string slotName(int slot)
{
    static const std::map<int, std::string> names = {{0, "reactor"}, {1, "engine"}, {2, "shield_0"}, {3, "shield_1"}, {4, "armor_0"}, {5, "armor_1"}, {6, "capacitor"}, {7, "booster"}, {8, "droid_interface"}};
    auto it = names.find(slot);
    return it != names.end() ? it->second : "weapon_" + std::to_string(slot - common::ShipSlot_Weapon0);
}

// Something that somebody has put down, not what belongs to the ship or walks about.
bool isLoose(Object* thing)
{
    return thing && thing->getType() == ObjType_Tangible && !dynamic_cast<ShipFixture*>(thing);
}

int fixtureOf(uint32 seat)
{
    return seat == common::ShipSeat_Pilot ? common::ShipFixture_Pilot : seat == common::ShipSeat_Operations ? common::ShipFixture_Operations : common::ShipFixture_Turrets;
}

}  // namespace

//=============================================================================

const SpaceManager::Plan::Fixture* SpaceManager::Plan::find(int kind) const
{
    for(const Fixture& fixture : fixtures)
    {
        if(fixture.kind == kind)
        {
            return &fixture;
        }
    }
    return nullptr;
}

void SpaceManager::_loadPlans()
{
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT chassis, slot, min_yaw, max_yaw, min_pitch, max_pitch, looks_back FROM " + g + ".ship_turrets", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mTurrets[{row->getString(1).c_str(), row->getInt(2)}] = {static_cast<float>(row->getDouble(3)), static_cast<float>(row->getDouble(4)),
                                                                          static_cast<float>(row->getDouble(5)), static_cast<float>(row->getDouble(6)), row->getInt(7) != 0};
        }
    });
    mDatabase->executeAsyncSql("SELECT chassis, name FROM " + g + ".ship_rooms ORDER BY chassis, number", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mPlans[row->getString(1).c_str()].rooms.push_back(row->getString(2).c_str());
        }
    });
    mDatabase->executeAsyncSql("SELECT chassis, room, kind, slot, model, name_file, name_key, x, y, z, qx, qy, qz, qw, stand_x, stand_y, stand_z FROM " + g + ".ship_fixtures ORDER BY chassis, number",
                               [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            auto number = [&row] (int column) { return static_cast<float>(row->getDouble(column)); };
            Plan::Fixture fixture;
            fixture.room		= row->getInt(2);
            fixture.kind		= row->getInt(3);
            fixture.slot		= row->getInt(4);
            fixture.model		= row->getString(5).c_str();
            fixture.nameFile	= row->getString(6).c_str();
            fixture.nameKey		= row->getString(7).c_str();
            fixture.place		= glm::vec3(number(8), number(9), number(10));
            fixture.rotation	= glm::normalize(glm::quat(number(14), number(11), number(12), number(13)));
            fixture.stand		= glm::vec3(number(15), number(16), number(17));
            mPlans[row->getString(1).c_str()].fixtures.push_back(fixture);
        }
    });
}

const SpaceManager::Plan* SpaceManager::_planOf(const ShipObject* ship) const
{
    auto it = mPlans.find(ship->chassis());
    return it == mPlans.end() || it->second.rooms.empty() || !it->second.find(common::ShipFixture_Pilot) ? nullptr : &it->second;
}

size_t SpaceManager::_guestRoom(const ShipObject* ship) const
{
    return _planOf(ship) ? SIZE_MAX : mTurrets.count({ship->chassis(), common::kFighterTurret}) ? 1 : 0;
}

//=============================================================================
//
// Who is where
//

SpaceManager::Flyer* SpaceManager::_hostOf(const PlayerObject* player)
{
    if(Flyer* own = _flyer(player))
    {
        return own;
    }
    auto guest = player ? mGuests.find(player->getId()) : mGuests.end();
    auto host = guest == mGuests.end() ? mFlyers.end() : mFlyers.find(guest->second.host);
    return host == mFlyers.end() ? nullptr : &host->second;
}

PlayerObject* SpaceManager::_pilotOf(const Flyer& flyer)
{
    if(!flyer.rooms)
    {
        return flyer.player;
    }
    auto seat = flyer.rooms->seats.find(common::ShipSeat_Pilot);
    return seat == flyer.rooms->seats.end() ? nullptr : _player(seat->second);
}

SpaceManager::Flyer* SpaceManager::_flownBy(const PlayerObject* player)
{
    Flyer* flyer = _hostOf(player);
    return flyer && _pilotOf(*flyer) == player ? flyer : nullptr;
}

ShipObject* SpaceManager::shipOf(const PlayerObject* player)
{
    Flyer* flyer = _flownBy(player);
    return flyer ? flyer->ship : nullptr;
}

SpaceManager::Viewer* SpaceManager::_viewer(const PlayerObject* player)
{
    if(Flyer* own = _flyer(player))
    {
        return own;
    }
    auto guest = player ? mGuests.find(player->getId()) : mGuests.end();
    return guest == mGuests.end() ? nullptr : &guest->second;
}

PlayerObject* SpaceManager::_player(uint64 id)
{
    auto flyer = mFlyers.find(id);
    if(flyer != mFlyers.end())
    {
        return flyer->second.player;
    }
    auto guest = mGuests.find(id);
    return guest == mGuests.end() ? nullptr : guest->second.player;
}

uint32 SpaceManager::_seatOf(const PlayerObject* player)
{
    const Flyer* flyer = _hostOf(player);
    if(flyer && !flyer->rooms)
    {
        return flyer->player == player ? common::ShipSeat_Fighter : common::ShipSeat_FighterGunner;
    }
    if(flyer)
    {
        for(const auto& seat : flyer->rooms->seats)
        {
            if(seat.second == player->getId())
            {
                return seat.first;
            }
        }
    }
    return common::ShipSeat_None;
}

bool SpaceManager::isGuest(const PlayerObject* player) const { return player && mGuests.count(player->getId()) != 0; }

uint32 SpaceManager::placeOf(const PlayerObject* player) { return _seatOf(player); }

std::vector<PlayerObject*> SpaceManager::_guestsOf(uint64 host)
{
    std::vector<PlayerObject*> guests;
    for(const auto& guest : mGuests)
    {
        if(guest.second.host == host)
        {
            guests.push_back(guest.second.player);
        }
    }
    return guests;
}

PlayerObject* SpaceManager::mateOf(const PlayerObject* player)
{
    Flyer* flyer = _hostOf(player);
    return flyer && flyer->player != player ? flyer->player : nullptr;
}

void SpaceManager::_forEachViewer(const std::function<void (Viewer&)>& what)
{
    for(auto& flyer : mFlyers) what(flyer.second);
    for(auto& guest : mGuests) what(guest.second);
}

void SpaceManager::_forEachAboard(const Flyer& flyer, const std::function<void (Viewer&)>& what)
{
    const uint64 host = flyer.player->getId();
    what(mFlyers[host]);
    for(auto& guest : mGuests)
    {
        if(guest.second.host == host) what(guest.second);
    }
}

// What only those aboard are told about it.
void SpaceManager::_tellCrew(ShipObject* ship, ShipChange what)
{
    if(Flyer* flyer = _flyer(ship->pilot()))
    {
        _forEachAboard(*flyer, [ship, what] (Viewer& viewer) { gMessageLib->sendShipChange(ship, what, viewer.player); });
    }
}

void SpaceManager::_tellCrew(const Flyer& flyer, const OutOfBand& what)
{
    _forEachAboard(flyer, [&what] (Viewer& viewer) { gMessageLib->SendSystemMessage(what, viewer.player); });
}

// Everybody but who flies it: his client knows.
void SpaceManager::_tellMovement(const Flyer& flyer)
{
    const PlayerObject* pilot = _pilotOf(flyer);
    _forEachViewer([&] (Viewer& viewer) {
        if(viewer.player != pilot && viewer.ready && viewer.knows.count(flyer.ship->getId()))
        {
            gMessageLib->sendShipMovement(flyer.ship->movement(), viewer.player);
        }
    });
}

//=============================================================================
//
// The rooms
//

void SpaceManager::_makeRooms(Flyer& flyer)
{
    const Plan* plan = _planOf(flyer.ship);
    if(!plan)
    {
        return;
    }
    flyer.rooms.reset(new Rooms());
    flyer.rooms->plan = plan;
    // the same numbers every time: what lies in them belongs to them
    std::vector<uint64> numbers;
    if(DatabaseResult* result = mDatabase->executePrepared(std::string("SELECT ") + mDatabase->galaxy() + ".sf_ShipCells(" + std::to_string(flyer.ship->getId()) + ", " + std::to_string(plan->rooms.size()) + ")", {}))
    {
        if(result->getResultSet() && result->getResultSet()->next())
        {
            std::stringstream list(result->getResultSet()->getString(1).c_str());
            for(std::string one; std::getline(list, one, ',');) numbers.push_back(strtoull(one.c_str(), nullptr, 10));
        }
        mDatabase->destroyResult(result);
    }
    for(size_t i = 0; i < plan->rooms.size(); ++i)
    {
        CellObject* cell = new CellObject(i < numbers.size() ? numbers[i] : gWorldManager->getRandomNpId(), flyer.ship->getId());
        cell->setCapacity(100);
        cell->mPosition = glm::vec3(0);		// nothing else sets them, and the client doesn't take what isn't a number
        cell->mDirection = glm::quat(1, 0, 0, 0);
        gWorldManager->addObject(cell, true);
        flyer.rooms->cells.push_back(cell);
    }
    if(plan->find(common::ShipFixture_LootBox))
    {
        if(DatabaseResult* result = mDatabase->executePrepared(std::string("SELECT ") + mDatabase->galaxy() + ".sf_ShipLootBox(" + std::to_string(flyer.ship->getId()) + ", ?)", {flyer.ship->chassis()}))
        {
            if(result->getResultSet() && result->getResultSet()->next()) flyer.rooms->lootBox = result->getResultSet()->getUInt64(1);
            mDatabase->destroyResult(result);
        }
    }
    for(const Plan::Fixture& one : plan->fixtures)
    {
        if(one.model.empty() || one.room < 1 || one.room > static_cast<int>(flyer.rooms->cells.size()))
        {
            continue;
        }
        CellObject* cell = flyer.rooms->cells[one.room - 1];
        ShipFixture* thing = new ShipFixture(flyer.ship->getId(), one.kind, one.slot);
        thing->setId(gWorldManager->getRandomNpId());
        thing->setParentId(cell->getId());
        thing->setModelString(one.model.c_str());
        thing->setNameFile(one.nameFile.c_str());
        thing->setName(one.nameKey.c_str());
        thing->mPosition = one.place;
        thing->mDirection = one.rotation;
        thing->setLeadsTo(one.stand);
        gWorldManager->addObject(thing, true);
        cell->addObjectSecure(thing);
        flyer.rooms->things.push_back(thing);
    }
    _loadThings(flyer);
}

void SpaceManager::_removeRooms(Flyer& flyer)
{
    if(!flyer.rooms)
    {
        return;
    }
    _forEachAboard(flyer, [this, &flyer] (Viewer& viewer) { _forgetThings(flyer, viewer.player); });
    for(CellObject* cell : flyer.rooms->cells)
    {
        const ObjectIDList inside = *cell->getObjects();
        cell->getObjects()->clear();
        for(uint64 id : inside)
        {
            Object* thing = gWorldManager->getObjectById(id);
            if(isLoose(thing))
            {
                gWorldManager->destroyObject(thing);	// with what is in it; the database has it
            }
        }
    }
    for(ShipFixture* thing : flyer.rooms->things) gWorldManager->eraseObject(thing->getId());
    for(CellObject* cell : flyer.rooms->cells) gWorldManager->eraseObject(cell->getId());
    flyer.rooms.reset();
}

ShipFixture* SpaceManager::_fixture(const Flyer& flyer, int kind) const
{
    for(ShipFixture* thing : flyer.rooms->things)
    {
        if(thing->kind() == kind)
        {
            return thing;
        }
    }
    return nullptr;
}

//=============================================================================
//
// Chairs
//

void SpaceManager::_setSeatState(PlayerObject* player, uint32 seat)
{
    player->states.toggleActionOff(static_cast<CreatureState>(kSeatStates));
    player->states.toggleActionOn(static_cast<CreatureState>(common::shipSeatState(seat)));
}

// He is in it from now on, and everybody aboard sees that.
void SpaceManager::_sit(Flyer& flyer, PlayerObject* player, uint32 seat)
{
    ShipFixture* chair = _fixture(flyer, fixtureOf(seat));
    if(CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId())))
    {
        cell->removeObject(player);
    }
    flyer.rooms->seats[seat] = player->getId();
    player->setParentId(chair->getId());
    player->mPosition = glm::vec3(0);
    player->mDirection = glm::quat(1, 0, 0, 0);
    player->setCurrentSpeed(0);
    if(player->states.checkPosture(CreaturePosture_Sitting))	// he has logged out in one of the other chairs
    {
        player->states.setPosture(CreaturePosture_Upright);
        player->states.setLocomotion(CreatureLocomotion_Standing);
    }
    _setSeatState(player, seat);
    if(seat == common::ShipSeat_Operations)
    {
        _givePrograms(flyer);
    }
}

// Nobody is in his chair any more. A ship without a pilot stops.
void SpaceManager::_freeSeat(Flyer& flyer, PlayerObject* player)
{
    const uint32 seat = _seatOf(player);
    if(!flyer.rooms || seat == common::ShipSeat_None)
    {
        return;
    }
    flyer.rooms->seats.erase(seat);
    if(seat == common::ShipSeat_Operations)
    {
        _setPrograms(player, nullptr);
    }
    if(seat != common::ShipSeat_Pilot)
    {
        return;
    }
    if(flyer.ship->body().boosts)
    {
        _setBooster(flyer, false);
    }
    if(flyer.jump.zone && !flyer.jump.gone)
    {
        _abortJump(flyer);
    }
    common::ShipMovement& movement = flyer.ship->movement();
    movement.velocity = movement.turning = glm::vec3(0);
    movement.time = static_cast<uint32>(clockMs());
    flyer.waits = false;
    if(flyer.ship->setSpeed(0))
    {
        _changed(flyer.ship, ShipChange_Turn);
    }
    _tellMovement(flyer);
}

void SpaceManager::_standIn(Flyer& flyer, PlayerObject* player, int room, const glm::vec3& place, const glm::quat& rotation)
{
    CellObject* cell = flyer.rooms->cells[std::max(1, std::min(room, static_cast<int>(flyer.rooms->cells.size()))) - 1];
    cell->addObjectSecure(player);
    player->setParentId(cell->getId());
    player->mPosition = place;
    player->mDirection = rotation;
    player->setCurrentSpeed(0);
    _setSeatState(player, common::ShipSeat_None);
}

bool SpaceManager::_leaveSeat(Flyer& flyer, PlayerObject* player)
{
    const uint32 seat = _seatOf(player);
    if(!flyer.rooms || seat == common::ShipSeat_None)
    {
        return false;
    }
    const Plan::Fixture* chair = flyer.rooms->plan->find(fixtureOf(seat));
    _freeSeat(flyer, player);
    _standIn(flyer, player, chair->room, chair->stand, glm::quat(1, 0, 0, 0));
    if(Viewer* viewer = _viewer(player))
    {
        gMessageLib->broadcastContainmentMessage(player->getId(), player->getParentId(), common::ShipSeat_None, player);
        gMessageLib->sendStateUpdate(player);
        gMessageLib->sendDataTransformWithParent0B(player);
        viewer->stepsOffUntil = common::shipTurretWeapon(seat) >= 0 ? clockMs() + kStepsOff : 0;
    }
    LOG(INFO) << "Player " << player->getId() << " gets up from seat " << seat << " of ship " << flyer.ship->getId();
    return true;
}

// The original client puts whoever gets up to where the chair is, after it has been told where he stands. The ladder to the turrets stands on a piece of
// floor of its own, which nobody can walk off: as soon as his client says that he is there he is told again.
void SpaceManager::_stepOff(Viewer& viewer, uint64 now)
{
    if(!viewer.stepsOffUntil)
    {
        return;
    }
    if(viewer.stepsOffUntil < now)
    {
        viewer.stepsOffUntil = 0;
        return;
    }
    Flyer* flyer = _hostOf(viewer.player);
    ShipFixture* ladder = flyer && flyer->rooms ? _fixture(*flyer, common::ShipFixture_Turrets) : nullptr;
    if(ladder && _seatOf(viewer.player) == common::ShipSeat_None && viewer.player->getParentId() == ladder->getParentId()
        && glm::length(glm::vec2(viewer.player->mPosition.x - ladder->mPosition.x, viewer.player->mPosition.z - ladder->mPosition.z)) < kLadder)
    {
        viewer.stepsOffUntil = 0;
        viewer.player->mPosition = flyer->rooms->plan->find(common::ShipFixture_Turrets)->stand;
        gMessageLib->sendDataTransformWithParent0B(viewer.player);
    }
}

bool SpaceManager::handleLeaveStation(Object* object)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Flyer* flyer = _hostOf(player);
    // whoever is on his way out there stays where he is until the ship has come out
    return flyer && !flyer->isAway() && _leaveSeat(*flyer, player);
}

// The chairs of the pilot and at the operations station, a turret. If it can't be, he is told why.
bool SpaceManager::_takeSeat(PlayerObject* player, uint32 seat)
{
    Flyer* flyer = _hostOf(player);
    if(!flyer || !flyer->rooms || flyer->isAway())
    {
        return false;
    }
    auto refuse = [player] (const char* key) { gMessageLib->SendSystemMessage(say(key), player); return false; };
    const int turret = common::shipTurretWeapon(seat);
    ShipFixture* chair = _fixture(*flyer, fixtureOf(seat));
    if(!chair || player->isDead() || player->isIncapacitated())
    {
        return false;
    }
    if(_seatOf(player) != common::ShipSeat_None)
    {
        return refuse("no_action_station");
    }
    if(player->getParentId() != chair->getParentId() || glm::distance(player->mPosition, chair->mPosition) > kReach)
    {
        return refuse("too_far");
    }
    if(player->getCurrentSpeed() > 0.1f && clockMs() - player->getSpeedTime() < kStill)
    {
        return refuse(turret >= 0 ? "no_moving_turret" : seat == common::ShipSeat_Operations ? "no_moving_operations" : "no_moving");
    }
    if(seat == common::ShipSeat_Pilot && !flyer->certificate.empty() && !player->verifyAbility(BString(flyer->certificate.c_str()).getCrc()))
    {
        return refuse("no_ship_certification");
    }
    if(turret >= 0)
    {
        const common::ShipPart* weapon = flyer->ship->body().part(turret);
        if(!weapon || weapon->ordnance)
        {
            return refuse("no_turret");
        }
        if(!weapon->works())
        {
            return refuse("turret_disabled");
        }
    }
    if(flyer->rooms->seats.count(seat))
    {
        if(turret >= 0)
        {
            return refuse("turret_occupied");
        }
        // the client has no words for it
        gMessageLib->SendSystemMessage(L"Somebody is sitting there.", player);
        return false;
    }

    gStateManager.setCurrentPostureState(player, CreaturePosture_Upright);
    _sit(*flyer, player, seat);
    gMessageLib->broadcastContainmentMessage(player->getId(), player->getParentId(), seat, player);
    gMessageLib->sendStateUpdate(player);
    LOG(INFO) << "Player " << player->getId() << " takes seat " << seat << " of ship " << flyer->ship->getId();
    if(seat == common::ShipSeat_Pilot)
    {
        _put(*flyer, flyer->ship->movement().place, flyer->ship->movement().rotation);
    }
    return true;
}

bool SpaceManager::handlePilot(Object* object)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    return player && _takeSeat(player, common::ShipSeat_Pilot);
}

//=============================================================================
//
// The way about
//

bool SpaceManager::mayWalk(PlayerObject* player, uint64 cellId)
{
    Flyer* flyer = _hostOf(player);
    if(!flyer || !flyer->rooms || _seatOf(player) != common::ShipSeat_None)
    {
        return false;
    }
    const auto& cells = flyer->rooms->cells;
    return std::any_of(cells.begin(), cells.end(), [cellId] (CellObject* cell) { return cell->getId() == cellId; });
}

//=============================================================================
//
// Things that somebody has put down, as in a house
//

SpaceManager::Flyer* SpaceManager::_flyerWithRooms(uint64 shipId)
{
    for(auto& flyer : mFlyers)
    {
        if(flyer.second.rooms && flyer.second.ship->getId() == shipId)
        {
            return &flyer.second;
        }
    }
    return nullptr;
}

void SpaceManager::_loadThings(Flyer& flyer)
{
    std::string cells;
    for(CellObject* cell : flyer.rooms->cells) cells += (cells.empty() ? "" : ", ") + std::to_string(cell->getId());
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT 0, id FROM " + g + ".items WHERE parent_id IN (" + cells + ") UNION ALL SELECT 1, id FROM " + g + ".resource_containers WHERE parent_id IN (" + cells + ")",
                               [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            gObjectFactory->requestObject(ObjType_Tangible, row->getInt(1) ? TanGroup_ResourceContainer : TanGroup_Item, 0, this, row->getUInt64(2));
        }
    });
}

void SpaceManager::handleObjectReady(Object* object, DispatchClient* client)
{
    Object* parent = gWorldManager->getObjectById(object->getParentId());
    if(_isLootBox(parent) && shipAround(parent))
    {
        // it was found just now
        gWorldManager->addObject(object, true);
        dynamic_cast<TangibleObject*>(parent)->addObjectSecure(object);
        gContainerManager->createObjectToRegisteredPlayers(parent, object);
        return;
    }
    CellObject* cell = dynamic_cast<CellObject*>(parent);
    if(!cell || !_flyerWithRooms(cell->getParentId()))
    {
        gWorldManager->destroyObject(object);	// the ship is gone again
        return;
    }
    if(_isLootBox(object))
    {
        dynamic_cast<TangibleObject*>(object)->setStatic(true);		// it belongs to the ship
    }
    gWorldManager->addObject(object, true);
    cell->addObjectSecure(object);
    gContainerManager->createObjectToRegisteredPlayers(cell, object);
}

bool SpaceManager::_isLootBox(Object* thing)
{
    const Item* item = dynamic_cast<const Item*>(thing);
    return item && item->getItemType() == kLootBox;
}

void SpaceManager::_showThings(Flyer& flyer, PlayerObject* player)
{
    _forgetThings(flyer, player);
    for(CellObject* cell : flyer.rooms->cells)
    {
        cell->registerWatcher(player);
        player->registerWatcher(cell);
        for(uint64 id : *cell->getObjects())
        {
            Object* thing = gWorldManager->getObjectById(id);
            if(isLoose(thing))
            {
                gSpatialIndexManager->sendCreateObject(thing, player, false);
                gContainerManager->registerPlayerToContainer(thing, player);
            }
        }
    }
}

void SpaceManager::_forgetThings(Flyer& flyer, PlayerObject* player)
{
    if(!flyer.rooms)
    {
        return;
    }
    for(CellObject* cell : flyer.rooms->cells)
    {
        if(!cell->checkRegisteredWatchers(player))
        {
            continue;
        }
        cell->unRegisterWatcher(player);
        player->unRegisterWatcher(cell);
        for(uint64 id : *cell->getObjects())
        {
            Object* thing = gWorldManager->getObjectById(id);
            if(isLoose(thing))
            {
                gContainerManager->forgetContainer(thing, player);
            }
        }
    }
}

uint64 SpaceManager::shipAround(Object* thing)
{
    for(int depth = 0; mInSpace && thing && depth < 16; ++depth)
    {
        if(dynamic_cast<CreatureObject*>(thing))
        {
            return 0;	// what he carries is his, wherever he is
        }
        if(CellObject* cell = dynamic_cast<CellObject*>(thing))
        {
            return _flyerWithRooms(cell->getParentId()) ? cell->getParentId() : 0;
        }
        thing = gWorldManager->getObjectById(thing->getParentId());
    }
    return 0;
}

bool SpaceManager::mayArrange(PlayerObject* player, uint64 shipId)
{
    Flyer* flyer = _hostOf(player);
    return flyer && flyer->rooms && flyer->ship->getId() == shipId && _seatOf(player) == common::ShipSeat_None && (flyer->player == player || _isListed(shipId, "ADMIN", player->getId()));
}

bool SpaceManager::mayMove(PlayerObject* player, Object* thing)
{
    if(!mayArrange(player, shipAround(thing)) || !isLoose(thing) || _isLootBox(thing))
    {
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", mayArrange(player, shipAround(thing)) ? "cant_move_item" : "admin_move_only"), player);
        return false;
    }
    return true;
}

bool SpaceManager::mayPutInto(PlayerObject* player, Object* container, TangibleObject* thing)
{
    auto refuse = [player] (const char* key) { gMessageLib->SendSystemMessage(OutOfBand("container_error_message", key), player); return false; };
    const uint64 shipId = shipAround(container);
    Flyer* flyer = _flyerWithRooms(shipId);
    CellObject* cell = dynamic_cast<CellObject*>(container);
    TangibleObject* chest = dynamic_cast<TangibleObject*>(container);
    if(!flyer || !mayArrange(player, shipId) || dynamic_cast<ShipFixture*>(container) || (cell && cell->getId() != player->getParentId()) || (!cell && !chest))
    {
        return refuse("container08");		// no permission to that container
    }
    if((!dynamic_cast<Item*>(thing) && !dynamic_cast<ResourceContainer*>(thing)) || thing->getStatic())
    {
        return refuse("container28");		// not there
    }
    // what is in it already, unless it only goes from one place in the ship to another
    uint32 count = shipAround(thing) == shipId ? 0 : 1u + thing->getHeadCount();
    for(CellObject* room : flyer->rooms->cells)
    {
        for(uint64 id : *room->getObjects())
        {
            Object* one = gWorldManager->getObjectById(id);
            count += isLoose(one) && !_isLootBox(one) ? 1u + one->getHeadCount() : 0u;
        }
    }
    if(count > kMostThings && !_isLootBox(container))
    {
        return refuse("container03");		// full
    }
    if(!chest)
    {
        return true;
    }
    if(thing->getCapacity() >= chest->getCapacity())
    {
        return refuse("container12");		// too bulky
    }
    return chest->checkCapacity(static_cast<uint8>(std::min<uint32>(255, 1u + thing->getHeadCount())), player);
}

//=============================================================================
//
// What can be done with what stands about
//

void SpaceManager::fixtureMenu(ShipFixture* fixture, PlayerObject* player)
{
    RadialMenuPtr menu = std::make_shared<RadialMenu>();
    Flyer* flyer = _hostOf(player);
    uint8 item = 0;
    auto add = [&menu, &item] (int parent, RadialIdentifier what, const char* text) { menu->addItem(++item, static_cast<uint8>(parent), what, radAction_ObjCallback, text); };
    if(flyer && flyer->rooms && flyer->ship->getId() == fixture->ship() && _seatOf(player) == common::ShipSeat_None)
    {
        switch(fixture->kind())
        {
        case common::ShipFixture_Pilot:
            add(0, radId_itemUse, "@space/space_interaction:pilot_ship");
            break;
        case common::ShipFixture_Operations:
            add(0, radId_itemUse, "@space/space_interaction:shipoperations_falcon");
            break;
        case common::ShipFixture_Turrets:
            add(0, radId_serverMenu1, "@space/space_interaction:turret_upper");
            add(0, radId_serverMenu2, "@space/space_interaction:turret_lower");
            break;
        case common::ShipFixture_Terminal:
            add(0, radId_serverTerminalPermissions, "@player_structure:permissions");
            add(1, radId_serverTerminalPermissionsAdmin, "@player_structure:permission_admin");
            add(1, radId_serverTerminalPermissionsEnter, "@player_structure:permission_enter");
            add(1, radId_serverTerminalPermissionsBanned, "@player_structure:permission_banned");
            break;
        case common::ShipFixture_EscapePod:
            add(0, radId_itemUse, "@space/space_interaction:eject");
            break;
        case common::ShipFixture_LiftUp:
            add(0, radId_elevatorUp, "@elevator_text:up");
            break;
        case common::ShipFixture_LiftDown:
            add(0, radId_elevatorDown, "@elevator_text:down");
            break;
        case common::ShipFixture_Conduit:
            add(0, radId_itemUse, "@space/space_interaction:repair");
            break;
        case common::ShipFixture_Part:
            add(0, radId_itemUse, "@space/space_interaction:repair_single_kit");
            add(0, radId_serverMenu1, "@space/space_interaction:repair_all_kits");
            break;
        default:
            break;
        }
    }
    menu->addItem(++item, 0, radId_examine, radAction_Default);
    fixture->setMenu(menu);
}

void SpaceManager::useFixture(ShipFixture* fixture, PlayerObject* player, uint8 what)
{
    Flyer* flyer = _hostOf(player);
    if(!flyer || !flyer->rooms || flyer->ship->getId() != fixture->ship())
    {
        return;
    }
    switch(fixture->kind())
    {
    case common::ShipFixture_Pilot:
        if(what == radId_itemUse) _takeSeat(player, common::ShipSeat_Pilot);
        return;
    case common::ShipFixture_Operations:
        if(what == radId_itemUse) _takeSeat(player, common::ShipSeat_Operations);
        return;
    case common::ShipFixture_Turrets:
        if(what == radId_serverMenu1) _takeSeat(player, common::ShipSeat_UpperTurret);
        if(what == radId_serverMenu2) _takeSeat(player, common::ShipSeat_LowerTurret);
        return;
    default:
        break;
    }

    const bool near = _seatOf(player) == common::ShipSeat_None && player->getParentId() == fixture->getParentId() && glm::distance(player->mPosition, fixture->mPosition) <= kReach;
    const char* list = what == radId_serverTerminalPermissionsAdmin ? "ADMIN" : what == radId_serverTerminalPermissionsEnter ? "ENTRY" : what == radId_serverTerminalPermissionsBanned ? "BAN" : nullptr;
    const bool lifts = (fixture->kind() == common::ShipFixture_LiftUp && what == radId_elevatorUp) || (fixture->kind() == common::ShipFixture_LiftDown && what == radId_elevatorDown);
    const bool ejects = fixture->kind() == common::ShipFixture_EscapePod && what == radId_itemUse;
    const bool mends = fixture->kind() == common::ShipFixture_Part && (what == radId_itemUse || what == radId_serverMenu1);
    const bool patches = fixture->kind() == common::ShipFixture_Conduit && what == radId_itemUse;
    if(!ejects && !mends && !lifts && !patches && !(list && fixture->kind() == common::ShipFixture_Terminal))
    {
        return;
    }
    if(!near)
    {
        gMessageLib->SendSystemMessage(say("too_far"), player);
        return;
    }
    if(list)
    {
        _showList(flyer->ship, list, player);
        return;
    }
    if(patches)
    {
        _patchConduit(*flyer, fixture, player);
        return;
    }
    if(mends)
    {
        _mendAboard(*flyer, fixture, player, what == radId_serverMenu1);
        return;
    }
    if(lifts)
    {
        gMessageLib->sendPlayClientEffectObjectMessage(what == radId_elevatorUp ? "clienteffect/elevator_rise.cef" : "clienteffect/elevator_descend.cef", "", player);
        player->mPosition = fixture->leadsTo();
        player->setCurrentSpeed(0);
        gMessageLib->sendDataTransformWithParent0B(player);
        return;
    }
    _eject(player);
}

//=============================================================================
//
// Repair kits, at the panel of a part. A charge is a point; a kit without charges is gone. The hull's panel is that of the two armour plates, too.
//
void SpaceManager::_mendAboard(Flyer& flyer, ShipFixture* panel, PlayerObject* player, bool all, TangibleObject* with)
{
    common::ShipBody& body = flyer.ship->body();
    if(flyer.rescueAt || body.destroyed() || !_knowsShips(player))
    {
        return;
    }
    if(panel->slot() == common::ShipSlot_Hull && flyer.rooms->breached)
    {
        _patchHull(flyer, player, with);
        return;
    }
    std::vector<int> slots(1, panel->slot());
    if(panel->slot() == common::ShipSlot_Hull)
    {
        slots.insert(slots.end(), {4, 5});
    }
    if(!_mendWithKits(player, body, slots, all, with))
    {
        return;
    }
    LOG(INFO) << "Player " << player->getId() << " mends slot " << panel->slot() << " of ship " << flyer.ship->getId();
    body.power();
    _changed(flyer.ship, ShipChange_Damage);
    _changed(flyer.ship, ShipChange_Flight);
    _saveShip(flyer.ship);
}

// What is in these slots, with one kit or with as many as it takes; with a certain one if he says so. He is told what became of it, or why nothing did.
bool SpaceManager::_mendWithKits(PlayerObject* player, common::ShipBody& body, const std::vector<int>& slots, bool all, TangibleObject* with)
{
    auto tell = [player] (const OutOfBand& what) { gMessageLib->SendSystemMessage(what, player); };
    Inventory* inventory = player->getInventory();
    if(!inventory)
    {
        return false;
    }
    bool damaged = false, mended = false;
    for(int slot : slots)
    {
        const common::ShipPart* part = slot == common::ShipSlot_Hull ? nullptr : body.part(slot);
        const bool isHull = slot == common::ShipSlot_Hull;
        if(!isHull && !part)
        {
            continue;
        }
        float none = 0;
        float& hits = isHull ? body.hull : body.parts[slot].hits;
        const float mostHits = isHull ? body.maxHull : part->maxHits;
        float& armor = isHull ? none : body.parts[slot].armor;
        const float mostArmor = isHull ? 0 : part->maxArmor;
        if(hits >= mostHits && armor >= mostArmor)
        {
            continue;
        }
        damaged = true;

        const std::string name = isHull ? "" : slotName(slot);
        const auto kits = _kitsFor(player, slot, "", with);
        for(const auto& one : kits)
        {
            float charges = std::get<1>(one);
            TangibleObject* kit = std::get<2>(one);
            const float onHits = common::mendWith(charges, &hits, mostHits);
            const float onArmor = common::mendWith(charges - onHits, &armor, mostArmor);
            charges -= onHits + onArmor;
            const bool isEmpty = charges < 0.5f;
            const std::string ends = isEmpty ? "_destroy_kit" : "";
            auto points = [&] (const std::string& key, float count) {
                tell(OutOfBand("space/space_interaction", key + ends, "", "", "", "", isHull ? "" : "ship_slot_n", name, static_cast<int32>(std::lround(count))));
            };
            if(onHits > 0) points(isHull ? "repaired_x_chassis_damage" : "repaired_x_component_damage", onHits);
            if(onArmor > 0) points("repaired_x_armor_component_damage", onArmor);
            mended = true;
            if(isEmpty)
            {
                gContainerManager->deleteObject(kit, inventory);
            }
            else
            {
                kit->setAttributeIncDB("repaircharges", std::to_string(std::lround(charges)));
            }
            if(!all || (hits >= mostHits && armor >= mostArmor))
            {
                break;
            }
        }
        if(mended && all && hits < mostHits)
        {
            tell(OutOfBand("space/space_interaction", isHull ? "damage_left_chassis" : "damage_left_component", "", "", "", "", isHull ? "" : "ship_slot_n", name, static_cast<int32>(std::lround(mostHits - hits))));
        }
        if(mended && all && armor < mostArmor)
        {
            tell(OutOfBand("space/space_interaction", "damage_left_component_armor", "", "", "", "", "", "", static_cast<int32>(std::lround(mostArmor - armor))));
        }
        if(mended && !all)
        {
            break;
        }
    }
    if(!mended)
    {
        tell(say(damaged ? "no_kits" : "no_damage_to_repair"));
    }
    return mended;
}

// The window of the terminal has a button for it, too: "<ship> <slot>"; for the ship itself the number after the last slot. One kit each time.
bool SpaceManager::handleMend(Object* object, Object* target, Message* message)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    unsigned long long shipId = 0;
    int slot = -1;
    if(!player || mInSpace || sscanf(words.getAnsi(), "%llu %d", &shipId, &slot) != 2 || slot < 0)
    {
        return false;
    }
    slot = std::min(slot, static_cast<int>(common::ShipSlot_Hull));
    ShipDevice* device = _shipToChange(player, target, shipId);
    if(!device || !_mendWithKits(player, device->ship()->body(), {slot}, false))
    {
        return false;
    }
    LOG(INFO) << "Player " << player->getId() << " mends slot " << slot << " of ship " << shipId << " at a terminal";
    device->ship()->body().power();
    gMessageLib->sendShipChange(device->ship(), ShipChange_Damage, player);
    _saveShip(device->ship());
    return true;
}

// A kit is used on what he looks at: a panel or a conduit.
void SpaceManager::useKit(RepairKit* kit, PlayerObject* player)
{
    auto tell = [player] (const char* key) { gMessageLib->SendSystemMessage(say(key), player); };
    Flyer* flyer = mInSpace ? _hostOf(player) : nullptr;
    ShipFixture* fixture = dynamic_cast<ShipFixture*>(player->getTarget());
    if(!flyer || !flyer->rooms || flyer->isAway() || !player->getTarget())
    {
        tell("target_an_access_point");
        return;
    }
    if(!fixture || (fixture->kind() != common::ShipFixture_Part && fixture->kind() != common::ShipFixture_Conduit))
    {
        tell("target_not_access_point");
        return;
    }
    if(_seatOf(player) != common::ShipSeat_None || player->getParentId() != fixture->getParentId() || glm::distance(player->mPosition, fixture->mPosition) > kReach)
    {
        tell("target_too_far");
        return;
    }
    const std::string kind = kit->kind();
    const bool isConduit = fixture->kind() == common::ShipFixture_Conduit;
    const bool hasPlates = !isConduit && fixture->slot() == common::ShipSlot_Hull;
    if(isConduit ? kind != "plasma_conduit" : !common::isKitFor(kind, fixture->slot()) && !(hasPlates && common::isKitFor(kind, common::ShipSlot_ArmorFront)))
    {
        tell("wrong_repair_kit");
        return;
    }
    if(isConduit)
    {
        _patchConduit(*flyer, fixture, player, kit);
        return;
    }
    _mendAboard(*flyer, fixture, player, false, kit);
}

//=============================================================================
//
// The lists: who may write them, and whom the ship doesn't take
//

bool SpaceManager::_isListed(uint64 shipId, const char* list, uint64 player) const
{
    bool is = false;
    const std::string sql = std::string("SELECT 1 FROM ") + mDatabase->galaxy() + ".ship_access WHERE ship_id = " + std::to_string(shipId) + " AND list = '" + list + "' AND character_id = " + std::to_string(player);
    if(DatabaseResult* result = mDatabase->executePrepared(sql, {}))
    {
        is = result->getResultSet() && result->getResultSet()->next();
        mDatabase->destroyResult(result);
    }
    return is;
}

void SpaceManager::_showList(ShipObject* ship, const std::string& list, PlayerObject* player)
{
    if(player != ship->pilot() && !_isListed(ship->getId(), "ADMIN", player->getId()))
    {
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", "not_admin"), player);
        return;
    }
    const std::string g = mDatabase->galaxy();
    const uint64 playerId = player->getId();
    std::string owner;
    if(list != "BAN")
    {
        owner = ship->pilot()->getFirstName().getAnsi();
    }
    mDatabase->executeAsyncSql("SELECT c.firstname FROM " + g + ".ship_access a INNER JOIN " + g + ".characters c ON c.id = a.character_id WHERE a.ship_id = " + std::to_string(ship->getId())
                               + " AND a.list = '" + list + "' ORDER BY c.firstname", [playerId, list, owner] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        std::vector<std::string> names;
        if(!owner.empty())
        {
            names.push_back(owner);
        }
        while(row && row->next())
        {
            names.push_back(row->getString(1).c_str());
        }
        if(PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId)))
        {
            gMessageLib->sendPermissionList(names, list, player);
        }
    });
}

void SpaceManager::modifyList(PlayerObject* player, const std::string& name, const std::string& list, const std::string& action)
{
    Flyer* flyer = _hostOf(player);
    auto tell = [player] (const OutOfBand& what) { gMessageLib->SendSystemMessage(what, player); };
    if(!flyer || !flyer->rooms)
    {
        return tell(OutOfBand("player_structure", "command_no_building"));
    }
    if(list != "ADMIN" && list != "ENTRY" && list != "BAN")
    {
        return tell(OutOfBand("player_structure", "ships_no_permission_list"));
    }
    const uint64 ship = flyer->ship->getId();
    if(player != flyer->player && !_isListed(ship, "ADMIN", player->getId()))
    {
        return tell(OutOfBand("player_structure", "not_admin"));
    }

    const std::string g = mDatabase->galaxy();
    uint64 id = 0;
    std::string written;
    if(DatabaseResult* result = mDatabase->executePrepared("SELECT id, firstname FROM " + g + ".characters WHERE firstname = '" + mDatabase->escapeString(name) + "' AND archived = 0", {}))
    {
        if(result->getResultSet() && result->getResultSet()->next())
        {
            id = result->getResultSet()->getUInt64(1);
            written = result->getResultSet()->getString(2).c_str();
        }
        mDatabase->destroyResult(result);
    }
    if(!id)
    {
        return tell(sayName("modify_list_invalid_player", name));
    }
    if(id == flyer->player->getId())
    {
        return tell(OutOfBand("player_structure", "cannot_remove_owner"));
    }
    const std::string of = " WHERE ship_id = " + std::to_string(ship) + " AND character_id = " + std::to_string(id);
    if(action == "add")
    {
        if(list != "BAN" && _isListed(ship, "BAN", id))
        {
            return tell(sayName("cannot_add_banned", written));
        }
        if(list == "BAN")
        {
            mDatabase->destroyResult(mDatabase->executeSynchSql("%s", ("DELETE FROM " + g + ".ship_access" + of).c_str()));
        }
        mDatabase->destroyResult(mDatabase->executeSynchSql("%s", ("REPLACE INTO " + g + ".ship_access (ship_id, list, character_id) VALUES (" + std::to_string(ship) + ", '" + list + "', "
                                                                    + std::to_string(id) + ")").c_str()));
        tell(sayName("player_added", written));
        auto guest = mGuests.find(id);
        if(list == "BAN" && guest != mGuests.end() && guest->second.host == flyer->player->getId())
        {
            // off with him, by the pod
            _eject(guest->second.player);
        }
        return;
    }
    if(action == "remove")
    {
        if(id == player->getId())
        {
            return tell(OutOfBand("player_structure", "cannot_remove_self"));
        }
        mDatabase->destroyResult(mDatabase->executeSynchSql("%s", ("DELETE FROM " + g + ".ship_access" + of + " AND list = '" + list + "'").c_str()));
        tell(sayName("player_removed", written));
    }
}

//=============================================================================
//
// Coming along
//

bool SpaceManager::handleInvitation(PlayerObject* player, uint32 opcode, Message* message)
{
    if(opcode != opShipInvite && opcode != opShipInviteAnswer)
    {
        return false;
    }
    message->getUint32();	// ticks
    const uint64 otherId = message->getUint64();
    PlayerObject* other = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(otherId));
    if(mInSpace || !other || other == player || !other->isConnected() || !player->getGroupId() || player->getGroupId() != other->getGroupId())
    {
        return true;
    }
    if(opcode == opShipInvite)
    {
        mInvitations[{player->getId(), otherId}] = false;
        gMessageLib->sendShipInvitation(opShipInvited, player->getId(), false, other);
        return true;
    }
    const bool yes = message->getUint8() != 0;
    auto invitation = mInvitations.find({otherId, player->getId()});
    if(invitation != mInvitations.end())
    {
        invitation->second = yes;
        gMessageLib->sendShipInvitation(opShipInviteAnswered, player->getId(), yes, other);
    }
    return true;
}

bool SpaceManager::_isBusy(PlayerObject* player) const
{
    return (player->getCraftingSession() && !player->getCraftingSession()->isFinished()) || player->getTrade()->isWaiting() || gEntertainerManager->isPayingImageDesign(player->getId());
}

// Those of whom he has named, that come: "launchIntoSpace <device> <how many> <id> ...".
std::vector<uint64> SpaceManager::_whoComes(PlayerObject* player, Object* terminal, const ShipObject* itsShip, const std::vector<uint64>& named)
{
    std::vector<uint64> come;
    const uint64 ship = itsShip->getId();
    const size_t room = _guestRoom(itsShip);
    for(uint64 id : named)
    {
        PlayerObject* member = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
        auto invitation = mInvitations.find({player->getId(), id});
        const bool agreed = invitation != mInvitations.end() && invitation->second;
        if(member == player || std::count(come.begin(), come.end(), id))
        {
            continue;
        }
        if(come.size() >= room || !member || !agreed || !member->isConnected() || !player->getGroupId() || member->getGroupId() != player->getGroupId() || member->isDead() || member->isIncapacitated()
            || glm::distance(member->getWorldPosition(), terminal->getWorldPosition()) > kComesAlong || member->states.checkState(CreatureState_Combat) || _isBusy(member) || _isListed(ship, "BAN", id))
        {
            const std::string name = member ? member->getFirstName().getAnsi() : "One of your group";
            gMessageLib->SendSystemMessage(std::wstring(name.begin(), name.end()) + L" can't come along now.", player);
            continue;
        }
        come.push_back(id);
    }
    return come;
}

// A guest goes with the ship to where it goes, or home: 'ship' is none then. For the database he is at the starport in any case.
void SpaceManager::_takeAlong(PlayerObject* guest, uint32 zone, uint32 planet, const std::string& port, uint64 ship)
{
    const uint64 id = guest->getId();
    gTradeManager->abortTrade(guest);
    gEntertainerManager->leaveImageDesign(guest, true);
    if(guest->getCraftingSession())
    {
        gCraftingSessionFactory->destroySession(guest->getCraftingSession());
        guest->setCraftingSession(nullptr);
    }
    gStateManager.setCurrentPostureState(guest, CreaturePosture_Upright);

    const std::string g = mDatabase->galaxy();
    const TravelPoint* point = gTravelMapHandler->starport(planet, port);
    const glm::vec3 place = point ? glm::vec3(point->spawnX, point->spawnY, point->spawnZ) : glm::vec3(0);
    gWorldManager->savePlayerSync(guest->getAccountId(), false);
    mDatabase->destroyResult(mDatabase->executeSynchSql("%s", (ship ? "REPLACE INTO " + g + ".ship_passengers (character_id, ship_id) VALUES (" + std::to_string(id) + ", " + std::to_string(ship) + ")"
                                                                    : "DELETE FROM " + g + ".ship_passengers WHERE character_id = " + std::to_string(id)).c_str()));
    mDatabase->destroyResult(mDatabase->executeSynchSql("UPDATE %s.characters SET parent_id = 0, x = %f, y = %f, z = %f, planet_id = %u WHERE id = %" PRIu64,
                              g.c_str(), place.x + (gRandom->getRand() % 5 - 2), place.y, place.z + (gRandom->getRand() % 5 - 2), planet, id));
    LOG(INFO) << "Player " << id << (ship ? " comes along with ship " + std::to_string(ship) : std::string(" goes home")) << ": to zone " << zone;
    gMessageLib->sendClusterZoneTransferCharacter(guest, zone);
    guest->setConnectionState(PlayerConnState_LinkDead);
    gWorldManager->destroyObject(guest);
}

// He has come before the ship he is a guest of; or it doesn't come at all.
void SpaceManager::_waiting(uint64 now)
{
    std::vector<std::pair<std::function<void (bool)>, bool>> ready;
    for(auto it = mWaiting.begin(); it != mWaiting.end();)
    {
        uint64 host = 0;
        for(const auto& flyer : mFlyers)
        {
            if(flyer.second.ship->getId() == it->second.ship && _guestsOf(flyer.first).size() < _guestRoom(flyer.second.ship))
            {
                host = flyer.first;
            }
        }
        if(!host && now < it->second.until)
        {
            ++it;
            continue;
        }
        if(host)
        {
            mBoarding[it->first] = host;
        }
        ready.push_back({it->second.done, host != 0});
        it = mWaiting.erase(it);
    }
    for(auto& one : ready)
    {
        one.first(one.second);
    }
}

void SpaceManager::turnAway(PlayerObject* player)
{
    uint32 zone = mZoneId;
    if(DatabaseResult* result = mDatabase->executePrepared(std::string("SELECT planet_id FROM ") + mDatabase->galaxy() + ".characters WHERE id = " + std::to_string(player->getId()), {}))
    {
        if(result->getResultSet() && result->getResultSet()->next())
        {
            zone = result->getResultSet()->getUInt(1);
        }
        mDatabase->destroyResult(result);
    }
    if(zone == mZoneId)
    {
        LOG(ERR) << "Player " << player->getId() << " has no ship in this space, and can't be let in";
        return;
    }
    LOG(WARNING) << "Player " << player->getId() << " has no ship in this space, and goes back to zone " << zone;
    player->setParentId(0);
    gWorldManager->addObject(player);
    gSpatialIndexManager->createInWorld(player);
    gMessageLib->sendClusterZoneTransferCharacter(player, zone);
    player->setConnectionState(PlayerConnState_LinkDead);
    gWorldManager->destroyObject(player);
}
