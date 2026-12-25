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

#include <map>

#include "Common/SlicingRules.h"

namespace {

using namespace common;

const SliceKind kKinds[] = {SliceKind_Weapon, SliceKind_Armor, SliceKind_Container, SliceKind_Terminal};
const SliceWire kWires[] = {SliceWire_Blue, SliceWire_Red};

TEST(SlicingRulesTest, EveryRowOfTheFirstWindow) {
    EXPECT_EQ(std::vector<std::string>({"blue_cable", "red_cable", "use_clamp", "use_analyzer"}), SliceFirstRows());
    for (SliceWire right : kWires)
    {
        EXPECT_EQ(SliceStep_CutRight, SliceFirstStep(right, right));
        EXPECT_EQ(SliceStep_CutWrong, SliceFirstStep(OtherWire(right), right));
        EXPECT_EQ(SliceStep_Clamp, SliceFirstStep(2, right));
        EXPECT_EQ(SliceStep_Analyzer, SliceFirstStep(3, right));
        EXPECT_EQ(SliceStep_None, SliceFirstStep(4, right));
        EXPECT_EQ(SliceStep_None, SliceFirstStep(-1, right));
    }
}

TEST(SlicingRulesTest, EveryRowOfTheSecondWindow) {
    EXPECT_EQ(std::vector<std::string>({"blue_cable_cut", "red_cable"}), SliceSecondRows(SliceWire_Blue));
    EXPECT_EQ(std::vector<std::string>({"blue_cable", "red_cable_cut"}), SliceSecondRows(SliceWire_Red));
    for (SliceWire cut : kWires)
    {
        EXPECT_EQ(SliceStep_Look, SliceSecondStep(cut, cut));
        EXPECT_EQ(SliceStep_CutLast, SliceSecondStep(OtherWire(cut), cut));
        EXPECT_EQ(SliceStep_None, SliceSecondStep(2, cut));
        EXPECT_EQ(SliceStep_None, SliceSecondStep(-1, cut));
    }
}

TEST(SlicingRulesTest, TextsOfAllKinds) {
    const std::string names[] = {"weapon", "armor", "container", "terminal"};
    const std::string failed[] = {"fail_weapon", "fail_armor", "container_fail", "terminal_fail"};
    const std::string altered[] = {"hacked1", "hacked", "", ""};
    const std::string kits[] = {"no_weapon_kit", "no_armor_kit", "", ""};
    for (SliceKind kind : kKinds)
    {
        EXPECT_EQ(names[kind], SliceTexts(kind).name);
        EXPECT_EQ(failed[kind], SliceTexts(kind).failed);
        EXPECT_EQ(kits[kind], SliceTexts(kind).noKit);
        EXPECT_EQ(altered[kind], SliceTexts(kind).altered);
        EXPECT_EQ(names[kind] + "_analyze_0", SliceToolText(kind, false, SliceWire_Blue));
        EXPECT_EQ(names[kind] + "_analyze_1", SliceToolText(kind, false, SliceWire_Red));
        EXPECT_EQ(names[kind] + "_clamp_0", SliceToolText(kind, true, SliceWire_Blue));
        EXPECT_EQ(names[kind] + "_clamp_1", SliceToolText(kind, true, SliceWire_Red));
    }
}

TEST(SlicingRulesTest, ANodeIsRightInThreeOfFourCases) {
    for (SliceWire right : kWires)
    {
        EXPECT_EQ(right, SliceNodeSays(right, 1, 75));
        EXPECT_EQ(right, SliceNodeSays(right, 75, 75));
        EXPECT_EQ(OtherWire(right), SliceNodeSays(right, 76, 75));
        EXPECT_EQ(OtherWire(right), SliceNodeSays(right, 100, 75));
    }
}

// Every range from its lowest to its highest value, the ends rare.
TEST(SlicingRulesTest, Percentages) {
    const SliceRange ranges[] = {{10, 25}, {10, 30}, {15, 35}, {5, 20}, {5, 30}, {11, 35}, {15, 40}, {20, 45}};
    for (const SliceRange& range : ranges)
    {
        const SliceRolls rolls = SliceRollsFor(range.lowest, range.highest);
        std::map<int, int> ways;
        for (int a = 0; a <= rolls.first; ++a)
        {
            for (int b = 0; b <= rolls.second; ++b)
            {
                ++ways[range.lowest + a + b];
            }
        }
        EXPECT_EQ(range.lowest, ways.begin()->first);
        EXPECT_EQ(range.highest, ways.rbegin()->first);
        EXPECT_EQ(static_cast<size_t>(range.highest - range.lowest + 1), ways.size());
        EXPECT_EQ(1, ways[range.lowest]);
        EXPECT_EQ(1, ways[range.highest]);
        EXPECT_EQ(rolls.first + 1, ways[(range.lowest + range.highest) / 2]);
    }
    EXPECT_EQ(5, SliceRollsFor(15, 35).first);
    EXPECT_EQ(15, SliceRollsFor(15, 35).second);
    EXPECT_EQ(0, SliceRollsFor(20, 20).second);
}

TEST(SlicingRulesTest, TheBestSkillCounts) {
    EXPECT_EQ(0, BestSliceRange({}).highest);
    EXPECT_EQ(15, BestSliceRange({{10, 25}, {15, 35}, {10, 30}}).lowest);
    EXPECT_EQ(35, BestSliceRange({{10, 25}, {15, 35}, {10, 30}}).highest);
    EXPECT_EQ(12, BestSliceRange({{10, 25}, {12, 25}}).lowest);
}

TEST(SlicingRulesTest, Damage) {
    EXPECT_EQ("20", SlicedDamage("17", 20));
    EXPECT_EQ("42", SlicedDamage("35", 20));
    EXPECT_EQ("220", SlicedDamage("175", 26));
    EXPECT_EQ("0", SlicedDamage("0", 35));
    // a CDEF pistol: its minimum never passes its maximum
    for (int percent = 10; percent <= 35; ++percent)
    {
        EXPECT_LT(std::stoi(SlicedDamage("17", percent)), std::stoi(SlicedDamage("35", percent)));
    }
}

TEST(SlicingRulesTest, Speed) {
    EXPECT_EQ("2.56", SlicedSpeed("3.2", 20));
    EXPECT_EQ("5.1", SlicedSpeed("7.5", 32));
    EXPECT_EQ("2", SlicedSpeed("2.5", 20));
    EXPECT_EQ("3.05", SlicedSpeed("4.07", 25));
    EXPECT_EQ("24.7", SlicedSpeed("38", 35));
}

TEST(SlicingRulesTest, Effectiveness) {
    EXPECT_EQ("90.0%", SlicedEffectiveness("71.0%", 27, 90));
    EXPECT_EQ("89.5%", SlicedEffectiveness("70.5%", 27, 90));
    EXPECT_EQ("24.0%", SlicedEffectiveness("20.0%", 20, 90));
    EXPECT_EQ("0.0%", SlicedEffectiveness("0.0%", 35, 90));
    EXPECT_EQ("39.0", SlicedEffectiveness("33.3", 17, 90));
    EXPECT_EQ("95%", SlicedEffectiveness("95%", 20, 90));
}

TEST(SlicingRulesTest, Encumbrance) {
    EXPECT_EQ("105", SlicedEncumbrance("150", 30));
    EXPECT_EQ("28", SlicedEncumbrance("39", 27));
    EXPECT_EQ("0", SlicedEncumbrance("0", 45));
}

TEST(SlicingRulesTest, WhatIsNoNumberStays) {
    for (const char* value : {"-", "", "NULL", "%", ".5", "1.2.3", "-5", "1e5", "7 s"})
    {
        EXPECT_EQ(value, SlicedDamage(value, 20));
        EXPECT_EQ(value, SlicedSpeed(value, 20));
        EXPECT_EQ(value, SlicedEffectiveness(value, 20, 90));
        EXPECT_EQ(value, SlicedEncumbrance(value, 20));
    }
}

TEST(SlicingRulesTest, SlicedTerminalsPayMore) {
    EXPECT_EQ(1250, RaisedPay(1000, 25));
    EXPECT_EQ(1500, RaisedPay(1000, 50));
    EXPECT_EQ(1377, RaisedPay(1005, 37));    // 1376.85
    EXPECT_EQ(0, RaisedPay(0, 50));
    EXPECT_EQ(7, RaisedPay(5, 30));          // 6.5
    EXPECT_EQ(3221225471, RaisedPay(2147483647, 50));
}

TEST(SlicingRulesTest, TheWaitIsNeverToldAsZero) {
    EXPECT_EQ(120, SecondsLeft(125000, 5000));
    EXPECT_EQ(1, SecondsLeft(5001, 5000));
    EXPECT_EQ(2, SecondsLeft(6001, 5000));
    EXPECT_EQ(0, SecondsLeft(5000, 5000));
    EXPECT_EQ(0, SecondsLeft(4000, 5000));
}

// Two minutes, however often he picks "Slice" again.
TEST(SlicingRulesTest, NobodyKeepsATerminalForLonger) {
    const uint64_t kHeld = 120000, kStart = 1000000;
    TerminalHolds holds;
    uint64_t kept = 0;
    for (uint64_t now = kStart; now < kStart + 2 * kHeld; now += 1000) {
        kept += holds.until(1, 7, now, kHeld) > now;
    }
    EXPECT_EQ(120u, kept);
    // another terminal in between doesn't help
    EXPECT_EQ(kStart + 3 * kHeld, holds.until(1, 7, kStart + 2 * kHeld, kHeld));
    EXPECT_EQ(kStart + 3 * kHeld + 5, holds.until(1, 8, kStart + 2 * kHeld + 5, kHeld));
    EXPECT_EQ(kStart + 3 * kHeld, holds.until(1, 7, kStart + 2 * kHeld + 10, kHeld));
    // somebody else has his own two minutes
    EXPECT_EQ(kStart + 3 * kHeld + 20, holds.until(2, 7, kStart + 2 * kHeld + 20, kHeld));
    // who has cut begins anew
    holds.forget(1);
    EXPECT_EQ(1u, holds.size());
    EXPECT_EQ(kStart + 3 * kHeld + 30, holds.until(1, 7, kStart + 2 * kHeld + 30, kHeld));
    // nothing old is kept
    holds.until(3, 9, kStart + 9 * kHeld, kHeld);
    EXPECT_EQ(1u, holds.size());
}

TEST(SlicingRulesTest, PicksByWeight) {
    const std::vector<uint32_t> weights = {150, 0, 80, 1};
    EXPECT_EQ(0, PickByWeight(weights, 0));
    EXPECT_EQ(0, PickByWeight(weights, 149));
    EXPECT_EQ(2, PickByWeight(weights, 150));
    EXPECT_EQ(2, PickByWeight(weights, 229));
    EXPECT_EQ(3, PickByWeight(weights, 230));
    EXPECT_EQ(-1, PickByWeight(weights, 231));
    EXPECT_EQ(-1, PickByWeight({}, 0));
}

TEST(SlicingRulesTest, ThingsInALockedContainer) {
    EXPECT_EQ(0, ThingsInCrate(1, 1, 3));
    EXPECT_EQ(3, ThingsInCrate(2, 1, 3));
    EXPECT_EQ(1, ThingsInCrate(100, 1, 1));
    EXPECT_EQ(2, ThingsInCrate(1, 0, 2));
}

TEST(SlicingRulesTest, WeaponsWithoutValuesArentSliced) {
    EXPECT_TRUE(CanSliceWeapon("17", "35", "3.2"));
    EXPECT_TRUE(CanSliceWeapon("45", "116", "38"));
    EXPECT_FALSE(CanSliceWeapon("", "", ""));
    EXPECT_FALSE(CanSliceWeapon("-", "-", "-"));
    EXPECT_FALSE(CanSliceWeapon("17", "35", "-"));
    EXPECT_FALSE(CanSliceWeapon("0", "0", "3.2"));
    EXPECT_FALSE(CanSliceWeapon("17", "35", "0"));
}

}  // namespace
