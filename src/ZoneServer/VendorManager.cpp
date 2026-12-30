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

#include "VendorManager.h"

#include "CellObject.h"
#include "ContainerManager.h"
#include "HouseObject.h"
#include "Inventory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "PlayerStructureTerminal.h"
#include "SkillEnums.h"
#include "SpatialIndexManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "Vendor.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "Common/PlayerNames.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

#include <memory>

#include <cppconn/resultset.h>

VendorManager* VendorManager::mSingleton = NULL;

namespace {
// As far as the client offers the menus' entries (datatables/player/radial_menu.iff).
// That one has to be in the same house as well: reconstructed.
const float kVendorRange = 16.0f;

// The database didn't answer, twice.
const int64 kVendorFailed = -100;

// It didn't, and nothing was done.
const int64 kVendorNotDone = -99;

// How long a function may wait for others who are at the same vendor, in seconds: the zone
// waits with it. In front of the statement; it leaves the connection as it is.
const char* const kNoLongWait = "SET STATEMENT innodb_lock_wait_timeout = 2, lock_wait_timeout = 2 FOR ";

// How often it looks for vendors that were removed from elsewhere, in milliseconds.
const uint64 kLookInterval = 30000;

// The client has numbers for its own entries only; these are for whatever a server wants.
const RadialIdentifier kMenu_Initialize	= radId_serverMenu1;
const RadialIdentifier kMenu_Control	= radId_serverMenu2;
const RadialIdentifier kMenu_Status		= radId_serverMenu3;
const RadialIdentifier kMenu_Rename		= radId_serverMenu4;
const RadialIdentifier kMenu_Remove		= radId_serverMenu5;
const RadialIdentifier kMenu_Pay		= radId_serverMenu6;
const RadialIdentifier kMenu_Take		= radId_serverMenu7;
const RadialIdentifier kMenu_Map		= radId_serverMenu8;
const RadialIdentifier kMenu_Bark		= radId_serverMenu9;
const RadialIdentifier kMenu_Search		= radId_serverMenu10;
const RadialIdentifier kMenu_Wear		= radId_cityAdmin1;

void say(PlayerObject* player, const std::string& text, const char* file = "player_structure")
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, text), player);
}

// the database refused what the zone would have done, or didn't answer: then it can have been
// done all the same
void sayFailed(PlayerObject* player, int64 outcome)
{
    gMessageLib->SendSystemMessage(outcome != kVendorFailed ? L"Nothing has been changed. Please try again later."
        : L"There was no answer: this may have been done or not. Please check before you try again.", player);
}

BuildingObject* buildingOf(const Object* object)
{
    CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(object->getParentId()));
    return cell ? dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
}

bool inReach(PlayerObject* player, Object* thing)
{
    BuildingObject* building = buildingOf(player);
    return building && building == buildingOf(thing) && glm::distance(player->mPosition, thing->mPosition) <= kVendorRange;
}

bool canAct(PlayerObject* player)
{
    return player && player->isConnected() && player->getInventory() && !player->isIncapacitated() && !player->isDead();
}

bool isLandlord(PlayerObject* player, Vendor* vendor)
{
    HouseObject* house = dynamic_cast<HouseObject*>(buildingOf(vendor));
    return house && house->getOwner() == player->getId();
}
}

//=============================================================================

void VendorManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new VendorManager(database);
    }
}

VendorManager::VendorManager(Database* database) : mDatabase(database), mRequests(0)
{
    // Loaded once at start; without migration 162 nobody can make a vendor.
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT id, kind, text_key, hiring, sex FROM %s.vendor_designs WHERE item_type > 0", mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            mDesigns.push_back(common::VendorDesign{row.getUInt(1), row.getInt(2), row.getString(3).c_str(), row.getInt(4), row.getInt(5)});
        }
        mDatabase->destroyResult(result);
    }
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT LOWER(name) FROM %s.name_profane", mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mRefusedWords.insert(result->getResultSet()->getString(1).c_str());
        }
        mDatabase->destroyResult(result);
    }
    _loadPeople();
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &VendorManager::_lookForRemoved), 7, kLookInterval, NULL);
    LOG(INFO) << "VendorManager: " << mDesigns.size() << " designs, " << mRefusedWords.size() << " words refused in names";
}

//=============================================================================
//
// One of the sf_Vendor functions, once more if it failed with an error: it may have gone
// through all the same with only the answer lost, and they answer the same the second time.

int64 VendorManager::_ask(const std::string& function, uint64 vendorId, PlayerObject* player, const DatabaseParams& more)
{
    DatabaseParams params = {std::to_string(vendorId), std::to_string(player->getId())};
    params.insert(params.end(), more.begin(), more.end());
    std::string places;
    for (size_t i = 0; i < params.size(); ++i)
    {
        places += i ? ", ?" : "?";
    }
    int64 outcome = kVendorFailed;
    for (int i = 0; i < 2 && outcome == kVendorFailed; ++i)
    {
        if (DatabaseResult* result = mDatabase->executePrepared(std::string(kNoLongWait) + "SELECT " + mDatabase->galaxy() + "." + function + "(" + places + ")", params))
        {
            if (result->getResultSet() && result->getResultSet()->next())
            {
                outcome = result->getResultSet()->getInt64(1);
            }
            mDatabase->destroyResult(result);
        }
    }
    LOG(INFO) << "Vendor: " << function << " for vendor " << vendorId << ", asked by " << player->getId() << ": " << outcome;
    return outcome;
}

//=============================================================================
//
// Create Vendor at a house's terminal: kind, design, name.

bool VendorManager::mayCreate(PlayerObject* player, HouseObject* house) const
{
    return player->getSkillModValue(SMod_manage_vendor) > 0 && !common::KindsFor(mDesigns, player->getSkillModValue(SMod_hiring)).empty()
        && house->hasVendorRights(player->getId());
}

// out_of_range is one of system_msg, the others are of player_structure
std::string VendorManager::_whyNotCreate(PlayerObject* player, uint64 terminalId) const
{
    PlayerStructureTerminal* terminal = dynamic_cast<PlayerStructureTerminal*>(gWorldManager->getObjectById(terminalId));
    HouseObject* house = terminal ? dynamic_cast<HouseObject*>(gWorldManager->getObjectById(terminal->getStructure())) : NULL;
    if (!house || !inReach(player, terminal))
    {
        return "out_of_range";
    }
    if (!house->hasVendorRights(player->getId()))
    {
        return "drop_npc_vendor_perm";
    }
    return mayCreate(player, house) ? "" : "full_vendors";
}

void VendorManager::startCreation(PlayerObject* player, PlayerStructureTerminal* terminal)
{
    if (!canAct(player))
    {
        return;
    }
    const std::string refusal = mCreating.count(player->getId()) ? "already_creating" : _whyNotCreate(player, terminal->getId());
    if (!refusal.empty())
    {
        say(player, refusal, refusal == "out_of_range" ? "system_msg" : "player_structure");
        return;
    }

    const uint64 playerId = player->getId();
    const uint64 terminalId = terminal->getId();
    mDatabase->executePreparedAsync(std::string("SELECT COUNT(*), IFNULL(SUM(state < 2), 0) FROM ") + mDatabase->galaxy() + ".vendors WHERE owner_id = ? AND state < 3",
        {std::to_string(playerId)}, [=] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if (!canAct(player))
        {
            return;
        }
        if (!result || !result->getResultSet() || !result->getResultSet()->next())
        {
            say(player, "create_failed");
            return;
        }
        const int32 owned = result->getResultSet()->getInt(1);
        if (result->getResultSet()->getInt(2) > 0)
        {
            // It may be one that never got here (_created).
            _created(playerId, -4);
            return;
        }
        if (owned >= player->getSkillModValue(SMod_manage_vendor))
        {
            say(player, "full_vendors");
            return;
        }

        Creation creation;
        creation.terminal = terminalId;
        creation.window = SUI_Window_Vendor_Kind;
        creation.design = 0;
        creation.kinds = common::KindsFor(mDesigns, player->getSkillModValue(SMod_hiring));
        BStringVector rows;
        for (int kind : creation.kinds)
        {
            rows.push_back(kind == common::VendorKind_Terminal ? "@player_structure:terminal" : kind == common::VendorKind_Droid ? "@player_structure:droid" : "@player_structure:npc");
        }
        mCreations[playerId] = creation;
        gUIManager->createNewListBox(this, "vendorKind", "@player_structure:vendor_type_t", "@player_structure:vendor_type_d", rows, player,
            SUI_Window_Vendor_Kind, SUI_LB_OKCANCEL, terminalId, kVendorRange);
    });
}

void VendorManager::_askDesign(PlayerObject* player, Creation& creation, int kind)
{
    creation.window = SUI_Window_Vendor_Design;
    creation.designs = kind == common::VendorKind_Npc ? common::RacesFor(mDesigns, player->getSkillModValue(SMod_hiring)) : common::DesignsFor(mDesigns, kind, player->getSkillModValue(SMod_hiring));
    BStringVector rows;
    for (const common::VendorDesign& design : creation.designs)
    {
        rows.push_back(("@player_structure:" + design.text).c_str());
    }
    const std::string text = kind == common::VendorKind_Terminal ? "terminal_type" : kind == common::VendorKind_Droid ? "droid_type" : "race_type";
    gUIManager->createNewListBox(this, "vendorDesign", ("@player_structure:" + text + "_t").c_str(), ("@player_structure:" + text + "_d").c_str(), rows, player,
        SUI_Window_Vendor_Design, SUI_LB_OKCANCEL, creation.terminal, kVendorRange);
}

void VendorManager::_askSex(PlayerObject* player, Creation& creation)
{
    creation.window = SUI_Window_Vendor_Sex;
    BStringVector rows;
    for (const common::VendorDesign& design : creation.designs)
    {
        rows.push_back(design.sex == 2 ? "@player_structure:female" : "@player_structure:male");
    }
    gUIManager->createNewListBox(this, "vendorSex", "@player_structure:gender_t", "@player_structure:gender_d", rows, player, SUI_Window_Vendor_Sex, SUI_LB_OKCANCEL, creation.terminal, kVendorRange);
}

void VendorManager::_askName(PlayerObject* player, Creation& creation)
{
    creation.window = SUI_Window_Vendor_Name;
    gUIManager->createNewInputBox(this, "vendorName", "@player_structure:name_t", "@player_structure:name_d", BStringVector(), player,
        SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Vendor_Name, common::kLongestVendorName);
}

//=============================================================================

std::string VendorManager::_readName(BString typed, std::string& name) const
{
    name = common::VendorName(typed.getUtf8());
    return name.empty() ? "not_valid_name" : common::IsObscene(name, mRefusedWords) ? "obscene" : "";
}

//=============================================================================
//
// The database looks at his skills and vendors again, and makes it in his inventory.

void VendorManager::_create(PlayerObject* player, const Creation& creation, const std::string& name)
{
    if (!player->getInventory()->checkCapacity(1, player, false))
    {
        say(player, "create_failed");
        return;
    }

    const uint64 playerId = player->getId();
    const std::string sql = std::string("SELECT ") + mDatabase->galaxy() + ".sf_VendorCreate(?, ?, ?)";
    const DatabaseParams params = {std::to_string(playerId), std::to_string(creation.design), name};
    const auto answer = [] (DatabaseResult* result) -> int64 {
        return result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : kVendorFailed;
    };
    mCreating.insert(playerId);
    mDatabase->executePreparedAsync(sql, params, [=] (DatabaseResult* result) {
        const int64 outcome = answer(result);
        if (outcome != kVendorFailed)
        {
            _created(playerId, outcome);
            return;
        }
        // once more; if it was made the first time, that says so (-4)
        mDatabase->executePreparedAsync(sql, params, [=] (DatabaseResult* result) { _created(playerId, answer(result)); });
    });
}

void VendorManager::_created(uint64 playerId, int64 outcome)
{
    mCreating.erase(playerId);
    LOG(INFO) << "Vendor: a new one for player " << playerId << ": " << outcome;

    // Whoever has left finds it in his inventory when he comes back.
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    if (!canAct(player))
    {
        return;
    }
    if (outcome > 0)
    {
        gObjectFactory->createIteminInventory(this, outcome, TanGroup_Item);
        return;
    }
    if (outcome != -4)
    {
        say(player, outcome == -3 ? "full_vendors" : "create_failed");
        return;
    }

    // One is waiting to be initialized. If it is in his inventory for the database only,
    // because the answer that told of it was lost, it comes now.
    mDatabase->executePreparedAsync(std::string("SELECT v.id FROM ") + mDatabase->galaxy() + ".vendors v INNER JOIN " + mDatabase->galaxy()
        + ".items i ON (i.id = v.id) WHERE v.owner_id = ? AND v.state = 0 AND i.parent_id = ?",
        {std::to_string(playerId), std::to_string(player->getInventory()->getId())}, [=] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if (!canAct(player))
        {
            return;
        }
        const uint64 waiting = result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getUInt64(1) : 0;
        if (waiting && !gWorldManager->getObjectById(waiting) && !mCreating.count(playerId))
        {
            gObjectFactory->createIteminInventory(this, waiting, TanGroup_Item);
            return;
        }
        say(player, "already_creating");
    });
}

void VendorManager::handleObjectReady(Object* object, DispatchClient* client)
{
    // He may have left in the meantime, or be back already and have it.
    Inventory* inventory = dynamic_cast<Inventory*>(gWorldManager->getObjectById(object->getParentId()));
    if (!inventory || gWorldManager->existObject(object))
    {
        delete object;
        return;
    }
    if (Vendor* vendor = dynamic_cast<Vendor*>(object))
    {
        arrived(vendor);
    }
    inventory->handleObjectReady(object, client);
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(inventory->getParentId())))
    {
        say(player, "create_success");
    }
}

//=============================================================================
//
// The menus. "Vendor Control" with the rest below it is as the patch notes of 24 March
// 2005 and the swganh wiki have it; the numbers of the entries are our own.

RadialMenuPtr VendorManager::menuFor(PlayerObject* player, Vendor* vendor) const
{
    const bool his = vendor->getOwner() == player->getId();
    const VendorState state = vendor->getState();
    if (state != VendorState_Placed && state != VendorState_Initialized)
    {
        return RadialMenuPtr();
    }
    if (!inReach(player, vendor) || !(his || isLandlord(player, vendor)))
    {
        return RadialMenuPtr();
    }

    RadialMenuPtr menu(new RadialMenu());
    uint8 i = 1;
    // Use Vendor: the client shows it anyway, and numbers the others after it
    menu->addItem(i++, 0, radId_terminalAuctionUse, radAction_Default);
    menu->addItem(i++, 0, radId_examine, radAction_Default);
    if (!his)
    {
        menu->addItem(i++, 0, kMenu_Remove, radAction_ObjCallback, "@player_structure:remove_vendor");
        return menu;
    }
    if (state == VendorState_Placed)
    {
        menu->addItem(i++, 0, kMenu_Initialize, radAction_ObjCallback, "@player_structure:vendor_init");
        if (mayDress(player, vendor))
        {
            menu->addItem(i++, 0, kMenu_Wear, radAction_ObjCallback, "@player_structure:customize_vendor");
        }
        menu->addItem(i++, 0, radId_itemPickup, radAction_Default);
        const uint8 turn = i;
        menu->addItem(i++, 0, radId_itemRotate, radAction_Default);
        menu->addItem(i++, turn, radId_itemRotateRight, radAction_Default);
        menu->addItem(i++, turn, radId_itemRotateLeft, radAction_Default);
        menu->addItem(i++, 0, kMenu_Remove, radAction_ObjCallback, "@player_structure:remove_vendor");
        return menu;
    }
    const uint8 control = i;
    menu->addItem(i++, 0, kMenu_Control, radAction_ObjCallback, "@player_structure:vendor_control");
    menu->addItem(i++, control, kMenu_Status, radAction_ObjCallback, "@player_structure:vendor_status");
    menu->addItem(i++, control, kMenu_Pay, radAction_ObjCallback, "@player_structure:give_maintenance");
    menu->addItem(i++, control, kMenu_Take, radAction_ObjCallback, "@player_structure:take_maintenance");
    menu->addItem(i++, control, kMenu_Rename, radAction_ObjCallback, "@player_structure:change_name");
    if (vendor->mapCategory || player->checkSkill(SMSkill_Merchant_Advertising_3))
    {
        menu->addItem(i++, control, kMenu_Map, radAction_ObjCallback, vendor->mapCategory ? "@player_structure:unregister_vendor" : "@player_structure:register_vendor");
    }
    if (vendor->isPerson() && (!vendor->bark.phrase.empty() || player->checkSkill(SMSkill_Merchant_Advertising_1)))
    {
        menu->addItem(i++, control, kMenu_Bark, radAction_ObjCallback, vendor->bark.phrase.empty() ? "@player_structure:vendor_areabarks_on" : "@player_structure:vendor_areabarks_off");
    }
    menu->addItem(i++, control, kMenu_Search, radAction_ObjCallback, vendor->searchable ? "@player_structure:disable_vendor_search" : "@player_structure:enable_vendor_search");
    if (mayDress(player, vendor))
    {
        menu->addItem(i++, control, kMenu_Wear, radAction_ObjCallback, "@player_structure:customize_vendor");
    }
    menu->addItem(i++, control, kMenu_Remove, radAction_ObjCallback, "@player_structure:remove_vendor");
    return menu;
}

void VendorManager::menuChosen(PlayerObject* player, Vendor* vendor, uint32 item)
{
    const bool his = vendor->getOwner() == player->getId();
    if (!canAct(player) || (item != kMenu_Initialize && item != kMenu_Status && item != kMenu_Rename && item != kMenu_Remove && item != kMenu_Pay && item != kMenu_Take
        && item != kMenu_Map && item != kMenu_Bark && item != kMenu_Search && item != kMenu_Wear))
    {
        return;
    }
    if (!his && !(item == kMenu_Remove && isLandlord(player, vendor)))
    {
        LOG(WARNING) << "Vendor: player " << player->getId() << " may not use entry " << item << " of vendor " << vendor->getId();
        return;
    }
    if (item == kMenu_Initialize)
    {
        _initialize(player, vendor);
        return;
    }
    if (!inReach(player, vendor))
    {
        say(player, "out_of_range", "system_msg");
        return;
    }
    if (item == kMenu_Remove)
    {
        _askRemove(player, vendor);
    }
    else if (item == kMenu_Wear)
    {
        if (mayDress(player, vendor))
        {
            _askGarment(player, vendor);
        }
    }
    else if (vendor->getState() == VendorState_Initialized)
    {
        switch (item)
        {
        case kMenu_Status:	_showStatus(player, vendor);	break;
        case kMenu_Rename:	_askNewName(player, vendor);	break;
        case kMenu_Search:	_setSearchable(player, vendor, !vendor->searchable);	break;
        case kMenu_Map:
            if (vendor->mapCategory)
            {
                _putOnMap(player, vendor, 0);
            }
            else if (player->checkSkill(SMSkill_Merchant_Advertising_3))
            {
                _askCategory(player, vendor);
            }
            break;
        case kMenu_Bark:
            if (!vendor->bark.phrase.empty())
            {
                _silence(player, vendor);
            }
            else if (vendor->isPerson() && player->checkSkill(SMSkill_Merchant_Advertising_1))
            {
                _askBark(player, vendor, SUI_Window_Vendor_Animation);
            }
            break;
        default:			_askCredits(player, vendor, item == kMenu_Pay);	break;
        }
    }
}

//=============================================================================
//
// It is dropped and picked up like other things, but only by its owner and only into and
// out of a house. That it is public and he may have a vendor there is the zone's to know.

void VendorManager::transfer(PlayerObject* player, Vendor* vendor, uint64 targetId)
{
    if (!canAct(player))
    {
        return;
    }
    Inventory* inventory = player->getInventory();
    const bool carried = vendor->getParentId() == inventory->getId();
    if (vendor->getState() == VendorState_Initialized)
    {
        say(player, "cant_move");
    }
    else if (vendor->getOwner() != player->getId() || vendor->getState() == VendorState_Removed)
    {
        LOG(INFO) << "Vendor: player " << player->getId() << " may not move vendor " << vendor->getId();
        say(player, "container08", "container_error_message");
    }
    else if (carried && targetId != inventory->getId())
    {
        // into a bag, a bank, somebody's hands: it is no thing to be kept anywhere else
        Object* target = gWorldManager->getObjectById(targetId);
        if (target && !dynamic_cast<CellObject*>(target))
        {
            say(player, "container08", "container_error_message");
            return;
        }
        _place(player, vendor);
    }
    else if (!carried && targetId == inventory->getId())
    {
        _pickUp(player, vendor);
    }
    else if (!carried)
    {
        say(player, "cant_move_vendor");
    }
}

// Where he stands, whatever place the client names.
void VendorManager::_place(PlayerObject* player, Vendor* vendor)
{
    BuildingObject* building = buildingOf(player);
    HouseObject* house = dynamic_cast<HouseObject*>(building);
    if (const char* refusal = common::WhyNoVendorHere(building != NULL, house != NULL, house && house->getPublic(), house && house->hasVendorRights(player->getId())))
    {
        say(player, refusal);
        return;
    }

    CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
    const glm::vec3 position = player->mPosition;
    const int64 outcome = _ask("sf_VendorPlace", vendor->getId(), player, {std::to_string(house->getId()), std::to_string(cell->getId()),
        std::to_string(position.x), std::to_string(position.y), std::to_string(position.z)});
    if (outcome != 1)
    {
        sayFailed(player, outcome);
        return;
    }

    Inventory* inventory = player->getInventory();
    inventory->removeObject(vendor);
    vendor->ResetRadialMenu();
    vendor->mPosition = position;
    vendor->setParentId(cell->getId());
    vendor->setState(VendorState_Placed);
    gContainerManager->updateObjectPlayerRegistrations(cell, inventory, vendor, 0xffffffff);
    cell->addObjectSecure(vendor);
    gMessageLib->sendDataTransformWithParent053(vendor);
}

void VendorManager::_pickUp(PlayerObject* player, Vendor* vendor)
{
    if (!inReach(player, vendor))
    {
        say(player, "out_of_range", "system_msg");
        return;
    }
    Inventory* inventory = player->getInventory();
    if (!inventory->checkCapacity(1, player, true))
    {
        return;
    }
    const int64 outcome = _ask("sf_VendorPlace", vendor->getId(), player, {"0", "0", "0", "0", "0"});
    if (outcome != 1)
    {
        sayFailed(player, outcome);
        return;
    }

    Object* cell = gWorldManager->getObjectById(vendor->getParentId());
    cell->removeObject(vendor);
    vendor->ResetRadialMenu();
    vendor->mPosition = glm::vec3();
    vendor->setParentId(inventory->getId());
    vendor->setState(VendorState_Carried);
    gContainerManager->updateObjectPlayerRegistrations(inventory, cell, vendor, 0xffffffff);
    inventory->addObjectSecure(vendor);
}

bool VendorManager::mayRotate(PlayerObject* player, Vendor* vendor) const
{
    if (vendor->getState() == VendorState_Initialized)
    {
        say(player, "cant_move");
        return false;
    }
    if (!canAct(player) || vendor->getState() != VendorState_Placed || vendor->getOwner() != player->getId() || !inReach(player, vendor))
    {
        say(player, "rotate_what");
        return false;
    }
    return true;
}

void VendorManager::refuseMove(PlayerObject* player, Vendor* vendor) const
{
    say(player, vendor->getState() == VendorState_Initialized ? "cant_move" : "cant_move_vendor");
}

void VendorManager::destroy(PlayerObject* player, Vendor* vendor)
{
    if (canAct(player) && vendor->getState() == VendorState_Carried && vendor->getParentId() == player->getInventory()->getId())
    {
        _remove(player, vendor);
        return;
    }
    LOG(INFO) << "Vendor: player " << player->getId() << " may not destroy vendor " << vendor->getId();
    if (vendor->getOwner() == player->getId())
    {
        gMessageLib->SendSystemMessage(L"To get rid of a vendor, choose Remove Vendor from its menu.", player);
    }
    else
    {
        say(player, "container08", "container_error_message");
    }
}

//=============================================================================

void VendorManager::_initialize(PlayerObject* player, Vendor* vendor)
{
    if (vendor->getState() == VendorState_Initialized)
    {
        say(player, "vendor_already_initialized");
        return;
    }
    BuildingObject* building = buildingOf(vendor);
    if (vendor->getState() != VendorState_Placed || !building || building != buildingOf(player))
    {
        say(player, "vendor_not_in_same_building");
        return;
    }
    if (!inReach(player, vendor))
    {
        say(player, "out_of_range", "system_msg");
        return;
    }
    // both can have changed since it was dropped
    HouseObject* house = dynamic_cast<HouseObject*>(building);
    if (const char* refusal = common::WhyNoVendorHere(true, house != NULL, house && house->getPublic(), house && house->hasVendorRights(player->getId())))
    {
        say(player, refusal);
        return;
    }

    const glm::vec3 world = vendor->getWorldPosition();
    DatabaseParams params;
    for (float value : {vendor->mDirection.x, vendor->mDirection.y, vendor->mDirection.z, vendor->mDirection.w,
                        vendor->mPosition.x, vendor->mPosition.y, vendor->mPosition.z, world.x, world.z})
    {
        params.push_back(std::to_string(value));
    }
    const int64 outcome = _ask("sf_VendorInitialize", vendor->getId(), player, params);
    if (outcome != 1)
    {
        sayFailed(player, outcome);
        return;
    }
    vendor->setState(VendorState_Initialized);
    say(player, "vendor_initialized");
}

//=============================================================================
//
// Rate, pool, condition with the price of its repair and number of things are what the
// merchants of 2004 wrote of; the lines themselves are reconstructed.

void VendorManager::_showStatus(PlayerObject* player, Vendor* vendor)
{
    const uint64 playerId = player->getId();
    const uint64 vendorId = vendor->getId();
    const std::string db = mDatabase->galaxy();
    mDatabase->executePreparedAsync("SELECT (SELECT COUNT(*) FROM " + db + ".vendors o WHERE o.owner_id = v.owner_id AND o.state < 3),"
        " (SELECT IFNULL(SUM(a.goods), 0) FROM " + db + ".commerce_auction a WHERE a.bazaar_id = v.id AND a.type = 1),"
        " (SELECT IFNULL(SUM(a.goods), 0) FROM " + db + ".commerce_auction a WHERE a.owner_id = v.owner_id AND a.place_kind = 1 AND a.type = 1),"
        " v.pool, v.vendor_condition, " + db + ".sf_VendorFee(v.id),"
        " (SELECT s.value FROM " + db + ".trade_settings s WHERE s.name = 'vendor_condition'), (SELECT s.value FROM " + db + ".trade_settings s WHERE s.name = 'vendor_repair_price')"
        " FROM " + db + ".vendors v WHERE v.id = ? AND v.state = 2",
        {std::to_string(vendorId)}, [=] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        Vendor* vendor = dynamic_cast<Vendor*>(gWorldManager->getObjectById(vendorId));
        if (!canAct(player) || !vendor || !result || !result->getResultSet() || !result->getResultSet()->next())
        {
            return;
        }
        sql::ResultSet& row = *result->getResultSet();
        const common::VendorUpkeep upkeep = {row.getInt64(4), row.getInt64(5), row.getInt64(6), row.getInt64(7), row.getInt64(8)};
        std::vector<std::string> lines = common::UpkeepLines(upkeep);
        lines.insert(lines.begin(), "Owner: " + vendor->getOwnersName());
        lines.push_back(std::string("Vendor Search: ") + (vendor->searchable ? "On" : "Off"));
        lines.push_back(std::string("Planetary Map: ") + (vendor->mapCategory ? "Registered" : "Not registered"));
        lines.push_back("Items for sale here: " + std::to_string(row.getInt(2)));
        lines.push_back("Items for sale at all of your vendors: " + std::to_string(row.getInt(3)) + " of " + std::to_string(player->getSkillModValue(SMod_vendor_item_limit)));
        lines.push_back("Your vendors: " + std::to_string(row.getInt(1)) + " of " + std::to_string(player->getSkillModValue(SMod_manage_vendor)));
        BStringVector rows;
        for (const std::string& line : lines)
        {
            rows.push_back(line.c_str());
        }
        gUIManager->createNewListBox(this, "vendorStatus", "@player_structure:vendor_status", vendor->getCustomName(), rows, player,
            SUI_Window_Vendor_Status, SUI_LB_OK, vendorId, kVendorRange);
    });
}

//=============================================================================
//
// Credits for the upkeep, into the pool or out of it again.

void VendorManager::_askCredits(PlayerObject* player, Vendor* vendor, bool pay)
{
    const ui_window_types window = pay ? SUI_Window_Vendor_Pay : SUI_Window_Vendor_Take;
    mAbout[std::make_pair(player->getId(), window)] = vendor->getId();
    gUIManager->createNewInputBox(this, pay ? "vendorPay" : "vendorTake", pay ? "@player_structure:pay_vendor_t" : "@player_structure:withdraw_vendor_t",
        pay ? "@player_structure:pay_vendor_d" : "@player_structure:withdraw_vendor_d", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, window, 6);
}

// No answer to a payment: what is in the pool if it was carried out all the same, kVendorNotDone
// if it wasn't, kVendorFailed if there is no answer to this either.
int64 VendorManager::_poolAfter(uint64 vendorId, const std::string& request)
{
    int64 pool = kVendorFailed;
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT IF(request = " + request + ", CAST(pool AS SIGNED), " + std::to_string(kVendorNotDone) + ") FROM "
        + mDatabase->galaxy() + ".vendors WHERE id = ?", {std::to_string(vendorId)}))
    {
        if (result->getResultSet() && result->getResultSet()->next())
        {
            pool = result->getResultSet()->getInt64(1);
        }
        mDatabase->destroyResult(result);
    }
    LOG(WARNING) << "Vendor: payment " << request << " for vendor " << vendorId << " got no answer, then " << pool;
    return pool;
}

// What he has by the database, for when it isn't known here any more.
void VendorManager::_readCredits(PlayerObject* player)
{
    const uint64 playerId = player->getId();
    mDatabase->executePreparedAsync(std::string("SELECT credits FROM ") + mDatabase->galaxy() + ".inventories WHERE id = ?",
        {std::to_string(player->getInventory()->getId())}, [=] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        // what he is just paying for at a bazaar or vendor isn't taken from it there yet
        if (canAct(player) && !player->getTrade()->isAtBazaar() && result && result->getResultSet() && result->getResultSet()->next())
        {
            player->getInventory()->setCredits(result->getResultSet()->getInt(1));
            gMessageLib->sendInventoryCreditsUpdate(player);
        }
    });
    player->refreshBankCredits();
}

void VendorManager::_moveCredits(PlayerObject* player, Vendor* vendor, bool pay, const std::string& typed)
{
    const int32 amount = common::UpkeepAmount(typed);
    if (!amount)
    {
        say(player, "vendor_maint_invalid");
        return;
    }

    // The number keeps the second try of a lost answer from being a second payment.
    const std::string request = std::to_string(Anh_Utils::Clock::getSingleton()->getGlobalTime()) + std::to_string(100 + ++mRequests % 900);
    Inventory* inventory = player->getInventory();
    const int32 cash = inventory->getCredits();
    const int32 fromCash = std::min(cash, amount);
    int64 pool = pay ? _ask("sf_VendorPay", vendor->getId(), player, {std::to_string(amount), std::to_string(fromCash), request})
        : _ask("sf_VendorTake", vendor->getId(), player, {std::to_string(amount), request});
    if (pool == kVendorFailed)
    {
        pool = _poolAfter(vendor->getId(), request);
    }

    if (pool < 0)
    {
        const char* refusal = pool == -5 ? "vendor_maint_invalid" : pool != -6 ? "" : pay ? "vendor_maint_denied" : "vendor_withdraw_fail";
        if (*refusal)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", refusal, 0, 0, 0, amount), player);
        }
        else
        {
            sayFailed(player, pool);
        }
        if (pool == kVendorFailed)
        {
            _readCredits(player);
        }
        return;
    }

    // The database has done it; what the zone knows follows.
    inventory->setCredits(pay ? cash - fromCash : cash + amount);
    gMessageLib->sendInventoryCreditsUpdate(player);
    if (pay && fromCash < amount)
    {
        player->refreshBankCredits();
    }
    gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", pay ? "vendor_maint_accepted" : "vendor_withdraw", 0, 0, 0, pay ? static_cast<int32>(pool) : amount), player);
}

//=============================================================================

void VendorManager::_askNewName(PlayerObject* player, Vendor* vendor)
{
    mAbout[std::make_pair(player->getId(), SUI_Window_Vendor_Rename)] = vendor->getId();
    BStringVector names;
    names.push_back(vendor->getCustomName());
    gUIManager->createNewInputBox(this, "vendorRename", "@player_structure:change_name", "@player_structure:name_d", names, player,
        SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Vendor_Rename, common::kLongestVendorName);
}

void VendorManager::_rename(PlayerObject* player, Vendor* vendor, const std::string& name)
{
    const int64 outcome = _ask("sf_VendorRename", vendor->getId(), player, {name});
    if (outcome != 1 && outcome != 2)
    {
        sayFailed(player, outcome);
        return;
    }
    vendor->setCustomName(name.c_str());
    gContainerManager->sendToRegisteredPlayers(vendor, [=] (PlayerObject* const watcher) { gMessageLib->sendUpdateCustomName(vendor, watcher); });
    // 2: it was on the planetary map
    vendor->mapCategory = outcome == 2 ? 0 : vendor->mapCategory;
    say(player, outcome == 2 ? "vendor_rename_unreg" : "vendor_rename");
}

//=============================================================================
//
// Its owner is asked in the client's words. The house's owner may close somebody else's at
// once: our own choice.

void VendorManager::_askRemove(PlayerObject* player, Vendor* vendor)
{
    mAbout[std::make_pair(player->getId(), SUI_Window_Vendor_Remove)] = vendor->getId();
    const std::string others = "This vendor belongs to " + (vendor->getOwnersName().empty() ? "somebody else" : vendor->getOwnersName())
        + ". Do you want to remove it from your house? What lies there will wait for its owner for 30 days at the nearest bazaar.";
    gUIManager->createNewMessageBox(this, "vendorRemove", vendor->getOwner() == player->getId() ? "@player_structure:destroy_vendor_t" : "@player_structure:remove_vendor",
        vendor->getOwner() == player->getId() ? "@player_structure:destroy_vendor_d" : others.c_str(), player, SUI_Window_Vendor_Remove, SUI_MB_YESNO);
}

void VendorManager::_remove(PlayerObject* player, Vendor* vendor)
{
    if (_removeById(player, vendor->getId(), false))
    {
        _takeAway(vendor);
    }
}

// goodsWait: he was told that his goods will wait for him at the bazaar, so they aren't
// destroyed, whatever has changed since.
// 0: not removed, and he has been told
int64 VendorManager::_removeById(PlayerObject* player, uint64 vendorId, bool goodsWait)
{
    const int64 outcome = _ask("sf_VendorRemove", vendorId, player, {goodsWait ? "1" : "0"});
    if (outcome < 1)
    {
        sayFailed(player, outcome);
        return 0;
    }
    // what was left in the pool
    player->refreshBankCredits();
    return outcome;
}

void VendorManager::_takeAway(Vendor* vendor)
{
    vendor->setState(VendorState_Removed);
    gSpatialIndexManager->RemoveObjectFromWorld(vendor);
    gWorldManager->destroyObject(vendor);
}

//=============================================================================
//
// Removed in the database by somebody who isn't here: by its owner from another house, or
// because it was empty for too long.

bool VendorManager::_lookForRemoved(uint64 callTime, void* ref)
{
    mDatabase->executePreparedAsync(std::string("SELECT id FROM ") + mDatabase->galaxy() + ".vendors WHERE planet_id = ? AND state = 3 AND changed_at > NOW() - INTERVAL 10 MINUTE",
        {std::to_string(gWorldManager->getZoneId())}, [this] (DatabaseResult* result)
    {
        while (result && result->getResultSet() && result->getResultSet()->next())
        {
            if (Vendor* vendor = dynamic_cast<Vendor*>(gWorldManager->getObjectById(result->getResultSet()->getUInt64(1))))
            {
                _takeAway(vendor);
            }
        }
    });
    return true;
}

//=============================================================================
//
// All vendors of a player, at any house's terminal, to remove one: he may be banned from
// the house it stands in, and until then it counts, or keeps him from making another.

void VendorManager::showList(PlayerObject* player, PlayerStructureTerminal* terminal)
{
    if (!canAct(player) || !inReach(player, terminal))
    {
        return;
    }
    const uint64 playerId = player->getId();
    const uint64 terminalId = terminal->getId();
    const std::string db = mDatabase->galaxy();
    mDatabase->executePreparedAsync("SELECT v.id, v.name, v.state, p.name, v.region, IF(v.state = 2, v.x, s.x), IF(v.state = 2, v.z, s.z),"
        " EXISTS (SELECT 1 FROM " + db + ".structure_admin_data a WHERE a.StructureID = v.structure_id AND a.PlayerID = v.owner_id AND a.AdminType = 'BAN') FROM " + db + ".vendors v LEFT JOIN "
        + db + ".planet p ON (p.planet_id = v.planet_id) LEFT JOIN " + db + ".structures s ON (s.ID = v.structure_id) WHERE v.owner_id = ? AND v.state < 3 ORDER BY v.created_at, v.id",
        {std::to_string(playerId)}, [=] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if (!canAct(player) || !result || !result->getResultSet())
        {
            return;
        }
        std::vector<Listed> vendors;
        BStringVector rows;
        while (result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            const int32 state = row.getInt(3);
            std::string text = std::string(row.getString(2).c_str()) + ": ";
            if (state == VendorState_Carried)
            {
                text += "in your inventory";
            }
            else
            {
                std::string planet = row.getString(4).c_str();
                planet[0] = static_cast<char>(toupper(planet[0]));
                const std::string city = common::ReadableReference(row.getString(5).c_str());
                text += planet + (city.empty() ? "" : ", " + city) + " (" + std::to_string(static_cast<int32>(row.getDouble(6))) + ", " + std::to_string(static_cast<int32>(row.getDouble(7))) + ")"
                    + (state == VendorState_Placed ? ", not initialized" : "") + (row.getInt(8) ? ", you are banned there" : "");
            }
            rows.push_back(text.c_str());
            vendors.push_back(Listed{row.getUInt64(1), row.getInt(8) != 0});
        }
        if (vendors.empty())
        {
            gMessageLib->SendSystemMessage(L"You have no vendors.", player);
            return;
        }
        mLists[playerId] = vendors;
        gUIManager->createNewListBox(this, "vendorList", "@player_structure:map_vendors", "These are your vendors. Choose one to remove it.", rows, player,
            SUI_Window_Vendor_List, SUI_LB_OKCANCEL, terminalId, kVendorRange);
    });
}

//=============================================================================
//
// Whether he can sell, buy or fetch there now.

bool VendorManager::mayTrade(PlayerObject* player, Vendor* vendor) const
{
    HouseObject* house = dynamic_cast<HouseObject*>(buildingOf(vendor));
    return canAct(player) && vendor->getState() == VendorState_Initialized && inReach(player, vendor) && house && !house->isBanned(player->getId());
}

//=============================================================================

bool VendorManager::mayTouch(PlayerObject* player, Vendor* vendor) const
{
    return canAct(player) && inReach(player, vendor);
}

//=============================================================================

bool VendorManager::isInside(BuildingObject* building) const
{
    for (Object* object : building->getAllCellChilds())
    {
        if (dynamic_cast<Vendor*>(object))
        {
            return true;
        }
    }
    return false;
}

//=============================================================================
//
// Only who has the window open answers it (UIManager), but he can answer late, and with
// something that wasn't offered.

void VendorManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    if (!player)
    {
        return;
    }
    const uint64 playerId = player->getId();
    const uint32 kind = window->getWindowType();
    const bool done = action != 0 || !canAct(player);

    const bool barks = kind == SUI_Window_Vendor_Animation || kind == SUI_Window_Vendor_Mood || kind == SUI_Window_Vendor_Phrase || kind == SUI_Window_Vendor_BarkText;
    if (kind == SUI_Window_Vendor_Rename || kind == SUI_Window_Vendor_Remove || kind == SUI_Window_Vendor_Pay || kind == SUI_Window_Vendor_Take || barks || kind == SUI_Window_Vendor_Category
        || kind == SUI_Window_Vendor_Wear)
    {
        auto about = mAbout.find(std::make_pair(playerId, kind));
        Vendor* vendor = about != mAbout.end() ? dynamic_cast<Vendor*>(gWorldManager->getObjectById(about->second)) : NULL;
        if (about != mAbout.end())
        {
            mAbout.erase(about);
        }
        if (done || !vendor)
        {
            return;
        }
        const bool his = vendor->getOwner() == playerId;
        if (!inReach(player, vendor))
        {
            say(player, "out_of_range", "system_msg");
        }
        else if (kind == SUI_Window_Vendor_Remove && (his || isLandlord(player, vendor)))
        {
            _remove(player, vendor);
        }
        else if ((kind == SUI_Window_Vendor_Pay || kind == SUI_Window_Vendor_Take) && his)
        {
            _moveCredits(player, vendor, kind == SUI_Window_Vendor_Pay, inputStr.getUtf8());
        }
        else if (barks && his)
        {
            _barkChosen(player, vendor, kind, element, inputStr.getUtf8());
        }
        else if (kind == SUI_Window_Vendor_Category && his)
        {
            if (element >= 0 && element < static_cast<int32>(mMapCategories.size()))
            {
                _putOnMap(player, vendor, mMapCategories[element].first);
            }
        }
        else if (kind == SUI_Window_Vendor_Wear)
        {
            const std::vector<uint64> things = mGarments[playerId];
            mGarments.erase(playerId);
            if (element >= 0 && element < static_cast<int32>(things.size()))
            {
                wear(player, vendor, dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(things[element])));
            }
        }
        else if (kind == SUI_Window_Vendor_Rename && his)
        {
            std::string name;
            const std::string refusal = _readName(inputStr, name);
            if (refusal.empty())
            {
                _rename(player, vendor, name);
            }
            else
            {
                say(player, refusal);
            }
        }
        return;
    }

    if (kind == SUI_Window_Vendor_List)
    {
        auto list = mLists.find(playerId);
        const std::vector<Listed> vendors = list != mLists.end() ? list->second : std::vector<Listed>();
        mLists.erase(playerId);
        if (!done && element >= 0 && element < static_cast<int32>(vendors.size()))
        {
            mRemoveFar[playerId] = vendors[element];
            gUIManager->createNewMessageBox(this, "vendorRemoveFar", "@player_structure:destroy_vendor_t", !vendors[element].banned ? "@player_structure:destroy_vendor_d"
                : "You are banned from the house this vendor stands in. Do you want to remove it? What you have there will wait for you for 30 days at the nearest bazaar.",
                player, SUI_Window_Vendor_RemoveFar, SUI_MB_YESNO);
        }
        return;
    }
    if (kind == SUI_Window_Vendor_RemoveFar)
    {
        auto about = mRemoveFar.find(playerId);
        const Listed chosen = about != mRemoveFar.end() ? about->second : Listed{0, false};
        mRemoveFar.erase(playerId);
        // The database knows whose it is. If it stands on another planet, that zone finds
        // out by itself (_lookForRemoved).
        if (!done && chosen.id && _removeById(player, chosen.id, chosen.banned))
        {
            if (Vendor* vendor = dynamic_cast<Vendor*>(gWorldManager->getObjectById(chosen.id)))
            {
                _takeAway(vendor);
            }
        }
        return;
    }

    auto open = mCreations.find(playerId);
    if (open == mCreations.end() || open->second.window != kind)
    {
        return;
    }
    Creation creation = open->second;
    mCreations.erase(open);
    if (done)
    {
        return;
    }
    const std::string refusal = mCreating.count(playerId) ? "already_creating" : _whyNotCreate(player, creation.terminal);
    if (!refusal.empty())
    {
        say(player, refusal, refusal == "out_of_range" ? "system_msg" : "player_structure");
        return;
    }

    if (kind == SUI_Window_Vendor_Kind)
    {
        if (element >= 0 && element < static_cast<int32>(creation.kinds.size()))
        {
            _askDesign(player, creation, creation.kinds[element]);
            mCreations[playerId] = creation;
        }
    }
    else if (kind == SUI_Window_Vendor_Design || kind == SUI_Window_Vendor_Sex)
    {
        if (element >= 0 && element < static_cast<int32>(creation.designs.size()))
        {
            const common::VendorDesign chosen = creation.designs[element];
            const common::VendorDesigns sexes = common::SexesOf(mDesigns, chosen.text);
            if (kind == SUI_Window_Vendor_Design && chosen.kind == common::VendorKind_Npc && sexes.size() > 1)
            {
                creation.designs = sexes;
                _askSex(player, creation);
            }
            else
            {
                creation.design = chosen.id;
                _askName(player, creation);
            }
            mCreations[playerId] = creation;
        }
    }
    else
    {
        std::string name;
        const std::string wrong = _readName(inputStr, name);
        if (!wrong.empty())
        {
            say(player, wrong);
            _askName(player, creation);
            mCreations[playerId] = creation;
            return;
        }
        _create(player, creation, name);
    }
}
