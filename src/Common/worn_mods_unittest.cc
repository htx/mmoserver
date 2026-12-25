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


#include "Common/WornMods.h"

#include <gtest/gtest.h>

#include <algorithm>
#include <cmath>
#include <set>

namespace {

using namespace common;

typedef WornMods<std::string> Worn;

// The numbers of migrations 198 and 199.
LootMods Mods() {
    LootMods mods;
    for (const char* mod : {"aim", "block", "dodge", "rifle_speed", "surveying", "warcry"}) mods.mods.emplace_back(mod, 1);
    mods.highest = {{5, 2}, {10, 3}, {20, 5}, {30, 7}, {40, 8}, {50, 10}, {75, 11}, {85, 12}, {107, 15}, {131, 18}, {180, 25}};
    return mods;
}

// Puts a tape on a piece as the server does. The mod that stays, or "" with nothing changed.
std::string Put(const ModValues& tape, ModValues& piece) {
    const int which = PickMod(tape, piece, 6);
    if (which < 0) return "";
    const auto has = std::find_if(piece.begin(), piece.end(), [&] (const ModValue& one) { return one.mod == tape[which].mod; });
    if (has != piece.end()) has->value = tape[which].value;
    else piece.push_back(tape[which]);
    return tape[which].mod;
}

int32_t Of(const ModValues& piece, const std::string& mod) {
    const auto has = std::find_if(piece.begin(), piece.end(), [&] (const ModValue& one) { return one.mod == mod; });
    return has == piece.end() ? 0 : has->value;
}

TEST(WornModsTest, NamesTheLineOfAMod) {
    EXPECT_EQ("rifle_accuracy", ModOfLine("cat_skill_mod_bonus.@stat_n:rifle_accuracy"));
    EXPECT_EQ("", ModOfLine("cat_skill_mod_bonus"));
    EXPECT_EQ("", ModOfLine("sockets"));
    EXPECT_EQ("", ModOfLine(""));
}

TEST(WornModsTest, AddsUpToTheLimit) {
    Worn all;
    all.add("aim", 15);
    EXPECT_EQ(15, all.sums(25)["aim"]);
    all.add("aim", 15);
    all.add("block", 3);
    EXPECT_EQ(25, all.sums(25)["aim"]);
    EXPECT_EQ(3, all.sums(25)["block"]);
    EXPECT_EQ(2u, all.sums(25).size());
    EXPECT_TRUE(all.sums(0).empty());
}

// The sum first, then the limit: -5 beside 30 still leaves 25.
TEST(WornModsTest, TakesNegativeOnesOffTheSum) {
    Worn all;
    all.add("aim", 30);
    all.add("aim", -5);
    all.add("block", -7);
    all.add("dodge", 4);
    all.add("dodge", -4);
    EXPECT_EQ(25, all.sums(25)["aim"]);
    EXPECT_EQ(-7, all.sums(25)["block"]);
    EXPECT_EQ(0u, all.sums(25).count("dodge"));
}

// Each time something is put on or taken off everything is counted anew, so only what is worn matters.
TEST(WornModsTest, EndsAtTheSameInAnyOrder) {
    const std::vector<ModValues> things = {{{"aim", 20}, {"block", 5}}, {{"aim", 20}}, {{"aim", 9}, {"dodge", 25}}, {{"dodge", 1}}};
    const auto count = [&] (const std::vector<size_t>& worn) {
        Worn all;
        for (size_t i : worn) for (const ModValue& one : things[i]) all.add(one.mod, one.value);
        return all.sums(25);
    };
    std::vector<size_t> order = {0, 1, 2, 3};
    const auto every = count(order);
    EXPECT_EQ((std::map<std::string, int32_t>{{"aim", 25}, {"block", 5}, {"dodge", 25}}), every);
    const auto two = count({1, 3});
    EXPECT_EQ((std::map<std::string, int32_t>{{"aim", 20}, {"dodge", 1}}), two);
    do {
        EXPECT_EQ(every, count(order));
        // the first two off again
        std::vector<size_t> left(order.begin() + 2, order.end());
        auto sorted = left;
        std::sort(sorted.begin(), sorted.end());
        EXPECT_EQ(count(sorted), count(left));
        EXPECT_TRUE(count({}).empty());
    } while (std::next_permutation(order.begin(), order.end()));
}

// "The Ultimate Guide to Clothing/Armor Attachments", 22 August 2004: its five tapes, each on an empty piece and in the
// way it describes to get the lower one.
TEST(WornModsTest, TheGuidesFiveTapes) {
    const ModValue grenades{"grenade_experimentation", 23}, armor{"armor_experimentation", 20};
    const ModValue surveying{"surveying", 25}, droids{"droid_complexity", 24}, weapons{"weapon_experimentation", 23};
    const ModValues tapes[] = {{grenades, armor}, {armor, grenades}, {surveying, droids, weapons}, {weapons, surveying, droids}, {droids, weapons, surveying}};

    for (int i : {0, 1}) {
        ModValues empty;
        EXPECT_EQ("grenade_experimentation", Put(tapes[i], empty)) << "tape " << i + 1;
        EXPECT_EQ(1u, empty.size());
        ModValues piece;
        Put({grenades}, piece);
        EXPECT_EQ("armor_experimentation", Put(tapes[i], piece)) << "tape " << i + 1;
        EXPECT_EQ(20, Of(piece, "armor_experimentation"));
        EXPECT_EQ(23, Of(piece, "grenade_experimentation"));
        EXPECT_EQ("", Put(tapes[i], piece)) << "a second one does nothing";
    }
    for (int i : {2, 3, 4}) {
        ModValues empty;
        EXPECT_EQ("surveying", Put(tapes[i], empty)) << "tape " << i + 1;
        ModValues piece;
        Put({surveying}, piece);
        EXPECT_EQ("droid_complexity", PickMod(tapes[i], piece, 6) < 0 ? "" : tapes[i][PickMod(tapes[i], piece, 6)].mod);
        Put({droids}, piece);
        EXPECT_EQ("weapon_experimentation", Put(tapes[i], piece)) << "tape " << i + 1;
        EXPECT_EQ(23, Of(piece, "weapon_experimentation"));
        EXPECT_EQ(3u, piece.size());
    }
}

TEST(WornModsTest, TheGuidesOtherRules) {
    // the higher of two, whatever their order; of equal ones the first
    ModValues piece;
    EXPECT_EQ("rifle_accuracy", Put({{"armor_experimentation", 4}, {"rifle_accuracy", 5}}, piece));
    piece.clear();
    EXPECT_EQ("warcry", Put({{"warcry", 5}, {"aim", 5}}, piece));
    // never a negative one
    piece.clear();
    EXPECT_EQ("armor_experimentation", Put({{"rifle_accuracy", -14}, {"armor_experimentation", 5}}, piece));
    EXPECT_EQ("", Put({{"rifle_accuracy", -1}}, piece));
    EXPECT_EQ("", Put({{"aim", 0}}, piece));
    // the same mod: no 8 out of 5 and 3; 5 takes the place of 3
    piece = {{"armor_experimentation", 5}};
    EXPECT_EQ("", Put({{"armor_experimentation", 3}}, piece));
    EXPECT_EQ("", Put({{"armor_experimentation", 5}}, piece));
    EXPECT_EQ(5, Of(piece, "armor_experimentation"));
    piece = {{"armor_experimentation", 3}};
    EXPECT_EQ("armor_experimentation", Put({{"armor_experimentation", 5}}, piece));
    EXPECT_EQ(5, Of(piece, "armor_experimentation"));
    EXPECT_EQ(1u, piece.size());
}

TEST(WornModsTest, NoSeventhMod) {
    ModValues piece = {{"a", 1}, {"b", 1}, {"c", 1}, {"d", 1}, {"e", 1}};
    EXPECT_EQ("f", Put({{"f", 1}}, piece));
    EXPECT_EQ(6u, piece.size());
    EXPECT_EQ("", Put({{"g", 25}}, piece));
    // one of the six can still get better, also when the attachment's higher one has no place
    EXPECT_EQ("c", Put({{"g", 25}, {"c", 7}}, piece));
    EXPECT_EQ(7, Of(piece, "c"));
    EXPECT_EQ(6u, piece.size());
}

// docs/LOOT.md, "Sockets": how many a craftsman gets.
TEST(WornModsTest, SocketsByTheAssemblySkill) {
    const SocketRule rule;
    const struct { double skill, mean, four; } known[] = {{0, 0, 0}, {60, 0, 0}, {70, .55, .0004}, {90, 1.65, .029}, {100, 2.2, .0915}, {125, 3, .3164}, {250, 3, .3164}};
    LootDice dice(7);
    for (const auto& one : known) {
        const double chance = SocketChance(rule, one.skill);
        EXPECT_NEAR(one.mean, 4 * chance, .001) << one.skill;
        EXPECT_NEAR(one.four, std::pow(chance, 4), .0005) << one.skill;
        const int times = 200000;
        double sum = 0, four = 0;
        for (int i = 0; i < times; ++i) {
            const int sockets = RollSockets(rule, one.skill, dice);
            ASSERT_GE(sockets, 0);
            ASSERT_LE(sockets, 4);
            sum += sockets;
            four += sockets == 4;
        }
        EXPECT_NEAR(one.mean, sum / times, .012) << one.skill;
        EXPECT_NEAR(one.four, four / times, .005) << one.skill;
    }
    SocketRule none;
    none.most = 0;
    EXPECT_EQ(0, RollSockets(none, 125, dice));
}

TEST(WornModsTest, UsualHighestByLevel) {
    const LootMods mods = Mods();
    const struct { int32_t level; double highest; } known[] = {{1, 2}, {5, 2}, {10, 3}, {15, 4}, {30, 7}, {45, 9}, {85, 12}, {96, 13.5}, {107, 15}, {180, 25}, {300, 25}};
    for (const auto& one : known) EXPECT_NEAR(one.highest, mods.usual(one.level), .001) << one.level;
    EXPECT_EQ(0, LootMods().usual(50));
    EXPECT_FALSE(LootMods().there());
}

TEST(WornModsTest, RolledModsStayInTheirRange) {
    LootMods mods = Mods();
    LootDice dice(3);
    const struct { int32_t level, usual, most; } known[] = {{5, 2, 3}, {20, 5, 7}, {50, 10, 15}, {85, 12, 18}, {107, 15, 22}, {131, 18, 25}, {300, 25, 25}};
    for (const auto& one : known) {
        int above = 0;
        int32_t highest = 0;
        std::map<std::string, int> first;
        for (int i = 0; i < 40000; ++i) {
            const int count = 1 + i % 3;
            const ModValues rolled = mods.roll(one.level, count, {}, dice);
            ASSERT_EQ(static_cast<size_t>(count), rolled.size());
            std::set<std::string> different;
            for (const ModValue& mod : rolled) {
                ASSERT_GE(mod.value, 1);
                ASSERT_LE(mod.value, rolled.front().value);
                different.insert(mod.mod);
            }
            ASSERT_EQ(rolled.size(), different.size());
            ASSERT_GE(rolled.front().value, (one.usual + 1) / 2);
            above += rolled.front().value > one.usual;
            highest = std::max(highest, rolled.front().value);
            ++first[rolled.front().mod];
        }
        EXPECT_EQ(one.most, highest) << one.level;
        EXPECT_LT(above, 40000 * .05) << one.level;
        for (const auto& mod : first) EXPECT_NEAR(40000 / 6., mod.second, 400) << mod.first;
    }
    // what a thing has already isn't rolled again, and there are no more than there are
    const ModValues rest = mods.roll(50, 9, {"aim", "block"}, dice);
    EXPECT_EQ(4u, rest.size());
    for (const ModValue& mod : rest) EXPECT_TRUE(mod.mod != "aim" && mod.mod != "block");
    // one that never comes
    mods.mods[2].second = 0;
    for (int i = 0; i < 2000; ++i) EXPECT_NE("dodge", mods.roll(50, 1, {}, dice).front().mod);
    // a lower limit of the server's own
    mods.most = 8;
    for (int i = 0; i < 2000; ++i) EXPECT_LE(mods.roll(300, 1, {}, dice).front().value, 8);
}

TEST(WornModsTest, HowManyModsAnAttachmentHas) {
    const LootMods mods = Mods();
    LootDice dice(5);
    int counts[4] = {};
    for (int i = 0; i < 100000; ++i) ++counts[mods.count(dice)];
    EXPECT_NEAR(.70, counts[1] / 1e5, .006);
    EXPECT_NEAR(.22, counts[2] / 1e5, .006);
    EXPECT_NEAR(.08, counts[3] / 1e5, .004);
}

}  // namespace
