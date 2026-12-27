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

#include "Common/DroidRules.h"

#include <algorithm>
#include <cctype>
#include <cmath>

namespace common {

namespace {

const char* const kComponents = "object/tangible/component/droid/shared_";

struct Kind
{
	const char*	begins;		// of the template's name
	const char*	gives;
	const char*	values[3];	// what it was crafted with, whichever is there; none: 1
};

// From the client's templates and names (craft_droid_ingredients_n), and the values the
// schematics work on. Two of the modules have a line there that others of their kind do not have.
const Kind kKinds[] = {
	{"data_storage_module_",	"data_module_rating",		{"data_module"}},
	{"item_storage_module_",	"storage_module_rating",	{"storage_module", "storage_module_rating"}},
	{"medic_module_",			"medpower",					{"medical_module"}},
	{"armor_module_",			"armor_module",				{"armor_module"}},
	{"struct_maint_module_",	"struct_module_rating",		{"struct_module", "structure_maintenance_mod", "storage_module_rating"}},
	{"combat_module",			"combat_rating",			{"combat_module_rating"}},
	{"repair_module",			"is_repair_droid",			{}},
	{"auto_repair_module",		"auto_repair_power",		{"auto_repair_power"}},
	{"harvest_module",			"harvest_power",			{"harvest_power"}},
	{"trap_module",				"trap_bonus",				{"trap_bonus"}},
	{"detonation_module",		"bomb_level",				{"bomb_level"}},
	{"merchant_barker",			"merchant_barker",			{}},
	{"playback_module",			"playback_modules",			{}},
	{"performer_effects_aa",	"droid_effect_doves",		{}},
	{"performer_effects_a.",	"droid_effect_foam",		{}},
	{"performer_effects_b",		"droid_effect_electric_fog",	{}},
	{"performer_effects_c",		"droid_effect_confetti",	{}},
	{"performer_effects_d",		"droid_effect_mind_bloom",	{}},
	{"performer_effects_e",		"droid_effect_jawa_dance",	{}},
	{"crafting_module_weapon",	"crafting_station_weapon",	{}},
	{"crafting_module_food",	"crafting_station_food",	{}},
	{"crafting_module_clothing",	"crafting_station_clothing",	{}},
	{"crafting_module_structure",	"crafting_station_structure",	{}},
	{"crafting_module_space",	"crafting_station_space",	{}},
};

const char* const kChips[] = {"geek", "prissy", "sarcastic", "slang", "stupid", "worshipful"};

const double kMostCombat = 600.0;

std::string shortName(const std::string& model)
{
	const std::string start(kComponents);
	return model.compare(0, start.size(), start) == 0 ? model.substr(start.size()) : "";
}

bool begins(const std::string& text, const std::string& with)
{
	return text.compare(0, with.size(), with) == 0;
}

// What doesn't add up: one is as good as two.
bool onlyBest(const std::string& name)
{
	return name == "struct_module_rating" || name == "ai_diction" || name == "merchant_barker" || name == "is_repair_droid"
		|| begins(name, "crafting_station_") || begins(name, "droid_effect_");
}

bool isPart(const std::string& name)
{
	if (name == "ai_diction" || name == "stimpack_capacity" || name == "stimpack_speed")
	{
		return true;
	}
	for (const Kind& kind : kKinds)
	{
		if (name == kind.gives)
		{
			return true;
		}
	}
	return false;
}

bool isWord(const std::string& text)
{
	return !text.empty() && std::all_of(text.begin(), text.end(), [] (unsigned char c) { return std::isalpha(c) != 0; });
}

std::string trimmed(const std::string& text)
{
	const size_t from = text.find_first_not_of(' ');
	return from == std::string::npos ? "" : text.substr(from, text.find_last_not_of(' ') - from + 1);
}

}

//=============================================================================

DroidParts DroidPartOf(const std::string& model, const std::map<std::string, double>& crafted)
{
	DroidParts parts;
	const std::string name = shortName(model);
	if (name.empty())
	{
		return parts;
	}
	// These hold what was put into them.
	if (begins(name, "socket_bank") || begins(name, "combat_socket_bank"))
	{
		for (const auto& line : crafted)
		{
			if (isPart(line.first) && line.second > 0.0)
			{
				parts[line.first] = line.second;
			}
		}
		return parts;
	}
	if (begins(name, "stimpack_dispensor"))
	{
		for (const char* line : {"stimpack_capacity", "stimpack_speed"})
		{
			const auto found = crafted.find(line);
			parts[line] = found != crafted.end() ? found->second : 1.0;
		}
		return parts;
	}
	for (size_t i = 0; i < sizeof(kChips) / sizeof(kChips[0]); ++i)
	{
		if (begins(name, std::string("personality_module_") + kChips[i]))
		{
			parts["ai_diction"] = static_cast<double>(i + 1);
			return parts;
		}
	}
	for (const Kind& kind : kKinds)
	{
		if (!begins(name, kind.begins))
		{
			continue;
		}
		double value = 1.0;
		for (const char* line : kind.values)
		{
			const auto found = line ? crafted.find(line) : crafted.end();
			if (found != crafted.end())
			{
				value = found->second;
				break;
			}
		}
		parts[kind.gives] = value;
		return parts;
	}
	return parts;
}

const std::vector<const char*>& DroidPartLines()
{
	static const std::vector<const char*> lines = [] {
		std::vector<const char*> all = {"ai_diction", "stimpack_capacity", "stimpack_speed"};
		for (const Kind& kind : kKinds)
		{
			all.push_back(kind.gives);
			for (const char* line : kind.values)
			{
				if (line)
				{
					all.push_back(line);
				}
			}
		}
		return all;
	}();
	return lines;
}

void AddDroidParts(DroidParts& to, const DroidParts& more)
{
	for (const auto& part : more)
	{
		double& value = to[part.first];
		value = onlyBest(part.first) ? std::max(value, part.second) : value + part.second;
		if (part.first == "combat_rating")
		{
			value = std::min(value, kMostCombat);
		}
	}
}

int DroidPart(const DroidParts& parts, const std::string& name)
{
	const auto found = parts.find(name);
	return found != parts.end() ? static_cast<int>(found->second + 0.001) : 0;
}

bool DroidPartFits(const std::string& slot, const std::string& model)
{
	const std::string asked = shortName(slot);
	const std::string name = shortName(model);
	const bool any = begins(asked, "droid_combat_service_module_base");
	if (any || begins(asked, "droid_service_module_base"))
	{
		if (name.empty() || begins(name, "armor_module") || begins(name, "personality_module")
			|| name.find("socket_bank") != std::string::npos || (!any && begins(name, "combat_module")))
		{
			return false;
		}
		return !DroidPartOf(model, {}).empty();
	}
	if (begins(asked, "defensive_module_base"))
	{
		return begins(name, "armor_module");
	}
	if (begins(asked, "personality_module_base"))
	{
		return begins(name, "personality_module");
	}
	if (!asked.empty())
	{
		return asked == name;
	}
	// the repair kits' parts: the advanced ones are made from the plain ones for the client
	if (begins(slot, "object/tangible/component/droid/repair/"))
	{
		const std::string plain = slot.substr(0, slot.rfind('.'));
		return model == slot || model == plain + "_advanced.iff"
			|| (plain.find("capacitor_low") != std::string::npos && model.find("/droid/repair/shared_capacitor_") != std::string::npos);
	}
	return true;
}

int DroidLevel(double rating)
{
	const int whole = static_cast<int>(rating + 0.001);
	return whole < 1 ? 0 : std::min(6, (whole + 1) / 2);
}

//=============================================================================

int DroidPool(int least, int most, double capability)
{
	capability = std::min(100.0, std::max(0.0, capability));
	return static_cast<int>(std::lround(least + (most - least) * capability / 100.0));
}

DroidFight DroidFighting(DroidCombat kind, int pool, int mostPool, double combatRating)
{
	DroidFight fight = {0, 0, 2.0, 0.0};
	if (kind == DroidCombat_None || mostPool <= 0)
	{
		return fight;
	}
	const bool fighter = kind == DroidCombat_Fighter;
	const double steps = 1.0 - (mostPool - pool) / (mostPool / 4.0);	// 1 at the most, 0 at three quarters
	fight.seconds = fighter ? 1.0 - steps / 4.0 : 2.0 - steps / 2.0;
	fight.toHit = 0.33 + 0.08 * steps;
	const double least = fighter ? 95.0 : kind == DroidCombat_Astromech ? 80.0 : 45.0;
	const double most = fighter ? 100.0 : kind == DroidCombat_Astromech ? 85.0 : 55.0;
	const double part = std::min(combatRating, kMostCombat) / kMostCombat;
	// Without a module there is a point of damage in it.
	fight.minDamage = combatRating >= 1.0 ? static_cast<int>(part * least + least) : 1;
	fight.maxDamage = combatRating >= 1.0 ? static_cast<int>(part * most + most) : 1;
	return fight;
}

int DroidChallenge(DroidCombat kind, int pool, double combatRating)
{
	return kind == DroidCombat_None ? 1 : std::max(1, pool / 250 + static_cast<int>(combatRating) / 100);
}

int DroidArmor(double rating)
{
	static const int percent[] = {0, 4, 8, 12, 15, 18, 20};
	return percent[DroidLevel(rating)];
}

//=============================================================================

double VitalityFactor(int vitality)
{
	return vitality >= 75 ? 1.0 : vitality >= 50 ? 0.75 : vitality >= 25 ? 0.5 : 0.25;
}

// Players' tests of the packs (swganh wiki, "Vitality Pack Testing") 62 of 63 agree with this.
int VitalityAfterPack(int vitality, int most, int strength)
{
	const int lost = std::max(0, most - vitality);
	const int each = strength >= 75 ? 15 : strength >= 50 ? 10 : 5;
	return lost ? std::max(1, most - std::max(1, lost / each)) : most;
}

//=============================================================================

int DroidStorage(double rating)
{
	static const int things[] = {0, 1, 2, 4, 6, 8, 10};
	return things[DroidLevel(rating)];
}

int DroidData(double rating)
{
	static const int units[] = {0, 20, 40, 70, 110, 125, 150};
	return units[DroidLevel(rating)];
}

double DroidMedical(double rating)
{
	static const double percent[] = {0, 0.55, 0.65, 0.75, 0.85, 1.0, 1.1};
	return percent[DroidLevel(rating)];
}

double DroidHarvestBonus(int rating, int skill)
{
	return rating <= 0 ? 0.0 : rating / (3.55 * (1.0 + std::max(0, skill) / 100.0)) / 100.0;
}

int StimpackWait(int speed)
{
	return std::max(1, 60 / std::max(1, speed));
}

int DroidTraps(double bonus)
{
	return bonus < 1.0 ? 0 : std::max(1, static_cast<int>(bonus / 2.0 + 0.001));
}

int DroidStructures(double rating)
{
	const int whole = static_cast<int>(rating + 0.001);
	return whole < 1 ? 0 : whole < 6 ? 2 : whole < 12 ? 6 : whole < 15 ? 9 : 10;
}

bool DroidLeavesPlanet(double rating)
{
	return rating >= 11.0;
}

int MaintenanceSeconds(bool otherPlanet, double metres)
{
	const double kNear = 432.0;
	return otherPlanet ? 6033 : metres > kNear ? 2900 : 900 + static_cast<int>(metres / 3.0);
}

//=============================================================================

DroidWords DefaultDroidWords(bool fights, bool repairs)
{
	DroidWords words = {{DroidCommand_Follow, "follow"}, {DroidCommand_Stay, "stay"}, {DroidCommand_Store, "release"}, {DroidCommand_Group, "group"}};
	if (fights)
	{
		words[DroidCommand_Attack] = "attack";
		words[DroidCommand_Guard] = "guard";
	}
	if (repairs)
	{
		words[DroidCommand_Repair] = "repair";
	}
	return words;
}

DroidCommand DroidCommandFor(const DroidWords& words, const std::string& name, const std::string& said)
{
	std::string rest = trimmed(said);
	std::string named = rest;
	const std::string who = NamedPet(named);
	if (!who.empty())
	{
		if (name.empty() || who != name)
		{
			return DroidCommand_None;
		}
		rest = trimmed(named);
	}
	const bool called = !name.empty() && begins(rest, name + " ");
	for (const auto& word : words)
	{
		if (!word.second.empty() && (rest == word.second || (called && trimmed(rest.substr(name.size())) == word.second)))
		{
			return static_cast<DroidCommand>(word.first);
		}
	}
	return DroidCommand_None;
}

std::string NamedPet(std::string& said)
{
	const std::string text = trimmed(said);
	const size_t end = text.find(')');
	if (text.empty() || text[0] != '(' || end == std::string::npos)
	{
		return "";
	}
	said = trimmed(text.substr(end + 1));
	return trimmed(text.substr(1, end - 1));
}

std::string DroidNameFrom(const std::vector<std::string>& lastTaught)
{
	if (lastTaught.size() < kDroidNameTimes)
	{
		return "";
	}
	std::string name;
	for (size_t i = lastTaught.size() - kDroidNameTimes; i < lastTaught.size(); ++i)
	{
		const size_t space = lastTaught[i].find(' ');
		const std::string first = space == std::string::npos ? "" : lastTaught[i].substr(0, space);
		if (!isWord(first) || (!name.empty() && first != name))
		{
			return "";
		}
		name = first;
	}
	return name;
}

}
