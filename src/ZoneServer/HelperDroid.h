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

#ifndef ANH_ZONESERVER_HELPERDROID_H
#define ANH_ZONESERVER_HELPERDROID_H

#include "CompanionObject.h"
#include "IntangibleObject.h"
#include "RadialMenu.h"

#include <map>
#include <string>

class PlayerObject;

#define gHelpers HelperDroids::Instance()

// The green droid that shows a newcomer his profession (docs/HELPER_DROID.md): its device in the datapad. It has no line of
// its own in the database, the script knows who has one and what it is called.
class HelperDevice : public IntangibleObject
{
public:
    HelperDevice(const PlayerObject* owner, const std::string& name);

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	ResetRadialMenu() { mRadialMenu.reset(); }

    // One for each character, out of everybody else's numbers; what is called has the next one.
    static uint64	idFor(uint64 playerId) { return 35184372088832ULL + 8 * playerId; }
};

// It follows, and it speaks to its owner. Nobody fights it, and it fights nobody.
class HelperObject : public CompanionObject
{
public:
    HelperObject(HelperDevice* device, uint64 owner);

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual bool	attackableFor(PlayerObject* attacker) { return false; }
    virtual float	beside() const { return 80.0f; }

protected:
    virtual void	_down(uint64 by) {}
};

// Comes, goes, and tells the scripts (about the player, caused by the droid):
// helper_called		it stands beside him because he has called it
// helper_stored		`why`: "hand", "journey" (a shuttle, a cloning, the way out of the zone), "alone" (he has been without a connection for too long)
// helper_asked			`what`: an entry of its menu, "options", "quests", "help", "cloning", "travel", "vehicle" or a profession
// helper_destroyed
class HelperDroids
{
public:
    static HelperDroids& Instance();
    void			init();

    HelperDevice*	deviceOf(PlayerObject* player) const;
    HelperObject*	calledBy(uint64 playerId) const;
    // Into his datapad; false: no room. True as well if it is there.
    bool			give(PlayerObject* player, const std::string& name);
    // By itself, at once. False: not here, or not now.
    bool			come(PlayerObject* player);
    void			store(PlayerObject* player, const char* why);
    // The device goes, too.
    void			take(PlayerObject* player);
    void			destroyedBy(PlayerObject* player, HelperDevice* device);

    RadialMenuPtr	deviceMenu(PlayerObject* player, HelperDevice* device) const;
    void			deviceChosen(PlayerObject* player, HelperDevice* device, uint32 item);
    RadialMenuPtr	bodyMenu(PlayerObject* player, HelperObject* helper) const;
    void			bodyChosen(PlayerObject* player, HelperObject* helper, uint32 item);

private:
    bool			_place(PlayerObject* player);
    void			_storeByHand(PlayerObject* player);
    bool			_process(uint64 callTime, void* ref);

    std::map<uint64, uint64>	mCalled;		// player, droid
};

#endif
