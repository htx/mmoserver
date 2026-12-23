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

#ifndef SRC_COMMON_STRUCTURE_LOTS_H_
#define SRC_COMMON_STRUCTURE_LOTS_H_

#include <algorithm>
#include <cmath>
#include <limits>
#include <string>
#include <vector>

namespace common {

// The ground a player structure takes. A planet is divided into lots of 8 m;
// a structure's footprint says which of them it stands on (F), which it keeps
// free around it (H) and which it leaves to anybody ('.'). The client shows a
// structure to be placed in green or red by the same arithmetic, so what it
// allows has to come out as allowed here too. (Not the outline of a building's
// walls: that is Footprint.h.)
const float kLotSize = 8.0f;

enum LotUse
{
    kLotFree,
    kLotStructure,
    kLotReserved
};

// Rows and columns are counted from the first row's first letter; the first
// row has the highest z. The pivot, the lot the structure's position is in,
// counts from the lowest x and z.
struct StructureFootprint
{
    int width = 0;
    int height = 0;
    int pivotX = 0;
    int pivotZ = 0;
    float tolerance = 0.0f;     // metres between its highest and lowest ground
    int slopeX0 = 0;            // the columns and rows whose ground counts for
    int slopeZ0 = 0;            // that, both ends included
    int slopeX1 = 0;
    int slopeZ1 = 0;
    std::vector<LotUse> lots;   // row by row
};

struct PlacedLot
{
    int x;
    int z;
    LotUse use;
    bool slope;     // its ground counts for the tolerance
};

typedef std::vector<PlacedLot> PlacedLots;

// Reads the rows ("HHH/FFF/.F.") into the footprint; false if they don't fit
// its size. Any letter that is neither F nor '.' keeps the lot free.
inline bool ReadLots(const std::string& rows, StructureFootprint* footprint)
{
    const size_t width = footprint->width;
    const size_t height = footprint->height;
    if (!width || !height || rows.size() != height * (width + 1) - 1)
    {
        return false;
    }
    std::vector<LotUse> lots;
    for (size_t row = 0; row < height; ++row)
    {
        if (row && rows[row * (width + 1) - 1] != '/')
        {
            return false;
        }
        for (size_t column = 0; column < width; ++column)
        {
            const char letter = rows[row * (width + 1) + column];
            lots.push_back(letter == '.' ? kLotFree : letter == 'F' || letter == 'f' ? kLotStructure : kLotReserved);
        }
    }
    footprint->lots.swap(lots);
    return true;
}

// The lot a coordinate is in: also below 0, always the next lower border.
inline int LotOf(float coordinate)
{
    return static_cast<int>(std::floor(coordinate / kLotSize));
}

inline float LotCentre(int lot)
{
    return (static_cast<float>(lot) + 0.5f) * kLotSize;
}

// How often something is turned by a quarter, from its rotation about the
// vertical (the y and w of its quaternion, which need not be of length 1).
// What stands at an angle of its own counts as not turned, as in the client.
inline int QuartersOf(float y, float w)
{
    const float yaw = 2.0f * std::atan2(y, w);
    const float x = std::sin(yaw);
    return x > 0.95f ? 1 : std::cos(yaw) < -0.95f ? 2 : x < -0.95f ? 3 : 0;
}

// The lots of a footprint whose pivot is on the lot (x, z), turned by
// quarters: 1 is from north to east.
inline PlacedLots PlaceFootprint(const StructureFootprint& footprint, int x, int z, int quarters)
{
    PlacedLots placed;
    placed.reserve(footprint.lots.size());
    for (int row = 0; row < footprint.height; ++row)
    {
        for (int column = 0; column < footprint.width; ++column)
        {
            const int lx = column - footprint.pivotX;
            const int lz = footprint.height - 1 - row - footprint.pivotZ;
            PlacedLot lot;
            switch (quarters & 3)
            {
            case 1:
                lot.x = x + lz;
                lot.z = z - lx;
                break;
            case 2:
                lot.x = x - lx;
                lot.z = z - lz;
                break;
            case 3:
                lot.x = x - lz;
                lot.z = z + lx;
                break;
            default:
                lot.x = x + lx;
                lot.z = z + lz;
                break;
            }
            lot.use = footprint.lots[row * footprint.width + column];
            lot.slope = lot.use != kLotFree && column >= footprint.slopeX0 && column <= footprint.slopeX1
                        && row >= footprint.slopeZ0 && row <= footprint.slopeZ1;
            placed.push_back(lot);
        }
    }
    return placed;
}

// Whether both want the same lot: a lot kept free is as good as built on.
inline bool LotsOverlap(const PlacedLots& a, const PlacedLots& b)
{
    for (const PlacedLot& one : a)
    {
        for (const PlacedLot& other : b)
        {
            if (one.x == other.x && one.z == other.z && one.use != kLotFree && other.use != kLotFree)
            {
                return true;
            }
        }
    }
    return false;
}

// Whether the whole rectangle, its '.' lots too, is on a map that reaches
// from -edge to edge.
inline bool LotsOnMap(const PlacedLots& lots, float edge)
{
    return std::all_of(lots.begin(), lots.end(), [edge](const PlacedLot& lot) {
        return lot.x * kLotSize >= -edge && (lot.x + 1) * kLotSize <= edge
               && lot.z * kLotSize >= -edge && (lot.z + 1) * kLotSize <= edge;
    });
}

// From (x, z) to the centre of the nearest lot that is not '.'.
inline float DistanceToLots(const PlacedLots& lots, float x, float z)
{
    float nearest = std::numeric_limits<float>::max();
    for (const PlacedLot& lot : lots)
    {
        if (lot.use != kLotFree)
        {
            const float dx = LotCentre(lot.x) - x;
            const float dz = LotCentre(lot.z) - z;
            nearest = std::min(nearest, std::sqrt(dx * dx + dz * dz));
        }
    }
    return nearest;
}

// Whether the ground is even enough. height(x, z) gives it in metres; it is
// asked every 2 m, the lots' borders included. The margin is added to the
// footprint's tolerance.
template<class Height>
bool LotsLevel(const PlacedLots& lots, float tolerance, float margin, Height height)
{
    float lowest = std::numeric_limits<float>::max();
    float highest = -std::numeric_limits<float>::max();
    for (const PlacedLot& lot : lots)
    {
        for (int i = 0; lot.slope && i < 25; ++i)
        {
            const float here = height(lot.x * kLotSize + (i % 5) * 2.0f, lot.z * kLotSize + (i / 5) * 2.0f);
            lowest = std::min(lowest, here);
            highest = std::max(highest, here);
        }
    }
    return highest <= lowest || highest - lowest <= tolerance + margin;
}

// Whether water reaches into a lot of the rectangle, '.' lots included:
// water(x, z) is asked every 2 m, but not on a lot's border, so a shore that
// only touches it does no harm.
template<class Water>
bool LotsInWater(const PlacedLots& lots, Water water)
{
    for (const PlacedLot& lot : lots)
    {
        for (int i = 0; i < 9; ++i)
        {
            if (water(lot.x * kLotSize + (i % 3 + 1) * 2.0f, lot.z * kLotSize + (i / 3 + 1) * 2.0f))
            {
                return true;
            }
        }
    }
    return false;
}

}  // namespace common

#endif  // SRC_COMMON_STRUCTURE_LOTS_H_
