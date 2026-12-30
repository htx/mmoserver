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

#include "SpaceManager.h"

#include <algorithm>
#include <cmath>

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "CellObject.h"
#include "ContainerManager.h"
#include "CreatureEnums.h"
#include "Datapad.h"
#include "Inventory.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "ShipObject.h"
#include "ShipRooms.h"
#include "SpatialIndexManager.h"
#include "Trade.h"
#include "TravelMapHandler.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

using common::OutOfBand;
using common::ShipMovement;

namespace {

// How far away somebody still sees a ship, and how far it has to go until he doesn't any more. Stations are seen everywhere.
const float kSeen = 4000.0f, kUnseen = 4400.0f;
// So long after a jump who is told of a ship is told how it came.
const uint64 kComesOut = 3000;
const uint64 kLookEvery = 1000;
// How often it is written down where everybody is.
const uint64 kSaveEvery = 15000;

// Who says he is further on than his engine could have brought him is put back: so much more than its
// best is taken for the network's fault.
const float kTooFast = 1.7f, kTooFar = 80.0f;
// So long a ship is still faster than its engine makes it after its booster has gone out.
const uint64 kBoosterFades = 10000;
// Clients of the time begin so far behind the place they come out at.
const float kArrival = SpaceManager::kBehind + 100;
// A guest waits so long for the ship he is in: the zones load both of them at the same time.
const uint64 kWaitsForHost = 40000;

// What station n says: conversation 2700 + n (tools/reference/space_talks_sql.py), data/script/space/stations.cs.
const uint32 kStationTalk = 2700;

// How near one has to be to a starship terminal.
const float kTerminalReach = 12.0f;

// What a chassis dealer pays for a part that was found, for each level ("Chassis Dealer", SWG wiki).
const int kPartPrice = 1000;

OutOfBand say(const char* key) { return OutOfBand("space/space_interaction", key); }

uint32 clockNow() { return static_cast<uint32>(Anh_Utils::Clock::getSingleton()->getLocalTime()); }

}  // namespace

//=============================================================================

SpaceManager* SpaceManager::mSingleton = nullptr;

SpaceManager::SpaceManager(Database* database)
    : mDatabase(database)
{
}

SpaceManager::~SpaceManager()
{
}

bool SpaceManager::isSpaceZone(const std::string& zoneName)
{
    return zoneName.compare(0, 6, "space_") == 0;
}

void SpaceManager::Init(Database* database, MessageDispatch* dispatch, uint32 zoneId, const std::string& zoneName)
{
    if(mSingleton)
    {
        return;
    }
    mSingleton = new SpaceManager(database);
    mSingleton->mZoneId = zoneId;
    mSingleton->mInSpace = isSpaceZone(zoneName);
    mSingleton->_loadStations();
    mSingleton->_loadComponents();
    mSingleton->_loadOrdnance();
    mSingleton->_loadPlans();
    if(mSingleton->mInSpace)
    {
        mSingleton->_loadHaunts();
        mSingleton->_loadPoints();
        mSingleton->_loadNebulas();
        mSingleton->_loadAsteroids();
        dispatch->RegisterMessageCallback(opCreateProjectileMessage, std::bind(&SpaceManager::_processBolt, mSingleton, std::placeholders::_1, std::placeholders::_2));
        dispatch->RegisterMessageCallback(opShipUpdateTransformMessage, std::bind(&SpaceManager::_processMovement, mSingleton, std::placeholders::_1, std::placeholders::_2));
    }
}

//=============================================================================

// What fits where: the client's (migration 280).
void SpaceManager::_loadComponents()
{
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT name, model, fits, level, ordnance FROM " + g + ".ship_components WHERE model <> ''", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            Component component;
            component.name = row->getString("name").c_str();
            component.fits = row->getString("fits").c_str();
            component.level = row->getInt("level");
            component.ordnance = row->getInt("ordnance");
            mComponents[row->getString("model").c_str()] = component;
        }
        if(mComponents.empty())
        {
            LOG(WARNING) << "No parts of ships (migration 286)";
        }
    });
    mDatabase->executeAsyncSql("SELECT b.model, b.fee, k.certificate FROM " + g + ".ship_blueprints b INNER JOIN " + g + ".ship_kits k ON k.kit = b.kit", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            Blueprint& blueprint = mBlueprints[row->getString("model").c_str()];
            blueprint.fee = row->getInt("fee");
            blueprint.certificate = row->getString("certificate").c_str();
        }
    });
    mDatabase->executeAsyncSql("SELECT chassis, slot, fits FROM " + g + ".ship_chassis_slots", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mPlaces[{row->getString("chassis").c_str(), row->getInt("slot")}] = row->getString("fits").c_str();
        }
    });
}

namespace {

std::string shownName(Object* thing)
{
    TangibleObject* tangible = dynamic_cast<TangibleObject*>(thing);
    BString own = tangible ? tangible->getCustomName() : BString();
    own.convert(BSTRType_ANSI);
    if(own.getLength())
    {
        return own.getAnsi();
    }
    return tangible ? std::string("@") + tangible->getNameFile().getAnsi() + ":" + tangible->getName().getAnsi() : "";
}

}  // namespace

std::vector<SpaceManager::Goods> SpaceManager::blueprintsOf(PlayerObject* player) const
{
    std::vector<Goods> goods;
    Inventory* inventory = player->getInventory();
    for(uint64 id : inventory ? *inventory->getObjects() : ObjectIDList())
    {
        Object* thing = gWorldManager->getObjectById(id);
        auto it = thing ? mBlueprints.find(thing->getModelString().getAnsi()) : mBlueprints.end();
        if(it != mBlueprints.end() && !player->getTrade()->isOffered(thing))
        {
            goods.push_back({id, shownName(thing), it->second.fee, player->verifyAbility(BString(it->second.certificate.c_str()).getCrc())});
        }
    }
    return goods;
}

std::vector<SpaceManager::Goods> SpaceManager::foundPartsOf(PlayerObject* player) const
{
    std::vector<Goods> goods;
    Inventory* inventory = player->getInventory();
    for(uint64 id : inventory ? *inventory->getObjects() : ObjectIDList())
    {
        Object* thing = gWorldManager->getObjectById(id);
        const Component* component = componentOf(thing);
        if(component && component->level && thing->hasInternalAttribute("looted") && !player->getTrade()->isOffered(thing))
        {
            goods.push_back({id, shownName(thing), component->level * kPartPrice, true});
        }
    }
    return goods;
}

bool SpaceManager::buildShip(PlayerObject* player, uint64 blueprint)
{
    Inventory* inventory = player->getInventory();
    Object* thing = gWorldManager->getObjectById(blueprint);
    if(mInSpace || !inventory || !thing || thing->getParentId() != inventory->getId() || !mBlueprints.count(thing->getModelString().getAnsi()) || player->getTrade()->isOffered(thing))
    {
        return false;
    }
    const TravelPoint* port = gTravelMapHandler->nearestStarport(mZoneId, player->getWorldPosition());
    const uint64 ship = _askParts("sf_ShipFromBlueprint(" + std::to_string(player->getId()) + ", " + std::to_string(blueprint) + ", " + std::to_string(inventory->getId()) + ", "
                                  + std::to_string(mZoneId) + ", '" + mDatabase->escapeString(port ? port->descriptor : "") + "')");
    LOG(INFO) << "Ship " << ship << " from blueprints " << blueprint << " for player " << player->getId();
    if(!ship)
    {
        return false;
    }
    gContainerManager->removeObject(thing, inventory);
    gWorldManager->destroyObject(thing);
    loadShips(player);
    return true;
}

const SpaceManager::Component* SpaceManager::componentOf(Object* thing) const
{
    auto it = thing ? mComponents.find(thing->getModelString().getAnsi()) : mComponents.end();
    return it == mComponents.end() ? nullptr : &it->second;
}

//=============================================================================

void SpaceManager::_loadStations()
{
    std::stringstream sql;
    sql << "SELECT id, zone, lands_on, name_key, model, x, y, z, arrive_x, arrive_y, arrive_z, radius, conversation FROM " << mDatabase->galaxy() << ".space_stations WHERE "
        << (mInSpace ? "zone = " : "lands_on = ") << mZoneId << " ORDER BY id";
    mDatabase->executeAsyncSql(sql, [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            auto number = [&row] (int column) { return static_cast<float>(row->getDouble(column)); };
            std::unique_ptr<Station> station(new Station());
            station->id			= row->getUInt(1);
            station->planet		= mInSpace ? row->getUInt(3) : row->getUInt(2);
            station->name		= row->getString(4).c_str();
            station->model		= row->getString(5).c_str();
            station->place		= glm::vec3(number(6), number(7), number(8));
            station->arrival	= glm::vec3(number(9), number(10), number(11));
            station->radius		= number(12);
            if(mInSpace)
            {
                ShipObject* ship = new ShipObject();
                ship->setId(gWorldManager->getRandomNpId());
                ship->setModelString(station->model.c_str());
                ship->setNameKey("space/space_mobile_type", station->name);
                ship->setRadius(station->radius);
                ship->body().hull = ship->body().maxHull = 100000;
                ship->setNumber(_newNumber());
                ship->mPosition = ship->movement().place = station->place;
                const uint32 talk = row->getUInt(13);
                ship->setConversation(talk ? talk : kStationTalk + station->id);
                station->ship = ship;
                gWorldManager->addObject(ship, true);
            }
            mStations.push_back(std::move(station));
        }
        LOG(INFO) << "Loaded " << mStations.size() << " space stations";
    });
}

SpaceManager::Station* SpaceManager::stationById(uint64 objectId)
{
    for(auto& station : mStations)
    {
        if(station->ship && station->ship->getId() == objectId)
        {
            return station.get();
        }
    }
    return nullptr;
}

//=============================================================================
//
// On a planet
//

std::string SpaceManager::_shipQuery(const std::string& where) const
{
    const std::string g = mDatabase->galaxy();
    return "SELECT s.id, s.name AS custom_name, s.planet, s.port, IFNULL(s.flies, 0) AS flies, s.hull, IFNULL(s.max_hull, k.hull) AS max_hull, IFNULL(s.max_mass, k.max_mass) AS max_mass,"
           " k.chassis, k.model, k.device_model, k.device_name, k.name_file, k.name_key, k.radius, k.certificate, k.starter, k.hyperdrive, k.missions, s.exit_x, s.exit_y, s.exit_z, s.exit_front, s.exit_back, s.exit_capacitor, s.exit_turn_w, s.exit_turn_x, s.exit_turn_y, s.exit_turn_z, s.exit_booster, s.exit_wings, s.exit_behind, s.declared, k.speed_share, k.turn_share, k.gain, k.brake, k.yaw_gain, k.pitch_gain,"
           " k.roll_gain, k.wing_speed, s.droid, p.*, cs.hit_weight, cs.targetable, c.ordnance, c.projectile, c.reach, c.speed AS bolt_speed"
           " FROM " + g + ".ships s JOIN " + g + ".ship_kits k ON k.kit = s.kit"
           " LEFT JOIN " + g + ".ship_parts p ON p.ship_id = s.id"
           " LEFT JOIN " + g + ".ship_chassis_slots cs ON cs.chassis = k.chassis AND cs.slot = p.slot"
           " LEFT JOIN " + g + ".ship_components c ON c.name = p.component"
           " WHERE " + where + " ORDER BY s.id, p.slot";
}

void SpaceManager::loadShips(PlayerObject* player, bool comesBack)
{
    const uint64 playerId = player->getId();
    mDatabase->executeAsyncSql(_shipQuery("s.owner = " + std::to_string(playerId)), [this, playerId, comesBack] (DatabaseResult* result) {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        Datapad* datapad = player ? player->getDataPad() : nullptr;
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        mGiving.erase(playerId);
        if(!datapad || !row)
        {
            return;
        }

        // who only comes back to a character that is still here has his datapad, but not what is in it
        if(comesBack)
        {
            for(IntangibleObject* data : *datapad->getData())
            {
                if(ShipDevice* device = dynamic_cast<ShipDevice*>(data))
                {
                    showDevice(player, device);
                }
            }
        }

        std::map<uint64, ShipDevice*> added;
        while(row->next())
        {
            const uint64 id = row->getUInt64("id");
            ShipDevice*& device = added[id];
            if(!device)
            {
                if(gWorldManager->getObjectById(id + 1))
                {
                    continue;	// he only came back: below
                }
                // The one he flies isn't in the datapad.
                const bool flies = row->getInt("flies") != 0;
                std::unique_ptr<ShipObject> ship;
                if(!flies)
                {
                    ship.reset(new ShipObject());
                    ship->setId(id);
                    ship->setCustomName(row->getString("custom_name").c_str());
                }
                device = new ShipDevice(id + 1, std::move(ship));
                device->setParentId(datapad->getId());
                device->setModelString(row->getString("device_model").c_str());
                device->setNameFile("space_item_n");
                device->setName(row->getString("device_name").c_str());
                if(row->getInt("starter"))
                {
                    device->setDetailFile("space_item_d");
                    device->setDetail("newbie_ship");
                }
                device->setCertificate(row->getString("certificate").c_str());
                device->park(row->getUInt("planet"), row->getString("port").c_str());
            }
            if(device->ship())
            {
                device->ship()->addRow(row.get());
            }
        }

        for(auto& one : added)
        {
            ShipDevice* device = one.second;
            if(!device)
            {
                continue;
            }
            if(!datapad->addData(device))
            {
                LOG(WARNING) << "No room in the datapad of " << playerId << " for ship " << one.first;
                delete device;
                continue;
            }
            gWorldManager->addObject(device, true);
            showDevice(player, device);
        }
    });
}

void SpaceManager::showDevice(PlayerObject* player, ShipDevice* device)
{
    gMessageLib->sendCreateInTangible(device, device->getParentId(), player);
    if(device->ship())
    {
        // in the only place it has
        gMessageLib->sendCreateShip(device->ship(), device->getId(), 4, player, true);
    }
}

bool SpaceManager::hasShips(PlayerObject* player) const
{
    Datapad* datapad = player->getDataPad();
    return datapad && std::any_of(datapad->getData()->begin(), datapad->getData()->end(), [] (IntangibleObject* data) { return dynamic_cast<ShipDevice*>(data) != nullptr; });
}

int SpaceManager::countShips(PlayerObject* player) const
{
    Datapad* datapad = player->getDataPad();
    return !datapad ? 0 : static_cast<int>(std::count_if(datapad->getData()->begin(), datapad->getData()->end(), [] (IntangibleObject* data) { return dynamic_cast<ShipDevice*>(data) != nullptr; }));
}

void SpaceManager::giveShip(PlayerObject* player, const std::string& kit, std::function<void (bool)> done, bool ready)
{
    if(ready && !player->getInventory())
    {
        return;
    }
    if(!mGiving.insert(player->getId()).second)
    {
        return;	// one is on its way to him
    }
    const TravelPoint* port = gTravelMapHandler->nearestStarport(mZoneId, player->getWorldPosition());
    std::stringstream sql;
    sql << "SELECT " << mDatabase->galaxy() << (ready ? ".sf_ShipReady(" : ".sf_ShipCreate(") << player->getId() << ", '" << mDatabase->escapeString(kit) << "', " << mZoneId << ", '"
        << mDatabase->escapeString(port ? port->descriptor : "") << "'";
    if(ready)
    {
        sql << ", " << player->getInventory()->getId();
    }
    sql << ")";
    const uint64 playerId = player->getId();
    mDatabase->executeAsyncSql(sql, [this, playerId, kit, done] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        const uint64 ship = row && row->next() ? row->getUInt64(1) : 0;
        LOG(INFO) << "Ship " << ship << " (" << kit << ") for player " << playerId;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if(player && ship)
        {
            loadShips(player);
        }
        else
        {
            mGiving.erase(playerId);
        }
        if(done)
        {
            done(ship != 0);
        }
    });
}

//=============================================================================

void SpaceManager::tellPlaces(PlayerObject* player, Object* terminal)
{
    if(!player->isConnected() || !dynamic_cast<SpaceTerminal*>(terminal))
    {
        return;
    }
    // Its Travel button asks for the places of the planets: a ship's, not those of the ticket terminal he used before.
    player->setTravelPoint(nullptr);

    const TravelPoint* here = gTravelMapHandler->nearestStarport(mZoneId, terminal->getWorldPosition());
    std::vector<std::pair<uint64, std::string>> places;
    for(IntangibleObject* data : *player->getDataPad()->getData())
    {
        ShipDevice* device = dynamic_cast<ShipDevice*>(data);
        if(device && device->ship())
        {
            places.push_back({device->ship()->getId(), device->port()});
        }
    }
    gMessageLib->sendShipPlaces(terminal->getId(), here ? here->descriptor : "", places, player);
}

// Near enough, and able to. If not, he is told why.
bool SpaceManager::_canUse(PlayerObject* player, SpaceTerminal* terminal) const
{
    if(!terminal || glm::distance(terminal->getWorldPosition(), player->getWorldPosition()) > kTerminalReach)
    {
        gMessageLib->SendSystemMessage(OutOfBand("error_message", "target_out_of_range"), player);
        return false;
    }
    const char* key = player->isDead() ? "no_use_terminal_dead" : player->isIncapacitated() ? "no_use_terminal_incapacitated"
        : player->states.checkState(CreatureState_Combat) ? "no_use_terminal_combat" : nullptr;
    if(key)
    {
        gMessageLib->SendSystemMessage(say(key), player);
    }
    return !key;
}

//=============================================================================

// The parts of a ship are changed at a terminal of the starport where it stands: "<ship> <slot> <part>", "<ship> <slot>". The client's window
// does this only for who may; the texts are the window's.
//
// Null: he may not, and has been told why.
ShipDevice* SpaceManager::_shipToChange(PlayerObject* player, Object* target, uint64 shipId) const
{
    auto refuse = [player] (const char* file, const char* key) -> ShipDevice* { gMessageLib->SendSystemMessage(OutOfBand(file, key), player); return nullptr; };

    SpaceTerminal* terminal = dynamic_cast<SpaceTerminal*>(target);
    if(!_canUse(player, terminal))
    {
        return nullptr;
    }
    Datapad* datapad = player->getDataPad();
    ShipDevice* device = datapad ? dynamic_cast<ShipDevice*>(datapad->getDataById(shipId + 1)) : nullptr;
    if(!device || !device->ship())
    {
        return refuse("space/space_interaction", "no_ship");
    }
    if(device->ship()->isStarter())
    {
        return refuse("ui_shipcomponents", "err_cannot_open_newbie_ship");
    }
    if(!device->certificate().empty() && !player->verifyAbility(BString(device->certificate().c_str()).getCrc()))
    {
        return refuse("ui_shipcomponents", "err_cannot_open_ship_not_certified");
    }
    const TravelPoint* here = gTravelMapHandler->nearestStarport(mZoneId, terminal->getWorldPosition());
    if(device->planet() != mZoneId || !here || device->port() != here->descriptor)
    {
        return refuse("space/space_interaction", "wrong_parking_location");
    }
    return device;
}

// The database does both halves of it, the ship's and the thing's, or neither. It is waited for: until then nothing may happen to the thing.
uint64 SpaceManager::_askParts(const std::string& call) const
{
    uint64 answer = 0;
    if(DatabaseResult* result = mDatabase->executePrepared("SET STATEMENT innodb_lock_wait_timeout = 2, lock_wait_timeout = 2 FOR SELECT " + std::string(mDatabase->galaxy()) + "." + call, {}))
    {
        if(result->getResultSet() && result->getResultSet()->next())
        {
            answer = result->getResultSet()->getUInt64(1);
        }
        mDatabase->destroyResult(result);
    }
    return answer;
}

// The ship is again as the database has it.
void SpaceManager::_partChanged(PlayerObject* player, ShipObject* ship, int slot)
{
    if(DatabaseResult* result = mDatabase->executePrepared(_shipQuery("s.id = " + std::to_string(ship->getId())), {}))
    {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        ship->clear();
        while(row && row->next())
        {
            ship->addRow(row.get());
        }
        mDatabase->destroyResult(result);
    }
    gMessageLib->sendShipPart(ship, slot, player);
}

bool SpaceManager::handleInstall(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    unsigned long long shipId = 0, thingId = 0;
    int slot = -1;
    if(!player || mInSpace || sscanf(words.getAnsi(), "%llu %d %llu", &shipId, &slot, &thingId) != 3)
    {
        return false;
    }
    ShipDevice* device = _shipToChange(player, target, shipId);
    if(!device)
    {
        return false;
    }
    ShipObject* ship = device->ship();

    Inventory* inventory = player->getInventory();
    TangibleObject* thing = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(thingId));
    const Component* component = componentOf(thing);
    if(!inventory || !component || thing->getParentId() != inventory->getId() || player->getTrade()->isOffered(thing))
    {
        gMessageLib->SendSystemMessage(L"That has to be in your inventory.", player);
        return false;
    }
    auto place = mPlaces.find({ship->chassis(), slot});
    if(place == mPlaces.end() || !common::shipPartFits(place->second, component->fits))
    {
        gMessageLib->SendSystemMessage(L"That doesn't fit there.", player);
        return false;
    }
    if(ship->body().part(slot))
    {
        gMessageLib->SendSystemMessage(L"There is something in that place already.", player);
        return false;
    }
    if(component->level && !player->verifyAbility(BString(("cert_ordnance_level" + (component->level == 10 ? std::string("ten") : std::to_string(component->level))).c_str()).getCrc()))
    {
        gMessageLib->SendSystemMessage(OutOfBand("ui_shipcomponents", "err_component_not_certified"), player);
        return false;
    }
    const float mass = thing->hasAttribute("mass") ? static_cast<float>(atof(thing->getAttribute<std::string>("mass").c_str())) : 0;
    if(ship->body().mass() + mass > ship->body().maxMass)
    {
        gMessageLib->SendSystemMessage(OutOfBand("ui_shipcomponents", "err_too_heavy"), player);
        return false;
    }

    if(!_askParts("sf_ShipPartInstall(" + std::to_string(shipId) + ", " + std::to_string(slot) + ", " + std::to_string(thingId) + ", " + std::to_string(inventory->getId()) + ")"))
    {
        LOG(ERR) << "Player " << player->getId() << " couldn't put " << thingId << " into slot " << slot << " of ship " << shipId;
        gMessageLib->SendSystemMessage(L"Nothing has been changed. Please try again later.", player);
        return false;
    }
    LOG(INFO) << "Player " << player->getId() << " puts " << component->name << " (" << thingId << ") into slot " << slot << " of ship " << shipId;
    gContainerManager->removeObject(thing, inventory);
    gWorldManager->destroyObject(thing);
    _partChanged(player, ship, slot);
    return true;
}

bool SpaceManager::handleUninstall(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    unsigned long long shipId = 0;
    int slot = -1;
    if(!player || mInSpace || sscanf(words.getAnsi(), "%llu %d", &shipId, &slot) != 2)
    {
        return false;
    }
    ShipDevice* device = _shipToChange(player, target, shipId);
    Inventory* inventory = player->getInventory();
    if(!device || !inventory || !device->ship()->body().part(slot) || !inventory->checkCapacity(1, player))
    {
        return false;
    }
    const uint64 thing = _askParts("sf_ShipPartUninstall(" + std::to_string(shipId) + ", " + std::to_string(slot) + ", " + std::to_string(inventory->getId()) + ")");
    if(!thing)
    {
        LOG(ERR) << "Player " << player->getId() << " couldn't take out what is in slot " << slot << " of ship " << shipId;
        gMessageLib->SendSystemMessage(L"Nothing has been changed. Please try again later.", player);
        return false;
    }
    LOG(INFO) << "Player " << player->getId() << " takes " << thing << " out of slot " << slot << " of ship " << shipId;
    gObjectFactory->createIteminInventory(inventory, thing, TanGroup_Item);
    _partChanged(player, device->ship(), slot);
    return true;
}

//=============================================================================

// To a starport of this planet or another one, without flying there oneself: "tatooine", "Mos_Espa_Starport".
bool SpaceManager::_travel(PlayerObject* player, ShipDevice* device, const std::string& planetName, std::string place)
{
    std::replace(place.begin(), place.end(), '_', ' ');
    const int32 planet = gWorldManager->getPlanetIdByName(planetName.c_str());
    const TravelPoint* port = planet >= 0 ? gTravelMapHandler->starport(planet, place) : nullptr;
    if(!port)
    {
        LOG(WARNING) << "Player " << player->getId() << " wants to travel to " << planetName << ", " << place << ": there is no such starport";
        gMessageLib->SendSystemMessage(L"No ship can land there.", player);
        return false;
    }
    if(static_cast<uint32>(planet) == mZoneId)
    {
        mDatabase->executeAsyncSql(std::string("UPDATE ") + mDatabase->galaxy() + ".ships SET port = '" + mDatabase->escapeString(port->descriptor) + "' WHERE id = " + std::to_string(device->ship()->getId()));
        device->park(mZoneId, port->descriptor);
        LOG(INFO) << "Player " << player->getId() << " travels to " << place << " with ship " << device->ship()->getId();
        player->updatePosition(0, glm::vec3(port->spawnX, port->spawnY, port->spawnZ));
        return true;
    }
    mTravelling[player->getId()] = Journey{device->ship()->getId(), static_cast<uint32>(planet), port->descriptor};
    gMessageLib->sendClusterZoneTransferRequestByPosition(player, glm::vec3(0), planet);
    return true;
}

// "<control device> 0": up into space, or with how many come along and who they are ("2 <id> <id>"). With a planet and a place after that: a journey to
// another starport, for ships with a hyperdrive.
bool SpaceManager::handleLaunch(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    if(!player || mInSpace)
    {
        return false;
    }
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    unsigned long long deviceId = 0;
    char planet[64] = "", place[64] = "";
    int count = 0, begins = 0;
    std::vector<uint64> named;
    sscanf(words.getAnsi(), "%llu %d %n%63s %63s", &deviceId, &count, &begins, planet, place);
    if(count > 0 && begins)
    {
        std::stringstream ids(words.getAnsi() + begins);
        for(uint64 id = 0; static_cast<int>(named.size()) < std::min(count, 20) && ids >> id;) named.push_back(id);
        planet[0] = place[0] = 0;
    }

    auto refuse = [player] (const char* key) { gMessageLib->SendSystemMessage(say(key), player); return false; };

    SpaceTerminal* terminal = dynamic_cast<SpaceTerminal*>(target);
    if(!_canUse(player, terminal))
    {
        return false;
    }

    // The client names the control device; older notes have the ship itself.
    Datapad* datapad = player->getDataPad();
    ShipDevice* device = datapad ? dynamic_cast<ShipDevice*>(datapad->getDataById(deviceId)) : nullptr;
    if(!device || !device->ship())
    {
        return refuse("no_ship");
    }
    if(!device->certificate().empty() && !player->verifyAbility(BString(device->certificate().c_str()).getCrc()))
    {
        return refuse("no_ship_certification");
    }
    const TravelPoint* here = gTravelMapHandler->nearestStarport(mZoneId, terminal->getWorldPosition());
    if(device->planet() != mZoneId || !here || device->port() != here->descriptor)
    {
        return refuse("wrong_parking_location");
    }
    if(device->ship()->body().disabled())
    {
        return refuse("no_working_ship");
    }
    if(planet[0])
    {
        return device->ship()->hasHyperdrive() ? _travel(player, device, planet, place) : refuse("no_travel_basic");
    }
    if(mStations.empty())
    {
        LOG(WARNING) << "No space above planet " << mZoneId << " (table space_stations)";
        return false;
    }

    LOG(INFO) << "Player " << player->getId() << " launches ship " << device->ship()->getId();
    Start& start = mLaunching[player->getId()];
    start.ship = device->ship()->getId();
    start.guests = _whoComes(player, terminal, device->ship(), named);
    gMessageLib->sendClusterZoneTransferRequestByPosition(player, glm::vec3(0), mStations.front()->planet);
    return true;
}

//=============================================================================
//
// The journey itself, up or down: his place, and that of the ship, are in the database before
// the other zone is asked to load him. While he is in space the place he has there is that of the starport he
// came from.
//

bool SpaceManager::transferApproved(PlayerObject* player, uint32 planet)
{
    const uint64 id = player->getId();
    auto launching = mLaunching.find(id);
    auto landing = mLanding.find(id);
    std::string shipSql, port;
    uint32 onPlanet = planet;
    const std::string g = mDatabase->galaxy();
    std::vector<PlayerObject*> along;	// and the ship they are in on the other side: none if there they get out
    uint64 theirShip = 0;

    if(landing != mLanding.end() && landing->second.planet == planet && isGuest(player))
    {
        // only he goes
        const std::string home = landing->second.port;
        mLanding.erase(landing);
        _takeAlong(player, planet, planet, home, 0);
        return true;
    }
    if(launching != mLaunching.end())
    {
        const uint64 ship = launching->second.ship;
        for(uint64 guest : launching->second.guests)
        {
            PlayerObject* member = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(guest));
            if(member && member->isConnected() && !_isBusy(member))
            {
                along.push_back(member);
            }
        }
        mLaunching.erase(launching);
        theirShip = ship;
        ShipDevice* device = dynamic_cast<ShipDevice*>(player->getDataPad()->getDataById(ship + 1));
        if(!device || !device->ship() || device->planet() != mZoneId)
        {
            return true;	// it is gone meanwhile
        }
        onPlanet = device->planet();
        port = device->port();
        shipSql = "UPDATE " + g + ".ships SET exit_x = NULL, declared = 0, flies = " + std::to_string(planet) + " WHERE id = " + std::to_string(ship);
    }
    else if(landing != mLanding.end() && landing->second.planet == planet)
    {
        port = landing->second.port;
        mLanding.erase(landing);
        Flyer* flyer = _flyer(player);
        if(!flyer)
        {
            return true;
        }
        along = _guestsOf(id);
        _saveShip(*flyer, true);
        flyer->saved = true;
        shipSql = "UPDATE " + g + ".ships SET flies = NULL, exit_x = NULL, declared = 0, planet = " + std::to_string(planet) + ", port = '" + mDatabase->escapeString(port) + "' WHERE id = " + std::to_string(flyer->ship->getId());
    }
    else if(mTravelling.count(id) && mTravelling[id].planet == planet)
    {
        const Journey journey = mTravelling[id];
        mTravelling.erase(id);
        ShipDevice* device = dynamic_cast<ShipDevice*>(player->getDataPad()->getDataById(journey.ship + 1));
        if(!device || !device->ship() || device->planet() != mZoneId)
        {
            return true;	// it is gone meanwhile
        }
        port = journey.port;
        shipSql = "UPDATE " + g + ".ships SET planet = " + std::to_string(planet) + ", port = '" + mDatabase->escapeString(port) + "' WHERE id = " + std::to_string(journey.ship);
    }
    else if(_jumpAnswered(player, planet, true, &shipSql))
    {
        if(shipSql.empty())
        {
            return true;	// it only begins
        }
        Flyer* flyer = _flyer(player);
        along = _guestsOf(id);
        theirShip = flyer->ship->getId();
        _saveShip(*flyer, true);
        flyer->saved = true;
        shipSql = "UPDATE " + g + ".ships SET " + shipSql + " WHERE id = " + std::to_string(flyer->ship->getId());
        onPlanet = flyer->planet;
        port = flyer->port;
    }
    else
    {
        return false;
    }

    const TravelPoint* point = gTravelMapHandler->starport(onPlanet, port);
    const glm::vec3 place = point ? glm::vec3(point->spawnX, point->spawnY, point->spawnZ) : glm::vec3(0);
    gWorldManager->savePlayerSync(player->getAccountId(), false);
    mDatabase->destroyResult(mDatabase->executeSynchSql("%s", shipSql.c_str()));
    mDatabase->destroyResult(mDatabase->executeSynchSql("UPDATE %s.characters SET parent_id = 0, x = %f, y = %f, z = %f, planet_id = %u WHERE id = %" PRIu64,
                              g.c_str(), place.x + (gRandom->getRand() % 5 - 2), place.y, place.z + (gRandom->getRand() % 5 - 2), planet, id));

    for(PlayerObject* guest : along)
    {
        // whose connection is gone is at the starport already, for the database
        if(guest->isConnected())
        {
            _takeAlong(guest, planet, onPlanet, port, theirShip);
        }
    }

    LOG(INFO) << "Player " << id << " goes to zone " << planet << " with his ship: from " << (mInSpace ? "space" : "a starport") << ", it belongs to " << port << " of planet " << onPlanet;
    gMessageLib->sendClusterZoneTransferCharacter(player, planet);
    player->setConnectionState(PlayerConnState_LinkDead);
    gWorldManager->destroyObject(player);
    return true;
}

bool SpaceManager::transferDenied(PlayerObject* player)
{
    if(mLaunching.erase(player->getId()))
    {
        LOG(WARNING) << "Player " << player->getId() << " can't launch: the space above planet " << mZoneId << " is not running";
        gMessageLib->SendSystemMessage(L"The space above this planet is closed at this time: no ship is allowed to launch.", player);
        return true;
    }
    if(mLanding.erase(player->getId()))
    {
        gMessageLib->SendSystemMessage(L"The starport doesn't answer. You cannot land there at this time.", player);
        return true;
    }
    if(mTravelling.erase(player->getId()))
    {
        gMessageLib->SendSystemMessage(L"The starport doesn't answer. You cannot travel there at this time.", player);
        return true;
    }
    return _jumpAnswered(player, 0, false, nullptr);
}

//=============================================================================
//
// In space
//

void SpaceManager::prepareArrival(PlayerObject* player, std::function<void (bool)> done)
{
    const uint64 playerId = player->getId();
    mDatabase->executeAsyncSql(_shipQuery("s.owner = " + std::to_string(playerId) + " AND s.flies = " + std::to_string(mZoneId)), [this, playerId, done] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        Arrival arrival;
        uint64 hostShip = 0;
        while(row && row->next())
        {
            const uint64 id = row->getUInt64("id");
            if(!arrival.ship)
            {
                arrival.ship.reset(new ShipObject());
                arrival.ship->setId(id);
                arrival.ship->setCustomName(row->getString("custom_name").c_str());
                arrival.planet = row->getUInt("planet");
                arrival.port = row->getString("port").c_str();
                arrival.certificate = row->getString("certificate").c_str();
                arrival.declared = row->getInt("declared") != 0;
                if(!row->isNull("exit_x"))
                {
                    auto number = [&row] (const char* column) { return static_cast<float>(row->getDouble(column)); };
                    Exit& exit = arrival.exit;
                    exit.is = true;
                    exit.jumped = row->isNull("exit_turn_w");
                    exit.place = glm::vec3(number("exit_x"), number("exit_y"), number("exit_z"));
                    exit.front = number("exit_front");
                    exit.back = number("exit_back");
                    exit.capacitor = number("exit_capacitor");
                    if(!exit.jumped)
                    {
                        exit.rotation = glm::normalize(glm::quat(number("exit_turn_w"), number("exit_turn_x"), number("exit_turn_y"), number("exit_turn_z")));
                        exit.booster = number("exit_booster");
                        exit.wings = row->getInt("exit_wings") != 0;
                        exit.behind = row->getInt("exit_behind") != 0;
                    }
                }
            }
            if(arrival.ship->getId() == id)
            {
                arrival.ship->addRow(row.get());
            }
        }
        const bool found = arrival.ship != nullptr;
        if(found)
        {
            mArriving[playerId] = std::move(arrival);
            done(true);
            return;
        }
        // a guest of somebody else's: that counts once
        const std::string from = std::string(" FROM ") + mDatabase->galaxy() + ".ship_passengers WHERE character_id = " + std::to_string(playerId);
        if(DatabaseResult* passenger = mDatabase->executePrepared("SELECT ship_id" + from, {}))
        {
            if(passenger->getResultSet() && passenger->getResultSet()->next())
            {
                hostShip = passenger->getResultSet()->getUInt64(1);
            }
            mDatabase->destroyResult(passenger);
        }
        if(!hostShip)
        {
            done(false);
            return;
        }
        mDatabase->executeAsyncSql("DELETE" + from);
        mWaiting[playerId] = Waiting{hostShip, Anh_Utils::Clock::getSingleton()->getLocalTime() + kWaitsForHost, done};
    });
}

bool SpaceManager::isExpected(const PlayerObject* player) const
{
    return mArriving.count(player->getId()) != 0 || mBoarding.count(player->getId()) != 0;
}

//=============================================================================

// Near the station of the planet he came from, his nose to it.
void SpaceManager::_toStation(Flyer& flyer)
{
    glm::vec3 place(0), way(0, 0, 1);
    for(const auto& station : mStations)
    {
        if(station->planet == flyer.planet || &station == &mStations.front())
        {
            place = station->arrival + glm::vec3(gRandom->getRand() % 120 - 60, gRandom->getRand() % 60 - 30, gRandom->getRand() % 120 - 60);
            way = glm::normalize(station->place - place);
            if(station->planet == flyer.planet)
            {
                break;
            }
        }
    }

    _stand(flyer, place, way);
}

void SpaceManager::enter(PlayerObject* player)
{
    auto boarding = mBoarding.find(player->getId());
    if(boarding != mBoarding.end())
    {
        Guest& guest = mGuests[player->getId()];
        guest = Guest();
        guest.player = player;
        guest.host = boarding->second;
        mBoarding.erase(boarding);
        Flyer& host = mFlyers[guest.host];
        if(!host.rooms)
        {
            // the gunner of a fighter
            player->setParentId(host.ship->getId());
            player->mPosition = glm::vec3(0);
            player->mDirection = glm::quat(1, 0, 0, 0);
            _setSeatState(player, common::ShipSeat_FighterGunner);
            LOG(INFO) << "Player " << player->getId() << " is the gunner of ship " << host.ship->getId();
            return;
        }
        const Plan::Fixture* entrance = host.rooms->plan->find(common::ShipFixture_Entrance);
        entrance = entrance ? entrance : host.rooms->plan->find(common::ShipFixture_Pilot);
        auto off = [] () { return (gRandom->getRand() % 101 - 50) / 100.0f; };
        _standIn(host, player, entrance->room, entrance->stand + glm::vec3(off(), 0, off()), glm::quat(1, 0, 0, 0));
        LOG(INFO) << "Player " << player->getId() << " is aboard ship " << host.ship->getId();
        return;
    }
    auto arriving = mArriving.find(player->getId());
    if(arriving == mArriving.end())
    {
        return;
    }
    Flyer& flyer = mFlyers[player->getId()];
    flyer = Flyer();
    flyer.player = player;
    flyer.ship = arriving->second.ship.release();
    flyer.planet = arriving->second.planet;
    flyer.port = arriving->second.port;
    flyer.certificate = arriving->second.certificate;
    flyer.declared = arriving->second.declared;
    const Exit exit = arriving->second.exit;
    mArriving.erase(arriving);

    ShipObject* ship = flyer.ship;
    ship->setPilot(player);
    ship->setNumber(_newNumber());
    ship->setParentId(0);
    if(exit.is)
    {
        _comeOut(flyer, exit);
    }
    else
    {
        _toStation(flyer);
    }
    gWorldManager->addObject(ship, true);

    player->setParentId(ship->getId());
    player->mPosition = glm::vec3(0);
    player->mDirection = glm::quat(1, 0, 0, 0);
    _makeRooms(flyer);
    if(flyer.rooms)
    {
        _sit(flyer, player, common::ShipSeat_Pilot);
    }
    else
    {
        player->states.toggleActionOn(CreatureState_PilotingShip);
    }
    LOG(INFO) << "Player " << player->getId() << " is in space with ship " << ship->getId() << ", number " << ship->number();
}

void SpaceManager::_show(ShipObject* ship, PlayerObject* player, bool aboard)
{
    // The rooms are everybody's, also of a ship that is only seen from outside: the client falls over without them. What is in them is for who is aboard.
    const Flyer* flyer = _flyer(ship->pilot());
    const bool rooms = flyer && flyer->rooms;
    gMessageLib->sendCreateShip(ship, 0, 0, player, aboard, rooms ? flyer->rooms->cells : std::vector<CellObject*>(),
                                 !aboard && ship->cameOutAt() && Anh_Utils::Clock::getSingleton()->getLocalTime() - ship->cameOutAt() < kComesOut);
    if(rooms && aboard)
    {
        for(ShipFixture* thing : flyer->rooms->things) gMessageLib->sendCreateTano(thing, player);
    }
    // whether it can be shot at, and whether it shoots by itself
    Viewer* viewer = _viewer(player);
    if(flyer && viewer)
    {
        _showStatus(ship, *viewer, true);
        return;
    }
    auto npc = mNpcs.find(ship->getId());
    gMessageLib->sendShipStatus(ship->getId(), npc == mNpcs.end() ? 0 : _statusOf(npc->second), player);
}

void SpaceManager::showShip(PlayerObject* player)
{
    Viewer* viewer = _viewer(player);
    Flyer* flyer = _hostOf(player);
    if(viewer && flyer)
    {
        // his client starts anew, also when he comes back after his connection was lost
        viewer->knows.clear();
        viewer->ready = false;
        if(flyer->player == player)
        {
            flyer->saved = false;
        }
        const bool flies = _pilotOf(*flyer) == player;
        flyer->waits = flyer->waits || flies;
        if(flies && !flyer->loads)
        {
            // where it is now
            ShipMovement& movement = flyer->ship->movement();
            if(flyer->behind && !flyer->arrives)
            {
                movement.place += common::noseOf(movement.rotation) * kBehind;
                flyer->ship->mPosition = movement.place;
            }
            flyer->arrives = true;
        }
        _show(flyer->ship, player, true);
        viewer->knows.insert(flyer->ship->getId());
        if(flyer->rooms)
        {
            _showThings(*flyer, player);
        }
    }
}

void SpaceManager::showSurroundings(PlayerObject* player)
{
    Viewer* viewer = _viewer(player);
    Flyer* flyer = _hostOf(player);
    if(!viewer || !flyer)
    {
        return;
    }
    _look(*viewer, flyer->ship);
    // and who is aboard with him; they get him, too, unless he only comes back
    _forEachAboard(*flyer, [player] (Viewer& other) {
        if(other.player == player)
        {
            return;
        }
        gSpatialIndexManager->sendCreatePlayer(other.player, player);
        if(!player->checkRegisteredWatchers(other.player))
        {
            gSpatialIndexManager->sendCreatePlayer(player, other.player);
            gContainerManager->registerPlayerToContainer(other.player, player);
        }
    });
}

void SpaceManager::sceneReady(PlayerObject* player)
{
    Viewer* viewer = _viewer(player);
    Flyer* flyer = _hostOf(player);
    if(!viewer || !flyer)
    {
        return;
    }
    viewer->ready = true;
    _wantsTaunts(player, [this] (PlayerObject* he, bool wants) {
        if(Viewer* one = _viewer(he)) one->noTaunts = !wants;
    });
    if(flyer->player == player)
    {
        if(flyer->loads)
        {
            _comesIn(*flyer);
        }
        flyer->loads = false;
    }
    if(_seatOf(player) == common::ShipSeat_None)
    {
        gMessageLib->sendDataTransformWithParent0B(player);
    }
    else
    {
        gMessageLib->sendPlace(player->getId(), --viewer->counter, player->mDirection, player->mPosition, player);
    }
    if(_pilotOf(*flyer) == player)
    {
        _put(*flyer, flyer->ship->movement().place, flyer->ship->movement().rotation);
    }
}

// The server moves his ship: nothing he says about it counts until he has acknowledged that.
void SpaceManager::_put(Flyer& flyer, const glm::vec3& place, const glm::quat& rotation)
{
    ShipMovement& movement = flyer.ship->movement();
    movement.place = place;
    movement.rotation = rotation;
    movement.velocity = movement.turning = glm::vec3(0);
    PlayerObject* pilot = _pilotOf(flyer);
    if(Viewer* viewer = _viewer(pilot))
    {
        flyer.waits = true;
        gMessageLib->sendPlace(flyer.ship->getId(), --viewer->counter, rotation, place, pilot);
    }
}

bool SpaceManager::handleShipController(PlayerObject* player, uint64 shipId, uint32 opcode, Message* message)
{
    Flyer* flyer = _hostOf(player);
    if(!flyer || flyer->ship->getId() != shipId)
    {
        return false;
    }
    message->getUint32();	// ticks
    if(_pilotOf(*flyer) != player)
    {
        // The Publish 14 client names the player himself when somebody else aboard aims at something. One that names the ship means the same.
        if(opcode == opOCCurrentTarget)
        {
            player->setTarget(message->getUint64());
            gMessageLib->sendTargetUpdateDeltasCreo6(player);
        }
        return true;
    }
    ShipObject* ship = flyer->ship;
    switch(opcode)
    {
    case opTeleportAck:
        flyer->waits = false;
        break;

    case opOCCurrentTarget:
        if(const uint64 target = message->getUint64(); target != ship->target())
        {
            ship->setTarget(target, common::ShipSlot_None);
            flyer->targetSince = Anh_Utils::Clock::getSingleton()->getLocalTime();
        }
        _broadcast(shipId, [ship] (PlayerObject* other) { gMessageLib->sendShipChange(ship, ShipChange_Target, other); });
        break;

    case opShipTargetSlot:
        // one part of it, or none
        ship->setTarget(ship->target(), message->getUint32());
        break;

    default:
        DLOG(INFO) << "Unhandled controller message " << opcode << " of ship " << shipId;
        break;
    }
    return true;
}

//=============================================================================

void SpaceManager::leave(PlayerObject* player)
{
    mLaunching.erase(player->getId());
    mLanding.erase(player->getId());
    mTravelling.erase(player->getId());
    mArriving.erase(player->getId());
    mWaiting.erase(player->getId());
    mBoarding.erase(player->getId());
    for(auto invitation = mInvitations.begin(); invitation != mInvitations.end();)
    {
        const bool his = invitation->first.first == player->getId() || invitation->first.second == player->getId();
        invitation = his ? mInvitations.erase(invitation) : std::next(invitation);
    }
    auto guest = mGuests.find(player->getId());
    if(guest != mGuests.end())
    {
        _dismissHelp(guest->second);
        if(Flyer* host = _hostOf(player))
        {
            _freeSeat(*host, player);
            _forgetThings(*host, player);
        }
        if(CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId())))
        {
            cell->removeObject(player);
        }
        mGuests.erase(player->getId());
        player->setParentId(0);
        return;
    }
    auto it = mFlyers.find(player->getId());
    if(it == mFlyers.end())
    {
        return;
    }
    // Nobody stays out here without a ship.
    for(PlayerObject* other : _guestsOf(player->getId()))
    {
        if(other->isConnected())
        {
            _takeAlong(other, it->second.planet, it->second.planet, it->second.port, 0);
        }
        else
        {
            leave(other);
        }
    }
    _dismissHelp(it->second);
    _endDuels(player->getId());
    ShipObject* ship = it->second.ship;
    _removeRooms(it->second);
    if(!it->second.saved)
    {
        _saveShip(it->second);
    }
    mFlyers.erase(it);
    player->setParentId(0);
    player->states.toggleActionOff(CreatureState_PilotingShip);
    _removeShip(ship);
}

void SpaceManager::connectionLost(PlayerObject* player)
{
    Flyer* flyer = _hostOf(player);
    if(!flyer)
    {
        return;
    }
    if(flyer->rooms && !flyer->isAway() && (flyer->player != player || !_guestsOf(player->getId()).empty()))
    {
        // the others go on without him: his chair is free
        _leaveSeat(*flyer, player);
        return;
    }
    if(_pilotOf(*flyer) != player)
    {
        return;
    }
    if(flyer->ship->body().boosts)
    {
        _setBooster(*flyer, false);
    }
    // it stops where it was heard of last
    ShipMovement& movement = flyer->ship->movement();
    movement.velocity = movement.turning = glm::vec3(0);
    movement.time = clockNow();
    _tellMovement(*flyer);
}

// Where it is and how, for its pilot when he comes back. Only while it flies here: a statement that comes late changes nothing any more.
// In hyperspace he is on the other side already; a wreck will be at the station.
std::string SpaceManager::_restStatement(const Flyer& flyer) const
{
    const common::ShipBody& body = flyer.ship->body();
    const ShipMovement& movement = flyer.ship->movement();
    const bool jumps = flyer.jump.gone;
    const uint32 zone = jumps ? flyer.jump.zone : mZoneId;
    glm::vec3 place = jumps ? flyer.jump.exit : movement.place;
    if(!jumps && flyer.behind && flyer.arrives)
    {
        place -= common::noseOf(movement.rotation) * kBehind;	// nothing heard of him yet
    }
    const std::string g = mDatabase->galaxy();
    std::stringstream sql;
    sql << "UPDATE " << g << ".ships s INNER JOIN " << g << ".characters c ON c.id = s.owner SET c.planet_id = " << zone << ", s.flies = " << zone;
    if(flyer.rescueAt)
    {
        sql << ", s.exit_x = NULL";
    }
    else
    {
        sql << ", s.exit_x = " << place.x << ", s.exit_y = " << place.y << ", s.exit_z = " << place.z << ", s.exit_front = " << body.shield[0] << ", s.exit_back = " << body.shield[1]
            << ", s.exit_behind = " << (flyer.behind ? 1 : 0) << ", s.exit_capacitor = " << body.capacitor << ", s.exit_booster = " << body.booster << ", s.exit_wings = " << (flyer.ship->areWingsOpen() ? 1 : 0) << ", s.exit_turn_w = ";
        if(jumps)
        {
            sql << "NULL";
        }
        else
        {
            sql << movement.rotation.w << ", s.exit_turn_x = " << movement.rotation.x << ", s.exit_turn_y = " << movement.rotation.y << ", s.exit_turn_z = " << movement.rotation.z;
        }
    }
    sql << " WHERE s.id = " << flyer.ship->getId() << " AND s.flies = " << mZoneId;
    return sql.str();
}

void SpaceManager::rest(PlayerObject* player)
{
    Flyer* flyer = _flyer(player);
    if(!flyer || flyer->saved)
    {
        return;
    }
    if(flyer->rescueAt)
    {
        common::rescueShip(&flyer->ship->body());
    }
    flyer->ejectAt = 0;	// the escape pod doesn't start without him
    _saveShip(*flyer, true);
    mDatabase->destroyResult(mDatabase->executeSynchSql("%s", _restStatement(*flyer).c_str()));
    flyer->saved = true;
    LOG(INFO) << "Player " << player->getId() << " leaves space with ship " << flyer->ship->getId() << ", which stays where it is";
}

// By the escape pod: whose ship it is takes it and everybody aboard with him.
void SpaceManager::goHome(PlayerObject* player)
{
    if(Flyer* flyer = _hostOf(player))
    {
        const uint32 planet = flyer->planet;
        const std::string port = flyer->port;
        mLanding[player->getId()] = Landing{planet, port};
        gMessageLib->sendClusterZoneTransferRequestByPosition(player, glm::vec3(0), planet);
    }
}

void SpaceManager::land(PlayerObject* player, uint32 planet, const std::string& port)
{
    Flyer* flyer = _flownBy(player);
    if(!flyer)
    {
        return;
    }
    if(!flyer->player->isConnected())
    {
        gMessageLib->SendSystemMessage(L"The starport wants to hear the owner of this ship, and nobody answers.", player);
        return;
    }
    for(PlayerObject* guest : _guestsOf(flyer->player->getId()))
    {
        if(_isBusy(guest))
        {
            const std::string name = guest->getFirstName().getAnsi();
            gMessageLib->SendSystemMessage(std::wstring(name.begin(), name.end()) + L" has something to finish first.", player);
            return;
        }
    }
    player = flyer->player;
    mLanding[player->getId()] = Landing{planet, port};
    gMessageLib->sendClusterZoneTransferRequestByPosition(player, glm::vec3(0), planet);
}

void SpaceManager::mend(PlayerObject* player, float share)
{
    if(Flyer* flyer = _flownBy(player))
    {
        common::mendShip(&flyer->ship->body(), share);
        _mendInside(*flyer);
        _changed(flyer->ship, ShipChange_Damage);
        _changed(flyer->ship, ShipChange_Flight);
        _changed(flyer->ship, ShipChange_Shields);
        _tellCrew(flyer->ship, ShipChange_Capacitor);
        _tellCrew(flyer->ship, ShipChange_Booster);
        _saveShip(*flyer);
    }
}

// Tells everybody whose client has it.
void SpaceManager::_changed(ShipObject* ship, ShipChange what)
{
    _broadcast(ship->getId(), [ship, what] (PlayerObject* player) { gMessageLib->sendShipChange(ship, what, player); });
}

void SpaceManager::guildChanged(PlayerObject* player)
{
    ShipObject* ship = shipOf(player);
    if(ship && ship->pilot() == player)
    {
        _changed(ship, ShipChange_Guild);
    }
}

// What is left of it, by parts.
void SpaceManager::_saveShip(const ShipObject* ship, bool waits)
{
    const common::ShipBody& body = ship->body();
    const std::string g = mDatabase->galaxy(), id = std::to_string(ship->getId());
    std::stringstream sql;
    sql << "UPDATE " << g << ".ships s LEFT JOIN " << g << ".ship_parts p ON p.ship_id = s.id SET s.hull = " << body.hull;
    auto each = [&sql, &body] (const char* column, float (*what)(const common::ShipPart&)) {
        if(body.parts.empty())
        {
            return;		// a hull with nothing in it
        }
        sql << ", p." << column << " = CASE p.slot";
        for(const auto& p : body.parts) sql << " WHEN " << p.first << " THEN " << what(p.second);
        sql << " ELSE p." << column << " END";
    };
    each("armor_now", [] (const common::ShipPart& part) { return part.armor; });
    each("hits_now", [] (const common::ShipPart& part) { return part.hits; });
    each("ammo", [] (const common::ShipPart& part) { return static_cast<float>(part.ammo); });
    sql << " WHERE s.id = " << id;
    if(waits)
    {
        mDatabase->destroyResult(mDatabase->executeSynchSql("%s", sql.str().c_str()));
        return;
    }
    mDatabase->executeAsyncSql(sql);
}

//=============================================================================

SpaceManager::Flyer* SpaceManager::_flyer(const PlayerObject* player)
{
    auto it = player ? mFlyers.find(player->getId()) : mFlyers.end();
    return it == mFlyers.end() ? nullptr : &it->second;
}

// The short messages name a ship by a number of its own in the zone; 0 is none.
uint16 SpaceManager::_newNumber()
{
    for(;;)
    {
        const uint16 number = ++mLastNumber;
        bool taken = number == 0;
        _forEachShip([&] (ShipObject* ship) { taken = taken || ship->number() == number; });
        if(!taken)
        {
            return number;
        }
    }
}

void SpaceManager::_forEachShip(const std::function<void (ShipObject*)>& what)
{
    for(auto& station : mStations)
    {
        if(station->ship) what(station->ship);
    }
    for(auto& flyer : mFlyers)
    {
        if(flyer.second.ship) what(flyer.second.ship);
    }
    for(auto& npc : mNpcs)
    {
        what(npc.second.ship);
    }
}

// To everybody whose client has this ship.
void SpaceManager::_broadcast(uint64 shipId, const std::function<void (PlayerObject*)>& what)
{
    _forEachViewer([shipId, &what] (Viewer& viewer) {
        if(viewer.player->isConnected() && viewer.knows.count(shipId))
        {
            what(viewer.player);
        }
    });
}

// What has come near enough to be seen, and what has gone.
void SpaceManager::_look(Viewer& viewer, ShipObject* own)
{
    if(!viewer.player->isConnected())
    {
        return;
    }
    const glm::vec3 here = own->movement().place;
    std::set<uint64> gone = viewer.knows;
    _forEachShip([&] (ShipObject* ship) {
        const uint64 id = ship->getId();
        const bool known = viewer.knows.count(id) != 0;
        const Flyer* his = ship->pilot() && ship != own ? _flyer(ship->pilot()) : nullptr;
        if(his && his->jump.gone)
        {
            return;	// in hyperspace
        }
        if(ship == own || stationById(id) || glm::distance(here, ship->movement().place) < (known ? kUnseen : kSeen))
        {
            gone.erase(id);
            if(!known)
            {
                _show(ship, viewer.player, false);
                viewer.knows.insert(id);
            }
        }
    });
    for(uint64 id : gone)
    {
        viewer.knows.erase(id);
        gMessageLib->sendDestroyObject(id, viewer.player);
    }
}

//=============================================================================
//
// A client flies its ship by itself and says about five times a second where it is.
//
void SpaceManager::_processMovement(Message* message, DispatchClient* client)
{
    PlayerObject* pilot = gWorldManager->getPlayerByAccId(client->getAccountId());
    Flyer* flyer = _flownBy(pilot);
    if(!flyer || message->getSize() - message->getIndex() < ShipMovement::kSize)
    {
        return;
    }
    ShipMovement said;
    said.read(reinterpret_cast<const uint8_t*>(message->getData() + message->getIndex()));
    if(flyer->waits || flyer->isAway())
    {
        return;
    }
    // Clients of the time leave the number out: it can only be his own ship.
    said.number = flyer->ship->number();

    ShipMovement& movement = flyer->ship->movement();
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    // Since the last one that was true: who has been cut off for a while is believed in the end.
    const float seconds = std::min(60.0f, (now - flyer->told) / 1000.0f);
    const float far = glm::distance(said.place, movement.place);
    const bool arrives = flyer->arrives && far < kArrival;
    if(flyer->arrives)
    {
        flyer->behind = std::abs(far - kBehind) < 40 && glm::dot(movement.place - said.place, common::noseOf(movement.rotation)) > 0.97f * far;
    }
    flyer->arrives = false;
    float most = flyer->ship->flight().speed;
    if(!flyer->ship->body().boosts && now - flyer->boosterOffAt < kBoosterFades)
    {
        most += flyer->ship->body().boosterSpeed;
    }
    if(!arrives && far > most * kTooFast * seconds + kTooFar)
    {
        LOG(WARNING) << "Player " << pilot->getId() << " says his ship has flown " << far << " m in " << seconds << " s: put back";
        _put(*flyer, movement.place, movement.rotation);
        return;
    }
    flyer->told = now;
    const ShipMovement before = movement;
    movement = said;
    flyer->ship->mPosition = said.place;
    flyer->ship->mDirection = said.rotation;
    if(flyer->ship->setSpeed(glm::length(said.velocity)))
    {
        // his client turns the ship; the others see it turn
        gMessageLib->sendShipChange(flyer->ship, ShipChange_Turn, pilot);
    }
    _tellMovement(*flyer);
    if(!arrives)
    {
        _checkBounce(*flyer, before, seconds);
    }
}

//=============================================================================

void SpaceManager::process(uint64 now)
{
    if(!mInSpace)
    {
        return;
    }
    now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    const float seconds = std::min(0.5f, mLastProcess ? (now - mLastProcess) / 1000.0f : 0.05f);
    mLastProcess = now;

    _npcs(now, seconds);
    _shots(seconds);
    _missiles(now);
    _lightning(now, seconds);
    _touches(now, seconds);
    if(now - mLastRecharge >= 1000)
    {
        _recharge(mLastRecharge ? std::min(2.0f, (now - mLastRecharge) / 1000.0f) : 1);
        mLastRecharge = now;
    }

    _jumps(now);
    _waiting(now);
    _pilots(now);

    // a zone that is stopped or falls over says nothing before: who flies is back where he was a moment ago
    if(now - mLastSave >= kSaveEvery)
    {
        mLastSave = now;
        for(const auto& flyer : mFlyers)
        {
            if(!flyer.second.saved && !flyer.second.loads && !flyer.second.rescueAt)
            {
                _saveShip(flyer.second);
                mDatabase->executeAsyncSql(_restStatement(flyer.second));
            }
        }
    }

    std::vector<PlayerObject*> home;
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        if(flyer.rescueAt && flyer.rescueAt <= now)
        {
            _rescue(flyer);
        }
    }
    _forEachViewer([this, now, &home] (Viewer& viewer) {
        _stepOff(viewer, now);
        if(!viewer.ejectAt)
        {
            return;
        }
        const int left = viewer.ejectAt > now ? static_cast<int>((viewer.ejectAt - now + 999) / 1000) : 0;
        for(int at : {20, 10, 5, 0})
        {
            if(left <= at && viewer.ejectSaid > at)
            {
                viewer.ejectSaid = at;
                gMessageLib->SendSystemMessage(say(at == 0 ? "ejecting" : ("eject_in_" + std::to_string(at)).c_str()), viewer.player);
            }
        }
        if(left == 0)
        {
            viewer.ejectAt = 0;
            gScriptEngine->raiseEvent(ScriptEvent("ship_ejected", viewer.player->getId()));
            home.push_back(viewer.player);
        }
    });
    for(PlayerObject* player : home)
    {
        goHome(player);
    }

    if(now - mLastLook >= kLookEvery)
    {
        mLastLook = now;
        _forEachViewer([this] (Viewer& viewer) {
            if(Flyer* flyer = _hostOf(viewer.player))
            {
                _look(viewer, flyer->ship);
            }
        });
        _war(now);
    }
}
