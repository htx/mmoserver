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

#include "Common/RoomSight.h"

#include <gtest/gtest.h>

using common::LayoutCell;
using common::LayoutLink;
using common::LayoutPoint;
using common::LayoutPortal;
using common::LayoutTriangle;
using common::PortalLayout;
using common::SeesThroughRooms;

namespace {

// An upright wall, 3 m high, from one point on the ground to another.
void Wall(LayoutCell* cell, float x1, float z1, float x2, float z2)
{
    const LayoutPoint a {x1, 0, z1}, b {x2, 0, z2}, c {x2, 3, z2}, d {x1, 3, z1};
    cell->collision.push_back(LayoutTriangle{a, b, c});
    cell->collision.push_back(LayoutTriangle{a, c, d});
}

// A way through at a height of z, from x = 4 to 6.
LayoutPortal Door(float z)
{
    return LayoutPortal{{{4, 0, z}, {6, 0, z}, {6, 2.5f, z}, {4, 2.5f, z}}};
}

// Three rooms of 10 x 10 m behind each other, from the front door at z = 0 to
// the back wall at z = 30, their doors in one line; the last opening is a
// window (nobody walks through it). The first room has a pillar.
PortalLayout ThreeRooms()
{
    PortalLayout house;
    house.portals = {Door(0), Door(10), Door(20)};
    house.cells.resize(4);
    house.cells[0].links = {LayoutLink{0, 1, true}};
    house.cells[1].links = {LayoutLink{0, 0, true}, LayoutLink{1, 2, true}};
    house.cells[2].links = {LayoutLink{1, 1, true}, LayoutLink{2, 3, false}};
    house.cells[3].links = {LayoutLink{2, 2, false}};
    for (int room = 1; room <= 3; ++room)
    {
        const float z = 10.0f * float(room - 1);
        LayoutCell* cell = &house.cells[size_t(room)];
        Wall(cell, 0, z, 0, z + 10);
        Wall(cell, 10, z, 10, z + 10);
        Wall(cell, 0, z, 4, z);
        Wall(cell, 6, z, 10, z);
        Wall(cell, 0, z + 10, room == 3 ? 10 : 4, z + 10);
        Wall(cell, 6, z + 10, 10, z + 10);
    }
    Wall(&house.cells[1], 7, 5, 9, 5);
    return house;
}

LayoutPoint At(float x, float z) { return LayoutPoint {x, 1.5f, z}; }

}  // namespace

TEST(RoomSightTest, SeesAcrossARoomButNotThroughWhatStandsInIt) {
    const PortalLayout house = ThreeRooms();
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(2, 2), 1, At(2, 8)));
    EXPECT_FALSE(SeesThroughRooms(house, 1, At(8, 2), 1, At(8, 8)));
}

TEST(RoomSightTest, SeesThroughADoorButNotThroughTheWallBesideIt) {
    const PortalLayout house = ThreeRooms();
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(5, 5), 2, At(5, 15)));
    EXPECT_TRUE(SeesThroughRooms(house, 2, At(5, 15), 1, At(5, 5)));
    EXPECT_FALSE(SeesThroughRooms(house, 1, At(1, 5), 2, At(1, 15)));
}

TEST(RoomSightTest, SeesThroughSeveralDoorsAndAWindow) {
    const PortalLayout house = ThreeRooms();
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(5, 5), 3, At(5, 25)));
    EXPECT_FALSE(SeesThroughRooms(house, 1, At(5, 5), 3, At(9, 25)));
}

TEST(RoomSightTest, TellsWhereTheLineComesInFromOutdoors) {
    const PortalLayout house = ThreeRooms();
    float door = -1.0f;
    EXPECT_TRUE(SeesThroughRooms(house, 0, At(5, -10), 1, At(5, 10 - 1), &door));
    EXPECT_NEAR(10.0f / 19.0f, door, 0.001f);
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(5, 5), 0, At(5, -5), &door));
    EXPECT_NEAR(0.5f, door, 0.001f);
    EXPECT_FALSE(SeesThroughRooms(house, 0, At(1, -10), 1, At(1, 5), &door));
}

TEST(RoomSightTest, WhoeverStandsInADoorwayIsOnBothSidesOfIt) {
    const PortalLayout house = ThreeRooms();
    // Told to be in the second room still, but a hand's width into the first.
    EXPECT_TRUE(SeesThroughRooms(house, 2, At(5, 9.8f), 1, At(2, 2)));
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(2, 2), 2, At(5, 9.8f)));
    // The same outside the front door: outdoors is then all of the line.
    float door = -1.0f;
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(5, -0.2f), 0, At(5, -8), &door));
    EXPECT_FLOAT_EQ(0.0f, door);
    // Further away the cell counts.
    EXPECT_FALSE(SeesThroughRooms(house, 2, At(5, 8), 1, At(2, 2)));
}

TEST(RoomSightTest, WhatIsntKnownHidesNobody) {
    const PortalLayout house = ThreeRooms();
    EXPECT_TRUE(SeesThroughRooms(house, -1, At(1, 5), 2, At(1, 15)));
    EXPECT_TRUE(SeesThroughRooms(house, 1, At(1, 5), 9, At(1, 15)));
    EXPECT_TRUE(SeesThroughRooms(PortalLayout(), 1, At(1, 5), 2, At(1, 15)));
}
