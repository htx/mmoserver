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

#ifndef SRC_COMMON_SHIP_FLIGHT_H_
#define SRC_COMMON_SHIP_FLIGHT_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>

#include <glm/glm.hpp>
#include <glm/gtc/quaternion.hpp>

namespace common {

// A system reaches so far each way from its middle: what the client's messages can name.
constexpr float kSpaceEdge = 8000.0f;

// How much of its yaw and pitch a ship has at a share of its top speed: a tenth while it stands, all of it at a third, half at full speed.
// The client doesn't work that out, it is told anew when it changes (a recording: 0.1, 0.8, 0.9, 0.7 and 0.5 at 0, 25, 50, 75 and 100 %; what is
// between is reconstructed). Rolling is the same at every speed.
inline float shipTurnShare(float speed)
{
    constexpr float kBest = 1.0f / 3;
    speed = std::max(0.0f, std::min(1.0f, speed));
    return speed < kBest ? 0.1f + 0.9f * speed / kBest : 1.0f - 0.5f * (speed - kBest) / (1 - kBest);
}

// As the client is told it. It keeps what it was told before ('told') until it is well off that: a ship loses some speed in a turn, and would be told
// this and that in turns.
inline float shipTurnShare(float speed, float told)
{
    const float share = shipTurnShare(speed);
    return std::abs(share - told) < 0.08f ? told : std::round(share * 10) / 10;
}

namespace ship_wire {
constexpr float kPlaceStep = kSpaceEdge / 32767.0f;
constexpr float kSpeedSteps = 64.0f;
constexpr float kRateStep = 1.57079633f / 127.0f;

inline int16_t shortOf(float v) { return static_cast<int16_t>(std::lround(std::max(-32767.0f, std::min(32767.0f, v)))); }
inline int8_t smallOf(float v) { return static_cast<int8_t>(std::lround(std::max(-127.0f, std::min(127.0f, v)))); }

template <typename T> inline void put(uint8_t*& to, T v) { std::memcpy(to, &v, sizeof(T)); to += sizeof(T); }
template <typename T> inline T take(const uint8_t*& from) { T v; std::memcpy(&v, from, sizeof(T)); from += sizeof(T); return v; }

inline void putPlace(uint8_t*& to, const glm::vec3& p)
{
    put(to, shortOf(p.x / kPlaceStep));
    put(to, shortOf(p.y / kPlaceStep));
    put(to, shortOf(p.z / kPlaceStep));
}
inline glm::vec3 takePlace(const uint8_t*& from)
{
    const float x = take<int16_t>(from), y = take<int16_t>(from), z = take<int16_t>(from);
    return glm::vec3(x, y, z) * kPlaceStep;
}
}  // namespace ship_wire

// Where a ship is and how it moves, as both sides tell each other (message 0x76026FB9, docs/SPACE.md):
//   uint16 its number in the zone, int8 x 4 the rotation w x y z in 127ths, int16 x 3 the place,
//   int16 the speed in 64ths of m/s, uint16 which way (bits 15 to 13 the signs of x y z, then what x, 7 bits,
//   and y, 6 bits, are of x + y + z in 63rds), int8 x 3 how fast it turns (yaw, pitch, roll),
//   uint32 the zone's clock in ms.
struct ShipMovement
{
    static constexpr int kSize = 23;

    uint16_t  number = 0;
    glm::quat rotation = glm::quat(1, 0, 0, 0);
    glm::vec3 place = glm::vec3(0);
    glm::vec3 velocity = glm::vec3(0);          // m/s
    glm::vec3 turning = glm::vec3(0);           // yaw, pitch, roll: rad/s
    uint32_t  time = 0;

    void write(uint8_t* to) const
    {
        using namespace ship_wire;
        put(to, number);
        put(to, smallOf(rotation.w * 127));
        put(to, smallOf(rotation.x * 127));
        put(to, smallOf(rotation.y * 127));
        put(to, smallOf(rotation.z * 127));
        putPlace(to, place);
        put(to, shortOf(glm::length(velocity) * kSpeedSteps));
        const glm::vec3 a = glm::abs(velocity);
        const float sum = a.x + a.y + a.z;
        uint16_t way = static_cast<uint16_t>((velocity.x < 0 ? 0x8000 : 0) | (velocity.y < 0 ? 0x4000 : 0) | (velocity.z < 0 ? 0x2000 : 0));
        if (sum > 0.0001f)
        {
            const int x = static_cast<int>(63 * a.x / sum + 0.5f);
            const int y = std::min(static_cast<int>(63 * a.y / sum + 0.5f), 63 - x);
            way = static_cast<uint16_t>(way | (x << 6) | y);
        }
        put(to, way);
        put(to, smallOf(turning.x / kRateStep));
        put(to, smallOf(turning.y / kRateStep));
        put(to, smallOf(turning.z / kRateStep));
        put(to, time);
    }

    void read(const uint8_t* from)
    {
        using namespace ship_wire;
        number = take<uint16_t>(from);
        const float w = take<int8_t>(from), x = take<int8_t>(from), y = take<int8_t>(from), z = take<int8_t>(from);
        const glm::quat q(w, x, y, z);
        rotation = glm::length(q) < 1 ? glm::quat(1, 0, 0, 0) : glm::normalize(q);
        place = takePlace(from);
        const float speed = take<int16_t>(from) / kSpeedSteps;
        const uint16_t way = take<uint16_t>(from);
        glm::vec3 d(static_cast<float>((way >> 6) & 127), static_cast<float>(way & 63), 0);
        d.z = std::max(0.0f, 63 - d.x - d.y);
        if (way & 0x8000) d.x = -d.x;
        if (way & 0x4000) d.y = -d.y;
        if (way & 0x2000) d.z = -d.z;
        const float length = glm::length(d);
        velocity = length > 0 ? d * (speed / length) : glm::vec3(0);
        turning.x = take<int8_t>(from) * kRateStep;
        turning.y = take<int8_t>(from) * kRateStep;
        turning.z = take<int8_t>(from) * kRateStep;
        time = take<uint32_t>(from);
    }
};

// A ship fires a bolt (message 0xB88AF9A5), both ways as well:
//   uint16 its number, uint8 the weapon (0 is slot weapon_0), uint8 the bolt (projectile/projectile.iff),
//   uint8 the slot it is meant for (112: none), int16 x 3 from where, int16 x 3 which way (32767 is 1), uint32 the clock.
struct ShipBolt
{
    static constexpr int kSize = 21;

    uint16_t  number = 0;
    uint8_t   weapon = 0, projectile = 0, aimedAt = 112;
    glm::vec3 place = glm::vec3(0), way = glm::vec3(0, 0, 1);
    uint32_t  time = 0;

    void write(uint8_t* to) const
    {
        using namespace ship_wire;
        put(to, number);
        put(to, weapon);
        put(to, projectile);
        put(to, aimedAt);
        putPlace(to, place);
        put(to, shortOf(way.x * 32767));
        put(to, shortOf(way.y * 32767));
        put(to, shortOf(way.z * 32767));
        put(to, time);
    }

    void read(const uint8_t* from)
    {
        using namespace ship_wire;
        number = take<uint16_t>(from);
        weapon = take<uint8_t>(from);
        projectile = take<uint8_t>(from);
        aimedAt = take<uint8_t>(from);
        place = takePlace(from);
        const float x = take<int16_t>(from), y = take<int16_t>(from), z = take<int16_t>(from);
        way = glm::vec3(x, y, z) / 32767.0f;
        time = take<uint32_t>(from);
    }
};

inline glm::vec3 noseOf(const glm::quat& rotation) { return rotation * glm::vec3(0, 0, 1); }

// Turns the nose towards 'way' (length 1), at most by 'angle'.
inline glm::quat turnNose(const glm::quat& rotation, const glm::vec3& way, float angle)
{
    const glm::vec3 nose = noseOf(rotation);
    const float off = std::acos(std::max(-1.0f, std::min(1.0f, glm::dot(nose, way))));
    if (off < 0.0001f)
    {
        return rotation;
    }
    glm::vec3 axis = glm::cross(nose, way);
    if (glm::length(axis) < 0.0001f)
    {
        axis = rotation * glm::vec3(0, 1, 0);   // right behind: over its left shoulder
    }
    return glm::normalize(glm::angleAxis(std::min(off, angle), glm::normalize(axis)) * rotation);
}

// Where to aim so that a bolt of that speed meets something that flies on as it does now.
inline glm::vec3 leadTarget(const glm::vec3& from, const glm::vec3& at, const glm::vec3& velocity, float boltSpeed)
{
    glm::vec3 there = at;
    for (int i = 0; i < 3 && boltSpeed > 1; ++i)
    {
        there = at + velocity * (glm::distance(from, there) / boltSpeed);
    }
    return there;
}

// How near a bolt comes to something of that size on its way, both flying straight: when it hits
// (seconds from now), or below 0 when it misses.
inline float boltHits(const glm::vec3& from, const glm::vec3& boltVelocity, float seconds, const glm::vec3& at, const glm::vec3& velocity, float radius)
{
    const glm::vec3 between = from - at, speed = boltVelocity - velocity;
    const float a = glm::dot(speed, speed), b = glm::dot(between, speed), c = glm::dot(between, between) - radius * radius;
    if (c <= 0)
    {
        return 0;
    }
    const float inside = b * b - a * c;
    if (a < 0.0001f || inside < 0)
    {
        return -1;
    }
    const float when = (-b - std::sqrt(inside)) / a;
    return when >= 0 && when <= seconds ? when : -1;
}

}  // namespace common

#endif  // SRC_COMMON_SHIP_FLIGHT_H_
