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

#include "SpaceManager.h"

#include <algorithm>

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "PlayerObject.h"
#include "ShipObject.h"

//=============================================================================
//
// Ships that fly into something (docs/SPACE.md, "Collisions"). What it costs is reconstructed.
//

namespace {

// What is as big as this, or bigger, one bounces off; smaller ones fly through each other, and it hurts both.
const float kBig = 15.0f;
// So much of both their sizes they have to share.
const float kTouch = 0.5f;
// Beside something so near that it can have been what a ship has bounced off.
const float kNearStation = 60.0f, kNearShip = 40.0f, kNearStones = 200.0f;
// Until the same two can hurt each other again.
const uint64 kCrashAgain = 1500;

float chance() { return (gRandom->getRand() % 10001) / 10000.0f; }
float between(float a, float b) { return a + (b - a) * chance(); }
glm::vec3 anywhere()
{
    for(;;)
    {
        const glm::vec3 way(between(-1, 1), between(-1, 1), between(-1, 1));
        const float length = glm::length(way);
        if(length > 0.1f && length <= 1) return way / length;
    }
}
uint64 clockMs() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }

}

//=============================================================================

void SpaceManager::_loadAsteroids()
{
    std::stringstream sql;
    sql << "SELECT x, y, z, to_x, to_y, to_z, radius FROM " << mDatabase->galaxy() << ".space_asteroid_fields WHERE zone = " << mZoneId << " ORDER BY number";
    mDatabase->executeAsyncSql(sql, [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            auto number = [&row] (int column) { return static_cast<float>(row->getDouble(column)); };
            mAsteroids.push_back(common::AsteroidField{glm::vec3(number(1), number(2), number(3)), glm::vec3(number(4), number(5), number(6)), number(7)});
        }
        LOG(INFO) << "Loaded " << mAsteroids.size() << " asteroid fields";
    });
}

bool SpaceManager::_crashAgain(uint64 ship, uint64 other)
{
    const uint64 now = clockMs();
    uint64& last = mCrashes[std::make_pair(ship, other)];
    if(last + kCrashAgain > now)
    {
        return false;
    }
    last = now;
    return true;
}

void SpaceManager::_crash(ShipObject* ship, const glm::vec3& way, float damage, uint64 player, uint64 other)
{
    Shot shot;
    shot.velocity = glm::length(way) > 0.1f ? glm::normalize(way) : anywhere();
    shot.shooter = mNpcs.count(other) || _flyerWith(other) ? other : 0;	// a station hasn't attacked him
    shot.player = player;
    shot.weapon.minDamage = shot.weapon.maxDamage = damage;
    shot.weapon.onShields = shot.weapon.onArmor = 1;
    shot.aimedAt = common::ShipSlot_None;
    _hit(ship, shot);
}

// Stations, asteroids and big ships. Where a single asteroid is only clients know, but they throw their pilot's ship back when it meets something: from one message to the next it
// flies another way, faster than it can turn. What was there to meet is what the zone looks for.
void SpaceManager::_checkBounce(Flyer& flyer, const common::ShipMovement& before, float seconds)
{
    ShipObject* ship = flyer.ship;
    const common::ShipMovement& now = ship->movement();
    const float impact = common::bounced(before.velocity, now.velocity, std::max(ship->flight().turn.x, ship->flight().turn.y), seconds);
    if(impact <= 0 || !flyer.canBeHit() || ship->body().destroyed())
    {
        return;
    }
    const glm::vec3 here = now.place;
    uint64 other = 0;
    const char* what = nullptr;
    for(const auto& station : mStations)
    {
        if(station->ship && glm::distance(here, station->place) < station->radius + kNearStation)
        {
            other = station->ship->getId();
            what = "a station";
        }
    }
    if(!what)
    {
        _forEachShip([&] (ShipObject* one) {
            if(one != ship && !one->voice() && one->radius() >= kBig && glm::distance(here, one->movement().place) < one->radius() + ship->radius() + kNearShip)
            {
                other = one->getId();
                what = "a big ship";
            }
        });
    }
    if(!what && std::any_of(mAsteroids.begin(), mAsteroids.end(), [&here] (const common::AsteroidField& f) { return common::distanceToLine(here, f.from, f.to) < f.radius + kNearStones; }))
    {
        what = "an asteroid";
    }
    if(!what || !_crashAgain(ship->getId(), other))
    {
        return;
    }
    const float damage = common::crashDamage(ship->body().maxHull, impact);
    // into another player's ship: that costs only who fight each other, or a big one could ram anybody
    Flyer* his = other ? _flyerWith(other) : nullptr;
    if(his && !_canBeHitBy(*his, ship->getId()))
    {
        return;
    }
    LOG(INFO) << "Ship " << ship->getId() << " has bounced off " << what << " with " << impact << " m/s: " << damage << " points";
    _crash(ship, now.velocity - before.velocity, damage, his ? his->player->getId() : 0, other);
    if(his)
    {
        _crash(his->ship, before.velocity - now.velocity, common::crashDamage(his->ship->body().maxHull, ship->body().maxHull, impact), flyer.player->getId(), ship->getId());
        return;
    }
    auto npc = mNpcs.find(other);
    if(npc != mNpcs.end() && !(npc->second.orders && npc->second.orders->ward))
    {
        // it takes that for an attack
        _crash(npc->second.ship, before.velocity - now.velocity, common::crashDamage(npc->second.ship->body().maxHull, ship->body().maxHull, impact), flyer.player->getId(), ship->getId());
    }
}

// Small ones go through each other: no client stops them.
void SpaceManager::_touches(uint64 now, float seconds)
{
    struct Crash { ShipObject *his, *other; uint64 player, otherPlayer; glm::vec3 closing; };
    std::vector<Crash> all;
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        ShipObject* ship = flyer.ship;
        if(!flyer.ready || !flyer.canBeHit() || ship->body().destroyed())
        {
            continue;
        }
        for(auto& one : mNpcs)
        {
            const Npc& npc = one.second;
            ShipObject* other = npc.ship;
            if(npc.goneAt || (npc.orders && npc.orders->ward) || other->body().destroyed() || other->radius() >= kBig)
            {
                continue;
            }
            const glm::vec3 closing = ship->movement().velocity - other->movement().velocity;
            if(common::boltHits(ship->movement().place, ship->movement().velocity, seconds, other->movement().place, other->movement().velocity, kTouch * (ship->radius() + other->radius())) >= 0
                && glm::length(closing) > 5 && _crashAgain(ship->getId(), other->getId()))
            {
                all.push_back(Crash{ship, other, flyer.player->getId(), 0, closing});
            }
        }
        for(auto& one : mFlyers)
        {
            ShipObject* other = one.second.ship;
            if(one.first <= f.first || other->radius() >= kBig || other->body().destroyed() || !_canBeHitBy(one.second, ship->getId()) || !_canBeHitBy(flyer, other->getId()))
            {
                continue;
            }
            const glm::vec3 closing = ship->movement().velocity - other->movement().velocity;
            if(common::boltHits(ship->movement().place, ship->movement().velocity, seconds, other->movement().place, other->movement().velocity, kTouch * (ship->radius() + other->radius())) >= 0
                && glm::length(closing) > 5 && _crashAgain(ship->getId(), other->getId()))
            {
                all.push_back(Crash{ship, other, flyer.player->getId(), one.first, closing});
            }
        }
    }
    for(const Crash& c : all)
    {
        const float mine = c.his->body().maxHull, its = c.other->body().maxHull, impact = glm::length(c.closing) / 2;
        LOG(INFO) << "Ships " << c.his->getId() << " and " << c.other->getId() << " (" << c.other->nameKey() << ") have met with " << impact << " m/s";
        _crash(c.his, -c.closing, common::crashDamage(mine, its, impact), c.otherPlayer, c.other->getId());
        _crash(c.other, c.closing, common::crashDamage(its, mine, impact), c.player, c.his->getId());
    }
    for(auto i = mCrashes.begin(); i != mCrashes.end();)
    {
        i = i->second + kCrashAgain < now ? mCrashes.erase(i) : std::next(i);
    }
}
