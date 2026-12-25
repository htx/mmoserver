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


#include "Common/ItemColors.h"

#include <gtest/gtest.h>

#include <vector>

namespace {

using namespace common;

std::string Text(std::vector<std::pair<uint32_t, uint32_t>> colors) {
    uint16_t values[kColorVariablesEnd] = {};
    for (const auto& color : colors) values[color.first] = static_cast<uint16_t>(color.second);
    return CustomizationText(values, kColorVariablesEnd);
}

TEST(ItemColorsTests, NothingChosenIsNoText) {
    EXPECT_EQ("", Text({}));
}

TEST(ItemColorsTests, EachColorHasItsVariable) {
    EXPECT_EQ(std::string("\x01\x01\x02\x07\xFF\x03"), Text({{2, 7}}));
    EXPECT_EQ(std::string("\x01\x04\x01\x09\x02\x07\x1D\x0E\x31\x1F\xFF\x03"), Text({{2, 7}, {1, 9}, {29, 14}, {49, 31}}));
}

TEST(ItemColorsTests, TheFirstAndTheLastColorAreWrittenOut) {
    EXPECT_EQ(std::string("\x01\x01\x02\xFF\x01\xFF\x03"), Text({{2, StoredColor(0)}}));
    EXPECT_EQ(std::string("\x01\x01\x02\xFF\x02\xFF\x03"), Text({{2, StoredColor(255)}}));
    EXPECT_EQ(std::string("\x01\x01\x02\xFF\x02\xFF\x03"), Text({{2, 255}}));   // as things had it before
    EXPECT_EQ(254u, StoredColor(254));
    // no byte of it ends the text early
    for (uint32_t color = 0; color < 256; ++color)
        EXPECT_EQ(std::string::npos, Text({{2, StoredColor(color)}, {29, StoredColor(color)}}).find('\0')) << color;
}

TEST(ItemColorsTests, AColorMoreForEachPointAsFarAsThePaletteGoes) {
    EXPECT_EQ(0u, HighestColor(255, 0));
    EXPECT_EQ(0u, HighestColor(255, -5));
    EXPECT_EQ(40u, HighestColor(255, 40));
    EXPECT_EQ(255u, HighestColor(255, 255));    // a master: all 256
    EXPECT_EQ(255u, HighestColor(255, 280));
    EXPECT_EQ(9u, HighestColor(9, 40));
}

}  // namespace
