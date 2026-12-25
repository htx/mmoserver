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

#include <gtest/gtest.h>

#include "Common/MedicineCrafting.h"

using common::CraftedMedicineValue;
using common::MedicineAttributes;

namespace {
typedef std::vector<std::string> Names;

Names of(const std::string& medicine, const std::string& crafted)
{
    return MedicineAttributes("object/tangible/medicine/crafted/shared_" + medicine + ".iff", crafted);
}
}

TEST(MedicineCraftingTest, WhatEveryKindIsShownAndUsedBy)
{
    EXPECT_EQ((Names{"examine_heal_damage_health", "examine_heal_damage_action"}), of("crafted_stimpack_sm_s1_b", "power"));
    EXPECT_EQ((Names{"examine_heal_damage_health", "examine_heal_damage_action"}), of("medpack_grenade_area_c", "power"));
    EXPECT_EQ(Names{"examine_heal_wound_constitution"}, of("medpack_wound_constitution_e", "power"));
    EXPECT_EQ(Names{"examine_enhance_strength"}, of("medpack_enhance_strength_d", "power"));
    EXPECT_EQ(Names{"examine_duration_strength"}, of("medpack_enhance_strength_d", "duration"));
    EXPECT_EQ(Names{"examine_enhance_disease"}, of("medpack_enhance_disease_c", "power"));
    EXPECT_EQ(Names{"examine_heal_absorption"}, of("medpack_enhance_poison_c", "absorption"));
    EXPECT_EQ(Names{"examine_dot_cure_power"}, of("medpack_cure_disease_area_a", "power"));
    EXPECT_EQ(Names{"examine_dot_cure_power"}, of("medic_fire_blanket", "power"));
    EXPECT_EQ(Names{"examine_dot_apply_power"}, of("medpack_disease_area_willpower_b", "power"));
    EXPECT_EQ(Names{"examine_dot_duration"}, of("medpack_poison_mind_a", "duration"));
    EXPECT_EQ(Names{"examine_dot_potency"}, of("medpack_poison_mind_a", "potency"));
    EXPECT_EQ(Names{"examine_heal_range"}, of("medpack_grenade_damage_a", "range"));
    EXPECT_EQ(Names{"examine_heal_area"}, of("medpack_cure_poison_area_a", "area"));
    EXPECT_EQ(Names{"counter_uses_remaining"}, of("medpack_revive", "charges"));
}

TEST(MedicineCraftingTest, WhatIsThrownAsksForCombatMedicineUse)
{
    for (const char* thrown : { "medpack_grenade_damage_a", "medpack_grenade_area_a", "medpack_poison_health_a", "medpack_disease_area_mind_c" })
    {
        EXPECT_EQ(Names{"combat_healing_ability"}, of(thrown, "skillmodmin")) << thrown;
    }
    for (const char* other : { "crafted_stimpack_sm_s1_c", "medpack_cure_poison_b", "medpack_enhance_poison_a", "medpack_stunned_a", "medpack_revive" })
    {
        EXPECT_EQ(Names{"healing_ability"}, of(other, "skillmodmin")) << other;
    }
}

TEST(MedicineCraftingTest, NothingElseIsMedicine)
{
    EXPECT_TRUE(of("medpack_wound_health_a", "hitpoints").empty());
    EXPECT_TRUE(MedicineAttributes("object/tangible/medicine/pet/shared_pet_stimpack_a.iff", "power").empty());
    EXPECT_TRUE(MedicineAttributes("object/tangible/component/chemistry/shared_infection_amplifier.iff", "power").empty());
    EXPECT_TRUE(MedicineAttributes("", "power").empty());
}

TEST(MedicineCraftingTest, ComponentsAddWhatTheyHave)
{
    // "if you were to use an advanced biological effect controller with 15 charges, you'd find that the
    // stimpack would have 12+15 or 27" (the doctors' "docfaq", 2004)
    EXPECT_EQ(27, CraftedMedicineValue("charges", 12, 15));
    // what isn't a whole use yet is none
    EXPECT_EQ(27, CraftedMedicineValue("charges", 12.9, 15.9));
    EXPECT_EQ(28, CraftedMedicineValue("charges", 12.99999, 15));
    EXPECT_EQ(1, CraftedMedicineValue("charges", 0.3, 0));
    EXPECT_EQ(217, CraftedMedicineValue("power", 150.4, 66.5));
    EXPECT_EQ(0, CraftedMedicineValue("area", 0, 0));
}
