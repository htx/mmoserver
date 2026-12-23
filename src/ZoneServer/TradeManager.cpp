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
#include "CharacterBuilderTerminal.h"
#include "Datapad.h"
#include "Deed.h"
#include "Inventory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "TreasuryManager.h"
#include "WaypointObject.h"
#include "Wearable.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "ContainerManager.h"
#include "ZoneOpcodes.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/Transaction.h"
#include "DatabaseManager/DataBinding.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/MessageOpcodes.h"
#include "Utils/utils.h"

#include <limits>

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

}

bool				TradeManager::mInsFlag    = false;
TradeManager*		TradeManager::mSingleton  = NULL;


//======================================================================================================================

TradeManager::TradeManager(Database* database, MessageDispatch* dispatch)
: mDatabase(database)
, mMessageDispatch(dispatch)
{
    mMessageDispatch->RegisterMessageCallback(opCreateAuctionMessage,std::bind(&TradeManager::_processHandleAuctionCreateMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opCreateImmediateAuctionMessage,std::bind(&TradeManager::_processHandleImmediateAuctionCreateMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opProcessSendCreateItem,std::bind(&TradeManager::_processCreateItemMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAbortTradeMessage,std::bind(&TradeManager::_processAbortTradeMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opTradeCompleteMessage,std::bind(&TradeManager::_processVerificationMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAddItemMessage,std::bind(&TradeManager::_processAddItemMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opRemoveItemMessage,std::bind(&TradeManager::_processRemoveItemMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAcceptTransactionMessage,std::bind(&TradeManager::_processAcceptTransactionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opBeginVerificationMessage,std::bind(&TradeManager::_processBeginVerificationMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opVerifyTradeMessage,std::bind(&TradeManager::_processVerificationMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opUnacceptTransactionMessage,std::bind(&TradeManager::_processUnacceptTransactionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opGiveMoneyMessage,std::bind(&TradeManager::_processGiveMoneyMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opDeductMoneyMessage,std::bind(&TradeManager::_processDeductMoneyMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opFindFriendRequestPosition,std::bind(&TradeManager::_processFindFriendRequestPositionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opFindFriendCreateWaypoint,std::bind(&TradeManager::_processFindFriendCreateWaypointMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opBankTipDeduct,std::bind(&TradeManager::_processBanktipUpdate, this, std::placeholders::_1, std::placeholders::_2));

    mErrorCount = 1;
    mZoneId = gWorldManager->getZoneId();

    // load our bazaar terminals
    TradeManagerAsyncContainer* load_bazaar_container = new TradeManagerAsyncContainer(TRMQuery_LoadBazaar, 0);
    mDatabase->executeSqlAsync(this, load_bazaar_container, "SELECT * FROM %s.commerce_bazaar",mDatabase->galaxy());
   
    //AuctionHandler = new AuctionClass;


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
    mMessageDispatch->UnregisterMessageCallback(opProcessSendCreateItem);
    mMessageDispatch->UnregisterMessageCallback(opAbortTradeMessage);
    mMessageDispatch->UnregisterMessageCallback(opTradeCompleteMessage);
    mMessageDispatch->UnregisterMessageCallback(opAddItemMessage);
    mMessageDispatch->UnregisterMessageCallback(opRemoveItemMessage);
    mMessageDispatch->UnregisterMessageCallback(opAcceptTransactionMessage);
    mMessageDispatch->UnregisterMessageCallback(opBeginVerificationMessage);
    mMessageDispatch->UnregisterMessageCallback(opVerifyTradeMessage);
    mMessageDispatch->UnregisterMessageCallback(opUnacceptTransactionMessage);
    mMessageDispatch->UnregisterMessageCallback(opGiveMoneyMessage);
    mMessageDispatch->UnregisterMessageCallback(opDeductMoneyMessage);
    mMessageDispatch->UnregisterMessageCallback(opFindFriendRequestPosition);
    mMessageDispatch->UnregisterMessageCallback(opFindFriendCreateWaypoint);

    mMessageDispatch->UnregisterMessageCallback(opBankTipDeduct);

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

    case TRMQuery_ACKRetrieval:
    {
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opBidAuctionResponseMessage);//opRetrieveAuctionItemResponseMessage);
        gMessageFactory->addUint64(asynContainer->AuctionID);
        gMessageFactory->addUint32(0);
        Message* newMessage = gMessageFactory->EndMessage();
        asynContainer->mClient->SendChannelA(newMessage, asynContainer->mClient->getAccountId(),  CR_Client, 6);
    }
    break;

    case TRMQuery_BazaarMoneyTransaction:
    {
        uint32 error;
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);
        result->getNextRow(binding,&error);
        if (error == 0)
        {
            // no errors : lets move the money
            if(asynContainer->player1 != NULL && asynContainer->player1->getConnectionState() == PlayerConnState_Connected)
            {
                asynContainer->player1->giveInventoryCredits(-asynContainer->amountcash);
                asynContainer->player1->giveBankCredits(-asynContainer->amountbank);
            }

            //CAVE player2 does NOT exist if the seller is NOT online
            if(asynContainer->player2 != NULL && asynContainer->player2->getConnectionState() == PlayerConnState_Connected)
            {
                asynContainer->player2->giveBankCredits(asynContainer->amount1);
            }

            gMessageLib->sendBidAuctionResponseMessage(asynContainer->player1, asynContainer->AuctionID,0);

            //now send the relevant Emails
            //player1 is new owner; player2 is old owner
            //tell the old owner that the instant has been sold
            //we cannot really give this back to chat because we cant guarantee that the auctiondb entry still exists at this point
            gMessageLib->sendSoldInstantMail(asynContainer->sellerID, asynContainer->player1, asynContainer->name, asynContainer->amount1, asynContainer->mPlanet, asynContainer->mRegion);

            //now inform the new owner that the auction has been won
            gMessageLib->sendBoughtInstantMail(asynContainer->player1, asynContainer->name, asynContainer->mOwner, asynContainer->amount1, asynContainer->mPlanet, asynContainer->mRegion,asynContainer->mX,asynContainer->mY);



        }
        else
        {
            //hmmm reroll so dont change the money item is still with the old owner in  the db
            gMessageLib->sendBidAuctionResponseMessage(asynContainer->player1, asynContainer->AuctionID,1);
        }
    }
    break;

    case TRMQuery_CheckListingsBazaar:
    {

        uint64 count = result->getRowCount();

        PlayerObject* playerObject = asynContainer->player1;

        //to many listings ??  default is 25
        //max price on public bazaar

        if(count >= static_cast<uint64>(gWorldConfig->getConfiguration<uint32>("Server_Bazaar_MaxListing",(uint32)25)))	{
            gMessageLib->sendCreateAuctionItemResponseMessage(playerObject,asynContainer->tangible->getId(),13);
            return;
        }

        TradeManagerAsyncContainer*	asyncContainer = new TradeManagerAsyncContainer(TRMQuery_CreateAuctionTransaction,asynContainer->player1->getClient());

        asyncContainer->tangible	= asynContainer->tangible;
        asyncContainer->player1		= asynContainer->player1;
        asyncContainer->BazaarID	= asynContainer->BazaarID;
        asyncContainer->crc			= asynContainer->crc;
        asyncContainer->time		= asynContainer->time;
        asyncContainer->mClient		= asynContainer->mClient;
        asyncContainer->amountcash	= asynContainer->amountcash;
        asyncContainer->amountbank	= asynContainer->amountbank;

        Transaction* mTransaction = mDatabase->startTransaction(this,asyncContainer);
        int8 sql[200];

        sprintf(sql,"UPDATE %s.inventories SET credits=credits-%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),asyncContainer->amountcash, playerObject->getId()+INVENTORY_OFFSET);
        mTransaction->addQuery(sql);
        sprintf(sql,"UPDATE %s.banks SET credits=credits-%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),asyncContainer->amountbank, playerObject->getId()+BANK_OFFSET);
        mTransaction->addQuery(sql);
        // name and description were escaped when the listing was made (no
        // fixed-size buffers); the query is an argument, not the format.
        std::string query = std::string("INSERT INTO ") + mDatabase->galaxy() + ".commerce_auction SET auction_id = " + std::to_string(asynContainer->tangible->getId())
            + ", owner_id = " + std::to_string(playerObject->getId()) + ", bazaar_id = " + std::to_string(asynContainer->BazaarID)
            + ", type = " + std::to_string(asynContainer->auctionType) + ", start = " + std::to_string(asynContainer->time)
            + ", premium = " + std::to_string(asynContainer->premium) + ", category = 0, itemtype = " + std::to_string(asynContainer->itemType)
            + ", price = " + std::to_string(asynContainer->price) + ", name = '" + asynContainer->name.getAnsi()
            + "', description = '" + asynContainer->description.getAnsi() + "', region_id = 0, planet_id = 0, bidder_name = '', object_string = '"
            + mDatabase->escapeString(asynContainer->tang.getAnsi()) + "'";
        mTransaction->addQuery("%s", query.c_str());
        mTransaction->execute();
       

    }
    break;

    case TRMQuery_CreateAuctionTransaction:
    {
        //creates the Auction in the bazaar
        //takes the bazaar fees

        uint32 error;
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);
        result->getNextRow(binding,&error);
        uint64 itemId = asynContainer->tangible->getId();

        if (error)	{
            gMessageLib->sendCreateAuctionItemResponseMessage(asynContainer->player1,itemId,2);
            return;
        }

        //sort the money
        asynContainer->player1->giveInventoryCredits(-asynContainer->amountcash);
        asynContainer->player1->giveBankCredits(-asynContainer->amountbank);
        gMessageLib->sendCreateAuctionItemResponseMessage(asynContainer->player1,itemId,0);

        //assign the Bazaar as the new owner to the item
        gObjectFactory->GiveNewOwnerInDB(asynContainer->tangible,asynContainer->BazaarID);

        TangibleObject* container = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(asynContainer->tangible->getParentId()));
        
		// Now remove it from the zone, but not from the database: it belongs
		// to the bazaar until it is bought or retrieved. deleteObject also
		// deleted its row, so a listed item was gone for good.
		if(container)        {
            gContainerManager->removeObject(asynContainer->tangible,container);
            gWorldManager->destroyObject(asynContainer->tangible);
        }

        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opProcessCreateAuction);
        gMessageFactory->addUint64(asynContainer->player1->getId());
        gMessageFactory->addUint64(asynContainer->BazaarID);
        gMessageFactory->addUint64(itemId);
        gMessageFactory->addUint32(asynContainer->crc);
        gMessageFactory->addUint32(asynContainer->time);

        Message* newMessage = gMessageFactory->EndMessage();
        asynContainer->mClient->SendChannelA(newMessage, asynContainer->mClient->getAccountId(), CR_Chat, 6);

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
//Deduct amount from the bank only
//=======================================================================================================================

void TradeManager::_processBankTipDeduct(Message* message,DispatchClient* client)
{
    uint64			playerId		= message->getUint64();//is on this zone
    uint32			amount			= message->getUint32();
    PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    Bank*			bank			= dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));

    bank->credits(bank->credits() + amount);
    gMessageLib->sendBankCreditsUpdate(playerObject);
}

//=======================================================================================================================
//update the bankcredits and finish the banktip
//=======================================================================================================================

void TradeManager::_processBanktipUpdate(Message* message,DispatchClient* client)
{
    uint64	playerId	= message->getUint64();//is on this zone
    uint32	amount		= message->getUint32();

    if(PlayerObject* playerObject = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId)))
    {
        Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));

        bank->credits(bank->credits() + amount);

        gTreasuryManager->saveAndUpdateBankCredits(playerObject);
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

    Datapad* datapad			= playerObject->getDataPad();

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
//handles a purchase for the chatserver.
//=======================================================================================================================
void TradeManager::_processDeductMoneyMessage(Message* message,DispatchClient* client)
{
    uint64	buyerID		= message->getUint64();//new owner
    uint64	sellerID	= message->getUint64();//old owner - receives the money
    uint64	itemID		= message->getUint64();
    int32	amount		= message->getUint32();
    uint32	time		= message->getUint32();
    BString	name;
    message->getStringAnsi(name);
    BString	planet;
    message->getStringAnsi(planet);
    BString	region;
    message->getStringAnsi(region);
    BString	owner;
    message->getStringAnsi(owner);
    BString	x;
    message->getStringAnsi(x);
    BString	y;
    message->getStringAnsi(y);

    TradeManagerAsyncContainer* asyncContainer;
    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_BazaarMoneyTransaction,client);
    asyncContainer->player1 = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(buyerID));
    asyncContainer->player2 = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(sellerID));
    asyncContainer->sellerID = sellerID;
    asyncContainer->amount1 = amount;
    asyncContainer->AuctionID = itemID;
    asyncContainer->amountbank = 0;
    asyncContainer->amountcash = amount;
    asyncContainer->name = name;
    asyncContainer->mRegion = region;
    asyncContainer->mPlanet = planet;
    asyncContainer->mOwner = owner;
    asyncContainer->mX = atoi(x.getAnsi());
    asyncContainer->mY = atoi(y.getAnsi());

    Inventory* inventory = dynamic_cast<Inventory*>(asyncContainer->player1->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

    if(inventory->getCredits() < amount)
    {
        //cash alone isnt sufficient
        asyncContainer->amountcash = inventory->getCredits();
        asyncContainer->amountbank = (amount - asyncContainer->amountcash);
    }

    //ok use transactions and see to the object in memory in the postransaction
    Transaction* mTransaction = mDatabase->startTransaction(this,asyncContainer);
    int8 sql[200];
    sprintf(sql,"UPDATE %s.inventories SET credits=credits-%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),asyncContainer->amountcash, buyerID+INVENTORY_OFFSET);
    mTransaction->addQuery(sql);
    sprintf(sql,"UPDATE %s.banks SET credits=credits-%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),asyncContainer->amountbank, buyerID+BANK_OFFSET);
    mTransaction->addQuery(sql);
    sprintf(sql,"UPDATE %s.banks SET credits=credits+%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),amount, sellerID+BANK_OFFSET);
    mTransaction->addQuery(sql);
    //set owner id to new owner. the item will be taken out of the bazaar in the next step IF the buyer is near
    sprintf(sql,"UPDATE %s.commerce_auction SET owner_id = %" PRIu64 ", type = %u,start = %u WHERE auction_id = %" PRIu64 "",mDatabase->galaxy(),buyerID,TRMVendor_Cancelled,time,itemID);
    mTransaction->addQuery(sql);
   

    mTransaction->execute();
}

//=======================================================================================================================
// send by the chatserver to have us create the item we just received from the vendor
// ?????
//
void TradeManager::_processCreateItemMessage(Message* message,DispatchClient* client)
{
    uint64			PlayerID		= message->getUint64();
    uint64			ItemID			= message->getUint64();
    uint32			Group			= message->getUint32();
    PlayerObject*	playerObject	= dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(PlayerID));

    // The buyer may have left: look for the inventory only once they are here.
    if(playerObject && playerObject->isConnected())
    {
        Inventory* inventory = dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
        if (inventory)
        {
            gObjectFactory->requestTanoNewParent(inventory,ItemID,inventory->getId(),(TangibleGroup)Group);
        }
    }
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
    TradeManagerAsyncContainer* asyncContainer;

    PlayerObject*	playerObject	= gWorldManager->getPlayerByAccId(client->getAccountId());
    //Inventory*		inventory		= dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

    //the items description we provide
    BString			Description;

    //squeeze our Packet for all usefull information
    uint64	ItemID		= message->getUint64();
    uint64	VendorID	= message->getUint64();
    uint32	price		= message->getUint32();
    uint32	Time		= message->getUint32();

    message->getStringUnicode16(Description);

    //premium Flag
    uint8	premium	= message->getUint8();

    if(!(playerObject && playerObject->isConnected()))
    {
        //some error
        gMessageLib->sendCreateAuctionItemResponseMessage(playerObject,ItemID,1);
        return;
    }

    //auction description
    Description.convert(BSTRType_ANSI);

    if(Description.getLength() >= 1024)
        Description.setLength(1024);

    std::string theDescription = mDatabase->escapeString(Description.getAnsi());


    TangibleObject*		requestedObject		= dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(ItemID));
    
	if(!requestedObject)    {
        //cave we might sell datapad schematics, too
        return;
    }

    // it has been promised to someone else, or its structure is on the way
    Deed* deed = dynamic_cast<Deed*>(requestedObject);
    if(playerObject->getTrade()->isOffered(requestedObject) || (deed && deed->isBeingPlaced()))    {
        gMessageLib->sendCreateAuctionItemResponseMessage(playerObject,ItemID,2);
        return;
    }
	
	Item*				item				= dynamic_cast<Item*>(requestedObject);

    //it might be a resourcecontaine - so its a tangibleObject
    //however only items can be equipped
    if (item)    {
        //unequips the item in case it is equipped
        playerObject->getEquipManager()->unEquipItem(item);

        //will destroy any temporary placed instruments
        checkPlacedInstrument(item,client);
    }

    if(price > (uint32)gWorldConfig->getConfiguration<uint32>("Server_Bazaar_MaxPrice",20000))
    {
        //to expensive!!!
        gMessageLib->sendCreateAuctionItemResponseMessage(playerObject,ItemID,4);
        return;
    }

    //just initialize some things in case we get something which is not a tano
    uint32 category = requestedObject->getCategoryBazaar();

    BString name, customName, tang;

    uint32 itemType = 0;

    //get the proper name
    name		= requestedObject->getBazaarName();
    customName	= requestedObject->getCustomName();
    if(customName.getLength()>0)
    {
        customName.convert(BSTRType_ANSI);
        name = customName ;
    }

    std::string theName = mDatabase->escapeString(name.getAnsi());

    itemType	= requestedObject->getTangibleGroup();
    tang		= requestedObject->getBazaarTang();

    // check for funds
    // and calculate for fees dependend on skill

    int32 fee = 20;

    if(premium)    {
        fee = 100;
    }

    if(playerObject->checkSkill(SMSkill_Merchant_Sales_1))    {
        //efficiency 1
        fee = 16;
        if(premium)	{
            fee = 80;
        }
    }
    else if(playerObject->checkSkill(SMSkill_Merchant_Sales_3))    {
        //efficiency 3
        fee = 12;
        if(premium)	{
            fee = 80;
        }
    }


    if(!playerObject->checkDeductCredits(fee))	{
        //we cannot afford the listing
        gMessageLib->sendCreateAuctionItemResponseMessage(playerObject,ItemID,9);
        return;

    }

    //=============================================================================
    //prepare our transaction
    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_CheckListingsBazaar,client);

    Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));

    //we give the amounts of money to be taken from bank and inventory directly to the
    //transaction in the next async call

    if(bank->credits() < fee)	{
        asyncContainer->amountbank = bank->credits();
        asyncContainer->amountcash = fee - bank->credits();
    }
    else    {
        asyncContainer->amountbank = fee;
        asyncContainer->amountcash = 0;
    }

    asyncContainer->tangible	= requestedObject;
    asyncContainer->player1		= playerObject;
    asyncContainer->BazaarID	= VendorID;
    asyncContainer->crc			= category;
    asyncContainer->time		= Time;
    asyncContainer->mClient		= client;
    asyncContainer->auctionType = auction;
    asyncContainer->premium		= premium;
    asyncContainer->itemType	= itemType;
    asyncContainer->price		= price;
    asyncContainer->name		= theName.c_str();
    asyncContainer->description	= theDescription.c_str();
    asyncContainer->tang		= tang;


    int8 sql[200];
    sprintf(sql,"Select * FROM commerce_auction WHERE owner_id = '%" PRIu64 "'", playerObject->getId());
    mDatabase->executeSqlAsync(this,asyncContainer,sql);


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
        traders[1 - i]->getTrade()->processTradeListPreTransaction(transaction,inventory->getId());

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
	gMessageLib->sendAddItemMessage(tradePartner,item);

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
