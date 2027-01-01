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

#ifndef ANH_COMMON_COPY_GRID_H
#define ANH_COMMON_COPY_GRID_H

#include <cstddef>
#include <utility>
#include <vector>

namespace common {

// The client's worlds have the copies of a dungeon so close to each other that whoever is in one would hear of everybody in the next: what is near is looked
// up in a grid. This gives each copy a part of the grid for itself, as if it lay there alone.
class CopyGrid
{
public:
    void add(float x, float z) { mPlaces.emplace_back(x, z); }
    bool empty() const { return mPlaces.empty(); }

    // From where something is in the world to where it belongs in the grid: what is nearest to copy n keeps its place by that one.
    void toGrid(float& x, float& z) const
    {
        if(mPlaces.empty())
        {
            return;
        }
        size_t nearest = 0;
        float least = -1;
        for(size_t i = 0; i < mPlaces.size(); ++i)
        {
            const float dx = x - mPlaces[i].first, dz = z - mPlaces[i].second, away = dx * dx + dz * dz;
            if(least < 0 || away < least)
            {
                least = away;
                nearest = i;
            }
        }
        x += kFirst + kApart * (nearest % kInRow) - mPlaces[nearest].first;
        z += kFirst + kApart * (nearest / kInRow) - mPlaces[nearest].second;
    }

private:
    // In metres. The grid's cells are 410 m wide, and what is up to three cells away is near. Each copy lies in the middle of one, the next one five further. The grid has
    // ten times as many cells to each side as the map needs.
    static constexpr float	kFirst = -8200 + 205, kApart = 5 * 410;
    static constexpr size_t	kInRow = 20;

    std::vector<std::pair<float, float>> mPlaces;
};

} // namespace common

#endif
