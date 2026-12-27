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

#include "DroidDevice.h"

#include "DroidManager.h"
#include "PlayerObject.h"

DroidDevice::DroidDevice(const DroidType& type, const DroidData& data) : IntangibleObject(), mDroidType(type), mData(data)
{
    mItnoGroup = ItnoGroup_Droid;
    setId(droidDeviceId(data.nr));
    setParentId(data.parent);
    setModelString(("object/intangible/pet/shared_" + type.device + ".iff").c_str());
    setPhysicalModelString(("object/creature/npc/droid/crafted/shared_" + type.body + ".iff").c_str());
    setNameFile("droid_name");
    setName(type.name.c_str());
    setDetailFile("droid_detail");
    setDetail(type.name.c_str());
    setCustomName(data.name.c_str());
    setLoadState(LoadState_Loaded);
}

DroidDevice::~DroidDevice()
{
}

void DroidDevice::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        mRadialMenu = gDroidManager->deviceMenu(player, this);
    }
}

void DroidDevice::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(source))
    {
        gDroidManager->deviceChosen(player, this, messageType);
    }
}

void DroidDevice::sendAttributes(PlayerObject* player)
{
    gDroidManager->sendDeviceAttributes(player, this);
}
