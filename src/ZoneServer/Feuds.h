/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#ifndef ANH_ZONESERVER_FEUDS_H
#define ANH_ZONESERVER_FEUDS_H

#include <map>
#include <utility>

#include "Utils/typedefs.h"

class PlayerObject;

// Who may attack which other player for a reason of the two alone, besides a duel, the civil war and wars of guilds: a hunted Jedi his hunter, rivals of the dark
// council (docs/JEDI.md). Each entry is one way, and has an end. Nobody else has part in it: no group, no guild.
class Feuds
{
public:
    static Feuds*	Instance();

    // From now on for so many seconds; both see at once that it is so.
    void	allow(uint64 attacker, uint64 target, uint32 seconds);
    void	end(uint64 one, uint64 other);
    bool	may(uint64 attacker, uint64 target) const;
    // Those that are over: both see that too. Every second.
    void	process();
    // What the one sees of the other may have changed.
    static void	show(uint64 one, uint64 other);

private:
    std::map<std::pair<uint64, uint64>, int64>	mUntil;		// attacker and target, seconds since 1970
};

#define gFeuds Feuds::Instance()

#endif
