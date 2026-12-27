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

#include <gtest/gtest.h>

#include "Common/Hyperspace.h"

using namespace common;

TEST(HyperspaceTest, FourQuartersThenFiveNumbers)
{
    EXPECT_EQ(HyperspaceStep_Begin, hyperspaceStep(0));
    EXPECT_EQ(0, hyperspaceStep(4999));
    EXPECT_EQ(1, hyperspaceStep(5000));
    EXPECT_EQ(3, hyperspaceStep(19999));
    EXPECT_EQ(HyperspaceStep_Ready, hyperspaceStep(20000));
    EXPECT_EQ(5, hyperspaceStep(21000));
    EXPECT_EQ(7, hyperspaceStep(23999));
    EXPECT_EQ(HyperspaceStep_Gone, hyperspaceStep(24000));
    EXPECT_EQ(HyperspaceStep_Gone, hyperspaceStep(1000000));
}

TEST(HyperspaceTest, SevenSecondsLaterItIsThere)
{
    EXPECT_FALSE(isThroughHyperspace(24000));
    EXPECT_FALSE(isThroughHyperspace(30999));
    EXPECT_TRUE(isThroughHyperspace(31000));
}
