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

#include "PlayerCityManager.h"

#include "Bank.h"
#include "BankTerminal.h"
#include "BuildingObject.h"
#include "CellObject.h"
#include "Datapad.h"
#include "HouseObject.h"
#include "Heightmap.h"
#include "Inventory.h"
#include "MessageLib/MessageLib.h"
#include "MountObject.h"
#include "PlayerObject.h"
#include "PlayerStructureTerminal.h"
#include "Shuttle.h"
#include "SpatialIndexManager.h"
#include "SpawnPoint.h"
#include "StructureManager.h"
#include "TicketCollector.h"
#include "TravelMapHandler.h"
#include "TravelTerminal.h"
#include "UIManager.h"
#include "VehicleController.h"
#include "WaypointObject.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <cppconn/resultset.h>

#include <algorithm>

#include <glm/gtc/quaternion.hpp>

using common::City;
using common::CityStructureKind;
using common::OutOfBand;

namespace {
// spatial data of the shuttles in the towns (shuttles.awayTime and inPortTime)
const uint32 kShuttleAway = 60000;
const uint32 kShuttleInPort = 275000;

// The client's categories (datatables/player/planet_map_cat.iff); the names are also those of string/en/find_display.stf, but for
// the theater and most kinds of vendors: those are only in the map's own, map_loc_cat_n.stf.
struct MapCategory
{
    const char* name;
    int			main, sub;
};
const std::vector<MapCategory>& mapCategories()
{
    static const std::vector<MapCategory> categories = {{"bank", 2, 0}, {"cantina", 3, 0}, {"capitol", 4, 0}, {"cloningfacility", 5, 0}, {"garage", 6, 0}, {"guild", 7, 0}, {"hotel", 12, 0},
        {"medicalcenter", 13, 0}, {"shuttleport", 14, 0}, {"starport", 15, 0}, {"themepark", 16, 0}, {"city", 17, 0}, {"trainer", 19, 0}, {"trainer_brawler", 19, 20}, {"trainer_artisan", 19, 21},
        {"trainer_scout", 19, 22}, {"trainer_marksman", 19, 23}, {"trainer_entertainer", 19, 24}, {"trainer_medic", 19, 25}, {"junkshop", 26, 0}, {"tavern", 27, 0}, {"vendor", 29, 0},
        {"vendor_armor", 29, 30}, {"vendor_clothing", 29, 31}, {"vendor_components", 29, 32}, {"vendor_droids", 29, 33}, {"vendor_equipment", 29, 34}, {"vendor_food", 29, 35},
        {"vendor_housing", 29, 36}, {"vendor_resources", 29, 37}, {"vendor_tools", 29, 38}, {"vendor_weapons", 29, 39}, {"vendor_junk", 29, 40}, {"terminal", 41, 0}, {"terminal_bank", 41, 42},
        {"terminal_bazaar", 41, 43}, {"terminal_mission", 41, 44}, {"theater", 51, 0}, {"vendor_pets", 29, 52}, {"vendor_medical", 29, 53}, {"museum", 56, 0}, {"salon", 57, 0}};
    return categories;
}

std::string textOf(const MapCategory& category)
{
    const std::string name = category.name;
    const bool ofTheMap = name == "theater" || (name.compare(0, 7, "vendor_") == 0 && name != "vendor_junk");
    return (ofTheMap ? "@map_loc_cat_n:" : "@find_display:") + name;
}

template <typename T>
T* putUp(T* thing, const char* model, const char* file, const char* name, const glm::vec3& place, const glm::quat& direction)
{
    thing->setId(gWorldManager->getRandomNpId());
    thing->setParentId(0);
    thing->setModelString(model);
    thing->setNameFile(file);
    thing->setName(name);
    thing->mPosition = place;
    thing->mDirection = direction;
    return thing;
}
}

//=============================================================================
//
// What stands at a structure of the city (city_fixtures) isn't saved: it is made again whenever the structure enters the world, as the signs of the houses are.

void PlayerCityManager::raise(HouseObject* house)
{
    const CityStructureKind* kind = mLoaded && house ? civicKind(house) : NULL;
    auto fixtures = kind ? mFixtures.find(kind->kind) : mFixtures.end();
    if (kind && !mRaised.count(house->getId()))
    {
        std::vector<uint64>& raised = mRaised[house->getId()];
        for (const Fixture& one : fixtures == mFixtures.end() ? std::vector<Fixture>() : fixtures->second)
        {
            const glm::vec3 place = one.cell < 0 ? house->mPosition + house->mDirection * one.place : one.place;
            const glm::quat turn = glm::angleAxis(glm::radians(one.heading), glm::vec3(0.0f, 1.0f, 0.0f));
            const glm::quat direction = one.cell < 0 ? house->mDirection * turn : turn;
            if (one.what == "clone")
            {
                SpawnPoint* point = new SpawnPoint();
                point->mCellId = house->getMinCellId() + one.cell;
                point->mDirection = direction;
                point->mPosition = place;
                house->addSpawnPoint(point);
                house->setBuildingFamily(BuildingFamily_Cloning_Facility);
                continue;
            }
            Terminal* terminal = NULL;
            if (one.what == "structure")
            {
                PlayerStructureTerminal* own = putUp(new PlayerStructureTerminal(), "object/tangible/terminal/shared_terminal_player_structure_nosnap_mini.iff", "terminal_name",
                    "terminal_player_structure", place, direction);
                own->setStructure(house->getId());
                own->setTangibleType(TanType_PlayerStructureTerminal);
                terminal = own;
            }
            else if (one.what == "bank")
            {
                terminal = putUp(new BankTerminal(), "object/tangible/terminal/shared_terminal_bank.iff", "terminal_detail", "terminal_bank", place, direction);
                terminal->setNameFile("terminal_name");
                terminal->setTangibleType(TanType_BankTerminal);
            }
            if (terminal)
            {
                terminal->setTangibleGroup(TanGroup_Terminal);
                terminal->setMaxCondition(1000);
                gWorldManager->addObject(terminal, true);
                gSpatialIndexManager->createInWorld(terminal);
                raised.push_back(terminal->getId());
            }
        }
        if (kind->kind == "shuttleport")
        {
            _showPort(house);
        }
    }

    // things that waited for one of its rooms
    for (const auto& city : mCities)
    {
        for (const auto& one : city.second.objects)
        {
            CellObject* cell = one.second.cell && !mShown.count(one.first) ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(one.second.cell)) : NULL;
            if (cell && cell->getParentId() == house->getId())
            {
                _showObject(city.second, one.second);
            }
        }
    }
    // and the first time, those outdoors
    if (kind && kind->kind == "cityhall")
    {
        for (const auto& city : mCities)
        {
            for (const auto& one : city.second.objects)
            {
                if (city.second.hall == house->getId() && !one.second.cell && !mShown.count(one.first))
                {
                    _showObject(city.second, one.second);
                }
            }
        }
    }
}

void PlayerCityManager::lower(HouseObject* house)
{
    if (!mLoaded || !house)
    {
        return;
    }
    _hidePort(house->getId());
    auto raised = mRaised.find(house->getId());
    if (raised != mRaised.end())
    {
        for (uint64 id : raised->second)
        {
            if (Object* thing = gWorldManager->getObjectById(id))
            {
                gSpatialIndexManager->RemoveObjectFromWorld(thing);
                gWorldManager->destroyObject(thing);
            }
        }
        mRaised.erase(raised);
    }
    if (!house->getSpawnPoints()->empty())
    {
        // somebody dead may just have it in his list; he is cloned at the nearest one when his time is over
        for (const auto& one : *gWorldManager->getPlayerAccMap())
        {
            gUIManager->closeWindowsOfType(const_cast<PlayerObject*>(one.second), SUI_Window_CloneSelect_ListBox);
        }
    }
}

//=============================================================================
//
// Shuttleports: one more place on the planet's list, with the city's name

void PlayerCityManager::_showPort(HouseObject* house)
{
    const City* city = NULL;
    for (const auto& one : mCities)
    {
        city = one.second.structures.count(house->getId()) || common::IsInCity(one.second, mBook, gWorldManager->getZoneId(), house->mPosition.x, house->mPosition.z) ? &one.second : city;
    }
    auto fixtures = mFixtures.find("shuttleport");
    if (!city || mPorts.count(house->getId()) || fixtures == mFixtures.end())
    {
        // its city isn't known yet: _replace comes back to it
        return;
    }
    Port port;
    port.name = city->name;
    TravelTerminal* terminal = NULL;
    TicketCollector* collector = NULL;
    Shuttle* shuttle = NULL;
    for (const Fixture& one : fixtures->second)
    {
        const glm::vec3 place = house->mPosition + house->mDirection * one.place;
        const glm::quat direction = house->mDirection * glm::angleAxis(glm::radians(one.heading), glm::vec3(0.0f, 1.0f, 0.0f));
        if (one.what == "ticket")
        {
            terminal = putUp(new TravelTerminal(), "object/tangible/terminal/shared_terminal_travel.iff", "terminal_name", "terminal_travel", place, direction);
            terminal->setTangibleGroup(TanGroup_Terminal);
            terminal->setTangibleType(TanType_TravelTerminal);
            terminal->setMaxCondition(1000);
            terminal->setPosDescriptor(port.name.c_str());
            terminal->setPortType(portType_Shuttleport);
        }
        else if (one.what == "collector")
        {
            collector = putUp(new TicketCollector(), "object/tangible/travel/ticket_collector/shared_ticket_collector.iff", "travel", "ticket_collector_name", place, direction);
            collector->setMaxCondition(1000);
            collector->setPortDescriptor(port.name.c_str());
        }
        else if (one.what == "shuttle")
        {
            shuttle = new Shuttle();
            shuttle->setId(gWorldManager->getRandomNpId());
            shuttle->setParentId(0);
            shuttle->setModelString("object/creature/npc/theme_park/shared_player_shuttle.iff");
            shuttle->mPosition = place;
            shuttle->mDirection = direction;
            shuttle->setSpeciesGroup("theme_park_name");
            shuttle->setSpeciesString("shuttle");
            shuttle->setTypeOptions(0x100);
            shuttle->setScale(1.0f);
            shuttle->setFaction("neutral");
            for (uint8 bar : {HamBar_Health, HamBar_Action, HamBar_Mind})
            {
                shuttle->getHam()->setPropertyValue(bar, HamProperty_MaxHitpoints, 500);
                shuttle->getHam()->setPropertyValue(bar, HamProperty_CurrentHitpoints, 500);
            }
            shuttle->setAwayInterval(kShuttleAway);
            shuttle->setInPortInterval(kShuttleInPort);
            shuttle->setShuttleState(ShuttleState_InPort);
            shuttle->setInPortTime(static_cast<uint32>(gRandom->getRand() % kShuttleInPort));
        }
        else if (one.what == "arrival")
        {
            port.arrival = place;
        }
    }
    if (!terminal || !collector || !shuttle)
    {
        delete terminal;
        delete collector;
        delete shuttle;
        return;
    }
    shuttle->setCollectorId(collector->getId());
    port.terminal = terminal->getId();
    port.collector = collector->getId();
    port.shuttle = shuttle->getId();
    for (Object* thing : {static_cast<Object*>(terminal), static_cast<Object*>(collector)})
    {
        gWorldManager->addObject(thing, true);
        gSpatialIndexManager->createInWorld(thing);
    }
    gWorldManager->addObject(shuttle, true);
    gWorldManager->addShuttle(shuttle);
    gSpatialIndexManager->createInWorld(shuttle);
    mPorts[house->getId()] = port;
    gTravelMapHandler->addPort(gWorldManager->getZoneId(), port.name, terminal->mPosition, port.arrival);
    LOG(INFO) << "Cities: the shuttleport of " << port.name << " is open";
}

void PlayerCityManager::_hidePort(uint64 structure)
{
    auto found = mPorts.find(structure);
    if (found == mPorts.end())
    {
        return;
    }
    const Port port = found->second;
    mPorts.erase(found);
    gTravelMapHandler->removePort(gWorldManager->getZoneId(), port.name);
    if (Shuttle* shuttle = dynamic_cast<Shuttle*>(gWorldManager->getObjectById(port.shuttle)))
    {
        gWorldManager->removeShuttle(shuttle);
    }
    for (uint64 id : {port.shuttle, port.collector, port.terminal})
    {
        if (Object* thing = gWorldManager->getObjectById(id))
        {
            gSpatialIndexManager->RemoveObjectFromWorld(thing);
            gWorldManager->destroyObject(thing);
        }
    }
}

int32 PlayerCityManager::travelFee(const std::string& port) const
{
    for (const auto& one : mPorts)
    {
        if (one.second.name == port)
        {
            for (const auto& city : mCities)
            {
                if (city.second.structures.count(one.first))
                {
                    return city.second.travelFee;
                }
            }
        }
    }
    return 0;
}

// A tax for the treasury; once more if the city is just counting.
void PlayerCityManager::_earn(uint32 city, const std::string& kind, int64 amount, uint64 who, int tries) const
{
    mDatabase->executePreparedAsync(std::string("INSERT INTO ") + mDatabase->galaxy() + ".city_ledger (city_id, kind, credits, character_id) VALUES (?, ?, ?, ?)",
        {std::to_string(city), kind, std::to_string(amount), std::to_string(who)}, [=] (DatabaseResult* result)
    {
        if (!result && tries > 1)
        {
            _earn(city, kind, amount, who, tries - 1);
        }
        else if (!result)
        {
            LOG(WARNING) << "Cities: " << amount << " credits (" << kind << ") for " << city << " could not be written";
        }
    });
}

// "You pay a tax of %DI credits to the local City Travel Authority."
void PlayerCityManager::feePaid(const std::string& port, int32 credits, const PlayerObject* player) const
{
    for (const auto& one : mPorts)
    {
        for (const auto& city : mCities)
        {
            if (credits > 0 && one.second.name == port && city.second.structures.count(one.first))
            {
                _earn(city.first, "travel", credits, player->getId());
                _say(const_cast<PlayerObject*>(player), "city_ticket_pay", "", "", credits);
                return;
            }
        }
    }
}

bool PlayerCityManager::isBannedAtPort(uint64 character, uint32 planet, const std::string& port) const
{
    for (const auto& one : mCities)
    {
        if (one.second.planet == planet && one.second.name == port && one.second.isBanned(character))
        {
            return true;
        }
    }
    return false;
}

//=============================================================================
//
// Garages: those of the cities, and those of the towns (parking_garage)

// owner: the city it belongs to, NULL for a town's
bool PlayerCityManager::_garageNear(const glm::vec3& place, const City** owner) const
{
    const float range = static_cast<float>(mBook.setting("garage_range", 64));
    for (const auto& one : mCities)
    {
        for (const auto& structure : one.second.structures)
        {
            const CityStructureKind* kind = mBook.structure(structure.second.type);
            if (one.second.planet == gWorldManager->getZoneId() && kind && kind->kind == "garage" && common::CityDistance(place.x, place.z, structure.second.x, structure.second.z) <= range)
            {
                if (owner)
                {
                    *owner = &one.second;
                }
                return true;
            }
        }
    }
    return std::any_of(mTownGarages.begin(), mTownGarages.end(), [&] (const glm::vec2& garage) { return common::CityDistance(place.x, place.z, garage.x, garage.y) <= range; });
}

void PlayerCityManager::_askRepair(PlayerObject* player, MountObject* vehicle)
{
    const City* city = NULL;
    if (!_garageNear(player->getWorldPosition(), &city) || vehicle->owner() != player->getId())
    {
        _say(player, "pet/pet_menu:garage_out_of_range");
        return;
    }
    if (city && city->isBanned(player->getId()))
    {
        _say(player, "garage_banned");
        return;
    }
    const int32 now = vehicle->getHam()->getPropertyValue(HamBar_Health, HamProperty_CurrentHitpoints);
    const int32 whole = vehicle->getHam()->getPropertyValue(HamBar_Health, HamProperty_MaxHitpoints);
    if (now >= whole)
    {
        _say(player, "pet/pet_menu:undamaged_vehicle");
        return;
    }
    if (now < 1)
    {
        _say(player, "pet/pet_menu:cannot_repair_disabled");
        return;
    }
    const int64 price = std::max<int64>((whole - now) * mBook.setting("repair_price", 1), 1);
    const int64 fee = city ? common::CityShare(price, city->garageFee) : 0;
    const int64 has = static_cast<int64>(player->getInventory()->getCredits()) + dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank))->credits();
    Talk& talk = _open(player, Window::Repair, 0, 0);
    talk.about = vehicle->getId();
    talk.amount = price;
    gUIManager->createNewMessageBox(this, "cityRepair", "@pet/pet_menu:confirm_repairs_t", ("You have chosen to repair your vehicle. Please review the listed details and confirm your selection.\n\n"
        "Condition: " + std::to_string(now) + "/" + std::to_string(whole) + "\nRepair Cost: " + std::to_string(price) + " credits"
        + (fee ? "\nGarage Service Fee: " + std::to_string(fee) + " credits (" + std::to_string(city->garageFee) + "%)" : "")
        + "\nTotal Funds Available: " + std::to_string(has) + " credits").c_str(), player, SUI_Window_City, SUI_MB_YESNO);
}

void PlayerCityManager::_repair(PlayerObject* player, MountObject* vehicle, int64 seen)
{
    const City* city = NULL;
    const bool garage = _garageNear(player->getWorldPosition(), &city);
    VehicleController* controller = vehicle ? dynamic_cast<VehicleController*>(gWorldManager->getObjectById(vehicle->controller())) : NULL;
    if (!garage || !controller || vehicle->owner() != player->getId())
    {
        _say(player, garage ? "pet/pet_menu:err_repair_fail" : "pet/pet_menu:garage_out_of_range");
        return;
    }
    const int32 now = vehicle->getHam()->getPropertyValue(HamBar_Health, HamProperty_CurrentHitpoints);
    const int32 whole = vehicle->getHam()->getPropertyValue(HamBar_Health, HamProperty_MaxHitpoints);
    if (now >= whole || now < 1 || (city && city->isBanned(player->getId())))
    {
        _say(player, "pet/pet_menu:err_repair_fail");
        return;
    }
    const int64 price = std::max<int64>((whole - now) * mBook.setting("repair_price", 1), 1);
    const int64 fee = city ? common::CityShare(price, city->garageFee) : 0;
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    const int32 total = static_cast<int32>(price + fee);
    if (!player->getInventory()->updateCredits(-total) && !bank->updateCredits(-total))
    {
        gMessageLib->SendSystemMessage((L"You lack the " + std::to_wstring(total) + L" credits required to repair your vehicle.").c_str(), player);
        return;
    }
    if (price != seen)
    {
        _say(player, "pet/pet_menu:repair_condition_changed", "", "", total);
    }
    vehicle->getHam()->setPropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, whole);
    gMessageLib->sendCurrentHitpointDeltasCreo6_Single(vehicle, HamBar_Health);
    // vehicles keep their attributes in a table of their own
    const std::string condition = std::to_string(whole) + "/" + std::to_string(whole);
    controller->setAttribute("condition", condition);
    Database* db = gWorldManager->getDatabase();
    db->executePreparedAsync(0, 0, "UPDATE " + std::string(db->galaxy()) + ".vehicle_attributes SET attribute_value = ? WHERE vehicles_id = "
        + std::to_string(controller->getId()) + " AND attribute_id = " + std::to_string(gWorldManager->getAttributeId(BString("condition").getCrc())), {condition});
    gMessageLib->SendSystemMessage(OutOfBand("base_player", "prose_pay_acct_success", "", "", "", "", "money/acct_n", "vehiclerepairs", total), player);
    if (fee)
    {
        _earn(city->id, "garage", fee, player->getId());
    }
}

//=============================================================================
//
// /find: a waypoint to the nearest place of a kind on the planetary map

void PlayerCityManager::find(PlayerObject* player, const std::string& typed)
{
    const std::string wanted = common::GuildLowered(common::GuildText(typed));
    if (!wanted.empty())
    {
        for (const MapCategory& category : mapCategories())
        {
            if (wanted == category.name)
            {
                _findPlace(player, wanted);
                return;
            }
        }
        _say(player, "base_player:prose_find_unknown_arg", "", typed);
        return;
    }
    Talk& talk = _open(player, Window::Find, 0, 0);
    std::vector<std::string> rows;
    for (const MapCategory& category : mapCategories())
    {
        rows.push_back(textOf(category));
        talk.rows.push_back(1);
        talk.keys.push_back(category.name);
    }
    _list(player, "@base_player:find_title", "@base_player:find_prompt", rows, true);
}

void PlayerCityManager::_findPlace(PlayerObject* player, const std::string& name)
{
    const uint64 who = player->getId();
    const auto category = std::find_if(mapCategories().begin(), mapCategories().end(), [&name] (const MapCategory& one) { return name == one.name; });
    if (category == mapCategories().end())
    {
        return;
    }
    const MapCategory wanted = *category;
    mDatabase->executePreparedAsync(std::string("CALL ") + mDatabase->galaxy() + ".sp_PlanetaryMapLocations(?)", {gWorldManager->getPlanetNameThis()}, [this, who, wanted] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(who));
        if (!player || !player->isConnected())
        {
            return;
        }
        if (!result || !result->getResultSet())
        {
            _say(player, "base_player:find_general_error");
            return;
        }
        const glm::vec3 here = player->getWorldPosition();
        float nearest = -1;
        std::string place;
        glm::vec3 at;
        while (result->getResultSet()->next())
        {
            const int main = result->getResultSet()->getInt(5), sub = result->getResultSet()->getInt(6);
            const float x = static_cast<float>(result->getResultSet()->getDouble(3)), z = static_cast<float>(result->getResultSet()->getDouble(4));
            const float away = common::CityDistance(here.x, here.z, x, z);
            if (main == wanted.main && (!wanted.sub || sub == wanted.sub) && (nearest < 0 || away < nearest))
            {
                nearest = away;
                place = result->getResultSet()->getString(2).c_str();
                at = glm::vec3(x, 0, z);
            }
        }
        const std::string kind = textOf(wanted);
        if (nearest < 0)
        {
            _say(player, "base_player:prose_find_unfound", "", kind);
            return;
        }
        if (!player->getDataPad()->getCapacity())
        {
            _say(player, "base_player:find_datapad_full");
            return;
        }
        player->getDataPad()->requestNewWaypoint(place.c_str(), at, gWorldManager->getZoneId(), Waypoint_blue);
        _say(player, "base_player:prose_find_set", "", kind);
    }, true);
}

//=============================================================================
//
// /registerWithLocation: "Dancers, doctors and musicians register with an inactive location on the planetary map, and have it show as active, or 'manned'." Healers in medical
// centers; dancers and musicians in cantinas, taverns, hotels, theaters, players' medical centers and city halls (swganh wiki).

void PlayerCityManager::registerHere(PlayerObject* player)
{
    BuildingObject* building = NULL;
    if (CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId())))
    {
        building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId()));
    }
    const bool heals = player->getSkillModValue(SMod_healing_wound_treatment) > 0;
    const bool plays = player->getSkillModValue(SMod_healing_dance_wound) > 0 || player->getSkillModValue(SMod_healing_music_wound) > 0;
    const std::string model = building ? building->getModelString().getAnsi() : "";
    const HouseObject* house = dynamic_cast<const HouseObject*>(building);
    auto has = [&model] (const char* word) { return model.find(word) != std::string::npos; };
    const bool hospital = has("hospital") || has("medical");
    const bool stage = has("cantina") || has("tavern") || has("hotel") || has("theater") || (house && (has("hospital") || has("cityhall")));
    if (!building || !((heals && hospital) || (plays && stage)))
    {
        _say(player, "faction/faction_hq/faction_hq_response:no_support");
        return;
    }
    const std::string db = std::string(mDatabase->galaxy()) + ".";
    const std::string planet = std::to_string(gWorldManager->getZoneId());
    const uint64 who = player->getId();
    const bool own = house != NULL;
    auto done = [this, who, own] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(who));
        if (player && player->isConnected())
        {
            const bool written = result && result->getChangedRows() > 0;
            _say(player, std::string("faction/faction_hq/faction_hq_response:") + (written ? "success" : own ? "already_registered" : "cannot_register"));
        }
    };
    if (house)
    {
        mDatabase->executePreparedAsync("INSERT INTO " + db + "map_manned (character_id, place_id, planet_id) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE place_id = VALUES(place_id), planet_id = VALUES(planet_id)",
            {std::to_string(who), std::to_string(building->getId()), planet}, done);
        return;
    }
    // the towns' places on the map aren't tied to buildings: the nearest one of the kind
    mDatabase->executePreparedAsync("INSERT INTO " + db + "map_manned (character_id, place_id, planet_id) SELECT ?, m.id, m.planet_id FROM " + db + "planetmap m INNER JOIN " + db
        + "planetmapcategory c ON (c.id = m.category_id) WHERE m.planet_id = ? AND c.main IN (3, 12, 13, 27, 51) AND POW(m.x - ?, 2) + POW(m.z - ?, 2) < 14400"
        " ORDER BY POW(m.x - ?, 2) + POW(m.z - ?, 2) LIMIT 1 ON DUPLICATE KEY UPDATE place_id = VALUES(place_id), planet_id = VALUES(planet_id)",
        {std::to_string(who), planet, std::to_string(building->mPosition.x), std::to_string(building->mPosition.z), std::to_string(building->mPosition.x), std::to_string(building->mPosition.z)}, done);
}
