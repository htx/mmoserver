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

#include <vector>
#include <glm/glm.hpp>
#include "Utils/typedefs.h"

#define gForageManager	ForageManager::getSingletonPtr()

class PlayerObject;

enum forageClasses
{
    ForageClass_Scout,
    ForageClass_Medic
};

enum forageFails
{
    NOT_OUTSIDE,
    PLAYER_MOVED,
    ACTION_LOW,
    IN_COMBAT,
    AREA_EMPTY,
    ENTERED_COMBAT,
    NO_SKILL,
    ALREADY_FORAGING
};

// /forage and /medicalforage: a player searches the ground for some seconds without moving. A spot
// has only so much to give; what was found there grows again one by one (docs/SCOUT.md).
class ForageManager
{
public:
    static ForageManager*	getSingletonPtr() {
        return mSingleton;
    }

    static ForageManager*	Instance()
    {
        if (!mSingleton)
        {
            mSingleton = new ForageManager();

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

    // Once a second.
    void forageUpdate();
    void startForage(PlayerObject* player, forageClasses);

private:
    ForageManager() {}

    struct Attempt
    {
        uint64			player;
        forageClasses	forageClass;
        glm::vec3		where;
        uint64			ends;
    };
    struct Spot
    {
        glm::vec3			where;
        std::vector<uint64>	found;		// when something was found there
    };

    static void				_fail(PlayerObject* player, forageFails fail);
    // The spot he stands in, or a new one with him in its middle.
    Spot&					_spot(const glm::vec3& where);

    static ForageManager*	mSingleton;
    std::vector<Attempt>	mAttempts;
    std::vector<Spot>		mSpots;
};
