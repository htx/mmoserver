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

#include "Common/RoomSight.h"

#include <algorithm>
#include <cmath>

namespace common {

namespace {

const float kBothSides = 0.5f;  // this near a doorway one is on both sides of it
const int kMostDoors = 12;

LayoutPoint Along(const LayoutPoint& p, const LayoutPoint& q, float t)
{
    return LayoutPoint {p.x + (q.x - p.x) * t, p.y + (q.y - p.y) * t, p.z + (q.z - p.z) * t};
}

LayoutPoint Minus(const LayoutPoint& a, const LayoutPoint& b)
{
    return LayoutPoint {a.x - b.x, a.y - b.y, a.z - b.z};
}

float Dot(const LayoutPoint& a, const LayoutPoint& b)
{
    return a.x * b.x + a.y * b.y + a.z * b.z;
}

// Whether the point is within `reach` of the segment from a to b.
bool NearSegment(const LayoutPoint& at, const LayoutPoint& a, const LayoutPoint& b, float reach)
{
    const LayoutPoint ab = Minus(b, a);
    const float length = Dot(ab, ab);
    const float t = length > 0.0f ? std::min(std::max(Dot(Minus(at, a), ab) / length, 0.0f), 1.0f) : 0.0f;
    const LayoutPoint off = Minus(at, Along(a, b, t));
    return Dot(off, off) <= reach * reach;
}

struct Line
{
    const PortalLayout& layout;
    LayoutPoint p;
    LayoutPoint q;
    std::vector<int> ends;  // the cells q counts as being in
};

// The cells a point counts as being in: its own, and those behind a doorway
// it stands in.
std::vector<int> CellsOf(const PortalLayout& layout, int cell, const LayoutPoint& at)
{
    std::vector<int> cells(1, cell);
    for (const LayoutLink& link : layout.cells[size_t(cell)].links)
    {
        if (link.portal >= 0 && size_t(link.portal) < layout.portals.size() && link.cell >= 0
                && size_t(link.cell) < layout.cells.size()
                && NearDoorway(layout.portals[size_t(link.portal)], at, kBothSides))
        {
            cells.push_back(link.cell);
        }
    }
    return cells;
}

// Whether the cell's own walls leave the line clear between two places on it.
bool ClearIn(const Line& line, int cell, float from, float to)
{
    if (cell == 0 || to <= from)
    {
        return true;
    }
    const LayoutPoint a = Along(line.p, line.q, from);
    const LayoutPoint b = Along(line.p, line.q, to);
    for (const LayoutTriangle& wall : line.layout.cells[size_t(cell)].collision)
    {
        if (SegmentHitsTriangle(a, b, wall))
        {
            return false;
        }
    }
    return true;
}

// Follows the line from `from` in the cell to its end. `door`: where it last
// came in from outdoors or went out.
bool Follow(const Line& line, int cell, int before, float from, int doors, float* door)
{
    if (std::find(line.ends.begin(), line.ends.end(), cell) != line.ends.end() && ClearIn(line, cell, from, 1.0f))
    {
        return true;
    }
    // Outdoors is where a line begins or ends, not a way from one room to another.
    if (doors >= kMostDoors || (cell == 0 && before != -1))
    {
        return false;
    }
    for (const LayoutLink& link : line.layout.cells[size_t(cell)].links)
    {
        if (link.cell == before || link.cell < 0 || size_t(link.cell) >= line.layout.cells.size()
                || link.portal < 0 || size_t(link.portal) >= line.layout.portals.size())
        {
            continue;
        }
        const std::vector<LayoutPoint>& outline = line.layout.portals[size_t(link.portal)].outline;
        for (size_t k = 2; k < outline.size(); ++k)
        {
            float at = 0.0f;
            if (!SegmentHitsTriangle(line.p, line.q, LayoutTriangle {outline[0], outline[k - 1], outline[k]}, &at)
                    || at < from)
            {
                continue;
            }
            float further = *door;
            if (cell == 0 || link.cell == 0)
            {
                further = at;
            }
            if (ClearIn(line, cell, from, at) && Follow(line, link.cell, cell, at, doors + 1, &further))
            {
                *door = further;
                return true;
            }
            break;
        }
    }
    return false;
}

}  // namespace

bool NearDoorway(const LayoutPortal& portal, const LayoutPoint& at, float reach)
{
    const std::vector<LayoutPoint>& outline = portal.outline;
    if (outline.size() < 3)
    {
        return false;
    }
    for (size_t k = 0; k < outline.size(); ++k)
    {
        if (NearSegment(at, outline[k], outline[(k + 1) % outline.size()], reach))
        {
            return true;
        }
    }
    const LayoutPoint u = Minus(outline[1], outline[0]);
    const LayoutPoint v = Minus(outline[2], outline[0]);
    LayoutPoint normal {u.y * v.z - u.z * v.y, u.z * v.x - u.x * v.z, u.x * v.y - u.y * v.x};
    const float length = std::sqrt(Dot(normal, normal));
    if (length < 1e-6f)
    {
        return false;
    }
    const float step = reach / length;
    const LayoutPoint before {at.x - normal.x * step, at.y - normal.y * step, at.z - normal.z * step};
    const LayoutPoint behind {at.x + normal.x * step, at.y + normal.y * step, at.z + normal.z * step};
    for (size_t k = 2; k < outline.size(); ++k)
    {
        if (SegmentHitsTriangle(before, behind, LayoutTriangle {outline[0], outline[k - 1], outline[k]}))
        {
            return true;
        }
    }
    return false;
}

bool SeesThroughRooms(const PortalLayout& layout, int a, const LayoutPoint& p, int b, const LayoutPoint& q, float* door)
{
    // Without a doorway passed on the way out it stands in one: outdoors
    // starts or ends where it is.
    float at = a == 0 ? 1.0f : 0.0f;
    bool sees = true;
    if (a >= 0 && b >= 0 && size_t(a) < layout.cells.size() && size_t(b) < layout.cells.size())
    {
        const Line line {layout, p, q, CellsOf(layout, b, q)};
        sees = false;
        for (int cell : CellsOf(layout, a, p))
        {
            if (Follow(line, cell, -1, 0.0f, 0, &at))
            {
                sees = true;
                break;
            }
        }
    }
    if (door)
    {
        *door = at;
    }
    return sees;
}

}  // namespace common
