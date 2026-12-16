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


#include "Heightmap.h"
#include <algorithm>
#include <cassert>
#include <cfloat>
#include <cmath>
#include <cstring>
#include <string>
#include <zlib.h>
#include "ZoneServer/WorldManager.h"
#include "Utils/logger.h"
#include "Utils/utils.h"

namespace
{
    // HeightFieldFile (mmoclient Assets/Scripts/SwgClient/Terrain/Baked/HeightFieldFile.cs)
    const char  kMagic[4] = { 'S', 'W', 'H', 'F' };
    const int32 kFormatVersion = 1;
    const int32 kHeaderSize = 128;
    const int32 kDirectoryEntrySize = 24;

    // little-endian fields, as the x86/x64 hosts the server runs on store them
    template<typename T> T readField(const unsigned char* data, size_t offset)
    {
        T value;
        std::memcpy(&value, data + offset, sizeof(T));
        return value;
    }

    // the value a quantised height is stored relative to (HeightFieldFile.Predict)
    int32 predict(const std::vector<uint16>& q, int32 i, int32 width)
    {
        if (i == 0) return 0;
        if (i < width) return q[i - 1];
        if (i % width == 0) return q[i - width];
        return int32(q[i - 1]) + int32(q[i - width]) - int32(q[i - width - 1]);
    }
}

//=============================================================================

Heightmap::Heightmap(const char* planet_name, uint16 resolution)
    : mResolution(resolution)
    , mExit(false)
    , mPoles(0)
    , mPoleSpacing(0)
    , mOriginX(0)
    , mOriginZ(0)
    , mTileSize(0)
    , mTilesPerSide(0)
    , hmp(nullptr)
    , mReady(false)
{
    mFilename = "heightmaps/";
    mFilename += planet_name;
    mFilename += ".swhf";
    Connect();

    boost::thread t(std::bind(&Heightmap::RunThread, this));
    mThread = boost::move(t);
}

bool Heightmap::isReady()
{
    mReadyMutex.lock();
    bool isReady = mReady;
    mReadyMutex.unlock();

    return isReady;
}

// Never used
Heightmap::Heightmap()
{
}

//=============================================================================

Heightmap::~Heightmap()
{
    mExit = true;

    mThread.interrupt();
    mThread.join();

    if (Open())
    {
        fclose(hmp);
        hmp = nullptr;
    }

    if (mTiles)
    {
        for (int32 i = 0; i < mTilesPerSide * mTilesPerSide; i++)
        {
            delete mTiles[i].load();
        }
    }

    mCacheAvaliable = false;
    mInstance = NULL;
}

//=============================================================================

Heightmap*	Heightmap::mInstance = NULL;
bool Heightmap::mCacheAvaliable = false;

//======================================================================================================================

Heightmap* Heightmap::Instance(uint16 resolution)
{
    if (!mInstance)
    {
        mInstance = new Heightmap(gWorldManager->getPlanetNameThis(), resolution);
    }
    return mInstance;
}

//=============================================================================
//
//	One position of an async job (structure placement, surveys).
//

void Heightmap::fillInIterator(HeightResultMap::iterator it)
{
    if (!Open())
    {
        DLOG(WARNING) << "Heightmap::ERROR: Unable to retrieve height. A connection to the zone heightmap was not established!";
        return;
    }

    heightResult* heightRes = new heightResult;
    heightRes->height = getHeight(it->first.first, it->first.second);
    heightRes->hasWater = isWater(it->first.first, it->first.second);

    it->second = heightRes;
}


void Heightmap::RunThread()
{
    DLOG(WARNING) << "Height map resolution = " << mResolution;

    if (setupCache(mResolution))
    {
        DLOG(WARNING) << "Height map cache setup successfully with resolution " << mResolution;
    }
    else
    {
        DLOG(WARNING) << "WorldManager::_handleLoadComplete heigthmap cache setup FAILED";
    }

    mReadyMutex.lock();
    mReady = true;
    mReadyMutex.unlock();

    while(!mExit)
    {
        mJobMutex.lock();

        HeightmapAsyncContainer* job;
        if(Jobs.size() != 0)
        {
            job = Jobs.front();
            Jobs.pop();
        }
        else
            job = NULL;

        mJobMutex.unlock();

        if(job)
        {
            HeightResultMap* map = job->getResults();
            for(HeightResultMap::iterator it=map->begin(); it != map->end(); it++)
                fillInIterator(it);

            job->getCallback()->heightMapCallback(job);
        }
        else
        {
            //We sleep if there is no work!
            boost::this_thread::sleep(boost::posix_time::milliseconds(20));
        }
    }
    LOG(WARNING) << "HeightMap Thread Down!";
}

//=============================================================================
//
//	Opens the height field and reads its header and tile directory.
//

void Heightmap::Connect(void)
{
    hmp = fopen(mFilename.c_str(), "rb");
    if (!hmp)
    {
        LOG(FATAL) << "Heightmap::Heightmap not found [ " << mFilename << " ]: bake it from your client install with mmoclient's Tools/TerrainBaker, exiting...";
        return;
    }

    unsigned char header[kHeaderSize];
    if (fread(header, 1, kHeaderSize, hmp) != size_t(kHeaderSize) || std::memcmp(header, kMagic, 4) != 0)
    {
        LOG(FATAL) << "Heightmap::Heightmap [ " << mFilename << " ] is not a baked height field (.swhf), exiting...";
        return;
    }

    const int32 version = readField<int32>(header, 4);
    if (version != kFormatVersion)
    {
        LOG(FATAL) << "Heightmap::Heightmap [ " << mFilename << " ] has format version " << version << ", this server reads " << kFormatVersion << ", exiting...";
        return;
    }

    mPoles        = readField<int32>(header, 20);
    mPoleSpacing  = readField<float>(header, 24);
    mOriginX      = readField<float>(header, 28);
    mOriginZ      = readField<float>(header, 32);
    mTileSize     = readField<int32>(header, 36);
    mTilesPerSide = readField<int32>(header, 40);

    if (mPoles < 2 || mPoleSpacing <= 0 || mTileSize < 1 || mTilesPerSide != (mPoles + mTileSize - 1) / mTileSize)
    {
        LOG(FATAL) << "Heightmap::Heightmap [ " << mFilename << " ] has an invalid header, exiting...";
        return;
    }

    const int32 tileCount = mTilesPerSide * mTilesPerSide;
    std::vector<unsigned char> directory(size_t(tileCount) * kDirectoryEntrySize);
    if (fseek(hmp, kHeaderSize, SEEK_SET) != 0 || fread(directory.data(), 1, directory.size(), hmp) != directory.size())
    {
        LOG(FATAL) << "Heightmap::Heightmap [ " << mFilename << " ] is cut short, exiting...";
        return;
    }

    mEntries.resize(tileCount);
    for (int32 i = 0; i < tileCount; i++)
    {
        const unsigned char* e = directory.data() + size_t(i) * kDirectoryEntrySize;
        mEntries[i].offset         = readField<int64>(e, 0);
        mEntries[i].compressedSize = readField<int32>(e, 8);
        mEntries[i].minHeight      = readField<float>(e, 12);
        mEntries[i].maxHeight      = readField<float>(e, 16);
        mEntries[i].flags          = readField<int32>(e, 20);
    }

    mTiles.reset(new std::atomic<const Tile*>[tileCount]);
    for (int32 i = 0; i < tileCount; i++)
    {
        mTiles[i].store(nullptr);
    }

    const float size = (mPoles - 1) * mPoleSpacing;
    LOG(WARNING) << "Heightmap " << mFilename << " opened: " << mPoles << " x " << mPoles << " poles every " << mPoleSpacing
                 << " m from " << mOriginX << "," << mOriginZ << " (" << size << " m), heights "
                 << readField<float>(header, 44) << " .. " << readField<float>(header, 48);
}

//=============================================================================

bool Heightmap::setupCache(int16 cacheResoulutionDivider)
{
    // Tiles are read on demand at full resolution; the setting only says
    // whether callers should use getCachedHeight.
    mCacheAvaliable = Open() && cacheResoulutionDivider != 0;
    return Open();
}

//=============================================================================
//
//	A tile, read and decoded the first time it is needed.
//

const Heightmap::Tile* Heightmap::getTile(int32 tileX, int32 tileZ) const
{
    const int32 index = tileZ * mTilesPerSide + tileX;
    const Tile* tile = mTiles[index].load(std::memory_order_acquire);
    if (tile)
    {
        return tile;
    }

    std::lock_guard<std::mutex> lock(mFileMutex);

    tile = mTiles[index].load(std::memory_order_acquire);
    if (tile)
    {
        return tile;
    }

    std::unique_ptr<Tile> loaded = readTile(tileX, tileZ);
    tile = loaded.release();
    mTiles[index].store(tile, std::memory_order_release);
    return tile;
}

// called with mFileMutex held
std::unique_ptr<Heightmap::Tile> Heightmap::readTile(int32 tileX, int32 tileZ) const
{
    const TileEntry& entry = mEntries[tileZ * mTilesPerSide + tileX];

    std::unique_ptr<Tile> tile(new Tile);
    tile->width  = std::min(mTileSize, mPoles - tileX * mTileSize);
    tile->height = std::min(mTileSize, mPoles - tileZ * mTileSize);
    tile->minHeight = entry.minHeight;
    tile->step = (entry.maxHeight - entry.minHeight) / 65535.0f;

    const int32 count = tile->width * tile->height;
    const int32 waterBytes = (count + 7) / 8;
    tile->heights.assign(count, 0);
    tile->water.assign(waterBytes, 0);

    std::vector<unsigned char> compressed(entry.compressedSize);
    std::vector<unsigned char> raw(size_t(count) * 2 + waterBytes);
    uLongf rawLength = uLongf(raw.size());

    if (fseek(hmp, long(entry.offset), SEEK_SET) != 0
        || fread(compressed.data(), 1, compressed.size(), hmp) != compressed.size()
        || uncompress(raw.data(), &rawLength, compressed.data(), uLong(compressed.size())) != Z_OK
        || rawLength != raw.size())
    {
        // a broken tile reads as flat ground at its lowest height
        LOG(WARNING) << "Heightmap: tile " << tileX << "," << tileZ << " of " << mFilename << " could not be read";
        return tile;
    }

    // low bytes, then high bytes of the differences to the predicted height
    std::vector<uint16>& q = tile->heights;
    for (int32 i = 0; i < count; i++)
    {
        const int32 delta = int32(raw[i]) | (int32(raw[count + i]) << 8);
        q[i] = uint16((predict(q, i, tile->width) + delta) & 0xFFFF);
    }
    std::memcpy(tile->water.data(), raw.data() + size_t(count) * 2, waterBytes);
    return tile;
}

//=============================================================================

float Heightmap::poleHeight(int32 i, int32 j) const
{
    i = std::max<int32>(0, std::min<int32>(i, mPoles - 1));
    j = std::max<int32>(0, std::min<int32>(j, mPoles - 1));

    const Tile* tile = getTile(i / mTileSize, j / mTileSize);
    const uint16 q = tile->heights[(j % mTileSize) * tile->width + (i % mTileSize)];
    return tile->minHeight + q * tile->step;
}

bool Heightmap::poleWater(int32 i, int32 j) const
{
    i = std::max<int32>(0, std::min<int32>(i, mPoles - 1));
    j = std::max<int32>(0, std::min<int32>(j, mPoles - 1));

    const Tile* tile = getTile(i / mTileSize, j / mTileSize);
    const int32 index = (j % mTileSize) * tile->width + (i % mTileSize);
    return (tile->water[index >> 3] & (1 << (index & 7))) != 0;
}

//=============================================================================
//
//	Height at a 2D x,z position, bilinear between the surrounding poles.
//

float Heightmap::getCachedHeight(float xPos, float zPos) const
{
    if (!hmp)
    {
        return FLT_MIN;
    }

    const float fx = (xPos - mOriginX) / mPoleSpacing;
    const float fz = (zPos - mOriginZ) / mPoleSpacing;
    const int32 i = int32(std::floor(fx));
    const int32 j = int32(std::floor(fz));
    const float tx = fx - i;
    const float tz = fz - j;

    const float h00 = poleHeight(i, j);
    const float h10 = poleHeight(i + 1, j);
    const float h01 = poleHeight(i, j + 1);
    const float h11 = poleHeight(i + 1, j + 1);
    const float a = h00 + (h10 - h00) * tx;
    const float b = h01 + (h11 - h01) * tx;
    return a + (b - a) * tz;
}

float Heightmap::getHeight(float x, float y)
{
    if (!Open())
    {
        DLOG(WARNING) << "Heightmap::ERROR: Unable to retrieve height. A connection to the zone heightmap was not established!";
        return FLT_MIN;
    }
    return getCachedHeight(x, y);
}

bool Heightmap::isWater(float x, float y)
{
    if (!Open())
    {
        return false;
    }

    const int32 i = int32(std::lround((x - mOriginX) / mPoleSpacing));
    const int32 j = int32(std::lround((y - mOriginZ) / mPoleSpacing));
    return poleWater(i, j);
}

//=============================================================================
//
//	Return the more 'accurate' height given two values and an allowed deviation.
//  TODO: Re-evaluate need for this method once heightmaps are corrected.
//
float Heightmap::compensateForInvalidHeightmap(float hmapRes, float clientRes, float allowedDeviation) {
    if(hmapRes != clientRes) {
        if(fabs(hmapRes-clientRes) > allowedDeviation) {
            return clientRes;
        }
    }
    return hmapRes;
}
