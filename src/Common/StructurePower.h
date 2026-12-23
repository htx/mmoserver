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

#ifndef SRC_COMMON_STRUCTURE_POWER_H_
#define SRC_COMMON_STRUCTURE_POWER_H_

#include <algorithm>
#include <cstdint>
#include <limits>
#include <vector>

namespace common {

// The power in energy resources, for harvesters and factories. A unit gives
// its potential energy (PE) / 500, and never less than 1: 1,000 units give
// 1,000 power at PE 114 and 1,500 at PE 750 (swganh wiki, "Harvester Add
// Power", oldid 54912).
//
// Counted in 500ths of a power, so that nothing is rounded before the end.
const uint32_t kPowerParts = 500;

struct EnergyCrate
{
    uint32_t units;
    uint32_t potentialEnergy;
};

typedef std::vector<EnergyCrate> EnergyCrates;

struct PowerTaken
{
    uint32_t power = 0;             // what the units taken are worth
    std::vector<uint32_t> units;    // how many from each crate
};

inline uint64_t PowerPartsPerUnit(const EnergyCrate& crate)
{
    return std::max(crate.potentialEnergy, kPowerParts);
}

inline uint32_t WholePower(uint64_t parts)
{
    return static_cast<uint32_t>(std::min<uint64_t>(parts / kPowerParts, std::numeric_limits<uint32_t>::max()));
}

// All the power in the crates.
inline uint32_t PowerIn(const EnergyCrates& crates)
{
    uint64_t parts = 0;
    for (const EnergyCrate& crate : crates)
    {
        parts += crate.units * PowerPartsPerUnit(crate);
    }
    return WholePower(parts);
}

// Takes the units for so much power, crate after crate, as few as will do.
// Only whole units can be taken, so what they give can be a little more than
// was asked for; it is given in full, but for a fraction of one power that no
// pool can hold. False, and nothing taken, if there isn't that much or nothing
// is asked for.
inline bool TakePower(const EnergyCrates& crates, uint32_t power, PowerTaken* taken)
{
    *taken = PowerTaken();
    if (!power || power > PowerIn(crates))
    {
        return false;
    }
    const uint64_t wanted = static_cast<uint64_t>(power) * kPowerParts;
    uint64_t parts = 0;
    for (const EnergyCrate& crate : crates)
    {
        const uint64_t perUnit = PowerPartsPerUnit(crate);
        const uint64_t missing = wanted > parts ? wanted - parts : 0;
        const uint64_t units = std::min<uint64_t>(crate.units, (missing + perUnit - 1) / perUnit);
        parts += units * perUnit;
        taken->units.push_back(static_cast<uint32_t>(units));
    }
    taken->power = WholePower(parts);
    return true;
}

}  // namespace common

#endif  // SRC_COMMON_STRUCTURE_POWER_H_
