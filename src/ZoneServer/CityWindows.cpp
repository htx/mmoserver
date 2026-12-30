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
#include "BuildingObject.h"
#include "CellObject.h"
#include "ContainerManager.h"
#include "HouseObject.h"
#include "Inventory.h"
#include "Item.h"
#include "MountObject.h"
#include "PlayerObject.h"
#include "RadialMenu.h"
#include "SpatialIndexManager.h"
#include "StructureManager.h"
#include "Terminal.h"
#include "UIManager.h"
#include "UITransferBox.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <cstdio>
#include <ctime>

using common::City;
using common::CityObject;
using common::CityStructureKind;
using common::CityThing;

namespace {
// how long a hall that is being placed keeps its name, in seconds: it becomes a city sooner, or the placement has failed
const int64 kComingTime = 120;
// As far as the client offers the terminal's entries (datatables/player/radial_menu.iff).
const float kTerminalRange = 16.0f;
// "Make sure they are standing within 10 meters of the city terminal"
const float kMilitiaRange = 10.0f;

// The client has numbers for most of a city's entries (212 to 229); for the rest there are those that are free for a server.
const RadialIdentifier kMenu_Info			= radId_cityAdmin1;
const RadialIdentifier kMenu_Upkeep			= radId_cityAdmin2;
const RadialIdentifier kMenu_Revoke			= radId_cityAdmin3;
const RadialIdentifier kMenu_Zoning			= radId_cityAdmin4;
const RadialIdentifier kMenu_Specialization	= radId_cityAdmin5;
const RadialIdentifier kMenu_Race			= radId_serverMenu1;
const RadialIdentifier kMenu_Standings		= radId_serverMenu2;
const RadialIdentifier kMenu_Vote			= radId_serverMenu3;
const RadialIdentifier kMenu_Run			= radId_serverMenu4;
// at what the mayor has placed or can place
const RadialIdentifier kMenu_Remove			= radId_serverMenu5;
const RadialIdentifier kMenu_Align			= radId_serverMenu6;
const RadialIdentifier kMenu_North			= radId_serverMenu7;
const RadialIdentifier kMenu_East			= radId_serverMenu8;
const RadialIdentifier kMenu_South			= radId_serverMenu9;
const RadialIdentifier kMenu_West			= radId_serverMenu10;
const RadialIdentifier kMenu_Place			= radId_cityAdmin6;
const RadialIdentifier kMenu_Repair			= radId_serverMenu1;

int64 seconds()
{
    return static_cast<int64>(time(NULL));
}

bool canAct(PlayerObject* player)
{
    return player && player->isConnected() && !player->isIncapacitated() && !player->isDead();
}

BuildingObject* buildingOf(const Object* object)
{
    CellObject* cell = object ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(object->getParentId())) : NULL;
    return cell ? dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
}

std::string credits(int64 amount)
{
    return std::to_string(amount) + " credits";
}

// The client's names for them (city.stf), where they stand within a line of text and so can't be references.
const char* rankName(int rank)
{
    static const char* const names[] = {"New City", "Outpost", "Village", "Township", "City", "Metropolis"};
    return names[std::min(std::max(rank, 0), 5)];
}

std::string specializationName(const std::string& name)
{
    static const std::map<std::string, std::string> names = {{"", "None"}, {"sample_rich", "Sample Rich"}, {"industry", "Manufacturing Center"}, {"research", "Research Center"},
        {"cloning", "Clone Lab"}, {"missions", "Improved Job Market"}, {"entertainer", "Entertainment District"}, {"doctor", "Medical Center"}, {"stronghold", "Stronghold"},
        {"master_manufacturing", "Industrial Society"}, {"master_healing", "Scientific Society"}};
    auto found = names.find(name);
    return found == names.end() ? name : found->second;
}

// The names of structures come from the client's files; in a line with more words there is only room for these.
std::string structureName(const std::string& name, const std::string& kind)
{
    static const std::map<std::string, std::string> names = {{"cityhall", "City Hall"}, {"bank", "Bank"}, {"garage", "Garage"}, {"cloning", "Cloning Facility"}, {"shuttleport", "Shuttleport"},
        {"small_garden", "Small Garden"}, {"medium_garden", "Medium Garden"}, {"large_garden", "Large Garden"}};
    auto found = names.find(kind);
    const std::string type = found == names.end() ? "Structure" : found->second;
    return name.empty() ? type : name + " (" + type + ")";
}

std::string thingName(const CityThing& thing)
{
    if (thing.kind == common::CityThing_Terminal)
    {
        static const std::map<std::string, std::string> names = {{"mt_generic", "General Missions"}, {"mt_artisan", "Artisan Missions"}, {"mt_entertainer", "Entertainer Missions"},
            {"mt_scout", "Scout Missions"}, {"mt_bounty", "Bounty Hunter Missions"}, {"mt_bounty_droid", "Bounty Hunter Droids"}, {"mt_rebel", "Rebel Missions"}, {"mt_imperial", "Imperial Missions"}};
        auto found = names.find(thing.text);
        return found == names.end() ? thing.text : found->second;
    }
    std::string name = thing.kind == common::CityThing_Trainer ? "trainer: " + thing.text.substr(3) : thing.name;
    std::replace(name.begin(), name.end(), '_', ' ');
    name[0] = static_cast<char>(toupper(name[0]));
    return name;
}

std::string condition(uint32 damage, uint32 whole)
{
    return std::to_string(damage >= whole ? 0 : (whole - damage) * 100 / whole) + "%";
}
}

//=============================================================================
//
// The terminals in a city hall

const City* PlayerCityManager::_cityOfHall(const Object* terminal) const
{
    BuildingObject* hall = buildingOf(terminal);
    for (const auto& one : mCities)
    {
        if (hall && one.second.hall == hall->getId())
        {
            return &one.second;
        }
    }
    return NULL;
}

bool PlayerCityManager::_inReach(const PlayerObject* player, const Object* thing) const
{
    BuildingObject* building = thing ? buildingOf(player) : NULL;
    return building && building == buildingOf(thing) && glm::distance(player->mPosition, thing->mPosition) <= kTerminalRange;
}

bool PlayerCityManager::refuses(PlayerObject* player, const Object* terminal) const
{
    if (!player || !terminal || mCities.empty() || !isBannedAt(player->getId(), terminal->getWorldPosition()))
    {
        return false;
    }
    // in one of its buildings, or beside it
    const bool own = civicKind(buildingOf(terminal)) || std::any_of(mRaised.begin(), mRaised.end(), [terminal] (const std::pair<const uint64, std::vector<uint64> >& one)
    {
        return std::find(one.second.begin(), one.second.end(), const_cast<Object*>(terminal)->getId()) != one.second.end();
    });
    if (own)
    {
        _say(player, "banned_services");
    }
    return own;
}

RadialMenu* PlayerCityManager::menuFor(PlayerObject* player, Object* terminal)
{
    RadialMenu* menu = new RadialMenu();
    menu->addItem(1, 0, radId_examine, radAction_Default, "");
    const City* city = _cityOfHall(terminal);
    if (!city || city->isBanned(player->getId()))
    {
        return menu;
    }
    const uint64 who = player->getId();
    const common::CityCitizen* citizen = city->citizen(who);
    uint8 next = 2;
    if (static_cast<TangibleObject*>(terminal)->getTangibleType() == TanType_CityVoteTerminal)
    {
        const uint8 race = next++;
        menu->addItem(race, 0, kMenu_Race, radAction_ObjCallback, "@city/city:mayoral_race");
        menu->addItem(next++, race, kMenu_Standings, radAction_ObjCallback, "@city/city:mayoral_standings");
        menu->addItem(next++, race, kMenu_Vote, radAction_ObjCallback, "@city/city:mayoral_vote");
        menu->addItem(next++, race, kMenu_Run, radAction_ObjCallback, citizen && citizen->candidate ? "@city/city:mayoral_unregister" : "@city/city:mayoral_register");
        return menu;
    }

    const uint8 info = next++;
    menu->addItem(info, 0, kMenu_Info, radAction_ObjCallback, "@city/city:city_info");
    menu->addItem(next++, info, radId_cityStatus, radAction_ObjCallback, "@city/city:city_status");
    menu->addItem(next++, info, radId_cityCitizens, radAction_ObjCallback, "@city/city:city_citizens");
    menu->addItem(next++, info, radId_cityStructures, radAction_ObjCallback, "@city/city:city_structures");
    menu->addItem(next++, info, radId_cityRank, radAction_ObjCallback, "@city/city:city_rank");
    menu->addItem(next++, info, kMenu_Upkeep, radAction_ObjCallback, "@city/city:city_maint");
    menu->addItem(next++, info, radId_cityTreasury, radAction_ObjCallback, "@city/city:treasury_status");
    menu->addItem(next++, info, radId_cityTreasuryDeposit, radAction_ObjCallback, "@city/city:treasury_deposit");
    if (citizen && city->mayor != who)
    {
        menu->addItem(next++, info, kMenu_Revoke, radAction_ObjCallback, "@city/city:revoke_citizenship");
    }
    if (city->mayor == who)
    {
        const uint8 management = next++;
        menu->addItem(management, 0, radId_cityManagement, radAction_ObjCallback, "@city/city:city_management");
        menu->addItem(next++, management, radId_cityName, radAction_ObjCallback, "@city/city:city_name");
        menu->addItem(next++, management, radId_cityRegister, radAction_ObjCallback, city->registered ? "@city/city:city_unregister" : "@city/city:city_register");
        menu->addItem(next++, management, kMenu_Zoning, radAction_ObjCallback, city->zoned ? "@city/city:unzone" : "@city/city:zone");
        menu->addItem(next++, management, radId_cityMilitia, radAction_ObjCallback, "@city/city:city_militia");
        menu->addItem(next++, management, radId_cityTaxes, radAction_ObjCallback, "@city/city:treasury_taxes");
        menu->addItem(next++, management, radId_cityTreasuryWithdraw, radAction_ObjCallback, "@city/city:treasury_withdraw");
        menu->addItem(next++, management, kMenu_Specialization, radAction_ObjCallback, "@city/city:city_specializations");
    }
    return menu;
}

void PlayerCityManager::menuChosen(PlayerObject* player, Object* terminal, uint32 item)
{
    if (!canAct(player) || item == radId_examine)
    {
        return;
    }
    if (!_inReach(player, terminal))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return;
    }
    const City* city = _cityOfHall(terminal);
    if (!city)
    {
        gMessageLib->SendSystemMessage(L"This city hall belongs to no city yet. Please try again in a moment.", player);
        return;
    }
    const uint64 who = player->getId();
    const uint64 at = terminal->getId();
    if (city->isBanned(who))
    {
        _say(player, "youre_city_banned");
        return;
    }
    if (static_cast<TangibleObject*>(terminal)->getTangibleType() == TanType_CityVoteTerminal)
    {
        const common::CityCitizen* citizen = city->citizen(who);
        switch (item)
        {
        case kMenu_Vote:
            if (!citizen)
            {
                _say(player, "vote_noncitizen");
                return;
            }
            _showVotes(player, at, *city, true);
            return;
        case kMenu_Run:
            if (!citizen)
            {
                _say(player, "register_noncitizen");
            }
            else if (!citizen->candidate && !player->checkSkill(623))   // social_politician_novice
            {
                _say(player, "register_nonpolitician");
            }
            else if (!citizen->candidate && _cityOfMayor(who) && _cityOfMayor(who) != city)
            {
                _say(player, "already_mayor");
            }
            else
            {
                _ask(player, common::CityRequest_Candidate, city->id, 0, citizen->candidate ? 0 : 1);
            }
            return;
        case kMenu_Race:
        case kMenu_Standings:
            _showVotes(player, at, *city, false);
            return;
        default:
            return;
        }
    }

    switch (item)
    {
    case kMenu_Info:
    case radId_cityStatus:			_showStatus(player, at, *city); return;
    case radId_cityCitizens:		_showCitizens(player, at, *city); return;
    case radId_cityStructures:		_showStructures(player, at, *city); return;
    case radId_cityRank:			_showRank(player, at, *city); return;
    case kMenu_Upkeep:				_showUpkeep(player, at, *city); return;
    case radId_cityTreasury:		_showTreasury(player, at, *city); return;
    case radId_cityTreasuryDeposit:
    {
        const int64 has = static_cast<int64>(player->getInventory()->getCredits()) + dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank))->credits();
        if (has < 1)
        {
            _say(player, "no_money");
            return;
        }
        _open(player, Window::Deposit, at, city->id);
        gUIManager->createNewTransferBox(this, "cityDeposit", "@city/city:treasury_deposit", "@city/city:treasury_deposit_d", "@city/city:total_funds", "@city/city:treasury",
            static_cast<uint32>(std::min<int64>(has, mBook.setting("deposit_most", 10000000))), 0, player, SUI_Window_City);
        return;
    }
    case kMenu_Revoke:
        if (city->citizen(who) && city->mayor != who)
        {
            _open(player, Window::Revoke, at, city->id);
            _question(player, "@city/city:revoke_cit_t", "@city/city:revoke_cit_d");
        }
        return;
    default:
        break;
    }

    // the mayor's
    if (city->mayor != who)
    {
        return;
    }
    switch (item)
    {
    case radId_cityName:
        _open(player, Window::NewName, at, city->id);
        _input(player, "@city/city:city_name_new_t", "@city/city:city_name_new_d", common::kLongestCityName);
        break;
    case radId_cityRegister:
        if (!city->registered && !_knows(player, "city_map"))
        {
            _say(player, "cant_register");
            return;
        }
        if (!city->registered && city->rank < mBook.setting("registration_rank", 3))
        {
            _say(player, "cant_register_rank");
            return;
        }
        _open(player, Window::Register, at, city->id).amount = city->registered ? 0 : 1;
        _question(player, city->registered ? "@city/city:unregister_t" : "@city/city:register_t", city->registered ? "@city/city:unregister_d" : "@city/city:register_d");
        break;
    case kMenu_Zoning:
        if (!player->checkSkill(623))
        {
            _say(player, "zoning_skill");
            return;
        }
        if (city->zoned)
        {
            _ask(player, common::CityRequest_Zoning, city->id, 0, 0);
            return;
        }
        _open(player, Window::Zoning, at, city->id);
        _question(player, "@city/city:zoning_t", "@city/city:zoning_d");
        break;
    case radId_cityMilitia:
        if (!_knows(player, "manage_militia"))
        {
            _say(player, "cant_militia");
            return;
        }
        _showMilitia(player, at, *city);
        break;
    case radId_cityTaxes:
        if (!_knows(player, "manage_taxes"))
        {
            _say(player, "cant_tax");
            return;
        }
        if (city->rank < mBook.setting("tax_rank", 2))
        {
            _say(player, "no_rank_taxes");
            return;
        }
        _showTaxes(player, at, *city);
        break;
    case radId_cityTreasuryWithdraw:
        if (city->withdrawn + mBook.setting("withdraw_seconds", common::kCityDay) > seconds())
        {
            _say(player, "withdraw_daily");
            return;
        }
        _open(player, Window::Withdraw, at, city->id);
        _input(player, "@city/city:treasury_withdraw", "@city/city:treasury_withdraw_prompt", 9);
        break;
    case radId_cityManagement:
    case kMenu_Specialization:
        if (item == kMenu_Specialization)
        {
            _showSpecializations(player, at, *city);
        }
        break;
    default:
        break;
    }
}

//=============================================================================
//
// Windows. A player has one of them at a time: a new one closes the old one (UIManager), and its answer isn't waited for any more.

PlayerCityManager::Talk& PlayerCityManager::_open(PlayerObject* player, Window window, uint64 terminal, uint32 city)
{
    Talk& talk = mTalks[player->getId()];
    talk = Talk();
    talk.window = window;
    talk.terminal = terminal;
    talk.city = city;
    return talk;
}

void PlayerCityManager::_list(PlayerObject* player, const std::string& title, const std::string& prompt, const std::vector<std::string>& rows, bool choose)
{
    BStringVector items;
    for (const std::string& row : rows)
    {
        items.push_back(row.c_str());
    }
    gUIManager->createNewListBox(this, "cityList", title.c_str(), prompt.c_str(), items, player, SUI_Window_City, choose ? SUI_LB_OKCANCEL : SUI_LB_OK);
}

void PlayerCityManager::_input(PlayerObject* player, const std::string& title, const std::string& prompt, size_t longest)
{
    gUIManager->createNewInputBox(this, "cityInput", title.c_str(), prompt.c_str(), BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_City, static_cast<uint16>(longest));
}

void PlayerCityManager::_question(PlayerObject* player, const std::string& title, const std::string& prompt)
{
    gUIManager->createNewMessageBox(this, "cityQuestion", title.c_str(), prompt.c_str(), player, SUI_Window_City, SUI_MB_YESNO);
}

void PlayerCityManager::_showStatus(PlayerObject* player, uint64 terminal, const City& city)
{
    int port = 0;
    for (const auto& one : city.structures)
    {
        const CityStructureKind* kind = mBook.structure(one.second.type);
        port += kind && kind->kind == "shuttleport" ? 1 : 0;
    }
    const std::vector<std::string> rows = {
        "Name: " + city.name,
        "Mayor: " + city.mayorName,
        "Founded by: " + city.founder,
        "Location: " + std::to_string(static_cast<int>(city.x)) + ", " + std::to_string(static_cast<int>(city.z)),
        "Radius: " + std::to_string(mBook.rank(city.rank).radius) + "m",
        "Citizenship: " + std::to_string(city.citizens.size()),
        "Structures: " + std::to_string(city.structures.size() + city.objects.size()),
        "Specialization: " + specializationName(city.specialization),
        "Income Tax: " + credits(city.incomeTax),
        "Property Tax: " + std::to_string(city.propertyTax) + "%",
        "Sales Tax: " + std::to_string(city.salesTax) + "%",
        port ? "Travel Cost: " + credits(city.travelFee) : "Travel Cost: No shuttleport",
        "Garage Service Fee: " + std::to_string(city.garageFee) + "%"
    };
    _open(player, Window::Status, terminal, city.id);
    _list(player, "@city/city:city_info_t", "@city/city:city_info_d", rows, false);
}

void PlayerCityManager::_showCitizens(PlayerObject* player, uint64 terminal, const City& city)
{
    std::vector<std::string> rows;
    for (const auto& one : city.citizens)
    {
        rows.push_back(one.second.name + (city.isMilitia(one.first) ? " (Militia)" : ""));
    }
    std::sort(rows.begin(), rows.end());
    rows.insert(rows.begin(), "Registered Citizens: " + std::to_string(city.citizens.size()));
    _open(player, Window::Citizens, terminal, city.id);
    _list(player, "@city/city:citizen_list_t", "@city/city:citizen_list_d", rows, false);
}

void PlayerCityManager::_showStructures(PlayerObject* player, uint64 terminal, const City& city)
{
    std::vector<std::string> rows;
    for (const auto& one : city.structures)
    {
        const CityStructureKind* kind = mBook.structure(one.second.type);
        PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(one.first));
        rows.push_back(structureName(one.first == city.hall ? "" : one.second.name, kind ? kind->kind : "") + " - Condition: "
            + condition(one.second.damage, structure ? structure->getMaxCondition() : 1000) + (one.second.invalidSince ? " (not supported by the city's rank)" : ""));
    }
    for (const auto& one : city.objects)
    {
        const CityThing* thing = mBook.thing(one.second.thing);
        rows.push_back((thing ? thingName(*thing) : std::string("Object")) + " (" + std::to_string(static_cast<int>(one.second.x)) + ", " + std::to_string(static_cast<int>(one.second.z)) + ")");
    }
    _open(player, Window::Structures, terminal, city.id);
    _list(player, "@city/city:structure_list_t", "@city/city:structure_list_d", rows, false);
}

void PlayerCityManager::_showRank(PlayerObject* player, uint64 terminal, const City& city)
{
    std::vector<std::string> rows = {
        "City Rank: " + std::to_string(city.rank) + " (" + rankName(city.state == common::CityState_New ? 0 : city.rank) + ")",
        "City Population: " + std::to_string(city.citizens.size()),
        "Pop. Req. for Current Rank: " + std::to_string(mBook.rank(city.rank).citizens),
        city.rank < common::kCityRanks ? "Pop. Req. for Next Rank: " + std::to_string(mBook.rank(city.rank + 1).citizens) : "Maximum City Rank Achieved",
        "Max Civic Structures: " + std::to_string(common::MostCivicStructures(mBook, city.rank)),
        "Max Decorations: " + std::to_string(common::MostCityThings(mBook, common::CityThing_Decoration, city.rank)),
        "Max Mission Terminals: " + std::to_string(common::MostCityThings(mBook, common::CityThing_Terminal, city.rank)),
        "Max Skill Trainers: " + std::to_string(common::MostCityThings(mBook, common::CityThing_Trainer, city.rank)),
        "@city/city:rank_enabled_structures"
    };
    // in the order of the client's texts
    static const char* const kinds[] = {"small_garden", "bank", "cantina", "medium_garden", "garage", "cloning", "hospital", "large_garden", "theater", "shuttleport"};
    for (const char* wanted : kinds)
    {
        for (const auto& one : mBook.structures)
        {
            if (one.second.kind == wanted && one.second.rank <= city.rank)
            {
                rows.push_back(std::string("@city/city:") + (std::string(wanted) == "cloning" ? "cloning_facility" : wanted));
                break;
            }
        }
    }
    _open(player, Window::Rank, terminal, city.id);
    _list(player, "@city/city:rank_info_t", "@city/city:rank_info_d", rows, false);
    _say(player, "city_update_eta", "", common::CityTimeLeft(city.nextUpdate - seconds()));
}

void PlayerCityManager::_showUpkeep(PlayerObject* player, uint64 terminal, const City& city)
{
    const common::CityUpkeep upkeep = common::UpkeepOf(city, mBook);
    std::vector<std::string> rows = {"City Hall: " + credits(upkeep.hall)};
    if (upkeep.over)
    {
        rows.push_back("You have " + std::to_string(upkeep.over) + " more civic structures than your cap of " + std::to_string(common::MostCivicStructures(mBook, city.rank)));
        rows.push_back("Civic Structure Penalty: " + credits(upkeep.penalty));
    }
    rows.push_back(city.registered ? "Map Registration: " + credits(upkeep.registration) : "Map Registration: Unregistered");
    rows.push_back("Specialization: " + specializationName(city.specialization) + (upkeep.specialization ? ": " + credits(upkeep.specialization) : ""));
    rows.push_back("Structures: " + credits(upkeep.structures));
    for (const auto& one : city.structures)
    {
        const CityStructureKind* kind = mBook.structure(one.second.type);
        if (kind && one.first != city.hall)
        {
            rows.push_back("  " + structureName(one.second.name, kind->kind) + ": " + credits(kind->upkeep));
        }
    }
    rows.push_back("Decorations: " + credits(upkeep.decorations));
    rows.push_back("Trainers & Terminals: " + credits(upkeep.others));
    rows.push_back("Total Maintenance: " + credits(upkeep.all()));
    rows.push_back("Next City Update: " + common::CityTimeLeft(city.nextUpdate - seconds()));
    _open(player, Window::Upkeep, terminal, city.id);
    _list(player, "@city/city:maint_info_t", "@city/city:maint_info_d", rows, false);
}

void PlayerCityManager::_showTreasury(PlayerObject* player, uint64 terminal, const City& city)
{
    const uint64 who = player->getId();
    const uint32 id = city.id;
    mDatabase->executePreparedAsync(std::string("SELECT p.treasury + IFNULL((SELECT SUM(l.credits) FROM ") + mDatabase->galaxy() + ".city_ledger l WHERE l.city_id = p.id AND l.counted = 0), 0) FROM "
        + mDatabase->galaxy() + ".player_cities p WHERE p.id = ?", {std::to_string(id)}, [this, who, id, terminal] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(who));
        const City* city = _city(id);
        if (!canAct(player) || !city || !result || !result->getResultSet() || !result->getResultSet()->next())
        {
            return;
        }
        const std::vector<std::string> rows = {
            "Treasury: " + credits(result->getResultSet()->getInt64(1)),
            "Income Tax: " + credits(city->incomeTax),
            "Property Tax: " + std::to_string(city->propertyTax) + "%",
            "Sales Tax: " + std::to_string(city->salesTax) + "%",
            "Travel Ticket Fee: " + credits(city->travelFee),
            "Garage Service Fee: " + std::to_string(city->garageFee) + "%"
        };
        _open(player, Window::Treasury, terminal, id);
        _list(player, "@city/city:treasury_balance_t", "@city/city:treasury_balance_d", rows, false);
    });
}

void PlayerCityManager::_showTaxes(PlayerObject* player, uint64 terminal, const City& city)
{
    Talk& talk = _open(player, Window::Taxes, terminal, city.id);
    static const std::map<std::string, std::string> names = {{"income", "Income Tax"}, {"property", "Property Tax"}, {"sales", "Sales Tax"}, {"travel", "Travel Ticket Fee"}, {"garage", "Garage Service Fee"}};
    std::vector<std::string> rows;
    for (const common::CityTaxKind& kind : common::CityTaxKinds())
    {
        const std::string name = kind.name;
        const std::string value = std::to_string(common::CityTax(city, name));
        rows.push_back(names.at(name) + ": " + value + (name == "income" || name == "travel" ? " credits" : "%"));
        talk.keys.push_back(name);
        talk.rows.push_back(1);
    }
    _list(player, "@city/city:adjust_taxes_t", "@city/city:adjust_taxes_d", rows, true);
}

void PlayerCityManager::_showMilitia(PlayerObject* player, uint64 terminal, const City& city)
{
    Talk& talk = _open(player, Window::Militia, terminal, city.id);
    std::vector<std::string> rows = {"@city/city:militia_new_t"};
    talk.rows.push_back(0);
    for (const auto& one : city.citizens)
    {
        if (one.second.militia && one.first != city.mayor)
        {
            rows.push_back(one.second.name);
            talk.rows.push_back(one.first);
        }
    }
    _list(player, "@city/city:militia_t", "@city/city:militia_d", rows, true);
}

void PlayerCityManager::_showSpecializations(PlayerObject* player, uint64 terminal, const City& city)
{
    if (city.rank < mBook.setting("specialization_rank", 3))
    {
        _say(player, "no_rank_spec");
        return;
    }
    std::vector<common::CitySpecialization> known;
    for (const auto& one : mBook.specializations)
    {
        if (_knows(player, "city_spec_" + one.first))
        {
            known.push_back(one.second);
        }
    }
    if (known.empty() && city.specialization.empty())
    {
        _say(player, "no_specs");
        return;
    }
    std::sort(known.begin(), known.end(), [] (const common::CitySpecialization& a, const common::CitySpecialization& b) { return a.order < b.order; });
    Talk& talk = _open(player, Window::Specializations, terminal, city.id);
    std::vector<std::string> rows = {"@city/city:null"};
    talk.keys.push_back("");
    talk.rows.push_back(1);
    for (const common::CitySpecialization& one : known)
    {
        rows.push_back("@city/city:city_spec_" + one.name);
        talk.keys.push_back(one.name);
        talk.rows.push_back(1);
    }
    _list(player, "@city/city:city_specs_t", "@city/city:city_specs_d", rows, true);
}

void PlayerCityManager::_showVotes(PlayerObject* player, uint64 terminal, const City& city, bool vote)
{
    const std::map<uint64, int> votes = common::CityVotes(city);
    if (vote && votes.empty())
    {
        _say(player, "no_candidates");
        return;
    }
    Talk& talk = _open(player, vote ? Window::Vote : Window::Standings, terminal, city.id);
    std::vector<std::pair<std::string, uint64> > sorted;
    for (const auto& one : votes)
    {
        sorted.push_back(std::make_pair(city.citizen(one.first)->name, one.first));
    }
    std::sort(sorted.begin(), sorted.end());
    std::vector<std::string> rows;
    if (vote)
    {
        rows.push_back("Abstain");
        talk.rows.push_back(0);
    }
    const common::CityCitizen* own = city.citizen(player->getId());
    for (const auto& one : sorted)
    {
        const std::string count = std::to_string(votes.at(one.second)) + (votes.at(one.second) == 1 ? " vote" : " votes");
        rows.push_back(one.first + (one.second == city.mayor ? " (Incumbent)" : "") + (vote ? (own && own->vote == one.second ? " (your vote)" : "") : ": " + count));
        talk.rows.push_back(one.second);
    }
    if (!vote)
    {
        if (rows.empty())
        {
            rows.push_back("@city/city:no_candidates");
        }
        const int64 now = seconds();
        const int64 closes = std::min(city.electionStart + common::CityBallotTime(mBook), city.electionEnd);
        // the client's list is as wide as 40 letters
        rows.push_back("Election ends: " + common::CityTimeLeft(city.electionEnd - now));
        rows.push_back(closes > now ? "Ballot open: " + common::CityTimeLeft(closes - now) : "The ballot is locked.");
    }
    _list(player, vote ? "@city/city:mayoral_vote_t" : "@city/city:mayoral_standings_t", vote ? "@city/city:mayoral_vote_d" : "@city/city:mayoral_standings_d", rows, vote);
}

//=============================================================================
//
// Mission terminals and trainers by command, decorations from the inventory

void PlayerCityManager::install(PlayerObject* player, common::CityThingKind kind)
{
    const City* city = cityOf(player);
    if (!city || city->mayor != player->getId())
    {
        _say(player, "not_in_city");
        return;
    }
    if (player->getParentId() && !civicKind(buildingOf(player)))
    {
        _say(player, "civic_only");
        return;
    }
    const int count = common::CountCityThings(*city, mBook, kind);
    const int most = common::MostCityThings(mBook, kind, city->rank);
    if (count >= most)
    {
        _say(player, kind == common::CityThing_Trainer ? "no_more_trainers" : "no_more_mt");
        return;
    }
    std::vector<const CityThing*> things;
    for (const auto& one : mBook.things)
    {
        if (one.second.kind == kind)
        {
            things.push_back(&one.second);
        }
    }
    std::sort(things.begin(), things.end(), [] (const CityThing* a, const CityThing* b) { return a->order < b->order; });
    Talk& talk = _open(player, Window::Install, 0, city->id);
    std::vector<std::string> rows;
    for (const CityThing* thing : things)
    {
        rows.push_back("@city/city:" + thing->text);
        talk.rows.push_back(thing->id);
    }
    rows.push_back(std::string(kind == common::CityThing_Trainer ? "Current Trainer Count: " : "Current Terminal Count: ") + std::to_string(count) + " / " + std::to_string(most));
    talk.rows.push_back(0);
    _list(player, kind == common::CityThing_Trainer ? "@city/city:trainer_n" : "@city/city:job_n", kind == common::CityThing_Trainer ? "@city/city:trainer_d" : "@city/city:job_d", rows, true);
}

// "at your current location and rotation (facing)"; decorations face north
void PlayerCityManager::_placeThing(PlayerObject* player, uint32 which, uint64 item)
{
    const City* city = cityOf(player);
    const CityThing* thing = mBook.thing(which);
    if (!thing || !city || city->mayor != player->getId())
    {
        _say(player, "not_in_city");
        return;
    }
    if (!thing->ability.empty() && !_knows(player, thing->ability))
    {
        _say(player, thing->kind == common::CityThing_Decoration ? "no_skill_deco" : "no_factional");
        return;
    }
    const bool decoration = thing->kind == common::CityThing_Decoration;
    if (player->checkIfMounted() || (player->getParentId() && (decoration || !civicKind(buildingOf(player)))))
    {
        _say(player, "civic_only");
        return;
    }
    if (common::CountCityThings(*city, mBook, thing->kind) >= common::MostCityThings(mBook, thing->kind, city->rank))
    {
        _say(player, decoration ? "no_more_decos" : thing->kind == common::CityThing_Trainer ? "no_more_trainers" : "no_more_mt");
        return;
    }
    const float apart = static_cast<float>(mBook.setting("decoration_distance", 8));
    if (decoration && gStructureManager->places().isNear(player->mPosition, apart, true))
    {
        // which one it is: the nearest of the city's, or a structure without a name
        std::string name = "a structure";
        float nearest = 200;
        for (const auto& one : city->structures)
        {
            const float away = common::CityDistance(player->mPosition.x, player->mPosition.z, one.second.x, one.second.z);
            if (away < nearest)
            {
                nearest = away;
                name = _typeName(one.second);
            }
        }
        _say(player, "deco_too_close", "", nearest < 50 ? name : "a structure");
        return;
    }
    const glm::vec3 place = player->mPosition;
    const glm::quat facing = decoration ? glm::quat(1, 0, 0, 0) : player->mDirection;
    char where[160];
    snprintf(where, sizeof(where), "%.3f %.3f %.3f %.5f %.5f %llu", place.x, place.y, place.z, facing.y, facing.w, static_cast<unsigned long long>(player->getParentId()));
    if (decoration)
    {
        // He hasn't got it from now on: nobody can do anything else with it. If the city doesn't get it (_watch) he has it again.
        Item* thingItem = dynamic_cast<Item*>(gWorldManager->getObjectById(item));
        if (!thingItem || thingItem->getParentId() != player->getInventory()->getId() || player->getTrade()->isOffered(thingItem))
        {
            return;
        }
        gContainerManager->removeObject(thingItem, player->getInventory());
        gWorldManager->destroyObject(thingItem);
        mGoing[item] = std::make_pair(player->getId(), seconds());
    }
    _ask(player, common::CityRequest_Place, city->id, item, which, "", where);
}

//=============================================================================
//
// What the mayor can do with what stands in his city, at the thing itself

void PlayerCityManager::addToMenu(PlayerObject* player, Object* object)
{
    if (!mLoaded || !player || !object)
    {
        return;
    }
    std::vector<std::pair<RadialIdentifier, std::string> > entries;
    bool align = false;

    if (!mCities.empty())
    {
        const City* city = cityOf(player);
        if (city && city->mayor == player->getId())
        {
            for (const auto& one : city->objects)
            {
                auto shown = mShown.find(one.first);
                const CityThing* thing = mBook.thing(one.second.thing);
                if (thing && shown != mShown.end() && shown->second == object->getId())
                {
                    align = thing->kind == common::CityThing_Decoration;
                    entries.push_back(std::make_pair(kMenu_Remove, "@city/city:mt_remove"));
                    break;
                }
            }
            Item* item = entries.empty() ? dynamic_cast<Item*>(object) : NULL;
            if (item && item->getParentId() == player->getInventory()->getId() && mBook.thing(1000 + item->getItemType()))
            {
                entries.push_back(std::make_pair(kMenu_Place, "@city/city:place"));
            }
        }
    }
    MountObject* vehicle = dynamic_cast<MountObject*>(object);
    if (vehicle && vehicle->owner() == player->getId() && _garageNear(player->getWorldPosition()))
    {
        entries.push_back(std::make_pair(kMenu_Repair, "@pet/pet_menu:menu_repair_vehicle"));
    }
    if (entries.empty())
    {
        return;
    }

    // Without a menu of ours there the client's own is taken, as it has sent it.
    RadialMenuPtr menu = object->getRadialMenu();
    uint8 next = 1;
    if (!menu)
    {
        menu = RadialMenuPtr(new RadialMenu());
        if (object->getMenuList())
        {
            for (MenuItem* one : *object->getMenuList())
            {
                menu->addItem(one->sItem, one->sSubMenu, static_cast<RadialIdentifier>(one->sIdentifier), one->sOption, "");
                next = std::max<uint8>(next, one->sItem + 1);
            }
        }
        object->setRadialMenu(menu);
    }
    else
    {
        for (RadialMenuItem* one : *menu->getItemList())
        {
            next = std::max<uint8>(next, one->mIndex + 1);
        }
    }
    for (const auto& entry : entries)
    {
        menu->addItem(next++, 0, entry.first, radAction_ObjCallback, entry.second.c_str());
    }
    if (align)
    {
        const uint8 root = next++;
        menu->addItem(root, 0, kMenu_Align, radAction_ObjCallback, "@city/city:align");
        menu->addItem(next++, root, kMenu_North, radAction_ObjCallback, "@city/city:north");
        menu->addItem(next++, root, kMenu_East, radAction_ObjCallback, "@city/city:east");
        menu->addItem(next++, root, kMenu_South, radAction_ObjCallback, "@city/city:south");
        menu->addItem(next++, root, kMenu_West, radAction_ObjCallback, "@city/city:west");
    }
}

bool PlayerCityManager::extraChosen(PlayerObject* player, Object* object, uint32 item)
{
    if (!mLoaded || !player || !object)
    {
        return false;
    }
    if (MountObject* vehicle = item == kMenu_Repair ? dynamic_cast<MountObject*>(object) : NULL)
    {
        _askRepair(player, vehicle);
        return true;
    }
    if (item != kMenu_Place && (item < kMenu_Remove || item > kMenu_West))
    {
        return false;
    }
    if (item == kMenu_Place)
    {
        Item* thing = dynamic_cast<Item*>(object);
        if (!thing || !mBook.thing(1000 + thing->getItemType()) || !canAct(player))
        {
            return false;
        }
        _placeThing(player, 1000 + thing->getItemType(), thing->getId());
        return true;
    }
    for (const auto& city : mCities)
    {
        for (const auto& one : city.second.objects)
        {
            auto shown = mShown.find(one.first);
            if (shown == mShown.end() || shown->second != object->getId())
            {
                continue;
            }
            if (city.second.mayor != player->getId() || !canAct(player) || glm::distance(player->getWorldPosition(), object->getWorldPosition()) > kTerminalRange)
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
                return true;
            }
            const CityThing* thing = mBook.thing(one.second.thing);
            if (item == kMenu_Remove)
            {
                if (thing && thing->kind == common::CityThing_Decoration)
                {
                    if (!player->getInventory()->checkSlots(1))
                    {
                        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "inv_full"), player);
                        return true;
                    }
                    mComingBack[one.second.object] = player->getId();
                }
                _ask(player, common::CityRequest_Remove, city.first, one.first);
            }
            else if (item >= kMenu_North)
            {
                _ask(player, common::CityRequest_Turn, city.first, one.first, item - kMenu_North);
            }
            return true;
        }
    }
    return false;
}

void PlayerCityManager::destroyCivic(PlayerObject* player, HouseObject* house)
{
    const City* city = NULL;
    for (const auto& one : mCities)
    {
        city = one.second.structures.count(house->getId()) ? &one.second : city;
    }
    if (!city || city->mayor != player->getId())
    {
        _say(player, "player_structure:destroy_must_be_owner");
        return;
    }
    const std::string left = gStructureManager->whatIsLeftIn(house);
    if (!left.empty())
    {
        _say(player, "player_structure:" + left);
        return;
    }
    const CityStructureKind* kind = civicKind(house);
    const bool hall = house->getId() == city->hall;
    const bool whole = house->getDamage() == 0;
    _open(player, Window::DestroyCivic, 0, city->id).about = house->getId();
    _question(player, "@player_structure:confirm_destruction_t", "Are you sure you want to destroy " + structureName(hall ? city->name : "", kind ? kind->kind : "") + "?\n\n"
        + (hall ? "THIS IS THE END OF THE CITY: its treasury and everything that belongs to it, its structures, terminals, trainers and decorations, will be destroyed, too. No deed comes back."
        : whole ? "WILL REDEED: YES. Its deed will be returned to you." : "WILL REDEED: NO. It is damaged, and its deed will be destroyed with it."));
}

//=============================================================================
//
// Answers

void PlayerCityManager::handleUIEvent(BString inventoryCash, BString bankCash, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    UITransferBox* box = dynamic_cast<UITransferBox*>(window);
    auto open = player ? mTalks.find(player->getId()) : mTalks.end();
    if (!box || open == mTalks.end() || open->second.window != Window::Deposit)
    {
        return;
    }
    const Talk talk = open->second;
    mTalks.erase(open);
    const City* city = _city(talk.city);
    bankCash.convert(BSTRType_ANSI);
    if (!city || !canAct(player) || !_inReach(player, gWorldManager->getObjectById(talk.terminal)) || !bankCash.getLength())
    {
        return;
    }
    _deposit(player, *city, static_cast<int64>(atoll(bankCash.getAnsi())) - box->getRightStart());
}

// cash first, then the bank
void PlayerCityManager::_deposit(PlayerObject* player, const City& city, int64 amount)
{
    if (amount < 1 || amount > mBook.setting("deposit_most", 10000000))
    {
        _say(player, "positive_deposit");
        return;
    }
    Inventory* inventory = player->getInventory();
    const int32 cash = inventory->getCredits();
    const int32 fromCash = static_cast<int32>(std::min<int64>(cash, amount));
    int64 done = 0;
    if (DatabaseResult* result = mDatabase->executePrepared(std::string("SELECT ") + mDatabase->galaxy() + ".sf_CityDeposit(?, ?, ?, ?)",
        {std::to_string(city.id), std::to_string(player->getId()), std::to_string(amount), std::to_string(fromCash)}))
    {
        done = result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
        mDatabase->destroyResult(result);
    }
    if (done != 1)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "insufficient_funds"), player);
        return;
    }
    // The database has done it; what the zone knows follows.
    inventory->setCredits(cash - fromCash);
    gMessageLib->sendInventoryCreditsUpdate(player);
    if (fromCash < amount)
    {
        player->refreshBankCredits();
    }
    LOG(INFO) << "Cities: " << player->getId() << " gives " << amount << " to " << city.id;
    _say(player, "deposit_treasury", "", "", static_cast<int32>(amount));
}

void PlayerCityManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    auto open = player ? mTalks.find(player->getId()) : mTalks.end();
    if (open == mTalks.end())
    {
        return;
    }
    const Talk talk = open->second;
    mTalks.erase(open);
    if (action != 0 || !canAct(player))
    {
        return;
    }
    _answer(player, talk, element, common::GuildText(inputStr.getUtf8()));
}

void PlayerCityManager::_answer(PlayerObject* player, const Talk& talk, int32 element, const std::string& typed)
{
    const uint64 who = player->getId();
    const bool chosen = element >= 0 && element < static_cast<int32>(talk.rows.size());

    // the ones that belong to no terminal
    if (talk.window == Window::Name)
    {
        const std::string fault = _nameFault(typed, 0);
        if (!fault.empty())
        {
            _say(player, "player_structure:" + fault);
            askName(player, talk.about, talk.place, talk.direction);
            return;
        }
        const std::string lowered = common::GuildLowered(typed);
        if (gStructureManager->placeStructure(player, talk.about, talk.place.x, talk.place.z, talk.direction, typed))
        {
            mComingNames[lowered] = static_cast<int64>(time(NULL)) + kComingTime;
        }
        return;
    }
    if (talk.window == Window::Find)
    {
        if (chosen)
        {
            _findPlace(player, talk.keys[element]);
        }
        return;
    }
    if (talk.window == Window::Repair)
    {
        _repair(player, dynamic_cast<MountObject*>(gWorldManager->getObjectById(talk.about)), talk.amount);
        return;
    }
    const City* city = _city(talk.city);
    if (!city)
    {
        return;
    }
    if (talk.window == Window::Install)
    {
        if (chosen && talk.rows[element])
        {
            _placeThing(player, static_cast<uint32>(talk.rows[element]), 0);
        }
        return;
    }
    if (talk.window == Window::DestroyCivic)
    {
        HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(talk.about));
        const std::string left = house ? gStructureManager->whatIsLeftIn(house) : "";
        if (!house || !left.empty() || city->mayor != who)
        {
            _say(player, "player_structure:" + (left.empty() ? std::string("structure_destroy_failed") : left));
            return;
        }
        if (house->getId() != city->hall && house->getDamage() == 0)
        {
            if (!player->getInventory()->checkSlots(1))
            {
                _say(player, "player_structure:inventory_full");
                return;
            }
            mComingBack[house->getId()] = who;
        }
        _ask(player, common::CityRequest_Destroy, city->id, house->getId());
        return;
    }

    Object* terminal = gWorldManager->getObjectById(talk.terminal);
    if (!_inReach(player, terminal))
    {
        if (talk.window != Window::Status && talk.window != Window::Citizens && talk.window != Window::Structures && talk.window != Window::Rank && talk.window != Window::Upkeep
            && talk.window != Window::Treasury && talk.window != Window::Standings)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        }
        return;
    }
    switch (talk.window)
    {
    case Window::Revoke:
        _ask(player, common::CityRequest_Revoke, city->id);
        return;
    case Window::Vote:
        if (chosen)
        {
            _ask(player, common::CityRequest_Vote, city->id, talk.rows[element]);
        }
        return;
    default:
        break;
    }

    if (city->mayor != who)
    {
        return;
    }
    switch (talk.window)
    {
    case Window::NewName:
    {
        const std::string fault = _nameFault(typed, city->id);
        if (!fault.empty())
        {
            _say(player, "player_structure:" + fault);
            return;
        }
        _ask(player, common::CityRequest_Name, city->id, 0, 0, typed);
        break;
    }
    case Window::Register:
        _ask(player, common::CityRequest_Register, city->id, 0, static_cast<uint32>(talk.amount));
        break;
    case Window::Zoning:
        _ask(player, common::CityRequest_Zoning, city->id, 0, 1);
        break;
    case Window::Taxes:
        if (chosen)
        {
            const std::string kind = talk.keys[element];
            _open(player, Window::Tax, talk.terminal, city->id).text = kind;
            _input(player, kind == "garage" ? "@city/city:garage_tax" : "@city/city:set_tax_t_" + kind, "@city/city:set_tax_d_" + kind, 5);
        }
        break;
    case Window::Tax:
        if (typed.empty() || typed.find_first_not_of("0123456789") != std::string::npos || !common::IsCityTax(mBook, talk.text, atoll(typed.c_str())))
        {
            _say(player, "tax_out_of_range");
            return;
        }
        _ask(player, common::CityRequest_Tax, city->id, 0, static_cast<uint32>(atoll(typed.c_str())), talk.text);
        break;
    case Window::Withdraw:
    {
        const int64 amount = typed.empty() || typed.find_first_not_of("0123456789") != std::string::npos ? 0 : atoll(typed.c_str());
        if (amount < mBook.setting("withdraw_least", 10000) || amount > mBook.setting("withdraw_most", 50000))
        {
            _say(player, amount < 1 ? "withdraw_treasury" : "withdraw_limits");
            return;
        }
        _open(player, Window::Reason, talk.terminal, city->id).amount = amount;
        _input(player, "@city/city:withdraw_reason_t", "@city/city:withdraw_reason_d", 127);
        break;
    }
    case Window::Reason:
        _ask(player, common::CityRequest_Withdraw, city->id, 0, static_cast<uint32>(talk.amount), typed);
        break;
    case Window::Militia:
        if (!chosen)
        {
            return;
        }
        if (!talk.rows[element])
        {
            _open(player, Window::MilitiaNew, talk.terminal, city->id);
            _input(player, "@city/city:militia_new_t", "@city/city:militia_new_d", 64);
            return;
        }
        _open(player, Window::MilitiaRemove, talk.terminal, city->id).about = talk.rows[element];
        _question(player, "@city/city:remove_militia_confirm", "Are you sure you want to remove " + (city->citizen(talk.rows[element]) ? city->citizen(talk.rows[element])->name : std::string("him"))
            + " from the city militia?");
        break;
    case Window::MilitiaRemove:
        _ask(player, common::CityRequest_Militia, city->id, talk.about, 0);
        break;
    case Window::MilitiaNew:
    {
        const std::string wanted = common::GuildLowered(typed);
        for (const auto& one : *gWorldManager->getPlayerAccMap())
        {
            PlayerObject* other = const_cast<PlayerObject*>(one.second);
            const std::string first = common::GuildLowered(other->getFirstName().getAnsi());
            const std::string whole = other->getLastName().getLength() ? first + " " + common::GuildLowered(other->getLastName().getAnsi()) : first;
            if ((first == wanted || whole == wanted) && other->isConnected() && buildingOf(other) == buildingOf(terminal)
                && glm::distance(other->mPosition, terminal->mPosition) <= kMilitiaRange)
            {
                if (!city->citizen(other->getId()))
                {
                    _say(player, "not_citizen");
                    return;
                }
                _ask(player, common::CityRequest_Militia, city->id, other->getId(), 1);
                return;
            }
        }
        _say(player, "cant_find_player");
        break;
    }
    case Window::Specializations:
        if (chosen)
        {
            const std::string name = talk.keys[element];
            if (name == city->specialization)
            {
                return;
            }
            auto spec = mBook.specializations.find(name);
            _open(player, Window::SpecializationConfirm, talk.terminal, city->id).text = name;
            _question(player, "@city/city:confirm_spec_t", name.empty() ? "@city/city:null_d" : "Specialization: " + specializationName(name) + "\nWeekly cost: "
                + credits(spec == mBook.specializations.end() ? 0 : spec->second.upkeep) + "\n\nAre you sure you want to set this city specialization?");
        }
        break;
    case Window::SpecializationConfirm:
        _ask(player, common::CityRequest_Specialization, city->id, 0, 0, talk.text);
        break;
    default:
        break;
    }
}
