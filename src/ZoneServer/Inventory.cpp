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

#include "Inventory.h"
#include "CraftingTool.h"
#include "PlayerObject.h"
#include "ResourceContainer.h"
#include "WorldManager.h"
#include "ContainerManager.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "Utils/utils.h"

#include <algorithm>
#include <cassert>
#include <limits>
#include <memory>

//=============================================================================

Inventory::Inventory() : TangibleObject()
{
    mTanGroup = TanGroup_Inventory;
    mObjectLoadCounter = 1000;
}

//=============================================================================
//
// just removes all objects, dont need to send destroys to the client, since it always should be erased along with a parent
//
Inventory::~Inventory()
{
}

//=============================================================================


//============================================================================
// checks whether we have enough space in the inventory to accomodate
// amount items
bool Inventory::checkSlots(uint8 amount)
{
    // please note that just counting the amount of items is bound to be faulty as certain items
    // can (in theory) occupy more than one slot
    // we should iterate the list and count each items volume!
    // please note too, that Im not certain of the clients involvement of this
    // at this point the inventories max capacity is stored in the db table inventory_types
    return getObjects()->size() + amount <= mMaxSlots;
}

//=============================================================================
//
// The database gets the change, not the new amount: a trade that is still being
// written there changes the same row, and in no certain order. False if there
// is not enough, or more than can be carried.
//

bool Inventory::updateCredits(int32 amount, bool saved)
{
    const int64 credits = static_cast<int64>(mCredits) + amount;
    if(credits < 0 || credits > std::numeric_limits<int32>::max())
        return(false);

    mCredits += amount;

    if(mParent->getType() == ObjType_Player)
        gMessageLib->sendInventoryCreditsUpdate(dynamic_cast<PlayerObject*>(mParent));

    if(!saved)
        gWorldManager->getDatabase()->executeSqlAsync(NULL,NULL,"UPDATE %s.inventories set credits=credits+%i WHERE id=%" PRIu64 "",gWorldManager->getDatabase()->galaxy(),amount,mId);
    

    return(true);
}

//=============================================================================

void Inventory::handleObjectReady(Object* object,DispatchClient* client)
{
	TangibleObject* tangibleObject = dynamic_cast<TangibleObject*>(object);
	if(!tangibleObject)
	{
		LOG(FATAL) << "Inventory::handleObjectReady : Not a tangible ???";
		assert(false && "Inventory::handleObjectReady object is not tangible");
		return;
	}
	
	// A temporary item (a corpse's loot, NonPersistentItemFactory) comes
	// without a parent: it is in this inventory, or the client puts it in
	// the world and the loot window shows nothing.
	if (!tangibleObject->getParentId())
	{
		tangibleObject->setParentId(this->getId());
	}

	// reminder: objects are owned by the global map, inventory only keeps references
	addObjectSecure(object);

	//initialize the Object and add it to the main Object map; a creature's
	// (corpse's) inventory isn't a world object itself, so its items are
	// only registered (placing them in the world through it found no
	// parent and crashed)
	gWorldManager->addObject(object, gWorldManager->getObjectById(this->getId()) == NULL);

	//let the containermanager take care of creation
	gContainerManager->createObjectToRegisteredPlayers(this, object);
}

//=============================================================================

static void addWithContent(Object* object, std::vector<Item*>& items)
{
    Item* item = dynamic_cast<Item*>(object);
    if (!item)
    {
        return;
    }
    items.push_back(item);
    // Bags and opened containers; not a factory's crate, what is packed in it stays new.
    if (item->getItemFamily() == ItemFamily_Wearable || item->getItemType() == ItemType_UnlockedContainer)
    {
        for (uint64 id : *item->getObjects())
        {
            addWithContent(gWorldManager->getObjectById(id), items);
        }
    }
}

std::vector<Item*> Inventory::belongings()
{
    std::vector<Item*> items;
    for (uint64 id : *getObjects())
    {
        addWithContent(gWorldManager->getObjectById(id), items);
    }
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(this->getParentId())))
    {
        const std::unique_ptr<ObjectList> worn(player->getEquipManager()->getEquippedObjects());
        for (Object* object : *worn)
        {
            addWithContent(object, items);
        }
    }
    return items;
}

//=============================================================================

bool Inventory::wearsOut(Item* item)
{
    const uint32 family = item->getItemFamily();
    if (item->hasInternalAttribute("no_wear"))
    {
        return false;
    }
    return family == ItemFamily_Wearable || family == ItemFamily_SurveyTools || family == ItemFamily_CraftingTools;
}

//=============================================================================
//
// Those that wear out, by name, so that the same kinds are together.
//

void Inventory::_insurable(bool insured, SortedInventoryItemList* list)
{
    list->clear();
    for (Item* item : belongings())
    {
        if (wearsOut(item) && item->hasInternalAttribute("insured") && item->getInternalAttribute<bool>("insured") == insured
                && item->hasAttribute("original_name"))
        {
            list->push_back(std::make_pair(BString(item->getAttribute<std::string>("original_name").c_str()), item->getId()));
        }
    }
    std::stable_sort(list->begin(), list->end(), [] (const auto& a, const auto& b)
        { return Anh_Utils::cmpistr(a.first.getAnsi(), b.first.getAnsi()) < 0; });
}

void Inventory::getUninsuredItems(SortedInventoryItemList* insuranceList)
{
    _insurable(false, insuranceList);
}

void Inventory::getInsuredItems(SortedInventoryItemList* insuranceList)
{
    _insurable(true, insuranceList);
}

//=============================================================================
bool Inventory::itemExist(uint32 familyId, uint32 typeId)
{
    bool found = false;
    ObjectIDList::iterator invObjectIt = getObjects()->begin();

    // Items inside inventory and child objects.
    while (invObjectIt != getObjects()->end())
    {
        Object* object = getObjectById(*invObjectIt);
        Item* item = dynamic_cast<Item*>(object);
        if (item)
        {
            if ((item->getItemFamily() == familyId) && (item->getItemType() == typeId))
            {
                found = true;
                break;
            }
        }
        invObjectIt++;
    }

    if (!found)
    {
        // Items equipped by the player.
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(this->getParentId()));
        if(!player)
            return found;

        ObjectList* objList = player->getEquipManager()->getEquippedObjects();
        ObjectList::iterator equippedObjectIt = objList->begin();

        while (equippedObjectIt != objList->end())
        {
            Object* object = (*equippedObjectIt);
            Item* item = dynamic_cast<Item*>(object);
            if (item)
            {
                if ((item->getItemFamily() == familyId) && (item->getItemType() == typeId))
                {
                    found = true;
                    break;
                }
            }
            equippedObjectIt++;
        }
        delete objList;
    }
    return found;
}

//=============================================================================
//check for the containers capacity and return a fitting error message if necessary
//

bool Inventory::checkCapacity(uint8 amount, PlayerObject* player, bool sendMsg)
{
    if(player&&(getCapacity() - getHeadCount() < amount))
    {
        if(sendMsg)
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "inv_full"), player);
        return false;
    }

    return true;
}
