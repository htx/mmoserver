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

#include "Common/LootRules.h"

#include <gtest/gtest.h>

#include <cmath>

namespace {

using namespace common;

// The rows of migration 195, with pools whose types tell where a thing is from.
LootTables Tables() {
    LootTables tables;
    const char* const pools[] = {"junk", "kit_parts", "arms", "finery", "armor", "locked_container", "krayt", "dresses"};
    for (uint32_t i = 0; i < 8; ++i) {
        tables.pools[pools[i]] = {LootItem{100 * i + 1, i, 1}, LootItem{100 * i + 2, i, 3}};
    }
    const struct { int level; double chance; uint32_t shares[5]; } bands[] = {
        {1, .20, {45, 25, 12, 14, 4}}, {10, .22, {42, 25, 14, 14, 5}}, {20, .25, {35, 25, 18, 14, 8}},
        {40, .30, {26, 20, 24, 16, 14}}, {70, .35, {18, 18, 28, 18, 18}}, {120, .45, {10, 10, 35, 20, 25}}};
    for (const auto& one : bands) {
        LootBand band;
        band.levelFrom = one.level;
        band.chance = one.chance;
        band.second = .10;
        for (int i = 0; i < 5; ++i) band.shares.emplace_back(pools[i], one.shares[i]);
        tables.bands.push_back(band);
    }
    LootRule crate;
    crate.pool = "locked_container";
    crate.match = "humanoid";
    crate.chanceFirst = .05;
    crate.most = 1;
    LootRule krayt;
    krayt.pool = "krayt";
    krayt.match = "%krayt%";
    krayt.group = "krayt dragon";
    krayt.chanceFirst = .6;
    krayt.chanceMore = .4;
    krayt.most = 4;
    LootRule dress;
    dress.pool = "dresses";
    dress.match = "humanoid";
    dress.group = "Nightsister";
    dress.chanceFirst = 1;
    dress.most = 1;
    tables.rules = {crate, krayt, dress};
    tables.creditsByLevel = true;
    tables.credits = {LootCredits{"humanoid", "", 1}, LootCredits{"bandit", "", 1}};
    return tables;
}

LootCreature Creature(const std::string& name, const std::string& group, bool humanoid, int printed, int own = -1, int credits = -1) {
    LootCreature creature;
    creature.name = name;
    creature.group = group;
    creature.humanoid = humanoid;
    SetLootLevels(creature, printed, own, credits);
    return creature;
}

// Within 4 standard deviations of what `chance` gives in `tries`.
void ExpectRate(double chance, int64_t seen, int64_t tries, const std::string& what) {
    EXPECT_NEAR(chance * tries, seen, 4 * std::sqrt(tries * chance * (1 - chance))) << what;
}

TEST(LootRulesTest, DiceAreTheSameEverywhere) {
    LootDice one(195), other(195);
    for (int i = 0; i < 1000; ++i) {
        const double roll = one.roll();
        EXPECT_EQ(roll, other.roll());
        EXPECT_TRUE(roll >= 0 && roll < 1);
        EXPECT_LT(one.below(7), 7u);
        other.below(7);
    }
    // the first number of a mersenne twister with its own seed is part of the standard
    EXPECT_NEAR(14514284786278117030.0 / 18446744073709551616.0, LootDice(5489).roll(), 1e-12);
    EXPECT_EQ(0u, one.below(0));
}

TEST(LootRulesTest, BandEdges) {
    const LootTables tables = Tables();
    EXPECT_EQ(nullptr, tables.band(0));
    const std::pair<int, int> edges[] = {{1, 1}, {9, 1}, {10, 10}, {19, 10}, {20, 20}, {39, 20}, {40, 40}, {69, 40}, {70, 70}, {119, 70}, {120, 120}, {300, 120}};
    for (const auto& edge : edges) {
        ASSERT_NE(nullptr, tables.band(edge.first));
        EXPECT_EQ(edge.second, tables.band(edge.first)->levelFrom) << edge.first;
    }
    EXPECT_EQ(nullptr, LootTables().band(10));
}

TEST(LootRulesTest, PicksByWeight) {
    LootTables tables = Tables();
    LootDice dice(1);
    LootItem item;
    int64_t second = 0;
    const int64_t tries = 100000;
    for (int64_t i = 0; i < tries; ++i) {
        ASSERT_TRUE(tables.pick("arms", dice, item));
        ASSERT_TRUE(item.type == 201 || item.type == 202);
        second += item.type == 202;
    }
    ExpectRate(.75, second, tries, "three times the weight");
    EXPECT_FALSE(tables.pick("no such pool", dice, item));
    tables.pools["arms"] = {LootItem{1, 1, 0}, LootItem{2, 1, 0}};
    EXPECT_FALSE(tables.pick("arms", dice, item));
    tables.pools["arms"].clear();
    EXPECT_FALSE(tables.pick("arms", dice, item));
}

TEST(LootRulesTest, SharesThatAreAllZeroDropNothing) {
    LootTables tables = Tables();
    tables.rules.clear();
    for (LootBand& band : tables.bands) {
        band.chance = 1;
        for (auto& share : band.shares) share.second = 0;
    }
    LootDice dice(1);
    EXPECT_TRUE(tables.roll(Creature("thug", "Thug", true, 8), dice).items.empty());
}

TEST(LootRulesTest, MeanCreditsByLevel) {
    const CreditScale scale;
    EXPECT_DOUBLE_EQ(0, MeanCredits(scale, 0));
    EXPECT_DOUBLE_EQ(25, MeanCredits(scale, 5));
    EXPECT_DOUBLE_EQ(85, MeanCredits(scale, 17));
    EXPECT_DOUBLE_EQ(125, MeanCredits(scale, 25));
    EXPECT_DOUBLE_EQ(150, MeanCredits(scale, 30));
    EXPECT_DOUBLE_EQ(31 * 5.1, MeanCredits(scale, 31));
    EXPECT_DOUBLE_EQ(480, MeanCredits(scale, 60));
    EXPECT_DOUBLE_EQ(800, MeanCredits(scale, 80));
    EXPECT_DOUBLE_EQ(810, MeanCredits(scale, 81));
    EXPECT_DOUBLE_EQ(2780, MeanCredits(scale, 278));
}

TEST(LootRulesTest, CreditsStayInTheirRangeAndKeepTheMean) {
    const LootTables tables = Tables();
    LootDice dice(160);
    for (int level : {1, 5, 17, 25, 30, 31, 60, 80, 81, 278}) {
        const double mean = MeanCredits(tables.scale, level);
        const LootCreature creature = Creature("thug", "Thug", true, level);
        const int tries = 40000;
        double sum = 0, square = 0;
        for (int i = 0; i < tries; ++i) {
            const int32_t credits = tables.roll(creature, dice).credits;
            ASSERT_GE(credits, std::lround(mean * .4)) << level;
            ASSERT_LE(credits, std::lround(mean * 1.7)) << level;
            sum += credits;
            square += static_cast<double>(credits) * credits;
        }
        const double deviation = std::sqrt(square / tries - sum / tries * sum / tries);
        EXPECT_NEAR(mean, sum / tries, 4 * deviation / std::sqrt(tries) + .01) << level;
    }
}

TEST(LootRulesTest, CreditFactors) {
    LootTables tables = Tables();
    LootDice dice(2);
    const LootCreature thug = Creature("jabba_thug", "Jabba", true, 100);
    tables.creditsFactor = .5;
    int32_t most = 0;
    for (int i = 0; i < 1000; ++i) most = std::max(most, tables.roll(thug, dice).credits);
    EXPECT_LE(most, 850);
    EXPECT_GT(most, 700);
    // the last row that fits counts
    tables.credits.push_back(LootCredits{"%", "JABBA", 0});
    EXPECT_EQ(0, tables.roll(thug, dice).credits);
    tables.credits.push_back(LootCredits{"jabba%", "", .001});
    EXPECT_EQ(1, tables.roll(thug, dice).credits);
    tables.creditsFactor = 0;
    EXPECT_EQ(0, tables.roll(thug, dice).credits);
    // least and most on the same side of 1: evenly between them
    CreditScale scale;
    scale.least = 1;
    scale.most = 1;
    EXPECT_DOUBLE_EQ(1, CreditPart(scale, dice));
}

TEST(LootRulesTest, WhoHasCredits) {
    const LootTables tables = Tables();
    LootDice dice(3);
    EXPECT_EQ(0, tables.roll(Creature("kliknik", "Kliknik", false, 10), dice).credits);
    EXPECT_EQ(0, tables.roll(Creature("canyon_krayt_dragon", "krayt dragon", false, 275), dice).credits);
    EXPECT_GE(tables.roll(Creature("bandit", "", false, 10), dice).credits, 20);
    // before migration 195 everybody has 10 to 34
    LootTables old;
    int32_t least = 100, most = 0;
    for (int i = 0; i < 1000; ++i) {
        const int32_t credits = old.roll(Creature("kliknik", "Kliknik", false, 10), dice).credits;
        least = std::min(least, credits);
        most = std::max(most, credits);
    }
    EXPECT_EQ(10, least);
    EXPECT_EQ(34, most);
}

TEST(LootRulesTest, Levels) {
    const LootCreature meatlump = Creature("meatlump_buffoon", "Meatlump", true, 7);
    EXPECT_EQ(7, meatlump.level);
    EXPECT_EQ(7, meatlump.creditLevel);
    const LootCreature trooper = Creature("crackdown_stormtrooper", "Imperial", true, 1, 48, 25);
    EXPECT_EQ(48, trooper.level);
    EXPECT_EQ(25, trooper.creditLevel);
    EXPECT_EQ(33, Creature("one", "", true, 1, 33).creditLevel);
    EXPECT_EQ(1, Creature("zero", "", true, 0).level);
    // a probot has nothing, whatever the rules say of humanoids
    LootTables tables = Tables();
    for (LootBand& band : tables.bands) band.chance = 1;
    for (LootRule& rule : tables.rules) rule.chanceFirst = 1;
    LootDice dice(4);
    const Loot loot = tables.roll(Creature("imperial_probot_drone", "Nightsister", true, 8, 0), dice);
    EXPECT_EQ(0, loot.credits);
    EXPECT_TRUE(loot.items.empty());
}

TEST(LootRulesTest, Groups) {
    EXPECT_TRUE(SameLootGroup("Jinda Tribe", "jinda tribe"));
    EXPECT_TRUE(SameLootGroup("krayt dragon", "Krayt Dragon"));
    EXPECT_FALSE(SameLootGroup("Jinda tribe", "Jinda"));
    EXPECT_FALSE(SameLootGroup("", "Jinda"));

    const LootCreature witch = Creature("nightsister_ranger", "nightsister", true, 60);
    const LootCreature rancor = Creature("nightsister_rancor", "Nightsister", false, 50);
    EXPECT_TRUE(MatchesLoot("humanoid", "Nightsister", witch));
    EXPECT_FALSE(MatchesLoot("humanoid", "Nightsister", rancor));
    EXPECT_TRUE(MatchesLoot("%", "Nightsister", rancor));
    EXPECT_FALSE(MatchesLoot("%", "Kobola", rancor));
    EXPECT_TRUE(MatchesLoot("%ranc_r", "", rancor));
    EXPECT_FALSE(MatchesLoot("ranger%", "", witch));

    const LootTables tables = Tables();
    LootDice dice(5);
    bool witches = false;
    for (int i = 0; i < 200; ++i) {
        EXPECT_TRUE(tables.roll(rancor, dice).items.empty());
        for (const LootDrop& drop : tables.roll(witch, dice).items) witches |= drop.pool == "dresses";
    }
    EXPECT_TRUE(witches);
}

TEST(LootRulesTest, RulesHaveLevels) {
    LootTables tables = Tables();
    tables.bands.clear();
    tables.rules.erase(tables.rules.begin(), tables.rules.begin() + 2);
    tables.rules[0].levelFrom = 20;
    tables.rules[0].levelTo = 30;
    LootDice dice(6);
    const std::pair<int, size_t> levels[] = {{19, 0}, {20, 1}, {30, 1}, {31, 0}};
    for (const auto& level : levels) {
        EXPECT_EQ(level.second, tables.roll(Creature("witch", "Nightsister", true, level.first), dice).items.size()) << level.first;
    }
}

TEST(LootRulesTest, AGroupsOwnJunk) {
    LootTables tables = Tables();
    tables.pools["junk_kobola"] = {LootItem{901, 9, 1}};
    tables.pools["junk_boss"] = {LootItem{902, 9, 1}};
    LootGroupPool own;
    own.match = "humanoid";
    own.group = "KOBOLA";
    own.instead = "junk";
    own.pool = "junk_kobola";
    own.share = .7;
    tables.groupPools = {own};
    const LootCreature miner = Creature("kobola_miner", "Kobola", true, 8), boss = Creature("kobola_underboss", "Kobola", true, 8);
    const LootCreature other = Creature("meatlump_fool", "Meatlump", true, 8), pet = Creature("kobola_rat", "Kobola", false, 8);
    EXPECT_EQ("junk_kobola", tables.groupPool("junk", miner)->pool);
    EXPECT_EQ(nullptr, tables.groupPool("arms", miner));
    EXPECT_EQ(nullptr, tables.groupPool("junk", other));
    EXPECT_EQ(nullptr, tables.groupPool("junk", pet));

    // It takes the place of some of the junk and of nothing else; there is not more of anything.
    const auto count = [&tables] (const LootCreature& creature) {
        LootDice dice(196);
        std::map<std::string, int64_t> pools;
        for (int i = 0; i < 200000; ++i) {
            for (const LootDrop& drop : tables.roll(creature, dice).items) ++pools[drop.pool];
        }
        return pools;
    };
    std::map<std::string, int64_t> pools = count(miner);
    const double things = .20 * 1.1;
    ExpectRate(things * .45 * .3, pools["junk"], 200000, "junk like everybody's");
    ExpectRate(things * .45 * .7, pools["junk_kobola"], 200000, "their own");
    ExpectRate(things * .12, pools["arms"], 200000, "weapons");
    pools = count(other);
    ExpectRate(things * .45, pools["junk"], 200000, "somebody else's junk");
    EXPECT_EQ(0, pools["junk_kobola"]);

    // The last row that fits counts, also one that takes the list away.
    own.match = "%_underboss";
    own.pool = "junk_boss";
    own.share = 1;
    tables.groupPools.push_back(own);
    EXPECT_EQ("junk_kobola", tables.groupPool("junk", miner)->pool);
    pools = count(boss);
    EXPECT_EQ(0, pools["junk"] + pools["junk_kobola"]);
    ExpectRate(things * .45, pools["junk_boss"], 200000, "the boss's");
    tables.groupPools.back().share = 0;
    pools = count(boss);
    EXPECT_EQ(0, pools["junk_boss"] + pools["junk_kobola"]);
    ExpectRate(things * .45, pools["junk"], 200000, "junk again");
}

// The stims: everybody has one as often, some groups only certain ones.
TEST(LootRulesTest, AGroupsOwnListForARule) {
    LootTables tables = Tables();
    tables.pools["stims"] = {LootItem{3472, 6, 1}, LootItem{3473, 6, 1}};
    tables.pools["stims_unarmed"] = {LootItem{3484, 6, 1}};
    LootRule stim;
    stim.pool = "stims";
    stim.match = "humanoid";
    stim.chanceFirst = .03;
    stim.most = 1;
    tables.rules = {stim};
    const auto count = [&tables] (const LootCreature& creature) {
        LootDice dice(200);
        std::map<std::string, int64_t> pools;
        for (int i = 0; i < 200000; ++i) {
            for (const LootDrop& drop : tables.roll(creature, dice).items) ++pools[drop.pool];
        }
        return pools;
    };
    const LootCreature monk = Creature("dim_u_monk", "Dim-U", true, 8), other = Creature("meatlump_fool", "Meatlump", true, 8);
    const std::map<std::string, int64_t> before = count(other);

    LootGroupPool own;
    own.match = "humanoid";
    own.group = "Dim-U";
    own.instead = "stims";
    own.pool = "stims_unarmed";
    own.share = 1;
    tables.groupPools = {own};
    std::map<std::string, int64_t> pools = count(monk);
    EXPECT_EQ(0, pools["stims"]);
    ExpectRate(.03, pools["stims_unarmed"], 200000, "their own stims");
    ExpectRate(.03, before.at("stims"), 200000, "any of them");
    // For the others nothing has changed, not even the dice.
    EXPECT_EQ(before, count(other));
    EXPECT_EQ(0u, count(Creature("kliknik", "", false, 8)).count("stims"));
}

TEST(LootRulesTest, AtMostTen) {
    LootTables tables = Tables();
    for (LootBand& band : tables.bands) band.chance = band.second = 1;
    tables.rules[0].chanceFirst = tables.rules[0].chanceMore = 1;
    tables.rules[0].most = 50;
    LootDice dice(7);
    EXPECT_EQ(10u, tables.roll(Creature("witch", "Nightsister", true, 60), dice).items.size());
}

// A million kills in each band: what the table says comes out.
TEST(LootRulesTest, RatesOfEveryBand) {
    const LootTables tables = Tables();
    LootDice dice(20261225);
    for (const LootBand& band : tables.bands) {
        const LootCreature creature = Creature("thug", "Thug", true, band.levelFrom);
        const int64_t kills = 1000000;
        int64_t any = 0, two = 0, crates = 0, things = 0;
        std::map<std::string, int64_t> pools;
        for (int64_t i = 0; i < kills; ++i) {
            size_t general = 0;
            for (const LootDrop& drop : tables.roll(creature, dice).items) {
                if (drop.pool == "locked_container") {
                    ++crates;
                } else {
                    ++general;
                    ++pools[drop.pool];
                }
            }
            any += general > 0;
            two += general > 1;
            things += general;
        }
        const std::string at = " at level " + std::to_string(band.levelFrom);
        ExpectRate(band.chance, any, kills, "anything" + at);
        ExpectRate(.10, two, any, "a second thing" + at);
        ExpectRate(.05, crates, kills, "locked containers" + at);
        EXPECT_EQ(5u, pools.size());
        for (const auto& share : band.shares) {
            ExpectRate(share.second / 100.0, pools[share.first], things, share.first + at);
        }
    }
}

TEST(LootRulesTest, Sharing) {
    const auto share = [] (int32_t credits, size_t others) {
        const CreditShares shares = ShareCredits(credits, others);
        EXPECT_EQ(credits, shares.each * static_cast<int32_t>(others) + shares.looter);
        return std::make_pair(shares.each, shares.looter);
    };
    EXPECT_EQ(std::make_pair(0, 5), share(5, 7));       // 5 among 8
    EXPECT_EQ(std::make_pair(33, 34), share(100, 2));   // 100 among 3
    EXPECT_EQ(std::make_pair(1, 1), share(2, 1));
    EXPECT_EQ(std::make_pair(0, 1), share(1, 1));
    EXPECT_EQ(std::make_pair(0, 0), share(0, 2));
    EXPECT_EQ(std::make_pair(100, 100), share(100, 0));  // alone
    EXPECT_EQ(std::make_pair(107374182, 107374189), share(2147483647, 19));
}

}  // namespace
