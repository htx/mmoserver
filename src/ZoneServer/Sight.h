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

#ifndef ANH_ZONESERVER_SIGHT_H
#define ANH_ZONESERVER_SIGHT_H

#include <cstdint>
#include <string>

#include <glm/glm.hpp>

class CreatureObject;

// Who can see whom in a fight: one answer for creatures and players
// (KNOWN_ISSUES #66, #94; docs/COMBAT.md, "Who sees whom").
class Sight
{
public:
    // general.cfg, lineOfSight: who is kept from hitting what he can't see.
    enum Setting { Nobody = 0, Creatures = 1, Everybody = 2 };
    static void set(int setting);

    // Whether nothing it knows of stands between the two: no hill, no
    // building's walls, no piece of scenery and indoors no wall. In doubt it
    // sees: a missed wall is better than a target in plain view refused.
    // Always true for whoever the setting leaves alone. `why`, when given,
    // gets what is in the way.
    static bool canSee(const CreatureObject* viewer, const CreatureObject* target, std::string* why = nullptr);
    // The same of a place, in the world, and its cell: whether he would see somebody
    // who stands there. Goes by no setting.
    static bool sees(const CreatureObject* viewer, const glm::vec3& place, uint64_t cell);
};

#endif
