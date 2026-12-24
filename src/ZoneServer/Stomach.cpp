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

#include "Stomach.h"

#include <algorithm>

#include "PlayerObject.h"
#include "WorldManager.h"
#include "Common/FoodRules.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"

//=======================================================================

Stomach::Stomach(PlayerObject* parent)
    : mParent(parent)
    , mFood(0)
    , mDrink(0)
    , mSettled(Anh_Utils::Clock::getSingleton()->getLocalTime())
    , mFoodTold(0)
    , mDrinkTold(0)
    , mTaskId(0)
{
}

//=======================================================================

Stomach::~Stomach()
{
    stopDigesting();
}

//=======================================================================

double Stomach::getFood()
{
    _settle();
    return mFood;
}

double Stomach::getDrink()
{
    _settle();
    return mDrink;
}

uint32 Stomach::getFoodShown()
{
    return common::ShownFilling(getFood());
}

uint32 Stomach::getDrinkShown()
{
    return common::ShownFilling(getDrink());
}

uint32 Stomach::getMax() const
{
    return static_cast<uint32>(common::kStomachSize);
}

//=======================================================================

void Stomach::add(double food, double drink)
{
    _settle();
    mFood = std::min(std::max(mFood + food, 0.0), common::kStomachSize);
    mDrink = std::min(std::max(mDrink + drink, 0.0), common::kStomachSize);
    _tell();
}

//=======================================================================

void Stomach::restore(double food, double drink, double secondsAgo)
{
    mFood = common::Digested(std::min(food, common::kStomachSize), secondsAgo);
    mDrink = common::Digested(std::min(drink, common::kStomachSize), secondsAgo);
    mSettled = Anh_Utils::Clock::getSingleton()->getLocalTime();
    mFoodTold = common::ShownFilling(mFood);
    mDrinkTold = common::ShownFilling(mDrink);
}

//=======================================================================

void Stomach::_settle()
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    const double seconds = (now - mSettled) / 1000.0;
    mFood = common::Digested(mFood, seconds);
    mDrink = common::Digested(mDrink, seconds);
    mSettled = now;
}

//=======================================================================

void Stomach::_tell()
{
    if(!mParent->isConnected())
    {
        return;
    }
    if(getFoodShown() != mFoodTold)
    {
        mFoodTold = getFoodShown();
        gMessageLib->sendFoodUpdate(mParent);
    }
    if(getDrinkShown() != mDrinkTold)
    {
        mDrinkTold = getDrinkShown();
        gMessageLib->sendDrinkUpdate(mParent);
    }
}

//=======================================================================

bool Stomach::digest(uint64 time, void*)
{
    _tell();
    return true;
}

//=======================================================================

void Stomach::startDigesting()
{
    if(!mTaskId)
    {
        mTaskId = gWorldManager->addStomachToProcess(this);
    }
}

//=======================================================================

void Stomach::stopDigesting()
{
    if(mTaskId)
    {
        gWorldManager->removeStomachToProcess(mTaskId);
        mTaskId = 0;
    }
}
