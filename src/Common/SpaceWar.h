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

#ifndef SRC_COMMON_SPACE_WAR_H_
#define SRC_COMMON_SPACE_WAR_H_

#include <cstdint>
#include <string>

// Which players' ships may fight each other (docs/SPACE.md, "Players against players"): those of two who duel, and of two who have declared, one a Rebel pilot and the other an Imperial one.
// It is always whose ship it is who has agreed to it; who else is aboard counts for nothing.
namespace common {

struct SpaceFighter
{
    std::string side;		// "rebel", "imperial", "neutral" or nothing: his skills as a pilot
    bool declared = false;
    uint64_t group = 0;
};

inline bool mayFightInSpace(const SpaceFighter& a, const SpaceFighter& b, bool duel)
{
    if (duel)
    {
        return true;
    }
    const bool sides = (a.side == "rebel" && b.side == "imperial") || (a.side == "imperial" && b.side == "rebel");
    return sides && a.declared && b.declared && !(a.group && a.group == b.group);
}

// What the client is told of another player's ship: 1 it can be attacked, 2 it attacks, 4 its pilot has declared, 32 it is an enemy (its colour, the music of a fight, the tone of a missile).
inline uint32_t shipStatusSeen(const SpaceFighter& his, bool mayFight)
{
    return (his.declared ? 4u : 0u) | (mayFight ? 1u | 2u | 32u : 0u);
}

// "Lowered space PVP damage by 25%" (update notes of 16 November 2004)
const float kAgainstPlayers = 0.75f;

}  // namespace common

#endif  // SRC_COMMON_SPACE_WAR_H_
