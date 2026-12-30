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

#include "Trade.h"

#include "Bank.h"
#include "CombatManager.h"
#include "ContainerManager.h"
#include "CraftingSession.h"
#include "CraftingTool.h"
#include "Deed.h"
#include "PetManager.h"
#include "DroidManager.h"
#include "FactoryCrate.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "ResourceContainer.h"
#include "SurveyTool.h"
#include "TangibleEnums.h"
#include "Vendor.h"
#include "Weapon.h"
#include "WorldManager.h"
#include "DatabaseManager/Database.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"

namespace
{

// how long a request to trade can be answered
const uint64 kInvitationTime = 30000;

// containers can't be put into each other deeper than this; sf_SliceCarried looks as far
const int kMaxDepth = 10;

Inventory* inventoryOf(PlayerObject* player)
{
    return dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
}

bool isWorn(PlayerObject* player, Object* object)
{
    for(const auto& slot : *player->getEquipManager()->getSlotMap())
    {
        if(slot.second == object)
            return true;
    }

    return false;
}

// the places it takes in an inventory, with what is in it
uint32 sizeOf(Object* object)
{
    return 1 + object->getHeadCount();
}

// What of an object can change under the partner's eyes without the object
// going away: a stack's amount, the uses left, what a crate or a bag holds.
std::string stateOf(Object* object)
{
    static const char* const counters[] = { "counter_uses_remaining", "stacksize", "charges", "factory_count" };

    std::string state = std::to_string(object->getId());

    if(ResourceContainer* resource = dynamic_cast<ResourceContainer*>(object))
        state += "*" + std::to_string(resource->getAmount());

    for(const char* counter : counters)
    {
        if(object->hasAttribute(counter))
            state += "/" + object->getAttribute<std::string>(counter);
    }

    state += "(";
    for(uint64 id : *object->getObjects())
    {
        Object* content = gWorldManager->getObjectById(id);
        state += content ? stateOf(content) : "-";
    }
    return state + ")";
}

}

SkillTeachContainer::SkillTeachContainer()
{}


SkillTeachContainer::~SkillTeachContainer()
{
    mTradeSkills.clear();
}


void SkillTeachContainer::addSkill(uint32 nr, uint32 id)
{
    mTradeSkills.insert(
        std::make_pair(nr, gSkillManager->getSkillById(id))
    );
}


mySkillList* SkillTeachContainer::getList()
{
    return &mTradeSkills;
}

Skill* SkillTeachContainer::getEntry(uint32 nr)
{
    mySkillList::iterator it = mTradeSkills.find(nr);

    if(it != mTradeSkills.end())
    {
        return (*it).second;
    }

    return NULL;
}

Trade::Trade(PlayerObject* playerobject)
    : mTradingFin(false)
    , mAcceptTrade(false)
    , mCompleting(false)
    , mPlayerObject(playerobject)
    , mTeacherId(0)
    , mTaughtSince(0)
    , mAtBazaar()
    , mMoney(0)
{
}

Trade::~Trade()
{
}

//=============================================================================
//
// Has this player asked us for a trade, not too long ago? They are kept by the
// id, whoever asked may have left since.
//

bool Trade::verifyInvitation(PlayerObject* player)
{
    TradeInvitationMap::iterator it = mInvitations.find(player->getId());

    return it != mInvitations.end() && Anh_Utils::Clock::getSingleton()->getLocalTime() < it->second;
}

//=============================================================================

void Trade::tradeInvitationAdded(PlayerObject* inviter)
{
    //gets called by the inviter -> We (this) are the invited
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();

    for(TradeInvitationMap::iterator it = mInvitations.begin(); it != mInvitations.end();)
    {
        if(it->second <= now)
            it = mInvitations.erase(it);
        else
            ++it;
    }

    // asking again gives the full time again: the client shows a new request
    mInvitations[inviter->getId()] = now + kInvitationTime;
}

//=============================================================================

void Trade::deleteTradeInvitation(PlayerObject* player)
{
    mInvitations.erase(player->getId());
}

//=============================================================================

void Trade::_reset()
{
    mItemTradeList.clear();
    mMoney = 0;
    mTradingFin = false;
    mAcceptTrade = false;
    mCompleting = false;
}

//=============================================================================

void Trade::beginTradeSession(PlayerObject* partner)
{
    _reset();
    deleteTradeInvitation(partner);
    mPlayerObject->setTradePartner(partner->getId());
    mPlayerObject->setTradeStatus(true);
}

//=============================================================================

void Trade::cancelTradeSession()
{
    gMessageLib->sendAbortTradeMessage(mPlayerObject);
    mPlayerObject->setTradePartner(0);
    mPlayerObject->setTradeStatus(false);
    _reset();
}

//=============================================================================

void Trade::endTradeSession()
{
    gMessageLib->sendTradeCompleteMessage(mPlayerObject);
    mPlayerObject->setTradePartner(0);
    mPlayerObject->setTradeStatus(false);
    _reset();
}

//=============================================================================

void Trade::updateCash(uint32 amount)
{
    Inventory* inventory = inventoryOf(mPlayerObject);

    inventory->setCredits(inventory->getCredits() + amount);

    gMessageLib->sendInventoryCreditsUpdate(mPlayerObject);
}

//=============================================================================

//
// Something can still name a container as its parent when that has let go of it:
// food that has just been eaten. So the container has to know it too.
//

Trade::Place Trade::_findPlace(Object* object)
{
    Inventory* inventory = inventoryOf(mPlayerObject);
    if(!inventory)
        return Place_Elsewhere;

    for(int depth = 0; object && depth < kMaxDepth; ++depth)
    {
        // what is in a factory crate is only the pattern for what comes out of it
        if(depth && dynamic_cast<FactoryCrate*>(object))
            return Place_Elsewhere;

        if(object->getParentId() == inventory->getId())
            return inventory->hasObject(object->getId()) ? Place_Inventory : Place_Elsewhere;

        // The bank and the datapad belong to the player himself too, and so do
        // his bare hands; only items are worn.
        if(object->getParentId() == mPlayerObject->getId())
        {
            if(!dynamic_cast<Item*>(object) || object == mPlayerObject->getEquipManager()->getDefaultWeapon() || !isWorn(mPlayerObject,object))
                return Place_Elsewhere;

            return depth ? Place_InWorn : Place_Worn;
        }

        Object* container = gWorldManager->getObjectById(object->getParentId());
        if(!container || !container->hasObject(object->getId()))
            return Place_Elsewhere;

        object = container;
    }

    return Place_Elsewhere;
}

//=============================================================================

bool Trade::hasWithHim(Object* object)
{
    const Place place = _findPlace(object);

    return place == Place_Inventory || place == Place_InWorn;
}

//=============================================================================
//
// What can't be handed over, however much it is the player's own. It goes for
// what is in a container too.
//

bool Trade::_mayBeTraded(Object* object)
{
    // A crafting tool at work: the item it makes is already its maker's. It
    // gets that item from the session, which may still wait for the database.
    if(CraftingTool* tool = dynamic_cast<CraftingTool*>(object))
    {
        CraftingSession* session = mPlayerObject->getCraftingSession();
        if(tool->getCurrentItem() || (session && session->getTool() == tool))
            return false;
    }

    // its structure is on the way
    Deed* deed = dynamic_cast<Deed*>(object);
    if(deed && deed->isBeingPlaced())
        return false;

    if(object->hasInternalAttribute("no_trade"))
        return false;

    // patch notes, 17 July 2003: vendors can't be traded
    if(dynamic_cast<Vendor*>(object))
        return false;

    // the next sample would be taken with it
    if(dynamic_cast<SurveyTool*>(object) && (mPlayerObject->getSamplingState() || mPlayerObject->getSurveyState()))
        return false;

    // a resource this zone doesn't know yet can't be shown to the partner
    ResourceContainer* resource = dynamic_cast<ResourceContainer*>(object);
    if(resource && !resource->getResource())
        return false;

    for(uint64 id : *object->getObjects())
    {
        Object* content = gWorldManager->getObjectById(id);
        if(content && !_mayBeTraded(content))
            return false;
    }

    return true;
}

//=============================================================================
//
// What is worn goes to the inventory first. False if there is no room, which
// the player is told.
//

bool Trade::_takeOff(Item* item)
{
    Inventory*		inventory		= inventoryOf(mPlayerObject);
    EquipManager*	equipManager	= mPlayerObject->getEquipManager();

    if(!inventory->checkCapacity(static_cast<uint8>(sizeOf(item)), mPlayerObject) || !equipManager->unEquipItem(item))
        return false;

    item->ResetRadialMenu();
    item->setParentIdIncDB(inventory->getId());
    inventory->addObjectSecure(item);
    gContainerManager->updateObjectPlayerRegistrations(inventory, mPlayerObject, item, 0xffffffff);

    // the weapon in hand may have changed
    gCombatManager->sendWeaponRanges(mPlayerObject);

    return true;
}

//=============================================================================

bool Trade::ItemTradeCheck(uint64 ItemId)
{
    for(const TradeItem& item : mItemTradeList)
    {
        if(item.mId == ItemId)
            return true;
    }

    return false;
}

//=============================================================================
//
// Is this object the one meant, or in it, or the bag it is in, or what that bag
// is in? Not the inventory and the player himself, though.
//

bool Trade::_concerns(const TradeItem& item, Object* object)
{
    Object* holder = object;
    for(int depth = 0; holder && depth < kMaxDepth; ++depth)
    {
        if(holder->getId() == item.mId)
            return true;

        holder = gWorldManager->getObjectById(holder->getParentId());
    }

    holder = gWorldManager->getObjectById(item.mId);
    if(holder)
        holder = gWorldManager->getObjectById(item.mTakenFrom ? item.mTakenFrom : holder->getParentId());

    Inventory* inventory = inventoryOf(mPlayerObject);
    for(int depth = 0; holder && holder != inventory && holder != mPlayerObject && depth < kMaxDepth; ++depth)
    {
        if(holder == object)
            return true;

        holder = gWorldManager->getObjectById(holder->getParentId());
    }

    return false;
}

//=============================================================================

bool Trade::isOffered(Object* object)
{
    for(const TradeItem& item : mItemTradeList)
    {
        if(_concerns(item, object))
            return true;
    }

    return false;
}

//=============================================================================

bool Trade::isHeld(Object* object)
{
    return object && ((mCompleting && isOffered(object)) || (isAtBazaar() && _concerns(mAtBazaar, object)));
}

//=============================================================================
//
// Only what the player has with him, and only once: not with something it is
// in either, nor with something in it.
//

bool Trade::ItemTradeAdd(TangibleObject* addedItem)
{
    Item* item = dynamic_cast<Item*>(addedItem);

    // other things have no row of their own that could be given to the partner
    if(!(item && item->getTangibleGroup() == TanGroup_Item) && !dynamic_cast<ResourceContainer*>(addedItem))
        return false;

    const Place place = _findPlace(addedItem);
    if(place == Place_Elsewhere || isOffered(addedItem) || !_mayBeTraded(addedItem))
        return false;

    if(place == Place_Worn && !_takeOff(item))
        return false;

    TradeItem offered;
    offered.mId			= addedItem->getId();
    offered.mGroup		= addedItem->getTangibleGroup();
    offered.mState		= stateOf(addedItem);
    offered.mTakenFrom	= 0;
    mItemTradeList.push_back(offered);

    return true;
}

//=============================================================================
//
// Whether it may be given to the partner is the DroidManager's or the PetManager's to say.
//

bool Trade::ItemTradeAdd(IntangibleObject* device, uint32_t group)
{
    TradeItem offered;
    offered.mId			= device->getId();
    offered.mGroup		= group;
    offered.mTakenFrom	= 0;
    mItemTradeList.push_back(offered);

    return true;
}

//=============================================================================
//
// Between adding something and the end of the trade it can be eaten, split,
// destroyed, put on, or left somewhere, also from within a bag.
//

bool Trade::checkOffer()
{
    for(const TradeItem& item : mItemTradeList)
    {
        Object* object = gWorldManager->getObjectById(item.mId);

        if(item.mGroup == kTradeDroid)
        {
            DroidDevice* device = dynamic_cast<DroidDevice*>(object);
            if(!device || !gDroidManager->mayGive(mPlayerObject, device))
                return false;
            continue;
        }
        if(item.mGroup == kTradePet)
        {
            PetDevice* device = dynamic_cast<PetDevice*>(object);
            if(!device || !gPetManager->mayGive(mPlayerObject, device))
                return false;
            continue;
        }

        if(!object || !hasWithHim(object) || stateOf(object) != item.mState || !_mayBeTraded(object))
        {
            LOG(INFO) << "Trade: " << item.mId << " offered by " << mPlayerObject->getId() << " is gone or has changed";
            return false;
        }
    }

    return true;
}

//=============================================================================
//
// From here until the database has answered nobody else may use the things up:
// a junk dealer's window, a loot kit, a medic's search for the next stimpack.
// They all look for things in the inventory or for things that belong to it.
//

void Trade::takeOffered()
{
    for(TradeItem& item : mItemTradeList)
    {
        if(item.mGroup != kTradeDroid && item.mGroup != kTradePet)
            _takeOut(item);
    }
}

void Trade::_takeOut(TradeItem& item)
{
    Object* object		= gWorldManager->getObjectById(item.mId);
    Object* container	= object ? gWorldManager->getObjectById(object->getParentId()) : NULL;
    if(!container)
        return;

    item.mTakenFrom = container->getId();
    container->removeObject(object);
    object->setParentId(0);
}

//=============================================================================

void Trade::putBackOffered()
{
    for(TradeItem& item : mItemTradeList)
        _putBack(item);
}

void Trade::putBackEverything()
{
    putBackOffered();
    _putBack(mAtBazaar);
}

void Trade::_putBack(TradeItem& item)
{
    if(!item.mTakenFrom)
        return;

    Object* object		= gWorldManager->getObjectById(item.mId);
    Object* container	= gWorldManager->getObjectById(item.mTakenFrom);
    item.mTakenFrom = 0;

    if(!container)
        container = inventoryOf(mPlayerObject);

    if(!object || !container)
        return;

    object->setParentId(container->getId());
    container->addObjectSecure(object);
}

//=============================================================================
//
// He may only sell what he has with him and doesn't wear, a bag only empty unless
// filled is allowed (at vendors).
//

uint32 Trade::checkSale(TangibleObject* thing, bool filled)
{
    if(!thing)
        return 2;		// You cannot sell an invalid item.

    // other things have no row of their own that could go to the terminal
    Item* item = dynamic_cast<Item*>(thing);
    if(!(item && item->getTangibleGroup() == TanGroup_Item) && !dynamic_cast<ResourceContainer*>(thing))
        return 21;		// You are not allowed to sell that item.

    if(isOffered(thing))
        return 19;		// That item is being traded.

    if(dynamic_cast<FactoryCrate*>(gWorldManager->getObjectById(thing->getParentId())))
        return 20;		// It is in a crate.

    const Place place = _findPlace(thing);
    if(place == Place_Elsewhere)
        return 8;		// You cannot sell an item you do not own.

    if(!filled && !dynamic_cast<FactoryCrate*>(thing) && !thing->getObjects()->empty())
        return 22;		// You can only sell empty containers.

    return place == Place_Worn || !_mayBeTraded(thing) ? 21 : 0;
}

//=============================================================================

void Trade::startAtBazaar(uint64 listing, Object* sold)
{
    mAtBazaar.mId			= listing;
    mAtBazaar.mTakenFrom	= 0;

    if(sold)
        _takeOut(mAtBazaar);
}

//=============================================================================

bool Trade::finishAtBazaar(uint64 listing)
{
    if(mAtBazaar.mId != listing)
        return false;

    _putBack(mAtBazaar);
    mAtBazaar.mId = 0;
    return true;
}

//=============================================================================
//
// What the player gives away makes room for what he gets. Whoever doesn't get
// more than he gives never needs any.
//

bool Trade::checkTradeListtoInventory(Trade* partnerTrade)
{
    Inventory* inventory = inventoryOf(mPlayerObject);

    if(!inventory)
    {
        DLOG(INFO) << "Trade::checkTradeListtoInventory():: No inventory for " << mPlayerObject->getId();
        return(false);
    }

    uint32 leaving	= 0;
    uint32 coming	= 0;
    int droids		= 0;
    int pets		= 0;

    for(const TradeItem& item : mItemTradeList)
    {
        Object* object = gWorldManager->getObjectById(item.mId);
        if(item.mGroup == kTradeDroid)
            --droids;
        else if(item.mGroup == kTradePet)
            --pets;
        else if(object && _findPlace(object) == Place_Inventory)
            leaving += sizeOf(object);
    }

    for(const TradeItem& item : partnerTrade->getItems())
    {
        if(item.mGroup == kTradeDroid)
            ++droids;
        else if(item.mGroup == kTradePet)
            ++pets;
        else if(Object* object = gWorldManager->getObjectById(item.mId))
            coming += sizeOf(object);
    }

    if((droids > 0 && !gDroidManager->hasRoom(mPlayerObject, droids)) || (pets > 0 && !gPetManager->hasRoom(mPlayerObject, pets)))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("pet/pet_menu", "sys_too_many_stored"), mPlayerObject);
        return false;
    }

    if(coming > leaving && inventory->getHeadCount() + coming > inventory->getCapacity() + leaving)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "inv_full"), mPlayerObject);
        return false;
    }

    return(true);
}

//=============================================================================
//
// the change of the owner in the db, for what this player gives
//

void  Trade::processTradeListPreTransaction(Transaction* mTransaction, PlayerObject* receiver)
{
    const char* galaxy = gWorldManager->getDatabase()->galaxy();
    const uint64 inventoryId = receiver->getId() + INVENTORY_OFFSET;

    for(const TradeItem& item : mItemTradeList)
    {
        if(item.mGroup == kTradeDroid)
        {
            mTransaction->addQuery("UPDATE %s.droids SET parent = %" PRIu64 " WHERE nr = %" PRIu64 " AND parent = %" PRIu64 "", galaxy,
                static_cast<uint64>(receiver->getId() + DATAPAD_OFFSET), (item.mId - kFirstDroidDevice) / 8, static_cast<uint64>(mPlayerObject->getId() + DATAPAD_OFFSET));
            continue;
        }
        if(item.mGroup == kTradePet)
        {
            mTransaction->addQuery("UPDATE %s.pets SET parent = %" PRIu64 " WHERE nr = %" PRIu64 " AND parent = %" PRIu64 "", galaxy,
                static_cast<uint64>(receiver->getId() + DATAPAD_OFFSET), (item.mId - kFirstPetDevice) / 8, static_cast<uint64>(mPlayerObject->getId() + DATAPAD_OFFSET));
            continue;
        }

        const char* table = (item.mGroup == TanGroup_ResourceContainer) ? "resource_containers" : "items";

        mTransaction->addQuery("UPDATE %s.%s SET parent_id = %" PRIu64 " WHERE id = %" PRIu64 "", galaxy, table, inventoryId, item.mId);
    }
}

//=============================================================================

