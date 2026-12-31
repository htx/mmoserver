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

#include <gtest/gtest.h>

#include "Common/VisibilityRules.h"

using namespace common;

TEST(VisibilityRulesTests, ViewersCountByTheirSide)
{
    EXPECT_DOUBLE_EQ(1.0, ViewerShare("rebel", "imperial"));
    EXPECT_DOUBLE_EQ(0.25, ViewerShare("rebel", "rebel"));
    EXPECT_DOUBLE_EQ(0.5, ViewerShare("rebel", "neutral"));
    // To somebody of no side everybody is neutral.
    EXPECT_DOUBLE_EQ(0.5, ViewerShare("neutral", "imperial"));
    EXPECT_DOUBLE_EQ(0.5, ViewerShare("", ""));
}

TEST(VisibilityRulesTests, ItFadesWithinThreeWeeks)
{
    const VisibilityRules rules;
    const int64_t week = 7 * 86400;
    EXPECT_DOUBLE_EQ(1000, VisibilityAfter(rules, 1000, 0));
    EXPECT_DOUBLE_EQ(1000, VisibilityAfter(rules, 5000, 0));
    EXPECT_NEAR(666.7, VisibilityAfter(rules, 1000, week), 0.1);
    EXPECT_DOUBLE_EQ(0, VisibilityAfter(rules, 1000, 3 * week));
    EXPECT_DOUBLE_EQ(0, VisibilityAfter(rules, 10, 100 * week));
    EXPECT_DOUBLE_EQ(500, VisibilityAfter(rules, 500, -60));		// a clock that was set back
}

TEST(VisibilityRulesTests, HuntersSeeTheMoreVisibleMoreOften)
{
    const VisibilityRules rules;
    EXPECT_DOUBLE_EQ(0, ListedChance(rules, 249));
    EXPECT_DOUBLE_EQ(0.25, ListedChance(rules, 250));
    EXPECT_DOUBLE_EQ(1, ListedChance(rules, 1000));
}

TEST(VisibilityRulesTests, WhatAJediIsWorth)
{
    EXPECT_EQ(25000, JediWorth(0, -1, false));
    EXPECT_EQ(25000, JediWorth(24, -1, false));
    EXPECT_EQ(100000, JediWorth(100, -1, false));
    EXPECT_EQ(250000, JediWorth(400, -1, false));
    EXPECT_EQ(25000, JediWorth(250, -1, true));
    // One of a council, and "over 750,000" for its leader.
    EXPECT_EQ(50000, JediWorth(24, 0, false));
    EXPECT_EQ(250000, JediWorth(250, 0, false));
    EXPECT_EQ(800000, JediWorth(250, 11, false));
    EXPECT_EQ(50000, JediWorth(250, 11, true));
}

TEST(VisibilityRulesTests, WhatHeLoses)
{
    EXPECT_EQ(50000, HuntedLoss(25000));
    EXPECT_EQ(200000, HuntedLoss(100000));
    EXPECT_EQ(500000, HuntedLoss(800000));
}
