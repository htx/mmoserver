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

#include "ZoneServer/Sight.h"

#include <algorithm>
#include <cmath>

#include "Common/LineOfSight.h"
#include "Common/RoomSight.h"
#include "Utils/logger.h"

#include "ZoneServer/BuildingCollision.h"
#include "ZoneServer/BuildingObject.h"
#include "ZoneServer/CreatureObject.h"
#include "ZoneServer/Heightmap.h"
#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/WorldManager.h"

namespace {

int sSetting = Sight::Everybody;

// Where a person's eyes and middle are above the ground, and half its width.
// Posture doesn't count: lying behind a bump hides nobody. Reconstructed.
const float kEyes = 1.5f;
const float kMiddle = 1.0f;
const float kShoulder = 0.4f;

// One of the two: where it stands, the cell of which building, and its body.
struct End
{
    glm::vec3 world;
    Object* building = nullptr;
    int cell = 0;
    float reach = 0.0f;
    float eyes = kEyes;
    float side = kShoulder;
};

End EndAt(const glm::vec3& place, uint64_t cellId)
{
    End end;
    end.world = place;
    if (Object* cell = cellId ? gWorldManager->getObjectById(cellId) : nullptr)
    {
        end.building = dynamic_cast<BuildingObject*>(const_cast<Object*>(cell->getRootParent()));
    }
    if (end.building)
    {
        end.cell = BuildingCollision::cellIndex(end.building, cellId);
    }
    return end;
}

End EndOf(const CreatureObject* creature)
{
    End end = EndAt(creature->getWorldPosition(), creature->getParentId());
    // A big one looks out over more, and is wider.
    end.reach = creature->getBodyReach();
    end.eyes = kEyes + 0.5f * std::min(end.reach, 5.0f);
    end.side = std::min(std::max(0.8f * creature->getBodySide(), kShoulder), 3.0f);
    return end;
}

common::LayoutPoint InBuilding(const Object* building, const glm::vec3& world)
{
    const glm::vec3 p = BuildingCollision::toBuilding(building, world);
    return common::LayoutPoint{p.x, p.y, p.z};
}

float GroundAt(float x, float z)
{
    return gHeightmap ? gHeightmap->getCachedHeight(x, z) : -10000.0f;    // no ground, nothing in the way
}

// The height map knows no holes: at the mouth of a cave or a sunken bunker it
// has solid ground. A line that starts in it can't be judged by it.
bool UnderGround(const glm::vec3& p)
{
    return GroundAt(p.x, p.z) > p.y;
}

// Whether the line from p at one end to q at the other is clear.
bool Clear(const End& a, const glm::vec3& p, const End& b, const glm::vec3& q, std::string* why)
{
    // What of the line is outdoors: from 0 to 1, less what is in a building.
    float from = 0.0f;
    float to = 1.0f;
    if (a.building)
    {
        const common::PortalLayout* layout = gBuildingCollision->layoutOf(a.building);
        const bool same = a.building == b.building;
        if (layout && !common::SeesThroughRooms(*layout, a.cell, InBuilding(a.building, p), same ? b.cell : 0,
                                                InBuilding(a.building, q), &from))
        {
            if (why) *why = "a room's walls";
            return false;
        }
        if (same)
        {
            return true;
        }
    }
    if (b.building)
    {
        const common::PortalLayout* layout = gBuildingCollision->layoutOf(b.building);
        if (layout && !common::SeesThroughRooms(*layout, 0, InBuilding(b.building, p), b.cell,
                                                InBuilding(b.building, q), &to))
        {
            if (why) *why = "a room's walls";
            return false;
        }
        if (!layout && a.building)
        {
            if (why) *why = "two buildings";
            return false;
        }
    }
    if (from >= to)
    {
        return true;
    }
    const glm::vec3 eye = p + (q - p) * from;
    const glm::vec3 aim = p + (q - p) * to;
    if (Heightmap::isHeightmapCacheAvaliable() && !UnderGround(eye) && !UnderGround(aim)
            && common::TerrainHides(common::SightPoint{eye.x, eye.y, eye.z}, common::SightPoint{aim.x, aim.y, aim.z},
                                    GroundAt))
    {
        if (why) *why = "the ground";
        return false;
    }
    uint64_t blocker = 0;
    if (gBuildingCollision->blocksSight(eye, aim, &blocker))
    {
        if (why) *why = gBuildingCollision->describe(blocker);
        return false;
    }
    return true;
}

bool Sees(const End& a, const End& b, std::string* why)
{
    glm::vec3 way = b.world - a.world;
    way.y = 0.0f;
    const float distance = glm::length(way);
    const float reach = a.reach + b.reach;
    if (distance <= reach + 0.5f && std::fabs(b.world.y - a.world.y) < 2.0f + reach)
    {
        return true;
    }
    if (distance > 0.01f)
    {
        way /= distance;
    }
    // From body to body, not from the middle of a rancor.
    const glm::vec3 pa = a.world + way * a.reach;
    const glm::vec3 pb = b.world - way * b.reach;
    const glm::vec3 across(way.z, 0.0f, -way.x);
    auto up = [](const glm::vec3& p, float height) { return p + glm::vec3(0.0f, height, 0.0f); };
    const glm::vec3 eyesA = up(pa, a.eyes);
    const glm::vec3 eyesB = up(pb, b.eyes);
    // Eyes to eyes nearly always settles it. If not, below a lintel or a
    // branch, and past the corner either of them stands at. The same lines
    // both ways, so that whoever is hit can hit back.
    return Clear(a, eyesA, b, eyesB, why)
        || Clear(a, up(pa, kMiddle), b, up(pb, kMiddle), nullptr)
        || Clear(a, eyesA, b, eyesB + across * b.side, nullptr)
        || Clear(a, eyesA, b, eyesB - across * b.side, nullptr)
        || Clear(a, eyesA + across * a.side, b, eyesB, nullptr)
        || Clear(a, eyesA - across * a.side, b, eyesB, nullptr);
}

}  // namespace

void Sight::set(int setting)
{
    sSetting = setting;
    LOG(WARNING) << "Line of sight: " << (setting <= Nobody ? "off, everybody hits through walls"
        : setting == Creatures ? "for creatures only, players hit through walls" : "for creatures and players");
}

bool Sight::canSee(const CreatureObject* viewer, const CreatureObject* target, std::string* why)
{
    if (!viewer || !target || sSetting <= Nobody
            || (sSetting == Creatures && dynamic_cast<const PlayerObject*>(viewer)))
    {
        return true;
    }
    return Sees(EndOf(viewer), EndOf(target), why);
}

bool Sight::sees(const CreatureObject* viewer, const glm::vec3& place, uint64_t cell)
{
    return Sees(EndOf(viewer), EndAt(place, cell), nullptr);
}
