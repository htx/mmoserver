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

#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerObject.h"
#include "SquadLeader.h"
#include "NetworkManager/Message.h"

// The squad leader's commands (SquadLeader; docs/SQUAD_LEADER.md).

namespace
{
std::wstring typedText(Message* message)
{
    BString typed;
    message->getStringUnicode16(typed);
    return typed.getLength() ? typed.getUnicode16() : L"";
}
}

void ObjectController::_handleSysGroup(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->message(leader, typedText(message));
    }
}

void ObjectController::_handleSteadyAim(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->steadyAim(leader, cmdProperties);
    }
}

void ObjectController::_handleVolleyFire(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->volley(leader, targetId, cmdProperties);
    }
}

void ObjectController::_handleFormup(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->formUp(leader, cmdProperties);
    }
}

void ObjectController::_handleBoostMorale(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->boostMorale(leader, cmdProperties);
    }
}

void ObjectController::_handleRally(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->rally(leader, cmdProperties);
    }
}

void ObjectController::_handleRetreat(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        gSquadLeader->retreat(leader, cmdProperties);
    }
}

// /setsteadyaim, /setformup, /setboostmorale, /setretreat
void ObjectController::_handleSetCall(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* leader = dynamic_cast<PlayerObject*>(mObject))
    {
        const uint32 crc = cmdProperties->mCmdCrc;
        const char* order = crc == opOCsetsteadyaim ? "steadyaim" : crc == opOCsetformup ? "formup" : crc == opOCsetboostmorale ? "boostmorale" : "retreat";
        gSquadLeader->setCall(leader, order, typedText(message));
    }
}
