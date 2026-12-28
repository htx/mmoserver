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

#ifndef SRC_COMMON_PART_ANALYSIS_H_
#define SRC_COMMON_PART_ANALYSIS_H_

#include <algorithm>
#include <map>
#include <string>
#include <vector>

namespace common {

// Reverse engineering of ships' parts (docs/SPACE.md): as many parts of one kind as their level says become one that has the best of each
// value, and a little more.

// The better the lower.
inline bool isLessBetter(const std::string& value)
{
    return value == "mass" || value == "energy_maintenance" || value == "energy_per_shot" || value == "refire_rate" || value == "droid_command_speed" || value == "booster_consumption";
}

// Percent, for a level from 1 to 10: 1, 2, 2, 3, 3, 4, 4, 5, 5, 6.
inline int analysisBonus(int level)
{
    return 1 + std::max(0, std::min(level, 10)) / 2;
}

// Which skill it takes, by what the part fits into ("eng_0"); empty: that is no part of a ship's machinery.
inline std::string analysisSkill(const std::string& fits)
{
    static const std::map<std::string, std::string> skills = {
        {"arm_0", "engineering_reverse"}, {"eng_0", "propulsion_reverse"}, {"bst_0", "propulsion_reverse"}, {"shd_0", "defense_reverse"}, {"wpn_0", "defense_reverse"},
        {"rct_0", "systems_reverse"}, {"cap_0", "systems_reverse"}, {"ddi_0", "systems_reverse"}};
    auto it = skills.find(fits);
    return it != skills.end() ? it->second : "";
}

struct AnalysedValue
{
    std::string name;
    double best = 0;    // of all parts
    int bonus = 0;      // percent
    double result = 0;
};

// 'parts' have their values by name. What a capacitor takes from the reactor gets no bonus.
inline std::vector<AnalysedValue> analyseParts(const std::vector<std::map<std::string, double>>& parts, int level, const std::string& fits)
{
    std::map<std::string, double> best;
    for (const auto& part : parts)
    {
        for (const auto& value : part)
        {
            auto known = best.insert(value);
            if (!known.second)
            {
                double& so_far = known.first->second;
                so_far = isLessBetter(value.first) ? std::min(so_far, value.second) : std::max(so_far, value.second);
            }
        }
    }
    std::vector<AnalysedValue> values;
    for (const auto& value : best)
    {
        AnalysedValue one;
        one.name = value.first;
        one.best = value.second;
        one.bonus = fits == "cap_0" && value.first == "energy_maintenance" ? 0 : analysisBonus(level);
        one.result = value.second * (1 + (isLessBetter(value.first) ? -one.bonus : one.bonus) / 100.0);
        values.push_back(one);
    }
    return values;
}

}  // namespace common

#endif  // SRC_COMMON_PART_ANALYSIS_H_
