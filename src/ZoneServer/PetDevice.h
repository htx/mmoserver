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

#ifndef ANH_ZONESERVER_PETDEVICE_H
#define ANH_ZONESERVER_PETDEVICE_H

#include "Carrier.h"
#include "IntangibleObject.h"
#include "PetData.h"

// A pet's control device in the datapad (docs/PETS.md). What it does is the PetManager's.
class PetDevice : public IntangibleObject, public Carrier
{
public:
    // `kind`: stays where it is as long as the zone runs.
    PetDevice(const PetKind* kind, const PetData& data);
    virtual ~PetDevice();

    const PetKind&	kind() const { return *mKind; }
    PetData&		data() { return mData; }

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	sendAttributes(PlayerObject* player);
    virtual void	ResetRadialMenu() { mRadialMenu.reset(); }

    virtual void	takeOn(PlayerObject* rider);
    virtual void	letOff(PlayerObject* rider);
    virtual void	putAway();

    // Being written: the next one waits for the answer, and has everything in it then.
    bool	saving = false;
    bool	unsaved = false;

    // Healed meanwhile in the datapad: since when it is stored, in ms of the zone's clock.
    uint64	storedAt = 0;
    // Stored while it was down: not called before.
    uint64	wakesAt = 0;

private:
    const PetKind*	mKind;
    PetData			mData;
};

#endif
