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

#ifndef SRC_COMMON_SMUGGLER_RULES_H_
#define SRC_COMMON_SMUGGLER_RULES_H_

#include <algorithm>

#include "Common/PetRules.h"

// What a smuggler gets away with (docs/SMUGGLER.md). The numbers are those of the table smuggler_settings.

namespace common {

typedef PetSettings SmugglerSettings;

inline double SmugglerChance(double percent)
{
    return std::min(std::max(percent, 5.0), 95.0);
}

// That /feignDeath works: the more there are who hit him, the less. `skill`: feign_death.
inline double FeignChance(const SmugglerSettings& rules, int skill, int enemies)
{
    return SmugglerChance(rules["feign_base"] + skill - rules["feign_enemy"] * std::max(enemies - 1, 0));
}

// "Novice Smugglers with 'underworld' abilities will have a 15% chance to evade contraband searches plus an additional 15% for each skill box and
// Master Smugglers add another 20% for a total of 95%" (a developer, on the swganh wiki, Underworld II). boxes: of Underworld, 0 to 4. 0 for who
// is no smuggler.
inline double EvadeChance(const SmugglerSettings& rules, bool novice, int boxes, bool master)
{
    return novice ? std::min(rules["evade_novice"] + rules["evade_box"] * boxes + (master ? rules["evade_master"] : 0), 95.0) : 0;
}

// The fine for what a search has found.
inline int SearchFine(const SmugglerSettings& rules, int things)
{
    return things > 0 ? static_cast<int>(std::min(rules["fine_base"] + rules["fine_thing"] * things, rules["fine_most"])) : 0;
}

}  // namespace common

#endif  // SRC_COMMON_SMUGGLER_RULES_H_
