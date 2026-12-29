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

#ifndef SRC_COMMON_SPACE_HAZARDS_H_
#define SRC_COMMON_SPACE_HAZARDS_H_

#include <algorithm>
#include <cmath>

#include <glm/glm.hpp>

// What is dangerous in space besides others' guns: lightning in nebulas, and what one can fly into (docs/SPACE.md, "Nebulas", "Collisions").
namespace common {

// A nebula of the client (table space_nebulas).
struct Nebula
{
    int       number = 0;       // the client's: its row in datatables/space/nebula, from 1
    glm::vec3 place = glm::vec3(0);
    float     radius = 0;
    float     strikes = 0;      // lightnings a second
    float     seconds = 0;      // so long one lasts at most
    float     minDamage = 0, maxDamage = 0;

    bool holds(const glm::vec3& at) const { return glm::distance(at, place) < radius; }
};

inline float distanceToLine(const glm::vec3& at, const glm::vec3& from, const glm::vec3& to)
{
    const glm::vec3 way = to - from;
    const float length = glm::dot(way, way);
    const float share = length > 0 ? std::max(0.0f, std::min(1.0f, glm::dot(at - from, way) / length)) : 0;
    return glm::distance(at, from + way * share);
}

// A field of asteroids: a ball, or a tube from one place to another (table space_asteroid_fields).
struct AsteroidField
{
    glm::vec3 from = glm::vec3(0), to = glm::vec3(0);
    float     radius = 0;
};

// How hard a ship has met something it has bounced off, in m/s: clients throw their own ship back by themselves and say nothing about it, but its way
// changes at once. 0: it has only turned. 'turns' is how fast it can turn (rad/s), 'seconds' how long ago the way before was.
inline float bounced(const glm::vec3& before, const glm::vec3& now, float turns, float seconds)
{
    const float was = glm::length(before), is = glm::length(now);
    if (was < 5 || is < 5)
    {
        return 0;
    }
    const float turned = std::acos(std::max(-1.0f, std::min(1.0f, glm::dot(before, now) / (was * is))));
    return turned > 0.4f + turns * seconds * 1.5f ? glm::distance(before, now) / 2 : 0;
}

// What that costs: into something that doesn't give way with 50 m/s a sixth of the hull's points, which shields and armour take first. Of two ships
// that meet the lighter one gets more: 'mine' and 'its' are the points of their hulls.
inline float crashDamage(float mine, float its, float impact)
{
    return mine > 0 && its > 0 ? mine * impact / 300 * its / (mine + its) : 0;
}
inline float crashDamage(float mine, float impact) { return mine * impact / 300; }

}  // namespace common

#endif  // SRC_COMMON_SPACE_HAZARDS_H_
