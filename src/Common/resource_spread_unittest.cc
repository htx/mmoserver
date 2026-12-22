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

#include "Common/ResourceSpread.h"

using common::ResourceSpread;

namespace {

// Rises from west to east, from 5 to 9.
ResourceSpread slope(double peak, double bare) {
    ResourceSpread spread(5, 9, 0, 1, peak, bare);
    spread.measure([](double x, double) { return x; }, 16);
    return spread;
}

float at(const ResourceSpread& spread, float x) {
    return spread.concentration(spread.noiseX(x));
}

}  // namespace

TEST(ResourceSpreadTest, TheHighestIsThePeakTheLowestNothing) {
    const ResourceSpread spread = slope(0.9, 0);
    EXPECT_FLOAT_EQ(0.0f, at(spread, -8192));
    EXPECT_FLOAT_EQ(0.45f, at(spread, 0));
    EXPECT_FLOAT_EQ(0.9f, at(spread, 8192));
}

TEST(ResourceSpreadTest, NoneBelowTheBarePart) {
    const ResourceSpread spread = slope(0.8, 0.5);
    EXPECT_FLOAT_EQ(0.0f, at(spread, -100));
    EXPECT_FLOAT_EQ(0.4f, at(spread, 4096));        // half way up the rest
    EXPECT_FLOAT_EQ(0.8f, at(spread, 8192));
}

TEST(ResourceSpreadTest, NeverMoreThanAllOfTheGround) {
    const ResourceSpread spread = slope(3, -1);
    EXPECT_FLOAT_EQ(1.0f, at(spread, 8192));
    // Off the planet, and between the places looked at, the noise can be higher.
    EXPECT_FLOAT_EQ(1.0f, spread.concentration(100));
    EXPECT_FLOAT_EQ(0.0f, spread.concentration(-100));
}

TEST(ResourceSpreadTest, NothingWithoutNoise) {
    ResourceSpread spread(0, 1, 0, 1, 0.9, 0.2);
    EXPECT_FLOAT_EQ(0.0f, spread.concentration(0.5));       // not measured
    spread.measure([](double, double) { return 0.3; }, 8);
    EXPECT_FLOAT_EQ(0.0f, spread.concentration(0.3));
}
