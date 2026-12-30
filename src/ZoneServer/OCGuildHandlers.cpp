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

#include "GuildManager.h"
#include "ObjectController.h"
#include "PlayerObject.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"

// The commands about guilds (docs/GUILDS.md).

//=============================================================================================================================

void ObjectController::_handleGuildChat(uint64 targetId, Message* message, ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    BString text;
    text.setType(BSTRType_Unicode16);
    text.setLength(512);
    message->getStringUnicode16(text);
    if (player && player->isConnected() && text.getLength())
    {
        gGuildManager->say(player, text);
    }
}

//=============================================================================================================================
//
// of whom he has targeted, or his own

void ObjectController::_handleGuildStatus(uint64 targetId, Message* message, ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    Object* object = targetId ? gWorldManager->getObjectById(targetId) : player;
    PlayerObject* target = dynamic_cast<PlayerObject*>(object);
    if (!player)
    {
        return;
    }
    if (!target)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "guildstatus_not_player"), player);
        return;
    }
    gGuildManager->showStatus(player, target);
}

//=============================================================================================================================

void ObjectController::_handleGuildRemove(uint64 targetId, Message* message, ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if (player && player->isConnected())
    {
        gGuildManager->leave(player);
    }
}
