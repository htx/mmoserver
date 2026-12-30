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


#include "Common/DnaRules.h"

#include <gtest/gtest.h>

using namespace common;

namespace {

DnaSettings settings()
{
	DnaSettings all;
	for (const auto& value : std::map<std::string, double>({{"sample_level", 20}, {"sample_level_skill", 0.55}, {"sample_most", 95}, {"sample_least", 10}, {"sample_curve", 3},
		{"death_again", 5}, {"anger", 25}, {"anger_skill", 0.1}, {"anger_again", 10}, {"quality_0", -14}, {"quality_3", 0}, {"quality_6", 14}, {"quality_spread", 5}, {"body_spread", 7},
		{"template_least", 60}, {"template_most", 85}, {"attack_0", 0}, {"attack_3", 60}, {"attack_6", 100}, {"clone_pools", 100}, {"clone_damage", 100}, {"level_pool", 1.5}, {"level_damage", 5},
		{"level_tohit", 10}, {"level_armor", 12}, {"level_resist_main", 5}, {"level_resist", 3}, {"level_vulnerable", 1}}))
	{
		all.set(value.first, value.second);
	}
	return all;
}

double middle() { return 0.5; }
double low() { return 0; }

Dna creature(double stat, int resist = 0, bool special = false)
{
	Dna dna;
	for (double& each : dna.stats) { each = stat; }
	for (int i = 0; i < kDnaResists; ++i) { dna.resists[i] = resist; dna.special[i] = special; }
	dna.quality = DnaQuality_VeryHigh;
	return dna;
}

TEST(DnaRules, TheLinesOfASampleCanBeReadAgain)
{
	Dna dna = creature(512, 15);
	dna.resists[1] = -99;
	dna.special[2] = true;
	dna.attacks[0] = "Dizzy Strike";
	dna.ranged = dna.armored = true;
	dna.source = "rancor";
	std::map<std::string, std::string> lines;
	for (const auto& line : LinesOf(dna)) { lines[line.first] = line.second; }
	EXPECT_EQ("@mob/creature_names:rancor", lines["dna_comp_source"]);
	EXPECT_EQ("Very High", lines["dna_comp_quality"]);
	EXPECT_EQ("Vulnerable", lines["dna_comp_armor_energy"]);
	EXPECT_EQ("---", lines["spec_atk_2"]);
	lines["dna_special"] = "4";
	Dna again;
	ASSERT_TRUE(DnaOf(lines, &again));
	EXPECT_EQ(512, again.stats[Dna_Power]);
	EXPECT_EQ(15, again.resists[0]);
	EXPECT_GT(0, again.resists[1]);
	EXPECT_TRUE(again.special[2]);
	EXPECT_FALSE(again.special[0]);
	EXPECT_EQ("Dizzy Strike", again.attacks[0]);
	EXPECT_EQ("", again.attacks[1]);
	EXPECT_TRUE(again.ranged && again.armored);
	EXPECT_EQ(DnaQuality_VeryHigh, again.quality);

	Dna packed;
	ASSERT_TRUE(UnpackDna(PackedDna(again), &packed));
	EXPECT_EQ(512, packed.stats[Dna_Hardiness]);
	EXPECT_TRUE(packed.special[2]);
	EXPECT_EQ(DnaQuality_VeryHigh, packed.quality);
	EXPECT_FALSE(UnpackDna("", &packed));
	EXPECT_FALSE(UnpackDna("6 0 1 2 3", &packed));
	lines.erase("dna_comp_power");
	EXPECT_FALSE(DnaOf(lines, &again));
	// out of range: nobody gets more out of it
	lines["dna_comp_power"] = "99999";
	ASSERT_TRUE(DnaOf(lines, &again));
	EXPECT_EQ(1000, again.stats[Dna_Power]);
}

// "At Novice I was able to sample from level 30", "at DNA 2 up to 39, not 47", "at DNA 3 up to 50, not 56", "the highest a master can sample is 75".
TEST(DnaRules, SkillSaysHowFarOneGets)
{
	const DnaSettings rules = settings();
	EXPECT_EQ(28, DnaHighestLevel(rules, 15));
	EXPECT_EQ(44, DnaHighestLevel(rules, 45));
	EXPECT_EQ(53, DnaHighestLevel(rules, 60));
	EXPECT_EQ(75, DnaHighestLevel(rules, 100));
	EXPECT_EQ(0, DnaSampleChance(rules, 100, 76));
	EXPECT_EQ(0, DnaSampleChance(rules, 0, 1));
	EXPECT_NEAR(10, DnaSampleChance(rules, 100, 75), 0.01);
	EXPECT_LT(90, DnaSampleChance(rules, 15, 8));
	EXPECT_LT(65, DnaSampleChance(rules, 45, 30));
	EXPECT_NEAR(10, DnaDeathChance(rules, 100, 0), 0.01);
	EXPECT_NEAR(20, DnaDeathChance(rules, 100, 2), 0.01);
	EXPECT_NEAR(50, DnaDeathChance(rules, 15, 0), 0.01);
	EXPECT_NEAR(15, DnaAngerChance(rules, 100, 0), 0.01);
	EXPECT_EQ(DnaQuality_AboveAverage, RollDnaQuality(100, low));
	EXPECT_EQ(DnaQuality_VeryHigh, RollDnaQuality(100, [] { return 0.999; }));
	EXPECT_EQ(DnaQuality_BelowAverage, RollDnaQuality(15, [] { return 0.999; }));
	EXPECT_EQ(DnaQuality_Low, RollDnaQuality(45, low));
}

TEST(DnaRules, QualityMovesTheFiguresALittle)
{
	const DnaSettings rules = settings();
	EXPECT_EQ(514, DnaSampleOf(rules, creature(500), DnaQuality_VeryHigh, middle).stats[Dna_Courage]);
	EXPECT_EQ(486, DnaSampleOf(rules, creature(500), DnaQuality_VeryLow, middle).stats[Dna_Courage]);
	EXPECT_EQ(1000, DnaSampleOf(rules, creature(1000), DnaQuality_VeryHigh, middle).stats[Dna_Courage]);
	EXPECT_EQ(1, DnaSampleOf(rules, creature(5), DnaQuality_VeryLow, middle).stats[Dna_Courage]);
}

TEST(DnaRules, TheSlotsHaveTheirWeights)
{
	const DnaSettings rules = settings();
	Dna samples[kDnaSlots] = {creature(1000), creature(1), creature(1), creature(1), creature(1)};
	const DnaTemplate first = CombineDna(rules, samples, 1, middle);
	EXPECT_NEAR(400, first.most[Dna_Hardiness], 1.5);
	EXPECT_NEAR(250, first.most[Dna_Dexterity], 1.5);
	EXPECT_NEAR(50, first.most[Dna_Intellect], 1.5);
	EXPECT_NEAR(90, first.most[Dna_Courage], 1.5);
	EXPECT_NEAR(170, first.most[Dna_Power], 1.5);
	EXPECT_NEAR(0.85 * first.most[Dna_Hardiness], first.now.stats[Dna_Hardiness], 1);
	EXPECT_NEAR(0.60 * first.most[Dna_Hardiness], CombineDna(rules, samples, 0, middle).now.stats[Dna_Hardiness], 1);
	samples[0].quality = DnaQuality_AboveAverage;		// "1 above average, 3 high and 1 very high will make a high quality template"
	samples[1].quality = samples[2].quality = samples[3].quality = DnaQuality_High;
	EXPECT_EQ(DnaQuality_High, CombineDna(rules, samples, 0, middle).now.quality);
}

// The guide's own examples.
TEST(DnaRules, SpecialProtectionsGoOverTheOthers)
{
	const DnaSettings rules = settings();
	const Dna e = creature(500, 15), s = creature(500, 15, true), v = creature(500, -99);
	const auto full = [&](const Dna& a, const Dna& b, const Dna& c, const Dna& d, const Dna& f) {
		const Dna samples[kDnaSlots] = {a, b, c, d, f};
		return CombineDna(rules, samples, 1, middle).full[2];
	};
	EXPECT_EQ(15, full(e, e, e, e, e));
	EXPECT_EQ(15, full(s, s, s, s, s));
	EXPECT_EQ(9, full(s, s, e, e, e));
	EXPECT_GT(0, full(e, e, v, e, e));
	EXPECT_EQ(9, full(s, s, v, s, s));
	const Dna much = creature(500, 95, true);
	const Dna samples[kDnaSlots] = {much, much, much, much, much};
	const DnaTemplate made = CombineDna(rules, samples, 0, middle);
	EXPECT_EQ(60, made.now.resists[0]);
	EXPECT_EQ(60, made.now.resists[1]);
	EXPECT_EQ(95, made.now.resists[2]);
}

// "So for Hardiness = 558 and Fortitude = 463 ... +63, +77" for a great success and one point.
TEST(DnaRules, ExperimentsMoveBothOfASlot)
{
	DnaTemplate made;
	for (int i = 0; i < kDnaStats; ++i) { made.now.stats[i] = 500; made.most[i] = 700; }
	made.now.stats[Dna_Hardiness] = 558;
	made.now.stats[Dna_Fortitude] = 463;
	made.full[0] = 30;
	const double great[] = {0.07, 0.07}, bad[] = {-0.14, 0.07};
	ExperimentOnDna(made, 0, 1, great);
	EXPECT_EQ(621, made.now.stats[Dna_Hardiness]);
	EXPECT_EQ(540, made.now.stats[Dna_Fortitude]);
	EXPECT_TRUE(made.now.armored);
	EXPECT_EQ(500, made.now.stats[Dna_Power]);
	EXPECT_EQ(23, made.now.resists[0]);
	ExperimentOnDna(made, 0, 10, great);
	EXPECT_EQ(700, made.now.stats[Dna_Hardiness]);
	EXPECT_EQ(700, made.now.stats[Dna_Fortitude]);
	EXPECT_EQ(30, made.now.resists[0]);
	ExperimentOnDna(made, 2, 1, bad);
	EXPECT_EQ(360, made.now.stats[Dna_Intellect]);
	EXPECT_EQ(570, made.now.stats[Dna_Cleverness]);
	ExperimentOnDna(made, 7, 1, great);
	ExperimentOnDna(made, 2, 0, great);
	EXPECT_EQ(360, made.now.stats[Dna_Intellect]);
}

TEST(DnaRules, AttacksComeFromTheLastSlots)
{
	const DnaSettings rules = settings();
	Dna samples[kDnaSlots] = {creature(500), creature(500), creature(500), creature(500), creature(500)};
	const auto attacks = [&] { const DnaTemplate made = CombineDna(rules, samples, 1, middle); return made.now.attacks[0] + "/" + made.now.attacks[1]; };
	EXPECT_EQ("/", attacks());
	// both of one creature
	samples[4].attacks[0] = "Strong Poison";
	samples[4].attacks[1] = "Strong Disease";
	samples[3].attacks[0] = "Dizzy Strike";
	EXPECT_EQ("Strong Poison/Strong Disease", attacks());
	// one from each of two
	samples[4].attacks[1] = "";
	EXPECT_EQ("Strong Poison/Dizzy Strike", attacks());
	samples[4].attacks[0] = "";
	samples[4].attacks[1] = "Knockdown";
	EXPECT_EQ("Knockdown/Dizzy Strike", attacks());
	// the same one isn't there twice
	samples[4].attacks[1] = "Dizzy Strike";
	samples[2].attacks[1] = "Intimidation";
	EXPECT_EQ("Dizzy Strike/Intimidation", attacks());
	// lost: the next has its turn
	samples[4].quality = DnaQuality_VeryLow;
	samples[3].attacks[0] = "Blinding Strike";
	EXPECT_EQ("Blinding Strike/Intimidation", attacks());
	// nothing for a clone, and nothing instead
	samples[4].quality = DnaQuality_VeryHigh;
	samples[4].attacks[1] = "Open Wounds";
	EXPECT_EQ("/Blinding Strike", attacks());

	samples[2].ranged = true;
	EXPECT_TRUE(CombineDna(rules, samples, 1, middle).now.ranged);
	samples[2].quality = DnaQuality_VeryLow;
	EXPECT_FALSE(CombineDna(rules, samples, 1, middle).now.ranged);
	samples[4].ranged = true;
	EXPECT_FALSE(CombineDna(rules, samples, 1, middle).now.ranged);
}

TEST(DnaRules, WhatATemplateSaysOfAClone)
{
	const DnaSettings rules = settings();
	EXPECT_NEAR(2350, DnaPool(150), 1);
	EXPECT_NEAR(9000, DnaPool(500), 1);
	EXPECT_NEAR(400, DnaOfPool(7100), 0.1);
	EXPECT_NEAR(250, DnaDamage(300), 0.1);
	EXPECT_NEAR(300, DnaOfDamage(250), 0.1);
	EXPECT_EQ(1, DnaOfDamage(0));
	Dna made = creature(500);
	made.ranged = true;
	DnaCreature clone = CreatureOf(rules, made, 2, false, 1);
	EXPECT_EQ(9000, clone.pools[0]);
	EXPECT_NEAR(2.0, clone.seconds, 0.001);
	EXPECT_NEAR(0.52, clone.toHit, 0.001);
	EXPECT_EQ(10, clone.maxDamage - clone.minDamage);
	EXPECT_FALSE(clone.dna.ranged);
	EXPECT_EQ(40, CreatureOf(rules, creature(1), 40, true, 1).level);
	// as strong as the creatures here, at the same level
	DnaSettings here = rules;
	here.set("clone_pools", 60);
	here.set("clone_damage", 60);
	const DnaCreature smaller = CreatureOf(here, made, 2, true, 1);
	EXPECT_EQ(5400, smaller.pools[0]);
	EXPECT_EQ(clone.level, smaller.level);
	EXPECT_NEAR(clone.minDamage * 0.6, smaller.minDamage, 3);
	EXPECT_TRUE(smaller.dna.ranged);
	DnaSettings byLevel = rules;
	const auto level = [](double pools, double damage, double pool, double hit) { DnaSettings::Level one; one.pools = pools; one.damage = damage; one.pool = pool; one.hit = hit; return one; };
	EXPECT_EQ(100, byLevel.at(12).pools);
	byLevel.setLevel(10, level(100, 100, 900, 75));
	byLevel.setLevel(20, level(50, 60, 1800, 95));
	EXPECT_EQ(100, byLevel.at(3).pools);
	EXPECT_EQ(75, byLevel.at(15).pools);
	EXPECT_EQ(80, byLevel.at(15).damage);
	EXPECT_EQ(1350, byLevel.at(15).pool);
	EXPECT_EQ(50, byLevel.at(99).pools);
	EXPECT_EQ(clone.level, CreatureOf(byLevel, made, 2, true, 1).level);
	EXPECT_EQ(4500, CreatureOf(byLevel, made, 2, true, 1).pools[0]);
	// no more than somewhat above those of its level, and still with its own shape
	byLevel.set("clone_most", 140);
	made.stats[Dna_Hardiness] = 800;
	const DnaCreature held = CreatureOf(byLevel, made, 2, true, 1);
	EXPECT_NEAR(1800 * 1.4, (held.pools[0] + held.pools[1] + held.pools[2]) / 3.0, 2);
	EXPECT_LT(held.pools[1], held.pools[0]);
	EXPECT_EQ(held.pools[1], held.pools[2]);
	EXPECT_NEAR(95 * 1.4, held.minDamage, 3);
	// armour makes it higher, being vulnerable lower
	DnaCreature other = clone;
	other.dna.armored = true;
	EXPECT_LT(DnaLevel(rules, clone), DnaLevel(rules, other));
	other = clone;
	other.dna.resists[3] = -99;
	EXPECT_GE(DnaLevel(rules, clone), DnaLevel(rules, other));
}

TEST(DnaRules, WhatFitsWhere)
{
	const std::string base = "object/tangible/component/";
	EXPECT_TRUE(BioPartFits(base + "base/shared_base_dna_sample.iff", base + "dna/shared_dna_sample_high.iff"));
	EXPECT_FALSE(BioPartFits(base + "base/shared_base_dna_sample.iff", base + "dna/shared_dna_template_generic.iff"));
	EXPECT_TRUE(BioPartFits(base + "dna/shared_dna_template_generic.iff", base + "dna/shared_dna_template_generic.iff"));
	EXPECT_FALSE(BioPartFits(base + "dna/shared_dna_template_generic.iff", base + "dna/shared_dna_sample_high.iff"));
	EXPECT_TRUE(BioPartFits(base + "bio/shared_base_bio_component_clothing_casual.iff", base + "bio/shared_bio_component_clothing_casual_medic_2.iff"));
	EXPECT_FALSE(BioPartFits(base + "bio/shared_base_bio_component_clothing_casual.iff", base + "bio/shared_bio_component_clothing_field_camo.iff"));
	EXPECT_FALSE(BioPartFits(base + "bio/shared_bio_component_food_light.iff", base + "bio/shared_bio_component_food_heavy_flavor.iff"));
	EXPECT_TRUE(BioPartFits(base + "weapon/shared_blaster_barrel.iff", base + "anything.iff"));
}

TEST(DnaRules, TissuesHaveTheirSkills)
{
	const TissueMods mods = ModsOfTissue("object/tangible/component/bio/shared_bio_component_clothing_field_camo_2.iff");
	ASSERT_EQ(2u, mods.size());
	EXPECT_EQ("mod_val_four", mods[0].first);
	EXPECT_EQ("camouflage", mods[0].second);
	EXPECT_EQ("bio_comp_mask_scent", TissueLine(mods[1].second));
	EXPECT_EQ("mask_scent", ModOfTissueLine("bio_comp_mask_scent"));
	EXPECT_EQ("resistance_bleeding", ModOfTissueLine("bio_comp_combat_bleeding_defense"));
	EXPECT_EQ("", ModOfTissueLine("bio_comp_flavor"));
	EXPECT_TRUE(ModsOfTissue("object/tangible/component/bio/shared_bio_component_food_light_flavor.iff").empty());
}

}
