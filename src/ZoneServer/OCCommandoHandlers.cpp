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

#include <cstdlib>

#include "CombatManager.h"
#include "ObjectControllerCommandMap.h"
#include "StateManager.h"
#include "PlayerObject.h"
#include "NetworkManager/Message.h"

//=============================================================================
//
// /throwGrenade and /fireHeavyWeapon: the client names the thing, which stays in the inventory. The other moves of commandos are attacks
// (CombatManager::handleAttack).
//

void ObjectController::_handleThrown(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if(!player)
    {
        return;
    }
    BString parameters;
    message->getStringUnicode16(parameters);
    parameters.convert(BSTRType_ANSI);
    const uint64 weaponId = parameters.getLength() ? strtoull(parameters.getAnsi(), NULL, 10) : 0;
    uint64 delay = 0;
    if(gCombatManager->handleThrown(player, targetId, weaponId, cmdProperties, &delay))
    {
        mCommandDelay = delay;
        gStateManager.setCurrentActionState(player, CreatureState_Combat);
    }
    else
    {
        // What wasn't thrown takes no time.
        mCommandDelay = 1;
    }
}
