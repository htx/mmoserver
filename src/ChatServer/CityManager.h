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

#ifndef ANH_CHATSERVER_CITY_MANAGER_H
#define ANH_CHATSERVER_CITY_MANAGER_H

#include "Common/CityRules.h"
#include "DatabaseManager/Database.h"
#include "Utils/bstring.h"
#include "Utils/typedefs.h"

#include <map>
#include <set>
#include <string>
#include <vector>

class DispatchClient;
class Message;
class MessageDispatch;
class Player;

#define gCityManager CityManager::getSingletonPtr()

//======================================================================================================================
//
// The player cities of the galaxy (docs/CITIES.md). Whatever is changed about one is decided here, one thing after the other, whichever planet it is on: the zones
// ask (opIsmCityRequest) after they have looked at what they alone know (who stands where, what he has learned). A change is written to the database first; then the
// city is read again, and the zones are told to read it too (opIsmCityChanged).
//
// A city begins with a city hall that has none, and ends with it: what stands on the ground is what counts, so that nothing is lost when a server stops in between.

class CityManager
{
public:
    static CityManager*		getSingletonPtr() { return mSingleton; }
    static CityManager*		Init(Database* database, MessageDispatch* dispatch, DispatchClient* client);
    ~CityManager();

    // halls and houses that have come or gone, updates and elections that are due, characters that have been deleted
    void					Process();

    // his client is there, and gone: for "six weeks inactivity"
    void					playerSeen(Player* player);

    // a mail to "citizens": to all of them, by the mayor only. False, and the reason told, if he may not.
    bool					mayMailCitizens(Player* player) const;
    void					mailCitizens(Player* player, const BString& subject, const BString& text, const BString& attachments) const;

private:
    CityManager(Database* database, MessageDispatch* dispatch, DispatchClient* client);

    // what a text gets in the places of %TU, %TT, %TO and %DI; a text that begins with '@' is one of the client's
    struct Fill
    {
        std::string	tu, tt, to;
        int64		di = 0;
    };

    void					_processRequest(Message* message, DispatchClient* client);
    void					_residence(Player* player, uint64 structure, bool silent);
    void					_revoke(Player* player);
    void					_name(Player* player, common::City& city, const std::string& name);
    void					_register(Player* player, common::City& city, bool on);
    void					_militia(Player* player, common::City& city, uint64 who, bool on);
    void					_tax(Player* player, common::City& city, const std::string& kind, uint32 value);
    void					_withdraw(Player* player, common::City& city, uint32 amount, const std::string& reason);
    void					_specialize(Player* player, common::City& city, const std::string& name);
    void					_ban(Player* player, common::City& city, uint64 who, bool on);
    void					_grant(Player* player, common::City& city, uint64 who);
    void					_place(Player* player, common::City& city, uint32 thing, uint64 item, const std::string& where);
    void					_remove(Player* player, common::City& city, uint64 object);
    void					_turn(common::City& city, uint64 object, uint32 quarter);
    void					_candidate(Player* player, common::City& city, bool runs);
    void					_vote(Player* player, common::City& city, uint64 who);
    void					_destroy(Player* player, common::City& city, uint64 structure);
    void					_force(Player* player, common::City& city, uint32 what);

    void					_tick();
    // looks at what has come and gone on the ground
    void					_sweep();
    void					_sweepHalls();
    void					_sweepStructures();
    void					_sweepCitizens();
    void					_found(uint64 hall, uint32 planet, float x, float z, uint64 owner, const std::string& ownerName, const std::string& name);

    // the weekly update, step by step
    void					_update(common::City& city);
    void					_election(common::City& city);
    void					_dropInactive(uint32 city);
    void					_incomeTax(uint32 city);
    void					_rank(uint32 city);
    void					_checkStructures(uint32 city);
    void					_upkeep(uint32 city);
    // the time for its first citizens, or to have enough of them again, is over
    void					_judge(common::City& city);

    void					_setRank(common::City& city, int rank);
    bool					_makeMayor(common::City& city, uint64 who);
    void					_addCitizen(uint32 city, uint64 who, const std::string& name);
    // mail: to the mayor, empty for none
    void					_dropCitizen(uint32 city, uint64 who, const std::string& mail);
    void					_endStructure(uint32 city, uint64 structure, uint64 deedTo);
    // subject and text of the mayor's mail, empty for none
    void					_end(uint32 city, const std::string& mail);

    // false: nothing has been changed
    bool					_write(const std::string& sql, const DatabaseParams& params);
    int64					_number(const std::string& sql, const DatabaseParams& params, int64 otherwise);
    typedef std::vector<std::vector<std::string> >	Rows;
    Rows					_rows(const std::string& sql, const DatabaseParams& params, int columns);
    // after a change: reads it again and tells the zones
    void					_changed(uint32 city);
    void					_load(uint32 city);

    common::City*			_city(uint32 id);
    common::City*			_cityOfMayor(uint64 character);
    const common::City*		_cityOfMayor(uint64 character) const;
    common::City*			_cityOfCitizen(uint64 character);
    std::string				_typeName(const common::CityStructure& structure) const;
    std::string				_nameFault(const std::string& name, uint32 planet, uint32 own);

    void					_say(uint64 character, const std::string& key, const Fill& fill) const;
    void					_say(uint64 character, const std::string& key) const { _say(character, key, Fill()); }
    void					_sayFailed(Player* player) const;
    // keys of string/en/city/city.stf: <mail>_subject and <mail>_body
    void					_mail(uint64 receiver, const std::string& mail, const Fill& fill, const std::string& subject = "", const common::City* waypoint = nullptr) const;
    void					_mailCitizens(const common::City& city, const std::string& mail, const Fill& fill, uint64 except = 0) const;
    void					_mailWords(uint64 receiver, const std::string& subject, const std::string& text) const;

    static CityManager*		mSingleton;

    Database*				mDatabase;
    MessageDispatch*		mMessageDispatch;
    DispatchClient*			mClient;
    std::string				mSchema;
    bool					mLoaded;
    bool					mLookNow;
    uint64					mNextTick;
    common::CityBook		mBook;
    common::Cities			mCities;
    std::set<std::string>	mRefusedWords;
};

#endif
