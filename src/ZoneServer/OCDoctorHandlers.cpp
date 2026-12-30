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
#include "MedicManager.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"
#include "MessageLib/MessageLib.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/Message.h"



//=============================================================================================================================
//
// healstate
//

void ObjectController::_handleHealState(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->healState(medic, cmdProperties, _healingOrder(targetId, message, true)), cmdProperties);
    }
}

//=============================================================================================================================
//
// curepoison
//

void ObjectController::_handleCurePoison(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->cure(medic, common::LastingKind::Poison, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// curedisease
//

void ObjectController::_handleCureDisease(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->cure(medic, common::LastingKind::Disease, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// extinguishfire
//

void ObjectController::_handleExtinguishFire(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->cure(medic, common::LastingKind::Fire, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// healenhance
//

void ObjectController::_handleHealEnhance(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->enhance(medic, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================
//
// reviveplayer
//

void ObjectController::_handleRevivePlayer(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* medic = dynamic_cast<PlayerObject*>(mObject))
    {
        _healed(gMedicManager->revive(medic, cmdProperties, _healingOrder(targetId, message)), cmdProperties);
    }
}

//=============================================================================================================================



