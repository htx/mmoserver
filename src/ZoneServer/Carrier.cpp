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

#include "Carrier.h"

#include "PlayerObject.h"
#include "StateManager.h"

#include "MessageLib/MessageLib.h"

void Carrier::seat(PlayerObject* rider, CreatureObject* body)
{
    // The mount "equips" its rider.
    gMessageLib->sendContainmentMessage_InRange(rider->getId(), body->getId(), 4, rider);
    gMessageLib->sendUpdateTransformMessage(body);

    // A flag left set from an earlier ride: clear it and say so first, so
    // the client sees the vehicle become mounted again.
    if (body->states.checkState(CreatureState_MountedCreature))
    {
        body->states.toggleActionOff(CreatureState_MountedCreature);
        gMessageLib->sendStateUpdate(body);
    }
    body->states.toggleActionOn(CreatureState_MountedCreature);
    gMessageLib->sendStateUpdate(body);

    // Stand up first: mounted while sitting or kneeling (by a campfire, after
    // a fight), the client won't drive and the vehicle stays put (#44).
    if (rider->states.getPosture() != CreaturePosture_Upright)
    {
        gStateManager.setCurrentPostureState(rider, CreaturePosture_Upright);
    }
    gStateManager.setCurrentActionState(rider, CreatureState_RidingMount);

    rider->setMounted(true);
    gMessageLib->sendUpdateMovementProperties(rider);
}

void Carrier::unseat(PlayerObject* rider, CreatureObject* body)
{
    gMessageLib->sendContainmentMessage_InRange(rider->getId(), 0, 0xffffffff, rider);
    gMessageLib->sendUpdateTransformMessage(body);

    gStateManager.removeActionState(rider, CreatureState_RidingMount);
    // The dead and the incapacitated can't change their states: the flag directly.
    rider->states.toggleActionOff(CreatureState_RidingMount);
    // The vehicle's flag directly, as `seat` sets it, and the clients
    // told: through removeActionState it could stay set (a refused removal
    // is only logged), and the next mount then changed nothing the client
    // could see, so the vehicle wouldn't move until stored and called (#44).
    body->states.toggleActionOff(CreatureState_MountedCreature);
    gMessageLib->sendStateUpdate(body);

    rider->setMounted(false);
    gMessageLib->sendPostureAndStateUpdate(rider);
    gMessageLib->sendUpdateMovementProperties(rider);
}
