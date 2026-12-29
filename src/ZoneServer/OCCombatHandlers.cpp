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
#include "Faction.h"
#include "AttackableCreature.h"
#include "Datapad.h"
#include "Inventory.h"
#include "ScriptEngine/ScriptEngine.h"
#include "LootManager.h"
//#include "MissionManager.h"
#include "MissionObject.h"
#include "ObjectController.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "StateManager.h"
#include "SpaceManager.h"
#include "WorldManager.h"
#include "ContainerManager.h"
#include "CombatManager.h"

#include "MessageLib/MessageLib.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"


//=============================================================================================================================
//
// duel
//

void ObjectController::_handleDuel(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*		player	= dynamic_cast<PlayerObject*>(mObject);
    Object*				target	= gWorldManager->getObjectById(targetId);

    // out there ships fight
    if(player && gSpaceManager->inSpace())
    {
        gSpaceManager->handleDuel(player, targetId, true);
        return;
    }

    // make sure we got a target and that its a player
    if(target && target->getType() == ObjType_Player)
    {
        PlayerObject* targetPlayer = dynamic_cast<PlayerObject*>(target);

		// if our target is dead
		if (targetPlayer->isDead()){
			gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_already_dead", 0, targetId, 0), player);
			return;
		}

        // don't duel ourself
        if(player == targetPlayer || !targetPlayer->getHam()->checkMainPools(1, 1, 1))
        {
            return;
        }

		// if we are dead
		if (player->isDead()){
			gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player); // need to find the correct message
			return;
		}
		

        // check if he's already in our duel list
        if(player->checkDuelList(targetPlayer))
        {
            // TODO: add id
            gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "already_challenged", 0, targetId, 0), player);
            return;
        }
        // add him to our list
        else
        {
            // check if he already challenged us
            if(targetPlayer->checkDuelList(player))
            {
                player->addToDuelList(targetPlayer);

                // start the duel
                gMessageLib->sendUpdatePvpStatus(player,targetPlayer,player->getPvPStatus() | CreaturePvPStatus_Attackable | CreaturePvPStatus_Aggressive);
                gMessageLib->sendUpdatePvpStatus(targetPlayer,player,targetPlayer->getPvPStatus() | CreaturePvPStatus_Attackable | CreaturePvPStatus_Aggressive);
                gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "accept_self", 0, targetId, 0), player);
                gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "accept_target", 0, player->getId(), 0), targetPlayer);
            }
            // challenge him
            else
            {
                // If target have me ignored, auto decline the invitation.
                BString ignoreName = player->getFirstName();
                ignoreName.toLower();

                // check our ignorelist
                if(targetPlayer->checkIgnoreList(ignoreName.getCrc()))
                {
                    gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "reject_target", 0, targetId, 0), player);
					return;
                }
                else
                {
                    player->addToDuelList(targetPlayer);
                    gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "challenge_self", 0, targetId, 0), player);
                    gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "challenge_target", 0, player->getId(), 0), targetPlayer);
                }
            }
        }
    }
}

//=============================================================================================================================
//
// endduel
//

void ObjectController::_handleEndDuel(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*		player	= dynamic_cast<PlayerObject*>(mObject);
    Object*				target	= gWorldManager->getObjectById(targetId);

    if(player && gSpaceManager->inSpace())
    {
        gSpaceManager->handleDuel(player, targetId, false);
        return;
    }

    // make sure we got a target and that its a player
    if(target && target->getType() == ObjType_Player)
    {
        PlayerObject* targetPlayer = dynamic_cast<PlayerObject*>(target);

        // are we dueling him
        if(!player->checkDuelList(targetPlayer))
        {
            // nop
            gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "not_dueling", 0, targetId, 0), player);
            return;
        }
        // remove him from our list
        else
        {
            player->removeFromDuelList(targetPlayer);

            // see if he was dueling us
            if(targetPlayer->checkDuelList(player))
            {
                // remove us from the other guys list
                targetPlayer->removeFromDuelList(player);

                // end the duel
                gMessageLib->sendUpdatePvpStatus(player,targetPlayer);
                gMessageLib->sendUpdatePvpStatus(targetPlayer,player);

                gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "end_self", 0, targetId, 0), player);
                gMessageLib->SendSystemMessage(::common::OutOfBand("duel", "end_target", 0, player->getId(), 0), targetPlayer);

                // also clear the defender lists and combat states, of both
                player->stopFighting(targetPlayer->getId());
                targetPlayer->stopFighting(player->getId());
            }
        }
    }
}

//=============================================================================================================================
//
//	Make peace with everything, stop auto-attack.
//	Remove all defenders from player defender list.
//
//	Current enemies can very well start attcking this player again.
//
//

void ObjectController::_handlePeace(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if (player)
    {
        // Refused in the states the command table denies (berserk), before
        // any of the fight is given up.
        if (cmdProperties && player->states.checkStatesEither(cmdProperties->mStates))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
            return;
        }

        // The defenders go, for everyone who sees the player (a clear-all
        // delta; the whole baseline went to the player alone before).
        player->mDefenders.clear();
        gMessageLib->sendDefenderUpdate(player,4,0,0);

        player->setCombatTargetId(0);

        //player->states.toggleActionOff((CreatureState)(CreatureState_Combat + CreatureState_CombatAttitudeNormal));
        // peace state automatically removes the combat states
        gStateManager.setCurrentActionState(player,CreatureState_Peace);

        player->disableAutoAttack();

        // What is still queued to fight goes too, each acknowledged to the
        // client (its combat queue window empties).
        clearCombatQueue();

        //End any duels if both players press peace
        
        PlayerList* pList = player->getDuelList();
        PlayerList::iterator it = pList->begin();

        while(it != pList->end())
        {
            // check the target's peace state
            if (!(*it)->states.checkState(CreatureState_Combat) )
            {
                _handleEndDuel((*it)->getId(), NULL, NULL);
                it = pList->begin();
            }
            else
            {
                ++it;
            }
        }

    }
}

//=============================================================================================================================
//
// set target
//

void ObjectController::handleSetTarget(Message* message)
{
    CreatureObject*  creatureObject = dynamic_cast<CreatureObject*>(mObject);

    //creatureObject->setTarget(gWorldManager->getObjectById(message->getUint64()));
    creatureObject->setTarget(message->getUint64());	
    // There is a reason we get data like targets from the client, as handlers (id's) instead of references (pointers).

    gMessageLib->sendTargetUpdateDeltasCreo6(creatureObject);

    // The client works out the accuracy it shows from the weapon's ranges.
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject))
    {
        gCombatManager->sendWeaponRanges(player);
    }
} 

//=============================================================================================================================
//
// death blow
//
//	Right now, we will only DeathBlow players that are incapacitated and active duelling.
//

void ObjectController::_handleDeathBlow(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);

    if (player && targetId)	// Any object targeted?
    {
        // Do we have a valid target?
        if (PlayerObject* target = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId)))
        {
            if (target->isIncapacitated())
            {
                // Are we able to perform the DB?
                if (!player->isIncapacitated() && !player->isDead())
                {
                    // A duel, or the civil war (both Special Forces, opposing sides).
                    if (playersMayFight(player, target))
                    {
                        // From close by (16 m in the client's command table).
                        if (glm::distance(player->getWorldPosition(), target->getWorldPosition()) > cmdProperties->mMaxRangeToTarget)
                        {
                            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), player);
                            return;
                        }
                        // here we go... KILL HIM!
						gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "death_blow"), player);
                        target->die(player->getId());
                    }
                }
            }
        }
    }
}

//=============================================================================================================================
//
// loot
//

void ObjectController::_handleLoot(uint64 targetId, Message *message, ObjectControllerCmdProperties *cmdProperties)
{	
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    Datapad* datapad			= player->getDataPad();

    // Loot creatures
    this->lootAll(targetId, player);

    // Destroy missions used to complete here when the player looted near the
    // mission's destination; that code is disabled until missions spawn their
    // lair (KNOWN_ISSUES #28). The loop that remained never advanced past a
    // destroy mission, so looting with one in the datapad hung the zone.
    (void)datapad;

    return;
}
//=============================================================================================================================
//
//	Loot a creature of all items and credits, if possible.
//
//	Used both from _handleLoot() and radil's "loot all".
//

void ObjectController::lootAll(uint64 targetId, PlayerObject* playerObject)
{
    // First, we have to have a connected player and a valid source to loot.
    AttackableCreature* creatureObject = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(targetId));

    // AttackableCreature* npcObject = dynamic_cast<NPCObject*>(gWorldManager->getObjectById(targetId));
    if (creatureObject && playerObject->isConnected() && !playerObject->isDead() && !playerObject->isIncapacitated() && (creatureObject->getNpcFamily() == NpcFamily_AttackableCreatures) && creatureObject->isDead())
    {

        if (!creatureObject->allowedToLoot(playerObject->getId(), playerObject->getGroupId()))
        {
            // Player do not have permission to loot this corpse.
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "no_corpse_permission"), playerObject);
        }
        else if (!LootManager::inReach(playerObject, creatureObject))
        {
            // The client only sends it from nearby.
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), playerObject);
        }
        else
        {
            // Creature Inventory.
            Inventory* inventory = dynamic_cast<Inventory*>(creatureObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

            // Player Inventory.
            Inventory* playerInventory = dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

			if (inventory && playerInventory)
            {
                // Looks like we have valid input, now handle it!

                // Take every item from the creature inventory. Loop over a copy
                // of the ids: taking an item changes the inventory. (The loop
                // used to stay on the first item, which nothing removed,
                // queueing new items without end: the zone stopped answering
                // and ran out of memory.)
                ObjectIDList itemIds = *inventory->getObjects();
                int32 lootedItems = 0;

                for (ObjectIDList::iterator invObjectIt = itemIds.begin(); invObjectIt != itemIds.end(); ++invObjectIt)
                {
                    Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(*invObjectIt));
                    if (!item)
                    {
                        continue;
                    }

                    // TODO: handle containers and resource containers etc...
                    // Assume size is 1 slot. When the player's inventory is
                    // full, the rest stays on the corpse. What he has taken
                    // already is still on its way from the database.
                    if (!playerInventory->checkSlots(static_cast<uint8>(lootedItems + 1)))
                    {
                        break;
                    }

                    // Something that a script has put there (Script.OnTake): it gives
                    // him the thing itself, or says why not.
                    int64_t scripts = 0;
                    const bool taken = gScriptEngine->dotNet().ask(ScriptQuestion::TakeThing, {item->getId(), playerObject->getId()}, scripts);
                    if (taken && !scripts)
                    {
                        continue;
                    }

                    // The loot is a non-persistent item; the player gets a
                    // real one with the same values.
                    if (!taken)
                    {
                        gObjectFactory->requestNewLootedItem(playerInventory, item, playerInventory->getId());
                    }

                    // Remove it from the corpse: for the watching players, from
                    // the inventory, and from the world.
                    gContainerManager->destroyObjectToRegisteredPlayers(inventory, item->getId(), true);
                    // The corpse's loot window sends its items without
                    // registering the player to the corpse, so the looter
                    // is told separately.
                    if (!inventory->checkRegisteredWatchers(playerObject))
                    {
                        gMessageLib->sendDestroyObject(item->getId(), playerObject);
                    }
                    inventory->removeObject(item->getId());
                    gWorldManager->destroyObject(item);

                    lootedItems++;
                }

                const int32 left = static_cast<int32>(inventory->getObjects()->size());
                if (left > 0)
                {
                    // "You were unable to loot %DI item(s) from %TT."
                    gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "prose_incomplete_loot", "", "", creatureObject->getSpeciesGroup().getAnsi(),
                        creatureObject->getSpeciesString().getAnsi(), "", "", left, 0.0f), playerObject);
                }
                else if (lootedItems > 0)
                {
                    // "You have completely looted the corpse of all items."
                    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "corpse_looted"), playerObject);
                }

                if (gLootManager->shareCredits(creatureObject, playerObject) <= 0 && lootedItems <= 0 && left <= 0)
                {
                    // @error_message:corpse_empty "You find nothing else of value on the selected corpse."
                    gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "corpse_empty"), playerObject);
                }
                // Put this creaure in the pool of delayed destruction and remove the corpse from scene. With something left on it
                // it stays its time, for him to make room or for his group.
                if (left == 0)
                {
                    gWorldManager->addCreatureObjectForTimedDeletion(creatureObject->getId(), LootedCorpseTimeout);
                }
            }
        }
    }
}
