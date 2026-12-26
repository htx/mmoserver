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

#ifndef ANH_ZONESERVER_HAM_H
#define ANH_ZONESERVER_HAM_H

#include "HamProperty.h"
#include "Common/ImageDesignRules.h"
#include "Common/WornArmor.h"
#include "Utils/typedefs.h"

#include <algorithm>
#include <array>
#include <functional>
#include <iterator>
#include <map>

//=============================================================================

typedef std::vector<HamProperty*>	HamBars;
typedef std::vector<int32*>			TargetStats;

//=============================================================================

class CreatureObject;

//=============================================================================

enum BarIndex
{
    HamBar_Health		=	0,
    HamBar_Strength		=	1,
    HamBar_Constitution	=	2,
    HamBar_Action		=	3,
    HamBar_Quickness	=	4,
    HamBar_Stamina		=	5,
    HamBar_Mind			=	6,
    HamBar_Focus		=	7,
    HamBar_Willpower	=	8
};

// Points of health, action and mind.
typedef std::array<int32, 3>		MainPools;
const uint8 kMainPoolBars[] = { HamBar_Health, HamBar_Action, HamBar_Mind };

//=============================================================================

class Ham
{
    friend class PlayerObjectFactory;
    friend class PersistentNpcFactory;
    friend class NonPersistentNpcFactory;
    friend class ShuttleFactory;
    friend class ObjectController;

public:

    Ham();

    Ham(CreatureObject* parent,uint32 bf = 0);

    ~Ham();

    CreatureObject*	getParent() {
        return mParent;
    }
    void			setParent(CreatureObject* parent) {
        mParent = parent;
    }

    int32			getBattleFatigue() {
        return mBattleFatigue;
    }
    void			setBattleFatigue(int32 bf);
    void			updateBattleFatigue(int32 bf, bool sendUpdate = true);

    void			updateSingleHam(int32 propertyDelta, bool damage);

    // A hit's damage, told in one message: the clients make one number of it.
    // Whatever runs out, it incapacitates or kills once.
    void			damageMainPools(const MainPools& damage);

    int32			getCurrentForce() {
        return mCurrentForce;
    }
    void			setCurrentForce(int32 amount) {
        mCurrentForce = amount;
    }
    bool			updateCurrentForce(int32 forceDelta,bool sendUpdate = true);

    int32			getMaxForce() {
        return mMaxForce;
    }
    void			setMaxForce(int32 amount) {
        mMaxForce = amount;
    }
    bool			updateMaxForce(int32 forceDelta,bool sendUpdate = true);

    uint32			getCurrentHitpointsUpdateCounter();
    void			advanceCurrentHitpointsUpdateCounter(uint32 amount = 1);

    uint32			getBaseHitpointsUpdateCounter(uint32 nextInterval = 0);
    void			advanceBaseHitpointsUpdateCounter(uint32 amount = 1);

    uint32			getMaxHitpointsUpdateCounter(uint32 nextInterval = 0);
    void			advanceMaxHitpointsUpdateCounter(uint32 amount = 1);

    uint32			getWoundsUpdateCounter(uint32 nextInterval = 0);
    void			advanceWoundsUpdateCounter(uint32 amount = 1);

    int32			getTargetStatValue(uint8 propertyIndex);
    void			setTargetStatValue(uint8 propertyIndex, int32 propertyValue);

    int32			getPropertyValue(uint8 propertyIndex,uint8 valueIndex);
    void			setPropertyValue(uint8 propertyIndex,uint8 valueIndex,int32 propertyValue);
    int32			updatePropertyValue(uint8 propertyIndex,uint8 valueIndex,int32 propertyDelta,bool damage = false,bool sendUpdate = true, bool debuff = false);
    // Wounds of damage over time, or paid by a healer: they go in however little is left in the pool.
    // Returns how many there was room for.
    int32			addWounds(uint8 barIndex, int32 wounds);
    void			performSpecialAction(float healthCost, float actionCost, float mindCost, uint8 valueIndex);
    void			updatePrimaryWounds(int32 propertyDelta);

    void			calcAllModifiedHitPoints();

    bool			regenerate(uint64 time,void*);
    uint64			getLastRegenTick() {
        return mLastRegenTick;
    }
    void			setLastRegenTick(uint64 time) {
        mLastRegenTick = time;
    }

    void			updateRegenRates();

    // The seconds until every empty main pool would have regenerated to 1 from
    // what the last hit took too much; and what the player wakes up with then.
    float			secondsToRecover();
    void			recover();

    // a player's main pool, 0 to 2: what a camp with this modifier gives it at a time
    int32			campPoints(size_t pool, float part);

    uint64			getTaskId() {
        return mTaskId;
    }
    void			setTaskId(uint64 id) {
        mTaskId = id;
    }

    /// Checks that the main pools are greater than the passed values.
    /**
     * This method checks the main pools and verifies that each is
     * currently greater than respective value that is passed in.
     *
     * @param health Value that the health pool should be greater than.
     *
     * @param action Value that the action pool should be greater than.
     *
     * @param mind Value that the mind pool should be greater than.
     *
     * @returns True if the main pools are exceed the specified values, false if not.
     */
    bool			checkMainPools(int32 health,int32 action,int32 mind);
    void			checkForRegen();

    // Buffs begin, end or move: the maxima of these bars change, and what is in them with them.
    void			changeMaxima(const std::map<uint8, common::MaximumChange>& changes, bool sendUpdate = true);
    // The armour he wears takes that much from the secondary stats (EquipManager).
    void			changeEncumbrance(const common::Encumbrance& encumbrance, bool sendUpdate = true);
    // The same for a buff that was running when the player left: health, action and mind
    // were saved with it in them.
    void			restoreMaximum(uint8 barIndex, int32 amount);
    // What is kept back of a pool when a debuff ends (common::PoolValues::owed).
    int32			getOwed(uint8 barIndex) const { return mHamBars[barIndex]->getOwed(); }
    void			setOwed(uint8 barIndex, int32 owed) { mHamBars[barIndex]->setOwed(owed); }
    void			capPools();

    // the nine stats without wounds, buffs or damage
    common::Stats	getBaseStats();
    // what a stat migration would make of them; all 0: not loaded yet
    common::Stats	getTargetStats();

    void			resetCounters();

    // fill health, action and mind up to their maximum less wounds (cloning)
    void			restoreMainPools();
    // This much of each main pool, at least 1 point (0.1: a tenth)
    void			setMainPools(float part);

    TargetStats		mTargetStats;

    HamBars			mHamBars;

    HamProperty		mHealth;
    HamProperty		mStrength;
    HamProperty		mConstitution;
    HamProperty		mAction;
    HamProperty		mQuickness;
    HamProperty		mStamina;
    HamProperty		mMind;
    HamProperty		mFocus;
    HamProperty		mWillpower;

private:

    bool			_regenHealth();
    bool			_regenAction();
    bool			_regenMind();
    bool			_regenForce();
    // of a main pool, 0 to 2: what this second brings
    int32			_regenerated(size_t pool, int32 rate);

    // Changes some bars, one after the other; what clients see of each kind goes out as one delta.
    void			_changeBars(const std::vector<uint8>& bars, const std::function<void(uint8, HamProperty*)>& change, bool sendUpdate);

    // Tells the clients of wounds, and of what is in the pool if it isn't `before` any more.
    void			_tellWounds(uint8 barIndex, int32 before, int32 wounds);

    // health, action and mind fill up by themselves
    static bool		_isMainPool(uint8 barIndex) {
        return std::find(std::begin(kMainPoolBars), std::end(kMainPoolBars), barIndex) != std::end(kMainPoolBars);
    }

    CreatureObject*	mParent;

    uint64			mLastRegenTick;
    uint64			mTaskId;

    //statmigration
    int32			mBattleFatigue;
    int32			mCurrentForce;
    int32			mMaxForce;

    int32			mHealthRegenRate;
    int32			mActionRegenRate;
    int32			mMindRegenRate;
    int32			mForceRegenRate;
    // the exact rates of health, action and mind, and what has added up of those below 1 a second
    std::array<float, 3>	mRegenRates = {};
    std::array<float, 3>	mRegenRests = {};
    std::array<float, 3>	mCampRests = {};

    int32			mTargetHealth = 0;
    int32			mTargetStrength = 0;
    int32			mTargetConstitution = 0;
    int32			mTargetAction = 0;
    int32			mTargetQuickness = 0;
    int32			mTargetStamina = 0;
    int32			mTargetMind = 0;
    int32			mTargetFocus = 0;
    int32			mTargetWillpower = 0;

    uint32			mBaseHitpointsUpdateCounter;
    uint32			mNextBaseHitpointsUpdateInterval;

    uint32			mCurrentHitpointsUpdateCounter;
    uint32			mNextCurrentHitpointsUpdateInterval;

    uint32			mMaxHitpointsUpdateCounter;
    uint32			mNextMaxHitpointsUpdateInterval;

    uint32			mWoundsUpdateCounter;
    uint32			mNextWoundsUpdateInterval;

    bool			mFirstUpdateCounterChange;
    bool			mRegenerating;
};

#endif
