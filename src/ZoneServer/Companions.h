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

#ifndef ANH_ZONESERVER_COMPANIONS_H
#define ANH_ZONESERVER_COMPANIONS_H

#include "CompanionObject.h"

#include "Common/DroidRules.h"

#include <functional>
#include <map>
#include <set>
#include <string>

class Database;
class PlayerObject;

#define gCompanions Companions::Instance()

//=============================================================================
//
// What droids, pets and vehicles have in common (docs/PETS.md, "Calling and storing"): the wait until one is there, when
// it can be stored, and the orders every companion knows. One call at a time for each player, whatever it is for.

class Companions
{
public:
    static Companions&	Instance();
    void				init(Database* database);

    // --- calling
    enum Kind
    {
        Kind_Pet,			// the client's texts for pets and droids
        Kind_Vehicle,
        Kind_Helper			// the newcomer's droid: there at once
    };
    // Why he can't have it now: a text of pet/pet_menu, empty if he can. Told already: "-".
    typedef std::function<std::string(PlayerObject*)>	Check;
    typedef std::function<void(PlayerObject*)>			Arrival;

    // It is there after a while, or he is told why not. `check` is asked now and again at the end.
    // Whether it can be called now; if not, he is told why.
    bool				mayCall(PlayerObject* player, Kind kind, const Check& check) const;
    void				call(PlayerObject* player, uint64 device, Kind kind, const Check& check, const Arrival& arrival);
    // One that comes by itself: he is up and about, in no fight, and has no back under him nor somebody else's roof over him.
    bool				mayAppear(PlayerObject* player) const;
    bool				isCalling(uint64 playerId, uint64 device) const;
    void				forget(uint64 playerId);
    // 30 seconds after the last fight, his or its. He is told if not. `foughtAt`: when it fought, 0: hasn't.
    bool				mayStore(PlayerObject* player, bool fighting, uint64 foughtAt) const;
    // Beside its master, where he could go himself.
    void				placeBeside(CreatureObject* body, PlayerObject* player) const;

    // --- its life
    // Who has lost his connection or gone. False: it has waited for him long enough.
    bool				waitsFor(CompanionObject* companion, uint64 time) const;
    // The end of a fight, its own and the one it was dragged into. True: its own is over just now.
    bool				settle(CompanionObject* companion, uint64 time, bool powerless = false);

    // --- orders
    void				follow(CompanionObject* companion, uint64 leader);
    // Back to what it did before the fight or the errand.
    void				carryOn(CompanionObject* companion);
    // Follow, stay, friend, the formations, patrols and guard. False: not one of these.
    bool				obey(CompanionObject* companion, PlayerObject* player, int command, uint64 targetId);
    // It goes for the target; false if it can't or mustn't.
    bool				attack(CompanionObject* companion, uint64 targetId);
    void				patrol(CompanionObject* companion);
    // True: it has gone for somebody who attacks whom it guards.
    bool				guard(CompanionObject* companion);
    // It has done damage: its master has fought this one, too.
    void				hits(CompanionObject* companion, CreatureObject* target, int32 damage);
    // Whether it has helped to kill this one, and forgets it.
    bool				helped(CompanionObject* companion, uint64 targetId);
    // One that a hungry creature could go for, so near; or NULL.
    CompanionObject*	prey(AttackableCreature* hunter, float range) const;
    void				isOut(CompanionObject* companion, bool out);
    // Attacked itself, and nobody has told it to stop: it strikes back. True: it does.
    bool				defend(CompanionObject* companion);
    void				showConfused(CompanionObject* companion) const;
    void				showLearning(CompanionObject* companion) const;
    void				showUnderstood(CompanionObject* companion) const;
    // It has a name now: for all to see, with a question mark over its head.
    void				named(CompanionObject* companion, const std::string& name) const;
    bool				mayBeNamed(const std::string& name) const;

private:
    struct Calling
    {
        uint64	device;
        uint64	at;
        Kind	kind;
        Check	check;
        Arrival	arrival;
    };

    std::string			_whyNot(PlayerObject* player, Kind kind, const Check& check, int& seconds) const;
    bool				_atOnce(PlayerObject* player) const;
    bool				_mayNotIn(PlayerObject* player) const;
    bool				_process(uint64 callTime, void* ref);

    std::map<uint64, Calling>	mCalling;		// by player
    std::map<uint64, uint64>	mFoughtAt;		// players: when they last were in a fight
    std::map<uint64, std::set<uint64> >	mHits;	// by the one that is hit: whom it is hit by
    std::set<CompanionObject*>	mOut;
    std::set<std::string>		mRefusedNames;	// from name_profane and name_reserved
};

#endif
