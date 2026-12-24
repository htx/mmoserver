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

#ifndef ANH_BUFFMANAGER_H
#define ANH_BUFFMANAGER_H

#include <set>
#include <string>
#include <tuple>

#include "Utils/typedefs.h"

#define	 gBuffManager	BuffManager::getSingletonPtr()

//======================================================================================================================

class CreatureObject;
class Database;
class DatabaseResult;
class PlayerObject;
struct Buff;
enum class BuffEnd;

//======================================================================================================================
//
// Ends the buffs whose time is up, and keeps those of players in the database, with
// what is in their stomachs (character_condition).
//
class BuffManager
{
public:

    static BuffManager*		Init(Database* database);
    static BuffManager*		getSingletonPtr() {
        return mSingleton;
    }
    static void				destroySingleton();

    uint64					nextId() { return ++mLastId; }
    // Finds out when something becomes of the buff next: its end, or a step of its downer.
    void					schedule(CreatureObject* creature, Buff& buff);
    // How long after being sick a downer turns the stomach again, in ms; 0: not any more.
    uint64					sickAgain() const;
    void					process();

    // It is over, and what it gave is gone already.
    void					ended(CreatureObject* creature, const Buff& buff, BuffEnd why);

    std::string				saveStatement(PlayerObject* player) const;
    std::string				loadStatement(uint64 playerId) const;
    // Time goes on while a player is away: what ended meanwhile is taken off him.
    void					load(PlayerObject* player, DatabaseResult* result);

private:

    explicit BuffManager(Database* database) : mDatabase(database), mLastId(0) {}

    static BuffManager*		mSingleton;
    Database*				mDatabase;
    uint64					mLastId;
    std::set<std::tuple<uint64, uint64, uint64> >	mDue;		// when, creature, buff
};

#endif //ANH_BUFFMANAGER_H
