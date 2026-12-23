/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#ifndef SRC_COMMON_IMAGE_DESIGN_RULES_H_
#define SRC_COMMON_IMAGE_DESIGN_RULES_H_

#include <algorithm>
#include <array>
#include <cstdint>
#include <sstream>
#include <string>

namespace common {

// What the positions (0 to 1) of an image designer's sliders make of a
// character. The clients work out the same for their preview: any difference
// shows when the changes are made.

// A variable that goes from bottom to top, both included.
inline int32_t DesignSliderValue(float position, int32_t bottom, int32_t top)
{
    return std::min(bottom + static_cast<int32_t>(position * static_cast<float>(top - bottom + 1)), top);
}

// Two variables, one for each side of the middle (thin and fat): the middle is
// none of either.
struct DesignPair
{
    int32_t left;
    int32_t right;
};

inline DesignPair DesignPairValues(float position, int32_t top)
{
    return DesignPair{ DesignSliderValue(std::max(0.0f, (0.5f - position) * 2.0f), 0, top),
                       DesignSliderValue(std::max(0.0f, (position - 0.5f) * 2.0f), 0, top) };
}

// A female's chest: its slider runs the other way, over a variable with a sign.
inline int32_t DesignChestValue(float position)
{
    return DesignSliderValue(1.0f - position, -155, 155);
}

// A species' height, as the scale of its model: the scale range of
// object/creature/player/shared_<species>.iff in the client.
struct DesignHeight
{
    const char* species;
    float lowest, highest;
};

inline const DesignHeight* FindDesignHeight(const std::string& species)
{
    static const DesignHeight heights[] =
    {
        { "human_male", 0.89f, 1.11f },         { "human_female", 0.83f, 1.08f },
        { "rodian_male", 0.81f, 0.94f },        { "rodian_female", 0.78f, 0.92f },
        { "trandoshan_male", 1.03f, 1.25f },    { "trandoshan_female", 1.0f, 1.22f },
        { "moncal_male", 0.89f, 1.0f },         { "moncal_female", 0.86f, 0.94f },
        { "wookiee_male", 1.11f, 1.28f },       { "wookiee_female", 1.08f, 1.25f },
        { "bothan_male", 0.75f, 0.83f },        { "bothan_female", 0.72f, 0.81f },
        { "twilek_male", 0.92f, 1.11f },        { "twilek_female", 0.89f, 1.08f },
        { "zabrak_male", 0.92f, 1.06f },        { "zabrak_female", 0.89f, 1.03f },
        { "ithorian_male", 0.92f, 1.06f },      { "ithorian_female", 0.89f, 1.03f },
        { "sullustan_male", 0.92f, 1.06f },     { "sullustan_female", 0.89f, 1.03f }
    };
    for (const DesignHeight& height : heights) {
        if (species == height.species) {
            return &height;
        }
    }
    return nullptr;
}

inline float DesignScale(const DesignHeight& height, float position)
{
    return height.lowest + position * (height.highest - height.lowest);
}

// Health, strength, constitution, action, quickness, stamina, mind, focus,
// willpower.
typedef std::array<int32_t, 9> Stats;

struct StatLimits
{
    Stats lowest;
    Stats highest;
};

inline int64_t SumOfStats(const Stats& stats)
{
    int64_t sum = 0;
    for (int32_t stat : stats) {
        sum += stat;
    }
    return sum;
}

// The targets of a stat migration as a client writes them: nine numbers, and
// the points left over, which the sum tells as well. False for anything else.
inline bool ReadStatTargets(const std::string& text, Stats& targets)
{
    std::istringstream numbers(text);
    for (int32_t& target : targets) {
        if (!(numbers >> target)) {
            return false;
        }
    }
    if ((numbers >> std::ws).eof()) {
        return true;
    }
    int32_t left = 0;
    return (numbers >> left) && (numbers >> std::ws).eof();
}

// Each within what the species may have, and together what the character has. A
// stat that starts outside the limits (a few professions' do) may stay there.
inline bool MayHaveStats(const Stats& targets, const Stats& current, const StatLimits& limits)
{
    for (size_t i = 0; i < targets.size(); ++i) {
        if (targets[i] < std::min(limits.lowest[i], current[i]) || targets[i] > std::max(limits.highest[i], current[i])) {
            return false;
        }
    }
    return SumOfStats(targets) == SumOfStats(current);
}

}  // namespace common

#endif  // SRC_COMMON_IMAGE_DESIGN_RULES_H_
