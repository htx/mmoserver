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

#include "Common/FoodRules.h"

using common::CraftedFoodValue;
using common::FoodAdditives;

TEST(FoodRulesTest, DigestsAPointEvery18Seconds)
{
    EXPECT_DOUBLE_EQ(90, common::Digested(100, 180));
    EXPECT_DOUBLE_EQ(0, common::Digested(100, 1800));
    EXPECT_DOUBLE_EQ(0, common::Digested(20, 86400));
    EXPECT_DOUBLE_EQ(20, common::Digested(20, -5));
}

TEST(FoodRulesTest, ExactlyFullIsAllowed)
{
    EXPECT_TRUE(common::FitsIntoStomach(0, 100));
    EXPECT_TRUE(common::FitsIntoStomach(80, 20));
    EXPECT_FALSE(common::FitsIntoStomach(80, 21));
    EXPECT_FALSE(common::FitsIntoStomach(99.5, 1));
    EXPECT_EQ(100u, common::ShownFilling(100));
    EXPECT_EQ(100u, common::ShownFilling(99.2));
    EXPECT_EQ(1u, common::ShownFilling(0.1));
    EXPECT_EQ(0u, common::ShownFilling(0));
}

TEST(FoodRulesTest, PercentLess)
{
    EXPECT_DOUBLE_EQ(83, common::PercentLess(100, 17));
    EXPECT_DOUBLE_EQ(0, common::PercentLess(100, 130));
    EXPECT_DOUBLE_EQ(100, common::PercentLess(100, -5));
}

TEST(FoodRulesTest, BleedingEndsSooner)
{
    // 6 ticks to come, 120 s: 102 s are left, so 5
    EXPECT_EQ(5, common::TicksInLessTime(6, 20000, 20000, 15));
    EXPECT_EQ(6, common::TicksInLessTime(6, 20000, 20000, 0));
    EXPECT_EQ(3, common::TicksInLessTime(6, 1000, 20000, 50));
    EXPECT_EQ(0, common::TicksInLessTime(1, 20000, 20000, 15));
    EXPECT_EQ(0, common::TicksInLessTime(6, 20000, 20000, 100));
}

TEST(FoodRulesTest, DosesAndContainers)
{
    // Chef FAQ 3
    FoodAdditives glass;
    glass.doses = 1.5;
    EXPECT_EQ(9, CraftedFoodValue("counter_uses_remaining", 6.9, glass));
    EXPECT_EQ(10, CraftedFoodValue("counter_uses_remaining", 7.0, glass));
    EXPECT_EQ(12, CraftedFoodValue("counter_uses_remaining", 8.2, glass));
    // "both a +150 quantity tissue ... and a cask ... 7.5x"
    FoodAdditives cask;
    cask.doses = 3 * 2.5;
    EXPECT_EQ(45, CraftedFoodValue("counter_uses_remaining", 6, cask));
    EXPECT_EQ(1, CraftedFoodValue("counter_uses_remaining", 0.2, FoodAdditives()));
}

TEST(FoodRulesTest, FillingFlavorNutrition)
{
    FoodAdditives additives;
    additives.filling = 35;
    additives.flavor = 50;
    additives.nutrition = 75;
    EXPECT_EQ(26, CraftedFoodValue("stomach_food", 40, additives));
    EXPECT_EQ(29, CraftedFoodValue("stomach_food", 28.1, FoodAdditives()));
    EXPECT_EQ(350, CraftedFoodValue("attr_health", 200, additives));
    EXPECT_EQ(2700, CraftedFoodValue("duration", 1800, additives));
    EXPECT_EQ(33, CraftedFoodValue("mitigate_damage_dur", 22, additives));
    EXPECT_EQ(60, CraftedFoodValue("burst_run_v2", 40, additives));
    EXPECT_EQ(84, CraftedFoodValue("burst_run_v1", 48, additives));
    EXPECT_EQ(8, CraftedFoodValue("slope_move", 7.5, FoodAdditives()));
}
