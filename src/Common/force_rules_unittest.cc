/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "Common/ForceRules.h"

#include <gtest/gtest.h>

using namespace common;

TEST(ForceRulesTest, DefenseIsAllThatHelps)
{
    EXPECT_DOUBLE_EQ(77.5, ForceHitChance(10, 0));      // a novice
    EXPECT_DOUBLE_EQ(100, ForceHitChance(110, 0));      // a master
    EXPECT_DOUBLE_EQ(52.5, ForceHitChance(110, 100));   // against a master defender
    EXPECT_DOUBLE_EQ(5, ForceHitChance(0, 1000));
}

TEST(ForceRulesTest, HealingCostsWhatItHeals)
{
    EXPECT_EQ(340, ForceShare(340, 1500, 1500));
    EXPECT_EQ(114, ForceShare(340, 500, 1500));         // rounded up
    EXPECT_EQ(1, ForceShare(15, 1, 250));
    EXPECT_EQ(340, ForceShare(340, 9000, 1500));
    EXPECT_EQ(0, ForceShare(340, 0, 1500));
    EXPECT_EQ(0, ForceShare(340, 10, 0));
}

TEST(ForceRulesTest, ComesBackInTicksOfFive)
{
    double carry = 0;
    int all = 0;
    for (int second = 0; second < 10; ++second)
    {
        const int now = ForceRegained(carry, 74, 1);
        EXPECT_EQ(0, now % 5);
        all += now;
    }
    EXPECT_EQ(70, all);
    EXPECT_NEAR(4, carry, 1e-9);
    carry = 0;
    EXPECT_EQ(0, ForceRegained(carry, 1, 1));           // a padawan: five points in fifty seconds
    EXPECT_EQ(0, ForceRegained(carry, -20, 10));
}

TEST(ForceRulesTest, WhatChangesTheFlow)
{
    ForceFlow flow;
    flow.skill = 74;
    EXPECT_DOUBLE_EQ(74, ForceRegenRate(flow));
    flow.robe = 10;
    EXPECT_DOUBLE_EQ(84, ForceRegenRate(flow));
    flow.meditates = true;
    EXPECT_DOUBLE_EQ(252, ForceRegenRate(flow));
    flow.exhausted = true;
    EXPECT_DOUBLE_EQ(126, ForceRegenRate(flow));
    flow.down = true;
    EXPECT_DOUBLE_EQ(0, ForceRegenRate(flow));
}

TEST(ForceRulesTest, WeakenAddsUp)
{
    const std::vector<int32_t> steps = WeakenSteps(500, {0, .99, .5, .1, .7, .3});
    ASSERT_EQ(6u, steps.size());
    int all = 0;
    for (int32_t step : steps)
    {
        EXPECT_GT(step, 0);
        all += step;
    }
    EXPECT_EQ(500, all);
    EXPECT_TRUE(WeakenSteps(500, {}).empty());
}

TEST(ForceRulesTest, LevelAndWhatDyingCosts)
{
    EXPECT_EQ(-1, DisciplineLevel({}));
    EXPECT_EQ(-1, DisciplineLevel({"combat_brawler_novice", "force_title_jedi_rank_02", "force_sensitive_combat_prowess_melee_speed_04"}));
    EXPECT_EQ(0, DisciplineLevel({"force_discipline_powers_novice"}));
    EXPECT_EQ(3, DisciplineLevel({"force_discipline_powers_novice", "force_discipline_powers_lightning_03", "force_discipline_healing_damage_01"}));
    EXPECT_EQ(4, DisciplineLevel({"force_discipline_light_saber_master"}));
    EXPECT_EQ(4500, CloneLoss(-2));
    EXPECT_EQ(5000, CloneLoss(-1));
    EXPECT_EQ(15000, CloneLoss(0));
    EXPECT_EQ(200000, CloneLoss(4));
    EXPECT_EQ(200000, CloneLoss(9));
}

TEST(ForceRulesTest, WhatARankGives)
{
    EXPECT_EQ(2200, RankMore(1000, 120));       // the leader of the dark council
    EXPECT_EQ(1000, RankMore(1000, 0));
    EXPECT_EQ(100, RankCost(105, 5));
    EXPECT_EQ(55, RankCost(100, 80));
    EXPECT_EQ(1, RankCost(1, 80));
    EXPECT_EQ(0, RankCost(0, 80));
}
