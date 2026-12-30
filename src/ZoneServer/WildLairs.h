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

#ifndef ANH_ZONESERVER_WILD_LAIRS_H
#define ANH_ZONESERVER_WILD_LAIRS_H

#include "ObjectFactoryCallback.h"
#include "Utils/typedefs.h"

#include <functional>
#include <map>
#include <string>
#include <vector>
#include <glm/glm.hpp>

class Database;
class LairObject;

//=============================================================================
//
// The creature lairs in the wild (docs/SPAWNS.md): they appear out of sight
// around players who are outdoors, of the kinds that live at that distance
// from the nearest city, and go again when nobody has been near for a while.
// Camps, named places and lairs with a position of their own are not among
// them; those are in the world from the zone's start (NpcManager).
//
// About the towns, packs of a few weak animals without a lair, near the
// outermost buildings. Each is an invisible lair, which replaces what is killed.
//
// Also the planet's kinds of lair for the destroy missions, and the clearing
// up of what a lair leaves behind (the creatures of a destroyed one, the
// lair of an aborted mission).

class WildLairs : public ObjectFactoryCallback
{
public:
    // A row of `lairs`.
    struct Kind
    {
        uint64		lairsId;
        uint32		weight;			// its count: how common it is
        int32		level;			// its strongest creature's
        float		minCity;		// metres from the nearest city's edge
        float		maxCity;
        bool		camp;			// an NPC camp, not a creature lair
        bool		pack;			// animals about a town, without a lair
        std::string	model;
        std::string	name;			// "@file:name"
        std::string	wildName;		// a wild one's plain name, in the same file
    };

    // Reads the planet's kinds, then calls ready.
    void	load(Database* database, std::function<void()> ready);

    // This row's lairs come and go with the players: the zone's start leaves
    // them out.
    bool	handles(uint64 lairsId) const;

    // Every few seconds.
    void	update(void);

    // A kind for a destroy mission: at random among those with a level in the
    // range, or the nearest to it. NULL: the planet has none.
    const Kind*	missionKind(bool camp, int32 minLevel, int32 maxLevel) const;

    // On land, inside the map, level enough, clear of the no-build areas
    // (cities, named places, badges), the no-spawn areas (lava), the client's
    // placed objects (ruins, fences, huts), structures and the other lairs.
    // own: where the lair to be placed was so far, which doesn't count.
    // besideTowns: the no-build areas don't count, for what isn't a lair (scripts).
    // apart: how far the other lairs have to be.
    bool	isClear(const glm::vec3& position, const glm::vec3* own = NULL, bool besideTowns = false, float apart = 100.0f) const;
    // No lair comes near this place any more, or it may again (scripts).
    void	keepClear(const glm::vec3& place, bool clear);

    // Whether a player structure, finished or not, is too near this place for
    // anything to appear there. Never inside a no-build area: what has its
    // place there keeps it, whatever is built outside.
    bool	isBuiltUp(const glm::vec3& position) const;

    // A clear place a little way off, for what can't be where it was meant to.
    bool	findClearNear(const glm::vec3& around, glm::vec3* spot) const;

    // A lair that is always there: others keep away from it.
    void	addFixed(const glm::vec3& position);
    void	removeFixed(const glm::vec3& position);

    // This lair goes at the next update: somebody has built where it is.
    void	takeAway(LairObject* lair);

    // A lair was destroyed. Its place stays empty for the delay (ms); its
    // creatures that are left go when nobody is near.
    void	destroyed(LairObject* lair, uint64 delay);

    // Nobody needs this lair any more: it goes when nobody is near.
    void	abandon(uint64 lairId, const glm::vec3& position);

    virtual void	handleObjectReady(Object* object);

private:
    struct Lair
    {
        uint64				id = 0;
        glm::vec3			position;
        std::string			name;				// its plain name, if it has one
        uint64				since = 0;			// when it was asked for
        uint64				lastNear = 0;		// when a player was last near
        uint64				emptyUntil = 0;		// destroyed: no other here until then
        bool				gone = false;		// destroyed
        bool				pack = false;
        std::vector<uint64>	creatures;			// what a destroyed one left
    };

    void	_clearUp(const std::vector<glm::vec3>& players, uint64 now);
    void	_spawnNear(const glm::vec3& position, const glm::vec3& heading, const std::vector<glm::vec3>& players, uint64 now);
    void	_packNear(const glm::vec3& position, const std::vector<glm::vec3>& players, uint64 now);
    bool	_ask(const Kind& kind, const glm::vec3& spot, uint64 now);
    bool	_remove(Lair& lair);
    void	_loadPlaces(Database* database);
    bool	_nearStatics(const glm::vec3& position) const;
    float	_nearestStatic(const glm::vec3& position, float within) const;

    std::vector<Kind>			mKinds;
    std::vector<Kind>			mMissionKinds;
    std::vector<Kind>			mPackKinds;
    std::vector<Lair>			mLairs;
    std::vector<glm::vec3>		mFixed;
    std::vector<uint64>			mGoing;			// lairs to take away
    std::vector<glm::vec3>		mNoSpawn;		// x, z, and the radius in y
    // The client's placed objects, by the square of the map they are in.
    std::map<std::pair<int32, int32>, std::vector<glm::vec3> >	mStatics;
    std::map<uint64, glm::vec3>	mLastSeen;		// where each player was last time
    uint32						mPerArea = 0;
    uint32						mPacksPerArea = 0;
};

//=============================================================================

#endif
