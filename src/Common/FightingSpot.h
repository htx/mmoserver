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

#ifndef SRC_COMMON_FIGHTINGSPOT_H_
#define SRC_COMMON_FIGHTINGSPOT_H_

#include <algorithm>
#include <cmath>
#include <vector>

namespace common {

// Where a creature stands in a fight (docs/COMBAT.md, "Where creatures
// stand"). A body on the ground: from its middle, how far it reaches to the
// front and to the side, in metres.
struct Body {
    float x, z;
    float front, side;
};

// From one's middle to the other's, the first with its front to the second.
inline float FrontDistance(const Body& me, const Body& target) {
    return me.front + target.side + 0.2f;
}

// The next step, `step` metres at most, of a creature that stands in its
// target or in another that fights it too: back from the target, and aside
// from the others, no further than `farthest` from the target. False if it
// has room enough. `seed` picks a way for two in the very same spot.
inline bool MakeRoom(const Body& me, const Body& target, const std::vector<Body>& others, float farthest,
                     float step, unsigned seed, float* x, float* z) {
    float goal_x = me.x, goal_z = me.z;
    auto push = [&] (const Body& other, float wanted, float share) {
        float dx = me.x - other.x, dz = me.z - other.z;
        float distance = std::sqrt(dx * dx + dz * dz);
        if (distance >= wanted) return;
        if (distance < 0.05f) {
            const float angle = static_cast<float>(seed % 628) / 100.0f;
            dx = std::cos(angle);
            dz = std::sin(angle);
        } else {
            dx /= distance;
            dz /= distance;
        }
        goal_x += dx * (wanted - distance) * share;
        goal_z += dz * (wanted - distance) * share;
    };
    push(target, FrontDistance(me, target), 1.0f);
    for (const Body& other : others) push(other, me.side + other.side, 0.6f);

    // On the ring round the target it can fight from.
    float dx = goal_x - target.x, dz = goal_z - target.z;
    const float distance = std::sqrt(dx * dx + dz * dz);
    const float nearest = std::min(FrontDistance(me, target), farthest);
    if (distance > 0.05f) {
        const float ring = std::min(std::max(distance, nearest), std::max(farthest, nearest));
        goal_x = target.x + dx * ring / distance;
        goal_z = target.z + dz * ring / distance;
    }

    dx = goal_x - me.x;
    dz = goal_z - me.z;
    const float way = std::sqrt(dx * dx + dz * dz);
    if (way < 0.2f) return false;
    const float part = std::min(step / way, 1.0f);
    *x = me.x + dx * part;
    *z = me.z + dz * part;
    return true;
}

}  // namespace common

#endif  // SRC_COMMON_FIGHTINGSPOT_H_
