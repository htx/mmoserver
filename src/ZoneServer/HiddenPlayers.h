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

#ifndef ANH_ZONESERVER_HIDDENPLAYERS_H
#define ANH_ZONESERVER_HIDDENPLAYERS_H

#include <map>
#include <set>
#include <utility>

#include "Utils/typedefs.h"

class AttackableCreature;
class PlayerObject;

namespace common {
class ScoutSettings;
}

// Players who have masked their scent, or whom a ranger has concealed (docs/SCOUT.md). A creature
// that would attack them looks for them once when they come near, and then doesn't see them, or
// notices them. Both last until somebody notices them, or their time is up.
class HiddenPlayers
{
public:
    explicit HiddenPlayers(const common::ScoutSettings& rules) : mRules(rules) {}

    // /maskscent: masks it, or takes that off again.
    void			maskScent(PlayerObject* player);
    // /conceal: himself without a target, or off again; else another player.
    void			conceal(PlayerObject* ranger, uint64 targetId);

    bool			isHiddenFrom(const PlayerObject* player, AttackableCreature* creature) const;
    // Looks round for hidden players who have come near. Whom it has noticed so close that it
    // attacks, or NULL.
    PlayerObject*	look(AttackableCreature* creature);
    // Once a second: ends those whose time is up.
    void			process();

private:
    struct Hidden
    {
        bool				camouflage = false;
        int32				skill = 0;
        uint64				rangerId = 0;	// whose camouflage it is
        uint64				ends = 0;
        std::set<uint64>	passed;			// creatures near him that haven't noticed him
    };
    typedef std::map<uint64, Hidden> HiddenMap;

    // Seconds until he can hide again, 0: now.
    int32			_wait(uint64 playerId) const;
    void			_hide(PlayerObject* player, bool camouflage, PlayerObject* ranger);
    void			_reveal(PlayerObject* player, const char* text);
    void			_experience(const Hidden& hidden, uint64 playerId, AttackableCreature* creature);
    // Whether what he is hidden by works against it at all.
    static bool		_fools(const Hidden& hidden, AttackableCreature* creature);

    const common::ScoutSettings&	mRules;
    HiddenMap						mHidden;	// by the player's id
    std::map<uint64, uint64>		mWaits;		// who was noticed: when he can hide again
    std::map<std::pair<uint64, uint64>, uint64>	mEarned;	// player and creature: when it brings him experience again
};

#endif
