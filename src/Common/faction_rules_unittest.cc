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

#include "Common/FactionRules.h"

#include <gtest/gtest.h>

using common::AreFactionEnemies;
using common::FactionSide;
using common::kFactionCovert;
using common::kFactionOnLeave;
using common::kFactionOvert;

namespace {
FactionSide Player(const char* faction, uint8_t status) { return FactionSide{faction, status, true}; }
FactionSide Npc(const char* faction) { return FactionSide{faction, 0, false}; }
}

TEST(FactionRulesTest, NeutralsAreNobodysEnemy) {
    EXPECT_FALSE(AreFactionEnemies(Player("neutral", kFactionOvert), Npc("imperial")));
    EXPECT_FALSE(AreFactionEnemies(Npc("imperial"), Npc("")));
}

TEST(FactionRulesTest, SameSideIsNotEnemy) {
    EXPECT_FALSE(AreFactionEnemies(Player("rebel", kFactionOvert), Npc("rebel")));
    EXPECT_FALSE(AreFactionEnemies(Player("imperial", kFactionOvert), Player("imperial", kFactionOvert)));
}

TEST(FactionRulesTest, NpcsAttackCovertAndOvertButNotOnLeave) {
    EXPECT_FALSE(AreFactionEnemies(Npc("imperial"), Player("rebel", kFactionOnLeave)));
    EXPECT_TRUE(AreFactionEnemies(Npc("imperial"), Player("rebel", kFactionCovert)));
    EXPECT_TRUE(AreFactionEnemies(Player("rebel", kFactionOvert), Npc("imperial")));
}

TEST(FactionRulesTest, PlayersOnlyWhenBothOvert) {
    EXPECT_FALSE(AreFactionEnemies(Player("rebel", kFactionCovert), Player("imperial", kFactionOvert)));
    EXPECT_FALSE(AreFactionEnemies(Player("rebel", kFactionOvert), Player("imperial", kFactionCovert)));
    EXPECT_TRUE(AreFactionEnemies(Player("rebel", kFactionOvert), Player("imperial", kFactionOvert)));
}

TEST(FactionRulesTest, WhatOnlyMembersMayWear) {
    const common::WearRule armor{"imperial", kFactionCovert, false};
    const common::WearRule suit{"imperial", kFactionOvert, false};
    EXPECT_FALSE(MayWear(armor, Player("neutral", kFactionOnLeave)));
    EXPECT_FALSE(MayWear(armor, Player("rebel", kFactionOvert)));
    EXPECT_FALSE(MayWear(armor, Player("imperial", kFactionOnLeave)));
    EXPECT_TRUE(MayWear(armor, Player("imperial", kFactionCovert)));
    EXPECT_TRUE(MayWear(armor, Player("imperial", kFactionOvert)));
    EXPECT_FALSE(MayWear(suit, Player("imperial", kFactionCovert)));
    EXPECT_TRUE(MayWear(suit, Player("imperial", kFactionOvert)));
}

TEST(FactionRulesTest, NpcsOfOppositeSidesAreEnemies) {
    EXPECT_TRUE(AreFactionEnemies(Npc("imperial"), Npc("rebel")));
}

TEST(FactionRulesTest, WhoIsAttackedOnSight) {
    using namespace common;
    EXPECT_EQ(kLike, RegardOf(3000));
    EXPECT_EQ(kDislike, RegardOf(2999));
    EXPECT_EQ(kDislike, RegardOf(-2999));
    EXPECT_EQ(kHate, RegardOf(-3000));
    EXPECT_TRUE(AttacksOnSight(true, kDislike));
    EXPECT_TRUE(AttacksOnSight(true, kHate));
    EXPECT_FALSE(AttacksOnSight(true, kLike));
    EXPECT_FALSE(AttacksOnSight(false, kDislike));
    EXPECT_TRUE(AttacksOnSight(false, kHate));
}

TEST(FactionRulesTest, WhatAKillDoesToTheStanding) {
    EXPECT_EQ(90, common::KillLoss(9, 1.0f));
    EXPECT_EQ(45, common::KillSpread(9, 1.0f));
    EXPECT_EQ(45, common::KillLoss(9, 0.5f));
    EXPECT_EQ(0, common::KillLoss(9, 0.0f));
}
