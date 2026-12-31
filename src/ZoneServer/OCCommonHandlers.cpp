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

#include <set>
#include "OCCommonHandlers.h"
#include "AnalysisTool.h"
#include "PilotDroids.h"
#include "DroidManager.h"
#include "PetManager.h"
#include "AttachmentManager.h"
#include "Bank.h"
#include "BankTerminal.h"
#include "CellObject.h"
#include "EntertainerManager.h"
#include "Item_Enums.h"
#include "Weapon.h"
#include "Container.h"
#include "ContainerObjectFactory.h"
#include "CraftingTool.h"
#include "CurrentResource.h"
#include "Datapad.h"
#include "IntangibleObject.h"
#include "FactoryCrate.h"
#include "Inventory.h"
#include "Lightsaber.h"
#include "JunkManager.h"
#include "Item.h"
#include "LootManager.h"
#include "ManufacturingSchematic.h"
#include "MissionObject.h"
#include "NPCObject.h"
#include "CombatManager.h"
#include "ObjectController.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectFactory.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "ResourceContainer.h"
#include "ResourceManager.h"
#include "Shuttle.h"
#include "SurveyTool.h"
#include "BuildingObject.h"
#include "TravelMapHandler.h"
#include "Trade.h"
#include "TravelTerminal.h"
#include "TreasuryManager.h"
#include "Tutorial.h"
#include "UIManager.h"
#include "Vendor.h"
#include "VendorManager.h"
//#include "Wearable.h"
#include "WorldConfig.h"
#include "SpaceManager.h"
#include "ShipRooms.h"
#include "WorldManager.h"
#include "ContainerManager.h"
#include "ZoneOpcodes.h"
#include "Utils/clock.h"

#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Common/EventDispatcher.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "CraftingSession.h"
#include "ZoneServer/StateManager.h"
#include "ZoneServer/LocomotionState.h"
#include "CombatManager.h"
#include "Common/FoodRules.h"
#include "SwgProtocol/BurstRunEvents.h"
#include "SwgProtocol/ObjectControllerEvents.h"

#include <cassert>
#include <cerrno>
#include <cstdlib>
#include "ScriptEngine/ScriptEngine.h"
#include "ScriptedItem.h"

using ::common::IEventPtr;
using ::common::OutOfBand;
using ::swg_protocol::BurstRunEndEvent;
using ::swg_protocol::BurstRunCooldownEndEvent;
using ::swg_protocol::object_controller::PreCommandExecuteEvent;

//=============================================================================

void ObjectController::_handleBoardTransport(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(mObject);

    ObjectSet		inRangeObjects;
    float			boardingRange	= 25.0;

    if(playerObject->states.getPosture() == CreaturePosture_SkillAnimating)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), playerObject);
        return;
    }

    BString str;
    message->getStringUnicode16(str);
    str.convert(BSTRType_ANSI);
    str.toLower();

    if((str.getCrc() != BString("transport").getCrc()))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("travel", "boarding_what_shuttle"), playerObject);
        return;
    }

    gSpatialIndexManager->getObjectsInRange(playerObject,&inRangeObjects,ObjType_Creature | ObjType_NPC, boardingRange, true);

	// iterate through the results
	ObjectSet::iterator it = inRangeObjects.begin();

	while(it != inRangeObjects.end())
	{
        if(Shuttle* shuttle = dynamic_cast<Shuttle*>(*it))
        {
            // in range check
            if(playerObject->getParentId() !=  shuttle->getParentId())
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("travel", "boarding_too_far"), playerObject);
                return;
            }

            if (!shuttle->availableInPort())
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("travel", "shuttle_not_available"), playerObject);
                return;
            }

            shuttle->useShuttle(playerObject);

            return;
        }

        ++it;
    }

    gMessageLib->SendSystemMessage(::common::OutOfBand("structure/structure_messages", "boarding_what_shuttle"), playerObject);
}

//=============================================================================
//
// open container
//
void ObjectController::_handleOpenContainer(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{

	PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(mObject);
	Object*			itemObject		= gWorldManager->getObjectById(targetId);

	if (itemObject)
	{
		if(glm::distance(playerObject->getWorldPosition(), itemObject->getWorldPosition()) > 10)
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), playerObject);
			return;
		}

		// Only a smuggler gets it open (SlicingManager), or spoils its lock.
		Item* locked = dynamic_cast<Item*>(itemObject);
		if (locked && locked->getItemType() == ItemType_LockedContainer)
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("slicing/slicing", locked->hasInternalAttribute("slice") ? "broken" : "locked"), playerObject);
			return;
		}

		// a script's own container (Script.OnOpen)
		if (ScriptedThing* thing = dynamic_cast<ScriptedThing*>(itemObject))
		{
			int64_t opens = 0;
			if (!thing->getCapacity())
			{
				// one that is only searched: opening it is using it
				gScriptEngine->dotNet().ask(ScriptQuestion::UseThing, {targetId, playerObject->getId()}, opens);
				return;
			}
			if (gScriptEngine->dotNet().ask(ScriptQuestion::OpenThing, {targetId, playerObject->getId()}, opens) && opens)
			{
				gContainerManager->registerPlayerToContainer(itemObject, playerObject);
				gMessageLib->sendOpenedContainer(targetId, playerObject);
			}
			return;
		}

		bool aContainer = false;

		gScriptEngine->raiseEvent(ScriptEvent("container_opened", targetId, playerObject->getId()));

		if (itemObject->getType() == ObjType_Tangible)
		{
			TangibleObject* tangObj = dynamic_cast<TangibleObject*>(itemObject);
			if (tangObj->getTangibleGroup() == TanGroup_Container)
			{
				// Request container contents.
				gContainerFactory->requestObject(this,targetId,TanGroup_Container,0,playerObject->getClient());
				aContainer = true;
			}

			//this might be a backpack
			//or a chest - it needs to have a capacity to be a container!
			if (tangObj->getCapacity())
			{
				//checkContainingContainer checks the permission
				if(checkContainingContainer(tangObj->getId(),playerObject->getId()))
				{
					aContainer = true;
					
					//register the player to the container and create the content
					gContainerManager->registerPlayerToContainer(tangObj,playerObject);
				}
			}
		}
		//its not a Container* Object however in theory it still can be a backpack for example
		if (!aContainer)
		{
			// STF: container_error_message Key: container8 does not seem to be working, using this custom string temperary.
			gMessageLib->SendSystemMessage(L"You do not have permission to access that container.", playerObject);
		}
		else
		{
            gMessageLib->sendOpenedContainer(lightsaber::shown(targetId), playerObject);
        }
    }
    else
    {
        DLOG(INFO) <<  "ObjectController::_handleOpenContainer: INVALID Object id " << targetId;
    }
}

void ObjectController::_handleCloseContainer(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(mObject);

    gScriptEngine->raiseEvent(ScriptEvent("container_closed", targetId, playerObject->getId()));
}


//=============================================================================
//
// transfer item
//

void ObjectController::_handleTransferItem(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
	_handleTransferItemMisc(targetId, message, cmdProperties);
}

//=============================================================================
//
// The bank's safe deposit box (KNOWN_ISSUES #27): only its owner, at a bank
// terminal on the bank's planet, once the box has been opened (loaded).
//
static bool safetyDepositReachable(Bank* bank, PlayerObject* player)
{
	if(!player || bank->getParentId() != player->getId())
	{
		return false;
	}
	if(static_cast<uint32>(bank->planet()) != gWorldManager->getZoneId())
	{
		gMessageLib->SendSystemMessage(L"You are not a member of this bank.", player);
		return false;
	}
	if(bank->getLoadState() != LoadState_Loaded)
	{
		return false;
	}
	Object* terminal = gWorldManager->getNearestTerminal(player, TanType_BankTerminal, 16);
	if(!terminal || glm::distance(terminal->getWorldPosition(), player->getWorldPosition()) > 16.0f)
	{
		gMessageLib->SendSystemMessage(L"You must be at a bank terminal to use your safe deposit box.", player);
		return false;
	}
	return true;
}

//=============================================================================
//
// checks whether we have access to the container containing the item
//

bool ObjectController::checkContainingContainer(uint64 containingContainer, uint64 playerId)
{
	Object* container = gWorldManager->getObjectById(containingContainer);
	
	if(!container)
	{
		//it might be our inventory or the inventory of a creature were looting
		//PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
		if(containingContainer == (playerId + INVENTORY_OFFSET))
		{
			//its our inventory ... - return true
			return true;
		}

		// A corpse we may loot: a dead creature's inventory, with loot
		// rights and near it (the same checks as the corpse's loot radial).
		NPCObject* corpse = dynamic_cast<NPCObject*>(gWorldManager->getObjectById(containingContainer - INVENTORY_OFFSET));
		PlayerObject* looter = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
		if (corpse && looter && corpse->isDead()
			&& corpse->allowedToLoot(playerId, looter->getGroupId()))
		{
			if (!LootManager::inReach(looter, corpse))
			{
				gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), looter);
				return false;
			}
			Inventory* corpseInventory = dynamic_cast<Inventory*>(corpse->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
			if (corpseInventory && corpseInventory->getId() == containingContainer)
			{
				return true;
			}
		}

		return false;

	}

	if(containingContainer == playerId)
	{
		//its us
		return true;
	}

	if(Bank* bank = dynamic_cast<Bank*>(container))
	{
		return safetyDepositReachable(bank, dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId)));
	}

	// a droid's storage or memory: its master's, beside it
	if(DroidObject* droid = gDroidManager->holderOf(container))
	{
		PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
		return player && droid->owner() == playerId && glm::distance(player->getWorldPosition(), droid->getWorldPosition()) <= 10.0f;
	}

	// in a room of a ship, or in something there
	if(uint64 ship = gSpaceManager->shipAround(container))
	{
		PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
		if(player && !gSpaceManager->mayArrange(player, ship))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), player);
			return false;
		}
		return player != nullptr;
	}

	uint64 ownerId = gSpatialIndexManager->getObjectMainParent(container);

	Object* object = dynamic_cast<Object*>(gWorldManager->getObjectById(ownerId));

	//it might be the inventory
	if(!object)
	{
		//Hack ourselves an inventory .... - its not part of the world ObjectMap
        if((ownerId - INVENTORY_OFFSET) == playerId)
		{
			object = gWorldManager->getObjectById(playerId);
		}
	}

	if(BuildingObject* building = dynamic_cast<BuildingObject*>(object))
	{
		if(building->hasAdminRights(playerId) || gWorldConfig->isTutorial())
		{
			return true;
		}
		return false;
	}

	if(CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(ownerId)))
	{
		if(BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId())))
		{
			if(building->hasAdminRights(playerId))
			{
				//now test whether we are in the same building
				PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
				if(CellObject* playercell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId())))
				{
					if(BuildingObject* playerparent = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(playercell->getParentId())))
					{
						//still get in a range check ???
						return true;
					}
				}
			}
		}
		return false;
	}

	if(PlayerObject* player = dynamic_cast<PlayerObject*>(object))
	{
		if(player->getId() == playerId)
		{
			return true;
		}
		else
			return false;
	}

	//todo handle factory hoppers

	//todo handle loot permissions
	if(CreatureObject* creature = dynamic_cast<CreatureObject*>(object))
	{
	}

	
	return true;
}

//=============================================================================
//
// checks whether we have a valid and useable targetcontainer
//


bool ObjectController::checkTargetContainer(uint64 targetContainerId, Object* object)
{
	PlayerObject*	playerObject	=	dynamic_cast<PlayerObject*>(mObject);
	Inventory*		inventory		=	dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
	
	TangibleObject* tangibleItem = dynamic_cast<TangibleObject*>(object);
	
	//if its a backpack etc we want to know how many items are in it!
	uint32 objectSize = tangibleItem->getHeadCount();

	//********************
	//this is a special case as we are equipping the item
	//so handle it separately 
	if(playerObject->getId() == targetContainerId)
	{
		//check for equip restrictions!!!!
		//we cant drop that check - further down we assume that the transfer is accepted
		// a failing equip will just loose us our item in the receiving container and crash the server in the end
		return playerObject->getEquipManager()->CheckEquipable(object);		
	}
	
	//*****************************
	//ok everything else is a tangible Object
	Object* targetContainer = gWorldManager->getObjectById(targetContainerId);
	
	//sanity check - 
	if(!targetContainer)
	{
		//inventory is NOT part of the main ObjectMap - everything else should be in there
		if(inventory && (inventory->getId() != targetContainerId))
		{
			return false;
		}
		if(inventory)
			targetContainer = dynamic_cast<TangibleObject*>(inventory);
		else
		{
			DLOG(INFO) << "ObjController::_handleTransferItemMisc: TargetContainer is NULL and not an inventory :(";
			return false;
		}
		
	}

	if(DroidObject* droid = gDroidManager->holderOf(targetContainer))
	{
		TangibleObject* storage = dynamic_cast<TangibleObject*>(targetContainer);
		if(droid->owner() != playerObject->getId() || glm::distance(playerObject->getWorldPosition(), droid->getWorldPosition()) > 10.0f || dynamic_cast<Vendor*>(object))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), playerObject);
			return false;
		}
		// Its memory holds manufacturing schematics only (moveSchematic).
		Item* pad = dynamic_cast<Item*>(targetContainer);
		if(pad->getItemType() > 7310)
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container28"), playerObject);
			return false;
		}
		if(tangibleItem->getCapacity())
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container12"), playerObject);
			return false;
		}
		if(!storage->checkCapacity(objectSize + 1))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container03"), playerObject);
			return false;
		}
		return true;
	}

	// only parts of ships, all of one kind
	if(AnalysisTool* tool = dynamic_cast<AnalysisTool*>(targetContainer))
	{
		if(!tool->takes(playerObject, object))
		{
			return false;
		}
	}

	if(gSpaceManager->shipAround(targetContainer))
	{
		return gSpaceManager->mayPutInto(playerObject, targetContainer, tangibleItem);
	}

	// Into somebody else's hands or inventory: no creature takes anything this way. Players
	// trade, scripts and conversations have ways of their own. A vendor is no container.
	Object* holder = targetContainer;
	for(int depth = 0; holder && !dynamic_cast<CreatureObject*>(holder) && depth < 16; ++depth)
	{
		holder = gWorldManager->getObjectById(holder->getParentId());
	}
	Vendor* hired = dynamic_cast<Vendor*>(targetContainer);
	if(hired && gVendorManager->mayDress(playerObject, hired))
	{
		// he puts it on, and the thing is gone
		gVendorManager->wear(playerObject, hired, tangibleItem);
		return false;
	}
	if((holder && dynamic_cast<CreatureObject*>(holder) && holder != playerObject) || hired)
	{
		gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), playerObject);
		return false;
	}

	if(Bank* bank = dynamic_cast<Bank*>(targetContainer))
	{
		if(!safetyDepositReachable(bank, playerObject))
		{
			return false;
		}
	}
	// only a Jedi's own crystals, into his own
	if(lightsaber::isCrafted(targetContainer))
	{
		return checkContainingContainer(targetContainerId, playerObject->getId()) && lightsaber::takes(playerObject, targetContainer, object);
	}

	//====================================================================00
	//check access permissions first

	bool access = false;
	bool fit	 = false;

	//********************
	//The tutorial Container is a special case
	//so handle it separately
	Container* container = dynamic_cast<Container*>(targetContainer );
	if (container)
	{
		if (gWorldConfig->isTutorial())
		{
			// We don't allow users to place item in the container.
			// gMessageLib->sendSystemMessage(playerObject,L"","event_perk","chest_can_not_add");
			gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "remove_only"), playerObject);
			return false;
		}
	}

	//********************
	//Factory Outputhopper is retrieve only
	//access has been granted through the UI already
	TangibleObject* tangibleContainer = dynamic_cast<TangibleObject*>(targetContainer);
	if((tangibleContainer)&&(strcmp(tangibleContainer->getName().getAnsi(),"ingredient_hopper")==0))
	{
		//do we have access rights to the factories hopper?? this would have to be checked asynchronously
		//for now we can only access the hoppers UI through the client and checking our permission so its proven already
		//a hacker might in theory exploit this, though factories items should only be in memory when someone accesses the hopper

		access = true;
	}
	
	//====================================================================================
	//get the mainOwner of the container - thats a building or a player or an inventory
	//
	
	uint64 ownerId = gSpatialIndexManager->getObjectMainParent(targetContainer);
	
	Object* objectOwner = dynamic_cast<Object*>(gWorldManager->getObjectById(ownerId));

	if(BuildingObject* building = dynamic_cast<BuildingObject*>(objectOwner))
	{
		if(building->hasAdminRights(playerObject->getId()))
		{
			access = true;
			//do we have enough room ?
			if(building->checkCapacity(objectSize))
			{
				//*****************************
				//if it is the House wé dont need to check a containers capacity further down
				if(!tangibleContainer)   //mainly as the container might not exist if its placed in the house directly
					return true;

				if(tangibleContainer->checkCapacity(objectSize,playerObject))
					return true;
				else
					return false;
			}
			else
			{
				//This container is full. 
				gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container03"), playerObject);
				return false;
			}
			
		}
		else
		{
			//You do not have permission to access that container. 
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), playerObject);
			return false;
		}

		
	}

	//**********************************
	//the inventory is *NOT* part of the worldmanagers ObjectMap  
	//this is our inventory - we are allowed to put stuff in there - but is there still enough place ?
	if(inventory&& (inventory->getId() == ownerId))
	{
		//make sure its our inventory!!!!!!
		access = ((inventory->getId()- INVENTORY_OFFSET) == playerObject->getId());
		if(!access)
		{
			//You do not have permission to access that container. 
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), playerObject);
			return false;
		}
		
		//check space in inventory
		fit = inventory->checkCapacity(1,playerObject,true);
		if(!fit)
		{
			//This container is full. 
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container03"), playerObject);
			return false;
		}
	}	
	
	//if this is a tangible container (backpack, satchel) we want to make sure,
	//that we do not put another backpack in it.
	//in other words, the contained container MUST be smaller than the containing container

	//**********************
	//check capacity - return false if full
	//we wont get here if its an inventory
	if(tangibleContainer && (!tangibleContainer->checkCapacity(objectSize,playerObject))) //automatically sends errormsg to player
	{
		return false;
	}

	// neither a room nor a container: nothing can be put there
	if(!tangibleContainer)
	{
		gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), playerObject);
		return false;
	}

	uint32 containingContainersize =  tangibleContainer->getCapacity();
	uint32 containedContainersize =  tangibleItem->getCapacity();

	//we can only add smaller containers inside other containers
	if(containedContainersize >= containingContainersize)
	{
		//This item is too bulky to fit inside this container.
		gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container12"), playerObject);
		return false;
	}


	return true;
}

// Given to an NPC: what a script wants to have there (Script.OnPut). It has to lie in the inventory itself.
static void giveTo(PlayerObject* player, NPCObject* npc, TangibleObject* thing)
{
	Inventory* inventory = player->getInventory();
	int64_t done = 0;
	if (!inventory || thing->getParentId() != inventory->getId() || player->isDead() || player->isIncapacitated() || player->getTrade()->isOffered(thing)
		|| glm::distance(player->getWorldPosition(), npc->getWorldPosition()) > 10
		|| !gScriptEngine->dotNet().ask(ScriptQuestion::PutInto, {npc->getId(), player->getId(), thing->getId()}, done))
	{
		gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container28"), player);
	}
}

//=============================================================================
//
// What the client sends when something is dropped on somebody: the thing, and who gets it. Between players it begins a trade instead.

void ObjectController::_handleGiveItem(uint64 targetId, Message* message, ObjectControllerCmdProperties* cmdProperties)
{
	BString text;
	message->getStringUnicode16(text);
	uint64 receiver = 0;
	if (swscanf(text.getUnicode16().c_str(), L"%" WidePRIu64, &receiver) == 1 && !dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(receiver))
		&& dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(receiver)))
	{
		_transferItem(targetId, receiver, 0xffffffff, 0, 0, 0);
	}
}

//=============================================================================
//
// removes our item from the container containing it
//

bool ObjectController::removeFromContainer(uint64 targetContainerId, uint64 targetId)
{
	PlayerObject*	playerObject	=	dynamic_cast<PlayerObject*>(mObject);
	Object*			itemObject		=	gWorldManager->getObjectById(targetId);
	Inventory*		inventory		=	dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
	TangibleObject* targetContainer = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(targetContainerId));

	TangibleObject* tangible = dynamic_cast<TangibleObject*>(itemObject);

	Item* item = dynamic_cast<Item*>(itemObject);

	// its us
	if (tangible->getParentId() == playerObject->getId())
	{
		// unequip it
		bool unequipped = playerObject->getEquipManager()->unEquipItem(itemObject);
		// The weapon in hand may have changed: the target window's accuracy.
		gCombatManager->sendWeaponRanges(playerObject);
		return unequipped;
		
	}
	
	//the containerObject is the container used in the tutorial or some random dungeon container
	Container* container = dynamic_cast<Container*>(gWorldManager->getObjectById(tangible->getParentId()));
	if (container)
	{
		gScriptEngine->raiseEvent(ScriptEvent("item_transferred", targetId, playerObject->getId())
			.set("from_container", static_cast<double>(container->getId())));
		container->removeObject(itemObject);
		//gContainerManager->destroyObjectToRegisteredPlayers(container, tangible->getId());
		if (gWorldConfig->isTutorial())
		{
			// If object is owned by player (private owned for instancing), we remove the owner from the object.
			// what is this used for ???
			if (itemObject->getPrivateOwner() == playerObject->getId())
			{
				itemObject->setPrivateOwner(0);
			}
		}
		return true;
	}

	//creature inventories are a special case - their items are temporary!!! we cannot loot them directly
	CreatureObject* unknownCreature;
	Inventory*		creatureInventory;


	if (itemObject->getParentId() &&
		(unknownCreature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(itemObject->getParentId() - INVENTORY_OFFSET))) &&
		(creatureInventory = dynamic_cast<Inventory*>(unknownCreature->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory))) &&
		(creatureInventory->getId() == itemObject->getParentId()) && (creatureInventory->getId() != inventory->getId()))
	{
		
		// something that a script has put there (Script.OnTake): it gives him the thing itself, or says why not
		int64_t scripts = 0;
		const bool taken = gScriptEngine->dotNet().ask(ScriptQuestion::TakeThing, {targetId, playerObject->getId()}, scripts);
		if(taken && !scripts)
		{
			return false;
		}

		if(!creatureInventory->removeObject(itemObject))
		{
			LOG(WARNING) << "ObjectController::removeFromContainer: Internal Error could not remove  " <<  itemObject->getId() << " from creature inventory "  << creatureInventory->getId();
			return false;
		}


		// we destroy the item in this case as its a temporary!! 
		// we do not want to clog the db with unlooted items
		gContainerManager->destroyObjectToRegisteredPlayers(creatureInventory, tangible->getId());
		// The corpse's loot window sends its items without registering the
		// player to the corpse, so the looter is told separately.
		if (!creatureInventory->checkRegisteredWatchers(playerObject))
		{
			gMessageLib->sendDestroyObject(tangible->getId(), playerObject);
		}

		ObjectIDList* invObjList = creatureInventory->getObjects();
		if (invObjList->size() == 0)
		{
			// Put this creature in the pool of delayed destruction and remove the corpse from scene.
			gWorldManager->addCreatureObjectForTimedDeletion(creatureInventory->getParentId(), LootedCorpseTimeout);
		}
		
		gScriptEngine->raiseEvent(ScriptEvent("item_transferred", targetId, playerObject->getId())
			.set("from_container", static_cast<double>(creatureInventory->getId()))
			.set("corpse", static_cast<double>(creatureInventory->getParentId())));

		//bail out here and request the item over the db - as the item in the NPC has a temporary id and we dont want that in the db
		// This ensure that we do not use/store any of the temp id's in the database.
        if (!taken)
        {
            gObjectFactory->requestNewLootedItem(inventory, item, inventory->getId());
        }

		// The temporary item is out of the corpse's inventory; free it.
		gWorldManager->destroyObject(itemObject);
		return false;

	}		   

	//cells are NOT tangibles - thei are static Objects
	CellObject* cell;
	if(cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(itemObject->getParentId())))
	{
		// Stop playing if we pick up the (permanently placed) instrument we are playing
		if (item && (item->getItemFamily() == ItemFamily_Instrument))
		{
			uint32 instrumentType = item->getItemType();
			if ((instrumentType == ItemType_Nalargon) || (instrumentType == ItemType_omni_box) || (instrumentType == ItemType_nalargon_max_reebo))
			{
				// It's a placeable original instrument.
				// Are we targeting the instrument we actually play on?
				if (playerObject->getActiveInstrumentId() == item->getId())
				{
					gEntertainerManager->stopEntertaining(playerObject);
				}
			}
		}
		
		//we *cannot* remove static tangibles like the structureterminal!!!!
		if(tangible->getStatic())
		{
			return false;
		}

		// Remove object from cell.
		cell->removeObject(itemObject);
		return true;
	}

	//some other container ... hopper backpack chest etc
	TangibleObject* containingContainer = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(tangible->getParentId()));
	if(containingContainer && containingContainer->removeObject(itemObject))
	{
		return true;
	}
	
	return false;
}

// What can't be given away (no_trade) belongs to the player who moves it first: that is always
// the one who has got it. His id is kept with the thing (no_trade_owner).
namespace {

template<typename Action>
bool everyNoTradeIn(Object* object, Action action, int depth = 0)
{
	if(!object || depth > 8)
	{
		return true;
	}
	if(object->hasInternalAttribute("no_trade") && !action(object))
	{
		return false;
	}
	TangibleObject* tangible = dynamic_cast<TangibleObject*>(object);
	if(tangible)
	{
		for(uint64 id : *tangible->getObjects())
		{
			if(!everyNoTradeIn(gWorldManager->getObjectById(id), action, depth + 1))
			{
				return false;
			}
		}
	}
	return true;
}

// neither it nor anything in it is somebody else's
bool noTradeAllows(Object* object, uint64 playerId)
{
	return everyNoTradeIn(object, [playerId] (Object* thing) {
		return !thing->hasInternalAttribute("no_trade_owner") || thing->getInternalAttribute<uint64>("no_trade_owner") == playerId;
	});
}

void noTradeBind(Object* object, uint64 playerId)
{
	everyNoTradeIn(object, [playerId] (Object* thing) {
		if(!thing->hasInternalAttribute("no_trade_owner") && dynamic_cast<Item*>(thing))
		{
			thing->setInternalAttributeIncDB("no_trade_owner", std::to_string(playerId));
		}
		return true;
	});
}
}

//	Transfer items between player inventories, containers and cells. Also handles transfer from  creature inventories (looting).
//	Also handles trandfer between player inventory and player (equipping items).
//	We don't handle transfer to the world outside.
//

void ObjectController::_handleTransferItemMisc(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
	BString			dataStr;
	uint64			targetContainerId;
	uint32			linkType;
	float			x,y,z;

	message->getStringUnicode16(dataStr);

	if(swscanf(dataStr.getUnicode16().c_str(),L"%" WidePRIu64 L" %u %f %f %f",&targetContainerId,&linkType,&x,&y,&z) != 5)
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: bad parameters";
		return;
	}
	_transferItem(targetId, targetContainerId, linkType, x, y, z);
}

void ObjectController::_transferItem(uint64 targetId, uint64 targetContainerId, uint32 linkType, float x, float y, float z)
{
	//we need to make sure that ONLY equipped items are contained by the player
	//all other items are contained by the inventory!!!!!!!!

	PlayerObject*	playerObject	=	dynamic_cast<PlayerObject*>(mObject);
	Object*			itemObject		=	gWorldManager->getObjectById(targetId);
	Inventory*		inventory		=	dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
	CellObject*		cell;

	// for the client a lightsaber has an inventory of its own in it
	targetContainerId = lightsaber::real(targetContainerId);

	// Manufacturing schematics are in the datapad's own list. They go into a droid's memory and come back.
	if (gDroidManager->moveSchematic(playerObject, targetId, targetContainerId))
	{
		return;
	}

	if (!itemObject)
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: no such object";
		return;
	}

	TangibleObject* tangible = dynamic_cast<TangibleObject*>(itemObject);
	if(!tangible)
	{
		//no tagible - get out of here
		LOG(INFO) << "Transfer of " << targetId << " refused: not a tangible";
		return;
	}

	//get our containers
	Object* newContainer = gWorldManager->getObjectById(targetContainerId);
	Object* oldContainer = gWorldManager->getObjectById(tangible->getParentId());

	// Dropped on somebody's pet: food or medicine.
	if (PetObject* pet = dynamic_cast<PetObject*>(newContainer))
	{
		Item* item = dynamic_cast<Item*>(itemObject);
		if (!item || !inventory || tangible->getParentId() != inventory->getId() || playerObject->isDead() || playerObject->isIncapacitated()
			|| playerObject->getTrade()->isOffered(itemObject))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container28"), playerObject);
			return;
		}
		gPetManager->dropOn(playerObject, pet, item);
		return;
	}

	// Dropped on somebody's droid: into it.
	if (DroidObject* droid = dynamic_cast<DroidObject*>(newContainer))
	{
		if (!inventory || tangible->getParentId() != inventory->getId() || playerObject->isDead() || playerObject->isIncapacitated()
			|| playerObject->getTrade()->isOffered(itemObject))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container28"), playerObject);
			return;
		}
		targetContainerId = gDroidManager->dropOn(playerObject, droid, itemObject);
		if (!targetContainerId)
		{
			return;
		}
		newContainer = gWorldManager->getObjectById(targetContainerId);
	}

	if (NPCObject* npc = dynamic_cast<NPCObject*>(newContainer))
	{
		giveTo(playerObject, npc, tangible);
		return;
	}

	// Into a script's container, or out of it (Script.OnPut, OnTake): the script does it.
	if (dynamic_cast<ScriptedThing*>(newContainer) || dynamic_cast<ScriptedThing*>(itemObject))
	{
		const bool into = dynamic_cast<ScriptedThing*>(newContainer) != NULL;
		Object* thing = into ? newContainer : itemObject;
		// what lies in a container is where that is
		Object* place = into ? newContainer : dynamic_cast<ScriptedThing*>(oldContainer) ? oldContainer : itemObject;
		int64_t done = 0;
		if (!inventory || (into ? tangible->getParentId() : targetContainerId) != inventory->getId())
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container28"), playerObject);
		}
		else if (playerObject->isDead() || playerObject->isIncapacitated() || glm::distance(playerObject->getWorldPosition(), place->getWorldPosition()) > 10)
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), playerObject);
		}
		else if (into)
		{
			gScriptEngine->dotNet().ask(ScriptQuestion::PutInto, {thing->getId(), playerObject->getId(), targetId}, done);
		}
		else
		{
			gScriptEngine->dotNet().ask(ScriptQuestion::TakeThing, {thing->getId(), playerObject->getId()}, done);
		}
		return;
	}

	// What belongs to a ship stays where it is.
	if(dynamic_cast<ShipFixture*>(itemObject))
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: it is a part of its ship";
		return;
	}

	// The item in a factory crate is the pattern for what is taken out of the
	// crate (_ExtractObject); it stays in there.
	if(dynamic_cast<FactoryCrate*>(oldContainer))
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: it belongs to a factory crate";
		return;
	}

	// nothing goes into a bag that is just being handed over in a trade
	if(playerObject->getTrade()->isHeld(newContainer))
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: " << targetContainerId << " is being traded";
		gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), playerObject);
		return;
	}
	
		// Linux builds do not define _DEBUG, so DLOG says nothing there: these
	// lines use LOG, one per transfer (KNOWN_ISSUES #17).
	LOG(INFO) << "Transfer of " << targetId << " by " << playerObject->getId() << " from " << tangible->getParentId()
	          << " to " << targetContainerId << " (link " << linkType << ")";

	// it has rules of its own, and its owner needs no rights to what lies in the house
	if(Vendor* vendor = dynamic_cast<Vendor*>(itemObject))
	{
		gVendorManager->transfer(playerObject, vendor, targetContainerId);
		return;
	}

	// We may want to transfer other things than items...basically tangibleObjects!
	// resourcecontainers / factory crates
	
	// first check whether its an instrument with persistant copy   - thats a special case!
	Item* item = dynamic_cast<Item*>(itemObject);
	if (item)
	{
		//check if its only temporarily placed
		if(item->getItemFamily() == ItemFamily_Instrument)
		{
			if(item->getPersistantCopy())
			{
				// gMessageLib->sendSystemMessage(playerObject,L"you cannot pick this up");
				// You bet, I can! Remove the temp instrument from the world.

				// Do I have access to this instrument?
				if (item->getOwner() == playerObject->getId())
				{
					playerObject->getController()->destroyObject(targetId);

				}
				return;
			}
		}
	}
	

	// A FYI: When we drop items, we use player pos.
    itemObject->mPosition = glm::vec3(x,y,z);

	if (!targetContainerId)
	{
		DLOG(INFO) << "ObjController::_handleTransferItemMisc:TargetContainer is 0 :(";
		//return;

	}
	
	//ok how to tackle this ... :
	//basically I want to use ObjectContainer as standard access point for item handling!
	//so far we have different accesses for Objects on the player and for the inventory	and for ContainerObjects and for cells ...

	//lets begin by getting the target Object

	// An omni box or nalargon "dropped" in a building that isn't one's own (a cantina) is
	// placed like Use places it: a copy at the musician's feet, to play there; the real one
	// stays in the inventory (no permission to leave items in public buildings, and a dropped
	// original's owner isn't kept). In one's own house it's a plain drop.
	if (item && item->getItemFamily() == ItemFamily_Instrument && inventory && tangible->getParentId() == inventory->getId() &&
		(item->getItemType() == ItemType_Nalargon || item->getItemType() == ItemType_omni_box || item->getItemType() == ItemType_nalargon_max_reebo))
	{
		if (CellObject* dropCell = dynamic_cast<CellObject*>(newContainer))
		{
			BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(dropCell->getParentId()));
			if (building && !building->hasAdminRights(playerObject->getId()))
			{
				if (playerObject->getPlacedInstrumentId() == 0)
					gEntertainerManager->useInstrument(playerObject, item);
				else
					gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "wrong_state"), playerObject);
				return;
			}
		}
	}

	// An attachment put on a piece of clothes or armor, also one that is worn.
	if (item && gAttachmentManager->putOn(playerObject, item, newContainer))
	{
		return;
	}

	// A part put on a loot kit: the kit takes it, or says why not.
	if (item && inventory && tangible->getParentId() == inventory->getId())
	{
		Item* kit = dynamic_cast<Item*>(newContainer);
		if (kit && gJunkManager->addToKit(playerObject, kit, item))
		{
			return;
		}
	}

	// What can't be given away goes where its owner likes, a bag or a house, but nobody else takes it
	// from there, nor the bag it is in.
	if (!noTradeAllows(itemObject, playerObject->getId()))
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: somebody else's, and can't be given away";
		gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container17"), playerObject);
		return;
	}

	if(!checkTargetContainer(targetContainerId,itemObject))
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: the target container " << targetContainerId << " does not take it";
		return;
	}

	if(!checkContainingContainer(tangible->getParentId(), playerObject->getId()))
	{
		LOG(INFO) << "Transfer of " << targetId << " refused: no access to its container " << tangible->getParentId();
		return;

	}
	
	if(lightsaber::isCrafted(oldContainer) && !lightsaber::mayChange(playerObject, oldContainer))
	{
		return;
	}

	// Remove the object from whatever contains it.
	if(!removeFromContainer(targetContainerId, targetId))
	{
		LOG(INFO) << "Transfer of " << targetId << " handled by its container (corpse loot) or refused by it";
		return;
	}
	if(lightsaber::isCrafted(oldContainer))
	{
		lightsaber::refit(oldContainer);
	}

	// from here on it may lie where others can reach it
	noTradeBind(itemObject, playerObject->getId());

	
	//we need to destroy the old radial ... our item now gets a new one
	//delete(itemObject->getRadialMenu());
	itemObject->ResetRadialMenu();

	itemObject->setParentId(targetContainerId); 

	//Now update the registered watchers!!
	gContainerManager->updateObjectPlayerRegistrations(newContainer, oldContainer, tangible, linkType);

	//now go and move it to wherever it belongs
	cell = dynamic_cast<CellObject*>(newContainer);
	if (cell)
	{
		// drop in a cell
		//special case temp instrument
		if (item&&item->getItemFamily() == ItemFamily_Instrument)
		{
			if (playerObject->getPlacedInstrumentId())
			{
				// We do have a placed instrument.
				uint32 instrumentType = item->getItemType();
				if ((instrumentType == ItemType_Nalargon) || (instrumentType == ItemType_omni_box) || (instrumentType == ItemType_nalargon_max_reebo))
				{
					// We are about to drop the real thing, remove any copied instrument.
					// item->setOwner(playerObject->getId();
					playerObject->getController()->destroyObject(playerObject->getPlacedInstrumentId());
		
				}
			}
		}
	
		itemObject->mPosition = playerObject->mPosition;
		
		//do the db update manually because of the position - unless we get an automated position save in
		itemObject->setParentId(targetContainerId); 
		
		ResourceContainer* rc = dynamic_cast<ResourceContainer*>(itemObject);
		if(rc)
			mDatabase->executeSqlAsync(0,0,"UPDATE %s.resource_containers SET parent_id ='%" PRIu64 "', oX='%f', oY='%f', oZ='%f', oW='%f', x='%f', y='%f', z='%f' WHERE id='%" PRIu64 "'",mDatabase->galaxy(),itemObject->getParentId(), itemObject->mDirection.x, itemObject->mDirection.y, itemObject->mDirection.z, itemObject->mDirection.w, itemObject->mPosition.x, itemObject->mPosition.y, itemObject->mPosition.z, itemObject->getId());
		else
			mDatabase->executeSqlAsync(0,0,"UPDATE %s.items SET parent_id ='%" PRIu64 "', oX='%f', oY='%f', oZ='%f', oW='%f', x='%f', y='%f', z='%f' WHERE id='%" PRIu64 "'",mDatabase->galaxy(),itemObject->getParentId(), itemObject->mDirection.x, itemObject->mDirection.y, itemObject->mDirection.z, itemObject->mDirection.w, itemObject->mPosition.x, itemObject->mPosition.y, itemObject->mPosition.z, itemObject->getId());


		cell->addObjectSecure(itemObject);

		gMessageLib->sendDataTransformWithParent053(itemObject);
		itemObject->updateWorldPosition();

		return;
		
	}	
	
	PlayerObject* player = dynamic_cast<PlayerObject*>(newContainer);
	if(player)
	{
		EquipManager* equipManager = player->getEquipManager();
		if(item && inventory && equipManager->CheckEquipable(item))
		{
			// What the item's slots hold goes into the inventory first: equipping a
			// slitherhorn puts the knife in that hand away. The slot maps alone would swap
			// it out silently, still held for the clients and the player's in the database.
			std::set<Object*> displaced;
			uint64 mask = item->getEquipSlotMask();
			for(uint64 slot = 1; slot < CREATURE_MAX_SLOT; slot = slot << 1)
			{
				if((mask & slot) != slot)
					continue;
				Object* occupant = equipManager->getEquippedObject(static_cast<CreatureEquipSlot>(slot));
				if(occupant && occupant != itemObject && occupant != static_cast<Object*>(equipManager->getDefaultWeapon()) && occupant != inventory)
					displaced.insert(occupant);
			}
			for(Object* occupant : displaced)
			{
				if(!equipManager->unEquipItem(occupant))
					continue;
				occupant->setParentIdIncDB(inventory->getId());
				inventory->addObjectSecure(occupant);
				gContainerManager->updateObjectPlayerRegistrations(inventory, player, occupant, 0xffffffff);
			}

			//equip / unequip handles the db side, too
			if(!equipManager->EquipItem(item))
			{
				LOG(WARNING) << "ObjectController::_handleTransferItemMisc: Error equipping  " << item->getId();
			}
		}
		else
		{
			// not for this player (race, faction, performing): CheckEquipable said why
			LOG(INFO) << "ObjectController::_handleTransferItemMisc: " << targetId << " can't be equipped";
		}
		// The weapon in hand may have changed: the target window's accuracy.
		gCombatManager->sendWeaponRanges(player);
		
		itemObject->setParentIdIncDB(newContainer->getId());
		return;
	}

	//*****************************************************************
	//All special cases have been handled - now its just our generic ObjectContainer Type
	

	//some other container ... hopper backpack chest inventory etc
	if(newContainer)
	{
		newContainer->addObjectSecure(itemObject);
		itemObject->setParentIdIncDB(newContainer->getId());
		if(lightsaber::isCrafted(newContainer))
		{
			lightsaber::refit(newContainer);
		}
		return;
	}	
}


//=============================================================================
//
// purchase ticket
//

void ObjectController::_handlePurchaseTicket(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	playerObject = dynamic_cast<PlayerObject*>(mObject);
    BString			dataStr;
    BStringVector	dataElements;
    uint16			elements;


    float		purchaseRange = gWorldConfig->getConfiguration<float>("Player_TicketTerminalAccess_Distance",(float)10.0);

    if(playerObject->states.getPosture() == CreaturePosture_SkillAnimating)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), playerObject);
        return;
    }


    //however we are able to use the purchaseticket command in starports
    //without having to use a ticketvendor by just giving commandline parameters
    //when we are *near* a ticket vendor

    TravelTerminal* terminal = dynamic_cast<TravelTerminal*> (gWorldManager->getNearestTerminal(playerObject,TanType_TravelTerminal));
    // iterate through the results

    if((!terminal)|| (glm::distance(terminal->mPosition, playerObject->mPosition) > purchaseRange))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("travel", "too_far"), playerObject);
        return;
    }

    playerObject->setTravelPoint(terminal);

    message->getStringUnicode16(dataStr);

    // Have to convert BEFORE using split, since the conversion done there is removed It will assert().. evil grin...
    // Either do the conversion HERE, or better fix the split so it handles unicoe also.
    dataStr.convert(BSTRType_ANSI);

    elements = dataStr.split(dataElements,' ');

    if(elements < 4)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("travel", "route_not_available"), playerObject);
        return;
    }

    // get price and planet ids
    TicketProperties ticketProperties;
    gTravelMapHandler->getTicketInformation(dataElements,&ticketProperties);

    // from here, whatever the client says
    ticketProperties.srcPlanetId = static_cast<uint16>(gWorldManager->getZoneId());
    ticketProperties.srcPoint = gTravelMapHandler->getTravelPoint(ticketProperties.srcPlanetId, terminal->getPosDescriptor());

    const std::string from = terminal->getPosDescriptor().getAnsi();
    if(gPlayerCities->isBannedAtPort(playerObject->getId(), gWorldManager->getZoneId(), from))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("city/city", "city_cant_purchase_ticket"), playerObject);
        return;
    }
    if(ticketProperties.dstPoint && gPlayerCities->isBannedAtPort(playerObject->getId(), ticketProperties.dstPlanetId, ticketProperties.dstPoint->descriptor))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("city/city", "banned_from_that_city"), playerObject);
        return;
    }

    if(!ticketProperties.dstPoint || !ticketProperties.srcPoint)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("travel", "route_not_available"), playerObject);
        return;
    }

    uint8 roundTrip = 0;

    if(elements > 4)
        roundTrip = atoi(dataElements[4].getAnsi());

    if(dataElements[4].getCrc() == BString("single").getCrc())
        roundTrip = 0;


    //how many tickets will it be?
    uint32 amount = 1;
    if(roundTrip)
        amount = 2;

    Inventory*	inventory	= dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    Bank*		bank		= dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));

    if(!inventory->checkSlots(static_cast<uint8>(amount)))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "inv_full"), playerObject);
        return;
    }

    // the city's share, as the client has shown it with each price
    const int32 fee = gPlayerCities->travelFee(from);
    ticketProperties.price += fee;
    if(roundTrip == 1)
    {
        ticketProperties.price *= 2;
    }

    // update bank or inventory credits
    if(!(inventory->updateCredits(-ticketProperties.price)))
    {
        if(!(bank->updateCredits(-ticketProperties.price)))
        {
            //gMessageLib->sendSystemMessage(entertainer,L"","travel","route_not_available");
            gUIManager->createNewMessageBox(NULL,"ticketPurchaseFailed","The Galactic Travel Commission","You do not have enough money to complete the ticket purchase.",playerObject);
            return;
        }
    }

    gPlayerCities->feePaid(from, fee * static_cast<int32>(amount), playerObject);

    if(playerObject->isConnected())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_pay_acct_success", "", "", "", "", "money/acct_n", "travelsystem", ticketProperties.price), playerObject);

        gObjectFactory->requestNewTravelTicket(inventory,ticketProperties,inventory->getId(),99);

        if(roundTrip == 1)
        {
            uint32 tmpId = ticketProperties.srcPlanetId;
            TravelPoint* tmpPoint = ticketProperties.srcPoint;

            ticketProperties.srcPlanetId = ticketProperties.dstPlanetId;
            ticketProperties.srcPoint = ticketProperties.dstPoint;
            ticketProperties.dstPlanetId = static_cast<uint16>(tmpId);
            ticketProperties.dstPoint = tmpPoint;

            gObjectFactory->requestNewTravelTicket(inventory,ticketProperties,inventory->getId(),99);
        }

        gUIManager->createNewMessageBox(NULL,"handleSUI","The Galactic Travel Commission","@travel:ticket_purchase_complete",playerObject);
    }
}

//======================================================================================================================
//
// get attributes batch
//

void ObjectController::_handleGetAttributesBatch(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(mObject);
    BString			requestStr;
    BStringVector	dataElements;
    BStringVector	dataElements2;
    uint16			elementCount;


    message->getStringUnicode16(requestStr);
    requestStr.convert(BSTRType_ANSI);
    requestStr.getRawData()[requestStr.getLength()] = 0;

    elementCount = requestStr.split(dataElements,' ');

    if(!elementCount)
    {
        return;
    }

    Message* newMessage;

    for(uint16 i = 0; i < elementCount; i++)
    {
        // Skip tokens that aren't object ids instead of failing the batch.
        const char* token = dataElements[i].getAnsi();
        char* end = nullptr;
        errno = 0;
        uint64 itemId = strtoull(token, &end, 10);
        if (end == token || *end != '\0' || errno == ERANGE || itemId == 0)
        {
            continue;
        }

        Object* object	= gWorldManager->getObjectById(itemId);

        if(object == NULL)
        {
            // could be a resource
            Resource* resource = gResourceManager->getResourceById(itemId);

            if(resource != NULL)
            {
                resource->sendAttributes(playerObject);
                continue;
            }

            //could be a schematic!
            Datapad* datapad			= playerObject->getDataPad();
            ManufacturingSchematic* schem	= datapad->getManufacturingSchematicById(itemId);

            if(schem != NULL)
            {
                schem->sendAttributes(playerObject);
                continue;
            }

            MissionObject* mission			= datapad->getMissionById(itemId);
            if(mission != NULL)
            {
                mission->sendAttributes(playerObject);
                continue;
            }

            IntangibleObject* data = datapad->getDataById(itemId);
            if(data != NULL)
            {
                data->sendAttributes(playerObject);
                continue;
            }

            if(gPilotDroids->sendProgramAttributes(playerObject, itemId))
            {
                continue;
            }

            // TODO: check our datapad items
            if(playerObject->isConnected())
            {
                // default reply for schematics
                gMessageFactory->StartMessage();
                gMessageFactory->addUint32(opAttributeListMessage);
                gMessageFactory->addUint64(itemId);
                gMessageFactory->addUint32(0);
                //gMessageFactory->addUint16(0);
                //gMessageFactory->addUint32(40);

                newMessage = gMessageFactory->EndMessage();

                (playerObject->getClient())->SendChannelAUnreliable(newMessage, playerObject->getAccountId(),  CR_Client, 8);
            }

            //finally, when we are crafting this could be the new item, not yet added to the worldmanager??
            if(playerObject->getCraftingSession())
            {
                if(playerObject->getCraftingSession()->getItem()&&playerObject->getCraftingSession()->getItem()->getId() == itemId)
                {
                    playerObject->getCraftingSession()->getItem()->sendAttributes(playerObject);
                }
            }
        }
        else
        {
            // Tutorial: I (Eru) have to do some hacks here, since I don't know how to get the info of what object the client has selected (by single click) in the Inventory.
            if (gWorldConfig->isTutorial())
            {
                // Let's see if the actual object is the food item "Melon" in our inventory.
                if (dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory))->getId() == object->getParentId())
                {
                    //uint64 id = object->getId();

                    // Is it an Item?
                    Item* item = dynamic_cast<Item*>(object);

                    // Check if this item is a food item.
                    if (item)
                    {
                        if (item->getItemFamily() == ItemFamily_Foods)
                        {
                            gScriptEngine->raiseEvent(ScriptEvent("inventory_item_examined", item->getId(), playerObject->getId())
                                .set("food", 1.0));
                        }
                    }
                }
            }

            object->sendAttributes(playerObject);
        }
    }
}

//=============================================================================
//
// quests
//

void ObjectController::_handleRequestQuestTimersAndCounters(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{

}

//=============================================================================
//
// target
//

void ObjectController::_handleTarget(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    //PlayerObject* playerObject = (PlayerObject*)mObject;
}
//======================================================================================================================
//
// end burst run
//

void ObjectController::_endBurstRun(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // set locomotion
    PlayerObject* playerObject = (PlayerObject*)mObject;
    playerObject->states.setLocomotion(CreatureLocomotion_Standing);
}

//======================================================================================================================
//
// surrender skill
//

void ObjectController::_handleSurrenderSkill(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	player		= dynamic_cast<PlayerObject*>(mObject);
    BString			skillStr;

    message->getStringUnicode16(skillStr);
    skillStr.convert(BSTRType_ANSI);

    if(!(skillStr.getLength()))
    {
        DLOG(INFO) << "ObjectController::handleSurrenderSkill: no skillname";
        return;
    }

    Skill* skill = gSkillManager->getSkillByName(skillStr.getAnsi());

    if(skill == NULL)
    {
        DLOG(INFO)<<"ObjectController::handleSurrenderSkill: could not find skill " << skillStr.getAnsi();
        return;
    }

    // The six complete branches of the Force that a Jedi stands on, and his titles.
    if(const char* why = gSkillManager->mayNotSurrender(player, skill))
    {
        if(*why)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("jedi_spam", why), player);
        }
        return;
    }
    gSkillManager->dropSkill(skill->mId,player);
}

//======================================================================================================================
//
// qualified for skill
//

void ObjectController::_handleClientQualifiedForSkill(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    //gLogger->hexDump(message->getData(),message->getSize());
}


//=============================================================================================================================
//
// radial request
//

void ObjectController::handleObjectMenuRequest(Message* message)
{
    //for ever item where we request a radial the client starts by displaying a radial on his own and additionally sends a
    //objectMenuRequest to the server
    //The server then either just resends the radial as send by the client or adds / modifies options on his own
    //this is why sometimes when lag is involved it takes some time for all options to display


    PlayerObject* playerObject = dynamic_cast<PlayerObject*>(mObject);

    message->getUint32(); // unknown
    uint64 requestedObjectId = message->getUint64();
    message->getUint64(); // player id again ?

    Object* requestedObject = gWorldManager->getObjectById(requestedObjectId);

    uint32 itemCount = message->getUint32();

    BString extendedDescription;
    MenuItemList menuItemList;

    MenuItem* menuItem;
    for(uint32 i = 0; i < itemCount; i++)
    {
        menuItem = new(MenuItem);

        menuItem->sItem			= message->getUint8();   // item nr
        menuItem->sSubMenu		= message->getUint8();   // submenu flag
        menuItem->sIdentifier	= message->getUint8();   // item identifier
        menuItem->sOption		= message->getUint8();   // extended option
        message->getStringUnicode16(extendedDescription);
        menuItemList.push_back(menuItem);
    }

    uint8 responseNr = message->getUint8();

    if(!requestedObject)
    {
        if(playerObject->isConnected())
            gMessageLib->sendEmptyObjectMenuResponse(requestedObjectId,playerObject,responseNr,menuItemList);

        //the list is cleared and items are destroyed in the message lib
        //for the default response
        return;
    }

    requestedObject->setMenuList(&menuItemList);



    //are we an item dropped in a structure awaiting to be moved or picked u`p?
    //just implement this virtual function for items as we need just one central point instead
    //of the same code over and over for all items

    CellObject* itemCell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(requestedObject->getParentId()));

    Item* item = dynamic_cast<Item*>(requestedObject);
    ResourceContainer* rC = dynamic_cast<ResourceContainer*>(requestedObject);
    TangibleObject* tO = dynamic_cast<TangibleObject*>(requestedObject);

    //only display that menu when *we* and the item are in the same structure
    if((rC || item) && itemCell && (!tO->getStatic()))
    {
        CellObject* playerCell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(playerObject->getParentId()));
        if(playerCell && (playerCell->getParentId() == itemCell->getParentId()))
        {
            // a house of one's own (admin rights), not any building: in a cantina an item has
            // no move / rotate menu, and an instrument placed there keeps its play menu
            PlayerStructure* pS = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(playerCell->getParentId()));
            if((pS && pS->hasAdminRights(playerObject->getId())) || (gSpaceManager->shipAround(playerCell) && gSpaceManager->mayArrange(playerObject, playerCell->getParentId())))
                requestedObject->prepareCustomRadialMenuInCell(playerObject,static_cast<uint8>(itemCount));
        }
    }
    /*
    if(rc && requestedObject->getParentId())
    {
        if(CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(requestedObject->getParentId())))
        {
            requestedObject->prepareCustomRadialMenuInCell(playerObject,static_cast<uint8>(itemCount));
        }
    }
    */
    //delete the radials after every use or provide every object with set rules when to delete it ?

    gScriptEngine->raiseEvent(ScriptEvent("object_menu", requestedObject->getId(), playerObject->getId()));
    if(!requestedObject->getRadialMenu())
        requestedObject->prepareCustomRadialMenu(playerObject,static_cast<uint8>(itemCount));
    const RadialMenuPtr plainMenu = requestedObject->getRadialMenu();
    gPlayerCities->addToMenu(playerObject, requestedObject);
    addScriptEntry(playerObject, requestedObject);

    if (requestedObject->getRadialMenu())
    {
        if(playerObject->isConnected())
        {
            gMessageLib->sendObjectMenuResponse(requestedObject,playerObject,responseNr);
        }
        //they only reset if the objects virtual function does it
        //by default it stays
        if(requestedObject->getRadialMenu() != plainMenu)
            requestedObject->setRadialMenu(plainMenu);	// what only this player gets
        requestedObject->ResetRadialMenu();
        //the radial menu is supposed to be an intelligent pointer deleting itself when no reference is left
        //however during runtime the item always references the radialmenu that was generated for it on the first call.
        //when the circumstances of the item change we need to delete the pointer and thus force it to generate a new radial
    }
    else
    {
        // putting this for static objects/objects that are not known by the server yet
        // send a default menu,so client stops flooding us with requests

        //empty might just mean that the clients radial is sufficient

        if(playerObject->isConnected())
            gMessageLib->sendEmptyObjectMenuResponse(requestedObjectId,playerObject,responseNr,menuItemList);

        //the list is cleared and items are destroyes in the message lib
        //for the default response
    }


    //we need to clear that if the messagelib wont clear it
    //still want to use it for the player radials at some point
    for(MenuItemList::iterator it=menuItemList.begin(); it != menuItemList.end(); it++)
        delete (*it);

    menuItemList.clear();

}

//=============================================================================================================================
//this code doesnt make any sense ... a container* Object is the container like we see in the tutorial. It inherits tangibleObject
//so by definition it cannot be a resourcecontainer or any other tangible despite a container!

// This is called when trying to retrieve a resource from a hopper
void ObjectController::handleObjectReady(Object* object,DispatchClient* client)
{
	PlayerObject* player = gWorldManager->getPlayerByAccId(client->getAccountId());
	PlayerObject* playerObject = dynamic_cast<PlayerObject*>(mObject);

	gSpatialIndexManager->createInWorld(object);
}

//======================================================================================================================

void ObjectController::_handleNewbieSelectStartingLocation(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    // gLogger->hexDump(message->getData(),message->getSize());

    // Find the planet and position.
    if (gWorldConfig->isTutorial())
    {
        BString name;
        message->getStringUnicode16(name);

        if (!(name.getLength()))
        {
            return;
        }
        name.convert(BSTRType_ANSI);
        player->getTutorial()->warpToStartingLocation(name);
    }
}




//======================================================================================================================
//
//handles the logout via /logout command
//
void ObjectController::_handleClientLogout(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    // gLogger->hexDump(message->getData(),message->getSize());

    //make sure we cannot use the /logout multiple times
    //as this will invalidate our disconnect lists
    if(player->checkPlayerCustomFlag(PlayerCustomFlag_LogOut))
    {

        return;
    }

    player->togglePlayerCustomFlagOn(PlayerCustomFlag_LogOut);

    uint32 logout		= gWorldConfig->getConfiguration<uint32>("Player_LogOut_Time",(uint32)30);
    uint32 logoutSpacer = gWorldConfig->getConfiguration<uint32>("Player_LogOut_Spacer",(uint32)5);

    if(logoutSpacer > logout)
        logoutSpacer = logout;

    if(logoutSpacer < 1)
        logoutSpacer = 1;

    if(logout < logoutSpacer)
        logout = logoutSpacer;

    if(logout > 300)
        logout = 300;

    // schedule execution
    addEvent(new LogOutEvent(Anh_Utils::Clock::getSingleton()->getLocalTime()+((logout-logoutSpacer)*1000),logoutSpacer*1000),logoutSpacer*1000);
    gMessageLib->SendSystemMessage(::common::OutOfBand("logout", "time_left", 0, 0, 0, logout), player);

}


//======================================================================================================================
//
// start burst run
//

namespace {

// False if he is running already or still tired, after telling him.
bool mayBurstRun(PlayerObject* player)
{
    if(player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRun)) {
        gMessageLib->SendSystemMessage(L"You are already running as hard as you can.", player);
        return false;
    }

    if(player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRunCD)) {
        gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "burst_run_wait"), player);
        return false;
    }
    return true;
}

// He runs, and rests for this long afterwards.
void startBurstRun(PlayerObject* player, uint64_t rest_ms)
{
    const uint64_t player_id = player->getId();

    // Update the player's speed modifier.
    player->setCurrentSpeedModifier(player->getCurrentSpeedModifier()*2);
    gMessageLib->sendUpdateMovementProperties(player);

    // Update the player's locomotion to a running state.
    player->states.setLocomotion(CreatureLocomotion_Running);
    // Toggle the flags for the burst run effect and the cool-down timer on the corresponding command.
    player->togglePlayerCustomFlagOn(PlayerCustomFlag_BurstRunCD);
    player->togglePlayerCustomFlagOn(PlayerCustomFlag_BurstRun);

    //Send the burst run system message to the player
    gMessageLib->SendSystemMessage(L"You run as hard as you can!", player);

    // The players around see it in their combat log ("%TU puts on a sudden
    // burst of speed!"); the runner has had its own line above, and the
    // third-person one gave its client "NO GRAMMAR DATA".
    gMessageLib->sendCombatSpam(player, player, 0, "cbt_spam", "burstrun_start", NULL, 0, L"", false);

    // Duration of the burst run effect in seconds.
    uint32_t effect_duration_sec = gWorldConfig->getConfiguration<uint32_t>("Player_BurstRun_Time", 60);

    // Create a delayed event for the end of the burst run and attach a custom
    // callback to be executed 60 seconds after being triggered.
    auto burst_end_event = std::make_shared<BurstRunEndEvent>(player_id, effect_duration_sec * 1000, [player_id] {
        // He may have left meanwhile. Is he still here, and his burst run flag still set?
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(player_id));
        if(player && player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRun)) {
            // Return the player to normal movement.
            player->setCurrentSpeedModifier(player->getBaseSpeedModifier());
            gMessageLib->sendUpdateMovementProperties(player);

            // Update the player's locomotion to a walking state.
            player->states.setLocomotion(CreatureLocomotion_Walking);
            
            // Remove the burst run flag.
            player->togglePlayerCustomFlagOff(PlayerCustomFlag_BurstRun);

            // Alert the player the burst run has ended and that they are now tired.
            gMessageLib->SendSystemMessage(OutOfBand("cbt_spam", "burstrun_stop_single"), player);
            gMessageLib->sendCombatSpam(player, player, 0, "cbt_spam", "burstrun_stop", NULL, 0, L"", false);
            gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "burst_run_tired"), player);
        }
    });

    // Create a delayed event for the end of the burst run cool-down timer and attach
    // a custom callback to be executed 6 minutes after being triggered.
    auto burst_cooldown_end_event = std::make_shared<BurstRunCooldownEndEvent>(player_id, rest_ms, [player_id] {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(player_id));
        if(player && player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRunCD)) {
            // Turn off the burst run cool-down flag and alert the player.
            player->togglePlayerCustomFlagOff(PlayerCustomFlag_BurstRunCD);
            gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "burst_run_not_tired"), player);
        }
    });

    // Chain the two events together so that they are called in the appropriate order.
    burst_end_event->next(burst_cooldown_end_event);

    // Notify any curious listeners of the event.
    gEventDispatcher.Notify(burst_end_event);
}

}  // namespace

bool HandleBurstRun(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* cmd_properties) {
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    if (!player) {
        return false;
    }

    if(!mayBurstRun(player)) {
        return false;
    }

    // Create a pre-command processing event.
    auto pre_execute_event = std::make_shared<PreCommandExecuteEvent>(object->getId());
    pre_execute_event->target_id(0); // This command never has a target.
    pre_execute_event->command_crc(cmd_properties->mCmdCrc);

    // Trigger a pre-command execute event and get the result. This allows
    // any listeners a last chance to veto the processing of the command.
    if (!gEventDispatcher.Deliver(pre_execute_event).get()) {
        return false;
    }

    startBurstRun(player, static_cast<uint64_t>(cmd_properties->mDelayMultiplier) * 1000);
    return true;
}

//======================================================================================================================

bool burstRunByFood(PlayerObject* player, int cost_less, int rest_less)
{
    const CmdPropertyMap::const_iterator it = gObjControllerCmdPropertyMap.find(opOCburstrun);
    if(it == gObjControllerCmdPropertyMap.end()) {
        return false;
    }
    if(player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRun)) {
        gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "burst_run_no"), player);
        return false;
    }
    if(!mayBurstRun(player)) {
        return false;
    }
    const ObjectControllerCmdProperties* command = it->second;

    // As the command: not while dizzy, sitting, riding...
    int32 costs[3] = {};
    gCombatManager->flatCosts(player, command, costs[0], costs[1], costs[2]);
    for(int32& cost : costs) {
        cost = static_cast<int32>(common::PercentLess(cost, cost_less));
    }
    if(!(command->mPostureMask & (1ull << player->states.getPosture())) || player->states.checkStatesEither(command->mStates)
            || !player->getHam()->checkMainPools(costs[0], costs[1], costs[2])) {
        gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "burst_run_no"), player);
        return false;
    }
    player->getHam()->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, -costs[0]);
    player->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -costs[1]);
    player->getHam()->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -costs[2]);

    gMessageLib->SendSystemMessage(OutOfBand("combat_effects", "instant_burst_run"), player);
    startBurstRun(player, static_cast<uint64_t>(common::PercentLess(command->mDelayMultiplier, rest_less) * 1000));
    return true;
}

//======================================================================================================================
//
// What a squad leader's /retreat gives: it "does not count against their actual burst run". False if he runs already.
//

bool burstForRetreat(PlayerObject* player, uint32 seconds)
{
    if(player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRun) || player->checkIfMounted()
            || player->states.checkStatesEither(CreatureState_Dizzy | CreatureState_Frozen | CreatureState_Immobilized)) {
        return false;
    }
    const uint64_t player_id = player->getId();
    player->setCurrentSpeedModifier(player->getCurrentSpeedModifier() * 2);
    gMessageLib->sendUpdateMovementProperties(player);
    player->states.setLocomotion(CreatureLocomotion_Running);
    player->togglePlayerCustomFlagOn(PlayerCustomFlag_BurstRun);
    gMessageLib->SendSystemMessage(L"You run as hard as you can!", player);
    gMessageLib->sendCombatSpam(player, player, 0, "cbt_spam", "burstrun_start", NULL, 0, L"", false);

    gEventDispatcher.Notify(std::make_shared<BurstRunEndEvent>(player_id, seconds * 1000, [player_id] {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(player_id));
        if(player && player->checkPlayerCustomFlag(PlayerCustomFlag_BurstRun)) {
            player->setCurrentSpeedModifier(player->getBaseSpeedModifier());
            gMessageLib->sendUpdateMovementProperties(player);
            player->states.setLocomotion(CreatureLocomotion_Walking);
            player->togglePlayerCustomFlagOff(PlayerCustomFlag_BurstRun);
            gMessageLib->SendSystemMessage(OutOfBand("cbt_spam", "burstrun_stop_single"), player);
            gMessageLib->sendCombatSpam(player, player, 0, "cbt_spam", "burstrun_stop", NULL, 0, L"", false);
        }
    }));
    return true;
}
