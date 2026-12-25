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

#ifndef ANH_ZONESERVER_TRADEMANAGER_H
#define ANH_ZONESERVER_TRADEMANAGER_H

#include <vector>
#include "DatabaseManager/DatabaseCallback.h"
#include "CharacterBuilderTerminal.h"
#include "ObjectFactoryCallback.h"
#include "Trade.h"

#define 	gTradeManager	TradeManager::getSingletonPtr()

//======================================================================================================================

class Vendor;
class Database;
class Message;
class MessageDispatch;
class PlayerObject;
class TangibleObject;

enum TRMQueryType
{
    TRMQuery_NULL						=	0,
    TRMQuery_AuctionQuery				=	2,
    TRMQuery_GetDetails					=	4,
    TRMQuery_BidAuction					= 8,
    TRMQuery_MoneyTransaction			= 10,
    TRMQuery_ItemTableFrogQuery			= 13,

    TRMQuery_LoadGlobalTick =	15,
    TRMQuery_SaveGlobalTick =	16,
    TRMQuery_ExpiredListing				= 18,
    TRMQuery_GetAttributeDetails		= 19,
    TRMQuery_ProcessBidAuction			= 20,
    TRMQuery_ProcessAuctionRefund		= 21,
    TRMQuery_GetResAttributeDetails		= 22
};
enum TRMVendorType
{
    TRMVendor_bazaar	=	1,
    TRMVendor_player    =   2

};

//======================================================================================================================

enum TRMAuctionType
{
    TRMVendor_Auction   	=	0,
    TRMVendor_Instant       =   1,
    TRMVendor_Ended			=   2,
    TRMVendor_Deleted 		=   3,
    TRMVendor_Offer 		=   4,
    TRMVendor_Cancelled		=   5,
    TRMVendor_Sold  		=   6,
    TRMVendor_NotSold 		=   7
};



enum TRMAuctionWindowType
{
    TRMVendor_AllAuctions	=	2,
    TRMVendor_MySales       =   3,
    TRMVendor_MyBids		=   4,
    TRMVendor_AvailableItems=   5,
    TRMVendor_Offers		=   6,
    TRMVendor_ForSale		=   7,
    TRMVendor_Stockroom		=   8

};

enum TRMPermissionType
{
    TRMOwner        	=	0,
    TRMNotOwner         =   1,
    TRMBazaar           =   2,
    TRMBazaarQuery		=	3

};

enum TRMRegionType
{
    TRMGalaxy        	=	0,
    TRMPlanet	        =   1,
    TRMRegion           =   2,
    TRMVendor			=	3

};

//======================================================================================================================

struct DescriptionItem
{
    uint64			ItemID;
    int8			Description[1024];
    int8			tang[128];
    int8			details[1024];
};

//======================================================================================================================


//thats were the raw Auction db data goes
struct AuctionItem
{
    uint64			ItemID;
    uint64			OwnerID;
    uint64			BazaarID;
    uint32          AuctionTyp;
    uint64			EndTime;
    uint32          Premium;
    uint32			Category;
    uint32			ItemTyp;
    uint32			Price;
    int8			Name[128];
    int8			Description[1024];
    uint16			RegionID;
    uint64			BidderID;
    uint16			PlanetID;
    int8			SellerName[32];
    int8			BazaarName[128];
    uint32			MyBid;
    uint32			MyProxy;

    int8			bidder_name[32];
    uint32			HighProxy;
    uint32			HighBid;
    int8			HighProxyRaw[32];
    int8			HighBidRaw[32];
    int8			BidderIDRaw[32];
    int8			Owner[32];
    uint32			itemcategory;

};

class TradeManagerAsyncContainer
{
public:

    TradeManagerAsyncContainer(TRMQueryType qt,DispatchClient* client) {
        mQueryType = qt;
        mClient = client;
    }
    ~TradeManagerAsyncContainer() {}


    TRMQueryType		mQueryType;
    DispatchClient*		mClient;

    // a trade between two players, by the id: either can be gone when the
    // database has answered
    struct Trader
    {
        uint64			id;
        int32			credits;	// what he gives, already taken off his cash
        ItemTradeList	items;
    };
    Trader				traders[2];
};

//======================================================================================================================

class TradeManager : public DatabaseCallback, public ObjectFactoryCallback
{
    friend class ObjectFactory;
public:

    static TradeManager*	getSingletonPtr() {
        return mSingleton;
    }
    static TradeManager*	Init(Database* database,MessageDispatch* dispatch);

    ~TradeManager();

    void				Shutdown();

    virtual void		handleDatabaseJobComplete(void* ref,DatabaseResult* result);

    // what a player has fetched at the bazaar
    virtual void		handleObjectReady(Object* object,DispatchClient* client);

    void				addTradeInvitation(PlayerObject* invitedPlayer, PlayerObject* invitingPlayer);

    // closes the player's trade window, and his partner's
    void				abortTrade(PlayerObject* playerObject);

    ItemFrogClass		mItemFrogClass;

private:

    TradeManager(Database* database,MessageDispatch* dispatch);

    // the bazaar
    void				_HandleAuctionCreateMessage(Message* message,DispatchClient* client, TRMAuctionType auction);
    void				_processTradeBuy(Message* message,DispatchClient* client);
    void				_processTradeFetch(Message* message,DispatchClient* client);
    void				_sellAtVendor(PlayerObject* player, Vendor* vendor, uint64 thingId, TRMAuctionType auction, uint32 price, const BString& description, bool fromStock);
    // at this bazaar terminal, or at this vendor
    bool				_isAtPlace(PlayerObject* player, uint64 placeId);
    bool				_isAtTerminal(PlayerObject* player, uint64 terminalId);
    void				_finishSale(uint64 playerId, uint64 thingId, int32 fromCash, int64 outcome);
    PlayerObject*		_finishAtBazaar(uint64 playerId, uint64 listing, int32 fromCash, int64 outcome);
    void				_load(int64 logId);

    void 				_processFindFriendCreateWaypointMessage(Message* message,DispatchClient* client);
    void 				_processFindFriendRequestPositionMessage(Message* message,DispatchClient* client);

    void				_processBankChanged(Message* message,DispatchClient* client);

    void				_processHandleAuctionCreateMessage(Message* message,DispatchClient* client);
    void				_processHandleImmediateAuctionCreateMessage(Message* message,DispatchClient* client);
    void				checkPlacedInstrument(Item* addedItem, DispatchClient* client);

    //Trade
    void				_processAbortTradeMessage(Message* message,DispatchClient* client);
    void				_processAddItemMessage(Message* message,DispatchClient* client);
    void				informTradePartner(TangibleObject* Item,PlayerObject* TradePartner);
    void				_processRemoveItemMessage(Message* message,DispatchClient* client);
    void				_processAcceptTransactionMessage(Message* message,DispatchClient* client);
    void				_processUnacceptTransactionMessage(Message* message,DispatchClient* client);
    void				_processBeginVerificationMessage(Message* message,DispatchClient* client);
    void				_processVerificationMessage(Message* message,DispatchClient* client);
    void				_processGiveMoneyMessage(Message* message,DispatchClient* client);

    // the two of an open trade; false if the client isn't in one that can still change
    bool				_getTraders(DispatchClient* client, PlayerObject*& player, PlayerObject*& partner);
    void				_offerChanged(PlayerObject* player, PlayerObject* partner);
    void				_offerNotChanged(PlayerObject* player, PlayerObject* partner);
    bool				_checkTrade(PlayerObject* player, PlayerObject* partner);
    void				_completeTrade(PlayerObject* player, PlayerObject* partner);
    void				_finishTrade(TradeManagerAsyncContainer* asyncContainer, bool done);
    void				_takeItems(const TradeManagerAsyncContainer::Trader& trader, PlayerObject* giver, PlayerObject* receiver, std::vector<Object*>& received);


    static TradeManager*		mSingleton;
    static bool					mInsFlag;

    Database*					mDatabase;
    MessageDispatch*			mMessageDispatch;
    TRMPermissionType			mPermissionTyp;

    uint32						mErrorCount;

    uint32						mZoneId;

    uint32						mBids;			// so far


};



#endif

