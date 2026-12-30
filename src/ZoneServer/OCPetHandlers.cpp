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

//common includes

#include "DroidManager.h"
#include "Inventory.h"
#include "Item.h"
#include "ObjectController.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "DroidObject.h"
#include "PetManager.h"
#include "VehicleControllerFactory.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"

void ObjectController::_handleMount(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    MountObject* vehicle = dynamic_cast<MountObject*>(gWorldManager->getObjectById(targetId));

    if (PetObject* pet = dynamic_cast<PetObject*>(gWorldManager->getObjectById(targetId)))
    {
        gPetManager->ride(player, pet);
        return;
    }
    if (!player || !vehicle || player->getMount() != vehicle || player->getParentId())
    {
        return;
    }
    if (player->checkIfMounted())
    {
        gMessageLib->SendSystemMessage(L"You cannot mount this because you are already mounted.", player);
        return;
    }
    //The /mount command can work up to 32m on live
    if (glm::distance(vehicle->mPosition, player->mPosition) > 32)
    {
        gMessageLib->SendSystemMessage(L"Your target is too far away to mount.", player);
        return;
    }
    if (Carrier* carrier = player->getCarrier())
    {
        carrier->takeOn(player);
    }
}

//===============================================================================================

// Off whatever he sits on, whatever else he has chosen.
void ObjectController::_handleDismount(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        if (player->checkIfMounted())
        {
            player->getOff();
        }
        else
        {
            gMessageLib->SendSystemMessage(L"You are not mounted to perform this action.", player);
        }
    }
}

//===============================================================================================
//
// What droids are told (DroidManager, docs/DROIDS.md). A name in brackets says which one is meant.
//

namespace {
std::string parametersOf(Message* message)
{
    BString text;
    message->getStringUnicode16(text);
    text.convert(BSTRType_ANSI);
    return text.getAnsi();
}
}

void ObjectController::_handleTellPet(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        // One he has chosen hears it alone.
        const std::string said = parametersOf(message);
        CompanionObject* chosen = dynamic_cast<CompanionObject*>(gWorldManager->getObjectById(targetId));
        const bool his = chosen && chosen->owner() == player->getId();
        if(!his || dynamic_cast<DroidObject*>(chosen))
        {
            gDroidManager->tellPet(player, targetId, said);
        }
        if(!his || dynamic_cast<PetObject*>(chosen))
        {
            gPetManager->tellPet(player, targetId, said);
        }
    }
}

// The client's menu and /tame.
void ObjectController::_handleTame(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gPetManager->tame(player, targetId);
    }
}

void ObjectController::_handleEmboldenPets(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gPetManager->rally(player, false, cmdProperties->mHealthCost, cmdProperties->mActionCost, cmdProperties->mMindCost);
    }
}

void ObjectController::_handleEnragePets(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gPetManager->rally(player, true, cmdProperties->mHealthCost, cmdProperties->mActionCost, cmdProperties->mMindCost);
    }
}

void ObjectController::_handleGallop(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gPetManager->gallop(player);
    }
}

void ObjectController::_handleGallopStop(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gPetManager->stopGallop(player);
    }
}

void ObjectController::_handleDetonateDroid(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        std::string said = parametersOf(message);
        gDroidManager->detonate(player, targetId, common::NamedPet(said));
    }
}

void ObjectController::_handleRequestStimpack(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        std::string said = parametersOf(message);
        gDroidManager->requestStimpack(player, targetId, common::NamedPet(said));
    }
}

void ObjectController::_handleHealDroidDamage(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gDroidManager->useFirstKit(player, targetId, false);
    }
}

void ObjectController::_handleHealDroidWound(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gDroidManager->useFirstKit(player, targetId, true);
    }
}

// The client's toolbar sends it with the kit's number.
void ObjectController::_handleCustomizeDroid(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if(!player || !player->getInventory())
    {
        return;
    }
    Item* kit = dynamic_cast<Item*>(gWorldManager->getObjectById(strtoull(parametersOf(message).c_str(), NULL, 10)));
    if(kit)
    {
        gDroidManager->useKit(player, kit, targetId);
    }
}
