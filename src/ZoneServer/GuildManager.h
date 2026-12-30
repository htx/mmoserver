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

#ifndef ANH_ZONESERVER_GUILD_MANAGER_H
#define ANH_ZONESERVER_GUILD_MANAGER_H

#include "Common/GuildRules.h"
#include "UICallback.h"
#include "Utils/bstring.h"
#include "Utils/typedefs.h"

#include <map>
#include <set>
#include <string>
#include <vector>

class CreatureObject;
class Database;
class DispatchClient;
class HouseObject;
class Message;
class MessageDispatch;
class Object;
class PlayerObject;
class RadialMenu;

#define gGuildManager GuildManager::Instance()

//=============================================================================
//
// Guilds as a zone knows them (docs/GUILDS.md): a copy of what is in the database, for the names over the heads, for who may fight whom, and for the windows of
// the terminal in a guild hall. The ChatServer changes them: a zone asks it (_ask), and reads a guild again when it is told that something has changed.

class GuildManager : public UICallback
{
public:
    static GuildManager* Instance() { return mSingleton; }
    static void Init(Database* database, MessageDispatch* dispatch);

    const common::Guild*	guild(uint32 id) const;
    // NULL: in none
    const common::Guild*	guildOf(uint64 character) const;
    uint32			guildIdOf(uint64 character) const;
    bool			areAtWar(uint64 character, uint64 other) const;

    // the guild object, for a client that enters the zone
    void			show(PlayerObject* player) const;

    // the terminal in a hall
    RadialMenu*		menuFor(PlayerObject* player, Object* terminal);
    void			menuChosen(PlayerObject* player, Object* terminal, uint32 item);
    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

    // a hall, or any other structure, has gone from one to the other, or not
    void			structureHandedOver(uint64 structure, uint64 from, uint64 to, bool done);

    // commands
    void			showStatus(PlayerObject* player, PlayerObject* target) const;
    void			leave(PlayerObject* player);
    void			say(PlayerObject* player, const BString& text) const;

private:
    GuildManager(Database* database, MessageDispatch* dispatch);

    // the window that he has open (one at a time) and what it is about
    enum class Window
    {
        None, CreateName, CreateAbbreviation, Info, Disband, NewName, NewAbbreviation, Members, MemberOptions, Title, Permissions, Kick, Sponsor, SponsorConsent, Sponsored,
        SponsoredOptions, Enemies, Enemy, Leader, LeaderConsent, Hall, Vote, Standings
    };
    struct Talk
    {
        Window					window = Window::None;
        uint64					terminal = 0;
        uint32					guild = 0;
        uint64					about = 0;		// a member, a sponsored one, or who asks
        uint32					permissions = 0;
        std::string				name;
        std::vector<uint64>		rows;			// whom or what each line of a list means
    };

    void			_processChanged(Message* message, DispatchClient* client);
    void			_reload(uint32 id);
    void			_replace(uint32 id, const common::Guild* now);
    bool			_lookForMissed(uint64 callTime, void* ref);
    void			_showRelations(const std::set<uint64>& characters) const;

    void			_ask(PlayerObject* player, common::GuildRequest what, uint64 who = 0, uint32 number = 0, const std::string& first = "", const std::string& second = "") const;
    void			_say(PlayerObject* player, const std::string& key, const std::string& tu = "", const std::string& tt = "", const std::string& to = "") const;

    // the hall a terminal stands in, NULL for another building
    HouseObject*	_hallOf(const Object* terminal) const;
    const common::Guild*	_guildOfHall(const HouseObject* hall) const;
    bool			_inReach(const PlayerObject* player, const Object* thing) const;
    PlayerObject*	_near(PlayerObject* player, const std::string& name) const;
    // the hall belongs to a leader who has been voted out
    bool			_isLocked(const common::Guild& guild, const HouseObject* hall) const;
    // his guild if he is in the hall's and at its terminal, and the terminal isn't locked; else NULL, and he is told
    const common::Guild*	_member(PlayerObject* player, const Object* terminal) const;
    int64			_ownerSeen(uint64 owner);

    Talk&			_open(PlayerObject* player, Window window, uint64 terminal, uint32 guild);
    void			_list(PlayerObject* player, const char* title, const std::string& prompt, const std::vector<std::string>& rows, bool choose);
    void			_input(PlayerObject* player, const char* title, const std::string& prompt, size_t longest);
    void			_question(PlayerObject* player, const char* title, const std::string& prompt);

    void			_showInfo(PlayerObject* player, Object* terminal, const common::Guild& guild);
    void			_showMembers(PlayerObject* player, Object* terminal, const common::Guild& guild);
    void			_showOptions(PlayerObject* player, uint64 terminal, const common::Guild& guild, uint64 member);
    void			_showPermissions(PlayerObject* player, uint64 terminal, const common::Guild& guild, uint64 member, uint32 permissions);
    void			_showSponsored(PlayerObject* player, Object* terminal, const common::Guild& guild);
    void			_showEnemies(PlayerObject* player, Object* terminal, const common::Guild& guild);
    void			_showVotes(PlayerObject* player, Object* terminal, const common::Guild& guild, bool vote);
    void			_sponsor(PlayerObject* player, const Talk& talk, const common::Guild& guild, const std::string& name);
    void			_offerLead(PlayerObject* player, const Talk& talk, const common::Guild& guild, const std::string& name);
    void			_lead(PlayerObject* heir, const Talk& talk, bool accepted);
    void			_takeHall(PlayerObject* player, Object* terminal, bool sure);

    static GuildManager*			mSingleton;
    Database*						mDatabase;
    common::Guilds					mGuilds;
    std::map<uint64, uint32>		mGuildByCharacter;
    std::set<std::string>			mTags;			// as the clients have them
    uint32							mTagChanges;
    std::map<uint32, uint32>		mReloads;		// by guild: the answer to an older question than the last one doesn't count
    std::map<uint64, Talk>			mTalks;			// by player
    std::map<uint64, std::pair<uint64, uint64> >	mHandovers;		// halls that go to a new leader: from whom, to whom
    std::map<uint64, std::pair<int64, uint64> >		mOwnersSeen;	// halls' owners from outside: when they were there last, and when that was read
};

#endif
