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


#ifndef ANH_ZONESERVER_WILDGOODS_H
#define ANH_ZONESERVER_WILDGOODS_H

#include "Utils/typedefs.h"

#include <map>
#include <set>

class AttackableCreature;
class LairObject;
class PlayerObject;

namespace common {
class ScoutSettings;
}

// What everybody can take from animals without a fight: the milk of a creature that doesn't know that he is there, and the
// eggs in its lair (docs/SCOUT.md).
class WildGoods
{
public:
    explicit WildGoods(const common::ScoutSettings& rules) : mRules(rules) {}

    // Whether its menu offers it: it is of a kind that gives milk.
    static bool		givesMilk(AttackableCreature* creature);
    void			milk(PlayerObject* player, AttackableCreature* creature);

    // Whether its menu offers it: an animal's lair, and not every one.
    bool			canBeSearched(LairObject* lair) const;
    void			search(PlayerObject* player, LairObject* lair);

    // Once a second.
    void			process();

private:
    struct Milking
    {
        uint64	player = 0;
        uint64	next = 0;		// when he is told again
        int		told = 0;
    };

    const char*		_whyNot(PlayerObject* player, AttackableCreature* creature) const;

    const common::ScoutSettings&	mRules;
    std::map<uint64, Milking>		mMilkings;		// by the creature
    std::set<uint64>				mDry;			// creatures that have given theirs
    std::set<uint64>				mSearched;		// lairs
};

#endif
