/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "HiddenPlayers.h"

#include <algorithm>

#include "Common/OutOfBand.h"
#include "Common/ScoutRules.h"

#include "AttackableCreature.h"
#include "CraftingSession.h"
#include "Faction.h"
#include "GroupManager.h"
#include "Inventory.h"
#include "Item_Enums.h"
#include "PlayerObject.h"
#include "Scout.h"
#include "ScoutManager.h"
#include "SkillEnums.h"
#include "SkillManager.h"
#include "StateManager.h"
#include "WorldManager.h"

#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

using ::common::OutOfBand;

namespace
{
// How far a ranger reaches to conceal somebody, in metres. Our own choice.
const float kConcealReach = 10.0f;
// "Players who are within normal group range (200 meters)" earn the ranger experience (swganh wiki, Conceal).
const float kRangerRange = 200.0f;
// Faster than this he runs, in metres a second (as in the combat rules).
const float kRunning = 2.5f;

void tell(PlayerObject* player, const char* text)
{
    gMessageLib->SendSystemMessage(OutOfBand("skl_use", text), player);
}
} // namespace

//=============================================================================
//
// the commands
//

void HiddenPlayers::maskScent(PlayerObject* player)
{
    const auto hidden = mHidden.find(player->getId());
    if (hidden != mHidden.end())
    {
        if (hidden->second.camouflage)
        {
            tell(player, "sys_scentmask_concealed");
            return;
        }
        _reveal(player, "sys_scentmask_stop");
        return;
    }
    if (const int32 wait = _wait(player->getId()))
    {
        gMessageLib->SendSystemMessage(OutOfBand("skl_use", "sys_scentmask_delay", 0, 0, 0, wait), player);
        return;
    }
    if (player->getSkillModValue(SMod_mask_scent) <= 0)
    {
        tell(player, "sys_scentmask_noskill");
        return;
    }
    _hide(player, false, NULL);
    tell(player, "sys_scentmask_start");
}

void HiddenPlayers::conceal(PlayerObject* ranger, uint64 targetId)
{
    Object* target = targetId ? gWorldManager->getObjectById(targetId) : ranger;
    PlayerObject* player = dynamic_cast<PlayerObject*>(target);
    if (!player)
    {
        tell(ranger, "sys_conceal_notplayer");
        return;
    }
    const auto hidden = mHidden.find(player->getId());
    if (hidden != mHidden.end())
    {
        if (!hidden->second.camouflage)
        {
            tell(ranger, "sys_conceal_scentmasked");
        }
        else if (player == ranger)
        {
            _reveal(player, "sys_conceal_remove");
        }
        else
        {
            tell(ranger, "sys_target_concealed");
        }
        return;
    }
    if (player->isDead() || player->isIncapacitated())
    {
        tell(ranger, "sys_conceal_cant");
        return;
    }
    if (!player->getDefenders()->empty())
    {
        tell(ranger, "sys_conceal_othersclose");
        return;
    }
    if (player != ranger && glm::distance(player->getWorldPosition(), ranger->getWorldPosition()) > kConcealReach)
    {
        gMessageLib->SendSystemMessage(OutOfBand("error_message", "target_out_of_range"), ranger);
        return;
    }
    if (const int32 wait = _wait(player->getId()))
    {
        gMessageLib->SendSystemMessage(OutOfBand("skl_use", "sys_conceal_delay", 0, 0, 0, wait), ranger);
        return;
    }
    // the planet's own kit
    const uint32 kitType = ItemType_Camokit_Corellia + gWorldManager->getZoneId();
    Scout* kit = gScoutManager->findItem(ranger, [kitType] (const Scout* item) { return item->getItemType() == kitType; });
    if (!kit)
    {
        tell(ranger, "sys_conceal_nokit");
        return;
    }
    kit->use(ranger);
    _hide(player, true, ranger);
    if (player != ranger)
    {
        gMessageLib->SendSystemMessage(OutOfBand("skl_use", "sys_conceal_apply", 0, player->getId(), 0), ranger);
    }
    tell(player, "sys_conceal_start");
}

//=============================================================================

int32 HiddenPlayers::_wait(uint64 playerId) const
{
    const auto wait = mWaits.find(playerId);
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    return wait == mWaits.end() || wait->second <= now ? 0 : static_cast<int32>((wait->second - now + 999) / 1000);
}

void HiddenPlayers::_hide(PlayerObject* player, bool camouflage, PlayerObject* ranger)
{
    Hidden hidden;
    hidden.camouflage = camouflage;
    hidden.skill = camouflage ? ranger->getSkillModValue(SMod_camouflage) : player->getSkillModValue(SMod_mask_scent);
    hidden.rangerId = camouflage ? ranger->getId() : 0;
    const double seconds = ::common::HideSeconds(mRules, camouflage, hidden.skill);
    hidden.ends = gWorldManager->GetCurrentGlobalTick() + static_cast<uint64>(seconds * 1000);
    mHidden[player->getId()] = hidden;
    gStateManager.setCurrentActionState(player, CreatureState_MaskScent);
    LOG(INFO) << "Player " << player->getId() << (camouflage ? " concealed by " : " masks his scent, ")
              << hidden.rangerId << " with " << hidden.skill << " for " << seconds << " s";
}

void HiddenPlayers::_reveal(PlayerObject* player, const char* text)
{
    mHidden.erase(player->getId());
    if (player->states.checkState(CreatureState_MaskScent))
    {
        gStateManager.removeActionState(player, CreatureState_MaskScent);
    }
    tell(player, text);
}

//=============================================================================
//
// the creatures
//

bool HiddenPlayers::_fools(const Hidden& hidden, AttackableCreature* creature)
{
    return hidden.camouflage || ScoutManager::isAnimal(creature);
}

bool HiddenPlayers::isHiddenFrom(const PlayerObject* player, AttackableCreature* creature) const
{
    const auto hidden = mHidden.empty() ? mHidden.end() : mHidden.find(player->getId());
    return hidden != mHidden.end() && _fools(hidden->second, creature);
}

PlayerObject* HiddenPlayers::look(AttackableCreature* creature)
{
    // those it has noticed are taken off the list
    for (auto next = mHidden.begin(); next != mHidden.end(); )
    {
        const uint64 playerId = next->first;
        Hidden& hidden = (next++)->second;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        const double metres = player ? glm::distance(player->getWorldPosition(), creature->getWorldPosition()) : 0;
        if (!player || metres > mRules["hide_range"])
        {
            continue;
        }
        if (hidden.passed.count(creature->getId()) || !_fools(hidden, creature) || !player->isConnected() || player->isDead()
            || player->isIncapacitated() || player->isIgnoredByNpcs() || player->isGod() || !creature->_sameBuilding(player)
            || !(creature->isAgressive() || areFactionEnemies(creature, player)))
        {
            continue;
        }
        ::common::HideLook look;
        look.camouflage = hidden.camouflage;
        look.byOther = hidden.camouflage && hidden.rangerId != playerId;
        look.skill = hidden.skill;
        look.level = creature->getCL();
        look.metres = metres;
        look.prone = player->states.checkPosture(CreaturePosture_Prone);
        look.kneeling = player->states.checkPosture(CreaturePosture_Crouched);
        look.runs = player->checkIfMounted()
            || (Anh_Utils::Clock::getSingleton()->getLocalTime() - player->getSpeedTime() < 3000 && player->getCurrentSpeed() > kRunning);
        const double chance = ::common::HideChance(mRules, look);
        const bool passes = gRandom->getRand() % 10000 < chance * 100;
        LOG(INFO) << "Creature " << creature->getId() << " (level " << look.level << ") at " << static_cast<int32>(metres) << " m "
                  << (passes ? "doesn't notice " : "notices ") << playerId << ", " << chance << "%";
        if (passes)
        {
            _experience(hidden, playerId, creature);
            hidden.passed.insert(creature->getId());
            continue;
        }
        mWaits[playerId] = gWorldManager->GetCurrentGlobalTick() + static_cast<uint64>(::common::HideWait(mRules, hidden.skill) * 1000);
        _reveal(player, "sys_scentmask_break");
        if (metres <= mRules["hide_attack_range"])
        {
            return player;
        }
    }
    return NULL;
}

void HiddenPlayers::_experience(const Hidden& hidden, uint64 playerId, AttackableCreature* creature)
{
    const uint64 earner = hidden.camouflage ? hidden.rangerId : playerId;
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(earner));
    if (!player || !player->isConnected() || glm::distance(player->getWorldPosition(), creature->getWorldPosition()) > kRangerRange)
    {
        return;
    }
    // a masked scent brings nothing inside a building (swganh wiki, Mask Scent)
    if (!hidden.camouflage && player->getParentId())
    {
        return;
    }
    // a ranger has it once for each creature, however many of his pass it
    const uint64 creatureId = creature->getId();
    if (hidden.camouflage && std::any_of(mHidden.begin(), mHidden.end(), [&] (const HiddenMap::value_type& other) {
        return other.second.camouflage && other.second.rangerId == earner && other.second.passed.count(creatureId); }))
    {
        return;
    }
    // Nor for hiding again and again beside the same one.
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    uint64& again = mEarned[std::make_pair(earner, creatureId)];
    if (again > now)
    {
        return;
    }
    again = now + static_cast<uint64>(mRules["hide_experience_wait"] * 1000);
    if (const int32 xp = ::common::HideExperience(mRules, hidden.camouflage, creature->getCL()))
    {
        gSkillManager->addExperience(XpType_scout, xp, player);
    }
}

//=============================================================================

void HiddenPlayers::process()
{
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    for (auto next = mHidden.begin(); next != mHidden.end(); )
    {
        const auto hidden = next++;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(hidden->first));
        // Gone, or dead: that clears all his states.
        if (!player || !player->states.checkState(CreatureState_MaskScent))
        {
            mHidden.erase(hidden);
        }
        else if (hidden->second.ends <= now)
        {
            _reveal(player, hidden->second.camouflage ? "sys_conceal_stop" : "sys_scentmask_stop");
        }
        else
        {
            // Those he has left behind look again when he comes back.
            std::set<uint64>& passed = hidden->second.passed;
            for (auto near = passed.begin(); near != passed.end(); )
            {
                Object* creature = gWorldManager->getObjectById(*near);
                near = !creature || glm::distance(player->getWorldPosition(), creature->getWorldPosition()) > mRules["hide_range"]
                    ? passed.erase(near) : std::next(near);
            }
        }
    }
    for (auto wait = mWaits.begin(); wait != mWaits.end(); )
    {
        wait = wait->second <= now ? mWaits.erase(wait) : std::next(wait);
    }
    for (auto earned = mEarned.begin(); earned != mEarned.end(); )
    {
        earned = earned->second <= now ? mEarned.erase(earned) : std::next(earned);
    }
}
