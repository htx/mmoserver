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

#include "HamProperty.h"




#include <algorithm>

#include "Common/BuffRules.h"
#include "Utils/logger.h"

//===============================================================

HamProperty::~HamProperty()
{
}

//===============================================================

void HamProperty::Init(int32 currentHitPoints,int32 baseHitPoints,int32 encumbrance,int32 wounds)
{

    mCurrentHitPoints = currentHitPoints;
    mMaxHitPoints = baseHitPoints;
    mBaseHitPoints = baseHitPoints;
    mEncumbrance = encumbrance;
    mWounds = wounds;
    calcModifiedHitPoints();
}

//===============================================================
//calculates the hitpoints depending on our wounds
//===============================================================

/*
bool HamProperty::calcModifiedWounds()
{
	int32 oW = mWounds;
	//make sure our wounds dont reduce us to zero ham!
	if(mWounds >= mCurrentHitPoints -1) // cant have 100% wounds
	{
		mWounds = mCurrentHitPoints -1;
	}
	else if(mWounds < 0)
	{
		mWounds = 0;
	}

	return(mWounds!= oW);

}
*/

//===============================================================
//calculates the hitpoints depending on our wounds
//===============================================================

void HamProperty::calcModifiedHitPoints()
{
    //a ham buff modifies the mMaxHitPoints in the Buff Object

    //go through all buffs and calculate the values freshly!!!!!
    /*
    ..
    */


    // a point is always left of a pool that has any
    mModifiedHitPoints = std::max(mMaxHitPoints - mEncumbrance - mWounds, std::min(mMaxHitPoints, 1));

}

//===============================================================

int32 HamProperty::getValue(uint8 valueIndex)
{
    return *mValues[valueIndex];
}


//===============================================================

void HamProperty::setValue(uint8 valueIndex, int32 propertyValue)
{
    *mValues[valueIndex] = propertyValue;
}

//===============================================================

void HamProperty::updateValue(uint8 valueIndex, int32 propertyDelta)
{
    *mValues[valueIndex] += propertyDelta;
}


//===============================================================
//make sure the update is viable - modify it otherwise
//checks the bounds
/*
uint8 HamProperty::checkUpdateCurrentHitpoints(int32 hp,bool damage)
{
//check for lower bounds

int32 mHp = mBaseHitPoints;
if()

}
*/
//===============================================================
//adds the regeneration to the hambar
//and checks the bounds
//bool return is not important for regeneration
//===============================================================


uint8 HamProperty::updateCurrentHitpoints(int32 hp,bool damage)
{
    // check for useless update
    // only process when delta != 0
    if(hp == 0
            ||(hp > 0 && mCurrentHitPoints >= mModifiedHitPoints) //dont give us more Hitpoints than possible
            ||(!damage && hp < 0 && mCurrentHitPoints <= 1))      //only incap us from damage! - never a debuff
    {
        return(0);
    }

    int32 oldHp = mCurrentHitPoints;

    mCurrentHitPoints += hp;

    if(mCurrentHitPoints >= mModifiedHitPoints)
    {
        mCurrentHitPoints = mModifiedHitPoints;
    }
    // Damage that brings the pool to exactly 0 counts too; otherwise a
    // target can be left at 0 without being incapacitated or killed.
    else if(mCurrentHitPoints <= 0)
    {
        mOverkill = -mCurrentHitPoints;
        mCurrentHitPoints = 0;

        // in case of damage we incap
        if(damage)
        {
            return(2);
        }
    }

    // if changed, update
    if(mCurrentHitPoints != oldHp)
    {
        return(1);
    }

    // no update
    return(0);
}

//===============================================================

common::PoolValues HamProperty::_values() const
{
    common::PoolValues pool = { mMaxHitPoints, mEncumbrance, mWounds, mCurrentHitPoints };
    pool.own = mBaseHitPoints;
    pool.lacking = mLacking;
    pool.taken = mTaken;
    pool.owed = mOwed;
    return pool;
}

//===============================================================

void HamProperty::changeMaximum(const common::MaximumChange& change, bool fillsUp)
{
    const common::PoolValues after = common::ChangeMaximum(_values(), change);
    mMaxHitPoints = after.maximum;
    mLacking = after.lacking;
    mTaken = after.taken;
    mOwed = fillsUp ? after.owed : 0;
    mWounds = after.wounds;
    mCurrentHitPoints = after.current;
    calcModifiedHitPoints();
}

//===============================================================

void HamProperty::changeEncumbrance(int32 encumbrance)
{
    const common::PoolValues after = common::ChangeEncumbrance(_values(), encumbrance);
    mEncumbrance = after.encumbrance;
    mCurrentHitPoints = after.current;
    calcModifiedHitPoints();
}

//===============================================================

int32 HamProperty::getShownWounds() const
{
    return _values().ShownWounds();
}

//===============================================================

int32 HamProperty::updateBaseHitpoints(int32 hp)
{
    //hp is the delta
    mBaseHitPoints += hp;
    const int32 sum = mMaxHitPoints - mLacking + hp;
    mMaxHitPoints = std::max(sum, 1);
    mLacking = mMaxHitPoints - sum;

    calcModifiedHitPoints();

    // no migration applicable to players with wounds
    // make room for ham if necessary
    if(mCurrentHitPoints != mModifiedHitPoints)
    {
        mCurrentHitPoints = mModifiedHitPoints;
        return(hp);
    }

    return(0);
}

//===============================================================
// what has become of them; 0: nothing to tell
//
int32 HamProperty::updateWounds(int32 wounds)
{
    return _setWounds(common::ChangeWounds(_values(), wounds));
}

int32 HamProperty::addWounds(int32 wounds)
{
    return _setWounds(common::AddWounds(_values(), wounds));
}

int32 HamProperty::_setWounds(const common::PoolValues& after)
{
    const int32 more = after.wounds - mWounds;
    mWounds = after.wounds;
    mCurrentHitPoints = after.current;
    calcModifiedHitPoints();
    return more;
}

//===============================================================
// debug helper
//
void HamProperty::log()
{
    DLOG(INFO) << "mCurrentHitPoints: " << mCurrentHitPoints;
    DLOG(INFO) << "mModifiedHitPoints: " << mModifiedHitPoints;
    DLOG(INFO) << "mMaxHitPoints: "<< mMaxHitPoints;
    DLOG(INFO) << "mEncumbrance: " << mEncumbrance;
    DLOG(INFO) << "mWounds: " << mWounds;
}

//===============================================================
