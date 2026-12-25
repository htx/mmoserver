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

#ifndef ANH_ZONESERVER_SLICING_MANAGER_H
#define ANH_ZONESERVER_SLICING_MANAGER_H

#include "Object.h"
#include "UICallback.h"
#include "Common/SlicingRules.h"
#include "DatabaseManager/Database.h"
#include "Utils/typedefs.h"

#include <map>
#include <string>
#include <vector>

class Item;
class PlayerObject;
class TangibleObject;

#define gSlicingManager SlicingManager::Instance()

// How many percent more the next missions pay, for the buffs (CreatureObject::getBuffAmount).
const char* const kSlicedPay = "slicing_pay";

//=============================================================================
//
// Slicing (docs/SLICING.md): "Slice" in the menu of a weapon, a piece of armor, a locked
// container or a mission terminal, two windows in which a smuggler cuts two wires, and what comes out
// of it. What he has begun is known by numbers only and looked at again with every answer:
// skill, thing, tools. What changes is done by one function in the database (sf_Slice...) and
// then in the zone, which waits for it: nobody can do anything else with the thing meanwhile.

class SlicingManager : public UICallback
{
public:
    static SlicingManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    // the client's own menu with "Slice" at its end; NULL leaves it to the client
    RadialMenuPtr	menuFor(PlayerObject* player, TangibleObject* thing) const;
    void			menuChosen(PlayerObject* player, TangibleObject* thing, uint32 entry);
    // he has left: what he has begun counts for nothing
    void			forget(PlayerObject* player);

    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

private:
    explicit SlicingManager(Database* database);

    // what a smuggler is at
    struct Job
    {
        common::SliceKind	kind;
        uint64				thing;
        common::SliceWire	right;		// the wire to cut first
        bool				cut;		// it is cut: the second window
        std::string			prompt;		// what the window says
        uint32				window;		// the one an answer is expected from
        uint64				holdsUntil;	// a terminal, ms, Clock local time: others can slice it then
    };

    // empty, or why he can't slice it now
    struct Refusal
    {
        std::string			text;		// file:key
        int32				number;
    };

    struct Result
    {
        uint32				skill;
        std::string			what;
        common::SliceRange	range;
    };

    typedef std::vector<std::pair<std::string, std::string> >	Attributes;

    bool			_kindOf(TangibleObject* thing, common::SliceKind& kind) const;
    bool			_hasWithHim(PlayerObject* player, Item* item) const;
    Refusal			_whyNot(PlayerObject* player, common::SliceKind kind, TangibleObject* thing) const;
    Refusal			_whyNotItem(PlayerObject* player, common::SliceKind kind, Item* item) const;
    Refusal			_whyNotTerminal(PlayerObject* player, TangibleObject* terminal) const;
    // the one of that type with the fewest uses, or NULL
    Item*			_findTool(PlayerObject* player, uint32 type) const;
    static int32	_usesOf(Item* tool);

    void			_openWindow(PlayerObject* player, Job job);
    void			_firstWindow(PlayerObject* player, Job job, TangibleObject* thing, int32 row);
    void			_secondWindow(PlayerObject* player, Job job, TangibleObject* thing, int32 row);
    void			_improve(PlayerObject* player, const Job& job, Item* item);
    void			_improveArmor(PlayerObject* player, const Job& job, Item* item);
    // what: as in slicing_results
    int32			_rollPercent(PlayerObject* player, const std::string& what) const;
    void			_openCrate(PlayerObject* player, Item* crate);
    std::string		_rollContents() const;
    // the last cut at a mission terminal
    void			_endAtTerminal(PlayerObject* player, bool right);
    // the last cut, right or wrong; whether it was carried out
    bool			_end(PlayerObject* player, const Job& job, Item* item, const std::string& outcome, int32 percent, Attributes changes);

    // the database hasn't done it: he is told
    void			_refused(PlayerObject* player, common::SliceKind kind, Item* item, int64 answer);
    // whether the database would let him cut, whichever wire it is; if not, he has been told
    bool			_mayCut(PlayerObject* player, common::SliceKind kind, Item* item, Item* knife);
    static uint32	_kitFor(common::SliceKind kind);	// its type; 0: it needs none
    // takes one use of a tool; false: it couldn't be done, and he has been told
    bool			_use(PlayerObject* player, Item* tool);
    // the same for a cut, which he is told of
    bool			_useKnife(PlayerObject* player, Item* knife);
    // a tool the database has taken a use of
    void			_used(PlayerObject* player, Item* tool, int32 left);
    int64			_ask(const std::string& function, PlayerObject* player, Item* item, const DatabaseParams& more);
    int64			_setting(const std::string& name, int64 otherwise) const;
    void			_reward(PlayerObject* player, const std::string& setting, int64 otherwise) const;

    static SlicingManager*			mSingleton;
    Database*						mDatabase;
    std::map<std::string, int64>	mSettings;	// slicing_settings
    std::vector<Result>				mResults;	// slicing_results
    std::vector<std::string>		mCratePools;	// slicing_crate_pools: what is in a locked container
    std::vector<uint32>				mCrateWeights;
    std::map<uint64, Job>			mJobs;		// by player
    common::TerminalHolds			mHolds;		// since when somebody has kept others from a terminal
};

#endif
