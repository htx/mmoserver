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

#include "CellObject.h"
#include "HouseObject.h"
#include "PlayerObject.h"
#include "RadialMenu.h"
#include "SpaceManager.h"
#include "StructureManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/GuildStore.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

#include <algorithm>
#include <ctime>

using common::Guild;
using common::GuildMember;

GuildManager* GuildManager::mSingleton = NULL;

namespace {
// As far as the client offers the terminal's entries (datatables/player/radial_menu.iff); "nearby" and "standing by the PA terminal" are taken as the same.
const float kGuildRange = 16.0f;

// How often it looks for changes that it hasn't been told of, in milliseconds.
const uint64 kLookInterval = 60000;

// How long it believes when a hall's owner was last seen, in milliseconds.
const uint64 kSeenInterval = 600000;

// The client has numbers for a guild's own entries; for the rest there are those that are free for a server.
const RadialIdentifier kMenu_Transfer	= radId_serverMenu1;
const RadialIdentifier kMenu_Elections	= radId_serverMenu2;
const RadialIdentifier kMenu_Switch		= radId_serverMenu3;
const RadialIdentifier kMenu_Reset		= radId_serverMenu4;
const RadialIdentifier kMenu_Register	= radId_serverMenu5;
const RadialIdentifier kMenu_Vote		= radId_serverMenu6;
const RadialIdentifier kMenu_Standings	= radId_serverMenu7;
const RadialIdentifier kMenu_TakeHall	= radId_serverMenu8;

std::wstring wide(const std::string& text)
{
    return std::wstring(text.begin(), text.end());
}

// The client fills in names only in system messages and mails; for windows it needs the whole text: string/en/guild.stf.
std::string filled(std::string text, const std::string& tu, const std::string& tt = "")
{
    size_t at = text.find("%TU");
    if (at != std::string::npos)
    {
        text.replace(at, 3, tu);
    }
    at = text.find("%TT");
    if (at != std::string::npos)
    {
        text.replace(at, 3, tt);
    }
    return text;
}

const char* const kMemberOptionsPrompt  = "Select an operation from the list to perform on %TU and press Ok.";
const char* const kPermissionsPrompt    = "These are the current permissions set for %TU.  Permissions preceded by '+' are currently allowed, and those preceded by '-' are not.  "
    "Select a permission and press Ok to toggle it.";
const char* const kKickPrompt           = "Are you sure you want to kick %TU out of the guild?";
const char* const kTitlePrompt          = "Enter a title to set for %TU.";
const char* const kConsentPrompt        = "%TU wishes to sponsor you for membership in %TT.  Accepting this will cancel your sponsorship for any other guilds.  Do you accept sponsorship?";
const char* const kSponsoredPrompt      = "Sponsored for membership: %TU.\nYou may accept them into the guild, decline their membership, or cancel to leave them unchanged for now.";

bool canAct(PlayerObject* player)
{
    return player && player->isConnected() && !player->isIncapacitated() && !player->isDead();
}

BuildingObject* buildingOf(const Object* object)
{
    CellObject* cell = object ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(object->getParentId())) : NULL;
    return cell ? dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
}

std::string nameOf(PlayerObject* player)
{
    std::string name = player->getFirstName().getAnsi();
    if (player->getLastName().getLength())
    {
        name += std::string(" ") + player->getLastName().getAnsi();
    }
    return name;
}

PlayerObject* online(uint64 character)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(character));
    return player && player->isConnected() ? player : NULL;
}

bool isHall(HouseObject* house)
{
    const BString model = house ? house->getModelString() : BString();
    return model.getLength() && std::string(model.getAnsi()).find("_guildhall_") != std::string::npos;
}

std::string days(int64 until)
{
    const int64 left = std::max<int64>(until - static_cast<int64>(time(NULL)), 0);
    return left >= 2 * common::kGuildDay ? std::to_string((left + common::kGuildDay / 2) / common::kGuildDay) + " days" : std::to_string(left / 3600 + 1) + " hours";
}
}

//=============================================================================

void GuildManager::Init(Database* database, MessageDispatch* dispatch)
{
    if (!mSingleton)
    {
        mSingleton = new GuildManager(database, dispatch);
    }
}

GuildManager::GuildManager(Database* database, MessageDispatch* dispatch) : mDatabase(database), mTagChanges(0)
{
    if (!guildstore::load(mDatabase, 0, mGuilds))
    {
        LOG(WARNING) << "Guilds: the tables can't be read (migration 348)";
    }
    for (const auto& guild : mGuilds)
    {
        mTags.insert(guild.second.tag());
        for (const auto& member : guild.second.members)
        {
            mGuildByCharacter[member.first] = guild.first;
        }
    }
    dispatch->RegisterMessageCallback(opIsmGuildChanged, std::bind(&GuildManager::_processChanged, this, std::placeholders::_1, std::placeholders::_2));
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &GuildManager::_lookForMissed), 7, kLookInterval, NULL);
    LOG(INFO) << "Guilds: " << mGuilds.size() << " with " << mGuildByCharacter.size() << " members";
}

const Guild* GuildManager::guild(uint32 id) const
{
    auto found = mGuilds.find(id);
    return found == mGuilds.end() ? NULL : &found->second;
}

uint32 GuildManager::guildIdOf(uint64 character) const
{
    auto found = mGuildByCharacter.find(character);
    return found == mGuildByCharacter.end() ? 0 : found->second;
}

const Guild* GuildManager::guildOf(uint64 character) const
{
    return guild(guildIdOf(character));
}

bool GuildManager::areAtWar(uint64 character, uint64 other) const
{
    return common::AreGuildsAtWar(guildOf(character), guildOf(other));
}

void GuildManager::show(PlayerObject* player) const
{
    gMessageLib->sendGuildObject(mTags, mTagChanges, player);
}

//=============================================================================
//
// The copy follows the database.

void GuildManager::_processChanged(Message* message, DispatchClient* client)
{
    _reload(message->getUint32());
}

void GuildManager::_reload(uint32 id)
{
    const uint32 turn = ++mReloads[id];
    guildstore::loadAsync(mDatabase, id, [this, id, turn] (bool answered, common::Guilds& found)
    {
        if (answered && mReloads[id] == turn)
        {
            mReloads.erase(id);
            _replace(id, found.count(id) ? &found[id] : NULL);
        }
    });
}

bool GuildManager::_lookForMissed(uint64 callTime, void* ref)
{
    mDatabase->executePreparedAsync(std::string("SELECT id, version FROM ") + mDatabase->galaxy() + ".guilds", DatabaseParams(), [this] (DatabaseResult* result)
    {
        if (!result || !result->getResultSet())
        {
            return;
        }
        std::set<uint32> stale;
        for (const auto& guild : mGuilds)
        {
            stale.insert(guild.first);
        }
        while (result->getResultSet()->next())
        {
            const uint32 id = result->getResultSet()->getUInt(1);
            const Guild* known = guild(id);
            if (known && known->version == result->getResultSet()->getUInt(2))
            {
                stale.erase(id);
            }
            else
            {
                stale.insert(id);
            }
        }
        for (uint32 id : stale)
        {
            // one that is just being read again is on its way
            if (!mReloads.count(id))
            {
                _reload(id);
            }
        }
    });
    return true;
}

void GuildManager::_replace(uint32 id, const Guild* now)
{
    const auto found = mGuilds.find(id);
    const Guild old = found == mGuilds.end() ? Guild() : found->second;

    // who is in it now, who isn't any more, and whom they see differently
    std::set<uint64> changed, related;
    for (const auto& member : old.members)
    {
        related.insert(member.first);
        if (!now || !now->member(member.first))
        {
            auto entry = mGuildByCharacter.find(member.first);
            if (entry != mGuildByCharacter.end() && entry->second == id)
            {
                mGuildByCharacter.erase(entry);
                changed.insert(member.first);
            }
        }
    }
    if (now)
    {
        for (const auto& member : now->members)
        {
            related.insert(member.first);
            if (guildIdOf(member.first) != id)
            {
                mGuildByCharacter[member.first] = id;
                changed.insert(member.first);
            }
        }
        mGuilds[id] = *now;
    }
    else
    {
        mGuilds.erase(id);
        for (auto& other : mGuilds)
        {
            other.second.enemies.erase(id);
        }
    }

    // its abbreviation first, then who has it over the head
    std::set<std::string> gone, added;
    if (old.id && (!now || old.tag() != now->tag()))
    {
        gone.insert(old.tag());
        mTags.erase(old.tag());
    }
    if (now && !mTags.count(now->tag()))
    {
        added.insert(now->tag());
        mTags.insert(now->tag());
    }
    if (!gone.empty() || !added.empty())
    {
        mTagChanges += static_cast<uint32>(gone.size() + added.size());
        for (const auto& player : *gWorldManager->getPlayerAccMap())
        {
            gMessageLib->sendGuildTagsUpdate(gone, added, mTagChanges, player.second);
        }
    }
    for (uint64 character : changed)
    {
        if (PlayerObject* player = online(character))
        {
            gMessageLib->sendGuildIdUpdate(player, guildIdOf(character));
            if (gWorldManager->isSpace())
            {
                gSpaceManager->guildChanged(player);
            }
        }
    }
    if (!changed.empty() || !now || old.enemies != now->enemies)
    {
        _showRelations(related);
    }
}

// Who can be attacked shows by the colour of the name.
void GuildManager::_showRelations(const std::set<uint64>& characters) const
{
    if (gWorldManager->isSpace())
    {
        return;
    }
    for (uint64 character : characters)
    {
        PlayerObject* player = online(character);
        if (!player)
        {
            continue;
        }
        for (Object* object : *player->getRegisteredWatchers())
        {
            PlayerObject* other = dynamic_cast<PlayerObject*>(object);
            if (other && other != player && other->isConnected())
            {
                gMessageLib->sendUpdatePvpStatus(player, other);
                gMessageLib->sendUpdatePvpStatus(other, player);
            }
        }
    }
}

//=============================================================================

void GuildManager::_ask(PlayerObject* player, common::GuildRequest what, uint64 who, uint32 number, const std::string& first, const std::string& second) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsmGuildRequest);
    gMessageFactory->addUint8(what);
    gMessageFactory->addUint64(who);
    gMessageFactory->addUint32(number);
    gMessageFactory->addString(first);
    gMessageFactory->addString(second);
    player->getClient()->SendChannelA(gMessageFactory->EndMessage(), player->getAccountId(), CR_Chat, 2);
}

void GuildManager::_say(PlayerObject* player, const std::string& key, const std::string& tu, const std::string& tt, const std::string& to) const
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("guild", key, wide(tu), wide(tt), wide(to)), player);
}

void GuildManager::say(PlayerObject* player, const BString& text) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsmGuildSay);
    gMessageFactory->addString(text);
    player->getClient()->SendChannelA(gMessageFactory->EndMessage(), player->getAccountId(), CR_Chat, 2);
}

void GuildManager::leave(PlayerObject* player)
{
    if (!guildOf(player->getId()))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "guildremove_not_in_guild"), player);
        return;
    }
    _ask(player, common::GuildRequest_Leave);
}

// "%TU [%TO] is the leader of %TT."
void GuildManager::showStatus(PlayerObject* player, PlayerObject* target) const
{
    const Guild* guild = guildOf(target->getId());
    const GuildMember* member = guild ? guild->member(target->getId()) : NULL;
    const std::string key = !member ? "guildstatus_not_in_guild" : std::string(guild->leader == member->id ? "guildstatus_leader" : "guildstatus_member") + (member->title.empty() ? "" : "_title");
    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", key, wide(nameOf(target)), wide(guild ? guild->name : ""), wide(member ? member->title : "")), player);
}

//=============================================================================
//
// Halls. One is that of its owner's guild; if they are in none, of the guild whose it was before (guild_halls).

HouseObject* GuildManager::_hallOf(const Object* terminal) const
{
    HouseObject* house = dynamic_cast<HouseObject*>(buildingOf(terminal));
    return isHall(house) ? house : NULL;
}

const Guild* GuildManager::_guildOfHall(const HouseObject* hall) const
{
    if (const Guild* owners = guildOf(const_cast<HouseObject*>(hall)->getOwner()))
    {
        return owners;
    }
    for (const auto& guild : mGuilds)
    {
        if (guild.second.halls.count(hall->getId()))
        {
            return &guild.second;
        }
    }
    return NULL;
}

bool GuildManager::_inReach(const PlayerObject* player, const Object* thing) const
{
    BuildingObject* building = thing ? buildingOf(player) : NULL;
    return building && building == buildingOf(thing) && glm::distance(player->mPosition, thing->mPosition) <= kGuildRange;
}

// By first name or whole name, as he types it.
PlayerObject* GuildManager::_near(PlayerObject* player, const std::string& typed) const
{
    const std::string wanted = common::GuildLowered(common::GuildText(typed));
    for (const auto& one : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* other = const_cast<PlayerObject*>(one.second);
        if (other != player && canAct(other) && (common::GuildLowered(other->getFirstName().getAnsi()) == wanted || common::GuildLowered(nameOf(other)) == wanted))
        {
            return _inReach(other, player) ? other : NULL;
        }
    }
    return NULL;
}

// "The PA terminal may not be used until the PA leader accepts hall ownership": after an election that has brought another leader, as long as the hall is
// the old one's (reconstructed; that the hall's owner is somebody else is nothing unusual).
bool GuildManager::_isLocked(const Guild& guild, const HouseObject* hall) const
{
    const uint64 owner = const_cast<HouseObject*>(hall)->getOwner();
    return guild.formerLeader && owner == guild.formerLeader && owner != guild.leader;
}

const Guild* GuildManager::_member(PlayerObject* player, const Object* terminal) const
{
    HouseObject* hall = _hallOf(terminal);
    if (!hall || !_inReach(player, terminal))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return NULL;
    }
    const Guild* guild = _guildOfHall(hall);
    if (!guild || !guild->member(player->getId()))
    {
        _say(player, "generic_fail_no_permission");
        return NULL;
    }
    if (_isLocked(*guild, hall))
    {
        _say(player, guild->leader == player->getId() ? "need_accept_hall" : "terminal_locked");
        return NULL;
    }
    return guild;
}

// When a hall's owner was last there: a member's own time, else that of the account. 0: not known yet, the database is asked.
int64 GuildManager::_ownerSeen(uint64 owner)
{
    if (online(owner))
    {
        return static_cast<int64>(time(NULL));
    }
    if (const Guild* guild = guildOf(owner))
    {
        return guild->member(owner)->lastSeen;
    }
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    auto known = mOwnersSeen.find(owner);
    if (known == mOwnersSeen.end() || now - known->second.second > kSeenInterval)
    {
        const std::string db = std::string(mDatabase->galaxy()) + ".";
        mDatabase->executePreparedAsync("SELECT IFNULL(UNIX_TIMESTAMP(a.account_lastlogin), 1) FROM " + db + "characters c INNER JOIN " + db + "account a ON (a.account_id = c.account_id) WHERE c.id = ?",
            {std::to_string(owner)}, [this, owner, now] (DatabaseResult* result)
        {
            if (result && result->getResultSet())
            {
                // no such character any more: 1, long ago
                mOwnersSeen[owner] = std::make_pair(result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : int64(1), now);
            }
        });
    }
    return known == mOwnersSeen.end() ? 0 : known->second.first;
}

//=============================================================================
//
// The terminal's menu

RadialMenu* GuildManager::menuFor(PlayerObject* player, Object* terminal)
{
    RadialMenu* menu = new RadialMenu();
    menu->addItem(1, 0, radId_examine, radAction_Default, "");
    HouseObject* hall = _hallOf(terminal);
    if (!hall)
    {
        return menu;
    }
    const uint64 who = player->getId();
    const Guild* guild = _guildOfHall(hall);
    if (hall->getOwner() == who && !guildOf(who))
    {
        menu->addItem(2, 0, radId_serverGuildCreate, radAction_ObjCallback, "@guild:menu_create");
        return menu;
    }
    if (!guild || !guild->member(who))
    {
        return menu;
    }

    const bool leads = guild->leader == who;
    const bool votes = guild->electionsEnd != 0;
    uint8 next = 2;
    const uint8 management = next++;
    menu->addItem(management, 0, radId_serverGuildGuildManagement, radAction_ObjCallback, "@guild:menu_guild_management");
    menu->addItem(next++, management, radId_serverGuildInfo, radAction_ObjCallback, "@guild:menu_info");
    menu->addItem(next++, management, radId_serverGuildEnemies, radAction_ObjCallback, "@guild:menu_enemies");
    if (guild->may(who, common::GuildPermission_NameChange))
    {
        menu->addItem(next++, management, radId_serverGuildNameChange, radAction_ObjCallback, "@guild:menu_namechange");
    }
    if (guild->may(who, common::GuildPermission_Disband))
    {
        menu->addItem(next++, management, radId_serverGuildDisband, radAction_ObjCallback, "@guild:menu_disband");
    }
    if (leads)
    {
        menu->addItem(next++, management, kMenu_Transfer, radAction_ObjCallback, "@guild:menu_leader_change");
        const int64 seen = hall->getOwner() == who ? 0 : _ownerSeen(hall->getOwner());
        if (hall->getOwner() != who && (_isLocked(*guild, hall) || (seen && static_cast<int64>(time(NULL)) - seen >= common::kGuildAbsentTime)))
        {
            menu->addItem(next++, management, kMenu_TakeHall, radAction_ObjCallback, "@guild:accept_hall");
        }
    }
    const uint8 members = next++;
    menu->addItem(members, 0, radId_serverGuildMemberManagement, radAction_ObjCallback, "@guild:menu_member_management");
    menu->addItem(next++, members, radId_serverGuildMembers, radAction_ObjCallback, "@guild:menu_members");
    if (!guild->sponsored.empty())
    {
        menu->addItem(next++, members, radId_serverGuildSponsored, radAction_ObjCallback, "@guild:menu_sponsored");
    }
    if (guild->may(who, common::GuildPermission_Sponsor))
    {
        menu->addItem(next++, members, radId_serverGuildSponsor, radAction_ObjCallback, "@guild:menu_sponsor");
    }
    if (leads || votes)
    {
        const uint8 race = next++;
        menu->addItem(race, 0, kMenu_Elections, radAction_ObjCallback, "@guild:menu_leader_race");
        if (leads)
        {
            menu->addItem(next++, race, kMenu_Switch, radAction_ObjCallback, votes ? "@guild:menu_disable_elections" : "@guild:menu_enable_elections");
        }
        if (votes)
        {
            menu->addItem(next++, race, kMenu_Register, radAction_ObjCallback, guild->member(who)->candidate ? "@guild:menu_leader_unregister" : "@guild:menu_leader_register");
            menu->addItem(next++, race, kMenu_Vote, radAction_ObjCallback, "@guild:menu_leader_vote");
            menu->addItem(next++, race, kMenu_Standings, radAction_ObjCallback, "@guild:menu_leader_standings");
        }
        if (votes && leads)
        {
            menu->addItem(next++, race, kMenu_Reset, radAction_ObjCallback, "@guild:menu_leader_reset_vote");
        }
    }
    return menu;
}

// The client may send any of them, whether it was offered or not.
void GuildManager::menuChosen(PlayerObject* player, Object* terminal, uint32 item)
{
    const bool known = (item >= radId_serverGuildCreate && item <= radId_serverGuildMemberManagement) || (item >= kMenu_Transfer && item <= kMenu_TakeHall);
    if (!known || !canAct(player))
    {
        return;
    }
    const uint64 who = player->getId();
    if (item == radId_serverGuildCreate)
    {
        HouseObject* hall = _hallOf(terminal);
        if (guildOf(who))
        {
            _say(player, "create_fail_in_guild");
        }
        else if (!hall || !_inReach(player, terminal) || hall->getOwner() != who)
        {
            _say(player, "generic_fail_no_permission");
        }
        else
        {
            _open(player, Window::CreateName, terminal->getId(), 0);
            _input(player, "@guild:create_name_title", "@guild:create_name_prompt", common::kLongestGuildName);
        }
        return;
    }
    if (item == kMenu_TakeHall)
    {
        _takeHall(player, terminal, false);
        return;
    }
    const Guild* guild = _member(player, terminal);
    if (!guild)
    {
        return;
    }
    const bool leads = guild->leader == who;
    bool allowed = true;
    switch (item)
    {
    case radId_serverGuildDisband:      allowed = guild->may(who, common::GuildPermission_Disband); break;
    case radId_serverGuildNameChange:   allowed = guild->may(who, common::GuildPermission_NameChange); break;
    case radId_serverGuildSponsor:      allowed = guild->may(who, common::GuildPermission_Sponsor); break;
    case kMenu_Transfer:
    case kMenu_Switch:
    case kMenu_Reset:                   allowed = leads; break;
    default: break;
    }
    if (!allowed)
    {
        _say(player, "generic_fail_no_permission");
        return;
    }

    switch (item)
    {
    // the parents of the others
    case radId_serverGuildGuildManagement:
    case radId_serverGuildInfo:
        _showInfo(player, terminal, *guild);
        break;
    case radId_serverGuildMemberManagement:
    case radId_serverGuildMembers:
        _showMembers(player, terminal, *guild);
        break;
    case radId_serverGuildEnemies:
        _showEnemies(player, terminal, *guild);
        break;
    case radId_serverGuildSponsored:
        _showSponsored(player, terminal, *guild);
        break;
    case radId_serverGuildSponsor:
        _open(player, Window::Sponsor, terminal->getId(), guild->id);
        _input(player, "@guild:sponsor_title", "@guild:sponsor_prompt", 64);
        break;
    case radId_serverGuildDisband:
        _open(player, Window::Disband, terminal->getId(), guild->id);
        _question(player, "@guild:disband_title", "@guild:disband_prompt");
        break;
    case radId_serverGuildNameChange:
        _open(player, Window::NewName, terminal->getId(), guild->id);
        _input(player, "@guild:namechange_name_title", "@guild:namechange_name_prompt", common::kLongestGuildName);
        break;
    case kMenu_Transfer:
        _open(player, Window::Leader, terminal->getId(), guild->id);
        _input(player, "@guild:make_leader_t", "@guild:make_leader_d", 64);
        break;
    case kMenu_Switch:
        _ask(player, common::GuildRequest_Elections, 0, guild->electionsEnd ? 0 : 1);
        break;
    case kMenu_Reset:
        _ask(player, common::GuildRequest_Elections, 0, 2);
        break;
    case kMenu_Register:
        _ask(player, common::GuildRequest_Candidate, 0, guild->member(who)->candidate ? 0 : 1);
        break;
    case kMenu_Vote:
        _showVotes(player, terminal, *guild, true);
        break;
    case kMenu_Elections:
    case kMenu_Standings:
        _showVotes(player, terminal, *guild, false);
        break;
    default:
        break;
    }
}

//=============================================================================
//
// Windows. A player has one of them at a time: a new one closes the old one (UIManager), and its answer isn't waited for any more.

GuildManager::Talk& GuildManager::_open(PlayerObject* player, Window window, uint64 terminal, uint32 guild)
{
    Talk& talk = mTalks[player->getId()];
    talk = Talk();
    talk.window = window;
    talk.terminal = terminal;
    talk.guild = guild;
    return talk;
}

void GuildManager::_list(PlayerObject* player, const char* title, const std::string& prompt, const std::vector<std::string>& rows, bool choose)
{
    BStringVector items;
    for (const std::string& row : rows)
    {
        items.push_back(row.c_str());
    }
    gUIManager->createNewListBox(this, "guildList", title, prompt.c_str(), items, player, SUI_Window_Guild, choose ? SUI_LB_OKCANCEL : SUI_LB_OK);
}

void GuildManager::_input(PlayerObject* player, const char* title, const std::string& prompt, size_t longest)
{
    gUIManager->createNewInputBox(this, "guildInput", title, prompt.c_str(), BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Guild, static_cast<uint16>(longest));
}

void GuildManager::_question(PlayerObject* player, const char* title, const std::string& prompt)
{
    gUIManager->createNewMessageBox(this, "guildQuestion", title, prompt.c_str(), player, SUI_Window_Guild, SUI_MB_YESNO);
}

// The client has a title for this window, no words for what is in it.
void GuildManager::_showInfo(PlayerObject* player, Object* terminal, const Guild& guild)
{
    const GuildMember* leader = guild.member(guild.leader);
    std::string text = "Guild: " + guild.name + " <" + guild.abbreviation + ">\nLeader: " + (leader ? leader->name : "none") + "\nMembers: " + std::to_string(guild.members.size());
    if (!guild.sponsored.empty())
    {
        text += "\nSponsored for membership: " + std::to_string(guild.sponsored.size());
    }
    if (guild.newNameAt)
    {
        text += "\nNew name in " + days(guild.newNameAt) + ": " + guild.newName + " <" + guild.newAbbreviation + ">";
    }
    if (guild.electionsEnd)
    {
        text += "\nThe elections for guild leader end in " + days(guild.electionsEnd) + ".";
    }
    _open(player, Window::Info, terminal->getId(), guild.id);
    gUIManager->createNewMessageBox(this, "guildInfo", "@guild:info_title", text.c_str(), player, SUI_Window_Guild, SUI_MB_OK);
}

void GuildManager::_showMembers(PlayerObject* player, Object* terminal, const Guild& guild)
{
    std::vector<std::pair<std::string, uint64> > sorted;
    for (const auto& member : guild.members)
    {
        sorted.push_back(std::make_pair(member.second.name, member.first));
    }
    std::sort(sorted.begin(), sorted.end());

    Talk& talk = _open(player, Window::Members, terminal->getId(), guild.id);
    std::vector<std::string> rows;
    for (const auto& one : sorted)
    {
        const GuildMember* member = guild.member(one.second);
        rows.push_back(member->name + (guild.leader == one.second ? " (Leader)" : "") + (member->title.empty() ? "" : " [" + member->title + "]"));
        talk.rows.push_back(one.second);
    }
    _list(player, "@guild:members_title", "@guild:members_prompt", rows, true);
}

// what he may do with him
void GuildManager::_showOptions(PlayerObject* player, uint64 terminal, const Guild& guild, uint64 who)
{
    const uint64 own = player->getId();
    Talk& talk = _open(player, Window::MemberOptions, terminal, guild.id);
    talk.about = who;
    std::vector<std::string> rows;
    if (guild.may(own, common::GuildPermission_Title))
    {
        rows.push_back("@guild:title");
        talk.rows.push_back(common::GuildRequest_Title);
    }
    if (guild.mayKick(own, who))
    {
        rows.push_back("@guild:kick");
        talk.rows.push_back(common::GuildRequest_Kick);
    }
    if (guild.leader == own && who != own)
    {
        rows.push_back("@guild:permissions");
        talk.rows.push_back(common::GuildRequest_Permission);
    }
    if (rows.empty())
    {
        talk.window = Window::None;
        _say(player, "generic_fail_no_permission");
        return;
    }
    _list(player, "@guild:member_options_title", filled(kMemberOptionsPrompt, guild.member(who)->name), rows, true);
}

void GuildManager::_showPermissions(PlayerObject* player, uint64 terminal, const Guild& guild, uint64 who, uint32 permissions)
{
    Talk& talk = _open(player, Window::Permissions, terminal, guild.id);
    talk.about = who;
    talk.permissions = permissions;
    std::vector<std::string> rows;
    for (int i = 0; i < common::kGuildPermissions; ++i)
    {
        rows.push_back(std::string("@guild:permission_") + common::kGuildPermissionKeys[i] + (permissions & (1u << i) ? "_yes" : "_no"));
    }
    _list(player, "@guild:permissions_title", filled(kPermissionsPrompt, guild.member(who)->name), rows, true);
}

void GuildManager::_showSponsored(PlayerObject* player, Object* terminal, const Guild& guild)
{
    Talk& talk = _open(player, Window::Sponsored, terminal->getId(), guild.id);
    std::vector<std::string> rows;
    for (const auto& one : guild.sponsored)
    {
        rows.push_back(one.second.name);
        talk.rows.push_back(one.first);
    }
    _list(player, "@guild:sponsored_title", "@guild:sponsored_prompt", rows, guild.may(player->getId(), common::GuildPermission_Accept));
}

void GuildManager::_showEnemies(PlayerObject* player, Object* terminal, const Guild& guild)
{
    const bool may = guild.may(player->getId(), common::GuildPermission_War);
    Talk& talk = _open(player, Window::Enemies, terminal->getId(), guild.id);
    std::vector<std::string> rows;
    for (const char sign : {'=', '>', '<'})
    {
        for (const auto& other : mGuilds)
        {
            if (other.first != guild.id && common::GuildWarSign(guild, other.second) == sign)
            {
                rows.push_back(std::string(1, sign) + " " + other.second.name + " <" + other.second.abbreviation + ">");
                talk.rows.push_back(other.first);
            }
        }
    }
    if (may)
    {
        rows.push_back("@guild:add_enemy");
        talk.rows.push_back(0);
    }
    _list(player, "@guild:enemies_title", "@guild:enemies_prompt", rows, may);
}

void GuildManager::_showVotes(PlayerObject* player, Object* terminal, const Guild& guild, bool vote)
{
    const std::map<uint64, int> votes = common::GuildVotes(guild);
    if (!guild.electionsEnd || votes.empty())
    {
        _say(player, guild.electionsEnd ? "vote_no_candidates" : "vote_elections_closed");
        return;
    }
    Talk& talk = _open(player, vote ? Window::Vote : Window::Standings, terminal->getId(), guild.id);
    std::vector<std::string> rows;
    for (const auto& one : votes)
    {
        rows.push_back(guild.member(one.first)->name + (vote ? "" : ": " + std::to_string(one.second)));
        talk.rows.push_back(one.first);
    }
    if (vote)
    {
        rows.push_back("Abstain");
        talk.rows.push_back(0);
    }
    _list(player, vote ? "@guild:leader_vote_t" : "@guild:leader_standings_t", vote ? "@guild:leader_vote_d" : "@guild:leader_standings_d", rows, vote);
}

//=============================================================================
//
// Sponsoring: he has to agree, and be near.

void GuildManager::_sponsor(PlayerObject* player, const Talk& talk, const Guild& guild, const std::string& name)
{
    PlayerObject* target = _near(player, name);
    if (!target)
    {
        _say(player, "sponsor_not_found");
    }
    else if (guildOf(target->getId()))
    {
        _say(player, "sponsor_already_in_guild", nameOf(target));
    }
    else if (guild.members.size() >= common::kMostGuildMembers)
    {
        _say(player, "sponsor_fail_full");
    }
    else
    {
        const uint64 terminal = talk.terminal;
        const uint32 id = guild.id;
        _open(target, Window::SponsorConsent, terminal, id).about = player->getId();
        _question(target, "@guild:sponsor_verify_title", filled(kConsentPrompt, nameOf(player), guild.name));
    }
}

//=============================================================================
//
// "This person must be a guild member, must be standing by the PA terminal, and must have enough slots free to accept ownership of the PA hall."

void GuildManager::_offerLead(PlayerObject* player, const Talk& talk, const Guild& guild, const std::string& name)
{
    const std::string wanted = common::GuildLowered(common::GuildText(name));
    const GuildMember* heir = NULL;
    for (const auto& member : guild.members)
    {
        const std::string whole = common::GuildLowered(member.second.name);
        if (whole == wanted || whole.substr(0, whole.find(' ')) == wanted)
        {
            heir = &member.second;
        }
    }
    HouseObject* hall = _hallOf(gWorldManager->getObjectById(talk.terminal));
    PlayerObject* target = heir ? _near(player, heir->name) : NULL;
    if (!heir)
    {
        _say(player, "ml_fail");
    }
    else if (heir->id == player->getId())
    {
        _say(player, "already_leader");
    }
    else if (!target)
    {
        _say(player, "ml_not_loaded");
    }
    else if (hall->getOwner() == player->getId() && target->getLots() < hall->getLotCount())
    {
        _say(player, "ml_no_lots_free");
    }
    else
    {
        const uint64 terminal = talk.terminal;
        const uint32 id = guild.id;
        _open(target, Window::LeaderConsent, terminal, id).about = player->getId();
        _question(target, "@guild:make_leader_t", "@guild:make_leader_p");
    }
}

// The hall goes first, if it is the leader's: only the database can say whether the lots are still there. Then the ChatServer makes him leader.
void GuildManager::_lead(PlayerObject* heir, const Talk& talk, bool accepted)
{
    PlayerObject* leader = online(talk.about);
    const Guild* guild = this->guild(talk.guild);
    HouseObject* hall = _hallOf(gWorldManager->getObjectById(talk.terminal));
    if (!leader)
    {
        return;
    }
    if (!accepted)
    {
        _say(leader, "ml_rejected");
        return;
    }
    if (!guild || guild->leader != leader->getId() || !guild->member(heir->getId()) || !hall || _guildOfHall(hall) != guild || !_inReach(leader, hall ? gWorldManager->getObjectById(talk.terminal) : NULL)
        || !_inReach(heir, gWorldManager->getObjectById(talk.terminal)))
    {
        _say(leader, "ml_not_loaded");
        return;
    }
    if (hall->getOwner() != leader->getId())
    {
        _ask(leader, common::GuildRequest_NewLeader, heir->getId());
        return;
    }
    if (heir->getLots() < hall->getLotCount())
    {
        _say(leader, "ml_no_lots_free");
        return;
    }
    mHandovers[hall->getId()] = std::make_pair(leader->getId(), heir->getId());
    StructureAsyncCommand command;
    command.PlayerId = leader->getId();
    command.StructureId = hall->getId();
    command.RecipientId = heir->getId();
    command.PlayerStr = heir->getFirstName().getAnsi();
    command.Command = Structure_Command_TransferStructure;
    gStructureManager->TransferStructureOwnership(command);
}

// The hall of an owner who hasn't been there for 28 days, or of the leader who was voted out.
void GuildManager::_takeHall(PlayerObject* player, Object* terminal, bool sure)
{
    HouseObject* hall = _hallOf(terminal);
    const Guild* guild = hall ? _guildOfHall(hall) : NULL;
    if (!guild || !_inReach(player, terminal) || guild->leader != player->getId() || hall->getOwner() == player->getId())
    {
        _say(player, "generic_fail_no_permission");
        return;
    }
    const bool locked = _isLocked(*guild, hall);
    const int64 seen = _ownerSeen(hall->getOwner());
    if (!locked && (!seen || static_cast<int64>(time(NULL)) - seen < common::kGuildAbsentTime))
    {
        _say(player, "generic_fail_no_permission");
        return;
    }
    if (player->getLots() < hall->getLotCount())
    {
        _say(player, "no_lots");
        return;
    }
    if (!sure)
    {
        _open(player, Window::Hall, terminal->getId(), guild->id);
        _question(player, "@guild:accept_pa_hall_t", locked ? "@guild:need_accept_hall" : "@guild:accept_pa_hall_p");
        return;
    }
    mHandovers[hall->getId()] = std::make_pair(uint64(0), player->getId());
    StructureAsyncCommand command;
    command.PlayerId = hall->getOwner();
    command.StructureId = hall->getId();
    command.RecipientId = player->getId();
    command.PlayerStr = player->getFirstName().getAnsi();
    command.Command = Structure_Command_TransferStructure;
    LOG(INFO) << "Guilds: " << player->getId() << " takes over the hall " << hall->getId() << " of " << hall->getOwner();
    gStructureManager->TransferStructureOwnership(command);
}

void GuildManager::structureHandedOver(uint64 structure, uint64 from, uint64 to, bool done)
{
    auto handover = mHandovers.find(structure);
    const bool ours = handover != mHandovers.end() && handover->second.second == to && (!handover->second.first || handover->second.first == from);
    const uint64 leader = ours ? handover->second.first : 0;
    if (ours)
    {
        mHandovers.erase(handover);
    }
    PlayerObject* giver = online(from);
    PlayerObject* taker = online(to);
    if (ours && leader && giver)
    {
        if (done)
        {
            _ask(giver, common::GuildRequest_NewLeader, to);
        }
        else
        {
            _say(giver, "ml_no_lots_free");
        }
    }
    if (ours && !leader && taker)
    {
        _say(taker, done ? "pa_owner_now" : "no_lots");
    }
    PlayerObject* teller = taker ? taker : giver;
    if (done && teller && isHall(dynamic_cast<HouseObject*>(gWorldManager->getObjectById(structure))))
    {
        _ask(teller, common::GuildRequest_Halls);
    }
}

//=============================================================================
//
// Answers. Only who has the window open gives one (UIManager), but things may have changed meanwhile, and any text can come.

void GuildManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    auto open = player ? mTalks.find(player->getId()) : mTalks.end();
    if (open == mTalks.end())
    {
        return;
    }
    const Talk talk = open->second;
    mTalks.erase(open);
    const std::string typed = common::GuildText(inputStr.getUtf8());
    const uint64 row = element >= 0 && element < static_cast<int32>(talk.rows.size()) ? talk.rows[element] : 0;
    const bool chosen = element >= 0 && element < static_cast<int32>(talk.rows.size());

    // the two that somebody else has asked
    if (talk.window == Window::SponsorConsent)
    {
        PlayerObject* sponsor = online(talk.about);
        if (action != 0 || !canAct(player))
        {
            if (sponsor)
            {
                _say(sponsor, "sponsor_decline", nameOf(player));
            }
        }
        else if (!sponsor || !_inReach(player, sponsor))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        }
        else
        {
            _ask(player, common::GuildRequest_Sponsored, talk.about);
        }
        return;
    }
    if (talk.window == Window::LeaderConsent)
    {
        _lead(player, talk, action == 0 && canAct(player));
        return;
    }
    if (action != 0 || !canAct(player))
    {
        return;
    }

    Object* terminal = gWorldManager->getObjectById(talk.terminal);
    const uint64 who = player->getId();
    if (talk.window == Window::CreateName || talk.window == Window::CreateAbbreviation)
    {
        HouseObject* hall = _hallOf(terminal);
        const bool isName = talk.window == Window::CreateName;
        const std::string fault = common::GuildTextFault(typed, 1, isName ? common::kLongestGuildName : common::kLongestGuildAbbreviation, std::set<std::string>(), std::set<std::string>());
        if (!hall || !_inReach(player, terminal) || hall->getOwner() != who)
        {
            _say(player, "generic_fail_no_permission");
        }
        else if (!fault.empty())
        {
            _say(player, (isName ? "create_fail_name_" : "create_fail_abbrev_") + fault);
        }
        else if (isName)
        {
            _open(player, Window::CreateAbbreviation, talk.terminal, 0).name = typed;
            _input(player, "@guild:create_abbrev_title", "@guild:create_abbrev_prompt", common::kLongestGuildAbbreviation);
        }
        else
        {
            _ask(player, common::GuildRequest_Create, hall->getId(), 0, talk.name, typed);
        }
        return;
    }
    if (talk.window == Window::Hall)
    {
        _takeHall(player, terminal, true);
        return;
    }
    if (talk.window == Window::Info || talk.window == Window::Standings || talk.window == Window::None)
    {
        return;
    }

    const Guild* guild = _member(player, terminal);
    if (!guild || guild->id != talk.guild)
    {
        return;
    }
    const GuildMember* about = guild->member(talk.about);
    switch (talk.window)
    {
    case Window::Disband:
        _ask(player, common::GuildRequest_Disband);
        break;

    case Window::NewName:
    {
        const std::string fault = common::GuildTextFault(typed, 1, common::kLongestGuildName, std::set<std::string>(), std::set<std::string>());
        if (!fault.empty())
        {
            _say(player, "namechange_fail_name_" + fault);
            break;
        }
        _open(player, Window::NewAbbreviation, talk.terminal, guild->id).name = typed;
        _input(player, "@guild:namechange_abbrev_title", "@guild:namechange_abbrev_prompt", common::kLongestGuildAbbreviation);
        break;
    }
    case Window::NewAbbreviation:
        _ask(player, common::GuildRequest_NameChange, 0, 0, talk.name, typed);
        break;

    case Window::Members:
        if (chosen && guild->member(row))
        {
            _showOptions(player, talk.terminal, *guild, row);
        }
        break;

    case Window::MemberOptions:
        if (!chosen || !about)
        {
            break;
        }
        if (row == common::GuildRequest_Title)
        {
            _open(player, Window::Title, talk.terminal, guild->id).about = talk.about;
            _input(player, "@guild:title_title", filled(kTitlePrompt, about->name), common::kLongestGuildTitle);
        }
        else if (row == common::GuildRequest_Kick)
        {
            _open(player, Window::Kick, talk.terminal, guild->id).about = talk.about;
            _question(player, "@guild:kick_title", filled(kKickPrompt, about->name));
        }
        else
        {
            _showPermissions(player, talk.terminal, *guild, talk.about, about->permissions);
        }
        break;

    case Window::Title:
        _ask(player, common::GuildRequest_Title, talk.about, 0, typed);
        break;

    case Window::Kick:
        _ask(player, common::GuildRequest_Kick, talk.about);
        break;

    case Window::Permissions:
        if (about && element >= 0 && element < common::kGuildPermissions)
        {
            const uint32 permission = 1u << element;
            _ask(player, common::GuildRequest_Permission, talk.about, permission, "", talk.permissions & permission ? "-" : "+");
            _showPermissions(player, talk.terminal, *guild, talk.about, talk.permissions ^ permission);
        }
        break;

    case Window::Sponsor:
        if (!guild->may(who, common::GuildPermission_Sponsor))
        {
            _say(player, "generic_fail_no_permission");
            break;
        }
        _sponsor(player, talk, *guild, typed);
        break;

    case Window::Sponsored:
        if (chosen && guild->sponsored.count(row) && guild->may(who, common::GuildPermission_Accept))
        {
            Talk& next = _open(player, Window::SponsoredOptions, talk.terminal, guild->id);
            next.about = row;
            next.rows = {common::GuildRequest_Accept, common::GuildRequest_Decline};
            _list(player, "@guild:sponsored_options_title", filled(kSponsoredPrompt, guild->sponsored.find(row)->second.name), {"@guild:accept", "@guild:decline"}, true);
        }
        break;

    case Window::SponsoredOptions:
        if (chosen)
        {
            _ask(player, static_cast<common::GuildRequest>(row), talk.about);
        }
        break;

    case Window::Enemies:
        if (!chosen || !guild->may(who, common::GuildPermission_War))
        {
            break;
        }
        if (row == 0)
        {
            _open(player, Window::Enemy, talk.terminal, guild->id);
            _input(player, "@guild:war_enemy_name_title", "@guild:war_enemy_name_prompt", common::kLongestGuildName);
        }
        else
        {
            _ask(player, common::GuildRequest_War, 0, static_cast<uint32>(row), "", guild->enemies.count(static_cast<uint32>(row)) ? "-" : "+");
        }
        break;

    case Window::Enemy:
        _ask(player, common::GuildRequest_WarByName, 0, 0, typed);
        break;

    case Window::Leader:
        if (guild->leader == who)
        {
            _offerLead(player, talk, *guild, typed);
        }
        break;

    case Window::Vote:
        if (chosen)
        {
            _ask(player, common::GuildRequest_Vote, row);
        }
        break;

    default:
        break;
    }
}
