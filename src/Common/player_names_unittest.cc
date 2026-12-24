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

#include "Common/PlayerNames.h"

using common::CleanName;

TEST(PlayerNamesTest, OrdinaryNamesStayAsTheyAre)
{
    EXPECT_EQ("Mira's \"best\" knife, 100% sharp!", CleanName("Mira's \"best\" knife, 100% sharp!", 127));
    EXPECT_EQ("S\xfc\xdf", CleanName("S\xfc\xdf", 127));
    EXPECT_EQ("", CleanName("", 127));
}

TEST(PlayerNamesTest, NoNameIsAReference)
{
    EXPECT_EQ("weapon_name:sword_01", CleanName("@weapon_name:sword_01", 127));
    EXPECT_EQ("weapon_name:sword_01", CleanName("@@weapon_name:sword_01", 127));
    EXPECT_EQ("weapon_name:sword_01", CleanName(" \t@ @weapon_name:sword_01", 127));
    EXPECT_EQ("", CleanName("@", 127));
}

TEST(PlayerNamesTest, NothingInvisible)
{
    EXPECT_EQ("two lines", CleanName("two\n lines\x7f", 127));
    EXPECT_EQ("nul", CleanName(std::string("n\0ul", 4), 127));
    EXPECT_EQ("spaces  inside", CleanName("  spaces  inside  ", 127));
}

TEST(PlayerNamesTest, CutToItsLength)
{
    EXPECT_EQ(std::string(127, 'x'), CleanName(std::string(300, 'x'), 127));
    // what is cut off isn't counted, and no space is left at the end
    EXPECT_EQ("abc", CleanName("@@@abc d", 4));
}

TEST(PlayerNamesTest, AReferenceIsFileAndName)
{
    EXPECT_EQ("@weapon_name:sword_01", common::NameReference("weapon_name", "sword_01"));
    EXPECT_EQ("@:", common::NameReference(nullptr, nullptr));
}

TEST(PlayerNamesTest, ReferencesInTwoParts) {
    std::string file = "f", name = "n";
    for (const char* text : {"", "@", "Mira's Knife", "a@b:c", "@weapon_name", "@:x", "@weapon_name:"}) {
        EXPECT_FALSE(common::SplitReference(text, &file, &name)) << text;
    }
    EXPECT_EQ("fn", file + name);
    ASSERT_TRUE(common::SplitReference("@weapon_name:knife_survival", &file, &name));
    EXPECT_EQ("weapon_name", file);
    EXPECT_EQ("knife_survival", name);
}

TEST(PlayerNamesTest, ReferencesAsPlainText) {
    EXPECT_EQ("Mos Eisley", common::ReadableReference("@tatooine_region_names:mos_eisley"));
    EXPECT_EQ("Theed", common::ReadableReference("@naboo_region_names:theed"));
    EXPECT_EQ("mos_eisley", common::ReadableReference("mos_eisley"));
    EXPECT_EQ("", common::ReadableReference(""));
}
