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

#include <gtest/gtest.h>

#include "Common/ShipOrdnance.h"

using namespace common;

TEST(ShipOrdnanceTest, AMissileFliesAtItsSpeedButNeitherShorterNorLongerThanItCan)
{
    const MissileKind kind;     // 100 m/s, 1 to 5 s
    const glm::vec3 from(100, 0, 0), still(0);
    EXPECT_FLOAT_EQ(3, missileSeconds(kind, from, glm::vec3(100, 0, 300), still));
    EXPECT_FLOAT_EQ(1, missileSeconds(kind, from, glm::vec3(100, 0, 20), still));
    EXPECT_FLOAT_EQ(5, missileSeconds(kind, from, glm::vec3(100, 0, 900), still));
    // away from it takes longer, towards it less
    EXPECT_GT(missileSeconds(kind, from, glm::vec3(100, 0, 300), glm::vec3(0, 0, 30)), 3.5f);
    EXPECT_LT(missileSeconds(kind, from, glm::vec3(100, 0, 300), glm::vec3(0, 0, -30)), 2.6f);
}

TEST(ShipOrdnanceTest, WhoIsFasterThanItGetsAway)
{
    const MissileKind kind;
    EXPECT_FLOAT_EQ(500, kind.reach());
    EXPECT_TRUE(missileArrives(kind, glm::vec3(0), glm::vec3(0, 505, 0), 8));
    EXPECT_FALSE(missileArrives(kind, glm::vec3(0), glm::vec3(0, 520, 0), 8));
}

TEST(ShipOrdnanceTest, ACountermeasureHasToBeBetterThanTheMissile)
{
    MissileKind kind;
    kind.difficulty = 70;
    EXPECT_TRUE(isMissileCountered(kind, 75));
    EXPECT_FALSE(isMissileCountered(kind, 65));
    kind.counterFactor = 0.9f;  // the one that knows its target from others
    EXPECT_FALSE(isMissileCountered(kind, 75));
}
