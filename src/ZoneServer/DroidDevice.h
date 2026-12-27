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

#ifndef ANH_ZONESERVER_DROIDDEVICE_H
#define ANH_ZONESERVER_DROIDDEVICE_H

#include "DroidData.h"
#include "IntangibleObject.h"

// A droid's control device in the datapad (docs/DROIDS.md). What it does is the DroidManager's.
class DroidDevice : public IntangibleObject
{
public:
    DroidDevice(const DroidType& type, const DroidData& data);
    virtual ~DroidDevice();

    const DroidType&	type() const { return mDroidType; }
    DroidData&			data() { return mData; }

    // What it is called: its own name, else the model's as the client has it.
    std::string			modelName() const { return "@droid_name:" + mDroidType.name; }

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	sendAttributes(PlayerObject* player);
    virtual void	ResetRadialMenu() { mRadialMenu.reset(); }

    // Its things and data (item_types 7301 to 7316), while it is called; 0: none, or not here yet.
    uint64	storage = 0;
    uint64	memory = 0;
    bool	thingsAsked = false;

    // Being written: the next one waits for the answer, and has everything in it then.
    bool	saving = false;
    bool	unsaved = false;

    // Healed meanwhile in the datapad: since when it is stored, in ms of the zone's clock.
    uint64	storedAt = 0;

private:
    DroidType	mDroidType;
    DroidData	mData;
};

#endif
