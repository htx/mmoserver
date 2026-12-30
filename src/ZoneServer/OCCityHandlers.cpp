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

#include "HouseObject.h"
#include "CellObject.h"
#include "ObjectController.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"

// The commands about player cities (docs/CITIES.md).

namespace {
std::string typed(Message* message)
{
    BString text;
    text.setType(BSTRType_Unicode16);
    text.setLength(256);
    message->getStringUnicode16(text);
    return common::GuildText(text.getUtf8());
}
}

//=============================================================================================================================

void ObjectController::_handleCityCommand(uint64 targetId, Message* message, ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    if (!player || !player->isConnected())
    {
        return;
    }
    Object* target = targetId ? gWorldManager->getObjectById(targetId) : NULL;
    const std::string text = typed(message);
    switch (cmdProperties->mCmdCrc)
    {
    case opOCcityban:                   gPlayerCities->ban(player, target, text, true); break;
    case opOCcitypardon:                gPlayerCities->ban(player, target, text, false); break;
    case opOCgrantzoningrights:         gPlayerCities->grantRights(player, target, text); break;
    case opOCinstallmissionterminal:    gPlayerCities->install(player, common::CityThing_Terminal); break;
    case opOCrecruitskilltrainer:       gPlayerCities->install(player, common::CityThing_Trainer); break;
    case opOCregisterwithlocation:      gPlayerCities->registerHere(player); break;
    case opOCfind:                      gPlayerCities->find(player, text); break;
    case opOCcityinfo:                  gPlayerCities->staff(player, text); break;
    case opOCdeclareresidence:
    {
        // the house he is in
        CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
        HouseObject* house = cell ? dynamic_cast<HouseObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
        if (!house)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "must_be_in_building"), player);
            return;
        }
        gPlayerCities->declareResidence(player, house);
        break;
    }
    default:
        break;
    }
}
