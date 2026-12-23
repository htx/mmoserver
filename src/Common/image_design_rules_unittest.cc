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

#include "Common/ImageDesignRules.h"

using namespace common;

TEST(ImageDesignRulesTest, ASliderGoesFromEndToEnd) {
    EXPECT_EQ(0, DesignSliderValue(0.0f, 0, 255));
    EXPECT_EQ(128, DesignSliderValue(0.5f, 0, 255));
    EXPECT_EQ(255, DesignSliderValue(0.999f, 0, 255));
    EXPECT_EQ(255, DesignSliderValue(1.0f, 0, 255));
    EXPECT_EQ(0, DesignSliderValue(1.0f, 0, 0));
}

TEST(ImageDesignRulesTest, ASliderInStepsHitsEveryStep) {
    for (int32_t top = 1; top <= 30; ++top) {
        for (int32_t step = 0; step <= top; ++step) {
            EXPECT_EQ(step, DesignSliderValue(static_cast<float>(step) / static_cast<float>(top), 0, top)) << top;
        }
    }
}

TEST(ImageDesignRulesTest, TheMiddleOfAPairIsNeither) {
    const DesignPair middle = DesignPairValues(0.5f, 255);
    EXPECT_EQ(0, middle.left);
    EXPECT_EQ(0, middle.right);
    const DesignPair least = DesignPairValues(0.0f, 255);
    EXPECT_EQ(255, least.left);
    EXPECT_EQ(0, least.right);
    const DesignPair most = DesignPairValues(1.0f, 255);
    EXPECT_EQ(0, most.left);
    EXPECT_EQ(255, most.right);
    const DesignPair more = DesignPairValues(0.75f, 255);
    EXPECT_EQ(0, more.left);
    EXPECT_EQ(128, more.right);
}

TEST(ImageDesignRulesTest, TheChestRunsTheOtherWay) {
    EXPECT_EQ(155, DesignChestValue(0.0f));
    EXPECT_EQ(0, DesignChestValue(0.5f));
    EXPECT_EQ(-155, DesignChestValue(1.0f));
}

TEST(ImageDesignRulesTest, MenAndWomenDifferInHeight) {
    EXPECT_FLOAT_EQ(0.89f, DesignScale(*FindDesignHeight("human_male"), 0.0f));
    EXPECT_FLOAT_EQ(1.08f, DesignScale(*FindDesignHeight("human_female"), 1.0f));
    EXPECT_FLOAT_EQ(1.18f, DesignScale(*FindDesignHeight("wookiee_female"), 10.0f / 17.0f));
    EXPECT_EQ(nullptr, FindDesignHeight("hutt_male"));
}

TEST(ImageDesignRulesTest, StatTargetsAreNineNumbers) {
    Stats stats;
    ASSERT_TRUE(ReadStatTargets("1 2 3 4 5 6 7 8 9 0", stats));
    EXPECT_EQ((Stats{{ 1, 2, 3, 4, 5, 6, 7, 8, 9 }}), stats);
    EXPECT_TRUE(ReadStatTargets(" 1 2 3 4 5 6 7 8 9 ", stats));
    EXPECT_FALSE(ReadStatTargets("", stats));
    EXPECT_FALSE(ReadStatTargets("1 2 3 4 5 6 7 8", stats));
    EXPECT_FALSE(ReadStatTargets("1 2 3 4 5 6 7 8 x", stats));
    EXPECT_FALSE(ReadStatTargets("1 2 3 4 5 6 7 8 9 0 1", stats));
    EXPECT_FALSE(ReadStatTargets("1 2 3 4 5 6 7 8 4294967297", stats));
}

TEST(ImageDesignRulesTest, TargetsStayWithinTheSpeciesAndTheSum) {
    const StatLimits ithorian = { {{ 300, 300, 300, 600, 300, 300, 400, 400, 300 }}, {{ 1400, 600, 500, 1100, 750, 500, 1300, 600, 500 }} };
    const Stats medic = {{ 600, 300, 300, 700, 300, 450, 1300, 800, 550 }};
    EXPECT_TRUE(MayHaveStats(medic, medic, ithorian));          // focus and willpower start too high

    Stats targets = medic;
    targets[7] = 600;
    EXPECT_FALSE(MayHaveStats(targets, medic, ithorian));       // 200 left over
    targets[0] += 200;
    EXPECT_TRUE(MayHaveStats(targets, medic, ithorian));
    targets[7] = 601;
    targets[0] -= 1;
    EXPECT_TRUE(MayHaveStats(targets, medic, ithorian));
    EXPECT_FALSE(MayHaveStats(targets, {{ 800, 300, 300, 700, 300, 450, 1300, 600, 550 }}, ithorian));  // not any more

    targets = medic;
    targets[1] = -1000;
    targets[0] += 1300;
    EXPECT_FALSE(MayHaveStats(targets, medic, ithorian));
    targets.fill(2147483647);
    EXPECT_FALSE(MayHaveStats(targets, medic, ithorian));
}
