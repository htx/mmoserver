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

#include "Common/StructureLots.h"

#include <gtest/gtest.h>

#include <map>
#include <utility>

using common::DistanceToLots;
using common::LotCentre;
using common::LotOf;
using common::LotsInWater;
using common::LotsLevel;
using common::LotsOnMap;
using common::LotsOverlap;
using common::PlacedLots;
using common::PlaceFootprint;
using common::QuartersOf;
using common::ReadLots;
using common::StructureFootprint;
using common::kLotFree;
using common::kLotReserved;
using common::kLotStructure;

namespace {

StructureFootprint Make(int width, int height, int pivotX, int pivotZ, const char* rows)
{
    StructureFootprint footprint;
    footprint.width = width;
    footprint.height = height;
    footprint.pivotX = pivotX;
    footprint.pivotZ = pivotZ;
    footprint.tolerance = 8.0f;
    footprint.slopeX1 = width - 1;
    footprint.slopeZ1 = height - 1;
    EXPECT_TRUE(ReadLots(rows, &footprint));
    return footprint;
}

// The small Tatooine house, the first small Naboo house, the smallest harvester.
StructureFootprint Tatooine() { return Make(3, 4, 1, 1, "HHH/FFF/FFF/FFF"); }
StructureFootprint Naboo() { return Make(3, 4, 1, 2, "HFH/FFF/HFH/.H."); }
StructureFootprint Harvester() { return Make(1, 1, 0, 0, "F"); }

// The lots as a picture, the highest z first, '?' where none is.
std::string Picture(const PlacedLots& lots, int x0, int z0, int x1, int z1)
{
    std::map<std::pair<int, int>, char> at;
    for (const common::PlacedLot& lot : lots)
    {
        at[std::make_pair(lot.x, lot.z)] = lot.use == kLotFree ? '.' : lot.use == kLotStructure ? 'F' : 'H';
    }
    EXPECT_EQ(lots.size(), at.size());
    std::string picture;
    for (int z = z1; z >= z0; --z)
    {
        for (int x = x0; x <= x1; ++x)
        {
            auto lot = at.find(std::make_pair(x, z));
            picture += lot == at.end() ? '?' : lot->second;
        }
        picture += z > z0 ? "/" : "";
    }
    return picture;
}

}  // namespace

TEST(StructureLotsTest, ReadsRowsAndRefusesThoseThatDontFit) {
    StructureFootprint footprint = Naboo();
    ASSERT_EQ(12u, footprint.lots.size());
    EXPECT_EQ(kLotReserved, footprint.lots[0]);
    EXPECT_EQ(kLotStructure, footprint.lots[1]);
    EXPECT_EQ(kLotFree, footprint.lots[9]);
    EXPECT_FALSE(ReadLots("HFH/FFF/HFH", &footprint));
    EXPECT_FALSE(ReadLots("HFH/FFF/HFHF.H.", &footprint));
    EXPECT_FALSE(ReadLots("", &footprint));
    EXPECT_EQ(12u, footprint.lots.size());
    StructureFootprint empty;
    EXPECT_FALSE(ReadLots("", &empty));
}

TEST(StructureLotsTest, ACoordinatesLotIsTheOneBelowItAlsoOnTheNegativeSide) {
    EXPECT_EQ(0, LotOf(0.0f));
    EXPECT_EQ(0, LotOf(7.99f));
    EXPECT_EQ(1, LotOf(8.0f));
    EXPECT_EQ(-1, LotOf(-0.01f));
    EXPECT_EQ(-1, LotOf(-8.0f));
    EXPECT_EQ(-2, LotOf(-8.01f));
    // where the client puts a structure in its lot
    EXPECT_EQ(-562, LotOf(-562 * 8 + 4.08f));
    EXPECT_EQ(-283, LotOf(-283 * 8 + 3.92f));
    EXPECT_FLOAT_EQ(-4.0f, LotCentre(-1));
}

TEST(StructureLotsTest, QuartersFromTheStoredRotations) {
    EXPECT_EQ(0, QuartersOf(0.0f, 1.0f));
    EXPECT_EQ(1, QuartersOf(0.71f, 0.71f));
    EXPECT_EQ(1, QuartersOf(-0.707107f, -0.707107f));
    EXPECT_EQ(2, QuartersOf(1.0f, 0.0f));
    EXPECT_EQ(3, QuartersOf(-0.71f, 0.71f));
    EXPECT_EQ(3, QuartersOf(0.707107f, -0.707107f));
    EXPECT_EQ(0, QuartersOf(-0.130424f, 0.991458f));
    EXPECT_EQ(0, QuartersOf(0.0f, 0.0f));
}

TEST(StructureLotsTest, AllFourRotationsOfAnUnevenFootprint) {
    // Every lot is different from its neighbours' picture: 3 wide, 4 high.
    const StructureFootprint footprint = Make(3, 4, 1, 1, "F.H/FFH/HF./..F");
    const int x = 10;
    const int z = 20;
    // the pivot is the middle column of the second row from below
    EXPECT_EQ("F.H/FFH/HF./..F", Picture(PlaceFootprint(footprint, x, z, 0), 9, 19, 11, 22));
    // north goes to the east: the first row is the last column
    EXPECT_EQ(".HFF/.FF./F.HH", Picture(PlaceFootprint(footprint, x, z, 1), 9, 19, 12, 21));
    EXPECT_EQ("F../.FH/HFF/H.F", Picture(PlaceFootprint(footprint, x, z, 2), 9, 18, 11, 21));
    EXPECT_EQ("HH.F/.FF./FFH.", Picture(PlaceFootprint(footprint, x, z, 3), 8, 19, 11, 21));
    for (int quarters = 0; quarters < 4; ++quarters)
    {
        // the pivot stays where it is
        EXPECT_EQ("F", Picture(PlaceFootprint(Harvester(), x, z, quarters), x, z, x, z));
    }
}

TEST(StructureLotsTest, NegativeLotsAreThePositiveOnesMoved) {
    for (int quarters = 0; quarters < 4; ++quarters)
    {
        const PlacedLots here = PlaceFootprint(Naboo(), 5, 7, quarters);
        const PlacedLots there = PlaceFootprint(Naboo(), 5 - 600, 7 - 300, quarters);
        ASSERT_EQ(here.size(), there.size());
        for (size_t i = 0; i < here.size(); ++i)
        {
            EXPECT_EQ(here[i].x - 600, there[i].x);
            EXPECT_EQ(here[i].z - 300, there[i].z);
            EXPECT_EQ(here[i].use, there[i].use);
        }
    }
}

TEST(StructureLotsTest, OverlapsAreTheSameInEitherOrder) {
    const PlacedLots house = PlaceFootprint(Tatooine(), -3, -3, 0);   // x -4 to -2, z -4 to -1
    struct { int x; int z; bool overlaps; } cases[] = {
        {-3, -3, true}, {-4, -4, true}, {-2, -1, true},     // on it, in a corner, on the reserved row
        {-3, 0, false}, {-3, -5, false}, {-5, -3, false}, {-1, -3, false}};
    for (const auto& c : cases)
    {
        const PlacedLots harvester = PlaceFootprint(Harvester(), c.x, c.z, 0);
        EXPECT_EQ(c.overlaps, LotsOverlap(house, harvester)) << c.x << ", " << c.z;
        EXPECT_EQ(c.overlaps, LotsOverlap(harvester, house)) << c.x << ", " << c.z;
    }
    // reserved on reserved: two houses need both rows
    EXPECT_TRUE(LotsOverlap(house, PlaceFootprint(Tatooine(), -3, 1, 2)));
    EXPECT_FALSE(LotsOverlap(house, PlaceFootprint(Tatooine(), -3, 2, 2)));
    EXPECT_FALSE(LotsOverlap(house, PlaceFootprint(Tatooine(), -3, 1, 0)));
}

TEST(StructureLotsTest, ALotLeftToAnybodyCanBeTaken) {
    const PlacedLots house = PlaceFootprint(Naboo(), 0, 0, 0);      // last row ".H." at z -2
    EXPECT_FALSE(LotsOverlap(house, PlaceFootprint(Harvester(), -1, -2, 0)));
    EXPECT_TRUE(LotsOverlap(house, PlaceFootprint(Harvester(), 0, -2, 0)));
    EXPECT_FALSE(LotsOverlap(house, PlaceFootprint(Harvester(), 1, -2, 0)));
    EXPECT_FLOAT_EQ(8.0f, DistanceToLots(house, LotCentre(-1), LotCentre(-2)));
}

TEST(StructureLotsTest, TheWholeRectangleHasToBeOnTheMap) {
    EXPECT_TRUE(LotsOnMap(PlaceFootprint(Harvester(), 1023, -1024, 0), 8192.0f));
    EXPECT_FALSE(LotsOnMap(PlaceFootprint(Harvester(), 1024, 0, 0), 8192.0f));
    EXPECT_FALSE(LotsOnMap(PlaceFootprint(Harvester(), 0, -1025, 0), 8192.0f));
    EXPECT_TRUE(LotsOnMap(PlaceFootprint(Tatooine(), 1022, 1021, 0), 8192.0f));
    EXPECT_FALSE(LotsOnMap(PlaceFootprint(Tatooine(), 1022, 1022, 0), 8192.0f));
    EXPECT_FALSE(LotsOnMap(PlaceFootprint(Tatooine(), 1023, 0, 0), 8192.0f));
}

TEST(StructureLotsTest, DistanceIsToTheNearestLotsCentre) {
    const PlacedLots house = PlaceFootprint(Tatooine(), 0, 0, 0);    // x -1 to 1, z -1 to 2
    EXPECT_FLOAT_EQ(0.0f, DistanceToLots(house, 4.0f, 4.0f));
    EXPECT_FLOAT_EQ(64.0f, DistanceToLots(house, 12.0f + 64.0f, 4.0f));
    EXPECT_FLOAT_EQ(5.0f, DistanceToLots(house, 12.0f + 3.0f, 20.0f + 4.0f));
}

TEST(StructureLotsTest, OnlyTheSlopeBoxCountsForTheTolerance) {
    // The ground rises one metre a metre to the east, from x = 0.
    auto ramp = [](float x, float) { return std::max(0.0f, x); };
    StructureFootprint row = Make(5, 1, 2, 0, "HFFFH");
    EXPECT_FALSE(LotsLevel(PlaceFootprint(row, 0, 0, 0), 8.0f, 0.0f, ramp));     // 24 m
    EXPECT_TRUE(LotsLevel(PlaceFootprint(row, 0, 0, 1), 8.0f, 0.0f, ramp));      // across it, 8 m
    EXPECT_FALSE(LotsLevel(PlaceFootprint(row, 0, 0, 1), 7.0f, 0.9f, ramp));
    EXPECT_TRUE(LotsLevel(PlaceFootprint(row, 0, 0, 1), 7.0f, 1.0f, ramp));
    row.slopeX0 = 0;
    row.slopeX1 = 2;        // the western three: up to x = 8
    EXPECT_TRUE(LotsLevel(PlaceFootprint(row, 0, 0, 0), 8.0f, 0.0f, ramp));
    EXPECT_FALSE(LotsLevel(PlaceFootprint(row, 0, 0, 2), 8.0f, 0.0f, ramp));     // turned, the eastern
}

TEST(StructureLotsTest, TheSlopeBoxCountsRowsFromTheFirst) {
    auto ramp = [](float, float z) { return std::max(0.0f, z); };   // rises to the north
    StructureFootprint column = Make(1, 3, 0, 1, "F/F/F");
    column.slopeZ0 = 1;     // without the first row, the northern one: up to z = 8
    EXPECT_TRUE(LotsLevel(PlaceFootprint(column, 0, 0, 0), 8.0f, 0.0f, ramp));
    EXPECT_FALSE(LotsLevel(PlaceFootprint(column, 0, 0, 2), 8.0f, 0.0f, ramp));
}

TEST(StructureLotsTest, ALotLeftToAnybodyMayBeSteepButNotWet) {
    const PlacedLots house = PlaceFootprint(Naboo(), 0, 0, 0);
    auto pit = [](float x, float z) { return x < 0.0f && z < -8.0f ? -50.0f : 0.0f; };    // under the '.' in the west
    EXPECT_TRUE(LotsLevel(house, 8.0f, 0.0f, pit));
    EXPECT_TRUE(LotsInWater(house, [&](float x, float z) { return pit(x, z) < 0.0f; }));
    EXPECT_FALSE(LotsInWater(house, [](float, float) { return false; }));
    // a shore along the rectangle's edge touches it only
    EXPECT_FALSE(LotsInWater(house, [](float x, float) { return x >= 16.0f; }));
    EXPECT_TRUE(LotsInWater(house, [](float x, float) { return x >= 14.0f; }));
}

TEST(StructureLotsTest, WithoutLotsForItTheGroundIsLevel) {
    StructureFootprint footprint = Harvester();
    footprint.slopeX0 = 1;
    EXPECT_TRUE(LotsLevel(PlaceFootprint(footprint, 0, 0, 0), 3.0f, 0.0f, [](float x, float) { return x * 100.0f; }));
}
