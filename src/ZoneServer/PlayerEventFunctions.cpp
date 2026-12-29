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

#include "PlayerObject.h"
#include "Datapad.h"
#include "Inventory.h"
#include "MissionManager.h"
#include "ObjectFactory.h"
#include "ResourceManager.h"
#include "ResourceContainer.h"
#include "ResourceType.h"
#include "UIEnums.h"
#include "UIManager.h"
#include "Heightmap.h"
#include "WaypointObject.h"
#include "SpaceManager.h"
#include "WorldManager.h"
#include "ContainerManager.h"
#include "DatabaseManager/Database.h"
#include "Utils/clock.h"
#include "MessageLib/MessageLib.h"

#include "Common/OutOfBand.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/rand.h"

#include <algorithm>

using ::common::OutOfBand;

//=============================================================================
// this event manages the logout through the /logout command
//

void PlayerObject::onLogout(const LogOutEvent* event)
{

    if(!this->checkPlayerCustomFlag(PlayerCustomFlag_LogOut))
    {
        return;
    }
    // nobody slips out of a fight with another player in space
    if(gSpaceManager->isFighting(this))
    {
        this->togglePlayerCustomFlagOff(PlayerCustomFlag_LogOut);
        gMessageLib->SendSystemMessage(OutOfBand("logout", "aborted"), this);
        return;
    }
    //is it time for logout yet ?
    if(Anh_Utils::Clock::getSingleton()->getLocalTime() <  event->getLogOutTime())
    {
        //tell the time and dust off
        mObjectController.addEvent(new LogOutEvent(event->getLogOutTime(),event->getLogOutSpacer()),event->getLogOutSpacer());
        uint32 timeLeft = (uint32)(event->getLogOutTime()- Anh_Utils::Clock::getSingleton()->getLocalTime())/1000;
        gMessageLib->SendSystemMessage(OutOfBand("logout", "time_left", 0, 0, 0, timeLeft), this);
        return;
    }

    gMessageLib->SendSystemMessage(OutOfBand("logout", "safe_to_log_out"), this);

    gMessageLib->sendLogout(this);
    this->togglePlayerCustomFlagOff(PlayerCustomFlag_LogOut);
    gWorldManager->addDisconnectedPlayer(this, true);
    //Initiate Logout

}


//=============================================================================
// this event manages the removeal of consumeables - so an object doesnt have to delete itself
// CAVE we only remove it out of the inventory / objectmap
void PlayerObject::onItemDeleteEvent(const ItemDeleteEvent* event)
{
    //do we have to remove the cooldown?

    Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(event->getItem()));
    if(!item)
    {
        return;
    }

    // a cell of a house too, that is no tangible
    if(Object* container = gWorldManager->getObjectById(item->getParentId()))
    {
        gContainerManager->deleteObject(item, container);
    }
}

//=============================================================================
//
// a healer may heal damage, do another Quick Heal, heal wounds again
//

void PlayerObject::onInjuryTreatment(const InjuryTreatmentEvent* event)
{
    togglePlayerCustomFlagOff(PlayerCustomFlag_InjuryTreatment);
    gMessageLib->SendSystemMessage(::common::OutOfBand("healing_response", "healing_response_58"), this);
}

//=============================================================================

void PlayerObject::onQuickHealInjuryTreatment(const QuickHealInjuryTreatmentEvent* event)
{
    togglePlayerCustomFlagOff(PlayerCustomFlag_QuickHealInjuryTreatment);
    gMessageLib->SendSystemMessage(::common::OutOfBand("healing_response", "healing_response_58"), this);
}

//=============================================================================

void PlayerObject::onWoundTreatment(const WoundTreatmentEvent* event)
{
    togglePlayerCustomFlagOff(PlayerCustomFlag_WoundTreatment);
    gMessageLib->SendSystemMessage(::common::OutOfBand("healing_response", "healing_response_59"), this);
}
