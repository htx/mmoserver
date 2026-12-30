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

#ifndef ANH_ZONESERVER_SQUADLEADER_H
#define ANH_ZONESERVER_SQUADLEADER_H

#include <map>
#include <string>
#include <vector>

#include "Common/PetRules.h"
#include "Utils/typedefs.h"

#define gSquadLeader SquadLeader::getSingletonPtr()

class CreatureObject;
class Database;
class ObjectControllerCmdProperties;
class PlayerObject;

// The numbers of the table squad_settings, by name.
typedef common::PetSettings SquadSettings;

// What a squad leader does for his group (docs/SQUAD_LEADER.md): messages, five orders and the volley. What his skills add for the group
// without an order is the GroupManager's, what the orders add in a fight the CombatManager's.
class SquadLeader
{
public:
    static void			Init(Database* database);
    static SquadLeader*	getSingletonPtr() { return mSingleton; }

    const SquadSettings&	rules() const { return mRules; }

    // /sysgroup: a line in the middle of everybody's screen.
    void	message(PlayerObject* leader, const std::wstring& text);
    void	steadyAim(PlayerObject* leader, const ObjectControllerCmdProperties* command);
    void	formUp(PlayerObject* leader, const ObjectControllerCmdProperties* command);
    void	boostMorale(PlayerObject* leader, const ObjectControllerCmdProperties* command);
    void	rally(PlayerObject* leader, const ObjectControllerCmdProperties* command);
    void	retreat(PlayerObject* leader, const ObjectControllerCmdProperties* command);
    void	volley(PlayerObject* leader, uint64 targetId, const ObjectControllerCmdProperties* command);
    // What he calls out with an order ("steadyaim"); empty: nothing any more.
    void	setCall(PlayerObject* leader, const std::string& order, const std::wstring& text);

    // He is in the zone, or has left it.
    void	load(PlayerObject* player);
    void	forget(uint64 playerId);

    // The group's combat experience for something that has just died within `range` metres of `at`: half of what its leader learns by it.
    void	learn(uint64 groupId, int32 combat, CreatureObject* at, float range);

private:
    explicit SquadLeader(Database* database);

    // The members on this planet he can give the order to, himself first, once it is paid for; nobody: he knows why.
    std::vector<PlayerObject*>	_order(PlayerObject* leader, const ObjectControllerCmdProperties* command, const char* costs);
    void	_call(PlayerObject* leader, const std::string& order);

    static SquadLeader*	mSingleton;
    Database*			mDatabase;
    SquadSettings		mRules;
    std::map<std::pair<uint64, std::string>, std::wstring>	mCalls;
    std::map<uint64, uint64>	mCalledAt;		// ms, Clock local time
    std::map<uint64, uint64>	mRetreatAgain;
};

#endif
