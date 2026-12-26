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

#ifndef ANH_ZONESERVER_STRUCTURE_PLACES_H
#define ANH_ZONESERVER_STRUCTURE_PLACES_H

#include "Common/StructureLots.h"
#include "Utils/typedefs.h"

#include <map>
#include <string>
#include <vector>
#include <glm/glm.hpp>

class Database;
class Object;
class PlayerObject;

//=============================================================================
//
// Where the planet's buildings and player structures stand, and whether there
// is room for another one (KNOWN_ISSUES #72). A structure counts from the
// moment its placement is allowed, through its construction, until it is
// destroyed. The rules are the ones by which the client shows a structure to
// be placed in green or red.
//
// All of a planet's player structures are read before anything else happens in
// the zone, whether their objects have been loaded yet or not. Used by the
// main thread only.

class StructurePlaces
{
public:
    enum Room
    {
        Room_Free,
        Room_OffMap,
        Room_Taken,			// by another structure or the lots it keeps free
        Room_NoBuild,		// too near a lair, a camp, a rock...
        Room_Water,
        Room_Steep
    };

    // The footprints and circles (migration 137), the client's placed objects
    // that have a circle, and the player structures.
    void	load(Database* database, uint32 zoneId);

    // A building or structure is in the world, or being built; and gone.
    void	add(Object* structure);
    void	remove(uint64 id);

    // A deed's structure is on its way through the database: its lots are
    // taken. Then it has an id, or it doesn't come.
    void	reserve(uint64 deedId, const std::string& model, float x, float z, int32 quarters);
    void	reservedIs(uint64 deedId, uint64 structureId);
    void	release(uint64 deedId);

    // Whether a structure has room there, for this player.
    Room	room(const std::string& model, float x, float z, int32 quarters, PlayerObject* builder) const;
    static const char*	describe(Room room);

    // Whether a lot of a structure (a building without a footprint: its
    // centre) is within the distance, in metres. Player structures only: not
    // the towns' buildings.
    bool	isNear(const glm::vec3& position, float distance, bool playersOnly) const;

    // Whether the player stands in the no-build circle of a lair he can see.
    bool	isLairNear(PlayerObject* player) const;

private:
    // What the client's template of a thing says about building.
    struct Kind
    {
        common::StructureFootprint	footprint;		// no lots: it takes no ground
        float						noBuildRadius = 0.0f;
    };

    struct Standing
    {
        glm::vec2			position;
        common::PlacedLots	lots;
        float				reach = 0.0f;			// from the position to its furthest lot
        bool				player = false;
    };

    struct Circle
    {
        glm::vec2	position;
        float		radius;
    };

    const Kind*	_kind(const std::string& model) const;
    Standing	_standing(const std::string& model, float x, float z, int32 quarters, bool player) const;

    std::map<std::string, Kind>	mKinds;
    std::map<uint64, Standing>	mStanding;
    std::map<uint64, Standing>	mReserved;		// by the deed
    std::vector<Circle>			mCircles;		// the client's placed objects'
};

//=============================================================================

#endif
