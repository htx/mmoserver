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

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <sstream>

namespace common {

namespace {

const char* const kStatNames[kDnaStats] = {
	"hardiness", "fortitude", "dexterity", "endurance", "intellect", "cleverness", "dependability", "courage", "fierceness", "power"
};
const struct { const char* armor; const char* dna; double most; } kResists[kDnaResists] = {
	{"kinetic", "kinetic", 60}, {"energy", "energy", 60}, {"blast", "blast", 100}, {"stun", "stun", 100}, {"elemental_heat", "heat", 100},
	{"elemental_cold", "cold", 100}, {"elemental_acid", "acid", 100}, {"elemental_electrical", "electric", 100}
};
const char* const kQualityNames[kDnaQualities] = {
	"Very Low", "Low", "Below Average", "Average", "Above Average", "High", "Very High"
};
const char* const kVulnerable = "Vulnerable";
const int kVulnerableCounts = -99;

// How much each of the five samples counts for what belongs to a slot (players' "Stat Formulae Compilation", 21 February 2005).
const double kWeights[kDnaSlots][kDnaSlots] = {
	{0.40, 0.25, 0.05, 0.05, 0.25},
	{0.25, 0.42, 0.17, 0.085, 0.075},
	{0.05, 0.10, 0.50, 0.30, 0.05},
	{0.09, 0.05, 0.26, 0.43, 0.17},
	{0.17, 0.16, 0.085, 0.165, 0.42}
};

// Players' measurements, 13 January 2004 to 4 February 2005: what a creature gets out of a template's figures.
struct Point { double stat, value; };
const Point kPools[] = {{0, 50}, {150, 2350}, {190, 2950}, {200, 3200}, {250, 4300}, {360, 6500}, {400, 7100}, {500, 9000}, {1000, 18500}};
const Point kDamages[] = {{0, 30}, {30, 35}, {130, 120}, {150, 130}, {170, 140}, {197, 160}, {300, 250}, {390, 320}, {1000, 810}};

template<size_t N> double valueAt(const Point (&points)[N], double stat)
{
	size_t i = 1;
	while (i + 1 < N && points[i].stat < stat)
	{
		++i;
	}
	const Point& a = points[i - 1];
	const Point& b = points[i];
	return a.value + (b.value - a.value) * (stat - a.stat) / (b.stat - a.stat);
}

template<size_t N> double statAt(const Point (&points)[N], double value)
{
	size_t i = 1;
	while (i + 1 < N && points[i].value < value)
	{
		++i;
	}
	const Point& a = points[i - 1];
	const Point& b = points[i];
	return a.stat + (b.stat - a.stat) * (value - a.value) / (b.value - a.value);
}

double within(double value, double least, double most)
{
	return std::min(std::max(value, least), most);
}

// Between the points of a table by the skill.
double bySkill(const Point* points, size_t count, int skill)
{
	if (skill <= points[0].stat)
	{
		return points[0].value;
	}
	for (size_t i = 1; i < count; ++i)
	{
		if (skill <= points[i].stat)
		{
			return points[i - 1].value + (points[i].value - points[i - 1].value) * (skill - points[i - 1].stat) / (points[i].stat - points[i - 1].stat);
		}
	}
	return points[count - 1].value;
}

std::string whole(double value)
{
	return std::to_string(static_cast<int>(std::floor(value + 0.5)));
}

// With what is left of the resistances that aren't special ones, and light armour from a fortitude of 500 on.
void settleDna(DnaTemplate& made)
{
	const double part = made.most[Dna_Fortitude] > 0 ? made.now.stats[Dna_Fortitude] / made.most[Dna_Fortitude] : 1;
	for (int i = 0; i < kDnaResists; ++i)
	{
		made.now.resists[i] = made.now.special[i] || made.full[i] <= 0 ? made.full[i] : static_cast<int>(made.full[i] * std::min(part, 1.0) + 1e-6);
	}
	made.now.armored = made.now.stats[Dna_Fortitude] >= 500;
}

}

//=============================================================================

DnaSettings::Level DnaSettings::at(int level) const
{
	const auto above = levels_.lower_bound(level);
	if (levels_.empty())
	{
		return Level();
	}
	if (above == levels_.end() || above->first == level || above == levels_.begin())
	{
		return above == levels_.end() ? std::prev(above)->second : above->second;
	}
	const auto below = std::prev(above);
	const double part = static_cast<double>(level - below->first) / (above->first - below->first);
	const auto between = [&](double Level::*figure) { return below->second.*figure + (above->second.*figure - below->second.*figure) * part; };
	Level found;
	found.pools = between(&Level::pools);
	found.damage = between(&Level::damage);
	found.pool = between(&Level::pool);
	found.hit = between(&Level::hit);
	return found;
}

const char* DnaStatName(int stat)
{
	return stat >= 0 && stat < kDnaStats ? kStatNames[stat] : "";
}

int DnaStatOf(const std::string& name)
{
	const std::string bare = name.compare(0, 9, "dna_comp_") == 0 ? name.substr(9) : name;
	const auto found = std::find(std::begin(kStatNames), std::end(kStatNames), bare);
	return found != std::end(kStatNames) ? static_cast<int>(found - std::begin(kStatNames)) : -1;
}

const char* DnaResistName(int resist)
{
	return resist >= 0 && resist < kDnaResists ? kResists[resist].armor : "";
}

const char* DnaQualityName(int quality)
{
	return kQualityNames[std::min(std::max(quality, 0), kDnaQualities - 1)];
}

std::string PackedDna(const Dna& dna)
{
	std::string text = std::to_string(dna.quality);
	int specials = 0;
	for (int i = 0; i < kDnaResists; ++i)
	{
		specials |= dna.special[i] ? 1 << i : 0;
	}
	text += " " + std::to_string(specials);
	for (double stat : dna.stats)
	{
		text += " " + whole(stat);
	}
	return text;
}

bool UnpackDna(const std::string& text, Dna* dna)
{
	std::istringstream in(text);
	int quality = 0, specials = 0;
	double stats[kDnaStats];
	in >> quality >> specials;
	for (double& stat : stats)
	{
		in >> stat;
	}
	if (in.fail())
	{
		return false;
	}
	dna->quality = std::min(std::max(quality, 0), kDnaQualities - 1);
	for (int i = 0; i < kDnaResists; ++i)
	{
		dna->special[i] = (specials >> i & 1) != 0;
	}
	for (int i = 0; i < kDnaStats; ++i)
	{
		dna->stats[i] = within(stats[i], 1, 1000);
	}
	return true;
}

DnaLines LinesOf(const Dna& dna)
{
	DnaLines lines;
	if (!dna.source.empty())
	{
		lines.push_back({"dna_comp_source", "@mob/creature_names:" + dna.source});
	}
	lines.push_back({"dna_comp_quality", DnaQualityName(dna.quality)});
	for (int i = 0; i < kDnaStats; ++i)
	{
		lines.push_back({std::string("dna_comp_") + kStatNames[i], whole(dna.stats[i])});
	}
	lines.push_back({"dna_comp_armor_rating", dna.armored ? "Light" : "None"});
	for (int i = 0; i < kDnaResists; ++i)
	{
		lines.push_back({std::string("dna_comp_armor_") + kResists[i].dna, dna.resists[i] < 0 ? kVulnerable : std::to_string(dna.resists[i])});
	}
	lines.push_back({"dna_comp_armor_saber", kVulnerable});
	lines.push_back({"spec_atk_1", dna.attacks[0].empty() ? "---" : dna.attacks[0]});
	lines.push_back({"spec_atk_2", dna.attacks[1].empty() ? "---" : dna.attacks[1]});
	lines.push_back({"dna_comp_ranged_attack", dna.ranged ? "Yes" : "No"});
	return lines;
}

bool DnaOf(const std::map<std::string, std::string>& lines, Dna* dna)
{
	const auto text = [&lines](const std::string& name) {
		const auto line = lines.find(name);
		return line != lines.end() ? line->second : std::string();
	};
	for (int i = 0; i < kDnaStats; ++i)
	{
		const std::string value = text(std::string("dna_comp_") + kStatNames[i]);
		if (value.empty())
		{
			return false;
		}
		dna->stats[i] = within(atof(value.c_str()), 1, 1000);
	}
	const std::string quality = text("dna_comp_quality");
	dna->quality = DnaQuality_VeryLow;
	for (int i = 0; i < kDnaQualities; ++i)
	{
		dna->quality = quality == kQualityNames[i] ? i : dna->quality;
	}
	dna->armored = text("dna_comp_armor_rating") == "Light";
	const int specials = atoi(text("dna_special").c_str());
	for (int i = 0; i < kDnaResists; ++i)
	{
		const std::string value = text(std::string("dna_comp_armor_") + kResists[i].dna);
		dna->resists[i] = value == kVulnerable ? kVulnerableCounts : static_cast<int>(within(atof(value.c_str()), 0, 100));
		dna->special[i] = (specials >> i & 1) != 0;
	}
	for (int i = 0; i < 2; ++i)
	{
		const std::string attack = text(i ? "spec_atk_2" : "spec_atk_1");
		dna->attacks[i] = attack == "---" ? "" : attack;
	}
	dna->ranged = text("dna_comp_ranged_attack") == "Yes";
	return true;
}

//=============================================================================
//
// Sampling.

int DnaHighestLevel(const DnaSettings& rules, int skill)
{
	return static_cast<int>(rules["sample_level"] + rules["sample_level_skill"] * skill + 1e-6);
}

double DnaSampleChance(const DnaSettings& rules, int skill, int level)
{
	const int highest = DnaHighestLevel(rules, skill);
	if (skill <= 0 || level > highest)
	{
		return 0;
	}
	const double least = rules["sample_least"], most = rules["sample_most"];
	return within(least + (most - least) * (1 - std::pow(static_cast<double>(level) / highest, rules["sample_curve"])), least, most);
}

double DnaDeathChance(const DnaSettings& rules, int skill, int before)
{
	static const Point kOdds[] = {{15, 50}, {30, 33}, {45, 25}, {60, 20}, {75, 17}, {100, 10}};
	return within(bySkill(kOdds, sizeof(kOdds) / sizeof(kOdds[0]), skill) + rules["death_again"] * before, 0, 95);
}

double DnaAngerChance(const DnaSettings& rules, int skill, int before)
{
	return within(rules["anger"] - rules["anger_skill"] * skill + rules["anger_again"] * before, 0, 95);
}

int RollDnaQuality(int skill, const DnaDice& dice)
{
	static const struct { int skill, lowest; } kSteps[] = {
		{100, DnaQuality_AboveAverage}, {75, DnaQuality_Average}, {60, DnaQuality_BelowAverage}, {45, DnaQuality_Low}, {0, DnaQuality_VeryLow}
	};
	int lowest = 0;
	for (const auto& step : kSteps)
	{
		if (skill >= step.skill)
		{
			lowest = step.lowest;
			break;
		}
	}
	return lowest + std::min(2, static_cast<int>(dice() * 3));
}

Dna DnaSampleOf(const DnaSettings& rules, const Dna& creature, int quality, const DnaDice& dice)
{
	Dna sample = creature;
	sample.quality = std::min(std::max(quality, 0), kDnaQualities - 1);
	const double more = rules["quality_" + std::to_string(sample.quality)], spread = rules["quality_spread"], body = rules["body_spread"] / 100;
	for (int i = 0; i < kDnaStats; ++i)
	{
		const bool isBody = i == Dna_Hardiness || i == Dna_Dexterity || i == Dna_Intellect;
		const double own = creature.stats[i] * (isBody ? 1 + (dice() * 2 - 1) * body : 1);
		sample.stats[i] = within(std::floor(own + more + (dice() * 2 - 1) * spread + 0.5), 1, 1000);
	}
	return sample;
}

//=============================================================================
//
// Templates.

DnaTemplate CombineDna(const DnaSettings& rules, const Dna (&samples)[kDnaSlots], double goodness, const DnaDice& dice)
{
	DnaTemplate made;
	const double part = (rules["template_least"] + (rules["template_most"] - rules["template_least"]) * within(goodness, 0, 1)) / 100;
	for (int stat = 0; stat < kDnaStats; ++stat)
	{
		for (int slot = 0; slot < kDnaSlots; ++slot)
		{
			made.most[stat] += samples[slot].stats[stat] * kWeights[stat / 2][slot];
		}
		made.most[stat] = within(std::floor(made.most[stat] + 0.5), 1, 1000);
		made.now.stats[stat] = within(std::floor(made.most[stat] * part + 0.5), 1, made.most[stat]);
	}

	// "Special resists always override effective resist, making the effective resist act as a 0", "vulnerable acts as a -99 special resist"
	for (int i = 0; i < kDnaResists; ++i)
	{
		bool special = false;
		for (const Dna& sample : samples)
		{
			special = special || sample.special[i] || sample.resists[i] < 0;
		}
		double sum = 0;
		for (int slot = 0; slot < kDnaSlots; ++slot)
		{
			const Dna& sample = samples[slot];
			const bool counts = !special || sample.special[i] || sample.resists[i] < 0;
			sum += counts ? kWeights[0][slot] * (sample.resists[i] < 0 ? kVulnerableCounts : sample.resists[i]) : 0;
		}
		made.full[i] = sum < -1e-6 ? kVulnerableCounts : static_cast<int>(std::min(sum + 1e-6, kResists[i].most));
		made.now.special[i] = special && sum > 0;
	}

	int qualities = 0;
	for (const Dna& sample : samples)
	{
		qualities += sample.quality;
	}
	made.now.quality = qualities / kDnaSlots;

	// "Special 1 comes from aggression and special 2 from psychology", "do not have to", "slots lacking specials seem to shift the specials off
	// to other slots", "multiple copies of an attack seem to cause a preference for it", "both specials from the Aggression slot every time"
	// where that creature has two (players' guides, 2004 and 2005). So: the first attack is that of the aggression sample, the second its other
	// one, or that of the psychology sample if it has only one. What doesn't come through, by the sample's quality, leaves its place to the next.
	const auto passesOn = [&](const Dna& sample) { return dice() * 100 < rules["attack_" + std::to_string(sample.quality)]; };
	static const int kOrder[kDnaSlots] = {4, 3, 2, 1, 0};
	const auto inherit = [&](const std::string& other) {
		for (int slot : kOrder)
		{
			for (const std::string& attack : samples[slot].attacks)
			{
				if (!attack.empty() && attack != other && passesOn(samples[slot]))
				{
					return attack;
				}
			}
		}
		return std::string();
	};
	const std::string first = inherit(""), second = inherit(first);
	// "Invalid specials seem to express themselves as empty specials."
	made.now.attacks[0] = IsDnaAttack(first) ? first : "";
	made.now.attacks[1] = IsDnaAttack(second) ? second : "";
	// "I have reliably gotten ranged attack to come through when the only ranged DNA sample was in the mental slot and was of very high
	// quality", "several people have managed the same using the psychology slot".
	made.now.ranged = (samples[2].ranged && passesOn(samples[2])) || (samples[3].ranged && passesOn(samples[3]) && dice() < 0.5);
	settleDna(made);
	return made;
}

void ExperimentOnDna(DnaTemplate& made, int slot, int points, const double (&gains)[2])
{
	if (slot < 0 || slot >= kDnaSlots || points <= 0)
	{
		return;
	}
	// "Hardiness increase = F / (F + H) x 140", "Fortitude increase = H / (F + H) x 140" for each point and a great success.
	for (int point = 0; point < points; ++point)
	{
		double& a = made.now.stats[slot * 2];
		double& b = made.now.stats[slot * 2 + 1];
		const double first = b / (a + b) * 2000 * gains[0], second = a / (a + b) * 2000 * gains[1];
		a = within(a + first, 1, made.most[slot * 2]);
		b = within(b + second, 1, made.most[slot * 2 + 1]);
	}
	for (int i = 0; i < 2; ++i)
	{
		double& stat = made.now.stats[slot * 2 + i];
		stat = std::floor(stat + 0.5);
	}
	settleDna(made);
}

//=============================================================================
//
// Creatures.

double DnaPool(double stat) { return valueAt(kPools, stat); }
double DnaOfPool(double pool) { return within(statAt(kPools, pool), 1, 1000); }
double DnaDamage(double power) { return valueAt(kDamages, power); }
double DnaOfDamage(double damage) { return within(statAt(kDamages, damage), 1, 1000); }

DnaCreature CreatureOf(const DnaSettings& rules, const Dna& made, int leastLevel, bool canShoot, double luck)
{
	DnaCreature creature;
	creature.dna = made;
	creature.dna.ranged = made.ranged && canShoot;
	const int pools[] = {Dna_Hardiness, Dna_Dexterity, Dna_Intellect};
	for (int i = 0; i < 3; ++i)
	{
		creature.pools[i] = std::max(1, static_cast<int>(DnaPool(made.stats[pools[i]]) * luck + 0.5));
	}
	creature.minDamage = std::max(5, static_cast<int>(DnaDamage(made.stats[Dna_Power]) * luck / 5 + 0.5) * 5);
	creature.maxDamage = creature.minDamage + 10;
	creature.seconds = 2.5 - std::ceil(made.stats[Dna_Courage] / 10) / 100;
	creature.toHit = std::floor((0.19 + made.stats[Dna_Cleverness] / 1500) * 100 + 0.5) / 100;
	creature.level = std::max(leastLevel, DnaLevel(rules, creature));
	// The level is that of the clones there were then; how strong they are goes by the creatures of the same level here. What a clone is
	// made of moves that up and down and from one pool to another, but no further than `clone_most`.
	const DnaSettings::Level here = rules.at(creature.level);
	const double most = rules["clone_most"] / 100;
	double poolPart = here.pools / 100 * rules["clone_pools"] / 100, damagePart = here.damage / 100 * rules["clone_damage"] / 100;
	const double average = (creature.pools[0] + creature.pools[1] + creature.pools[2]) / 3.0;
	if (most > 0 && here.pool > 0 && average * poolPart > here.pool * most)
	{
		poolPart = here.pool * most / average;
	}
	if (most > 0 && here.hit > 0 && creature.minDamage * damagePart > here.hit * most)
	{
		damagePart = here.hit * most / creature.minDamage;
	}
	for (int& pool : creature.pools)
	{
		pool = std::max(1, static_cast<int>(pool * poolPart + 0.5));
	}
	creature.minDamage = std::max(5, static_cast<int>(creature.minDamage * damagePart / 5 + 0.5) * 5);
	creature.maxDamage = creature.minDamage + 10;
	return creature;
}

// "Creature level is now fully dependent on final creature stats" (update notes of 16 December 2003). How, nobody found out: these are the
// weights with which the clones that players described come out nearest to the levels they had (docs/BIO_ENGINEER.md).
int DnaLevel(const DnaSettings& rules, const DnaCreature& creature)
{
	const double pool = (creature.pools[0] + creature.pools[1] + creature.pools[2]) / 3000.0;
	const double damage = (creature.minDamage + creature.maxDamage) / 200.0;
	double level = rules["level_base"] + rules["level_pool"] * pool + rules["level_damage"] * damage + rules["level_tohit"] * creature.toHit
		+ (creature.dna.armored ? rules["level_armor"] : 0);
	for (int i = 0; i < kDnaResists; ++i)
	{
		level += creature.dna.resists[i] < 0 ? -rules["level_vulnerable"] : rules[i < 2 ? "level_resist_main" : "level_resist"] * creature.dna.resists[i] / 100;
	}
	return static_cast<int>(within(std::floor(level + 0.5), 1, 100));
}

//=============================================================================
//
// Components.

bool MakesDnaTemplate(const std::string& schematic) { return schematic.find("bio_engineer/dna_template/") != std::string::npos; }
bool MakesClone(const std::string& schematic) { return schematic.find("bio_engineer/creature/") != std::string::npos; }

bool IsDnaAttack(const std::string& attack)
{
	static const char* const kAttacks[] = {
		"Blinding Strike", "Dizzy Strike", "Stunning Strike", "Intimidation", "Crippling Strike", "Knockdown",
		"Mild Poison", "Medium Poison", "Strong Poison", "Mild Disease", "Medium Disease", "Strong Disease"
	};
	return std::find(std::begin(kAttacks), std::end(kAttacks), attack) != std::end(kAttacks);
}

bool BioPartFits(const std::string& slot, const std::string& model)
{
	static const struct { const char* slot; const char* model; } kSlots[] = {
		{"component/base/shared_base_dna_sample.iff", "component/dna/shared_dna_sample_"},
		{"component/dna/shared_dna_template_", "component/dna/shared_dna_template_generic.iff"},
		{"component/bio/shared_base_bio_component_clothing_casual.iff", "component/bio/shared_bio_component_clothing_casual_"},
		{"component/bio/shared_base_bio_component_clothing_field.iff", "component/bio/shared_bio_component_clothing_field_"},
		{"component/bio/shared_bio_component_food_light.iff", "component/bio/shared_bio_component_food_light_"},
		{"component/bio/shared_bio_component_food_medium.iff", "component/bio/shared_bio_component_food_medium_"},
		{"component/bio/shared_bio_component_food_heavy.iff", "component/bio/shared_bio_component_food_heavy_"},
	};
	for (const auto& each : kSlots)
	{
		if (slot.find(each.slot) != std::string::npos)
		{
			return model.find(each.model) != std::string::npos;
		}
	}
	return true;
}

namespace {

struct Tissue
{
	const char*	model;		// a part of its name
	const char*	value;		// what the schematic works on
	const char*	mod;
	const char*	line;		// after "bio_comp_"
};
// Which value is which skill is in the client's schematics (mod_idx_one ...).
const Tissue kTissues[] = {
	{"clothing_casual_entertainer", "mod_val_one", "healing_dance_wound", "healing_dance_wound"},
	{"clothing_casual_entertainer", "mod_val_two", "healing_music_wound", "healing_music_wound"},
	{"clothing_casual_medic", "mod_val_one", "healing_injury_treatment", "healing_injury_treatment"},
	{"clothing_casual_medic", "mod_val_two", "healing_wound_treatment", "healing_wound_treatment"},
	{"clothing_casual_taming", "mod_val_one", "tame_non_aggro", "tame_non_aggro"},
	{"clothing_casual_taming", "mod_val_two", "tame_aggro", "tame_aggro"},
	{"clothing_field_bleeding", "mod_val_four", "resistance_bleeding", "combat_bleeding_defense"},
	{"clothing_field_camo", "mod_val_four", "camouflage", "camouflage"},
	{"clothing_field_camo", "mod_val_five", "mask_scent", "mask_scent"},
	{"clothing_field_cover", "mod_val_four", "take_cover", "take_cover"},
	{"clothing_field_defense", "mod_val_four", "stun_defense", "stun_defense"},
	{"clothing_field_defense", "mod_val_five", "melee_defense", "melee_defense"},
	{"clothing_field_intimidate", "mod_val_four", "intimidate", "intimidate"},
	{"clothing_field_intimidate", "mod_val_five", "warcry", "warcry"},
};

}

TissueMods ModsOfTissue(const std::string& model)
{
	TissueMods mods;
	for (const Tissue& tissue : kTissues)
	{
		if (model.find(tissue.model) != std::string::npos)
		{
			mods.push_back({tissue.value, tissue.mod});
		}
	}
	return mods;
}

std::string TissueLine(const std::string& mod)
{
	for (const Tissue& tissue : kTissues)
	{
		if (mod == tissue.mod)
		{
			return std::string("bio_comp_") + tissue.line;
		}
	}
	return "";
}

std::string ModOfTissueLine(const std::string& line)
{
	for (const Tissue& tissue : kTissues)
	{
		if (line == std::string("bio_comp_") + tissue.line)
		{
			return tissue.mod;
		}
	}
	return "";
}

}
