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

#ifndef SRC_COMMON_HYPERSPACE_H_
#define SRC_COMMON_HYPERSPACE_H_

#include <algorithm>
#include <cstdint>

// When what happens on the way into hyperspace (docs/SPACE.md, "Hyperspace"): the client has a line for each step, "0%" to "75%", "Jumping to
// Hyperspace in 5", 4, 3, 2 and 1. The second for each number and the seven at the end were recorded; how long a quarter takes is our own choice.

namespace common {

constexpr uint64_t kHyperspaceQuarter = 5000;   // ms
constexpr uint64_t kHyperspaceSecond = 1000;
constexpr uint64_t kHyperspaceShown = 7000;     // the client shows the jump

enum HyperspaceStep
{
    HyperspaceStep_Begin = 0,
    HyperspaceStep_Ready = 4,       // "5": the client turns the ship and takes the controls
    HyperspaceStep_Gone = 8         // "1": it jumps, nobody can hit it any more
};

// The step that has been reached so long after the beginning.
inline int hyperspaceStep(uint64_t since)
{
    if (since < 4 * kHyperspaceQuarter)
    {
        return static_cast<int>(since / kHyperspaceQuarter);
    }
    return static_cast<int>(std::min<uint64_t>(HyperspaceStep_Gone, HyperspaceStep_Ready + (since - 4 * kHyperspaceQuarter) / kHyperspaceSecond));
}

// When it is on the other side.
inline bool isThroughHyperspace(uint64_t since)
{
    return since >= 4 * kHyperspaceQuarter + (HyperspaceStep_Gone - HyperspaceStep_Ready) * kHyperspaceSecond + kHyperspaceShown;
}

}  // namespace common

#endif  // SRC_COMMON_HYPERSPACE_H_
