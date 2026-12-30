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

#ifndef ANH_ZONESERVER_FOLLOWERS_H
#define ANH_ZONESERVER_FOLLOWERS_H

#include <map>

#include <glm/glm.hpp>

#include "Common/FollowTrail.h"
#include "Utils/typedefs.h"

class CreatureObject;
class PlayerObject;

// Who follows a player: somebody he escorts, later a pet or a droid
// (docs/SCRIPTING.md, "Followers"). It walks where the player has walked, a few
// metres behind him, through doors and over the floors of rooms, and never ahead
// of him. In a fight it stays back. Who is too fast for it finds it where it has
// lost him, and one who has lost his connection within ten minutes.
//
// Events for the scripts: follower_arrived, follower_lost, follower_found,
// follower_gone; about the follower, caused by the player.
class Followers
{
public:
    static Followers& Instance();

    // The NPC follows from where it stands. follower_arrived once it is near
    // `arriveAt`, or in that building; 0: nowhere. So many metres behind him; 0: as usual.
    // `fastest`: metres a second, 0: as usual. `beside`: a pet is never lost, so far behind
    // it is put beside him, wherever he is and however he got there; 0: it can be lost.
    void	follow(CreatureObject* npc, uint64 playerId, uint64 arriveAt, float behind = 0.0f, float fastest = 0.0f, float beside = 0.0f);
    // It waits where it is until it is told to come on.
    void	stay(uint64 npcId, bool stays);
    void	stop(uint64 npcId);
    uint64	leaderOf(uint64 npcId) const;
    bool	isWalking(uint64 npcId) const { return mWalking.count(npcId) != 0; }

    // It walks there by itself, round walls and through doors: a room and a place in it, or
    // in the open. npc_arrived tells it; where no way is known it is put there.
    void	walk(CreatureObject* npc, uint64 room, const glm::vec3& place, float speed);

    // A player has moved: that is the way his followers go.
    void	playerMoved(PlayerObject* player);
    // Every kPeriod milliseconds.
    void	process();

    // Somebody who follows this player, near enough for a creature that fights
    // him to hit by mistake, now and then; else NULL.
    CreatureObject*	stray(CreatureObject* attacker, CreatureObject* target);

    static const uint64 kPeriod = 250;

private:
    struct Following
    {
        uint64	leader = 0;
        uint64	arriveAt = 0;
        float	behind = 0.0f;
        float	fastest = 0.0f;
        float	beside = 0.0f;
        bool	stays = false;
        bool	lost = false;		// the leader was too fast
        uint64	awaySince = 0;		// he isn't in the zone, or has no connection
        uint64	stuckSince = 0;
        uint64	looksAgain = 0;		// for a shorter way
        common::FollowTrail	trail;
    };

    struct Walking
    {
        common::FollowTrail	trail;
        common::TrailPoint	goal;
        float				speed;
    };

    // False when it is there, or has nowhere to go any more.
    bool	_walk(CreatureObject* npc, Walking& it);
    // False when it follows no longer.
    bool	_process(CreatureObject* npc, Following& it);
    void	_join(CreatureObject* npc, PlayerObject* leader, Following& it);
    void	_shorten(const common::TrailPoint& me, Following& it);
    bool	_putForward(CreatureObject* npc, PlayerObject* leader, Following& it, common::TrailPoint me, float behind, bool seenOrNot);
    void	_moveTo(CreatureObject* npc, const common::TrailPoint& to);
    void	_arrive(CreatureObject* npc, Following& it);

    std::map<uint64, Following>	mFollowing;		// by the follower
    std::map<uint64, Walking>	mWalking;
};

#define gFollowers Followers::Instance()

#endif
