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

#include "PetManager.h"
#include "BioEngineer.h"

#include "CombatManager.h"
#include "Companions.h"
#include "Followers.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "WorldManager.h"

#include "Utils/logger.h"
#include "Utils/rand.h"

using pets::happens;
using pets::now;
using pets::say;

namespace {
const uint32 kMountPaid = 1u << 23;		// training it as a mount has brought experience
}

//=============================================================================

const PetMount* PetManager::_mountOf(const PetKind& kind) const
{
    const auto found = mMounts.find(kind.device);
    return found != mMounts.end() ? &found->second : NULL;
}

// "These creatures must also fit within certain size limitations" (the client's Holocron).
bool PetManager::_fitsSaddle(const PetKind& kind, const PetData& data) const
{
    const PetMount* mount = _mountOf(kind);
    const double size = figuresOf(kind, data).size;
    return mount && size >= mount->leastSize - 0.001 && size <= mount->mostSize + 0.001;
}

bool PetManager::hasMountOut(uint64 playerId) const
{
    for (PetObject* pet : calledBy(playerId))
    {
        PetDevice* device = deviceOf(pet);
        if (device && device->data().mount)
        {
            return true;
        }
    }
    return false;
}

// The saddle needs another body: it is there anew.
void PetManager::_changeBody(PlayerObject* player, PetDevice* device)
{
    if (PetObject* pet = _bodyOf(device))
    {
        const Spot here = {pet->mPosition, pet->mDirection, pet->getParentId()};
        const CompanionTask task = pet->task;
        const uint64 leader = pet->leader, friendId = pet->friendId;
        _store(pet);
        if ((pet = _callNow(player, device, &here)))
        {
            pet->friendId = friendId;
            pet->task = task;
            pet->leader = leader;
            gCompanions.carryOn(pet);
        }
    }
}

void PetManager::_trainMount(PlayerObject* player, PetObject* pet)
{
    PetDevice* device = deviceOf(pet);
    if (!device || device->data().mount || !player->verifyAbility(BString("train_mount").getCrc()) || !_fitsSaddle(device->kind(), device->data())
        || pet->isFighting() || player->states.checkState(CreatureState_Combat))
    {
        return;
    }
    const PetFigures figures = figuresOf(device->kind(), device->data());
    const common::PetKeeper keeper = _keeperOf(player);
    if (!happens(common::TrainChance(mRules, figures.aggressive, figures.aggressive ? keeper.aggressive : keeper.peaceful, figures.adultLevel)
        + figures.dependable / 100.0 * gBioEngineer->rules()["train_dependability"]))
    {
        say(player, "pet_nolearn");
        gCompanions.showConfused(pet);
        return;
    }
    LOG(INFO) << "Pet " << device->getId() << " is trained as a mount by " << player->getId();
    device->data().mount = true;
    say(player, "pet_learn");
    _moreExperience(player, device, kMountPaid);
    _changeBody(player, device);
    _save(device);
}

void PetManager::_loseSaddle(PlayerObject* player, PetDevice* device)
{
    LOG(INFO) << "Pet " << device->getId() << " is too large for a saddle";
    device->data().mount = false;
    _changeBody(player, device);
    _save(device);
}

void PetManager::_askGrowth(PlayerObject* player, PetDevice* device)
{
    if (mGrowthAsked.count(player->getId()) || player->states.checkState(CreatureState_Combat))
    {
        return;
    }
    mGrowthAsked[player->getId()] = device->getId();
    gUIManager->createNewMessageBox(this, "petGrowth", "@pet/pet_menu:mount_growth_title", "@pet/pet_menu:mount_growth_prompt", player, SUI_Window_MessageBox, SUI_MB_YESNO);
}

//=============================================================================
//
// Riding.

void PetManager::ride(PlayerObject* player, PetObject* pet)
{
    PetDevice* device = deviceOf(pet);
    if (!device || pet->owner() != player->getId() || player->checkIfMounted())
    {
        return;
    }
    const PetMount* mount = _mountOf(device->kind());
    // "Mounts cannot go inside buildings"; "Removed the option to mount an Incapacitated or Dead Mount"
    if (!mount || !device->data().mount || !_fitsSaddle(device->kind(), device->data()) || player->getParentId() || pet->getParentId() || player->getMount()
        || player->isDead() || player->isIncapacitated() || pet->isIncapacitated() || pet->isFighting()
        || CombatManager::betweenBodies(player, pet) > mRules["mount_reach"])
    {
        say(player, "cant_mount");
        return;
    }
    gFollowers.stop(pet->getId());
    pet->breakOff();
    pet->rider = player->getId();
    pet->mPosition = player->mPosition;
    pet->mDirection = player->mDirection;
    pet->standUp();
    pet->runs = 0;
    pet->setCurrentSpeedModifier(1.0f);
    pet->setCurrentRunSpeedLimit(mount->run);
    player->setMount(pet);
    Carrier::seat(player, pet);
    _pace(pet, now());
}

void PetManager::riderGotOff(PlayerObject* player, PetObject* pet)
{
    if (pet)
    {
        pet->rider = 0;
        if (mGallops[pet->device()].ends)
        {
            _windDown(pet->device());
        }
        gCompanions.follow(pet, player->getId());
    }
}

//=============================================================================
//
// "After 3 minutes your mount will become "winded" and return to its normal running speed", "will remain winded for 8 minutes after"
// (swganh wiki, "Creature Pet Mounts").

void PetManager::_windDown(uint64 device)
{
    Gallop& gallop = mGallops[device];
    gallop.ends = 0;
    gallop.winded = now() + static_cast<uint64>(mRules["winded_seconds"] * 1000.0);
}

void PetManager::gallop(PlayerObject* player)
{
    PetObject* pet = player->checkIfMounted() ? dynamic_cast<PetObject*>(player->getMount()) : NULL;
    if (!pet)
    {
        say(player, "not_mounted", 0, "combat_effects");
        return;
    }
    Gallop& gallop = mGallops[pet->device()];
    if (gallop.ends || gallop.winded > now())
    {
        say(player, gallop.ends ? "already_galloping" : "mount_tired", 0, "combat_effects");
        return;
    }
    gallop.ends = now() + static_cast<uint64>(mRules["gallop_seconds"] * 1000.0);
    say(player, "gallop_start", 0, "combat_effects");
    _pace(pet, now());
}

void PetManager::stopGallop(PlayerObject* player)
{
    PetObject* pet = player->checkIfMounted() ? dynamic_cast<PetObject*>(player->getMount()) : NULL;
    if (!pet || !mGallops[pet->device()].ends)
    {
        say(player, pet ? "cant_stop_galloping_not_galloping" : "cant_stop_gallop_not_mounted", 0, "combat_effects");
        return;
    }
    _windDown(pet->device());
    say(player, "gallop_stop", 0, "combat_effects");
    _pace(pet, now());
}

void PetManager::_pace(PetObject* pet, uint64 time)
{
    PetDevice* device = deviceOf(pet);
    PlayerObject* rider = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pet->rider));
    const PetMount* mount = device ? _mountOf(device->kind()) : NULL;
    if (!rider || !mount)
    {
        return;
    }
    Gallop& gallop = mGallops[pet->device()];
    if (gallop.ends && time >= gallop.ends)
    {
        _windDown(pet->device());
        say(rider, "gallop_stop", 0, "combat_effects");
    }
    else if (gallop.winded && time >= gallop.winded)
    {
        gallop.winded = 0;
        say(rider, "mount_not_tired", 0, "combat_effects");
    }
    // "Your mount will drastically slow down to prevent you from attacking while keeping out of your target's range", but not at a gallop.
    const bool fights = rider->states.checkState(CreatureState_Combat);
    const float slow = static_cast<float>(mRules["mount_fight_speed"]);
    const float runs = gallop.ends ? mount->gallop : fights ? slow : mount->run;
    if (runs == pet->runs)
    {
        return;
    }
    if (!gallop.ends && pet->runs && (fights || pet->runs == slow))
    {
        say(rider, fights ? "mount_slow_for_combat" : "mount_speed_after_combat", 0, "combat_effects");
    }
    pet->runs = runs;
    pet->setCurrentRunSpeedLimit(runs);
    gMessageLib->sendUpdateMovementProperties(rider);
}

bool PetManager::mayFight(PlayerObject* player, bool plain)
{
    if (!player->checkIfMounted())
    {
        return true;
    }
    PetObject* pet = dynamic_cast<PetObject*>(player->getMount());
    const bool gallops = pet && mGallops[pet->device()].ends;
    if (pet && !gallops && plain)
    {
        return true;
    }
    // his attack goes on by itself: not each time
    uint64& told = mToldAt[player->getId()];
    if (now() - told > 5000 || (pet && !gallops))
    {
        told = now();
        say(player, !pet ? "no_combat_while_driving" : gallops ? "no_combat_while_galloping" : "survey_on_mount", 0, pet && !gallops ? "error_message" : "combat_effects");
    }
    return false;
}
