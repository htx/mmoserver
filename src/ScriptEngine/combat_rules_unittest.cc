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

// The combat rules (data/script/combat/rules.cs), asked as the zone asks
// them, against what the guide (An Empire Divided, 2003) and the swganh wiki
// (pages and revisions: rules.cs) say, with examples worked out by hand. The
// dice are fixed where a result depends on them. An attack rolls for the hit, the
// damage, the block, dodge or counterattack of who has the skill for it (bare hands
// also for which), each body part, each effect that has a chance, the wound (three more
// for where), and for bleeding or fire, in this order.

#include <algorithm>
#include <initializer_list>
#include <map>
#include <string>
#include <vector>

#include <gtest/gtest.h>

#include "ScriptEngine/CombatRules.h"
#include "ScriptEngine/testdata/dotnet_test.h"

namespace {

// The noob CDEF pistol new characters get (p. 392).
CombatWeapon noobCdef() {
    CombatWeapon w;
    w.group = "pistol";
    w.damageType = "energy";
    w.minDamage = 50;
    w.maxDamage = 80;
    w.speed = 4;
    w.zeroMod = -10;
    w.midMod = 30;
    w.maxMod = -90;
    w.midRange = 15;
    w.maxRange = 64;
    return w;
}

// Bodies take 2 m of a distance: 17 m apart is the CDEF's ideal 15.
CombatAttack cdefAttack(float distance = 17) {
    CombatAttack a;
    a.weapon = noobCdef();
    a.distance = distance;
    return a;
}

class CombatRulesTest : public ::testing::Test {
protected:
    void SetUp() override {
        if (!dotnet_test::ready()) {
            FAIL() << "the test scripts are not there: build csharp_test_scripts";
        }
        dotnet_test::errors.clear();
        rules_.use(dotnet_test::scripts());
    }

    void TearDown() override {
        roll({});
        EXPECT_TRUE(dotnet_test::errors.empty()) << dotnet_test::errors.front();
    }

    // These, over and over; none: random ones.
    void roll(std::initializer_list<double> rolls) {
        if (dotnet_test::scripts().combat()) {
            dotnet_test::scripts().combat()->fixRolls(rolls.begin(), static_cast<int32_t>(rolls.size()));
        }
    }

    CombatOutcome attack(const CombatAttack& a, std::initializer_list<double> rolls = {0}) {
        roll(rolls);
        const CombatOutcome outcome = rules_.attack(a);
        EXPECT_TRUE(outcome.ok);
        return outcome;
    }

    float chance(const CombatAttack& a) { return attack(a).chance; }

    CombatRules rules_;
};

// 66 plus half the weapon's modifier, which goes in straight lines from point
// blank to ideal to longest range (p. 66).
TEST_F(CombatRulesTest, AccuracyFollowsTheWeaponsCurve) {
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    a.weapon.zeroMod = -40;
    a.weapon.maxMod = -80;
    EXPECT_FLOAT_EQ(46, (a.distance = 0, chance(a)));
    EXPECT_FLOAT_EQ(46, (a.distance = 2, chance(a)));
    EXPECT_FLOAT_EQ(56, (a.distance = 9.5f, chance(a)));
    EXPECT_FLOAT_EQ(66, (a.distance = 17, chance(a)));
    EXPECT_FLOAT_EQ(46, (a.distance = 41.5f, chance(a)));
    EXPECT_FLOAT_EQ(26, (a.distance = 66, chance(a)));
    EXPECT_FLOAT_EQ(26, (a.distance = 100, chance(a)));
}

// The target window with the noob CDEF, standing against a womp rat
// (docs/COMBAT.md): -15 at 2 m, +3 at 8, +23 at 16, -31 at 40, the client
// adding its own -5.
TEST_F(CombatRulesTest, AccuracyMatchesTheTargetWindow) {
    EXPECT_NEAR(66 + (-15 + 5) / 2.0, chance(cdefAttack(2)), 1);
    EXPECT_NEAR(66 + (3 + 5) / 2.0, chance(cdefAttack(8)), 1);
    EXPECT_NEAR(66 + (23 + 5) / 2.0, chance(cdefAttack(16)), 1);
    EXPECT_NEAR(66 + (-31 + 5) / 2.0, chance(cdefAttack(40)), 1);
}

// Novice Marksman, +10 pistol accuracy (p. 145), with the starter pistol.
TEST_F(CombatRulesTest, ANoviceMarksmanHitsAsWorkedOut) {
    CombatAttack a = cdefAttack();
    a.attacker.skillMods["pistol_accuracy"] = 10;
    EXPECT_FLOAT_EQ(86, chance(a));                         // 66 + (10 + 30) / 2
    EXPECT_FLOAT_EQ(66, (a.distance = 1, chance(a)));       // 66 + (10 - 10) / 2
    EXPECT_FLOAT_EQ(26, (a.distance = 66, chance(a)));      // 66 + (10 - 90) / 2
}

TEST_F(CombatRulesTest, PosturesCount) {
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    a.attacker.skillMods["pistol_accuracy"] = 10;
    EXPECT_FLOAT_EQ(71, chance(a));
    // The attacker's counts in full, the target's half.
    a.attacker.posture = "kneeling";
    EXPECT_FLOAT_EQ(86, chance(a));
    a.defender.posture = "kneeling";
    EXPECT_FLOAT_EQ(83.5f, chance(a));
    a.defender.posture = "prone";
    EXPECT_FLOAT_EQ(73.5f, chance(a));
    a.accuracyBonus = -30;
    a.attacker.posture = "prone";
    EXPECT_FLOAT_EQ(58.5f, chance(a));
    // Melee attacks hit the kneeling and the lying more easily.
    CombatAttack blow;
    blow.weapon.group = "onehandmelee";
    blow.distance = 1;
    EXPECT_FLOAT_EQ(66, chance(blow));
    blow.defender.posture = "kneeling";
    EXPECT_FLOAT_EQ(68.5f, chance(blow));
    blow.defender.posture = "prone";
    EXPECT_FLOAT_EQ(78.5f, chance(blow));
    blow.defender.posture = "knocked_down";
    EXPECT_FLOAT_EQ(78.5f, chance(blow));
}

TEST_F(CombatRulesTest, RunningCostsAccuracy) {
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    a.attacker.speed = 1.5f;                    // walks
    EXPECT_FLOAT_EQ(66, chance(a));
    a.attacker.speed = 5.4f;
    EXPECT_FLOAT_EQ(41, chance(a));
    a.attacker.skillMods["pistol_hit_while_moving"] = 30;
    EXPECT_FLOAT_EQ(56, chance(a));
    a.attacker.speed = 0;
    EXPECT_FLOAT_EQ(66, chance(a));
    a.attacker.skillMods["pistol_accuracy_while_standing"] = 15;
    EXPECT_FLOAT_EQ(73.5f, chance(a));
    a.attacker.posture = "kneeling";
    EXPECT_FLOAT_EQ(81, chance(a));
    // A running target is hard to hit, by blows too.
    CombatAttack blow;
    blow.defender.speed = 5.4f;
    EXPECT_FLOAT_EQ(53.5f, chance(blow));
}

// The speed told last may be from before someone lay down or fell.
TEST_F(CombatRulesTest, OnlyWhoStandsRuns) {
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    a.attacker.speed = 5.4f;
    a.attacker.skillMods["pistol_hit_while_moving"] = 40;
    a.attacker.posture = "prone";
    a.accuracyBonus = -10;
    EXPECT_FLOAT_EQ(86, chance(a));                         // 66 + 30 - 10
    a.attacker.posture = "kneeling";
    EXPECT_FLOAT_EQ(71, chance(a));                         // 66 + 15 - 10
    CombatAttack blow;
    blow.defender.speed = 5.4f;
    blow.defender.posture = "knocked_down";
    EXPECT_FLOAT_EQ(78.5f, chance(blow));                   // 66 + 25 / 2
    blow.defender.posture = "prone";
    EXPECT_FLOAT_EQ(78.5f, chance(blow));
}

TEST_F(CombatRulesTest, DefenceCountsHalfAndUpTo125) {
    CombatAttack a;
    a.weapon.group = "onehandmelee";
    a.defender.skillMods["melee_defense"] = 25;
    a.defender.skillMods["ranged_defense"] = 100;
    EXPECT_FLOAT_EQ(53.5f, chance(a));
    a.accuracyBonus = 15;
    EXPECT_FLOAT_EQ(68.5f, chance(a));
    a.defender.skillMods["melee_defense"] = 125;
    EXPECT_FLOAT_EQ(18.5f, chance(a));
    a.defender.skillMods["melee_defense"] = 200;
    EXPECT_FLOAT_EQ(18.5f, chance(a));
}

// Heavy weapons and lightsabers have skills of their own.
TEST_F(CombatRulesTest, AWeaponsOwnSkillComesBeforeItsGroups) {
    CombatAttack a;
    a.weapon.group = "launcher";
    a.weapon.skill = "heavy_rocket_launcher";
    a.weapon.speed = 10;
    a.attacker.skillMods["heavy_rocket_launcher_accuracy"] = 40;
    a.attacker.skillMods["heavy_rocket_launcher_speed"] = 20;
    a.attacker.skillMods["ranged_accuracy"] = 6;
    a.attacker.skillMods["heavy_acid_beam_accuracy"] = 50;
    EXPECT_FLOAT_EQ(89, chance(a));
    EXPECT_FLOAT_EQ(8, attack(a).delay);
    // The acid rifle is a rifle by its group only.
    a.weapon.group = "rifle";
    a.weapon.skill = "heavy_rifle_acid";
    a.attacker.skillMods = {{"rifle_accuracy", 50}, {"heavy_rifle_acid_accuracy", 10}};
    EXPECT_FLOAT_EQ(71, chance(a));
    a.weapon.group = "flamethrower";
    a.weapon.skill = "";
    a.attacker.skillMods = {{"heavy_flame_thrower_accuracy", 10}};
    EXPECT_FLOAT_EQ(71, chance(a));
    a.weapon.group = "saber";
    a.weapon.skill = "polearmlightsaber";
    a.attacker.skillMods = {{"polearmlightsaber_accuracy", 20}, {"polearmlightsaber_speed", 30}, {"onehandlightsaber_accuracy", 50}};
    EXPECT_FLOAT_EQ(76, chance(a));
    EXPECT_FLOAT_EQ(7, attack(a).delay);
}

// Grenades: the Commando's thrown_accuracy and thrown_speed, at range.
TEST_F(CombatRulesTest, ThrownWeaponsHaveTheirOwnSkill) {
    CombatAttack a;
    a.weapon.group = "thrown";
    a.weapon.speed = 10;
    a.attacker.skillMods = {{"thrown_accuracy", 40}, {"thrown_speed", 20}, {"unarmed_accuracy", 50}, {"unarmed_speed", 50}};
    EXPECT_FLOAT_EQ(86, chance(a));
    EXPECT_FLOAT_EQ(8, attack(a).delay);
    a.defender.skillMods["melee_defense"] = 50;
    EXPECT_FLOAT_EQ(86, chance(a));
    a.defender.skillMods["ranged_defense"] = 50;
    EXPECT_FLOAT_EQ(61, chance(a));
    // An Empire Divided, p. 392: 32 m.
    EXPECT_TRUE(rules_.inRange(a.weapon, 34));
    EXPECT_FALSE(rules_.inRange(a.weapon, 35));
}

TEST_F(CombatRulesTest, NoAttackIsCertainNorHopeless) {
    CombatAttack a = cdefAttack(66);
    a.defender.skillMods["ranged_defense"] = 125;
    EXPECT_FLOAT_EQ(5, chance(a));
    a.distance = 17;
    a.accuracyBonus = 200;
    EXPECT_FLOAT_EQ(95, chance(a));
    // A creature's own to-hit takes the place of the 66.
    CombatAttack bite;
    bite.attacker.toHit = 28;
    EXPECT_FLOAT_EQ(28, chance(bite));
    bite.defender.skillMods["melee_defense"] = 10;
    EXPECT_FLOAT_EQ(23, chance(bite));
    // Lairs do not dodge.
    bite.defender.kind = "object";
    EXPECT_FLOAT_EQ(95, chance(bite));
}

TEST_F(CombatRulesTest, TheChanceIsTheShareOfHits) {
    CombatAttack a;
    a.weapon.group = "polearm";
    a.attacker.skillMods["polearm_accuracy"] = 20;
    EXPECT_TRUE(attack(a, {0.759}).hit);
    EXPECT_FALSE(attack(a, {0.761}).hit);
    roll({});
    int hits = 0;
    for (int i = 0; i < 10000; ++i) hits += rules_.attack(a).hit;
    EXPECT_NEAR(7600, hits, 250);
}

TEST_F(CombatRulesTest, DamageSpansTheWeapon) {
    CombatAttack a = cdefAttack();
    EXPECT_EQ(50, attack(a, {0}).damage);
    EXPECT_EQ(65, attack(a, {0, 0.5, 0.5, 0.9}).damage);
    EXPECT_EQ(80, attack(a, {0, 0.9999, 0.5, 0.9}).damage);
    a.damageMultiplier = 2;
    EXPECT_EQ(130, attack(a, {0, 0.5, 0.5, 0.9}).damage);
    EXPECT_EQ(0, attack(a, {0.99}).damage);
}

// Players do half as much more, a quarter of that to each other.
TEST_F(CombatRulesTest, PlayersHitHarderButNotEachOther) {
    CombatAttack a = cdefAttack();
    a.attacker.kind = "player";
    EXPECT_EQ(75, attack(a, {0}).damage);
    EXPECT_EQ(120, attack(a, {0, 0.9999, 0.5, 0.9}).damage);
    a.defender.kind = "object";
    EXPECT_EQ(75, attack(a, {0}).damage);
    a.weapon.minDamage = a.weapon.maxDamage = 100;
    a.defender.kind = "player";
    EXPECT_EQ(38, attack(a).damage);            // 100 x 1.5 x 0.25 = 37.5
    a.attacker.kind = "creature";
    EXPECT_EQ(100, attack(a).damage);
}

// "Probably 99%" less with a weapon one hasn't learned to use, and its bleeding "will
// not go off" (wiki, Weapon Certifications). A hit is a hit all the same, and does 1.
TEST_F(CombatRulesTest, AWeaponNotLearnedDoesNextToNothing) {
    CombatAttack a = cdefAttack();
    a.attacker.kind = "player";
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.weapon.woundChance = 100;
    const CombatOutcome learned = attack(a);
    EXPECT_EQ(1500, learned.damage);
    EXPECT_FALSE(learned.wounds.empty());
    EXPECT_FALSE(learned.lasting.empty());

    a.weapon.certified = false;
    const CombatOutcome not_learned = attack(a);
    EXPECT_EQ(15, not_learned.damage);
    EXPECT_TRUE(not_learned.wounds.empty());
    EXPECT_TRUE(not_learned.lasting.empty());
    EXPECT_FLOAT_EQ(learned.chance, not_learned.chance);
    EXPECT_FLOAT_EQ(learned.delay, not_learned.delay);

    a.weapon.minDamage = a.weapon.maxDamage = 50;
    EXPECT_EQ(1, attack(a).damage);
}

// 10-20 every 4 s; a Novice Brawler has +15 damage and +5 speed.
TEST_F(CombatRulesTest, BareHandsAreWeakWithoutTraining) {
    CombatAttack a;
    a.attacker.kind = "player";
    a.weapon.minDamage = a.weapon.maxDamage = 0;
    EXPECT_EQ(15, attack(a, {0}).damage);
    EXPECT_EQ(30, attack(a, {0, 0.9999, 0.5, 0.9}).damage);
    EXPECT_FLOAT_EQ(4, attack(a).delay);
    a.attacker.skillMods["unarmed_damage"] = 15;
    a.attacker.skillMods["unarmed_speed"] = 5;
    EXPECT_EQ(38, attack(a, {0}).damage);                       // 25 x 1.5 = 37.5
    EXPECT_EQ(45, attack(a, {0, 0.5, 0.5, 0.9}).damage);        // 30 x 1.5
    EXPECT_FLOAT_EQ(3.8f, attack(a).delay);
    // Not with a blade.
    a.weapon.group = "onehandmelee";
    a.weapon.minDamage = a.weapon.maxDamage = 100;
    EXPECT_EQ(150, attack(a).damage);
}

// The wiki's Master of Teras Kasi (250 unarmed damage) with a vibroknuckler,
// 50-200 and light armour piercing, and Unarmed Hit 3 (x4) against medium
// armour with 15%: 2700 at best, 1148 of it get through.
TEST_F(CombatRulesTest, TheWikisVibroknucklerExample) {
    CombatAttack a;
    a.attacker.kind = "player";
    a.attacker.skillMods["unarmed_damage"] = 250;
    a.weapon.minDamage = 50;
    a.weapon.maxDamage = 200;
    a.weapon.armorPiercing = 1;
    a.damageMultiplier = 4;
    EXPECT_EQ(1800, attack(a, {0}).damage);
    EXPECT_EQ(2700, attack(a, {0, 0.99999, 0.5, 0.9}).damage);
    a.defender.armorRating = 2;
    a.defender.armor["kinetic"] = 15;
    EXPECT_EQ(1147, attack(a, {0, 0.99999, 0.5, 0.9}).damage);  // the roll is never quite 1
}

// The wiki's Dark Trooper, 720-830 and One-Hand Hit 3 (x4), against mitigation
// 3, unarmed toughness 57 and Jedi toughness 45 (without its intimidation,
// food and armour): mitigation leaves 720-764, x4 is 2880-3056, x 0.43 x 0.55.
TEST_F(CombatRulesTest, MitigationNarrowsTheRangeBeforeToughness) {
    CombatAttack a;
    a.weapon.group = "onehandmelee";
    a.weapon.minDamage = 720;
    a.weapon.maxDamage = 830;
    a.damageMultiplier = 4;
    a.defender.kind = "player";
    a.defender.meleeMitigation = 3;
    EXPECT_EQ(2880, attack(a, {0}).damage);
    EXPECT_EQ(3056, attack(a, {0, 0.99999, 0.5, 0.9}).damage);
    a.defender.weapon = "unarmed";
    a.defender.skillMods["unarmed_toughness"] = 57;
    a.defender.skillMods["jedi_toughness"] = 45;
    EXPECT_EQ(681, attack(a, {0}).damage);
    EXPECT_EQ(723, attack(a, {0, 0.99999, 0.5, 0.9}).damage);
    // Holding something else, only the Jedi's own is left; against a shot too.
    a.defender.weapon = "polearm";
    EXPECT_EQ(1584, attack(a, {0}).damage);
    a.defender.weapon = "unarmed";
    a.weapon.group = "rifle";
    EXPECT_EQ(1584, attack(a, {0}).damage);
    EXPECT_EQ(1826, attack(a, {0, 0.99999, 0.5, 0.9}).damage);  // 830 x 4 x 0.55: melee mitigation only
    a.defender.meleeMitigation = 0;
    a.defender.rangedMitigation = 1;
    EXPECT_EQ(1778, attack(a, {0, 0.99999, 0.5, 0.9}).damage);  // 808 x 4 x 0.55 = 1777.6
    // A lightsaber: nothing of the Jedi's own, all of the saber's.
    a.weapon.group = "saber";
    a.defender.rangedMitigation = 0;
    a.defender.weapon = "saber";
    a.defender.weaponSkill = "onehandlightsaber";
    a.defender.skillMods["lightsaber_toughness"] = 55;
    EXPECT_EQ(1296, attack(a, {0}).damage);                     // 2880 x 0.45
}

TEST_F(CombatRulesTest, BlowsHurtTheKneelingAndTheLyingMore) {
    const auto damage = [this] (const char* group, const char* posture) {
        CombatAttack a;
        a.weapon.group = group;
        a.weapon.minDamage = a.weapon.maxDamage = 100;
        a.defender.posture = posture;
        return attack(a).damage;
    };
    EXPECT_EQ(100, damage("polearm", "standing"));
    EXPECT_EQ(125, damage("polearm", "kneeling"));
    EXPECT_EQ(150, damage("polearm", "prone"));
    EXPECT_EQ(150, damage("unarmed", "knocked_down"));
    EXPECT_EQ(100, damage("rifle", "kneeling"));
    EXPECT_EQ(100, damage("rifle", "knocked_down"));
}

// p. 388: 100 damage becomes 156 two levels above the armour, 25 two below;
// half of that gets through 50%.
TEST_F(CombatRulesTest, ArmourRatingFollowsTheGuide) {
    const auto damage = [this] (int pierce, int armor, float effectiveness) {
        CombatAttack a = cdefAttack();
        a.weapon.minDamage = a.weapon.maxDamage = 100;
        a.weapon.armorPiercing = pierce;
        a.defender.armorRating = armor;
        a.defender.armor["energy"] = effectiveness;
        return attack(a).damage;
    };
    EXPECT_EQ(78, damage(2, 0, 50));
    EXPECT_EQ(63, damage(3, 2, 50));            // 62.5
    EXPECT_EQ(50, damage(1, 1, 50));
    EXPECT_EQ(25, damage(0, 1, 50));
    EXPECT_EQ(13, damage(0, 2, 50));            // 12.5
    // No armour, or none against this damage: the ratings don't count.
    EXPECT_EQ(100, damage(2, 0, 0));
    EXPECT_EQ(100, damage(3, 1, 0));
    EXPECT_EQ(100, damage(0, 2, 0));
}

TEST_F(CombatRulesTest, ArmourTakesItsShareOfTheDamageType) {
    CombatAttack a = cdefAttack();
    // Light armour against an unrated weapon: half; 40% against energy.
    a.defender.armorRating = 1;
    a.defender.armor["energy"] = 40;
    a.defender.armor["kinetic"] = 90;
    EXPECT_EQ(20, attack(a, {0, 0.5, 0.5, 0.9}).damage);
    // Never less than 1.
    a.defender.armor["energy"] = 100;
    EXPECT_EQ(1, attack(a, {0, 0.5, 0.5, 0.9}).damage);
}

// "The Complete Guide to Armor and Armorcrafting" (JaatoWaals, 6 April 2004), its
// examples of 100 points: on light armour that protects from 40%, 60 of a weapon
// rated light get through, 30 of an unrated one and 75 of a medium one.
TEST_F(CombatRulesTest, WornArmourKeepsOutWhatTheGuideSays) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 100;
    a.defender.armorPieces["chest"].rating = 1;
    a.defender.armorPieces["chest"].effectiveness["energy"] = 40;
    const struct { int pierce, through, absorbed; } examples[] = {{1, 60, 40}, {0, 30, 70}, {2, 75, 25}};
    for (const auto& example : examples) {
        a.weapon.armorPiercing = example.pierce;
        const CombatOutcome outcome = attack(a, {0, 0, 0, 0.9});
        ASSERT_EQ(1u, outcome.bodyHits.size());
        EXPECT_EQ("chest", outcome.bodyHits[0].part);
        EXPECT_EQ(example.through, outcome.damage);
        EXPECT_EQ(example.through, outcome.bodyHits[0].health + outcome.bodyHits[0].action + outcome.bodyHits[0].mind);
        EXPECT_EQ(example.absorbed, outcome.bodyHits[0].absorbed);
    }
    // Vulnerable to this damage: neither protection nor a bonus.
    a.weapon.damageType = "kinetic";
    CombatOutcome outcome = attack(a, {0, 0, 0, 0.9});
    EXPECT_EQ(100, outcome.damage);
    EXPECT_EQ(0, outcome.bodyHits[0].absorbed);
    // Rated above armour that hardly protects, a weapon does more.
    a.weapon.damageType = "energy";
    a.defender.armorPieces["chest"].effectiveness["energy"] = 10;
    outcome = attack(a, {0, 0, 0, 0.9});
    EXPECT_EQ(113, outcome.damage);             // 112.5
    EXPECT_EQ(-13, outcome.bodyHits[0].absorbed);
}

TEST_F(CombatRulesTest, WornArmourProtectsThePartsItCovers) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 300;
    a.weapon.armorPiercing = 1;
    a.defender.armorPieces["chest"].rating = 1;
    a.defender.armorPieces["chest"].effectiveness["energy"] = 50;
    EXPECT_EQ(150, attack(a, {0, 0, 0, 0.9}).damage);       // chest
    EXPECT_EQ(300, attack(a, {0, 0, 0.6, 0.9}).damage);     // feet
    EXPECT_EQ(300, attack(a, {0, 0, 0.9, 0.9}).damage);     // head
    // Each bit of a scatter attack meets the armour where it lands.
    a.special = true;
    a.parts = 3;
    const CombatOutcome outcome = attack(a, {0, 0, 0, 0.6, 0.9, 0.99});
    ASSERT_EQ(3u, outcome.bodyHits.size());
    EXPECT_EQ(250, outcome.damage);
    EXPECT_EQ(50, outcome.bodyHits[0].absorbed);
    EXPECT_EQ(0, outcome.bodyHits[1].absorbed);
    EXPECT_EQ(0, outcome.bodyHits[2].absorbed);
    // The pool is the one that took the most, not the one that was dealt the most.
    a.parts = 2;
    a.defender.armorPieces["chest"].effectiveness["energy"] = 90;
    EXPECT_EQ("mind", attack(a, {0, 0, 0, 0.9, 0.99}).pool);
}

// Rounding doesn't make a part without protection keep anything out.
TEST_F(CombatRulesTest, OnlyArmourThatProtectsKeepsSomethingOut) {
    CombatAttack a = cdefAttack();
    a.weapon.armorPiercing = 1;
    a.special = true;
    a.parts = 3;
    a.defender.armorPieces["chest"].rating = 1;
    a.defender.armorPieces["chest"].effectiveness["energy"] = 50;
    a.defender.armorPieces["feet"].rating = 1;      // vulnerable
    for (int damage = 1; damage < 200; ++damage) {
        a.weapon.minDamage = a.weapon.maxDamage = static_cast<float>(damage);
        const CombatOutcome outcome = attack(a, {0, 0, 0, 0.6, 0.6, 0.99});
        ASSERT_EQ(3u, outcome.bodyHits.size());
        EXPECT_EQ("feet", outcome.bodyHits[1].part);
        EXPECT_EQ(0, outcome.bodyHits[1].absorbed) << damage;
        EXPECT_EQ(0, outcome.bodyHits[2].absorbed) << damage;
    }
}

// What gets through and what is kept out add up to the damage dealt.
TEST_F(CombatRulesTest, ArmourLosesNoPoints) {
    CombatAttack a = cdefAttack();
    a.defender.armorPieces["chest"].rating = 1;
    a.defender.armorPieces["chest"].effectiveness["energy"] = 33;
    for (int damage = 1; damage < 200; ++damage) {
        a.weapon.minDamage = a.weapon.maxDamage = static_cast<float>(damage);
        for (a.parts = 1; a.parts <= 3; ++a.parts) {
            const CombatOutcome outcome = attack(a, {0, 0, 0, 0.9, 0, 0.99});
            int taken = 0, absorbed = 0;
            for (const CombatBodyHit& hit : outcome.bodyHits) {
                EXPECT_GE(std::min({hit.health, hit.action, hit.mind}), 0);
                taken += hit.health + hit.action + hit.mind;
                absorbed += hit.absorbed;
            }
            EXPECT_EQ(outcome.damage, taken);
            EXPECT_GE(taken, 1);
            EXPECT_EQ(damage, taken + absorbed);
        }
    }
}

TEST_F(CombatRulesTest, PoolsFollowTheWeights) {
    CombatAttack a = cdefAttack();
    // 55.3% health, 32.1% action, 12.6% mind.
    EXPECT_EQ("health", attack(a, {0, 0, 0.552, 0.9}).pool);
    EXPECT_EQ("action", attack(a, {0, 0, 0.554, 0.9}).pool);
    EXPECT_EQ("action", attack(a, {0, 0, 0.873, 0.9}).pool);
    EXPECT_EQ("mind", attack(a, {0, 0, 0.875, 0.9}).pool);
    EXPECT_EQ("mind", attack(a, {0, 0, 0.9999, 0.9}).pool);
    a.pools = {"action", "mind"};
    EXPECT_EQ("action", attack(a, {0, 0, 0, 0.9}).pool);
    EXPECT_EQ("mind", attack(a, {0, 0, 0.5, 0.9}).pool);
}

// The nine parts (wiki, Hit Locations): 80% of the damage for the pool of the
// part, 10% for each other.
TEST_F(CombatRulesTest, HitsHurtAllThreePools) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 100;
    const struct { double roll; const char* part; int health, action, mind; } parts[] = {
        {0.18, "chest", 80, 10, 10}, {0.2, "left_bicep", 80, 10, 10}, {0.25, "right_bicep", 80, 10, 10},
        {0.3, "left_bracer", 80, 10, 10}, {0.4, "right_bracer", 80, 10, 10}, {0.5, "hands", 80, 10, 10},
        {0.6, "feet", 10, 80, 10}, {0.8, "legs", 10, 80, 10}, {0.9, "head", 10, 10, 80}};
    for (const auto& each : parts) {
        const CombatOutcome outcome = attack(a, {0, 0, each.roll, 0.9});
        ASSERT_EQ(1u, outcome.bodyHits.size());
        EXPECT_EQ(each.part, outcome.bodyHits[0].part);
        EXPECT_EQ(each.health, outcome.bodyHits[0].health);
        EXPECT_EQ(each.action, outcome.bodyHits[0].action);
        EXPECT_EQ(each.mind, outcome.bodyHits[0].mind);
    }
    // One aimed at a pool the same, whatever the roll.
    a.pools = {"action"};
    CombatOutcome outcome = attack(a, {0, 0, 0.99, 0.9});
    EXPECT_EQ("feet", outcome.bodyHits[0].part);
    EXPECT_EQ(80, outcome.bodyHits[0].action);
    // One that names several picks one of them, by the roll.
    a.pools = {"health", "mind"};
    EXPECT_EQ("chest", attack(a, {0, 0, 0.49, 0.9}).bodyHits[0].part);
    EXPECT_EQ("head", attack(a, {0, 0, 0.51, 0.9}).bodyHits[0].part);
    // Lairs have one pool and no body.
    a.pools.clear();
    a.defender.kind = "object";
    outcome = attack(a);
    EXPECT_TRUE(outcome.bodyHits.empty());
    EXPECT_EQ("health", outcome.pool);
    EXPECT_EQ(100, outcome.damage);
}

// The three examples there, 3000 points each.
TEST_F(CombatRulesTest, ScatterAttacksHitSeveralParts) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.weapon.minDamage = a.weapon.maxDamage = 3000;
    a.parts = 3;
    const double health = 0, action = 0.6, mind = 0.9;
    const auto taken = [&](double first, double second, double third) {
        std::vector<int> pools(3);
        const CombatOutcome outcome = attack(a, {0, 0, first, second, third, 0.99});
        EXPECT_EQ(3u, outcome.bodyHits.size());
        for (const CombatBodyHit& hit : outcome.bodyHits) {
            pools[0] += hit.health;
            pools[1] += hit.action;
            pools[2] += hit.mind;
        }
        return pools;
    };
    EXPECT_EQ((std::vector<int>{1700, 300, 1000}), taken(health, mind, health));
    EXPECT_EQ((std::vector<int>{1000, 1000, 1000}), taken(health, action, mind));
    EXPECT_EQ((std::vector<int>{2400, 300, 300}), taken(health, health, health));
    // The wound is in the pool that takes the most, else in the first one hit.
    EXPECT_EQ("mind", attack(a, {0, 0, health, mind, mind, 0.99}).pool);
    EXPECT_EQ("action", attack(a, {0, 0, action, mind, health, 0.99}).pool);
    a.parts = 2;
    EXPECT_EQ(2u, attack(a).bodyHits.size());
    // Whatever the table says, at least one and at most three.
    a.parts = 0;
    EXPECT_EQ(1u, attack(a).bodyHits.size());
    a.parts = 200;
    EXPECT_EQ(3u, attack(a).bodyHits.size());
}

// Rounding neither loses a point nor makes one.
TEST_F(CombatRulesTest, TheBodyPartsAddUpToTheDamage) {
    CombatAttack a = cdefAttack();
    for (int damage = 1; damage < 200; ++damage) {
        a.weapon.minDamage = a.weapon.maxDamage = static_cast<float>(damage);
        for (a.parts = 1; a.parts <= 3; ++a.parts) {
            int sum = 0;
            for (const CombatBodyHit& hit : attack(a, {0, 0, 0.6, 0.9, 0.1, 0.99}).bodyHits) {
                EXPECT_GE(std::min({hit.health, hit.action, hit.mind}), 0);
                sum += hit.health + hit.action + hit.mind;
            }
            EXPECT_EQ(damage, sum);
        }
    }
}

TEST_F(CombatRulesTest, DelayIsTheWeaponsSpeedLessSpeedMods) {
    CombatAttack a = cdefAttack();
    EXPECT_FLOAT_EQ(4, attack(a).delay);
    // Novice Marksman: +5 pistol speed (p. 145).
    a.attacker.skillMods["pistol_speed"] = 5;
    EXPECT_FLOAT_EQ(3.8f, attack(a).delay);
    a.delayMultiplier = 2;
    EXPECT_FLOAT_EQ(7.6f, attack(a).delay);
    a.delayMultiplier = 0.1f;
    EXPECT_FLOAT_EQ(1, attack(a).delay);
}

// Where players' guides put the one second cap for the slowest specials
// (mmoserverdb/reference/players_2004): Strafe Shot 2 (x3.5) with a T-21 (9 s) at
// +97, not at +95 (Rifleman FAQ v1.93), Two-Hand Hit 3 (x3.25) with a hammer of
// 6.1 s at +95 (Rawauh, 23 October 2004).
TEST_F(CombatRulesTest, DelaysReachTheCapWherePlayersReportedIt) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.weapon.group = "rifle";
    a.weapon.speed = 9;
    a.delayMultiplier = 3.5f;
    a.attacker.skillMods["rifle_speed"] = 90;
    EXPECT_NEAR(3.15, attack(a).delay, 0.001);
    a.attacker.skillMods["rifle_speed"] = 95;
    EXPECT_NEAR(1.575, attack(a).delay, 0.001);
    a.attacker.skillMods["rifle_speed"] = 97;
    EXPECT_FLOAT_EQ(1, attack(a).delay);

    a.weapon.group = "twohandmelee";
    a.weapon.speed = 6.1f;
    a.delayMultiplier = 3.25f;
    a.attacker.skillMods["twohandmelee_speed"] = 75;
    EXPECT_NEAR(4.956, attack(a).delay, 0.001);
    a.attacker.skillMods["twohandmelee_speed"] = 80;
    EXPECT_NEAR(3.965, attack(a).delay, 0.001);
    a.attacker.skillMods["twohandmelee_speed"] = 95;
    EXPECT_FLOAT_EQ(1, attack(a).delay);
}

TEST_F(CombatRulesTest, RangesComeFromTheWeaponOrItsGroup) {
    const CombatWeapon cdef = noobCdef();
    EXPECT_TRUE(rules_.inRange(cdef, 66));
    EXPECT_FALSE(rules_.inRange(cdef, 67));
    CombatWeapon knife;
    knife.group = "onehandmelee";
    EXPECT_TRUE(rules_.inRange(knife, 6.5f));
    EXPECT_FALSE(rules_.inRange(knife, 7.5f));
    float range = 0;
    ASSERT_TRUE(rules_.maxRange(cdef, range));
    EXPECT_FLOAT_EQ(64, range);

    std::string layout;
    std::vector<double> values;
    ASSERT_TRUE(rules_.clientRanges(cdef, layout, values));
    EXPECT_EQ("ffiii", layout);
    EXPECT_EQ((std::vector<double>{15, 64, -10, 30, -90}), values);
    CombatWeapon old = cdef;
    old.midRange = old.maxRange = 0;
    ASSERT_TRUE(rules_.clientRanges(old, layout, values));
    EXPECT_EQ((std::vector<double>{15, 64, -10, 30, -90}), values);
}

// Its cost modifiers times the weapon's attack costs (p. 389).
TEST_F(CombatRulesTest, SpecialsCostTheWeaponsCostsTimesTheirModifiers) {
    // Overcharge Shot 1 (p. 80) with the noob CDEF (p. 392).
    CombatAttack a = cdefAttack();
    a.weapon.healthCost = 10;
    a.weapon.actionCost = 20;
    a.weapon.mindCost = 10;
    a.healthCostMultiplier = a.actionCostMultiplier = a.mindCostMultiplier = 0.5f;
    int health = -1, action = -1, mind = -1;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(0, health + action + mind);       // the default attack
    a.special = true;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(5, health);
    EXPECT_EQ(10, action);
    EXPECT_EQ(5, mind);
    // Unarmed Lunge 1 (p. 82) with bare hands: the vibroknuckler's (p. 390).
    a.weapon = CombatWeapon();
    a.healthCostMultiplier = a.actionCostMultiplier = a.mindCostMultiplier = 1;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(15, health);
    EXPECT_EQ(25, action);
    EXPECT_EQ(15, mind);
    // The wiki's Unarmed Hit 2: 12/18/12, with 400 Strength, 350 Quickness and
    // 450 Focus 9/14/8 (8.6, 13.5, 8.1).
    a.weapon.healthCost = a.weapon.mindCost = 12;
    a.weapon.actionCost = 18;
    a.attacker.strength = 400;
    a.attacker.quickness = 350;
    a.attacker.focus = 450;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(9, health);
    EXPECT_EQ(14, action);
    EXPECT_EQ(8, mind);
    a.attacker.strength = 2000;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(0, health);
}

// Moves with costs of their own, whatever the weapon: Warcry's 144/81/9.
TEST_F(CombatRulesTest, AMovesOwnCostsFallWithTheStatsToo) {
    CombatAttack a = cdefAttack();
    a.weapon.healthCost = a.weapon.actionCost = a.weapon.mindCost = 10;
    a.healthCost = 144;
    a.actionCost = 81;
    a.mindCost = 9;
    int health = -1, action = -1, mind = -1;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(144, health);
    EXPECT_EQ(81, action);
    EXPECT_EQ(9, mind);
    // Half off at 700: 72, 40.5, 4.5.
    a.attacker.strength = a.attacker.quickness = a.attacker.focus = 700;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(72, health);
    EXPECT_EQ(41, action);
    EXPECT_EQ(5, mind);
    // The wiki's example: 50 of its own and 1.5 x the weapon's 50 are 125.
    a = CombatAttack();
    a.special = true;
    a.weapon.healthCost = a.healthCost = 50;
    a.healthCostMultiplier = 1.5f;
    ASSERT_TRUE(rules_.costs(a, health, action, mind));
    EXPECT_EQ(125, health);
}

typedef std::vector<std::pair<std::string, float> > Effects;

// Past the defence first, then the attack's own chance.
// "Lightsaber Toughness of 55 and a Force Armor of 45 would equal a combined toughness of 75%" (players' guide, January 2005).
TEST_F(CombatRulesTest, ForceArmorMultipliesAndHoldsOffLightsabersToo) {
    CombatAttack a;
    a.weapon.group = "saber";
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.defender.kind = "player";
    a.defender.weapon = "saber";
    a.defender.skillMods["lightsaber_toughness"] = 55;
    a.defender.buffs["force_armor"] = 45;
    EXPECT_EQ(248, attack(a, {0}).damage);
    a.attacker.buffs["force_run_loss"] = 95;
    EXPECT_EQ(12, attack(a, {0}).damage);
    // not with another weapon
    a.weapon.group = "onehandmelee";
    EXPECT_EQ(248, attack(a, {0}).damage);
}

// "if your Lightsaber Block was 60 you would essentially have a 60% chance of blocking a ranged attack", and nothing against others.
TEST_F(CombatRulesTest, ALightsaberKeepsShotsOff) {
    CombatAttack a;
    a.weapon.group = "rifle";
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.defender.kind = "player";
    a.defender.weapon = "saber";
    a.defender.skillMods["saber_block"] = 60;
    const CombatOutcome kept = attack(a, {0, 0, 0.59});
    EXPECT_TRUE(kept.hit);
    EXPECT_EQ("block", kept.defense);
    EXPECT_EQ(0, kept.damage);
    EXPECT_EQ(1000, attack(a, {0, 0, 0.61}).damage);
    a.defender.states.push_back("intimidated");
    EXPECT_EQ(1000, attack(a, {0, 0, 0.31}).damage);
    a.defender.states.clear();
    a.weapon.group = "onehandmelee";
    EXPECT_EQ(1000, attack(a, {0, 0, 0}).damage);
}

// "Combat Haste of 25, a Two-handed Lightsaber Speed of 30 ... a speed of 5.0 your attack speed would be 2.625 seconds".
TEST_F(CombatRulesTest, HasteMultipliesWithTheSkillsSpeed) {
    CombatAttack a;
    a.weapon.group = "saber";
    a.weapon.skill = "twohandlightsaber";
    a.weapon.speed = 5;
    a.attacker.skillMods["twohandlightsaber_speed"] = 30;
    a.attacker.buffs["combat_haste"] = 25;
    EXPECT_NEAR(2.625, attack(a, {0}).delay, 0.001);
}

TEST_F(CombatRulesTest, EffectsGetPastTheDefenceAndThenRollTheirChance) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.effects["stun"] = CombatEffect(30, 45);
    a.defender.skillMods["stun_defense"] = 40;
    // hit, damage, pool, defence, chance, wound
    CombatOutcome outcome = attack(a, {0, 0, 0, 0.4, 0.29, 0.9});
    EXPECT_EQ((Effects{{"stun", 45.0f}}), outcome.effects);
    EXPECT_TRUE(outcome.resisted.empty());
    outcome = attack(a, {0, 0, 0, 0.39, 0, 0.9});
    EXPECT_TRUE(outcome.effects.empty());
    EXPECT_EQ((std::vector<std::string>{"stun"}), outcome.resisted);
    outcome = attack(a, {0, 0, 0, 0.4, 0.3, 0.9});
    EXPECT_EQ((std::vector<std::string>{"stun"}), outcome.resisted);
    // One in twenty gets past any defence.
    a.defender.skillMods["stun_defense"] = 300;
    EXPECT_EQ(1u, attack(a, {0, 0, 0, 0.95, 0, 0.9}).effects.size());
    EXPECT_EQ(0u, attack(a, {0, 0, 0, 0.94, 0, 0.9}).effects.size());
    // The intimidated have half of it.
    a.defender.skillMods["stun_defense"] = 40;
    a.defender.states.push_back("intimidated");
    EXPECT_EQ(1u, attack(a, {0, 0, 0, 0.2, 0, 0.9}).effects.size());
    EXPECT_EQ(0u, attack(a, {0, 0, 0, 0.19, 0, 0.9}).effects.size());
    // A miss does nothing, and nothing is resisted.
    outcome = attack(a, {0.99});
    EXPECT_TRUE(outcome.effects.empty());
    EXPECT_TRUE(outcome.resisted.empty());
}

TEST_F(CombatRulesTest, EffectsLastTheirTimeOrTheUsual) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.effects["stun"] = CombatEffect(100, 45);
    a.effects["dizzy"] = CombatEffect(100, 0);
    a.effects["knockdown"] = CombatEffect(100, 0);
    a.effects["delay"] = CombatEffect(100, 0);
    EXPECT_EQ((Effects{{"knockdown", 5.0f}, {"stun", 45.0f}, {"dizzy", 30.0f}, {"delay", 10.0f}}), attack(a).effects);
}

// Which weapon gives which (wiki, Secondary Defenses), at 0.21% a point: the 105
// dodge of a Master Fencer make 22% (wiki, Center of Being).
TEST_F(CombatRulesTest, TheWeaponHeldBlocksDodgesOrCounters) {
    CombatAttack a = cdefAttack();
    a.defender.skillMods = {{"dodge", 105}, {"block", 105}, {"counterattack", 105}};
    const std::vector<std::pair<std::string, std::string>> known = {
        {"pistol", "dodge"}, {"onehandmelee", "dodge"}, {"rifle", "block"}, {"polearm", "block"},
        {"carbine", "counterattack"}, {"twohandmelee", "counterattack"}, {"unarmed", ""}, {"saber", ""},
        {"launcher", ""}, {"flamethrower", ""}, {"thrown", ""}, {"", ""}};
    for (const auto& weapon : known) {
        a.defender.weapon = weapon.first;
        EXPECT_EQ(weapon.second, attack(a, {0, 0, 0.2204}).defense) << weapon.first;
        EXPECT_EQ("", attack(a, {0, 0, 0.2206}).defense) << weapon.first;
    }
    // The skills of the others don't help, nor do they with a weapon that has a skill
    // of its own (the acid rifle).
    a.defender.weapon = "rifle";
    a.defender.weaponSkill = "heavy_acid_beam";
    EXPECT_EQ("", attack(a).defense);
    a.defender.weaponSkill = "";
    a.defender.skillMods = {{"dodge", 125}, {"counterattack", 125}};
    EXPECT_EQ("", attack(a).defense);
    // Nor anything against a miss.
    a.defender.weapon = "pistol";
    const CombatOutcome miss = attack(a, {0.99, 0});
    EXPECT_FALSE(miss.hit);
    EXPECT_EQ("", miss.defense);
}

TEST_F(CombatRulesTest, BareHandsDoAnyOfTheThree) {
    CombatAttack a = cdefAttack();
    a.defender.weapon = "unarmed";
    a.defender.skillMods = {{"unarmed_passive_defense", 96}};    // Teras Kasi Master: 20.16%
    EXPECT_EQ("block", attack(a, {0, 0, 0.2015, 0.33}).defense);
    EXPECT_EQ("dodge", attack(a, {0, 0, 0.2015, 0.34}).defense);
    EXPECT_EQ("counterattack", attack(a, {0, 0, 0.2015, 0.99}).defense);
    EXPECT_EQ("", attack(a, {0, 0, 0.2017}).defense);
}

TEST_F(CombatRulesTest, CenterOfBeingAddsToTheDefence) {
    CombatAttack a = cdefAttack();
    a.defender.weapon = "onehandmelee";
    a.defender.skillMods = {{"dodge", 105}};
    a.defender.buffs["center_of_being"] = 115;
    EXPECT_EQ("dodge", attack(a, {0, 0, 0.4619}).defense);      // 46%
    EXPECT_EQ("", attack(a, {0, 0, 0.4621}).defense);
    // The skill counts up to 125, without the buff.
    a.defender.skillMods = {{"dodge", 200}};
    EXPECT_EQ("dodge", attack(a, {0, 0, 0.5039}).defense);
    EXPECT_EQ("", attack(a, {0, 0, 0.5041}).defense);
    // With a pistol it is no use.
    a.defender.weapon = "pistol";
    EXPECT_EQ("dodge", attack(a, {0, 0, 0.2624}).defense);
    EXPECT_EQ("", attack(a, {0, 0, 0.2626}).defense);
    // The intimidated can't at all (wiki, Intimidate 1).
    a.defender.states = {"intimidated"};
    EXPECT_EQ("", attack(a).defense);
}

// "Dodge/counterattack: will prevent 100% of dmg but status attacks will still come
// trough. Block: will prevent 50%" (wiki, Secondary Defenses 1 (Source)). "These
// defenses do not block state effects, bleeds" (Secondary Defenses).
TEST_F(CombatRulesTest, ABlockHalvesAndADodgeAvoids) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 100;
    a.weapon.woundChance = 100;
    a.special = true;
    a.effects["stun"] = CombatEffect(100, 45);
    a.bleedPercent = 20;
    a.bleedDuration = 120;
    a.defender.skillMods = {{"dodge", 105}, {"block", 105}, {"counterattack", 105}};
    a.defender.weapon = "polearm";
    CombatOutcome outcome = attack(a);
    EXPECT_TRUE(outcome.hit);
    EXPECT_EQ("block", outcome.defense);
    EXPECT_EQ(50, outcome.damage);
    EXPECT_EQ(0, outcome.averted);
    EXPECT_EQ(3u, outcome.wounds.size());
    ASSERT_EQ(1u, outcome.lasting.size());
    EXPECT_EQ(10, outcome.lasting.front().damage);
    EXPECT_EQ((Effects{{"stun", 45.0f}}), outcome.effects);
    for (const auto& avoided : {std::make_pair("pistol", "dodge"), std::make_pair("carbine", "counterattack")}) {
        a.defender.weapon = avoided.first;
        outcome = attack(a);
        EXPECT_TRUE(outcome.hit);
        EXPECT_EQ(avoided.second, outcome.defense);
        EXPECT_EQ(0, outcome.damage);
        EXPECT_EQ(100, outcome.averted);
        EXPECT_TRUE(outcome.bodyHits.empty());
        EXPECT_TRUE(outcome.wounds.empty());
        ASSERT_EQ(1u, outcome.lasting.size());
        EXPECT_EQ(20, outcome.lasting.front().damage);     // of the hit it would have been
        EXPECT_EQ("health", outcome.lasting.front().pool);
        EXPECT_FLOAT_EQ(4, outcome.delay);
        EXPECT_EQ((Effects{{"stun", 45.0f}}), outcome.effects);
    }
    // The armour takes its share of the half: 40% effective, rated above the pistol.
    a.defender.weapon = "polearm";
    a.defender.armorPieces["chest"].rating = 1;
    a.defender.armorPieces["chest"].effectiveness["energy"] = 40;
    outcome = attack(a);
    ASSERT_EQ(1u, outcome.bodyHits.size());
    EXPECT_EQ("chest", outcome.bodyHits.front().part);
    EXPECT_EQ(15, outcome.damage);
    EXPECT_EQ(35, outcome.bodyHits.front().absorbed);
    // And of the bleeding of a dodged one; the log has what it was dealt.
    a.defender.weapon = "pistol";
    outcome = attack(a);
    EXPECT_EQ(100, outcome.averted);
    ASSERT_EQ(1u, outcome.lasting.size());
    EXPECT_EQ(6, outcome.lasting.front().damage);          // 30 got through
}

// Food for "dodge" makes attacks miss, also for who has no skill for it (wiki,
// Secondary Defenses 3 (Source)), and beyond the limit of the skill (Chef FAQ 3: "Skill
// buffs stack on top of the ... cap").
TEST_F(CombatRulesTest, DodgeFoodMakesAttacksMiss) {
    CombatAttack a = cdefAttack();
    const float usual = chance(a);
    a.defender.buffs["dodge_attack_eff"] = 20;
    EXPECT_FLOAT_EQ(usual - 10, chance(a));
    a.defender.skillMods["ranged_defense"] = 20;
    EXPECT_FLOAT_EQ(usual - 20, chance(a));
    CombatAttack bite;
    bite.attacker.toHit = 90;
    bite.defender.buffs["dodge_attack_eff"] = 40;
    EXPECT_FLOAT_EQ(70, chance(bite));
    bite.defender.skillMods["melee_defense"] = 125;
    EXPECT_FLOAT_EQ(7.5f, chance(bite));
    // It is no dodge skill.
    a.defender.weapon = "pistol";
    EXPECT_EQ("", attack(a).defense);
}

// A skill counts up to 125, food for it on top.
TEST_F(CombatRulesTest, FoodGoesBeyondWhatSkillsReach) {
    CombatAttack bite;
    bite.attacker.toHit = 90;
    bite.defender.skillMods["melee_defense"] = 140;
    EXPECT_FLOAT_EQ(27.5f, chance(bite));
    bite.defender.skillMods["melee_defense"] = 150;     // 10 of it are Vegeparsine's
    bite.defender.buffs["melee_defense"] = 10;
    EXPECT_FLOAT_EQ(22.5f, chance(bite));
}

// Synthsteak, Exo-Protein Wafers, Flameout: before the armour, and told apart.
TEST_F(CombatRulesTest, FoodTakesAPartOfTheDamageBeforeTheArmour) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.attacker.kind = "creature";
    CombatOutcome outcome = attack(a, {0, 0.99});
    EXPECT_EQ(1000, outcome.damage);
    EXPECT_EQ(0, outcome.mitigated);
    a.defender.buffs["mitigate_damage_eff"] = 25;
    outcome = attack(a, {0, 0.99});
    EXPECT_EQ(750, outcome.damage);
    EXPECT_EQ(250, outcome.mitigated);
    a.defender.armor["energy"] = 50;
    outcome = attack(a, {0, 0.99});
    EXPECT_EQ(375, outcome.damage);
    EXPECT_EQ(250, outcome.mitigated);
    a.defender.buffs["mitigate_damage_eff"] = 130;      // no more than all of it, and a hit does 1
    EXPECT_EQ(1, attack(a, {0, 0.99}).damage);
}

// Trimpian: less from what burns, and so from the fire it leaves.
TEST_F(CombatRulesTest, FoodAgainstFire) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.defender.buffs["fire_resist_eff"] = 20;
    EXPECT_EQ(1000, attack(a, {0, 0.99}).damage);
    a.firePercent = 60;
    a.fireDuration = 60;
    a.special = true;
    CombatOutcome outcome = attack(a, {0, 0.5});
    EXPECT_EQ(800, outcome.damage);
    ASSERT_EQ(1u, outcome.lasting.size());
    EXPECT_EQ(480, outcome.lasting.front().damage);
}

// Blood Chowder: so many percent of the bleedings don't take hold.
TEST_F(CombatRulesTest, FoodAgainstBleeding) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.bleedPercent = 20;
    a.bleedDuration = 120;
    EXPECT_EQ(1u, attack(a, {0, 0, 0, 0.9, 0.1}).lasting.size());
    a.defender.buffs["bleed_resist_eff"] = 15;
    const CombatOutcome outcome = attack(a, {0, 0, 0, 0.9, 0.1});
    EXPECT_TRUE(outcome.lasting.empty());
    EXPECT_TRUE(outcome.lastingResisted);
    EXPECT_EQ(1u, attack(a, {0, 0, 0, 0.9, 0.2}).lasting.size());
}

// The skill mods that clothes give against it: 25 stop one in eight.
TEST_F(CombatRulesTest, SkillModsAgainstBleedingAndFire) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.bleedPercent = 20;
    a.bleedDuration = 120;
    a.defender.skillMods["resistance_bleeding"] = 25;
    const CombatOutcome outcome = attack(a, {0, 0, 0, 0.9, 0.12});
    EXPECT_TRUE(outcome.lasting.empty());
    EXPECT_TRUE(outcome.lastingResisted);
    EXPECT_EQ(1u, attack(a, {0, 0, 0, 0.9, 0.13}).lasting.size());
    // nothing against fire
    a.bleedPercent = 0;
    a.firePercent = 10;
    a.fireDuration = 30;
    EXPECT_EQ(1u, attack(a, {0, 0, 0, 0.9, 0, 0, 0}).lasting.size());
    a.defender.skillMods = {{"resistance_fire", 25}};
    int burning = 0;
    for (int i = 0; i < 100; ++i) {
        const float roll = i / 100.0f;
        burning += attack(a, {0, 0, 0, 0.9, roll, roll, roll}).lasting.size() == 1;
    }
    EXPECT_NEAR(87, burning, 6);
}

// What is worn counts within the limits: 25 from clothes beside a master's 125 change nothing, food still does.
TEST_F(CombatRulesTest, WornModsStayWithinTheLimits) {
    CombatAttack bite;
    bite.attacker.toHit = 90;
    bite.defender.skillMods["melee_defense"] = 125;
    EXPECT_FLOAT_EQ(27.5f, chance(bite));
    bite.defender.skillMods["melee_defense"] = 150;
    EXPECT_FLOAT_EQ(27.5f, chance(bite));
    bite.defender.skillMods["melee_defense"] = 160;    // 10 of it are Vegeparsine's
    bite.defender.buffs["melee_defense"] = 10;
    EXPECT_FLOAT_EQ(22.5f, chance(bite));
}

// "This raw to-hit bonus only applies to normal ranged attacks" (the client,
// stat_d:creature_hit_bonus): Gralinyn Juice, and scouts.
TEST_F(CombatRulesTest, CreatureToHitBonus) {
    CombatAttack a = cdefAttack();
    const float usual = chance(a);
    a.attacker.skillMods["creature_hit_bonus"] = 8;
    EXPECT_FLOAT_EQ(usual + 8, chance(a));
    a.defender.humanoid = true;
    EXPECT_FLOAT_EQ(usual, chance(a));
    a.defender.humanoid = false;
    a.special = true;
    EXPECT_FLOAT_EQ(usual, chance(a));
    a.special = false;
    a.weapon.group = "polearm";
    const float strike = chance(a);
    a.attacker.skillMods.clear();
    EXPECT_FLOAT_EQ(strike, chance(a));
}

// Strafe Shot: only who is in cover, and then surely (its chance is 100).
TEST_F(CombatRulesTest, StrafingWorksOnTargetsInCover) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.effects["strafe"] = CombatEffect(100, 10);
    CombatOutcome outcome = attack(a);
    EXPECT_TRUE(outcome.effects.empty());
    EXPECT_TRUE(outcome.resisted.empty());
    a.defender.states.push_back("cover");
    EXPECT_EQ((Effects{{"strafe", 10.0f}}), attack(a, {0, 0, 0, 0.99, 0.99, 0.9}).effects);
}

TEST_F(CombatRulesTest, TheBlindMissAndTheStunnedAreHit) {
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    a.accuracyBonus = 14;
    EXPECT_FLOAT_EQ(80, chance(a));
    a.attacker.states.push_back("blinded");
    EXPECT_FLOAT_EQ(30, chance(a));
    a.defender.states.push_back("stunned");
    EXPECT_FLOAT_EQ(80, chance(a));
    // Being intimidated doesn't make one miss; it halves the defences.
    a = cdefAttack();
    a.weapon.midMod = 0;
    a.attacker.states.push_back("intimidated");
    a.defender.skillMods["ranged_defense"] = 200;
    EXPECT_FLOAT_EQ(5, chance(a));                          // 66 - 125 / 2 = 3.5
    a.defender.states.push_back("intimidated");
    EXPECT_FLOAT_EQ(34.75f, chance(a));                     // 66 - 62.5 / 2
}

TEST_F(CombatRulesTest, TheStunnedAndTheIntimidatedDoLessDamage) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 300;
    EXPECT_EQ(300, attack(a).damage);
    a.defender.states = {"stunned", "intimidated", "dizzy"};
    EXPECT_EQ(300, attack(a).damage);
    a.attacker.states = {"stunned"};
    EXPECT_EQ(270, attack(a).damage);
    a.attacker.states = {"intimidated"};
    EXPECT_EQ(100, attack(a).damage);
    a.attacker.states = {"intimidated", "stunned"};
    EXPECT_EQ(90, attack(a).damage);
}

TEST_F(CombatRulesTest, TheDizzyFallSixTimesInTen) {
    bool falls = false;
    float seconds = 0;
    roll({0.59});
    ASSERT_TRUE(rules_.dizzyFall(falls, seconds));
    EXPECT_TRUE(falls);
    EXPECT_FLOAT_EQ(5, seconds);
    roll({0.6});
    ASSERT_TRUE(rules_.dizzyFall(falls, seconds));
    EXPECT_FALSE(falls);
    ASSERT_TRUE(rules_.effectRest(seconds));
    EXPECT_FLOAT_EQ(30, seconds);
}

// With the weapon's wound chance (p. 389), or 5% if that is less: three of a single
// point, each somewhere else, each with a point of battle fatigue, whatever the hit
// did (the combat logs of the wiki's pages Wounds and Battle Fatigue).
TEST_F(CombatRulesTest, AFewHitsLeaveThreeSmallWounds) {
    typedef std::vector<std::pair<std::string, int> > Wounds;
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.weapon.woundChance = 9;
    CombatOutcome outcome = attack(a, {0, 0, 0, 0.08, 0.1, 0.4, 0.9, 0.9});
    EXPECT_EQ((Wounds{{"health", 1}, {"action", 1}, {"mind", 1}}), outcome.wounds);
    EXPECT_FLOAT_EQ(1, outcome.fatigue);
    EXPECT_TRUE(attack(a, {0, 0, 0, 0.09, 0.9}).wounds.empty());
    a.weapon.woundChance = 1;
    EXPECT_EQ(3u, attack(a, {0, 0, 0, 0.049}).wounds.size());
    EXPECT_EQ(0u, attack(a, {0, 0, 0, 0.051}).wounds.size());
    // Bare hands: the vibroknuckler's 8% (p. 390).
    CombatAttack fists;
    EXPECT_EQ(3u, attack(fists, {0, 0, 0, 0.079}).wounds.size());
    EXPECT_EQ(0u, attack(fists, {0, 0, 0, 0.081}).wounds.size());
}

// Any hit has a small chance, a little more with a weapon that wounds easily, of a
// bleeding of 1 point a tick (wiki, Bleeds).
TEST_F(CombatRulesTest, AnOrdinaryHitSeldomBleeds) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    CombatOutcome outcome = attack(a, {0, 0, 0.99, 0.9, 0.049});
    ASSERT_EQ(1u, outcome.lasting.size());
    const CombatLasting bleeding = outcome.lasting.front();
    EXPECT_FALSE(bleeding.fire);
    EXPECT_EQ("mind", bleeding.pool);
    EXPECT_EQ(1, bleeding.damage);
    EXPECT_FLOAT_EQ(20, bleeding.interval);
    EXPECT_EQ(6, bleeding.ticks);
    EXPECT_FLOAT_EQ(1, bleeding.wound);
    EXPECT_FLOAT_EQ(0, bleeding.fatigue);
    EXPECT_TRUE(attack(a, {0, 0, 0.99, 0.9, 0.051}).lasting.empty());
    a.weapon.woundChance = 50;
    EXPECT_EQ(1u, attack(a, {0, 0, 0.99, 0.9, 0.074}).lasting.size());
    EXPECT_EQ(0u, attack(a, {0, 0, 0.99, 0.9, 0.076}).lasting.size());
    // Lairs have nothing to bleed.
    a.defender.kind = "object";
    EXPECT_TRUE(attack(a).lasting.empty());
}

// "If a 1000 point damage hit was incurred, 200 of this would be allocated to the size of
// each tick", 6 ticks for Mind Shot 1 and 9 for Mind Shot 2, of what the armour lets
// through (wiki, Bleeds, Mind Shot II 1 and 3 (Source)). The wounds: the wiki's example
// for 200 a tick (Wounds).
TEST_F(CombatRulesTest, SpecialsBleedForAFifthOfTheHit) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 1000;
    a.special = true;
    a.pools = {"mind"};
    a.bleedPercent = 20;
    a.bleedDuration = 120;
    CombatOutcome outcome = attack(a, {0, 0, 0, 0.9, 0.949});
    ASSERT_EQ(1u, outcome.lasting.size());
    EXPECT_FALSE(outcome.lastingResisted);
    EXPECT_FALSE(outcome.lasting.front().fire);
    EXPECT_EQ("mind", outcome.lasting.front().pool);
    EXPECT_EQ(200, outcome.lasting.front().damage);
    EXPECT_EQ(6, outcome.lasting.front().ticks);
    EXPECT_NEAR(6.67, outcome.lasting.front().wound, 0.01);
    a.bleedDuration = 180;
    EXPECT_EQ(9, attack(a, {0, 0, 0, 0.9, 0}).lasting.front().ticks);
    // One in twenty is resisted, and then there isn't the ordinary one either.
    outcome = attack(a, {0, 0, 0, 0.9, 0.951, 0});
    EXPECT_TRUE(outcome.lasting.empty());
    EXPECT_TRUE(outcome.lastingResisted);
    // Armour of 50% leaves 500.
    a.defender.armor["energy"] = 50;
    EXPECT_EQ(100, attack(a, {0, 0, 0, 0.9, 0}).lasting.front().damage);
}

// "Bleed one pool for the full effectiveness, bleed one pool for 1/3 and another for 2/3,
// or bleed each pool for 1/3" (wiki, Bleeding Shot).
TEST_F(CombatRulesTest, BleedingShotBleedsUpToThreePools) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 1500;
    a.special = true;
    a.bleedPercent = 20;
    a.bleedDuration = 120;
    a.bleedParts = 3;
    const auto bleeding = [&](double first, double second, double third) {
        std::map<std::string, int> pools;
        for (const CombatLasting& one : attack(a, {0, 0, 0, 0.9, 0, first, second, third}).lasting) {
            pools[one.pool] += one.damage;
        }
        return pools;
    };
    EXPECT_EQ((std::map<std::string, int>{{"health", 100}, {"action", 100}, {"mind", 100}}), bleeding(0, 0.6, 0.9));
    EXPECT_EQ((std::map<std::string, int>{{"health", 200}, {"mind", 100}}), bleeding(0, 0.9, 0));
    EXPECT_EQ((std::map<std::string, int>{{"action", 300}}), bleeding(0.6, 0.6, 0.6));
}

// Torso Shot's ticks are 60% of the hit after the armour, a flamethrower's 10% of the hit
// before it: "10.000 damage in spam, 0 BF. The tick will be 1000 damage and 200 wound.
// 100 BF: 400 wound" (wiki, Torso Shot, Flame Single 1).
TEST_F(CombatRulesTest, FireBurnsAndWounds) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 10000;
    a.defender.armor["energy"] = 50;
    a.special = true;
    a.pools = {"health"};
    a.firePercent = 60;
    a.fireDuration = 60;
    CombatOutcome outcome = attack(a, {0, 0, 0, 0.9, 0});
    ASSERT_EQ(1u, outcome.lasting.size());
    CombatLasting fire = outcome.lasting.front();
    EXPECT_TRUE(fire.fire);
    EXPECT_EQ("health", fire.pool);
    EXPECT_EQ(3000, fire.damage);
    EXPECT_FLOAT_EQ(10, fire.interval);
    EXPECT_EQ(6, fire.ticks);
    EXPECT_FLOAT_EQ(100, fire.wound);

    a.weapon.group = "flamethrower";
    a.firePercent = 10;
    fire = attack(a, {0, 0, 0, 0.9, 0}).lasting.front();
    EXPECT_EQ(1000, fire.damage);
    EXPECT_FLOAT_EQ(200, fire.wound);
    EXPECT_FLOAT_EQ(1, fire.woundsGrow);
    EXPECT_FLOAT_EQ(75, fire.fatigue);
}

// A trap that takes 50 points of its defence: half as often again.
TEST_F(CombatRulesTest, AWeakenedDefenceLetsMoreStatesThrough) {
    CombatAttack a;
    a.defender.skillMods["intimidate_defense"] = -50;
    bool landed = false;
    float chance = 0, duration = 0;
    roll({0, 0.59});
    ASSERT_TRUE(rules_.move("intimidate2", a, 40, landed, chance, duration));
    EXPECT_TRUE(landed);
    EXPECT_FLOAT_EQ(60, chance);
    roll({0, 0.61});
    ASSERT_TRUE(rules_.move("intimidate2", a, 40, landed, chance, duration));
    EXPECT_FALSE(landed);
}

TEST_F(CombatRulesTest, BrawlerMovesRollTheirChance) {
    CombatAttack a;
    a.attacker.skillMods["intimidate"] = 20;
    a.defender.skillMods["intimidate_defense"] = 5;
    bool landed = false;
    float chance = 0, duration = 0;
    // The defence first (5%), then 25% and the skill's 20.
    roll({0.05, 0.44});
    ASSERT_TRUE(rules_.move("intimidate1", a, 25, landed, chance, duration));
    EXPECT_TRUE(landed);
    EXPECT_FLOAT_EQ(42.75f, chance);
    EXPECT_FLOAT_EQ(30, duration);
    roll({0.05, 0.45});
    ASSERT_TRUE(rules_.move("intimidate1", a, 25, landed, chance, duration));
    EXPECT_FALSE(landed);
    roll({0.04, 0});
    ASSERT_TRUE(rules_.move("intimidate2", a, 40, landed, chance, duration));
    EXPECT_FALSE(landed);
    EXPECT_FLOAT_EQ(120, duration);
    // No move is certain, and Taunt has no state.
    a.attacker.skillMods["taunt"] = 100;
    ASSERT_TRUE(rules_.move("taunt", a, 0, landed, chance, duration));
    EXPECT_FLOAT_EQ(95, chance);
    EXPECT_FLOAT_EQ(0, duration);
    // Rescue: 15 and the ranger's skill.
    a.attacker.skillMods["rescue"] = 50;
    roll({0, 0.64});
    ASSERT_TRUE(rules_.move("rescue", a, 0, landed, chance, duration));
    EXPECT_TRUE(landed);
    EXPECT_FLOAT_EQ(65, chance);
    // Warcry holds up, and no defence helps against it.
    a.attacker.skillMods["warcry"] = 10;
    ASSERT_TRUE(rules_.move("warcry1", a, 0, landed, chance, duration));
    EXPECT_FLOAT_EQ(35, chance);
    EXPECT_FLOAT_EQ(10, duration);
    ASSERT_TRUE(rules_.move("warcry2", a, 0, landed, chance, duration));
    EXPECT_FLOAT_EQ(50, chance);
    EXPECT_FLOAT_EQ(20, duration);

    std::string kind;
    float range = 0, radius = 0;
    ASSERT_TRUE(rules_.moveReach("warcry1", kind, range, radius));
    EXPECT_EQ("delay", kind);
    EXPECT_FLOAT_EQ(15, radius);
    ASSERT_TRUE(rules_.moveReach("intimidate1", kind, range, radius));
    EXPECT_EQ("intimidate", kind);
    EXPECT_FALSE(rules_.moveReach("berserk1", kind, range, radius));
}

// One attack in five, and only with what the target can take.
TEST_F(CombatRulesTest, CreaturesUseTheirSpecialAttacks) {
    CreatureSpecial special;
    const std::vector<std::string> two = {"Knockdown Attack", "Stun Attack"};
    roll({0.19, 0.49});
    ASSERT_TRUE(rules_.creatureSpecial(two, {}, special));
    EXPECT_EQ(0, special.which);
    EXPECT_EQ("knockdown", special.name);
    EXPECT_FLOAT_EQ(50, special.effect.chance);
    EXPECT_FLOAT_EQ(5, special.effect.duration);
    roll({0.19, 0.5});
    ASSERT_TRUE(rules_.creatureSpecial(two, {}, special));
    EXPECT_EQ(1, special.which);
    EXPECT_EQ("stun", special.name);
    EXPECT_FLOAT_EQ(50, special.effect.chance);
    EXPECT_FLOAT_EQ(30, special.effect.duration);
    EXPECT_EQ(0, special.strength);
    roll({0.2, 0});
    EXPECT_FALSE(rules_.creatureSpecial(two, {}, special));
    // A pet that is told to does.
    ASSERT_TRUE(rules_.creatureSpecial({"Stun Attack"}, {}, special, true));
    EXPECT_EQ("stun", special.name);
    // Knocked down a moment ago: always the other one. Stunned too: neither.
    roll({0});
    ASSERT_TRUE(rules_.creatureSpecial(two, {"knockdown", "delay"}, special));
    EXPECT_EQ(1, special.which);
    EXPECT_FALSE(rules_.creatureSpecial(two, {"knockdown", "stun"}, special));
    EXPECT_FALSE(rules_.creatureSpecial({}, {}, special));
}

// Every name in the creature data (spec_atk_1, spec_atk_2).
TEST_F(CombatRulesTest, CreaturesSpecialAttacksAreAllKnown) {
    const std::vector<std::pair<std::string, std::string> > known = {
        {"Stun Attack", "stun"}, {"Dizzy Attack", "dizzy"}, {"Blind Attack", "blind"},
        {"Intimidation Attack", "intimidate"}, {"Knockdown Attack", "knockdown"}, {"Posture Down Attack", "posture_down"},
    };
    CreatureSpecial special;
    roll({0});
    for (const auto& each : known) {
        ASSERT_TRUE(rules_.creatureSpecial({each.first}, {}, special)) << each.first;
        EXPECT_EQ(each.second, special.name);
    }
    // "60 damage per 20 second tick over a 2 minute period" and so on (wiki)
    using common::LastingKind;
    const struct { const char* name; LastingKind kind; const char* pool; int strength; float seconds; float interval; int potency; } kPoisons[] = {
        {"Mild Poison Attack", LastingKind::Poison, "health", 60, 120, 20, 50}, {"Mild Poison", LastingKind::Poison, "health", 60, 120, 20, 50},
        {"Medium Poison", LastingKind::Poison, "health", 90, 120, 20, 100}, {"Strong Poison", LastingKind::Poison, "health", 110, 120, 20, 150},
        {"Mild Disease Attack", LastingKind::Disease, "", 1, 3600, 40, 50}, {"Mild Disease", LastingKind::Disease, "", 1, 3600, 40, 50},
    };
    for (const auto& poison : kPoisons) {
        ASSERT_TRUE(rules_.creatureSpecial({poison.name}, {"stun"}, special)) << poison.name;
        EXPECT_EQ("", special.name) << poison.name;
        EXPECT_EQ(poison.kind, special.kind) << poison.name;
        EXPECT_EQ(poison.pool, special.pool) << poison.name;
        EXPECT_EQ(poison.strength, special.strength) << poison.name;
        EXPECT_FLOAT_EQ(poison.seconds, special.seconds) << poison.name;
        EXPECT_FLOAT_EQ(poison.interval, special.interval) << poison.name;
        EXPECT_EQ(poison.potency, special.potency) << poison.name;
        EXPECT_EQ(poison.kind == LastingKind::Poison, special.addsUp) << poison.name;
        // of two either; a droid can't be poisoned: the other one
        const char* immune = poison.kind == LastingKind::Poison ? "poison" : "disease";
        ASSERT_TRUE(rules_.creatureSpecial({poison.name, "Stun Attack"}, {immune}, special)) << poison.name;
        EXPECT_EQ(1, special.which);
        EXPECT_EQ(0, special.strength);
        EXPECT_FALSE(rules_.creatureSpecial({poison.name}, {immune}, special)) << poison.name;
    }
}

TEST_F(CombatRulesTest, SelfBuffsHelpAndHinder) {
    std::string buff, reason;
    float strength = 0, duration = 0;
    CombatAttack a;
    a.attacker.skillMods["berserk"] = 20;       // Master Brawler
    ASSERT_TRUE(rules_.selfBuff("berserk1", a, buff, strength, duration, reason));
    EXPECT_EQ("berserk", buff);
    EXPECT_FLOAT_EQ(30, strength);
    EXPECT_FLOAT_EQ(20, duration);
    EXPECT_FALSE(rules_.selfBuff("centerofbeing", a, buff, strength, duration, reason));
    EXPECT_EQ("skill", reason);
    // Novice Brawler: unarmed efficacy 10, duration 5.
    a.attacker.skillMods["unarmed_center_of_being_efficacy"] = 10;
    a.attacker.skillMods["center_of_being_duration_unarmed"] = 5;
    ASSERT_TRUE(rules_.selfBuff("centerofbeing", a, buff, strength, duration, reason));
    EXPECT_EQ("center_of_being", buff);
    EXPECT_FLOAT_EQ(10, strength);
    EXPECT_FLOAT_EQ(5, duration);
    a.weapon.group = "pistol";
    EXPECT_FALSE(rules_.selfBuff("centerofbeing", a, buff, strength, duration, reason));
    EXPECT_EQ("melee", reason);

    CombatAttack fight = cdefAttack();
    fight.weapon.midMod = 0;
    fight.attacker.buffs["berserk"] = 20;
    CombatOutcome outcome = attack(fight, {0, 0.9999, 0, 0.9});
    EXPECT_FLOAT_EQ(86, outcome.chance);
    EXPECT_FLOAT_EQ(4 * 0.8f, outcome.delay);
    EXPECT_EQ(80, outcome.damage);              // no shot is stronger for it
    // 75 more with bare hands or a melee weapon, before the special's multiplier, however strong he is in it
    CombatAttack blow = fight;
    blow.weapon.group = "onehandmelee";
    blow.damageMultiplier = 2;
    const int berserk = attack(blow, {0, 0.9999, 0, 0.9}).damage;
    blow.attacker.buffs["berserk"] = 40;
    EXPECT_EQ(berserk, attack(blow, {0, 0.9999, 0, 0.9}).damage);
    blow.attacker.buffs.clear();
    EXPECT_EQ(150, berserk - attack(blow, {0, 0.9999, 0, 0.9}).damage);
    fight.attacker.buffs.clear();
    fight.defender.buffs["berserk"] = 10;
    EXPECT_FLOAT_EQ(76, chance(fight));
    fight.defender.buffs.clear();
    // Center of Being is no help against being hit, only after.
    fight.defender.buffs["center_of_being"] = 10;
    EXPECT_FLOAT_EQ(66, chance(fight));
}

// Aim costs an attack's time and counts up to three times (wiki, Aim).
TEST_F(CombatRulesTest, AimingHelpsTheNextShot) {
    std::string buff, reason;
    float strength = 0, duration = 0, delay = 0;
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    a.weapon.maxDamage = 100;
    a.attacker.skillMods = {{"aim", 10}, {"pistol_aim", 5}, {"rifle_aim", 40}, {"pistol_speed", 25}};
    EXPECT_FLOAT_EQ(66, chance(a));
    for (int aims = 1; aims <= 4; ++aims) {
        ASSERT_TRUE(rules_.selfBuff("aim", a, buff, strength, duration, reason, &delay));
        EXPECT_EQ("aiming", buff);
        EXPECT_FLOAT_EQ(std::min(aims, 3), strength);
        EXPECT_FLOAT_EQ(30, duration);
        EXPECT_FLOAT_EQ(3, delay);
        a.attacker.buffs["aiming"] = strength;
        EXPECT_FLOAT_EQ(66 + 7.5f * std::min(aims, 3), chance(a));
    }
    // Not for blows.
    a.weapon.group = "onehandmelee";
    EXPECT_FLOAT_EQ(66, chance(a));
    EXPECT_FALSE(rules_.selfBuff("aim", a, buff, strength, duration, reason));
    EXPECT_EQ("ranged", reason);
}

TEST_F(CombatRulesTest, CoverHelpsAgainstShots) {
    std::string buff, reason;
    float strength = 0, duration = 0;
    CombatAttack a;
    auto takes = [&] (double rolled) {
        roll({rolled});
        reason.clear();
        return rules_.selfBuff("takecover", a, buff, strength, duration, reason);
    };
    EXPECT_TRUE(takes(0.49));
    EXPECT_FALSE(takes(0.51));
    EXPECT_EQ("failed", reason);
    a.attacker.skillMods["take_cover"] = 80;                // Master Rifleman
    EXPECT_TRUE(takes(0.97));
    a.attacker.skillMods["take_cover"] = 90;                // a Bothan
    EXPECT_FALSE(takes(0.985));

    CombatAttack shot = cdefAttack();
    shot.weapon.midMod = 0;
    shot.defender.states.push_back("cover");
    EXPECT_FLOAT_EQ(37, chance(shot));                      // 66 - 58 / 2
    shot.defender.posture = "prone";
    EXPECT_FLOAT_EQ(24.5f, chance(shot));                   // ... - 25 / 2
    CombatAttack blow;
    blow.defender.states.push_back("cover");
    EXPECT_FLOAT_EQ(66, chance(blow));
}

TEST_F(CombatRulesTest, TumblingHelpsAgainstAll) {
    std::string buff, reason;
    float strength = 0, duration = 0;
    CombatAttack a;
    ASSERT_TRUE(rules_.selfBuff("tumble", a, buff, strength, duration, reason));
    EXPECT_EQ("tumbling", buff);
    EXPECT_FLOAT_EQ(2, duration);
    a.defender.buffs[buff] = strength;
    EXPECT_FLOAT_EQ(41, chance(a));                         // 66 - 50 / 2
    CombatAttack shot = cdefAttack();
    shot.weapon.midMod = 0;
    shot.defender.buffs[buff] = strength;
    EXPECT_FLOAT_EQ(41, chance(shot));
}

// "No attacking at point blank range while prone" (p. 73).
TEST_F(CombatRulesTest, TheProneCannotShootAtPointBlank) {
    CombatAttack a = cdefAttack(4.9f);
    EXPECT_FALSE(rules_.tooClose(a));
    a.attacker.posture = "kneeling";
    EXPECT_FALSE(rules_.tooClose(a));
    a.attacker.posture = "prone";
    EXPECT_TRUE(rules_.tooClose(a));
    a.distance = 5.1f;                                      // 2 m of it are the bodies
    EXPECT_FALSE(rules_.tooClose(a));
    a.distance = 1;
    a.weapon.group = "polearm";
    EXPECT_FALSE(rules_.tooClose(a));
}

TEST_F(CombatRulesTest, HarvestGivesTheTableQuantityPlusSkill) {
    int amount = 0, xp = 0;
    ASSERT_TRUE(rules_.harvest(4, 15, amount, xp));         // womp rat meat, Novice Scout
    EXPECT_EQ(4, amount);
    EXPECT_EQ(4, xp);
    ASSERT_TRUE(rules_.harvest(450, 80, amount, xp));       // bantha meat, a master
    EXPECT_EQ(810, amount);
    ASSERT_TRUE(rules_.harvest(0, 15, amount, xp));
    EXPECT_EQ(0, amount);
}

// The time to regenerate from what the hit took too much, at most 99 seconds, halved since
// the notes of 10 February 2005 (wiki, Incapacitation), at the wiki's rate, six tenths of
// the server's. At least 5 seconds. Three within any 10 minutes kill (p. 85).
TEST_F(CombatRulesTest, IncapsLastAsLongAsTheHitWasHardAndTheThirdKills) {
    bool dies = true;
    int seconds = 0;
    ASSERT_TRUE(rules_.incap(1, 40, dies, seconds));
    EXPECT_FALSE(dies);
    EXPECT_EQ(34, seconds);
    ASSERT_TRUE(rules_.incap(2, 41, dies, seconds));
    EXPECT_FALSE(dies);
    EXPECT_EQ(35, seconds);
    ASSERT_TRUE(rules_.incap(1, 0.2, dies, seconds));
    EXPECT_EQ(5, seconds);
    ASSERT_TRUE(rules_.incap(2, 1000, dies, seconds));
    EXPECT_EQ(50, seconds);
    ASSERT_TRUE(rules_.incap(3, 1, dies, seconds));
    EXPECT_TRUE(dies);
    ASSERT_TRUE(rules_.incapWindow(seconds));
    EXPECT_EQ(600, seconds);
}

// "Certain items in your inventory take 5% damage. Insuring an item will reduce this to 1% damage
// (or 0% if you suffer a Faction death)" (the client, kb_begin_d:insurance). 100 wounds and 100
// battle fatigue without stored clone data (wiki, Cloning).
TEST_F(CombatRulesTest, DeathCostsConditionAndWounds) {
    CloneCost cost;
    ASSERT_TRUE(rules_.clone(DeathCause::Ordinary, false, false, cost));
    EXPECT_EQ(100, cost.wounds);
    EXPECT_EQ(100, cost.battleFatigue);
    EXPECT_DOUBLE_EQ(5, cost.wear);
    EXPECT_DOUBLE_EQ(1, cost.insuredWear);
    EXPECT_FALSE(cost.staysInsured);

    ASSERT_TRUE(rules_.clone(DeathCause::Ordinary, true, false, cost));     // stored clone data
    EXPECT_EQ(0, cost.wounds);
    EXPECT_EQ(0, cost.battleFatigue);
    EXPECT_DOUBLE_EQ(5, cost.wear);

    ASSERT_TRUE(rules_.clone(DeathCause::Faction, false, false, cost));
    EXPECT_EQ(100, cost.wounds);
    EXPECT_DOUBLE_EQ(5, cost.wear);
    EXPECT_DOUBLE_EQ(0, cost.insuredWear);
    EXPECT_TRUE(cost.staysInsured);
}

TEST_F(CombatRulesTest, DuelsAndFreeDeathsCostNoCondition) {
    CloneCost cost;
    ASSERT_TRUE(rules_.clone(DeathCause::Duel, false, false, cost));
    EXPECT_EQ(100, cost.wounds);
    EXPECT_DOUBLE_EQ(0, cost.wear);
    EXPECT_DOUBLE_EQ(0, cost.insuredWear);
    EXPECT_TRUE(cost.staysInsured);

    ASSERT_TRUE(rules_.clone(DeathCause::Ordinary, false, true, cost));
    EXPECT_EQ(0, cost.wounds);
    EXPECT_EQ(0, cost.battleFatigue);
    EXPECT_DOUBLE_EQ(0, cost.wear);
    EXPECT_DOUBLE_EQ(0, cost.insuredWear);
    EXPECT_TRUE(cost.staysInsured);
}

TEST(CombatRulesWithoutScriptsTest, SaysSo) {
    CombatRules rules;
    EXPECT_FALSE(rules.attack(CombatAttack()).ok);
    CombatWeapon pistol;
    pistol.group = "pistol";
    EXPECT_TRUE(rules.inRange(pistol, 30));
    EXPECT_FALSE(rules.inRange(pistol, 40));
    std::string layout;
    std::vector<double> values;
    EXPECT_FALSE(rules.clientRanges(pistol, layout, values));
    bool falls = false;
    float seconds = 7;
    EXPECT_FALSE(rules.dizzyFall(falls, seconds));
    EXPECT_FALSE(rules.effectRest(seconds));
    CloneCost cost;
    EXPECT_FALSE(rules.clone(DeathCause::Ordinary, false, false, cost));
    EXPECT_FLOAT_EQ(7, seconds);
    CreatureSpecial special;
    EXPECT_FALSE(rules.creatureSpecial({"Stun Attack"}, {}, special));
}

}
