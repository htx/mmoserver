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

#include "WorldManager.h"
#include "Companions.h"
#include "HelperDroid.h"
#include "DroidManager.h"
#include "PetManager.h"
#include "PilotDroids.h"

#include <sstream>

#include "Utils/Scheduler.h"
#include "Utils/typedefs.h"
#include "Utils/utils.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"

#include "MessageLib/MessageLib.h"

#include "ScriptEngine/ScriptEngine.h"
#include "ScriptFunctions.h"

#include "AdminManager.h"
#include "BuffManager.h"
#include "BuildingObject.h"
#include "CellObject.h"
#include "CharacterLoginHandler.h"
#include "Container.h"
#include "ConversationManager.h"
#include "CraftingSessionFactory.h"
#include "CraftingTool.h"
#include "CreatureSpawnRegion.h"
#include "Datapad.h"
#include "GroupManager.h"
#include "GroupObject.h"
#include "EntertainerManager.h"
#include "FactoryFactory.h"
#include "FactoryObject.h"
#include "HarvesterFactory.h"
#include "HarvesterObject.h"
#include "Heightmap.h"
#include "Inventory.h"
#include "LastingManager.h"
#include "MissionManager.h"
#include "MissionObject.h"
#include "MountObject.h"
#include "NpcManager.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "PlayerStructure.h"
#include "ResourceManager.h"
#include "SchematicManager.h"
#include "Shuttle.h"
#include "SlicingManager.h"
#include "SpaceManager.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "TicketCollector.h"
#include "TradeManager.h"
#include "TreasuryManager.h"
#include "WeaponLastingManager.h"
#include "WorldConfig.h"
#include "ZoneOpcodes.h"
#include "ZoneServer.h"

using std::stringstream;

//======================================================================================================================

void WorldManager::savePlayer(uint32 accId, bool remove, WMLogOut logout_type, CharacterLoadingContainer* clContainer) {
    // Lookup the requested player and abort if not found
    PlayerObject* player_object = getPlayerByAccId(accId);
    if(!player_object) {
        DLOG(WARNING) << "WorldManager::savePlayer could not find player with AccId:" << accId << ", save aborted.";
        return;
    }

    // Who leaves the zone dead wakes up at the nearest cloning facility (destroyObject).
    // It costs the same as if he had chosen it.
    if(remove && player_object->isDead()) {
        player_object->payForDeath(false);
    }

    // @TODO These functions should all return future<bool> and at the end a
    // PlayerSavedEvent created with a conditional on the completion of all
    // the futures.
    if(logout_type == WMLogOut_Zone_Transfer && clContainer) {
        // The destination zone loads the character from the database, so the
        // new position has to be stored before the transfer goes ahead.
        storeCharacterPosition_(player_object, logout_type, clContainer, [=] () {
            storeCharacterAttributes_(player_object, remove, logout_type, clContainer);
        });
        return;
    }

    storeCharacterPosition_(player_object, logout_type, clContainer);
    storeCharacterAttributes_(player_object, remove, logout_type, clContainer);
}

void WorldManager::storeCharacterPosition_(PlayerObject* player_object, WMLogOut logout_type, CharacterLoadingContainer* clContainer,
                                           std::function<void ()> stored) {
    if(!player_object) {
        DLOG(WARNING) << "Trying to save character position with an invalid PlayerObject";
        return;
    }

    // In space his place in the database is that of the starport he came from, in case that he has to go back there. Where he
    // is himself is where his ship is, and that is another table.
    if(mSpace)
    {
        if(logout_type == WMLogOut_LogOut || logout_type == WMLogOut_Char_Load)
        {
            gSpaceManager->rest(player_object);
        }
        if(stored)
        {
            stored();
        }
        return;
    }

    // Determine whether this is a save for a zone transfer, if so the location
    // we save will change.
    bool transfer = (logout_type == WMLogOut_Zone_Transfer) && clContainer;

    stringstream query_stream;

    query_stream << "UPDATE "<<mDatabase->galaxy()<<".characters SET parent_id=" << (transfer ? 0 : player_object->getParentId()) << ", "
                 << "oX=" << player_object->mDirection.x << ", "
                 << "oY=" << player_object->mDirection.y << ", "
                 << "oZ=" << player_object->mDirection.z << ", "
                 << "oW=" << player_object->mDirection.w << ", "
                 << "x=" << (transfer ? clContainer->destination.x : player_object->mPosition.x) << ", "
                 << "y=" << (transfer ? clContainer->destination.y : player_object->mPosition.y) << ", "
                 << "z=" << (transfer ? clContainer->destination.z : player_object->mPosition.z) << ", "
                 << "planet_id=" << (transfer ? clContainer->planet : mZoneId) << ", "
                 << "jedistate=" << player_object->getJediState() << " "
                 << "WHERE id=" << player_object->getId();

    if(stored) {
        mDatabase->executeAsyncSql(query_stream.str(), [=] (DatabaseResult*) { stored(); });
    } else {
        mDatabase->executeAsyncSql(query_stream.str());
    }
}

void WorldManager::storeCharacterAttributes_(PlayerObject* player_object, bool remove, WMLogOut logout_type, CharacterLoadingContainer* clContainer) {
    if(!player_object) {
        DLOG(WARNING) << "Trying to save character position with an invalid PlayerObject";
        return;
    }

    Ham* ham = player_object->getHam();
    if(!ham) {
        DLOG(WARNING) << "Unable to retrieve Ham for player: [" << player_object->getId() << "]";
        return;
    }

    stringstream query_stream;

    query_stream << "UPDATE "<<mDatabase->galaxy()<<".character_attributes SET health_current=" << std::max(ham->mHealth.getCurrentHitPoints(), 0) << ", "
                 << "action_current=" << std::max(ham->mAction.getCurrentHitPoints(), 0) << ", "
                 << "mind_current=" << std::max(ham->mMind.getCurrentHitPoints(), 0) << ", "
                 << "health_wounds=" << ham->mHealth.getWounds() << ", "
                 << "strength_wounds=" << ham->mStrength.getWounds() << ", "
                 << "constitution_wounds=" << ham->mConstitution.getWounds() << ", "
                 << "action_wounds=" << ham->mAction.getWounds() << ", "
                 << "quickness_wounds=" << ham->mQuickness.getWounds() << ", "
                 << "stamina_wounds=" << ham->mStamina.getWounds() << ", "
                 << "mind_wounds=" << ham->mMind.getWounds() << ", "
                 << "focus_wounds=" << ham->mFocus.getWounds() << ", "
                 << "willpower_wounds=" << ham->mWillpower.getWounds() << ", "
                 << "battlefatigue=" << ham->getBattleFatigue() << ", "
                 << "posture=" << player_object->states.getPosture() << ", "
                 << "moodId=" << static_cast<uint16_t>(player_object->getMoodId()) << ", "
                 << "title='" << mDatabase->escapeString(player_object->getTitle().getAnsi()) << "', "
                 << "character_flags=" << player_object->getPlayerFlags() << ", "
                 << "states=" << player_object->states.getAction() << ", "
                 << "language=" << player_object->getLanguage() << ", "
                 << "new_player_exemptions=" <<  static_cast<uint16_t>(player_object->getNewPlayerExemptions()) << " "
                 << "WHERE character_id=" << player_object->getId();

    // Capture by value: these run after the function has returned.
    const auto saved = [=] (DatabaseResult* result) {
        if(remove) {
            if(!player_object) {
                return;
            }

            GroupObject* group = gGroupManager->getGroupObject(player_object->getGroupId());
            if(group) {
                group->removePlayer(player_object->getId());
            }

            destroyObject(player_object);
        }

        // The account's previous character is saved; now load the one it selected.
        if(logout_type == WMLogOut_Char_Load && clContainer) {
            gObjectFactory->requestObject(ObjType_Player, 0, 0, clContainer->ofCallback, clContainer->mPlayerId, clContainer->mClient);
            delete clContainer;
        }

        // Saved for a zone transfer: hand back to the caller (the travel
        // ticket handler), which moves the player to the new zone.
        if(logout_type == WMLogOut_Zone_Transfer && clContainer) {
            if(clContainer->dbCallback) {
                clContainer->dbCallback->handleDatabaseJobComplete(clContainer, result);
            }
            delete clContainer;
        }
    };

    // First what his weapon has used up (WeaponLastingManager), or he would have it again when he comes back. Then the buffs,
    // and what hurts over time: health, action and mind are saved with what the buffs
    // give, and the next zone reads all three when it is told of the player, at the end.
    const std::string attributes = query_stream.str();
    const std::string lasting = gLastingManager->saveStatement(player_object);
    const std::string buffs = gBuffManager->saveStatement(player_object);
    gWeaponLastingManager->save([=] () {
        mDatabase->executeAsyncSql(buffs, [=] (DatabaseResult*) {
            mDatabase->executeAsyncSql(lasting, [=] (DatabaseResult*) {
                mDatabase->executeAsyncSql(attributes, saved);
            });
        });
    });
}
//======================================================================================================================

void WorldManager::savePlayerSync(uint32 accId,bool remove)
{
    PlayerObject* playerObject = getPlayerByAccId(accId);
    Ham* ham = playerObject->getHam();

    if(!mSpace)
    mDatabase->destroyResult(mDatabase->executeSynchSql("UPDATE %s.characters SET parent_id=%" PRIu64 ",oX=%f,oY=%f,oZ=%f,oW=%f,x=%f,y=%f,z=%f,planet_id=%u WHERE id=%" PRIu64 "",
                              mDatabase->galaxy(),playerObject->getParentId()
                             ,playerObject->mDirection.x,playerObject->mDirection.y,playerObject->mDirection.z,playerObject->mDirection.w
                             ,playerObject->mPosition.x,playerObject->mPosition.y,playerObject->mPosition.z
                             ,mZoneId,playerObject->getId()));


    mDatabase->destroyResult(mDatabase->executeSynchSql("UPDATE %s.character_attributes SET health_current=%u,action_current=%u,mind_current=%u,force_current=%i,force_max=%i"
                             ",health_wounds=%u,strength_wounds=%u,constitution_wounds=%u,action_wounds=%u,quickness_wounds=%u"
                             ",stamina_wounds=%u,mind_wounds=%u,focus_wounds=%u,willpower_wounds=%u,battlefatigue=%u,posture=%u,moodId=%u,title=\'%s\'"
                             ",character_flags=%u,states=%" PRIu64 ",language=%u, group_id=%" PRIu64 " WHERE character_id=%" PRIu64 "",
                             mDatabase->galaxy(),std::max(ham->mHealth.getCurrentHitPoints(), 0),
                             std::max(ham->mAction.getCurrentHitPoints(), 0),
                             std::max(ham->mMind.getCurrentHitPoints(), 0),
                             ham->getCurrentForce(), ham->getMaxForce(),
                             ham->mHealth.getWounds(),
                             ham->mStrength.getWounds(),
                             ham->mConstitution.getWounds(),
                             ham->mAction.getWounds(),
                             ham->mQuickness.getWounds(),
                             ham->mStamina.getWounds(),
                             ham->mMind.getWounds(),
                             ham->mFocus.getWounds(),
                             ham->mWillpower.getWounds(),
                             ham->getBattleFatigue(),
                             playerObject->states.getPosture(),
                             playerObject->getMoodId(),
                             playerObject->getTitle().getAnsi(),
                             playerObject->getPlayerFlags(),
                             playerObject->states.getAction(),
                             playerObject->getLanguage(),
                             playerObject->getGroupId(),
                             playerObject->getId()));

    gWeaponLastingManager->saveAndWait();
    mDatabase->destroyResult(mDatabase->executePrepared(gBuffManager->saveStatement(playerObject), {}));
    mDatabase->destroyResult(mDatabase->executePrepared(gLastingManager->saveStatement(playerObject), {}));
    if(remove)
        destroyObject(playerObject);
}

//======================================================================================================================
// here is where we change how often a player automatically saves
// TODO: add in server config how often they can save
bool WorldManager::checkSavePlayer(PlayerObject* playerObject)
{
    return (playerObject->getSaveTimer() >= 12000);
}
//======================================================================================================================

PlayerObject*	WorldManager::getPlayerByAccId(uint32 accId)
{
    PlayerAccMap::iterator it = mPlayerAccMap.find(accId);

    if(it != mPlayerAccMap.end())
    {
        return(PlayerObject*)((*it).second);
    }

    return(NULL);
}

//======================================================================================================================

void WorldManager::addDisconnectedPlayer(PlayerObject* playerObject, bool properly)
{
    // once is enough: after /logout his client disconnects as well
    if(std::find(mPlayersToRemove.begin(),mPlayersToRemove.end(),playerObject) != mPlayersToRemove.end())
    {
        return;
    }
    // He is being saved and goes when that is done. On the list his object would outlive itself, and the next player at
    // the same place in memory would never be taken out of the zone.
    if(playerObject->isBeingDestroyed())
    {
        return;
    }

    uint32 timeOut = gWorldConfig->getConfiguration<uint32>("Zone_Player_Logout",300);
    if(mSpace)
    {
        // who has said that he goes takes his ship with him, the others' stays; a guest is at home at once
        timeOut = properly || gSpaceManager->isGuest(playerObject) ? 1 : timeOut;
        gSpaceManager->connectionLost(playerObject);
        if(properly)
        {
            gSpaceManager->rest(playerObject);
        }
    }

    // Halt the tutorial scripts, if running.
    playerObject->stopTutorial();


    if(Carrier* carrier = playerObject->getCarrier())
    {
        carrier->putAway();
    }

    // their own NPCs (the tutorial's)
    ScriptFunctions::Instance().removeOwnedBy(playerObject);

    removeObjControllerToProcess(playerObject->getController()->getTaskId());
    removeCreatureHamToProcess(playerObject->getHam()->getTaskId());
    playerObject->getStomach()->stopDigesting();
    removeEntertainerToProcess(playerObject->getEntertainerTaskId());

    // a trade window doesn't outlive the connection, and neither does the partner's
    gTradeManager->abortTrade(playerObject);
    // nor does an image design
    gEntertainerManager->leaveImageDesign(playerObject);
    // nor does slicing: the client starts without its window
    if (gSlicingManager)
    {
        gSlicingManager->forget(playerObject);
    }

    gCraftingSessionFactory->destroySession(playerObject->getCraftingSession());
    playerObject->setCraftingSession(NULL);
    gStateManager.removeActionState(playerObject, CreatureState_Crafting);

    //despawn camps ??? - every reference is over id though

    playerObject->getController()->setTaskId(0);
    playerObject->getHam()->setTaskId(0);
    playerObject->setSurveyState(false);
    playerObject->setSamplingState(false);
    playerObject->togglePlayerFlagOn(PlayerFlag_LinkDead);
    playerObject->setConnectionState(PlayerConnState_LinkDead);
    playerObject->setDisconnectTime(timeOut);

    mPlayersToRemove.push_back(playerObject);

    gMessageLib->sendUpdatePlayerFlags(playerObject);
}

//======================================================================================================================

void WorldManager::addReconnectedPlayer(PlayerObject* playerObject)
{
    uint32 timeOut = gWorldConfig->getConfiguration<uint32>("Zone_Player_Logout",300);

    playerObject->togglePlayerFlagOff(PlayerFlag_LinkDead);
    playerObject->setConnectionState(PlayerConnState_Connected);

    // Restart the tutorial.
    playerObject->startTutorial();

    playerObject->setDisconnectTime(timeOut);

    // resetting move, save and tickcounters
    playerObject->setInMoveCount(0);
    playerObject->setClientTickCount(0);
    playerObject->setSaveTimer(0);

    removePlayerFromDisconnectedList(playerObject);
}

//======================================================================================================================

void WorldManager::removePlayerFromDisconnectedList(PlayerObject* playerObject)
{
    PlayerList::iterator it;

    it = std::find(mPlayersToRemove.begin(),mPlayersToRemove.end(),playerObject);
    if(it == mPlayersToRemove.end())
    {
        DLOG(INFO) << "WorldManager::addReconnectedPlayer: Error removing Player from Disconnected List: " << playerObject->getId();
    }
    else
    {
        mPlayersToRemove.erase(it);
    }
}

//======================================================================================================================
//
// wide range move on the same planet
//

void WorldManager::warpPlanet(PlayerObject* playerObject, const glm::vec3& destination, uint64 parentId, const glm::quat& direction)
{
    // the client starts anew, without its crafting window, its trade and its image design
    gCraftingSessionFactory->destroySession(playerObject->getCraftingSession());
    gTradeManager->abortTrade(playerObject);
    gEntertainerManager->leaveImageDesign(playerObject, true);
    // "Pets will auto store when the owner uses a shuttle to travel", and vehicles as well
    if(Carrier* carrier = playerObject->getCarrier())
    {
        carrier->putAway();
    }
    gCompanions.forget(playerObject->getId());
    gHelpers.store(playerObject, "journey");
    gDroidManager->leaves(playerObject);
    gPetManager->leaves(playerObject);
    gPilotDroids->leave(playerObject->getId());

    // remove from cell if we are in one / SI
	gSpatialIndexManager->RemoveObjectFromWorld(playerObject);
	
	// He may be regenerating: with its number forgotten the task would outlive him.
	removeCreatureHamToProcess(playerObject->getHam()->getTaskId());
	playerObject->getHam()->setTaskId(0);

    //
// Handle update of player movements. We need to have a consistent update of the world around us,
// even we we are not moving in world.
// this is especially important when we are limiting object creates to say 50 objects per second

	// reset player properties
	playerObject->resetProperties();

	playerObject->setParentId(parentId);
	playerObject->mPosition		= destination;
	playerObject->mDirection	= direction;

	// start the new scene
	gMessageLib->sendStartScene(mZoneId,playerObject);
	gMessageLib->sendServerTime(gWorldManager->getServerTime(),playerObject->getClient());

	// add us to the cell should we be in one (with our combat level)
	playerObject->updateCombatLevel(false);
	gSpatialIndexManager->createInWorld(playerObject);

	// initialize at new position
	gSpatialIndexManager->sendCreatePlayer(playerObject,playerObject);

	// initialize ham regeneration
	playerObject->getHam()->checkForRegen();
	playerObject->getStomach()->startDigesting();
}
//======================================================================================================================
//
// Handles the saving of all players on a fixed interval
// eventually we will put some logic to only save x players at a time
// in this once the server becomes more stable
//
bool	WorldManager::_handlePlayerSaveTimers(uint64 callTime, void* ref)
{
    //uint32 playerCount = mPlayerAccMap.size();
    //// don't save all players if > 100
    uint32 playerSaveCount = 0;
    PlayerAccMap::iterator playerIt = mPlayerAccMap.begin();
    while (playerIt != mPlayerAccMap.end())
    {
        const PlayerObject* const playerObject = (*playerIt).second;
        if (playerObject)
        {
            if (playerObject->isConnected())
            {
                // TODO: don't save all players if > x players (100ish)
                // set the timer to save rest of players again
                // TODO: check if player has saved recently
                // save player async
                gWorldManager->savePlayer(playerObject->getAccountId(), false, WMLogOut_No_LogOut);
                ++playerSaveCount;
            }

        }

        ++playerIt;
    }
    LOG(WARNING) << "Periodic Save of "<< playerSaveCount <<" Players";
    return true;
}
//======================================================================================================================
//
//	Add a timed entry for cloning of dead player objects.
//

void WorldManager::addPlayerObjectForTimedCloning(uint64 playerId, uint64 when)
{
    uint64 expireTime = Anh_Utils::Clock::getSingleton()->getLocalTime();

    mPlayerObjectReviveMap[playerId] = expireTime + when;
}

//======================================================================================================================
//
//	Remove a timed entry for cloning of dead player objects.
//

void WorldManager::removePlayerObjectForTimedCloning(uint64 playerId)
{
    PlayerObjectReviveMap::iterator it = mPlayerObjectReviveMap.find(playerId);
    if (it != mPlayerObjectReviveMap.end())
    {
        // Remove player.
        mPlayerObjectReviveMap.erase(it);
    }
}