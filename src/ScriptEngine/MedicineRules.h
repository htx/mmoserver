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

#ifndef ANH_SCRIPTENGINE_MEDICINERULES_H
#define ANH_SCRIPTENGINE_MEDICINERULES_H

#include <cstdint>
#include <map>
#include <string>

#include "Common/BuffRules.h"
#include "Common/LastingRules.h"

class DotNetScripts;

// In the order of MealEffect in src/Scripting/Medicine.cs, which says what each does.
enum class MealEffect { None, HealMind, Digest, SlowDots, BurstRun, Roar };

// What eating something does. Texts are the client's, "table:entry".
struct Meal
{
    bool                            ok = false;     // false: there are no rules, or they failed
    std::string                     refused;        // why it can't be eaten

    double                          food = 0;       // what it puts into the stomach
    double                          drink = 0;

    std::string                     family;         // of the buff; empty: none
    common::SameBuff                same = common::SameBuff::Refused;
    std::string                     inTheWay;       // the text if another of the family is
    double                          lasts = 0;      // seconds
    uint32_t                        uses = 0;
    bool                            outlivesDeath = false;
    std::map<std::string, int32_t>  amounts;
    std::string                     icon;           // a name in the client's modifiers table; empty: the item's own
    std::string                     downer;         // the spice's name; empty: nothing comes after it
    double                          downerLasts = 0;    // seconds, after `lasts`
    double                          downerFalls = 0;
    std::string                     downerIcon;

    MealEffect                      effect = MealEffect::None;
    double                          amount = 0;
    double                          second = 0;

    std::string                     says;           // for the eater, once he has eaten
    std::string                     about;          // the text named in it
    bool                            ownWords = false;   // says is said instead of "You consume ..."
};

// In the order of Treatment in src/Scripting/Medicine.cs.
enum class Treatment { Stimpack, TendDamage, QuickHeal, WoundPack, TendWound, FirstAid, RangedStimpack, AreaStimpack, HealMind, FireBlanket,
    Cure, AreaCure, ResistPack, EnhancePack, StatePack, Revive, ReviveWounds, ApplyPoison, ApplyDisease };

// What it asks of the healer: points of mind, wounds of focus and of willpower, battle fatigue, wounds of mind.
struct HealingCost
{
    int32_t mind = 0;
    int32_t wounds = 0;
    int32_t fatigue = 0;
    int32_t mindWounds = 0;
};

// What decides how much it heals (Healing in Medicine.cs, which has the same fields).
struct Healing
{
    double  power = 0;      // the medicine's
    double  skill = 0;
    double  place = 0;      // placeRating
    double  fatigue = 0;    // the patient's
    double  roll = 0;       // 0 to 1
};

// In the order of HealingSite there.
enum class HealingSite { Outdoors, Building, PlayerBuilding, Camp };

// How something that hurts over time goes on (LastingTicks in Medicine.cs).
struct LastingTicks
{
    int32_t count = 0;
    double  interval = 0;       // seconds
    double  wound = 0;          // of a tick
    double  fatigue = 0;
    double  damageGrows = 0;    // % for each point of the target's battle fatigue
    double  woundsGrow = 0;
};

// What somebody has against one kind of damage over time (Resistance in Medicine.cs).
struct Resistance
{
    double  skill = 0;
    double  medicine = 0;
    double  food = 0;       // percent
};

// The medicine rules (data/script/medicine/rules.cs), asked as the combat rules are.
class MedicineRules
{
public:
    void    use(const DotNetScripts& scripts) { mScripts = &scripts; }

    // attributes: the item's, by name, and its "template". species: the eater's.
    Meal    eat(const std::map<std::string, std::string>& attributes, const std::string& species) const;
    // The most this attribute of a food or medicine can be, so that a crafted one says what it does.
    double  most(const std::string& attribute) const;
    // Seconds until a spice's downer turns the stomach again; 0: not any more. Two rolls of 0 to 1.
    double  sickAgain(double whether, double when) const;

    // False: there are no rules, or they failed; the amounts are below 0 then.
    // fatigue: the healer's.
    bool    healingCost(Treatment treatment, double fatigue, HealingCost& cost) const;
    double  heals(Treatment treatment, const Healing& healing) const;
    // Seconds until the next of the kind; less: the percentage that food takes off.
    double  healingWait(Treatment treatment, double speed, double less) const;
    // Metres. range: the medicine's; skill: healing range.
    double  healingRange(double range, double skill) const;
    double  healingExperience(Treatment treatment, double healed) const;
    // 1 a hospital, 0 no place for wounds. what: the template of the building or camp.
    double  placeRating(HealingSite site, const std::string& what) const;

    // strength: the points of a tick; seconds: how long it lasts; interval: between two ticks if it has
    // its own, else 0. False: there are no rules, or they failed.
    bool    lasting(common::LastingKind kind, double strength, double seconds, double interval, LastingTicks& ticks) const;
    // That it takes hold, in percent. against: the target's.
    double  lastingChance(double potency, const Resistance& against) const;

    // A number by its name (Figures in the script); 0 if it has none.
    double  figure(const std::string& name) const;

private:
    const DotNetScripts*    mScripts = nullptr;
};

#endif
