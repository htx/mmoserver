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

#ifndef ANH_ZONESERVER_CONSENTMANAGER_H
#define ANH_ZONESERVER_CONSENTMANAGER_H

#include <map>
#include <string>

#include "UICallback.h"
#include "Utils/typedefs.h"

#define gConsentManager ConsentManager::getSingletonPtr()

class Database;
class PlayerObject;

// /consent, /unconsent and /haveconsent: whom a player allows to revive and to drag him, and to paint what is his. Kept in the
// database (character_consent), from which each zone takes those of the players in it.
class ConsentManager : public UICallback
{
public:
    static void				Init(Database* database);
    static ConsentManager*	getSingletonPtr() { return mSingleton; }

    // He is in the zone.
    void	load(PlayerObject* player);
    void	forget(uint64 playerId) { mGiven.erase(playerId); }

    // Whether `from`, who is in this zone, has given `to` his consent.
    bool	has(uint64 from, uint64 to) const;

    // names: what stands behind the command; empty: whoever is targeted, or a list.
    void	give(PlayerObject* player, const std::string& names, uint64 targetId);
    void	take(PlayerObject* player, const std::string& names);
    void	ask(PlayerObject* player, const std::string& names, uint64 targetId);

    void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = NULL) override;

private:
    explicit ConsentManager(Database* database) : mDatabase(database) {}

    void	_take(PlayerObject* player, uint64 to);
    // Those he has given it to; `chosen`: one of them can be taken off the list.
    void	_list(PlayerObject* player, bool chosen);

    static ConsentManager*	mSingleton;
    Database*				mDatabase;
    std::map<uint64, std::map<uint64, std::string> >	mGiven;		// by whom, to whom, and his name
};

#endif
