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

#ifndef ANH_ZONESERVER_SMUGGLERMANAGER_H
#define ANH_ZONESERVER_SMUGGLERMANAGER_H

#include <map>
#include <string>

#include <glm/glm.hpp>

#include "UICallback.h"
#include "Common/SmugglerRules.h"
#include "Utils/typedefs.h"

#define gSmugglerManager SmugglerManager::getSingletonPtr()

class AttackableCreature;
class Database;
class ObjectControllerCmdProperties;
class PlayerObject;

// What smugglers learn besides slicing and spice (docs/SMUGGLER.md): feigning death, dealing with the recruiters of both sides, and getting
// through the searches of the troops in the towns, which are here as well.
class SmugglerManager : public UICallback
{
public:
    static void				Init(Database* database);
    static SmugglerManager*	getSingletonPtr() { return mSingleton; }

    // --- feigning death
    // False if he can't; he knows why.
    bool	feign(PlayerObject* player, const ObjectControllerCmdProperties* command);
    // Somebody has just hit him. If he has waited for it he takes more of it, and lies there.
    void	wasHit(PlayerObject* player, int32 damage);
    // He wants to stand. False: not yet.
    bool	getUp(PlayerObject* player);
    // He has moved from where he lies: whoever does that lies no longer.
    void	moved(PlayerObject* player);

    // --- recruiters
    bool	sells(PlayerObject* player) const;
    bool	buys(PlayerObject* player) const;
    // Tells the recruiter of `side` what he knows of the other one. The credits he gets, 0: nothing; below 0: he has nothing to tell.
    int32	sellSecrets(PlayerObject* player, const std::string& side);
    // Whether the recruiter takes something from him at all.
    bool	mayDonate(PlayerObject* player, const std::string& side) const;
    bool	donate(PlayerObject* player, const std::string& side, bool large);
    // Percent less for what the recruiters have.
    int32	perkDiscount(PlayerObject* player) const;

    // --- searches
    // He is gone from the zone.
    void	leaves(uint64 playerId);

    void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = NULL) override;

private:
    enum Stage { Stage_Searching, Stage_Warned, Stage_Fined };
    struct Search
    {
        uint64		by = 0;
        std::string	side;		// whose troops, "imperial" or "rebel"
        Stage		stage = Stage_Searching;
        uint64		until = 0;	// ms, Clock local time
        glm::vec3	place;		// where he has to stay
        bool		evaded = false;
        int32		fine = 0;
        int32		spice = 0;
        int32		sliced = 0;
        int32		goods = 0;	// the other side's
    };

    explicit SmugglerManager(Database* database);

    bool	_process(uint64 callTime, void* ref);
    void	_lookFor(PlayerObject* player, uint64 now);
    void	_begin(PlayerObject* player, AttackableCreature* trooper, uint64 now);
    // False: it is over.
    bool	_go(PlayerObject* player, Search& search, uint64 now);
    bool	_found(PlayerObject* player, Search& search, uint64 now);
    void	_contraband(PlayerObject* player, Search& search) const;
    void	_punish(PlayerObject* player, const Search& search);
    void	_refuses(PlayerObject* player, const Search& search);
    bool	_pay(PlayerObject* player, int32 credits);
    double	_evade(PlayerObject* player) const;
    // The trooper says to him `imperial_presence/contraband_search:key_imperial`, or _rebel.
    void	_says(const Search& search, PlayerObject* player, const char* key) const;
    void	_tells(const Search& search, PlayerObject* player, const char* key) const;

    static SmugglerManager*	mSingleton;
    Database*				mDatabase;
    common::SmugglerSettings	mRules;
    std::map<uint64, Search>	mSearches;
    std::map<uint64, uint64>	mSearchedNext;		// not before
    std::map<uint64, std::pair<uint64, glm::vec3> >	mLies;	// who feigns death: when he may get up, and where he lies
    uint64	mLooks = 0;
};

#endif
