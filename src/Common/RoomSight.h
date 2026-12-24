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

#ifndef SRC_COMMON_ROOM_SIGHT_H_
#define SRC_COMMON_ROOM_SIGHT_H_

#include "Common/PortalLayout.h"

namespace common {

// Line of sight through a building's rooms: whether the line from `p` in cell
// `a` to `q` in cell `b` (the building's coordinates; cell 0 is outdoors) runs
// from room to room through their doorways, any number of them, without
// meeting a room's walls. Every opening can be seen through, also one that
// can't be walked through (a window). Somebody within half a metre of a
// doorway counts as being on both sides of it: the cell one is told to be in
// can be a step behind.
//
// The outdoor side of the line isn't looked at: `door`, when given, gets where
// the line passes from one to the other (0 at p, 1 at q), for the caller to
// check from there. A cell or layout that isn't known hides nobody.
bool SeesThroughRooms(const PortalLayout& layout, int a, const LayoutPoint& p, int b, const LayoutPoint& q,
                      float* door = nullptr);

// Whether the point is within `reach` of the doorway: of its edges, or of the
// opening itself, straight ahead.
bool NearDoorway(const LayoutPortal& portal, const LayoutPoint& at, float reach);

}  // namespace common

#endif  // SRC_COMMON_ROOM_SIGHT_H_
