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

#include "WildLairs.h"

#include "AttackableCreature.h"
#include "Heightmap.h"
#include "LairObject.h"
#include "NonPersistentNpcFactory.h"
#include "NpcManager.h"
#include "PlayerObject.h"
#include "StructureManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <sstream>

#include <cppconn/resultset.h>

//=============================================================================

// No source gives the original's numbers: all of these are reconstructed.
namespace {
// Players see to 128 m: a lair appears further off than that from everybody,
// and near enough to be met.
const float kNearest = 150.0f;
const float kFurthest = 300.0f;
const float kOutOfSight = 140.0f;
// Lair_Wild_Per_Area counts the lairs within this many metres of a player.
const float kArea = 350.0f;
// From structures, measured to the nearest of their lots: nobody may build
// nearer than that to a lair or a camp (the no-build radius in the client's
// templates for them), so none appears nearer than that to what is built. Its
// creatures get no further from it than the 60 m below, either.
const float kFromStructures = 64.0f;
// How far something is moved when somebody has built at its place: past the
// structure on its other side.
const float kMoved = 128.0f;
// From the areas where nothing may spawn: a lair's creatures appear up to
// 30 m from it and wander 30 m from there.
const float kFromAreas = 60.0f;
// From the client's placed objects.
const float kFromStatics = 40.0f;
// Nobody within this distance for this long: the lair goes.
const float kLeft = 450.0f;
const uint64 kLeftFor = 120000;
// Packs about the towns: this far from the nearest thing that stands there (a
// town's own circle reaches far beyond its houses on some planets), and no
// further out than this from the circle.
const float kPackFromHouses = 40.0f;
const float kPackToHouses = 160.0f;
const float kPackFromTown = 100.0f;
const float kPackFurthest = 260.0f;
const float kPackApart = 45.0f;
// Packs_Near_Towns counts the packs within this many metres of a player.
const float kPackArea = 300.0f;
// The planets reach to 8 km; the last stretch is left out.
const float kMapEdge = 7600.0f;
// The most the ground may rise or fall across a lair's place.
const float kSlope = 6.0f;

float flatDistance(const glm::vec3& a, const glm::vec3& b)
{
    return std::sqrt((a.x - b.x) * (a.x - b.x) + (a.z - b.z) * (a.z - b.z));
}

float random(float from, float to)
{
    return static_cast<float>(from + (to - from) * (gRandom->getRand() / static_cast<double>(RAND_MAX)));
}

bool anyWithin(const std::vector<glm::vec3>& places, const glm::vec3& position, float distance)
{
    return std::any_of(places.begin(), places.end(),
        [&] (const glm::vec3& place) { return flatDistance(place, position) < distance; });
}
}

//=============================================================================

void WildLairs::load(Database* database, std::function<void()> ready)
{
    mPerArea = gWorldConfig->getConfiguration<uint32>("Lair_Wild_Per_Area", (uint32)3);

    mPacksPerArea = gWorldConfig->getConfiguration<uint32>("Packs_Near_Towns", (uint32)10);

    _loadPlaces(database);

    const std::string db = database->galaxy();
    std::stringstream sql;
    sql << "SELECT l.id, l.count, t.lair_object_string, t.stf_file, t.stf_name, t.wild_name,"
        << " (SELECT MAX(n.level) FROM " << db << ".creature_groups g INNER JOIN " << db << ".non_persistent_npcs n ON (n.id = g.creature_id)"
        << " WHERE g.creature_group_id = l.creature_group) AS level,"
        << " MAX(CASE WHEN a.name = 'lair_min_city_distance' THEN v.value END) AS min_city,"
        << " MAX(CASE WHEN a.name = 'lair_max_city_distance' THEN v.value END) AS max_city,"
        << " MAX(a.name = 'lair_invisible' AND v.value <> '0') AS camp,"
        << " MAX(a.name = 'lair_pack' AND v.value <> '0') AS pack,"
        << " MAX((a.name IN ('lair_fix_position', 'lair_at_poi') AND v.value <> '0')"
        << " OR a.name IN ('lair_cell', 'lair_keep_height', 'lair_enemies', 'lair_wave_stages')) AS placed"
        << " FROM " << db << ".lairs l"
        << " INNER JOIN " << db << ".spawns s ON (s.id = l.creature_spawn_region)"
        << " INNER JOIN " << db << ".lair_templates t ON (t.id = l.lair_template)"
        << " INNER JOIN " << db << ".lair_attributes v ON (v.lair_id = l.id)"
        << " INNER JOIN " << db << ".attributes a ON (a.id = v.attribute_id)"
        << " WHERE s.spawn_planet = " << gWorldManager->getZoneId() << " AND l.family = " << NpcFamily_NaturalLairs << " AND l.count > 0"
        << " GROUP BY l.id";
    database->executeAsyncSql(sql, [this, ready] (DatabaseResult* result) {
        if(result && result->getResultSet())
        {
            std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
            while(rows->next())
            {
                if(rows->getInt("placed") || rows->isNull("level"))
                {
                    continue;
                }
                Kind kind;
                kind.lairsId = rows->getUInt64("id");
                kind.weight = rows->getUInt("count");
                kind.level = rows->getInt("level");
                kind.minCity = rows->isNull("min_city") ? 0.0f : static_cast<float>(rows->getDouble("min_city"));
                kind.maxCity = rows->isNull("max_city") ? 1.0e9f : static_cast<float>(rows->getDouble("max_city"));
                kind.pack = rows->getInt("pack") != 0;
                kind.camp = rows->getInt("camp") != 0 && !kind.pack;
                kind.model = rows->getString("lair_object_string").c_str();
                kind.name = std::string("@") + rows->getString("stf_file").c_str() + ":" + rows->getString("stf_name").c_str();
                kind.wildName = rows->getString("wild_name").c_str();
                if(kind.pack)
                {
                    mPackKinds.push_back(kind);
                    continue;
                }
                mMissionKinds.push_back(kind);
                if(!kind.camp && mPerArea)
                {
                    mKinds.push_back(kind);
                }
            }
        }
        LOG(INFO) << "Lairs: " << mKinds.size() << " kinds appear near players, " << mPerArea << " in an area; "
                  << mMissionKinds.size() << " kinds for missions; " << mPackKinds.size() << " kinds about the towns, " << mPacksPerArea << " packs in an area";
        ready();
    });
}

void WildLairs::_loadPlaces(Database* database)
{
    const std::string db = database->galaxy();
    std::stringstream areas;
    areas << "SELECT x, radius, z FROM " << db << ".no_spawn_areas WHERE planet_id = " << gWorldManager->getZoneId();
    database->executeAsyncSql(areas, [this] (DatabaseResult* result) {
        if(result && result->getResultSet())
        {
            std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
            while(rows->next())
            {
                mNoSpawn.push_back(glm::vec3(rows->getDouble(1), rows->getDouble(2), rows->getDouble(3)));
            }
        }
    });

    // Plants and effects don't count.
    std::stringstream statics;
    statics << "SELECT o.x, o.z FROM " << db << ".static_objects o INNER JOIN " << db << ".static_types t ON (t.id = o.static_type)"
            << " WHERE o.parent_id = 0 AND o.planet_id = " << gWorldManager->getZoneId()
            << " AND t.object_string NOT LIKE '%/flora/%' AND t.object_string NOT LIKE '%/particle/%'";
    database->executeAsyncSql(statics, [this] (DatabaseResult* result) {
        uint32 count = 0;
        if(result && result->getResultSet())
        {
            std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
            while(rows->next())
            {
                const glm::vec3 place(rows->getDouble(1), 0.0f, rows->getDouble(2));
                mStatics[std::make_pair(static_cast<int32>(std::floor(place.x / kFromStatics)), static_cast<int32>(std::floor(place.z / kFromStatics)))].push_back(place);
                ++count;
            }
        }
        LOG(INFO) << "Lairs: " << count << " placed objects and " << mNoSpawn.size() << " no-spawn areas to keep clear of";
    });
}

bool WildLairs::_nearStatics(const glm::vec3& position) const
{
    const int32 column = static_cast<int32>(std::floor(position.x / kFromStatics));
    const int32 row = static_cast<int32>(std::floor(position.z / kFromStatics));
    for(int32 x = column - 1; x <= column + 1; ++x)
    {
        for(int32 z = row - 1; z <= row + 1; ++z)
        {
            auto square = mStatics.find(std::make_pair(x, z));
            if(square != mStatics.end() && anyWithin(square->second, position, kFromStatics))
            {
                return true;
            }
        }
    }
    return false;
}

// How far the nearest of them is; a very large number when none is within this distance.
float WildLairs::_nearestStatic(const glm::vec3& position, float within) const
{
    const int32 column = static_cast<int32>(std::floor(position.x / kFromStatics));
    const int32 row = static_cast<int32>(std::floor(position.z / kFromStatics));
    const int32 reach = static_cast<int32>(std::ceil(within / kFromStatics));
    float nearest = 1.0e9f;
    for(int32 x = column - reach; x <= column + reach; ++x)
    {
        for(int32 z = row - reach; z <= row + reach; ++z)
        {
            auto square = mStatics.find(std::make_pair(x, z));
            if(square == mStatics.end())
            {
                continue;
            }
            for(const glm::vec3& place : square->second)
            {
                nearest = std::min(nearest, flatDistance(place, position));
            }
        }
    }
    return nearest;
}

bool WildLairs::handles(uint64 lairsId) const
{
    auto same = [lairsId] (const Kind& kind) { return kind.lairsId == lairsId; };
    return std::any_of(mKinds.begin(), mKinds.end(), same) || std::any_of(mPackKinds.begin(), mPackKinds.end(), same);
}

//=============================================================================

const WildLairs::Kind* WildLairs::missionKind(bool camp, int32 minLevel, int32 maxLevel) const
{
    std::vector<const Kind*> fitting;
    int32 best = 0;
    for(const Kind& kind : mMissionKinds)
    {
        if(kind.camp != camp)
        {
            continue;
        }
        const int32 off = std::max(0, std::max(minLevel - kind.level, kind.level - maxLevel));
        if(fitting.empty() || off < best)
        {
            fitting.clear();
            best = off;
        }
        if(off == best)
        {
            fitting.push_back(&kind);
        }
    }
    return fitting.empty() ? NULL : fitting[gRandom->getRand() % fitting.size()];
}

//=============================================================================

bool WildLairs::isClear(const glm::vec3& position, const glm::vec3* own, bool besideTowns, float apart) const
{
    if(std::fabs(position.x) > kMapEdge || std::fabs(position.z) > kMapEdge)
    {
        return false;
    }
    if(!besideTowns && gStructureManager && gStructureManager->nearNoBuildRegion(position, kFromAreas))
    {
        return false;
    }
    if(std::any_of(mNoSpawn.begin(), mNoSpawn.end(), [&] (const glm::vec3& area) { return flatDistance(area, position) < area.y + kFromAreas; })
        || _nearStatics(position))
    {
        return false;
    }
    auto tooClose = [&] (const glm::vec3& other) {
        return flatDistance(other, position) < apart && !(own && flatDistance(other, *own) < 1.0f);
    };
    if(std::any_of(mFixed.begin(), mFixed.end(), tooClose)
        || std::any_of(mLairs.begin(), mLairs.end(), [&] (const Lair& lair) { return tooClose(lair.position); }))
    {
        return false;
    }
    if(gHeightmap)
    {
        if(gHeightmap->isWater(position.x, position.z))
        {
            return false;
        }
        float low = 1.0e9f;
        float high = -1.0e9f;
        for(int32 i = 0; i < 4; ++i)
        {
            const float height = gHeightmap->getHeight(position.x + (i & 1 ? 8.0f : -8.0f), position.z + (i & 2 ? 8.0f : -8.0f));
            low = std::min(low, height);
            high = std::max(high, height);
        }
        if(high - low > kSlope)
        {
            return false;
        }
    }
    return !gStructureManager || !gStructureManager->places().isNear(position, kFromStructures, false);
}

void WildLairs::keepClear(const glm::vec3& place, bool clear)
{
    const glm::vec3 area(place.x, 0.0f, place.z);		// y is its radius
    const auto known = std::find(mNoSpawn.begin(), mNoSpawn.end(), area);
    if(clear && known == mNoSpawn.end())
    {
        mNoSpawn.push_back(area);
    }
    else if(!clear && known != mNoSpawn.end())
    {
        mNoSpawn.erase(known);
    }
}

bool WildLairs::isBuiltUp(const glm::vec3& position) const
{
    return gStructureManager && gStructureManager->places().isNear(position, kFromStructures, true)
        && !gStructureManager->checkNoBuildRegion(position);
}

bool WildLairs::findClearNear(const glm::vec3& around, glm::vec3* spot) const
{
    // Rings outwards, each from a direction of its own.
    for(float distance = 16.0f; distance <= kMoved; distance += 8.0f)
    {
        const float first = random(0.0f, 6.2831853f);
        for(int32 i = 0; i < 16; ++i)
        {
            const float angle = first + i * 6.2831853f / 16.0f;
            const glm::vec3 there(around.x + std::cos(angle) * distance, around.y, around.z + std::sin(angle) * distance);
            if(isClear(there, &around))
            {
                *spot = there;
                return true;
            }
        }
    }
    return false;
}

void WildLairs::addFixed(const glm::vec3& position)
{
    if(!anyWithin(mFixed, position, 1.0f))		// not again when it comes back
    {
        mFixed.push_back(position);
    }
}

void WildLairs::removeFixed(const glm::vec3& position)
{
    mFixed.erase(std::remove_if(mFixed.begin(), mFixed.end(),
        [&] (const glm::vec3& place) { return flatDistance(place, position) < 1.0f; }), mFixed.end());
}

void WildLairs::takeAway(LairObject* lair)
{
    // A wild one's place is free for another at once.
    const uint64 id = lair->getId();
    mLairs.erase(std::remove_if(mLairs.begin(), mLairs.end(), [id] (const Lair& entry) { return entry.id == id && !entry.gone; }), mLairs.end());
    mGoing.push_back(id);
}

//=============================================================================

void WildLairs::update(void)
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();

    std::vector<glm::vec3> players;
    std::vector<std::pair<glm::vec3, glm::vec3> > outdoors;		// where, and how far since last time
    std::map<uint64, glm::vec3> seen;
    for(const auto& entry : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* player = const_cast<PlayerObject*>(entry.second);
        if(!player || !player->isConnected())
        {
            continue;
        }
        const glm::vec3 position = player->getWorldPosition();
        players.push_back(position);
        if(player->getParentId() == 0)
        {
            auto before = mLastSeen.find(player->getId());
            outdoors.push_back(std::make_pair(position, before == mLastSeen.end() ? glm::vec3(0.0f) : position - before->second));
            seen[player->getId()] = position;
        }
    }
    mLastSeen.swap(seen);

    for(uint64 id : mGoing)
    {
        if(LairObject* lair = dynamic_cast<LairObject*>(gWorldManager->getObjectById(id)))
        {
            gWorldManager->destroyObject(lair);
        }
    }
    mGoing.clear();
    _clearUp(players, now);

    for(const auto& player : outdoors)
    {
        const size_t packs = std::count_if(mLairs.begin(), mLairs.end(), [&] (const Lair& lair) {
            return lair.pack && flatDistance(lair.position, player.first) < kPackArea;
        });
        // Two at a time, so that somebody who comes riding meets them as well.
        for(size_t more = packs; more < std::min<size_t>(packs + 2, mPacksPerArea) && !mPackKinds.empty(); ++more)
        {
            _packNear(player.first, players, now);
        }
        if(mKinds.empty())
        {
            continue;
        }
        const size_t here = std::count_if(mLairs.begin(), mLairs.end(), [&] (const Lair& lair) {
            return !lair.pack && (!lair.gone || now < lair.emptyUntil) && flatDistance(lair.position, player.first) < kArea;
        });
        if(here < mPerArea)
        {
            _spawnNear(player.first, player.second, players, now);
        }
    }
}

//=============================================================================

void WildLairs::_spawnNear(const glm::vec3& position, const glm::vec3& heading, const std::vector<glm::vec3>& players, uint64 now)
{
    // Ahead of somebody on the move, on any side of somebody who isn't. The
    // next update tries again when no spot is good.
    const float kPi = 3.1415927f;
    const float moved = std::sqrt(heading.x * heading.x + heading.z * heading.z);
    const bool moving = moved > 5.0f && moved < 200.0f;		// further: a teleport, a shuttle
    const float ahead = moving ? std::atan2(heading.z, heading.x) : 0.0f;
    for(int32 attempt = 0; attempt < 8; ++attempt)
    {
        const float angle = ahead + random(-1.0f, 1.0f) * (moving ? kPi / 3.0f : kPi);
        const float distance = random(kNearest, kFurthest);
        glm::vec3 spot(position.x + std::cos(angle) * distance, 0.0f, position.z + std::sin(angle) * distance);
        if(anyWithin(players, spot, kOutOfSight) || !isClear(spot))
        {
            continue;
        }

        // One of the kinds that live here, the common ones more often.
        const float city = NpcManager::Instance()->distanceToNearestCity(spot);
        uint32 total = 0;
        for(const Kind& kind : mKinds)
        {
            total += city >= kind.minCity && city <= kind.maxCity ? kind.weight : 0;
        }
        if(!total)
        {
            continue;
        }
        uint32 pick = gRandom->getRand() % total;
        for(const Kind& kind : mKinds)
        {
            if(city < kind.minCity || city > kind.maxCity)
            {
                continue;
            }
            if(pick >= kind.weight)
            {
                pick -= kind.weight;
                continue;
            }
            if(_ask(kind, spot, now))
            {
                LOG(INFO) << "Wild lair " << mLairs.back().id << " (lairs " << kind.lairsId << ", level " << kind.level << ") at " << spot.x << ", " << spot.z
                          << ", " << static_cast<int32>(distance) << " m from a player";
            }
            return;
        }
    }
}

bool WildLairs::_ask(const Kind& kind, const glm::vec3& spot, uint64 now)
{
    Lair lair;
    lair.id = gWorldManager->getRandomNpNpcIdSequence();
    if(!lair.id)
    {
        return false;
    }
    lair.position = spot;
    lair.name = kind.wildName;
    lair.pack = kind.pack;
    lair.since = lair.lastNear = now;
    mLairs.push_back(lair);
    gNonPersistentNpcFactory->requestLairObject(this, kind.lairsId, lair.id);
    return true;
}

// One more pack about the town the player is in or near, if this is one: on
// open ground a little way from its outermost buildings, out of sight.
void WildLairs::_packNear(const glm::vec3& position, const std::vector<glm::vec3>& players, uint64 now)
{
    if(NpcManager::Instance()->distanceToNearestCity(position) > kPackFromTown + kPackFurthest)
    {
        return;
    }
    // The ring about the houses is narrow: more tries than for a lair.
    for(int32 attempt = 0; attempt < 24; ++attempt)
    {
        const float angle = random(0.0f, 6.2831853f);
        const float distance = random(kOutOfSight, kPackFurthest);
        const glm::vec3 spot(position.x + std::cos(angle) * distance, 0.0f, position.z + std::sin(angle) * distance);
        if(NpcManager::Instance()->distanceToNearestCity(spot) > kPackFromTown || anyWithin(players, spot, kOutOfSight))
        {
            continue;
        }
        const float houses = _nearestStatic(spot, kPackToHouses);
        if(houses < kPackFromHouses || houses > kPackToHouses || !isClear(spot, NULL, true, kPackApart))
        {
            continue;
        }
        uint32 total = 0;
        for(const Kind& kind : mPackKinds)
        {
            total += kind.weight;
        }
        uint32 pick = gRandom->getRand() % std::max<uint32>(total, 1);
        for(const Kind& kind : mPackKinds)
        {
            if(pick >= kind.weight)
            {
                pick -= kind.weight;
                continue;
            }
            if(_ask(kind, spot, now))
            {
                LOG(INFO) << "Pack " << mLairs.back().id << " (lairs " << kind.lairsId << ", level " << kind.level << ") at " << spot.x << ", " << spot.z
                          << ", " << static_cast<int32>(houses) << " m from the town's buildings";
            }
            return;
        }
        return;
    }
}

void WildLairs::handleObjectReady(Object* object)
{
    LairObject* lair = dynamic_cast<LairObject*>(object);
    if(!lair)
    {
        return;
    }
    for(const Lair& entry : mLairs)
    {
        if(entry.id == lair->getId())
        {
            lair->setWild();
            if(!entry.name.empty())
            {
                lair->setSpeciesString(entry.name.c_str());
            }
            lair->mPosition = entry.position;
            lair->mPosition.y = lair->getHeightAt2DPosition(entry.position.x, entry.position.z, true);
            lair->setRandomDirection();
            lair->respawn();
            return;
        }
    }
    gWorldManager->destroyObject(lair);		// not wanted any more
}

//=============================================================================

void WildLairs::destroyed(LairObject* lair, uint64 delay)
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    auto it = std::find_if(mLairs.begin(), mLairs.end(), [lair] (const Lair& entry) { return entry.id == lair->getId(); });
    if(it == mLairs.end())
    {
        Lair entry;
        entry.id = lair->getId();
        entry.since = entry.lastNear = now;
        it = mLairs.insert(mLairs.end(), entry);
    }
    it->position = lair->mPosition;
    it->gone = true;
    it->emptyUntil = now + delay;
    it->creatures = lair->creatures();
}

void WildLairs::abandon(uint64 lairId, const glm::vec3& position)
{
    Lair entry;
    entry.id = lairId;
    entry.position = position;
    entry.since = entry.lastNear = Anh_Utils::Clock::getSingleton()->getLocalTime();
    mLairs.push_back(entry);
}

//=============================================================================

void WildLairs::_clearUp(const std::vector<glm::vec3>& players, uint64 now)
{
    for(size_t i = 0; i < mLairs.size();)
    {
        Lair& lair = mLairs[i];
        if(anyWithin(players, lair.position, kLeft))
        {
            lair.lastNear = now;
        }
        bool done = false;
        if(!lair.gone && now - lair.since > 60000 && !gWorldManager->getObjectById(lair.id))
        {
            done = true;		// it never came, or something else removed it
        }
        else if(now - lair.lastNear > kLeftFor && now >= lair.emptyUntil)
        {
            done = _remove(lair);
        }
        else if(lair.gone && now >= lair.emptyUntil)
        {
            // Creatures it left are still about, with somebody near?
            done = std::none_of(lair.creatures.begin(), lair.creatures.end(),
                [] (uint64 id) { return id && gWorldManager->getObjectById(id); });
        }
        if(done)
        {
            mLairs.erase(mLairs.begin() + i);
        }
        else
        {
            ++i;
        }
    }
}

// Takes a lair and its creatures out of the world, unless one of them is in a
// fight. The dead are left alone: their corpses go by themselves.
bool WildLairs::_remove(Lair& entry)
{
    LairObject* lair = entry.gone ? NULL : dynamic_cast<LairObject*>(gWorldManager->getObjectById(entry.id));
    if(lair)
    {
        if(lair->isDead() || !lair->getDefenders()->empty())
        {
            return false;
        }
        entry.creatures = lair->creatures();
    }
    std::vector<AttackableCreature*> creatures;
    for(uint64 id : entry.creatures)
    {
        AttackableCreature* creature = id ? dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(id)) : NULL;
        if(!creature || creature->isDead())
        {
            continue;
        }
        if(!creature->getDefenders()->empty())
        {
            return false;
        }
        creatures.push_back(creature);
    }

    LOG(INFO) << "Lair " << entry.id << ": nobody near, " << (lair ? "gone with " : "its last ") << creatures.size() << " creature(s)"
              << (lair ? "" : " gone");
    for(AttackableCreature* creature : creatures)
    {
        gWorldManager->destroyObject(creature);
    }
    if(lair)
    {
        gWorldManager->destroyObject(lair);
    }
    return true;
}
