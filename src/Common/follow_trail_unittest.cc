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

#include "Common/FollowTrail.h"

#include <gtest/gtest.h>

using common::FollowTrail;
using common::TrailPoint;

namespace {
TrailPoint At(float x, float z, uint64_t room = 0, bool jump = false)
{
    return TrailPoint{x, 0.0f, z, room, jump};
}
}  // namespace

// Round a corner as the leader went, not across.
TEST(FollowTrailTest, WalksWhereTheLeaderWalked)
{
    FollowTrail trail;
    for (int i = 0; i <= 10; ++i) trail.add(At(float(i), 0));
    for (int i = 1; i <= 10; ++i) trail.add(At(10, float(i)));
    TrailPoint me = At(0, 0);
    EXPECT_NEAR(20.0f, trail.length(me), 0.6f);
    ASSERT_TRUE(trail.walk(&me, 9.5f));
    EXPECT_NEAR(9.5f, me.x, 0.1f);
    EXPECT_NEAR(0.0f, me.z, 0.1f);
    ASSERT_TRUE(trail.walk(&me, 100.0f));
    EXPECT_NEAR(10.0f, me.x, 0.01f);
    EXPECT_NEAR(10.0f, me.z, 0.01f);
    EXPECT_NEAR(0.0f, trail.length(me), 0.01f);
}

// Also when he turned between two of the points that are kept.
TEST(FollowTrailTest, KeepsEveryBend)
{
    FollowTrail trail;
    for (const TrailPoint& p : {At(0, 0), At(1.2f, 0), At(2.2f, 0), At(2.2f, 1), At(2.2f, 2.4f), At(3.4f, 2.4f)}) trail.add(p);
    TrailPoint me = At(0, 0);
    EXPECT_NEAR(5.8f, trail.length(me), 0.05f);
    trail.walk(&me, 2.2f);
    EXPECT_NEAR(2.2f, me.x, 0.05f);
    EXPECT_NEAR(0.0f, me.z, 0.05f);
}

// Into the other room where he went into it, and not before.
TEST(FollowTrailTest, ChangesRoomsAtTheDoor)
{
    FollowTrail trail;
    trail.add(At(0, 0));
    trail.add(At(5, 0));
    trail.add(At(5.8f, 0));
    trail.add(At(6, 0, 77));
    trail.add(At(9, 0, 77));
    TrailPoint me = At(0, 0);
    trail.walk(&me, 5.9f);
    EXPECT_EQ(0u, me.room);
    trail.walk(&me, 0.2f);
    EXPECT_EQ(77u, me.room);
}

TEST(FollowTrailTest, StopsAtAnElevator)
{
    FollowTrail trail;
    trail.add(At(0, 0, 5));
    trail.add(At(4, 0, 5));
    trail.add(At(4, 60, 6, true));
    trail.add(At(8, 60, 6));
    TrailPoint me = At(0, 0, 5);
    EXPECT_NEAR(8.0f + FollowTrail::kJump, trail.length(me), 0.1f);  // not the 60 m of the ride
    EXPECT_FALSE(trail.walk(&me, 50.0f));
    EXPECT_NEAR(4.0f, me.x, 0.01f);
    EXPECT_FALSE(trail.walk(&me, 1.0f));
    ASSERT_LT(trail.before(3.0f), trail.points());
    trail.put(&me, trail.before(3.0f));
    EXPECT_EQ(6u, me.room);
    EXPECT_TRUE(trail.walk(&me, 50.0f));
    EXPECT_NEAR(8.0f, me.x, 0.01f);
}

TEST(FollowTrailTest, GoesBackTheWayItCame)
{
    FollowTrail trail;
    for (int i = 0; i <= 20; ++i) trail.add(At(float(i), 0));
    TrailPoint me = At(0, 0);
    trail.walk(&me, 16.0f);
    ASSERT_TRUE(trail.back(&me, 6.0f));
    EXPECT_NEAR(10.0f, me.x, 0.1f);
    EXPECT_NEAR(10.0f, trail.length(me), 0.1f);
    trail.walk(&me, 8.0f);
    EXPECT_NEAR(18.0f, me.x, 0.1f);
    EXPECT_FALSE(trail.back(&me, 100.0f));
}

TEST(FollowTrailTest, IsBroughtNearer)
{
    FollowTrail trail;
    for (int i = 0; i <= 80; ++i) trail.add(At(float(i), 0));
    TrailPoint me = At(0, 0);
    const size_t spot = trail.before(25.0f);
    ASSERT_LT(spot, trail.points());
    trail.put(&me, spot);
    EXPECT_NEAR(54.5f, me.x, 1.1f);
    EXPECT_NEAR(80.0f - me.x, trail.length(me), 0.1f);
}
