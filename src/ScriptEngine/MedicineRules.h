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

// The medicine rules (data/script/medicine/rules.cs), asked as the combat rules are.
class MedicineRules
{
public:
    void    use(const DotNetScripts& scripts) { mScripts = &scripts; }

    // attributes: the item's, by name, and its "template". species: the eater's.
    Meal    eat(const std::map<std::string, std::string>& attributes, const std::string& species) const;
    // The most this attribute of a food can be, so that a crafted one says what it does.
    double  most(const std::string& attribute) const;
    // Seconds until a spice's downer turns the stomach again; 0: not any more. Two rolls of 0 to 1.
    double  sickAgain(double whether, double when) const;

private:
    const DotNetScripts*    mScripts = nullptr;
};

#endif
