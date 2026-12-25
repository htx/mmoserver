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

#include "Common/DamageShares.h"

using common::DamageShares;

namespace {
const uint64_t kAnna = 7, kBen = 9;
const uint32_t kPistol = 16, kKnife = 11;
typedef std::vector<std::pair<uint32_t, int32_t>> Earned;
}

TEST(DamageSharesTest, AloneOneGetsAll) {
    DamageShares shares;
    shares.add(kAnna, kPistol, 60, 0);
    shares.add(kAnna, kPistol, 40, 60);
    EXPECT_EQ(Earned({{kPistol, 45}}), shares.experience(kAnna, 45, 100));
    EXPECT_EQ(Earned({{kPistol, 54}}), shares.experience(kAnna, 45, 120));
    EXPECT_TRUE(shares.experience(kBen, 45, 100).empty());
    EXPECT_TRUE(shares.experience(kAnna, 0, 100).empty());
}

TEST(DamageSharesTest, EachWeaponGetsWhatItDid) {
    DamageShares shares;
    shares.add(kAnna, kPistol, 750, 0);
    shares.add(kAnna, kKnife, 250, 750);
    EXPECT_EQ(Earned({{kKnife, 25}, {kPistol, 75}}), shares.experience(kAnna, 100, 100));
}

TEST(DamageSharesTest, TwoNeverGetMoreThanOne) {
    for (int32_t part = 1; part < 1000; ++part) {
        DamageShares shares;
        shares.add(kAnna, kPistol, part, 0);
        shares.add(kBen, kPistol, 1000 - part, part);
        int32_t together = 0;
        for (uint64_t player : shares.players()) {
            for (const auto& earned : shares.experience(player, 747, 100)) together += earned.second;
        }
        EXPECT_LE(together, 747);
        EXPECT_GE(together, 746);       // rounding
    }
}

TEST(DamageSharesTest, OthersDamageCountsButEarnsNothing) {
    DamageShares shares;
    shares.add(DamageShares::kNobody, 0, 900, 0);
    shares.add(kAnna, kPistol, 100, 900);
    EXPECT_EQ(std::vector<uint64_t>({kAnna}), shares.players());
    EXPECT_EQ(Earned({{kPistol, 10}}), shares.experience(kAnna, 100, 100));
}

TEST(DamageSharesTest, HealedDamageIsForgotten) {
    DamageShares shares;
    shares.add(kAnna, kPistol, 800, 0);
    shares.add(kBen, kPistol, 900, 100);        // 700 of the 800 have healed
    EXPECT_EQ(Earned({{kPistol, 10}}), shares.experience(kAnna, 100, 100));
    EXPECT_EQ(Earned({{kPistol, 90}}), shares.experience(kBen, 100, 100));

    shares.add(kBen, kKnife, 50, 0);            // all of it
    EXPECT_EQ(std::vector<uint64_t>({kBen}), shares.players());
    EXPECT_EQ(Earned({{kKnife, 100}}), shares.experience(kBen, 100, 100));
}

TEST(DamageSharesTest, NoDamageIsNoShare) {
    DamageShares shares;
    shares.add(kAnna, kPistol, 0, 0);
    shares.add(kAnna, kPistol, -5, 0);
    EXPECT_TRUE(shares.players().empty());
}

TEST(DamageSharesTest, HowMuchPlayersDid) {
    DamageShares shares;
    EXPECT_EQ(0, shares.playersPart());
    EXPECT_TRUE(shares.empty());
    shares.add(DamageShares::kNobody, 0, 300, 0);
    EXPECT_EQ(0, shares.playersPart());
    EXPECT_FALSE(shares.empty());
    shares.add(kAnna, kPistol, 200, 300);
    shares.add(kBen, kKnife, 100, 500);
    EXPECT_DOUBLE_EQ(0.5, shares.playersPart());
    shares.add(kBen, kPistol, 600, 600);
    EXPECT_DOUBLE_EQ(0.75, shares.playersPart());
}

TEST(DamageSharesTest, GroupsGetMore) {
    EXPECT_EQ(100, DamageShares::groupPercent(0));
    EXPECT_EQ(100, DamageShares::groupPercent(1));
    EXPECT_EQ(120, DamageShares::groupPercent(2));
    EXPECT_EQ(120, DamageShares::groupPercent(9));
    EXPECT_EQ(121, DamageShares::groupPercent(10));
    EXPECT_EQ(130, DamageShares::groupPercent(19));
    EXPECT_EQ(130, DamageShares::groupPercent(20));
}
