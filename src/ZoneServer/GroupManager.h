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

#ifndef ANH_ZONESERVER_GroupManager_H
#define ANH_ZONESERVER_GroupManager_H

#include <list>
#include <map>
#include <vector>

#include "DatabaseManager/DatabaseCallback.h"
#include "Utils/bstring.h"
#include "Utils/typedefs.h"

//======================================================================================================================

#define	gGroupManager	GroupManager::getSingletonPtr()

//======================================================================================================================

class Database;
class DispatchClient;
class GroupObject;
class Message;
class MessageDispatch;
class MissionObject;
class PlayerObject;

typedef std::vector<GroupObject*>						GroupList;
//======================================================================================================================

class GroupManager : public DatabaseCallback
{
public:

    static GroupManager*	getSingletonPtr() {
        return mSingleton;
    }
    static GroupManager*	Init(Database* database,MessageDispatch* dispatch);

    GroupManager(Database* database,MessageDispatch* dispatch);
    ~GroupManager();

    static inline void deleteManager(void)
    {
        if (mSingleton)
        {
            delete mSingleton;
            mSingleton = 0;
        }
    }

    void				Shutdown();

    void				sendGroupMissionUpdate(GroupObject* group);
    // The group's members on this planet (the zone knows no others).
    std::vector<PlayerObject*>	getZoneMembers(uint64 groupId);
    // The mission nearest to the most of them; NULL: they have none with a
    // place to go to.
    MissionObject*		getZoneGroupMission(const std::vector<PlayerObject*>& members);

    GroupObject*		getGroupObject(uint64 id);

    // What the skills of his group's leader add for this player, on whatever
    // planet the leader is; 0 without a group.
    int32				getLeaderBurstRun(PlayerObject* player);
    int32				getLeaderSlopeMove(PlayerObject* player);
    int32				getLeaderDefense(PlayerObject* player, bool ranged);
    // Somebody has learned or dropped a skill: his movement, and his group's
    // if he leads one.
    void				skillsChanged(PlayerObject* player);

    void				addGroupObject(GroupObject* group) {
        mGroupList.push_back(group);
    }
    void				deleteGroupObject(uint64 id);
    GroupList*			getGroupList() {
        return &mGroupList;
    }

private:

    void				_processIsmInviteRequest(Message* message, DispatchClient* client);
    void				_processIsmGroupCREO6deltaGroupId(Message* message, DispatchClient* client);
    void				_processIsmGroupLootModeResponse(Message* message, DispatchClient* client);
    void				_processIsmGroupLootMasterResponse(Message* message, DispatchClient* client);
    void				_processIsmGroupInviteInRangeRequest(Message* message, DispatchClient* client);

    // Who leads the group now: his skills count from here on.
    void				_setLeader(GroupObject* group, uint64 leaderId);
    void				_leaderKnown(GroupObject* group, uint64 leaderId, int32 burstRun, int32 slopeMove, int32 meleeDefense, int32 rangedDefense);

    // The waypoint "Nearest mission for group" in a member's datapad: made,
    // moved, or taken away (mission NULL).
    void				_updateGroupWaypoint(PlayerObject* player, MissionObject* mission);

    static GroupManager*	mSingleton;
    static bool				mInsFlag;

    Database*				mDatabase;
    MessageDispatch*		mMessageDispatch;
    GroupList				mGroupList;

};

#endif
