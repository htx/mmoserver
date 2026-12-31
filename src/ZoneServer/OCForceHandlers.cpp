/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "ForceManager.h"
#include "ObjectController.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"

//======================================================================================================================
//
// Every power of the Force: what it does is in force_powers (ForceManager).
//

void ObjectController::_handleForcePower(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gForceManager->use(player, targetId, cmdProperties, &mCommandDelay);
    }
}
