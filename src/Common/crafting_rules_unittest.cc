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

#include "Common/CraftingRules.h"

using common::CriticalFailureChance;

TEST(CraftingRulesTest, CriticalFailuresAreRareAndRarerWithSkill)
{
    EXPECT_DOUBLE_EQ(5, CriticalFailureChance(0));
    EXPECT_NEAR(4.36, CriticalFailureChance(20), 0.001);    // a novice artisan
    EXPECT_NEAR(1.8, CriticalFailureChance(100), 0.001);
    EXPECT_DOUBLE_EQ(1, CriticalFailureChance(125));
    EXPECT_DOUBLE_EQ(1, CriticalFailureChance(400));
    EXPECT_DOUBLE_EQ(5, CriticalFailureChance(-30));
}

TEST(CraftingRulesTest, TheForceCanKeepThemAway)
{
    EXPECT_DOUBLE_EQ(3, CriticalFailureChance(0, 2));
    EXPECT_DOUBLE_EQ(0, CriticalFailureChance(100, 10));
    EXPECT_DOUBLE_EQ(5, CriticalFailureChance(0, -4));
}
