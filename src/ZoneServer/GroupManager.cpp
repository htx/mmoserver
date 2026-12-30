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

#include "ZoneServer/GroupManager.h"

#include "Utils/logger.h"

#include <algorithm>
#include <sstream>

#include <cppconn/resultset.h>

#include "Utils/utils.h"

#include "DatabaseManager/Database.h"
#include "ZoneServer/AttachmentManager.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/MessageOpcodes.h"

#include "MessageLib/MessageLib.h"

#include "ZoneServer/Datapad.h"
#include "ZoneServer/GroupObject.h"
#include "ZoneServer/MissionObject.h"
#include "ZoneServer/ObjectFactory.h"
#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/SpaceManager.h"
#include "ZoneServer/SkillEnums.h"
#include "ZoneServer/SpatialIndexManager.h"
#include "ZoneServer/UIManager.h"
#include "ZoneServer/WaypointObject.h"
#include "ZoneServer/WorldConfig.h"
#include "ZoneServer/WorldManager.h"
#include "ZoneServer/ZoneOpcodes.h"

bool						GroupManager::mInsFlag    = false;
GroupManager*		GroupManager::mSingleton  = NULL;

//======================================================================================================================

GroupManager::GroupManager(Database* database, MessageDispatch* dispatch)
{
    LOG(INFO) << "Beginning GroupManager initialization";
    mDatabase = database;
    mMessageDispatch = dispatch;

    mMessageDispatch->RegisterMessageCallback(opIsmGroupInviteRequest,std::bind(&GroupManager::_processIsmInviteRequest, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmGroupCREO6deltaGroupId,std::bind(&GroupManager::_processIsmGroupCREO6deltaGroupId, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmGroupLootModeResponse,std::bind(&GroupManager::_processIsmGroupLootModeResponse, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmGroupLootMasterResponse,std::bind(&GroupManager::_processIsmGroupLootMasterResponse, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmGroupInviteInRangeRequest, std::bind(&GroupManager::_processIsmGroupInviteInRangeRequest, this, std::placeholders::_1, std::placeholders::_2));

    LOG(INFO) << "GroupManager initialization complete";
}


//======================================================================================================================

GroupManager::~GroupManager()
{
    mInsFlag = false;
    delete(mSingleton);
}

//======================================================================================================================

GroupManager*	GroupManager::Init(Database* database, MessageDispatch* dispatch)
{
    if(!mInsFlag)
    {
        mSingleton = new GroupManager(database,dispatch);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;

}

//======================================================================================================================

void GroupManager::Shutdown()
{
    mMessageDispatch->UnregisterMessageCallback(opIsmGroupInviteRequest);
    mMessageDispatch->UnregisterMessageCallback(opIsmGroupCREO6deltaGroupId);
    mMessageDispatch->UnregisterMessageCallback(opIsmGroupLootModeResponse);
    mMessageDispatch->UnregisterMessageCallback(opIsmGroupLootMasterResponse);
    mMessageDispatch->UnregisterMessageCallback(opIsmGroupInviteInRangeRequest);
}

//=======================================================================================================================

void GroupManager::_processIsmInviteRequest(Message* message, DispatchClient* client)
{

    PlayerObject* sender = gWorldManager->getPlayerByAccId(message->getUint32()); // the player who sent the invite
    PlayerObject* target = gWorldManager->getPlayerByAccId(message->getUint32());  // the player who will recieve it

    if(sender == NULL || target == NULL)
    {
        return;
    }

    //target->setGroupId(message->getUint64()); // the group id provided by the chatserver

    gMessageLib->sendInviteSenderUpdateDeltasCreo6(sender->getId(),target);

}

//=======================================================================================================================

void GroupManager::_processIsmGroupCREO6deltaGroupId(Message* message, DispatchClient* client)
{
    // this packet is sent by the chatserver to update the group_id in the CREO6
    // it concerns the player itself and all the inrange players

    PlayerObject* const player = gWorldManager->getPlayerByAccId(message->getUint32());  // the player whos group_id has changed
    if(player == NULL)
    {
        DLOG(WARNING) << "GroupManager::_processIsmGroupCREO6deltaGroupId PlayerAccId not found";
        return;
    }

    //this makes the player a member of the group
    uint64 id = message->getUint64();
    const uint64 leaderId = message->getUint64();

    // The group has another leader, nothing else is new for this member.
    if(id != 0 && player->getGroupId() == id)
    {
        GroupObject* own = getGroupObject(id);
        const Uint64List* members = own ? own->getPlayerList() : NULL;
        if(members && std::find(members->begin(), members->end(), player->getId()) != members->end())
        {
            _setLeader(own, leaderId);
            return;
        }
    }

    //did he just leave the group - is the id zero ?
    if(id == 0)
    {
        GroupObject* group = getGroupObject(player->getGroupId());
        if(group != NULL)
        {
            //got it - just remove him from the group
            group->removePlayer(player->getId());

            //if the group is now empty we need to delete it
            Uint64List* groupList = group->getPlayerList();
            if(groupList->size() == 0)
            {
                deleteGroupObject(player->getGroupId());
                delete(group);
            }
        }
    }

    player->setGroupId(id);

    if(id == 0)
    {
        _updateGroupWaypoint(player, NULL);
        player->refreshMovement();
    }

    if(id != 0)
    {
        //check if a group with that Id already exists
        GroupObject* group;
        group = getGroupObject(id);

        if(group != NULL)
        {
            //yes - just add the player
            group->addPlayer(player->getId());
        }
        else
        {
            //add a new group
            group = new GroupObject(id);
            addGroupObject(group);
            group->addPlayer(player->getId());
        }
        _setLeader(group, leaderId);
        player->refreshMovement();

        // joined while playing music: a band playing another song stops it ("You must play
        // the same song as the band.")
        gEntertainerManager->checkBandOnGroupJoin(player);
    }

    // to in-range folks
    ObjectSet result_set;

    gSpatialIndexManager->getObjectsInRange(player,&result_set,ObjType_Creature,30.0,true);

    std::for_each(result_set.begin(), result_set.end(), [player] (Object* object) {
        if (object->getType() != ObjType_Player) {
            return;
        }

        PlayerObject* target = static_cast<PlayerObject*>(object);

        if(target->isConnected()) {
            gMessageLib->sendGroupIdUpdateDeltasCreo6(player->getGroupId(), player, target);
        }
    });

    // to self
    gMessageLib->sendGroupIdUpdateDeltasCreo6(player->getGroupId(), player, player);
}

//=======================================================================================================================

void GroupManager::_processIsmGroupLootModeResponse(Message* message, DispatchClient* client)
{
    PlayerObject* playerObject = gWorldManager->getPlayerByAccId(message->getUint32());  // the player whos group_id has changed
    if(playerObject == NULL)
    {
        return;
    }

    //send the SUI

    BStringVector availableLootModes;
    availableLootModes.push_back("Free for all");
    availableLootModes.push_back("Master Looter");
    availableLootModes.push_back("Lottery");
    availableLootModes.push_back("Random");

    gUIManager->createNewListBox(playerObject,"handleSetLootMode","@group:set_loot_type_title","@group:set_loot_type_text",availableLootModes,playerObject,SUI_Window_SelectGroupLootMode_Listbox);
}

//=======================================================================================================================

void GroupManager::_processIsmGroupLootMasterResponse(Message* message, DispatchClient* client)
{
    PlayerObject* playerObject = gWorldManager->getPlayerByAccId(message->getUint32());  // the player whos group_id has changed
    if(playerObject == NULL)
    {
        return;
    }

    //send the SUI
    PlayerList inRangeMembers	= playerObject->getInRangeGroupMembers(true);
    PlayerList::iterator it		= inRangeMembers.begin();

    BStringVector namesArray;

    while(it != inRangeMembers.end())
    {
        namesArray.push_back((*it)->getFirstName().getAnsi());
        ++it;
    }

    gUIManager->createNewPlayerSelectListBox(playerObject,"handleSetLootMaster","@group:master_looter_sui_title","@group:set_loot_type_text",namesArray,inRangeMembers,playerObject);
}

//=======================================================================================================================
// we want to update the group waypoint to the nearest Mission!


void GroupManager::sendGroupMissionUpdate(GroupObject* group)
{
    // called every few seconds, and when a member accepts a destroy mission
    if(!group)
    {
        return;
    }
    const std::vector<PlayerObject*> members = getZoneMembers(group->getId());

    // A member alone on the planet has their own missions' waypoints.
    MissionObject* mission = members.size() > 1 ? getZoneGroupMission(members) : NULL;
    for(PlayerObject* player : members)
    {
        _updateGroupWaypoint(player, mission);
    }
}

//=======================================================================================================================

std::vector<PlayerObject*> GroupManager::getZoneMembers(uint64 groupId)
{
    std::vector<PlayerObject*> members;
    GroupObject* group = groupId ? getGroupObject(groupId) : NULL;
    if(!group)
    {
        return members;
    }
    for(uint64 id : *group->getPlayerList())
    {
        // the list can hold a player twice, or one who has left
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
        if(player && player->getGroupId() == groupId && std::find(members.begin(), members.end(), player) == members.end())
        {
            members.push_back(player);
        }
    }
    return members;
}

//=======================================================================================================================

void GroupManager::_updateGroupWaypoint(PlayerObject* player, MissionObject* mission)
{
    Datapad* datapad = player->getDataPad();
    if(!datapad)
    {
        return;
    }
    WaypointObject* waypoint = datapad->getWaypointByName("@group:groupwaypoint");
    const uint16 planet = static_cast<uint16>(gWorldManager->getZoneId());

    // none any more, or left over from another planet
    if(waypoint && (!mission || waypoint->getPlanetCRC() != mission->getWaypoint()->getPlanetCRC()))
    {
        player->getController()->destroyObject(waypoint->getId());
        waypoint = NULL;
    }
    if(!mission)
    {
        return;
    }

    const glm::vec3 position = mission->getWaypoint()->getCoords();
    if(waypoint)
    {
        if(glm::distance(waypoint->getCoords(), position) < 1.0f)
        {
            return;		// there already: nothing to tell
        }
        waypoint->setCoords(position);
        std::stringstream sql;
        sql << "UPDATE " << mDatabase->galaxy() << ".waypoints SET x = " << position.x << ", y = " << position.y << ", z = " << position.z
            << " WHERE waypoint_id = " << waypoint->getId();
        mDatabase->executeAsyncSql(sql);
        gMessageLib->sendUpdateWaypoint(waypoint, ObjectUpdateChange, player);
    }
    else if(datapad->getCapacity())
    {
        datapad->requestNewWaypoint("@group:groupwaypoint", position, planet, Waypoint_blue);
    }
    else
    {
        return;
    }
    gMessageLib->SendSystemMessage(::common::OutOfBand("group","groupwaypoint"), player);
}

//=======================================================================================================================

MissionObject* GroupManager::getZoneGroupMission(const std::vector<PlayerObject*>& members)
{
    // Everybody's missions with a place on this planet: where their own
    // waypoint is now (a survey mission has none).
    std::vector<std::pair<MissionObject*, uint32> > missions;
    for(PlayerObject* member : members)
    {
        if(Datapad* datapad = member->getDataPad())
        {
            for(MissionObject* mission : *datapad->getMissions())
            {
                if(mission->isHere() && mission->getWaypoint()->getPlanetCRC())
                {
                    missions.push_back(std::make_pair(mission, 0));
                }
            }
        }
    }
    if(missions.empty())
    {
        return NULL;
    }

    // Each member is for the one nearest to them.
    for(PlayerObject* member : members)
    {
        const glm::vec3 position = member->getWorldPosition();
        std::min_element(missions.begin(), missions.end(),
            [&position] (const std::pair<MissionObject*, uint32>& a, const std::pair<MissionObject*, uint32>& b)
            {
                return glm::distance(position, a.first->getWaypoint()->getCoords()) < glm::distance(position, b.first->getWaypoint()->getCoords());
            })->second++;
    }
    return std::max_element(missions.begin(), missions.end(),
        [] (const std::pair<MissionObject*, uint32>& a, const std::pair<MissionObject*, uint32>& b) { return a.second < b.second; })->first;
}

//=======================================================================================================================

int32 GroupManager::getLeaderBurstRun(PlayerObject* player)
{
    GroupObject* group = player->getGroupId() ? getGroupObject(player->getGroupId()) : NULL;
    return group ? group->getLeaderBurstRun() : 0;
}

int32 GroupManager::getLeaderSlopeMove(PlayerObject* player)
{
    GroupObject* group = player->getGroupId() ? getGroupObject(player->getGroupId()) : NULL;
    return group ? group->getLeaderSlopeMove() : 0;
}

// "Lowers your chance of getting hit by melee/ranged attacks", of everybody in the group and the leader himself (a squad leader, 2004).
int32 GroupManager::getLeaderDefense(PlayerObject* player, bool ranged)
{
    GroupObject* group = player->getGroupId() ? getGroupObject(player->getGroupId()) : NULL;
    return group ? group->getLeaderDefense(ranged) : 0;
}

//=======================================================================================================================

void GroupManager::skillsChanged(PlayerObject* player)
{
    GroupObject* group = player->getGroupId() ? getGroupObject(player->getGroupId()) : NULL;
    if(group && group->getLeader() == player->getId())
    {
        _leaderKnown(group, player->getId(), player->getSkillModValue(SMod_group_burst_run), player->getSkillModValue(SMod_group_slope_move),
            player->getSkillModValue(SMod_group_melee_defense), player->getSkillModValue(SMod_group_ranged_defense));
    }
    player->refreshMovement();
}

//=======================================================================================================================

void GroupManager::_setLeader(GroupObject* group, uint64 leaderId)
{
    if(group->getLeader() == leaderId)
    {
        return;
    }
    if(PlayerObject* leader = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(leaderId)))
    {
        _leaderKnown(group, leaderId, leader->getSkillModValue(SMod_group_burst_run), leader->getSkillModValue(SMod_group_slope_move),
            leader->getSkillModValue(SMod_group_melee_defense), leader->getSkillModValue(SMod_group_ranged_defense));
        return;
    }

    // On another planet: what his skills give, from the database. Until it answers,
    // the old leader's don't count any more.
    _leaderKnown(group, leaderId, 0, 0, 0, 0);
    const uint64 groupId = group->getId();
    const std::string db = std::string(mDatabase->galaxy()) + ".";
    // and what he wears and holds gives
    const auto worn = [&] (const char* mod) {
        return "(SELECT CAST(LEAST(COALESCE(SUM(CAST(v.value AS SIGNED)), 0), " + std::to_string(gAttachmentManager->mostWorn()) + ") AS SIGNED) FROM " + db
            + "items i JOIN " + db + "item_attributes v ON v.item_id = i.id JOIN " + db + "attributes a ON a.id = v.attribute_id WHERE i.parent_id = "
            + std::to_string(leaderId) + " AND a.name = '" + ::common::kModLine + mod + "')";
    };
    std::stringstream sql;
    const char* separator = "SELECT ";
    for(const uint32 mod : { SMod_group_burst_run, SMod_group_slope_move, SMod_group_melee_defense, SMod_group_ranged_defense })
    {
        sql << separator << "CAST(COALESCE(SUM(IF(m.skillmod_id = " << mod << ", m.value, 0)), 0) AS SIGNED) + "
            << worn(gSkillManager->getSkillModById(mod).getAnsi());
        separator = ", ";
    }
    sql << " FROM " << mDatabase->galaxy() << ".character_skills s JOIN " << mDatabase->galaxy() << ".skills_skillmods m ON m.skill_id = s.skill_id"
        << " WHERE s.character_id = " << leaderId;
    mDatabase->executeAsyncSql(sql, [this, groupId, leaderId] (DatabaseResult* result) {
        if(!result || !result->getResultSet() || !result->getResultSet()->next())
        {
            return;
        }
        GroupObject* group = getGroupObject(groupId);
        if(group && group->getLeader() == leaderId)
        {
            sql::ResultSet& row = *result->getResultSet();
            _leaderKnown(group, leaderId, row.getInt(1), row.getInt(2), row.getInt(3), row.getInt(4));
        }
    });
}

//=======================================================================================================================

void GroupManager::_leaderKnown(GroupObject* group, uint64 leaderId, int32 burstRun, int32 slopeMove, int32 meleeDefense, int32 rangedDefense)
{
    const bool same = group->getLeaderSlopeMove() == slopeMove;
    group->setLeader(leaderId, burstRun, slopeMove, meleeDefense, rangedDefense);
    if(same)
    {
        return;
    }
    for(PlayerObject* member : getZoneMembers(group->getId()))
    {
        member->refreshMovement();
    }
}

//=======================================================================================================================

GroupObject* GroupManager::getGroupObject(uint64 id)
{
    GroupList::iterator it = mGroupList.begin();
    while(it != mGroupList.end())
    {
        if((*it)->getId() == id)
            return (*it);

        it++;
    }
    return NULL;
}

void GroupManager::deleteGroupObject(uint64 id)
{
    GroupList::iterator it = mGroupList.begin();
    while(it != mGroupList.end())
    {
        if((*it)->getId() == id)
            it = mGroupList.erase(it);
        if(it != mGroupList.end())
            it++;
    }
}

//======================================================================================================================

void GroupManager::_processIsmGroupInviteInRangeRequest(Message *message, DispatchClient* client)
{
    PlayerObject* sender = gWorldManager->getPlayerByAccId(message->getUint32());
    PlayerObject* target = gWorldManager->getPlayerByAccId(message->getUint32());

    if( sender == NULL || target == NULL )
    {
        return;
    }

    if (gSpaceManager->inSpace() ? gSpaceManager->canSee(sender, target) : glm::distance(sender->getWorldPosition(), target->getWorldPosition()) < 90)
    {
        gMessageLib->sendIsmGroupInviteInRangeResponse(sender, target, true);
    }
    else
    {
        gMessageLib->sendIsmGroupInviteInRangeResponse(sender, target, false);
    }

}
