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

#ifndef ANH_ZONESERVER_LASTINGMANAGER_H
#define ANH_ZONESERVER_LASTINGMANAGER_H

#include <set>
#include <string>

#include "Common/LastingRules.h"
#include "Utils/typedefs.h"

#define gLastingManager LastingManager::getSingletonPtr()

class CreatureObject;
class Database;
class DatabaseResult;
class PlayerObject;

// What a weapon, a medicine or a creature's attack leaves in somebody.
struct LastingCause
{
    common::LastingKind	kind = common::LastingKind::Poison;
    uint8				bar = 0;			// HamBar_: health, action or mind; a disease any of the nine
    int32				strength = 0;		// points of each tick
    float				seconds = 0;
    int32				potency = 0;		// against what the target has to resist it with
    // What can't be there twice: a pack's grade, a weapon's damage type. One word.
    std::string			source;
    float				interval = 0;		// seconds between two ticks, 0: as usual for the kind
    uint32				xpType = 0;			// what a player learns by the damage
    bool				addsUp = false;		// with the same of other attackers (Common/LastingRules.h)
};

// Damage over time (docs/MEDICINE.md): bleeding, fire, poison and disease, on players and
// creatures. What meets what and what a tick does is in Common/LastingRules.h, the numbers are in
// the scripts of combat and medicine. Each creature has its own list (CreatureObject::lasting).
class LastingManager
{
public:
    static LastingManager*	Init(Database* database);
    static LastingManager*	getSingletonPtr() {
        return mSingleton;
    }

    // Whether anything of the kind can hurt it: not lairs and turrets, the dead and the incapacitated;
    // droids and vehicles only burn.
    static bool			canSuffer(CreatureObject* target, common::LastingKind kind);

    // The attacker, who may fight the target, tries this on it. Both read what becomes of it. False if it
    // didn't take hold, or was weaker than what is there.
    bool				inflict(CreatureObject* attacker, CreatureObject* target, const LastingCause& cause);
    // It has taken hold; next, attacker and whose it is are filled in here. What the target should read
    // (dot_message), or null: a hit that starts several says it once.
    // began: whether it hurts now, or goes on hurting.
    const char*			start(CreatureObject* attacker, CreatureObject* target, common::Lasting lasting, uint32 xpType, bool* began = nullptr);

    // Takes so much off the ticks of the kind, the strongest first; what is absorbed of them needs
    // no cure. What came off.
    int32				weaken(CreatureObject* creature, common::LastingKind kind, int32 amount);
    // Everything lasts so many percent less long than it still would. False if there is nothing.
    bool				shorten(CreatureObject* creature, int percent);
    // Death ends it all.
    void				clear(CreatureObject* creature);
    // Its states were all cleared, but it still bleeds. The caller tells the clients.
    static void			markStates(CreatureObject* creature);

    // Time stands still for it while a player is away (character_lasting).
    std::string			saveStatement(PlayerObject* player) const;
    std::string			loadStatement(uint64 playerId) const;
    static void			load(PlayerObject* player, DatabaseResult* result);
    // The player enters the world with it, in the states that go with it.
    void				resume(PlayerObject* player);

private:
    explicit LastingManager(Database* database);

    // How likely it takes hold, in percent, and how much of each tick the target absorbs.
    static double		_chance(CreatureObject* target, const LastingCause& cause);
    static double		_absorbed(CreatureObject* creature, common::LastingKind kind);
    // Scheduler callback, every second.
    bool				_process(uint64 callTime, void* ref);
    void				_tick(CreatureObject* creature, common::Lasting& lasting);
    // The states of what has begun or ended, told to the clients.
    static void			_showStates(CreatureObject* creature);
    // Nothing of the kind is left, or less of it.
    static void			_lessened(CreatureObject* creature, common::LastingKind kind);

    static LastingManager*	mSingleton;
    Database*			mDatabase;
    std::set<uint64>	mSuffering;		// who has a list to look at
    uint64				mLastProcess;	// ms, Clock local time
};

#endif
