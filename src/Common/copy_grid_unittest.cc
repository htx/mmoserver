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

#include "Common/CopyGrid.h"

#include <algorithm>
#include <cmath>
#include <set>
#include <utility>

#include <gtest/gtest.h>

using common::CopyGrid;

namespace
{
// As the client's world has the corvettes: two next to each other, 150 m apart, and rows 400 m apart.
CopyGrid grid()
{
    CopyGrid copies;
    for(int i = 0; i < 48; ++i)
    {
        copies.add(600.0f + 150.0f * (i % 8), 600.0f + 400.0f * (i / 8));
    }
    return copies;
}

float apart(const CopyGrid& copies, float ax, float az, float bx, float bz)
{
    copies.toGrid(ax, az);
    copies.toGrid(bx, bz);
    return std::hypot(ax - bx, az - bz);
}
}

TEST(CopyGridTest, PlacesInOneCopyKeepTheirDistance)
{
    const CopyGrid copies = grid();
    EXPECT_NEAR(47.0f, apart(copies, 750, 600, 797, 600), 0.01f);
    EXPECT_NEAR(218.0f, apart(copies, 750, 536, 750, 754), 0.01f);
}

TEST(CopyGridTest, CopiesAreFarFromEachOther)
{
    const CopyGrid copies = grid();
    // wall to wall, 54 m in the world
    EXPECT_GT(apart(copies, 648, 600, 702, 600), 4 * 410.0f);
    EXPECT_GT(apart(copies, 600, 754, 600, 936), 4 * 410.0f);
}

// A ship is 218 m long and 96 wide: all of it is in one cell of the grid, and no two in the same.
TEST(CopyGridTest, EachHasACellOfItsOwn)
{
    const CopyGrid copies = grid();
    std::set<std::pair<int, int>> cells;
    for(int i = 0; i < 48; ++i)
    {
        std::set<std::pair<int, int>> mine;
        for(const auto& corner : {std::make_pair(-48.0f, -64.0f), std::make_pair(48.0f, 154.0f)})
        {
            float x = 600.0f + 150.0f * (i % 8) + corner.first, z = 600.0f + 400.0f * (i / 8) + corner.second;
            copies.toGrid(x, z);
            const std::pair<int, int> cell(static_cast<int>(x + 8200) / 410, static_cast<int>(z + 8200) / 410);
            EXPECT_LT(std::max(cell.first, cell.second), 410);
            mine.insert(cell);
        }
        EXPECT_EQ(1u, mine.size());
        cells.insert(mine.begin(), mine.end());
    }
    EXPECT_EQ(48u, cells.size());
}

TEST(CopyGridTest, WithoutCopiesNothingChanges)
{
    float x = 123, z = -456;
    CopyGrid().toGrid(x, z);
    EXPECT_FLOAT_EQ(123, x);
    EXPECT_FLOAT_EQ(-456, z);
}
