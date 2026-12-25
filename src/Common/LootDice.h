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

#ifndef SRC_COMMON_LOOT_DICE_H_
#define SRC_COMMON_LOOT_DICE_H_

#include <cstdint>
#include <random>

namespace common {

// Seeded in tests: the same on every system. The standard library's distributions aren't.
class LootDice
{
public:
    explicit LootDice(uint64_t seed) : engine_(seed) {}

    // 0 up to, but not, 1
    double roll()
    {
        return static_cast<double>(engine_() >> 11) / 9007199254740992.0;	// 2 to the 53rd
    }
    // 0 to n - 1
    uint32_t below(uint32_t n)
    {
        return n ? static_cast<uint32_t>(roll() * n) : 0;
    }

private:
    std::mt19937_64 engine_;
};

}  // namespace common

#endif  // SRC_COMMON_LOOT_DICE_H_
