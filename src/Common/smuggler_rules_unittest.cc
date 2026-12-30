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

#include "Common/SmugglerRules.h"

#include <gtest/gtest.h>

using namespace common;

namespace {
SmugglerSettings Usual()
{
    SmugglerSettings rules;
    for (const auto& one : std::map<std::string, double>{ {"feign_base", 30}, {"feign_enemy", 5}, {"evade_novice", 15}, {"evade_box", 15}, {"evade_master", 20},
            {"fine_base", 500}, {"fine_thing", 250}, {"fine_most", 5000} })
    {
        rules.set(one.first, one.second);
    }
    return rules;
}
}

TEST(SmugglerRulesTest, FeigningIsHarderAmongMany)
{
    EXPECT_DOUBLE_EQ(75, FeignChance(Usual(), 45, 1));
    EXPECT_DOUBLE_EQ(75, FeignChance(Usual(), 45, 0));
    EXPECT_DOUBLE_EQ(60, FeignChance(Usual(), 45, 4));
    EXPECT_DOUBLE_EQ(95, FeignChance(Usual(), 70, 1));
    EXPECT_DOUBLE_EQ(5, FeignChance(Usual(), 0, 20));
}

TEST(SmugglerRulesTest, WhoEvadesASearch)
{
    EXPECT_DOUBLE_EQ(0, EvadeChance(Usual(), false, 0, false));
    EXPECT_DOUBLE_EQ(15, EvadeChance(Usual(), true, 0, false));
    EXPECT_DOUBLE_EQ(75, EvadeChance(Usual(), true, 4, false));
    EXPECT_DOUBLE_EQ(95, EvadeChance(Usual(), true, 4, true));
}

TEST(SmugglerRulesTest, TheFine)
{
    EXPECT_EQ(0, SearchFine(Usual(), 0));
    EXPECT_EQ(750, SearchFine(Usual(), 1));
    EXPECT_EQ(5000, SearchFine(Usual(), 40));
}
