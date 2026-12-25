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
#include "Food.h"

#include <map>

#include "Buff.h"
#include "CombatManager.h"
#include "ContainerManager.h"
#include "CraftingSession.h"
#include "Inventory.h"
#include "LastingManager.h"
#include "MedicManager.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "OCCommonHandlers.h"
#include "PlayerObject.h"
#include "Stomach.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "Common/FoodRules.h"
#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/MedicineRules.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

using ::common::OutOfBand;

namespace {

// A text by "table:entry"; `about` is another one that is named in it.
void tell(PlayerObject* player, const std::string& text, int32 number = 0, const std::string& about = "")
{
    const size_t colon = text.find(':'), other = about.find(':');
    gMessageLib->SendSystemMessage(OutOfBand(text.substr(0, colon), text.substr(colon + 1), 0, "", "", L"", 0, "", "", L"",
        0, other != std::string::npos ? about.substr(0, other) : "", other != std::string::npos ? about.substr(other + 1) : "", L"", number), player);
}

bool isDrink(const std::string& kind)
{
    return kind.find("drink") != std::string::npos || kind.find("nectar") != std::string::npos;
}

} // namespace

//=============================================================================

Food::Food() : Item()
{
    mUsedUp = false;
}

//=============================================================================

Food::~Food()
{
}

void Food::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    RadialMenu* radial	= new RadialMenu();

    CreatureObject* unknownCreature;
    Inventory* creatureInventory;
    if (this->getParentId() &&
            (unknownCreature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(this->getParentId() - 1))) &&
            (creatureInventory = dynamic_cast<Inventory*>(unknownCreature->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory))) &&
            (creatureInventory->getId() == this->getParentId()))
    {
        // Its an object in an inventory

        NPCObject* npcObject = dynamic_cast<NPCObject*>(unknownCreature);
        if (npcObject)
        {
            if ((npcObject->getNpcFamily() == NpcFamily_AttackableCreatures) && npcObject->isDead())
            {
                // I'm pretty sure we are a loot item.
                radial->addItem(1,0,radId_itemPickup,radAction_ObjCallback,"@ui_radial:loot");
                radial->addItem(2,0,radId_examine,radAction_Default);
                mRadialMenu = RadialMenuPtr(radial);
                return;
            }
        }
    }

    // Note: If we are to never use the default "Eat", THEN remove the isTutorial()-condition test.
    if (gWorldConfig->isTutorial())
    {
        // Tutorial clearly states that we shall use the "Use"-option.
        radial->addItem(1,0,radId_itemUse,radAction_ObjCallback,"Use");
    }
    else
    {
        radial->addItem(1,0,radId_itemUse,radAction_ObjCallback,"");		// Default.
    }
    radial->addItem(2,0,radId_examine,radAction_ObjCallback,"");
    radial->addItem(3,0,radId_itemDestroy,radAction_ObjCallback,"");
    mRadialMenu = RadialMenuPtr(radial);


}

void Food::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{
    if(PlayerObject* playerObject = dynamic_cast<PlayerObject*>(srcObject))
    {
        switch(messageType)
        {
        case radId_itemUse:
        {
            if(_eat(playerObject))
            {
                gScriptEngine->raiseEvent(ScriptEvent("food_eaten", getId(), playerObject->getId()));
            }
        }
        }
    }
}

//=============================================================================
//
// First everything that may be in the way, then what happens at once, and the dose last.
//

bool Food::_eat(PlayerObject* player)
{
    if(mUsedUp)
    {
        return false;
    }
    if(player->isDead() || player->isIncapacitated() || !CraftingSession::isCarried(player, this) || player->getTrade()->isOffered(this))
    {
        tell(player, "error_message:wrong_state");
        return false;
    }

    std::map<std::string, std::string> attributes;
    for(const auto& attribute : *getAttributeMap())
    {
        attributes[gWorldManager->getAttributeKey(attribute.first).getAnsi()] = attribute.second;
    }
    const std::string kind = getModelString().getAnsi();
    attributes["template"] = kind;
    const Meal meal = gMedicManager->rules().eat(attributes, player->getSpeciesString().getAnsi());
    if(!meal.ok || !meal.refused.empty())
    {
        tell(player, meal.ok ? meal.refused : "error_message:wrong_state");
        return false;
    }
    if(meal.food > 0 && !common::FitsIntoStomach(player->getStomach()->getFood(), meal.food))
    {
        tell(player, "error_message:full_food");
        return false;
    }
    if(meal.drink > 0 && !common::FitsIntoStomach(player->getStomach()->getDrink(), meal.drink))
    {
        tell(player, "error_message:full_drink");
        return false;
    }

    Buff buff;
    buff.family = meal.family;
    buff.same = meal.same;
    buff.lasts = static_cast<uint64>(meal.lasts * 1000);
    buff.uses = meal.uses;
    buff.outlivesDeath = meal.outlivesDeath;
    buff.amounts = meal.amounts;
    if(hasInternalAttribute("food_icon"))
    {
        buff.icon = getInternalAttribute<uint32>("food_icon");
    }
    if(!meal.icon.empty())
    {
        buff.icon = BString(meal.icon.c_str()).getCrc();
    }
    if(!meal.downer.empty())
    {
        buff.downer.name = meal.downer;
        buff.downer.lasts = static_cast<int64>(meal.downerLasts * 1000);
        buff.downer.falls = static_cast<int64>(meal.downerFalls * 1000);
        buff.downer.icon = BString(meal.downerIcon.c_str()).getCrc();
        buff.downer.best = meal.amounts;
        buff.lasts += buff.downer.lasts;
    }
    const bool buffs = !buff.family.empty() && buff.lasts > 0;
    if(buffs && !player->takesBuff(buff))
    {
        tell(player, meal.inTheWay);
        return false;
    }

    if(!_effect(player, meal))
    {
        return false;
    }

    if(!meal.ownWords)
    {
        gMessageLib->SendSystemMessage(OutOfBand("base_player", "prose_consume_item", 0, getId(), 0), player);
    }
    player->getStomach()->add(meal.food, meal.drink);
    if(buffs)
    {
        // Smuggler's Delight: all of the downer goes by faster
        if(const int32 less = buff.downer.lasts ? player->useBuffs("reduce_spice_downtime_eff") : 0)
        {
            const int64 lasts = static_cast<int64>(common::PercentLess(static_cast<double>(buff.downer.lasts), less));
            buff.lasts -= buff.downer.lasts - lasts;
            buff.downer.lasts = lasts;
            buff.downer.falls = static_cast<int64>(common::PercentLess(static_cast<double>(buff.downer.falls), less));
        }
        player->addBuff(buff);
    }
    if(!meal.says.empty())
    {
        tell(player, meal.says, 0, meal.about);
    }
    // what doesn't fill the stomach is a drink by what it is, or it was eaten
    const bool drunk = meal.drink > 0 || (meal.food <= 0 && isDrink(kind));
    player->playFoodSound(!drunk, drunk);
    LOG(INFO) << "Food " << getName().getAnsi() << " " << getId() << " eaten by " << player->getId() << ": stomach "
              << player->getStomach()->getFoodShown() << " and " << player->getStomach()->getDrinkShown();
    _useDose(player);
    return true;
}

//=============================================================================

bool Food::_effect(PlayerObject* player, const Meal& meal)
{
    const char* const kNoUse = "combat_effects:no_additional_effect";
    const int32 amount = static_cast<int32>(meal.amount);
    switch(meal.effect)
    {
    case MealEffect::HealMind:
    {
        Ham* ham = player->getHam();
        const int32 healed = std::min(amount, ham->mMind.getModifiedHitPoints() - ham->mMind.getCurrentHitPoints());
        if(healed <= 0)
        {
            tell(player, kNoUse);
            return false;
        }
        ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, healed);
        tell(player, "combat_effects:food_mind_heal", healed);
        return true;
    }
    case MealEffect::Digest:
        if(player->getStomach()->getFood() <= 0)
        {
            tell(player, kNoUse);
            return false;
        }
        player->getStomach()->add(-meal.amount, 0);
        tell(player, "combat_effects:feel_hungry");
        return true;
    case MealEffect::SlowDots:
        if(!gLastingManager->shorten(player, amount))
        {
            tell(player, kNoUse);
            return false;
        }
        tell(player, "combat_effects:slow_dot_done", amount);
        return true;
    case MealEffect::BurstRun:
        return burstRunByFood(player, amount, static_cast<int>(meal.second));
    case MealEffect::Roar:
        if(!gCombatManager->roar(player, static_cast<float>(meal.amount)))
        {
            return false;
        }
        tell(player, "combat_effects:instant_wookiee_roar");
        return true;
    default:
        return true;
    }
}

//=============================================================================

void Food::_useDose(PlayerObject* player)
{
    // a number of doses, or a thing that is gone with the first
    const int32 left = hasAttribute("counter_uses_remaining") ? static_cast<int32>(getAttribute<float>("counter_uses_remaining")) - 1 : 0;
    if(left > 0)
    {
        setAttributeIncDB("counter_uses_remaining", std::to_string(left));
        gMessageLib->sendUpdateUses(this, player);
        return;
    }

    gObjectFactory->deleteObjectFromDB(this);
    gMessageLib->sendDestroyObject(getId(), player);

    // Out of its container at once, so that nothing finds it there any
    // more. The object itself is still at work and goes a moment later.
    mUsedUp = true;
    if(Object* container = gWorldManager->getObjectById(getParentId()))
    {
        gContainerManager->removeObject(this, container);
    }
    player->getController()->addEvent(new ItemDeleteEvent(Anh_Utils::Clock::getSingleton()->getLocalTime() + 100, getId()), 100);
}
