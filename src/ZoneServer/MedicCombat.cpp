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

#include "MedicManager.h"

#include <algorithm>
#include <vector>

#include "CombatManager.h"
#include "Ham.h"
#include "LastingManager.h"
#include "Medicine.h"
#include "MedicTexts.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerObject.h"
#include "Sight.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"

// What combat medics throw at their enemies (docs/MEDICINE.md, "Poison and disease").

using ::common::HealingOrder;
using ::common::LastingKind;
using namespace medic;

namespace
{

// The client's texts (healing_response, healing) for the two.
const struct Harm
{
    LastingKind kind;
    const char* self;       // "Trying to poison yourself?"
    const char* mayNot;     // "You may not poison that target."
    const char* cannot;     // "You cannot poison that."
    const char* applies;
    const char* applied;
} kHarms[] = {
    { LastingKind::Poison, "healing_response_94", "healing_response_95", "cannot_poison", "apply_poison_self", "apply_poison_other" },
    { LastingKind::Disease, "healing_response_97", "healing_response_98", "cannot_disease", "apply_disease_self", "apply_disease_other" },
};

const char* const kStatOfBar[] = { "health", "strength", "constitution", "action", "quickness", "stamina", "mind", "focus", "willpower" };

bool suffersFrom(CreatureObject* target, LastingKind kind, const std::string& source)
{
    const auto& list = target->getLasting();
    return std::any_of(list.begin(), list.end(), [&] (const ::common::Lasting& one) { return one.kind == kind && one.source == source; });
}

} // namespace

//=============================================================================
//
// /applyPoison (Novice Combat Medic), /applyDisease (Ranged Healing Distance II). Whoever is hit by it, or only resists it, fights
// the medic from then on ("Players now get a TEF when using DoTs": notes, 16 December 2003).
//

uint64 MedicManager::apply(PlayerObject* medic, LastingKind kind, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
    const Harm& harm = kind == LastingKind::Poison ? kHarms[0] : kHarms[1];
    if (!medic->verifyAbility(command->mAbilityCrc))
    {
        tell(medic, "healing_response", "cannot_heal");
        return 0;
    }
    if (medic->checkPlayerCustomFlag(PlayerCustomFlag_InjuryTreatment))
    {
        tell(medic, "healing_response", "healing_must_wait");
        return 0;
    }
    CreatureObject* target = !order.patient.empty() ? _named(medic, order)
        : dynamic_cast<CreatureObject*>(order.target ? gWorldManager->getObjectById(order.target) : medic->getTarget());
    if (!target || target == medic || !gCombatManager->canFight(medic, target))
    {
        tell(medic, "healing_response", target == medic ? harm.self : harm.mayNot);
        return 0;
    }
    if (!LastingManager::canSuffer(target, kind))
    {
        tell(medic, "healing", harm.cannot);
        return 0;
    }

    // The command takes the strongest that reaches so far, first of those that aren't on the target yet, single ones before
    // area ones: our own choice.
    const double distance = CombatManager::betweenBodies(medic, target);
    Medicine* pack = clicked;
    Medicine* tooDifficult = nullptr;
    bool tooFar = false;
    for (int round = 0; !pack && round < 4; ++round)
    {
        pack = _findPack(medic, [&] (const Medicine* each) {
            if (!each->applies(kind) || (!order.stat.empty() && (each->getDotBar() < 0 || order.stat != kStatOfBar[each->getDotBar()])))
            {
                return false;
            }
            const bool reaches = _throws(medic, each) >= distance;
            tooFar = tooFar || !reaches;
            return reaches && each->isAreaPoison() == (round % 2 == 1) && (round > 1 || !suffersFrom(target, kind, each->getDotSource()));
        }, tooDifficult);
    }
    if (!pack && tooFar && !tooDifficult)
    {
        tell(medic, "error_message", "target_out_of_range");
        return 0;
    }
    if (!pack || pack->getDotBar() < 0 || pack->getDotDuration() <= 0)
    {
        _tellNoPack(medic, tooDifficult);
        return 0;
    }
    if (_throws(medic, pack) < distance)
    {
        tell(medic, "error_message", "target_out_of_range");
        return 0;
    }
    if (!Sight::canSee(medic, target))
    {
        tell(medic, "healing", "no_line_of_sight");
        return 0;
    }
    const Treatment treatment = kind == LastingKind::Poison ? Treatment::ApplyPoison : Treatment::ApplyDisease;
    const int32 strength = _heals(target, treatment, pack->getDotPower(), medic->getSkillModValue(SMod_combat_medic_effectiveness), 0);
    if (strength <= 0)
    {
        tell(medic, "error_message", "wrong_state");
        return 0;
    }
    // "Force the player to standing before performing a ranged healing action" (notes, 8 October 2003)
    if (!medic->states.checkPosture(CreaturePosture_Upright))
    {
        if (gCombatManager->dizzyFalls(medic, command->mDefaultTime))
        {
            return 0;
        }
        gStateManager.setCurrentPostureState(medic, CreaturePosture_Upright);
    }
    if (!_pay(medic, treatment))
    {
        return 0;
    }

    // "Radius of effect for the AoE (emanating from target)", "Area of effect abilities do not hit incapacitated/dead targets"
    // (wiki, Apply Poison): everybody the medic may fight, in the target's sight, and nobody else.
    std::vector<uint64> targets(1, target->getId());
    if (pack->isAreaPoison())
    {
        ObjectSet around;
        gSpatialIndexManager->getObjectsInRange(target, &around, ObjType_Creature | ObjType_NPC | ObjType_Player, static_cast<float>(pack->getArea()), true);
        for (Object* object : around)
        {
            CreatureObject* other = dynamic_cast<CreatureObject*>(object);
            if (other && other != target && gCombatManager->canFight(medic, other) && LastingManager::canSuffer(other, kind) && Sight::canSee(target, other)
                    && distanceOf(target, other) <= pack->getArea())
            {
                targets.push_back(other->getId());
            }
        }
    }

    LastingCause cause;
    cause.kind = kind;
    cause.bar = static_cast<uint8>(pack->getDotBar());
    cause.strength = strength;
    cause.seconds = static_cast<float>(pack->getDotDuration());
    cause.potency = pack->getDotPotency();
    cause.source = pack->getDotSource();
    std::vector<std::pair<CreatureObject*, uint8> > hits;
    int32 held = 0;
    for (uint64 id : targets)
    {
        CreatureObject* each = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(id));
        if (!each || !gCombatManager->beginFight(medic, each))
        {
            continue;
        }
        tell(medic, "healing", harm.applies, id);
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(each))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("healing", harm.applied, medic->getId(), 0, 0), player);
        }
        const bool holds = gLastingManager->inflict(medic, each, cause);
        held += holds ? 1 : 0;
        hits.push_back(std::make_pair(each, static_cast<uint8>(holds ? CombatManager::Defense_Hit : CombatManager::Defense_Miss)));
    }
    // The flying canister, by how far it goes: the client's throw_grenade_far_area_poison
    const std::string animation = std::string("throw_grenade_") + CombatManager::throwName(static_cast<float>(distance))
        + (pack->isAreaPoison() ? "_area_" : "_") + (kind == LastingKind::Poison ? "poison" : "disease");
    gMessageLib->sendCombatAction(medic, hits, BString(animation.c_str()).getCrc());
    LOG(INFO) << "Combat medic: " << medic->getId() << " throws pack " << pack->getId() << " (" << cause.source << ", " << strength << ", potency "
              << cause.potency << ") at " << targets.size() << ", on " << held << " it holds";
    if (held)
    {
        _experience(medic, treatment, strength * (mRules.figure("dot_experience_each") > 0 ? held : 1));
    }
    pack->use(medic);
    return _startWait(medic, treatment);
}
