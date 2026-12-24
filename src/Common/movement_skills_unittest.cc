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

#include "Common/MovementSkills.h"

namespace {

TEST(MovementSkillsTest, UphillFromAlmostNothingToFullSpeedAt50) {
    EXPECT_FLOAT_EQ(0.0125f, common::UphillSpeed(0, 0.0125f));
    EXPECT_NEAR(0.40750f, common::UphillSpeed(20, 0.0125f), 1e-5);  // Exploration I
    EXPECT_FLOAT_EQ(1.0f, common::UphillSpeed(50, 0.0125f));        // Master Scout
    EXPECT_FLOAT_EQ(1.0f, common::UphillSpeed(140, 0.0125f));
    EXPECT_FLOAT_EQ(0.0125f, common::UphillSpeed(-10, 0.0125f));
}

TEST(MovementSkillsTest, CrawlingOnlyGetsFasterAbove50) {
    EXPECT_FLOAT_EQ(1.0f, common::CrawlSpeed(0, 1.0f, 5.75f));
    EXPECT_FLOAT_EQ(1.0f, common::CrawlSpeed(50, 1.0f, 5.75f));
    EXPECT_FLOAT_EQ(3.375f, common::CrawlSpeed(75, 1.0f, 5.75f));
    EXPECT_FLOAT_EQ(5.75f, common::CrawlSpeed(100, 1.0f, 5.75f));
    EXPECT_FLOAT_EQ(5.75f, common::CrawlSpeed(155, 1.0f, 5.75f));
}

TEST(MovementSkillsTest, BurstRunCostsLessByThePercentageAndNeverGives) {
    EXPECT_EQ(330, common::BurstRunCost(330, 0));
    EXPECT_EQ(165, common::BurstRunCost(330, 50));  // Master Scout
    EXPECT_EQ(85, common::BurstRunCost(170, 50));
    EXPECT_EQ(0, common::BurstRunCost(330, 100));
    EXPECT_EQ(0, common::BurstRunCost(330, 140));
    EXPECT_EQ(330, common::BurstRunCost(330, -5));
    EXPECT_EQ(0, common::BurstRunCost(0, 20));
}

}  // namespace
