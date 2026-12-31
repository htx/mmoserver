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
#include "Ham.h"

#include "ForceManager.h"
#include "CreatureObject.h"
#include "PlayerObject.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
//===========================================================================

Ham::Ham()
    : mParent(NULL)
    , mLastRegenTick(0)
    , mTaskId(0)
    , mBattleFatigue(0)
    , mCurrentForce(0)
    , mMaxForce(0)
    , mBaseHitpointsUpdateCounter(9)
    , mNextBaseHitpointsUpdateInterval(0)
    , mCurrentHitpointsUpdateCounter(0)
    , mNextCurrentHitpointsUpdateInterval(0)
    , mMaxHitpointsUpdateCounter(0)
    , mNextMaxHitpointsUpdateInterval(0)
    , mWoundsUpdateCounter(9)
    , mNextWoundsUpdateInterval(0)
    , mFirstUpdateCounterChange(false)
    , mRegenerating(false)
{
    HamProperty* p[] = {&mHealth,&mStrength,&mConstitution,&mAction,&mQuickness,&mStamina,&mMind,&mFocus,&mWillpower};
    mHamBars = HamBars(p,p + 9);

    int32* st[] = {&mTargetHealth,&mTargetStrength,&mTargetConstitution,&mTargetAction,&mTargetQuickness,&mTargetStamina,&mTargetMind,&mTargetFocus,&mTargetWillpower};
    mTargetStats = TargetStats(st,st + 9);
}

//===========================================================================

Ham::Ham(CreatureObject* parent,uint32 bf)
    : mParent(parent)
    , mLastRegenTick(0)
    , mTaskId(0)
    , mBattleFatigue(bf)
    , mCurrentForce(0)
    , mMaxForce(0)
    , mBaseHitpointsUpdateCounter(0)
    , mNextBaseHitpointsUpdateInterval(0)
    , mCurrentHitpointsUpdateCounter(0)
    , mNextCurrentHitpointsUpdateInterval(0)
    , mMaxHitpointsUpdateCounter(0)
    , mNextMaxHitpointsUpdateInterval(0)
    , mWoundsUpdateCounter(9)
    , mNextWoundsUpdateInterval(0)
    , mFirstUpdateCounterChange(false)
    , mRegenerating(false)
{
    HamProperty* p[] = {&mHealth,&mStrength,&mConstitution,&mAction,&mQuickness,&mStamina,&mMind,&mFocus,&mWillpower};
    mHamBars = HamBars(p,p + 9);

    updateRegenRates();
}

//===========================================================================

Ham::~Ham()
{
    // Whatever changed his pools while he was being taken out of the world may have started it again.
    if (mTaskId)
    {
        gWorldManager->removeCreatureHamToProcess(mTaskId);
    }
}


//===========================================================================

void Ham::_changeBars(const std::vector<uint8>& bars, const std::function<void(uint8, HamProperty*)>& change, bool sendUpdate)
{
    std::vector<uint8> maxima, currents, wounds;
    for (uint8 index : bars)
    {
        HamProperty* bar = mHamBars[index];
        const int32 maximum = bar->getMaxHitPoints(), current = bar->getCurrentHitPoints(), shown = bar->getShownWounds();
        change(index, bar);
        if (bar->getMaxHitPoints() != maximum)
        {
            maxima.push_back(index);
        }
        if (bar->getCurrentHitPoints() != current)
        {
            currents.push_back(index);
        }
        if (bar->getShownWounds() != shown)
        {
            wounds.push_back(index);
        }
    }
    if (!sendUpdate)
    {
        return;
    }
    gMessageLib->sendMaxHitpointDeltasCreo6(mParent, maxima);
    gMessageLib->sendCurrentHitpointDeltasCreo6(mParent, currents);
    gMessageLib->sendWoundUpdatesCreo3(mParent, wounds);

    // they go by constitution, stamina and willpower
    updateRegenRates();
    // who has lost his connection fills up again when he is back (addDisconnectedPlayer)
    const PlayerObject* player = dynamic_cast<PlayerObject*>(mParent);
    if (!player || player->isConnected())
    {
        checkForRegen();
    }
}

//===========================================================================

void Ham::changeMaxima(const std::map<uint8, common::MaximumChange>& changes, bool sendUpdate)
{
    std::vector<uint8> bars;
    for (const auto& change : changes)
    {
        bars.push_back(change.first);
    }
    _changeBars(bars, [&changes] (uint8 index, HamProperty* bar) { bar->changeMaximum(changes.at(index), _isMainPool(index)); }, sendUpdate);
}

//===========================================================================

void Ham::changeEncumbrance(const common::Encumbrance& encumbrance, bool sendUpdate)
{
    _changeBars({HamBar_Strength, HamBar_Constitution, HamBar_Quickness, HamBar_Stamina, HamBar_Focus, HamBar_Willpower},
        [&encumbrance] (uint8 index, HamProperty* bar) {
            bar->changeEncumbrance(index < HamBar_Action ? encumbrance.health : index < HamBar_Mind ? encumbrance.action : encumbrance.mind);
        }, sendUpdate);
}

//===========================================================================

void Ham::restoreMaximum(uint8 barIndex, int32 amount)
{
    HamProperty* bar = mHamBars[barIndex];
    const int32 current = bar->getCurrentHitPoints();
    const int32 wounds = bar->getWounds();
    common::MaximumChange change;
    change.Add(0, amount);
    bar->changeMaximum(change, false);
    // the buffs come back one by one: capPools looks when all are there
    bar->setWounds(wounds);
    bar->calcModifiedHitPoints();
    if (_isMainPool(barIndex))
    {
        bar->setCurrentHitPoints(current);
    }
}

//===========================================================================

void Ham::capPools()
{
    for (uint8 bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
    {
        mHamBars[bar]->changeMaximum(common::MaximumChange(), _isMainPool(bar));
    }
}

//===========================================================================
//adds the interval to the updatecounter AFTER the current interval has been send
//(in case more than one hambar is updated)
//===========================================================================

uint32 Ham::getCurrentHitpointsUpdateCounter()
{
    return(mCurrentHitpointsUpdateCounter);
}

//===========================================================================
//adds the interval to the updatecounter AFTER the current interval has been send
//(in case more than one hambar is updated)
//===========================================================================

uint32 Ham::getBaseHitpointsUpdateCounter(uint32 nextInterval)
{
    mNextBaseHitpointsUpdateInterval = nextInterval;
    return mBaseHitpointsUpdateCounter;
}

//===========================================================================
//advances the updatecounter with the given interval
//===========================================================================

void Ham::advanceCurrentHitpointsUpdateCounter(uint32 amount)
{
    mCurrentHitpointsUpdateCounter += amount;
}

//===========================================================================
//advances the updatecounter with the given interval
//===========================================================================

void Ham::advanceBaseHitpointsUpdateCounter(uint32 amount)
{
    mBaseHitpointsUpdateCounter += amount;
    mBaseHitpointsUpdateCounter += mNextBaseHitpointsUpdateInterval;
}

//===========================================================================

uint32 Ham::getMaxHitpointsUpdateCounter(uint32 nextInterval)
{
    mNextMaxHitpointsUpdateInterval = nextInterval;
    return mMaxHitpointsUpdateCounter;
}

//===========================================================================

void Ham::advanceMaxHitpointsUpdateCounter(uint32 amount)
{
    mMaxHitpointsUpdateCounter += amount;
    mMaxHitpointsUpdateCounter += mNextMaxHitpointsUpdateInterval;
}

//===========================================================================

uint32 Ham::getWoundsUpdateCounter(uint32 nextInterval)
{
    mNextWoundsUpdateInterval = nextInterval;
    return mWoundsUpdateCounter;
}

//===========================================================================

void Ham::advanceWoundsUpdateCounter(uint32 amount)
{
    mWoundsUpdateCounter += amount;
    mWoundsUpdateCounter += mNextWoundsUpdateInterval;
}

//===========================================================================

void Ham::updateBattleFatigue(int32 bf, bool sendUpdate)
{

    if(bf > 0 && mBattleFatigue == 1000)
    {
        return;
    }
    if(bf < 0 && mBattleFatigue == 0)
    {
        return;
    }

    mBattleFatigue += bf;

    if(mBattleFatigue > 1000)
    {
        mBattleFatigue = 1000;
    }
    else if(mBattleFatigue < 0)
    {
        mBattleFatigue = 0;
    }

    if(sendUpdate)
        gMessageLib->sendBFUpdateCreo3(mParent);
}

//===========================================================================
// do we need this anyway ?

void Ham::setBattleFatigue(int32 bf)
{
    mBattleFatigue = bf;

    if(mBattleFatigue > 1000)
    {
        mBattleFatigue = 1000;
    }
    else if(mBattleFatigue < 0)
    {
        mBattleFatigue = 0;
    }
}

//===========================================================================

void Ham::calcAllModifiedHitPoints()
{

    for(uint32 i =0; i<9; i++)
    {
        setPropertyValue(static_cast<uint8>(i),HamProperty_BaseHitpoints,getPropertyValue(static_cast<uint8>(i),HamProperty_MaxHitpoints));
    }

    mHealth.calcModifiedHitPoints();
    mStrength.calcModifiedHitPoints();
    mConstitution.calcModifiedHitPoints();
    mAction.calcModifiedHitPoints();
    mQuickness.calcModifiedHitPoints();
    mStamina.calcModifiedHitPoints();
    mMind.calcModifiedHitPoints();
    mFocus.calcModifiedHitPoints();
    mWillpower.calcModifiedHitPoints();
}

//===========================================================================
//
// returns the targets for a given Hambar
//

int32 Ham::getTargetStatValue(uint8 propertyIndex)
{
    return(*mTargetStats[propertyIndex]);
}

//===========================================================================

int32 Ham::getPropertyValue(uint8 propertyIndex,uint8 valueIndex)
{
    return(mHamBars[propertyIndex]->getValue(valueIndex));
}

//===========================================================================
//
// the stats a stat migration goes by, in BarIndex's order
//

common::Stats Ham::getBaseStats()
{
    common::Stats stats;

    for(uint32 i = 0; i<9; i++)
    {
        stats[i] = mHamBars[i]->getValue(HamProperty_BaseHitpoints);
    }

    return stats;
}

//===========================================================================

common::Stats Ham::getTargetStats()
{
    common::Stats stats;

    for(uint32 i = 0; i<9; i++)
    {
        stats[i] = *mTargetStats[i];
    }

    return stats;
}

//===========================================================================
//
// sets the target stats for a given Hambar
//

void Ham::setTargetStatValue(uint8 propertyIndex,int32 propertyValue)
{
    *mTargetStats[propertyIndex] = propertyValue;
}

//===========================================================================

void Ham::setPropertyValue(uint8 propertyIndex,uint8 valueIndex, int32 propertyValue)
{
    mHamBars[propertyIndex]->setValue(valueIndex,propertyValue);
}

//===========================================================================
//
// Updates wounds on the primary stats only, like when cloning.
//

void Ham::updatePrimaryWounds(int32 propertyDelta)
{
    for (uint8 barIndex = HamBar_Health; barIndex <= HamBar_Willpower; barIndex += 3)
    {
        if (mHamBars[barIndex]->updateWounds(propertyDelta))
        {
            gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent, barIndex);
        }
    }
}
//===========================================================================
//
// gets called to perform a special action
// @param1 health cost of the action
// @param2 action cost of the action
// @param3 mind cost of the action
// @link: http://wiki.swganh.org/index.php/Stats_(Game_Mechanics
// @formula: Cost = Base * ( 1 - ( currentStat / maxStat + 1400 ) )
void Ham::performSpecialAction(float healthCost, float actionCost, float mindCost, uint8 valueIndex)
{
    float modifiedHCost = healthCost * (1.0f - ((float)mStrength.getCurrentHitPoints() / ((float)mStrength.getMaxHitPoints()+1400.0f)));
    float modifiedACost = actionCost * (1.0f - ((float)mQuickness.getCurrentHitPoints() / ((float)mQuickness.getMaxHitPoints()+1400.0f)));
    float modifiedMCost = mindCost * (1.0f - ((float)mFocus.getCurrentHitPoints() / ((float)mFocus.getMaxHitPoints() + 1400.0f)));

    updatePropertyValue(HamBar_Health, valueIndex, (int)-modifiedHCost, false, true, false);
    updatePropertyValue(HamBar_Action, valueIndex, (int)-modifiedACost, false, true, false);
    updatePropertyValue(HamBar_Mind, valueIndex, (int)-modifiedMCost, false, true, false);
}
//===========================================================================
//
// gets called in order to modify a hambar
//

int32 Ham::updatePropertyValue(uint8 barIndex,uint8 valueIndex,int32 propertyDelta,bool damage,bool sendUpdate, bool debuff)
{
    int32 mod = propertyDelta;
    if(propertyDelta == 0)
    {
        return 0;
    }

    switch(valueIndex)
    {
    case HamProperty_CurrentHitpoints:
    {
        if(sendUpdate)
        {
            switch(mHamBars[barIndex]->updateCurrentHitpoints(propertyDelta,damage))
            {
                // update went through
            case 1:
            {
                gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,barIndex);
            }
            break;

            // incap
            case 2:
            {
                gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,barIndex);

                if(mParent)
                {
                    mParent->incap();
                }
            }
            break;

            default:
                break;
            }
        }
    }
    break;

    case HamProperty_Wounds:
    {
        // Wounds should *never* force us to have negative hitpoints
        // so always check against current hitpoints - not the theoretic max
        //if(propertyDelta > 0)
        //{

        //are the wounds properly applied?
        //if yes modify current hitpoints accordingly

        int32 oV = mHamBars[barIndex]->getCurrentHitPoints();//make sure we can check whether the object changed

        mod = mHamBars[barIndex]->updateWounds(propertyDelta);//check our delta and get the modified (checked and applied) value

        // Health, action and mind fill up again by themselves, the other six are
        // as high as their wounds let them be.
        if (mod < 0 && !_isMainPool(barIndex))
        {
            mHamBars[barIndex]->updateCurrentHitpoints(-mod);
        }

        if (sendUpdate)
        {
            _tellWounds(barIndex, oV, mod);
        }
        /*}

        //remove
        else
        {
        	// also need to check for lower limit
        	if(mHamBars[barIndex]->getWounds())
        	{
        		mHamBars[barIndex]->updateWounds(propertyDelta);
        		if(sendUpdate)
        			gMessageLib->sendWoundUpdateCreo3(mParent, barIndex);
        	}
        }  */
    }
    break;

    case HamProperty_BaseHitpoints:
    {
        if(mHamBars[barIndex]->updateBaseHitpoints(propertyDelta) && sendUpdate)
        {
            gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent, barIndex);
        }

        if(sendUpdate)
        {
            gMessageLib->sendMaxHitpointDeltasCreo6_Single(mParent, barIndex);
            gMessageLib->sendBaseHitpointDeltasCreo1_Single(mParent, barIndex);
        }
    }
    break;

    default:
    {} break;
    }

    updateRegenRates();
    checkForRegen();
    return mod;
}

//===========================================================================

void Ham::_tellWounds(uint8 barIndex, int32 before, int32 wounds)
{
    if (before != mHamBars[barIndex]->getCurrentHitPoints())
    {
        gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent, barIndex);
    }
    if (wounds)
    {
        gMessageLib->sendWoundUpdateCreo3(mParent, barIndex);
    }
    if (wounds > 0 && mParent->getType() == ObjType_Player)
    {
        gMessageLib->sendCombatSpam(mParent, mParent, wounds, "cbt_spam", "wounded");
    }
}

int32 Ham::addWounds(uint8 barIndex, int32 wounds)
{
    if (wounds <= 0)
    {
        return 0;
    }
    const int32 before = mHamBars[barIndex]->getCurrentHitPoints();
    const int32 added = mHamBars[barIndex]->addWounds(wounds);
    _tellWounds(barIndex, before, added);
    updateRegenRates();
    checkForRegen();
    return added;
}

//===========================================================================
//
// gets called in order to modify the special H-bar used by vehicles and some static objects.
//

void Ham::updateSingleHam(int32 propertyDelta, bool damage)
{
    if(propertyDelta == 0)
    {
        return;
    }

    switch(mHamBars[HamBar_Health]->updateCurrentHitpoints(propertyDelta,damage))
    {
        // update went through
    case 1:
    {
        // gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,barIndex);
        gMessageLib->sendSingleBarUpdate(mParent);
    }
    break;

    // incap
    case 2:
    {
        // gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,barIndex);
        gMessageLib->sendSingleBarUpdate(mParent);

        if(mParent)
        {
            // Npc's don't incap, they die.
            mParent->incap();	// Handles the incap-die selection depending of object type.
            // mParent->die();
        }
    }
    break;

    default:
    {
    }
    break;
    }

    // Don't know if these types of objects can regenerate...?

    // Lairs generate, but we are not there yet...

    // updateRegenRates();
    // checkForRegen();
}

//===========================================================================

void Ham::damageMainPools(const MainPools& damage)
{
    std::vector<uint8> changed;
    bool incap = false;
    const bool up = ForceManager::staysUp(mParent);
    for (size_t i = 0; i < damage.size(); ++i)
    {
        if (damage[i] <= 0)
        {
            continue;
        }
        // Avoid Incapacitation: a point is left, whatever happens.
        const int32 left = mHamBars[kMainPoolBars[i]]->getCurrentHitPoints();
        const int32 takes = up ? std::min(damage[i], std::max(left - 1, 0)) : damage[i];
        const uint8 result = takes > 0 ? mHamBars[kMainPoolBars[i]]->updateCurrentHitpoints(-takes, true) : 0;
        if (result)
        {
            changed.push_back(kMainPoolBars[i]);
        }
        incap = incap || result == 2;
    }
    if (changed.empty())
    {
        return;
    }
    gMessageLib->sendCurrentHitpointDeltasCreo6(mParent, changed);
    if (incap && mParent)
    {
        mParent->incap();
    }
    updateRegenRates();
    checkForRegen();
}



//===========================================================================

bool Ham::regenerate(uint64 time,void*)
{
    bool healthRegened	= true;
    bool actionRegened	= true;
    bool mindRegened	= true;
    bool forceRegened	= true;

    if(mHealth.getCurrentHitPoints() < mHealth.getModifiedHitPoints())
    {
        healthRegened = _regenHealth();
        gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,HamBar_Health);
    }

    if(mAction.getCurrentHitPoints() < mAction.getModifiedHitPoints())
    {

        //returns true if regeneration complete
        actionRegened = _regenAction();

        gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,HamBar_Action);
    }

    if(mMind.getCurrentHitPoints() < mMind.getModifiedHitPoints())
    {
        mindRegened = _regenMind();
        gMessageLib->sendCurrentHitpointDeltasCreo6_Single(mParent,HamBar_Mind);
    }

    if(mCurrentForce < mMaxForce)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(mParent);
        const int32 more = player ? gForceManager->regained(player) : 0;
        mCurrentForce = std::min(mCurrentForce + more, mMaxForce);
        forceRegened = mCurrentForce >= mMaxForce;
        if(more)
        {
            gMessageLib->sendUpdateCurrentForce(player);
        }
    }

    if(!healthRegened || !actionRegened || !mindRegened || !forceRegened)
    {
        return(true);
    }
    else
    {
        mTaskId = 0;
        return(false);
    }
}

//===========================================================================

int32 Ham::_regenerated(size_t pool, int32 rate)
{
    return rate >= 1 ? rate : common::RegeneratedPoints(mRegenRates[pool], mRegenRests[pool]);
}

//===========================================================================
//
// checks whether the hambar is completely regenerated
// returns true in case the regeneration is complete
//

bool Ham::_regenHealth()
{
    mHealth.updateCurrentHitpoints(_regenerated(0, mHealthRegenRate));

    if(mHealth.getCurrentHitPoints() >= mHealth.getModifiedHitPoints())
    {
        mHealth.setCurrentHitPoints(mHealth.getModifiedHitPoints());

        return(true);
    }
    return(false);
}

//===========================================================================
//
// checks whether the hambar is completely regenerated
// returns true in case the regeneration is complete
//

bool Ham::_regenAction()
{
    mAction.updateCurrentHitpoints(_regenerated(1, mActionRegenRate));

    if(mAction.getCurrentHitPoints() >= mAction.getModifiedHitPoints())
    {
        mAction.setCurrentHitPoints(mAction.getModifiedHitPoints());

        return(true);
    }
    return(false);
}

//===========================================================================
//
// checks whether the hambar is ompletely regenerated
// returns true in case the regeneration is complete
//

bool Ham::_regenMind()
{
    mMind.updateCurrentHitpoints(_regenerated(2, mMindRegenRate));

    if(mMind.getCurrentHitPoints() >= mMind.getModifiedHitPoints())
    {
        mMind.setCurrentHitPoints(mMind.getModifiedHitPoints());

        return(true);
    }
    return(false);
}

//===========================================================================
//
// FIXME
//

void Ham::updateRegenRates()
{
    float regenModifier = 1.0f;

    switch(mParent->states.getPosture())
    {
    case CreaturePosture_Crouched:
        regenModifier = 1.25f;
        break;
    case CreaturePosture_Sitting:
        regenModifier = 1.75f;
        break;
    case CreaturePosture_Incapacitated:
    case CreaturePosture_Dead:
        regenModifier = 0.0f;
        break;
    case CreaturePosture_KnockedDown:
        regenModifier = 0.75f;
        break;
    }

    mRegenRates = {{ (mConstitution.getCurrentHitPoints() / gWorldConfig->mHealthRegenDivider) * regenModifier,
        (mStamina.getCurrentHitPoints() / gWorldConfig->mActionRegenDivider) * regenModifier,
        (mWillpower.getCurrentHitPoints() / gWorldConfig->mMindRegenDivider) * regenModifier }};
    mHealthRegenRate	= (int32)mRegenRates[0];
    mActionRegenRate	= (int32)mRegenRates[1];
    mMindRegenRate		= (int32)mRegenRates[2];

    // Test for creatures
    if (this->getParent())
    {
        if (this->getParent()->getType() == ObjType_Creature)
        {
            mHealthRegenRate = (mHealthRegenRate/10) + 1;
            mActionRegenRate = (mActionRegenRate/10) + 1;
            mMindRegenRate = (mMindRegenRate/10) + 1;
        }
    }
}

//===========================================================================

float Ham::secondsToRecover()
{
    struct { HamProperty& pool; HamProperty& stat; float divider; } pools[] = {
        { mHealth, mConstitution, gWorldConfig->mHealthRegenDivider },
        { mAction, mStamina, gWorldConfig->mActionRegenDivider },
        { mMind, mWillpower, gWorldConfig->mMindRegenDivider },
    };
    float seconds = 0;
    for (auto& each : pools)
    {
        if (each.pool.getCurrentHitPoints() <= 0)
        {
            const float rate = std::max(each.stat.getCurrentHitPoints(), 1) / each.divider;
            seconds = std::max(seconds, (each.pool.getOverkill() + 1) / rate);
        }
    }
    return seconds;
}

void Ham::recover()
{
    std::vector<uint8> changed;
    for (uint8 bar : kMainPoolBars)
    {
        if (mHamBars[bar]->getCurrentHitPoints() <= 0)
        {
            mHamBars[bar]->setCurrentHitPoints(1);
            changed.push_back(bar);
        }
    }
    if (!changed.empty())
    {
        gMessageLib->sendCurrentHitpointDeltasCreo6(mParent, changed);
    }
}

//===========================================================================

bool Ham::checkMainPools(int32 health,int32 action,int32 mind)
{
    if(mHealth.getCurrentHitPoints() <= health || mAction.getCurrentHitPoints() <= action || mMind.getCurrentHitPoints() <= mind)
        return(false);

    return(true);
}

//===========================================================================

void Ham::checkForRegen()
{
    if(!mTaskId
            &&(mHealth.getCurrentHitPoints()	< mHealth.getModifiedHitPoints()
               || mAction.getCurrentHitPoints()	< mAction.getModifiedHitPoints()
               || mMind.getCurrentHitPoints()		< mMind.getModifiedHitPoints()
               || mCurrentForce					< mMaxForce)
            && (!mParent->isIncapacitated() || mParent->feigns()) && !mParent->isDead())
    {
        mTaskId = gWorldManager->addCreatureHamToProccess(this);
    }
}

//===========================================================================

void Ham::restoreMainPools()
{
    HamProperty* pools[] = { &mHealth, &mAction, &mMind };
    for (HamProperty* pool : pools)
    {
        pool->calcModifiedHitPoints();
        pool->setCurrentHitPoints(pool->getModifiedHitPoints());
    }
}

//===========================================================================

void Ham::setMainPools(float part)
{
    HamProperty* pools[] = { &mHealth, &mAction, &mMind };
    for (HamProperty* pool : pools)
    {
        pool->calcModifiedHitPoints();
        pool->setCurrentHitPoints(std::max(1, static_cast<int32>(pool->getModifiedHitPoints() * part)));
    }
}

//===========================================================================

void Ham::resetCounters()
{
    mBaseHitpointsUpdateCounter			= 0;
    mNextBaseHitpointsUpdateInterval	= 0;
    mCurrentHitpointsUpdateCounter		= 0;
    mNextCurrentHitpointsUpdateInterval	= 0;
    mMaxHitpointsUpdateCounter			= 0;
    mNextMaxHitpointsUpdateInterval		= 0;
    mWoundsUpdateCounter				= 0;
    mNextWoundsUpdateInterval			= 0;
    mRegenerating						= false;
    mLastRegenTick						= 0;
    mFirstUpdateCounterChange			= false;
}

//===========================================================================

bool Ham::updateCurrentForce(int32 forceDelta,bool sendUpdate)
{
    int32 newForce = mCurrentForce + forceDelta;

    if(newForce < 0)
    {
        return(false);
    }
    else if(newForce >= mMaxForce)
    {
        mCurrentForce = mMaxForce;
    }
    else
    {
        mCurrentForce = newForce;
    }

    if(sendUpdate)
    {
        if(PlayerObject* player = dynamic_cast<PlayerObject*>(mParent))
        {
            gMessageLib->sendUpdateCurrentForce(player);
        }
    }

    checkForRegen();

    return(true);
}

//===========================================================================

bool Ham::updateMaxForce(int32 forceDelta,bool sendUpdate)
{
    int32 newForce = mMaxForce + forceDelta;

    if(newForce < 1)
    {
        return(false);
    }

    if(newForce < mCurrentForce)
    {
        updateCurrentForce(newForce);
    }

    mMaxForce = newForce;

    if(sendUpdate)
    {
        if(PlayerObject* player = dynamic_cast<PlayerObject*>(mParent))
        {
            gMessageLib->sendUpdateMaxForce(player);
        }
    }

    return(true);
}

//===========================================================================



int32 Ham::campPoints(size_t pool, float part)
{
    return common::CampPoints(mRegenRates[pool], part, mCampRests[pool]);
}
