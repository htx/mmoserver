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
#include <functional>
#include <map>
#include <set>

namespace {

using namespace common;

const char* const kLeast = "cat_wpn_damage.wpn_damage_min";
const char* const kMost = "cat_wpn_damage.wpn_damage_max";
const char* const kSpeed = "wpn_attack_speed";
const char* const kUsual = "cat_armor_effectiveness.armor_eff_kinetic";
const char* const kSpecial = "cat_armor_special_protection.armor_eff_blast";
const char* const kWeak = "cat_armor_vulnerability.armor_eff_stun";
const char* const kHeavy = "cat_armor_encumbrance.armor_mind_encumbrance";

// The rows of migration 197.
LootQualities Qualities() {
    LootQualities all;
    const struct { const char* suffix; const char* color; double lasting; } rows[] = {{"", "", 0}, {"", "FFFF00", 0}, {"(Exceptional)", "FFFF00", .4}, {"(Legendary)", "FFFF00", .4}};
    const struct { int quality; const char* what; double low, high; } values[] = {
        {0, "weapon.damage", 70, 100}, {0, "weapon.seconds", 100, 130}, {1, "weapon.damage", 100, 125}, {1, "weapon.seconds", 90, 100},
        {2, "weapon.power", 140, 200}, {2, "weapon.seconds", 50, 125}, {3, "weapon.power", 200, 400}, {3, "weapon.seconds", 45, 90},
        {0, "armor.share", 70, 100}, {1, "armor.share", 100, 160}, {2, "armor.protection", 30, 45}, {3, "armor.protection", 45, 60},
        {0, "armor.encumbrance", 50, 100}, {1, "armor.encumbrance", 0, 50}, {2, "armor.encumbrance", 0, 25}, {3, "armor.encumbrance", 0, 15},
        {0, "all.condition", 30, 95}, {1, "all.condition", 30, 95}, {2, "all.condition", 30, 95}, {3, "all.condition", 80, 100},
        {2, "poison.weight", 60, 60}, {2, "poison.strength", 40, 120}, {2, "poison.seconds", 196, 603}, {2, "poison.total", 350, 700}, {2, "poison.potency", 27, 253}, {2, "poison.uses", 1000, 5000},
        {2, "fire.weight", 20, 20}, {2, "fire.strength", 25, 70}, {2, "fire.seconds", 196, 603}, {2, "fire.total", 200, 400}, {2, "fire.potency", 27, 253}, {2, "fire.uses", 1000, 5000},
        {2, "disease.weight", 20, 20}, {2, "disease.strength", 15, 50}, {2, "disease.seconds", 196, 1200}, {2, "disease.total", 150, 300}, {2, "disease.potency", 27, 253}, {2, "disease.uses", 1000, 5000},
        {3, "poison.weight", 60, 60}, {3, "poison.strength", 120, 240}, {3, "poison.seconds", 196, 1627}, {3, "poison.total", 500, 1000}, {3, "poison.potency", 100, 447}, {3, "poison.uses", 3000, 8000},
        {3, "fire.weight", 20, 20}, {3, "fire.strength", 70, 140}, {3, "fire.seconds", 196, 1627}, {3, "fire.total", 300, 600}, {3, "fire.potency", 100, 447}, {3, "fire.uses", 3000, 8000},
        {3, "disease.weight", 20, 20}, {3, "disease.strength", 40, 100}, {3, "disease.seconds", 196, 1627}, {3, "disease.total", 250, 500}, {3, "disease.potency", 100, 447}, {3, "disease.uses", 3000, 8000}};
    for (int i = 0; i < kLootQualities; ++i) {
        all.rows[i].there = all.rows[i].enabled = true;
        all.rows[i].suffix = rows[i].suffix;
        all.rows[i].color = rows[i].color;
        all.rows[i].lasting = rows[i].lasting;
    }
    for (const auto& one : values) all.rows[one.quality].values[one.what] = LootRange{one.low, one.high};
    return all;
}

LootStandard Weapon(const std::string& least, const std::string& most, const std::string& seconds, const std::string& name = "Vibro Axe") {
    LootStandard weapon;
    weapon.weapon = true;
    weapon.name = name;
    weapon.values = {{"condition", "1000/1000"}, {kSpeed, seconds}, {kLeast, least}, {kMost, most}, {"cat_wpn_damage.wpn_wound_chance", "9"}};
    return weapon;
}

LootStandard Padded() {
    LootStandard armor;
    armor.name = "Padded Armor Helmet";
    armor.values = {{"condition", "###/###"}, {kUsual, "15.0%"}, {kSpecial, "25.0%"}, {kWeak, "-"}, {kHeavy, "-"}};
    armor.encumbrance[kHeavy] = LootRange{169, 281};
    return armor;
}

std::map<std::string, std::string> Values(const RolledLoot& rolled) {
    std::map<std::string, std::string> values;
    for (const auto& one : rolled.values) EXPECT_TRUE(values.emplace(one).second) << one.first << " twice";
    return values;
}

double Number(const std::map<std::string, std::string>& values, const std::string& name) {
    const auto found = values.find(name);
    return found == values.end() ? -1 : std::atof(found->second.c_str());
}

// The weapons of the pools, and the armor by its two kinds.
const struct { const char* least; const char* most; const char* seconds; } kWeapons[] = {
    {"35", "140", "5"}, {"20", "45", "3"}, {"20", "40", "3.25"}, {"15", "85", "3.25"}, {"80", "110", "5"}, {"25", "56", "4.0"}, {"10", "85", "2.75"}, {"20", "90", "3.5"},
    {"25", "100", "3.1"}, {"25", "50", "3.5"}, {"40", "115", "3.5"}, {"40", "95", "3.3"}, {"17", "35", "3.2"}, {"15", "60", "3"}, {"50", "75", "3.2"}, {"20", "90", "3.4"},
    {"95", "130", "6"}, {"60", "120", "5.25"}, {"60", "220", "4.5"}, {"70", "280", "5"}, {"17", "38", "3.5"}, {"35", "80", "3.1"}, {"40", "85", "4.75"}, {"20", "30", "3.5"},
    {"18", "40", "4.0"}, {"31", "79", "3.9"}, {"80", "150", "6.5"}, {"7", "133", "6.2"}, {"17", "78", "4.0"}, {"25", "70", "4.5"}, {"10", "185", "4.6"}, {"49", "98", "4.0"}, {"100", "150", "7"},
    {"5", "5", "1"}, {"1", "2", "1.2"}};

TEST(LootQualityTest, EveryWeaponInEveryQualityStaysInItsRange) {
    const LootQualities qualities = Qualities();
    const double lowest[] = {70 / 130.0, 1, 1.4 / 1.25, 2}, highest[] = {1, 1.25 / .9, 2, 4};      // damage per second
    const double weakest[] = {.7, 1, .7, .9}, strongest[] = {1, 1.25, 2, 3.6};                      // damage
    LootDice dice(197);
    for (const auto& kind : kWeapons) {
        const LootStandard standard = Weapon(kind.least, kind.most, kind.seconds);
        const double least = std::atof(kind.least), most = std::atof(kind.most), seconds = std::atof(kind.seconds);
        for (int quality = 0; quality < kLootQualities; ++quality) {
            for (int i = 0; i < 3000; ++i) {
                const auto values = Values(qualities.roll(standard, static_cast<LootQuality>(quality), dice));
                const double low = Number(values, kLeast), high = Number(values, kMost), speed = Number(values, kSpeed);
                ASSERT_GE(low, 1);
                ASSERT_LE(low, high);
                ASSERT_GE(speed, 1);
                ASSERT_LE(high, most * highest[quality] * std::max(speed / seconds, 1.0) + 1e-9);
                // the caps: neither the damage per second nor, so slowness can't be bought off with skill, the damage alone
                ASSERT_LE(high / speed, most / seconds * highest[quality] + 1e-9) << kind.most << " " << quality;
                ASSERT_LE(low / speed, std::max(least * highest[quality], seconds) / seconds + 1e-9);
                // (one that can't get faster gets all of it as damage)
                ASSERT_LE(high, std::max(most * std::max(strongest[quality], highest[quality] * std::min(speed / seconds, 1.0)), 1.0) + 1e-9);
                // rounding down costs less than a point, a second the fast ones
                ASSERT_GE(high, std::min(most * weakest[quality], most * lowest[quality] / seconds) - 1);
                ASSERT_GE((high + 1) / (speed - .01), most / seconds * lowest[quality]);
                // one factor for both
                ASSERT_LE(std::fabs(low - high * least / most), 1.01);
            }
        }
    }
}

TEST(LootQualityTest, SecondsHaveTwoDecimals) {
    const LootQualities qualities = Qualities();
    LootDice dice(3);
    bool slower = false, faster = false;
    for (int i = 0; i < 2000; ++i) {
        const std::string speed = Values(qualities.roll(Weapon("150", "425", "9.0"), LootQuality::Exceptional, dice))[kSpeed];
        const size_t dot = speed.find('.');
        ASSERT_NE(std::string::npos, dot);
        ASSERT_TRUE(speed.size() - dot == 2 || (speed.size() - dot == 3 && speed.back() != '0')) << speed;
        slower |= std::stod(speed) > 9;
        faster |= std::stod(speed) < 5;
    }
    EXPECT_TRUE(slower && faster);
}

// "Not more than 1 in 100 exactly at the end of its range", and most in the lower half.
TEST(LootQualityTest, MostAreNearTheLowerEnd) {
    const LootQualities qualities = Qualities();
    LootDice dice(4);
    for (const auto& range : {std::make_pair(LootQuality::Exceptional, LootRange{1.4, 2}), std::make_pair(LootQuality::Legendary, LootRange{2, 4})}) {
        int lower = 0, atTheEnd = 0;
        const int tries = 100000;
        for (int i = 0; i < tries; ++i) {
            const auto values = Values(qualities.roll(Weapon("60000", "120000", "50"), range.first, dice));
            const double power = Number(values, kMost) / 120000 / std::min(Number(values, kSpeed) / 50, 1.0);
            ASSERT_LE(power, range.second.high + 1e-9);
            lower += power < range.second.at(.5);
            atTheEnd += power > range.second.at(.999);
        }
        EXPECT_NEAR(.75, static_cast<double>(lower) / tries, .01);
        EXPECT_LT(atTheEnd, tries / 100);
    }
}

TEST(LootQualityTest, WhatIsMissingIsNotTouched) {
    const LootQualities qualities = Qualities();
    LootDice dice(5);
    for (int quality = 0; quality < kLootQualities; ++quality) {
        for (const auto& nothing : {"", "-", "None", "0"}) {
            const auto weapon = Values(qualities.roll(Weapon(nothing, nothing, nothing), static_cast<LootQuality>(quality), dice));
            EXPECT_EQ(0u, weapon.count(kLeast) + weapon.count(kMost) + weapon.count(kSpeed));
            EXPECT_FALSE(LootQualities::hasQuality(Weapon(nothing, nothing, "3")));
            EXPECT_EQ(0u, Values(qualities.roll(Weapon("20", "45", nothing), static_cast<LootQuality>(quality), dice)).count(kSpeed));
        }
        LootStandard shirt;
        shirt.values = {{"condition", "###/###"}, {"sockets", "-"}};
        const auto clothes = Values(qualities.roll(shirt, static_cast<LootQuality>(quality), dice));
        EXPECT_EQ(1u, clothes.size());
        EXPECT_EQ(1u, clothes.count("condition"));
        EXPECT_FALSE(LootQualities::hasQuality(shirt));
        // bracelets whose kind has no line for it: the client shows one all the same
        shirt.values.clear();
        EXPECT_EQ(1u, Values(qualities.roll(shirt, static_cast<LootQuality>(quality), dice)).count("condition"));
    }
}

TEST(LootQualityTest, ArmorInEveryQuality) {
    LootQualities qualities = Qualities();
    const double lowest[] = {10.5, 15, 30, 45}, highest[] = {15, 24, 45, 60};
    const double special[] = {17.5, 25, 40, 55}, best[] = {25, 40, 55, 60};
    const double light[] = {225, 169, 169, 169}, heavy[] = {281, 225, 197, 186};
    LootDice dice(6);
    for (int quality = 0; quality < kLootQualities; ++quality) {
        for (int i = 0; i < 5000; ++i) {
            const RolledLoot rolled = qualities.roll(Padded(), static_cast<LootQuality>(quality), dice);
            const auto values = Values(rolled);
            ASSERT_GE(Number(values, kUsual), lowest[quality] - .11);
            ASSERT_LE(Number(values, kUsual), highest[quality] + 1e-9);
            ASSERT_GE(Number(values, kSpecial), special[quality] - .11);
            ASSERT_LE(Number(values, kSpecial), best[quality] + 1e-9);
            ASSERT_EQ(0u, values.count(kWeak));
            ASSERT_EQ('%', values.at(kUsual).back());
            ASSERT_GE(Number(values, kHeavy), light[quality]);
            ASSERT_LE(Number(values, kHeavy), heavy[quality]);
            ASSERT_EQ(100u, rolled.whole);
            ASSERT_EQ(0u, values.count("cat_wpn_dot_00.wpn_dot_type"));
        }
    }
    // bone protects from one thing in two
    LootStandard bone = Padded();
    bone.values = {{kUsual, "10.0%"}, {kSpecial, "20.0%"}, {kHeavy, "12"}};
    const auto legendary = Values(qualities.roll(bone, LootQuality::Legendary, dice));
    EXPECT_GE(Number(legendary, kUsual), 45);
    EXPECT_NEAR(std::min(Number(legendary, kUsual) + 10, 60.0), Number(legendary, kSpecial), .11);
    EXPECT_EQ(0u, legendary.count(kHeavy));     // it has one already
    qualities.armorMost = 20;
    EXPECT_LE(Number(Values(qualities.roll(Padded(), LootQuality::Legendary, dice)), kUsual), 20);
}

TEST(LootQualityTest, Condition) {
    const LootQualities qualities = Qualities();
    LootDice dice(7);
    for (int quality = 0; quality < kLootQualities; ++quality) {
        uint32_t least = 1000, most = 0;
        for (int i = 0; i < 5000; ++i) {
            const RolledLoot rolled = qualities.roll(Weapon("20", "45", "3"), static_cast<LootQuality>(quality), dice);
            ASSERT_EQ(750u, rolled.whole);
            const uint32_t left = rolled.whole - rolled.damage;
            ASSERT_EQ(std::to_string(left) + "/750", rolled.condition);
            ASSERT_EQ(rolled.condition, Values(rolled)["condition"]);
            least = std::min(least, left);
            most = std::max(most, left);
        }
        EXPECT_GE(least, quality < 3 ? 225u : 600u);
        EXPECT_LE(most, quality < 3 ? 712u : 750u);
        EXPECT_LT(least, quality < 3 ? 235u : 610u);
    }
}

TEST(LootQualityTest, Names) {
    LootQualities qualities = Qualities();
    LootDice dice(8);
    const auto name = [&] (LootQuality quality, const LootStandard& standard) { return qualities.roll(standard, quality, dice).name; };
    const LootStandard axe = Weapon("70", "280", "5");
    EXPECT_EQ("", name(LootQuality::Ordinary, axe));
    EXPECT_EQ("\\#FFFF00Vibro Axe", name(LootQuality::Better, axe));
    EXPECT_EQ("\\#FFFF00Vibro Axe (Exceptional)", name(LootQuality::Exceptional, axe));
    EXPECT_EQ("\\#FFFF00Vibro Axe (Legendary)", name(LootQuality::Legendary, axe));
    EXPECT_EQ("", name(LootQuality::Legendary, Weapon("70", "280", "5", "")));
    qualities.rows[3].color = "";
    EXPECT_EQ("Vibro Axe (Legendary)", name(LootQuality::Legendary, axe));
}

// At least two ticks, all of them together at most the total; the mind gets half.
TEST(LootQualityTest, DamageOverTime) {
    const LootQualities qualities = Qualities();
    LootDice dice(9);
    const LootStandard axe = Weapon("70", "280", "5");
    std::map<LastingKind, LootRange> strengths[2], totals[2];
    strengths[0] = {{LastingKind::Poison, {40, 120}}, {LastingKind::Fire, {25, 70}}, {LastingKind::Disease, {15, 50}}};
    strengths[1] = {{LastingKind::Poison, {120, 240}}, {LastingKind::Fire, {70, 140}}, {LastingKind::Disease, {40, 100}}};
    totals[0] = {{LastingKind::Poison, {350, 700}}, {LastingKind::Fire, {200, 400}}, {LastingKind::Disease, {150, 300}}};
    totals[1] = {{LastingKind::Poison, {500, 1000}}, {LastingKind::Fire, {300, 600}}, {LastingKind::Disease, {250, 500}}};
    for (int i = 0; i < 2; ++i) {
        const int tries = 200000;
        int with = 0, mind = 0, health = 0;
        std::map<LastingKind, int> kinds;
        for (int n = 0; n < tries; ++n) {
            const auto values = Values(qualities.roll(axe, i ? LootQuality::Legendary : LootQuality::Exceptional, dice));
            WeaponLasting lasting;
            const auto read = [&values] (const std::string& key) { const auto found = values.find(key); return found == values.end() ? std::string() : found->second; };
            ASSERT_FALSE(ReadWeaponLasting(1, read, lasting));
            if (!ReadWeaponLasting(0, read, lasting)) continue;
            ++with;
            ++kinds[lasting.kind];
            mind += lasting.bar == 6;
            health += lasting.bar == 0;
            ASSERT_TRUE(lasting.bar == 0 || lasting.bar == 3 || lasting.bar == 6);
            const double part = lasting.bar == 6 ? .5 : 1;
            const LootRange strength = strengths[i][lasting.kind];
            ASSERT_GE(lasting.strength, std::floor(strength.low * part));
            ASSERT_LE(lasting.strength, strength.high * part);
            const int interval = lasting.kind == LastingKind::Disease ? 40 : 10;
            ASSERT_EQ(0, lasting.seconds % interval);
            const int ticks = lasting.seconds / interval;
            ASSERT_GE(ticks, 2);
            ASSERT_LE(ticks * lasting.strength, totals[i][lasting.kind].high * part);
            ASSERT_GE(lasting.uses, i ? 3000 : 1000);
            ASSERT_LE(lasting.uses, i ? 8000 : 5000);
            ASSERT_GE(lasting.potency, i ? 100 : 27);
            ASSERT_LE(lasting.potency, i ? 447 : 253);
        }
        const auto near = [] (double chance, int seen, int of) { EXPECT_NEAR(chance * of, seen, 3 * std::sqrt(of * chance * (1 - chance))); };
        near(.4, with, tries);
        near(.05, mind, with);
        near(.475, health, with);
        near(.6, kinds[LastingKind::Poison], with);
        near(.2, kinds[LastingKind::Fire], with);
        near(.2, kinds[LastingKind::Disease], with);
    }
}

TEST(LootQualityTest, AWeaponsOwnPoisonAndASecondOfAnotherKind) {
    const LootQualities qualities = Qualities();
    LootDice dice(10);
    LootStandard lance = Weapon("7", "133", "6.2");
    LootWeaponLasting own;
    own.kind = LastingKind::Disease;
    own.strength = 40;
    own.seconds = 240;
    own.potency = LootRange{70, 70};
    own.uses = LootRange{6000, 8000};
    lance.lastings = {own};
    int second = 0;
    for (int i = 0; i < 20000; ++i) {
        const LootQuality quality = i % 2 ? LootQuality::Legendary : i % 4 ? LootQuality::Better : LootQuality::Ordinary;
        const auto values = Values(qualities.roll(lance, quality, dice));
        const auto read = [&values] (const std::string& key) { const auto found = values.find(key); return found == values.end() ? std::string() : found->second; };
        WeaponLasting lasting;
        ASSERT_TRUE(ReadWeaponLasting(0, read, lasting));
        ASSERT_EQ(LastingKind::Disease, lasting.kind);
        ASSERT_EQ(40, lasting.strength);
        ASSERT_EQ("240s", values.at("cat_wpn_dot_00.wpn_dot_duration"));
        ASSERT_EQ("70%", values.at("cat_wpn_dot_00.wpn_dot_potency"));
        ASSERT_TRUE(lasting.uses >= 6000 && lasting.uses <= 8000);
        if (ReadWeaponLasting(1, read, lasting)) {
            ASSERT_EQ(LootQuality::Legendary, quality);
            ASSERT_NE(LastingKind::Disease, lasting.kind);
            ++second;
        }
    }
    EXPECT_NEAR(4000, second, 3 * std::sqrt(10000 * .4 * .6));
}

TEST(LootQualityTest, ReadingNonsense) {
    WeaponLasting lasting;
    const auto with = [&lasting] (const std::string& part, const std::string& value) {
        AttributeList list;
        WriteWeaponLasting(2, WeaponLasting{LastingKind::Fire, 6, 60, 50, 27, 3}, list);
        return ReadWeaponLasting(2, [&] (const std::string& key) {
            for (const auto& one : list) if (one.first == key) return key == WeaponLastingKey(2, part) ? value : one.second;
            return std::string();
        }, lasting);
    };
    EXPECT_TRUE(with("", ""));
    EXPECT_EQ(LastingKind::Fire, lasting.kind);
    EXPECT_EQ(6, lasting.bar);
    EXPECT_EQ(50, lasting.seconds);
    EXPECT_EQ(3, lasting.uses);
    for (const char* bad : {"", "0", "-5", "lots"}) {
        EXPECT_FALSE(with("uses", bad)) << bad;
        EXPECT_FALSE(with("strength", bad)) << bad;
        EXPECT_FALSE(with("duration", bad)) << bad;
        EXPECT_FALSE(with("type", bad)) << bad;
        EXPECT_FALSE(with("attrib", bad)) << bad;
    }
    EXPECT_FALSE(with("potency", "-1"));
    EXPECT_TRUE(with("type", "poison"));
}

TEST(LootQualityTest, SwitchedOff) {
    LootQualities qualities = Qualities();
    LootDice dice(11);
    const LootQualityChances chances{.3, .3, .3};
    qualities.rows[3].enabled = false;
    std::map<LootQuality, int> seen;
    for (int i = 0; i < 10000; ++i) ++seen[qualities.pick(chances, dice)];
    EXPECT_EQ(0, seen[LootQuality::Legendary]);
    EXPECT_NEAR(3000, seen[LootQuality::Exceptional], 150);
    EXPECT_NEAR(4000, seen[LootQuality::Ordinary], 160);
    // the values of its kind then
    qualities.rows[0].enabled = false;
    EXPECT_TRUE(qualities.roll(Weapon("20", "45", "3"), LootQuality::Ordinary, dice).values.empty());
    EXPECT_FALSE(LootQualities().there());
}

// A million kills for each band: within three standard deviations.
TEST(LootQualityTest, RatesByLevel) {
    const struct { int level; LootQualityChances quality; } bands[] = {
        {1, {.05, 0, 0}}, {10, {.08, 0, 0}}, {20, {.12, .0005, 0}}, {40, {.2, .002, .0002}}, {70, {.3, .004, .0004}}, {120, {.4, .0025, .00025}}};
    LootTables tables;
    tables.qualities = Qualities();
    tables.pools["arms"] = {LootItem{1, 10, 1}};
    tables.pools["junk"] = {LootItem{2, 9, 1}};
    tables.pools["armor"] = {LootItem{3, 7, 1}};
    tables.standards[1] = Weapon("20", "45", "3");
    tables.standards[3] = Padded();
    for (const auto& one : bands) {
        LootBand band;
        band.levelFrom = one.level;
        band.chance = 1;
        band.shares = {{"arms", 1}, {"junk", 1}, {"armor", 2}};
        band.quality = one.quality;
        tables.bands.push_back(band);
    }
    LootRule krayt;
    krayt.pool = "arms";
    krayt.match = "%krayt%";
    krayt.chanceFirst = 1;
    krayt.most = 1;
    krayt.exceptional = .02;
    krayt.legendary = .002;
    tables.rules = {krayt};
    LootDice dice(12);
    const auto near = [] (double chance, int64_t seen, int64_t of, const std::string& what) { EXPECT_NEAR(chance * of, seen, 3 * std::sqrt(of * chance * (1 - chance)) + 1e-9) << what; };
    for (int animal = 0; animal < 2; ++animal) {
        for (const auto& one : bands) {
            LootCreature creature;
            creature.name = animal ? "canyon_krayt_dragon" : "somebody";
            creature.humanoid = !animal;
            SetLootLevels(creature, one.level + 5, -1, -1);
            std::map<LootQuality, int64_t> seen;
            int64_t all = 0;
            for (int i = 0; i < (animal ? 200000 : 1000000); ++i) {
                for (const LootDrop& drop : tables.roll(creature, dice).items) {
                    if (drop.pool == "junk") {
                        ASSERT_EQ(LootQuality::Ordinary, drop.quality);
                        continue;
                    }
                    ++all;
                    ++seen[drop.quality];
                }
            }
            const std::string what = creature.name + " " + std::to_string(one.level);
            near(one.quality.better, seen[LootQuality::Better], all, what);
            near(animal ? .02 : one.quality.exceptional, seen[LootQuality::Exceptional], all, what);
            near(animal ? .002 : one.quality.legendary, seen[LootQuality::Legendary], all, what);
        }
    }
}

// Skill mods of looted things (migrations 198 and 199), with the rows that say how many.
LootTables Modded() {
    LootTables tables;
    tables.qualities = Qualities();
    const struct { int quality; double chance, low, high; } rows[] = {{1, 25, 1, 1}, {2, 100, 1, 3}, {3, 100, 2, 3}};
    for (const auto& one : rows) {
        tables.qualities.rows[one.quality].values["all.mod_chance"] = LootRange{one.chance, one.chance};
        tables.qualities.rows[one.quality].values["all.mods"] = LootRange{one.low, one.high};
    }
    for (const char* mod : {"aim", "block", "dodge", "pistol_speed", "surveying", "warcry"}) tables.mods.mods.emplace_back(mod, 1);
    tables.mods.highest = {{5, 2}, {50, 10}, {180, 25}};
    tables.pools["arms"] = {LootItem{1, 10, 1}};
    tables.pools["finery"] = {LootItem{2, 7, 1}};
    tables.pools["bags"] = {LootItem{3, 7, 1}};
    tables.pools["attachments"] = {LootItem{4, 9, 1}};
    tables.standards[1] = Weapon("20", "45", "3");
    tables.standards[2].name = "Shirt";
    tables.standards[2].values = {{"condition", "###/###"}, {"cat_skill_mod_bonus.@stat_n:pistol_speed", "3"}};
    tables.standards[3].bag = true;
    tables.attachmentTypes = {4};
    tables.attachments = {LootAttachments{"humanoid", "", 1}, LootAttachments{"humanoid", "marauder", 2}};
    LootBand band;
    band.levelFrom = 1;
    band.quality = LootQualityChances{.4, .1, .1};
    band.attachment = .1;
    tables.bands = {band};
    return tables;
}

int ModsOf(const RolledLoot& rolled) {
    return static_cast<int>(std::count_if(rolled.values.begin(), rolled.values.end(), [] (const auto& one) { return !ModOfLine(one.first).empty(); }));
}

TEST(LootQualityTest, HowManyModsByQuality) {
    LootTables tables = Modded();
    LootDice dice(21);
    for (const char* pool : {"arms", "finery"}) {
        LootRule rule;
        rule.pool = pool;
        rule.match = "humanoid";
        rule.chanceFirst = rule.most = 1;
        tables.rules = {rule};
        LootCreature creature;
        creature.humanoid = true;
        SetLootLevels(creature, 50, -1, -1);
        std::map<LootQuality, std::map<int, int>> seen;
        for (int i = 0; i < 100000; ++i) {
            for (const LootDrop& drop : tables.roll(creature, dice).items) {
                if (drop.pool != pool) continue;
                const RolledLoot rolled = tables.rollQuality(drop, dice);
                ASSERT_EQ(drop.mods, ModsOf(rolled));
                ASSERT_EQ(drop.quality, rolled.quality);
                ++seen[drop.quality][drop.mods];
                // its kind's own mod isn't rolled again
                std::set<std::string> lines;
                for (const auto& one : rolled.values) ASSERT_TRUE(lines.insert(one.first).second) << one.first;
                if (pool == std::string("finery")) ASSERT_EQ(0u, lines.count("cat_skill_mod_bonus.@stat_n:pistol_speed"));
            }
        }
        const bool clothes = pool == std::string("finery");
        // clothes that are better have one, or they aren't better
        EXPECT_NEAR(clothes ? 0 : 30000, seen[LootQuality::Better][0], 500) << pool;
        EXPECT_NEAR(10000, seen[LootQuality::Better][1], 300) << pool;
        EXPECT_EQ(clothes ? 1u : 2u, seen[LootQuality::Better].size() - (clothes ? 1 : 0)) << pool;
        for (int mods : {1, 2, 3}) EXPECT_NEAR(3333, seen[LootQuality::Exceptional][mods], 200) << pool;
        for (int mods : {2, 3}) EXPECT_NEAR(5000, seen[LootQuality::Legendary][mods], 250) << pool;
        EXPECT_EQ(0, seen[LootQuality::Exceptional][0] + seen[LootQuality::Legendary][0] + seen[LootQuality::Legendary][1]) << pool;
        EXPECT_NEAR(clothes ? 70000 : 40000, seen[LootQuality::Ordinary][0], 600) << pool;
        EXPECT_EQ(1u, seen[LootQuality::Ordinary].size()) << pool;
    }
}

// The Nightsisters' clothes: always one, and then they are better than ordinary. Not a bag.
TEST(LootQualityTest, ARuleThatAlwaysGivesOne) {
    LootTables tables = Modded();
    LootDice dice(22);
    LootRule rule;
    rule.match = "humanoid";
    rule.chanceFirst = rule.most = rule.mods = 1;
    rule.pool = "finery";
    tables.rules = {rule};
    rule.pool = "bags";
    tables.rules.push_back(rule);
    LootCreature creature;
    creature.humanoid = true;
    SetLootLevels(creature, 50, -1, -1);
    for (int i = 0; i < 5000; ++i) {
        for (const LootDrop& drop : tables.roll(creature, dice).items) {
            if (drop.pool == "finery") {
                ASSERT_NE(LootQuality::Ordinary, drop.quality);
                ASSERT_GE(ModsOf(tables.rollQuality(drop, dice)), 1);
            } else if (drop.pool == "bags") {
                ASSERT_EQ(LootQuality::Ordinary, drop.quality);
                ASSERT_EQ(0, ModsOf(tables.rollQuality(drop, dice)));
            }
        }
    }
}

// The headings of the examine window once each: mods come before damage over time.
TEST(LootQualityTest, ModsStandTogether) {
    LootTables tables = Modded();
    LootDice dice(23);
    LootDrop drop;
    drop.item = LootItem{1, 10, 1};
    drop.quality = LootQuality::Legendary;
    drop.level = 50;
    drop.mods = 3;
    int both = 0;
    for (int i = 0; i < 1000; ++i) {
        std::string order;
        for (const auto& one : tables.rollQuality(drop, dice).values) {
            const char kind = !ModOfLine(one.first).empty() ? 'm' : one.first.compare(0, 11, "cat_wpn_dot") == 0 ? 'd' : '.';
            if (order.empty() || order.back() != kind) order += kind;
        }
        ASSERT_TRUE(order == ".m" || order == ".md") << order;
        both += order == ".md";
    }
    EXPECT_NEAR(400, both, 60);
}

TEST(LootQualityTest, Attachments) {
    LootTables tables = Modded();
    LootDice dice(24);
    const auto share = [&] (const char* group, bool humanoid, int level) {
        LootCreature creature;
        creature.group = group;
        creature.humanoid = humanoid;
        // an own level of 0: carries nothing (the probots)
        SetLootLevels(creature, 50, level, -1);
        int found = 0;
        for (int i = 0; i < 100000; ++i) {
            for (const LootDrop& drop : tables.roll(creature, dice).items) {
                EXPECT_EQ("attachments", drop.pool);
                EXPECT_EQ(LootQuality::Ordinary, drop.quality);
                const RolledLoot rolled = tables.rollQuality(drop, dice);
                EXPECT_TRUE(rolled.name.empty() && rolled.condition.empty());
                EXPECT_EQ(rolled.values.size(), static_cast<size_t>(ModsOf(rolled)));
                EXPECT_GE(rolled.values.size(), 1u);
                EXPECT_LE(rolled.values.size(), 3u);
                ++found;
            }
        }
        return found / 1e5;
    };
    EXPECT_NEAR(.1, share("", true, 50), .004);
    EXPECT_NEAR(.2, share("Marauder", true, 50), .005);
    EXPECT_EQ(0, share("", false, 50));
    EXPECT_EQ(0, share("", true, 0));
    // before migration 198: none, not even from a rule, because it would have nothing on it
    LootRule rule;
    rule.pool = "attachments";
    rule.match = "humanoid";
    rule.chanceFirst = rule.most = 1;
    tables.rules = {rule};
    tables.mods = LootMods();
    EXPECT_EQ(0, share("", true, 50));
}

// Before migration 197.
TEST(LootQualityTest, WithoutTables) {
    LootTables tables;
    LootDrop drop;
    drop.item.type = 1;
    LootDice dice(13);
    EXPECT_TRUE(tables.rollQuality(drop, dice).values.empty());
    tables.standards[1] = Weapon("20", "45", "3");
    EXPECT_TRUE(tables.rollQuality(drop, dice).values.empty());
    EXPECT_FALSE(tables.hasQuality(1));
}

TEST(LootQualityTest, Json) {
    EXPECT_EQ("[]", AsJson({}));
    EXPECT_EQ("[{\"name\": \"a.b\", \"value\": \"60s\"}, {\"name\": \"c\", \"value\": \"\"}]", AsJson({{"a.b", "60s"}, {"c", ""}}));
}

}  // namespace
