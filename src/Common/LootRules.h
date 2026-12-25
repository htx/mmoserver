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
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "Common/LootDice.h"
#include "Common/LootQuality.h"
#include "Common/WornMods.h"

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
    // of its weapons, armor and clothes, 0 to 1; below 0: as the band of the level says
    double exceptional = -1;
    double legendary = -1;
    int mods = 0;				// so many skill mods at least on each weapon, piece of armor and of clothes
};

// loot_bands: what every humanoid may have, from a loot level up to the next band's. The quality counts for animals too.
struct LootBand
{
    int32_t levelFrom = 0;
    double chance = 0;			// of anything, 0 to 1
    double second = 0;			// of one more, if there is something
    std::vector<std::pair<std::string, uint32_t>> shares;	// which pool it comes from, by weight
    LootQualityChances quality;	// of weapons, armor and clothes, from its own rules too
    double attachment = 0;		// of an attachment besides, 0 to 1; for humanoids, see LootAttachments
};

// loot_attachments: who has attachments, and how many times as often as loot_bands says. The last row that fits counts.
struct LootAttachments
{
    std::string match;
    std::string group;
    double factor = 1;
};

// loot_group_pools: a group's own list for one of the pools of the general roll or of loot_rules. The last row that fits counts.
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
    int32_t level = 0;			// of whoever had it: how high skill mods can be
    int mods = 0;				// how many skill mods it gets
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
    // The pool of the general roll for attachments.
    static constexpr const char* kAttachments = "attachments";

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
    LootMods mods;
    std::vector<LootAttachments> attachments;
    std::set<uint32_t> attachmentTypes;		// what is one (attachment_fits)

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

    // Its own list for things of a pool; NULL: it has none.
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

    // How often it has an attachment besides everything else.
    double attachmentChance(const LootCreature& creature) const
    {
        const LootBand* by = band(creature.level);
        double factor = 0;
        for (const LootAttachments& one : attachments)
        {
            if (MatchesLoot(one.match, one.group, creature))
            {
                factor = one.factor;
            }
        }
        return creature.level && by && mods.there() && pools.count(kAttachments) ? std::min(by->attachment * factor * itemsFactor, 1.0) : 0;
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

    // Whether looted ones can have skill mods: weapons, armor, clothes and jewelry.
    bool canHaveMods(uint32_t type) const
    {
        const auto standard = standards.find(type);
        return mods.there() && qualities.there() && standard != standards.end() && !standard->second.bag;
    }

    // What makes this one different from others of its kind.
    RolledLoot rollQuality(const LootDrop& drop, LootDice& dice) const
    {
        const auto standard = standards.find(drop.item.type);
        const bool known = standard != standards.end();
        RolledLoot rolled = qualities.there() && known ? qualities.roll(standard->second, drop.quality, dice) : RolledLoot();
        if (drop.mods > 0)
        {
            // Its kind's own mods come before them, damage over time after: each heading once.
            std::vector<std::string> own;
            for (size_t i = 0; known && i < standard->second.values.size(); ++i)
            {
                own.push_back(ModOfLine(standard->second.values[i].first));
            }
            auto at = std::find_if(rolled.values.begin(), rolled.values.end(), [] (const auto& one) { return one.first.compare(0, 11, "cat_wpn_dot") == 0; });
            for (const ModValue& one : mods.roll(drop.level, drop.mods, own, dice))
            {
                at = std::next(rolled.values.insert(at, std::make_pair(kModLine + one.mod, std::to_string(one.value))));
            }
        }
        return rolled;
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
            _add(loot, creature, _general(*general, creature, dice), quality, 0, dice);
            if (dice.roll() < general->second)
            {
                _add(loot, creature, _general(*general, creature, dice), quality, 0, dice);
            }
        }
        const double attachment = attachmentChance(creature);
        if (attachment > 0 && dice.roll() < attachment)
        {
            _add(loot, creature, kAttachments, LootQualityChances(), 0, dice);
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
                _add(loot, creature, _own(rule.pool, creature, dice), qualityChances(creature, &rule), rule.mods, dice);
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
        return _own(_share(band, dice), creature, dice);
    }

    // The pool, or its own list instead of it.
    std::string _own(const std::string& pool, const LootCreature& creature, LootDice& dice) const
    {
        const LootGroupPool* own = groupPool(pool, creature);
        return own && dice.roll() < own->share ? own->pool : pool;
    }

    // `leastMods`: a rule of its own gives each thing so many skill mods.
    void _add(Loot& loot, const LootCreature& creature, const std::string& pool, const LootQualityChances& quality, int leastMods, LootDice& dice) const
    {
        LootDrop drop;
        drop.pool = pool;
        drop.level = creature.level;
        if (!pick(pool, dice, drop.item) || (attachmentTypes.count(drop.item.type) && !mods.there()))
        {
            return;
        }
        const bool own = hasQuality(drop.item.type), modded = canHaveMods(drop.item.type);
        drop.quality = own || modded ? qualities.pick(quality, dice) : LootQuality::Ordinary;
        if (modded)
        {
            drop.mods = std::max(qualities.modCount(drop.quality, dice), leastMods);
            if (leastMods && drop.quality == LootQuality::Ordinary && qualities.rows[static_cast<size_t>(LootQuality::Better)].enabled)
            {
                drop.quality = LootQuality::Better;
            }
        }
        // Clothes have nothing but their mods: without any they are like others.
        if (!own && !drop.mods)
        {
            drop.quality = LootQuality::Ordinary;
        }
        if (attachmentTypes.count(drop.item.type))
        {
            drop.mods = mods.count(dice);
        }
        loot.items.push_back(drop);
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
