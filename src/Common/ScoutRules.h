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

#ifndef SRC_COMMON_SCOUT_RULES_H_
#define SRC_COMMON_SCOUT_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <string>

namespace common {

// The rules of scouts and rangers that need nothing but numbers (docs/SCOUT.md). The numbers
// are in the table scout_settings; without it nothing of this is done.
class ScoutSettings
{
public:
    void set(const std::string& name, double value)
    {
        values_[name] = value;
    }
    bool empty() const
    {
        return values_.empty();
    }
    // 0: there is no such setting
    double operator[](const char* name) const
    {
        const auto value = values_.find(name);
        return value != values_.end() ? value->second : 0;
    }

private:
    std::map<std::string, double> values_;
};

// Hidden from creatures (/maskscent) or from creatures and people (/conceal). --------------

struct HideLook
{
    bool    camouflage = false;
    bool    byOther = false;        // a ranger concealed him
    double  skill = 0;              // mask_scent; camouflage of the ranger
    int     level = 0;              // of who might notice him
    double  metres = 0;             // between the two
    bool    prone = false;
    bool    kneeling = false;
    bool    runs = false;           // or rides
};

// In percent: that he isn't noticed.
inline double HideChance(const ScoutSettings& rules, const HideLook& look)
{
    if (look.level > rules["hide_level_max"])
    {
        return 0;
    }
    double chance = rules["hide_base"] + look.skill - look.level;
    chance += look.camouflage ? rules["conceal_bonus"] : 0;
    chance -= look.byOther ? rules["conceal_other"] : 0;
    chance += look.prone ? rules["hide_prone"] : look.kneeling ? rules["hide_kneeling"] : look.runs ? -rules["hide_running"] : 0;
    const double range = rules["hide_range"];
    chance -= range > 0 ? rules["hide_near"] * std::max(1 - look.metres / range, 0.0) : 0;
    return std::min(std::max(chance, 0.0), rules[look.camouflage ? "conceal_most" : "hide_most"]);
}

// How long it lasts if nobody notices him, in seconds.
inline double HideSeconds(const ScoutSettings& rules, bool camouflage, double skill)
{
    return camouflage ? rules["conceal_seconds"] + skill * rules["conceal_seconds_point"] : skill * rules["mask_seconds_point"];
}

// Until he can hide again after he was noticed, in seconds.
inline double HideWait(const ScoutSettings& rules, double skill)
{
    return std::max(rules["hide_wait"] - skill * rules["hide_wait_point"], rules["hide_wait_least"]);
}

inline int HideExperience(const ScoutSettings& rules, bool camouflage, int level)
{
    return static_cast<int>(level * rules[camouflage ? "conceal_experience" : "mask_experience"]);
}

// Area track. ------------------------------------------------------------------------------

// The client writes its own directions this way: north is where z grows, east where x does.
inline const char* CompassDirection(double x, double z)
{
    static const char* const kNames[] = {"north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest"};
    const double turn = std::atan2(x, z) / 3.14159265358979323846 * 4;
    return kNames[(static_cast<int>(std::lround(turn)) + 8) % 8];
}

// "a flesh eating chuba" of "flesh_eating_chuba": most creatures' names are their key.
inline std::string NameFromKey(const std::string& key)
{
    std::string name = key;
    std::replace(name.begin(), name.end(), '_', ' ');
    return name.empty() ? name : (std::string("aeiou").find(name[0]) != std::string::npos ? "an " : "a ") + name;
}

// Traps. -----------------------------------------------------------------------------------

// What a trap does to the animal it is thrown at, or to all around it (the table trap_types).
struct TrapType
{
    int                 trapping = 0;       // the skill it needs
    std::string         state;              // "stun", "blind" and "dizzy", with a comma between two
    std::string         weakens;            // the text over its head: "melee_def_1"
    int                 meleeDefense = 0;   // points it loses
    int                 rangedDefense = 0;
    int                 stateDefense = 0;
    int                 slows = 0;          // percent; 100: it can't move
    int                 damage[3] = {};     // health, action, mind; never fatal
    double              seconds = 0;
    double              radius = 0;         // metres around the target; 0: only this one
    std::string         effect;             // the client's effect
    std::string         text;               // what the thrower is told ("trap_webber_effect")
};

// In percent: that it works. Those above the skill's reach never fall for one.
inline double TrapChance(const ScoutSettings& rules, double skill, int level)
{
    const double below = rules["trap_level"] + skill - level;
    return below < 0 ? 0 : std::min(rules["trap_chance"] + below * rules["trap_chance_level"], rules["trap_most"]);
}

// Whom a trap holds breaks free after any time up to the longest, the sooner the better it withstands.
// roll: 0 to 1.
inline double TrapHolds(const ScoutSettings& rules, const TrapType& trap, double chance, double roll)
{
    const double most = rules["trap_most"];
    return most > 0 ? std::max(trap.seconds * roll * chance / most, 1.0) : 1;
}

// "Traps cannot kill": a point is left.
inline int TrapDamage(int damage, int left)
{
    return std::max(std::min(damage, left - 1), 0);
}

// Camps. -----------------------------------------------------------------------------------

// Every camp_tick seconds: points for each visitor there, the owner is one. Better camps are a
// little faster.
inline double CampExperience(const ScoutSettings& rules, double rating, size_t visitors)
{
    return visitors * rules["camp_visitor"] * (1 + std::max(rating - rules["camp_basic_rating"], 0.0) * rules["camp_faster"]);
}

// For how long the owner may be away who had been there for `stayed`, both in ms.
inline uint64_t CampMayBeAway(const ScoutSettings& rules, uint64_t stayed)
{
    return std::min(stayed, static_cast<uint64_t>(rules["camp_away"] * 1000));
}

// What a creature is worth to a scout who harvests or traps it. ------------------------------

// Up to level 57 what players measured, in a straight line from one level to the next; above it
// the curve through these points, which reaches the most at about level 90.
inline int CreatureExperience(const ScoutSettings& rules, int level)
{
    static const struct { int level; int points; } kMeasured[] = {
        {1, 7}, {2, 16}, {3, 23}, {4, 27}, {5, 34}, {6, 42}, {7, 50}, {8, 59}, {9, 69}, {10, 79}, {14, 125}, {15, 137}, {17, 164},
        {18, 178}, {20, 206}, {25, 285}, {30, 371}, {32, 408}, {36, 485}, {44, 652}, {53, 858}, {57, 956}
    };
    const size_t count = sizeof(kMeasured) / sizeof(kMeasured[0]);
    if (level <= kMeasured[0].level)
    {
        return level < 1 ? 0 : kMeasured[0].points;
    }
    for (size_t i = 1; i < count; ++i)
    {
        const auto& low = kMeasured[i - 1];
        const auto& high = kMeasured[i];
        if (level <= high.level)
        {
            return low.points + (high.points - low.points) * (level - low.level) / (high.level - low.level);
        }
    }
    const double points = 0.1504 * level * level + 8.586 * level - 21.9;
    return static_cast<int>(std::min(points, rules["creature_experience_most"]));
}

// Harvesting. ------------------------------------------------------------------------------

enum class BodyQuality { Scrawny, Medium, Fat };

struct HarvestPlace
{
    int     quantity = 0;       // of the creature's own table: what an average one has
    int     level = 0;
    double  skill = 0;          // creature_harvesting
    double  richness = 0;       // 0 to 1: how much of the resource there is at the place
    double  groupBonus = 0;     // percent
    bool    indoors = false;    // caves: always one unit
};

struct HarvestYield
{
    int         amount = 0;
    BodyQuality quality = BodyQuality::Medium;
};

// How good the bodies are at a place, in percent of what a creature of this level is worth.
inline HarvestYield HarvestOf(const ScoutSettings& rules, const HarvestPlace& place)
{
    const double percent = rules["harvest_least"] + (rules["harvest_best"] - rules["harvest_least"]) * std::min(std::max(place.richness, 0.0), 1.0);
    HarvestYield yield;
    yield.quality = percent < rules["harvest_scrawny"] ? BodyQuality::Scrawny : percent > rules["harvest_fat"] ? BodyQuality::Fat : BodyQuality::Medium;
    const double average = (rules["harvest_scrawny"] + rules["harvest_fat"]) / 2;
    // harvest_by_level: 0 by the creature's own quantity, 1 by its level, 2 what is more
    const double byQuantity = average > 0 ? place.quantity * percent / average : place.quantity;
    const double byLevel = CreatureExperience(rules, place.level) * percent / 100;
    const double base = rules["harvest_by_level"] <= 0 ? byQuantity : rules["harvest_by_level"] < 2 ? byLevel : std::max(byLevel, byQuantity);
    yield.amount = std::max(static_cast<int>(base * (100 + place.skill) / 100 * (100 + place.groupBonus) / 100 + 1e-6), 1);
    yield.amount = place.indoors ? 1 : yield.amount;
    return yield;
}

// Foraging. --------------------------------------------------------------------------------

// In percent. Half of it in and beside towns and structures.
inline double ForageChance(double skill, bool builtUp)
{
    const double chance = 100 * (std::sqrt(std::max(skill, 0.0)) / 20 + 0.15);
    return builtUp ? chance / 2 : chance;
}

// How many things one search finds. roll: 0 to 100.
inline int ForagedThings(const ScoutSettings& rules, double skill, bool richPlanet, double roll)
{
    const int most = skill >= rules["forage_three"] ? 3 : skill >= rules["forage_two"] ? 2 : 1;
    const double three = most > 2 ? rules[richPlanet ? "forage_three_rich" : "forage_three_poor"] : 0;
    const double two = most > 1 ? rules[richPlanet ? "forage_two_rich" : "forage_two_poor"] : 0;
    return roll < three ? 3 : roll < three + two ? 2 : 1;
}

}  // namespace common

#endif  // SRC_COMMON_SCOUT_RULES_H_
