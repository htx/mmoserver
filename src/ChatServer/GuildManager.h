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

#ifndef ANH_CHATSERVER_GUILD_MANAGER_H
#define ANH_CHATSERVER_GUILD_MANAGER_H

#include "Common/GuildRules.h"
#include "DatabaseManager/Database.h"
#include "Utils/bstring.h"
#include "Utils/typedefs.h"

#include <map>
#include <set>
#include <string>

class Channel;
class DispatchClient;
class Message;
class MessageDispatch;
class Player;

#define gGuildManager GuildManager::getSingletonPtr()

//======================================================================================================================
//
// The guilds of the galaxy (docs/GUILDS.md). Whatever is changed about one is decided here, one thing after the other, whichever planet the players are on:
// the zones only ask (opIsmGuildRequest) after they have looked at what they alone know (the terminal, who stands near). A change is written to the database
// first; then the guild is read again, its room gets who belongs into it, and the zones are told to read it too (opIsmGuildChanged).

class GuildManager
{
public:
    static GuildManager*	getSingletonPtr() { return mSingleton; }
    static GuildManager*	Init(Database* database, MessageDispatch* dispatch, DispatchClient* client);
    ~GuildManager();

    // names, elections and weekly checks that are due, characters that have been deleted
    void					Process();

    // his client is there: into his guild's room
    void					playerReady(Player* player);
    void					playerGone(Player* player);
    // of his own; he can come back (mayEnter)
    void					leaveRoom(Player* player);

    // whether he may (again) enter a room that is a guild's
    bool					mayEnter(Player* player, uint32 channelId) const;
    bool					isGuildRoom(uint32 channelId) const;

    // a mail to "guild": to every member. False, and the reason told, if he may not.
    bool					mayMailGuild(Player* player) const;
    void					mailGuild(Player* player, const BString& subject, const BString& text, const BString& attachments);

private:
    GuildManager(Database* database, MessageDispatch* dispatch, DispatchClient* client);

    void					_processRequest(Message* message, DispatchClient* client);
    void					_processSay(Message* message, DispatchClient* client);

    void					_create(Player* player, uint64 hall, const std::string& name, const std::string& abbreviation);
    void					_disband(Player* player, common::Guild& guild);
    void					_sponsored(Player* player, uint64 sponsor);
    void					_accept(Player* player, common::Guild& guild, uint64 who);
    void					_decline(Player* player, common::Guild& guild, uint64 who);
    void					_kick(Player* player, common::Guild& guild, uint64 who);
    void					_leave(common::Guild& guild, uint64 who);
    void					_setTitle(Player* player, common::Guild& guild, uint64 who, const std::string& title);
    void					_setPermission(Player* player, common::Guild& guild, uint64 who, uint32 permission, bool allowed);
    void					_setWar(Player* player, common::Guild& guild, uint32 other, bool declared);
    void					_changeName(Player* player, common::Guild& guild, const std::string& name, const std::string& abbreviation);
    void					_newLeader(Player* player, common::Guild& guild, uint64 who);
    void					_elections(Player* player, common::Guild& guild, uint64 what);
    void					_candidate(Player* player, common::Guild& guild, bool runs);
    void					_vote(Player* player, common::Guild& guild, uint64 who);

    bool					_openElections(common::Guild& guild, const char* mail);
    bool					_makeLeader(common::Guild& guild, uint64 who, bool votedOut);
    void					_tick();
    void					_sweepCharacters();
    void					_sweepHalls();
    void					_nameDue(common::Guild& guild);
    void					_electionDue(common::Guild& guild);
    void					_weeklyCheck(common::Guild& guild);

    // false: nothing has been changed
    bool					_write(const std::string& sql, const DatabaseParams& params);
    uint64					_number(const std::string& sql, const DatabaseParams& params, uint64 otherwise);
    // after a change: reads it again, puts who belongs there into its room and tells the zones
    void					_changed(uint32 guild);
    void					_load(uint32 guild);
    void					_tellZones(uint32 guild);
    void					_updateRoom(uint32 guild);
    void					_enterRoom(Channel* channel, Player* player);
    void					_leaveRoom(Channel* channel, Player* player);

    common::Guild*			_guildOf(uint64 character);
    const common::Guild*	_guildOf(uint64 character) const;
    common::Guild*			_guild(uint32 id);
    const common::Guild*	_guildNamed(const std::string& text) const;
    // the end of the client's text that says what is wrong with them, or empty
    std::string				_nameFault(const std::string& name, const std::string& abbreviation, uint32 own) const;

    void					_say(uint64 character, const std::string& key, const std::string& tu = "", const std::string& tt = "", const std::string& to = "") const;
    void					_sayFailed(Player* player) const;
    void					_mail(const common::Guild& guild, uint64 receiver, const std::string& subject, const std::string& text, const std::string& tu = "",
                                const std::string& tt = "", const std::string& to = "") const;
    // to all members with one of the permissions (0: to all)
    void					_mailAll(const common::Guild& guild, uint32 permission, const std::string& subject, const std::string& text, const std::string& tu = "",
                                const std::string& tt = "", const std::string& to = "") const;

    static GuildManager*	mSingleton;

    Database*				mDatabase;
    MessageDispatch*		mMessageDispatch;
    DispatchClient*			mClient;
    std::string				mSchema;
    bool					mLoaded;
    uint64					mNextTick;
    common::Guilds			mGuilds;
    std::map<uint64, uint32>	mGuildByCharacter;
    std::map<uint32, Channel*>	mRooms;
    std::set<std::string>	mRefusedWords;
    std::set<std::string>	mReservedNames;
};

#endif
