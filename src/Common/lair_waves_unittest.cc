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

#include "Common/LairWaves.h"

using common::LairWaves;

TEST(LairWavesTest, TheFirstHitCallsAWaveOneByOne) {
    LairWaves waves;
    waves.start(3);
    EXPECT_FALSE(waves.due(100000, 0));             // nobody has touched it
    EXPECT_TRUE(waves.hit(9999, 10000, 1000, 0));
    EXPECT_FALSE(waves.hit(9000, 10000, 1500, 0));  // once
    EXPECT_FALSE(waves.due(5999, 0));
    EXPECT_TRUE(waves.due(6000, 10000));            // 5 s after the hit
    EXPECT_FALSE(waves.due(20999, 0));              // the next 15 s after it
    EXPECT_TRUE(waves.due(21000, 0));
    EXPECT_TRUE(waves.due(26000, 0));
    EXPECT_FALSE(waves.due(900000, 0));
}

TEST(LairWavesTest, LooksThatComeLateDoNotAddUp) {
    LairWaves waves;
    waves.start(5);
    waves.hit(9999, 10000, 0, 0);
    int out = 0;
    for (uint64_t now = 2500; now <= 50000; now += 3500) {      // 10 s apart on average
        out += waves.due(now, 5000);
    }
    EXPECT_EQ(5, out);
}

TEST(LairWavesTest, AnotherWaveAtHalfItsHealthAndNoMore) {
    LairWaves waves;
    waves.start(2);
    waves.hit(9000, 10000, 0, 0);
    EXPECT_FALSE(waves.hit(5001, 10000, 10, 0));
    EXPECT_TRUE(waves.hit(5000, 10000, 20, 0));     // while the first is still coming
    EXPECT_EQ(4, waves.toCome());
    EXPECT_FALSE(waves.hit(10, 10000, 30, 0));
    EXPECT_EQ(LairWaves::kWaves, waves.called());
}

TEST(LairWavesTest, AThirdOfTheDamageUntilTheFirstWaveIsOut) {
    LairWaves waves;
    waves.start(2);
    EXPECT_EQ(100, waves.takes(300));
    EXPECT_EQ(1, waves.takes(2));
    EXPECT_EQ(0, waves.takes(0));
    waves.hit(9000, 10000, 0, 0);
    EXPECT_TRUE(waves.due(5000, 0));
    EXPECT_EQ(100, waves.takes(300));
    EXPECT_TRUE(waves.due(10000, 0));
    EXPECT_EQ(300, waves.takes(300));
}

TEST(LairWavesTest, WhoComesOutTakesHealthButNeverTheLast) {
    LairWaves small, large;
    small.start(3);
    large.start(4);
    EXPECT_EQ(1000, small.cost(10000, 10000));
    EXPECT_EQ(500, large.cost(10000, 10000));
    EXPECT_EQ(299, small.cost(300, 10000));
    EXPECT_EQ(0, small.cost(1, 10000));
}

TEST(LairWavesTest, ALairWithoutWavesAndADestroyedOne) {
    LairWaves waves;
    waves.start(0);
    EXPECT_FALSE(waves.hit(10, 100, 0, 0));
    EXPECT_EQ(300, waves.takes(300));
    waves.start(3);
    waves.hit(50, 100, 0, 0);
    waves.stop();
    EXPECT_FALSE(waves.due(100000, 0));
    EXPECT_FALSE(waves.hit(0, 100, 0, 0));
}

TEST(LairWavesTest, TheBossComesOnceAtAFifthOfItsHealth) {
    LairWaves waves;
    waves.start(3);
    EXPECT_FALSE(waves.boss(2001, 10000, 33, 0));
    EXPECT_TRUE(waves.boss(2000, 10000, 33, 32));
    EXPECT_FALSE(waves.boss(1000, 10000, 33, 0));
    waves.start(3);
    EXPECT_FALSE(waves.boss(2000, 10000, 33, 33));  // not this time
    EXPECT_FALSE(waves.boss(1000, 10000, 33, 0));   // nor later
    waves.start(2);
    EXPECT_FALSE(waves.boss(2000, 10000, 100, 0));  // too few creatures
}

TEST(LairWavesTest, AsManyMendItAsAreNeededBelowNineTenths) {
    EXPECT_FALSE(LairWaves::wantsMending(9000, 10000, 0));
    EXPECT_TRUE(LairWaves::wantsMending(8999, 10000, 0));
    EXPECT_FALSE(LairWaves::wantsMending(8999, 10000, 1));      // one is enough
    EXPECT_TRUE(LairWaves::wantsMending(5000, 10000, 2));
    EXPECT_FALSE(LairWaves::wantsMending(5000, 10000, 3));
    EXPECT_FALSE(LairWaves::wantsMending(0, 10000, 0));
    EXPECT_EQ(2000, LairWaves::mended(5000, 10000));
    EXPECT_EQ(300, LairWaves::mended(9700, 10000));
    EXPECT_EQ(0, LairWaves::mended(10000, 10000));
}
