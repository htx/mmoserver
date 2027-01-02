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

#ifndef SRC_COMMON_CRAFTING_RULES_H_
#define SRC_COMMON_CRAFTING_RULES_H_

#include <algorithm>

// Crafting: what can go wrong.

namespace common {

// How many of a hundred assemblies fail critically. "Crafting still works on the same risk/reward principle of a 5% critical fail
// chance, but is now modified with the player's assembly or experimentation skill. As crafters progress from Novice to Master they
// will have a reduced chance" (notes, 17 March 2004). `skill`: the assembly skill and what helps it. That the best, with 125, still
// have 1% is our own choice. `less`: points off, by the Force ("an almost supernatural ability to avoid critical failures").
inline double CriticalFailureChance(double skill, double less = 0)
{
    return std::max(5 - 4 * std::min(std::max(skill, 0.0), 125.0) / 125 - std::max(less, 0.0), 0.0);
}

} // namespace common

#endif // SRC_COMMON_CRAFTING_RULES_H_
