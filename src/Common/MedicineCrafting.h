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

#ifndef SRC_COMMON_MEDICINE_CRAFTING_H_
#define SRC_COMMON_MEDICINE_CRAFTING_H_

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

namespace common {

// Schematics call what they make of every medicine by the same few names: power, charges,
// range... The medicine itself has the client's name for it, which is what it heals by and
// what examining shows (string/en/obj_attr_n.stf): "Heal Health Damage", "Enhance Strength
// Duration". docs/MEDICINE.md, "Crafting".

// medicine: its template, ".../medicine/crafted/shared_medpack_wound_action_a.iff". Empty: it has
// no name of its own for that.
inline std::vector<std::string> MedicineAttributes(const std::string& medicine, const std::string& crafted)
{
    // droid repair and reconstruction kits
    if (medicine.find("/medicine/pet/shared_droid_") != std::string::npos)
    {
        return crafted == "charges" ? std::vector<std::string>{ "counter_uses_remaining" } : crafted == "energy" ? std::vector<std::string>{ "examine_repair_energy" }
            : crafted == "power" ? std::vector<std::string>{ "examine_repair_power" } : std::vector<std::string>();
    }
    if (medicine.find("/medicine/crafted/") == std::string::npos)
    {
        return {};
    }
    const auto is = [&medicine] (const char* kind) { return medicine.find(kind) != std::string::npos; };
    const bool applied = is("medpack_poison_") || is("medpack_disease_");
    const bool thrown = applied || is("medpack_grenade_");

    if (crafted == "charges")       return { "counter_uses_remaining" };
    // "They should require Combat Medicine Use" (notes, 13 August 2003)
    if (crafted == "skillmodmin")   return { thrown ? "combat_healing_ability" : "healing_ability" };
    if (crafted == "range")         return { "examine_heal_range" };
    if (crafted == "area")          return { "examine_heal_area" };
    if (crafted == "potency")       return { "examine_dot_potency" };
    if (crafted == "absorption")    return { "examine_heal_absorption" };

    // "action" of "..._wound_action_a.iff"
    std::string stat;
    const size_t grade = medicine.rfind('_');
    const size_t before = grade == std::string::npos || !grade ? grade : medicine.rfind('_', grade - 1);
    if (before != std::string::npos)
    {
        stat = medicine.substr(before + 1, grade - before - 1);
    }
    const bool enhances = is("medpack_enhance_");
    if (crafted == "duration" && (applied || enhances))
    {
        return { applied ? "examine_dot_duration" : "examine_duration_" + stat };
    }
    if (crafted == "power")
    {
        if (applied)                                        return { "examine_dot_apply_power" };
        if (enhances)                                       return { "examine_enhance_" + stat };
        if (is("medpack_wound_"))                           return { "examine_heal_wound_" + stat };
        if (is("medpack_cure_") || is("fire_blanket"))      return { "examine_dot_cure_power" };
        if (is("stimpack") || is("medpack_grenade_"))       return { "examine_heal_damage_health", "examine_heal_damage_action" };
    }
    return {};
}

// The value a medicine, or a component of one, gets: whole numbers, as they are used. `value` is what
// the resources and the experiments made of it, `components` what the components in it have of the same
// name, one of each slot ("CDRM, BEC, and SDD power are added to the final result (once for BEC and CDRM despite
// there being 2 or more required in the schematics)": Happymob, "Enhance D crafting formulas", June
// 2004). What isn't a whole use yet is none.
inline int CraftedMedicineValue(const std::string& crafted, double value, double components)
{
    const double tiny = 1e-4;
    if (crafted == "charges")
    {
        return std::max(1, static_cast<int>(std::floor(value + tiny) + std::floor(components + tiny)));
    }
    return static_cast<int>(std::floor(value + components + 0.5));
}

}  // namespace common

#endif  // SRC_COMMON_MEDICINE_CRAFTING_H_
