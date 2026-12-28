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

#include "Common/PartAnalysis.h"

#include <gtest/gtest.h>

using namespace common;

namespace {

double resultOf(const std::vector<AnalysedValue>& values, const std::string& name)
{
    for (const AnalysedValue& value : values)
    {
        if (value.name == name) return value.result;
    }
    return -1;
}

}  // namespace

// The example of the wiki: two plates of level 2.
TEST(PartAnalysisTest, TheBestOfEachAndALittleMore)
{
    const auto values = analyseParts({{{"mass", 2016}, {"armorhpmax", 200}}, {{"mass", 4210}, {"armorhpmax", 610}}}, 2, "arm_0");
    EXPECT_NEAR(1975.68, resultOf(values, "mass"), 0.001);
    EXPECT_NEAR(622.2, resultOf(values, "armorhpmax"), 0.001);
}

TEST(PartAnalysisTest, TheBonusGrowsWithTheLevel)
{
    const int expected[] = {1, 2, 2, 3, 3, 4, 4, 5, 5, 6};
    for (int level = 1; level <= 10; ++level) EXPECT_EQ(expected[level - 1], analysisBonus(level)) << level;
}

TEST(PartAnalysisTest, ADroidInterfaceIsBetterWhenItIsFaster)
{
    EXPECT_NEAR(19.6, resultOf(analyseParts({{{"droid_command_speed", 30}}, {{"droid_command_speed", 20}}}, 2, "ddi_0"), "droid_command_speed"), 0.001);
}

TEST(PartAnalysisTest, WhatACapacitorTakesGetsNoBonus)
{
    const auto values = analyseParts({{{"energy_maintenance", 1000}, {"cap_max_energy", 500}}}, 1, "cap_0");
    EXPECT_NEAR(1000, resultOf(values, "energy_maintenance"), 0.001);
    EXPECT_NEAR(505, resultOf(values, "cap_max_energy"), 0.001);
}

TEST(PartAnalysisTest, EveryPartHasItsSkill)
{
    EXPECT_EQ("engineering_reverse", analysisSkill("arm_0"));
    EXPECT_EQ("defense_reverse", analysisSkill("wpn_0"));
    EXPECT_EQ("", analysisSkill("wpn_1"));
}
