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

#ifndef ANH_SCRIPTENGINE_COMBATRULES_H
#define ANH_SCRIPTENGINE_COMBATRULES_H

#include <map>
#include <string>
#include <vector>

#include "Common/LastingRules.h"

// The combat rules (data/script/combat/rules.cs): what an attack does. The
// zone fills a CombatAttack from its objects, the rules work out the outcome.
// They are called directly, not started like other scripts. When there are
// none, or they fail, the answer says so (false, or !ok).

class DotNetScripts;

// A piece of armour, worn or a creature's own. Damage types it is vulnerable to
// are not in it.
struct CombatArmor
{
    CombatArmor() : rating(0) {}

    int                             rating;         // 0-3
    std::map<std::string, float>    effectiveness;  // damage type -> %
};

struct CombatSide
{
    CombatSide() : kind("creature"), posture("standing"), level(0), speed(0), strength(0), quickness(0), focus(0)
        , meleeMitigation(0), rangedMitigation(0), armorRating(0), toHit(-1.0f) {}

    std::string                     kind;       // "player", "creature", "object"
    bool                            humanoid = false;   // a creature that is a person
    std::string                     posture;    // "standing", "kneeling", "prone", "knocked_down", "other"
    int                             level;
    float                           speed;      // metres a second; players only
    std::string                     weapon;     // the group and the skill (CombatWeapon) of what it holds
    std::string                     weaponSkill;
    float                           strength;
    float                           quickness;
    float                           focus;
    int                             meleeMitigation;    // the level learned, 0-3
    int                             rangedMitigation;
    std::map<std::string, int>      skillMods;
    int                             armorRating; // 0-3
    std::map<std::string, float>    armor;      // damage type -> effectiveness %
    // The armour worn, by the body part it covers ("head", "chest",
    // "left_bicep"...); players only.
    std::map<std::string, CombatArmor> armorPieces;
    float                           toHit;      // creature to-hit %, < 0 if unknown
    std::vector<std::string>        states;     // "intimidated", "stunned", ...
    // "berserk", "center_of_being", "tumbling" -> strength; "aiming" -> times aimed; food:
    // "dodge_attack_eff", "mitigate_damage_eff"..., and the part of a skill mod that is from it
    std::map<std::string, float>    buffs;
};

struct CombatWeapon
{
    CombatWeapon()
        : group("unarmed"), damageType("kinetic"), minDamage(1), maxDamage(1), speed(0)
        , zeroMod(0), midMod(0), maxMod(0), midRange(0), maxRange(0), armorPiercing(0)
        , healthCost(0), actionCost(0), mindCost(0), woundChance(0) {}

    std::string group;          // "pistol", "carbine", "rifle", "unarmed", ...
    // What its skill mods begin with ("heavy_acid_beam", "onehandlightsaber")
    // where it has a skill of its own; empty: its group's.
    std::string skill;
    std::string damageType;     // "energy", "kinetic", ...
    float       minDamage;
    float       maxDamage;      // both 0 if unknown
    float       speed;          // seconds per attack, 0 if unknown
    float       zeroMod;
    float       midMod;
    float       maxMod;
    float       midRange;       // metres, 0 if unknown
    float       maxRange;       // metres, 0 if unknown
    int         armorPiercing;  // 0-3
    float       healthCost;     // the weapon's attack costs, for specials
    float       actionCost;
    float       mindCost;
    float       woundChance;    // % chance a hit wounds, 0 if unknown
    bool        certified = true;   // whether its wielder has learned its use
};

// An effect a special can apply: its chance (%) and duration (seconds).
struct CombatEffect
{
    CombatEffect() : chance(0), duration(0) {}
    CombatEffect(float c, float d) : chance(c), duration(d) {}

    float chance;
    float duration;
};

// A creature's special attack.
struct CreatureSpecial
{
    int                 which = 0;      // of its own, from 0
    std::string         name;           // the effect it tries ("stun"); empty: it leaves a poison or a disease
    CombatEffect        effect;

    common::LastingKind kind = common::LastingKind::Poison;
    std::string         pool;           // empty: the one it hits
    int32_t             strength = 0;   // of a tick
    float               seconds = 0;
    float               interval = 0;
    int32_t             potency = 0;
    bool                addsUp = false; // with the same of other creatures
};

struct CombatAttack
{
    CombatAttack()
        : distance(0), damageMultiplier(1), delayMultiplier(1), parts(1), special(false), accuracyBonus(0)
        , healthCostMultiplier(0), actionCostMultiplier(0), mindCostMultiplier(0)
        , healthCost(0), actionCost(0), mindCost(0) {}

    CombatSide      attacker;
    CombatSide      defender;
    CombatWeapon    weapon;
    float           distance;   // metres, less what bodies larger than a person's reach
    float           damageMultiplier;
    float           delayMultiplier;
    std::vector<std::string> pools; // none for the default attack
    int             parts;      // of the body, over which the damage is split
    bool            special;    // a special move, not the default attack
    float           accuracyBonus;
    float           healthCostMultiplier;
    float           actionCostMultiplier;
    float           mindCostMultiplier;
    float           healthCost; // what the move costs by itself, whatever the weapon
    float           actionCost;
    float           mindCost;
    std::map<std::string, CombatEffect> effects;    // "knockdown", "stun"...
    // The special's bleeding and fire: how much of the hit each tick does (%, 0:
    // none), for how many seconds, and into how many wounds the bleeding is split.
    float           bleedPercent = 0;
    float           bleedDuration = 0;
    int             bleedParts = 1;
    float           firePercent = 0;
    float           fireDuration = 0;
};

// What one body part took: the damage to each pool, and what the armour there
// kept out (less than 0 if the weapon is rated above it and does more).
struct CombatBodyHit
{
    std::string part;           // "head", "chest", "left_bicep"...
    int         health;
    int         action;
    int         mind;
    int         absorbed;
};

// Bleeding or fire on one pool. Each tick wounds as well: bleeding one of the pool's
// other two stats, fire the pool.
struct CombatLasting
{
    bool        fire;
    std::string pool;       // "health", "action", "mind"
    int         damage;     // of a tick
    float       interval;   // seconds between two
    int         ticks;
    float       wound;      // of a tick; fractions add up
    float       fatigue;    // battle fatigue, likewise
    float       woundsGrow; // % more wounds for each point of battle fatigue the target has
};

struct CombatOutcome
{
    CombatOutcome() : ok(false), hit(false), chance(0), averted(0), damage(0), pool("health"), delay(2.0f), fatigue(0) {}

    bool        ok;         // false if the script failed; the rest are defaults then
    bool        hit;
    float       chance;     // %
    // "block", "dodge" or "counterattack" for a hit that was; after the last two
    // there is no damage and no wounds, but effects, bleeding and fire may have landed.
    std::string defense;
    int         averted;    // what a dodged or countered hit would have done, for the log
    int         mitigated = 0;  // what food kept out of it
    int         damage;     // after the armour
    std::string pool;       // "health", "action", "mind": the one that takes the most
    float       delay;      // seconds to the next attack
    std::vector<std::pair<std::string, int> > wounds;   // pool, points
    float       fatigue;    // battle fatigue the defender gains with each wound (fractions add up)
    std::vector<CombatLasting>  lasting;
    bool        lastingResisted = false;    // the special's bleeding or fire didn't take hold
    // The effects that landed: name ("knockdown", "stun"...), seconds.
    std::vector<std::pair<std::string, float> > effects;
    // The effects that were resisted.
    std::vector<std::string>    resisted;
    // The damage by body parts; none: all of it to the one pool.
    std::vector<CombatBodyHit>  bodyHits;
};

// What killed a player, in the order of DeathCause in src/Scripting/Combat.cs.
enum class DeathCause { Ordinary, Faction, Duel };

// What a clone costs: wounds of health, action and mind each, battle fatigue, and how
// many percent of their whole condition his things lose.
struct CloneCost
{
    int     wounds = 0;
    int     battleFatigue = 0;
    double  wear = 0;
    double  insuredWear = 0;
    bool    staysInsured = true;
};

class CombatRules
{
public:
    CombatRules() : mScripts(nullptr) {}

    void            use(const DotNetScripts& scripts) { mScripts = &scripts; }

    CombatOutcome   attack(const CombatAttack& attack);
    bool            inRange(const CombatWeapon& weapon, float distance);
    // Whether the attacker can't use the weapon this close in its posture.
    bool            tooClose(const CombatAttack& attack);
    // The weapon's max range in metres (rules.ranges), for area specials.
    bool            maxRange(const CombatWeapon& weapon, float& range);
    // What a move costs (rules.costs); false (and 0s) if no rules.
    bool            costs(const CombatAttack& attack, int& health, int& action, int& mind);
    // The count-th incap within the window (1 for the first): whether it
    // kills, else its length in seconds; and the window's length in seconds.
    // recovery: the seconds the pools need to regenerate from what the last hit
    // took too much.
    bool            incap(int count, double recovery, bool& dies, int& seconds);
    bool            incapWindow(int& seconds);
    // What a clone costs. stored: at the facility that has his clone data; free: one
    // of a new player's free deaths.
    bool            clone(DeathCause cause, bool stored, bool free, CloneCost& cost);
    // Someone dizzy changes posture: whether it falls, and after how many
    // seconds a creature tries again.
    bool            dizzyFall(bool& falls, float& seconds);
    // The seconds without a second knockdown, posture change or delay.
    bool            effectRest(float& seconds);
    // A brawler move (Intimidate, Warcry, Taunt): its kind ("intimidate",
    // "delay", "taunt") and reach in metres; and whether it lands on attack.defender,
    // its chance in % and its state's duration in seconds.
    bool            moveReach(const std::string& name, std::string& kind, float& range, float& radius);
    bool            move(const std::string& name, const CombatAttack& attack, float baseChance,
                         bool& landed, float& chance, float& duration);
    // A self buff (Berserk, Center of Being; "aim", "takecover", "tumble") for
    // attack.attacker holding attack.weapon: the buff, its strength and duration
    // in seconds. False if it cannot be used; reason says why ("melee", "ranged",
    // "skill", "failed", "unknown"). delay, if given: the seconds until the next
    // combat command, 0 for the command's own time.
    bool            selfBuff(const std::string& name, const CombatAttack& attack, std::string& buff,
                             float& strength, float& duration, std::string& reason, float* delay = nullptr);
    // A creature attacks: whether with one of its special attacks (their names in
    // the creature data, "Stun Attack"). futile: the effects the target has or can't
    // take now, "poison" and "disease" if they never hurt it. ordered: its master has told it
    // to, so it isn't left to chance.
    bool            creatureSpecial(const std::vector<std::string>& names, const std::vector<std::string>& futile,
                                    CreatureSpecial& special, bool ordered = false);
    // A scout's harvest of a creature table quantity with the given
    // creature_harvesting skill mod: units and scout XP.
    bool            harvest(int quantity, int skill, int& amount, int& xp);
    // The fields of the WeaponRanges message: layout ("i" int32, "f" float
    // per field) and values. False if no rules, the script returns nothing
    // (send nothing then) or the layout is not valid.
    bool            clientRanges(const CombatWeapon& weapon, std::string& layout, std::vector<double>& values);

private:
    const DotNetScripts*    mScripts;
};

#endif
