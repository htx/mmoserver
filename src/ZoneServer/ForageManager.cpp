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

#include "ZoneServer/ForageManager.h"

#include "MessageLib/MessageLib.h"

#include "ZoneServer/MedicManager.h"
#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/ScoutManager.h"
#include "ZoneServer/WorldManager.h"

ForageManager*	ForageManager::mSingleton = NULL;

namespace
{
// "a 10 second period will elapse", "everything in a 20m radius of you is considered your foraging area",
// "In each area, you can have four foraging successes", "regenerate items at a rate of roughly 1 per 5min"
// (swganh wiki, Using Forage, oldid 69536, and Forage 2 and 4 (Source))
const uint64 kSearch = 10000;
const float kSpot = 20.0f;
const size_t kFinds = 4;
const uint64 kGrowsAgain = 300000;
// Who has gone further than this has moved, in metres.
const float kStaysWithin = 0.5f;
} // namespace

void ForageManager::startForage(PlayerObject* player, forageClasses forageClass)
{
    //Check for Inside building
    if(player->getParentId() != 0)
    {
        _fail(player, NOT_OUTSIDE);
        return;
    }

    //Check for combat
    if(player->states.checkState(CreatureState_Combat))
    {
        _fail(player, IN_COMBAT);
        return;
    }

    //Check for action being too low
    if(player->getHam()->mAction.getCurrentHitPoints() < 101)
    {
        _fail(player, ACTION_LOW);
        return;
    }

    //Check for skill being too low
    if(forageClass == ForageClass_Scout && !player->checkSkill(45)) //Scout -> Survival 1
    {
        _fail(player, NO_SKILL);
        return;
    }
    else if(forageClass == ForageClass_Medic && !player->checkSkill(51))
    {
        _fail(player, NO_SKILL);
        return;
    }

    //Already foraging
    if(player->isForaging())
    {
        _fail(player, ALREADY_FORAGING);
        return;
    }

    player->setForaging(true);
    gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_start"), player);

    //Starts the Foraging Animation
    gMessageLib->sendCreatureAnimation(player, std::string("forage"));

    //Use up some action!
    player->getHam()->updatePropertyValue(HamBar_Action,HamProperty_CurrentHitpoints, -100);

    mAttempts.push_back(Attempt{player->getId(), forageClass, player->mPosition, gWorldManager->GetCurrentGlobalTick() + kSearch});
}

ForageManager::Spot& ForageManager::_spot(const glm::vec3& where)
{
    for (Spot& spot : mSpots)
    {
        if (glm::distance(glm::vec2(spot.where.x, spot.where.z), glm::vec2(where.x, where.z)) <= kSpot)
        {
            return spot;
        }
    }
    mSpots.push_back(Spot{where, {}});
    return mSpots.back();
}

void ForageManager::forageUpdate()
{
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    for (size_t i = 0; i < mAttempts.size(); )
    {
        const Attempt attempt = mAttempts[i];
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(attempt.player));
        const bool fights = player && player->states.checkState(CreatureState_Combat);
        const bool moved = player && (player->getParentId() || glm::distance(player->mPosition, attempt.where) > kStaysWithin);
        if (player && !fights && !moved && now < attempt.ends)
        {
            ++i;
            continue;
        }
        mAttempts.erase(mAttempts.begin() + i);
        if (!player)
        {
            continue;
        }
        player->setForaging(false);
        if (fights || moved)
        {
            _fail(player, fights ? ENTERED_COMBAT : PLAYER_MOVED);
            continue;
        }
        Spot& spot = _spot(attempt.where);
        if (spot.found.size() >= kFinds)
        {
            _fail(player, AREA_EMPTY);
        }
        else if (attempt.forageClass == ForageClass_Scout ? gScoutManager->forage(player) : gMedicManager->forage(player))
        {
            spot.found.push_back(now);
        }
    }

    for (size_t i = 0; i < mSpots.size(); )
    {
        std::vector<uint64>& found = mSpots[i].found;
        if (!found.empty() && now - found.front() >= kGrowsAgain)
        {
            found.erase(found.begin());
        }
        if (found.empty())
        {
            mSpots.erase(mSpots.begin() + i);
            continue;
        }
        ++i;
    }
}

void ForageManager::_fail(PlayerObject* player, forageFails fail)
{
    if(!player || !player->isConnected())
        return;

    switch(fail)
    {
    case NOT_OUTSIDE:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_inside"), player);
        break;
    case PLAYER_MOVED:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_movefail"), player);
        break;
    case ACTION_LOW:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_attrib"), player);
        break;
    case IN_COMBAT:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_cant"), player);
        break;
    case AREA_EMPTY:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_empty"), player);
        break;
    case ENTERED_COMBAT:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_combatfail"), player);
        break;
    case NO_SKILL:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_noskill"), player);
        break;
    case ALREADY_FORAGING:
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_already"), player);
        break;
    }
}
