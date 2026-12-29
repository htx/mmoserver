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

#include "Common/SpaceWar.h"

using namespace common;

TEST(SpaceWarTest, OnlyWhoHasAgreedCanBeAttacked)
{
    const SpaceFighter none{"", false, 0}, pilot{"rebel", false, 0}, rebel{"rebel", true, 0}, imperial{"imperial", true, 0}, quiet{"imperial", false, 0}, freelance{"neutral", true, 0};
    EXPECT_TRUE(mayFightInSpace(rebel, imperial, false));
    EXPECT_TRUE(mayFightInSpace(imperial, rebel, false));
    for (const SpaceFighter& other : {none, pilot, rebel, quiet, freelance})
    {
        EXPECT_FALSE(mayFightInSpace(rebel, other, false)) << other.side;
        EXPECT_FALSE(mayFightInSpace(other, rebel, false)) << other.side;
        EXPECT_TRUE(mayFightInSpace(rebel, other, true)) << "a duel is one between any two";
    }
    EXPECT_FALSE(mayFightInSpace(freelance, imperial, false));
}

TEST(SpaceWarTest, NobodyFightsHisOwnGroup)
{
    EXPECT_FALSE(mayFightInSpace({"rebel", true, 7}, {"imperial", true, 7}, false));
    EXPECT_TRUE(mayFightInSpace({"rebel", true, 7}, {"imperial", true, 8}, false));
    EXPECT_TRUE(mayFightInSpace({"rebel", true, 7}, {"imperial", true, 7}, true));
}

TEST(SpaceWarTest, WhatIsSeenOfAShip)
{
    EXPECT_EQ(0u, shipStatusSeen({"rebel", false, 0}, false));
    EXPECT_EQ(4u, shipStatusSeen({"rebel", true, 0}, false));
    EXPECT_EQ(39u, shipStatusSeen({"rebel", true, 0}, true));
    EXPECT_EQ(35u, shipStatusSeen({"neutral", false, 0}, true));
}
