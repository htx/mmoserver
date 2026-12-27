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

#ifndef SRC_COMMON_SHIP_PART_LINES_H_
#define SRC_COMMON_SHIP_PART_LINES_H_

#include <string>
#include <vector>

// What a shipwright puts into a part of a ship counts for what it can do (docs/SPACE.md, "Shipwrights").

namespace common {

// What an upgrade ("Engine Overdriver - Mark I") adds to the part that is made with it: its own lines of these names, as they are. Many take something away.
inline const std::vector<std::string>& ShipPartLines()
{
    static const std::vector<std::string> lines = {
        "armorhpmax", "hitpointsmax", "energy_maintenance", "mass", "damage_min", "damage_max", "effective_shields", "effective_armor", "energy_per_shot", "refire_rate",
        "shield_max_front_hp", "shield_max_back_hp", "shield_recharge", "cap_max_energy", "cap_recharge_rate", "energy_gen_rate", "engine_speed", "engine_pitch", "engine_yaw",
        "engine_roll", "booster_energy", "booster_recharge", "booster_consumption", "booster_speed", "booster_acceleration", "droid_command_speed"
    };
    return lines;
}

// By the client's template: what shipwrights make for ships.
inline bool IsShipPart(const std::string& model)
{
    return model.find("object/tangible/ship/crafted/") != std::string::npos;
}

}  // namespace common

#endif  // SRC_COMMON_SHIP_PART_LINES_H_
