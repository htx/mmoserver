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

#ifndef SRC_COMMON_WEAPON_PARTS_H_
#define SRC_COMMON_WEAPON_PARTS_H_

#include <string>
#include <vector>

// What a weapon is made of counts for what it can do (docs/SCHEMATICS.md, "What a weapon's parts add").

namespace common {

// What a part adds to the weapon, or to the part, that is made with it: its own lines of these names, as they are.
inline const std::vector<std::string>& WeaponPartLines()
{
    static const std::vector<std::string> lines = {
        "mindamage", "maxdamage", "attackspeed", "woundchance", "hitpoints", "zerorangemod", "midrangemod", "maxrangemod",
        "attackhealthcost", "attackactioncost", "attackmindcost"
    };
    return lines;
}

// By the client's template. A lightsaber's crystals are something else.
inline bool IsWeaponPart(const std::string& model)
{
    return model.find("object/tangible/component/weapon/") != std::string::npos && model.find("/lightsaber/") == std::string::npos;
}

}  // namespace common

#endif  // SRC_COMMON_WEAPON_PARTS_H_
