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

#include "Common/TimedStates.h"

#include <gtest/gtest.h>

using common::TimedStates;

namespace {

const uint64_t kStunned = 0x1000;
const uint64_t kBlinded = 0x2000;

TEST(TimedStatesTest, AStateEndsOnceAtItsTime)
{
    TimedStates states;
    states.Set(1, kStunned, 1000);
    EXPECT_TRUE(states.TakeExpired(999).empty());

    std::vector<TimedStates::Entry> expired = states.TakeExpired(1000);
    ASSERT_EQ(1u, expired.size());
    EXPECT_EQ(1u, expired[0].creatureId);
    EXPECT_EQ(kStunned, expired[0].state);
    EXPECT_TRUE(states.TakeExpired(5000).empty());
}

TEST(TimedStatesTest, StatesAndCreaturesEndOnTheirOwn)
{
    TimedStates states;
    states.Set(1, kStunned, 1000);
    states.Set(1, kBlinded, 2000);
    states.Set(2, kStunned, 3000);

    EXPECT_EQ(1u, states.TakeExpired(1500).size());
    std::vector<TimedStates::Entry> expired = states.TakeExpired(2500);
    ASSERT_EQ(1u, expired.size());
    EXPECT_EQ(kBlinded, expired[0].state);
    expired = states.TakeExpired(3000);
    ASSERT_EQ(1u, expired.size());
    EXPECT_EQ(2u, expired[0].creatureId);
}

TEST(TimedStatesTest, ARenewedStateLastsUntilTheLaterEnd)
{
    TimedStates states;
    states.Set(1, kStunned, 1000);
    states.Set(1, kStunned, 3000);
    states.Set(1, kStunned, 2000);

    EXPECT_TRUE(states.TakeExpired(2999).empty());
    EXPECT_EQ(1u, states.TakeExpired(3000).size());
}

TEST(TimedStatesTest, ADroppedCreatureStartsAnew)
{
    TimedStates states;
    states.Set(1, kStunned, 9000);
    states.Set(2, kStunned, 9000);
    states.Drop(1);

    // the old, longer time doesn't count for the next stun
    states.Set(1, kStunned, 1000);
    std::vector<TimedStates::Entry> expired = states.TakeExpired(1000);
    ASSERT_EQ(1u, expired.size());
    EXPECT_EQ(1u, expired[0].creatureId);
    EXPECT_EQ(1u, states.TakeExpired(9000).size());
}

TEST(TimedStatesTest, OneStateCanEndBeforeItsTime)
{
    TimedStates states;
    states.Set(1, kStunned, 2000);
    states.Set(1, kBlinded, 3000);
    states.Set(2, kStunned, 4000);
    EXPECT_EQ(2000u, states.Ends(1, kStunned));
    EXPECT_EQ(0u, states.Ends(2, kBlinded));

    states.End(1, kStunned);
    states.End(3, kStunned);
    EXPECT_EQ(0u, states.Ends(1, kStunned));
    EXPECT_EQ(3000u, states.Ends(1, kBlinded));
    EXPECT_EQ(4000u, states.Ends(2, kStunned));
    EXPECT_TRUE(states.TakeExpired(2500).empty());
}

}  // namespace
