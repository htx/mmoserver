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


#ifndef ANH_ZONESERVER_HEIGHTMAP_H
#define ANH_ZONESERVER_HEIGHTMAP_H

#define     gHeightmap    Heightmap::getSingletonPtr()

#include "Utils/typedefs.h"
#include <boost/thread/thread.hpp>
#include <atomic>
#include <cstdio>
#include <memory>
#include <mutex>
#include <queue>
#include <string>
#include <vector>
#include "HeightmapAsyncContainer.h"

// The zone's ground: heightmaps/<planet>.swhf, a height field baked from the
// planet's .trn by the client's terrain generator (mmoclient
// Tools/TerrainBaker, from your own client install; format in
// HeightFieldFile.cs there). Poles every 2 m over the whole map, split into
// zlib-compressed tiles of 256 x 256 poles that are read the first time
// something on them is asked for and kept afterwards. Each pole also says
// whether it lies under water (sea, lakes, water ribbons).
//
// Heights between poles are interpolated bilinearly; positions outside the map
// take the nearest edge. All lookups are thread-safe.
class Heightmap
{

public:
    static Heightmap*  Instance(uint16 resolution);
    static Heightmap*  getSingletonPtr() {
        return mInstance;
    }
    static void deleter(void)
    {
        if (mInstance)
        {
            delete mInstance;
            mInstance = 0;
        }
    }

    void addNewHeightMapJob(HeightmapAsyncContainer* container) {
        mJobMutex.lock();
        Jobs.push(container);
        mJobMutex.unlock();
    }

    void RunThread();

    // opens the height field and reads its tile directory (fatal if missing)
    void Connect();
    bool Open(void) {
        return hmp != nullptr;
    }

    // Kept for the zone's heightmap resolution setting: 0 leaves the "cache"
    // off (callers then use getHeight, which reads the same data); anything
    // else turns it on. Every lookup is at full resolution either way.
    bool setupCache(int16 cacheResoulutionDivider);
    static inline bool isHeightmapCacheAvaliable(void) {
        return mCacheAvaliable;
    }
    inline bool isHighResCache(void) {
        return true;
    }
    float getCachedHeight(float xPos, float zPos) const;
    float getHeight(float x, float y);
    // Whether the point (nearest pole) lies under water. False if it cannot
    // be read.
    bool isWater(float x, float y);

    bool isReady();
    float compensateForInvalidHeightmap(float hmapRes, float clientRes, float allowedDeviation);//TODO: Re-evaluate need once heightmaps are corrected
protected:
    Heightmap(const char* planet_name, uint16 resolution);
    ~Heightmap();

private:
    // This constructor prevents the default constructor to be used, since it is private.
    Heightmap();

    // the zlib-compressed tiles, decoded on first use
    struct Tile
    {
        int32 width;
        int32 height;
        float minHeight;
        float step;                  // metres per quantisation step
        std::vector<uint16> heights; // quantised, row-major from the low corner
        std::vector<uint8> water;    // one bit per pole
    };

    struct TileEntry
    {
        int64 offset;
        int32 compressedSize;
        float minHeight;
        float maxHeight;
        int32 flags;
    };

    // fills a batch of the async jobs
    void fillInIterator(HeightResultMap::iterator it);

    const Tile* getTile(int32 tileX, int32 tileZ) const;
    std::unique_ptr<Tile> readTile(int32 tileX, int32 tileZ) const;
    float poleHeight(int32 i, int32 j) const;
    bool poleWater(int32 i, int32 j) const;

    const char* getFilename() const {
        return mFilename.c_str();
    }

    uint16  mResolution;

    static bool	mCacheAvaliable;

    boost::thread			    mThread;
    bool						  mExit;

    // the height field
    int32 mPoles;
    float mPoleSpacing;
    float mOriginX;
    float mOriginZ;
    int32 mTileSize;
    int32 mTilesPerSide;
    std::vector<TileEntry> mEntries;
    std::unique_ptr<std::atomic<const Tile*>[]> mTiles;
    mutable std::mutex mFileMutex;

protected:

    static Heightmap*  mInstance;
    std::string mFilename;
    FILE * hmp; // the open height field

    std::queue<HeightmapAsyncContainer*> Jobs;
    boost::mutex mJobMutex;
    boost::mutex mReadyMutex;
    bool mReady;
};

#endif
