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


#include "Common/VehicleColors.h"

#include <gtest/gtest.h>

#include <string>

namespace {

using namespace common;

// Every vehicle had these bytes before it could be painted.
TEST(VehicleColorsTests, UnpaintedItLooksAsBefore) {
    EXPECT_EQ(std::string(
        "\x02\x11\xC3\x9D\x28\xC3\xBF\x01\xC3\x9E\xC3\x8D\xC3\xBF\x01\xC3\xA2\x1E\xC3\xBF\x01\xC3\x9B\x1D\xC3\xBF\x01\xC3"
        "\x98\x2D\xC3\xBF\x01\xC3\x9A\x63\xC3\xBF\x01\xC3\x99\x05\xC3\xBF\x01\xC3\xA1\x19\xC3\xBF\x01\xC3\xA0\x14\xC3\xBF"
        "\x01\xC3\x9F\x05\xC3\xBF\x01\xC3\x9C\x46\xC3\xBF\x01\xC3\x95\x19\xC3\xBF\x01\x01\x04\xC3\x96\x67\xC3\xBF\x01\x22"
        "\x11\xC3\x97\xC3\x9B\xC3\xBF\x01\x02\x11\xC3\xBF\x03"), VehicleCustomization(-1, -1));
}

TEST(VehicleColorsTests, PaintIsTheLastVariableAndTheThirteenth) {
    const std::string plain = VehicleCustomization(-1, -1), painted = VehicleCustomization(33, 7);
    ASSERT_EQ(plain.size(), painted.size());
    EXPECT_EQ("\x02\x21\xC3\xBF\x03", painted.substr(painted.size() - 5));
    EXPECT_NE(std::string::npos, painted.find("\x01\x07\xC3\x96"));
}

TEST(VehicleColorsTests, TheFirstAndTheLastColorAndHighOnesAreWrittenOut) {
    const std::string first = VehicleCustomization(0, 7), last = VehicleCustomization(255, 7), high = VehicleCustomization(0xC8, 7);
    EXPECT_EQ("\x02\xC3\xBF\x01\xC3\xBF\x03", first.substr(first.size() - 7));
    EXPECT_EQ("\x02\xC3\xBF\x02\xC3\xBF\x03", last.substr(last.size() - 7));
    EXPECT_EQ("\x02\xC3\x88\xC3\xBF\x03", high.substr(high.size() - 6));
}

TEST(VehicleColorsTests, AJetpackHoversHigher) {
    const std::string plain = VehicleCustomization(-1, -1), jetpack = VehicleCustomization(-1, -1, kJetpackHoverHeight);
    ASSERT_EQ(plain.size(), jetpack.size());
    EXPECT_NE(std::string::npos, jetpack.find("\xC3\x99\x10\xC3\xBF\x01"));
}

}  // namespace
