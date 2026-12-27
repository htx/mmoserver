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

#ifndef SRC_COMMON_SHIP_ORDNANCE_H_
#define SRC_COMMON_SHIP_ORDNANCE_H_

#include <algorithm>

#include <glm/glm.hpp>

#include "Common/ShipFlight.h"

namespace common {

// A kind of missile (table ship_missiles: the client's datatables/space/missiles.iff).
struct MissileKind
{
    float minSeconds = 1, maxSeconds = 5;
    float speed = 100;                          // m/s
    float counterFactor = 1;
    float lockSeconds = 2, lockAngle = 15;      // degrees off the nose
    float difficulty = 50;

    // So far it gets.
    float reach() const { return speed * maxSeconds; }
};

// How long it flies to something that keeps its way. The clients are told that when it is launched, and show it arriving then: it can't be changed later.
inline float missileSeconds(const MissileKind& kind, const glm::vec3& from, const glm::vec3& at, const glm::vec3& velocity)
{
    const float far = glm::distance(from, leadTarget(from, at, velocity, kind.speed));
    return std::max(kind.minSeconds, std::min(kind.maxSeconds, kind.speed > 0 ? far / kind.speed : kind.maxSeconds));
}

// Whether it gets to something that is there when its time is up: who has flown further away than it could follow is not hit.
inline bool missileArrives(const MissileKind& kind, const glm::vec3& from, const glm::vec3& at, float radius)
{
    return glm::distance(from, at) <= kind.reach() + radius;
}

// Whether a countermeasure throws it off. 'effectiveness' is a number between the least and the most of the countermeasure.
inline bool isMissileCountered(const MissileKind& kind, float effectiveness) { return effectiveness * kind.counterFactor > kind.difficulty; }

}  // namespace common

#endif  // SRC_COMMON_SHIP_ORDNANCE_H_
