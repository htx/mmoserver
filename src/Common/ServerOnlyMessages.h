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

#ifndef SRC_COMMON_SERVER_ONLY_MESSAGES_H_
#define SRC_COMMON_SERVER_ONLY_MESSAGES_H_

#include <cstdint>

namespace common {

// Messages the servers send each other through the ConnectionServer. Those who
// get them believe them: they carry credits, items, mails in the system's name
// or a player's move to another planet. The ConnectionServer drops them when
// they come from a client. The client doesn't know them: a message's number is
// the checksum of its name, and none of these belongs to a name in it.
//
// A new message between servers goes in here as well; the unit test compares
// this list with the opcode headers of the servers.
constexpr uint32_t kServerOnlyMessages[] = {
    // players coming, going and changing planets
    0xB88F5166,  // ClusterRegisterServer
    0x6B9E5323,  // ClusterClientConnect
    0x44E7E4FA,  // ClusterClientDisconnect
    0x12BEB7E8,  // ClusterZoneTransferRequestByTicket
    0xE259B191,  // ClusterZoneTransferRequestByPosition
    0xA608F0B2,  // ClusterZoneTransferApprovedByTicket
    0xF5E12559,  // ClusterZoneTransferApprovedByPosition
    0x7B4AF214,  // ClusterZoneTransferDenied
    0x74C4FC34,  // ClusterZoneTransferCharacter
    0x5E48A399,  // TutorialServerStatusRequest
    0x989EDF5A,  // TutorialServerStatusReply
    0x75C4DD84,  // ChatNotifySceneReady

    // credits, items and mails
    0x10000000,  // DeductMoneyMessage
    0x8737A639,  // BidAuctionAcceptedMessage
    0x4E5468E8,  // ProcessSendCreateItem
    0xAC2FD41D,  // ProcessCreateAuction
    0x4516EDA7,  // BankTipDustOff
    0x723BF836,  // BankTipDeduct
    0x1E33D16F,  // IsmBankChanged
    0x538D5162,  // IsmTradeBuy
    0x932BAF26,  // IsmTradeFetch
    0x059D769A,  // IsmTradeDone
    0x7B08578E,  // SendSystemMailMessage

    // friends and ignored players: the client sends commands for them
    0xB581F90D,  // NotifyChatAddFriend
    0x0336015C,  // NotifyChatRemoveFriend
    0x0D387DA5,  // NotifyChatAddIgnore
    0xBB8F85F4,  // NotifyChatRemoveIgnore
    0xC447E379,  // NotifyChatFindFriend
    0x35D536D9,  // FindFriendRequestPosition
    0x7347C6BF,  // FindFriendSendPosition
    0xDDA2B297,  // FindFriendCreateWaypoint

    // groups: likewise
    0x944F2822,  // IsmGroupInviteRequest
    0x3FDF93DF,  // IsmGroupInviteResponse
    0x19F89B8E,  // IsmGroupInviteInRangeRequest
    0xA4B7CA4C,  // IsmGroupInviteInRangeResponse
    0x384CBE2C,  // IsmGroupUnInvite
    0xF923A570,  // IsmGroupCREO6deltaGroupId
    0xEFF47552,  // IsmGroupDisband
    0x2629856B,  // IsmGroupLeave
    0xAD02C6DA,  // IsmGroupLootModeRequest
    0xF0D065EE,  // IsmGroupLootModeResponse
    0xE91B2BBD,  // IsmGroupLootMasterRequest
    0xCEBF0445,  // IsmGroupLootMasterResponse
    0x49BA6C4C,  // IsmGroupDismissGroupMember
    0x9338ADA4,  // IsmGroupMakeLeader
    0x2FB45F7B,  // IsmGroupPositionNotification
    0xB0CE545A,  // IsmGroupBaselineRequest
    0x2F46E3A3,  // IsmGroupAlterMissions
    0x39360616,  // IsmGroupSay

    // guilds
    0x2A9E81B2,  // IsmGuildRequest
    0x7A0FE237,  // IsmGuildChanged
    0xF731BE0B,  // IsmGuildSay

    // player cities
    0x1B7E40C6,  // IsmCityRequest
    0x5C30A98D,  // IsmCityChanged

    // staff and structures
    0x3F9D6D6E,  // IsmBroadcastPlanet
    0x8E41B5CB,  // IsmBroadcastGalaxy
    0xF2477D2C,  // IsmScheduleShutdown
    0x5E43AC09,  // IsmCancelShutdown
    0x8F603896,  // IsmHarvesterUpdate
    0xED4643B6,  // ISMUpdateStructureCondition
};

inline bool IsServerOnlyMessage(uint32_t opcode)
{
    for (uint32_t message : kServerOnlyMessages)
    {
        if (message == opcode)
        {
            return true;
        }
    }
    return false;
}

}  // namespace common

#endif  // SRC_COMMON_SERVER_ONLY_MESSAGES_H_
