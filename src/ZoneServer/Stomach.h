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

#ifndef ANH_ZONESERVER_STOMACH_H
#define ANH_ZONESERVER_STOMACH_H

#include "Utils/typedefs.h"

class PlayerObject;

//=======================================================================
//
// What a player has eaten and drunk and not digested yet (Common/FoodRules.h).
//

class Stomach
{
public:

    explicit Stomach(PlayerObject* parent);
    ~Stomach();

    // What is in it right now, 0 to 100.
    double	getFood();
    double	getDrink();
    // The same in the whole points a client is shown, and the most there can be.
    uint32	getFoodShown();
    uint32	getDrinkShown();
    uint32	getMax() const;

    void	add(double food, double drink);
    // As it was, some seconds ago (nobody is told).
    void	restore(double food, double drink, double secondsAgo);

    // Digestion goes on by the clock, this only tells the client.
    void	startDigesting();
    void	stopDigesting();
    bool	digest(uint64 time, void*);

private:

    void	_settle();
    void	_tell();

    PlayerObject*	mParent;
    double			mFood;
    double			mDrink;
    uint64			mSettled;		// when they were that much, ms
    uint32			mFoodTold;
    uint32			mDrinkTold;
    uint64			mTaskId;
};

//=======================================================================

#endif
