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

#ifndef ANH_ZONESERVER_HAMPROPERTY_H
#define ANH_ZONESERVER_HAMPROPERTY_H

#include "Common/BuffRules.h"
#include "Utils/typedefs.h"
#include <vector>

//=============================================================================

typedef std::vector<int32*>	ValueTypes;

enum ValueIndex
{
    //Current hitpoints is what you currently have after that MOB bit a bite out of you
    HamProperty_CurrentHitpoints	=	0,

    //MaxHitpoints are the Hitpoints you can have maximally with Modifiers applied (NO WOUNDS)
    HamProperty_MaxHitpoints		=	1,
    HamProperty_Encumbrance			=	2,
    HamProperty_Wounds				=	3,

    //Modified Hitpoints are the virtual maximal hitpoints you have available
    //basically its Maxhitpoints without Wounds
    HamProperty_ModifiedHitpoints	=	4,

    //Basehitpoints are the UNMODIFIED base hitpoints you have without Wounds or Buffs or loss of hitpoints
    HamProperty_BaseHitpoints		=	5
};

//=============================================================================

class HamProperty
{
    friend class PlayerObjectFactory;
    friend class ObjectController;

public:

    //please note that on load BaseHitpoints and MaxHitpoints are identical
    //only when we apply a buff will MaxHitpoints differ from BaseHitpoints
    HamProperty(int32 currentHitPoints = 500,int32 maxHitPoints = 500,int32 encumbrance = 0,int32 wounds = 0)
        : mBaseHitPoints(maxHitPoints)
        , mCurrentHitPoints(currentHitPoints)
        , mEncumbrance(encumbrance)
        , mMaxHitPoints(maxHitPoints)
        , mWounds(wounds)
    {
        int32*	v[] = { &mCurrentHitPoints,&mMaxHitPoints,&mEncumbrance,&mWounds,&mModifiedHitPoints,&mBaseHitPoints };
        mValues = ValueTypes(v,v + 6);
    }

    ~HamProperty();

    void	Init(int32 currentHitPoints,int32 maxHitPoints,int32 encumbrance,int32 wounds);

    int32	getCurrentHitPoints() {
        return mCurrentHitPoints;
    }
    void	setCurrentHitPoints(int32 hp) {
        mCurrentHitPoints = hp;
    }
    uint8	updateCurrentHitpoints(int32 hp,bool damage = false);

    // How far the last damage went below 0.
    int32	getOverkill() const {
        return mOverkill;
    }

    int32	getMaxHitPoints() {
        return mMaxHitPoints;
    }
    void	setMaxHitPoints(int32 hp) {
        mMaxHitPoints = hp;
    }

    int32	getBaseHitPoints() {
        return mBaseHitPoints;
    }
    void	setBaseHitPoints(int32 hp) {
        mBaseHitPoints = hp;
    }

    int32	getEncumbrance() {
        return mEncumbrance;
    }
    // Of the six secondary stats only.
    void	changeEncumbrance(int32 encumbrance);
    // How high it is with its wounds, but without any armour. 0 or below during a debuff.
    int32	getWithoutArmor() const {
        return mMaxHitPoints - mLacking - mWounds;
    }
    int32	getWounds() {
        return mWounds;
    }
    void	setWounds(int32 wounds) {
        mWounds = wounds;
    }
    int32	updateWounds(int32 wounds);
    // However little is left in it (common::AddWounds).
    int32	addWounds(int32 wounds);
    int32	updateBaseHitpoints(int32 hp);

    // What a buff gives or takes, when it begins and when it ends (common::ChangeMaximum).
    // Of a pool that doesn't fill up again by itself nothing is kept back afterwards.
    void	changeMaximum(const common::MaximumChange& change, bool fillsUp);
    // What clients are told: during a debuff there can be more than the maximum.
    int32	getShownWounds() const;
    int32	getOwed() const {
        return mOwed;
    }
    void	setOwed(int32 owed) {
        mOwed = owed;
    }

    int32	getModifiedHitPoints() {
        return mModifiedHitPoints;
    }
    void	calcModifiedHitPoints();

    //bool	calcModifiedWounds();

    int32	getValue(uint8 valueIndex);
    void	setValue(uint8 valueIndex, int32 propertyValue);
    void	updateValue(uint8 valueIndex, int32 propertyDelta);

    void	log();

private:

    common::PoolValues	_values() const;
    int32	_setWounds(const common::PoolValues& after);

    ValueTypes	mValues;
    int32		mBaseHitPoints;    // normally available hitpoints
    int32		mCurrentHitPoints; //current available hitpoints
    int32		mEncumbrance;
    int32		mMaxHitPoints;     // maximal available hitpoints
    int32		mModifiedHitPoints;//max hitpoints available after BF and wounds have been catered for
    int32		mWounds;
    int32		mOverkill = 0;
    // of common::PoolValues, while there are debuffs
    int32		mLacking = 0;
    int32		mTaken = 0;
    int32		mOwed = 0;
};

#endif
