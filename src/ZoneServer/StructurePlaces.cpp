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

#include "StructurePlaces.h"

#include "FactoryObject.h"
#include "HarvesterObject.h"
#include "Heightmap.h"
#include "HouseObject.h"
#include "LairObject.h"
#include "PlayerObject.h"
#include "SpatialIndexManager.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Utils/logger.h"

#include <algorithm>
#include <functional>

#include <cppconn/resultset.h>

//=============================================================================

namespace {
// The planets reach this far from their middle, as the client has it.
const float kMapEdge = 8192.0f;
// Added to a footprint's tolerance. The height map has a height every 2 m; the
// client may draw far ground coarser and call it a little more even than it is
// (at half the detail, less than 1 m on nearly all ground), and nobody shall be
// refused what was shown in green.
const float kSlopeMargin = 1.0f;
}

//=============================================================================

void StructurePlaces::load(Database* database, uint32 zoneId)
{
    const std::string db = database->galaxy();
    // Not fatal without the table (migration 137): then nothing is checked but
    // the lots structures stand on.
    auto each = [database] (const std::string& sql, std::function<void(sql::ResultSet&)> row) {
        if(DatabaseResult* result = database->executePrepared(sql, {}))
        {
            if(result->getResultSet())
            {
                while(result->getResultSet()->next())
                {
                    row(*result->getResultSet());
                }
            }
            database->destroyResult(result);
        }
    };

    each("SELECT template, width, height, pivot_x, pivot_z, tolerance, slope_x0, slope_z0, slope_x1, slope_z1, lots, no_build_radius FROM "
         + db + ".structure_footprints", [this] (sql::ResultSet& row) {
        const std::string model = row.getString(1).c_str();
        Kind& kind = mKinds[model];
        kind.noBuildRadius = static_cast<float>(row.getDouble(12));
        const std::string lots = row.getString(11).c_str();
        if(lots.empty())
        {
            return;
        }
        common::StructureFootprint& footprint = kind.footprint;
        footprint.width = row.getInt(2);
        footprint.height = row.getInt(3);
        footprint.pivotX = row.getInt(4);
        footprint.pivotZ = row.getInt(5);
        footprint.tolerance = static_cast<float>(row.getDouble(6));
        footprint.slopeX0 = row.getInt(7);
        footprint.slopeZ0 = row.getInt(8);
        footprint.slopeX1 = row.getInt(9);
        footprint.slopeZ1 = row.getInt(10);
        if(!common::ReadLots(lots, &footprint))
        {
            LOG(WARNING) << "Structures: the footprint of " << model << " doesn't fit its size";
            footprint = common::StructureFootprint();
        }
    });

    each("SELECT t.object_string, o.x, o.z FROM " + db + ".static_objects o INNER JOIN " + db + ".static_types t ON (t.id = o.static_type)"
         " WHERE o.parent_id = 0 AND o.planet_id = " + std::to_string(zoneId), [this] (sql::ResultSet& row) {
        const Kind* kind = _kind(row.getString(1).c_str());
        if(kind && kind->noBuildRadius > 0.0f)
        {
            mCircles.push_back(Circle{glm::vec2(row.getDouble(2), row.getDouble(3)), kind->noBuildRadius});
        }
    });

    // Those the zone is about to load: a structure without its own row there
    // never appears.
    each("SELECT s.ID, t.object_string, s.x, s.z, s.oY, s.oW FROM " + db + ".structures s INNER JOIN " + db + ".structure_type_data t ON (t.type = s.Type)"
         " WHERE s.zone = " + std::to_string(zoneId) + " AND (s.ID IN (SELECT ID FROM " + db + ".harvesters) OR s.ID IN (SELECT ID FROM " + db
         + ".factories) OR s.ID IN (SELECT ID FROM " + db + ".houses))", [this] (sql::ResultSet& row) {
        mStanding[row.getUInt64(1)] = _standing(row.getString(2).c_str(), static_cast<float>(row.getDouble(3)), static_cast<float>(row.getDouble(4)),
            common::QuartersOf(static_cast<float>(row.getDouble(5)), static_cast<float>(row.getDouble(6))), true);
    });

    LOG(INFO) << "Structures: " << mStanding.size() << " player structures, " << mCircles.size() << " placed objects nobody may build at, "
              << mKinds.size() << " footprints and circles";
}

//=============================================================================

const StructurePlaces::Kind* StructurePlaces::_kind(const std::string& model) const
{
    auto kind = mKinds.find(model);
    return kind == mKinds.end() ? NULL : &kind->second;
}

StructurePlaces::Standing StructurePlaces::_standing(const std::string& model, float x, float z, int32 quarters, bool player) const
{
    Standing standing;
    standing.position = glm::vec2(x, z);
    standing.player = player;
    if(const Kind* kind = _kind(model))
    {
        standing.lots = common::PlaceFootprint(kind->footprint, common::LotOf(x), common::LotOf(z), quarters);
    }
    if(standing.lots.empty() && player)
    {
        // Not in the client's files: the lot it stands on, no more is known.
        standing.lots.push_back(common::PlacedLot{common::LotOf(x), common::LotOf(z), common::kLotStructure, false});
    }
    for(const common::PlacedLot& lot : standing.lots)
    {
        standing.reach = std::max(standing.reach, glm::distance(standing.position, glm::vec2(common::LotCentre(lot.x), common::LotCentre(lot.z))));
    }
    return standing;
}

//=============================================================================

void StructurePlaces::add(Object* structure)
{
    // By what it is: a town's building is a PlayerStructure for the code, too.
    const bool player = dynamic_cast<HouseObject*>(structure) || dynamic_cast<HarvesterObject*>(structure) || dynamic_cast<FactoryObject*>(structure);
    if(!player && !dynamic_cast<BuildingObject*>(structure))
    {
        return;		// a construction site (the structure to come is there already) or a sign
    }
    mStanding[structure->getId()] = _standing(structure->getModelString().getAnsi(), structure->mPosition.x, structure->mPosition.z,
        common::QuartersOf(structure->mDirection.y, structure->mDirection.w), player);
}

void StructurePlaces::remove(uint64 id)
{
    mStanding.erase(id);
}

void StructurePlaces::reserve(uint64 deedId, const std::string& model, float x, float z, int32 quarters)
{
    mReserved[deedId] = _standing(model, x, z, quarters, true);
}

void StructurePlaces::reservedIs(uint64 deedId, uint64 structureId)
{
    auto reserved = mReserved.find(deedId);
    if(reserved != mReserved.end())
    {
        mStanding[structureId] = reserved->second;
        mReserved.erase(reserved);
    }
}

void StructurePlaces::release(uint64 deedId)
{
    mReserved.erase(deedId);
}

//=============================================================================

StructurePlaces::Room StructurePlaces::room(const std::string& model, float x, float z, int32 quarters, PlayerObject* builder) const
{
    const Standing wanted = _standing(model, x, z, quarters, true);
    if(!common::LotsOnMap(wanted.lots, kMapEdge))
    {
        return Room_OffMap;
    }

    for(const auto* others : {&mStanding, &mReserved})
    {
        for(const auto& other : *others)
        {
            if(common::LotsOverlap(wanted.lots, other.second.lots))
            {
                return Room_Taken;
            }
        }
    }

    // The circles: of the objects the client places itself, and of those the
    // player has been sent (lairs, camps). One he can't see can't have been
    // shown to him either.
    auto within = [&wanted] (const glm::vec2& centre, float radius) {
        return common::DistanceToLots(wanted.lots, centre.x, centre.y) < radius;
    };
    if(std::any_of(mCircles.begin(), mCircles.end(), [&] (const Circle& circle) { return within(circle.position, circle.radius); }))
    {
        return Room_NoBuild;
    }
    ObjectListType seen;
    gSpatialIndexManager->getGrid()->GetViewingRangeCellContents(builder->getGridBucket(), &seen, (Bucket_Creatures|Bucket_Objects));
    for(Object* object : seen)
    {
        const Kind* kind = object->getParentId() ? NULL : _kind(object->getModelString().getAnsi());
        if(!kind || kind->noBuildRadius <= 0.0f || !within(glm::vec2(object->mPosition.x, object->mPosition.z), kind->noBuildRadius))
        {
            continue;
        }
        LairObject* lair = dynamic_cast<LairObject*>(object);
        if(!lair || !lair->isInvisible())
        {
            return Room_NoBuild;
        }
    }

    const Kind* kind = _kind(model);
    if(gHeightmap && kind && !kind->footprint.lots.empty())
    {
        if(common::LotsInWater(wanted.lots, [] (float wx, float wz) { return gHeightmap->isWater(wx, wz); }))
        {
            return Room_Water;
        }
        if(!common::LotsLevel(wanted.lots, kind->footprint.tolerance, kSlopeMargin, [] (float hx, float hz) { return gHeightmap->getHeight(hx, hz); }))
        {
            return Room_Steep;
        }
    }
    return Room_Free;
}

const char* StructurePlaces::describe(Room room)
{
    switch(room)
    {
    case Room_Free:		return "free";
    case Room_OffMap:	return "off the map";
    case Room_Taken:	return "taken by another structure";
    case Room_NoBuild:	return "too near something nobody may build at";
    case Room_Water:	return "water";
    case Room_Steep:	return "too steep";
    }
    return "?";
}

//=============================================================================

bool StructurePlaces::isLairNear(PlayerObject* player) const
{
    ObjectListType seen;
    gSpatialIndexManager->getGrid()->GetViewingRangeCellContents(player->getGridBucket(), &seen, (Bucket_Creatures|Bucket_Objects));
    return std::any_of(seen.begin(), seen.end(), [this, player] (Object* object) {
        LairObject* lair = dynamic_cast<LairObject*>(object);
        const Kind* kind = lair && !lair->isInvisible() ? _kind(lair->getModelString().getAnsi()) : NULL;
        return kind && glm::distance(glm::vec2(lair->mPosition.x, lair->mPosition.z), glm::vec2(player->mPosition.x, player->mPosition.z)) < kind->noBuildRadius;
    });
}

//=============================================================================

bool StructurePlaces::isNear(const glm::vec3& position, float distance, bool playersOnly) const
{
    const glm::vec2 here(position.x, position.z);
    for(const auto* places : {&mStanding, &mReserved})
    {
        for(const auto& place : *places)
        {
            const Standing& standing = place.second;
            if((playersOnly && !standing.player) || glm::distance(standing.position, here) >= distance + standing.reach)
            {
                continue;
            }
            if(standing.lots.empty() || common::DistanceToLots(standing.lots, position.x, position.z) < distance)
            {
                return true;
            }
        }
    }
    return false;
}
