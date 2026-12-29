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

#include "SpaceManager.h"

#include <algorithm>
#include <cmath>

#include "MessageLib/MessageLib.h"
#include "Utils/rand.h"

#include "CellObject.h"
#include "ContainerManager.h"
#include "Ham.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "ShipComponent.h"
#include "ShipObject.h"
#include "ShipRooms.h"
#include "Skill.h"
#include "SkillManager.h"
#include "Trade.h"
#include "WorldManager.h"

using common::OutOfBand;

//=============================================================================
//
// What a fight does inside a ship that one can walk about in (docs/SPACE.md, "Damage inside a ship"). That conduits burst, scorch who is near and wear down what they lead to, that
// a breached hull loses its air, and what mends both: the client's texts. How often, how much and how far: reconstructed.
//

namespace {

// So near a burst conduit it scorches.
const float kScorches = 3.0f;
const uint64 kScorchEvery = 3000, kChokeEvery = 10000, kWearEvery = 5000;
// Shares of the most health, and of the points of the part.
const float kScorchShare = 0.05f, kChokeShare = 0.03f, kWearShare = 0.01f;
// Charges of its kit that a conduit takes.
const float kPatchCharges = 1000;

float chance() { return (gRandom->getRand() % 10000) / 10000.0f; }
OutOfBand say(const char* key) { return OutOfBand("space/space_interaction", key); }

}

//=============================================================================

bool SpaceManager::_knowsShips(PlayerObject* player) const
{
    for(const char* novice : {"pilot_rebel_navy_novice", "pilot_imperial_navy_novice", "pilot_neutral_novice"})
    {
        Skill* skill = gSkillManager->getSkillByName(BString(novice));
        if(skill && player->checkSkill(skill->mId)) return true;
    }
    gMessageLib->SendSystemMessage(L"Only a pilot knows what to do with this.", player);
    return false;
}

std::vector<std::tuple<bool, float, TangibleObject*>> SpaceManager::_kitsFor(PlayerObject* player, int slot, const std::string& only, const TangibleObject* with) const
{
    std::vector<std::tuple<bool, float, TangibleObject*>> kits;
    if(!player->getInventory())
    {
        return kits;
    }
    for(uint64 id : *player->getInventory()->getObjects())
    {
        RepairKit* kit = dynamic_cast<RepairKit*>(gWorldManager->getObjectById(id));
        if(kit && kit->hasAttribute("repaircharges") && !player->getTrade()->isOffered(kit))
        {
            const std::string kind = kit->kind();
            if((!with || kit == with) && (only.empty() ? common::isKitFor(kind, slot) : kind == only))
            {
                kits.emplace_back(kind == "ship", static_cast<float>(atof(kit->getAttribute<std::string>("repaircharges").c_str())), kit);
            }
        }
    }
    std::sort(kits.begin(), kits.end());
    return kits;
}

//=============================================================================

void SpaceManager::_burst(Flyer& flyer, ShipFixture* conduit, bool burst)
{
    if(conduit->isBurst() == burst)
    {
        return;
    }
    conduit->setBurst(burst);
    _forEachAboard(flyer, [conduit] (Viewer& viewer) { if(viewer.ready) gMessageLib->sendUpdateTypeOption(conduit, viewer.player); });
}

void SpaceManager::_hitInside(Flyer& flyer, const std::vector<common::ShipHitEffect>& effects)
{
    for(const common::ShipHitEffect& effect : effects)
    {
        if(effect.what == common::ShipHitEffect::Part)
        {
            // both shield generators are led to by the same ones
            const int slot = effect.slot == common::ShipSlot_Shield2 ? static_cast<int>(common::ShipSlot_Shield) : effect.slot;
            const common::ShipPart* part = flyer.ship->body().part(effect.slot);
            if(!part || part->maxHits <= 0 || chance() >= common::burstChance(part->hits / part->maxHits))
            {
                continue;
            }
            std::vector<ShipFixture*> whole;
            for(ShipFixture* thing : flyer.rooms->things)
            {
                if(thing->kind() == common::ShipFixture_Conduit && thing->slot() == slot && !thing->isBurst()) whole.push_back(thing);
            }
            if(whole.empty())
            {
                continue;
            }
            ShipFixture* conduit = whole[gRandom->getRand() % whole.size()];
            _burst(flyer, conduit, true);
            LOG(INFO) << "A conduit (" << conduit->getName().getAnsi() << ") of ship " << flyer.ship->getId() << " has burst";
            _tellCrew(flyer, OutOfBand("space/space_interaction", "conduit_burst", "", "", "", "", "space/space_item", conduit->getName().getAnsi()));
        }
        else if(effect.what == common::ShipHitEffect::Hull && !flyer.rooms->breached && chance() < common::breachChance(effect.now))
        {
            flyer.rooms->breached = true;
            flyer.rooms->chokesAt = 0;
            LOG(INFO) << "The hull of ship " << flyer.ship->getId() << " is breached";
            _tellCrew(flyer, say("hull_breach"));
            _forEachAboard(flyer, [] (Viewer& viewer) { gMessageLib->sendPlayMusic("sound/hull_breach.snd", viewer.player); });
        }
    }
}

// Whole again: at a station, or after it was destroyed.
void SpaceManager::_mendInside(Flyer& flyer)
{
    if(!flyer.rooms)
    {
        return;
    }
    flyer.rooms->breached = false;
    for(ShipFixture* thing : flyer.rooms->things)
    {
        if(thing->kind() == common::ShipFixture_Conduit) _burst(flyer, thing, false);
    }
}

void SpaceManager::_inside(Flyer& flyer, uint64 now)
{
    Rooms& rooms = *flyer.rooms;
    std::vector<ShipFixture*> burst;
    for(ShipFixture* thing : rooms.things)
    {
        if(thing->kind() == common::ShipFixture_Conduit && thing->isBurst()) burst.push_back(thing);
    }
    auto hurt = [] (PlayerObject* player, float share) {
        Ham* ham = player->getHam();
        if(player->isDead() || player->isIncapacitated())
        {
            return;
        }
        const int points = common::insideDamage(ham->mHealth.getCurrentHitPoints(), ham->mHealth.getModifiedHitPoints(), share);
        if(points > 0) ham->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, -points);
    };

    // who stands beside one; those at the ship's stations keep out of its way
    if(!burst.empty() || !rooms.scorched.empty())
    {
        const bool hurts = rooms.leaksAt <= now;
        if(hurts) rooms.leaksAt = now + kScorchEvery;
        std::set<uint64> near;
        _forEachAboard(flyer, [&] (Viewer& viewer) {
            PlayerObject* player = viewer.player;
            const bool isNear = viewer.ready && _seatOf(player) == common::ShipSeat_None && std::any_of(burst.begin(), burst.end(), [player] (ShipFixture* conduit) {
                return player->getParentId() == conduit->getParentId() && glm::distance(player->mPosition, conduit->mPosition) < kScorches;
            });
            const bool was = rooms.scorched.count(player->getId()) != 0;
            if(isNear) near.insert(player->getId());
            if(isNear != was) gMessageLib->SendSystemMessage(say(isNear ? "plasma_leak_begin" : "plasma_leak_end"), player);
            if(isNear && hurts) hurt(player, kScorchShare);
        });
        rooms.scorched.swap(near);
    }

    // what they lead to wears down
    if(!burst.empty() && rooms.wearsAt <= now)
    {
        rooms.wearsAt = now + kWearEvery;
        std::set<int> slots;
        for(ShipFixture* conduit : burst)
        {
            slots.insert(conduit->slot());
            if(conduit->slot() == common::ShipSlot_Shield) slots.insert(common::ShipSlot_Shield2);
        }
        bool worn = false;
        for(int slot : slots)
        {
            auto part = flyer.ship->body().parts.find(slot);
            if(part == flyer.ship->body().parts.end() || part->second.hits <= 0) continue;
            part->second.hits = std::max(0.0f, part->second.hits - part->second.maxHits * kWearShare);
            worn = true;
        }
        if(worn)
        {
            flyer.ship->body().power();
            _changed(flyer.ship, ShipChange_Damage);
            _changed(flyer.ship, ShipChange_Flight);
        }
    }

    // there is air for nobody, wherever he is
    if(rooms.breached && rooms.chokesAt <= now)
    {
        const bool first = !rooms.chokesAt;
        rooms.chokesAt = now + kChokeEvery;
        if(!first)
        {
            _forEachAboard(flyer, [&hurt] (Viewer& viewer) {
                gMessageLib->SendSystemMessage(say("hull_breach_damage"), viewer.player);
                hurt(viewer.player, kChokeShare);
            });
        }
    }
}

//=============================================================================
//
// Mending it
//

void SpaceManager::_patchConduit(Flyer& flyer, ShipFixture* conduit, PlayerObject* player, TangibleObject* with)
{
    if(!_knowsShips(player) || flyer.isAway())
    {
        return;
    }
    if(!conduit->isBurst())
    {
        gMessageLib->SendSystemMessage(say("no_damage_to_repair"), player);
        return;
    }
    const auto kits = _kitsFor(player, conduit->slot(), "plasma_conduit", with);
    if(kits.empty())
    {
        gMessageLib->SendSystemMessage(say("no_kits"), player);
        return;
    }
    TangibleObject* kit = std::get<2>(kits.front());
    const float left = std::get<1>(kits.front()) - kPatchCharges;
    if(left < 0.5f)
    {
        gContainerManager->deleteObject(kit, player->getInventory());
    }
    else
    {
        kit->setAttributeIncDB("repaircharges", std::to_string(std::lround(left)));
    }
    _burst(flyer, conduit, false);
    LOG(INFO) << "Player " << player->getId() << " patches a conduit (" << conduit->getName().getAnsi() << ") of ship " << flyer.ship->getId();
    gMessageLib->SendSystemMessage(say(left < 0.5f ? "fix_plasma_conduit_destroy" : "fix_plasma_conduit"), player);
}

// At the hull's panel. The client says that the kit is used up, whatever is left in it. It has a name for a kit of its own for that, but no such thing: one for the hull does.
bool SpaceManager::_patchHull(Flyer& flyer, PlayerObject* player, TangibleObject* with)
{
    const auto kits = _kitsFor(player, common::ShipSlot_Hull, "", with);
    if(kits.empty())
    {
        gMessageLib->SendSystemMessage(say("no_kits"), player);
        return false;
    }
    gContainerManager->deleteObject(std::get<2>(kits.front()), player->getInventory());
    flyer.rooms->breached = false;
    LOG(INFO) << "Player " << player->getId() << " patches the hull of ship " << flyer.ship->getId();
    gMessageLib->SendSystemMessage(say("fix_hull"), player);
    return true;
}
