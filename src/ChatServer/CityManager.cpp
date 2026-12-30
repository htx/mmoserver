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

#include "CityManager.h"

#include "ChatManager.h"
#include "ChatMessageLib.h"
#include "ChatOpcodes.h"
#include "Mail.h"
#include "Player.h"
#include "TradeManagerChat.h"

#include "Common/atMacroString.h"
#include "DatabaseManager/CityStore.h"
#include "DatabaseManager/DatabaseResult.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <ctime>

using common::City;
using common::CityCitizen;
using common::CityStructure;
using common::CityStructureKind;

CityManager* CityManager::mSingleton = NULL;

namespace {
// in milliseconds
const uint64 kTickInterval = 20000;

const char* const kText = "city/city";

// xp_types
const int kExperiencePolitical = 41;

// skills: "Any citizen with a minimum of Novice Politician may register to run"
const char* const kNovice = "social_politician_novice";

std::string number(int64 value)
{
    return std::to_string(value);
}

uint64 idOf(const std::string& text)
{
    return strtoull(text.c_str(), NULL, 10);
}

int64 seconds()
{
    return static_cast<int64>(time(NULL));
}

BString text(const std::string& value)
{
    return BString::fromUtf8(value);
}

// "@file:key" is one of the client's own texts
struct Part
{
    explicit Part(const std::string& value)
    {
        const size_t colon = value.find(':');
        if (!value.empty() && value[0] == '@' && colon != std::string::npos)
        {
            file = value.substr(1, colon - 1);
            key = value.substr(colon + 1);
        }
        else
        {
            words = value;
        }
    }
    std::string file, key, words;
};

std::string fullName(Player* player)
{
    std::string name = player->getName().getAnsi();
    if (player->getLastName().getLength())
    {
        name += std::string(" ") + player->getLastName().getAnsi();
    }
    return name;
}
}

//======================================================================================================================

CityManager* CityManager::Init(Database* database, MessageDispatch* dispatch, DispatchClient* client)
{
    if (!mSingleton)
    {
        mSingleton = new CityManager(database, dispatch, client);
    }
    return mSingleton;
}

CityManager::CityManager(Database* database, MessageDispatch* dispatch, DispatchClient* client)
    : mDatabase(database), mMessageDispatch(dispatch), mClient(client), mSchema(std::string(database->galaxy()) + "."), mLoaded(false), mLookNow(true), mNextTick(0)
{
    mMessageDispatch->RegisterMessageCallback(opIsmCityRequest, std::bind(&CityManager::_processRequest, this, std::placeholders::_1, std::placeholders::_2));

    mLoaded = citystore::loadBook(mDatabase, mBook) && citystore::load(mDatabase, 0, mCities);
    if (!mLoaded)
    {
        LOG(ERR) << "Cities: the tables can't be read (migration 365): there are none";
        return;
    }
    for (const auto& row : _rows("SELECT LOWER(name) FROM " + mSchema + "name_profane", {}, 1))
    {
        mRefusedWords.insert(row[0]);
    }
    // Nobody could move in while the server was down.
    _write("UPDATE " + mSchema + "player_cities SET due = ? WHERE state <> 1 AND due < ?", {number(seconds() + common::kCityHour), number(seconds() + common::kCityHour)});
    mCities.clear();
    citystore::load(mDatabase, 0, mCities);
    LOG(INFO) << "Cities: " << mCities.size();
}

CityManager::~CityManager()
{
    mMessageDispatch->UnregisterMessageCallback(opIsmCityRequest);
    mSingleton = NULL;
}

//======================================================================================================================

bool CityManager::_write(const std::string& sql, const DatabaseParams& params)
{
    DatabaseResult* result = mDatabase->executePrepared(sql, params);
    if (!result)
    {
        return false;
    }
    mDatabase->destroyResult(result);
    return true;
}

int64 CityManager::_number(const std::string& sql, const DatabaseParams& params, int64 otherwise)
{
    int64 value = otherwise;
    // A zone can be in the way just then: the database undoes it all, and it is asked again.
    DatabaseResult* result = NULL;
    for (int i = 0; i < 3 && !result; ++i)
    {
        result = mDatabase->executePrepared(sql, params);
    }
    if (result)
    {
        if (result->getResultSet() && result->getResultSet()->next())
        {
            value = result->getResultSet()->getInt64(1);
        }
        mDatabase->destroyResult(result);
    }
    return value;
}

CityManager::Rows CityManager::_rows(const std::string& sql, const DatabaseParams& params, int columns)
{
    Rows rows;
    if (DatabaseResult* result = mDatabase->executePrepared(sql, params))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            rows.emplace_back();
            for (int i = 1; i <= columns; ++i)
            {
                rows.back().push_back(result->getResultSet()->getString(i).c_str());
            }
        }
        mDatabase->destroyResult(result);
    }
    return rows;
}

City* CityManager::_city(uint32 id)
{
    auto found = mCities.find(id);
    return found == mCities.end() ? NULL : &found->second;
}

const City* CityManager::_cityOfMayor(uint64 character) const
{
    for (const auto& one : mCities)
    {
        if (character && one.second.mayor == character)
        {
            return &one.second;
        }
    }
    return NULL;
}

City* CityManager::_cityOfMayor(uint64 character)
{
    return const_cast<City*>(static_cast<const CityManager*>(this)->_cityOfMayor(character));
}

City* CityManager::_cityOfCitizen(uint64 character)
{
    for (auto& one : mCities)
    {
        if (one.second.citizen(character))
        {
            return &one.second;
        }
    }
    return NULL;
}

std::string CityManager::_typeName(const CityStructure& structure) const
{
    const CityStructureKind* kind = mBook.structure(structure.type);
    return !structure.name.empty() ? structure.name : kind ? "@" + kind->file + ":" + kind->text : "structure";
}

std::string CityManager::_nameFault(const std::string& name, uint32 planet, uint32 own)
{
    std::set<std::string> taken;
    for (const auto& one : mCities)
    {
        if (one.first != own && one.second.planet == planet)
        {
            taken.insert(common::GuildLowered(one.second.name));
        }
    }
    for (const auto& row : _rows("SELECT LOWER(city_name) FROM " + mSchema + "cities WHERE planet_id = ? UNION SELECT LOWER(dataStr) FROM " + mSchema
        + "terminals WHERE terminal_type = 16 AND planet_id = ? AND dataStr IS NOT NULL", {number(planet), number(planet)}, 1))
    {
        taken.insert(row[0]);
    }
    return common::CityNameFault(name, mRefusedWords, taken);
}

//======================================================================================================================

void CityManager::_say(uint64 character, const std::string& key, const Fill& fill) const
{
    if (Player* player = gChatManager->getPlayerbyId(character))
    {
        const size_t colon = key.find(':');
        const std::string file = colon == std::string::npos ? kText : key.substr(0, colon);
        const std::string name = colon == std::string::npos ? key : key.substr(colon + 1);
        const Part tu(fill.tu), tt(fill.tt), to(fill.to);
        gChatMessageLib->sendSystemMessageProper(player, 0, "", file.c_str(), name.c_str(), to.file.c_str(), to.key.c_str(), text(to.words), static_cast<int32>(fill.di),
            tt.file.c_str(), tt.key.c_str(), text(tt.words), 0, 0, 0, tu.file.c_str(), tu.key.c_str(), text(tu.words));
    }
}

void CityManager::_sayFailed(Player* player) const
{
    gChatMessageLib->sendSystemMessage(player, text("Nothing has been changed. Please try again later."));
}

void CityManager::_mail(uint64 receiver, const std::string& name, const Fill& fill, const std::string& subject, const City* waypoint) const
{
    if (!receiver)
    {
        return;
    }
    atMacroString macro;
    // one of the texts has another kind of name than all the others
    macro.addMBstf(kText, name == "rceb" ? "rceb" : (name + "_body").c_str());
    const Part tu(fill.tu), tt(fill.tt), to(fill.to);
    macro.addTU(text(tu.words));
    macro.addTUstf(tu.file.c_str(), tu.key.c_str());
    macro.addTT(text(tt.words));
    macro.addTTstf(tt.file.c_str(), tt.key.c_str());
    macro.addTO(text(to.words));
    macro.addTOstf(to.file.c_str(), to.key.c_str());
    macro.addDI(static_cast<uint32>(fill.di));
    macro.addTextModule();
    if (waypoint)
    {
        macro.setPlanetString(gChatManager->getPlanetNameById(waypoint->planet));
        macro.setWP(waypoint->x, 0, waypoint->z, waypoint->name.c_str());
        macro.addWaypoint();
    }

    Mail* mail = new Mail();
    mail->setSender(BString((std::string("@") + kText + (name == "treasury_withdraw" ? ":treasury_withdraw_from" : ":new_city_from")).c_str()));
    mail->setSubject(BString((std::string("@") + kText + ":" + (subject.empty() ? name + "_subject" : subject)).c_str()));
    mail->setText(BString(""));
    mail->setStatus(MailStatus_New);
    mail->setTime(static_cast<uint32>(time(NULL)));
    mail->setAttachments(macro.assemble());
    gChatManager->sendSystemMailMessage(mail, receiver);
}

void CityManager::_mailCitizens(const City& city, const std::string& name, const Fill& fill, uint64 except) const
{
    for (const auto& one : city.citizens)
    {
        if (one.first != except)
        {
            _mail(one.first, name, fill);
        }
    }
}

// where the client has no text
void CityManager::_mailWords(uint64 receiver, const std::string& subject, const std::string& words) const
{
    Mail* mail = new Mail();
    mail->setSender(BString((std::string("@") + kText + ":new_city_from").c_str()));
    mail->setSubject(text(subject));
    mail->setText(text(words));
    mail->setStatus(MailStatus_New);
    mail->setTime(static_cast<uint32>(time(NULL)));
    gChatManager->sendSystemMailMessage(mail, receiver);
}

bool CityManager::mayMailCitizens(Player* player) const
{
    if (_cityOfMayor(player->getCharId()))
    {
        return true;
    }
    gChatMessageLib->sendSystemMessage(player, text("Only the mayor of a city can write to all of its citizens."));
    return false;
}

void CityManager::mailCitizens(Player* player, const BString& subject, const BString& body, const BString& attachments) const
{
    const City* city = _cityOfMayor(player->getCharId());
    if (!city)
    {
        return;
    }
    LOG(INFO) << "Cities: " << player->getCharId() << " writes to all of " << city->id;
    for (const auto& one : city->citizens)
    {
        Mail* mail = new Mail();
        mail->setSender(player->getName());
        mail->setSubject(subject);
        mail->setText(body);
        mail->setStatus(MailStatus_New);
        mail->setTime(static_cast<uint32>(time(NULL)));
        mail->setAttachments(attachments);
        gChatManager->sendSystemMailMessage(mail, one.first);
    }
}

void CityManager::playerSeen(Player* player)
{
    if (City* city = _cityOfCitizen(player->getCharId()))
    {
        const int64 now = seconds();
        city->citizens[player->getCharId()].lastSeen = now;
        mDatabase->executePreparedAsync("UPDATE " + mSchema + "city_citizens SET last_seen = ? WHERE character_id = ?", {number(now), number(player->getCharId())}, [] (DatabaseResult*) {});
    }
}

//======================================================================================================================
//
// After a change

void CityManager::_load(uint32 id)
{
    common::Cities found;
    if (!citystore::load(mDatabase, id, found))
    {
        LOG(WARNING) << "Cities: " << id << " can't be read again; it stays as it was";
        return;
    }
    mCities.erase(id);
    if (found.count(id))
    {
        mCities[id] = found[id];
    }
}

// Zones that don't run are left out by the ConnectionServer. One that has missed it sees it by the version within a minute.
void CityManager::_changed(uint32 id)
{
    _write("UPDATE " + mSchema + "player_cities SET version = version + 1 WHERE id = ?", {number(id)});
    _load(id);
    for (const auto& zone : _rows("SELECT id FROM " + mSchema + "config_process_list WHERE id >= " + number(CR_Corellia) + " AND port > 0 AND status > 0", {}, 1))
    {
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opIsmCityChanged);
        gMessageFactory->addUint32(id);
        mClient->SendChannelA(gMessageFactory->EndMessage(), AdminAccountId, static_cast<uint8>(idOf(zone[0])), 2);
    }
}

//======================================================================================================================
//
// What a zone asks for. It has seen to the terminal, who is near and what the mayor has learned; whose city it is and what it can have is decided here.

void CityManager::_processRequest(Message* message, DispatchClient* client)
{
    Player* player = gChatManager->getPlayerByAccId(client->getAccountId());
    const uint8 what = message->getUint8();
    const uint32 id = message->getUint32();
    const uint64 who = message->getUint64();
    const uint32 value = message->getUint32();
    BString first, second;
    message->getStringAnsi(first);
    message->getStringAnsi(second);
    if (!mLoaded)
    {
        return;
    }
    if (what == common::CityRequest_Look)
    {
        mLookNow = true;
        return;
    }
    if (!player)
    {
        return;
    }
    const uint64 actor = player->getCharId();
    const std::string one = first.getAnsi() ? first.getAnsi() : "";
    const std::string two = second.getAnsi() ? second.getAnsi() : "";
    LOG(INFO) << "Cities: " << actor << " asks " << id << " for " << static_cast<uint32>(what) << ", " << who << ", " << value << ", '" << one << "', '" << two << "'";

    if (what == common::CityRequest_Residence)
    {
        _residence(player, who, value != 0);
        return;
    }
    if (what == common::CityRequest_Revoke)
    {
        _revoke(player);
        return;
    }
    City* city = _city(id);
    if (!city)
    {
        _sayFailed(player);
        return;
    }
    switch (what)
    {
    case common::CityRequest_Force:         _force(player, *city, value); return;
    case common::CityRequest_Candidate:     _candidate(player, *city, value != 0); return;
    case common::CityRequest_Vote:          _vote(player, *city, who); return;
    case common::CityRequest_Ban:
        if (!city->isMilitia(actor))
        {
            _say(actor, "not_militia");
            return;
        }
        _ban(player, *city, who, value != 0);
        return;
    case common::CityRequest_Rights:
        if (!city->isMilitia(actor))
        {
            _say(actor, "grant_rights_fail");
            return;
        }
        _grant(player, *city, who);
        return;
    default:
        break;
    }

    // the rest is the mayor's
    if (city->mayor != actor)
    {
        _sayFailed(player);
        return;
    }
    switch (what)
    {
    case common::CityRequest_Name:              _name(player, *city, one); break;
    case common::CityRequest_Register:          _register(player, *city, value != 0); break;
    case common::CityRequest_Zoning:
        _write("UPDATE " + mSchema + "player_cities SET zoned = ? WHERE id = ?", {value ? "1" : "0", number(id)});
        _say(actor, value ? "zoning_enabled" : "zoning_disabled");
        _changed(id);
        break;
    case common::CityRequest_Militia:           _militia(player, *city, who, value != 0); break;
    case common::CityRequest_Tax:               _tax(player, *city, one, value); break;
    case common::CityRequest_Withdraw:          _withdraw(player, *city, value, one); break;
    case common::CityRequest_Specialization:    _specialize(player, *city, one); break;
    case common::CityRequest_Place:             _place(player, *city, value, who, two); break;
    case common::CityRequest_Remove:            _remove(player, *city, who); break;
    case common::CityRequest_Turn:              _turn(*city, who, value); break;
    case common::CityRequest_Destroy:           _destroy(player, *city, who); break;
    default:
        LOG(WARNING) << "Cities: unknown request " << static_cast<uint32>(what);
        break;
    }
}

//======================================================================================================================
//
// Residences and citizens

void CityManager::_residence(Player* player, uint64 structure, bool silent)
{
    const uint64 actor = player->getCharId();
    const int64 now = seconds();
    if (_cityOfMayor(actor))
    {
        if (!silent)
        {
            _say(actor, "mayor_residence_change");
        }
        return;
    }
    City* before = _cityOfCitizen(actor);
    int64 done = -2;
    if (!silent)
    {
        const bool had = _number("SELECT 1 FROM " + mSchema + "character_residences r INNER JOIN " + mSchema + "structures s ON (s.ID = r.structure_id) WHERE r.character_id = ?", {number(actor)}, 0);
        done = _number("SELECT " + mSchema + "sf_CityResidence(?, ?, ?, 0)", {number(actor), number(structure), number(now)}, -9);
        if (done == 1)
        {
            _say(actor, had ? "player_structure:change_residence" : "player_structure:declared_residency");
        }
        else if (done == -1)
        {
            const int64 since = _number("SELECT declared FROM " + mSchema + "character_residences WHERE character_id = ?", {number(actor)}, now);
            Fill fill;
            fill.to = number(std::max<int64>((since + mBook.setting("residence_seconds", common::kCityDay) - now + common::kCityHour - 1) / common::kCityHour, 1));
            _say(actor, "player_structure:change_residence_time", fill);
            return;
        }
        else if (done == 0)
        {
            _say(actor, "player_structure:declare_must_be_owner");
            return;
        }
        else if (done == -9)
        {
            _sayFailed(player);
            return;
        }
    }

    // in which city it lies, if in any
    const Rows place = _rows("SELECT r.planet_id, r.x, r.z FROM " + mSchema + "character_residences r INNER JOIN " + mSchema + "structures s ON (s.ID = r.structure_id AND s.owner = r.character_id)"
        " WHERE r.character_id = ? AND r.structure_id = ?", {number(actor), number(structure)}, 3);
    const City* city = place.empty() ? NULL : common::CityAt(mCities, mBook, static_cast<uint32>(idOf(place[0][0])), strtof(place[0][1].c_str(), NULL), strtof(place[0][2].c_str(), NULL));
    if (before && (!city || city->id != before->id) && done == 1)
    {
        _dropCitizen(before->id, actor, "lost_city_citizen");
    }
    if (city && !city->citizen(actor))
    {
        if (city->isBanned(actor))
        {
            if (!silent)
            {
                _say(actor, "banned_services");
            }
            return;
        }
        _addCitizen(city->id, actor, fullName(player));
    }
    else if (done == -2 && !silent)
    {
        _say(actor, "player_structure:already_residence");
    }
}

void CityManager::_addCitizen(uint32 id, uint64 who, const std::string& name)
{
    const int64 now = seconds();
    if (!_write("INSERT INTO " + mSchema + "city_citizens (character_id, city_id, joined, last_seen) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE city_id = VALUES(city_id),"
        " joined = VALUES(joined), last_seen = VALUES(last_seen), militia = 0, candidate = 0, candidate_changed = 0, vote = 0", {number(who), number(id), number(now), number(now)}))
    {
        return;
    }
    LOG(INFO) << "Cities: " << who << " is a citizen of " << id;
    _changed(id);
    if (const City* city = _city(id))
    {
        if (who != city->mayor)
        {
            Fill fill;
            fill.to = name;
            _mail(city->mayor, "new_city_citizen", fill);
            fill.tu = city->name;
            fill.tt = city->mayorName;
            _mail(who, "new_city_citizen_other", fill);
        }
    }
}

void CityManager::_dropCitizen(uint32 id, uint64 who, const std::string& mail)
{
    const City* city = _city(id);
    const CityCitizen* citizen = city ? city->citizen(who) : NULL;
    if (!citizen || !_write("DELETE FROM " + mSchema + "city_citizens WHERE character_id = ? AND city_id = ?", {number(who), number(id)}))
    {
        return;
    }
    LOG(INFO) << "Cities: " << who << " is no citizen of " << id << " any more";
    Fill fill;
    fill.to = citizen->name;
    const uint64 mayor = city->mayor;
    _write("UPDATE " + mSchema + "city_citizens SET vote = 0 WHERE city_id = ? AND vote = ?", {number(id), number(who)});
    _changed(id);
    if (!mail.empty() && mayor != who)
    {
        _mail(mayor, mail, fill);
    }
}

// "This will reset their residency timer back to 0 so that they can then move out and declare residence in another town."
void CityManager::_revoke(Player* player)
{
    const uint64 actor = player->getCharId();
    const City* city = _cityOfCitizen(actor);
    if (!city || city->mayor == actor)
    {
        _say(actor, city ? "mayor_residence_change" : "vote_noncitizen");
        return;
    }
    // without a residence: entering his house doesn't make him a citizen again
    _write("DELETE FROM " + mSchema + "character_residences WHERE character_id = ?", {number(actor)});
    const std::string name = city->name;
    _dropCitizen(city->id, actor, "lost_citizen");
    gChatMessageLib->sendSystemMessage(player, text("You are no longer a citizen of " + name + "."));
}

//======================================================================================================================
//
// The mayor's

void CityManager::_name(Player* player, City& city, const std::string& typed)
{
    const uint64 actor = player->getCharId();
    const std::string name = common::GuildText(typed);
    const std::string fault = _nameFault(name, city.planet, city.id);
    if (!fault.empty())
    {
        _say(actor, "player_structure:" + fault);
        return;
    }
    const uint32 id = city.id;
    const std::string old = city.name;
    if (name == old)
    {
        return;
    }
    if (!_write("UPDATE " + mSchema + "player_cities SET name = ? WHERE id = ?", {name, number(id)}))
    {
        _sayFailed(player);
        return;
    }
    _write("UPDATE " + mSchema + "structures SET name = ? WHERE ID = ?", {name, number(city.hall)});
    _say(actor, "name_changed");
    _changed(id);
    // "The citizens of your town will receive an email notifying them of the city name change": the client has no text for it
    if (const City* now = _city(id))
    {
        for (const auto& one : now->citizens)
        {
            if (one.first != actor)
            {
                _mailWords(one.first, "City Name Changed", "The city of " + old + " is now called " + name + ".\n\nMayor " + now->mayorName);
            }
        }
    }
}

void CityManager::_register(Player* player, City& city, bool on)
{
    const uint64 actor = player->getCharId();
    if (on && city.rank < mBook.setting("registration_rank", 3))
    {
        _say(actor, "cant_register_rank");
        return;
    }
    if (city.registered == on)
    {
        return;
    }
    const uint32 id = city.id;
    _write("UPDATE " + mSchema + "player_cities SET registered = ? WHERE id = ?", {on ? "1" : "0", number(id)});
    _say(actor, on ? "registered" : "unregistered");
    _changed(id);
}

void CityManager::_militia(Player* player, City& city, uint64 who, bool on)
{
    const uint64 actor = player->getCharId();
    const CityCitizen* citizen = city.citizen(who);
    if (!citizen || who == city.mayor)
    {
        _say(actor, on ? "not_citizen" : "removed_militia");
        return;
    }
    const uint32 id = city.id;
    _write("UPDATE " + mSchema + "city_citizens SET militia = ? WHERE character_id = ? AND city_id = ?", {on ? "1" : "0", number(who), number(id)});
    _say(actor, on ? "added_militia" : "removed_militia");
    _say(who, on ? "added_militia_target" : "removed_militia_target");
    _changed(id);
}

void CityManager::_tax(Player* player, City& city, const std::string& kind, uint32 value)
{
    const uint64 actor = player->getCharId();
    if (city.rank < mBook.setting("tax_rank", 2))
    {
        _say(actor, "no_rank_taxes");
        return;
    }
    if (!common::IsCityTax(mBook, kind, value))
    {
        _say(actor, "tax_out_of_range");
        return;
    }
    const bool port = std::any_of(city.structures.begin(), city.structures.end(), [this] (const std::pair<const uint64, CityStructure>& one)
    {
        const CityStructureKind* what = mBook.structure(one.second.type);
        return what && what->kind == "shuttleport";
    });
    if (kind == "travel" && value && !port)
    {
        _say(actor, "no_shuttleport");
        return;
    }
    // the kinds are ours, not typed by anybody
    const std::string column = kind == "travel" ? "travel_fee" : kind == "garage" ? "garage_fee" : kind + "_tax";
    const uint32 id = city.id;
    const bool changes = common::CityTax(city, kind) != static_cast<int>(value);
    if (changes && !_write("UPDATE " + mSchema + "player_cities SET " + column + " = ? WHERE id = ?", {number(value), number(id)}))
    {
        _sayFailed(player);
        return;
    }
    Fill fill;
    fill.di = value;
    _say(actor, kind == "travel" ? "set_travel_fee" : "set_" + kind + "_tax", fill);
    if (!changes)
    {
        return;
    }
    fill.to = city.name;
    _mailCitizens(city, kind == "garage" ? "garage_fee" : "tax_" + kind, fill);
    _changed(id);
}

void CityManager::_withdraw(Player* player, City& city, uint32 amount, const std::string& reason)
{
    const uint64 actor = player->getCharId();
    const std::string why = reason.substr(0, 200);
    const int64 done = _number("SELECT " + mSchema + "sf_CityWithdraw(?, ?, ?, ?, ?)", {number(city.id), number(actor), number(amount), number(seconds()), why}, -9);
    if (done != 1)
    {
        _say(actor, done == -2 ? "withdraw_limits" : done == -3 ? "withdraw_daily" : "withdraw_treasury_error");
        return;
    }
    gTradeManagerChat->bankChanged(actor);
    Fill fill;
    fill.to = city.mayorName;
    fill.tt = why.empty() ? "-" : why;
    fill.di = amount;
    _mailCitizens(city, "treasury_withdraw", fill);
    _changed(city.id);
}

void CityManager::_specialize(Player* player, City& city, const std::string& name)
{
    const uint64 actor = player->getCharId();
    const int64 now = seconds();
    const uint32 id = city.id;
    if (name.empty())
    {
        // "It can be disabled at any time"; the time for the next one runs on
        _write("UPDATE " + mSchema + "player_cities SET specialization = '' WHERE id = ?", {number(id)});
    }
    else
    {
        if (city.rank < mBook.setting("specialization_rank", 3) || !mBook.specializations.count(name))
        {
            _say(actor, "no_rank_spec");
            return;
        }
        const int64 next = city.specializationSet + mBook.setting("specialization_seconds", 7 * common::kCityDay);
        if (next > now)
        {
            Fill fill;
            fill.to = common::CityTimeLeft(next - now);
            _say(actor, "spec_time", fill);
            return;
        }
        _write("UPDATE " + mSchema + "player_cities SET specialization = ?, specialization_set = ? WHERE id = ?", {name, number(now), number(id)});
    }
    Fill fill;
    fill.to = std::string("@") + kText + ":" + (name.empty() ? "null" : "city_spec_" + name);
    _say(actor, "spec_set", fill);
    _changed(id);
}

void CityManager::_ban(Player* player, City& city, uint64 who, bool on)
{
    const uint64 actor = player->getCharId();
    const uint32 id = city.id;
    if (on && city.citizen(who))
    {
        _say(actor, "not_citizen_ban");
        return;
    }
    Fill fill;
    fill.tt = _rows("SELECT TRIM(CONCAT(firstname, ' ', IFNULL(lastname, ''))) FROM " + mSchema + "characters WHERE id = ? UNION SELECT ''", {number(who)}, 1)[0][0];
    if (fill.tt.empty())
    {
        _sayFailed(player);
        return;
    }
    if (on)
    {
        _write("INSERT IGNORE INTO " + mSchema + "city_bans (city_id, character_id) VALUES (?, ?)", {number(id), number(who)});
        _write("DELETE FROM " + mSchema + "city_rights WHERE city_id = ? AND character_id = ?", {number(id), number(who)});
    }
    else
    {
        _write("DELETE FROM " + mSchema + "city_bans WHERE city_id = ? AND character_id = ?", {number(id), number(who)});
    }
    _say(actor, on ? "city_ban_done" : "city_pardon_done", fill);
    _say(who, on ? "city_banned" : "city_pardoned");
    _changed(id);
}

void CityManager::_grant(Player* player, City& city, uint64 who)
{
    const uint64 actor = player->getCharId();
    const uint32 id = city.id;
    const int64 now = seconds();
    const std::string name = _rows("SELECT TRIM(CONCAT(firstname, ' ', IFNULL(lastname, ''))) FROM " + mSchema + "characters WHERE id = ? UNION SELECT ''", {number(who)}, 1)[0][0];
    if (name.empty() || city.isBanned(who))
    {
        _sayFailed(player);
        return;
    }
    if (city.hasRights(who, now))
    {
        _write("DELETE FROM " + mSchema + "city_rights WHERE city_id = ? AND character_id = ?", {number(id), number(who)});
        _say(actor, "rights_revoked");
        _say(who, "rights_revoked_other");
    }
    else
    {
        _write("INSERT INTO " + mSchema + "city_rights (city_id, character_id, until) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE until = VALUES(until)",
            {number(id), number(who), number(now + mBook.setting("rights_seconds", common::kCityDay))});
        Fill fill;
        fill.to = name;
        _say(actor, "rights_granted_self", fill);
        fill.to = city.name;
        _say(who, "rights_granted", fill);
    }
    _changed(id);
}

//======================================================================================================================
//
// Terminals, trainers and decorations

void CityManager::_place(Player* player, City& city, uint32 which, uint64 item, const std::string& where)
{
    const uint64 actor = player->getCharId();
    const common::CityThing* thing = mBook.thing(which);
    float x, y, z, oy, ow;
    unsigned long long cell = 0;
    if (!thing || sscanf(where.c_str(), "%f %f %f %f %f %llu", &x, &y, &z, &oy, &ow, &cell) != 6)
    {
        _sayFailed(player);
        return;
    }
    if (common::CountCityThings(city, mBook, thing->kind) >= common::MostCityThings(mBook, thing->kind, city.rank))
    {
        _say(actor, thing->kind == common::CityThing_Trainer ? "no_more_trainers" : thing->kind == common::CityThing_Terminal ? "no_more_mt" : "no_more_decos");
        return;
    }
    char numbers[5][32];
    const float values[] = {x, y, z, oy, ow};
    for (int i = 0; i < 5; ++i)
    {
        snprintf(numbers[i], sizeof(numbers[i]), "%.4f", values[i]);
    }
    const int64 done = _number("SELECT " + mSchema + "sf_CityPlace(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", {number(city.id), number(which), number(actor), number(item), number(static_cast<int64>(cell)),
        numbers[0], numbers[1], numbers[2], numbers[3], numbers[4], number(seconds())}, -9);
    if (done == -1)
    {
        Fill fill;
        fill.di = mBook.setting("thing_price", 1000);
        _say(actor, "action_no_money", fill);
        return;
    }
    if (done < 0)
    {
        _say(actor, "st_fail");
        return;
    }
    _changed(city.id);
}

void CityManager::_remove(Player* player, City& city, uint64 object)
{
    const uint64 actor = player->getCharId();
    if (!city.objects.count(object))
    {
        return;
    }
    if (_number("SELECT " + mSchema + "sf_CityTakeAway(?, ?)", {number(object), number(actor)}, 0) != 1)
    {
        _sayFailed(player);
        return;
    }
    _say(actor, "mt_removed");
    _changed(city.id);
}

void CityManager::_turn(City& city, uint64 object, uint32 quarter)
{
    if (!city.objects.count(object) || quarter > 3)
    {
        return;
    }
    static const char* const turns[4][2] = {{"0", "1"}, {"0.707107", "0.707107"}, {"1", "0"}, {"-0.707107", "0.707107"}};
    _write("UPDATE " + mSchema + "city_objects SET oy = ?, ow = ? WHERE id = ?", {turns[quarter][0], turns[quarter][1], number(object)});
    _changed(city.id);
}

//======================================================================================================================
//
// Elections (update notes of 16 November 2004)

void CityManager::_candidate(Player* player, City& city, bool runs)
{
    const uint64 actor = player->getCharId();
    const int64 now = seconds();
    const CityCitizen* citizen = city.citizen(actor);
    if (!citizen)
    {
        _say(actor, "register_noncitizen");
        return;
    }
    if (!common::IsCityBallotOpen(city, mBook, now))
    {
        _say(actor, "registration_locked");
        return;
    }
    if (citizen->candidate == runs)
    {
        _say(actor, runs ? "register_dupe" : "not_registered");
        return;
    }
    if (citizen->candidateChanged + mBook.setting("candidate_seconds", common::kCityDay) > now)
    {
        _say(actor, "register_timestamp");
        return;
    }
    const uint32 id = city.id;
    _write("UPDATE " + mSchema + "city_citizens SET candidate = ?, candidate_changed = ? WHERE character_id = ? AND city_id = ?", {runs ? "1" : "0", number(now), number(actor), number(id)});
    if (!runs)
    {
        _write("UPDATE " + mSchema + "city_citizens SET vote = 0 WHERE city_id = ? AND vote = ?", {number(id), number(actor)});
    }
    _say(actor, runs ? "register_congrats" : "unregistered_race");
    Fill fill;
    fill.to = citizen->name;
    if (runs)
    {
        for (const auto& one : city.citizens)
        {
            _mail(one.first, "rceb", fill, "registered_citizen_email_subject");
        }
    }
    else
    {
        _mailCitizens(city, "unregistered_citizen_email", fill);
    }
    _changed(id);
}

void CityManager::_vote(Player* player, City& city, uint64 who)
{
    const uint64 actor = player->getCharId();
    if (!city.citizen(actor))
    {
        _say(actor, "vote_noncitizen");
        return;
    }
    const CityCitizen* candidate = city.citizen(who);
    if (who && !(candidate && candidate->candidate))
    {
        _say(actor, "no_candidates");
        return;
    }
    const uint32 id = city.id;
    _write("UPDATE " + mSchema + "city_citizens SET vote = ? WHERE character_id = ? AND city_id = ?", {number(who), number(actor), number(id)});
    Fill fill;
    fill.to = candidate ? candidate->name : "";
    _say(actor, who ? "vote_placed" : "vote_abstain", fill);
    _changed(id);
}

bool CityManager::_makeMayor(City& city, uint64 who)
{
    const std::string id = number(city.id);
    const uint64 old = city.mayor;
    if (!_write("UPDATE " + mSchema + "player_cities SET mayor = ? WHERE id = ?", {number(who), id}))
    {
        return false;
    }
    LOG(INFO) << "Cities: " << who << " is mayor of " << city.id << " now, after " << old;
    // the city's structures are his, and their lists begin anew
    const std::string own = "(SELECT structure_id FROM " + mSchema + "city_structures WHERE city_id = ? AND civic = 1)";
    _write("UPDATE " + mSchema + "structures SET owner = ? WHERE ID IN " + own, {number(who), id});
    _write("DELETE FROM " + mSchema + "structure_admin_data WHERE StructureID IN " + own, {id});
    _write("INSERT INTO " + mSchema + "structure_admin_data (StructureID, PlayerID, AdminType) SELECT structure_id, ?, 'ADMIN' FROM " + mSchema + "city_structures WHERE city_id = ? AND civic = 1",
        {number(who), id});
    _write("UPDATE " + mSchema + "items i INNER JOIN " + mSchema + "city_structures s ON (s.structure_id = i.parent_id AND s.civic = 1) SET i.privateowner_id = ? WHERE s.city_id = ? AND i.privateowner_id <> 0",
        {number(who), id});
    // "Your residence is always the city hall of the city in which you are mayor." The old one keeps it, too, and with it his citizenship, until he chooses another.
    _write("INSERT INTO " + mSchema + "character_residences (character_id, structure_id, planet_id, x, y, z, declared) SELECT ?, s.ID, s.zone, s.x, s.y, s.z, 0 FROM " + mSchema
        + "structures s WHERE s.ID = ? ON DUPLICATE KEY UPDATE structure_id = VALUES(structure_id), planet_id = VALUES(planet_id), x = VALUES(x), y = VALUES(y), z = VALUES(z), declared = 0",
        {number(who), number(city.hall)});
    _write("UPDATE " + mSchema + "city_citizens SET militia = 0 WHERE character_id = ?", {number(who)});
    return true;
}

void CityManager::_election(City& city)
{
    const uint32 id = city.id;
    const City before = city;
    const uint64 winner = common::CityElectionWinner(city, [this, &before] (uint64 who)
    {
        // he may have given it up, or lead another city by now
        const City* other = _cityOfMayor(who);
        return (!other || other->id == before.id) && _number("SELECT 1 FROM " + mSchema + "character_skills c INNER JOIN " + mSchema + "skills s ON (s.skill_id = c.skill_id)"
            " WHERE c.character_id = ? AND s.skill_name = ?", {number(static_cast<int64>(who)), kNovice}, 0) == 1;
    });
    LOG(INFO) << "Cities: the election in " << id << " goes to " << winner << ", the mayor was " << city.mayor;
    const bool incumbent = winner == city.mayor;
    if (!incumbent && !_makeMayor(city, winner))
    {
        return;
    }

    // "For every vote, a Politician receives 300xp"
    const int64 each = mBook.setting("vote_experience", 300);
    for (const auto& votes : common::CityVotes(before))
    {
        if (votes.second && each)
        {
            _write("INSERT INTO " + mSchema + "character_experience_due (character_id, xp_id, amount) VALUES (?, ?, ?)", {number(votes.first), number(kExperiencePolitical), number(votes.second * each)});
        }
    }

    const int64 now = seconds();
    const int64 length = common::CityElectionTime(mBook);
    const int64 start = before.electionEnd + (now - before.electionEnd) / length * length;
    _write("UPDATE " + mSchema + "player_cities SET election_start = ?, election_end = ? WHERE id = ?", {number(start), number(start + length), number(id)});
    _write("UPDATE " + mSchema + "city_citizens SET candidate = 0, candidate_changed = 0, vote = 0 WHERE city_id = ?", {number(id)});

    const CityCitizen* mayor = before.citizen(winner);
    const std::string name = mayor ? mayor->name : before.mayorName;
    Fill own;
    own.tt = name;
    own.to = before.name;
    Fill all;
    all.tt = before.name;
    all.to = name;
    if (incumbent)
    {
        _mail(winner, "election_incumbent_win", own);
    }
    else
    {
        _mail(winner, "election_new_mayor", own);
        _mail(before.mayor, "election_incumbent_lost", own);
    }
    for (const auto& one : before.citizens)
    {
        if (one.first != winner && one.first != before.mayor)
        {
            _mail(one.first, incumbent ? "public_election_inc" : "public_election", all);
        }
    }
    _changed(id);
}

//======================================================================================================================
//
// The end of a structure, and of a city

void CityManager::_endStructure(uint32 id, uint64 structure, uint64 deedTo)
{
    if (_number("SELECT " + mSchema + "sf_CityStructureEnd(?, ?)", {number(structure), number(deedTo)}, -1) != 1)
    {
        LOG(WARNING) << "Cities: structure " << structure << " of " << id << " can't be removed";
    }
}

void CityManager::_destroy(Player* player, City& city, uint64 structure)
{
    const uint64 actor = player->getCharId();
    auto found = city.structures.find(structure);
    if (found == city.structures.end())
    {
        _sayFailed(player);
        return;
    }
    const uint32 id = city.id;
    if (structure == city.hall)
    {
        _end(id, "");
        _say(actor, "player_structure:structure_destroyed");
        return;
    }
    // "All civic structures can be redeeded if they are in 100% condition"
    const bool whole = _number("SELECT `condition` FROM " + mSchema + "structures WHERE ID = ?", {number(structure)}, 1) == 0;
    _endStructure(id, structure, whole ? actor : 0);
    _say(actor, whole ? "player_structure:deed_reclaimed" : "player_structure:structure_destroyed");
    _changed(id);
}

void CityManager::_end(uint32 id, const std::string& mail)
{
    const City* found = _city(id);
    if (!found)
    {
        return;
    }
    const City city = *found;
    LOG(INFO) << "Cities: " << id << " (" << city.name << ") is no more" << (mail.empty() ? "" : ": " + mail);
    for (const auto& one : city.objects)
    {
        _number("SELECT " + mSchema + "sf_CityTakeAway(?, 0)", {number(one.first)}, 0);
    }
    for (const auto& one : city.structures)
    {
        if (one.first != city.hall)
        {
            _endStructure(id, one.first, 0);
        }
    }
    _write("DELETE FROM " + mSchema + "character_residences WHERE structure_id = ?", {number(city.hall)});
    // the hall last: as long as it stands the city comes back
    _endStructure(id, city.hall, 0);
    _write("DELETE FROM " + mSchema + "player_cities WHERE id = ?", {number(id)});
    if (!mail.empty())
    {
        _mail(city.mayor, mail, Fill());
    }
    _changed(id);
}

//======================================================================================================================
//
// Every 20 seconds, and soon after a zone has said that something has changed

void CityManager::Process()
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    if (mLoaded && (now >= mNextTick || mLookNow))
    {
        mLookNow = false;
        mNextTick = now + kTickInterval;
        _tick();
    }
}

void CityManager::_tick()
{
    // somebody has worked on the database by hand
    std::map<uint32, uint32> versions;
    for (const auto& row : _rows("SELECT id, version FROM " + mSchema + "player_cities", {}, 2))
    {
        versions[static_cast<uint32>(idOf(row[0]))] = static_cast<uint32>(idOf(row[1]));
    }
    std::set<uint32> stale;
    for (const auto& one : mCities)
    {
        if (!versions.count(one.first) || versions[one.first] != one.second.version)
        {
            stale.insert(one.first);
        }
    }
    for (const auto& one : versions)
    {
        if (!mCities.count(one.first))
        {
            stale.insert(one.first);
        }
    }
    for (uint32 id : stale)
    {
        LOG(INFO) << "Cities: " << id << " has been changed in the database";
        _changed(id);
    }

    _sweep();

    std::vector<uint32> all;
    for (const auto& one : mCities)
    {
        all.push_back(one.first);
    }
    for (uint32 id : all)
    {
        const int64 now = seconds();
        City* city = _city(id);
        if (city && city->state != common::CityState_Valid && (city->due <= now || static_cast<int>(city->citizens.size()) >= mBook.rank(1).citizens))
        {
            _judge(*city);
            city = _city(id);
        }
        if (city && city->nextUpdate <= now)
        {
            _update(*city);
        }
    }
}

void CityManager::_sweep()
{
    _sweepHalls();
    _sweepStructures();
    _sweepCitizens();
}

void CityManager::_sweepHalls()
{
    // cities whose hall or mayor is gone: "the city hall will be destroyed and the city will cease to exist"
    for (const auto& row : _rows("SELECT p.id, s.ID IS NULL, p.name FROM " + mSchema + "player_cities p LEFT JOIN " + mSchema + "structures s ON (s.ID = p.hall) LEFT JOIN " + mSchema
        + "characters c ON (c.id = p.mayor) WHERE s.ID IS NULL OR c.id IS NULL OR c.archived <> 0", {}, 3))
    {
        const uint32 id = static_cast<uint32>(idOf(row[0]));
        if (const City* city = _city(id))
        {
            for (const auto& one : city->citizens)
            {
                if (one.first != city->mayor)
                {
                    _mailWords(one.first, "City Dissolved", "The city of " + row[2] + " is no more: " + (row[1] == "1" ? "its city hall is gone." : "it has lost its mayor."));
                }
            }
        }
        _end(id, "");
    }

    // halls without a city: somebody has just placed one
    for (const auto& row : _rows("SELECT s.ID, s.zone, s.x, s.z, s.owner, s.name, TRIM(CONCAT(c.firstname, ' ', IFNULL(c.lastname, ''))) FROM " + mSchema + "structures s INNER JOIN " + mSchema
        + "city_structure_kinds k ON (k.structure_type = s.Type AND k.kind = 'cityhall') INNER JOIN " + mSchema + "characters c ON (c.id = s.owner AND c.archived = 0) LEFT JOIN " + mSchema
        + "player_cities p ON (p.hall = s.ID) WHERE p.id IS NULL", {}, 7))
    {
        _found(idOf(row[0]), static_cast<uint32>(idOf(row[1])), strtof(row[2].c_str(), NULL), strtof(row[3].c_str(), NULL), idOf(row[4]), row[6], row[5]);
    }
}

void CityManager::_found(uint64 hall, uint32 planet, float x, float z, uint64 owner, const std::string& ownerName, const std::string& wanted)
{
    // The zone has looked at the name before the hall was placed. One that stood before there were cities has none.
    std::string name = common::GuildText(wanted);
    for (int i = 1; !_nameFault(name, planet, 0).empty() && i < 100; ++i)
    {
        name = "Outpost " + std::string(i == 1 ? "" : number(i) + " ") + "of " + ownerName.substr(0, 24);
    }
    if (const City* other = _cityOfMayor(owner))
    {
        LOG(WARNING) << "Cities: " << owner << " is mayor of " << other->id << " already; the hall " << hall << " goes, its deed comes back";
        _endStructure(0, hall, owner);
        return;
    }
    const int64 now = seconds();
    if (!_write("INSERT INTO " + mSchema + "player_cities (name, planet_id, hall, x, z, mayor, founder, founded, city_rank, state, due, next_update, election_start, election_end)"
        " SELECT ?, s.zone, s.ID, s.x, s.z, s.owner, ?, ?, 1, 0, ?, ?, ?, ? FROM " + mSchema + "structures s WHERE s.ID = ?",
        {name, ownerName, number(now), number(now + mBook.setting("new_city_seconds", common::kCityDay)), number(now + common::CityUpdateTime(mBook)), number(now),
        number(now + common::CityElectionTime(mBook)), number(hall)}))
    {
        return;
    }
    const uint32 id = static_cast<uint32>(_number("SELECT id FROM " + mSchema + "player_cities WHERE hall = ?", {number(hall)}, 0));
    if (!id)
    {
        return;
    }
    LOG(INFO) << "Cities: " << owner << " has founded " << id << " (" << name << ") on planet " << planet << " at " << x << ", " << z;
    _write("UPDATE " + mSchema + "structures SET name = ? WHERE ID = ?", {name, number(hall)});
    _write("INSERT INTO " + mSchema + "city_structures (structure_id, city_id, civic) VALUES (?, ?, 1) ON DUPLICATE KEY UPDATE city_id = VALUES(city_id), civic = 1", {number(hall), number(id)});
    _write("INSERT INTO " + mSchema + "character_residences (character_id, structure_id, planet_id, x, y, z, declared) SELECT s.owner, s.ID, s.zone, s.x, s.y, s.z, 0 FROM " + mSchema
        + "structures s WHERE s.ID = ? ON DUPLICATE KEY UPDATE structure_id = VALUES(structure_id), planet_id = VALUES(planet_id), x = VALUES(x), y = VALUES(y), z = VALUES(z), declared = 0",
        {number(hall)});
    _load(id);
    if (const City* before = _cityOfCitizen(owner))
    {
        _dropCitizen(before->id, owner, "lost_city_citizen");
    }
    _addCitizen(id, owner, ownerName);
    if (const City* city = _city(id))
    {
        Fill fill;
        fill.to = ownerName;
        _mail(owner, "new_city", fill, "", city);
    }
}

// "Any structures in the new radius will be added to the city"
void CityManager::_sweepStructures()
{
    std::set<uint32> changed;
    // gone, or outside since the city is smaller (its own ones: _checkStructures)
    const std::string away = "(s.zone <> p.planet_id OR SQRT(POW(s.x - p.x, 2) + POW(s.z - p.z, 2)) > r.radius)";
    for (const auto& row : _rows("SELECT k.structure_id, k.city_id, k.civic FROM " + mSchema + "city_structures k LEFT JOIN " + mSchema + "structures s ON (s.ID = k.structure_id) INNER JOIN " + mSchema
        + "player_cities p ON (p.id = k.city_id) INNER JOIN " + mSchema + "city_ranks r ON (r.city_rank = p.city_rank) WHERE s.ID IS NULL OR (k.civic = 0 AND " + away + ")", {}, 3))
    {
        _write("DELETE FROM " + mSchema + "city_structures WHERE structure_id = ?", {row[0]});
        if (row[2] == "1")
        {
            changed.insert(static_cast<uint32>(idOf(row[1])));
        }
    }

    for (const auto& row : _rows("SELECT p.id, s.ID, s.owner, IFNULL(k.civic, 0) AND s.owner = p.mayor, s.name, t.stf_file, t.stf_name, TRIM(CONCAT(IFNULL(c.firstname, ''), ' ', IFNULL(c.lastname, '')))"
        " FROM " + mSchema + "player_cities p INNER JOIN " + mSchema + "city_ranks r ON (r.city_rank = p.city_rank) INNER JOIN " + mSchema + "structures s ON (s.zone = p.planet_id"
        " AND SQRT(POW(s.x - p.x, 2) + POW(s.z - p.z, 2)) <= r.radius) INNER JOIN " + mSchema + "structure_type_data t ON (t.type = s.Type) LEFT JOIN " + mSchema
        + "city_structure_kinds k ON (k.structure_type = s.Type) LEFT JOIN " + mSchema + "characters c ON (c.id = s.owner) LEFT JOIN " + mSchema
        + "city_structures known ON (known.structure_id = s.ID) WHERE known.structure_id IS NULL AND IFNULL(k.kind, '') <> 'cityhall'", {}, 8))
    {
        const uint32 id = static_cast<uint32>(idOf(row[0]));
        const City* city = _city(id);
        if (!city || !_write("INSERT IGNORE INTO " + mSchema + "city_structures (structure_id, city_id, civic) VALUES (?, ?, ?)", {row[1], row[0], row[3]}))
        {
            continue;
        }
        if (row[3] == "1")
        {
            changed.insert(id);
        }
        const uint64 owner = idOf(row[2]);
        const std::string type = "@" + row[5] + ":" + row[6];
        Fill fill;
        fill.tt = type;
        fill.to = row[7];
        _mail(city->mayor, "new_city_structure", fill);
        if (owner != city->mayor)
        {
            fill.tu = city->name;
            fill.to = row[4].empty() ? type : row[4];
            fill.tt = city->mayorName;
            _mail(owner, "new_city_structure_other", fill);
        }
    }
    for (uint32 id : changed)
    {
        _changed(id);
    }
}

// Citizens are those who have their residence within the city. Who has none there any more, has handed his house over or has been deleted is none.
void CityManager::_sweepCitizens()
{
    for (const auto& row : _rows("SELECT m.city_id, m.character_id FROM " + mSchema + "city_citizens m INNER JOIN " + mSchema + "player_cities p ON (p.id = m.city_id) INNER JOIN " + mSchema
        + "city_ranks r ON (r.city_rank = p.city_rank) LEFT JOIN " + mSchema + "characters c ON (c.id = m.character_id AND c.archived = 0) LEFT JOIN " + mSchema
        + "character_residences h ON (h.character_id = m.character_id) LEFT JOIN " + mSchema + "structures s ON (s.ID = h.structure_id AND s.zone = p.planet_id"
        " AND (s.owner = m.character_id OR s.ID = p.hall) AND SQRT(POW(s.x - p.x, 2) + POW(s.z - p.z, 2)) <= r.radius)"
        " WHERE m.character_id <> p.mayor AND (c.id IS NULL OR s.ID IS NULL)", {}, 2))
    {
        _dropCitizen(static_cast<uint32>(idOf(row[0])), idOf(row[1]), "lost_city_citizen");
    }
}

//======================================================================================================================
//
// The weekly update: "Prior to taxation and city maintenance, the city rank and citizenship is validated", and the election comes before all of it.

void CityManager::_update(City& city)
{
    const uint32 id = city.id;
    const int64 now = seconds();
    const int64 length = common::CityUpdateTime(mBook);
    LOG(INFO) << "Cities: update of " << id << " (" << city.name << "), rank " << city.rank << ", " << city.citizens.size() << " citizens";
    // First of all, so that it isn't done twice. What fell into a time when the server was down is left out.
    _write("UPDATE " + mSchema + "player_cities SET next_update = ? WHERE id = ?", {number(city.nextUpdate + ((now - city.nextUpdate) / length + 1) * length), number(id)});
    _load(id);

    City* now_ = _city(id);
    if (now_ && now_->electionEnd <= now)
    {
        _election(*now_);
    }
    _dropInactive(id);
    _rank(id);
    if (!_city(id))
    {
        return;
    }
    _checkStructures(id);
    _incomeTax(id);
    _upkeep(id);
    if (const City* left = _city(id))
    {
        const int64 bonus = mBook.setting("mayor_experience", 750);
        if (bonus)
        {
            _write("INSERT INTO " + mSchema + "character_experience_due (character_id, xp_id, amount) VALUES (?, ?, ?)", {number(left->mayor), number(kExperiencePolitical), number(bonus)});
        }
        _changed(id);
    }
}

void CityManager::_dropInactive(uint32 id)
{
    const City* city = _city(id);
    if (!city)
    {
        return;
    }
    std::vector<uint64> gone;
    const int64 since = seconds() - mBook.setting("inactive_seconds", 42 * common::kCityDay);
    for (const auto& one : city->citizens)
    {
        if (one.second.lastSeen < since && one.first != city->mayor && !gChatManager->getPlayerbyId(one.first))
        {
            gone.push_back(one.first);
        }
    }
    for (uint64 who : gone)
    {
        // "If they return, they can rejoin the city by redeclaring at their residence"
        _write("DELETE FROM " + mSchema + "character_residences WHERE character_id = ?", {number(who)});
        _dropCitizen(id, who, "lost_inactive_citizen");
    }
}

void CityManager::_incomeTax(uint32 id)
{
    const City* found = _city(id);
    if (!found || found->incomeTax <= 0)
    {
        return;
    }
    const City city = *found;
    for (const auto& one : city.citizens)
    {
        const int64 paid = _number("SELECT " + mSchema + "sf_CityIncomeTax(?, ?, ?)", {number(id), number(one.first), number(city.incomeTax)}, 0);
        Fill fill;
        fill.to = one.second.name;
        fill.di = city.incomeTax;
        _mail(one.first, paid == 1 ? "income_tax_paid" : "income_tax_nopay", fill);
        if (paid == 1)
        {
            gTradeManagerChat->bankChanged(one.first);
        }
        else if (one.first != city.mayor)
        {
            _mail(city.mayor, "income_tax_nopay_mayor", fill);
        }
    }
}

void CityManager::_setRank(City& city, int rank)
{
    const uint32 id = city.id;
    const int old = city.rank;
    std::string more;
    if (rank < mBook.setting("tax_rank", 2))
    {
        more += ", income_tax = 0, property_tax = 0, sales_tax = 0, travel_fee = 0, garage_fee = 0";
    }
    if (rank < mBook.setting("registration_rank", 3))
    {
        more += ", registered = 0";
    }
    if (rank < mBook.setting("specialization_rank", 3))
    {
        more += ", specialization = ''";
    }
    _write("UPDATE " + mSchema + "player_cities SET city_rank = ?" + more + " WHERE id = ?", {number(rank), number(id)});
    LOG(INFO) << "Cities: " << id << " is at rank " << rank << " now, after " << old;
    Fill fill;
    fill.to = city.name;
    fill.di = rank;
    if (rank != old)
    {
        _mail(city.mayor, rank > old ? "city_expand" : "city_contract", fill);
    }
    _changed(id);

    const City* now = _city(id);
    const int over = now ? common::CountCivicStructures(*now) - common::MostCivicStructures(mBook, rank) : 0;
    if (over > 0 && rank < old)
    {
        fill.di = over;
        _mail(now->mayor, "busted_civic_cap", fill);
    }
}

void CityManager::_rank(uint32 id)
{
    City* city = _city(id);
    if (!city)
    {
        return;
    }
    int others3 = 0, others4 = 0;
    for (const auto& one : mCities)
    {
        if (one.first != id && one.second.planet == city->planet)
        {
            others3 += one.second.rank >= 3 ? 1 : 0;
            others4 += one.second.rank >= 4 ? 1 : 0;
        }
    }
    const common::CityRanking next = common::NextCityRank(mBook, city->rank, static_cast<int>(city->citizens.size()), city->planet, others3, others4);
    Fill fill;
    fill.to = city->name;
    if (next.invalid)
    {
        if (city->state == common::CityState_Valid)
        {
            _write("UPDATE " + mSchema + "player_cities SET state = 2, due = ? WHERE id = ?", {number(seconds() + mBook.setting("warned_seconds", 3 * common::kCityDay)), number(id)});
            fill.di = 1;
            _mail(city->mayor, "city_invalid", fill);
        }
        if (city->rank != 1)
        {
            // told in the same mail
            city->rank = 1;
            _setRank(*city, 1);
        }
        else
        {
            _changed(id);
        }
        return;
    }
    if (next.capped)
    {
        fill.di = city->rank + 1;
        _mail(city->mayor, "city_expand_cap", fill);
    }
    if (next.rank != city->rank)
    {
        _setRank(*city, next.rank);
    }
}

void CityManager::_judge(City& city)
{
    const uint32 id = city.id;
    if (static_cast<int>(city.citizens.size()) >= mBook.rank(1).citizens)
    {
        const bool isNew = city.state == common::CityState_New;
        const uint64 mayor = city.mayor;
        _write("UPDATE " + mSchema + "player_cities SET state = 1, due = 0 WHERE id = ?", {number(id)});
        _changed(id);
        if (isNew)
        {
            _mail(mayor, "new_city_success", Fill());
        }
        return;
    }
    _end(id, "new_city_fail");
}

// What the city is too small for has a week; what lies outside of it goes at once.
void CityManager::_checkStructures(uint32 id)
{
    const City* found = _city(id);
    if (!found)
    {
        return;
    }
    const City city = *found;
    const int64 now = seconds();
    for (const auto& one : city.structures)
    {
        const CityStructureKind* kind = mBook.structure(one.second.type);
        if (one.first == city.hall || !kind)
        {
            continue;
        }
        Fill fill;
        fill.to = city.mayorName;
        fill.tt = _typeName(one.second);
        if (!common::IsInCity(city, mBook, city.planet, one.second.x, one.second.z))
        {
            _endStructure(id, one.first, 0);
            _mail(city.mayor, "structure_destroyed_radius", fill, "structure_destroyed_subject");
        }
        else if (kind->rank <= city.rank)
        {
            if (one.second.invalidSince)
            {
                _write("UPDATE " + mSchema + "city_structures SET invalid_since = 0 WHERE structure_id = ?", {number(one.first)});
                _mail(city.mayor, "structure_valid", fill);
            }
        }
        else if (!one.second.invalidSince)
        {
            _write("UPDATE " + mSchema + "city_structures SET invalid_since = ? WHERE structure_id = ?", {number(now), number(one.first)});
            _mail(city.mayor, "structure_invalid", fill);
        }
        // the updates are a week apart, but not to the second
        else if (now - one.second.invalidSince >= mBook.setting("invalid_seconds", 7 * common::kCityDay) - common::CityUpdateTime(mBook) / 10)
        {
            _endStructure(id, one.first, 0);
            _mail(city.mayor, "structure_destroyed", fill);
        }
    }

    // terminals, trainers and decorations: outside, or more than the rank allows, the last ones first
    std::map<common::CityThingKind, int> counts;
    for (const auto& one : city.objects)
    {
        const common::CityThing* thing = mBook.thing(one.second.thing);
        const bool indoors = one.second.cell != 0;
        if (!thing)
        {
            continue;
        }
        if ((!indoors && !common::IsInCity(city, mBook, city.planet, one.second.x, one.second.z)) || ++counts[thing->kind] > common::MostCityThings(mBook, thing->kind, city.rank))
        {
            _number("SELECT " + mSchema + "sf_CityTakeAway(?, 0)", {number(one.first)}, 0);
            Fill fill;
            fill.to = city.mayorName;
            fill.tt = "@" + (thing->kind == common::CityThing_Decoration ? thing->file + ":" + thing->name : std::string(kText) + ":" + thing->text);
            _mail(city.mayor, "structure_destroyed", fill);
        }
    }
    _changed(id);
}

// "City Hall maintenance is paid first, then the rest of the structures. If the city can't pay for a structure, it will notify the mayor and damage the structure. If the
// city can't pay for mission terminals, skill trainers, or decorations, it destroys them."
void CityManager::_upkeep(uint32 id)
{
    const City* found = _city(id);
    if (!found)
    {
        return;
    }
    const City city = *found;
    const common::CityUpkeep upkeep = common::UpkeepOf(city, mBook);
    int64 has = _number("SELECT " + mSchema + "sf_CityCount(?)", {number(id)}, 0);
    int64 paid = 0;

    // the hall, then the dearest ones
    std::vector<std::pair<int64, uint64> > order;
    for (const auto& one : city.structures)
    {
        const CityStructureKind* kind = mBook.structure(one.second.type);
        if (kind && one.first != city.hall)
        {
            order.push_back(std::make_pair(-static_cast<int64>(kind->upkeep), one.first));
        }
    }
    std::sort(order.begin(), order.end());
    order.insert(order.begin(), std::make_pair(-upkeep.first(), city.hall));

    bool lost = false;
    for (const auto& one : order)
    {
        const auto structure = city.structures.find(one.second);
        if (structure == city.structures.end())
        {
            continue;
        }
        const int64 price = -one.first;
        const int64 part = std::min(price, std::max<int64>(has, 0));
        const int64 left = part ? _number("SELECT " + mSchema + "sf_CityPay(?, ?, 'upkeep', 0, ?)", {number(id), number(part), number(static_cast<int64>(one.second))}, -1) : has;
        const bool went = left >= 0;
        has = went ? left : has;
        paid += went ? part : 0;
        const uint32 whole = static_cast<uint32>(_number("SELECT t.max_condition FROM " + mSchema + "structures s INNER JOIN " + mSchema + "structure_type_data t ON (t.type = s.Type) WHERE s.ID = ?",
            {number(one.second)}, 1000));
        const uint32 decay = common::CityDecay(price, went ? part : 0, whole, mBook.setting("decay_weeks", 4));
        if (!decay)
        {
            continue;
        }
        const uint32 damage = structure->second.damage + decay;
        Fill fill;
        if (damage >= whole)
        {
            fill.to = city.mayorName;
            fill.tt = _typeName(structure->second);
            _mail(city.mayor, "structure_destroyed_maint", fill);
            if (one.second == city.hall)
            {
                _end(id, "");
                return;
            }
            _endStructure(id, one.second, 0);
            lost = true;
            continue;
        }
        _write("UPDATE " + mSchema + "structures SET `condition` = ? WHERE ID = ?", {number(damage), number(one.second)});
        fill.tt = city.mayorName;
        fill.to = _typeName(structure->second);
        fill.di = price;
        _mail(city.mayor, "structure_damaged", fill);
        lost = true;
    }

    const int64 each = mBook.setting("thing_upkeep", 1500);
    for (const auto& one : city.objects)
    {
        const int64 left = has >= each ? _number("SELECT " + mSchema + "sf_CityPay(?, ?, 'upkeep', 0, ?)", {number(id), number(each), number(static_cast<int64>(one.first))}, -1) : -1;
        if (left >= 0)
        {
            has = left;
            paid += each;
            continue;
        }
        const common::CityThing* thing = mBook.thing(one.second.thing);
        _number("SELECT " + mSchema + "sf_CityTakeAway(?, 0)", {number(one.first)}, 0);
        Fill fill;
        fill.to = city.mayorName;
        fill.tt = !thing ? "object" : "@" + (thing->kind == common::CityThing_Decoration ? thing->file + ":" + thing->name : std::string(kText) + ":" + thing->text);
        _mail(city.mayor, "structure_destroyed_maint", fill);
        lost = true;
    }

    // Repairs, when everything has been paid (reconstructed: the client has only the mail about it).
    for (const auto& one : city.structures)
    {
        if (lost || !one.second.damage)
        {
            continue;
        }
        const int64 price = static_cast<int64>(one.second.damage) * _number("SELECT t.repair_cost FROM " + mSchema + "structures s INNER JOIN " + mSchema
            + "structure_type_data t ON (t.type = s.Type) WHERE s.ID = ?", {number(one.first)}, 0);
        const int64 left = price <= has ? _number("SELECT " + mSchema + "sf_CityPay(?, ?, 'repair', 0, ?)", {number(id), number(price), number(static_cast<int64>(one.first))}, -1) : -1;
        if (left < 0)
        {
            continue;
        }
        has = left;
        _write("UPDATE " + mSchema + "structures SET `condition` = 0 WHERE ID = ?", {number(one.first)});
        Fill fill;
        fill.to = city.mayorName;
        fill.tt = _typeName(one.second);
        _mail(city.mayor, "structure_repaired", fill);
    }
    LOG(INFO) << "Cities: " << id << " has paid " << paid << " of " << upkeep.all() << ", " << has << " left";
    if (paid)
    {
        Fill fill;
        fill.to = city.mayorName;
        fill.di = paid;
        _mail(city.mayor, "city_maint", fill);
    }
    _changed(id);
}

//======================================================================================================================
//
// Staff ("City Hacks (GODMODE ONLY)" in the client's texts); the zone has looked at who asks

void CityManager::_force(Player* player, City& city, uint32 what)
{
    const uint32 id = city.id;
    Fill fill;
    fill.to = city.name;
    if (what == 1)
    {
        _say(player->getCharId(), "force_city_update", fill);
        _update(city);
    }
    else if (what == 2)
    {
        _say(player->getCharId(), "force_city_election", fill);
        _election(city);
    }
    else if (what == 3 || what == 4)
    {
        const int rank = city.rank + (what == 3 ? 1 : -1);
        if (rank >= 1 && rank <= common::kCityRanks)
        {
            _say(player->getCharId(), "force_city_rank", fill);
            _setRank(city, rank);
            _checkStructures(id);
        }
    }
}
