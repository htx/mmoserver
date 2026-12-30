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

#include "Common/SquadRules.h"

#include <gtest/gtest.h>

using namespace common;

TEST(SquadRulesTest, MoreMembersCostMore)
{
    EXPECT_EQ(275, SquadCost(275, .1, 1));
    EXPECT_EQ(303, SquadCost(275, .1, 2));
    EXPECT_EQ(798, SquadCost(275, .1, 20));
}

TEST(SquadRulesTest, NoOrderIsSureOrHopeless)
{
    EXPECT_DOUBLE_EQ(57.5, SquadChance(50, 10, 1.25, 2));
    EXPECT_DOUBLE_EQ(95, SquadChance(100, 10, 0, 2));
    EXPECT_DOUBLE_EQ(5, SquadChance(20, 0, 1.25, 20));
}

TEST(SquadRulesTest, WoundsAreShared)
{
    std::vector<int32_t> wounds(20, 0);
    wounds[3] = 1000;
    for (int32_t share : ShareWounds(wounds, std::vector<int32_t>(20, 5000)))
    {
        EXPECT_EQ(50, share);
    }
    EXPECT_EQ((std::vector<int32_t>{4, 3, 3}), ShareWounds({10, 0, 0}, {99, 99, 99}));
    EXPECT_EQ((std::vector<int32_t>{0, 0}), ShareWounds({0, 0}, {99, 99}));
}

TEST(SquadRulesTest, NoWoundIsLost)
{
    // the second one has room for 100 only
    EXPECT_EQ((std::vector<int32_t>{450, 100, 450}), ShareWounds({1000, 0, 0}, {2000, 100, 2000}));
    // whoever has more than there is room for keeps no less than that when nobody can take it
    EXPECT_EQ((std::vector<int32_t>{900, 100}), ShareWounds({1000, 0}, {500, 100}));
}
