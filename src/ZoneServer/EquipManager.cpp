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

#include "ZoneServer/EquipManager.h"



#include "Utils/logger.h"

#include "MessageLib/MessageLib.h"

#include "ZoneServer/AttachmentManager.h"
#include "ZoneServer/CombatManager.h"
#include "ZoneServer/FactionManager.h"
#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/SpatialIndexManager.h"
#include "ZoneServer/Inventory.h"
#include "ZoneServer/Lightsaber.h"
#include "ZoneServer/VisibilityManager.h"
#include "ZoneServer/SkillManager.h"
#include "ZoneServer/Object.h"
#include "ZoneServer/Weapon.h"
#include "ZoneServer/WeaponLastingManager.h"
#include "ZoneServer/WorldManager.h"


namespace {

common::Encumbrance encumbranceOf(Object* object)
{
    const auto line = [object] (const char* name) {
        return object->hasAttribute(name) ? common::EncumbranceOf(object->getAttribute<std::string>(name)) : 0;
    };
    common::Encumbrance encumbrance;
    encumbrance.health = line("cat_armor_encumbrance.armor_health_encumbrance");
    encumbrance.action = line("cat_armor_encumbrance.armor_action_encumbrance");
    encumbrance.mind = line("cat_armor_encumbrance.armor_mind_encumbrance");
    return encumbrance;
}

}

EquipManager::EquipManager() :
    mDefaultWeapon(NULL)
{
    mEquipSlots = 0;
}

//=============================================================================

EquipManager::~EquipManager()
{
    ObjectList* objList = getEquippedObjects();
    ObjectList::iterator it = objList->begin();

    while(it != objList->end())
    {
        if(gWorldManager->existObject((*it)))
        {
            gWorldManager->destroyObject((*it));
        }
        else
        {
            SAFE_DELETE(*it);
        }
        it++;
    }

    delete objList;

    mSlotMap.clear();
    mObjectMap.clear();
}

ObjectList* EquipManager::getEquippedObjects()
{
    ObjectList* result = new ObjectList();
    ObjectSlotMap::iterator it = mObjectMap.begin();

    while(it != mObjectMap.end())
    {
        ObjectList::iterator ot = result->begin();

        bool hasObject = false;
        while(ot != result->end())
        {
            if((*ot) == (*it).first)
            {
                hasObject = true;
            }
            ot++;
        }

        if(!hasObject)
            result->push_front(it->first);


        it++;
    }

    return result;
}




//=============================================================================
//
// remove an object from all slots it occupies, returns nr of occurances removed
//

uint8 EquipManager::removeEquippedObject(Object* object)
{
    return removeEquippedObject(object->getEquipSlotMask());
}

//=============================================================================
//
// remove object(s) from the slotmask given
//

uint8 EquipManager::removeEquippedObject(uint64 slotMask)
{
    uint8 occurance = 0;

    for(uint64 slot = 1; slot < CREATURE_MAX_SLOT; slot = slot << 1)
    {
        if((slotMask & slot) == slot)
        {
            SlotMap::iterator	it = mSlotMap.find((CreatureEquipSlot)slot);

            if(it != mSlotMap.end())
            {
                Object*	object = (*it).second;

                freeEquipSlot((CreatureEquipSlot)slot);

                mSlotMap.erase(it);

                ObjectSlotMap::iterator ot = mObjectMap.find(object);
                if(ot != mObjectMap.end())
                    mObjectMap.erase(ot);

                ++occurance;
            }

        }
    }

    return(occurance);
}

//=============================================================================
//
// return an object by a slot given
//

Object* EquipManager::getEquippedObject(CreatureEquipSlot slot)
{
    if(!slot || mSlotMap.empty()) { //Crash bug patch: http://paste.swganh.org/viewp.php?id=20100627004133-026ea7b07136cfad7a5463216da5ab96
        //gLogger->log(LogManager::WARNING,"EquipManager::getEquippedObject could not locate slot given(%u), or the SlotMap was empty.",slot);
        //slotmap is regularly empty when we test for the left hand slot in the playerobjectfactory
        return(NULL);
    }
    SlotMap::iterator it = mSlotMap.find(slot);

    if(it != mSlotMap.end())
    {
        return((*it).second);
    }

    return(NULL);
}

//=============================================================================
//
// add an object according to its slot definitions, remove objects with slot conflicts
// the return is NOT irrelevant as it might not have a valid slot attached

bool EquipManager::addEquippedObject(Object* object)
{
    int8 result = addEquippedObject(object->getEquipSlotMask(), object);
    return(result != 0);
}

//=============================================================================
//
// add an object manually to the slots given, remove objects with slot conflicts
//

uint8 EquipManager::addEquippedObject(uint64 slotMask,Object* object)
{
    SlotMap::iterator	it;
    ObjectSlotMap::iterator ot;
    uint8			occurance = 0;

    for(uint64 slot = 1; slot < CREATURE_MAX_SLOT; slot = slot << 1)
    {
        if((slotMask & slot) == slot)
        {
            // free the occupied slot(s)
            it = mSlotMap.find((CreatureEquipSlot)slot);
            if(it != mSlotMap.end())
            {
                ot = mObjectMap.find(it->second);

                //Correct the First Map
                it->second = object;

                //Correct th Second Map
                mObjectMap.erase(ot);
                mObjectMap.insert(std::make_pair(object, (CreatureEquipSlot)slot));

                ++occurance;
            }
            else
            {
                mSlotMap.insert(std::make_pair((CreatureEquipSlot)slot, object));
                mObjectMap.insert(std::make_pair(object, (CreatureEquipSlot)slot));
            }
        }
    }

    return(occurance);
}

//=============================================================================
bool EquipManager::equipDefaultWeapon()
{
    // make sure slot is empty
    if(getEquippedObject(CreatureEquipSlot_Hold_Left))
    {
        return(false);
        //removeEquippedObject(CreatureEquipSlot_Weapon);
    }

    // equip the default weapon
    addEquippedObject(CreatureEquipSlot_Hold_Left,mDefaultWeapon);
    return(true);
}

//=============================================================================

bool EquipManager::EquipItem(Object* object)
{
    if(!CheckEquipable(object))
        return false;

    PlayerObject*	owner		= dynamic_cast<PlayerObject*> (getParent());
    Item* item = dynamic_cast<Item*>(object);

    if(!item || !owner)
        return false;

    addEquippedObject(object);

    //Update the Equipped List
    gMessageLib->sendEquippedListUpdate_InRange(owner);
    updateWorn();

    // weapon update
    if(item->getItemFamily() == ItemFamily_Weapon)
    {
        gMessageLib->sendWeaponIdUpdate(owner);
        owner->updateCombatLevel();

        Weapon* weapon = dynamic_cast<Weapon*>(item);
        if(weapon && !gCombatManager->isCertified(owner, weapon))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", "no_proficiency"), owner);
        }
        if(weapon && weapon->getGroup() == WeaponGroup_Saber)
        {
            gVisibilityManager->seen(owner, VisibilityManager::Saber);
        }
    }

    return true;
}

//=============================================================================

bool EquipManager::unEquipItem(Object* object)
{

    Item* item = dynamic_cast<Item*>(object);
    if(!item)
    {
        DLOG(WARNING) << "Inventory::unEquipItem : No Item object ID : " << object->getId();
        return false;
    }

    PlayerObject*	owner		= dynamic_cast<PlayerObject*> (this->getParent());
    if(!owner)
    {
        DLOG(WARNING) << "Inventory::unEquipItem : No one has it equipped";
        return false;
    }

    //client forces us to stop performing at this point as he unequips the instrument if he is not dancing
    if((item->getItemFamily() == ItemFamily_Instrument) && (owner->getPerformingState() != PlayerPerformance_Dance))
    {
        gEntertainerManager->stopEntertaining(owner);
    }

    //equipped objects are always contained by the Player
    //unequipped ones by the inventory!

    Inventory*		inventory		=	dynamic_cast<Inventory*>(getEquippedObject(CreatureEquipSlot_Inventory));
    uint64			parentId		=	inventory->getId();


    //gMessageLib->sendDestroyObject_InRange(object->getId(),owner,false);
    removeEquippedObject(object);

    //check whether the hairslot is now free
    TangibleObject*				playerHair		= dynamic_cast<TangibleObject*>(owner->getHair());//dynamic_cast<TangibleObject*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hair));
    TangibleObject*				playerHairSlot	= dynamic_cast<TangibleObject*>(getEquippedObject(CreatureEquipSlot_Hair));
    if((!playerHairSlot)&&playerHair)
    {
        //if we have hair equip it
        addEquippedObject(CreatureEquipSlot_Hair,playerHair);
    }

    // the list without the item (sent before it was taken out, clients kept wearing it)
    gMessageLib->sendEquippedListUpdate_InRange(owner);
    updateWorn();

    // if we unequiped our weapon, set the unarmed default weapon
    if(item->getItemFamily() == ItemFamily_Weapon && (item->getEquipSlotMask() & CreatureEquipSlot_Hold_Left) == CreatureEquipSlot_Hold_Left)
    {
        equipDefaultWeapon();
    }

    if(item->getItemFamily() == ItemFamily_Weapon)
    {
        gMessageLib->sendWeaponIdUpdate(owner);
        owner->updateCombatLevel();
        // it may change hands now, or leave the zone
        gWeaponLastingManager->save();
    }

    return true;
}
//=============================================================================

// "Only Master Bounty Hunters, Commandos, Squad Leaders, and Rangers can wear Mandalorian Armor" (armorsmiths' forum, May 2004). Bounty hunter's armor is for all.
static bool isMandalorian(Item* item)
{
    return std::string(item->getModelString().getAnsi()).find("/armor/mandalorian/") != std::string::npos;
}

static bool mayWearMandalorian(PlayerObject* player)
{
    for(const char* master : {"combat_bountyhunter_master", "combat_commando_master", "outdoors_squadleader_master", "outdoors_ranger_master"})
    {
        const Skill* skill = gSkillManager->getSkillByName(master);
        if(skill && player->checkSkill(skill->mId))
        {
            return true;
        }
    }
    return false;
}

//=============================================================================

bool EquipManager::CheckEquipable(Object* object)
{
    Item* item = dynamic_cast<Item*>(object);
    PlayerObject*	owner		= dynamic_cast<PlayerObject*> (getParent());

    if(!item)
    {
        return(false);
    }

    if(!owner)
    {
        return(false);
    }

    // don't equip music instruments or weapons while performing

    if((owner->getPerformingState())&&((item->getItemFamily() == ItemFamily_Instrument) || (item->getItemFamily() == ItemFamily_Weapon)))
    {
        return(false);
    }

    // check items equip restrictions, first check race and gender
    uint64 filter1 = item->getEquipRestrictions() & 0xFFF;
    uint64 filter2 = owner->getRaceGenderMask() & 0xFFF;

    if((filter1 & filter2) != filter2)
    {
        gMessageLib->SendSystemMessage(L"You can't equip this item.", owner);
        return(false);
    }

    // then check, if we need to be jedi: an initiate is one ("the ability to craft your first lightsaber": client, jedi_trials)
    filter1 = item->getEquipRestrictions() & 0xF000;
    const Skill* initiate = filter1 ? gSkillManager->getSkillByName("force_title_jedi_rank_01") : NULL;

    if(filter1 && !(initiate && owner->checkSkill(initiate->mId)))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("jedi_spam", "no_equip_lightsaber"), owner);
        return(false);
    }

    // then the side they are on
    if(!gFactionManager->mayWear(owner, item->getItemType()))
    {
        return(false);
    }

    // A Jedi's own lightsaber, with a blade.
    Weapon* saber = dynamic_cast<Weapon*>(item);
    if(saber && !lightsaber::mayWield(owner, saber))
    {
        return(false);
    }

    // "You must have the skill ... to wear this robe."
    const bool said = item->hasAttribute("skill_required");
    if(said || item->hasInternalAttribute("skill_required"))
    {
        // the client's name of the skill: "@skl_n:force_title_jedi_rank_02"
        std::string name = said ? item->getAttribute<std::string>("skill_required") : item->getInternalAttribute<std::string>("skill_required");
        name = name.substr(name.rfind(':') + 1);
        const Skill* skill = gSkillManager->getSkillByName(name.c_str());
        if(skill && !owner->checkSkill(skill->mId))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("jedi_spam", "must_be_higher_rank", "", "", "", "", "skl_n", name), owner);
            return(false);
        }
    }

    if(isMandalorian(item) && !mayWearMandalorian(owner))
    {
        // the client has no words for it
        gMessageLib->SendSystemMessage(L"Only master bounty hunters, commandos, squad leaders and rangers can wear Mandalorian armor.", owner);
        return(false);
    }

    // Grenades and disposable heavy weapons are used from the inventory: in the hand they would shoot for ever.
    if(gCombatManager->isUsedUp(dynamic_cast<Weapon*>(item)))
    {
        gMessageLib->SendSystemMessage(L"You can't equip this item.", owner);
        return(false);
    }

    uint64 filter3 = CreatureEquipSlot_Datapad & CreatureEquipSlot_Bank & CreatureEquipSlot_Inventory & CreatureEquipSlot_Mission;
    if(filter3 && item->getEquipSlotMask())
    {
        gMessageLib->SendSystemMessage(L"Attention!!! the Equip - BitMask is messedup.", owner);
        return(false);
    }
    return _canBear(owner, object);
}

//=============================================================================
//
// What lies in the piece's slots comes off for it. Who has too much on already, because a
// buff is over, keeps it on, but can't put on more of it.

bool EquipManager::_canBear(PlayerObject* owner, Object* object)
{
    const common::Encumbrance own = encumbranceOf(object);
    common::Encumbrance all = own;
    Object* last = NULL;
    for (const auto& slot : mObjectMap)
    {
        // an object has an entry for each of its slots, one after the other
        if (slot.first != last && slot.first != object && !(slot.first->getEquipSlotMask() & object->getEquipSlotMask()))
        {
            all.Add(encumbranceOf(slot.first));
        }
        last = slot.first;
    }

    const Ham* ham = owner->getHam();
    const struct { const char* name; const HamProperty& stat; int32 own; int32 all; } stats[] = {
        {"Strength", ham->mStrength, own.health, all.health}, {"Constitution", ham->mConstitution, own.health, all.health},
        {"Quickness", ham->mQuickness, own.action, all.action}, {"Stamina", ham->mStamina, own.action, all.action},
        {"Focus", ham->mFocus, own.mind, all.mind}, {"Willpower", ham->mWillpower, own.mind, all.mind},
    };
    for (const auto& each : stats)
    {
        if (!common::CanBear(each.own, each.all, each.stat.getWithoutArmor()))
        {
            // the client has no words for it
            const std::string text = std::string("You can't wear this: its encumbrance would bring your ") + each.name + " below 1.";
            gMessageLib->SendSystemMessage(std::wstring(text.begin(), text.end()), owner);
            return false;
        }
    }
    return true;
}

//=============================================================================

void EquipManager::updateWorn(bool sendUpdate)
{
    if (PlayerObject* owner = dynamic_cast<PlayerObject*>(mParent))
    {
        _updateEncumbrance(owner, sendUpdate);
        owner->setWornMods(gAttachmentManager->wornMods(this), sendUpdate);
    }
}

void EquipManager::_updateEncumbrance(PlayerObject* owner, bool sendUpdate)
{
    common::Encumbrance all;
    Object* last = NULL;
    for (const auto& slot : mObjectMap)
    {
        if (slot.first != last)
        {
            all.Add(encumbranceOf(slot.first));
        }
        last = slot.first;
    }
    if (all == mEncumbrance)
    {
        return;
    }
    const common::Encumbrance before = mEncumbrance;
    mEncumbrance = all;
    if (sendUpdate)
    {
        gMessageLib->sendEncumbranceUpdateCreo4(owner, before);
    }
    owner->getHam()->changeEncumbrance(all, sendUpdate);
}
