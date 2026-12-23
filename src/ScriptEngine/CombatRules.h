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
    // "berserk", "center_of_being", "tumbling", "dodge_food" -> strength; "aiming" -> times aimed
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
};

// An effect a special can apply: its chance (%) and duration (seconds).
struct CombatEffect
{
    CombatEffect() : chance(0), duration(0) {}
    CombatEffect(float c, float d) : chance(c), duration(d) {}

    float chance;
    float duration;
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

struct CombatOutcome
{
    CombatOutcome() : ok(false), hit(false), chance(0), averted(0), damage(0), pool("health"), delay(2.0f), wound(0), fatigue(0)
        , bleed(0), bleedInterval(0), bleedDuration(0) {}

    bool        ok;         // false if the script failed; the rest are defaults then
    bool        hit;
    float       chance;     // %
    // "block", "dodge" or "counterattack" for a hit that was; after the last two
    // there is no damage and no wound, but effects and bleeding may have landed.
    std::string defense;
    int         averted;    // what a dodged or countered hit would have done, for the log
    int         damage;     // after the armour
    std::string pool;       // "health", "action", "mind": the one that takes the most
    float       delay;      // seconds to the next attack
    int         wound;      // wound to that pool
    float       fatigue;    // battle fatigue the defender gains (fractions add up)
    int         bleed;          // the wounded pool loses this per tick...
    float       bleedInterval;  // ...every this many seconds...
    float       bleedDuration;  // ...for this many seconds
    // The effects that landed: name ("knockdown", "stun"...), seconds.
    std::vector<std::pair<std::string, float> > effects;
    // The effects that were resisted.
    std::vector<std::string>    resisted;
    // The damage by body parts; none: all of it to the one pool.
    std::vector<CombatBodyHit>  bodyHits;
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
    bool            incap(int count, bool& dies, int& seconds);
    bool            incapWindow(int& seconds);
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
    // the creature data, "Stun Attack"); then which, from 0, and the effect it
    // tries ("stun"). futile: the effects the target has or can't take now.
    bool            creatureSpecial(const std::vector<std::string>& names, const std::vector<std::string>& futile,
                                    int& which, std::string& name, CombatEffect& effect);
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
