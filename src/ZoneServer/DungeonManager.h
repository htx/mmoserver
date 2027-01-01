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

#ifndef ANH_ZONESERVER_DUNGEON_MANAGER_H
#define ANH_ZONESERVER_DUNGEON_MANAGER_H

#include <map>
#include <set>

#include <glm/glm.hpp>

#include "Common/CopyGrid.h"
#include "Utils/typedefs.h"

#define gDungeonManager DungeonManager::Instance()

class BuildingObject;
class Database;
class Object;
class PlayerObject;

// Places that there are several copies of, so that each group has one of its own (docs/DUNGEONS.md). Who gets which and for how long the scripts say, with the
// database; here is what they can't do: bring somebody to a place on another planet, and keep those in one copy from seeing those in the next.
class DungeonManager
{
public:
    static DungeonManager*	Init(Database* database, uint32 zoneId);
    static DungeonManager*	Instance() { return sInstance; }

    // Whether this zone has any.
    bool			hasCopies() const { return !mGrid.empty(); }
    // The copy that somebody or something is in, or NULL.
    BuildingObject*	copyAround(const Object* object) const;
    // Where something at x, z belongs in the zone's grid: the copies are close to each other in the world, and far apart there.
    void			toGrid(float& x, float& z) const { mGrid.toGrid(x, z); }

    // To a place on another planet, with what he has on him, as soon as the zone there has been asked for. If nobody runs it he stays where he is, and the
    // scripts get the event "player_stays".
    void			send(PlayerObject* player, uint32 planet, uint64 cell, const glm::vec3& place, float facing);
    // What the connection server has answered: whether it was about one who was sent.
    bool			transferApproved(PlayerObject* player, uint32 planet);
    bool			transferDenied(PlayerObject* player);

private:
    struct Journey
    {
        uint32		planet = 0;
        uint64		cell = 0;
        glm::vec3	place;
        float		facing = 0;
    };

    DungeonManager(Database* database, uint32 zoneId);

    static DungeonManager*		sInstance;

    Database*					mDatabase;
    uint32						mZoneId;
    common::CopyGrid			mGrid;
    std::set<uint64>			mCopies;	// the buildings
    std::map<uint64, Journey>	mJourneys;	// by the player's id
};

#endif
