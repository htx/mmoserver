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

#include "CombatManager.h"
#include "Companions.h"
#include "ContainerManager.h"
#include "CraftingSession.h"
#include "Followers.h"
#include "Food.h"
#include "Inventory.h"
#include "MedicManager.h"
#include "Medicine.h"
#include "NPCObject.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "StateManager.h"
#include "WorldManager.h"

#include "ScriptEngine/MedicineRules.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>

using pets::apart;
using pets::canAct;
using pets::happens;
using pets::now;
using pets::say;

namespace {
// item_types
const uint32 kStimpackA = 1939, kStimpackD = 1942, kVitalityPackA = 1943, kVitalityPackC = 1945;

const float kReach = 7.0f;			// as far as the client drops something on somebody
const uint64 kFeedAgain = 3600000;	// "You may only feed your pet special food once per hour" (the client, error_message)
const uint64 kEmoteReach = 15;		// metres; reconstructed

int32 numberOf(Item* item, const char* line)
{
    return item->hasAttribute(line) ? static_cast<int32>(item->getAttribute<float>(line) + 0.5f) : 0;
}

bool isDrink(Item* item)
{
    const std::string kind = item->getModelString().getAnsi();
    return kind.find("drink") != std::string::npos || kind.find("nectar") != std::string::npos;
}

// Rows of the client's datatables/chat/social_types.iff, from 1 on: what a pet understands of its master's gestures
// ("Creature Pet Emotes", swganh wiki).
enum Mood { Mood_None, Mood_Happy, Mood_Ashamed, Mood_Alert, Mood_Called };

Mood moodOf(uint32 emote)
{
    switch (emote)
    {
    case 167:	// hug
    case 220:	// nuzzle
    case 229:	// pet
    case 230:	// pethigh
    case 231:	// petlow
    case 263:	// reassure
        return Mood_Happy;
    case 17:	// bad
    case 39:	// bonk
    case 275:	// scold
    case 290:	// slap
    case 366:	// whap
        return Mood_Ashamed;
    case 237:	// pointat
    case 332:	// tap
        return Mood_Alert;
    case 26:	// beckon
    case 323:	// summon
        return Mood_Called;
    default:
        return Mood_None;
    }
}
}

//=============================================================================
//
// Food. "Pets will eat anything players can eat (including spice); beverages cannot be used", and it takes away wounds of
// health and action.

int PetManager::_eats(PetObject* pet) const
{
    int healed = 0;
    for (uint8 bar : {HamBar_Health, HamBar_Action})
    {
        const int32 wounds = pet->getHam()->getPropertyValue(bar, HamProperty_Wounds);
        const int32 most = pet->getHam()->getPropertyValue(bar, HamProperty_MaxHitpoints);
        const int32 less = std::min(wounds, std::max(1, static_cast<int32>(most * mRules["feed_heals"] / 100.0)));
        if (less > 0)
        {
            pet->getHam()->updatePropertyValue(bar, HamProperty_Wounds, -less);
            healed += less;
        }
    }
    return healed;
}

bool PetManager::_isHungry(PetObject* pet) const
{
    return pet->getHam()->getPropertyValue(HamBar_Health, HamProperty_Wounds) > 0 || pet->getHam()->getPropertyValue(HamBar_Action, HamProperty_Wounds) > 0;
}

void PetManager::_ate(PlayerObject* player, PetObject* pet, Food* food)
{
    gMessageLib->sendCreatureAnimation(pet, BString("eat"));
    gMessageLib->sendFlyText(pet, "npc_reaction/flytext", "yum", 0, 204, 0, 0);
    LOG(INFO) << "Pet " << pet->device() << " eats " << food->getId();
    food->useDose(player);
    if (PetDevice* device = deviceOf(pet))
    {
        _save(device);
    }
}

// "Using the radial on the pet will cause a random valid food item in the inventory to be chosen."
void PetManager::_feed(PlayerObject* player, PetObject* pet)
{
    std::vector<Food*> foods;
    Inventory* inventory = player->getInventory();
    for (uint64 id : inventory ? *inventory->getObjects() : ObjectIDList())
    {
        Food* food = dynamic_cast<Food*>(gWorldManager->getObjectById(id));
        if (food && !food->isUsedUp() && !isDrink(food) && !player->getTrade()->isOffered(food))
        {
            foods.push_back(food);
        }
    }
    if (foods.empty())
    {
        say(player, "nofood", 0, "npc_reaction/flytext");
    }
    else if (!_isHungry(pet))
    {
        say(player, "nothungry", 0, "npc_reaction/flytext");
    }
    else if (apart(player, pet) <= kReach)
    {
        _eats(pet);
        _ate(player, pet, foods[gRandom->getRand() % foods.size()]);
    }
    else
    {
        say(player, "target_out_of_range", 0, "error_message");
    }
}

// "In order to buff a pet through foods, the player must drag and drop a food item onto the pet."
void PetManager::_feedWith(PlayerObject* player, PetObject* pet, Food* food)
{
    std::map<std::string, std::string> lines;
    for (const auto& line : *food->getAttributeMap())
    {
        std::string name = gWorldManager->getAttributeKey(line.first).getAnsi();
        // what is made for them says "Health" where the others say "Health" of a stat
        name = name.compare(0, 9, "creature_") == 0 ? "attr_" + name.substr(9) : name;
        lines[name] = line.second;
    }
    lines["template"] = food->getModelString().getAnsi();
    const Meal meal = gMedicManager->rules().eat(lines, "pet");
    if (!meal.ok || !meal.refused.empty() || isDrink(food))
    {
        say(player, "nothungry", 0, "npc_reaction/flytext");
        return;
    }
    Buff buff;
    buff.family = meal.family;
    buff.same = meal.same;
    buff.lasts = static_cast<uint64>(meal.lasts * 1000);
    buff.amounts = meal.amounts;
    const bool stats = !buff.amounts.empty() && buff.lasts
        && std::all_of(buff.amounts.begin(), buff.amounts.end(), [] (const std::pair<const std::string, int32>& each) { return each.first.compare(0, 5, "attr_") == 0; });
    const bool hungry = _isHungry(pet);
    if (stats && pet->fedAt && now() - pet->fedAt < kFeedAgain)
    {
        say(player, "no_pet_feed", 0, "error_message");
        return;
    }
    if (!stats && !hungry)
    {
        say(player, "nothungry", 0, "npc_reaction/flytext");
        return;
    }
    if (stats)
    {
        pet->fedAt = now();
        pet->addBuff(buff);
    }
    else
    {
        _eats(pet);
    }
    _ate(player, pet, food);
}

void PetManager::dropOn(PlayerObject* player, PetObject* pet, Item* thing)
{
    if (pet->owner() != player->getId() || pet->isIncapacitated())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), player);
        return;
    }
    if (apart(player, pet) > kReach)
    {
        say(player, "target_out_of_range", 0, "error_message");
        return;
    }
    if (Food* food = dynamic_cast<Food*>(thing))
    {
        if (!food->isUsedUp())
        {
            _feedWith(player, pet, food);
        }
        return;
    }
    if (!useMedicine(player, thing, pet->getId()))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), player);
    }
}

//=============================================================================
//
// Medicine made for pets.

bool PetManager::isPetMedicine(Item* item) const
{
    return item && item->getItemType() >= kStimpackA && item->getItemType() <= kStimpackD;
}

bool PetManager::useMedicine(PlayerObject* player, Item* pack, uint64 targetId)
{
    PetObject* pet = dynamic_cast<PetObject*>(gWorldManager->getObjectById(targetId));
    const uint32 type = pack->getItemType();
    const bool stimpack = type >= kStimpackA && type <= kStimpackD, vitality = type >= kVitalityPackA && type <= kVitalityPackC;
    if (!(stimpack || (vitality && pet)))
    {
        return false;		// a droid's, or nothing for pets
    }
    if (player->isDead() || player->isIncapacitated() || !CraftingSession::isCarried(player, pack) || player->getTrade()->isOffered(pack))
    {
        return true;
    }
    PetDevice* device = deviceOf(pet);
    if (!device)
    {
        say(player, "target_not_creature", 0, "error_message");
        return true;
    }
    if (vitality)
    {
        if (pet->owner() == player->getId())
        {
            _vitalityPack(player, device, pack);
        }
        return true;
    }

    // "They require *no special skills* to use (and therefore give no xp either), and also work on a different timer."
    uint64& again = mStimpackAt[player->getId()];
    if (now() < again)
    {
        say(player, "healing_must_wait", 0, "healing_response");
        return true;
    }
    if (apart(player, pet) > kReach)
    {
        say(player, "target_out_of_range", 0, "error_message");
        return true;
    }
    // One that says nothing of its strength is as good as its kind usually is.
    static const int32 usual[] = {200, 400, 600, 800};
    const int32 said = std::max(numberOf(pack, "power"), numberOf(pack, "examine_heal_damage_health"));
    const int32 power = said > 0 ? said : usual[type - kStimpackA];
    int32 healed = 0;
    // "Fixed bug that would not allow pet stims to heal mind damage when action and health were fully healed"
    for (uint8 bar : kMainPoolBars)
    {
        const int32 most = pet->getHam()->getPropertyValue(bar, HamProperty_MaxHitpoints) - pet->getHam()->getPropertyValue(bar, HamProperty_Wounds);
        const int32 points = std::min(power, most - pet->getHam()->getPropertyValue(bar, HamProperty_CurrentHitpoints));
        if (points > 0)
        {
            pet->getHam()->updatePropertyValue(bar, HamProperty_CurrentHitpoints, points);
            healed += points;
        }
    }
    if (!healed)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("healing", "no_damage_to_heal_target", 0, pet->getId(), 0), player);
        return true;
    }
    again = now() + static_cast<uint64>(mRules["stimpack_seconds"] * 1000.0);
    LOG(INFO) << "Pet " << device->getId() << " is healed for " << healed << " by a pack of " << power;
    gMessageLib->sendCreatureAnimation(player, BString("heal_other"));
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/healing_healdamage.cef", "", pet);
    pet->wakeUp();
    if (Medicine* medicine = dynamic_cast<Medicine*>(pack))
    {
        medicine->use(player);
    }
    return true;
}

// All of it at once, and a little is lost for good. `pack` NULL: the first he has.
void PetManager::_vitalityPack(PlayerObject* player, PetDevice* device, Item* pack)
{
    Inventory* inventory = player->getInventory();
    for (uint64 id : inventory && !pack ? *inventory->getObjects() : ObjectIDList())
    {
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        if (!pack && item && item->getItemType() >= kVitalityPackA && item->getItemType() <= kVitalityPackC && !player->getTrade()->isOffered(item))
        {
            pack = item;
        }
    }
    PetData& data = device->data();
    if (!pack || data.vitality >= data.mostVitality)
    {
        say(player, pack ? "no_damage_to_heal_self" : "healing_response_60", 0, pack ? "healing" : "healing_response");
        return;
    }
    static const int32 usual[] = {25, 55, 85};
    const int32 said = numberOf(pack, "power");
    const int32 power = said > 0 ? said : usual[pack->getItemType() - kVitalityPackA];
    data.vitality = data.mostVitality = common::VitalityAfterPack(data.vitality, data.mostVitality, power);
    LOG(INFO) << "Pet " << device->getId() << " has vitality " << data.vitality << " after a pack of " << power;
    gContainerManager->deleteObject(pack, gWorldManager->getObjectById(pack->getParentId()) ? gWorldManager->getObjectById(pack->getParentId()) : inventory);
    if (PetObject* pet = _bodyOf(device))
    {
        _refit(device, pet);
    }
    _save(device);
}

//=============================================================================
//
// What it says: "Pets "Hungry!" and "Play!" spam will only be visible to the pet's master", from a fifth of the pool lost to wounds on.

void PetManager::_complain(PetObject* pet, uint64 time)
{
    if (time < pet->complainsAt)
    {
        return;
    }
    pet->complainsAt = time + static_cast<uint64>(mRules["hungry_seconds"] * 1000.0);
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pet->owner()));
    const auto aches = [&] (uint8 bar) {
        return pet->getHam()->getPropertyValue(bar, HamProperty_Wounds) * 100.0 >= mRules["hungry_percent"] * pet->getHam()->getPropertyValue(bar, HamProperty_MaxHitpoints);
    };
    if (!master || !master->isConnected() || apart(master, pet) > 64.0f)
    {
        return;
    }
    if (aches(HamBar_Health) || aches(HamBar_Action))
    {
        gMessageLib->SendSpatialChat(pet, ::common::OutOfBand("hireling/hireling", "pet_wounded_health"), master);
    }
    else if (aches(HamBar_Mind))
    {
        gMessageLib->SendSpatialChat(pet, ::common::OutOfBand("hireling/hireling", "pet_wounded_mind"), master);
    }
}

// "TRICK1 will heal up to 20% of the creature's mind, focus and willpower wounds and damage while TRICK2 will heal up to 40%"
void PetManager::_trick(PetObject* pet, PlayerObject* player, int number)
{
    if (pet->isFighting() || pet->states.checkState(CreatureState_Combat))
    {
        say(player, "sys_cant_trick");
        return;
    }
    // One after the other: the animation takes that long.
    if (now() < pet->tricksAt)
    {
        say(player, "cant_trick");
        return;
    }
    pet->tricksAt = now() + 5000;
    gMessageLib->sendCreatureAnimation(pet, BString(number == 1 ? "trick_1" : "trick_2"));
    const double percent = mRules[number == 1 ? "trick_1_heals" : "trick_2_heals"];
    for (uint8 bar : {HamBar_Mind, HamBar_Focus, HamBar_Willpower})
    {
        Ham* ham = pet->getHam();
        const int32 most = ham->getPropertyValue(bar, HamProperty_MaxHitpoints), part = std::max(1, static_cast<int32>(most * percent / 100.0));
        const int32 wounds = std::min(part, ham->getPropertyValue(bar, HamProperty_Wounds));
        if (wounds > 0)
        {
            ham->updatePropertyValue(bar, HamProperty_Wounds, -wounds);
        }
        const int32 points = std::min(part, most - ham->getPropertyValue(bar, HamProperty_Wounds) - ham->getPropertyValue(bar, HamProperty_CurrentHitpoints));
        if (points > 0)
        {
            ham->updatePropertyValue(bar, HamProperty_CurrentHitpoints, points);
        }
    }
}

//=============================================================================
//
// /emboldenpets and /enragepets, for all of them that he has with him.

uint64 PetManager::rally(PlayerObject* player, bool enrages, int32 health, int32 action, int32 mind)
{
    std::vector<PetObject*> pets;
    for (PetObject* pet : calledBy(player->getId()))
    {
        if (!pet->isIncapacitated())
        {
            pets.push_back(pet);
        }
    }
    if (pets.empty())
    {
        say(player, "target_not_creature", 0, "error_message");
        return 0;
    }
    const uint64 time = now();
    std::vector<PetObject*> ready;
    for (PetObject* pet : pets)
    {
        if (time >= (enrages ? pet->rageEnds : pet->boldAt))
        {
            ready.push_back(pet);
        }
        else if (!enrages)
        {
            gMessageLib->sendFlyText(pet, "combat_effects", "pet_embolden_no", 204, 204, 0, 0);
        }
    }
    if (ready.empty())
    {
        say(player, "sys_cant_buff");
        return 0;
    }
    // "A creature handler with 2 pets out would take 100 health, 200 action and 300 mind"
    const int32 many = static_cast<int32>(pets.size());
    if (!player->getHam()->checkMainPools(health * many, action * many, mind * many))
    {
        say(player, enrages ? "sys_fail_enrage" : "sys_fail_embolden");
        return 0;
    }
    player->getHam()->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, -health * many);
    player->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -action * many);
    player->getHam()->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -mind * many);
    for (PetObject* pet : ready)
    {
        if (enrages)
        {
            pet->rageEnds = time + static_cast<uint64>(mRules["enrage_seconds"] * 1000.0);
            pet->rage(static_cast<int32>(mRules["enrage_damage"]));
            continue;
        }
        pet->boldAt = time + static_cast<uint64>(mRules["embolden_wait"] * 1000.0);
        static const struct { uint8 bar; const char* name; } stats[] = {{HamBar_Health, "attr_health"}, {HamBar_Strength, "attr_strength"}, {HamBar_Constitution, "attr_constitution"},
            {HamBar_Action, "attr_action"}, {HamBar_Quickness, "attr_quickness"}, {HamBar_Stamina, "attr_stamina"}, {HamBar_Mind, "attr_mind"}, {HamBar_Focus, "attr_focus"}, {HamBar_Willpower, "attr_willpower"}};
        Buff buff;
        buff.family = "pet.embolden";
        buff.same = ::common::SameBuff::Refused;
        buff.lasts = static_cast<uint64>(mRules["embolden_seconds"] * 1000.0);
        for (const auto& stat : stats)
        {
            buff.amounts[stat.name] = static_cast<int32>(pet->getHam()->getPropertyValue(stat.bar, HamProperty_BaseHitpoints) * mRules["embolden_percent"] / 100.0);
        }
        // "This does not automatically fill the pet's ham bars"
        int32 before[3];
        for (int i = 0; i < 3; ++i)
        {
            before[i] = pet->getHam()->getPropertyValue(kMainPoolBars[i], HamProperty_CurrentHitpoints);
        }
        pet->addBuff(buff);
        for (int i = 0; i < 3; ++i)
        {
            pet->getHam()->setPropertyValue(kMainPoolBars[i], HamProperty_CurrentHitpoints, before[i]);
        }
        gMessageLib->sendCurrentHitpointDeltasCreo6(pet, {HamBar_Health, HamBar_Action, HamBar_Mind});
        pet->getHam()->checkForRegen();
        gMessageLib->sendFlyText(pet, "combat_effects", "pet_embolden", 0, 204, 0, 0);
    }
    LOG(INFO) << player->getId() << (enrages ? " enrages " : " emboldens ") << ready.size() << " pets";
    say(player, enrages ? "sys_enrage" : "sys_embolden");
    return 1;
}

//=============================================================================
//
// Gestures, "only if the pet owner performs them on the pet".

void PetManager::gesture(PlayerObject* player, uint64 targetId, uint32 emote)
{
    const Mood mood = moodOf(emote);
    PetObject* pet = mood != Mood_None ? dynamic_cast<PetObject*>(gWorldManager->getObjectById(targetId)) : NULL;
    if (!pet || pet->owner() != player->getId() || pet->isIncapacitated() || pet->isFighting() || pet->rider || apart(player, pet) > kEmoteReach)
    {
        return;
    }
    switch (mood)
    {
    case Mood_Happy:
    {
        // "It will randomly perform one of the following: happy, sit, lie down"; one that walks along doesn't sit.
        const uint32 which = pet->task == CompanionTask_Stay ? gRandom->getRand() % 3 : 0;
        if (which)
        {
            pet->rest(which == 1);
        }
        else
        {
            gMessageLib->sendCreatureAnimation(pet, BString("happy"));
        }
    }
    break;

    case Mood_Ashamed:	gMessageLib->sendCreatureAnimation(pet, BString("ashamed"));	break;
    case Mood_Alert:	gMessageLib->sendCreatureAnimation(pet, BString("alert"));		break;

    case Mood_Called:
    {
        // "Will either make it look confused, or will make it follow you."
        if (gRandom->getRand() % 2)
        {
            gMessageLib->sendCreatureAnimation(pet, BString("confused"));
        }
        else
        {
            _obey(pet, player, common::DroidCommand_Follow, 0);
        }
    }
    break;

    default:	break;
    }
}

//=============================================================================
//
// "Having pet contribute to the death of an NPC or creature": it has hit it and is conscious, wherever its master is.

void PetManager::killed(NPCObject* target)
{
    const std::map<uint64, std::vector<uint64> > called = mCalled;
    for (const auto& entry : called)
    {
        PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(entry.first));
        const std::vector<PetObject*> pets = calledBy(entry.first);
        for (PetObject* pet : pets)
        {
            PetDevice* device = deviceOf(pet);
            if (!gCompanions.helped(pet, target->getId()) || !device || !master || !master->isConnected() || pet->isIncapacitated() || !_keeperOf(master).handler
                || target->getCreoGroup() == CreoGroup_AttackableObject)
            {
                continue;
            }
            const PetFigures figures = figuresOf(device->kind(), device->data());
            const int experience = common::PetKillExperience(mRules, figures.level, figures.adultLevel, target->getCL(), static_cast<int>(pets.size()));
            LOG(INFO) << "Pet " << device->getId() << " (level " << figures.level << ") has helped to kill level " << target->getCL() << ": " << experience << " for " << entry.first;
            gSkillManager->addExperience(XpType_creaturehandler, experience, master);
        }
    }
}
