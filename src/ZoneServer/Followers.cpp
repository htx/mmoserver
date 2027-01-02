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

#include "Followers.h"

#include "AttackableCreature.h"
#include "BuildingCollision.h"
#include "CombatManager.h"
#include "CompanionObject.h"
#include "CreatureObject.h"
#include "Heightmap.h"
#include "PlayerObject.h"
#include "Sight.h"
#include "SpatialIndexManager.h"
#include "WorldManager.h"

#include "Common/CellRoute.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cmath>

using common::TrailPoint;

namespace {
// Metres behind the leader. It walks as fast as it has fallen back: at his running
// speed that is some 6 m.
const float kBeside = 3.5f;
const float kPerSpeed = 0.4f;
const float kFastest = 8.0f;		// metres a second; a player runs 5.75
const float kSlowest = 0.6f;
// In a fight it goes back until it is so far away.
const float kFromFight = 10.0f;
// So far behind it is brought nearer, where nobody sees it, to so far ...
const float kTooFar = 60.0f;
const float kBroughtTo = 25.0f;
// ... or waits. One who rides or flies isn't followed that far.
const float kLost = 100.0f;
const float kFound = 20.0f;
const float kSeenFrom = 100.0f;
const uint64 kStuck = 5000;			// milliseconds
const uint64 kStuckForGood = 20000;
const uint64 kWaitsForPlayer = 600000;
// A longer step than this is no step, unless the way is free.
const float kStep = 12.0f;
const float kArrived = 10.0f;
// One in so many attacks of who fights the leader hits the follower.
const uint32 kStrayOneIn = 12;

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

glm::vec3 placeOf(const TrailPoint& point)
{
    return glm::vec3(point.x, point.y, point.z);
}

TrailPoint pointAt(const glm::vec3& world, uint64 room)
{
    return TrailPoint{world.x, world.y, world.z, room, false};
}

TrailPoint whereIs(const CreatureObject* creature)
{
    return pointAt(creature->getWorldPosition(), creature->getParentId());
}

Object* buildingOf(uint64 room)
{
    Object* cell = room ? gWorldManager->getObjectById(room) : NULL;
    return cell ? gWorldManager->getObjectById(cell->getParentId()) : NULL;
}

glm::vec3 vec(const common::LayoutPoint& p) { return glm::vec3(p.x, p.y, p.z); }
common::LayoutPoint point(const glm::vec3& v) { return common::LayoutPoint{v.x, v.y, v.z}; }
// Where there is no ground, only rooms: as high as now.
float groundAt(float x, float z, float now) { return gHeightmap ? gHeightmap->getCachedHeight(x, z) : now; }

// The next point on a way from one place to another, round walls and through doors,
// where there is no trail; false if none is known.
bool nextOnWay(const TrailPoint& from, const TrailPoint& to, TrailPoint* next)
{
    if (!from.room && !to.room)
    {
        glm::vec3 corner;
        const bool round = gBuildingCollision->nextStep(placeOf(from), placeOf(to), &corner);
        *next = round ? pointAt(glm::vec3(corner.x, groundAt(corner.x, corner.z, from.y), corner.z), 0) : to;
        return true;
    }
    // Through one building at a time: out of its own first.
    const uint64 inside = from.room ? from.room : to.room;
    Object* building = buildingOf(inside);
    const common::PortalLayout* layout = building ? gBuildingCollision->layoutOf(building) : NULL;
    if (!layout)
    {
        return false;
    }
    const bool toIsIn = to.room && buildingOf(to.room) == building;
    const int a = from.room ? BuildingCollision::cellIndex(building, from.room) : 0;
    const int b = toIsIn ? BuildingCollision::cellIndex(building, to.room) : 0;
    const glm::vec3 me = BuildingCollision::toBuilding(building, placeOf(from));
    const glm::vec3 goal = BuildingCollision::toBuilding(building, placeOf(to));
    if (a < 0 || b < 0)
    {
        return false;
    }
    int portal = -1, beyond = -1;
    if (a != b && !common::FirstDoor(*layout, a, point(me), b, point(goal), &portal, &beyond))
    {
        return false;
    }
    const glm::vec3 door = a != b ? vec(common::DoorPoint(layout->portals[size_t(portal)])) : goal;
    if (a != b && glm::distance(glm::vec2(me.x, me.z), glm::vec2(door.x, door.z)) < 0.6f)
    {
        glm::vec3 across = door - me;
        across.y = 0.0f;
        const float length = glm::length(across);
        const glm::vec3 behind = length > 0.01f ? door + across * (0.75f / length) : door;
        *next = pointAt(BuildingCollision::fromBuilding(building, behind), beyond > 0 ? BuildingCollision::cellId(building, beyond) : 0);
        return true;
    }
    if (a == 0)
    {
        const glm::vec3 outside = BuildingCollision::fromBuilding(building, door);
        glm::vec3 corner;
        const bool round = gBuildingCollision->nextStep(placeOf(from), outside, &corner);
        *next = pointAt(round ? glm::vec3(corner.x, groundAt(corner.x, corner.z, from.y), corner.z) : outside, 0);
        return true;
    }
    glm::vec3 onFloor = door;
    if (!gBuildingCollision->nextStepInCell(building, a, me, door, &onFloor))
    {
        onFloor = door;
    }
    *next = pointAt(BuildingCollision::fromBuilding(building, onFloor), from.room);
    return true;
}

// Whether one can walk straight from one place to the other, in the same room or
// both outdoors.
bool straightIsFree(const TrailPoint& from, const TrailPoint& to)
{
    if (from.room != to.room)
    {
        return false;
    }
    if (!from.room)
    {
        // No cliff in the way.
        for (float part : {0.25f, 0.5f, 0.75f})
        {
            const float ground = groundAt(from.x + (to.x - from.x) * part, from.z + (to.z - from.z) * part, from.y + (to.y - from.y) * part);
            if (std::fabs(from.y + (to.y - from.y) * part - ground) > 1.5f)
            {
                return false;
            }
        }
        return gBuildingCollision->straightWay(placeOf(from), placeOf(to));
    }
    Object* building = buildingOf(from.room);
    if (!building)
    {
        return false;
    }
    glm::vec3 next;
    const glm::vec3 goal = BuildingCollision::toBuilding(building, placeOf(to));
    return gBuildingCollision->nextStepInCell(building, BuildingCollision::cellIndex(building, from.room),
                                              BuildingCollision::toBuilding(building, placeOf(from)), goal, &next)
        && glm::distance(glm::vec2(next.x, next.z), glm::vec2(goal.x, goal.z)) < 0.01f;
}

// Whether a player can see somebody who stands there.
bool seenAt(const TrailPoint& spot)
{
    for (const auto& entry : *gWorldManager->getPlayerAccMap())
    {
        const PlayerObject* player = entry.second;
        if (player && player->isConnected() && glm::distance(player->getWorldPosition(), placeOf(spot)) < kSeenFrom
                && Sight::sees(player, placeOf(spot), spot.room))
        {
            return true;
        }
    }
    return false;
}

// The way from one place to another onto a trail, as far as one is known: from there it is a jump.
void layWay(common::FollowTrail* trail, TrailPoint at, const TrailPoint& to)
{
    trail->add(at);
    for (int i = 0; i < 40 && at.to(to) > 0.5f; ++i)
    {
        TrailPoint next = to;
        if (!nextOnWay(at, to, &next) || (next.to(at) < 0.05f && next.room == at.room))
        {
            break;
        }
        trail->add(next);
        at = next;
    }
    if (at.to(to) > 0.5f || at.room != to.room)
    {
        TrailPoint there = to;
        there.jump = true;
        trail->add(there);
    }
}

void tell(const char* what, uint64 npc, uint64 player)
{
    gScriptEngine->raiseEvent(ScriptEvent(what, npc, player));
}
}  // namespace

//=============================================================================

Followers& Followers::Instance()
{
    static Followers instance;
    return instance;
}

void Followers::follow(CreatureObject* npc, uint64 playerId, uint64 arriveAt, float behind, float fastest, float beside)
{
    if (AttackableCreature* creature = dynamic_cast<AttackableCreature*>(npc))
    {
        creature->setCalm(true);
    }
    Following following;
    following.leader = playerId;
    following.arriveAt = arriveAt;
    following.behind = behind > 0.0f ? behind : kBeside;
    following.fastest = fastest > 0.0f ? fastest : kFastest;
    following.beside = beside;
    mFollowing[npc->getId()] = following;
    mWalking.erase(npc->getId());
}

void Followers::stay(uint64 npcId, bool stays)
{
    const auto found = mFollowing.find(npcId);
    if (found != mFollowing.end())
    {
        found->second.stays = stays;
        found->second.trail.clear();
    }
}

void Followers::stop(uint64 npcId)
{
    mFollowing.erase(npcId);
    mWalking.erase(npcId);
}

void Followers::walk(CreatureObject* npc, uint64 room, const glm::vec3& place, float speed)
{
    Object* building = buildingOf(room);
    Walking walking;
    walking.goal = pointAt(building ? BuildingCollision::fromBuilding(building, place) : place, room);
    walking.speed = std::min(std::max(speed, 0.3f), kFastest);
    layWay(&walking.trail, whereIs(npc), walking.goal);
    mFollowing.erase(npc->getId());
    mWalking[npc->getId()] = walking;
}

bool Followers::_walk(CreatureObject* npc, Walking& it)
{
    const float able = gCombatManager->waitsToStand(npc) ? 0.0f : gCombatManager->speedLeft(npc);
    TrailPoint me = whereIs(npc);
    if (able > 0.0f && !it.trail.walk(&me, it.speed * able * kPeriod / 1000.0f))
    {
        me = it.goal;
    }
    _moveTo(npc, me);
    if (me.to(it.goal) > 0.3f || me.room != it.goal.room)
    {
        return true;
    }
    tell("npc_arrived", npc->getId(), 0);
    return false;
}

uint64 Followers::leaderOf(uint64 npcId) const
{
    const auto found = mFollowing.find(npcId);
    return found != mFollowing.end() ? found->second.leader : 0;
}

void Followers::playerMoved(PlayerObject* player)
{
    for (auto& entry : mFollowing)
    {
        Following& it = entry.second;
        if (it.leader != player->getId() || it.trail.empty())
        {
            continue;
        }
        TrailPoint here = whereIs(player);
        const float step = here.to(it.trail.leader());
        here.jump = step > kStep && (step > kLost || !straightIsFree(it.trail.leader(), here));
        it.trail.add(here);
    }
}

void Followers::process()
{
    for (auto it = mFollowing.begin(); it != mFollowing.end();)
    {
        CreatureObject* npc = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(it->first));
        if (npc && !npc->isDead() && _process(npc, it->second))
        {
            ++it;
        }
        else
        {
            it = mFollowing.erase(it);
        }
    }
    for (auto it = mWalking.begin(); it != mWalking.end();)
    {
        CreatureObject* npc = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(it->first));
        if (npc && !npc->isDead() && _walk(npc, it->second))
        {
            ++it;
        }
        else
        {
            it = mWalking.erase(it);
        }
    }
}

bool Followers::_process(CreatureObject* npc, Following& it)
{
    PlayerObject* leader = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(it.leader));
    if (!leader || !leader->isConnected())
    {
        it.trail.clear();
        if (!it.awaySince)
        {
            it.awaySince = now();
        }
        if (now() - it.awaySince < kWaitsForPlayer)
        {
            return true;
        }
        tell("follower_gone", npc->getId(), it.leader);
        return false;
    }
    it.awaySince = 0;
    if (it.stays || leader->isDead())
    {
        return true;
    }

    TrailPoint me = whereIs(npc);
    const TrailPoint him = whereIs(leader);
    const float straight = me.to(him);
    if (it.beside > 0.0f && (straight > it.beside || (!it.trail.empty() && it.trail.length(me) > 2.0f * it.beside)))
    {
        it.trail.clear();
        it.stuckSince = 0;
        _moveTo(npc, him);
        return true;
    }
    if (it.lost)
    {
        if (straight > kFound || leader->checkIfMounted())
        {
            return true;
        }
        it.lost = false;
        tell("follower_found", npc->getId(), it.leader);
    }
    if (it.trail.empty())
    {
        if (straight > kLost)
        {
            it.lost = true;
            tell("follower_lost", npc->getId(), it.leader);
            return true;
        }
        _join(npc, leader, it);
    }

    _shorten(me, it);
    float behind = it.trail.length(me);
    if (it.beside <= 0.0f && (straight > kLost || (behind > kTooFar && !_putForward(npc, leader, it, me, kBroughtTo, false)
            && (behind > kLost || leader->checkIfMounted()))))
    {
        it.lost = true;
        it.stuckSince = 0;
        it.trail.clear();
        tell("follower_lost", npc->getId(), it.leader);
        return true;
    }

    const float seconds = kPeriod / 1000.0f;
    const float able = gCombatManager->waitsToStand(npc) ? 0.0f : gCombatManager->speedLeft(npc);
    if (able <= 0.0f)
    {
        return true;
    }
    me = whereIs(npc);
    behind = it.trail.length(me);
    const TrailPoint before = me;
    const bool fight = leader->states.checkState(CreatureState_Combat);
    bool walks = true;
    if (fight && straight < kFromFight - 2.0f)
    {
        it.trail.back(&me, 3.0f * able * seconds);
    }
    else
    {
        const float speed = std::min((behind - (fight ? kFromFight : it.behind)) / kPerSpeed, it.fastest) * able;
        if (speed > kSlowest)
        {
            walks = it.trail.walk(&me, speed * seconds);
        }
    }
    if (me.to(before) > 0.01f)
    {
        _moveTo(npc, me);
    }
    // At an elevator, or where no way is known.
    if (walks)
    {
        it.stuckSince = 0;
    }
    else if (me.to(before) <= 0.01f)
    {
        if (!it.stuckSince)
        {
            it.stuckSince = now();
        }
        const uint64 since = now() - it.stuckSince;
        const bool elevator = npc->getParentId() && npc->getRootParent() == leader->getRootParent();
        if (since > kStuck && _putForward(npc, leader, it, me, kBeside, elevator || since > kStuckForGood))
        {
            it.stuckSince = 0;
        }
    }
    _arrive(npc, it);
    return true;
}

// No trail yet, or none any more: a way to him, as far as one is known.
void Followers::_join(CreatureObject* npc, PlayerObject* leader, Following& it)
{
    layWay(&it.trail, whereIs(npc), whereIs(leader));
}

// Straight on where that is shorter: he has walked in a circle, or come back.
void Followers::_shorten(const TrailPoint& me, Following& it)
{
    const float kReach = 15.0f;
    float metres = 0.0f;
    TrailPoint at = me;
    size_t best = 0;
    float saved = 1.0f;		// not for less
    for (size_t i = 0; i < it.trail.points(); ++i)
    {
        const TrailPoint& point = it.trail.at(i);
        if (point.jump)
        {
            break;
        }
        metres += at.to(point);
        at = point;
        const float straight = me.to(point);
        if (point.room == me.room && straight < kReach && metres - straight > saved)
        {
            best = i;
            saved = metres - straight;
        }
    }
    if (best > 0 && now() >= it.looksAgain)
    {
        if (straightIsFree(me, it.trail.at(best)))
        {
            it.trail.skipTo(best);
        }
        else
        {
            it.looksAgain = now() + 1000;
        }
    }
}

// Onto his trail, nearer to him; only where nobody sees it vanish and appear, unless
// `seenOrNot`.
bool Followers::_putForward(CreatureObject* npc, PlayerObject* leader, Following& it, TrailPoint me, float behind, bool seenOrNot)
{
    size_t spot = it.trail.before(behind);
    if (spot >= it.trail.points())
    {
        // Past the elevator, beside him.
        for (spot = it.trail.points() - 1; spot > 0 && !it.trail.at(spot).jump; --spot) {}
        if (!it.trail.at(spot).jump)
        {
            return false;
        }
    }
    if (!seenOrNot && (seenAt(it.trail.at(spot)) || seenAt(me)))
    {
        return false;
    }
    it.trail.put(&me, spot);
    _moveTo(npc, me);
    LOG(INFO) << "Follower " << npc->getId() << " is brought nearer to " << leader->getId();
    return true;
}

void Followers::_moveTo(CreatureObject* npc, const TrailPoint& to)
{
    glm::vec3 place = placeOf(to);
    if (Object* building = buildingOf(to.room))
    {
        place = BuildingCollision::toBuilding(building, place);
        // On the floor, also where a step lies between two points of the trail.
        glm::vec3 floor;
        if (gBuildingCollision->nextStepInCell(building, BuildingCollision::cellIndex(building, to.room), place, place, &floor)
                && std::fabs(floor.y - place.y) < 1.0f)
        {
            place.y = floor.y;
        }
    }
    else
    {
        place.y = std::max(place.y, npc->getParentId() ? place.y : groundAt(place.x, place.z, place.y));
    }
    if (npc->getParentId() != to.room)
    {
        // Where it is now, as seen from there: it faces the way it goes.
        const glm::vec3 world = npc->getWorldPosition();
        Object* building = buildingOf(to.room);
        npc->mPosition = building ? BuildingCollision::toBuilding(building, world) : world;
    }
    npc->updatePosition(to.room, place);
}

void Followers::_arrive(CreatureObject* npc, Following& it)
{
    Object* goal = it.arriveAt ? gWorldManager->getObjectById(it.arriveAt) : NULL;
    if (!goal)
    {
        return;
    }
    const Object* mine = npc->getRootParent();
    const bool together = mine == goal->getRootParent() || (!npc->getParentId() && !goal->getParentId());
    if (mine == goal || (together && glm::distance(npc->getWorldPosition(), goal->getWorldPosition()) < kArrived))
    {
        const uint64 leader = it.leader;
        it.arriveAt = 0;
        tell("follower_arrived", npc->getId(), leader);
    }
}

CreatureObject* Followers::stray(CreatureObject* attacker, CreatureObject* target)
{
    for (const auto& entry : mFollowing)
    {
        if (entry.second.leader != target->getId() || gRandom->getRand() % kStrayOneIn != 0)
        {
            continue;
        }
        CreatureObject* npc = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(entry.first));
        // Droids and the newcomers' helper are nobody's prey, so no stray shot is for them either.
        CompanionObject* companion = dynamic_cast<CompanionObject*>(npc);
        if (npc && !npc->isDead() && (!companion || companion->isPrey()) && glm::distance(npc->getWorldPosition(), target->getWorldPosition()) < 2.0f * kFromFight
                && Sight::canSee(attacker, npc))
        {
            return npc;
        }
    }
    return NULL;
}
