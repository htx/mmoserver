/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "ShipRooms.h"

#include "PlayerObject.h"
#include "SpaceManager.h"

ShipFixture::ShipFixture(uint64 ship, int kind, int slot)
    : TangibleObject()
    , mShip(ship)
    , mKind(kind)
    , mSlot(slot)
{
    mType = ObjType_Tangible;
    setStatic(true);
}

void ShipFixture::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject))
    {
        gSpaceManager->fixtureMenu(this, player);
    }
}

void ShipFixture::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if(player && player->isConnected())
    {
        gSpaceManager->useFixture(this, player, messageType);
    }
}
