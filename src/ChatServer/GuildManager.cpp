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

#include "GuildManager.h"

#include "Channel.h"
#include "ChatAvatarId.h"
#include "ChatManager.h"
#include "ChatMessageLib.h"
#include "ChatOpcodes.h"
#include "Mail.h"
#include "Player.h"

#include "Common/atMacroString.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/GuildStore.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include <cppconn/resultset.h>

#include <ctime>

using common::Guild;
using common::GuildMember;

GuildManager* GuildManager::mSingleton = NULL;

namespace {
// Rooms are found by number: those of groups begin at 0xf0000000, those that players have made count from 1.
const uint32 kFirstRoom = 0xe0000000;

// in milliseconds
const uint64 kTickInterval = 60000;

std::string number(uint64 value)
{
    return std::to_string(value);
}

int64 seconds()
{
    return static_cast<int64>(time(NULL));
}

BString text(const std::string& value)
{
    return BString::fromUtf8(value);
}
}

//======================================================================================================================

GuildManager* GuildManager::Init(Database* database, MessageDispatch* dispatch, DispatchClient* client)
{
    if (!mSingleton)
    {
        mSingleton = new GuildManager(database, dispatch, client);
    }
    return mSingleton;
}

GuildManager::GuildManager(Database* database, MessageDispatch* dispatch, DispatchClient* client)
    : mDatabase(database), mMessageDispatch(dispatch), mClient(client), mSchema(std::string(database->galaxy()) + "."), mNextTick(0)
{
    mMessageDispatch->RegisterMessageCallback(opIsmGuildRequest, std::bind(&GuildManager::_processRequest, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmGuildSay, std::bind(&GuildManager::_processSay, this, std::placeholders::_1, std::placeholders::_2));

    mLoaded = guildstore::load(mDatabase, 0, mGuilds);
    if (!mLoaded)
    {
        LOG(ERR) << "Guilds: the tables can't be read (migration 348): there are none";
        return;
    }
    for (const auto& guild : mGuilds)
    {
        for (const auto& member : guild.second.members)
        {
            mGuildByCharacter[member.first] = guild.first;
        }
    }
    for (int i = 0; i < 2; ++i)
    {
        if (DatabaseResult* result = mDatabase->executePrepared("SELECT LOWER(name) FROM " + mSchema + (i ? "name_reserved" : "name_profane"), DatabaseParams()))
        {
            while (result->getResultSet() && result->getResultSet()->next())
            {
                std::string word;
                for (char letter : std::string(result->getResultSet()->getString(1).c_str()))
                {
                    word += letter == ' ' ? std::string() : std::string(1, letter);
                }
                (i ? mReservedNames : mRefusedWords).insert(word);
            }
            mDatabase->destroyResult(result);
        }
    }
    // names that contain "profanity or starwars faction names" are refused (swganh wiki, "Guilds")
    mReservedNames.insert({"rebel", "rebels", "imperial", "imperials", "neutral"});
    LOG(INFO) << "Guilds: " << mGuilds.size() << " with " << mGuildByCharacter.size() << " members";
}

GuildManager::~GuildManager()
{
    mMessageDispatch->UnregisterMessageCallback(opIsmGuildRequest);
    mMessageDispatch->UnregisterMessageCallback(opIsmGuildSay);
    mSingleton = NULL;
}

//======================================================================================================================

bool GuildManager::_write(const std::string& sql, const DatabaseParams& params)
{
    DatabaseResult* result = mDatabase->executePrepared(sql, params);
    if (!result)
    {
        return false;
    }
    mDatabase->destroyResult(result);
    return true;
}

uint64 GuildManager::_number(const std::string& sql, const DatabaseParams& params, uint64 otherwise)
{
    uint64 value = otherwise;
    if (DatabaseResult* result = mDatabase->executePrepared(sql, params))
    {
        if (result->getResultSet() && result->getResultSet()->next())
        {
            value = result->getResultSet()->getUInt64(1);
        }
        mDatabase->destroyResult(result);
    }
    return value;
}

Guild* GuildManager::_guild(uint32 id)
{
    auto found = mGuilds.find(id);
    return found == mGuilds.end() ? NULL : &found->second;
}

const Guild* GuildManager::_guildOf(uint64 character) const
{
    auto member = mGuildByCharacter.find(character);
    auto guild = member == mGuildByCharacter.end() ? mGuilds.end() : mGuilds.find(member->second);
    return guild == mGuilds.end() ? NULL : &guild->second;
}

Guild* GuildManager::_guildOf(uint64 character)
{
    return const_cast<Guild*>(static_cast<const GuildManager*>(this)->_guildOf(character));
}

const Guild* GuildManager::_guildNamed(const std::string& typed) const
{
    const std::string wanted = common::GuildLowered(common::GuildText(typed));
    const Guild* byName = NULL;
    for (const auto& guild : mGuilds)
    {
        if (common::GuildLowered(guild.second.abbreviation) == wanted)
        {
            return &guild.second;
        }
        if (common::GuildLowered(guild.second.name) == wanted)
        {
            byName = &guild.second;
        }
    }
    return byName;
}

std::string GuildManager::_nameFault(const std::string& name, const std::string& abbreviation, uint32 own) const
{
    std::string fault = common::GuildTextFault(name, 1, common::kLongestGuildName, mRefusedWords, mReservedNames);
    if (!fault.empty())
    {
        return "name_" + fault;
    }
    fault = common::GuildTextFault(abbreviation, 1, common::kLongestGuildAbbreviation, mRefusedWords, mReservedNames);
    if (!fault.empty())
    {
        return "abbrev_" + fault;
    }
    for (const auto& guild : mGuilds)
    {
        if (guild.first == own)
        {
            continue;
        }
        if (common::GuildLowered(guild.second.name) == common::GuildLowered(name))
        {
            return "name_in_use";
        }
        if (common::GuildLowered(guild.second.abbreviation) == common::GuildLowered(abbreviation))
        {
            return "abbrev_in_use";
        }
    }
    return "";
}

//======================================================================================================================

void GuildManager::_say(uint64 character, const std::string& key, const std::string& tu, const std::string& tt, const std::string& to) const
{
    if (Player* player = gChatManager->getPlayerbyId(character))
    {
        gChatMessageLib->sendSystemMessageProper(player, 0, "", "guild", key.c_str(), "", "", text(to), 0, "", "", text(tt), 0, 0, 0, "", "", text(tu));
    }
}

void GuildManager::_sayFailed(Player* player) const
{
    gChatMessageLib->sendSystemMessage(player, text("Nothing has been changed. Please try again later."));
}

void GuildManager::_mail(const Guild& guild, uint64 receiver, const std::string& subject, const std::string& body, const std::string& tu, const std::string& tt,
    const std::string& to) const
{
    const size_t colon = body.find(':');
    atMacroString macro;
    macro.addMBstf(body.substr(0, colon).c_str(), body.substr(colon + 1).c_str());
    macro.addTU(text(tu));
    macro.addTT(text(tt));
    macro.addTO(text(to));
    macro.addTextModule();

    // the guild is the sender (swganh wiki, ChatPersistentMessageToClient)
    Mail* mail = new Mail();
    mail->setSender(BString(guild.name.c_str()));
    mail->setSubject(BString(("@" + subject).c_str()));
    mail->setText(BString(""));
    mail->setStatus(MailStatus_New);
    mail->setTime(static_cast<uint32>(time(NULL)));
    mail->setAttachments(macro.assemble());
    gChatManager->sendSystemMailMessage(mail, receiver);
}

void GuildManager::_mailAll(const Guild& guild, uint32 permission, const std::string& subject, const std::string& body, const std::string& tu, const std::string& tt,
    const std::string& to) const
{
    for (const auto& member : guild.members)
    {
        if (!permission || guild.may(member.first, permission))
        {
            _mail(guild, member.first, subject, body, tu, tt, to);
        }
    }
}

//======================================================================================================================
//
// After a change

void GuildManager::_load(uint32 id)
{
    common::Guilds found;
    if (!guildstore::load(mDatabase, id, found))
    {
        LOG(WARNING) << "Guilds: " << id << " can't be read again; it stays as it was";
        return;
    }
    if (Guild* old = _guild(id))
    {
        for (const auto& member : old->members)
        {
            auto entry = mGuildByCharacter.find(member.first);
            if (entry != mGuildByCharacter.end() && entry->second == id)
            {
                mGuildByCharacter.erase(entry);
            }
        }
        mGuilds.erase(id);
    }
    if (!found.count(id))
    {
        // no more on the lists of houses ("guild:ABC", migration 349)
        _write("DELETE FROM " + mSchema + "structure_admin_data WHERE PlayerID = ?", {number(id)});
        return;
    }
    for (const auto& member : found[id].members)
    {
        mGuildByCharacter[member.first] = id;
    }
    mGuilds[id] = found[id];
}

void GuildManager::_changed(uint32 id)
{
    _write("UPDATE " + mSchema + "guilds SET version = version + 1 WHERE id = ?", {number(id)});
    _load(id);
    _updateRoom(id);
    _tellZones(id);
}

// Zones that don't run are left out by the ConnectionServer. One that has missed it sees it by the version within a minute.
void GuildManager::_tellZones(uint32 id)
{
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT id FROM " + mSchema + "config_process_list WHERE id >= " + number(CR_Corellia) + " AND port > 0 AND status > 0",
        DatabaseParams()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            gMessageFactory->StartMessage();
            gMessageFactory->addUint32(opIsmGuildChanged);
            gMessageFactory->addUint32(id);
            mClient->SendChannelA(gMessageFactory->EndMessage(), AdminAccountId, static_cast<uint8>(result->getResultSet()->getUInt(1)), 2);
        }
        mDatabase->destroyResult(result);
    }
}

//======================================================================================================================
//
// The guild's room: SWG.<galaxy>.guild.<id>.GuildChat (swganh wiki, VoiceChatChannelInfo). There as long as one of its members is.

bool GuildManager::isGuildRoom(uint32 channelId) const
{
    return channelId > kFirstRoom && mRooms.count(channelId - kFirstRoom);
}

bool GuildManager::mayEnter(Player* player, uint32 channelId) const
{
    const Guild* guild = _guildOf(player->getCharId());
    return guild && channelId == kFirstRoom + guild->id;
}

void GuildManager::_enterRoom(Channel* channel, Player* player)
{
    if (player->getAddPending() || channel->findUser(player))
    {
        return;
    }
    ChatAvatarId* avatar = new ChatAvatarId();
    avatar->setPlayer(player);
    avatar->setGalaxy(gChatManager->getGalaxyName());
    channel->addUser(avatar);
    // a room list of one: the client takes a room for the guild's by that (ChatOnCreateRoom is for rooms that players make)
    ChannelList one(1, channel);
    gChatMessageLib->sendChatRoomList(player->getClient(), &one);
    gChatMessageLib->sendChatOnEnteredRoom(player->getClient(), avatar, channel, 0);
}

void GuildManager::_leaveRoom(Channel* channel, Player* player)
{
    if (ChatAvatarId* avatar = channel->findUser(player))
    {
        gChatMessageLib->sendChatOnLeaveRoom(player->getClient(), avatar, channel, 0);
        channel->removeUser(player);
        delete avatar;
    }
}

void GuildManager::_updateRoom(uint32 id)
{
    const Guild* guild = _guild(id);
    auto room = mRooms.find(id);
    if (room != mRooms.end())
    {
        const ChatAvatarIdList inside = *room->second->getUserList();
        for (ChatAvatarId* avatar : inside)
        {
            Player* player = avatar->getPlayer();
            if (!guild || !guild->member(player->getCharId()))
            {
                _leaveRoom(room->second, player);
                gChatMessageLib->sendChatOnDestroyRoom(player->getClient(), room->second, 0);
            }
        }
        if (!guild)
        {
            gChatManager->unregisterChannel(room->second);
            delete room->second;
            mRooms.erase(room);
        }
        else
        {
            room->second->setTitle(BString(guild->name.c_str()));
        }
    }
    if (!guild)
    {
        return;
    }
    for (const auto& member : guild->members)
    {
        Player* player = gChatManager->getPlayerbyId(member.first);
        if (!player || player->getAddPending())
        {
            continue;
        }
        Channel*& channel = mRooms[id];
        if (!channel)
        {
            channel = new Channel();
            channel->setId(kFirstRoom + id);
            channel->setCreator(gSystemAvatar);
            channel->setOwner(gSystemAvatar);
            channel->setName(BString(("guild." + number(id) + ".GuildChat").c_str()));
            channel->setGalaxy(gChatManager->getGalaxyName());
            channel->setTitle(BString(guild->name.c_str()));
            channel->setPrivate(1);
            gChatManager->registerChannel(channel, true);
        }
        _enterRoom(channel, player);
    }
}

void GuildManager::playerReady(Player* player)
{
    if (const Guild* guild = _guildOf(player->getCharId()))
    {
        const int64 now = seconds();
        const uint32 id = guild->id;
        mDatabase->executePreparedAsync("UPDATE " + mSchema + "guild_members SET last_seen = ? WHERE character_id = ?", {number(now), number(player->getCharId())}, [] (DatabaseResult*) {});
        mGuilds[id].members[player->getCharId()].lastSeen = now;
        _updateRoom(id);
    }
}

void GuildManager::leaveRoom(Player* player)
{
    for (const auto& room : mRooms)
    {
        _leaveRoom(room.second, player);
    }
}

void GuildManager::playerGone(Player* player)
{
    leaveRoom(player);
    if (Guild* guild = _guildOf(player->getCharId()))
    {
        const int64 now = seconds();
        guild->members[player->getCharId()].lastSeen = now;
        mDatabase->executePreparedAsync("UPDATE " + mSchema + "guild_members SET last_seen = ? WHERE character_id = ?", {number(now), number(player->getCharId())}, [] (DatabaseResult*) {});
    }
}

// /guild and /guildsay, for whoever writes that and not into the room itself
void GuildManager::_processSay(Message* message, DispatchClient* client)
{
    Player* player = gChatManager->getPlayerByAccId(client->getAccountId());
    BString said;
    said.setType(BSTRType_Unicode16);
    said.setLength(512);
    message->getStringUnicode16(said);
    if (!player)
    {
        return;
    }
    const Guild* guild = _guildOf(player->getCharId());
    auto room = guild ? mRooms.find(guild->id) : mRooms.end();
    if (room == mRooms.end())
    {
        gChatMessageLib->sendSystemMessageProper(player, 0, "", "error_message", "not_in_guild", "", "", "", 0, "", "", "", 0, 0, 0, "", "", "");
        return;
    }
    gChatMessageLib->sendChatRoomMessage(room->second, gChatManager->getGalaxyName(), player->getName(), said);
}

//======================================================================================================================
//
// Mails to all members, for who has the permission for it

bool GuildManager::mayMailGuild(Player* player) const
{
    const Guild* guild = _guildOf(player->getCharId());
    if (!guild)
    {
        gChatMessageLib->sendSystemMessageProper(player, 0, "", "error_message", "not_in_guild", "", "", "", 0, "", "", "", 0, 0, 0, "", "", "");
        return false;
    }
    if (!guild->may(player->getCharId(), common::GuildPermission_Mail))
    {
        _say(player->getCharId(), "generic_fail_no_permission");
        return false;
    }
    return true;
}

void GuildManager::mailGuild(Player* player, const BString& subject, const BString& body, const BString& attachments)
{
    const Guild* guild = _guildOf(player->getCharId());
    if (!guild)
    {
        return;
    }
    LOG(INFO) << "Guilds: " << player->getCharId() << " writes to all of " << guild->id;
    for (const auto& member : guild->members)
    {
        Mail* mail = new Mail();
        mail->setSender(player->getName());
        mail->setSubject(subject);
        mail->setText(body);
        mail->setStatus(MailStatus_New);
        mail->setTime(static_cast<uint32>(time(NULL)));
        mail->setAttachments(attachments);
        gChatManager->sendSystemMailMessage(mail, member.first);
    }
}

//======================================================================================================================
//
// What a zone asks for. It has seen to the terminal and who is near; whether somebody may do it is decided here, as things are now.

void GuildManager::_processRequest(Message* message, DispatchClient* client)
{
    Player* player = gChatManager->getPlayerByAccId(client->getAccountId());
    const uint8 what = message->getUint8();
    const uint64 who = message->getUint64();
    const uint32 value = message->getUint32();
    BString first, second;
    message->getStringAnsi(first);
    message->getStringAnsi(second);
    if (!player || !mLoaded)
    {
        return;
    }
    const uint64 actor = player->getCharId();
    const std::string one = common::GuildText(first.getAnsi() ? first.getAnsi() : "");
    const std::string two = common::GuildText(second.getAnsi() ? second.getAnsi() : "");
    LOG(INFO) << "Guilds: " << actor << " asks for " << static_cast<uint32>(what) << ", " << who << ", " << value << ", '" << one << "', '" << two << "'";

    if (what == common::GuildRequest_Create)
    {
        _create(player, who, one, two);
        return;
    }
    if (what == common::GuildRequest_Sponsored)
    {
        _sponsored(player, who);
        return;
    }
    if (what == common::GuildRequest_Halls)
    {
        _sweepHalls();
        return;
    }
    Guild* guild = _guildOf(actor);
    if (!guild)
    {
        gChatMessageLib->sendSystemMessageProper(player, 0, "", "error_message", "not_in_guild", "", "", "", 0, "", "", "", 0, 0, 0, "", "", "");
        return;
    }

    const bool isLeader = guild->leader == actor;
    bool allowed = true;
    switch (what)
    {
    case common::GuildRequest_Disband:      allowed = guild->may(actor, common::GuildPermission_Disband); break;
    case common::GuildRequest_Accept:
    case common::GuildRequest_Decline:      allowed = guild->may(actor, common::GuildPermission_Accept); break;
    case common::GuildRequest_Kick:         allowed = guild->mayKick(actor, who); break;
    case common::GuildRequest_Title:        allowed = guild->may(actor, common::GuildPermission_Title); break;
    case common::GuildRequest_War:
    case common::GuildRequest_WarByName:    allowed = guild->may(actor, common::GuildPermission_War); break;
    case common::GuildRequest_NameChange:   allowed = guild->may(actor, common::GuildPermission_NameChange); break;
    case common::GuildRequest_Permission:
    case common::GuildRequest_NewLeader:
    case common::GuildRequest_Elections:    allowed = isLeader; break;
    default: break;
    }
    if (!allowed)
    {
        _say(actor, "generic_fail_no_permission");
        return;
    }

    switch (what)
    {
    case common::GuildRequest_Disband:      _disband(player, *guild); break;
    case common::GuildRequest_Accept:       _accept(player, *guild, who); break;
    case common::GuildRequest_Decline:      _decline(player, *guild, who); break;
    case common::GuildRequest_Kick:         _kick(player, *guild, who); break;
    case common::GuildRequest_Leave:
        _say(actor, "leave_self", guild->name);
        _leave(*guild, actor);
        break;
    case common::GuildRequest_Title:        _setTitle(player, *guild, who, one); break;
    case common::GuildRequest_Permission:   _setPermission(player, *guild, who, value, two == "+"); break;
    case common::GuildRequest_War:          _setWar(player, *guild, value, two == "+"); break;
    case common::GuildRequest_WarByName:
    {
        const Guild* other = _guildNamed(one);
        if (!other || other == guild)
        {
            _say(actor, "war_fail_no_such_guild");
            break;
        }
        _setWar(player, *guild, other->id, true);
        break;
    }
    case common::GuildRequest_NameChange:   _changeName(player, *guild, one, two); break;
    case common::GuildRequest_NewLeader:    _newLeader(player, *guild, who); break;
    case common::GuildRequest_Elections:    _elections(player, *guild, value); break;
    case common::GuildRequest_Candidate:    _candidate(player, *guild, value != 0); break;
    case common::GuildRequest_Vote:         _vote(player, *guild, who); break;
    default:
        LOG(WARNING) << "Guilds: unknown request " << static_cast<uint32>(what);
        break;
    }
}

//======================================================================================================================

void GuildManager::_create(Player* player, uint64 hall, const std::string& name, const std::string& abbreviation)
{
    const uint64 actor = player->getCharId();
    if (_guildOf(actor))
    {
        _say(actor, "create_fail_in_guild");
        return;
    }
    const std::string fault = _nameFault(name, abbreviation, 0);
    if (!fault.empty())
    {
        _say(actor, "create_fail_" + fault);
        return;
    }
    // only in a hall of his own: "PA hall ownership is a requirement to be guild leader"
    if (_number("SELECT COUNT(*) FROM " + mSchema + "structures s INNER JOIN " + mSchema + "structure_type_data t ON (t.type = s.Type) WHERE s.ID = ? AND s.owner = ?"
        " AND t.object_string LIKE '%\\_guildhall\\_%'", {number(hall), number(actor)}, 0) == 0)
    {
        _say(actor, "generic_fail_no_permission");
        return;
    }

    // Sponsored elsewhere: that is over. Then the guild, him in it, and the hall.
    const std::string now = number(seconds());
    const auto sponsored = _number("SELECT guild_id FROM " + mSchema + "guild_sponsored WHERE character_id = ?", {number(actor)}, 0);
    bool done = _write("INSERT INTO " + mSchema + "guilds (name, abbreviation, leader, created, next_check) VALUES (?, ?, ?, ?, ?)",
        {name, abbreviation, number(actor), now, number(seconds() + common::kGuildCheckTime)});
    const uint32 id = done ? static_cast<uint32>(_number("SELECT id FROM " + mSchema + "guilds WHERE leader = ? AND name = ?", {number(actor), name}, 0)) : 0;
    done = id && _write("INSERT INTO " + mSchema + "guild_members (character_id, guild_id, permissions, joined, last_seen) VALUES (?, ?, 255, ?, ?)",
        {number(actor), number(id), now, now});
    if (!done)
    {
        _write("DELETE FROM " + mSchema + "guilds WHERE id = ?", {number(id)});
        _sayFailed(player);
        return;
    }
    _write("DELETE FROM " + mSchema + "guild_sponsored WHERE character_id = ?", {number(actor)});
    _write("INSERT INTO " + mSchema + "guild_halls (structure_id, guild_id) VALUES (?, ?) ON DUPLICATE KEY UPDATE guild_id = VALUES(guild_id)", {number(hall), number(id)});
    LOG(INFO) << "Guilds: " << actor << " has founded " << id << ", " << name << " <" << abbreviation << ">";
    if (sponsored)
    {
        _changed(static_cast<uint32>(sponsored));
    }
    _changed(id);
    // the client has no words for this
    gChatMessageLib->sendSystemMessage(player, text("You have founded the guild " + name + " <" + abbreviation + ">."));
}

void GuildManager::_disband(Player* player, Guild& guild)
{
    const Guild old = guild;
    const GuildMember* member = old.member(player->getCharId());
    if (!_write("DELETE FROM " + mSchema + "guilds WHERE id = ?", {number(old.id)}))
    {
        _sayFailed(player);
        return;
    }
    LOG(INFO) << "Guilds: " << player->getCharId() << " has disbanded " << old.id;
    _mailAll(old, 0, "guildmail:disband_subject", "guildmail:disband_text", member->name);
    _changed(old.id);
}

//======================================================================================================================
//
// He has agreed to it in the hall, where both of them are.

void GuildManager::_sponsored(Player* player, uint64 sponsor)
{
    const uint64 actor = player->getCharId();
    Guild* guild = _guildOf(sponsor);
    std::string name = player->getName().getAnsi();
    if (player->getLastName().getLength())
    {
        name += std::string(" ") + player->getLastName().getAnsi();
    }
    if (!guild || !guild->may(sponsor, common::GuildPermission_Sponsor))
    {
        _say(sponsor, "generic_fail_no_permission");
        return;
    }
    if (_guildOf(actor))
    {
        _say(sponsor, "sponsor_already_in_guild", name);
        return;
    }
    if (guild->members.size() >= common::kMostGuildMembers)
    {
        _say(sponsor, "sponsor_fail_full");
        return;
    }
    // "Accepting this will cancel your sponsorship for any other guilds"
    const uint32 id = guild->id;
    const auto before = _number("SELECT guild_id FROM " + mSchema + "guild_sponsored WHERE character_id = ?", {number(actor)}, 0);
    if (!_write("INSERT INTO " + mSchema + "guild_sponsored (character_id, guild_id, sponsor) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE guild_id = VALUES(guild_id), sponsor = VALUES(sponsor)",
        {number(actor), number(id), number(sponsor)}))
    {
        _sayFailed(player);
        return;
    }
    const std::string sponsorName = guild->member(sponsor)->name;
    _say(sponsor, "sponsor_accept", name);
    _say(sponsor, "sponsor_self", name, guild->name);
    _say(actor, "sponsor_target", sponsorName, guild->name);
    if (before != id)
    {
        // to those who can do something about it
        _mailAll(*guild, common::GuildPermission_Accept, "guildmail:sponsor_subject", "guildmail:sponsor_text", sponsorName, name);
    }
    if (before && before != id)
    {
        _changed(static_cast<uint32>(before));
    }
    _changed(id);
}

void GuildManager::_accept(Player* player, Guild& guild, uint64 who)
{
    const uint64 actor = player->getCharId();
    auto found = guild.sponsored.find(who);
    if (found == guild.sponsored.end())
    {
        // somebody else has been quicker
        _sayFailed(player);
        return;
    }
    const std::string name = found->second.name;
    if (_guildOf(who))
    {
        _say(actor, "sponsor_already_in_guild", name);
        return;
    }
    if (guild.members.size() >= common::kMostGuildMembers)
    {
        _say(actor, "sponsor_fail_full");
        return;
    }
    const uint32 id = guild.id;
    const std::string now = number(seconds());
    if (!_write("INSERT INTO " + mSchema + "guild_members (character_id, guild_id, joined, last_seen) VALUES (?, ?, ?, ?)", {number(who), number(id), now, now}))
    {
        _sayFailed(player);
        return;
    }
    _write("DELETE FROM " + mSchema + "guild_sponsored WHERE character_id = ?", {number(who)});
    const std::string own = guild.member(actor)->name;
    _say(actor, "accept_self", name, guild.name);
    _say(who, "accept_target", own, guild.name);
    _mailAll(guild, 0, "guildmail:accept_subject", "guildmail:accept_text", own, name);
    _mail(guild, who, "guildmail:accept_target_subject", "guildmail:accept_target_text", own, guild.name);
    _changed(id);
}

void GuildManager::_decline(Player* player, Guild& guild, uint64 who)
{
    const uint64 actor = player->getCharId();
    auto found = guild.sponsored.find(who);
    if (found == guild.sponsored.end() || !_write("DELETE FROM " + mSchema + "guild_sponsored WHERE character_id = ? AND guild_id = ?", {number(who), number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    const std::string own = guild.member(actor)->name;
    const std::string name = found->second.name;
    _say(actor, "decline_self", name, guild.name);
    _say(who, "decline_target", own, guild.name);
    _mailAll(guild, common::GuildPermission_Accept, "guildmail:decline_subject", "guildmail:decline_text", own, name);
    _mail(guild, who, "guildmail:decline_target_subject", "guildmail:decline_target_text", own, guild.name);
    _changed(guild.id);
}

void GuildManager::_kick(Player* player, Guild& guild, uint64 who)
{
    const uint64 actor = player->getCharId();
    const Guild old = guild;
    if (!_write("DELETE FROM " + mSchema + "guild_members WHERE character_id = ? AND guild_id = ?", {number(who), number(old.id)}))
    {
        _sayFailed(player);
        return;
    }
    _write("UPDATE " + mSchema + "guild_members SET vote = 0 WHERE guild_id = ? AND vote = ?", {number(old.id), number(who)});
    _say(actor, "kick_self", old.member(who)->name, old.name);
    _say(who, "kick_target", old.member(actor)->name, old.name);
    _mailAll(old, 0, "guildmail:kick_subject", "guildmail:kick_text", old.member(actor)->name, old.member(who)->name);
    _changed(old.id);
}

// By himself, or because the character is no more. A guild without its leader elects another one (reconstructed); nobody left: it is no more.
void GuildManager::_leave(Guild& guild, uint64 who)
{
    const Guild old = guild;
    const uint32 id = old.id;
    if (!_write("DELETE FROM " + mSchema + "guild_members WHERE character_id = ? AND guild_id = ?", {number(who), number(id)}))
    {
        return;
    }
    _write("UPDATE " + mSchema + "guild_members SET vote = 0 WHERE guild_id = ? AND vote = ?", {number(id), number(who)});
    // the characters that are left; not old.members, where one of those that are gone can still be
    if (_number("SELECT COUNT(*) FROM " + mSchema + "guild_members WHERE guild_id = ?", {number(id)}, 1) == 0)
    {
        LOG(INFO) << "Guilds: the last one has left " << id;
        _write("DELETE FROM " + mSchema + "guilds WHERE id = ?", {number(id)});
        _changed(id);
        return;
    }
    if (old.leader == who)
    {
        _write("UPDATE " + mSchema + "guilds SET leader = 0 WHERE id = ?", {number(id)});
    }
    _changed(id);
    Guild* now = _guild(id);
    if (!now)
    {
        return;
    }
    const GuildMember* member = old.member(who);
    _mailAll(*now, 0, "guildmail:leave_subject", "guildmail:leave_text", member ? member->name : "Somebody");
    if (old.leader == who && !now->electionsEnd && _openElections(*now, "open_elections_email"))
    {
        _changed(id);
    }
}

//======================================================================================================================

void GuildManager::_setTitle(Player* player, Guild& guild, uint64 who, const std::string& title)
{
    const uint64 actor = player->getCharId();
    const GuildMember* member = guild.member(who);
    const std::string fault = common::GuildTextFault(title, 0, common::kLongestGuildTitle, mRefusedWords, std::set<std::string>());
    if (!fault.empty())
    {
        _say(actor, "title_fail_" + fault);
        return;
    }
    if (!member || !_write("UPDATE " + mSchema + "guild_members SET title = ? WHERE character_id = ? AND guild_id = ?", {title, number(who), number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    _say(actor, "title_self", member->name, title);
    _say(who, "title_target", guild.member(actor)->name, title);
    _changed(guild.id);
}

void GuildManager::_setPermission(Player* player, Guild& guild, uint64 who, uint32 permission, bool allowed)
{
    if (!guild.member(who) || who == guild.leader || permission == 0 || permission > common::GuildPermission_Disband || (permission & (permission - 1))
        || !_write("UPDATE " + mSchema + "guild_members SET permissions = " + (allowed ? "permissions | ?" : "permissions & ~CAST(? AS UNSIGNED)") + " WHERE character_id = ? AND guild_id = ?",
        {number(permission), number(who), number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    _changed(guild.id);
}

void GuildManager::_setWar(Player* player, Guild& guild, uint32 other, bool declared)
{
    const Guild* enemy = _guild(other);
    if (!enemy || enemy == &guild)
    {
        _say(player->getCharId(), "war_fail_no_such_guild");
        return;
    }
    const bool written = declared ? _write("INSERT IGNORE INTO " + mSchema + "guild_enemies (guild_id, enemy_id) VALUES (?, ?)", {number(guild.id), number(other)})
        : _write("DELETE FROM " + mSchema + "guild_enemies WHERE guild_id = ? AND enemy_id = ?", {number(guild.id), number(other)});
    if (!written)
    {
        _sayFailed(player);
        return;
    }
    LOG(INFO) << "Guilds: " << guild.id << (declared ? " declares war on " : " ends its war with ") << other;
    _changed(guild.id);
}

//======================================================================================================================
//
// "The change will take place in approximately 7 days, if there are no conflicts at that time."

void GuildManager::_changeName(Player* player, Guild& guild, const std::string& name, const std::string& abbreviation)
{
    const uint64 actor = player->getCharId();
    const std::string fault = _nameFault(name, abbreviation, guild.id);
    if (!fault.empty())
    {
        // there are no words of their own for names that are taken
        _say(actor, (fault.find("in_use") != std::string::npos ? "create_fail_" : "namechange_fail_") + fault);
        return;
    }
    if (!_write("UPDATE " + mSchema + "guilds SET new_name = ?, new_abbreviation = ?, new_name_by = ?, new_name_at = ? WHERE id = ?",
        {name, abbreviation, guild.member(actor)->name, number(seconds() + common::kGuildNameChangeTime), number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    _say(actor, "namechange_self", name, abbreviation);
    _changed(guild.id);
}

void GuildManager::_nameDue(Guild& guild)
{
    const uint32 id = guild.id;
    const std::string fault = _nameFault(guild.newName, guild.newAbbreviation, id);
    const Guild old = guild;
    const std::string clear = "new_name = '', new_abbreviation = '', new_name_at = 0 WHERE id = ?";
    if (!fault.empty() || !_write("UPDATE " + mSchema + "guilds SET name = new_name, abbreviation = new_abbreviation, " + clear, {number(id)}))
    {
        LOG(INFO) << "Guilds: " << id << " can't be called " << old.newName << " <" << old.newAbbreviation << ">: " << fault;
        _write("UPDATE " + mSchema + "guilds SET " + clear, {number(id)});
        _changed(id);
        if (old.leader && !fault.empty())
        {
            _mail(old, old.leader, "guildmail:namechange_subject", "guild:create_fail_" + fault);
        }
        return;
    }
    _changed(id);
    if (const Guild* now = _guild(id))
    {
        _mailAll(*now, 0, "guildmail:namechange_subject", "guildmail:namechange_text", now->name, now->abbreviation, old.newNameBy);
    }
}

//======================================================================================================================
//
// Leaders: the old one becomes "a normal member" and his "leader permissions will be revoked"

bool GuildManager::_makeLeader(Guild& guild, uint64 who, bool votedOut)
{
    const std::string id = number(guild.id);
    const uint64 old = guild.leader;
    if (!_write("UPDATE " + mSchema + "guilds SET former_leader = ?, leader = ? WHERE id = ?", {number(votedOut ? old : 0), number(who), id}))
    {
        return false;
    }
    _write("UPDATE " + mSchema + "guild_members SET permissions = IF(character_id = ?, 255, 0) WHERE guild_id = ? AND character_id IN (?, ?)", {number(who), id, number(who), number(old)});
    LOG(INFO) << "Guilds: " << who << " leads " << guild.id << " now, after " << old;
    return true;
}

void GuildManager::_newLeader(Player* player, Guild& guild, uint64 who)
{
    const uint64 actor = player->getCharId();
    const uint32 id = guild.id;
    if (who == actor)
    {
        _say(actor, "already_leader");
        return;
    }
    if (!guild.member(who))
    {
        _say(actor, "ml_fail");
        return;
    }
    if (!_makeLeader(guild, who, false))
    {
        _sayFailed(player);
        return;
    }
    const std::string name = guild.member(who)->name;
    _say(actor, "ml_success");
    _say(who, "ml_you_are_leader");
    _mailAll(guild, 0, "guildmail:leaderchange_subject", "guildmail:leaderchange_text", name);
    _changed(id);
}

//======================================================================================================================
//
// Elections (update notes of 24 March 2005): the leader opens them, or his long absence does; two weeks later the votes are counted.

bool GuildManager::_openElections(Guild& guild, const char* mail)
{
    if (!_write("UPDATE " + mSchema + "guild_members SET candidate = 0, vote = 0 WHERE guild_id = ?", {number(guild.id)})
        || !_write("UPDATE " + mSchema + "guilds SET elections_end = ? WHERE id = ?", {number(seconds() + common::kGuildElectionTime), number(guild.id)}))
    {
        return false;
    }
    const std::string key = std::string("guild:") + mail;
    _mailAll(guild, 0, key + "_subject", key + "_body");
    return true;
}

void GuildManager::_elections(Player* player, Guild& guild, uint64 what)
{
    const uint64 actor = player->getCharId();
    if ((what == 1) == (guild.electionsEnd != 0) && what != 2)
    {
        _say(actor, guild.electionsEnd ? "vote_elections_open" : "vote_elections_closed");
        return;
    }
    if (what)
    {
        if (!_openElections(guild, "open_elections_email"))
        {
            _sayFailed(player);
            return;
        }
        _say(actor, "vote_elections_open");
        _changed(guild.id);
        return;
    }
    if (!_write("UPDATE " + mSchema + "guilds SET elections_end = 0 WHERE id = ?", {number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    _write("UPDATE " + mSchema + "guild_members SET candidate = 0, vote = 0 WHERE guild_id = ?", {number(guild.id)});
    _say(actor, "vote_elections_closed");
    _mailAll(guild, 0, "guild:closed_elections_email_subject", "guild:closed_elections_email_body");
    _changed(guild.id);
}

void GuildManager::_candidate(Player* player, Guild& guild, bool runs)
{
    const uint64 actor = player->getCharId();
    const bool already = guild.member(actor)->candidate;
    if (!guild.electionsEnd || already == runs)
    {
        _say(actor, !guild.electionsEnd ? "vote_elections_closed" : runs ? "vote_register_dupe" : "vote_not_registered");
        return;
    }
    if (!_write("UPDATE " + mSchema + "guild_members SET candidate = ? WHERE character_id = ? AND guild_id = ?", {runs ? "1" : "0", number(actor), number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    if (!runs)
    {
        _write("UPDATE " + mSchema + "guild_members SET vote = 0 WHERE vote = ? AND guild_id = ?", {number(actor), number(guild.id)});
    }
    _say(actor, runs ? "vote_register_congrats" : "vote_unregistered");
    _changed(guild.id);
}

void GuildManager::_vote(Player* player, Guild& guild, uint64 who)
{
    const uint64 actor = player->getCharId();
    const GuildMember* candidate = guild.member(who);
    if (!guild.electionsEnd || (who && !(candidate && candidate->candidate)))
    {
        _say(actor, !guild.electionsEnd ? "vote_elections_closed" : "vote_no_candidates");
        return;
    }
    if (!_write("UPDATE " + mSchema + "guild_members SET vote = ? WHERE character_id = ? AND guild_id = ?", {number(who), number(actor), number(guild.id)}))
    {
        _sayFailed(player);
        return;
    }
    _say(actor, who ? "vote_placed" : "vote_abstain", "", "", who ? candidate->name : "");
    _changed(guild.id);
}

void GuildManager::_electionDue(Guild& guild)
{
    const uint32 id = guild.id;
    const uint64 winner = common::GuildElectionWinner(guild);
    const bool incumbent = winner && winner == guild.leader;
    if (!winner)
    {
        // no leader, and nobody wants to be one: two more weeks (reconstructed)
        LOG(INFO) << "Guilds: " << id << " has no candidates";
        if (_openElections(guild, "open_elections_email"))
        {
            _changed(id);
        }
        return;
    }
    if (!incumbent && !_makeLeader(guild, winner, true))
    {
        return;
    }
    _write("UPDATE " + mSchema + "guilds SET elections_end = 0 WHERE id = ?", {number(id)});
    _write("UPDATE " + mSchema + "guild_members SET candidate = 0, vote = 0 WHERE guild_id = ?", {number(id)});
    const std::string key = incumbent ? "guild:public_election_inc" : "guild:public_election";
    _mailAll(guild, 0, key + "_subject", key + "_body", "", guild.name, guild.member(winner)->name);
    if (!incumbent)
    {
        _say(winner, "ml_you_are_leader");
    }
    _changed(id);
}

//======================================================================================================================
//
// Every minute

void GuildManager::Process()
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    if (mLoaded && now >= mNextTick)
    {
        mNextTick = now + kTickInterval;
        _tick();
    }
}

void GuildManager::_tick()
{
    // somebody has worked on the database by hand
    std::map<uint32, uint32> versions;
    DatabaseResult* result = mDatabase->executePrepared("SELECT id, version FROM " + mSchema + "guilds", DatabaseParams());
    if (!result)
    {
        return;
    }
    while (result->getResultSet() && result->getResultSet()->next())
    {
        versions[result->getResultSet()->getUInt(1)] = result->getResultSet()->getUInt(2);
    }
    mDatabase->destroyResult(result);
    std::set<uint32> stale;
    for (const auto& guild : mGuilds)
    {
        if (!versions.count(guild.first) || versions[guild.first] != guild.second.version)
        {
            stale.insert(guild.first);
        }
    }
    for (const auto& version : versions)
    {
        if (!mGuilds.count(version.first))
        {
            stale.insert(version.first);
        }
    }
    for (uint32 id : stale)
    {
        LOG(INFO) << "Guilds: " << id << " has been changed in the database";
        _load(id);
        _updateRoom(id);
        _tellZones(id);
    }

    _sweepCharacters();
    _sweepHalls();

    std::vector<uint32> all;
    for (const auto& guild : mGuilds)
    {
        all.push_back(guild.first);
    }
    const int64 now = seconds();
    for (uint32 id : all)
    {
        Guild* guild = _guild(id);
        if (guild && guild->newNameAt && guild->newNameAt <= now)
        {
            _nameDue(*guild);
            guild = _guild(id);
        }
        if (guild && guild->electionsEnd && guild->electionsEnd <= now)
        {
            _electionDue(*guild);
            guild = _guild(id);
        }
        if (guild && guild->nextCheck <= now)
        {
            _weeklyCheck(*guild);
        }
    }
}

// "Make weekly guild updates remove purged characters" (publish 5); here within a minute. A deleted character is archived first.
void GuildManager::_sweepCharacters()
{
    std::vector<uint64> gone;
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT m.character_id FROM " + mSchema + "guild_members m LEFT JOIN " + mSchema + "characters c ON (c.id = m.character_id)"
        " WHERE c.id IS NULL OR c.archived <> 0", DatabaseParams()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            gone.push_back(result->getResultSet()->getUInt64(1));
        }
        mDatabase->destroyResult(result);
    }
    for (uint64 character : gone)
    {
        const uint32 id = static_cast<uint32>(_number("SELECT guild_id FROM " + mSchema + "guild_members WHERE character_id = ?", {number(character)}, 0));
        if (Guild* guild = _guild(id))
        {
            LOG(INFO) << "Guilds: " << character << " of " << id << " has been deleted";
            _leave(*guild, character);
        }
    }

    std::set<uint32> guilds;
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT s.guild_id FROM " + mSchema + "guild_sponsored s LEFT JOIN " + mSchema + "characters c ON (c.id = s.character_id)"
        " WHERE c.id IS NULL OR c.archived <> 0", DatabaseParams()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            guilds.insert(result->getResultSet()->getUInt(1));
        }
        mDatabase->destroyResult(result);
    }
    if (!guilds.empty())
    {
        _write("DELETE s FROM " + mSchema + "guild_sponsored s LEFT JOIN " + mSchema + "characters c ON (c.id = s.character_id) WHERE c.id IS NULL OR c.archived <> 0", DatabaseParams());
        for (uint32 id : guilds)
        {
            _changed(id);
        }
    }
}

// A hall is that of its owner's guild; the ones that have been destroyed are forgotten.
void GuildManager::_sweepHalls()
{
    std::map<uint64, uint32> wrong;
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT s.ID, m.guild_id FROM " + mSchema + "structures s INNER JOIN " + mSchema + "structure_type_data t ON (t.type = s.Type)"
        " INNER JOIN " + mSchema + "guild_members m ON (m.character_id = s.owner) LEFT JOIN " + mSchema + "guild_halls h ON (h.structure_id = s.ID)"
        " WHERE t.object_string LIKE '%\\_guildhall\\_%' AND (h.guild_id IS NULL OR h.guild_id <> m.guild_id)", DatabaseParams()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            wrong[result->getResultSet()->getUInt64(1)] = result->getResultSet()->getUInt(2);
        }
        mDatabase->destroyResult(result);
    }
    std::map<uint64, uint32> known;
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT h.structure_id, h.guild_id, s.ID IS NULL FROM " + mSchema + "guild_halls h LEFT JOIN " + mSchema + "structures s"
        " ON (s.ID = h.structure_id)", DatabaseParams()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            known[result->getResultSet()->getUInt64(1)] = result->getResultSet()->getUInt(2);
            if (result->getResultSet()->getInt(3))
            {
                wrong[result->getResultSet()->getUInt64(1)] = 0;
            }
        }
        mDatabase->destroyResult(result);
    }
    std::set<uint32> guilds;
    for (const auto& hall : wrong)
    {
        const bool written = hall.second ? _write("INSERT INTO " + mSchema + "guild_halls (structure_id, guild_id) VALUES (?, ?) ON DUPLICATE KEY UPDATE guild_id = VALUES(guild_id)",
            {number(hall.first), number(hall.second)}) : _write("DELETE FROM " + mSchema + "guild_halls WHERE structure_id = ?", {number(hall.first)});
        if (written)
        {
            guilds.insert(hall.second);
            guilds.insert(known.count(hall.first) ? known[hall.first] : 0);
        }
    }
    for (uint32 id : guilds)
    {
        if (id)
        {
            _changed(id);
        }
    }
}

void GuildManager::_weeklyCheck(Guild& guild)
{
    const uint32 id = guild.id;
    const int64 now = seconds();
    _write("UPDATE " + mSchema + "guilds SET next_check = ? WHERE id = ?", {number(guild.nextCheck + ((now - guild.nextCheck) / common::kGuildCheckTime + 1) * common::kGuildCheckTime), number(id)});

    const uint64 least = _number("SELECT CAST(c.value AS UNSIGNED) FROM " + mSchema + "config_server c INNER JOIN " + mSchema + "config_server_attributes a ON (a.id = c.config_attributes_id)"
        " WHERE a.attribute = 'Guild_Min_Members' AND c.server_name = 'all'", DatabaseParams(), 1);
    if (guild.members.size() < least)
    {
        LOG(INFO) << "Guilds: " << id << " has only " << guild.members.size() << " members and is disbanded";
        const Guild old = guild;
        if (_write("DELETE FROM " + mSchema + "guilds WHERE id = ?", {number(id)}))
        {
            _mailAll(old, 0, "guildmail:disband_subject", "guildmail:disband_not_enough_members_text");
        }
        _changed(id);
        return;
    }
    const GuildMember* leader = guild.member(guild.leader);
    if (!guild.electionsEnd && !gChatManager->getPlayerbyId(guild.leader) && (!leader || now - leader->lastSeen >= common::kGuildAbsentTime))
    {
        LOG(INFO) << "Guilds: the leader of " << id << " hasn't been seen for long";
        _openElections(guild, "open_elections_absent_email");
    }
    _changed(id);
}
