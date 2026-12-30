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

#include "WildGoods.h"

#include "AttackableCreature.h"
#include "BioEngineer.h"
#include "CombatManager.h"
#include "CompanionMenu.h"
#include "Inventory.h"
#include "LairObject.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "WorldManager.h"

#include "Common/ScoutRules.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>

using pets::canAct;
using pets::happens;
using pets::now;

namespace {
void tell(const PlayerObject* player, const char* file, const char* key)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key), player);
}

int between(double least, double most)
{
    return static_cast<int>(least + (most - least) * (gRandom->getRand() % 1001) / 1000.0 + 0.5);
}
}

//=============================================================================
//
// Milk: "a series of 7 second interval system messages", once from each creature ("Milking", swganh wiki).

bool WildGoods::givesMilk(AttackableCreature* creature)
{
    return !creature->isDead() && !creature->masterId() && creature->hasInternalAttribute("creature_milk") && !creature->getInternalAttribute<std::string>("creature_milk").empty();
}

// A text of skl_use; NULL if he can go on.
const char* WildGoods::_whyNot(PlayerObject* player, AttackableCreature* creature) const
{
    if (creature->isFighting() || creature->states.checkState(CreatureState_Combat) || player->states.checkState(CreatureState_Combat)
        || !gScoutManager->hidden().isHiddenFrom(player, creature))
    {
        return "milk_not_hidden";
    }
    return CombatManager::betweenBodies(player, creature) > mRules["milk_range"] || creature->getParentId() != player->getParentId() ? "milk_too_far" : NULL;
}

void WildGoods::milk(PlayerObject* player, AttackableCreature* creature)
{
    if (!canAct(player) || !givesMilk(creature))
    {
        return;
    }
    if (player->checkIfMounted())
    {
        tell(player, "skl_use", "skl_use");		// "You cannot milk while mounted."
        return;
    }
    const bool busy = std::any_of(mMilkings.begin(), mMilkings.end(), [&] (const std::pair<const uint64, Milking>& each) { return each.second.player == player->getId(); });
    if (busy || mMilkings.count(creature->getId()))
    {
        tell(player, "skl_use", "being_milked");
        return;
    }
    if (const char* why = mDry.count(creature->getId()) || mRules["milk_seconds"] <= 0 ? "milk_cant" : _whyNot(player, creature))
    {
        tell(player, "skl_use", why);
        return;
    }
    Milking& milking = mMilkings[creature->getId()];
    milking.player = player->getId();
    milking.next = now() + static_cast<uint64>(mRules["milk_seconds"] * 1000.0);
    tell(player, "skl_use", "milk_begin");
}

void WildGoods::process()
{
    for (auto it = mMilkings.begin(); it != mMilkings.end();)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(it->second.player));
        AttackableCreature* creature = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(it->first));
        if (!canAct(player) || !creature || creature->isDead())
        {
            it = mMilkings.erase(it);
            continue;
        }
        if (const char* why = player->checkIfMounted() ? "skl_use" : _whyNot(player, creature))
        {
            tell(player, "skl_use", why);
            it = mMilkings.erase(it);
            continue;
        }
        if (now() < it->second.next)
        {
            ++it;
            continue;
        }
        if (it->second.told < 2)
        {
            tell(player, "skl_use", "milk_continue");
            ++it->second.told;
            it->second.next = now() + static_cast<uint64>(mRules["milk_seconds"] * 1000.0);
            ++it;
            continue;
        }
        it = mMilkings.erase(it);
        const double part = creature->mIsBaby ? gPetManager->rules()["baby_yield"] : 1.0;
        const PetKind* grown = creature->mIsBaby ? gPetManager->kind(creature->getTemplateId()) : NULL;
        const int level = grown ? grown->level : creature->getCL();
        const int amount = std::max(1, between(level * mRules["milk_least"] * part, level * mRules["milk_most"] * part));
        const char* const kind = creature->getInternalAttribute<std::string>("creature_milk") == "wild" ? "milk_wild_" : "milk_domesticated_";
        if (gScoutManager->give(player, std::string(kind) + gWorldManager->getPlanetNameThis(), amount))
        {
            mDry.insert(creature->getId());
            tell(player, "skl_use", "milk_success");
        }
    }
    const auto forget = [] (std::set<uint64>& those) {
        for (auto it = those.begin(); it != those.end();)
        {
            it = gWorldManager->getObjectById(*it) ? std::next(it) : those.erase(it);
        }
    };
    forget(mDry);
    forget(mSearched);
}

//=============================================================================
//
// Eggs: "this option may only be used once per lair" (update notes of 13 August 2003); "around 25% of all lairs are spawned
// without the ability to be searched" ("Search Lairs", swganh wiki).

bool WildGoods::canBeSearched(LairObject* lair) const
{
    return !lair->isDead() && gBioEngineer->hasDna(lair->firstCreature()) && lair->getId() % 100 < mRules["lair_searchable"];
}

void WildGoods::search(PlayerObject* player, LairObject* lair)
{
    if (!canAct(player) || !canBeSearched(lair))
    {
        return;
    }
    if (player->checkIfMounted())
    {
        tell(player, "error_message", "survey_on_mount");
        return;
    }
    if (CombatManager::betweenBodies(player, lair) > mRules["lair_range"])
    {
        tell(player, "error_message", "target_out_of_range");
        return;
    }
    const bool first = !mSearched.count(lair->getId());
    if (first && happens(mRules["lair_eggs"]))
    {
        if (gScoutManager->give(player, std::string("meat_egg_") + gWorldManager->getPlanetNameThis(), between(mRules["lair_eggs_least"], mRules["lair_eggs_most"])))
        {
            mSearched.insert(lair->getId());
            tell(player, "lair_n", "found_eggs");
        }
        return;
    }
    mSearched.insert(lair->getId());
    tell(player, "lair_n", "found_nothing");
}
