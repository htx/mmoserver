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

#include "Common/SchematicRules.h"

#include <set>

#include <gtest/gtest.h>

#include "Common/LootDice.h"

using common::SchematicBook;

namespace {
const uint32_t kApron = 11, kBelt = 12, kTool = 13;
}

TEST(SchematicRulesTest, AUseLessUntilItIsGone)
{
    SchematicBook book;
    book.learn(kBelt, 3);
    EXPECT_TRUE(book.knows(kBelt));
    EXPECT_FALSE(book.knows(kApron));
    book.used(kBelt, 2);
    EXPECT_EQ(2, book.usesOf(kBelt));
    book.used(kBelt, 1);
    book.used(kBelt, 0);
    EXPECT_FALSE(book.knows(kBelt));
    EXPECT_EQ(0, book.usesOf(kBelt));
    // and it can be learned again
    book.learn(kBelt, 3);
    EXPECT_EQ(3, book.usesOf(kBelt));
}

TEST(SchematicRulesTest, WithoutALimitItStays)
{
    SchematicBook book;
    book.learn(kTool, SchematicBook::kNoLimit);
    book.used(kTool, 0);
    EXPECT_TRUE(book.knows(kTool));
    EXPECT_EQ(SchematicBook::kNoLimit, book.usesOf(kTool));
}

TEST(SchematicRulesTest, OneWithoutUsesIsNotLearned)
{
    // the last use is taken, but what it was for isn't made yet
    SchematicBook book;
    book.learn(kBelt, 0);
    EXPECT_FALSE(book.knows(kBelt));
}

TEST(SchematicRulesTest, WaitsForTheSkill)
{
    SchematicBook book;
    book.learn(kBelt, 3);
    book.learn(kTool, SchematicBook::kNoLimit);
    EXPECT_EQ(std::vector<uint32_t>({kTool}), book.usable([] (uint32_t schematic) { return schematic == kTool; }));
    EXPECT_EQ(3, book.usesOf(kBelt));
    EXPECT_EQ(std::vector<uint32_t>({kBelt, kTool}), book.usable([] (uint32_t) { return true; }));
}

TEST(SchematicRulesTest, ChancePicksWhatHeHasNot)
{
    common::LootDice dice(7);
    std::set<uint32_t> has, seen;
    const std::vector<uint32_t> taught = {1, 2, 3, 4};
    const auto knows = [&has] (uint32_t schematic) { return has.count(schematic) != 0; };
    for (int i = 0; i < 200; ++i)
    {
        seen.insert(common::PickSchematic(taught, knows, dice));
    }
    EXPECT_EQ(std::set<uint32_t>({1, 2, 3, 4}), seen);
    for (size_t left = 4; left; --left)
    {
        const uint32_t next = common::PickSchematic(taught, knows, dice);
        EXPECT_NE(0u, next);
        EXPECT_TRUE(has.insert(next).second);
    }
    EXPECT_EQ(0u, common::PickSchematic(taught, knows, dice));
    EXPECT_EQ(0u, common::PickSchematic({}, knows, dice));
}
