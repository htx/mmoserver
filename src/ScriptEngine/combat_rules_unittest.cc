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
// them, against what the guide says (An Empire Divided, 2003). The dice are
// fixed where a result depends on them. An attack rolls for the hit, the
// damage, the pool, each effect that has a chance, and the wound, in this
// order.

#include <initializer_list>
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

// The base chance is 50; the weapon's modifier goes in straight lines from
// point blank to ideal to longest range (p. 66).
TEST_F(CombatRulesTest, AccuracyFollowsTheWeaponsCurve) {
    CombatAttack a = cdefAttack();
    a.accuracyBonus = 40;           // away from the bounds of 5 and 95
    a.weapon.midMod = 0;
    a.weapon.zeroMod = -40;
    a.weapon.maxMod = -80;
    EXPECT_FLOAT_EQ(50, (a.distance = 0, chance(a)));
    EXPECT_FLOAT_EQ(50, (a.distance = 2, chance(a)));
    EXPECT_FLOAT_EQ(70, (a.distance = 9.5f, chance(a)));
    EXPECT_FLOAT_EQ(90, (a.distance = 17, chance(a)));
    EXPECT_FLOAT_EQ(50, (a.distance = 41.5f, chance(a)));
    EXPECT_FLOAT_EQ(10, (a.distance = 66, chance(a)));
    EXPECT_FLOAT_EQ(10, (a.distance = 100, chance(a)));
}

// The target window with the noob CDEF, standing against a womp rat
// (docs/COMBAT.md): -15 at 2 m, +3 at 8, +23 at 16, -31 at 40, the client
// adding its own -5.
TEST_F(CombatRulesTest, AccuracyMatchesTheTargetWindow) {
    EXPECT_NEAR(50 - 15 + 5, chance(cdefAttack(2)), 2);
    EXPECT_NEAR(50 + 3 + 5, chance(cdefAttack(8)), 2);
    EXPECT_NEAR(50 + 23 + 5, chance(cdefAttack(16)), 2);
    EXPECT_NEAR(50 - 31 + 5, chance(cdefAttack(40)), 2);
}

TEST_F(CombatRulesTest, SkillModsAndPosturesCount) {
    CombatAttack a = cdefAttack();
    a.weapon.midMod = 0;
    EXPECT_FLOAT_EQ(50, chance(a));
    // Novice Marksman: +10 pistol accuracy (p. 145).
    a.attacker.skillMods["pistol_accuracy"] = 10;
    EXPECT_FLOAT_EQ(60, chance(a));
    a.attacker.posture = "kneeling";
    EXPECT_FLOAT_EQ(70, chance(a));
    // Against a prone target it is harder from afar, and easier close by (p. 73).
    a.defender.posture = "prone";
    EXPECT_FLOAT_EQ(50, chance(a));
    a.weapon = CombatWeapon();
    a.weapon.group = "onehandmelee";
    a.distance = 1;
    a.attacker.posture = "standing";
    EXPECT_FLOAT_EQ(70, chance(a));
    // The defence against its kind only.
    a.defender.skillMods["melee_defense"] = 25;
    a.defender.skillMods["ranged_defense"] = 100;
    EXPECT_FLOAT_EQ(45, chance(a));
    a.accuracyBonus = 15;
    EXPECT_FLOAT_EQ(60, chance(a));
}

TEST_F(CombatRulesTest, NoAttackIsCertainNorHopeless) {
    CombatAttack a = cdefAttack(66);
    EXPECT_FLOAT_EQ(5, chance(a));
    a.distance = 17;
    a.accuracyBonus = 200;
    EXPECT_FLOAT_EQ(95, chance(a));
    // A creature's own to-hit takes the place of the base.
    CombatAttack bite;
    bite.attacker.toHit = 28;
    EXPECT_FLOAT_EQ(28, chance(bite));
    // Lairs do not dodge.
    bite.defender.kind = "object";
    EXPECT_FLOAT_EQ(95, chance(bite));
}

TEST_F(CombatRulesTest, TheChanceIsTheShareOfHits) {
    CombatAttack a;
    a.weapon.group = "polearm";
    a.attacker.skillMods["polearm_accuracy"] = 20;
    EXPECT_TRUE(attack(a, {0.699}).hit);
    EXPECT_FALSE(attack(a, {0.7}).hit);
    roll({});
    int hits = 0;
    for (int i = 0; i < 10000; ++i) hits += rules_.attack(a).hit;
    EXPECT_NEAR(7000, hits, 250);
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

// p. 388: 100 damage becomes 156 two levels above the armour, 25 two below.
TEST_F(CombatRulesTest, ArmourRatingFollowsTheGuide) {
    const auto damage = [this] (int pierce, int armor) {
        CombatAttack a = cdefAttack();
        a.weapon.minDamage = a.weapon.maxDamage = 100;
        a.weapon.armorPiercing = pierce;
        a.defender.armorRating = armor;
        return attack(a).damage;
    };
    EXPECT_EQ(156, damage(2, 0));
    EXPECT_EQ(125, damage(3, 2));
    EXPECT_EQ(100, damage(1, 1));
    EXPECT_EQ(50, damage(0, 1));
    EXPECT_EQ(25, damage(0, 2));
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

TEST_F(CombatRulesTest, PoolsFollowTheWeights) {
    CombatAttack a = cdefAttack();
    EXPECT_EQ("health", attack(a, {0, 0, 0.49, 0.9}).pool);
    EXPECT_EQ("action", attack(a, {0, 0, 0.5, 0.9}).pool);
    EXPECT_EQ("mind", attack(a, {0, 0, 0.8, 0.9}).pool);
    EXPECT_EQ("mind", attack(a, {0, 0, 0.9999, 0.9}).pool);
    a.pool = "action";
    EXPECT_EQ("action", attack(a, {0, 0, 0, 0.9}).pool);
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
}

TEST_F(CombatRulesTest, EffectsRollTheirChanceLessDefence) {
    CombatAttack a = cdefAttack();
    a.special = true;
    a.effects["stun"] = CombatEffect(85, 45);
    a.effects["dizzy"] = CombatEffect(100, 0);
    a.effects["posture_down"] = CombatEffect(100, 0);
    a.defender.skillMods["stun_defense"] = 30;
    typedef std::vector<std::pair<std::string, float> > Effects;
    // A posture change lasts 5 s, others without a duration 30.
    EXPECT_EQ((Effects{{"posture_down", 5.0f}, {"stun", 45.0f}, {"dizzy", 30.0f}}), attack(a, {0, 0, 0, 0.5, 0.54, 0.5, 0.9}).effects);
    EXPECT_EQ((Effects{{"posture_down", 5.0f}, {"dizzy", 30.0f}}), attack(a, {0, 0, 0, 0.5, 0.55, 0.5, 0.9}).effects);
    EXPECT_TRUE(attack(a, {0.99}).effects.empty());
}

// A wound with the weapon's chance (p. 389), a tenth of the damage; every
// wound bleeds (p. 75); every hit tires.
TEST_F(CombatRulesTest, HitsWoundBleedAndTire) {
    CombatAttack a = cdefAttack();
    a.weapon.minDamage = a.weapon.maxDamage = 100;
    a.weapon.woundChance = 9;
    CombatOutcome outcome = attack(a, {0, 0, 0, 0.08});
    EXPECT_EQ(10, outcome.wound);
    EXPECT_EQ(5, outcome.bleed);
    EXPECT_FLOAT_EQ(5, outcome.bleedInterval);
    EXPECT_FLOAT_EQ(30, outcome.bleedDuration);
    EXPECT_FLOAT_EQ(0.25f, outcome.fatigue);
    outcome = attack(a, {0, 0, 0, 0.09});
    EXPECT_EQ(0, outcome.wound);
    EXPECT_EQ(0, outcome.bleed);
    EXPECT_FLOAT_EQ(0.25f, outcome.fatigue);
    // Bare hands: the vibroknuckler's 8% (p. 390).
    CombatAttack fists;
    fists.weapon.minDamage = fists.weapon.maxDamage = 30;
    EXPECT_EQ(3, attack(fists, {0, 0, 0, 0.07}).wound);
    EXPECT_EQ(0, attack(fists, {0, 0, 0, 0.09}).wound);
}

TEST_F(CombatRulesTest, BrawlerMovesRollTheirChance) {
    CombatAttack a;
    a.attacker.skillMods["intimidate"] = 20;
    a.defender.skillMods["intimidate_defense"] = 5;
    bool landed = false;
    float chance = 0, duration = 0;
    roll({0.39});
    ASSERT_TRUE(rules_.move("intimidate1", a, 25, landed, chance, duration));
    EXPECT_TRUE(landed);
    EXPECT_FLOAT_EQ(40, chance);
    EXPECT_FLOAT_EQ(30, duration);
    roll({0.41});
    ASSERT_TRUE(rules_.move("intimidate1", a, 25, landed, chance, duration));
    EXPECT_FALSE(landed);
    // No move is certain, and Taunt has no state.
    a.attacker.skillMods["taunt"] = 100;
    ASSERT_TRUE(rules_.move("taunt", a, 0, landed, chance, duration));
    EXPECT_FLOAT_EQ(95, chance);
    EXPECT_FLOAT_EQ(0, duration);

    std::string kind;
    float range = 0, radius = 0;
    ASSERT_TRUE(rules_.moveReach("warcry1", kind, range, radius));
    EXPECT_EQ("intimidate", kind);
    EXPECT_FLOAT_EQ(15, radius);
    EXPECT_FALSE(rules_.moveReach("berserk1", kind, range, radius));

    CombatAttack plain = cdefAttack();
    const float before = this->chance(plain);
    plain.defender.states.push_back("intimidated");
    EXPECT_FLOAT_EQ(before + 10, this->chance(plain));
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
    EXPECT_FLOAT_EQ(15, duration);
    a.weapon.group = "pistol";
    EXPECT_FALSE(rules_.selfBuff("centerofbeing", a, buff, strength, duration, reason));
    EXPECT_EQ("melee", reason);

    CombatAttack fight = cdefAttack();
    fight.weapon.midMod = 0;
    fight.attacker.buffs["berserk"] = 30;
    CombatOutcome outcome = attack(fight, {0, 0.9999, 0, 0.9});
    EXPECT_FLOAT_EQ(80, outcome.chance);
    EXPECT_FLOAT_EQ(4 * 0.7f, outcome.delay);
    EXPECT_EQ(104, outcome.damage);
    fight.attacker.buffs.clear();
    fight.defender.buffs["berserk"] = 10;
    EXPECT_FLOAT_EQ(60, chance(fight));
    fight.defender.buffs.clear();
    fight.defender.buffs["center_of_being"] = 10;
    EXPECT_FLOAT_EQ(40, chance(fight));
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

// Three incaps within any 10 minutes kill (p. 85).
TEST_F(CombatRulesTest, IncapsGrowLongerAndTheThirdKills) {
    bool dies = true;
    int seconds = 0;
    ASSERT_TRUE(rules_.incap(1, dies, seconds));
    EXPECT_FALSE(dies);
    EXPECT_EQ(30, seconds);
    ASSERT_TRUE(rules_.incap(2, dies, seconds));
    EXPECT_EQ(60, seconds);
    ASSERT_TRUE(rules_.incap(3, dies, seconds));
    EXPECT_TRUE(dies);
    ASSERT_TRUE(rules_.incapWindow(seconds));
    EXPECT_EQ(600, seconds);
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
}

}
