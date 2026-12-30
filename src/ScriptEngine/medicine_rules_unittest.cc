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

TEST_F(MedicineRulesTest, AStimIsADrinkForOneSkill) {
    const auto stim = [] (const std::string& mod, const std::string& bonus = "10", const std::string& length = "5 minutes.") {
        return Attributes{{"template", "object/tangible/skill_buff/shared_skill_buff_" + mod + ".iff"}, {"counter_uses_remaining", "5"}, {"skill_modifier_1", ""},
                          {"skill_modifier_name", "@stat_n:" + mod}, {"skill_modifier_amount", bonus}, {"skill_modifier_length", length}};
    };
    const Meal meal = eat(stim("pistol_speed"));
    EXPECT_EQ("", meal.refused);
    EXPECT_EQ(50, meal.drink);
    EXPECT_EQ(0, meal.food);
    EXPECT_EQ(300, meal.lasts);
    EXPECT_EQ(0u, meal.uses);
    EXPECT_EQ((Amounts{{"pistol_speed", 10}}), meal.amounts);
    EXPECT_EQ("skill_buff_pistol_speed", meal.icon);
    EXPECT_EQ("skill_buff_d:consume", meal.says);
    EXPECT_TRUE(meal.ownWords);
    EXPECT_FALSE(meal.outlivesDeath);

    // The same again, and food for the same, are in each other's way.
    EXPECT_EQ(SameBuff::Refused, meal.same);
    EXPECT_EQ("skill_buff_n:already_have", meal.inTheWay);
    EXPECT_NE(meal.family, eat(stim("pistol_accuracy")).family);
    EXPECT_EQ(eat({{"stomach_drink", "10"}, {"duration", "600"}, {"mask_scent", "15"}}).family, eat(stim("mask_scent")).family);

    // By what a server has written on it, and nothing is used up if that is nonsense.
    EXPECT_EQ(90, eat(stim("rifle_speed", "10", "1.5 minutes.")).lasts);
    EXPECT_EQ("combat_effects:no_additional_effect", eat(stim("rifle_speed", "10", "")).refused);
    EXPECT_EQ("combat_effects:no_additional_effect", eat(stim("rifle_speed", "0")).refused);
    EXPECT_EQ("combat_effects:no_additional_effect", eat({{"template", "object/tangible/skill_buff/shared_skill_buff_mask_scent.iff"}}).refused);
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
    // a spice that gives nothing
    EXPECT_EQ("combat_effects:no_additional_effect", eat({{"template", "object/tangible/food/spice/shared_spice_base.iff"}}).refused);
    const Meal melon = eat({{"original_name", "@food_name:fruit_melon"}});
    EXPECT_EQ("", melon.refused);
    EXPECT_EQ("", melon.family);
    EXPECT_EQ(MealEffect::None, melon.effect);
}

TEST_F(MedicineRulesTest, EveryPointOfSkillHeals) {
    // "Heal Power x Environment x [(100 + Injury Treatment Skill ...) / 100]" (wiki, Injury Treatment)
    EXPECT_EQ(105, rules_.heals(Treatment::Stimpack, {100, 5, 1, 0, 0}));
    EXPECT_EQ(150, rules_.heals(Treatment::Stimpack, {100, 50, 1, 0, 0}));
    EXPECT_EQ(200, rules_.heals(Treatment::Stimpack, {100, 100, 1, 0, 0}));
    // no place makes less of a stimpack, a camp does of a wound pack
    EXPECT_EQ(200, rules_.heals(Treatment::Stimpack, {100, 100, 0, 0, 0}));
    EXPECT_EQ(130, rules_.heals(Treatment::WoundPack, {100, 100, .65, 0, 0}));
    // three times the injury treatment off the bleeding
    EXPECT_EQ(120, rules_.heals(Treatment::FirstAid, {0, 40, 0, 1000, 0}));
}

TEST_F(MedicineRulesTest, WhatNeedsNoMedicine) {
    EXPECT_EQ(75, rules_.heals(Treatment::TendDamage, {0, 0, 1, 0, 0}));
    EXPECT_EQ(100, rules_.heals(Treatment::TendDamage, {0, 0, 1, 0, .9999}));
    EXPECT_EQ(400, rules_.heals(Treatment::QuickHeal, {0, 0, 1, 0, 0}));
    EXPECT_EQ(1000, rules_.heals(Treatment::QuickHeal, {0, 0, 1, 0, 1}));
    EXPECT_EQ(1, rules_.heals(Treatment::TendWound, {0, 0, 1, 0, 0}));
    EXPECT_EQ(45, rules_.heals(Treatment::TendWound, {0, 125, 1, 0, .9999}));
    // never for nothing
    EXPECT_EQ(1, rules_.heals(Treatment::TendWound, {0, 0, .65, 1000, 0}));
}

TEST_F(MedicineRulesTest, BattleFatigueOfThePatient) {
    // "1000 Battle Fatigue ... reduced by 75%", 500 by 25%, below 250 not at all
    EXPECT_EQ(100, rules_.heals(Treatment::Stimpack, {100, 0, 1, 250, 0}));
    EXPECT_EQ(75, rules_.heals(Treatment::Stimpack, {100, 0, 1, 500, 0}));
    EXPECT_EQ(25, rules_.heals(Treatment::WoundPack, {100, 0, 1, 1000, 0}));
    EXPECT_EQ(400, rules_.heals(Treatment::QuickHeal, {0, 0, 1, 1000, 0}));
}

TEST_F(MedicineRulesTest, WhatHealingCosts) {
    HealingCost cost;
    ASSERT_TRUE(rules_.healingCost(Treatment::Stimpack, 0, cost));
    EXPECT_EQ(140, cost.mind);
    EXPECT_EQ(0, cost.wounds + cost.fatigue);
    ASSERT_TRUE(rules_.healingCost(Treatment::TendWound, 0, cost));
    EXPECT_EQ(500, cost.mind);
    EXPECT_EQ(5, cost.wounds);
    EXPECT_EQ(2, cost.fatigue);
    ASSERT_TRUE(rules_.healingCost(Treatment::QuickHeal, 1000, cost));
    EXPECT_EQ(1000, cost.mind);
    EXPECT_EQ(10, cost.wounds);
}

TEST_F(MedicineRulesTest, HealMindCostsTheHealerMore) {
    // "430"; "000 BF: 40 mind wounds, 100 BF: 80, 200 BF: 120, 300 BF: 160", and 9 battle fatigue (wiki)
    HealingCost cost;
    for (int fatigue : { 0, 100, 200, 300 }) {
        ASSERT_TRUE(rules_.healingCost(Treatment::HealMind, fatigue, cost));
        EXPECT_EQ(430, cost.mind);
        EXPECT_EQ(40 + 40 * fatigue / 100, cost.mindWounds) << fatigue;
        EXPECT_EQ(cost.mindWounds, cost.wounds);
        EXPECT_EQ(9, cost.fatigue);
    }
    // "up to 1200 mind", whatever the patient's battle fatigue
    EXPECT_EQ(1200, rules_.heals(Treatment::HealMind, {0, 100, 0, 1000, .5}));
    EXPECT_EQ(860, rules_.heals(Treatment::HealMind, {0, 15, 1, 0, 0}));
    EXPECT_EQ(0, rules_.healingExperience(Treatment::HealMind, 1200));
}

TEST_F(MedicineRulesTest, ThrownMedicine) {
    // "((stimpack power) * (1 + (CM effectiveness) / 100))", less with battle fatigue, the same everywhere
    EXPECT_EQ(300, rules_.heals(Treatment::RangedStimpack, {200, 50, 0, 0, 0}));
    EXPECT_EQ(300, rules_.heals(Treatment::AreaStimpack, {200, 50, 1.1, 0, 0}));
    EXPECT_EQ(150, rules_.heals(Treatment::AreaStimpack, {200, 0, 0, 500, 0}));
    EXPECT_EQ(300, rules_.healingExperience(Treatment::AreaStimpack, 1200));
    EXPECT_NEAR(4, rules_.healingWait(Treatment::RangedStimpack, 100, 0), .001);
    EXPECT_NEAR(9.5, rules_.healingWait(Treatment::HealMind, 5, 0), .001);

    // a pack of 48 m at most, 64 m with any skill
    EXPECT_EQ(48, rules_.most("examine_heal_range"));
    EXPECT_NEAR(21, rules_.healingRange(20, 5), .001);
    EXPECT_NEAR(64, rules_.healingRange(48, 100), .001);
}

TEST_F(MedicineRulesTest, HowLongAHealerWaits) {
    EXPECT_NEAR(9.5, rules_.healingWait(Treatment::Stimpack, 5, 0), .001);
    EXPECT_NEAR(4, rules_.healingWait(Treatment::FirstAid, 75, 0), .001);
    EXPECT_NEAR(5, rules_.healingWait(Treatment::QuickHeal, 0, 50), .001);
    // "4 seconds is the absolute minimum for injury healing actions"
    EXPECT_NEAR(4, rules_.healingWait(Treatment::Stimpack, 60, 60), .001);
    // "10 seconds at Novice medic and decreases to about 6 seconds at master doctor"
    EXPECT_NEAR(10, rules_.healingWait(Treatment::TendWound, 0, 0), .001);
    EXPECT_NEAR(6, rules_.healingWait(Treatment::WoundPack, 100, 0), .001);
    EXPECT_NEAR(3, rules_.healingWait(Treatment::WoundPack, 100, 50), .001);
    EXPECT_NEAR(1, rules_.healingWait(Treatment::WoundPack, 100, 90), .001);
}

TEST_F(MedicineRulesTest, FireBlanket) {
    // 500 off a tick of 1000 leaves 500; with wound treatment 100 nothing
    EXPECT_EQ(500, rules_.heals(Treatment::FireBlanket, {500, 0, 0, 1000, 0}));
    EXPECT_EQ(1000, rules_.heals(Treatment::FireBlanket, {500, 100, .65, 1000, 0}));
    HealingCost cost;
    ASSERT_TRUE(rules_.healingCost(Treatment::FireBlanket, 0, cost));
    EXPECT_EQ(200, cost.mind);
    EXPECT_EQ(0, cost.wounds + cost.fatigue + cost.mindWounds);
    EXPECT_NEAR(4, rules_.healingWait(Treatment::FireBlanket, 100, 0), .001);
    EXPECT_EQ(300, rules_.healingExperience(Treatment::FireBlanket, 300));
}

TEST_F(MedicineRulesTest, HowItGoesOnOverTime) {
    using common::LastingKind;
    LastingTicks ticks;
    // a bowcaster's poison of 734 for 196 s
    ASSERT_TRUE(rules_.lasting(LastingKind::Poison, 734, 196, 0, ticks));
    EXPECT_EQ(19, ticks.count);
    EXPECT_EQ(10, ticks.interval);
    EXPECT_EQ(0, ticks.wound + ticks.fatigue + ticks.damageGrows + ticks.woundsGrow);
    // a creature's, every 20 s for two minutes
    ASSERT_TRUE(rules_.lasting(LastingKind::Poison, 60, 120, 20, ticks));
    EXPECT_EQ(6, ticks.count);
    EXPECT_EQ(20, ticks.interval);
    // a nightsister lance's disease of 40 for 20 minutes
    ASSERT_TRUE(rules_.lasting(LastingKind::Disease, 40, 1200, 0, ticks));
    EXPECT_EQ(30, ticks.count);
    EXPECT_EQ(40, ticks.interval);
    EXPECT_EQ(40, ticks.wound);
    EXPECT_NEAR(3, ticks.fatigue, .001);
    EXPECT_EQ(1, ticks.damageGrows);
    EXPECT_EQ(1, ticks.woundsGrow);
    // another lance's fire of 360
    ASSERT_TRUE(rules_.lasting(LastingKind::Fire, 360, 466, 0, ticks));
    EXPECT_EQ(46, ticks.count);
    EXPECT_NEAR(7.2, ticks.wound, .001);
    EXPECT_NEAR(27, ticks.fatigue, .001);
    EXPECT_EQ(0, ticks.damageGrows);
    EXPECT_EQ(1, ticks.woundsGrow);
    ASSERT_TRUE(rules_.lasting(LastingKind::Bleeding, 200, 120, 0, ticks));
    EXPECT_EQ(6, ticks.count);
    EXPECT_EQ(20, ticks.interval);
    EXPECT_NEAR(6.67, ticks.wound, .01);
    // one tick at least
    ASSERT_TRUE(rules_.lasting(LastingKind::Disease, 40, 10, 0, ticks));
    EXPECT_EQ(1, ticks.count);
}

TEST_F(MedicineRulesTest, WhetherItTakesHold) {
    EXPECT_NEAR(95, rules_.lastingChance(100, {}), .001);
    EXPECT_NEAR(75, rules_.lastingChance(100, {50}), .001);
    EXPECT_NEAR(50, rules_.lastingChance(100, {0, 100}), .001);
    EXPECT_NEAR(5, rules_.lastingChance(100, {400}), .001);
    EXPECT_NEAR(95, rules_.lastingChance(0, {}), .001);
    EXPECT_NEAR(5, rules_.lastingChance(0, {50}), .001);
    // each source rolls for itself
    EXPECT_NEAR(25, rules_.lastingChance(100, {100, 100}), .001);
    EXPECT_NEAR(5, rules_.lastingChance(100, {200, 200}), .001);
    // Cho-Nor-Hoola: so many percent less often
    EXPECT_NEAR(80, rules_.lastingChance(100, {0, 0, 20}), .001);
    EXPECT_NEAR(40, rules_.lastingChance(100, {0, 100, 20}), .001);
    EXPECT_NEAR(95, rules_.lastingChance(100, {0, 0, 3}), .001);
}

TEST_F(MedicineRulesTest, FoodAgainstPoisonAndDisease) {
    const Meal meal = eat({{"poison_disease_resist_eff", "14"}, {"duration", "1200"}, {"stomach_food", "10"}});
    EXPECT_EQ("", meal.refused);
    EXPECT_EQ("food.poison_disease_resist_eff", meal.family);
    EXPECT_EQ((Amounts{{"poison_disease_resist_eff", 14}}), meal.amounts);
    EXPECT_EQ(1200, meal.lasts);
    EXPECT_EQ(90, eat({{"poison_disease_resist_eff", "140"}, {"duration", "1200"}}).amounts.at("poison_disease_resist_eff"));
}

TEST_F(MedicineRulesTest, CuresAndPacksAgainstPoison) {
    // "[cure effectiveness] x (1 + (wound treatment mod / 100))"; an area cure is only as good as it is
    EXPECT_EQ(300, rules_.heals(Treatment::Cure, {200, 50, 0, 1000, 0}));
    EXPECT_EQ(200, rules_.heals(Treatment::AreaCure, {200, 50, 0, 1000, 0}));
    EXPECT_EQ(177, rules_.heals(Treatment::ResistPack, {177, 100, .65, 1000, 0}));
    for (Treatment treatment : { Treatment::Cure, Treatment::AreaCure, Treatment::ResistPack }) {
        HealingCost cost;
        ASSERT_TRUE(rules_.healingCost(treatment, 100, cost));
        EXPECT_EQ(140, cost.mind);
        EXPECT_EQ(0, cost.wounds + cost.fatigue + cost.mindWounds);
        // on the timer of the injuries, what makes resistant on that of the wounds
        EXPECT_NEAR(treatment == Treatment::ResistPack ? 6 : 4, rules_.healingWait(treatment, 100, 0), .001);
        EXPECT_EQ(treatment == Treatment::ResistPack ? 0 : 60, rules_.healingExperience(treatment, 60));
    }
}

TEST_F(MedicineRulesTest, WhatDoctorsEnhance) {
    // "900 x 1.1 x [(100+100+25)/100]" = 2227, the doctors' example of 2004 without a city's bonus
    EXPECT_EQ(2228, rules_.heals(Treatment::EnhancePack, {900, 125, 1.1, 0, 0}));
    // "At 500 Battle Fatigue buff performance is reduced by 25%"
    EXPECT_EQ(1500, rules_.heals(Treatment::EnhancePack, {1000, 100, 1, 500, 0}));
    // on the timer of the wounds, a point of experience for every two
    EXPECT_NEAR(6, rules_.healingWait(Treatment::EnhancePack, 100, 0), .001);
    EXPECT_EQ(300, rules_.healingExperience(Treatment::EnhancePack, 600));
    EXPECT_NEAR(4, rules_.healingWait(Treatment::StatePack, 100, 0), .001);
    EXPECT_EQ(0, rules_.healingExperience(Treatment::StatePack, 1));
}

TEST_F(MedicineRulesTest, WhoIsRevived) {
    // between 1 and 50 percent, never nothing
    EXPECT_EQ(10, rules_.heals(Treatment::Revive, {1000, 0, 0, 0, 0}));
    EXPECT_NEAR(500, rules_.heals(Treatment::Revive, {1000, 0, 0, 0, .9999}), 1);
    EXPECT_EQ(1, rules_.heals(Treatment::ReviveWounds, {3, 0, 0, 0, 0}));
    EXPECT_EQ(0, rules_.heals(Treatment::ReviveWounds, {0, 0, 0, 0, .5}));
    EXPECT_EQ(700 + 187, rules_.healingExperience(Treatment::Revive, 750));
    EXPECT_EQ(250, rules_.healingExperience(Treatment::ReviveWounds, 100));
    EXPECT_EQ(60, rules_.figure("groggy_seconds"));
    EXPECT_EQ(0, rules_.figure("no such figure"));
}

TEST_F(MedicineRulesTest, WhatCombatMedicsThrow) {
    EXPECT_EQ(600, rules_.heals(Treatment::ApplyPoison, {300, 100, 0, 1000, 0}));
    EXPECT_EQ(90, rules_.heals(Treatment::ApplyDisease, {60, 50, 0, 0, 0}));
    EXPECT_EQ(600, rules_.healingExperience(Treatment::ApplyPoison, 600));
    EXPECT_NEAR(4, rules_.healingWait(Treatment::ApplyPoison, 100, 0), .001);
}

// Exceptional and legendary weapons with a limited number of uses, as players had them ("Exceptional Items Reference
// Lists", wiki): kind, pool, strength, seconds, potency.
TEST_F(MedicineRulesTest, WhatWeaponsDoOverTime) {
    using common::LastingKind;
    const struct { LastingKind kind; uint8_t bar; int strength; double seconds; double potency; const char* source; int ticks; double chance; } kWeapons[] = {
        { LastingKind::Poison,  0, 734,  196,  253, "energy",    19,  80.2 },   // bowcaster
        { LastingKind::Poison,  3, 623,  347,  27,  "kinetic",   34,  5 },      // vibro axe
        { LastingKind::Poison,  6, 857,  603,  89,  "kinetic",   60,  43.8 },   // reinforced combat staff
        { LastingKind::Disease, 0, 40,   1200, 70,  "electricity", 30, 28.6 },  // nightsister lance
        { LastingKind::Fire,    6, 360,  466,  99,  "electricity", 46, 49.5 },
        { LastingKind::Poison,  0, 1474, 1627, 447, "kinetic",   162, 88.8 },   // legendary vibro axe
    };
    common::LastingList list;
    for (const auto& weapon : kWeapons) {
        LastingTicks ticks;
        ASSERT_TRUE(rules_.lasting(weapon.kind, weapon.strength, weapon.seconds, 0, ticks));
        EXPECT_EQ(weapon.ticks, ticks.count);
        // whom a doctor has given 100
        EXPECT_NEAR(weapon.chance, rules_.lastingChance(weapon.potency, {0, 100}), .1);
        common::Lasting lasting;
        lasting.kind = weapon.kind;
        lasting.bar = weapon.bar;
        lasting.damage = weapon.strength;
        lasting.interval = static_cast<uint64_t>(ticks.interval * 1000);
        lasting.ticks = ticks.count;
        lasting.source = weapon.source;
        lasting.attacker = 1;
        EXPECT_NE(common::LastingMeeting::TooWeak, common::AddLasting(list, lasting));
    }
    // all at once, and still there after a login
    ASSERT_EQ(6u, list.size());
    EXPECT_EQ(6u, common::ReadLasting(common::WriteLasting(list, 0), 0).size());
}

TEST_F(MedicineRulesTest, HealingExperience) {
    // "600 action damage and 600 health damage healed ... 300 medical experience"
    EXPECT_EQ(300, rules_.healingExperience(Treatment::Stimpack, 1200));
    EXPECT_EQ(37, rules_.healingExperience(Treatment::WoundPack, 15));
    EXPECT_EQ(0, rules_.healingExperience(Treatment::TendDamage, 100));
    EXPECT_EQ(0, rules_.healingExperience(Treatment::QuickHeal, 1000));
}

TEST_F(MedicineRulesTest, PlacesForWounds) {
    EXPECT_EQ(1, rules_.placeRating(HealingSite::Building, "object/building/naboo/shared_hospital_naboo.iff"));
    EXPECT_EQ(0, rules_.placeRating(HealingSite::Building, "object/building/tatooine/shared_cantina_tatooine.iff"));
    EXPECT_EQ(1, rules_.placeRating(HealingSite::PlayerBuilding, "object/building/player/shared_player_house_tatooine_small_style_01.iff"));
    EXPECT_EQ(0, rules_.placeRating(HealingSite::Outdoors, ""));
    const double ratings[] = {.65, .65, .75, .85, .95, 1};
    for (int grade = 0; grade < 6; ++grade) {
        EXPECT_NEAR(ratings[grade], rules_.placeRating(HealingSite::Camp,
            "object/building/poi/shared_scout_camp_s" + std::to_string(grade) + ".iff"), .001);
    }
    EXPECT_NEAR(.65, rules_.placeRating(HealingSite::Camp, "object/building/poi/shared_scout_camp_s9.iff"), .001);
}

}
