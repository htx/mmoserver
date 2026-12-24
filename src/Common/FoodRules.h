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

#ifndef SRC_COMMON_FOOD_RULES_H_
#define SRC_COMMON_FOOD_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>

namespace common {

// The stomach (docs/FOOD.md). -----------------------------------------------------------

// Food and drink each have room for 100, and a point is digested every 18 seconds
// (the client's datatables/player/stomach.iff), so 30 minutes from full to empty.
const double kStomachSize = 100;
const double kSecondsPerPoint = 18;

inline double Digested(double filling, double seconds)
{
    return std::max(filling - std::max(seconds, 0.0) / kSecondsPerPoint, 0.0);
}

inline bool FitsIntoStomach(double filling, double more)
{
    return filling + more <= kStomachSize + 1e-6;
}

// The whole points a client is shown: what is begun still counts, so it reads 0 only
// when nothing is left.
inline uint32_t ShownFilling(double filling)
{
    return static_cast<uint32_t>(std::ceil(filling - 1e-6));
}

// Percentages. ---------------------------------------------------------------------------

inline double PercentLess(double value, int percent)
{
    return value * (100 - std::min(std::max(percent, 0), 100)) / 100;
}

// Bleeding or fire that still ticks `ticks` times, next in `next` ms and then every
// `interval`: how many of them come in the time it has left, less some percent.
inline int TicksInLessTime(int ticks, int64_t next, int64_t interval, int percent)
{
    const double left = PercentLess(static_cast<double>(next + (ticks - 1) * interval), percent);
    return left < next ? 0 : std::min(ticks, 1 + static_cast<int>((left - next) / interval));
}

// Crafting. ------------------------------------------------------------------------------

// What the additives in a dish change, in percent, and how many times as many doses they
// and the container of a drink make together ("Chef FAQ 3", 2004).
struct FoodAdditives
{
    double filling = 0;
    double flavor = 0;
    double nutrition = 0;
    double doses = 1;
};

// The value an attribute of food really gets: whole numbers, as they are used. `value` is
// what the resources and the experiments made of it.
//   doses     are rounded down before and after the additive and the container ("with a
//             large glass ... from 9 to 10 doses (6 * 1.5 = 9, 7 * 1.5 = 10.5)")
//   filling   sinks when another whole point is reached, and the additive takes its part
//             ("40 - 40 * 0.35 = 26")
//   flavor    the time, or how often it works; nutrition, all the rest
inline int CraftedFoodValue(const std::string& attribute, double value, const FoodAdditives& additives)
{
    const double tiny = 1e-4;
    if (attribute == "counter_uses_remaining")
    {
        return std::max(1, static_cast<int>(std::floor(std::floor(value + tiny) * additives.doses + tiny)));
    }
    if (attribute == "stomach_food" || attribute == "stomach_drink")
    {
        const double less = std::ceil(value - tiny) * (100 - std::min(additives.filling, 100.0)) / 100;
        return std::max(1, static_cast<int>(std::floor(less + 0.5)));
    }
    const std::string end = attribute.size() > 4 ? attribute.substr(attribute.size() - 4) : attribute;
    const bool flavor = attribute == "duration" || attribute == "burst_run_v2" || end == "_dur";
    return static_cast<int>(std::floor(value * (100 + (flavor ? additives.flavor : additives.nutrition)) / 100 + 0.5));
}

}  // namespace common

#endif  // SRC_COMMON_FOOD_RULES_H_
