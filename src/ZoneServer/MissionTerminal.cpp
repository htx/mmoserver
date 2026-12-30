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
#include "MissionTerminal.h"
#include "PlayerObject.h"
#include "SlicingManager.h"

#include <string>

//=============================================================================

MissionTerminal::MissionTerminal() : Terminal()
{
}

//=============================================================================

MissionTerminal::~MissionTerminal()
{
}

//=============================================================================

void MissionTerminal::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    // Without an entry of ours there is no menu: the client's own goes back to it.
    PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject);
    if (player && gSlicingManager)
    {
        mRadialMenu = gSlicingManager->menuFor(player, this);
    }
}

//=============================================================================

void MissionTerminal::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if (player && gSlicingManager)
    {
        gSlicingManager->menuChosen(player, this, messageType);
    }
}

//=============================================================================

bool MissionTerminal::givesMissions()
{
    // the kinds that MissionManager::listRequest knows
    const std::string kind = getName().getAnsi();
    return kind == "terminal_mission" || kind == "terminal_mission_scout" || kind == "terminal_mission_artisan"
        || kind == "terminal_mission_entertainer" || kind == "terminal_mission_imperial" || kind == "terminal_mission_rebel"
        || kind == "terminal_mission_bounty";
}


//=============================================================================

