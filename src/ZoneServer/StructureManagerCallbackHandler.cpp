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
#include "WorldConfig.h"
#include "AccessFees.h"
#include "GuildManager.h"
#include "PlayerCityManager.h"
#include "nonPersistantObjectFactory.h"
#include "StructureManager.h"
#include "HarvesterObject.h"
#include "HouseObject.h"
#include "FactoryObject.h"
//#include "CellObject.h"
#include "Inventory.h"
#include "ObjectFactory.h"
#include "HouseObject.h"
#include "PlayerObject.h"
#include "PlayerStructure.h"
#include "ResourceContainer.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

#include <algorithm>
#include <cppconn/resultset.h>

using ::common::OutOfBand;

//=======================================================================================================================
//handles callbacks of db creation of items
//=======================================================================================================================

void StructureManager::handleObjectReady(Object* object,DispatchClient* client)
{
	// A crate taken out of a hopper. If the player has left the zone, or been
	// loaded again with it, it is his already: the database has it.
	if(ResourceContainer* container = dynamic_cast<ResourceContainer*>(object))
	{
		PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(container->getParentId() - INVENTORY_OFFSET));
		if(player && !gWorldManager->getObjectById(container->getId()))
			dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory))->handleObjectReady(container,client);
		else
			delete container;
		return;
	}

	PlayerStructure* structure = dynamic_cast<PlayerStructure*>(object);

	if(!structure)	{
			DLOG(INFO) << "StructureManager::handleObjectReady: No structure";
			return;
	}

	// whoever placed it may have left the zone by now, then it is just there
	PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(structure->getOwner()));

	if(gWorldManager->getWMState() == WMState_Running && player)
	{
		// set timer for deletion of building fence

		PlayerStructure* fence =  gNonPersistantObjectFactory->requestBuildingFenceObject(structure->mPosition.x,structure->mPosition.y,structure->mPosition.z, player);
		structure->getTTS()->todo = ttE_BuildingFence;
		structure->getTTS()->buildingFence = fence->getId();
		structure->getTTS()->playerId = player->getId();
		structure->getTTS()->projectedTime = mBuildingFenceInterval + Anh_Utils::Clock::getSingleton()->getLocalTime();

		//add structure to the mainObjectMap, do not create yet
		gWorldManager->addObject(structure,true);
		gWorldManager->addStructure(structure->getId());
		mPlaces.add(structure);

		addStructureforConstruction(structure->getId());
	}
	else
	{
		gWorldManager->handleObjectReady(structure,NULL);
	}
}


//==================================================================================================
// handles the hoppers permission list
// it will be read in for the list to display when the player displays it to make changes
// please note that the list is purely db based and *not* kept in memory
// it will be cleared once the changes are made
//
void StructureManager::_HandleQueryHopperPermissionData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{

    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));

    BString playerName;
    DataBinding* binding = gWorldManager->getDatabase()->createDataBinding(1);
    binding->addField(DFT_bstring,0,64);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&playerName);

        structure->addStructureHopperListEntry(playerName);

    }

    structure->sendStructureHopperList(asynContainer->mPlayerId);

    gWorldManager->getDatabase()->destroyDataBinding(binding);
}

//==================================================================================================
// handles the admin permission list
// it will be read in for the list to display when the player displays it to make changes
// please note that the list is purely db based and *not* kept in memory
// it will be cleared once the changes are made
//
void StructureManager::_HandleQueryAdminPermissionData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));

    BString playerName;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_bstring,0,64);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&playerName);

        structure->addStructureAdminListEntry(playerName);

    }

    structure->sendStructureAdminList(asynContainer->mPlayerId);

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
// handles the admin permission list
// it will be read in for the list to display when the player displays it to make changes
// please note that the list is purely db based and *not* kept in memory
// it will be cleared once the changes are made
//
void StructureManager::_HandleQueryEntryPermissionData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{

    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));

    BString playerName;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_bstring,0,64);

    uint64 count;
    count = result->getRowCount();
    structure->resetStructureEntryList();
    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&playerName);

        structure->addStructureEntryListEntry(playerName);

    }

    structure->sendStructureEntryList(asynContainer->mPlayerId);

    mDatabase->destroyDataBinding(binding);

}

//==================================================================================================
// handles the admin permission list
// it will be read in for the list to display when the player displays it to make changes
// please note that the list is purely db based and *not* kept in memory
// it will be cleared once the changes are made
//
void StructureManager::_HandleQueryBanPermissionData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));

    BString playerName;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_bstring,0,64);

    uint64 count;
    count = result->getRowCount();
    structure->resetStructureBanList();

    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&playerName);

        structure->addStructureBanListEntry(playerName);

    }

    structure->sendStructureBanList(asynContainer->mPlayerId);

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
// who may have a vendor in the house, read for the window like the lists above
//
void StructureManager::_HandleQueryVendorPermissionData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));
    if(!player || !result->getResultSet())
        return;

    BStringVector names;
    while(result->getResultSet()->next())
        names.push_back(result->getResultSet()->getString(1).c_str());

    gMessageLib->sendVendorList(names,player);
}

//==================================================================================================
//
// updates the characters lots
//
void StructureManager::_HandleUpdateCharacterLots(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));

    const auto latest = mLotCounts.find(asynContainer->mPlayerId);
    if(latest == mLotCounts.end() || latest->second != asynContainer->mTargetId)
    {
        return;
    }
    mLotCounts.erase(latest);

    uint8 lotCount;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_uint8,0,1);

    uint64 count;
    count = result->getRowCount();

    if (!count)
    {
        return;
    }
    result->getNextRow(binding,&lotCount);

    if(player)
    {
        //update the lots
        uint32 maxLots = gWorldConfig->getConfiguration<uint32>("Player_Max_Lots",(uint32)10);

        // who has more than he may has none left; what he is placing isn't counted there yet
        maxLots -= std::min<uint32>(maxLots, static_cast<uint8>(lotCount) + _lotsBeingPlaced(player->getId()));
        player->setLots((uint8)maxLots);

        //mmmmh a bit of a hack ... maybe it works ?
        gMessageLib->sendCharacterSheetResponse(player);


    }
    mDatabase->destroyDataBinding(binding);

}

//==================================================================================================
//
// the structure's deed has been updated: the answer of sf_DefaultHarvesterUpdateDeed
// we use it to create the deed in the inventory and get all the other necessary stuff underway
// to delete the playerstructure

void StructureManager::_HandleStructureRedeedCallBack(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
	PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));

    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));
    //ensure we actually got this from the DB
    //Crashbug patch: http://paste.swganh.org/viewp.php?id=20100627034539-8f68cacfcb354eab467bcae7158eff8c
    if(!structure)
    {
		if (player) {
			   gMessageLib->SendSystemMessage(L"(Structure couldnt be found, please /bug report this so we can investigate.)", player);
		}
		return;
	}
    
    //destroy the structure here so the sf can still access the relevant data
	gObjectFactory->deleteObjectFromDB(structure);
	gSpatialIndexManager->RemoveObjectFromWorld(structure);
	gWorldManager->destroyObject(structure);
	UpdateCharacterLots(asynContainer->mPlayerId);

	uint64 deedId;
	DataBinding* binding = mDatabase->createDataBinding(1);
	binding->addField(DFT_uint64,0,8);

	uint64 count;
	count = result->getRowCount();

	if (!count)
	{
		DLOG(INFO) << "StructureManager::create deed no result...";
		mDatabase->destroyDataBinding(binding);
		return;
	}
	result->getNextRow(binding,&deedId);

	//return value of 0 means something wasnt found
	if(!deedId)
	{
		DLOG(INFO) << "StructureManager::create deed no valid return value...";
		mDatabase->destroyDataBinding(binding);
		return;
	}
	//returnvalue of 1 means that there wasnt enough money on the deed
	if(deedId == 1)
	{
		DLOG(INFO) << "StructureManager::create deed with not enough maintenance...";
		gMessageLib->SendSystemMessage(common::OutOfBand("player_structure","structure_destroyed"), player);	
		mDatabase->destroyDataBinding(binding);
		return;
	}

	if(player)
	{
		gMessageLib->SendSystemMessage(common::OutOfBand("player_structure","deed_reclaimed"), player);

		//load the deed into the inventory
		Inventory* inventory = dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
		if(inventory)
		{
			//15 is itemfamily for deeds
			gObjectFactory->createIteminInventory(inventory,deedId,TanGroup_Item);
		}
	}

	mDatabase->destroyDataBinding(binding);
    
}
//==================================================================================================
//
// handles the callback of the destruction of structures when condition wears of.
//

void StructureManager::_HandleStructureDestruction(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    struct structData
    {
        uint64 id;
        uint32 condition;
    };

    structData sd;

    DataBinding* binding = mDatabase->createDataBinding(2);
    binding->addField(DFT_uint64,offsetof(structData,id),8,0);
    binding->addField(DFT_uint32,offsetof(structData,condition),4,1);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&sd);

        PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(sd.id));
        if(structure)
        {
            //delete the deed in the db
            //the parent is the structure and the item family is 15
            int8 sql[100];
            sprintf(sql,"DELETE FROM %s.items WHERE parent_id = %" PRIu64 " AND item_family = 15",mDatabase->galaxy(),structure->getId());
            mDatabase->executeSqlAsync(NULL,NULL,sql);
            
            //delete harvester db side with all power and all resources
            gObjectFactory->deleteObjectFromDB(structure);
            
            //delete it in the world
            gMessageLib->sendDestroyObject_InRangeofObject(structure);
            gWorldManager->destroyObject(structure);
        }
    }

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
//
// handles the callback of the destruction of structures when condition wears of.
//

void StructureManager::_HandleGetInactiveHarvesters(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{

    struct structData
    {
        uint64 id;
        uint32 condition;
    };

    structData sd;

    DataBinding* binding = mDatabase->createDataBinding(2);
    binding->addField(DFT_uint64,offsetof(structData,id),8,0);
    binding->addField(DFT_uint32,offsetof(structData,condition),4,1);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&sd);

        HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(sd.id));
        if(harvester)
        {
            //if the harvesters status is changed we need to alter it
            if(harvester->getActive())
            {
                harvester->setActive(false);
                harvester->setDamage(sd.condition);

                gMessageLib->sendHarvesterActive(harvester);

            }
            //Now update the condition
            gMessageLib->sendHarvesterCurrentConditionUpdate(harvester);
        }

    }

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
//
// The database has given the structure to somebody else: the lists follow, there and in memory
//

void StructureManager::_structureTransferred(const StructureAsyncCommand& command)
{
    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
    if(!structure)
    {
        // gone before the answer came: nobody has got anything
        UpdateCharacterLots(command.PlayerId);
        UpdateCharacterLots(command.RecipientId);
        return;
    }

    mDatabase->executeSqlAsync(0,0,"DELETE FROM %s.structure_admin_data where playerId = %" PRIu64 " AND StructureID = %" PRIu64 "",mDatabase->galaxy(),command.PlayerId,command.StructureId);

    // not twice, if he was on the list already: the lists can't be checked then
    mDatabase->executeSqlAsync(0,0,"INSERT INTO %s.structure_admin_data (StructureID, PlayerID, AdminType) SELECT s.ID, s.owner_id, 'ADMIN' FROM (SELECT %" PRIu64 " AS ID, %" PRIu64 " AS owner_id) s"
        " WHERE NOT EXISTS (SELECT 1 FROM %s.structure_admin_data a WHERE a.StructureID = s.ID AND a.PlayerID = s.owner_id AND a.AdminType = 'ADMIN')",
        mDatabase->galaxy(),command.StructureId,command.RecipientId,mDatabase->galaxy());

    // Vendors in the house stay, and stay their owners' (patch notes, 16 November 2004).
    structure->setOwner(command.RecipientId);
    gAccessFees->forget(structure->getId());
    structure->transferRights(command.PlayerId, command.RecipientId);

    // at once, not only when they are counted: he could place something until then
    if(PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.RecipientId)))
    {
        owner->setLots(owner->getLots() - std::min(owner->getLots(), structure->getLotCount()));
    }

    // what each of them may still place
    UpdateCharacterLots(command.PlayerId);
    UpdateCharacterLots(command.RecipientId);
    gGuildManager->structureHandedOver(command.StructureId, command.PlayerId, command.RecipientId, true);
    gPlayerCities->look();

    PlayerObject* donor = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.PlayerId));
    PlayerObject* recipient = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.RecipientId));
    if(donor)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "ownership_transferred_out", "", "", "", "", "", command.PlayerStr.getAnsi()), donor);
    }
    if(recipient && donor)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "ownership_transferred_in", "", "", "", "", "", donor->getFirstName().getAnsi()), recipient);
    }
}

//==================================================================================================
//
// It wasn't: the receiver has too few lots, or it isn't the giver's any more, destroyed or handed
// to somebody else meanwhile. He knows that already. failed: the database couldn't do it.
//

void StructureManager::_structureNotTransferred(const StructureAsyncCommand& command, bool failed)
{
    mDatabase->executePreparedAsync(std::string("SELECT owner FROM ") + mDatabase->galaxy() + ".structures WHERE ID = ?", { std::to_string(command.StructureId) }, [=] (DatabaseResult* result)
    {
        PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
        if(!structure || !result || !result->getResultSet() || !result->getResultSet()->next())
        {
            return;
        }
        const uint64 owner = result->getResultSet()->getUInt64(1);
        if(owner == command.RecipientId && structure->getOwner() == command.PlayerId)
        {
            // it was after all, only the answer was lost
            _structureTransferred(command);
        }
        if(owner != command.PlayerId)
        {
            return;
        }
        gGuildManager->structureHandedOver(command.StructureId, command.PlayerId, command.RecipientId, false);
        if(PlayerObject* donor = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.PlayerId)))
        {
            gMessageLib->SendSystemMessage(failed ? L"Nothing has been changed. Please try again later." : L"That player doesn't have enough lots left for this structure.", donor);
        }
        if(failed)
        {
            return;
        }
        if(PlayerObject* recipient = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.RecipientId)))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_enough_lots", 0, 0, 0, structure->getLotCount(), 0.0f), recipient);
        }
    });
}

//==================================================================================================
//
// basic structuretype information for the structuremanager	loaded on startup
//

void StructureManager::_HandleQueryLoadDeedData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    StructureDeedLink* deedLink;

    DataBinding* binding = mDatabase->createDataBinding(12);
    binding->addField(DFT_uint32,offsetof(StructureDeedLink,structure_type),4,0);
    binding->addField(DFT_uint32,offsetof(StructureDeedLink,item_type),4,1);
    binding->addField(DFT_uint32,offsetof(StructureDeedLink,skill_Requirement),4,2);
    binding->addField(DFT_bstring,offsetof(StructureDeedLink,structureObjectString),128,3);
    binding->addField(DFT_uint8,offsetof(StructureDeedLink,requiredLots),1,4);
    binding->addField(DFT_bstring,offsetof(StructureDeedLink,stf_name),64,5);
    binding->addField(DFT_bstring,offsetof(StructureDeedLink,stf_file),64,6);
    binding->addField(DFT_float,offsetof(StructureDeedLink,healing_modifier),4,7);
    binding->addField(DFT_uint32,offsetof(StructureDeedLink,repair_cost),4,8);
    binding->addField(DFT_uint32,offsetof(StructureDeedLink,length), 4, 9);
    binding->addField(DFT_uint32,offsetof(StructureDeedLink,width), 4, 10);
    binding->addField(DFT_uint64,offsetof(StructureDeedLink,placementMask), 8, 11);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        deedLink	= new(StructureDeedLink);
        result->getNextRow(binding,deedLink);
        mDeedLinkList.push_back(deedLink);
    }

    if(result->getRowCount())
        LOG(INFO) << "Loaded structures.";

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
//
// a player has been removed from the permission list of a structure
//

void StructureManager::_HandleRemovePermission(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    //PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));

    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));

    uint32 returnValue;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_uint32,0,4);

    uint64 count;
    count = result->getRowCount();

    if (!count)
    {
    }
    result->getNextRow(binding,&returnValue);
    // 0 is sucess
    // 1 name doesnt exist
    // 2 name not on list
    // 3 Owner cannot be removed

    if(returnValue == 0)
    {
        BString name;
        name = asynContainer->name;
        name.convert(BSTRType_Unicode16);
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "player_removed", L"", L"", name.getUnicode16()), player);

        if(HouseObject*	house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(asynContainer->mStructureId)))
        {
            updateKownPlayerPermissions(house);
            StructureManagerAsyncContainer* asContainer = new StructureManagerAsyncContainer(Structure_Query_UpdateAdminPermission,NULL);
            asContainer->mStructureId = asynContainer->mStructureId;

            gWorldManager->getDatabase()->executeSqlAsync(this,asContainer,"SELECT PlayerID, FIELD(AdminType, 'ADMIN', 'VENDOR', 'BAN') FROM %s.structure_admin_data WHERE StructureID = %" PRIu64 " AND AdminType IN ('ADMIN', 'VENDOR', 'BAN');",mDatabase->galaxy(),asContainer->mStructureId);
            
        }
    }

    if(returnValue == 1)
    {
        BString name;
        name = asynContainer->name;
        name.convert(BSTRType_Unicode16);

        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "modify_list_invalid_player", L"", L"", name.getUnicode16()), player);
    }

    if(returnValue == 2)
    {
        BString name;
        name = asynContainer->name;
        //name.convert(BSTRType_Unicode16);
        name.convert(BSTRType_ANSI);
        name << " is not on the list";
        name.convert(BSTRType_Unicode16);
        gMessageLib->SendSystemMessage(name.getUnicode16(), player);
    }

    if(returnValue == 3)
    {
        BString name;
        name = asynContainer->name;
        name.convert(BSTRType_Unicode16);

        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "cannot_remove_owner", L"", L"", name.getUnicode16()), player);
    }


    //sendStructureAdminList(asynContainer->mPlayerId);

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
//
// after adding a name to the admin list we read it in again (as ID though)
// so dropping / picking up items in cells works

void StructureManager::_HandleUpdateAdminPermission(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    HouseObject*	house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(asynContainer->mStructureId));
    // it may be gone by now
    if(house)
        house->readRights(result);
}

//==================================================================================================
//
// A name has been added to (one of the) permission / ban lists of a structure
// if it was a playerhouse make sure to update our in memory admin list
// so pickup/drop works

void StructureManager::_HandleAddPermission(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));

    uint32 returnValue;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_uint32,0,4);

    uint64 count;
    count = result->getRowCount();

    if (!count)
    {
    }
    result->getNextRow(binding,&returnValue);
    // 0 is sucess
    // 1 name doesnt exist
    // 2 name already on list
    // 3 list is full (more than 36 entries)
    // 4 owner tried to add him/herselve to the ban list

    if(returnValue == 0)
    {
        BString name;
        name = asynContainer->name;
        //gMessageLib->sendSystemMessage(player,L"","player_structure","player_added","",name.getAnsi());
        name.convert(BSTRType_Unicode16);
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "player_added", L"", L"", name.getUnicode16()), player);

        //now read in the (admin) list again if its a playerHouse
        //we need to keep them in memory to handle drop/pickup in cells
        if(HouseObject*	house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(asynContainer->mStructureId)))
        {
            updateKownPlayerPermissions(house);
            StructureManagerAsyncContainer* asContainer = new StructureManagerAsyncContainer(Structure_Query_UpdateAdminPermission,NULL);
            asContainer->mStructureId = asynContainer->mStructureId;

            gWorldManager->getDatabase()->executeSqlAsync(this,asContainer,"SELECT PlayerID, FIELD(AdminType, 'ADMIN', 'VENDOR', 'BAN') FROM %s.structure_admin_data WHERE StructureID = %" PRIu64 " AND AdminType IN ('ADMIN', 'VENDOR', 'BAN');",mDatabase->galaxy(),asContainer->mStructureId);
            
        }
    }

    //no valid name
    if(returnValue == 1)
    {
        BString name;
        name = asynContainer->name;
        name.convert(BSTRType_ANSI);
        name.convert(BSTRType_Unicode16);

        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "modify_list_invalid_player", L"", L"", name.getUnicode16()), player);
    }

    //name already on the list
    if(returnValue == 2)
    {
        BString name;
        name = asynContainer->name;
        name.convert(BSTRType_ANSI);
        name << " is already on the list";
        name.convert(BSTRType_Unicode16);
        gMessageLib->SendSystemMessage(name.getUnicode16(), player);
    }

    //no more than 36 entries on the list
    if(returnValue == 3)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "too_many_entries"), player);
    }

    //dont ban the owner
    if(returnValue == 4)
    {
        gMessageLib->SendSystemMessage(L"You cannot Ban the structure's Owner", player);
    }

    mDatabase->destroyDataBinding(binding);

}

//==================================================================================================
//
// this loads basic (nonpersistant) structure item information for structure types
// used with camps -	loaded on startup

void StructureManager::_HandleNonPersistantLoadStructureItem(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    StructureItemTemplate* itemTemplate;

    DataBinding* binding = mDatabase->createDataBinding(14);
    binding->addField(DFT_uint32,offsetof(StructureItemTemplate,structure_id),4,0);
    binding->addField(DFT_uint32,offsetof(StructureItemTemplate,CellNr),4,1);
    binding->addField(DFT_uint32,offsetof(StructureItemTemplate,item_type),4,2);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mPosition.x),4,3);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mPosition.y),4,4);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mPosition.z),4,5);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mDirection.x),4,6);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mDirection.y),4,7);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mDirection.z),4,8);
    binding->addField(DFT_float,offsetof(StructureItemTemplate,mDirection.w),4,9);
    binding->addField(DFT_uint32,offsetof(StructureItemTemplate,tanType),4,10);

    binding->addField(DFT_bstring,offsetof(StructureItemTemplate,structureObjectString),128,11);
    binding->addField(DFT_bstring,offsetof(StructureItemTemplate,name),32,12);
    binding->addField(DFT_bstring,offsetof(StructureItemTemplate,file),32,13);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        itemTemplate = new(StructureItemTemplate);
        result->getNextRow(binding,itemTemplate);
        mItemTemplate.push_back(itemTemplate);
    }

    if(result->getRowCount())
        LOG(INFO) << "Loaded structure items.";

    mDatabase->destroyDataBinding(binding);

}

//==================================================================================================
//
// asynchronously checks whether the player is on the permissionlist list provided in the query
// after succesful verifying the entry the processVerification procedure is called
// to execute the provided command
// a special case is checking the ban / entry list when we send a structure create
// we then update the cell permission per delta depending on check outcome

void StructureManager::_HandleCheckPermission(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));

    uint32 returnValue;
    DataBinding* binding = mDatabase->createDataBinding(1);
    binding->addField(DFT_uint32,0,4);

    uint64 count;
    count = result->getRowCount();

    if (!count)
    {
        mDatabase->destroyDataBinding(binding);
        return;
    }
    result->getNextRow(binding,&returnValue);
    // 0 is on List
    // 1 name doesnt exist
    // 2 name not on list
    // 3 owner

    if((returnValue == 0)||(returnValue == 3))
    {
        // call processing handler
        // 3 means structure Owner
        processVerification(asynContainer->command,(returnValue == 3));

    }

    if(returnValue == 1)
    {
        BString name;
        name = asynContainer->name;
        name.convert(BSTRType_ANSI);

    }

    if(returnValue == 2)
    {
        if(asynContainer->command.Command == Structure_Command_CellEnter )
        {
            //the structure is private - we are not on the access list :(
            if(BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(asynContainer->command.StructureId)))
                building->updateCellPermissions(player,false);
        }
        else if(asynContainer->command.Command == Structure_Command_CellEnterDenial)
        {
            //in case the structure was private before we are now be allowed to enter
            //as we are not banned
            if(BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(asynContainer->command.StructureId)))
                building->updateCellPermissions(player,true);
        }
        else
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_admin"), player);
    }

    mDatabase->destroyDataBinding(binding);
}

//==================================================================================================
//
// asynchronously updates a provided attribute and calls a specified handler
// based on the command option

void StructureManager::_HandleUpdateAttributes(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->mPlayerId));

    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(asynContainer->mStructureId));

    // either can be gone by now
    if(!player || !structure)
        return;

    BString value;
    Type_QueryContainer container;

    DataBinding*	binding = mDatabase->createDataBinding(2);
    binding->addField(DFT_bstring,offsetof(Type_QueryContainer,mString),128,0);
    binding->addField(DFT_bstring,offsetof(Type_QueryContainer,mValue),128,1);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        result->getNextRow(binding,&container);

        if(strcmp(container.mString.getAnsi(),"schematicCustom") == 0)
        {
            FactoryObject* factory = dynamic_cast<FactoryObject*>(structure);
            if(factory)
                factory->setSchematicCustomName(container.mValue);
        }

        if(strcmp(container.mString.getAnsi(),"schematicName") == 0)
        {
            FactoryObject* factory = dynamic_cast<FactoryObject*>(structure);
            if(factory)
                factory->setSchematicName(container.mValue);
        }

        if(strcmp(container.mString.getAnsi(),"schematicFile") == 0)
        {
            FactoryObject* factory = dynamic_cast<FactoryObject*>(structure);
            if(factory)
                factory->setSchematicFile(container.mValue);
        }

        if(strcmp(container.mString.getAnsi(),"maintenance") == 0)
        {

            if(structure->hasAttribute("examine_maintenance"))
            {
                structure->setAttribute("examine_maintenance",container.mValue.getAnsi());
            }
            else
            {
                structure->addAttribute("examine_maintenance",container.mValue.getAnsi());
            }
        }

        if(strcmp(container.mString.getAnsi(),"power") == 0)
        {

            if(structure->hasAttribute("examine_power"))
            {
                structure->setAttribute("examine_power",container.mValue.getAnsi());
            }
            else
            {
                structure->addAttribute("examine_power",container.mValue.getAnsi());
            }

        }

        if(strcmp(container.mString.getAnsi(),"condition") == 0)
        {


            container.mValue.setLength(4);
            structure->setDamage(boost::lexical_cast<uint32>(container.mValue.getAnsi()));
        }

        if(strcmp(container.mString.getAnsi(),"name") == 0)
        {

            structure->setOwnersName(container.mValue);

        }
    }

    switch(asynContainer->command.Command)
    {
    case Structure_Command_AccessSchem:
    {
        FactoryObject* factory = dynamic_cast<FactoryObject*>(structure);
        if(factory)
            createNewFactorySchematicBox(player, factory);
    }
    break;

    case Structure_Command_Destroy:
    {
        structure->deleteStructureDBDataRead(player->getId());
    }
    break;

    case Structure_Command_DepositPower:
    {
        createPowerTransferBox(player,structure);
    }
    break;

    case Structure_Command_PayMaintenance:
    {
        createPayMaintenanceTransferBox(player,structure);
    }
    break;

    case Structure_Command_ViewStatus:
    {
        createNewStructureStatusBox(player, structure);
    }
    break;

    default:
        break;
    }

    mDatabase->destroyDataBinding(binding);


}
//==================================================================================================
//
// all region data loaded
//

void StructureManager::_HandleNoBuildRegionData(StructureManagerAsyncContainer* asynContainer,DatabaseResult* result)
{
    NoBuildRegionTemplate* noBuildTemplate;

    DataBinding* binding = mDatabase->createDataBinding(9);
    binding->addField(DFT_uint32,offsetof(NoBuildRegionTemplate,region_id),3,0);
    binding->addField(DFT_bstring,offsetof(NoBuildRegionTemplate,region_name),64,1);
    binding->addField(DFT_float,offsetof(NoBuildRegionTemplate,mPosition.x),4,2);
    binding->addField(DFT_float,offsetof(NoBuildRegionTemplate,mPosition.z),4,3);
    binding->addField(DFT_float,offsetof(NoBuildRegionTemplate,width), 5, 4);
    binding->addField(DFT_float,offsetof(NoBuildRegionTemplate,height), 5, 5);
    binding->addField(DFT_uint32,offsetof(NoBuildRegionTemplate,planet_id), 1, 6);
    binding->addField(DFT_uint32,offsetof(NoBuildRegionTemplate,build), 1,7);
    binding->addField(DFT_uint32,offsetof(NoBuildRegionTemplate,no_build_type),1,8);

    uint64 count;
    count = result->getRowCount();

    for(uint64 i = 0; i < count; i++)
    {
        noBuildTemplate	= new(NoBuildRegionTemplate);
        result->getNextRow(binding,noBuildTemplate);
        //set if it's a circle, we know it's a circle because it has a 0 width.
        noBuildTemplate->isCircle			=		(noBuildTemplate->width == 0);
        if(noBuildTemplate->isCircle)
        {
            noBuildTemplate->mRadius		=		noBuildTemplate->height/2;
            noBuildTemplate->mRadiusSq		=		noBuildTemplate->mRadius * noBuildTemplate->mRadius;
        }
        else
        {
            noBuildTemplate->mRadius		=		0;
            noBuildTemplate->mRadiusSq		=		0;
        }

        mNoBuildList.push_back(noBuildTemplate);
    }

    if(result->getRowCount())
        LOG(INFO) << "Loaded " << count << " NoBuildRegions.";

    mDatabase->destroyDataBinding(binding);
}


void StructureManager::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    StructureManagerAsyncContainer* asynContainer = (StructureManagerAsyncContainer*)ref;

    StructureManagerCommandMap::iterator it = gStructureManagerCmdMap.find(asynContainer->mQueryType);

    // A prepared statement that failed (logged) has no result.
    if(result && it != gStructureManagerCmdMap.end())
    {
        (this->*((*it).second))(asynContainer, result);
    }

    SAFE_DELETE(asynContainer);
}
