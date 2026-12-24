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

#ifndef SRC_COMMON_MOVEMENT_SKILLS_H_
#define SRC_COMMON_MOVEMENT_SKILLS_H_

#include <algorithm>
#include <cstdint>

namespace common {

// What the scouts' movement skill mods do (docs/COMBAT.md, "Terrain negotiation and
// Burst Run"). `skill` is a player's own mod and the one of the leader of his group.

// Terrain negotiation has two halves: "From 0 to 50, this skill increases the player's
// ability to move up slopes quickly. From 50 to 100, this skill increases the player's
// ability to move fast while prone." (the client, stat_d:slope_move). More than 100 is
// wasted. That both grow evenly: reconstructed.
const int kUphillSkill = 50;

// The share of his speed a player keeps straight uphill (the client works out the rest
// from the slope): `untrained` without the skill, all of it from 50 on.
inline float UphillSpeed(int skill, float untrained)
{
    const float trained = std::min(std::max(skill, 0), kUphillSkill) / float(kUphillSkill);
    return untrained + (1.0f - untrained) * trained;
}

// How fast he crawls: `slow` up to 50, as fast as he runs (`running`) at 100.
inline float CrawlSpeed(int skill, float slow, float running)
{
    const float trained = std::min(std::max(skill - kUphillSkill, 0), kUphillSkill) / float(kUphillSkill);
    return slow + (std::max(running, slow) - slow) * trained;
}

// What Burst Run costs: the mod is "a direct percentage decrease to the cost" (the
// client, stat_d:burst_run). Nothing at 100.
inline int32_t BurstRunCost(int32_t cost, int skill)
{
    return cost * (100 - std::min(std::max(skill, 0), 100)) / 100;
}

}  // namespace common

#endif  // SRC_COMMON_MOVEMENT_SKILLS_H_
