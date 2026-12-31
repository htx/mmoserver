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

#include "ObjectControllerDispatch.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectFactory.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "RadialEnums.h"
#include "ScriptEngine/ScriptEngine.h"
#include "ScriptedItem.h"
#include "PilotDroids.h"
#include "SpaceManager.h"
#include "WorldManager.h"
#include "CraftingManager.h"
#include "ZoneOpcodes.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"

//======================================================================================================================

ObjectControllerDispatch::ObjectControllerDispatch(Database* database,MessageDispatch* dispatch) :
    mDatabase(database),
    mMessageDispatch(dispatch)
{
    mMessageDispatch->RegisterMessageCallback(opObjControllerMessage,std::bind(&ObjectControllerDispatch::_dispatchMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opObjectMenuSelection,std::bind(&ObjectControllerDispatch::_dispatchObjectMenuSelect, this, std::placeholders::_1, std::placeholders::_2));
}

//======================================================================================================================

ObjectControllerDispatch::~ObjectControllerDispatch()
{
    mMessageDispatch->UnregisterMessageCallback(opObjControllerMessage);
    mMessageDispatch->UnregisterMessageCallback(opObjectMenuSelection);
}

//======================================================================================================================

void ObjectControllerDispatch::Process(void)
{

}

//======================================================================================================================

void ObjectControllerDispatch::_dispatchMessage(Message* message, DispatchClient* client)
{
    uint32 subOp1 = message->getUint32();
    uint32 subOp2 = message->getUint32();
    uint64 objId = message->getUint64();

    // Everybody acts for themselves: the message names its creature, and a changed
    // client could name another player, or an NPC. The original client does it once,
    // with a second copy of a customer's image design accept, which isn't needed.
    PlayerObject* sender = gWorldManager->getPlayerByAccId(client->getAccountId());
    if(sender && gWorldManager->isSpace() && gSpaceManager->handleShipController(sender, objId, subOp2, message))
    {
        // for his ship
        message->setPendingDelete(true);
        return;
    }
    if(!sender || sender->getId() != objId)
    {
        LOG(WARNING) << "Message " << subOp2 << " of account " << client->getAccountId() << " in the name of " << objId << " dropped";
        message->setPendingDelete(true);
        return;
    }
    // whether somebody comes along in a ship
    if(gSpaceManager->handleInvitation(sender, subOp2, message))
    {
        message->setPendingDelete(true);
        return;
    }

    if(CreatureObject* object = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(objId)))
    {
        if(!object->getReady())
        {
            return;
        }

        switch(subOp1)
        {
        case 0x00000021:
        {
            switch(subOp2)
            {
            case opDataTransform:
            {
                ObjController->handleDataTransform(message,false);
            }
            break;

            case opDataTransformWithParent:
            {
                ObjController->handleDataTransformWithParent(message,false);
            }
            break;

            default:
                DLOG(INFO) << "ObjectControllerDispatch: Unhandled Cmd(0x00000021) " << subOp2;
                break;
            }
        }
        break;

        case 0x00000023:
        {
            switch(subOp2)
            {
            case opImageDesignChangeMessage:
            {
                ObjController->handleImageDesignChangeMessage(message,objId);
            }
            break;

            case opImageDesignStopMessage:
            {
                ObjController->handleImageDesignStopMessage(message,objId);
            }
            break;

            case opDataTransform:
            {
                ObjController->handleDataTransform(message,true);
            }
            break;

            case opDataTransformWithParent:
            {
                ObjController->handleDataTransformWithParent(message,true);
            }
            break;

            case opCommandQueueEnqueue:
            {
                ObjController->enqueueCommandMessage(message);
            }
            break;

            case opCommandQueueRemove:
            {
                ObjController->removeCommandMessage(message);
            }
            break;

            case opObjectMenuRequest:
            {
                ObjController->handleObjectMenuRequest(message);
            }
            break;

            case opTeleportAck:
            {
                gMessageLib->sendHeartBeat(client);
            }
            break;

            case opSecureTrade:
            {
                ObjController->handleSecureTradeInvitation(objId,message);
            }
            break;

            case opDroidProgramming:
                message->getUint32();	// ticks
                if(PlayerObject* player = dynamic_cast<PlayerObject*>(object))
                {
                    gPilotDroids->handleProgramming(player, message);
                }
                break;

            default:
                DLOG(INFO) << "ObjectControllerDispatch: Unhandled Cmd(0x00000023) " << subOp2;
                break;
            }
        }
        break;

        case 0x00000083:
        {
            // skip ticks
            message->getUint32();

            switch(subOp2)
            {
            case opOCCurrentTarget:
            {
                ObjController->handleSetTarget(message);
            }
            break;

            case opCraftFillSlot:
            {
                gCraftingManager->handleCraftFillSlot(object,message);
            }
            break;

            case opCraftEmptySlot:
            {
                gCraftingManager->handleCraftEmptySlot(object, message);
            }
            break;

            case opCraftExperiment:
            {
                gCraftingManager->handleCraftExperiment(object,message);
            }
            break;

            case opCraftCustomization:
            {
                gCraftingManager->handleCraftCustomization(object,message);
            }
            break;

            case opMissionTerminalOpen:
            {
                ObjController->handleMissionListRequest(message);
            }
            break;

            case opMissionDetailsRequest:
                ObjController->handleMissionDetailsRequest(message);
                break;

            case opGenericMissionRequest:
                ObjController->handleGenericMissionRequest(message);
                break;

            case opMissionCreateRequest:
                ObjController->handleMissionCreateRequest(message);
                break;

            case opMissionAbort:
                ObjController->handleMissionAbort(message);
                break;

            case opShipPlacesRequest:
                if(PlayerObject* player = dynamic_cast<PlayerObject*>(object))
                {
                    gSpaceManager->tellPlaces(player, gWorldManager->getObjectById(message->getUint64()));
                }
                break;

            case opResourceEmptyHopper:
                ObjController->handleResourceEmptyHopper(message);
                break;

            default:
                DLOG(INFO) << "ObjectControllerDispatch: Unhandled Cmd(0x00000083) " << subOp2;
                break;
            }
        }
        break;

        default:
            DLOG(INFO) << "ObjectControllerDispatch: Unhandled Cmd(op1) "<<subOp1<<subOp2;
            break;
        }
    }
    else
        DLOG(INFO) << "ObjectControllerDispatch: Couldn't find Object " << objId;

    message->setPendingDelete(true);
}

//======================================================================================================================

void ObjectControllerDispatch::_dispatchObjectMenuSelect(Message* message,DispatchClient* client)
{
    uint64	objectId = message->getUint64();
    Object* object = gWorldManager->getObjectById(objectId);

    if(object != NULL)
    {
        uint8 menuId = message->getUint8();
        PlayerObject* player = gWorldManager->getPlayerByAccId(client->getAccountId());

        // it is just being handed over in a trade (ObjectController::_validateProcessCommand)
        if(player && player->getTrade()->isHeld(object))
        {
            message->setPendingDelete(true);
            return;
        }

        gScriptEngine->raiseEvent(ScriptEvent("object_used", objectId, player ? player->getId() : 0)
            .set("menu_id", static_cast<double>(menuId)));

        // a script may do it in the object's place (Script.OnUse)
        int64_t done = 0;
        if(!(player && (menuId == radId_itemUse || ((menuId == radId_serverMenu1 || menuId == radId_itemOpen) && dynamic_cast<ScriptedThing*>(object))) && gScriptEngine->dotNet().ask(ScriptQuestion::UseThing, {objectId, player->getId()}, done)))
        {
            if(!gPlayerCities->extraChosen(player, object, menuId))
            {
                object->handleObjectMenuSelect(menuId,player);
            }
        }
    }
    else
        DLOG(INFO) << "ObjectControllerDispatch: Couldn't find Object " << objectId;

    message->setPendingDelete(true);
}

//======================================================================================================================


