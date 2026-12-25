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

#ifndef SRC_COMMON_LOOT_RULES_H_
#define SRC_COMMON_LOOT_RULES_H_

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdint>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "Common/LootDice.h"
#include "Common/LootQuality.h"

namespace common {

// What the dead carry, as far as it needs nothing but numbers and texts (docs/LOOT.md,
// KNOWN_ISSUES #160). The numbers come from the loot tables of the database (LootLoader.h).
// ZoneServer rolls with this, and so does loot_odds, which counts what comes out.

// Who died. ----------------------------------------------------------------------------

struct LootCreature
{
    std::string name;			// its name key (mob/creature_names)
    std::string group;			// creature_social_group
    bool humanoid = false;		// creature_humanoid: fights with weapons
    int32_t level = 1;			// the loot level; 0: carries nothing at all
    int32_t creditLevel = 1;	// the level its credits go by
};

// The printed level, but for those who have one for the loot (creature_loot_level: the garrisons, which are
// printed as level 1) and another one for the credits (creature_credits_level). `own`, `credits`: -1 if it has none.
inline void SetLootLevels(LootCreature& creature, int32_t printed, int32_t own, int32_t credits)
{
    creature.level = own >= 0 ? own : std::max(printed, 1);
    creature.creditLevel = credits >= 0 ? credits : creature.level;
}

// Groups are spelt in two ways in the data ("Jinda Tribe", "Jinda tribe").
inline bool SameLootGroup(const std::string& one, const std::string& other)
{
    return one.size() == other.size() && std::equal(one.begin(), one.end(), other.begin(), [] (char a, char b) {
        return std::tolower(static_cast<unsigned char>(a)) == std::tolower(static_cast<unsigned char>(b));
    });
}

// A LIKE pattern ('%' any run, '_' one character) against a name.
inline bool LikeLootName(const char* pattern, const char* text)
{
    if (!*pattern)
    {
        return !*text;
    }
    if (*pattern == '%')
    {
        for (const char* t = text;; ++t)
        {
            if (LikeLootName(pattern + 1, t))
            {
                return true;
            }
            if (!*t)
            {
                return false;
            }
        }
    }
    return *text && (*pattern == '_' || *pattern == *text) && LikeLootName(pattern + 1, text + 1);
}

// match: "humanoid", or a LIKE pattern on the name. group: empty for all.
inline bool MatchesLoot(const std::string& match, const std::string& group, const LootCreature& creature)
{
    return (group.empty() || SameLootGroup(group, creature.group))
        && (match == "humanoid" ? creature.humanoid : LikeLootName(match.c_str(), creature.name.c_str()));
}

// The tables. --------------------------------------------------------------------------

struct LootItem
{
    uint32_t type = 0;
    uint32_t family = 0;
    uint32_t weight = 0;
};

// loot_rules: who drops from a pool besides the general roll.
struct LootRule
{
    std::string pool;
    std::string match;
    std::string group;
    int32_t levelFrom = 0;		// loot levels, both ends included
    int32_t levelTo = 65535;
    double chanceFirst = 0;		// 0 to 1
    double chanceMore = 0;		// for each one after it
    uint32_t most = 0;
    // of its weapons and armor, 0 to 1; below 0: as the band of the level says
    double exceptional = -1;
    double legendary = -1;
};

// loot_bands: what every humanoid may have, from a loot level up to the next band's. The quality counts for animals too.
struct LootBand
{
    int32_t levelFrom = 0;
    double chance = 0;			// of anything, 0 to 1
    double second = 0;			// of one more, if there is something
    std::vector<std::pair<std::string, uint32_t>> shares;	// which pool it comes from, by weight
    LootQualityChances quality;	// of weapons and armor, from its own rules too
};

// loot_group_pools: a group's own list for one of the pools of the general roll. The last row that fits counts.
struct LootGroupPool
{
    std::string match;
    std::string group;
    std::string instead;		// of this pool
    std::string pool;
    double share = 0;			// 0 to 1: how often; otherwise it comes from the general one
};

// loot_credits: who has any. The last row that fits counts, so what an owner adds goes before what was there.
struct LootCredits
{
    std::string match;
    std::string group;
    double factor = 1;
};

// loot_settings: the mean is the level times `low` up to `lowLevel`, times `high` from `highLevel` on, and rises evenly between
// them. Each body has between `least` and `most` times the mean.
struct CreditScale
{
    double lowLevel = 30, low = 5;
    double highLevel = 80, high = 10;
    double least = 0.4, most = 1.7;
};

inline double MeanCredits(const CreditScale& scale, int32_t level)
{
    double each = level <= scale.lowLevel ? scale.low : scale.high;
    if (level > scale.lowLevel && level < scale.highLevel)
    {
        each = scale.low + (scale.high - scale.low) * (level - scale.lowLevel) / (scale.highLevel - scale.lowLevel);
    }
    return std::max(level, 0) * each;
}

// The part of the mean that a body has. The range reaches further up than down; as many more are below the mean as it takes to
// make it the mean.
inline double CreditPart(const CreditScale& scale, LootDice& dice)
{
    if (!(scale.least < 1 && scale.most > 1))
    {
        return scale.least + (scale.most - scale.least) * dice.roll();
    }
    const bool below = dice.roll() * (scale.most - scale.least) < scale.most - 1;
    const double at = dice.roll();
    return below ? scale.least + (1 - scale.least) * at : 1 + (scale.most - 1) * at;
}

struct LootDrop
{
    std::string pool;
    LootItem item;
    LootQuality quality = LootQuality::Ordinary;
};

struct Loot
{
    int32_t credits = 0;
    std::vector<LootDrop> items;
};

class LootTables
{
public:
    // "Capped the max number of components that can be found off a single creature in loot at 10" (patch notes, 2003).
    static constexpr size_t kMostItems = 10;

    std::map<std::string, std::vector<LootItem>> pools;
    std::vector<LootRule> rules;
    std::vector<LootBand> bands;		// by level
    std::vector<LootGroupPool> groupPools;
    std::vector<LootCredits> credits;
    CreditScale scale;
    bool creditsByLevel = false;		// false: the database hasn't got loot_credits (migration 195)
    double creditsFactor = 1;
    double itemsFactor = 1;
    LootQualities qualities;
    std::map<uint32_t, LootStandard> standards;		// weapons, armor and clothes of the pools, by type

    // The band of a level; NULL: there is none.
    const LootBand* band(int32_t level) const
    {
        const LootBand* found = nullptr;
        for (const LootBand& one : bands)
        {
            if (one.levelFrom <= level)
            {
                found = &one;
            }
        }
        return found;
    }

    // Its own list for things of a general pool; NULL: it has none.
    const LootGroupPool* groupPool(const std::string& instead, const LootCreature& creature) const
    {
        const LootGroupPool* found = nullptr;
        for (const LootGroupPool& one : groupPools)
        {
            if (one.instead == instead && MatchesLoot(one.match, one.group, creature))
            {
                found = &one;
            }
        }
        return found;
    }

    // One thing of a pool, by weight; false if there is none.
    bool pick(const std::string& pool, LootDice& dice, LootItem& item) const
    {
        const auto items = pools.find(pool);
        uint32_t total = 0;
        if (items != pools.end())
        {
            for (const LootItem& one : items->second)
            {
                total += one.weight;
            }
        }
        if (!total)
        {
            return false;
        }
        uint32_t at = dice.below(total);
        for (const LootItem& one : items->second)
        {
            if (at < one.weight)
            {
                item = one;
                return true;
            }
            at -= one.weight;
        }
        return false;
    }

    double creditFactor(const LootCreature& creature) const
    {
        double factor = 0;
        for (const LootCredits& one : credits)
        {
            if (MatchesLoot(one.match, one.group, creature))
            {
                factor = one.factor;
            }
        }
        return creature.level ? factor * creditsFactor : 0;
    }

    // How often weapons and armor from the general roll, or from a rule, are better than ordinary.
    LootQualityChances qualityChances(const LootCreature& creature, const LootRule* rule = nullptr) const
    {
        const LootBand* by = band(creature.level);
        LootQualityChances chances = by ? by->quality : LootQualityChances();
        if (rule && rule->exceptional >= 0)
        {
            chances.exceptional = rule->exceptional;
        }
        if (rule && rule->legendary >= 0)
        {
            chances.legendary = rule->legendary;
        }
        return chances;
    }

    bool hasQuality(uint32_t type) const
    {
        const auto standard = standards.find(type);
        return qualities.there() && standard != standards.end() && LootQualities::hasQuality(standard->second);
    }

    // What makes this one different from others of its kind.
    RolledLoot rollQuality(const LootDrop& drop, LootDice& dice) const
    {
        const auto standard = standards.find(drop.item.type);
        return qualities.there() && standard != standards.end() ? qualities.roll(standard->second, drop.quality, dice) : RolledLoot();
    }

    Loot roll(const LootCreature& creature, LootDice& dice) const
    {
        Loot loot;
        if (!creditsByLevel)
        {
            // as before migration 195: everybody the same, animals too
            loot.credits = 10 + static_cast<int32_t>(dice.below(25));
        }
        else
        {
            const double mean = MeanCredits(scale, creature.creditLevel) * creditFactor(creature);
            loot.credits = mean > 0 ? std::max(static_cast<int32_t>(std::lround(mean * CreditPart(scale, dice))), 1) : 0;
        }
        if (!creature.level)
        {
            return loot;
        }
        const LootBand* general = creature.humanoid ? band(creature.level) : nullptr;
        if (general && dice.roll() < general->chance * itemsFactor)
        {
            const LootQualityChances quality = qualityChances(creature);
            _add(loot, _general(*general, creature, dice), quality, dice);
            if (dice.roll() < general->second)
            {
                _add(loot, _general(*general, creature, dice), quality, dice);
            }
        }
        for (const LootRule& rule : rules)
        {
            if (creature.level < rule.levelFrom || creature.level > rule.levelTo || !MatchesLoot(rule.match, rule.group, creature))
            {
                continue;
            }
            double chance = rule.chanceFirst * itemsFactor;
            for (uint32_t n = 0; n < rule.most && loot.items.size() < kMostItems && dice.roll() < chance; ++n)
            {
                _add(loot, rule.pool, qualityChances(creature, &rule), dice);
                chance = rule.chanceMore;
            }
        }
        return loot;
    }

private:
    static std::string _share(const LootBand& band, LootDice& dice)
    {
        uint32_t total = 0;
        for (const auto& share : band.shares)
        {
            total += share.second;
        }
        uint32_t at = dice.below(total);
        for (const auto& share : band.shares)
        {
            if (at < share.second)
            {
                return share.first;
            }
            at -= share.second;
        }
        return std::string();
    }

    // The pool of a thing from the general roll.
    std::string _general(const LootBand& band, const LootCreature& creature, LootDice& dice) const
    {
        const std::string pool = _share(band, dice);
        const LootGroupPool* own = groupPool(pool, creature);
        return own && dice.roll() < own->share ? own->pool : pool;
    }

    void _add(Loot& loot, const std::string& pool, const LootQualityChances& quality, LootDice& dice) const
    {
        LootDrop drop;
        drop.pool = pool;
        if (pick(pool, dice, drop.item))
        {
            drop.quality = hasQuality(drop.item.type) ? qualities.pick(quality, dice) : LootQuality::Ordinary;
            loot.items.push_back(drop);
        }
    }
};

// Sharing. -----------------------------------------------------------------------------

struct CreditShares
{
    int32_t each;		// for every other member
    int32_t looter;		// what is left: his own share, and the odd ones
};

// others: how many share with him. Too few for all: he keeps them.
inline CreditShares ShareCredits(int32_t credits, size_t others)
{
    const int32_t each = static_cast<int32_t>(credits / static_cast<int64_t>(others + 1));
    return CreditShares{each, static_cast<int32_t>(credits - static_cast<int64_t>(each) * static_cast<int64_t>(others))};
}

}  // namespace common

#endif  // SRC_COMMON_LOOT_RULES_H_
