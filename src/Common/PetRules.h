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

#ifndef ANH_COMMON_PET_RULES_H
#define ANH_COMMON_PET_RULES_H

#include "Common/DroidRules.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <string>

// Creature pets: the figures that need no zone (docs/PETS.md has the sources). Words, names and vitality are the same as
// the droids' (DroidRules.h).

namespace common {

// The table pet_settings.
class PetSettings
{
public:
	void set(const std::string& name, double value) { values_[name] = value; }
	bool empty() const { return values_.empty(); }
	// 0: there is no such setting
	double operator[](const char* name) const
	{
		const auto value = values_.find(name);
		return value != values_.end() ? value->second : 0;
	}

private:
	std::map<std::string, double> values_;
};

// Commands that droids don't have, or have something else for. The numbers are the client's (obj_attr_n, pet_command_<n>).
enum PetCommand
{
	PetCommand_Transfer = 10,
	PetCommand_Trick1 = 12,
	PetCommand_Trick2 = 13,
	PetCommand_Special1 = 18,
	PetCommand_Special2 = 19
};

// Growing. ------------------------------------------------------------------------------------------------------------------
//
// Cycles of twelve hours count from the taming. One during which the owner was logged in brings a tenth of the adult when
// it is over; the others bring nothing, and aren't made up for.

const int kPetGrownSteps = 9;		// from a tenth to all of it

struct PetCycles
{
	int attended = 1;		// how many he was logged in for: during the first he has tamed it
	int64_t last = 0;		// the number of the last of them

	static int64_t cycleAt(int64_t tamedAt, int64_t now, double hours)
	{
		const double seconds = std::max(1.0, hours * 3600.0);
		return now <= tamedAt ? 0 : static_cast<int64_t>(static_cast<double>(now - tamedAt) / seconds);
	}

	// He is logged in during this one. True: that is news.
	bool attend(int64_t cycle)
	{
		if (cycle <= last)
		{
			return false;
		}
		++attended;
		last = cycle;
		return true;
	}

	// How much it has grown, 0 to kPetGrownSteps: the cycle that isn't over doesn't count yet.
	int steps(int64_t cycle) const
	{
		return std::min(kPetGrownSteps, std::max(0, attended - (last >= cycle ? 1 : 0)));
	}
};

// A tenth of the adult's figure when it is tamed, and one more for each step.
inline double PetGrown(double adult, int steps)
{
	return adult * (std::min(std::max(steps, 0), kPetGrownSteps) + 1) / 10.0;
}

inline int PetLevel(int adult, int steps)
{
	return std::max(1, static_cast<int>(PetGrown(adult, steps) + 0.5));
}

inline double PetSize(double adult, double babySize, int steps)
{
	return adult * (babySize + (1.0 - babySize) * std::min(std::max(steps, 0), kPetGrownSteps) / kPetGrownSteps);
}

// What the "size" should be asked about: it fits a saddle now, and won't any more after the next step.
inline bool PetOutgrowsSaddle(double adult, double babySize, int steps, double least, double most)
{
	const double now = PetSize(adult, babySize, steps);
	return steps < kPetGrownSteps && now >= least && now <= most && PetSize(adult, babySize, steps + 1) > most;
}

// Taming and training. ------------------------------------------------------------------------------------------------------

// `skill`: taming wild or vicious creatures, whichever it is, and what the race brings.
inline double TameChance(const PetSettings& rules, bool aggressive, int skill, int adultLevel)
{
	const double chance = rules[aggressive ? "tame_aggressive" : "tame_peaceful"] + rules["tame_per_level"] * (skill - adultLevel);
	return std::min(std::max(chance, 0.0), rules["tame_most"]);
}

inline double TrainChance(const PetSettings& rules, bool aggressive, int skill, int adultLevel)
{
	return std::max(TameChance(rules, aggressive, skill, adultLevel), rules["train_least"]);
}

// What somebody can control. No creature handler: `handler` false, the rest is ignored.
struct PetKeeper
{
	bool	handler;
	int		level;			// tame_level
	int		peaceful;		// tame_non_aggro and tame_aggro, with the race's
	int		aggressive;
	int		called;			// keep_creature
	int		stored;			// stored_pets
};

inline int PetsStored(const PetSettings& rules, const PetKeeper& keeper)
{
	return static_cast<int>(rules["others_stored"]) + (keeper.handler ? keeper.stored : 0);
}

inline int PetsCalled(const PetKeeper& keeper)
{
	return keeper.handler ? std::max(1, keeper.called) : 1;
}

// Whether he can control one: "Creature handlers will not be able to 'call' pets that they would have no chance of taming".
// Everybody can have a small one that isn't vicious.
inline bool CanControl(const PetSettings& rules, const PetKeeper& keeper, bool aggressive, int level, int adultLevel)
{
	if (!aggressive && level <= rules["others_level"])
	{
		return true;
	}
	return keeper.handler && level <= keeper.level
		&& TameChance(rules, aggressive, aggressive ? keeper.aggressive : keeper.peaceful, adultLevel) >= rules["tame_least"];
}

// Whether he can tame it: only creature handlers do.
inline bool CanTame(const PetSettings& rules, const PetKeeper& keeper, bool aggressive, int level, int adultLevel)
{
	return keeper.handler && level <= keeper.level
		&& TameChance(rules, aggressive, aggressive ? keeper.aggressive : keeper.peaceful, adultLevel) >= rules["tame_least"];
}

// Experience. ---------------------------------------------------------------------------------------------------------------

// For taming one, for each command it learns, and for its name.
inline int PetTeachingExperience(int adultLevel)
{
	return static_cast<int>(100.0 + 2.2 * adultLevel + 0.5);
}

// For what a pet has helped to kill. `out`: how many he has with him.
inline int PetKillExperience(const PetSettings& rules, int level, int adultLevel, int targetLevel, int out)
{
	const int counts = std::max(level, adultLevel / 2);
	if (targetLevel * 2 <= counts)
	{
		return 1;
	}
	const double each = rules[counts < rules["kill_small_level"] ? "kill_experience_small" : "kill_experience"];
	return std::max(1, static_cast<int>(each * (targetLevel - counts + 10) / std::max(1, out) + 0.5));
}

}

#endif
