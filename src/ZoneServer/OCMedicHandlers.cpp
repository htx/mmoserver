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
#include "ObjectController.h"

#include <algorithm>

#include "ForageManager.h"
#include "ConsentManager.h"
#include "MedicManager.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerObject.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"

// Whom the command came for, and what was typed after it.
common::HealingOrder ObjectController::_healingOrder(uint64 targetId, Message* message, bool states)
{
    BString typed;
    message->getStringUnicode16(typed);
    typed.convert(BSTRType_ANSI);
    return common::ParseHealingOrder(typed.getLength() ? typed.getAnsi() : "", targetId, states);
}

//=============================================================================
//
// The next command waits its own time, but never longer than the next heal: "Fixed a problem
// with several healing commands using the default roundtimes and not the roundtime modified by
// skill mods" (notes, 13 November 2003). After one that healed nothing it doesn't wait.
// A moment later than the healer is ready, or the next heal in the queue came too early.
//

void ObjectController::_healed(uint64 wait, const ObjectControllerCmdProperties* cmdProperties)
{
    mHandlerCompleted = wait > 0;
    mCommandDelay = wait ? std::min(wait + 300, cmdProperties->mDefaultTime) : 1;
}

//=============================================================================================================================
//
// diagnose
//

void ObjectController::_handleDiagnose(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject);
    PlayerObject* patient = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId));
    if (medic && patient)
    {
        gMedicManager->diagnose(medic, patient);
    }
    else if (medic)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("healing_response", "healing_response_b6"), medic);
    }
}

//=============================================================================================================================
//
// healdamage
//

void ObjectController::_handleHealDamage(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->healDamage(medic, Treatment::Stimpack, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// healwound
//

void ObjectController::_handleHealWound(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->healWound(medic, Treatment::WoundPack, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// medicalforage
//

void ObjectController::_handleMedicalForage(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if(player)
        gForageManager->startForage(player, ForageClass_Medic);
}

//=============================================================================================================================
//
// tenddamage
//

void ObjectController::_handleTendDamage(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->healDamage(medic, Treatment::TendDamage, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// tendwound
//

void ObjectController::_handleTendWound(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->healWound(medic, Treatment::TendWound, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// firstaid
//

void ObjectController::_handleFirstAid(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->firstAid(medic, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// quickheal
//

void ObjectController::_handleQuickHeal(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->healDamage(medic, Treatment::QuickHeal, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// dragincapacitatedplayer
//

void ObjectController::_handleDragIncapacitatedPlayer(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        gMedicManager->drag(medic, cmdProperties, _healingOrder(targetId, message));
    }
    //PlayerObject* Medic = dynamic_cast<PlayerObject*>(mObject);
    //gMessageLib->sendSystemMessage(Medic, "Drag has not been implemented yet. Sorry.");
}

//=============================================================================================================================

//=============================================================================
//
// /consent, /unconsent, /haveconsent: also for who lies there
//

namespace
{
std::string typedNames(Message* message)
{
    BString typed;
    message->getStringUnicode16(typed);
    typed.convert(BSTRType_ANSI);
    return typed.getLength() ? typed.getAnsi() : "";
}
}

void ObjectController::_handleConsent(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gConsentManager->give(player, typedNames(message), targetId);
    }
}

void ObjectController::_handleUnconsent(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gConsentManager->take(player, typedNames(message));
    }
}

void ObjectController::_handleHaveConsent(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gConsentManager->ask(player, typedNames(message), targetId);
    }
}
