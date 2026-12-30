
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

#pragma once

#include "AreaTrack.h"
#include "AttackableCreature.h"
#include "HiddenPlayers.h"
#include "Utils/typedefs.h"

#include "WildGoods.h"

#include "Common/ScoutRules.h"

#include <functional>
#include <map>
#include <memory>
#include <string>
#include <vector>

#define gScoutManager ScoutManager::getSingletonPtr()

class DroidObject;
class Database;
class Message;
class MessageDispatch;
class PlayerObject;
class ObjectControllerCommandMap;

#define gScoutManager	ScoutManager::getSingletonPtr()

enum HarvestSelection
{
    HARVEST_ANY = 0,
    HARVEST_MEAT,
    HARVEST_HIDE,
    HARVEST_BONE
};


class CampRegion;
class Scout;

class ScoutManager
{
public:
    static ScoutManager*	getSingletonPtr() {
        return mSingleton;
    }

    static ScoutManager*	Instance()
    {
        if (!mSingleton)
        {
            mSingleton = new ScoutManager();

        }
        return mSingleton;
    }

    static inline void deleteManager(void)
    {
        if (mSingleton)
        {
            delete mSingleton;
            mSingleton = 0;
        }
    }

    // Without migration 203 there are no rules, and what needs them does nothing.
    const common::ScoutSettings&	rules() const { return mRules; }
    bool			hasRules() const { return !mRules.empty(); }
    HiddenPlayers&	hidden() { return mHidden; }
    AreaTrack&		areaTrack() { return mAreaTrack; }
    WildGoods&		wildGoods() { return mWildGoods; }
    // Neither a person nor a machine.
    static bool		isAnimal(AttackableCreature* creature);
    // As its client's text says it: "a flesh eating chuba".
    std::string		nameOf(CreatureObject* creature) const;
    // NULL: it is no trap (or migration 205 is missing).
    const common::TrapType*	trapType(uint32 itemType) const;
    // Once a second.
    void			process();
    // The first one that will do of what the player carries, also in a bag, and doesn't offer in a trade.
    Scout*			findItem(PlayerObject* player, const std::function<bool(const Scout*)>& willDo) const;

    // Camps (docs/SCOUT.md). createCamp tells the player why he can't; it says nothing about the kit.
    CampRegion*		campOf(uint64 playerId) const;		// one he hasn't abandoned, or NULL
    CampRegion*		campById(uint64 regionId) const;	// NULL: it is gone
    void			healedInCamp(PlayerObject* patient, int32 points);
    // The client's text (camp.stf) that says why he can't have one here, or NULL.
    const char*		whyNoCamp(PlayerObject* player, uint32 typeId) const;
    // Whether he is good enough for this kind of camp.
    bool			mayCamp(PlayerObject* player, uint32 typeId) const;
    bool createCamp(uint32 typeId,uint64 parentId, const glm::vec3& position, const BString& customName, PlayerObject* player);

    // The end of a search: what he has found, if anything (then true).
    bool forage(PlayerObject* player);
    // One unit of some edible plant that grows on the planet now; false if he has no room.
    bool giveFlora(PlayerObject* player);
    // So much of the planet's present resource of this type ("milk_wild_naboo"); false if there is none, or he has no room.
    bool give(PlayerObject* player, const std::string& typeKey, int amount);

    //harvesting
    // Whether he has had his share; without migration 207 there is one for all.
    bool isHarvestedFor(const AttackableCreature* creature, uint64 playerId) const;
    // `droid`: his does it for him, with so much more of it (0.25: a quarter), and into its storage.
    void handleHarvestCorpse(PlayerObject* player, CreatureObject* target, HarvestSelection harvest, DroidObject* droid = NULL, double droidBonus = 0.0);

protected:
    ScoutManager();
    ~ScoutManager(void);

private:
    static ScoutManager*	mSingleton;

    common::ScoutSettings	mRules;
    std::map<uint32, common::TrapType>	mTraps;	// by the item's type
    std::map<std::string, std::string>	mNames;	// of creatures whose key isn't their name
    struct CampType
    {
        int32	camping;			// the camping skill mod it needs
        double	maxExperience;
    };
    std::map<uint32, CampType>				mCampTypes;	// by the kit's type
    std::vector<std::shared_ptr<CampRegion>>	mCamps;
    uint32					mTicks = 0;
    std::map<uint64, HarvestSelection>	mLastHarvest;	// by the player's id
    HiddenPlayers			mHidden;
    AreaTrack				mAreaTrack;
    WildGoods				mWildGoods;

};
