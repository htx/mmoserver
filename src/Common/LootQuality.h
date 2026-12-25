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

#ifndef SRC_COMMON_LOOT_QUALITY_H_
#define SRC_COMMON_LOOT_QUALITY_H_

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "Common/LootDice.h"
#include "Common/WeaponLasting.h"

namespace common {

// How good a looted weapon or piece of armor is (docs/LOOT.md, "How good a thing is"; KNOWN_ISSUES #164). All numbers are in
// the database: loot_quality, loot_quality_values, loot_weapon_lasting and loot_settings.

enum class LootQuality : uint8_t { Ordinary, Better, Exceptional, Legendary };
const int kLootQualities = 4;

inline const std::vector<std::string>& LootQualityNames()
{
    static const std::vector<std::string> names{"ordinary", "better", "exceptional", "legendary"};
    return names;
}

struct LootRange
{
    double low = 0, high = 0;
    double at(double roll) const { return low + (high - low) * roll; }
};

// How likely each quality is, 0 to 1; what is left is ordinary.
struct LootQualityChances
{
    double better = 0, exceptional = 0, legendary = 0;
};

// What a weapon causes besides its damage, as its kind has it (loot_weapon_lasting).
struct LootWeaponLasting
{
    LastingKind kind = LastingKind::Poison;
    uint8_t bar = 0;
    int32_t strength = 0;
    int32_t seconds = 0;
    LootRange potency, uses;
};

// What a kind of thing is before anything is rolled.
struct LootStandard
{
    bool weapon = false;
    bool bag = false;                               // a backpack: skill mods "don't work" on those
    std::string name;                               // in plain English; empty: unknown, then the thing keeps the client's name
    AttributeList values;
    std::map<std::string, LootRange> encumbrance;   // of a crafted piece, by the attribute's name
    std::vector<LootWeaponLasting> lastings;

    const std::string& value(const std::string& key) const
    {
        static const std::string none;
        const auto found = std::find_if(values.begin(), values.end(), [&key] (const auto& one) { return one.first == key; });
        return found == values.end() ? none : found->second;
    }
};

struct RolledLoot
{
    LootQuality quality = LootQuality::Ordinary;
    std::string name;               // its own name; empty: that of its kind
    AttributeList values;           // what differs from the standard, and what is new
    std::string condition;          // "612/750"; empty: whole
    uint32_t whole = 0, damage = 0; // the same in numbers
};

// One row of loot_quality.
struct LootQualityRow
{
    bool there = false;
    bool enabled = false;
    std::string suffix;             // "(Exceptional)"
    std::string color;              // of the name, "ffff00"; empty: the client's
    double lasting = 0;             // how many of the weapons cause damage over time, 0 to 1
    std::map<std::string, LootRange> values;    // "weapon.power"

    const LootRange* range(const std::string& what) const
    {
        const auto found = values.find(what);
        return found == values.end() ? nullptr : &found->second;
    }
};

class LootQualities
{
public:
    std::array<LootQualityRow, kLootQualities> rows;
    double armorMost = 60;          // percent
    double weaponWhole = 750;       // condition
    double otherWhole = 100;
    double mindShare = 0.05;        // how many of those that cause damage over time go at the mind
    double mindStrength = 0.5;      // and how strong they are, of the others
    std::array<double, kLastingKinds> intervals{{20, 10, 10, 40}};    // seconds between two ticks, as in the scripts

    // False: the database has no qualities (migration 197), everything is as its kind.
    bool there() const
    {
        return rows[0].there;
    }

    // How many skill mods a thing of this quality has. Without rows for it: none (migration 198).
    int modCount(LootQuality quality, LootDice& dice) const
    {
        const LootQualityRow& row = rows[static_cast<size_t>(quality)];
        const LootRange* chance = row.range("all.mod_chance");
        const LootRange* mods = row.range("all.mods");
        if (!row.enabled || !chance || !mods || dice.roll() >= chance->high / 100)
        {
            return 0;
        }
        const int low = static_cast<int>(mods->low);
        return low + static_cast<int>(dice.below(static_cast<uint32_t>(static_cast<int>(mods->high) - low + 1)));
    }

    // Whether there is anything to roll on it: a weapon with damage, or something that protects.
    static bool hasQuality(const LootStandard& standard)
    {
        return standard.weapon ? _number(standard.value(kLeast)) > 0 && _number(standard.value(kMost)) > 0
            : std::any_of(standard.values.begin(), standard.values.end(), [] (const auto& one) { return _protects(one.first) && _number(one.second) > 0; });
    }

    // One that is switched off is an ordinary one.
    LootQuality pick(const LootQualityChances& chances, LootDice& dice) const
    {
        const double at = dice.roll();
        const double legendary = _on(LootQuality::Legendary) ? chances.legendary : 0;
        const double exceptional = legendary + (_on(LootQuality::Exceptional) ? chances.exceptional : 0);
        const double better = exceptional + (_on(LootQuality::Better) ? chances.better : 0);
        return at < legendary ? LootQuality::Legendary : at < exceptional ? LootQuality::Exceptional
            : at < better ? LootQuality::Better : LootQuality::Ordinary;
    }

    RolledLoot roll(const LootStandard& standard, LootQuality quality, LootDice& dice) const
    {
        RolledLoot rolled;
        rolled.quality = quality;
        const LootQualityRow& row = rows[static_cast<size_t>(quality)];
        if (row.enabled)
        {
            if (standard.weapon)
            {
                _weapon(standard, row, dice, rolled);
            }
            else
            {
                _armor(standard, row, dice, rolled);
            }
            _condition(standard, row, dice, rolled);
        }
        if (standard.weapon && there())
        {
            _lastings(standard, row, dice, rolled);
        }
        if (quality != LootQuality::Ordinary && !standard.name.empty())
        {
            rolled.name = (row.color.empty() ? "" : "\\#" + row.color) + standard.name + (row.suffix.empty() ? "" : " " + row.suffix);
        }
        return rolled;
    }

private:
    static constexpr const char* kLeast = "cat_wpn_damage.wpn_damage_min";
    static constexpr const char* kMost = "cat_wpn_damage.wpn_damage_max";
    static constexpr const char* kSeconds = "wpn_attack_speed";

    bool _on(LootQuality quality) const
    {
        return rows[static_cast<size_t>(quality)].enabled;
    }

    // "-", "" and "None" are 0.
    static double _number(const std::string& value)
    {
        return std::atof(value.c_str());
    }

    static bool _protects(const std::string& key)
    {
        return _usual(key) || key.compare(0, 29, "cat_armor_special_protection.") == 0;
    }
    static bool _usual(const std::string& key)
    {
        return key.compare(0, 24, "cat_armor_effectiveness.") == 0;
    }

    // At most two decimals, at least one: "4.13", "3.5", "1.0".
    static std::string _seconds(double hundredths)
    {
        char text[32];
        std::snprintf(text, sizeof(text), "%.2f", hundredths / 100);
        std::string value = text;
        return value.back() == '0' ? value.substr(0, value.size() - 1) : value;
    }

    // Either "damage" and "seconds", each of the standard's; or "power", the damage per second, and "seconds". Of the power
    // the lower of two rolls: "more likely just slightly better then normal" (Nightsister guide, March 2005). The damage follows
    // from power and seconds; it isn't more than the power for a slower one either, because with a master's speed all come
    // down to a second, and only the damage counts. Nothing sooner than a second (combat rules, MinDelay).
    // Damage is rounded down and the seconds up, so no rounding reaches over the range.
    static void _weapon(const LootStandard& standard, const LootQualityRow& row, LootDice& dice, RolledLoot& rolled)
    {
        const double least = _number(standard.value(kLeast)), most = _number(standard.value(kMost)), usual = _number(standard.value(kSeconds));
        if (least <= 0 || most <= 0)
        {
            return;
        }
        double slower = 1;
        const LootRange* range = row.range("weapon.seconds");
        if (range && usual > 0)
        {
            const double hundredths = std::max(std::ceil(usual * range->at(dice.roll()) - 1e-6), 100.0);
            rolled.values.emplace_back(kSeconds, _seconds(hundredths));
            slower = hundredths / 100 / usual;
        }
        double damage = 1;
        if ((range = row.range("weapon.power")))
        {
            const double first = dice.roll();
            damage = range->at(std::min(first, dice.roll())) / 100 * std::min(slower, 1.0);
        }
        else if ((range = row.range("weapon.damage")))
        {
            damage = range->at(dice.roll()) / 100;
        }
        const double low = std::max(std::floor(std::min(least, most) * damage + 1e-6), 1.0);
        rolled.values.emplace_back(kLeast, std::to_string(static_cast<int32_t>(low)));
        rolled.values.emplace_back(kMost, std::to_string(static_cast<int32_t>(std::max(std::floor(std::max(least, most) * damage + 1e-6), low))));
    }

    // Either "share", of the standard's, or "protection", what its effectiveness is; a special protection is as much above that
    // as the standard's. One decimal, at most `armorMost`. What it is vulnerable to stays.
    // "encumbrance": where it is between the lightest crafted piece (0) and the heaviest (100).
    void _armor(const LootStandard& standard, const LootQualityRow& row, LootDice& dice, RolledLoot& rolled) const
    {
        double usual = 0;
        for (const auto& one : standard.values)
        {
            usual = std::max(usual, _usual(one.first) ? _number(one.second) : 0.0);
        }
        double share = 1, more = 0;
        if (const LootRange* range = row.range("armor.protection"))
        {
            const double first = dice.roll();
            more = std::max(range->at(std::min(first, dice.roll())) - usual, 0.0);
        }
        else if (const LootRange* part = row.range("armor.share"))
        {
            share = part->at(dice.roll()) / 100;
        }
        for (const auto& one : standard.values)
        {
            const double value = _number(one.second);
            if (_protects(one.first) && value > 0)
            {
                char text[32];
                std::snprintf(text, sizeof(text), "%.1f%%", std::max(std::floor(std::min(value * share + more, std::max(armorMost, 0.0)) * 10 + 1e-6) / 10, 0.1));
                rolled.values.emplace_back(one.first, text);
            }
        }
        if (const LootRange* range = row.range("armor.encumbrance"))
        {
            const double heavy = range->at(dice.roll()) / 100;
            for (const auto& one : standard.encumbrance)
            {
                if (standard.value(one.first) == "-")
                {
                    rolled.values.emplace_back(one.first, std::to_string(std::max(std::lround(one.second.at(heavy)), 1l)));
                }
            }
        }
    }

    // How worn it is, in percent of the whole; at least a point is left.
    void _condition(const LootStandard& standard, const LootQualityRow& row, LootDice& dice, RolledLoot& rolled) const
    {
        const LootRange* range = row.range("all.condition");
        if (!range)
        {
            return;
        }
        rolled.whole = static_cast<uint32_t>(std::max(standard.weapon ? weaponWhole : otherWhole, 1.0));
        const double left = std::min(std::max(std::floor(rolled.whole * range->at(dice.roll()) / 100), 1.0), static_cast<double>(rolled.whole));
        rolled.damage = rolled.whole - static_cast<uint32_t>(left);
        rolled.condition = std::to_string(rolled.whole - rolled.damage) + "/" + std::to_string(rolled.whole);
        rolled.values.emplace_back("condition", rolled.condition);
    }

    // Its kind's own, and what the quality adds: always of another kind, "a second of a different kind" (swganh wiki).
    void _lastings(const LootStandard& standard, const LootQualityRow& row, LootDice& dice, RolledLoot& rolled) const
    {
        int place = 0;
        std::array<bool, kLastingKinds> has{};
        for (const LootWeaponLasting& own : standard.lastings)
        {
            if (place < kWeaponLastings - 1 && !has[static_cast<size_t>(own.kind)])
            {
                WeaponLasting lasting;
                lasting.kind = own.kind;
                lasting.bar = own.bar;
                lasting.strength = own.strength;
                lasting.seconds = own.seconds;
                lasting.potency = _whole(own.potency.at(dice.roll()));
                lasting.uses = std::max(_whole(own.uses.at(dice.roll())), 1);
                has[static_cast<size_t>(own.kind)] = true;
                WriteWeaponLasting(place++, lasting, rolled.values);
            }
        }
        if (row.enabled && dice.roll() < row.lasting)
        {
            WeaponLasting lasting;
            if (_rollLasting(row, has, dice, lasting))
            {
                WriteWeaponLasting(place, lasting, rolled.values);
            }
        }
    }

    // The kinds by their "weight". Then the strength of a tick, and how long: at most so long that all ticks together
    // do no more than "total".
    bool _rollLasting(const LootQualityRow& row, const std::array<bool, kLastingKinds>& has, LootDice& dice, WeaponLasting& lasting) const
    {
        std::array<double, kLastingKinds> weights{};
        double all = 0;
        for (size_t i = 0; i < weights.size(); ++i)
        {
            const LootRange* weight = row.range(_what(i, "weight"));
            weights[i] = weight && !has[i] && row.range(_what(i, "strength")) ? weight->high : 0;
            all += weights[i];
        }
        double at = dice.roll() * all;
        size_t kind = 0;
        while (kind < weights.size() && at >= weights[kind])
        {
            at -= weights[kind++];
        }
        if (kind >= weights.size())
        {
            return false;
        }
        const auto rolled = [&] (const char* value, double otherwise) {
            const LootRange* range = row.range(_what(kind, value));
            const double roll = dice.roll();
            return range ? range->at(roll) : otherwise;
        };
        const double pool = dice.roll();
        const bool mind = pool < mindShare;
        const double part = mind ? mindStrength : 1;
        lasting.kind = static_cast<LastingKind>(kind);
        lasting.bar = mind ? 6 : pool < mindShare + (1 - mindShare) / 2 ? 0 : 3;
        lasting.strength = std::max(static_cast<int32_t>(rolled("strength", 0) * part), 1);
        const double interval = std::max(intervals[kind], 1.0);
        double ticks = std::floor(rolled("seconds", interval) / interval);
        ticks = std::min(ticks, std::floor(rolled("total", 1e9) * part / lasting.strength + 1e-6));
        lasting.seconds = static_cast<int32_t>(std::max(ticks, 1.0) * interval);
        lasting.potency = _whole(rolled("potency", 100));
        lasting.uses = std::max(_whole(rolled("uses", 1)), 1);
        return true;
    }

    static int32_t _whole(double value)
    {
        return static_cast<int32_t>(std::lround(value));
    }

    // "poison.strength"
    static std::string _what(size_t kind, const char* value)
    {
        std::string name = LastingKindNames()[kind];
        name[0] = static_cast<char>(name[0] - 'A' + 'a');
        return name + "." + value;
    }
};

}  // namespace common

#endif  // SRC_COMMON_LOOT_QUALITY_H_
