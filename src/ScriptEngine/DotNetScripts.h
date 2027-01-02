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

#ifndef ANH_SCRIPTENGINE_DOTNETSCRIPTS_H
#define ANH_SCRIPTENGINE_DOTNETSCRIPTS_H

#include <cstdint>
#include <initializer_list>
#include <string>
#include <vector>

struct ScriptEvent;

// The two tables of functions the zone and the C# scripts give each other.
// Their other half is src/Scripting/Exports.cs: change both.

struct DotNetEventField
{
    const char*     key;
    const char*     text;       // NULL: a number
    double          number;
};

struct DotNetEventData
{
    const char*             name;
    uint64_t                subject;
    uint64_t                source;
    const DotNetEventField* fields;
    int32_t                 count;
};

// A value given to one of the zone's functions, or by it.
struct DotNetValue
{
    enum Kind { None = 0, Integer = 1, Number = 2, Text = 3 };

    int32_t     kind;
    int32_t     unused;
    uint64_t    integer;        // ids; negative numbers as two's complement
    double      number;
    const char* text;           // of an answer: good until the next call
};

// What the scripts can call. log and raiseEvent come from any thread, the
// others from the one that calls tick(). No exception may leave them.
struct DotNetZoneApi
{
    int32_t     size;
    uint32_t    planetId;
    const char* planet;
    void        (*log)(int32_t level, const char* text);        // 0 info, 1 warning, 2 error
    void        (*raiseEvent)(const DotNetEventData* event);
    // The zone's functions (src/ZoneServer/ScriptFunctions.cpp), by name:
    // find gives a number to call it by, -1 if there is none. A call that
    // fails returns 0, with the reason as the answer.
    int32_t     (*find)(const char* name);
    int32_t     (*call)(int32_t function, const DotNetValue* values, int32_t count, DotNetValue* answer);
};

// What the zone asks the scripts, and waits for the answer.
enum class ScriptQuestion : int32_t
{
    Greeting = 1,       // npc, player, conversation: the page its talk begins with, 0 for no talk
    Offers = 2,         // npc, player, conversation, event: whether an answer with this event is shown
    Answered = 3,       // npc, player, conversation, event, page: the page after an answer with an event
    TalkTo = 4,         // npc, player: a script's NPC is spoken to
    UsesItem = 5,       // item type: whether a script handles the use of it
    UseItem = 6,        // item, player, item type
    UseThing = 7,       // object, player: the radial menu's use of one object
    OpenThing = 8,      // object, player: whether it opens (a container of a script's)
    PutInto = 9,        // object, player, item: into that container; the script does it all. Onto an item: its type, player, item, which one
    TakeThing = 10      // object, player: out of a container or off a corpse: 1 the script gives it, 0 it stays
};

// The combat rules' half (src/Scripting/CombatExports.cs): figures in, figures
// out. A name with a value, and a second one for the effects (chance, seconds).
struct DotNetPair
{
    const char* name;
    double      value;
    double      second;
};

struct DotNetArmorPiece
{
    const char*         part;
    const DotNetPair*   effectiveness;
    int32_t             effectivenessCount;
    int32_t             rating;
};

struct DotNetSide
{
    const char*             kind;
    const char*             posture;
    const char*             weapon;
    const char*             weaponSkill;
    double                  toHit;      // less than 0: none
    double                  speed;
    double                  strength;
    double                  quickness;
    double                  focus;
    const DotNetPair*       skillMods;
    const DotNetPair*       armor;
    const DotNetPair*       buffs;
    const DotNetPair*       states;
    const DotNetArmorPiece* armorPieces;
    int32_t                 skillModCount;
    int32_t                 armorCount;
    int32_t                 buffCount;
    int32_t                 stateCount;
    int32_t                 armorPieceCount;
    int32_t                 armorRating;
    int32_t                 level;
    int32_t                 meleeMitigation;
    int32_t                 rangedMitigation;
    int32_t                 humanoid;
};

struct DotNetWeapon
{
    const char* group;
    const char* skill;
    const char* damageType;
    double      minDamage;
    double      maxDamage;
    double      speed;
    double      zeroMod;
    double      midMod;
    double      maxMod;
    double      midRange;
    double      maxRange;
    double      healthCost;
    double      actionCost;
    double      mindCost;
    double      woundChance;
    int32_t     armorPiercing;
    int32_t     certified;
};

struct DotNetAttack
{
    DotNetSide          attacker;
    DotNetSide          defender;
    DotNetWeapon        weapon;
    double              distance;
    double              damageMultiplier;
    double              delayMultiplier;
    double              accuracyBonus;
    double              healthCostMultiplier;
    double              actionCostMultiplier;
    double              mindCostMultiplier;
    double              healthCost;
    double              actionCost;
    double              mindCost;
    const DotNetPair*   pools;          // none: any
    const DotNetPair*   effects;
    int32_t             poolCount;
    int32_t             effectCount;
    int32_t             special;
    int32_t             parts;
    double              bleedPercent;
    double              bleedDuration;
    double              firePercent;
    double              fireDuration;
    int32_t             bleedParts;
};

struct DotNetLasting
{
    double      interval;
    double      wound;
    double      fatigue;
    double      woundsGrow;
    int32_t     kind;
    int32_t     pool;
    int32_t     damage;
    int32_t     ticks;
};

struct DotNetOutcome
{
    static const int kMaxEffects = 8;
    static const int kMaxBodyHits = 3;
    static const int kBodyHitFields = 5;    // part, health, action, mind, absorbed
    static const int kMaxWounds = 4;
    static const int kWoundFields = 2;      // pool, points
    static const int kMaxLasting = 4;

    double      chance;
    double      delay;
    double      fatigue;
    DotNetLasting lasting[kMaxLasting];
    double      effectDurations[kMaxEffects];
    int32_t     effects[kMaxEffects];
    int32_t     resisted[kMaxEffects];
    int32_t     bodyHits[kMaxBodyHits * kBodyHitFields];
    int32_t     wounds[kMaxWounds * kWoundFields];
    int32_t     effectCount;
    int32_t     resistedCount;
    int32_t     bodyHitCount;
    int32_t     woundCount;
    int32_t     lastingCount;
    int32_t     lastingResisted;
    int32_t     hit;
    int32_t     defense;
    int32_t     averted;
    int32_t     mitigated;
    int32_t     damage;
    int32_t     pool;
};

// 1: done; 0: the rules say no (an unknown move); -1: there are no C# rules,
// or they failed. Texts given back have room for 32 characters.
struct DotNetCombatApi
{
    int32_t     attackSize;
    int32_t     outcomeSize;
    int32_t     (*attack)(const DotNetAttack* attack, DotNetOutcome* outcome);
    int32_t     (*costs)(const DotNetAttack* attack, int32_t* costs);
    int32_t     (*ranges)(const DotNetWeapon* weapon, double* ranges);
    int32_t     (*inRange)(const DotNetWeapon* weapon, double distance, int32_t* inRange);
    int32_t     (*tooClose)(const DotNetAttack* attack, int32_t* tooClose);
    int32_t     (*clientRanges)(const DotNetWeapon* weapon, char* layout, double* values);
    int32_t     (*incap)(int32_t count, double recovery, int32_t* dies, int32_t* seconds);
    int32_t     (*incapWindow)(int32_t* seconds);
    int32_t     (*dizzyFall)(int32_t* falls, double* seconds);
    int32_t     (*effectRest)(double* seconds);
    int32_t     (*moveReach)(const char* name, int32_t* kind, double* reach);
    int32_t     (*move)(const char* name, const DotNetAttack* attack, double baseChance, int32_t* landed, double* result);
    int32_t     (*selfBuff)(const char* name, const DotNetAttack* attack, char* text, double* result);
    int32_t     (*harvest)(int32_t quantity, int32_t skill, int32_t* result);
    // special: which, effect, lasting kind, pool, adds up; chance: chance and seconds, or strength, seconds, interval, potency
    int32_t     (*creatureSpecial)(const DotNetPair* names, int32_t nameCount, const DotNetPair* futile, int32_t futileCount,
                                   int32_t* special, double* chance);
    int32_t     (*clone)(int32_t cause, int32_t stored, int32_t free, int32_t* whole, double* wear);
    void        (*fixRolls)(const double* rolls, int32_t count);        // for the tests
};

// The medicine rules' half (src/Scripting/MedicineExports.cs).
struct DotNetTextPair
{
    const char* name;
    const char* text;
};

struct DotNetMeal
{
    static const int kMaxAmounts = 8;
    static const int kTextSize = 64;

    double      food;
    double      drink;
    double      lasts;
    double      amount;
    double      second;
    double      downerLasts;
    double      downerFalls;
    int32_t     same;
    int32_t     uses;
    int32_t     outlivesDeath;
    int32_t     effect;
    int32_t     ownWords;
    int32_t     amountCount;
    int32_t     amounts[kMaxAmounts];
    char        names[kMaxAmounts][kTextSize];
    char        family[kTextSize];      // empty: no buff
    char        inTheWay[kTextSize];
    char        refused[kTextSize];
    char        says[kTextSize];
    char        about[kTextSize];
    char        icon[kTextSize];
    char        downer[kTextSize];      // empty: none
    char        downerIcon[kTextSize];
};

struct Healing;     // MedicineRules.h

// 1: done; 0: refused; -1: there are no rules, or they failed. Amounts: below 0 if so.
struct DotNetMedicineApi
{
    int32_t     mealSize;
    int32_t     (*eat)(const DotNetTextPair* attributes, int32_t count, const char* species, DotNetMeal* meal);
    double      (*most)(const char* attribute);
    double      (*sickAgain)(double whether, double when);
    int32_t     healingSize;
    int32_t     (*healingCost)(int32_t treatment, double fatigue, int32_t* cost);
    double      (*heals)(int32_t treatment, const Healing* healing);
    double      (*healingWait)(int32_t treatment, double speed, double less);
    double      (*healingRange)(double range, double skill);
    double      (*healingExperience)(int32_t treatment, double healed);
    double      (*placeRating)(int32_t site, const char* place);
    // interval, wound, fatigue, how much damage and wounds grow; returns the number of ticks
    int32_t     (*lasting)(int32_t kind, double strength, double seconds, double interval, double* data);
    // the target's resistance by skill, by medicine and by food
    double      (*lastingChance)(double potency, double skill, double medicine, double food);
    double      (*figure)(const char* name);
};

struct DotNetScriptsApi
{
    int32_t     size;
    int32_t     (*run)(const char* path);
    void        (*event)(const DotNetEventData* event);
    void        (*tick)(uint64_t now);
    void        (*stop)();
    // 1: a script answered; 0: none is in charge of it.
    int32_t     (*ask)(int32_t question, const uint64_t* values, int32_t count, int64_t* answer);
    // The rows of a query (ScriptFunctions.cpp, "query"), cell after cell; NULL is NULL.
    void        (*rows)(uint64_t query, int32_t columns, int32_t rows, const char* const* cells);
    DotNetCombatApi combat;
    DotNetMedicineApi medicine;
};

//======================================================================================================================
//
// The C# scripts (docs/SCRIPTING.md): finds the .NET runtime of
// this machine, loads it into the zone and passes on what happens. start()
// returns false, and says why in the log, where that cannot be.

class DotNetScripts
{
public:
    DotNetScripts() : mScripts() {}

    // directory holds Mmo.Scripting.dll and scripts/Scripts.dll. Once per
    // process: a runtime cannot be unloaded.
    bool    start(const std::string& directory, DotNetZoneApi zone);
    bool    started() const { return mScripts.run != nullptr; }

    // Starts the script of this file ("script/world/common/weather.cs"); false
    // if there is none.
    bool    run(const std::string& path);
    void    event(const ScriptEvent& event);
    void    tick(uint64_t now);
    void    stop();
    // False if no script is in charge of it.
    bool    ask(ScriptQuestion question, std::initializer_list<uint64_t> values, int64_t& answer);
    void    rows(uint64_t query, int32_t columns, const std::vector<const char*>& cells);

    // The C# combat rules (CombatRules asks them); NULL without .NET.
    const DotNetCombatApi*  combat() const { return started() ? &mScripts.combat : nullptr; }
    const DotNetMedicineApi* medicine() const { return started() ? &mScripts.medicine : nullptr; }

    static ScriptEvent toEvent(const DotNetEventData& data);

private:
    DotNetScripts(const DotNetScripts&);
    DotNetScripts& operator=(const DotNetScripts&);

    DotNetScriptsApi    mScripts;
    std::string         mPlanet;
};

#endif
