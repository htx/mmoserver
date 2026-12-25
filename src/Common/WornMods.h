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


#ifndef SRC_COMMON_WORN_MODS_H_
#define SRC_COMMON_WORN_MODS_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <iterator>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "Common/LootDice.h"

namespace common {

// Skill mods on things that are worn or held, attachments and the sockets they go into (docs/LOOT.md, "Skill mods" and
// "Attachments"; KNOWN_ISSUES #166 and #167).

// A line of the examine window: the client's heading "Skill Mods" and, from its own table, the mod's name.
const char* const kModLine = "cat_skill_mod_bonus.@stat_n:";
const char* const kSocketsLine = "sockets";

struct ModValue
{
    std::string mod;
    int32_t value = 0;
};
typedef std::vector<ModValue> ModValues;    // in the order in which they are shown

// "" for a line that isn't one of a mod.
inline std::string ModOfLine(const std::string& line)
{
    static const std::string start = kModLine;
    return line.compare(0, start.size(), start) == 0 ? line.substr(start.size()) : std::string();
}

// All of one mod together, from everything worn and held; Key is a mod's name or number. First the sum, then the limit: so it
// doesn't matter in which order things are put on and taken off.
template<typename Key>
class WornMods
{
public:
    void add(const Key& mod, int32_t value)
    {
        sums_[mod] += value;
    }

    // At most `most` of each. Those that come to nothing are left out.
    std::map<Key, int32_t> sums(int32_t most) const
    {
        std::map<Key, int32_t> all;
        for (const auto& sum : sums_)
        {
            if (const int32_t value = static_cast<int32_t>(std::min<int64_t>(sum.second, most)))
            {
                all[sum.first] = value;
            }
        }
        return all;
    }

private:
    std::map<Key, int64_t> sums_;
};

// Which of an attachment's mods stays on a piece, as its place in the list; -1: none would make it better. The highest that
// the piece hasn't got at that value or more, the first of those that are equal ("The Ultimate Guide to Clothing/Armor
// Attachments", 22 August 2004). A mod the piece has already gets the higher value, they don't add up. No more than
// `most` different ones on a piece (the same guide: 6).
inline int PickMod(const ModValues& attachment, const ModValues& piece, size_t most)
{
    int best = -1;
    for (size_t i = 0; i < attachment.size(); ++i)
    {
        const auto has = std::find_if(piece.begin(), piece.end(), [&] (const ModValue& one) { return one.mod == attachment[i].mod; });
        const bool better = has != piece.end() ? attachment[i].value > has->value : attachment[i].value > 0 && piece.size() < most;
        if (better && (best < 0 || attachment[i].value > attachment[best].value))
        {
            best = static_cast<int>(i);
        }
    }
    return best;
}

// loot_settings: how many sockets a craftsman's assembly gives. So many tries, each with the chance of his skill.
struct SocketRule
{
    double most = 4;        // sockets on a piece; 0: there are none
    double skill = 60;      // up to this skill nothing comes of it
    double chance = 0.55;   // with a skill of 100
    double chanceMost = 0.75;
};

inline double SocketChance(const SocketRule& rule, double skill)
{
    const double full = std::max(100 - rule.skill, 1.0);
    return std::min(std::max((skill - rule.skill) / full * rule.chance, 0.0), rule.chanceMost);
}

inline int RollSockets(const SocketRule& rule, double skill, LootDice& dice)
{
    int sockets = 0;
    for (int i = 0; i < static_cast<int>(rule.most); ++i)
    {
        sockets += dice.roll() < SocketChance(rule, skill) ? 1 : 0;
    }
    return sockets;
}

// What skill mods looted things get: loot_mods, loot_mod_values and loot_settings.
class LootMods
{
public:
    std::vector<std::pair<std::string, uint32_t>> mods;     // with their weight
    std::map<int32_t, double> highest;                      // by loot level; between two of them it rises evenly
    double lucky = 0.05;            // how often the highest is `luckyTimes` as high
    double luckyTimes = 1.5;
    double most = 25;
    double two = 0.22, three = 0.08;    // how many attachments have two and three mods; the others have one

    // False: the database has none (migration 198).
    bool there() const
    {
        return !mods.empty() && !highest.empty();
    }

    // The usual highest value at a level.
    double usual(int32_t level) const
    {
        const auto above = highest.lower_bound(level);
        if (highest.empty() || above == highest.begin() || (above != highest.end() && above->first == level))
        {
            return highest.empty() ? 0 : above->second;
        }
        const auto below = std::prev(above);
        return above == highest.end() ? below->second
            : below->second + (above->second - below->second) * (level - below->first) / (above->first - below->first);
    }

    // The first one from half to the whole of the highest, the others from 1 up to the first. Each another mod, and none of
    // those in `without`.
    ModValues roll(int32_t level, int count, const std::vector<std::string>& without, LootDice& dice) const
    {
        ModValues rolled;
        const double times = dice.roll() < lucky ? luckyTimes : 1;
        int32_t top = std::max(static_cast<int32_t>(std::floor(std::min(usual(level) * times, most) + 1e-6)), 1);
        int32_t low = (top + 1) / 2;
        std::vector<std::pair<std::string, uint32_t>> left;
        std::copy_if(mods.begin(), mods.end(), std::back_inserter(left), [&without] (const auto& one) {
            return std::find(without.begin(), without.end(), one.first) == without.end();
        });
        for (int i = 0; i < count; ++i)
        {
            uint32_t total = 0;
            for (const auto& one : left)
            {
                total += one.second;
            }
            if (!total)
            {
                break;
            }
            uint32_t at = dice.below(total);
            size_t which = 0;
            while (at >= left[which].second)
            {
                at -= left[which++].second;
            }
            ModValue one;
            one.mod = left[which].first;
            one.value = low + static_cast<int32_t>(dice.below(static_cast<uint32_t>(top - low + 1)));
            left.erase(left.begin() + which);
            rolled.push_back(one);
            top = rolled.front().value;
            low = 1;
        }
        return rolled;
    }

    // How many an attachment has.
    int count(LootDice& dice) const
    {
        const double at = dice.roll();
        return at < three ? 3 : at < three + two ? 2 : 1;
    }
};

}  // namespace common

#endif  // SRC_COMMON_WORN_MODS_H_
