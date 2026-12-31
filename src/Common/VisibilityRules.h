/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#ifndef SRC_COMMON_VISIBILITY_RULES_H_
#define SRC_COMMON_VISIBILITY_RULES_H_

#include <algorithm>
#include <cstdint>
#include <string>

namespace common {

// How visible a Jedi becomes, and what he is worth to a bounty hunter (docs/JEDI.md, "Seen as a Jedi", "Hunted"). The numbers here are what holds
// when the table jedi_settings has none.
struct VisibilityRules
{
    double  most = 1000;            // it doesn't go higher
    double  listed = 250;           // from there on he is at the terminals
    double  fades = 21 * 86400;     // seconds from the most to nothing
    double  range = 32;             // metres
    double  saber = 10;             // equips a lightsaber
    double  fight = 10;             // begins a fight with one
    double  power = 2;              // uses a power
};

// What a viewer counts: "An opposing faction member who views this action will add the full value", "a neutral PC or non-animal NPC" half, "a same-faction PC or
// non-animal NPC" a quarter (the game's help, April 2005). To a Jedi of no side everybody is neutral.
inline double ViewerShare(const std::string& jedi, const std::string& viewer)
{
    const auto side = [](const std::string& of) { return of == "imperial" || of == "rebel"; };
    return !side(jedi) || !side(viewer) ? 0.5 : jedi == viewer ? 0.25 : 1.0;
}

// How visible he still is, so many seconds later.
inline double VisibilityAfter(const VisibilityRules& rules, double value, int64_t seconds)
{
    return std::max(0.0, std::min(value, rules.most) - std::max<int64_t>(seconds, 0) * rules.most / std::max(rules.fades, 1.0));
}

// The chance (0 to 1) that a terminal's list has him: "proportional to Jedi's visibility value, with zero probability if visibility is below a minimum" (a player's
// guess, 2004).
inline double ListedChance(const VisibilityRules& rules, double value)
{
    return value < rules.listed ? 0.0 : std::min(1.0, value / std::max(rules.most, 1.0));
}

// What he is worth: "1000 times the number of skill points the Jedi has devoted to Jedi and Force Sensitive skills. The minimum payout is 25,000 and the maximum (for a
// Padawan) is 250,000" (players' guide, January 2005), "Force Ranked Jedi will always be worth at least 50k credits" (notes, 21 September 2004), and the least for three
// days after a hunter has had him. That each rank adds 50,000 is reconstructed ("the cap payout appears to be over 750,000"). rank: -1, he is in no council.
const int64_t kWorthLittle = 3 * 86400;

inline int32_t JediWorth(int points, int rank, bool justHunted)
{
    const int32_t least = rank >= 0 ? 50000 : 25000;
    return justHunted ? least : std::max(least, std::min(points, 250) * 1000) + std::max(rank, 0) * 50000;
}

// What he loses then: twice that, "the minimum XP loss is -50,000 and the maximum is -500,000".
inline int32_t HuntedLoss(int32_t worth)
{
    return std::min(std::max(worth * 2, 50000), 500000);
}

} // namespace common

#endif // SRC_COMMON_VISIBILITY_RULES_H_
