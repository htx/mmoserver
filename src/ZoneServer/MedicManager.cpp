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
#include "DroidManager.h"

#include <algorithm>
#include <cmath>
#include <vector>

#include "Buff.h"
#include "CampRegion.h"
#include "CellObject.h"
#include "CombatManager.h"
#include "CraftingSession.h"
#include "Faction.h"
#include "InjuryTreatmentEvent.h"
#include "Inventory.h"
#include "LastingManager.h"
#include "Medicine.h"
#include "ObjectController.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "PlayerStructure.h"
#include "QuickHealInjuryTreatmentEvent.h"
#include "RadialMenu.h"
#include "Sight.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "StructureManager.h"
#include "Trade.h"
#include "UIManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "WoundTreatmentEvent.h"
#include "Common/FactionRules.h"
#include "MessageLib/MessageLib.h"
#include "Utils/rand.h"

using ::common::HealingOrder;
using ::common::LastingKind;
using ::common::OutOfBand;

bool			MedicManager::mInsFlag = false;
MedicManager*	MedicManager::mSingleton = NULL;

namespace
{

// The six stats whose wounds medicine heals, and the client's texts for them (healing_response):
// to the healer about himself, about somebody else, and to the patient.
const struct WoundTexts { uint8 bar; const char* name; const char* self; const char* other; const char* patient; } kWounds[] = {
    { HamBar_Health,        "health",       "healing_response_49", "healing_response_52", "healing_response_55" },
    { HamBar_Strength,      "strength",     "healing_response_19", "healing_response_31", "healing_response_40" },
    { HamBar_Constitution,  "constitution", "healing_response_20", "healing_response_32", "healing_response_41" },
    { HamBar_Action,        "action",       "healing_response_50", "healing_response_53", "healing_response_56" },
    { HamBar_Quickness,     "quickness",    "healing_response_21", "healing_response_33", "healing_response_42" },
    { HamBar_Stamina,       "stamina",      "healing_response_22", "healing_response_34", "healing_response_43" },
};

void tell(PlayerObject* player, const char* table, const char* text, uint64 about = 0, int32 number = 0)
{
    gMessageLib->SendSystemMessage(OutOfBand(table, text, 0, about, 0, number), player);
}

// "%NO heals you for %DI ..."
void tellPatient(PlayerObject* patient, const char* text, PlayerObject* medic, int32 number)
{
    gMessageLib->SendSystemMessage(OutOfBand("healing_response", text, 0, 0, medic->getId(), number), patient);
}

// Some of the client's texts are only parts of a sentence, "You apply first aid to " and " applies
// first aid to you.": the server has to put the name to them.
void tellWithName(PlayerObject* player, const wchar_t* before, PlayerObject* named, const wchar_t* after)
{
    const std::string name = named->getFirstName().getAnsi();
    gMessageLib->SendSystemMessage(before + std::wstring(name.begin(), name.end()) + after, player);
}

int32 woundsOf(PlayerObject* player, uint8 bar)
{
    return player->getHam()->getPropertyValue(bar, HamProperty_Wounds);
}

const ObjectControllerCmdProperties* commandOf(uint32 opcode)
{
    const auto found = gObjControllerCmdPropertyMap.find(opcode);
    return found == gObjControllerCmdPropertyMap.end() ? nullptr : found->second;
}

// The building he is in, NULL outdoors.
Object* buildingOf(PlayerObject* player)
{
    const CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
    return cell ? gWorldManager->getObjectById(cell->getParentId()) : nullptr;
}

void showHealing(PlayerObject* medic, PlayerObject* patient, const char* effect)
{
    gMessageLib->sendCreatureAnimation(medic, BString(medic == patient ? "heal_self" : "heal_other"));
    gMessageLib->sendPlayClientEffectObjectMessage(effect, "", patient);
}

double distanceOf(PlayerObject* one, PlayerObject* other)
{
    return glm::distance(one->getWorldPosition(), other->getWorldPosition());
}

// What is missing of health, action or mind. In a spice's downer the wounds can be larger than the
// maximum: that isn't less than nothing.
int32 missingOf(HamProperty& pool)
{
    return std::max(pool.getModifiedHitPoints() - pool.getCurrentHitPoints(), 0);
}

bool isHurt(PlayerObject* player)
{
    return missingOf(player->getHam()->mHealth) || missingOf(player->getHam()->mAction);
}

// Commands and texts (healing_response) of what helps against the kinds of damage over time but
// bleeding: nobody to treat; he hasn't got it, about himself and about others; done to himself, to others
// ("before NAME."), by others ("NAME after"); the effect.
const struct CureTexts { LastingKind kind; uint32 opcode; const char* notFound; const char* notSelf; const char* notOther; const char* self;
    const wchar_t* before; const wchar_t* beforeEnd; const wchar_t* after; const char* effect; } kCures[] = {
    // blanket, you_suppress_flames, covers_you
    { LastingKind::Fire, opOCextinguishfire, "healing_response_87", "healing_response_86", "healing_response_88", "blanket",
      L"You attempt to suppress the flames on ", L".", L" covers you in a suppressive blanket.", "" },
    // apply_poison_antidote, applies_poison_antidote and the same for diseases
    { LastingKind::Poison, opOCcurepoison, "healing_response_83", "healing_response_82", "healing_response_84", "poison_antidote_self",
      L"You apply poison antidote to ", L".", L" applies poison antidote to you.", "clienteffect/healing_healstate.cef" },
    { LastingKind::Disease, opOCcuredisease, "healing_response_91", "healing_response_90", "healing_response_92", "disease_antidote_self",
      L"You apply disease antidote to ", L".", L" applies disease antidote to you.", "clienteffect/healing_healstate.cef" },
};

// What packs make resistant to, in the order /healEnhance gives it; the client's name for it is stat_n:resistance_poison.
const struct ResistKind { LastingKind kind; const char* name; const wchar_t* title; uint32 icon; } kResists[] = {
    { LastingKind::Poison,  "poison",   L"Poison Resistance",   medical_enhance_poison },
    { LastingKind::Disease, "disease",  L"Disease Resistance",  medical_enhance_disease },
};

// What a menu offers against damage over time, and the command it stands for.
const struct TreatmentRadial { RadialIdentifier entry; uint32 opcode; LastingKind kind; } kRadials[] = {
    { radId_serverHealFirstAid,     opOCfirstaid,       LastingKind::Bleeding },
    { radId_serverHealCurePoison,   opOCcurepoison,     LastingKind::Poison },
    { radId_serverHealCureDisease,  opOCcuredisease,    LastingKind::Disease },
};

bool isThrown(const Medicine* pack)
{
    return pack->isRangedStimpack() || pack->isAreaStimpack();
}

} // namespace

//=============================================================================

MedicManager::MedicManager(MessageDispatch* dispatch)
{
    Dispatch = dispatch;
}

MedicManager::~MedicManager()
{
}

//=============================================================================
//
// who, and where
//

PlayerObject* MedicManager::_named(PlayerObject* medic, const HealingOrder& order)
{
    PlayerObjectSet near;
    gSpatialIndexManager->getPlayersInRange(medic, &near, true);
    const auto found = std::find_if(near.begin(), near.end(),
        [&order] (PlayerObject* other) { return ::common::SmallLetters(other->getFirstName().getAnsi()) == order.patient; });
    return found == near.end() ? nullptr : *found;
}

//=============================================================================

// Whoever was targeted when the command was given: until it runs, the healer may have targeted somebody else.
PlayerObject* MedicManager::_targeted(PlayerObject* medic, const HealingOrder& order)
{
    return dynamic_cast<PlayerObject*>(order.target ? gWorldManager->getObjectById(order.target) : medic->getTarget());
}

//=============================================================================

PlayerObject* MedicManager::_patient(PlayerObject* medic, const HealingOrder& order, const char* notFound)
{
    if (order.patient == "self" || order.patient == ::common::SmallLetters(medic->getFirstName().getAnsi()))
    {
        return medic;
    }
    const bool named = !order.patient.empty();
    PlayerObject* patient = named ? _named(medic, order) : _targeted(medic, order);
    if (patient && patient->isDead())
    {
        patient = nullptr;
    }
    if (order.notSelf && patient == medic)
    {
        patient = nullptr;
    }
    if (patient && (patient == medic || _mayHelp(medic, patient, named || order.notSelf)))
    {
        return patient;
    }
    if (named || order.notSelf)
    {
        if (!patient)
        {
            tell(medic, "healing_response", notFound);
        }
        return nullptr;
    }
    // "If the player attempts to heal an illegal target with /healDamage, the command will
    // default to the player" (notes, 29 June 2004).
    return medic;
}

//=============================================================================

const char* MedicManager::_mayNotHelp(PlayerObject* medic, PlayerObject* patient)
{
    if (areDueling(medic, patient))
    {
        return "pvp_no_help";
    }
    // "Medics and Doctors of one faction cannot heal members of the
    // opposing faction" (An Empire Divided, p. 380); one on leave is
    // not known as a member (the 2004 guide, p. 167).
    const std::string side = medic->getFaction().getAnsi();
    const std::string otherSide = patient->getFaction().getAnsi();
    const bool enemies = ::common::IsFactionMember(side) && ::common::IsFactionMember(otherSide) && side != otherSide
        && medic->getFactionStatus() != ::common::kFactionOnLeave && patient->getFactionStatus() != ::common::kFactionOnLeave;
    return enemies || medic->getPvPStatus() != patient->getPvPStatus() ? "pvp_no_help" : nullptr;
}

//=============================================================================

bool MedicManager::_mayHelp(PlayerObject* medic, PlayerObject* patient, bool named)
{
    const char* why = _mayNotHelp(medic, patient);
    // his target in a duel is his opponent: he means himself
    if (why && (named || !areDueling(medic, patient)))
    {
        tell(medic, "healing", why);
    }
    return !why;
}

//=============================================================================

double MedicManager::_reach() const
{
    return gWorldConfig->getConfiguration<float>("Player_heal_distance", 6.0f);
}

double MedicManager::_throws(PlayerObject* medic, const Medicine* pack)
{
    return mRules.healingRange(pack->getRange(), medic->getSkillModValue(SMod_healing_range));
}

//=============================================================================

bool MedicManager::_reaches(PlayerObject* medic, PlayerObject* patient, double range)
{
    if (medic == patient)
    {
        return true;
    }
    if (distanceOf(medic, patient) > range)
    {
        tell(medic, "error_message", "target_out_of_range");
        return false;
    }
    // "it is no longer possible to perform healing actions on targets outside of a building if
    // you are inside it (or vice versa)" (notes, 16 December 2003), through no door either
    if (buildingOf(medic) != buildingOf(patient) || !Sight::canSee(medic, patient))
    {
        tell(medic, "healing", "no_line_of_sight");
        return false;
    }
    return true;
}

//=============================================================================
//
// "An area of effect component to the items will apply the stimpack effect to all friendly targets
// within an area surrounding the target" (swganh wiki, Area Stimpack Usage). Friendly is whoever
// the healer could heal by himself; not through walls, seen from the patient.
//

std::vector<PlayerObject*> MedicManager::_around(PlayerObject* medic, PlayerObject* patient, double area)
{
    PlayerObjectSet near;
    gSpatialIndexManager->getPlayersInRange(patient, &near, true);
    std::vector<PlayerObject*> around;
    for (PlayerObject* other : near)
    {
        if (!other->isDead() && other->isConnected() && distanceOf(patient, other) <= area && (other == medic || !_mayNotHelp(medic, other))
                && buildingOf(patient) == buildingOf(other) && Sight::canSee(patient, other))
        {
            around.push_back(other);
        }
    }
    return around;
}

//=============================================================================

// "Medical centers and scout camps overwrite droid bonuses"; his droid counts where it is better, so a weak one takes
// nothing away. Not in the cantinas ("Droid Medical Module Usage", swganh wiki).
double MedicManager::_placeRating(PlayerObject* medic)
{
    const double place = _placeAround(medic);
    Object* building = medic->getParentId() ? buildingOf(medic) : NULL;
    if (building && !dynamic_cast<PlayerStructure*>(building) && strstr(building->getModelString().getAnsi(), "cantina"))
    {
        return place;
    }
    return std::max(place, gDroidManager->medicalPlace(medic));
}

double MedicManager::_placeAround(PlayerObject* medic)
{
    if (medic->getParentId())
    {
        Object* building = buildingOf(medic);
        PlayerStructure* structure = dynamic_cast<PlayerStructure*>(building);
        return building ? mRules.placeRating(structure && structure->getOwner() ? HealingSite::PlayerBuilding : HealingSite::Building,
                                             building->getModelString().getAnsi()) : 0;
    }
    if (const auto region = gSpatialIndexManager->findRegionAt(medic->getWorldPosition(), Region_Camp))
    {
        Object* camp = gWorldManager->getObjectById(std::static_pointer_cast<CampRegion>(region)->getCamp());
        return camp ? mRules.placeRating(HealingSite::Camp, camp->getModelString().getAnsi()) : 0;
    }
    return mRules.placeRating(HealingSite::Outdoors, "");
}

//=============================================================================
//
// with what
//

Medicine* MedicManager::_findPack(PlayerObject* medic, const std::function<bool(const Medicine*)>& willDo, Medicine*& tooDifficult)
{
    Medicine* best = nullptr;
    Inventory* inventory = dynamic_cast<Inventory*>(medic->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    if (!inventory)
    {
        return nullptr;
    }
    for (uint64 id : *inventory->getObjects())
    {
        Medicine* pack = dynamic_cast<Medicine*>(gWorldManager->getObjectById(id));
        if (!pack || !willDo(pack) || pack->getPower() <= 0 || medic->getTrade()->isOffered(pack))
        {
            continue;
        }
        if (pack->getSkillRequired() > medic->getSkillModValue(pack->getSkillAsked()))
        {
            if (!tooDifficult || pack->getSkillRequired() < tooDifficult->getSkillRequired())
            {
                tooDifficult = pack;
            }
        }
        else if (!best || pack->getPower() > best->getPower())
        {
            best = pack;
        }
    }
    return best;
}

//=============================================================================
//
// "The command will select between ranged and small stimpacks depending on your distance to the
// patient. If the player is beyond 6 meters ... the default action will be to use a stimpack with
// range ability" (swganh wiki, Ranged Stimpack Usage). Who has no small one throws, also near
// by; an area stimpack is the last he takes: our own choice.
//

Medicine* MedicManager::_findStimpack(PlayerObject* medic, double distance)
{
    // too difficult: of those for near by, of those he throws
    Medicine* atHand = nullptr;
    Medicine* thrown = nullptr;
    Medicine* pack = distance > _reach() ? nullptr : _findPack(medic, [] (const Medicine* each) { return each->isStimpack(); }, atHand);
    if (!pack)
    {
        pack = _findPack(medic, [&] (const Medicine* each) { return each->isRangedStimpack() && _throws(medic, each) >= distance; }, thrown);
    }
    if (!pack)
    {
        pack = _findPack(medic, [&] (const Medicine* each) { return each->isAreaStimpack() && _throws(medic, each) >= distance; }, thrown);
    }
    if (pack)
    {
        return pack;
    }
    if (!atHand && !thrown && distance > _reach())
    {
        tell(medic, "error_message", "target_out_of_range");
        return nullptr;
    }
    _tellNoPack(medic, atHand ? atHand : thrown);
    return nullptr;
}

//=============================================================================

void MedicManager::_tellNoPack(PlayerObject* medic, const Medicine* tooDifficult)
{
    if (!tooDifficult)
    {
        tell(medic, "healing_response", "healing_response_60");
        return;
    }
    // "You must have a %TO value of at least %DI."
    gMessageLib->SendSystemMessage(OutOfBand("healing", "insufficient_skill_heal", "", "", "", "", "stat_n",
        tooDifficult->getSkillAsked() == SMod_combat_healing_ability ? "combat_healing_ability" : "healing_ability",
        tooDifficult->getSkillRequired()), medic);
}

//=============================================================================

bool MedicManager::_mayAct(PlayerObject* medic, const ObjectControllerCmdProperties* command) const
{
    return (command->mPostureMask & (1ull << medic->states.getPosture())) && !medic->states.checkStatesEither(command->mStates);
}

//=============================================================================

void MedicManager::usePack(PlayerObject* medic, Medicine* pack, const HealingOrder& order)
{
    const auto cure = std::find_if(std::begin(kCures), std::end(kCures), [pack] (const CureTexts& each) { return pack->cures(each.kind); });
    const bool cures = cure != std::end(kCures);
    const bool wounds = pack->getWoundBar() >= 0;
    const bool resists = pack->resists(LastingKind::Poison) || pack->resists(LastingKind::Disease);
    const ObjectControllerCmdProperties* command = commandOf(cures ? cure->opcode : resists ? static_cast<uint32>(opOChealenhance)
        : wounds ? opOChealwound : opOChealdamage);
    if (!command || (!cures && !wounds && !resists && !pack->isStimpack() && !isThrown(pack)))
    {
        return;
    }
    if (!_mayAct(medic, command) || !CraftingSession::isCarried(medic, pack) || medic->getTrade()->isOffered(pack))
    {
        tell(medic, "error_message", "wrong_state");
        return;
    }
    // one without values, from before migration 183
    if (pack->getPower() <= 0)
    {
        _tellNoPack(medic, nullptr);
        return;
    }
    if (pack->getSkillRequired() > medic->getSkillModValue(pack->getSkillAsked()))
    {
        _tellNoPack(medic, pack);
        return;
    }
    if (cures)
    {
        this->cure(medic, cure->kind, command, order, pack);
    }
    else if (wounds)
    {
        healWound(medic, Treatment::WoundPack, command, order, pack);
    }
    else if (resists)
    {
        enhance(medic, command, order, pack);
    }
    else
    {
        healDamage(medic, Treatment::Stimpack, command, order, pack);
    }
}

//=============================================================================
//
// what it costs and what it brings
//

bool MedicManager::_pay(PlayerObject* medic, Treatment treatment)
{
    HealingCost cost;
    Ham* ham = medic->getHam();
    if (!mRules.healingCost(treatment, ham->getBattleFatigue(), cost))
    {
        tell(medic, "error_message", "wrong_state");
        return false;
    }
    if (!ham->checkMainPools(0, 0, cost.mind))
    {
        tell(medic, "healing_response", "not_enough_mind");
        return false;
    }
    ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -cost.mind);
    // also when he had just enough mind, and hardly any is left
    ham->addWounds(HamBar_Mind, cost.mindWounds);
    ham->addWounds(HamBar_Focus, cost.wounds);
    ham->addWounds(HamBar_Willpower, cost.wounds);
    if (cost.fatigue)
    {
        ham->updateBattleFatigue(cost.fatigue, true);
    }
    return true;
}

//=============================================================================

int32 MedicManager::_heals(PlayerObject* patient, Treatment treatment, int32 power, int32 skill, double place)
{
    Healing healing;
    healing.power = power;
    healing.skill = skill;
    healing.place = place;
    healing.fatigue = patient->getHam()->getBattleFatigue();
    healing.roll = gRandom->getRand() % 10000 / 10000.0;
    return static_cast<int32>(mRules.heals(treatment, healing));
}

//=============================================================================

void MedicManager::_tellFatigue(PlayerObject* medic, PlayerObject* patient)
{
    const int32 fatigue = patient->getHam()->getBattleFatigue();
    if (fatigue <= 250)
    {
        return;
    }
    if (medic == patient)
    {
        tell(medic, "healing", fatigue > 750 ? "shock_effect_high" : fatigue > 500 ? "shock_effect_medium" : "shock_effect_low");
    }
    else
    {
        // (so it is spelled in the client's table)
        tell(patient, "healing", fatigue > 750 ? "shock_effec_high_target" : fatigue > 500 ? "shock_effect_medium_target" : "shock_effect_low_target");
    }
}

//=============================================================================

void MedicManager::_experience(PlayerObject* medic, Treatment treatment, int32 healed)
{
    const int32 xp = static_cast<int32>(mRules.healingExperience(treatment, healed));
    if (xp > 0)
    {
        gSkillManager->addExperience(XpType_medical, xp, medic);
    }
}

//=============================================================================
//
// Havla and Ruby Bliel: "a percentage reduction in the healing time between each use of a
// healing item or ability", for a number of heals (swganh wiki, Chef Special Effect Foods). A
// heal whose wait is as short as it gets doesn't count.
//

uint64 MedicManager::_startWait(PlayerObject* medic, Treatment treatment)
{
    // enhancements are on the timer of the wounds (wiki, Heal Enhance)
    const bool wounds = treatment == Treatment::WoundPack || treatment == Treatment::TendWound || treatment == Treatment::ResistPack;
    // "The usage speed of the heal mind ability, disease packs, poison packs, ranged stimpacks and area
    // stimpacks are determined by the player's ranged injury treatment speed" (wiki)
    const bool ranged = treatment == Treatment::RangedStimpack || treatment == Treatment::AreaStimpack || treatment == Treatment::HealMind;
    const int32 speed = medic->getSkillModValue(wounds ? SMod_healing_wound_speed : ranged ? SMod_healing_range_speed : SMod_healing_injury_speed);
    double seconds = mRules.healingWait(treatment, speed, 0);
    if (const int32 less = medic->getBuffAmount("heal_recovery_eff"))
    {
        const double shorter = mRules.healingWait(treatment, speed, less);
        if (shorter < seconds)
        {
            medic->useBuffs("heal_recovery_eff");
            seconds = shorter;
        }
    }
    const uint64 wait = static_cast<uint64>(std::max(seconds, 1.0) * 1000);
    if (wounds)
    {
        medic->getController()->addEvent(new WoundTreatmentEvent(), wait);
        medic->togglePlayerCustomFlagOn(PlayerCustomFlag_WoundTreatment);
    }
    else if (treatment == Treatment::QuickHeal)
    {
        medic->getController()->addEvent(new QuickHealInjuryTreatmentEvent(), wait);
        medic->togglePlayerCustomFlagOn(PlayerCustomFlag_QuickHealInjuryTreatment);
    }
    else
    {
        medic->getController()->addEvent(new InjuryTreatmentEvent(), wait);
        medic->togglePlayerCustomFlagOn(PlayerCustomFlag_InjuryTreatment);
    }
    return wait;
}

//=============================================================================
//
// damage: /healDamage, /tendDamage, /quickHeal; also thrown and all around the patient
//

uint64 MedicManager::healDamage(PlayerObject* medic, Treatment treatment, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
    const bool quick = treatment == Treatment::QuickHeal;
    if (!medic->verifyAbility(command->mAbilityCrc))
    {
        tell(medic, "healing_response", "cannot_heal");
        return 0;
    }
    if (medic->checkPlayerCustomFlag(quick ? PlayerCustomFlag_QuickHealInjuryTreatment : PlayerCustomFlag_InjuryTreatment))
    {
        tell(medic, "healing_response", "healing_must_wait");
        return 0;
    }
    PlayerObject* patient = _patient(medic, order,
        quick ? "healing_response_99" : treatment == Treatment::TendDamage ? "healing_response_a1" : "healing_response_62");
    if (!patient)
    {
        return 0;
    }
    const bool isSelf = medic == patient;

    // an area stimpack may be for those around him
    const bool area = clicked && clicked->isAreaStimpack();
    if (!area && !isHurt(patient))
    {
        tell(medic, "healing", isSelf ? "no_damage_to_heal_self" : "no_damage_to_heal_target", patient->getId());
        return 0;
    }

    Medicine* pack = clicked;
    if (treatment == Treatment::Stimpack && !pack && !(pack = _findStimpack(medic, distanceOf(medic, patient))))
    {
        return 0;
    }
    const bool thrown = pack && isThrown(pack);
    if (thrown)
    {
        treatment = pack->isAreaStimpack() ? Treatment::AreaStimpack : Treatment::RangedStimpack;
    }
    if (!_reaches(medic, patient, thrown ? _throws(medic, pack) : _reach()))
    {
        return 0;
    }

    struct Healed { PlayerObject* who; int32 health; int32 action; };
    std::vector<Healed> patients;
    std::vector<PlayerObject*> around;
    if (treatment == Treatment::AreaStimpack)
    {
        around = _around(medic, patient, pack->getArea());
    }
    around.insert(around.begin(), patient);
    const int32 skill = medic->getSkillModValue(thrown ? SMod_combat_medic_effectiveness : SMod_healing_injury_treatment);
    const double place = _placeRating(medic);
    for (PlayerObject* who : around)
    {
        if (!isHurt(who))
        {
            continue;
        }
        const int32 health = std::min(_heals(who, treatment, pack ? pack->getHealthHeal() : 0, skill, place), missingOf(who->getHam()->mHealth));
        const int32 action = std::min(_heals(who, treatment, pack ? pack->getActionHeal() : 0, skill, place), missingOf(who->getHam()->mAction));
        if (health < 0 || action < 0)
        {
            tell(medic, "error_message", "wrong_state");
            return 0;
        }
        patients.push_back({ who, health, action });
    }
    if (patients.empty())
    {
        tell(medic, "healing", isSelf ? "no_damage_to_heal_self" : "no_damage_to_heal_target", patient->getId());
        return 0;
    }
    // "Force the player to standing before performing a ranged healing action" (notes, 8 October 2003);
    // who is dizzy may fall instead
    if (thrown && !medic->states.checkPosture(CreaturePosture_Upright))
    {
        if (gCombatManager && gCombatManager->dizzyFalls(medic, command->mDefaultTime))
        {
            return 0;
        }
        gStateManager.setCurrentPostureState(medic, CreaturePosture_Upright);
    }
    if (!_pay(medic, treatment))
    {
        return 0;
    }

    if (thrown && !isSelf)
    {
        gMessageLib->sendCreatureAnimation(medic, BString("throw"));
    }
    else
    {
        gMessageLib->sendCreatureAnimation(medic, BString(isSelf ? "heal_self" : "heal_other"));
    }
    if (pack)
    {
        LOG(INFO) << "Healing: " << medic->getId() << " uses pack " << pack->getId() << " on " << patients.size();
    }
    int32 others = 0;
    for (const Healed& healed : patients)
    {
        const int32 points = _healDamageOf(medic, healed.who, treatment, healed.health, healed.action);
        gScoutManager->healedInCamp(healed.who, points);
        others += healed.who == medic ? 0 : points;
    }
    _experience(medic, treatment, others);
    if (pack)
    {
        // "they shouldn't use a charge for each target affected" (notes, 13 August 2003)
        pack->use(medic);
    }
    return _startWait(medic, treatment);
}

//=============================================================================

int32 MedicManager::_healDamageOf(PlayerObject* medic, PlayerObject* patient, Treatment treatment, int32 health, int32 action)
{
    const bool isSelf = medic == patient;
    LOG(INFO) << "Healing: " << medic->getId() << " heals " << patient->getId() << " for " << health << " health and " << action
              << " action, treatment " << static_cast<int>(treatment);
    if (treatment != Treatment::QuickHeal)
    {
        _tellFatigue(medic, patient);
    }

    Ham* ham = patient->getHam();
    ham->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, health);
    ham->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, action);

    // "health, ... and action damage." are two lines, each pool alone is one
    if (health && action)
    {
        tell(medic, "healing_response", isSelf ? "healing_response_01" : "healing_response_06", patient->getId(), health);
        tell(medic, "healing_response", "healing_response_04", 0, action);
        if (!isSelf)
        {
            tellPatient(patient, "healing_response_08", medic, health);
            tellPatient(patient, "healing_response_04", medic, action);
        }
    }
    else if (const int32 healed = health + action)
    {
        tell(medic, "healing_response", isSelf ? (health ? "healing_response_10" : "healing_response_11")
                                               : (health ? "healing_response_13" : "healing_response_14"), patient->getId(), healed);
        if (!isSelf)
        {
            tellPatient(patient, health ? "healing_response_16" : "healing_response_17", medic, healed);
        }
    }
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/healing_healdamage.cef", "", patient);

    if (patient->wakeUp())
    {
        LOG(INFO) << "Healing: " << patient->getId() << " is up again";
    }
    return health + action;
}

//=============================================================================
//
// /healMind (Combat Medic, Ranged Healing Speed IV): others only, "at the cost of mind wounds to
// himself" (notes, 13 November 2003). It needs no medicine and gives no experience.
//

uint64 MedicManager::healMind(PlayerObject* medic, const ObjectControllerCmdProperties* command, const HealingOrder& order)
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
    // here nobody else becomes the healer himself
    const bool named = !order.patient.empty();
    const bool self = order.patient == "self" || order.patient == ::common::SmallLetters(medic->getFirstName().getAnsi());
    PlayerObject* patient = self ? medic : named ? _named(medic, order) : _targeted(medic, order);
    if (!patient || patient == medic || patient->isDead())
    {
        tell(medic, "healing", patient == medic ? "no_heal_mind_self" : "heal_mind_invalid_target");
        return 0;
    }
    if (!_mayHelp(medic, patient, true) || !_reaches(medic, patient, _reach()))
    {
        return 0;
    }
    const int32 missing = missingOf(patient->getHam()->mMind);
    if (!missing)
    {
        tell(medic, "healing", "no_mind_to_heal_target", patient->getId());
        return 0;
    }
    const int32 heals = _heals(patient, Treatment::HealMind, 0, medic->getSkillModValue(SMod_combat_medic_effectiveness), 0);
    if (heals < 0)
    {
        tell(medic, "error_message", "wrong_state");
        return 0;
    }
    if (!_pay(medic, Treatment::HealMind))
    {
        return 0;
    }
    const int32 healed = std::min(heals, missing);
    patient->getHam()->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, healed);
    LOG(INFO) << "Healing: " << medic->getId() << " heals " << patient->getId() << " for " << healed << " mind";
    tell(medic, "healing_response", "healing_response_15", patient->getId(), healed);
    tellPatient(patient, "healing_response_18", medic, healed);
    showHealing(medic, patient, "clienteffect/healing_healdamage.cef");
    if (patient->wakeUp())
    {
        LOG(INFO) << "Healing: " << patient->getId() << " is up again";
    }
    return _startWait(medic, Treatment::HealMind);
}

//=============================================================================
//
// wounds: /healWound, /tendWound
//

uint64 MedicManager::healWound(PlayerObject* medic, Treatment treatment, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
    const bool withPack = treatment == Treatment::WoundPack;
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

    // what is named: "health", or the kind of the pack that was clicked
    const WoundTexts* wound = nullptr;
    for (const WoundTexts& each : kWounds)
    {
        if (clicked ? each.bar == clicked->getWoundBar() : order.stat == each.name)
        {
            wound = &each;
        }
    }
    if (!wound && !order.stat.empty())
    {
        // mind, focus or willpower: the entertainers'
        tell(medic, "healing_response", withPack ? "healing_response_65" : "cannot_tend_attribute");
        return 0;
    }

    PlayerObject* patient = _patient(medic, order, "target_must_be_healable");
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
    const bool isSelf = medic == patient;

    // "SWG will first take the worst wound with each attempt" (wiki, Heal Wound), of those he
    // has a medicine for.
    std::vector<const WoundTexts*> wounds;
    for (const WoundTexts& each : kWounds)
    {
        if ((!wound || wound == &each) && woundsOf(patient, each.bar) > 0)
        {
            wounds.push_back(&each);
        }
    }
    if (wounds.empty())
    {
        tell(medic, "healing_response", wound && isSelf ? "healing_response_67" : "healing_response_64");
        return 0;
    }
    std::stable_sort(wounds.begin(), wounds.end(),
        [patient] (const WoundTexts* a, const WoundTexts* b) { return woundsOf(patient, a->bar) > woundsOf(patient, b->bar); });

    Medicine* pack = clicked;
    wound = wounds.front();
    if (withPack && !pack)
    {
        Medicine* tooDifficult = nullptr;
        for (const WoundTexts* each : wounds)
        {
            pack = _findPack(medic, [each] (const Medicine* one) { return one->getWoundBar() == each->bar; }, tooDifficult);
            if (pack)
            {
                wound = each;
                break;
            }
        }
        if (!pack)
        {
            _tellNoPack(medic, tooDifficult);
            return 0;
        }
    }

    const int32 heals = _heals(patient, treatment, pack ? pack->getWoundHeal() : 0, medic->getSkillModValue(SMod_healing_wound_treatment), place);
    if (heals < 0)
    {
        tell(medic, "error_message", "wrong_state");
        return 0;
    }
    if (!_pay(medic, treatment))
    {
        return 0;
    }
    _tellFatigue(medic, patient);

    const int32 healed = std::min(heals, woundsOf(patient, wound->bar));
    patient->getHam()->updatePropertyValue(wound->bar, HamProperty_Wounds, -healed);
    gScoutManager->healedInCamp(patient, healed);
    LOG(INFO) << "Healing: " << medic->getId() << " heals " << patient->getId() << " for " << healed << " wounds of " << wound->name
              << ", place " << place << (pack ? ", pack " : "") << (pack ? std::to_string(pack->getId()) : "");

    tell(medic, "healing_response", isSelf ? wound->self : wound->other, patient->getId(), healed);
    if (!isSelf)
    {
        tellPatient(patient, wound->patient, medic, healed);
        _experience(medic, treatment, healed);
    }
    showHealing(medic, patient, "clienteffect/healing_healwound.cef");
    if (pack)
    {
        pack->use(medic);
    }
    return _startWait(medic, treatment);
}

//=============================================================================
//
// /firstAid (Medic, Injury Treatment II): strong bleeding takes several
//

uint64 MedicManager::firstAid(PlayerObject* medic, const ObjectControllerCmdProperties* command, const HealingOrder& order)
{
    if (!medic->verifyAbility(command->mAbilityCrc))
    {
        tell(medic, "healing_response", "cannot_heal");
        return 0;
    }
    // "First aid treatment time is based on the injury treatment speed" (wiki, First Aid)
    if (medic->checkPlayerCustomFlag(PlayerCustomFlag_InjuryTreatment))
    {
        tell(medic, "healing_response", "healing_must_wait");
        return 0;
    }
    PlayerObject* patient = _patient(medic, order, "healing_response_79");
    if (!patient || !_reaches(medic, patient, _reach()))
    {
        return 0;
    }
    const bool isSelf = medic == patient;
    if (!::common::Suffers(patient->getLasting(), LastingKind::Bleeding))
    {
        tell(medic, "healing_response", isSelf ? "healing_response_78" : "healing_response_80", patient->getId());
        return 0;
    }
    const int32 less = _heals(patient, Treatment::FirstAid, 0, medic->getSkillModValue(SMod_healing_injury_treatment), 0);
    if (less < 0)
    {
        tell(medic, "error_message", "wrong_state");
        return 0;
    }
    if (!_pay(medic, Treatment::FirstAid))
    {
        return 0;
    }
    gMessageLib->sendCreatureAnimation(medic, BString(isSelf ? "heal_self" : "heal_other"));
    if (isSelf)
    {
        tell(medic, "healing_response", "first_aid_self");
    }
    else
    {
        // healing_response:first_aid_to and applies_first_aid
        tellWithName(medic, L"You apply first aid to ", patient, L".");
        tellWithName(patient, L"", medic, L" applies first aid to you.");
    }
    gLastingManager->weaken(patient, LastingKind::Bleeding, less);
    return _startWait(medic, Treatment::FirstAid);
}

//=============================================================================
//
// /extinguishFire (Doctor, Wound Treatment Speed III) with a fire blanket: "if the effectiveness is high
// enough it will extinguish the patients fire with the use of only one charge" (wiki). /curePoison and
// /cureDisease with their packs, single and area.
//

uint64 MedicManager::cure(PlayerObject* medic, LastingKind kind, const ObjectControllerCmdProperties* command, const HealingOrder& order, Medicine* clicked)
{
    const CureTexts& texts = *std::find_if(std::begin(kCures), std::end(kCures), [kind] (const CureTexts& each) { return each.kind == kind; });
    const auto suffers = [kind] (PlayerObject* who) { return ::common::Suffers(who->getLasting(), kind); };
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
    // "Area of effect cures emanate a radius from the doctor to cure all friendly targets within that radius"
    // (wiki, Cure Poison): for one that is clicked it doesn't matter who is targeted.
    PlayerObject* patient = clicked && clicked->isAreaCure() ? medic : _patient(medic, order, texts.notFound);
    if (!patient || !_reaches(medic, patient, _reach()))
    {
        return 0;
    }
    Medicine* pack = clicked;
    if (!pack && suffers(patient))
    {
        // the single ones first; an area cure only for who stands in its area: our own choice
        Medicine* tooDifficult = nullptr;
        const double distance = distanceOf(medic, patient);
        pack = _findPack(medic, [kind] (const Medicine* each) { return each->cures(kind) && !each->isAreaCure(); }, tooDifficult);
        if (!pack)
        {
            pack = _findPack(medic, [=] (const Medicine* each) { return each->cures(kind) && each->isAreaCure() && each->getArea() >= distance; }, tooDifficult);
        }
        if (!pack)
        {
            _tellNoPack(medic, tooDifficult);
            return 0;
        }
    }

    std::vector<PlayerObject*> patients;
    const bool area = pack && pack->isAreaCure();
    if (area)
    {
        patients = _around(medic, medic, pack->getArea());
    }
    patients.insert(patients.begin(), area ? medic : patient);
    patients.erase(std::remove_if(patients.begin(), patients.end(), [&] (PlayerObject* who) { return !suffers(who); }), patients.end());
    if (patients.empty())
    {
        tell(medic, "healing_response", medic == patient ? texts.notSelf : texts.notOther, patient->getId());
        return 0;
    }

    const Treatment treatment = kind == LastingKind::Fire ? Treatment::FireBlanket : area ? Treatment::AreaCure : Treatment::Cure;
    const int32 less = _heals(patients.front(), treatment, pack->getCure(), medic->getSkillModValue(SMod_healing_wound_treatment), 0);
    if (less < 0)
    {
        tell(medic, "error_message", "wrong_state");
        return 0;
    }
    if (!_pay(medic, treatment))
    {
        return 0;
    }
    gMessageLib->sendCreatureAnimation(medic, BString(patients.back() == medic ? "heal_self" : "heal_other"));
    LOG(INFO) << "Healing: " << medic->getId() << " uses pack " << pack->getId() << " on " << patients.size() << ", " << less << " off each tick";
    int32 others = 0;
    for (PlayerObject* who : patients)
    {
        if (who == medic)
        {
            tell(medic, "healing_response", texts.self);
        }
        else
        {
            tellWithName(medic, texts.before, who, texts.beforeEnd);
            tellWithName(who, L"", medic, texts.after);
        }
        if (*texts.effect)
        {
            gMessageLib->sendPlayClientEffectObjectMessage(texts.effect, "", who);
        }
        const int32 taken = gLastingManager->weaken(who, kind, less);
        others += who == medic ? 0 : taken;
    }
    _experience(medic, treatment, others);
    pack->use(medic);
    return _startWait(medic, treatment);
}

//=============================================================================
//
// /healEnhance (Doctor), so far with the packs that make resistant to poison and disease. "Buffs are
// applied to a target based on what buff is not currently present on the target ... Buffs only begin to
// overwrite if the player already has all buffs on them from what is available in the player's inventory",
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
    if (!order.stat.empty() && std::none_of(std::begin(kResists), std::end(kResists), [&order] (const ResistKind& each) { return order.stat == each.name; }))
    {
        tell(medic, "healing_response", "healing_response_75");
        return 0;
    }
    PlayerObject* patient = _patient(medic, order, "healing_response_77");
    if (!patient)
    {
        return 0;
    }
    if (_placeRating(medic) <= 0)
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
    const ResistKind* against = nullptr;
    Buff buff;
    bool replaces = false;
    bool any = false;
    for (const ResistKind& each : kResists)
    {
        if (clicked ? !clicked->resists(each.kind) : !order.stat.empty() && order.stat != each.name)
        {
            continue;
        }
        Medicine* own = clicked ? clicked : _findPack(medic, [&each] (const Medicine* one) { return one->resists(each.kind); }, tooDifficult);
        if (!own)
        {
            continue;
        }
        any = true;
        Buff fresh;
        fresh.family = std::string("doctor.") + each.name;
        fresh.same = ::common::SameBuff::StrongerWins;
        fresh.strength = _heals(patient, Treatment::ResistPack, own->getPower(), 0, 0);
        fresh.icon = each.icon;
        fresh.lasts = static_cast<uint64>(std::max(own->getResistDuration(), 0)) * 1000;
        fresh.amounts[std::string("medical_resist_") + each.name] = fresh.strength;
        if (own->getAbsorption() > 0)
        {
            fresh.amounts[std::string("medical_absorb_") + each.name] = own->getAbsorption();
        }
        const bool running = patient->getBuffAmount(std::string("medical_resist_") + each.name) > 0;
        if (fresh.strength <= 0 || !fresh.lasts || !patient->takesBuff(fresh) || (pack && (running || !replaces)))
        {
            continue;
        }
        pack = own;
        against = &each;
        buff = fresh;
        replaces = running;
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
    if (!_pay(medic, Treatment::ResistPack))
    {
        return 0;
    }

    // healing_response: you_enhance_your, you_enhance and posessive, enhances_your
    const std::wstring what = std::wstring(against->title) + L".";
    if (medic == patient)
    {
        gMessageLib->SendSystemMessage(L"You enhance your " + what, medic);
    }
    else
    {
        tellWithName(medic, L"You enhance ", patient, (L"'s " + what).c_str());
        tellWithName(patient, L"", medic, (L" enhances your " + what).c_str());
    }
    showHealing(medic, patient, "clienteffect/healing_healenhance.cef");
    LOG(INFO) << "Healing: " << medic->getId() << " uses pack " << pack->getId() << " on " << patient->getId();
    patient->addBuff(buff);
    pack->use(medic);
    return _startWait(medic, Treatment::ResistPack);
}

//=============================================================================
//
// In somebody's menu: only what he needs and the medic can give him.
//

void MedicManager::addRadials(PlayerObject* medic, PlayerObject* patient, RadialMenu* radial, uint8& last)
{
    if (patient->isDead() || (medic != patient && _mayNotHelp(medic, patient)))
    {
        return;
    }
    for (const TreatmentRadial& each : kRadials)
    {
        const ObjectControllerCmdProperties* command = commandOf(each.opcode);
        Medicine* tooDifficult = nullptr;
        if (command && medic->verifyAbility(command->mAbilityCrc) && ::common::Suffers(patient->getLasting(), each.kind)
                && (each.kind == LastingKind::Bleeding || _findPack(medic, [&each] (const Medicine* one) { return one->cures(each.kind); }, tooDifficult)))
        {
            radial->addItem(++last, 0, each.entry, radAction_ObjCallback, "");
        }
    }
}

bool MedicManager::treat(PlayerObject* medic, PlayerObject* patient, uint8 entry)
{
    const auto chosen = std::find_if(std::begin(kRadials), std::end(kRadials), [entry] (const TreatmentRadial& each) { return each.entry == entry; });
    if (chosen == std::end(kRadials))
    {
        return false;
    }
    const ObjectControllerCmdProperties* command = commandOf(chosen->opcode);
    if (!command || !_mayAct(medic, command))
    {
        tell(medic, "error_message", "wrong_state");
        return true;
    }
    HealingOrder order;
    order.patient = medic == patient ? "self" : ::common::SmallLetters(patient->getFirstName().getAnsi());
    if (chosen->kind == LastingKind::Bleeding)
    {
        firstAid(medic, command, order);
    }
    else
    {
        cure(medic, chosen->kind, command, order);
    }
    return true;
}

//=============================================================================

bool MedicManager::diagnose(PlayerObject* medic, PlayerObject* patient)
{
    //TODO: Allow Pet Diagnosis

    if (!medic->verifyAbility(opOCdiagnose))
    {
        tell(medic, "healing_response", "cannot_heal");
        return false;
    }
    if (glm::distance(medic->getWorldPosition(), patient->getWorldPosition()) > gWorldConfig->getConfiguration<float>("Player_heal_distance", 6.0f))
    {
        tell(medic, "healing_response", "healing_response_b7");
        return false;
    }
    gUIManager->createNewDiagnoseListBox(medic, medic, patient);
    return true;
}

//=============================================================================
// /medicalforage: "one unit of a randomly chosen flora food found on a planet" (swganh wiki). By the
// scouts' chance: reconstructed.
bool MedicManager::forage(PlayerObject* player)
{
    const bool success = gRandom->getRand() % 10000 < ::common::ForageChance(player->getSkillModValue(SMod_medical_foraging),
        !gStructureManager->checkCityRadius(player)) * 100 && gScoutManager->giveFlora(player);
    gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", success ? "sys_forage_success" : "sys_forage_fail"), player);
    return success;
}
