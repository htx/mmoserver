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

#ifndef ANH_COMMON_DNA_RULES_H
#define ANH_COMMON_DNA_RULES_H

#include <cstdint>
#include <functional>
#include <map>
#include <string>
#include <vector>

// What bio-engineers do with DNA: samples, the templates made of five of them, and the creatures made of those. The figures
// that need no zone; docs/BIO_ENGINEER.md has the sources.

namespace common {

// The table dna_settings.
class DnaSettings
{
public:
	void set(const std::string& name, double value) { values_[name] = value; }
	bool empty() const { return values_.empty(); }
	// 0: there is no such setting
	double operator[](const std::string& name) const
	{
		const auto value = values_.find(name);
		return value != values_.end() ? value->second : 0;
	}

	// The table dna_levels: how the clones of 2004 compare with the creatures here, by level. Evenly between two of them.
	struct Level
	{
		double	pools = 100;		// percent of what one had then that one has here
		double	damage = 100;
		double	pool = 0;			// what the creatures here have, on average; 0: not known
		double	hit = 0;			// their least damage
	};
	void setLevel(int level, const Level& figures) { levels_[level] = figures; }
	Level at(int level) const;

private:
	std::map<std::string, double> values_;
	std::map<int, Level> levels_;
};

// From 0 up to, but not including, 1.
typedef std::function<double()> DnaDice;

// The ten of a sample and of a template, 1 to 1000. Two after the other belong to the same slot, and are worked on together.
enum DnaStat
{
	Dna_Hardiness, Dna_Fortitude,		// physique
	Dna_Dexterity, Dna_Endurance,		// prowess
	Dna_Intellect, Dna_Cleverness,		// mental
	Dna_Dependability, Dna_Courage,		// psychology
	Dna_Fierceness, Dna_Power,			// aggression
	kDnaStats
};
const int kDnaSlots = 5;

// The client's names (obj_attr_n): "hardiness" while it is made, "dna_comp_hardiness" on the finished thing.
const char*	DnaStatName(int stat);
// -1: it is none.
int			DnaStatOf(const std::string& name);

enum { kDnaResists = 8 };
// "kinetic", "energy", "blast", "stun", "elemental_heat" ... as the lines of armour have them.
const char*	DnaResistName(int resist);

enum DnaQuality
{
	DnaQuality_VeryLow, DnaQuality_Low, DnaQuality_BelowAverage, DnaQuality_Average, DnaQuality_AboveAverage, DnaQuality_High, DnaQuality_VeryHigh,
	kDnaQualities
};
const char*	DnaQualityName(int quality);		// "Very Low"

// A creature's own, a sample of it, or what is made of five.
struct Dna
{
	double		stats[kDnaStats] = {};
	int			resists[kDnaResists] = {};		// percent; below 0: vulnerable
	bool		special[kDnaResists] = {};		// a special protection: it goes over the others when they are put together
	bool		armored = false;				// light armour
	bool		ranged = false;
	std::string	attacks[2];						// spec_atk_1 and 2 as the creatures have them; empty: none
	int			quality = DnaQuality_VeryLow;
	std::string	source;							// a name of mob/creature_names
};

// The ten of them, the special protections and the quality in one line: what a creature's deed keeps of its template, unseen.
std::string	PackedDna(const Dna& dna);
bool		UnpackDna(const std::string& text, Dna* dna);

// What is written on the thing, in the order of the examine window, and back again. False: it is no DNA.
typedef std::vector<std::pair<std::string, std::string>> DnaLines;
DnaLines	LinesOf(const Dna& dna);
bool		DnaOf(const std::map<std::string, std::string>& lines, Dna* dna);

// Sampling. ----------------------------------------------------------------------------------------------------------------

// The highest level somebody can take a sample of. `skill`: dna_harvesting.
int			DnaHighestLevel(const DnaSettings& rules, int skill);
// Percent.
double		DnaSampleChance(const DnaSettings& rules, int skill, int level);
// `before`: how many samples have been taken of this one.
double		DnaDeathChance(const DnaSettings& rules, int skill, int before);
double		DnaAngerChance(const DnaSettings& rules, int skill, int before);
int			RollDnaQuality(int skill, const DnaDice& dice);
Dna			DnaSampleOf(const DnaSettings& rules, const Dna& creature, int quality, const DnaDice& dice);

// Templates. ---------------------------------------------------------------------------------------------------------------

struct DnaTemplate
{
	Dna		now;
	double	most[kDnaStats] = {};		// as far as experiments get
	int		full[kDnaResists] = {};		// what the resistances are then
};

// `goodness`: of the assembly, 0 to 1.
DnaTemplate	CombineDna(const DnaSettings& rules, const Dna (&samples)[kDnaSlots], double goodness, const DnaDice& dice);
// `gains`: for each of the two what the client calls the roll, 0.07 for a great success; negative for a failure.
void		ExperimentOnDna(DnaTemplate& made, int slot, int points, const double (&gains)[2]);

// Creatures. ---------------------------------------------------------------------------------------------------------------

struct DnaCreature
{
	int		pools[3] = {};			// health, action, mind
	int		minDamage = 0;
	int		maxDamage = 0;
	double	seconds = 2.5;			// between two attacks
	double	toHit = 0;				// 0.19 to 0.86
	int		level = 1;
	Dna		dna;					// resistances, armour, attacks
};

// What a template says about a creature. The other way round for one in the wild: "Rancor DNA will create Rancor-like
// creatures" (update notes of 16 December 2003).
double		DnaPool(double stat);
double		DnaOfPool(double pool);
double		DnaDamage(double power);
double		DnaOfDamage(double damage);

// `leastLevel`: of its kind. `canShoot`: whether its kind attacks from afar. `luck`: from the assembly, 1: as calculated.
DnaCreature	CreatureOf(const DnaSettings& rules, const Dna& made, int leastLevel, bool canShoot, double luck);
int			DnaLevel(const DnaSettings& rules, const DnaCreature& creature);

// Components. --------------------------------------------------------------------------------------------------------------

// What a draft schematic makes, by its own path.
bool		MakesDnaTemplate(const std::string& schematic);
bool		MakesClone(const std::string& schematic);
// One of the special attacks that a clone can have; the others get lost ("invalid specials express themselves as empty specials").
bool		IsDnaAttack(const std::string& attack);

// Whether something fits into one of the slots that are for the bio-engineers' things. True for all other slots.
bool		BioPartFits(const std::string& slot, const std::string& model);

// The skill mods in a tissue: what the schematic works on, and the mod's name, for the thing's model.
typedef std::vector<std::pair<std::string, std::string>> TissueMods;
TissueMods	ModsOfTissue(const std::string& model);
// The line a mod has on tissues and cloth ("bio_comp_mask_scent"), and the mod of such a line; empty: none.
std::string	TissueLine(const std::string& mod);
std::string	ModOfTissueLine(const std::string& line);

}

#endif
