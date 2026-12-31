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
#include <cmath>
#include <vector>

#include "Buff.h"
#include "CombatManager.h"
#include "ConsentManager.h"
#include "Ham.h"
#include "Medicine.h"
#include "MedicTexts.h"
#include "ObjectControllerOpcodes.h"
#include "PetObject.h"
#include "PlayerObject.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

// What only doctors do (docs/MEDICINE.md): enhancing, taking states away, bringing back the dead. And dragging, which medics
// learn as well.

using ::common::HealingOrder;
using ::common::LastingKind;
using namespace medic;

namespace
{

// What packs raise or make resistant to. "Buffs are applied in a certain order but that information is currently unknown":
// this one is the proposal of the swganh wiki (Heal Enhance). The title is what is read of it; the client's names for the
// resistances are stat_n:resistance_poison and _disease.
const struct Enhancement
{
    const char*     name;
    const wchar_t*  title;
    uint32          icon;
    int32           bar;        // HamBar_; -1: it makes resistant to `against`
    LastingKind     against;
} kEnhancements[] = {
    { "health",       L"Health",              medical_enhance_health,         HamBar_Health,          LastingKind::Poison },
    { "constitution", L"Constitution",        medical_enhance_constitution,   HamBar_Constitution,    LastingKind::Poison },
    { "strength",     L"Strength",            medical_enhance_strength,       HamBar_Strength,        LastingKind::Poison },
    { "action",       L"Action",              medical_enhance_action,         HamBar_Action,          LastingKind::Poison },
    { "quickness",    L"Quickness",           medical_enhance_quickness,      HamBar_Quickness,       LastingKind::Poison },
    { "stamina",      L"Stamina",             medical_enhance_stamina,        HamBar_Stamina,         LastingKind::Poison },
    { "poison",       L"Poison Resistance",   medical_enhance_poison,         -1,                     LastingKind::Poison },
    { "disease",      L"Disease Resistance",  medical_enhance_disease,        -1,                     LastingKind::Disease },
};

bool isFor(const Medicine* pack, const Enhancement& each)
{
    return each.bar < 0 ? pack->resists(each.against) : pack->getEnhancedBar() == each.bar;
}

// "dizzy, stun, blind and then finally intimidated" (swganh wiki, Heal State), by the names of common::StateName.
const struct HealedState { CreatureState state; const char* name; const wchar_t* title; } kStates[] = {
    { CreatureState_Dizzy,          "dizzy",        L"dizzy" },
    { CreatureState_Stunned,        "stunned",      L"stunned" },
    { CreatureState_Blinded,        "blinded",      L"blinded" },
    { CreatureState_Intimidated,    "intimidated",  L"intimidated" },
};

// After a revival; death doesn't end it, a new clone does.
const char* const kGroggy = "medic.groggy";

std::wstring nameOf(CreatureObject* creature)
{
    std::string name = creature->getFirstName().getAnsi();
    if (name.empty())
    {
        name = "your patient";
    }
    return std::wstring(name.begin(), name.end());
}

void say(CreatureObject* to, const std::wstring& text)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(to))
    {
        gMessageLib->SendSystemMessage(text, player);
    }
}

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

} // namespace

//=============================================================================
//
// /healEnhance (Doctor). "Buffs are applied to a target based on what buff is not currently present on the target ... Buffs only
// begin to overwrite if the player already has all buffs on them from what is available in the player's inventory",
// "Buffs of lower value cannot overwrite buffs of higher strength" (wiki, Heal Enhance).
//

uint64 MedicManager::enhance(PlayerObject* medic, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
    if (!medic->verifyAbility(command->mAbilityCrc))
    {
        tell(medic, "healing_response", "cannot_enhance");
        return 0;
    }
    if (medic->checkPlayerCustomFlag(PlayerCustomFlag_WoundTreatment))
    {
        tell(medic, "healing_response", "enhancement_must_wait");
        return 0;
    }
    if (!order.stat.empty() && std::none_of(std::begin(kEnhancements), std::end(kEnhancements), [&order] (const Enhancement& each) { return order.stat == each.name; }))
    {
        tell(medic, "healing_response", "healing_response_75");
        return 0;
    }
    CreatureObject* patient = _patientOrPet(medic, order, "healing_response_77");
    if (!patient)
    {
        return 0;
    }
    const double place = _placeRating(medic);
    if (place <= 0)
    {
        tell(medic, "healing_response", "must_be_in_hospital");
        return 0;
    }
    if (!_reaches(medic, patient, _reach()))
    {
        return 0;
    }

    Medicine* pack = nullptr;
    Medicine* tooDifficult = nullptr;
    const Enhancement* what = nullptr;
    Buff buff;
    int32 before = 0;       // what is already there of it
    bool any = false;
    const int32 skill = medic->getSkillModValue(SMod_healing_wound_treatment);
    for (const Enhancement& each : kEnhancements)
    {
        if (clicked ? !isFor(clicked, each) : !order.stat.empty() && order.stat != each.name)
        {
            continue;
        }
        Medicine* own = clicked ? clicked : _findPack(medic, [&each] (const Medicine* one) { return isFor(one, each); }, tooDifficult);
        if (!own)
        {
            continue;
        }
        any = true;
        const bool raises = each.bar >= 0;
        Buff fresh;
        fresh.family = std::string("doctor.") + each.name;
        fresh.same = ::common::SameBuff::StrongerWins;
        fresh.strength = _heals(patient, raises ? Treatment::EnhancePack : Treatment::ResistPack, own->getPower(), skill, place);
        fresh.icon = each.icon;
        fresh.lasts = static_cast<uint64>(std::max(raises ? own->getEnhanceDuration() : own->getResistDuration(), 0)) * 1000;
        const std::string amount = std::string(raises ? "attr_" : "medical_resist_") + each.name;
        fresh.amounts[amount] = fresh.strength;
        if (!raises && own->getAbsorption() > 0)
        {
            fresh.amounts[std::string("medical_absorb_") + each.name] = own->getAbsorption();
        }
        int32 running = 0;
        for (const Buff& other : patient->getBuffs())
        {
            running = other.family == fresh.family ? other.strength : running;
        }
        if (fresh.strength <= 0 || !fresh.lasts || !patient->takesBuff(fresh) || (pack && (running || !before)))
        {
            continue;
        }
        pack = own;
        what = &each;
        buff = fresh;
        before = running;
    }
    if (!pack)
    {
        if (any)
        {
            tell(medic, "healing", "no_attrib_to_buff", patient->getId());
        }
        else
        {
            _tellNoPack(medic, tooDifficult);
        }
        return 0;
    }
    const Treatment treatment = what->bar >= 0 ? Treatment::EnhancePack : Treatment::ResistPack;
    if (!_pay(medic, treatment))
    {
        return 0;
    }

    // healing_response: you_enhance or you_reapply, posessive, enhances_your or reapplies_your, by, enhancement
    const std::wstring thing = std::wstring(what->title) + (what->bar < 0 ? L"." : before ? L" enhancement."
        : L" by " + std::to_wstring(buff.strength) + L".");
    if (medic == patient)
    {
        say(medic, (before ? L"You re-apply your " : L"You enhance your ") + thing);
    }
    else
    {
        say(medic, (before ? L"You re-apply " : L"You enhance ") + nameOf(patient) + L"'s " + thing);
        say(patient, nameOf(medic) + (before ? L" re-applies your " : L" enhances your ") + thing);
    }
    if (what->bar >= 0)
    {
        _tellFatigue(medic, patient);
    }
    showHealing(medic, patient, "clienteffect/healing_healenhance.cef");
    LOG(INFO) << "Healing: " << medic->getId() << " uses pack " << pack->getId() << " on " << patient->getId() << ", place " << place;
    patient->addBuff(buff);
    // For what there is more than before: nobody learns by giving the same again and again. And only on people, as with stimpacks.
    if (medic != patient && dynamic_cast<PlayerObject*>(patient))
    {
        _experience(medic, treatment, std::max(buff.strength - before, 0));
    }
    pack->use(medic);
    return _startWait(medic, treatment);
}

//=============================================================================
//
// /healState (Novice Doctor): one state, one use. "Effectiveness on these items does not matter", "These skills have a
// range of 6m and are on the treat injury speed modifier" (wiki, Heal State).
//

uint64 MedicManager::healState(PlayerObject* medic, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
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
    CreatureObject* patient = _patientOrPet(medic, order, "healing_response_73");
    if (!patient || !_reaches(medic, patient, _reach()))
    {
        return 0;
    }
    const bool isSelf = medic == patient;
    const HealedState* found = nullptr;
    Medicine* pack = nullptr;
    Medicine* tooDifficult = nullptr;
    bool any = false;
    for (const HealedState& each : kStates)
    {
        if ((clicked ? clicked->getHealedState() != static_cast<uint64>(each.state) : !order.stat.empty() && order.stat != each.name)
                || !patient->states.checkState(each.state))
        {
            continue;
        }
        any = true;
        pack = clicked ? clicked : _findPack(medic, [&each] (const Medicine* one) { return one->getHealedState() == static_cast<uint64>(each.state); }, tooDifficult);
        if (pack)
        {
            found = &each;
            break;
        }
    }
    if (!any)
    {
        const bool named = clicked || !order.stat.empty();
        tell(medic, named ? "healing_response" : "healing", !named ? "no_state_to_heal" : isSelf ? "healing_response_72" : "healing_response_74", patient->getId());
        return 0;
    }
    if (!pack)
    {
        _tellNoPack(medic, tooDifficult);
        return 0;
    }
    if (!_pay(medic, Treatment::StatePack))
    {
        return 0;
    }
    _tellScripts(medic, patient);
    // you_remove, state_from, state_from_yourself, removes_the, state_from_you
    if (isSelf)
    {
        say(medic, std::wstring(L"You remove the ") + found->title + L" state from yourself.");
    }
    else
    {
        say(medic, std::wstring(L"You remove the ") + found->title + L" state from " + nameOf(patient) + L".");
        say(patient, nameOf(medic) + L" removes the " + found->title + L" state from you.");
    }
    showHealing(medic, patient, "clienteffect/healing_healstate.cef");
    LOG(INFO) << "Healing: " << medic->getId() << " uses pack " << pack->getId() << " on " << patient->getId() << ", " << found->name;
    gCombatManager->endState(patient, found->state);
    pack->use(medic);
    return _startWait(medic, Treatment::StatePack);
}

//=============================================================================
//
// Whether somebody has given him leave to bring him back or to pull him about: "that your patient is ... either in your group or has
// given you /consent" (wiki, Revive Player; Drag Incapacitated Player).
//

bool MedicManager::_hasLeave(PlayerObject* medic, PlayerObject* patient)
{
    return (medic->getGroupId() && medic->getGroupId() == patient->getGroupId()) || gConsentManager->has(patient->getId(), medic->getId());
}

// Whom a doctor or a medic means who lies there: named, or whoever was targeted.
CreatureObject* MedicManager::_fallen(PlayerObject* medic, const HealingOrder& order)
{
    return order.patient.empty() ? dynamic_cast<CreatureObject*>(order.target ? gWorldManager->getObjectById(order.target) : medic->getTarget())
        : _named(medic, order);
}

//=============================================================================
//
// /revivePlayer (Doctor, Wound Treatment IV) with a resuscitation kit: "not cloned yet", "Players no buffs, however their
// stomach filling remains" (wiki, Revive Player). He comes back where he lies, as open to attacks as he was, and owes nothing
// for his death.
//

uint64 MedicManager::revive(PlayerObject* medic, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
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
    CreatureObject* fallen = _fallen(medic, order);
    PlayerObject* patient = dynamic_cast<PlayerObject*>(fallen);
    if (!patient || !patient->isConnected())
    {
        tell(medic, "healing_response", fallen && !patient ? "healing_response_a3" : "cannot_resuscitate_no_target");
        return 0;
    }
    if (!patient->isDead())
    {
        tell(medic, "healing_response", "healing_response_a4");
        return 0;
    }
    if (!_hasLeave(medic, patient))
    {
        tell(medic, "healing_response", "must_be_grouped");
        return 0;
    }
    if (!_mayHelp(medic, patient, true) || !_reaches(medic, patient, _reach()))
    {
        return 0;
    }
    if (patient->diedAt() + static_cast<uint64>(mRules.figure("revive_minutes") * 60000) < now())
    {
        tell(medic, "healing_response", "too_dead_to_resuscitate");
        return 0;
    }
    Medicine* tooDifficult = nullptr;
    Medicine* pack = clicked ? clicked : _findPack(medic, [] (const Medicine* one) { return one->isResuscitationKit(); }, tooDifficult);
    if (!pack)
    {
        if (tooDifficult)
        {
            _tellNoPack(medic, tooDifficult);
        }
        else
        {
            tell(medic, "healing_response", "cannot_resuscitate_kit");
        }
        return 0;
    }
    if (!_pay(medic, Treatment::Revive))
    {
        return 0;
    }
    _tellScripts(medic, patient);
    showHealing(medic, patient, "clienteffect/healing_healdamage.cef");
    patient->revive(0);

    // The wounds first: what is healed of the damage can be more then.
    Ham* ham = patient->getHam();
    const auto roll = [] { return gRandom->getRand() % 10000 / 10000.0; };
    int32 wounds = 0, points = 0;
    for (uint8 bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
    {
        const int32 has = ham->getPropertyValue(bar, HamProperty_Wounds);
        const int32 healed = has > 0 ? std::min(has, static_cast<int32>(mRules.heals(Treatment::ReviveWounds, { static_cast<double>(has), 0, 0, 0, roll() }))) : 0;
        if (healed > 0)
        {
            ham->updatePropertyValue(bar, HamProperty_Wounds, -healed);
            wounds += healed;
        }
    }
    for (uint8 bar : kMainPoolBars)
    {
        const int32 most = ham->getPropertyValue(bar, HamProperty_MaxHitpoints);
        const int32 healed = static_cast<int32>(mRules.heals(Treatment::Revive, { static_cast<double>(most), 0, 0, 0, roll() }));
        if (healed > 0)
        {
            ham->updatePropertyValue(bar, HamProperty_CurrentHitpoints, healed);
            points += healed;
        }
    }

    // "The grogginess timer can be stacked however through multiple resuscitation"
    const int32 weaker = static_cast<int32>(mRules.figure("groggy_stats"));
    uint64 lasts = static_cast<uint64>(mRules.figure("groggy_seconds") * 1000);
    for (const Buff& other : patient->getBuffs())
    {
        lasts += other.family == kGroggy && other.ends > now() ? other.ends - now() : 0;
    }
    patient->endBuffsOf(kGroggy);
    if (weaker > 0 && lasts)
    {
        Buff groggy;
        groggy.family = kGroggy;
        groggy.strength = -weaker;
        groggy.lasts = lasts;
        groggy.outlivesDeath = true;
        for (const char* stat : { "attr_health", "attr_strength", "attr_constitution", "attr_action", "attr_quickness", "attr_stamina",
                                  "attr_mind", "attr_focus", "attr_willpower" })
        {
            groggy.amounts[stat] = -weaker;
        }
        patient->addBuff(groggy);
    }
    LOG(INFO) << "Healing: " << medic->getId() << " revives " << patient->getId() << " with pack " << pack->getId() << ", " << points << " points and "
              << wounds << " wounds, groggy for " << lasts / 1000 << " s";
    _experience(medic, Treatment::Revive, points);
    _experience(medic, Treatment::ReviveWounds, wounds);
    pack->use(medic);
    return _startWait(medic, Treatment::Revive);
}

//=============================================================================
//
// /dragIncapacitatedPlayer (Medic, Injury Treatment Speed II): "Allows you to drag a fallen player to your location." "This means
// that you can only drag a player in the same cases that you could heal him" (notes, 16 December 2003). Not in buildings, nor
// in or out of one (the client's corpse_drag_inside, corpse_drag_into).
//

bool MedicManager::drag(PlayerObject* medic, const ObjectControllerCmdProperties* command, const HealingOrder& order)
{
    if (!medic->verifyAbility(command->mAbilityCrc))
    {
        tell(medic, "healing_response", "healing_response_a9");
        return false;
    }
    CreatureObject* fallen = _fallen(medic, order);
    PlayerObject* patient = dynamic_cast<PlayerObject*>(fallen);
    const char* why = !fallen ? "healing_response_a5" : !patient ? "healing_response_a6"
        : patient == medic || (!patient->isDead() && !patient->isIncapacitated()) ? "healing_response_a7" : !_hasLeave(medic, patient) ? "healing_response_b4" : nullptr;
    if (why)
    {
        tell(medic, "healing_response", why);
        return false;
    }
    if (!_mayHelp(medic, patient, true))
    {
        return false;
    }
    if (medic->getParentId() || patient->getParentId())
    {
        tell(medic, "error_message", patient->getParentId() ? "corpse_drag_inside" : "corpse_drag_into");
        return false;
    }
    const glm::vec3 to = medic->mPosition, from = patient->mPosition;
    const double most = mRules.figure("drag_range"), height = mRules.figure("drag_height");
    if (glm::distance(glm::vec2(to.x, to.z), glm::vec2(from.x, from.z)) > most)
    {
        tell(medic, "healing_response", "healing_response_b1", 0, static_cast<int32>(most));
        return false;
    }
    if (std::abs(to.y - from.y) > height)
    {
        tell(medic, "healing_response", from.y < to.y ? "healing_response_b2" : "healing_response_b3");
        return false;
    }
    tell(medic, "healing_response", "healing_response_b5", patient->getId());
    gMessageLib->sendFlyText(patient, "base_player", "fly_drag");
    LOG(INFO) << "Healing: " << medic->getId() << " drags " << patient->getId();
    patient->updatePosition(0, to);
    return true;
}
