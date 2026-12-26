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

#include "CampRegion.h"

#include <algorithm>

#include "Common/OutOfBand.h"
#include "Common/ScoutRules.h"
#include "MessageLib/MessageLib.h"

#include "ZoneServer/Camp.h"
#include "ZoneServer/Ham.h"
#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/SkillEnums.h"
#include "ZoneServer/SkillManager.h"
#include "ZoneServer/SpatialIndexManager.h"
#include "ZoneServer/WorldManager.h"

using ::common::OutOfBand;

namespace
{
void tell(PlayerObject* player, const char* text)
{
    if (player)
    {
        gMessageLib->SendSystemMessage(OutOfBand("camp", text), player);
    }
}

PlayerObject* playerOf(uint64 id)
{
    return dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
}
} // namespace

//=============================================================================

CampRegion::CampRegion(const ::common::ScoutSettings& rules, PlayerObject* owner, uint64 campId, uint64 terminalId, double maxExperience, double rating)
    : RegionObject()
    , mRules(rules)
    , mCampId(campId)
    , mTerminalId(terminalId)
    , mMaxExperience(maxExperience)
    , mRating(rating)
    , mSetUpAt(gWorldManager->GetCurrentGlobalTick())
{
    mActive = true;
    mRegionType = Region_Camp;
    _setOwner(owner);
}

CampRegion::~CampRegion() {}

void CampRegion::_setOwner(PlayerObject* player)
{
    const std::string last = player->getLastName().getLength() ? player->getLastName().getAnsi() : "";
    mOwnerId = player->getId();
    mOwnerFirstName = player->getFirstName().getAnsi();
    mOwnerName = last.empty() ? mOwnerFirstName : mOwnerFirstName + " " + last;
    TangibleObject* terminal = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(mTerminalId));
    if (terminal)
    {
        terminal->setCustomName((mOwnerFirstName + "'s Camp").c_str());
        gSpatialIndexManager->sendToPlayersInRange(terminal, false, [terminal] (PlayerObject* watcher) {
            gMessageLib->sendUpdateCustomName(terminal, watcher);
        });
    }
}

std::wstring CampRegion::_name() const
{
    return std::wstring(mOwnerFirstName.begin(), mOwnerFirstName.end()) + L"'s Camp";
}

uint64 CampRegion::getUpTime() const
{
    return (gWorldManager->GetCurrentGlobalTick() - mSetUpAt) / 1000;
}

//=============================================================================

void CampRegion::update()
{
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    if (mAbandonedAt)
    {
        if (now >= mAbandonedAt + static_cast<uint64>(mRules["camp_stays"] * 1000))
        {
            _remove();
        }
        return;
    }

    // Without migration 206 a camp stands until its owner takes it down.
    if (mRules["camp_seconds"] <= 0)
    {
        return;
    }

    // Who has left the zone leaves no word.
    for (auto next = mVisitingPlayers.begin(); next != mVisitingPlayers.end(); )
    {
        const auto visitor = next++;
        if (!playerOf(*visitor))
        {
            mInsideSince.erase(*visitor);
            mVisitingPlayers.erase(visitor);
        }
    }

    PlayerObject* owner = playerOf(mOwnerId);
    if (now - mSetUpAt >= static_cast<uint64>(mRules["camp_seconds"] * 1000))
    {
        _abandon("sys_abandoned_camp");
        return;
    }
    if (owner && owner->states.checkState(CreatureState_Combat))
    {
        _abandon("sys_combat_abandoned");
        return;
    }
    // He may be away for as long as he was here, but not for longer than this.
    if (mVisitingPlayers.count(mOwnerId))
    {
        mAwaySince = 0;
    }
    else
    {
        mAwaySince = mAwaySince ? mAwaySince : now;
        if (now - mAwaySince >= ::common::CampMayBeAway(mRules, mAwaySince - mSetUpAt))
        {
            _abandon("sys_abandoned_camp");
            return;
        }
    }

    mExperience += ::common::CampExperience(mRules, mRating, mVisitingPlayers.size());
    for (uint64 id : mVisitingPlayers)
    {
        _heal(playerOf(id));
    }
}

//=============================================================================

void CampRegion::onObjectEnter(Object* object)
{
    PlayerObject* visitor = dynamic_cast<PlayerObject*>(object);
    if (!visitor || !addVisitor(visitor))
    {
        return;
    }
    if (mAbandonedAt)
    {
        tell(visitor, "camp_enter");
        return;
    }
    mVisitors.insert(visitor->getId());
    mInsideSince[visitor->getId()] = gWorldManager->GetCurrentGlobalTick();
    gMessageLib->SendSystemMessage(OutOfBand("camp", "prose_camp_enter", L"", L"", _name()), visitor);
    tell(visitor, "sys_camp_heal");
}

void CampRegion::onObjectLeave(Object* object)
{
    PlayerObject* visitor = dynamic_cast<PlayerObject*>(object);
    if (!visitor || !checkVisitor(visitor))
    {
        return;
    }
    removeVisitor(visitor);
    mInsideSince.erase(visitor->getId());
    if (mAbandonedAt)
    {
        tell(visitor, "camp_exit");
        return;
    }
    gMessageLib->SendSystemMessage(OutOfBand("camp", "prose_camp_exit", L"", L"", _name()), visitor);
}

//=============================================================================
//
// healing: pools by the camp's rating of what they regenerate anyway, all wounds a few at a
// time after some minutes, no battle fatigue
//

void CampRegion::_heal(PlayerObject* visitor)
{
    if (!visitor || visitor->isDead() || visitor->isIncapacitated() || visitor->states.checkState(CreatureState_Combat))
    {
        return;
    }
    Ham* ham = visitor->getHam();
    const struct { uint8 bar; HamProperty* pool; } kPools[] = {
        { HamBar_Health, &ham->mHealth }, { HamBar_Action, &ham->mAction }, { HamBar_Mind, &ham->mMind }
    };
    for (size_t i = 0; i < 3; ++i)
    {
        const int32 missing = kPools[i].pool->getModifiedHitPoints() - kPools[i].pool->getCurrentHitPoints();
        const int32 points = missing > 0 ? std::min(ham->campPoints(i, static_cast<float>(mRating * mRules["camp_tick"])), missing) : 0;
        if (points > 0)
        {
            ham->updatePropertyValue(kPools[i].bar, HamProperty_CurrentHitpoints, points);
            healed(points);
        }
    }

    uint64& since = mInsideSince[visitor->getId()];
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    if (now - since < static_cast<uint64>(mRules["camp_wound_seconds"] * 1000))
    {
        return;
    }
    since = now;
    const struct { uint8 bar; HamProperty* stat; } kStats[] = {
        { HamBar_Health, &ham->mHealth }, { HamBar_Strength, &ham->mStrength }, { HamBar_Constitution, &ham->mConstitution },
        { HamBar_Action, &ham->mAction }, { HamBar_Quickness, &ham->mQuickness }, { HamBar_Stamina, &ham->mStamina },
        { HamBar_Mind, &ham->mMind }, { HamBar_Focus, &ham->mFocus }, { HamBar_Willpower, &ham->mWillpower }
    };
    for (const auto& entry : kStats)
    {
        const int32 wounds = std::min<int32>(entry.stat->getWounds(), static_cast<int32>(mRules["camp_wounds"]));
        if (wounds > 0)
        {
            ham->updatePropertyValue(entry.bar, HamProperty_Wounds, -wounds);
            healed(wounds);
        }
    }
}

void CampRegion::healed(int32 points)
{
    if (!mAbandonedAt)
    {
        mExperience += points * mRules["camp_healed"];
    }
}

//=============================================================================
//
// the end
//

void CampRegion::_abandon(const char* text)
{
    const double seconds = static_cast<double>(getUpTime());
    mAbandonedAt = gWorldManager->GetCurrentGlobalTick();
    PlayerObject* owner = playerOf(mOwnerId);
    tell(owner, text);
    const int32 experience = seconds < mRules["camp_least"] ? 0 : static_cast<int32>(std::min(mExperience, mMaxExperience));
    if (owner && experience > 0)
    {
        gSkillManager->addExperience(XpType_camp, experience, owner);
    }
    LOG(INFO) << "Camp " << mCampId << " of " << mOwnerId << " abandoned after " << seconds << " s (" << text << "), " << mVisitors.size()
              << " visitors, " << mExperience << " points, " << experience << " experience";

    TangibleObject* terminal = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(mTerminalId));
    if (terminal)
    {
        terminal->setCustomName("Abandoned Camp");
        gSpatialIndexManager->sendToPlayersInRange(terminal, false, [terminal] (PlayerObject* watcher) {
            gMessageLib->sendUpdateCustomName(terminal, watcher);
        });
    }
}

void CampRegion::disband()
{
    if (!mAbandonedAt)
    {
        _abandon("error_camp_disband");
        // Not at once: the terminal he uses goes too.
        mAbandonedAt = 1;
    }
}

void CampRegion::assume(PlayerObject* player)
{
    mAbandonedAt = 0;
    mAwaySince = 0;
    mSetUpAt = gWorldManager->GetCurrentGlobalTick();
    mExperience = 0;
    mVisitors.clear();
    mInsideSince.clear();
    for (uint64 id : mVisitingPlayers)
    {
        mVisitors.insert(id);
        mInsideSince[id] = mSetUpAt;
    }
    _setOwner(player);
    tell(player, "assuming_ownership");
}

void CampRegion::_remove()
{
    mGone = true;
    mActive = false;
    if (Camp* camp = dynamic_cast<Camp*>(gWorldManager->getObjectById(mCampId)))
    {
        const ItemList items = *camp->getItemList();
        for (TangibleObject* item : items)
        {
            gMessageLib->sendDestroyObject_InRangeofObject(item);
            gWorldManager->destroyObject(item);
        }
        gMessageLib->sendDestroyObject_InRangeofObject(camp);
        gWorldManager->destroyObject(camp);
    }
}
