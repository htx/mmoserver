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

#ifndef ANH_BUFF_H
#define ANH_BUFF_H

#include <map>
#include <string>

#include "BuffIconsEnum.h"
#include "Common/BuffRules.h"
#include "Utils/typedefs.h"

//=============================================================================

// The family of the buff that times an entertainer's mission.
const char* const kPerformanceTimer = "mission.performance";

enum class BuffEnd
{
    Time,
    Used,       // it worked as often as it could
    Replaced,   // by another of its family
    Removed,
    Death
};

// What food, doctors, entertainers... give a creature for a while, or take from it
// (CreatureObject::addBuff).
struct Buff
{
    // Which others are in its way ("food.dodge_attack", "performance.mind"), and what
    // happens when one of them is running.
    std::string				family;
    common::SameBuff		same = common::SameBuff::Stacks;
    int32					strength = 0;

    uint32					icon = 0;		// BuffIconsEnum; 0: the client shows nothing
    uint64					lasts = 0;		// ms
    uint32					uses = 0;		// how often it works (useBuff), 0: always, until its time is up
    bool					saved = true;	// kept when its creature leaves the zone
    bool					outlivesDeath = false;

    // By name: "attr_health" and the other stats change these, the names of skill mods
    // are added to the skills. All others only wait to be asked for (getBuffAmount).
    std::map<std::string, int32>	amounts;

    // A spice's: from there on `amounts` and the icon change by themselves.
    common::Downer			downer;

    // set by addBuff
    uint64					id = 0;
    uint64					ends = 0;		// ms, Clock local time
    uint64					due = 0;		// when something becomes of it next (BuffManager)
    uint64					sick = 0;		// when the downer turns the stomach next, 0: no more

    // Until when it gives what its icon says.
    uint64 iconEnds() const { return downer.lasts && icon != downer.icon ? ends - downer.lasts : ends; }
};

#endif // ANH_BUFF_H
