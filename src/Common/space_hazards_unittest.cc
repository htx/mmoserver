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

#include "Common/SpaceHazards.h"

#include <gtest/gtest.h>

using common::bounced;
using common::crashDamage;
using common::distanceToLine;

TEST(SpaceHazardsTest, DistanceToALineThatEnds)
{
    const glm::vec3 a(0, 0, 0), b(100, 0, 0);
    EXPECT_FLOAT_EQ(5, distanceToLine(glm::vec3(50, 5, 0), a, b));
    EXPECT_FLOAT_EQ(10, distanceToLine(glm::vec3(-10, 0, 0), a, b));
    EXPECT_FLOAT_EQ(5, distanceToLine(glm::vec3(103, 4, 0), a, b));
    EXPECT_FLOAT_EQ(3, distanceToLine(glm::vec3(3, 0, 0), a, a));
}

TEST(SpaceHazardsTest, ATurnIsNoBounce)
{
    const glm::vec3 north(0, 0, 45);
    auto turned = [](float angle) { return glm::vec3(45 * std::sin(angle), 0, 45 * std::cos(angle)); };
    EXPECT_FLOAT_EQ(0, bounced(north, north, 0.9f, 0.2f));
    EXPECT_FLOAT_EQ(0, bounced(north, turned(0.18f), 0.9f, 0.2f));
    EXPECT_FLOAT_EQ(0, bounced(north, turned(0.9f), 0.9f, 1));        // a message was late
    EXPECT_FLOAT_EQ(0, bounced(north, glm::vec3(0, 0, -2), 0.9f, 0.2f));   // it has stopped
    EXPECT_FLOAT_EQ(0, bounced(glm::vec3(0), north, 0.9f, 0.2f));
}

TEST(SpaceHazardsTest, HowHardItWas)
{
    const glm::vec3 north(0, 0, 45);
    EXPECT_FLOAT_EQ(45, bounced(north, -north, 0.9f, 0.2f));               // head on
    EXPECT_NEAR(31.8f, bounced(north, glm::vec3(45, 0, 0), 0.9f, 0.2f), 0.1f);  // by 45 degrees
}

TEST(SpaceHazardsTest, WhoIsHeavierGetsLess)
{
    EXPECT_FLOAT_EQ(250, crashDamage(1500, 50));
    EXPECT_FLOAT_EQ(500, crashDamage(1500, 100));
    EXPECT_FLOAT_EQ(125, crashDamage(1500, 1500, 50));
    EXPECT_LT(crashDamage(1500, 500, 50) / 1500, crashDamage(500, 1500, 50) / 500);
    EXPECT_FLOAT_EQ(0, crashDamage(1500, 0, 50));
}
