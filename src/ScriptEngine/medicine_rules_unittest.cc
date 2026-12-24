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

// The medicine rules (data/script/medicine/rules.cs), asked as the zone asks them.

#include <map>
#include <string>

#include <gtest/gtest.h>

#include "ScriptEngine/MedicineRules.h"
#include "ScriptEngine/testdata/dotnet_test.h"

using common::SameBuff;

namespace {

typedef std::map<std::string, std::string> Attributes;
typedef std::map<std::string, int32_t> Amounts;

class MedicineRulesTest : public ::testing::Test {
protected:
    void SetUp() override {
        if (!dotnet_test::ready()) {
            FAIL() << "the test scripts are not there: build csharp_test_scripts";
        }
        dotnet_test::errors.clear();
        rules_.use(dotnet_test::scripts());
    }

    void TearDown() override {
        EXPECT_TRUE(dotnet_test::errors.empty()) << dotnet_test::errors.front();
    }

    Meal eat(const Attributes& attributes, const std::string& species = "human") {
        const Meal meal = rules_.eat(attributes, species);
        EXPECT_TRUE(meal.ok);
        return meal;
    }

    MedicineRules rules_;
};

TEST_F(MedicineRulesTest, StatsAddUp) {
    const Meal meal = eat({{"stomach_drink", "33"}, {"duration", "1800"}, {"attr_mind", "150"}, {"attr_focus", "150.5"},
                           {"counter_uses_remaining", "6"}, {"original_name", "@food_name:vasarian_brandy"}});
    EXPECT_EQ("", meal.refused);
    EXPECT_EQ(0, meal.food);
    EXPECT_EQ(33, meal.drink);
    EXPECT_EQ(SameBuff::Stacks, meal.same);
    EXPECT_EQ(1800, meal.lasts);
    EXPECT_EQ(0u, meal.uses);
    EXPECT_EQ((Amounts{{"attr_mind", 150}, {"attr_focus", 151}}), meal.amounts);
    EXPECT_FALSE(meal.outlivesDeath);
}

TEST_F(MedicineRulesTest, ASkillOnlyOnce) {
    const Meal meal = eat({{"stomach_food", "33"}, {"duration", "540"}, {"knockdown_defense", "30"}});
    EXPECT_EQ("food.knockdown_defense", meal.family);
    EXPECT_EQ(SameBuff::Refused, meal.same);
    EXPECT_EQ("combat_effects:already_affected", meal.inTheWay);
    EXPECT_EQ((Amounts{{"knockdown_defense", 30}}), meal.amounts);
    EXPECT_EQ("combat_effects:skill_mod_buffed", meal.says);
    EXPECT_EQ("stat_n:knockdown_defense", meal.about);
    // the drink for the same is in its way
    EXPECT_EQ(meal.family, eat({{"stomach_drink", "10"}, {"duration", "720"}, {"knockdown_defense", "8"}}).family);
    EXPECT_EQ((Amounts{{"ranged_accuracy", 10}, {"melee_accuracy", 10}}), eat({{"duration", "540"}, {"attack_accuracy_eff", "10"}}).amounts);
}

TEST_F(MedicineRulesTest, ANumberOfTimesWithinAnHour) {
    Meal meal = eat({{"mitigate_damage_eff", "17"}, {"mitigate_damage_dur", "22"}, {"stomach_food", "20"}});
    EXPECT_EQ(22u, meal.uses);
    EXPECT_EQ(3600, meal.lasts);
    EXPECT_EQ((Amounts{{"mitigate_damage_eff", 17}}), meal.amounts);
    EXPECT_FALSE(meal.outlivesDeath);

    meal = eat({{"reduce_clone_wounds_eff", "11"}, {"stomach_food", "25"}});
    EXPECT_EQ(1u, meal.uses);
    EXPECT_TRUE(meal.outlivesDeath);
}

TEST_F(MedicineRulesTest, SpiceAndItsDowner) {
    Meal meal = eat({{"template", "object/tangible/food/spice/shared_spice_thruster_head.iff"}, {"duration", "400"},
                     {"attr_mind", "600"}, {"attr_focus", "200"}, {"attribmods", "2"}});
    EXPECT_EQ("", meal.refused);
    EXPECT_EQ("spice", meal.family);
    EXPECT_EQ(SameBuff::Refused, meal.same);
    EXPECT_EQ("spice/spice:sys_already_spiced", meal.inTheWay);
    EXPECT_EQ(400, meal.lasts);
    EXPECT_EQ(0, meal.food + meal.drink);
    EXPECT_FALSE(meal.outlivesDeath);
    EXPECT_EQ((Amounts{{"attr_mind", 600}, {"attr_focus", 200}}), meal.amounts);
    EXPECT_EQ("spice/spice:thruster_head_consume", meal.says);
    EXPECT_TRUE(meal.ownWords);
    EXPECT_EQ("spice.thruster_head.up", meal.icon);
    EXPECT_EQ("thruster_head", meal.downer);
    EXPECT_EQ("spice.thruster_head.down", meal.downerIcon);
    // the wiki's log: 133 s from the first words to the last, and 43 s to the first "You puke"
    EXPECT_NEAR(133.3, meal.downerLasts, .1);
    EXPECT_NEAR(44.4, meal.downerFalls, .1);

    // "Muon Gold ... 600 seconds, 200 seconds"; sick after 51 s
    meal = eat({{"template", "object/tangible/food/spice/shared_spice_muon_gold.iff"}, {"duration", "600"}, {"attr_mind", "500"}});
    EXPECT_NEAR(200, meal.downerLasts, .1);
    EXPECT_NEAR(50, meal.downerFalls, .1);

    // the two extracts, by either of their names
    meal = eat({{"template", "object/tangible/food/creature_bio_effects/shared_bio_kwi_adrenal_boost.iff"}, {"duration", "60"}, {"attr_mind", "100"}});
    EXPECT_NEAR(180, meal.downerLasts, .1);
    EXPECT_EQ("spice.kwi_boost.up", meal.icon);
    EXPECT_EQ("spice.kwo_boost.down", meal.downerIcon);
    meal = eat({{"template", "object/tangible/food/spice/shared_spice_kliknik_boost.iff"}, {"duration", "240"}, {"attr_mind", "100"}});
    EXPECT_NEAR(240, meal.downerLasts, .1);

    // no other food has one
    EXPECT_EQ("", eat({{"duration", "60"}, {"attr_mind", "100"}}).downer);
}

TEST_F(MedicineRulesTest, SickNowAndThen) {
    EXPECT_EQ(0, rules_.sickAgain(.9, .5));
    EXPECT_NEAR(40, rules_.sickAgain(0, 0), .01);
    EXPECT_NEAR(50, rules_.sickAgain(.5, 1), .01);
}

TEST_F(MedicineRulesTest, SmugglersDelightIsForTheNextSpice) {
    const Meal meal = eat({{"stomach_food", "19"}, {"reduce_spice_downtime_eff", "30"}});
    EXPECT_EQ("", meal.refused);
    EXPECT_EQ(1u, meal.uses);
    EXPECT_EQ(3600, meal.lasts);
    EXPECT_EQ((Amounts{{"reduce_spice_downtime_eff", 30}}), meal.amounts);
}

TEST_F(MedicineRulesTest, ATenthAlwaysStays) {
    // what crafting asks, so that the item says it too
    EXPECT_EQ(90, rules_.most("burst_run_v1"));
    EXPECT_EQ(90, rules_.most("incap_recovery_eff"));
    EXPECT_GT(rules_.most("attr_health"), 1e9);
    EXPECT_GT(rules_.most("enhanced_regen_v1"), 1e9);

    const Meal run = eat({{"burst_run_v1", "114"}, {"burst_run_v2", "98"}});
    EXPECT_EQ(90, run.amount);
    EXPECT_EQ(90, run.second);
    EXPECT_EQ((Amounts{{"incap_recovery_eff", 90}}), eat({{"incap_recovery_eff", "95"}}).amounts);
    EXPECT_EQ((Amounts{{"bleed_resist_eff", 90}}), eat({{"bleed_resist_eff", "100"}, {"duration", "60"}}).amounts);
    EXPECT_EQ(90, eat({{"slow_dot_v1", "100"}}).amount);
    // "Flameout's 90-100% damage reduction" (Chef FAQ 3)
    EXPECT_EQ((Amounts{{"mitigate_damage_eff", 100}}), eat({{"mitigate_damage_eff", "130"}, {"mitigate_damage_dur", "3"}}).amounts);
}

TEST_F(MedicineRulesTest, AtOnce) {
    Meal meal = eat({{"mind_heal", "295"}, {"stomach_drink", "22"}});
    EXPECT_EQ("", meal.family);
    EXPECT_EQ(MealEffect::HealMind, meal.effect);
    EXPECT_EQ(295, meal.amount);

    meal = eat({{"burst_run_v1", "48"}, {"burst_run_v2", "40"}});
    EXPECT_EQ(MealEffect::BurstRun, meal.effect);
    EXPECT_EQ(48, meal.amount);
    EXPECT_EQ(40, meal.second);

    // the next one within 15 minutes is refused
    meal = eat({{"slow_dot_v1", "11"}});
    EXPECT_EQ(MealEffect::SlowDots, meal.effect);
    EXPECT_EQ("food.slow_dot_wait", meal.family);
    EXPECT_EQ("combat_effects:slow_dot_wait", meal.inTheWay);
    EXPECT_EQ(900, meal.lasts);
    EXPECT_TRUE(meal.outlivesDeath);
}

TEST_F(MedicineRulesTest, NotForEverybody) {
    const Attributes ribs = {{"enhanced_regen_v1", "100"}, {"race_restriction", "@obj_attr_n:species2"}};
    EXPECT_EQ("error_message:race_restriction", eat(ribs).refused);
    // "100% bonus would yield ... a total bonus of 350" (wiki, Regeneration)
    EXPECT_EQ((Amounts{{"attr_constitution", 350}}), eat(ribs, "trandoshan").amounts);
    EXPECT_EQ("error_message:race_restriction", eat({{"wookiee_roar_v1", "20"}, {"race_restriction", "@obj_attr_n:species4"}}, "ithorian").refused);
    EXPECT_EQ(MealEffect::Roar, eat({{"wookiee_roar_v1", "20"}, {"race_restriction", "@obj_attr_n:species4"}}, "wookiee").effect);
    EXPECT_EQ("error_message:pets_only", eat({{"attr_health", "375"}, {"race_restriction", "@obj_attr_n:speciespet"}}).refused);
}

TEST_F(MedicineRulesTest, NothingIsWastedAndSomeIsOnlyForTheTaste) {
    EXPECT_EQ("combat_effects:no_additional_effect", eat({{"poison_disease_resist_eff", "10"}, {"duration", "1200"}}).refused);
    // nor a spice that gives nothing
    EXPECT_EQ("combat_effects:no_additional_effect", eat({{"template", "object/tangible/food/spice/shared_spice_base.iff"}}).refused);
    const Meal melon = eat({{"original_name", "@food_name:fruit_melon"}});
    EXPECT_EQ("", melon.refused);
    EXPECT_EQ("", melon.family);
    EXPECT_EQ(MealEffect::None, melon.effect);
}

}
