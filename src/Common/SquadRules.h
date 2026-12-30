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

#ifndef SRC_COMMON_SQUAD_RULES_H_
#define SRC_COMMON_SQUAD_RULES_H_

#include <algorithm>
#include <cstdint>
#include <numeric>
#include <vector>

// A squad leader and his group (docs/SQUAD_LEADER.md): what the commands cost and how the wounds are shared.

namespace common {

// "This ability costs more or less pool points based on how many people are in the party" (the client, cmd_d:steadyaim).
// `more`: how much of the cost each member besides the leader adds.
inline int32_t SquadCost(double base, double more, int members)
{
    return static_cast<int32_t>(base * (1 + more * std::max(members - 1, 0)) + 0.5);
}

// Percent, for the orders that can fail. The larger the group, the harder it is.
inline double SquadChance(double base, double skill, double less, int members)
{
    return std::min(std::max(base + skill - less * members, 5.0), 95.0);
}

// "One member has 1000 wounds in a group of 20: each has 50 then." `room`: how many wounds each can have. None gets lost: who has no room
// for his share leaves it to the others. The first ones have a wound more when it can't be divided.
inline std::vector<int32_t> ShareWounds(const std::vector<int32_t>& wounds, const std::vector<int32_t>& room)
{
    std::vector<size_t> order(wounds.size());
    std::iota(order.begin(), order.end(), 0);
    const auto most = [&] (size_t i) { return std::max(room[i], wounds[i]); };
    std::stable_sort(order.begin(), order.end(), [&] (size_t a, size_t b) { return most(a) < most(b); });
    int64_t left = std::accumulate(wounds.begin(), wounds.end(), int64_t{0});
    std::vector<int32_t> shares(wounds.size());
    for (size_t i = 0; i < order.size(); ++i)
    {
        const int64_t others = static_cast<int64_t>(order.size() - i);
        const int64_t share = std::min<int64_t>((left + others - 1) / others, most(order[i]));
        shares[order[i]] = static_cast<int32_t>(share);
        left -= share;
    }
    return shares;
}

}  // namespace common

#endif  // SRC_COMMON_SQUAD_RULES_H_
