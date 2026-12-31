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

#ifndef SRC_COMMON_FORCE_RULES_H_
#define SRC_COMMON_FORCE_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

namespace common {

// What of a Jedi's Force can be reckoned without a world (docs/JEDI.md). Where no source is
// given in the document the numbers are our own choice.

// The chance (%) that an attack with the Force lands: "their accuracy modifiers are only compared
// against the target's Force Defenses" (players' guide, January 2005). A novice of the powers gets
// four of five, a master all; a master defender half of a master's away.
inline double ForceHitChance(int accuracy, int defense)
{
    return std::clamp(75.0 + 0.25 * accuracy - 0.5 * defense, 5.0, 100.0);
}

// Healing costs as much of its price as it heals of what it could.
inline int32_t ForceShare(int32_t cost, int64_t healed, int64_t full)
{
    if (healed <= 0 || full <= 0 || cost <= 0)
    {
        return 0;
    }
    return static_cast<int32_t>(std::max<int64_t>(1, (static_cast<int64_t>(cost) * std::min(healed, full) + full - 1) / full));
}

// The Force comes back in ticks of five or six points, the more often the higher the modifier, which says how
// many in ten seconds. What isn't a whole tick yet stays in `carry`.
const int32_t kForceTick = 5;
inline int32_t ForceRegained(double& carry, double inTenSeconds, double seconds)
{
    carry += std::max(0.0, inTenSeconds) * seconds / 10.0;
    const int32_t ticks = static_cast<int32_t>(carry / kForceTick);
    carry -= ticks * kForceTick;
    return ticks * kForceTick;
}

// The modifiers of a rank in one of the councils, in percent (docs/JEDI.md, "What the ranks do").
struct RankMods
{
    int32_t power = 0;
    int32_t control = 0;
    int32_t manipulation = 0;
};

inline int32_t RankMore(int32_t value, int32_t percent)
{
    return static_cast<int32_t>(static_cast<int64_t>(value) * (100 + std::max(percent, 0)) / 100);
}

// 80 more efficient: five ninths of the price, not a fifth.
inline int32_t RankCost(int32_t cost, int32_t percent)
{
    return cost <= 0 ? cost : std::max<int32_t>(1, static_cast<int32_t>(static_cast<int64_t>(cost) * 100 / (100 + std::max(percent, 0))));
}

// What takes part in how fast it comes back.
struct ForceFlow
{
    int32_t skill = 0;          // jedi_force_power_regen
    int32_t robe = 0;           // of the robe, only with a lightsaber in the hand
    bool    meditates = false;  // three times as fast
    bool    exhausted = false;  // half as fast, for half an hour after Regain Consciousness
    bool    down = false;       // incapacitated or dead: nothing
};
inline double ForceRegenRate(const ForceFlow& flow)
{
    return flow.down ? 0.0 : (flow.skill + flow.robe) * (flow.meditates ? 3.0 : 1.0) * (flow.exhausted ? 0.5 : 1.0);
}

// Weaken: in the first half minute the pools shrink in steps of random size, in the last they come back.
// The sizes of so many steps, all together `most` at the end.
inline std::vector<int32_t> WeakenSteps(int32_t most, const std::vector<double>& dice)
{
    double all = 0;
    for (double die : dice)
    {
        all += 0.25 + die;
    }
    std::vector<int32_t> steps;
    int32_t given = 0;
    double upTo = 0;
    for (double die : dice)
    {
        upTo += 0.25 + die;
        const int32_t now = static_cast<int32_t>(std::lround(most * upTo / all));
        steps.push_back(now - given);
        given = now;
    }
    return steps;
}

// How high somebody has come in the disciplines: -1 none, 0 a novice box, 1 to 4 the highest level of a branch.
// By the names of the skills ("force_discipline_powers_lightning_03").
inline int DisciplineLevel(const std::vector<std::string>& skills)
{
    int level = -1;
    for (const std::string& skill : skills)
    {
        if (skill.rfind("force_discipline_", 0) != 0)
        {
            continue;
        }
        const char last = skill.back();
        const bool box = skill.size() > 3 && skill[skill.size() - 3] == '_' && skill[skill.size() - 2] == '0' && last >= '1' && last <= '4';
        level = std::max(level, box ? last - '0' : skill.size() > 7 && skill.compare(skill.size() - 7, 7, "_master") == 0 ? 4 : 0);
    }
    return level;
}

// The experience a Jedi loses when he has to be cloned (players' guide, January 2005). -1: a padawan without a
// discipline, -2: only an initiate.
inline int32_t CloneLoss(int level)
{
    static const int32_t kLosses[] = { 4500, 5000, 15000, 30000, 50000, 100000, 200000 };
    return kLosses[std::clamp(level, -2, 4) + 2];
}
const int32_t kDeepestDebt = -10000000;

// A kill with a lightsaber gives a fifth of what the creature gives, and a little: eight reports of
// December 2004 to March 2005 lie between 20 and 23 in a hundred. Reconstructed.
const double kSaberExperience = 0.21;

} // namespace common

#endif // SRC_COMMON_FORCE_RULES_H_
