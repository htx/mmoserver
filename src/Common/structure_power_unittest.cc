/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#include "Common/StructurePower.h"

#include <gtest/gtest.h>

using common::EnergyCrates;
using common::PowerIn;
using common::PowerTaken;
using common::TakePower;

namespace {

typedef std::vector<uint32_t> Units;

TEST(StructurePowerTest, CountsTheExamplesOfTheWiki)
{
    EXPECT_EQ(1500u, PowerIn({{1000, 750}}));
    EXPECT_EQ(5888u, PowerIn({{3200, 920}}));
    EXPECT_EQ(7200u, PowerIn({{7200, 114}}));
}

TEST(StructurePowerTest, AUnitNeverGivesLessThanOne)
{
    EXPECT_EQ(10u, PowerIn({{10, 0}}));
    EXPECT_EQ(10u, PowerIn({{10, 499}}));
    EXPECT_EQ(10u, PowerIn({{10, 500}}));
    EXPECT_EQ(20u, PowerIn({{10, 1000}}));
}

TEST(StructurePowerTest, NothingIsLostBetweenCrates)
{
    // one and a half each
    EXPECT_EQ(3u, PowerIn({{1, 750}, {1, 750}}));
    EXPECT_EQ(0u, PowerIn({}));
}

TEST(StructurePowerTest, TakesFromAsManyCratesAsItNeeds)
{
    PowerTaken taken;
    ASSERT_TRUE(TakePower({{30, 300}, {50, 1000}, {100, 500}, {7, 500}}, 150, &taken));
    EXPECT_EQ(150u, taken.power);
    EXPECT_EQ((Units{30, 50, 20, 0}), taken.units);
}

TEST(StructurePowerTest, TakesFewerUnitsOfABetterResource)
{
    PowerTaken taken;
    ASSERT_TRUE(TakePower({{1000, 800}}, 800, &taken));
    EXPECT_EQ(800u, taken.power);
    EXPECT_EQ((Units{500}), taken.units);
}

TEST(StructurePowerTest, GivesWhatTheLastUnitIsWorth)
{
    PowerTaken taken;
    ASSERT_TRUE(TakePower({{1000, 1000}}, 101, &taken));
    EXPECT_EQ((Units{51}), taken.units);
    EXPECT_EQ(102u, taken.power);
}

TEST(StructurePowerTest, RefusesTooMuchAndNothing)
{
    PowerTaken taken;
    EXPECT_FALSE(TakePower({{100, 500}}, 101, &taken));
    EXPECT_TRUE(taken.units.empty());
    EXPECT_EQ(0u, taken.power);
    EXPECT_FALSE(TakePower({{100, 500}}, 0, &taken));
    EXPECT_FALSE(TakePower({}, 1, &taken));
}

// Whatever is shown can be taken, and it is never worth more or less than
// what goes.
TEST(StructurePowerTest, TakesExactlyWhatItGives)
{
    const EnergyCrates crates = {{3, 501}, {7, 777}, {1, 999}, {20, 120}, {5, 1000}};
    const uint32_t all = PowerIn(crates);
    for (uint32_t power = 1; power <= all; ++power)
    {
        PowerTaken taken;
        ASSERT_TRUE(TakePower(crates, power, &taken)) << power;
        ASSERT_EQ(crates.size(), taken.units.size());
        EnergyCrates gone = crates;
        for (size_t i = 0; i < crates.size(); ++i)
        {
            ASSERT_LE(taken.units[i], crates[i].units) << power;
            gone[i].units = taken.units[i];
        }
        EXPECT_EQ(PowerIn(gone), taken.power) << power;
        EXPECT_GE(taken.power, power);
        EXPECT_LE(taken.power, power + 1);
    }
}

TEST(StructurePowerTest, LargeCratesDontOverflow)
{
    const EnergyCrates crates(100, {100000000, 1000});
    EXPECT_EQ(4294967295u, PowerIn(crates));
    PowerTaken taken;
    ASSERT_TRUE(TakePower(crates, 4000000000u, &taken));
    EXPECT_EQ(4000000000u, taken.power);
}

}  // namespace
