/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#ifndef SRC_COMMON_BOUNTY_RULES_H_
#define SRC_COMMON_BOUNTY_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

#include "Common/PetRules.h"

// What bounty hunters are offered, how well their droids find somebody, and where he is meanwhile (docs/BOUNTY_HUNTER.md). The numbers are those of
// the tables bounty_settings and bounty_levels.

namespace common {

typedef PetSettings BountySettings;

// A row of bounty_levels: what is offered to a hunter with so many boxes of Investigation (5: a master).
struct BountyLevel
{
	int		boxes = 0;
	int		tier = 1;			// whose informants help him, and the client's texts: 1 easy, 2 medium, 3 hard
	bool	offWorld = false;	// the mark can be on any planet
	bool	moves = false;		// and doesn't stay where it is
	int		levelLeast = 1;
	int		levelMost = 1;
	int		payLeast = 0;
	int		payMost = 0;
};

// The one for him: the highest that he has the boxes for. NULL: the table is empty.
inline const BountyLevel* BountyLevelFor(const std::vector<BountyLevel>& levels, int boxes)
{
	const BountyLevel* best = NULL;
	for (const BountyLevel& level : levels)
	{
		if (level.boxes <= boxes && (!best || level.boxes > best->boxes))
		{
			best = &level;
		}
	}
	return best;
}

// How dangerous he is with the weapon in his hand and with his pets: "Your weapon and skills are the only determining factor for mission payout";
// with nothing in the hand they are the easiest (swganh wiki, Bounty Hunter 1 and 8 (Source)). combatLevel: 5 to 25, the client's. 0 to 1.
inline double HunterStrength(int combatLevel, int petLevels)
{
	return std::min(std::max((combatLevel + petLevels - 5) / 20.0, 0.0), 1.0);
}

struct BountyOffer
{
	int		level = 0;
	int		pay = 0;
};

// a, b: chance, 0 to 1. Nobody is offered more than the most of his row ("8k max payout").
inline BountyOffer OfferBounty(const BountyLevel& row, const BountySettings& rules, double strength, double a, double b)
{
	const double spread = rules["offer_spread"] / 100.0;
	const double part = std::min(std::max(strength + (a * 2 - 1) * spread, 0.0), 1.0);
	BountyOffer offer;
	offer.level = static_cast<int>(row.levelLeast + (row.levelMost - row.levelLeast) * part + 0.5);
	const double pay = row.payLeast + (row.payMost - row.payLeast) * part;
	offer.pay = std::min(static_cast<int>(pay * (1 + (b * 2 - 1) * rules["pay_spread"] / 100.0)), row.payMost);
	return offer;
}

inline int BountyExperience(const BountySettings& rules, int pay)
{
	return std::max(static_cast<int>(pay * rules["experience"] / 100.0), 1);
}

// Between the wiki's times for four values of a skill mod, and on as between the last two; b: chance, 0 to 1.
inline double DroidSeconds(const double (&at)[4], const double (&seconds)[4], double skill, double least, double spread, double b)
{
	int i = 0;
	while (i < 2 && skill > at[i + 1])
	{
		++i;
	}
	const double part = at[i + 1] > at[i] ? (skill - at[i]) / (at[i + 1] - at[i]) : 1;
	const double time = seconds[i] + (seconds[i + 1] - seconds[i]) * std::max(part, i ? part : 0.0);
	return std::max(time * (1 + (b * 2 - 1) * spread / 100.0), least);
}

// Until a droid that searches reports for the first time. skill: droid_find_speed, 10 with the first box.
inline double FindSeconds(const BountySettings& rules, int skill, double b)
{
	return DroidSeconds({ 10, 50, 80, 90 }, { rules["find_10"], rules["find_50"], rules["find_80"], rules["find_90"] }, skill, rules["find_least"], rules["time_spread"], b);
}

// Between the reports of one that goes on. skill: droid_track_speed, 40 with the third box.
inline double TrackSeconds(const BountySettings& rules, int skill, double b)
{
	return DroidSeconds({ 0, 40, 70, 80 }, { rules["track_40"], rules["track_40"], rules["track_70"], rules["track_80"] }, skill, rules["track_least"], rules["time_spread"], b);
}

// Percent that something happens to the droid on the way: "100 x (1 - ((droid precision / 100) / 1.5))", never less than 5 or more than 95 (wiki,
// Using Arakyd Probe Droids). A well-made one gets through more often. skill: droid_find_chance; quality: 0 to 100.
inline double DroidLossChance(const BountySettings& rules, int skill, double quality)
{
	const double chance = 100 * (1 - skill / 100.0 / 1.5) * (1 - rules["quality_helps"] / 100.0 * std::min(std::max(quality, 0.0), 100.0) / 100.0);
	return std::min(std::max(chance, 5.0), 95.0);
}

// How many more reports one that goes on can make. skill: droid_tracks.
inline int DroidTracks(const BountySettings& rules, int skill)
{
	return std::min(std::max(skill, 0), static_cast<int>(rules["tracks_most"]));
}

// How far from where it is reported the mark can stand once it hides: "Spawn diameter = 550 - (500 x (tracking droid effectiveness / 100))".
// skill: droid_track_chance.
inline double HidingRadius(const BountySettings& rules, int skill)
{
	return std::max(rules["hide_most"] - (rules["hide_most"] - rules["hide_least"]) * skill / 100.0, rules["hide_least"]) / 2;
}

// The way of a mark. ---------------------------------------------------------------------------------------------------------
//
// All of it is a function of the time (seconds since 1970), so that every zone knows where it is without anybody walking there, and it goes on while
// the hunter is on the way: it stays where it was found, is 2 km away at once after some minutes, and goes on straight to a town.

struct MarkWay
{
	double	fromX = 0, fromZ = 0;
	int64_t	leaves = 0;			// 0: it stays, or nobody has found it yet
	double	turnX = 0, turnZ = 0;	// where it is then
	double	goalX = 0, goalZ = 0;
	int64_t	gone = 0;			// from then on it is on another planet; 0: never
};

struct MarkPlace
{
	double	x = 0, z = 0;
	bool	there = false;		// where it wanted to go
	bool	gone = false;
};

inline double WalkSeconds(const MarkWay& way, double metresPerMinute)
{
	return metresPerMinute > 0 ? std::hypot(way.goalX - way.turnX, way.goalZ - way.turnZ) / metresPerMinute * 60 : 0;
}

inline MarkPlace MarkAt(const MarkWay& way, double metresPerMinute, int64_t now)
{
	MarkPlace place;
	place.gone = way.gone && now >= way.gone;
	if (!way.leaves || now < way.leaves)
	{
		place.x = way.fromX;
		place.z = way.fromZ;
		return place;
	}
	const double all = WalkSeconds(way, metresPerMinute);
	const double part = all > 0 ? std::min((now - way.leaves) / all, 1.0) : 1.0;
	place.x = way.turnX + (way.goalX - way.turnX) * part;
	place.z = way.turnZ + (way.goalZ - way.turnZ) * part;
	place.there = part >= 1.0;
	return place;
}

// A name for a mark, as "Edo Ikelv" or "Ehipou Rored". dice: any numbers, eight of them.
inline std::string MarkName(const uint32_t (&dice)[8])
{
	static const char* const kFirst[] = { "Ed", "Yk", "Ka", "Op", "Ra", "Vel", "Tor", "Mi", "Sha", "Dre", "Jo", "Lun", "Bri", "Gor", "Ni", "Ash", "Ulo", "Zev", "Hel", "Ces" };
	static const char* const kMiddle[] = { "a", "i", "o", "e", "ari", "en", "ou", "ivi", "ael", "uno" };
	static const char* const kEnd[] = { "", "n", "r", "s", "k", "la", "vir", "m", "th", "ra" };
	static const char* const kLast[] = { "Ik", "Lak", "Ror", "Van", "Eth", "Mer", "Dal", "Tik", "Os", "Kre", "Bel", "Hur", "Quel", "Sarn", "Wex", "Pol", "Fen", "Jax", "Nor", "Yul" };
	static const char* const kLastEnd[] = { "elv", "id", "ed", "ik", "iakive", "an", "oss", "ar", "une", "o", "in", "eth", "orr", "a", "isk", "us" };
	const auto pick = [&dice] (int die, const auto& list) { return std::string(list[dice[die] % (sizeof(list) / sizeof(list[0]))]); };
	return pick(0, kFirst) + pick(1, kMiddle) + pick(2, kEnd) + " " + pick(3, kLast) + (dice[5] % 4 ? "" : pick(6, kMiddle) + "'") + pick(4, kLastEnd);
}

}  // namespace common

#endif  // SRC_COMMON_BOUNTY_RULES_H_
