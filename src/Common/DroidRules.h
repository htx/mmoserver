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

#ifndef ANH_COMMON_DROID_RULES_H
#define ANH_COMMON_DROID_RULES_H

#include <map>
#include <string>
#include <vector>

// Players' droids: the figures and words that need no zone (docs/DROIDS.md has the sources).

namespace common {

//=============================================================================
//
// What is built into a droid, by the client's names of the lines (obj_attr_n).
// Several of a kind add up, with their decimals; what is shown and used is whole.

typedef std::map<std::string, double> DroidParts;

// What one part gives, by its client template and the values it was crafted with.
// Empty: not a part that gives anything (a chassis, a brain).
DroidParts	DroidPartOf(const std::string& model, const std::map<std::string, double>& crafted);
// All the lines DroidPartOf looks for, a component's and a cluster's.
const std::vector<const char*>&	DroidPartLines();
void		AddDroidParts(DroidParts& to, const DroidParts& more);
int			DroidPart(const DroidParts& parts, const std::string& name);

// Whether a component fits a slot of a droid schematic that asks for `slot`: the client's
// templates have bases for the kinds (any module, any but the combat module, armour, chips).
// True for all other slots, too: those are the client's business.
bool		DroidPartFits(const std::string& slot, const std::string& model);

// Which of the six levels a rating is, of the modules that come in levels; 0: none.
int			DroidLevel(double rating);

//=============================================================================
//
// Models. Health, action and mind are the same; a crafted droid has between a quarter and
// all of the most, by its capability level (0 to 50, advanced models 50 to 100).

enum DroidCombat
{
	DroidCombat_None = 0,		// takes no combat module and runs away
	DroidCombat_Fighter = 1,	// DZ-70 and probots: fight without a module, too
	DroidCombat_Astromech = 2,
	DroidCombat_Repair = 3		// LE repair droids
};

struct DroidFight
{
	int		minDamage;
	int		maxDamage;
	double	seconds;		// between two attacks
	double	toHit;
};

int			DroidPool(int least, int most, double capability);
DroidFight	DroidFighting(DroidCombat kind, int pool, int mostPool, double combatRating);
// The level others see it as: our own choice.
int			DroidChallenge(DroidCombat kind, int pool, double combatRating);
// Percent, against everything but lightsabers.
int			DroidArmor(double rating);

//=============================================================================
//
// Vitality.

const int kDroidDeathCosts = 2;

double		VitalityFactor(int vitality);
// The new most, which it has then, too. `strength`: the pack's.
int			VitalityAfterPack(int vitality, int most, int strength);

//=============================================================================
//
// Modules.

int			DroidStorage(double rating);		// things
int			DroidData(double rating);			// units of memory
double		DroidMedical(double rating);		// 1: as good as a hospital
double		DroidHarvestBonus(int rating, int skill);	// 0.25: a quarter more
int			StimpackWait(int speed);			// seconds
int			DroidTraps(double bonus);			// charges, of all modules
int			DroidStructures(double rating);		// how many it looks after
bool		DroidLeavesPlanet(double rating);
// Seconds for one structure; `metres`: from where the droid sets out.
int			MaintenanceSeconds(bool otherPlanet, double metres);

//=============================================================================
//
// Power, in percent of a full battery.

const double kDroidIdlePerMinute = 100.0 / 240.0;		// four hours
const double kDroidAutoRepairPerMinute = 100.0 / 240.0;	// two hours with it on
const double kDroidShowPerMinute = 0.4;					// each: effects, playback, barker
const double kDroidUseCosts = 0.5;						// a corpse, a trap, a stimpack, a repair: our own choice
const double kDroidChargeCosts = 10.0;					// a power droid can recharge ten others

//=============================================================================
//
// Commands. The numbers are the client's (obj_attr_n, pet_command_<n>).

enum DroidCommand
{
	DroidCommand_Follow = 0,
	DroidCommand_Stay = 1,
	DroidCommand_Guard = 2,
	DroidCommand_Friend = 3,
	DroidCommand_Attack = 4,
	DroidCommand_Patrol = 5,
	DroidCommand_GetPatrol = 6,
	DroidCommand_ClearPatrol = 7,
	DroidCommand_Wedge = 8,
	DroidCommand_Column = 9,
	DroidCommand_Store = 11,
	DroidCommand_Recharge = 12,		// trick one
	DroidCommand_Repair = 13,		// trick two
	DroidCommand_Group = 16,
	DroidCommand_FollowOther = 17,
	DroidCommand_Ranged = 20,
	DroidCommand_Harvest = 21,
	DroidCommand_Trap = 22,
	DroidCommand_None = -1
};

typedef std::map<int, std::string> DroidWords;

const size_t kLongestDroidWord = 30;
const size_t kShortestDroidWord = 2;

// Follow, stay, group and store; attack and guard for who can fight; trick two for
// who repairs by itself.
DroidWords	DefaultDroidWords(bool fights, bool repairs);
// What is meant by it: the words as they were taught, also with the droid's name before
// them, with or without brackets. Capitals count.
DroidCommand	DroidCommandFor(const DroidWords& words, const std::string& name, const std::string& said);
// "(Fluffy) attack": the name in brackets, which leaves the rest in `said`. Empty: none.
std::string	NamedPet(std::string& said);

// The last commands it was taught, four in a row that begin with the same word: its name.
// Letters only. Empty: not yet.
const size_t kDroidNameTimes = 4;
std::string	DroidNameFrom(const std::vector<std::string>& lastTaught);

}

#endif
