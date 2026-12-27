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

#include "Common/ShipFlight.h"

#include <gtest/gtest.h>

using namespace common;

namespace {
void Near(const glm::vec3& want, const glm::vec3& is, float tolerance)
{
    EXPECT_NEAR(want.x, is.x, tolerance);
    EXPECT_NEAR(want.y, is.y, tolerance);
    EXPECT_NEAR(want.z, is.z, tolerance);
}
}  // namespace

TEST(ShipFlightTest, MovementGoesThroughTheMessage)
{
    ShipMovement m;
    m.number = 4711;
    m.rotation = glm::normalize(glm::quat(0.5f, -0.4f, 0.7f, 0.1f));
    m.place = glm::vec3(2311, -5872, 1865);
    m.velocity = glm::vec3(-31, 12, 40);
    m.turning = glm::vec3(0.5f, -1.2f, 0);
    m.time = 123456789;
    uint8_t bytes[ShipMovement::kSize];
    m.write(bytes);
    ShipMovement r;
    r.read(bytes);
    EXPECT_EQ(4711, r.number);
    EXPECT_EQ(123456789u, r.time);
    Near(m.place, r.place, 0.25f);
    Near(m.velocity, r.velocity, 1.0f);
    Near(m.turning, r.turning, 0.02f);
    EXPECT_NEAR(1, std::fabs(glm::dot(m.rotation, r.rotation)), 0.001f);
}

// The bytes of the original client's own message, taken apart by hand.
TEST(ShipFlightTest, MovementIsWhereTheClientExpectsIt)
{
    ShipMovement m;
    m.number = 0x0102;
    m.place = glm::vec3(8000, -8000, 0);
    m.velocity = glm::vec3(0, 0, -10);
    m.time = 0x0A0B0C0D;
    uint8_t b[ShipMovement::kSize];
    m.write(b);
    const uint8_t want[ShipMovement::kSize] = {0x02, 0x01, 127, 0, 0, 0, 0xFF, 0x7F, 0x01, 0x80, 0, 0, 0x80, 0x02, 0x00, 0x20, 0, 0, 0, 0x0D, 0x0C, 0x0B, 0x0A};
    for (int i = 0; i < 23; ++i) EXPECT_EQ(want[i], b[i]) << i;
}

TEST(ShipFlightTest, BoltsGoThroughTheMessage)
{
    ShipBolt s;
    s.number = 7;
    s.weapon = 1;
    s.projectile = 12;
    s.place = glm::vec3(-100, 200, 300);
    s.way = glm::normalize(glm::vec3(1, 2, -3));
    s.time = 99;
    uint8_t bytes[ShipBolt::kSize];
    s.write(bytes);
    ShipBolt r;
    r.read(bytes);
    EXPECT_EQ(7, r.number);
    EXPECT_EQ(1, r.weapon);
    EXPECT_EQ(12, r.projectile);
    EXPECT_EQ(112, r.aimedAt);
    EXPECT_EQ(99u, r.time);
    Near(s.place, r.place, 0.25f);
    Near(s.way, r.way, 0.001f);
}

TEST(ShipFlightTest, TheNoseTurnsNoFasterThanItMay)
{
    glm::quat q(1, 0, 0, 0);
    Near(glm::vec3(0, 0, 1), noseOf(q), 0.001f);
    q = turnNose(q, glm::vec3(1, 0, 0), 0.5f);
    EXPECT_NEAR(0.5f, std::acos(noseOf(q).z), 0.001f);
    for (int i = 0; i < 10; ++i) q = turnNose(q, glm::vec3(1, 0, 0), 0.5f);
    Near(glm::vec3(1, 0, 0), noseOf(q), 0.001f);
    // also when it is right behind
    q = turnNose(glm::quat(1, 0, 0, 0), glm::vec3(0, 0, -1), 0.3f);
    EXPECT_NEAR(0.3f, std::acos(noseOf(q).z), 0.001f);
}

TEST(ShipFlightTest, AShipTurnsBestAtAThirdOfItsSpeed)
{
    // as recorded
    EXPECT_FLOAT_EQ(0.1f, shipTurnShare(0, 1));
    EXPECT_FLOAT_EQ(0.8f, shipTurnShare(0.25f, 0.1f));
    EXPECT_FLOAT_EQ(0.9f, shipTurnShare(0.5f, 0.1f));
    EXPECT_FLOAT_EQ(0.7f, shipTurnShare(0.75f, 0.1f));
    EXPECT_FLOAT_EQ(0.5f, shipTurnShare(1, 0.1f));
    EXPECT_FLOAT_EQ(1, shipTurnShare(1.0f / 3));
    // faster than it can
    EXPECT_FLOAT_EQ(0.5f, shipTurnShare(1.4f));
    // not this and that for a little more or less speed
    EXPECT_FLOAT_EQ(0.9f, shipTurnShare(0.31f, 0.9f));
    EXPECT_FLOAT_EQ(0.9f, shipTurnShare(0.28f, 0.9f));
    EXPECT_FLOAT_EQ(0.7f, shipTurnShare(0.23f, 0.9f));
}

TEST(ShipFlightTest, BoltsHitWhatTheyMeet)
{
    const glm::vec3 from(0), at(0, 0, 500), velocity(40, 0, 0);
    const glm::vec3 aim = leadTarget(from, at, velocity, 600);
    const glm::vec3 bolt = glm::normalize(aim - from) * 600.0f;
    EXPECT_NEAR(0.83f, boltHits(from, bolt, 1, at, velocity, 5), 0.02f);
    EXPECT_LT(boltHits(from, glm::vec3(0, 0, 600), 1, at, velocity, 5), 0);
    EXPECT_LT(boltHits(from, bolt, 0.5f, at, velocity, 5), 0);
    EXPECT_FLOAT_EQ(0, boltHits(from, bolt, 1, glm::vec3(1, 0, 0), velocity, 5));
}
