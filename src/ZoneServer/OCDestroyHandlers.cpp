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
#include "CraftingSession.h"
#include "HelperDroid.h"
#include "DroidManager.h"
#include "CraftingSessionFactory.h"
#include "CraftingTool.h"
#include "BuildingObject.h"
#include "CellObject.h"
#include "Datapad.h"
#include "Inventory.h"
#include "Item.h"
#include "ManufacturingSchematic.h"
#include "ObjectController.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectFactory.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "VehicleController.h"

//#include "IntangibleObject.h"
#include "ResourceContainer.h"
#include "SurveyTool.h"
#include "WaypointObject.h"
#include "Wearable.h"
#include "SpaceManager.h"
#include "ShipRooms.h"
#include "WorldManager.h"
#include "WorldConfig.h"
#include "UIManager.h"
#include "Vendor.h"
#include "VendorManager.h"

#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"


//======================================================================================================================
//
// server destroy object
// remove from db if indicated, then call worldmanager destroyObject

// Players destroy what is theirs: what is in their datapad, what they carry
// or have in the bank, and what stands in a building they administer and are in.
bool ObjectController::_mayDestroy(PlayerObject* player, uint64 objectId)
{
	const uint64 playerId = player->getId();
	Datapad* datapad = player->getDataPad();
	if(datapad && (datapad->getManufacturingSchematicById(objectId) || datapad->getWaypointById(objectId)))
	{
		return true;
	}

	Object* object = gWorldManager->getObjectById(objectId);
	if(!object || dynamic_cast<CreatureObject*>(object))
	{
		return false;
	}

	// up through the bags it is in
	uint64 parentId = object->getParentId();
	for(int depth = 0; parentId && depth < 16; ++depth)
	{
		if(parentId == playerId || parentId == playerId + INVENTORY_OFFSET || parentId == playerId + BANK_OFFSET || parentId == playerId + DATAPAD_OFFSET)
		{
			return true;
		}
		Object* parent = gWorldManager->getObjectById(parentId);
		if(!parent)
		{
			return false;
		}
		if(CellObject* cell = dynamic_cast<CellObject*>(parent))
		{
			if(gSpaceManager->shipAround(cell))
			{
				return !dynamic_cast<ShipFixture*>(object) && gSpaceManager->mayArrange(player, cell->getParentId());
			}
			BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId()));
			CellObject* playerCell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
			return building && playerCell && playerCell->getParentId() == building->getId() && building->hasAdminRights(playerId);
		}
		parentId = parent->getParentId();
	}
	return false;
}

//======================================================================================================================

void ObjectController::destroyObject(uint64 objectId)
{
	PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(mObject);
	Datapad* datapad				= playerObject->getDataPad();
	Object*			object			= gWorldManager->getObjectById(objectId);

	//could be a schematic!
	ManufacturingSchematic* schem	= datapad->getManufacturingSchematicById(objectId);

	if(schem != NULL)
	{
		//delete schematic
		datapad->removeManufacturingSchematic(objectId);

		//delete schematic object
		gObjectFactory->deleteObjectFromDB(schem);
		gMessageLib->sendDestroyObject(objectId,playerObject);

		return;
	}

	// could be a waypoint
	if(object == NULL)
	{
		object = datapad->getWaypointById(objectId);
	}

	// or something else
	if(object == NULL)
	{
		DLOG(INFO) << "ObjController::destroyObject: could not find object " << objectId;
		return;
	}

	// waypoint
	if(object->getType() == ObjType_Waypoint)
	{
		// delete from db
		gObjectFactory->deleteObjectFromDB(object);

		//remove from grid and/or container
		gWorldManager->destroyObject(object);
		
	}

	//Inangible Objects
	if(object->getType() == ObjType_Intangible)
	{
		if(DroidDevice* droid = dynamic_cast<DroidDevice*>(object))
		{
			gDroidManager->destroy(playerObject, droid);
			return;
		}
		if(HelperDevice* helper = dynamic_cast<HelperDevice*>(object))
		{
			gHelpers.destroyedBy(playerObject, helper);
			return;
		}
		if(PetDevice* pet = dynamic_cast<PetDevice*>(object))
		{
			gPetManager->destroy(playerObject, pet);
			return;
		}

		gObjectFactory->deleteObjectFromDB(object);
		
		//remove from grid and/or container
		gWorldManager->destroyObject(object);
		
	}


	// tangible
	else if(object->getType() == ObjType_Tangible)
	{
		TangibleObject* tangibleObject = dynamic_cast<TangibleObject*>(object);
		Inventory* inventory = dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

		// a component in a slot of the crafting window: it has to come out of there first
		CraftingSession* session = playerObject->getCraftingSession();
		if(session && session->getManufacturingSchematic() && object->getParentId() == session->getManufacturingSchematic()->getId())
		{
			DLOG(INFO) << "ObjController::destroyObject: " << objectId << " is being used for crafting";
			return;
		}

		// items
		if(Item* item = dynamic_cast<Item*>(tangibleObject))
		{
			// handle any family specifics
			switch(item->getItemFamily())
			{
				case ItemFamily_CraftingTools:	_handleDestroyCraftingTool(dynamic_cast<CraftingTool*>(item));	break;
				case ItemFamily_Instrument:		_handleDestroyInstrument(item);									break;

				default:break;
			}

		}
		
		
		// reset pending ui callbacks
		playerObject->resetUICallbacks(object);

		gSpatialIndexManager->RemoveObjectFromWorld(object);

		// delete from db CAVE :: mark if its an Object saved in the db!!!!
		// temporary placed instruments are not saved in the db
		gObjectFactory->deleteObjectFromDB(object);

		//remove from grid and/or container
		gWorldManager->destroyObject(object);
		
	}
}

//======================================================================================================================
//
// server destroy object
//

void ObjectController::_handleServerDestroyObject(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    BString volume;

    message->getStringUnicode16(volume);

    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if(Vendor* vendor = player ? dynamic_cast<Vendor*>(gWorldManager->getObjectById(targetId)) : NULL)
    {
        gVendorManager->destroy(player, vendor);
        return;
    }

    if(!player || !_mayDestroy(player, targetId))
    {
        LOG(WARNING) << "Player " << mObject->getId() << " may not destroy " << targetId;
        return;
    }

    destroyObject(targetId);
}

//========================================================================================
//
// handleDestroyCraftingTool
//

void ObjectController::_handleDestroyCraftingTool(CraftingTool* tool)
{
    // what is being made with it ends with it
    CraftingSession* session = dynamic_cast<PlayerObject*>(mObject)->getCraftingSession();
    if(session && session->getTool() == tool)
    {
        gCraftingSessionFactory->destroySession(session);
    }

    // if the tool is currently busy, remove it from the processlist
    // and delete the item it contains
    // keeping items in tools, when logging out, is currently not supported

    if(Item* currentToolItem = tool->getCurrentItem())
    {
        gWorldManager->removeBusyCraftTool(tool);

        gMessageLib->sendDestroyObject(currentToolItem->getId(),dynamic_cast<PlayerObject*>(mObject));
        gObjectFactory->deleteObjectFromDB(currentToolItem);
    }
}

//========================================================================================
//
// handleDestroyInstrument
//

void ObjectController::_handleDestroyInstrument(Item* item)
{
    PlayerObject*	playerObject		= dynamic_cast<PlayerObject*>(mObject);
    Item*			tempInstrument		= NULL;
    Item*			permanentInstrument	= NULL;

    // first, stop playing, if its currently in use
    if(playerObject->getPerformingState() == PlayerPerformance_Music)
    {
        // equipped instrument
        if(item == dynamic_cast<Item*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left))
                || playerObject->getPlacedInstrumentId())
        {
            gEntertainerManager->stopEntertaining(playerObject);
        }
    }

    // handle destruction of instanced instruments, placed in world
    if(playerObject->getPlacedInstrumentId())
    {
        // get the instruments
        tempInstrument = dynamic_cast<Item*>(gWorldManager->getObjectById(playerObject->getPlacedInstrumentId()));

        if(!tempInstrument)
        {
            return;
        }

        permanentInstrument = dynamic_cast<Item*>(gWorldManager->getObjectById(tempInstrument->getPersistantCopy()));

        if(!permanentInstrument)
        {
            return;
        }

        // the temporary gets ALWAYS deleted
        // update the attributes of the permanent Instrument
        if(tempInstrument == item)
        {
            permanentInstrument->setPlaced(false);
            permanentInstrument->setNonPersistantCopy(0);
            playerObject->setPlacedInstrumentId(0);
        }
        // it is the permanent Instrument delete the temporary copy too
        else if(permanentInstrument == item)
        {
            destroyObject(tempInstrument->getId());
        }
    }
}

//========================================================================================



