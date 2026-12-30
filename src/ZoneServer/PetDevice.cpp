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

#include "PetDevice.h"

#include "PetManager.h"
#include "PlayerObject.h"
#include "WorldManager.h"

PetDevice::PetDevice(const PetKind* kind, const PetData& data) : IntangibleObject(), mKind(kind), mData(data)
{
    mItnoGroup = ItnoGroup_Pet;
    setId(petDeviceId(data.nr));
    setParentId(data.parent);
    setModelString(("object/intangible/pet/shared_" + kind->device + ".iff").c_str());
    setPhysicalModelString(kind->model.c_str());
    setNameFile("mob/creature_names");
    setName(kind->species.c_str());
    setCustomName(gPetManager->nameOf(*kind, data).c_str());
    setLoadState(LoadState_Loaded);
}

PetDevice::~PetDevice()
{
}

void PetDevice::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        mRadialMenu = gPetManager->deviceMenu(player, this);
    }
}

void PetDevice::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(source))
    {
        gPetManager->deviceChosen(player, this, messageType);
    }
}

void PetDevice::sendAttributes(PlayerObject* player)
{
    gPetManager->sendDeviceAttributes(player, this);
}

//=============================================================================

void PetDevice::takeOn(PlayerObject* rider)
{
    gPetManager->ride(rider, dynamic_cast<PetObject*>(gWorldManager->getObjectById(getId() + 1)));
}

void PetDevice::letOff(PlayerObject* rider)
{
    CreatureObject* body = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(getId() + 1));
    if (body && rider->getMount() == body)
    {
        if (rider->checkIfMounted())
        {
            unseat(rider, body);
        }
        rider->setMount(NULL);
        gPetManager->riderGotOff(rider, dynamic_cast<PetObject*>(body));
    }
}

void PetDevice::putAway()
{
    gPetManager->store(dynamic_cast<PetObject*>(gWorldManager->getObjectById(getId() + 1)));
}
