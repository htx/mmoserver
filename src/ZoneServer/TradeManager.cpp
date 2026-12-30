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

#include "TradeManager.h"


#include "Utils/logger.h"

#include "Bank.h"
#include "BazaarTerminal.h"
#include "CharacterBuilderTerminal.h"
#include "Datapad.h"
#include "Deed.h"
#include "PetManager.h"
#include "DroidManager.h"
#include "Inventory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "TreasuryManager.h"
#include "WaypointObject.h"
#include "Wearable.h"
#include "Vendor.h"
#include "VendorManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "ContainerManager.h"
#include "ZoneOpcodes.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/Transaction.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/TradeCall.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/MessageOpcodes.h"
#include "Utils/clock.h"
#include "Utils/utils.h"

#include <algorithm>
#include <limits>

#include <cppconn/resultset.h>

namespace
{

// a window the player has open for something he gave away (a list of resources
// to survey) must not answer to it any more, nor to what is in it
void closeWindows(PlayerObject* player, Object* object)
{
    player->resetUICallbacks(object);

    for(uint64 id : *object->getObjects())
    {
        if(Object* content = gWorldManager->getObjectById(id))
            closeWindows(player,content);
    }
}

// Not more bytes than this, and no half letter (UTF-8) at the end.
std::string cutText(const std::string& text, size_t bytes)
{
    if(text.size() <= bytes)
        return text;

    while(bytes && (static_cast<unsigned char>(text[bytes]) & 0xC0) == 0x80)
        --bytes;

    return text.substr(0,bytes);
}

// from the terminal, when he sells, buys or fetches
const float kBazaarRange = 16.0f;

// Why it didn't work, in the client's numbers for it: each kind of answer has
// texts of its own, and some numbers none at all. The refusals are those of the
// sf_Trade functions.

uint32 saleAnswer(int64 outcome)
{
    if(outcome > 0)
        return 0;

    switch(outcome)
    {
        case  -1:	return 2;	// You cannot sell an invalid item.
        case  -5:	return 4;	// You must specify a valid sale price.
        case  -6:	return 9;	// You do not have enough credits.
        case  -9:	return 13;	// You have too many auctions on the commodities market.
        case -10:	return 22;	// You can only sell empty containers.
        case -11:	return 5;	// Invalid sale duration.
        case -12:	return 8;	// You cannot sell an item you do not own.
        case -14:	return 24;	// You have more vendors than you can manage.
        case -15:	return 25;	// This vendor is at maximum capacity.
        case -16:	return 16;	// The vendor is deactivated.
        default:	return 3;	// The local market is malfunctioning.
    }
}

uint32 purchaseAnswer(int64 outcome)
{
    if(outcome > 0)
        return 0;

    switch(outcome)
    {
        case  -3:	return 11;	// Your purchase request was rejected.
        case  -6:	return 9;	// You don't have enough money to buy that item.
        default:	return 10;	// The purchase failed.
    }
}

uint32 bidAnswer(int64 outcome)
{
    if(outcome > 0)
        return 0;

    switch(outcome)
    {
        case  -3:	return 11;	// The bid was rejected.
        case  -6:	return 9;	// You don't have enough money to place that bid.
        case -17:
        case -18:	return 23;	// The bid failed. You have been outbid.
        default:	return 10;	// The bid was invalid.
    }
}

uint32 fetchAnswer(int64 outcome)
{
    if(outcome > 0)
        return 0;

    switch(outcome)
    {
        case  -1:
        case  -8:	return 17;	// The item no longer exists.
        case  -3:	return 8;	// You cannot retrieve an item you do not own.
        case -13:	return 12;	// You have no room in your inventory to retrieve this item.
        default:	return 3;	// You cannot retrieve the item right now.
    }
}

}

bool				TradeManager::mInsFlag    = false;
TradeManager*		TradeManager::mSingleton  = NULL;


//======================================================================================================================

TradeManager::TradeManager(Database* database, MessageDispatch* dispatch)
: mDatabase(database)
, mMessageDispatch(dispatch)
, mBids(0)
{
    mMessageDispatch->RegisterMessageCallback(opCreateAuctionMessage,std::bind(&TradeManager::_processHandleAuctionCreateMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opCreateImmediateAuctionMessage,std::bind(&TradeManager::_processHandleImmediateAuctionCreateMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmTradeBuy,std::bind(&TradeManager::_processTradeBuy, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmTradeFetch,std::bind(&TradeManager::_processTradeFetch, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAbortTradeMessage,std::bind(&TradeManager::_processAbortTradeMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opTradeCompleteMessage,std::bind(&TradeManager::_processVerificationMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAddItemMessage,std::bind(&TradeManager::_processAddItemMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opRemoveItemMessage,std::bind(&TradeManager::_processRemoveItemMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAcceptTransactionMessage,std::bind(&TradeManager::_processAcceptTransactionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opBeginVerificationMessage,std::bind(&TradeManager::_processBeginVerificationMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opVerifyTradeMessage,std::bind(&TradeManager::_processVerificationMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opUnacceptTransactionMessage,std::bind(&TradeManager::_processUnacceptTransactionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opGiveMoneyMessage,std::bind(&TradeManager::_processGiveMoneyMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opFindFriendRequestPosition,std::bind(&TradeManager::_processFindFriendRequestPositionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opFindFriendCreateWaypoint,std::bind(&TradeManager::_processFindFriendCreateWaypointMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmBankChanged,std::bind(&TradeManager::_processBankChanged, this, std::placeholders::_1, std::placeholders::_2));

    mErrorCount = 1;
    mZoneId = gWorldManager->getZoneId();

    //load the item table for the character builder terminal
    TradeManagerAsyncContainer* frog_query_container = new TradeManagerAsyncContainer(TRMQuery_ItemTableFrogQuery, 0);
    mDatabase->executeSqlAsync(this, frog_query_container, "SELECT * FROM %s.frog_items fi INNER JOIN %s.item_families i_f on fi.family = i_f.id",mDatabase->galaxy(),mDatabase->galaxy());
}


//======================================================================================================================
TradeManager::~TradeManager()
{
    mInsFlag = false;
    delete(mSingleton);
}
//======================================================================================================================
TradeManager*	TradeManager::Init(Database* database, MessageDispatch* dispatch)
{
    if(!mInsFlag)
    {
        mSingleton = new TradeManager(database,dispatch);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;

}

//======================================================================================================================
void TradeManager::Shutdown()
{
    mMessageDispatch->UnregisterMessageCallback(opCreateAuctionMessage);
    mMessageDispatch->UnregisterMessageCallback(opCreateImmediateAuctionMessage);
    mMessageDispatch->UnregisterMessageCallback(opIsmTradeBuy);
    mMessageDispatch->UnregisterMessageCallback(opIsmTradeFetch);
    mMessageDispatch->UnregisterMessageCallback(opAbortTradeMessage);
    mMessageDispatch->UnregisterMessageCallback(opTradeCompleteMessage);
    mMessageDispatch->UnregisterMessageCallback(opAddItemMessage);
    mMessageDispatch->UnregisterMessageCallback(opRemoveItemMessage);
    mMessageDispatch->UnregisterMessageCallback(opAcceptTransactionMessage);
    mMessageDispatch->UnregisterMessageCallback(opBeginVerificationMessage);
    mMessageDispatch->UnregisterMessageCallback(opVerifyTradeMessage);
    mMessageDispatch->UnregisterMessageCallback(opUnacceptTransactionMessage);
    mMessageDispatch->UnregisterMessageCallback(opGiveMoneyMessage);
    mMessageDispatch->UnregisterMessageCallback(opFindFriendRequestPosition);
    mMessageDispatch->UnregisterMessageCallback(opFindFriendCreateWaypoint);

    mMessageDispatch->UnregisterMessageCallback(opIsmBankChanged);

}

//=======================================================================================================================
//handles all the db callbacks
//=======================================================================================================================
void TradeManager::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    TradeManagerAsyncContainer* asynContainer = (TradeManagerAsyncContainer*)ref;

    // A statement that failed (logged) has no result.
    if (!result)
    {
        if (asynContainer->mQueryType == TRMQuery_MoneyTransaction)
        {
            _finishTrade(asynContainer, false);
        }

        delete(asynContainer);
        return;
    }

    switch(asynContainer->mQueryType)
    {

    case TRMQuery_MoneyTransaction:
    {
        uint32 error = 1;
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);
        result->getNextRow(binding,&error);
        mDatabase->destroyDataBinding(binding);

        _finishTrade(asynContainer, error == 0);
    }
    break;

    case TRMQuery_ItemTableFrogQuery:
    {

        DataBinding* binding = mDatabase->createDataBinding(6);
        binding->addField(DFT_uint64,offsetof(ItemFrogItemClass,id),8,0);
        binding->addField(DFT_uint32,offsetof(ItemFrogItemClass,type),4,1);
        binding->addField(DFT_uint32,offsetof(ItemFrogItemClass,family),4,2);
        binding->addField(DFT_bstring,offsetof(ItemFrogItemClass,name),32,3);
        binding->addField(DFT_uint8,offsetof(ItemFrogItemClass,active),1,4);
        binding->addField(DFT_bstring,offsetof(ItemFrogItemClass,f_name),32,6);


        uint64 count = result->getRowCount();

        for(uint64 i=0; i <count; i++)
        {
            ItemFrogItemClass*	item = new(ItemFrogItemClass);
            result->getNextRow(binding,item);

            ItemFrogTypeClass* type = mItemFrogClass.LookUpFamily(item->family);
            if(!type)
            {
                type = new(ItemFrogTypeClass);
                type->family = item->family;
                type->f_name = item->f_name;
                mItemFrogClass.AddFamily(type);
            }
            type->InsertItem(item);

        }

		if (count)
		{
			LOG(INFO) << "Loaded " << count << " frog items";
		}

    }
    break;

    case TRMQuery_NULL:
    {
        break;
    }

    default:
        break;
    }
    delete(asynContainer);
}

//=======================================================================================================================
// A player's bank credits were changed in the database: by a tip, a sale, or the
// hourly maintenance of a structure. Only what he sees follows.
//=======================================================================================================================

void TradeManager::_processBankChanged(Message* message,DispatchClient* client)
{
    // They may have left the zone while the message was on its way.
    if(PlayerObject* playerObject = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(message->getUint64())))
    {
        playerObject->refreshBankCredits();
    }
}

//=======================================================================================================================
//we have the position and planet now create the WP
//=======================================================================================================================

void TradeManager::_processFindFriendCreateWaypointMessage(Message* message,DispatchClient* client)
{
    uint64	playerId	= message->getUint64();//is on this zone

    BString	playerFriendName;
    message->getStringAnsi(playerFriendName);

    uint32 planet = message->getUint32();
    float x = message->getFloat();
    float z = message->getFloat();

    PlayerObject* playerObject = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    Datapad* datapad = playerObject ? playerObject->getDataPad() : NULL;

    // They may have left the zone while the answer was on its way.
    if(!datapad)
    {
        return;
    }

    glm::vec3 position;
    position.x = x;
    position.z = z;

    WaypointObject* wp = datapad->getWaypointByName(playerFriendName);
    if(wp)
    {
        //update instead of deleting and re-creating...

        datapad->updateWaypoint(wp->getId(), playerFriendName.getAnsi(), position, static_cast<uint16>(planet), playerObject->getId(), WAYPOINT_ACTIVE);
        gMessageLib->sendUpdateWaypoint(wp,ObjectUpdateChange,playerObject);
    }
    else
    {
        if(datapad->getCapacity())
        {
            datapad->requestNewWaypoint(playerFriendName.getAnsi(),position,static_cast<uint16>(planet),Waypoint_blue);
        }
    }
}

//=======================================================================================================================
//provides the chatserver with current positioning
//=======================================================================================================================

void TradeManager::_processFindFriendRequestPositionMessage(Message* message,DispatchClient* client)
{
    uint64	playerFriend		= message->getUint64();//is on this zone
    uint64	player				= message->getUint64();//is on another zone

    PlayerObject* friendObject = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerFriend));

    if(!friendObject)
    {
        return;
    }

    gMessageLib->sendFindFriendLocation(friendObject,playerFriend,player,friendObject->mPosition.x,friendObject->mPosition.z);
}

//=======================================================================================================================
//
// The bazaar. The client only says what it wants; who asks is known from his
// connection. The database decides and moves credits, thing and listing together
// (sf_TradeList, sf_TradeBuy, sf_TradeFetch; KNOWN_ISSUES #86). Until it has
// answered, what he pays is off his cash and what he sells out of his reach. He
// can be gone by then, so all is kept by its id.
//

bool TradeManager::_isAtPlace(PlayerObject* player, uint64 placeId)
{
    if(Vendor* vendor = dynamic_cast<Vendor*>(gWorldManager->getObjectById(placeId)))
    {
        return gVendorManager->mayTrade(player,vendor);
    }

    return _isAtTerminal(player,placeId);
}

bool TradeManager::_isAtTerminal(PlayerObject* player, uint64 terminalId)
{
    BazaarTerminal* terminal = dynamic_cast<BazaarTerminal*>(gWorldManager->getObjectById(terminalId));

    return terminal && glm::distance(terminal->getWorldPosition(),player->getWorldPosition()) <= kBazaarRange;
}

//=======================================================================================================================

void TradeManager::_processHandleAuctionCreateMessage(Message* message,DispatchClient* client)
{
    _HandleAuctionCreateMessage(message,client, TRMVendor_Auction);
}

void TradeManager::_processHandleImmediateAuctionCreateMessage(Message* message,DispatchClient* client)
{
    _HandleAuctionCreateMessage(message, client, TRMVendor_Instant);
}

void TradeManager::_HandleAuctionCreateMessage(Message* message,DispatchClient* client, TRMAuctionType auction)
{
    PlayerObject* player = gWorldManager->getPlayerByAccId(client->getAccountId());

    if(!player || !player->isConnected())
    {
        return;
    }

    const uint64	thingId		= message->getUint64();
    const uint64	terminalId	= message->getUint64();
    const uint32	price		= message->getUint32();
    const uint32	seconds		= message->getUint32();
    BString			description;
    message->getStringUnicode16(description);
    const uint8		premium		= message->getUint8();
    const uint8		fromStock	= auction == TRMVendor_Instant ? message->getUint8() : 0;

    if(Vendor* vendor = dynamic_cast<Vendor*>(gWorldManager->getObjectById(terminalId)))
    {
        _sellAtVendor(player,vendor,thingId,auction,price,description,fromStock != 0);
        return;
    }

    const uint64	playerId	= player->getId();
    TangibleObject*	thing		= dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(thingId));
    const uint32	highest		= gWorldConfig->getConfiguration<uint32>("Server_Bazaar_MaxPrice",20000);
    uint32			refusal		= 0;

    if(!_isAtTerminal(player,terminalId) || player->getTrade()->isAtBazaar())
    {
        refusal = 3;	// The local market is malfunctioning.
    }
    else if(price > highest)
    {
        // The client's text for this number names 20000 credits itself.
        refusal = (highest == 20000) ? 14 : 4;
    }
    else
    {
        refusal = player->getTrade()->checkSale(thing);
    }

    if(refusal)
    {
        LOG(INFO) << "Bazaar: " << playerId << " can't sell " << thingId << " at " << terminalId << " (" << refusal << ")";
        gMessageLib->sendCreateAuctionItemResponseMessage(player,thingId,refusal);
        return;
    }

    // the fee depends on his skill
    int32 fee = premium ? 100 : 20;

    // "Efficiency III: gives you another 20% discount on the Global Bazaar listing fees" (guide to the merchant profession); who has it has the first one, too
    if(player->checkSkill(SMSkill_Merchant_Sales_3))
    {
        fee = premium ? 60 : 12;
    }
    else if(player->checkSkill(SMSkill_Merchant_Sales_1))
    {
        fee = premium ? 80 : 16;
    }

    // from the bank first, the rest in cash
    Bank*		bank		= dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    Inventory*	inventory	= dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    const int32	fromBank	= bank ? std::min(bank->credits(),fee) : 0;
    const int32	fromCash	= fee - fromBank;

    if(!inventory || inventory->getCredits() < fromCash)
    {
        gMessageLib->sendCreateAuctionItemResponseMessage(player,thingId,9);	// You do not have enough credits.
        return;
    }

    // a custom name that was loaded from the database is UTF-8 already
    const BString		customName	= thing->getCustomName();
    const std::string	name		= !customName.getLength() ? thing->getBazaarName().getAnsi()
                                    : customName.getType() == BSTRType_ANSI ? customName.getAnsi() : customName.getUtf8();

    // will destroy any temporary placed instruments
    checkPlacedInstrument(dynamic_cast<Item*>(thing),client);

    // The ChatServer reads name and words into 128 and 1024 bytes.
    const DatabaseParams params = { std::to_string(thingId), std::to_string(thing->getTangibleGroup()), std::to_string(playerId),
        std::to_string(terminalId), std::to_string(auction), std::to_string(price), std::to_string(seconds), premium ? "1" : "0",
        std::to_string(thing->getCategoryBazaar()), cutText(name,127), cutText(description.getUtf8(),1023), thing->getBazaarTang().getAnsi(),
        std::to_string(fromCash), std::to_string(fromBank) };

    inventory->setCredits(inventory->getCredits() - fromCash);
    player->getTrade()->startAtBazaar(thingId,thing);

    callTrade(mDatabase,"sf_TradeList","list",thingId,playerId,params,[=] (int64_t outcome)
    {
        _finishSale(playerId,thingId,fromCash,outcome);
    });
}

//=======================================================================================================================
//
// At his own vendor, from the inventory or from its stockroom. The client doesn't tell
// what it knows: worn things and other vendors' goods are asked for like any others, and
// how long the sale lasts is a fixed number it sends.
//

void TradeManager::_sellAtVendor(PlayerObject* player, Vendor* vendor, uint64 thingId, TRMAuctionType auction, uint32 price, const BString& description, bool fromStock)
{
    const uint64	playerId	= player->getId();
    TangibleObject*	thing		= fromStock ? NULL : dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(thingId));
    uint32			refusal		= 0;

    if(auction != TRMVendor_Instant || !gVendorManager->mayTrade(player,vendor) || player->getTrade()->isAtBazaar())
    {
        refusal = 3;	// The vendor is malfunctioning.
    }
    else if(vendor->getOwner() != playerId && fromStock)
    {
        refusal = 21;	// You are not allowed to sell that item.
    }
    else if(price < 1 || price > static_cast<uint32>(std::numeric_limits<int32>::max()))
    {
        refusal = 4;	// You must specify a valid sale price.
    }
    else if(!fromStock)
    {
        refusal = player->getTrade()->checkSale(thing,true);
    }

    if(refusal)
    {
        LOG(INFO) << "Vendor: " << playerId << " can't sell " << thingId << " at " << vendor->getId() << " (" << refusal << ")";
        gMessageLib->sendCreateAuctionItemResponseMessage(player,thingId,refusal);
        return;
    }

    std::string name, model;
    if(thing)
    {
        const BString customName = thing->getCustomName();
        name	= !customName.getLength() ? thing->getBazaarName().getAnsi() : customName.getType() == BSTRType_ANSI ? customName.getAnsi() : customName.getUtf8();
        model	= thing->getBazaarTang().getAnsi();
        checkPlacedInstrument(dynamic_cast<Item*>(thing),player->getClient());
    }

    // the group and the rest of a thing in the stockroom are in its listing
    const DatabaseParams params = { std::to_string(thingId), std::to_string(thing ? thing->getTangibleGroup() : 0), std::to_string(playerId),
        std::to_string(vendor->getId()), std::to_string(price), std::to_string(thing ? thing->getCategoryBazaar() : 0), cutText(name,127),
        cutText(description.getUtf8(),1023), model, fromStock ? "1" : "0" };

    player->getTrade()->startAtBazaar(thingId,thing);

    // Who isn't its owner offers the thing to him.
    if(vendor->getOwner() != playerId)
    {
        const DatabaseParams offer(params.begin(), params.end() - 1);
        callTrade(mDatabase,"sf_VendorOffer","offer",thingId,playerId,offer,[=] (int64_t outcome)
        {
            _finishSale(playerId,thingId,0,outcome);
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
            if(outcome > 0 && player && player->isConnected())
            {
                // the ChatServer tells the owner, if he is there
                gMessageLib->sendTradeDone(player,outcome);
            }
        });
        return;
    }

    callTrade(mDatabase,"sf_VendorSell","list",thingId,playerId,params,[=] (int64_t outcome)
    {
        _finishSale(playerId,thingId,0,outcome);
    });
}

//=======================================================================================================================

void TradeManager::_finishSale(uint64 playerId, uint64 thingId, int32 fromCash, int64 outcome)
{
    PlayerObject* player = _finishAtBazaar(playerId,thingId,fromCash,outcome);

    gMessageLib->sendCreateAuctionItemResponseMessage(player,thingId,saleAnswer(outcome));

    if(isTradeRefused(outcome))
    {
        return;
    }

    // It belongs to the terminal now. Out of the zone, but not out of the database.
    if(Object* thing = gWorldManager->getObjectById(thingId))
    {
        if(player)
        {
            closeWindows(player,thing);
        }
        if(Object* container = gWorldManager->getObjectById(thing->getParentId()))
        {
            gContainerManager->removeObject(thing,container);
        }
        gContainerManager->unRegisterWatchersFromObject(thing);
        gWorldManager->destroyObject(thing);
    }
}

//=======================================================================================================================
//
// He bids the price of what is for sale, or at an auction. The ChatServer adds the terminal
// he has opened. All he would pay at an auction leaves his credits now, and comes back to
// his bank when somebody else leads or he wins for less.
//

void TradeManager::_processTradeBuy(Message* message,DispatchClient* client)
{
    const uint64	listing		= message->getUint64();
    const uint64	terminalId	= message->getUint64();
    const uint32	price		= message->getUint32();
    const uint32	limit		= message->getUint32();
    const uint32	held		= message->getUint32();
    const bool		auction		= limit > 0;
    const uint32	toPay		= !auction ? price : limit > held ? limit - held : 0;
    PlayerObject*	player		= gWorldManager->getPlayerByAccId(client->getAccountId());
    Inventory*		inventory	= player ? dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)) : NULL;

    // He may have left the zone since: nothing is paid, it stays for sale.
    if(!inventory)
    {
        return;
    }

    if(!_isAtPlace(player,terminalId) || player->getTrade()->isAtBazaar() || std::max(price,limit) > static_cast<uint32>(std::numeric_limits<int32>::max()))
    {
        LOG(INFO) << "Bazaar: " << player->getId() << " can't buy " << listing << " at " << terminalId;
        gMessageLib->sendBidAuctionResponseMessage(player,listing,10);	// The purchase failed.
        return;
    }

    const uint32 highest = gWorldConfig->getConfiguration<uint32>("Server_Bazaar_MaxPrice",20000);
    if(limit > highest)
    {
        // The client's text for this number names 20000 credits itself.
        gMessageLib->sendBidAuctionResponseMessage(player,listing,(highest == 20000) ? 14 : 10);
        return;
    }

    // cash first, the rest from the bank
    const uint64	playerId	= player->getId();
    const int32		fromCash	= std::min(inventory->getCredits(),static_cast<int32>(toPay));

    inventory->setCredits(inventory->getCredits() - fromCash);
    player->getTrade()->startAtBazaar(listing);

    const std::function<void(int64_t)> done = [=] (int64_t outcome)
    {
        PlayerObject* player = _finishAtBazaar(playerId,listing,fromCash,outcome);

        gMessageLib->sendBidAuctionResponseMessage(player,listing,auction ? bidAnswer(outcome) : purchaseAnswer(outcome));

        // The ChatServer writes to both and shows the seller his credits, wherever he is. If
        // the buyer has left it finds out by itself, a few seconds later.
        if(outcome > 0)
        {
            gMessageLib->sendTradeDone(player,outcome);
        }
    };

    DatabaseParams params = { std::to_string(listing), std::to_string(playerId), std::to_string(terminalId), std::to_string(price) };
    if(auction)
    {
        params.push_back(std::to_string(limit));
    }
    params.push_back(std::to_string(fromCash));
    params.push_back(std::to_string(toPay - fromCash));

    if(auction)
    {
        // One can bid several times at the same auction, so each has a number.
        const uint64 request = Anh_Utils::Clock::getSingleton()->getGlobalTime() * 1000 + ++mBids % 1000;
        params.push_back(std::to_string(request));
        callTrade(mDatabase,"sf_TradeBid","bid",listing,playerId,params,done,request);
    }
    else
    {
        callTrade(mDatabase,"sf_TradeBuy","buy",listing,playerId,params,done);
    }
}

//=======================================================================================================================
//
// Something he has bought or taken back, or that wasn't sold in time.
//

void TradeManager::_processTradeFetch(Message* message,DispatchClient* client)
{
    const uint64	listing		= message->getUint64();
    const uint64	terminalId	= message->getUint64();
    PlayerObject*	player		= gWorldManager->getPlayerByAccId(client->getAccountId());
    Inventory*		inventory	= player ? dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)) : NULL;

    if(!inventory)
    {
        return;
    }

    if(!_isAtPlace(player,terminalId) || player->getTrade()->isAtBazaar())
    {
        LOG(INFO) << "Bazaar: " << player->getId() << " can't fetch " << listing << " at " << terminalId;
        gMessageLib->sendRetrieveAuctionItemResponseMessage(player,listing,3);	// You cannot retrieve the item right now.
        return;
    }

    if(!inventory->checkCapacity(1,player,false))
    {
        gMessageLib->sendRetrieveAuctionItemResponseMessage(player,listing,12);	// You have no room in your inventory to retrieve this item.
        return;
    }

    const uint64 playerId = player->getId();
    player->getTrade()->startAtBazaar(listing);

    // a bag from a vendor can be full: the database knows how much room it takes
    const int32 room = static_cast<int32>(inventory->getCapacity()) - inventory->getHeadCount();
    callTrade(mDatabase,"sf_TradeFetchRoom","fetch",listing,playerId,{ std::to_string(listing), std::to_string(playerId), std::to_string(terminalId), std::to_string(room) },[=] (int64_t outcome)
    {
        PlayerObject* player = _finishAtBazaar(playerId,listing,0,outcome);
        if(!player)
        {
            return;
        }

        gMessageLib->sendRetrieveAuctionItemResponseMessage(player,listing,fetchAnswer(outcome));

        if(outcome > 0)
        {
            _load(outcome);
        }
    });
}

//=======================================================================================================================
//
// The database has answered. Returns the player if he is still here, with what he
// didn't pay or sell after all given back. Whoever has left the zone meanwhile, or
// left and come back, has everything there already as it was decided.
//

PlayerObject* TradeManager::_finishAtBazaar(uint64 playerId, uint64 listing, int32 fromCash, int64 outcome)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));

    if(!player || !player->getTrade()->finishAtBazaar(listing))
    {
        return NULL;
    }

    if(outcome < 0)
    {
        LOG(INFO) << "Bazaar: " << listing << " for " << playerId << " refused by the database (" << outcome << ")";
    }

    player->getTrade()->updateCash(isTradeRefused(outcome) ? fromCash : 0);
    player->refreshBankCredits();
    return player;
}

//=======================================================================================================================
//
// The fetched thing is in his inventory in the database; this brings it into the
// zone. The line in trade_log says what it is.
//

void TradeManager::_load(int64 logId)
{
    mDatabase->executePreparedAsync(std::string("SELECT listing_id, item_group FROM ") + mDatabase->galaxy() + ".trade_log WHERE id = ?",
        { std::to_string(logId) },[=] (DatabaseResult* result)
    {
        if(result && result->getResultSet() && result->getResultSet()->next())
        {
            gObjectFactory->createIteminInventory(this,result->getResultSet()->getUInt64(1),static_cast<TangibleGroup>(result->getResultSet()->getUInt(2)));
        }
        else
        {
            LOG(WARNING) << "Bazaar: what was fetched with trade_log " << logId << " can't be loaded, its owner has it at his next login";
        }
    });
}

//=======================================================================================================================

void TradeManager::handleObjectReady(Object* object,DispatchClient* client)
{
    // He may have left in the meantime, or be back already and have it.
    Inventory* inventory = dynamic_cast<Inventory*>(gWorldManager->getObjectById(object->getParentId()));

    if(!inventory || gWorldManager->existObject(object))
    {
        if(inventory)
        {
            // what is in a bag is known by its id, and deleted with the bag: it is the other one's
            object->getObjects()->clear();
        }
        delete object;
        return;
    }

    inventory->handleObjectReady(object,client);
}

//=======================================================================================================================

void TradeManager::_processAbortTradeMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject = gWorldManager->getPlayerByAccId(client->getAccountId());

    if(playerObject && playerObject->isConnected())
    {
        abortTrade(playerObject);
    }
}

//=======================================================================================================================
//
// Once both have given their OK and the database is at work, the trade can't be
// aborted any more: it ends with the answer.
//

void TradeManager::abortTrade(PlayerObject* playerObject)
{
    if(!playerObject->getTradeStatus() || playerObject->getTrade()->isCompleting())
    {
        return;
    }

    PlayerObject* tradePartner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerObject->getTradePartner()));

    // he may be trading with someone else by now
    if(tradePartner && tradePartner->getTradeStatus() && tradePartner->getTradePartner() == playerObject->getId())
    {
        tradePartner->getTrade()->cancelTradeSession();
    }

    playerObject->getTrade()->cancelTradeSession();
}

//=======================================================================================================================
//
// What a client sends without an open trade is ignored: an acceptance or an
// amount must not wait there for the next one.
//

bool TradeManager::_getTraders(DispatchClient* client, PlayerObject*& player, PlayerObject*& partner)
{
    player = gWorldManager->getPlayerByAccId(client->getAccountId());

    if(!player || !player->isConnected() || !player->getTradeStatus() || player->getTrade()->isCompleting())
    {
        return false;
    }

    partner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(player->getTradePartner()));

    if(!partner || !partner->isConnected() || !partner->getTradeStatus() || partner->getTradePartner() != player->getId())
    {
        abortTrade(player);
        return false;
    }

    return true;
}

//=======================================================================================================================
//
// Nobody has agreed to the new offer yet. The clients take back their own
// acceptance themselves when an offer changes, and are told of the other's.
//

void TradeManager::_offerChanged(PlayerObject* player, PlayerObject* partner)
{
    Trade* own		= player->getTrade();
    Trade* other	= partner->getTrade();

    own->setTradeFinishedStatus(false);
    other->setTradeFinishedStatus(false);

    if(own->getAcceptStatus() || other->getAcceptStatus())
    {
        own->setAcceptStatus(false);
        other->setAcceptStatus(false);

        gMessageLib->sendUnacceptTradeMessage(player);
        gMessageLib->sendUnacceptTradeMessage(partner);
    }
}

//=======================================================================================================================
//
// The player's client believes that his offer has changed and shows nobody as
// having accepted, but it is as it was. His own acceptance is taken back, and
// he is told again of the partner's, who has nothing new to look at.
//

void TradeManager::_offerNotChanged(PlayerObject* player, PlayerObject* partner)
{
    player->getTrade()->setTradeFinishedStatus(false);
    partner->getTrade()->setTradeFinishedStatus(false);

    if(player->getTrade()->getAcceptStatus())
    {
        player->getTrade()->setAcceptStatus(false);
        gMessageLib->sendUnacceptTradeMessage(partner);
    }

    if(partner->getTrade()->getAcceptStatus())
    {
        gMessageLib->sendAcceptTradeMessage(player);
    }
}

//=======================================================================================================================
//
// can this side of the trade be carried out as it is? The player is told why not
//

bool TradeManager::_checkTrade(PlayerObject* player, PlayerObject* partner)
{
    const int32 gives	= player->getTrade()->getTradeCredits();
    const int32 gets	= partner->getTrade()->getTradeCredits();

    if(!player->getTrade()->checkOffer())
    {
        gMessageLib->SendSystemMessage(L"Something you offered is gone or has changed.", player);
        return false;
    }

    //trade uses always cash (thats what the client checks)
    if(gives < 0 || !player->testCash(gives))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("ui_trade", "err_not_enough_money"), player);
        return false;
    }

    Inventory* inventory = dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    if(static_cast<int64>(inventory->getCredits()) - gives + gets > std::numeric_limits<int32>::max())
    {
        gMessageLib->SendSystemMessage(L"You cannot carry that many credits.", player);
        return false;
    }

    return player->getTrade()->checkTradeListtoInventory(partner->getTrade());
}

//=======================================================================================================================
//
// Both have accepted and given their OK. The database comes first; until it has
// answered the credits are off both players' cash, and what is handed over is
// out of reach: no command takes it (Trade::isHeld), and it is in nobody's
// inventory (Trade::takeOffered).
//

void TradeManager::_completeTrade(PlayerObject* player, PlayerObject* partner)
{
    // both are looked at, each is told what is wrong on his side
    const bool playerReady	= _checkTrade(player, partner);
    const bool partnerReady	= _checkTrade(partner, player);

    if(!playerReady || !partnerReady)
    {
        abortTrade(player);
        return;
    }

    TradeManagerAsyncContainer* asyncContainer = new TradeManagerAsyncContainer(TRMQuery_MoneyTransaction,NULL);
    PlayerObject* const traders[2] = { player, partner };

    for(int i = 0; i < 2; ++i)
    {
        asyncContainer->traders[i].id		= traders[i]->getId();
        asyncContainer->traders[i].credits	= traders[i]->getTrade()->getTradeCredits();
        asyncContainer->traders[i].items	= traders[i]->getTrade()->getItems();
    }

    Transaction* transaction = mDatabase->startTransaction(this,asyncContainer);

    for(int i = 0; i < 2; ++i)
    {
        const int32		gives		= asyncContainer->traders[i].credits;
        const int32		gets		= asyncContainer->traders[1 - i].credits;
        Inventory*		inventory	= dynamic_cast<Inventory*>(traders[i]->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

        transaction->addQuery("UPDATE %s.inventories SET credits=credits+%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),gets - gives,inventory->getId());
        traders[1 - i]->getTrade()->processTradeListPreTransaction(transaction,traders[i]);

        inventory->setCredits(inventory->getCredits() - gives);
        traders[i]->getTrade()->setCompleting(true);
        traders[i]->getTrade()->takeOffered();
    }

    transaction->execute();
}

//=======================================================================================================================
//
// The database has answered. Whoever has left the zone meanwhile has everything
// there already, as it was decided.
//

void TradeManager::_finishTrade(TradeManagerAsyncContainer* asyncContainer, bool done)
{
    PlayerObject* traders[2];

    for(int i = 0; i < 2; ++i)
    {
        traders[i] = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asyncContainer->traders[i].id));

        // he has been loaded again since
        if(traders[i] && !traders[i]->getTrade()->isCompleting())
        {
            traders[i] = NULL;
        }

        if(traders[i])
        {
            traders[i]->getTrade()->putBackOffered();
        }
    }

    if(!done)
    {
        LOG(WARNING) << "Trade between " << asyncContainer->traders[0].id << " and " << asyncContainer->traders[1].id << " failed in the database";

        for(int i = 0; i < 2; ++i)
        {
            if(!traders[i])
                continue;

            if(asyncContainer->traders[i].credits)
                traders[i]->getTrade()->updateCash(asyncContainer->traders[i].credits);

            traders[i]->getTrade()->cancelTradeSession();
        }
        return;
    }

    std::vector<Object*> received[2];

    for(int i = 0; i < 2; ++i)
    {
        _takeItems(asyncContainer->traders[i],traders[i],traders[1 - i],received[1 - i]);
    }

    for(int i = 0; i < 2; ++i)
    {
        if(traders[i])
            traders[i]->getTrade()->updateCash(asyncContainer->traders[1 - i].credits);
    }

    for(int i = 0; i < 2; ++i)
    {
        if(traders[i])
            traders[i]->getTrade()->endTradeSession();
    }

    // The clients have closed the trade window, and forgotten what they were
    // shown in it. Now the things appear in the inventory.
    for(int i = 0; i < 2; ++i)
    {
        for(Object* object : received[i])
        {
            gContainerManager->createObjectToRegisteredPlayers(traders[i]->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory),object);
        }
    }
}

//=======================================================================================================================
//
// The zone's object itself changes hands, with all that is in it. Loaded anew
// from the database it would be there twice, and the old one would win.
//

void TradeManager::_takeItems(const TradeManagerAsyncContainer::Trader& trader, PlayerObject* giver, PlayerObject* receiver, std::vector<Object*>& received)
{
    Inventory* inventory = receiver ? dynamic_cast<Inventory*>(receiver->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)) : NULL;

    for(const TradeItem& item : trader.items)
    {
        Object* object = gWorldManager->getObjectById(item.mId);

        if(item.mGroup == kTradeDroid)
        {
            gDroidManager->handOver(giver, receiver, item.mId);
            continue;
        }
        if(item.mGroup == kTradePet)
        {
            gPetManager->handOver(giver, receiver, item.mId);
            continue;
        }

        if(!object)
        {
            // it left the zone with the giver
            if(!giver && inventory)
            {
                gObjectFactory->createIteminInventory(inventory,item.mId,static_cast<TangibleGroup>(item.mGroup));
            }
            else if(giver)
            {
                LOG(WARNING) << "Trade: " << item.mId << " from " << trader.id << " was used up while it was being handed over";
            }
            continue;
        }

        // gone for the giver and for everybody who was looking into the container
        if(Object* container = gWorldManager->getObjectById(object->getParentId()))
        {
            gContainerManager->removeObject(object,container);
        }
        gContainerManager->unRegisterWatchersFromObject(object);

        if(giver)
        {
            closeWindows(giver,object);
        }

        if(!inventory)
        {
            gWorldManager->destroyObject(object);
            continue;
        }

        object->ResetRadialMenu();

        // The row has its new parent already. It is written once more in case
        // the giver moved the thing right before: that order isn't certain.
        object->setParentIdIncDB(inventory->getId());
        inventory->addObjectSecure(object);
        received.push_back(object);
    }
}

//=======================================================================================================================
//
// The final OK. It only counts while both have accepted: an offer or an
// acceptance may have changed while the message was on its way.
//

void TradeManager::_processVerificationMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(!_getTraders(client,playerObject,tradePartner))
    {
        return;
    }

    if(!playerObject->getTrade()->getAcceptStatus() || !tradePartner->getTrade()->getAcceptStatus())
    {
        if(!tradePartner->getTrade()->getAcceptStatus())
        {
            gMessageLib->sendUnacceptTradeMessage(playerObject);
        }
        return;
    }

    playerObject->getTrade()->setTradeFinishedStatus(true);

    if(tradePartner->getTrade()->getTradeFinishedStatus())
    {
        _completeTrade(playerObject,tradePartner);
    }
}

//=======================================================================================================================

void TradeManager::_processBeginVerificationMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(_getTraders(client,playerObject,tradePartner) && playerObject->getTrade()->getAcceptStatus())
    {
        gMessageLib->sendBeginVerificationMessage(tradePartner);
    }
}

//=======================================================================================================================

void TradeManager::_processAcceptTransactionMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(_getTraders(client,playerObject,tradePartner))
    {
        playerObject->getTrade()->setAcceptStatus(true);
        gMessageLib->sendAcceptTradeMessage(tradePartner);
    }
}

//=======================================================================================================================
//
// The whole amount, sent anew at every key typed. More than the player has (the
// client lets him type it, but not accept it) counts as nothing.
//

void TradeManager::_processGiveMoneyMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(!_getTraders(client,playerObject,tradePartner))
    {
        return;
    }

    int32 money = static_cast<int32>(message->getUint32());

    if(money < 0 || !playerObject->testCash(money))
    {
        money = 0;
    }

    if(money == playerObject->getTrade()->getTradeCredits())
    {
        _offerNotChanged(playerObject,tradePartner);
        return;
    }

    playerObject->getTrade()->setTradeCredits(money);
    gMessageLib->sendGiveMoneyMessage(tradePartner,money);
    _offerChanged(playerObject,tradePartner);
}


//=======================================================================================================================

void TradeManager::_processUnacceptTransactionMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(_getTraders(client,playerObject,tradePartner))
    {
        playerObject->getTrade()->setAcceptStatus(false);
        playerObject->getTrade()->setTradeFinishedStatus(false);
        tradePartner->getTrade()->setTradeFinishedStatus(false);
        gMessageLib->sendUnacceptTradeMessage(tradePartner);
    }
}
//=======================================================================================================================
//
// Nothing can be taken back out of the window, the client cancels the trade
// instead. So does this, should one ask for it: neither side is left with a
// window that shows something else than what is traded.
//

void TradeManager::_processRemoveItemMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(_getTraders(client,playerObject,tradePartner) && playerObject->getTrade()->ItemTradeCheck(message->getUint64()))
    {
        abortTrade(playerObject);
    }
}

//=======================================================================================================================

void TradeManager::_processAddItemMessage(Message* message,DispatchClient* client)
{
    PlayerObject* playerObject;
    PlayerObject* tradePartner;

    if(!_getTraders(client,playerObject,tradePartner))
    {
        return;
    }

    uint64				itemId		= message->getUint64();
    TangibleObject*		addedItem	= dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(itemId));

    // it is in there already
    if(playerObject->getTrade()->ItemTradeCheck(itemId))
    {
        return;
    }

    DroidDevice* droid = dynamic_cast<DroidDevice*>(gWorldManager->getObjectById(itemId));
    PetDevice* pet = dynamic_cast<PetDevice*>(gWorldManager->getObjectById(itemId));
    if(droid || pet)
    {
        IntangibleObject* device = droid ? static_cast<IntangibleObject*>(droid) : pet;
        if((droid ? gDroidManager->offer(playerObject, tradePartner, droid) : gPetManager->offer(playerObject, tradePartner, pet))
            && playerObject->getTrade()->ItemTradeAdd(device, droid ? kTradeDroid : kTradePet))
        {
            gMessageLib->sendCreateInTangible(device, device->getParentId(), tradePartner);
            gMessageLib->sendAddItemMessage(tradePartner, itemId);
            _offerChanged(playerObject,tradePartner);
            return;
        }
        gMessageLib->sendAddItemFailedMessage(playerObject,itemId);
        _offerNotChanged(playerObject,tradePartner);
        return;
    }

    if(!addedItem || !playerObject->getTrade()->ItemTradeAdd(addedItem))
    {
        LOG(INFO) << "Trade: " << itemId << " can't be offered by " << playerObject->getId();
        gMessageLib->sendAddItemFailedMessage(playerObject,itemId);
        _offerNotChanged(playerObject,tradePartner);
        return;
    }

    //will destroy any temporary placed instruments
    checkPlacedInstrument(dynamic_cast<Item*>(addedItem),client);

    //inform the receivers client about that
    informTradePartner(addedItem,tradePartner);
    _offerChanged(playerObject,tradePartner);
}

//=======================================================================================================================

void TradeManager::informTradePartner(TangibleObject* item,PlayerObject* tradePartner)
{
	gMessageLib->sendAddItemMessage(tradePartner,item->getId());

	switch (item->getTangibleGroup())
	{
		case TanGroup_ResourceContainer:
		{
			gMessageLib->sendCreateResourceContainer((ResourceContainer*)item,tradePartner);
		}
		break;

		default:
		{
			gMessageLib->sendCreateTano(item,tradePartner);
		}
		break;
	}
}

//=============================================================================
//checks whether there is a placed copy and deletes it
//=============================================================================

void TradeManager::checkPlacedInstrument(Item* addedItem,DispatchClient* client)
{
    if(PlayerObject* playerObject = gWorldManager->getPlayerByAccId(client->getAccountId()))
    {
        if(addedItem && addedItem->getItemFamily() == ItemFamily_Instrument && addedItem->getPlaced())
        {
            if(Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(addedItem->getNonPersistantCopy())))
            {
                // yes it has a placed copy
                playerObject->getController()->destroyObject(item->getId());
            }
        }
    }
}

//=============================================================================
//add a tradeinvitation to the targeted player
//

void TradeManager::addTradeInvitation(PlayerObject* invitedPlayer, PlayerObject* invitingPlayer)
{
    if(invitedPlayer == invitingPlayer || invitedPlayer->getTradeStatus() || invitingPlayer->getTradeStatus())
    {
        return;
    }

    //We (this) are the inviter
    //make it known to the partner

    gMessageLib->sendSecureTrade(invitedPlayer,invitingPlayer,1);
    //check if we are already invited by the player
    if(invitingPlayer->getTrade()->verifyInvitation(invitedPlayer) == false)
    {
        invitedPlayer->getTrade()->tradeInvitationAdded(invitingPlayer);
    }
    else
    {
        // we are invited by the player lets start trading
        invitingPlayer->getTrade()->beginTradeSession(invitedPlayer);
        invitedPlayer->getTrade()->beginTradeSession(invitingPlayer);

        gMessageLib->sendBeginTradeMessage(invitingPlayer,invitedPlayer);
        gMessageLib->sendBeginTradeMessage(invitedPlayer,invitingPlayer);
    }
}



//=============================================================================
ItemFrogClass::~ItemFrogClass()
{
    //mCommoditiesHashList.clear();

    ItemFrogTypeList::iterator it = mItemFrogTypeList.begin();
    while(it != mItemFrogTypeList.end())
    {
        SAFE_DELETE(*it);
        it = mItemFrogTypeList.begin();
    }

}

ItemFrogTypeClass::~ItemFrogTypeClass()
{
    //mCommoditiesHashList.clear();

    ItemFrogItemList::iterator it = mItemFrogItemList.begin();
    while(it != mItemFrogItemList.end())
    {
        SAFE_DELETE(*it);
        it = mItemFrogItemList.begin();
    }

}

ItemFrogTypeClass*ItemFrogClass::LookUpFamily(uint32 family)
{
    ItemFrogTypeList::iterator it = mItemFrogTypeList.begin();
    while(it != mItemFrogTypeList.end())
    {
        if((*it)->family == family)
            return (*it);

        it++;
    }
    return NULL;
}

ItemFrogItemClass*	ItemFrogClass::LookUpType(uint32 type)
{
    ItemFrogTypeList::iterator it = mItemFrogTypeList.begin();
    while(it != mItemFrogTypeList.end())
    {
        ItemFrogItemClass* item = (*it)->getType(type);
        if(item != NULL)
            return item;

        it++;
    }
    return NULL;
}

ItemFrogItemClass*	ItemFrogTypeClass::getType(uint32 type)
{
    ItemFrogItemList::iterator it = mItemFrogItemList.begin();
    while(it != mItemFrogItemList.end())
    {
        if((*it)->GetType() == type)
            return (*it);
        it++;
    }
    return NULL;

}
