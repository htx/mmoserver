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

#include "Common/HealingOrder.h"

using common::ParseHealingOrder;

TEST(HealingOrderTest, NothingTyped)
{
    EXPECT_EQ("", ParseHealingOrder("").patient);
    EXPECT_EQ("", ParseHealingOrder("  \t ").stat);
}

TEST(HealingOrderTest, KeepsWhomItCameFor)
{
    EXPECT_EQ(0u, ParseHealingOrder("health").target);
    EXPECT_EQ(8589935593u, ParseHealingOrder("health", 8589935593u).target);
    EXPECT_EQ("health", ParseHealingOrder("health", 8589935593u).stat);
}

TEST(HealingOrderTest, WhoAndWhichWoundInAnyOrder)
{
    for (const char* typed : { "self health", "health self", " Self  HEALTH " })
    {
        EXPECT_EQ("self", ParseHealingOrder(typed).patient) << typed;
        EXPECT_EQ("health", ParseHealingOrder(typed).stat) << typed;
    }
    EXPECT_EQ("quickness", ParseHealingOrder("quickness").stat);
    EXPECT_EQ("", ParseHealingOrder("quickness").patient);
}

TEST(HealingOrderTest, AgainstWhatADoctorEnhances)
{
    EXPECT_EQ("poison", ParseHealingOrder("Poison self").stat);
    EXPECT_EQ("self", ParseHealingOrder("Poison self").patient);
    EXPECT_EQ("disease", ParseHealingOrder("mira disease").stat);
}

TEST(HealingOrderTest, WhichState)
{
    EXPECT_EQ("stunned", ParseHealingOrder("self stun", 0, true).stat);
    EXPECT_EQ("self", ParseHealingOrder("self stun", 0, true).patient);
    EXPECT_EQ("intimidated", ParseHealingOrder("Intimidated", 0, true).stat);
    EXPECT_EQ("blinded", ParseHealingOrder("mira blind", 0, true).stat);
    EXPECT_EQ("", ParseHealingOrder("dizzy").stat);
    // that isn't a state, but might be somebody
    EXPECT_EQ("health", ParseHealingOrder("health", 0, true).patient);
}

TEST(HealingOrderTest, ANameIsTheFirstName)
{
    EXPECT_EQ("mira", ParseHealingOrder("Mira Sunfall").patient);
    EXPECT_EQ("mira", ParseHealingOrder("Mira mind").patient);
    EXPECT_EQ("mind", ParseHealingOrder("Mira mind").stat);
    // no part of a word
    EXPECT_EQ("actionhero", ParseHealingOrder("Actionhero").patient);
}
