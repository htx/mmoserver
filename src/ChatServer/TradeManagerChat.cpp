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

#include "ChatOpcodes.h"
#include "Mail.h"
#include "Player.h"
#include "TradeManagerChat.h"
#include "TradeManagerHelp.h"




#include <cppconn/resultset.h>

#include "Utils/logger.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/TradeCall.h"

#include "Common/atMacroString.h"
#include "Common/PlayerNames.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"

#include "Utils/utils.h"
#include "Utils/Timer.h"

#include <algorithm>
#include <cstring>
#include <ctime>
#include <map>

bool						TradeManagerChatHandler::mInsFlag    = false;
TradeManagerChatHandler*		TradeManagerChatHandler::mSingleton  = NULL;

uint32 TradeManagerChatHandler::getBazaarRegion(uint64 ID)
{
    //uint32 Region = 0;

    BazaarList::iterator it = mBazaars.begin();
    while(it != mBazaars.end())
    {
        if ((*it)->id == ID )
            return (*it)->regionid;
        it++;
    }
    return(0);
}

//======================================================================================================================

BString TradeManagerChatHandler::getBazaarString(uint64 ID)
{
    //uint32 Region = 0;

    BazaarList::iterator it = mBazaars.begin();
    while(it != mBazaars.end())
    {
        if ((*it)->id == ID )
            return (*it)->string;
        it++;
    }
    return("");
}

//======================================================================================================================

Bazaar* TradeManagerChatHandler::getBazaarInfo(uint64 ID)
{
    //uint32 Region = 0;

    BazaarList::iterator it = mBazaars.begin();
    while(it != mBazaars.end())
    {
        if ((*it)->id == ID )
            return (*it);
        it++;
    }
    return(NULL);
}

//======================================================================================================================

TradeManagerChatHandler::TradeManagerChatHandler(Database* database, MessageDispatch* dispatch, ChatManager* chatManager)
{
    mBazaarsLoaded = false;
    mBazaarCount = 0;
    mBazaarMaxBid = 20000;
    mGlobalTickCount = 0;
    mClockRuns = false;
    mExpiring = false;
    mCheckingVendors = false;

    mDatabase = database;
    mChatManager = chatManager;
    mMessageDispatch = dispatch;
    TradeManagerAsyncContainer* asyncContainer;

    mMessageDispatch->RegisterMessageCallback(opIsVendorMessage,std::bind(&TradeManagerChatHandler::processHandleIsVendorMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opAuctionQueryHeadersMessage,std::bind(&TradeManagerChatHandler::processHandleopAuctionQueryHeadersMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opGetAuctionDetails,std::bind(&TradeManagerChatHandler::processGetAuctionDetails, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opCancelLiveAuctionMessage,std::bind(&TradeManagerChatHandler::processCancelLiveAuctionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opRetrieveAuctionItemMessage,std::bind(&TradeManagerChatHandler::processRetrieveAuctionItemMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmTradeDone,std::bind(&TradeManagerChatHandler::ProcessTradeDone, this, std::placeholders::_1, std::placeholders::_2));
    //mMessageDispatch->RegisterMessageCallback(opGetCommoditiesTypeList,std::bind(&TradeManagerChatHandler::_ProcessRequestTypeList, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opBidAuctionMessage,std::bind(&TradeManagerChatHandler::processBidAuctionMessage, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opBankTipDustOff,std::bind(&TradeManagerChatHandler::ProcessBankTip, this, std::placeholders::_1, std::placeholders::_2));
    mMessageDispatch->RegisterMessageCallback(opIsmBankChanged,std::bind(&TradeManagerChatHandler::ProcessBankChanged, this, std::placeholders::_1, std::placeholders::_2));

    // load our bazaar terminals
    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_LoadBazaar, 0);
    mDatabase->executeProcedureAsync(this, asyncContainer, "CALL %s.sp_BazaarTerminalsGet();",mDatabase->galaxy());
    

    // load our global tick
    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_LoadGlobalTick, 0);

    // @todo Hardcoded galaxy at this time, to be changed.
    mDatabase->executeProcedureAsync(this, asyncContainer, "CALL %s.sp_ServerGlobalTickGet (%u);", mDatabase->galaxy(),  2);
    

    //load the TypeList to properly sort our items in Bazzarcategories
    //asyncContainer = new TradeManagerAsyncContainer(TRMQuery_TypeList,0);
    //mDatabase->ExecuteSqlAsync(this,asyncContainer,"SELECT category_mask, directory, name FROM swganh.commerce_item_types");


    mTimerQueueProcessTimeLimit = 10;

    //move to Handle dispatch message at some time
    uint32 ServerTimeInterval = 1;

    std::shared_ptr<Timer> global_tick_timer(new Timer(CMTimer_GlobalTick,this,ServerTimeInterval*1000,NULL));
    std::shared_ptr<Timer> tick_preserve_timer(new Timer(CMTimer_TickPreserve,this,ServerTimeInterval*10000,NULL));
    std::shared_ptr<Timer> check_auctions_timer(new Timer(CMTimer_CheckAuctions,this,ServerTimeInterval*10000,NULL));

    mTimers.push_back(global_tick_timer);
    mTimers.push_back(tick_preserve_timer);
    mTimers.push_back(check_auctions_timer);
    mTimers.push_back(std::shared_ptr<Timer>(new Timer(CMTimer_CheckVendors,this,ServerTimeInterval*60000,NULL)));
    /*
    TimerList::iterator timerIt = mTimers.begin();
    while(timerIt != mTimers.end())
    {
        (*timerIt)->Start();
        ++timerIt;
    }
    */
}


//======================================================================================================================
TradeManagerChatHandler::~TradeManagerChatHandler()
{
    mInsFlag = false;
    // NO, nooooo delete(mSingleton);
    // Not used, cant delete.... delete(Commodities);

//	delete(AuctionHandler);
}
//======================================================================================================================
TradeManagerChatHandler*	TradeManagerChatHandler::Init(Database* database, MessageDispatch* dispatch, ChatManager* chatManager)
{
    if(!mInsFlag)
    {
        mSingleton = new TradeManagerChatHandler(database,dispatch,chatManager);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;

}

//======================================================================================================================
void TradeManagerChatHandler::Shutdown()
{
    // TradeManagerAsyncContainer* asynContainer = new (TradeManagerAsyncContainer);
    // save our global tick

    // @todo Hardcoded galaxy at this time, to be changed.
    if(mClockRuns)
        mDatabase->executeProcedureAsync(this, NULL, "CALL %s.sp_ServerGlobalTickUpdate(%u, '%" PRIu64 "');", mDatabase->galaxy(),  2, getGlobalTickCount());
    

    mMessageDispatch->UnregisterMessageCallback(opIsVendorMessage);
    mMessageDispatch->UnregisterMessageCallback(opAuctionQueryHeadersMessage);
    mMessageDispatch->UnregisterMessageCallback(opGetAuctionDetails);
    mMessageDispatch->UnregisterMessageCallback(opCancelLiveAuctionMessage);
    mMessageDispatch->UnregisterMessageCallback(opBidAuctionAcceptedMessage);
    mMessageDispatch->UnregisterMessageCallback(opRetrieveAuctionItemMessage);
    mMessageDispatch->UnregisterMessageCallback(opIsmTradeDone);
    mMessageDispatch->UnregisterMessageCallback(opGetCommoditiesTypeList);
    mMessageDispatch->UnregisterMessageCallback(opBidAuctionMessage);
    mMessageDispatch->UnregisterMessageCallback(opBankTipDustOff);
    mMessageDispatch->UnregisterMessageCallback(opIsmBankChanged);

    mBazaars.clear();
}

//=======================================================================================================================

uint32	TradeManagerChatHandler::TerminalRegionbyID(uint64 id)
{
    BazaarList::iterator it = mBazaars.begin();
    while(it != mBazaars.end())
    {
        if((*it)->id == id) {
            return((*it)->regionid);
            break;
        }
        it++;
    }
    return(-1);
}

//=======================================================================================================================

void TradeManagerChatHandler::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    TradeManagerAsyncContainer* asynContainer = (TradeManagerAsyncContainer*)ref;
    Player* player(0);
    if (asynContainer->mClient) {

        PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(asynContainer->mClient->getAccountId());

        if(accIt != mChatManager->getPlayerAccountMap().end())
            player = (*accIt).second;
        else
        {
            LOG(WARNING) << "Error getting player from account map " << asynContainer->mClient->getAccountId();
            return;
        }
    }

    // A prepared statement that failed (logged) has no result.
    if (!result)
    {
        SAFE_DELETE(asynContainer);
        return;
    }

    switch(asynContainer->mQueryType)
    {

    case TRMQuery_ACKRetrieval:
    {
        //probably we should ponder letting the sf respond with 0 in case of everything ok and !0 in case of error
        gChatMessageLib->sendBidAuctionResponse(asynContainer->mClient, 0, asynContainer->AuctionID);
    }
    break;
    case TRMQuery_GetDetails:
    {
        //TODO handle resources!!!!!!!!!!!

        DataBinding* binding = mDatabase->createDataBinding(3);

        binding->addField(DFT_uint64,offsetof(DescriptionItem, ItemID), 8, 0);
        binding->addField(DFT_string,offsetof(DescriptionItem, Description), 1024, 1);
        binding->addField(DFT_string,offsetof(DescriptionItem, tang), 128, 2);

        // fetched or deleted in the meantime: empty, but an answer
        DescriptionItem* mItemDescription = new DescriptionItem();
        mItemDescription->ItemID = asynContainer->AuctionID;

        result->getNextRow(binding, mItemDescription);

        //might be a resource
        if(strstr(mItemDescription->tang, "resource_container"))
        {
            //build our query to get the attributes
            int8 sql[1024];
            //we'll need the quantity and all the attributes
            sprintf(sql,"SELECT rc.resource_id, rc.amount, r.name, r.er, r.cr,r.cd,r.dr,r.fl,r.hr,r.ma, r.oq, r.sr, r.ut, r.pe FROM %s.resource_containers rc INNER JOIN %s.resources r ON r.id = rc.resource_id WHERE rc.id =%" PRIu64 "",mDatabase->galaxy(),mDatabase->galaxy(),mItemDescription->ItemID);
            TradeManagerAsyncContainer* asyncContainer = new TradeManagerAsyncContainer(TRMQuery_GetResAttributeDetails, asynContainer->mClient);
            asyncContainer->mItemDescription = mItemDescription;

            mDatabase->executeSqlAsync(this,asyncContainer,sql);

            mDatabase->destroyDataBinding(binding);

            return;
        }

        //build our query to get the attributes
        int8 sql[1024];
        //we'll need all the attributes which are marked as external
        //whether one has learned to use a weapon depends on who looks
        sprintf(sql,"SELECT name, IF(name = 'weapon_cert_status', %s.sf_WeaponCertified(ia.item_id, %" PRIu64 "), value) FROM %s.item_attributes ia  INNER JOIN %s.attributes a ON ia.attribute_id = a.id WHERE ia.item_id =%" PRIu64 " and a.internal = 0 ORDER BY ia.order",mDatabase->galaxy(),player ? player->getCharId() : 0,mDatabase->galaxy(),mDatabase->galaxy(),mItemDescription->ItemID);

        TradeManagerAsyncContainer* asyncContainer = new TradeManagerAsyncContainer(TRMQuery_GetAttributeDetails, asynContainer->mClient);
        asyncContainer->mItemDescription = mItemDescription;

        mDatabase->executeSqlAsync(this,asyncContainer,sql);

        mDatabase->destroyDataBinding(binding);
    }
    break;

    case TRMQuery_GetResAttributeDetails:
    {
        DataBinding* binding = mDatabase->createDataBinding(14);

        binding->addField(DFT_uint64,offsetof(ResItemDescriptionAttributes,id),8,0);
        binding->addField(DFT_uint32,offsetof(ResItemDescriptionAttributes,amount),4,1);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,name),32,2);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,er),32,3);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,cr),32,4);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,cd),32,5);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,dr),32,6);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,fl),32,7);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,hr),32,8);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,ma),32,9);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,oq),32,10);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,sr),32,11);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,ut),32,12);
        binding->addField(DFT_string,offsetof(ResItemDescriptionAttributes,pe),32, 13);


        uint64 count = result->getRowCount();
        if (count == 1)
        {
            ResItemDescriptionAttributes* mItemDescription = new ResItemDescriptionAttributes;
            result->getNextRow(binding,mItemDescription);


            AttributesList::iterator it = mAtrributesList.begin();

            ItemDescriptionAttributes* resItemDescription = new ItemDescriptionAttributes;
            strcpy(resItemDescription->name,"volume");
            strcpy(resItemDescription->value,"1");
            mAtrributesList.push_back(resItemDescription);

            resItemDescription = new ItemDescriptionAttributes;
            strcpy(resItemDescription->name,"amount");
            sprintf(resItemDescription->value,"%" PRIu32"/100000",mItemDescription->amount);
            mAtrributesList.push_back(resItemDescription);

            resItemDescription = new ItemDescriptionAttributes;
            strcpy(resItemDescription->name,"resource_name");
            sprintf(resItemDescription->value,"%s",mItemDescription->name);
            mAtrributesList.push_back(resItemDescription);

            if(atoi(mItemDescription->er) !=0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"entangle_resistance");
                sprintf(resItemDescription->value,"%s",mItemDescription->er);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->cr) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_cold_resist");
                sprintf(resItemDescription->value,"%s",mItemDescription->cr);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->cd) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_conductivity");
                sprintf(resItemDescription->value,"%s",mItemDescription->cd);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->dr) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_decay_resist");
                sprintf(resItemDescription->value,"%s",mItemDescription->dr);
                mAtrributesList.push_back(resItemDescription);
            }

            if(atoi(mItemDescription->fl) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_flavor");
                sprintf(resItemDescription->value,"%s",mItemDescription->fl);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->hr) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_heat_resist");
                sprintf(resItemDescription->value,"%s",mItemDescription->hr);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->ma) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_malleability");
                sprintf(resItemDescription->value,"%s",mItemDescription->ma);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->oq) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_quality");
                sprintf(resItemDescription->value,"%s",mItemDescription->oq);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->sr) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_shock_resistance");
                sprintf(resItemDescription->value,"%s",mItemDescription->sr);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->ut) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_toughness");
                sprintf(resItemDescription->value,"%s",mItemDescription->ut);
                mAtrributesList.push_back(resItemDescription);
            }
            if(atoi(mItemDescription->pe) >0)
            {
                resItemDescription = new ItemDescriptionAttributes;
                strcpy(resItemDescription->name,"res_potential_energy");
                sprintf(resItemDescription->value,"%s",mItemDescription->pe);
                mAtrributesList.push_back(resItemDescription);
            }

            gChatMessageLib->SendGetAuctionDetailsResponse(asynContainer, &mAtrributesList);

            it = mAtrributesList.begin();

            while(it != mAtrributesList.end())
            {
                SAFE_DELETE((*it));
                //it = AtrributesList.erase(it);
                it++;
            }

            mAtrributesList.clear();

            SAFE_DELETE(asynContainer->mItemDescription);
        }
        mDatabase->destroyDataBinding(binding);


        return;
    }

    case TRMQuery_GetAttributeDetails:
    {
        //now that we have the auctions main data we need to query for all the atrributes and their values
        DataBinding* binding = mDatabase->createDataBinding(2);

        binding->addField(DFT_string,offsetof(ItemDescriptionAttributes,name),32,0);
        binding->addField(DFT_string,offsetof(ItemDescriptionAttributes,value),32,1);

        AttributesList::iterator it = mAtrributesList.begin();

        uint64 count = result->getRowCount();

        for(uint16 i=0; i <count; i++)
        {
            ItemDescriptionAttributes* mItemDescription = new ItemDescriptionAttributes;
            result->getNextRow(binding,mItemDescription);
            mAtrributesList.push_back(mItemDescription);
        }

        gChatMessageLib->SendGetAuctionDetailsResponse(asynContainer, &mAtrributesList);

        it = mAtrributesList.begin();

        while(it != mAtrributesList.end())
        {
            ItemDescriptionAttributes* mItemDescription = (*it);
            it = mAtrributesList.erase(it);
            SAFE_DELETE(mItemDescription);
        }

        SAFE_DELETE(asynContainer->mItemDescription);
        mDatabase->destroyDataBinding(binding);
    }
    break;

    case TRMQuery_LoadBazaar:
    {
        DataBinding* binding = mDatabase->createDataBinding(4);
        binding->addField(DFT_uint64,offsetof(Bazaar, id), 8, 0);
        binding->addField(DFT_string,offsetof(Bazaar, string), 128, 1);
        binding->addField(DFT_uint32,offsetof(Bazaar, regionid), 4, 2);
        binding->addField(DFT_uint32,offsetof(Bazaar, planetid), 4, 3);

        uint64 count = result->getRowCount();

        for(uint64 i = 0; i < count; i++)
        {
            Bazaar* bazaar = new Bazaar();
            result->getNextRow(binding,bazaar);

            mBazaars.push_back(bazaar);
        }

        mBazaarCount += static_cast<uint32>(count);
        mBazaarsLoaded = true;
        mDatabase->destroyDataBinding(binding);
    }
    break;

    case TRMQuery_ProcessBidAuction:
    {

        DataBinding* binding = mDatabase->createDataBinding(3);
        binding->addField(DFT_uint32,offsetof(AuctionItem,HighProxy),4,0);
        binding->addField(DFT_uint32,offsetof(AuctionItem,HighBid),4,1);
        binding->addField(DFT_uint64,offsetof(AuctionItem,BidderID),8,2);

        AuctionItem AuctionTemp;

        uint64 count = result->getRowCount();
        asynContainer->AuctionTemp->HighBid = 0 ;
        asynContainer->AuctionTemp->HighProxy = 0;
        asynContainer->AuctionTemp->BidderID = 0;
        if(count == 1) {
            //there is a highbidder ... - we have the highbid and proxy
            result->getNextRow(binding,&AuctionTemp);
            //proxy bid and id of current high bidder
            asynContainer->AuctionTemp->HighBid = AuctionTemp.HighBid;
            asynContainer->AuctionTemp->HighProxy = AuctionTemp.HighProxy;
            asynContainer->AuctionTemp->BidderID = AuctionTemp.BidderID;
        }
        processAuctionBid(asynContainer,player);

    }
    break;

    case TRMQuery_BidAuction:
    {
        DataBinding* binding = mDatabase->createDataBinding(10);
        binding->addField(DFT_uint64,offsetof(AuctionItem,ItemID),8,0);
        binding->addField(DFT_uint64,offsetof(AuctionItem,OwnerID),8,1);
        binding->addField(DFT_uint32,offsetof(AuctionItem,AuctionTyp),4,2);
        binding->addField(DFT_uint32,offsetof(AuctionItem,Category),4,3);
        binding->addField(DFT_uint32,offsetof(AuctionItem,Price),4,4);
        binding->addField(DFT_uint32,offsetof(AuctionItem,ItemTyp),4,5);
        binding->addField(DFT_string,offsetof(AuctionItem,Name),128,6);
        binding->addField(DFT_uint64,offsetof(AuctionItem,BazaarID),8,7);
        binding->addField(DFT_string,offsetof(AuctionItem,bidder_name),32,8);
        binding->addField(DFT_string,offsetof(AuctionItem,Owner),32,9);


        AuctionItem* AuctionTemp = new(AuctionItem);
        const bool found = result->getRowCount() > 0;
        if (found)
        {
            result->getNextRow(binding,AuctionTemp);
        }

        mDatabase->destroyDataBinding(binding);

        // fetched, bought or taken back in the meantime
        if (!player || !found || AuctionTemp->AuctionTyp > TRMVendor_Instant)
        {
            gChatMessageLib->sendBidAuctionResponse(asynContainer->mClient, 10, asynContainer->AuctionID);	// The purchase failed.
            SAFE_DELETE(AuctionTemp);
            break;
        }

        //is it an auction or an instant
        if (AuctionTemp->AuctionTyp == 0)
        {
            //now get additional Information - do we have an actual high bidder? - Who is it? and
            //what is the highbid and the highproxy
            //_processAuctionBid(AuctionTemp,asynContainer,player);
            TradeManagerAsyncContainer* asyncContainer;

            // The bidder's name is a bound value (names are not limited to
            // letters, and escaped into a 40-byte buffer they overflowed it).
            std::string galaxy = mDatabase->galaxy();
            std::string sql = "SELECT cbh.proxy_bid, cbh.max_bid, c.id FROM " + galaxy + ".characters AS c INNER JOIN " + galaxy
                + ".commerce_bidhistory AS cbh ON c.firstname = ? WHERE cbh.auction_id = " + std::to_string(AuctionTemp->ItemID)
                + " AND cbh.bidder_name = ?";

            asyncContainer = new TradeManagerAsyncContainer(TRMQuery_ProcessBidAuction,asynContainer->mClient);
            asyncContainer->MyBid = asynContainer->MyBid;
            asyncContainer->MyProxy = asynContainer->MyProxy;
            asyncContainer->AuctionID = asynContainer->AuctionID;

            asyncContainer->BuyerID = player->getCharId();
            asyncContainer->BazaarID = 0;//
            asyncContainer->AuctionTemp = AuctionTemp;
            mDatabase->executePreparedAsync(this, asyncContainer, sql, {AuctionTemp->bidder_name, AuctionTemp->bidder_name});
            
            break;
        }

        if (AuctionTemp->AuctionTyp == 1)
        {
            // Buying is for his zone to do: it knows where he stands and has his cash. He
            // buys at the terminal he has opened, for the price he was shown, or not at all.
            gChatMessageLib->sendTradeBuy(player, AuctionTemp->ItemID, asynContainer->BazaarID, asynContainer->MyBid);
            SAFE_DELETE(AuctionTemp);

        }
        break;
    }

    break;
    case TRMQuery_NULL:
    {
        break;
    }

    case TRMQuery_LoadGlobalTick:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint64,offsetof(TradeManagerChatHandler,mGlobalTickCount),8,0);
        result->getNextRow(binding,this);
        mDatabase->destroyDataBinding(binding);
        mClockRuns = result->getRowCount() > 0;
    }
    break;

    default:
        break;
    }
    SAFE_DELETE(asynContainer);

    if(mBazaarsLoaded)
    {
        mBazaarsLoaded = false;
        LOG(WARNING) << "Loaded bazaars";
    }
}

//=======================================================================================================================

void TradeManagerChatHandler::processAuctionBid(TradeManagerAsyncContainer* asynContainer, Player* player)
{
//auction ...
    // The bidder's name is a bound value in each statement below.
    std::string sql;
    const std::string PlayerName = DatabaseParam(player->getName().getAnsi()).value;

    //Check the current add depending on the price

    uint32 TheBid;
    uint32 TheProxy;
    // check if there is a valid bid
    //a) the bid amount

    if (asynContainer->MyBid > mBazaarMaxBid) {
        asynContainer->MyBid = mBazaarMaxBid;
    }

    //basically the client checks for invalid bids
    //so if there is a cheater, like someone with a dummyclient we should log that at this point
    if (asynContainer->MyProxy > mBazaarMaxBid)
    {
        asynContainer->MyProxy = mBazaarMaxBid;
        //invalid bids will be eaten by the client
        //so if we are here we have a cheater -
        // TODO is the 20000 really clientchecked for AuctionProxies?????
    }
    //are we bidding again while already being high bidder ???
    if (asynContainer->AuctionTemp->BidderID == player->getCharId())
    {
        //yes AND we have a new high proxy
        if (asynContainer->MyProxy > asynContainer->AuctionTemp->HighProxy)
        {

            //just update the high proxy
            sql = std::string("UPDATE ") + mDatabase->galaxy() + ".commerce_bidhistory SET proxy_bid = " + std::to_string(asynContainer->MyProxy)
                + " WHERE auction_id = " + std::to_string(asynContainer->AuctionTemp->ItemID) + " AND bidder_name = ?";

            TradeManagerAsyncContainer* asyncContainer;
            asyncContainer = new TradeManagerAsyncContainer(TRMQuery_ACKRetrieval,asynContainer->mClient);

            asyncContainer->AuctionID = asynContainer->AuctionTemp->ItemID;
            mDatabase->executePreparedAsync(this, asyncContainer, sql, {PlayerName});
            

            return;
        }
        else
        {
            // we are bidding on our own auction but our proxy is the same
            //dont bid ourselfes unnecessarily up
            gChatMessageLib->sendBidAuctionResponse(asynContainer->mClient,0,asynContainer->AuctionID);
            return;
        }
    }


    //are we bidding enough to be the high bidder????
    if (asynContainer->MyProxy > asynContainer->AuctionTemp->HighProxy) {
        //we will be the new high bidder

        // Inform the client
        //gChatMessageLib->sendBidAuctionResponse(asynContainer->mClient,0, asynContainer->AuctionTemp->ItemID);

        //now send the Mail to the outbid bidder
        //unless of course this is the first bid
        if (asynContainer->AuctionTemp->BidderID != 0)
        {
            atMacroString text;
            text.addMBstf("auction","bidder_outbid");
            text.addTOname(asynContainer->AuctionTemp->Name);
            text.addTextModule();
            _sendMail(asynContainer->AuctionTemp->BidderID, "@auction:subject_auction_outbid", text);
        }

        //determine the new high Bid Proxy and bidder
        TheBid = asynContainer->AuctionTemp->HighProxy+1;

        //make sure the Bid resembles the items price should this be the first bid
        if(TheBid < asynContainer->AuctionTemp->Price) {
            TheBid = asynContainer->AuctionTemp->Price;
        }

        TheProxy = asynContainer->MyProxy;

    }
    else
    {
        //nope we didnt bid high enough :(
        //gChatMessageLib->sendBidAuctionResponse(asynContainer->mClient,0, asynContainer->AuctionTemp->ItemID);

        TheBid = asynContainer->MyProxy+1;
        if (TheBid > asynContainer->AuctionTemp->HighProxy)
            TheBid = asynContainer->AuctionTemp->HighProxy;

        TheProxy = asynContainer->AuctionTemp->HighProxy;
        int8 BidderName[40];
        strcpy(BidderName,asynContainer->AuctionTemp->bidder_name);

        // what do we do if this is our first bid and we are NOT the high bidder?
        // sf_BidAuction only updates the bid of the high bidder

        sql = std::string("SELECT ") + mDatabase->galaxy() + ".sf_BidUpdate(" + std::to_string(asynContainer->AuctionTemp->ItemID) + ", "
            + std::to_string(asynContainer->MyBid) + ", " + std::to_string(asynContainer->MyProxy) + ", ?)";
        TradeManagerAsyncContainer* asyncContainer;
        asyncContainer = new TradeManagerAsyncContainer(TRMQuery_ACKRetrieval, asynContainer->mClient);
        mDatabase->executePreparedAsync(this, asyncContainer, sql, {PlayerName});
        

    }

    sql = std::string("SELECT ") + mDatabase->galaxy() + ".sf_BidAuction(" + std::to_string(asynContainer->AuctionTemp->ItemID) + ", "
        + std::to_string(TheBid) + ", " + std::to_string(TheProxy) + ", ?)";
    TradeManagerAsyncContainer* asyncContainer;
    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_ACKRetrieval,asynContainer->mClient);

    asyncContainer->AuctionID = asynContainer->AuctionTemp->ItemID;
    mDatabase->executePreparedAsync(this, asyncContainer, sql, {PlayerName});
    
}

//=======================================================================================================================
// A zone has sold something.
void TradeManagerChatHandler::ProcessTradeDone(Message* message,DispatchClient* client)
{
    _writeDueMails(message->getUint64());
}

//=======================================================================================================================
// The mails about what the trading functions have done, all of them or the ones about this
// line of trade_log. trade_mails has who gets one. It leaves there as the mail is written,
// so it does no harm to ask twice, or to begin again after an error.
void TradeManagerChatHandler::_writeDueMails(uint64 logId)
{
    const std::string	galaxy	= mDatabase->galaxy();
    const std::string	which	= logId ? " WHERE due.log_id = " + std::to_string(logId) : "";

    mDatabase->executePreparedAsync("SELECT l.id, l.action, l.name, l.price, l.place_id, l.owner_id, owner.firstname, buyer.firstname, due.receiver_id, l.fee, v.name, IF(v.id IS NULL, '', " + galaxy + ".sf_VendorText(v.id)) FROM "
        + galaxy + ".trade_mails due INNER JOIN " + galaxy + ".trade_log l ON (l.id = due.log_id) INNER JOIN " + galaxy + ".characters receiver ON (receiver.id = due.receiver_id) LEFT JOIN "
        + galaxy + ".characters owner ON (owner.id = l.owner_id) LEFT JOIN " + galaxy + ".characters buyer ON (buyer.id = l.payer_id) LEFT JOIN "
        + galaxy + ".vendors v ON (v.id = l.place_id AND l.place_kind = 1)"
        + which + " ORDER BY due.log_id LIMIT 200", {}, [this] (DatabaseResult* result)
    {
        while(result && result->getResultSet() && result->getResultSet()->next())
        {
            std::unique_ptr<sql::ResultSet>& row = result->getResultSet();

            TradeLine line;
            line.id			= row->getUInt64(1);
            line.action		= row->getString(2);
            line.name		= row->getString(3);
            line.price		= row->getUInt(4);
            line.place		= row->getUInt64(5);
            line.ownerId	= row->getUInt64(6);
            line.owner		= row->getString(7);
            line.buyer		= row->getString(8);
            line.fee		= row->getUInt(10);
            line.vendor		= row->getString(11);
            line.where		= row->getString(12);
            if(line.where.empty())
            {
                const Bazaar* bazaar = getBazaarInfo(line.place);
                line.where = bazaar ? bazaar->string : "";
            }

            _writeMail(line, row->getUInt64(9));
        }
    });
}

//=======================================================================================================================
void TradeManagerChatHandler::_writeMail(const TradeLine& line, uint64 receiver)
{
    const bool toOwner = receiver == line.ownerId;

    if(line.action == "buy")
    {
        _writeSaleMail(line, receiver);

        // shows the seller his credits, wherever he is
        if(toOwner)
        {
            bankChanged(receiver);
        }
        return;
    }

    if(line.action.compare(0, 7, "vendor_") == 0)
    {
        _writeVendorMail(line, receiver);
        return;
    }

    atMacroString text;
    text.addTOname(line.name);
    if(!toOwner)
    {
        // Reconstructed: when the time is over the bidder gets the same mail, from the bazaar.
        // No auction is awarded yet, and there is no text of its own for that.
        text.addMBstf("auction","buyer_canceled");
        text.addTT(line.action == "withdraw" ? line.owner.c_str() : "auctioner");
        text.addTextModule();
        _sendMail(receiver, "@auction:subject_auction_cancelled", text, line.id);
    }
    else if(line.action == "expired")
    {
        text.addMBstf("auction","item_expired");
        text.addTextModule();
        _sendMail(receiver, "@auction:subject_auction_item_expired", text, line.id);
    }
    else	// taken back, or its time is over: it waits for him
    {
        text.addMBstf("auction","seller_fail");
        text.addTextModule();
        _sendMail(receiver, "@auction:subject_auction_unsuccessful", text, line.id);
    }
}

//=======================================================================================================================
// Its text comes from the client's own files, with what the attachment fills in; words of
// our own come before it.
void TradeManagerChatHandler::_sendMail(uint64 receiver, const char* subject, atMacroString& text, uint64 tradeLine, const std::string& words)
{
    Mail* mail = new Mail();
    mail->setSender(BString("auctioner"));
    mail->setSubject(BString(subject));
    mail->setText(BString::fromUtf8(words));
    mail->setStatus(MailStatus_New);
    mail->setTime(static_cast<uint32>(time(NULL)));
    mail->setAttachments(text.assemble());
    mail->setTradeLine(tradeLine);

    gChatManager->sendSystemMailMessage(mail,receiver);
}

//=======================================================================================================================
// planet.region.name.id#x,z, the text of a bazaar terminal or a vendor
static TradePlace placeOf(const std::string& where)
{
    TradePlace		place;
    const size_t	dot		= where.find('.');
    const size_t	hash	= where.rfind('#');

    place.planet	= where.substr(0, dot);
    place.region	= dot == std::string::npos ? "" : where.substr(dot + 1, where.find('.', dot + 1) - dot - 1);
    place.x			= 0;
    place.z			= 0;
    if(hash != std::string::npos)
    {
        sscanf(where.c_str() + hash, "#%d,%d", &place.x, &place.z);
    }
    return place;
}

//=======================================================================================================================
// About a vendor itself, not about what was sold there. The client has a text for some of
// it; the others are our own.
void TradeManagerChatHandler::_writeVendorMail(const TradeLine& line, uint64 receiver)
{
    const bool			toOwner	= receiver == line.ownerId;
    const TradePlace	place	= placeOf(line.where);
    BString				planet	= place.planet.c_str();
    planet.toUpperFirst();
    const std::string	bazaar	= "the bazaar in " + common::ReadableReference(place.region) + ", " + planet.getAnsi() + " (" + std::to_string(place.x) + ", " + std::to_string(place.z) + ")";

    atMacroString	text;
    std::string		words;
    if(toOwner && line.action == "vendor_warning")
    {
        text.addMBstf("auction","vendor_status_endangered");
        text.addTOname(line.name);
        text.addTextModule();
        words = "Your vendor \"" + line.name + "\" has had nothing for sale for a while. If that stays so it will be removed in " + std::to_string(line.price)
            + " days, together with everything that is still in its stockroom.\n\n";
    }
    else if(toOwner && line.action == "vendor_deleted")
    {
        text.addMBstf("auction","vendor_status_deleted");
        text.addTextModule();
        words = "Your vendor \"" + line.name + "\" is gone, and what was in its stockroom with it.\n\n";
    }
    else if(line.action == "vendor_back")
    {
        text.addMBstf("auction","vendor_status_normal");
        text.addTOname(line.name);
        text.addTextModule();
    }
    else if(!toOwner)
    {
        words = "The vendor \"" + line.name + "\" is gone. What you bought there and had not fetched yet waits for you for 30 days at " + bazaar + ".";
    }
    else if(line.action == "vendor_evicted")
    {
        words = "Your vendor \"" + line.name + "\" was removed from the house it stood in.";
        if(line.price)
        {
            words += " What lay there waits for you for 30 days at " + bazaar + ": " + std::to_string(line.price) + (line.price == 1 ? " thing." : " things.");
        }
    }
    if(toOwner && line.fee)
    {
        words += (words.empty() ? "" : " ") + std::string("The ") + std::to_string(line.fee) + " credits left for its maintenance are in your bank.";
        bankChanged(receiver);
    }

    _sendMail(receiver, "@auction:vendor_status_subject", text, line.id, words);
}

//=======================================================================================================================
void TradeManagerChatHandler::_writeSaleMail(const TradeLine& line, uint64 receiver)
{
    const bool			atVendor	= !line.vendor.empty();
    const TradePlace	place		= placeOf(line.where);
    BString				planet		= place.planet.c_str();

    BString planetName = planet;
    planetName.toUpperFirst();

    const bool		toSeller = receiver == line.ownerId;
    atMacroString	text;
    text.addMBstf("auction",!toSeller ? "buyer_success" : atVendor ? "seller_success_vendor" : "seller_success");
    text.addTUname(line.vendor);
    text.addTOname(line.name);
    text.addTT(toSeller ? line.buyer.c_str() : line.owner.c_str());
    text.addDI(line.price);
    text.addTextModule();
    text.addMBstf("auction",toSeller ? "seller_success_location" : "buyer_success_location");
    text.addTTname(place.region);
    text.addTOname(planetName.getAnsi());
    text.addTextModule();
    if(!toSeller)
    {
        text.setPlanetString(planet);
        // A waypoint's name is plain text. It says where to go: "Mos Eisley Bazaar" (reconstructed),
        // or the vendor's name.
        const std::string city = common::ReadableReference(place.region);
        text.setWP(static_cast<float>(place.x), static_cast<float>(place.z), 0, BString::fromUtf8(atVendor ? line.vendor : city.empty() ? "Bazaar" : city + " Bazaar"));
        text.addWaypoint();
    }
    _sendMail(receiver, atVendor ? (toSeller ? "@auction:subject_vendor_seller" : "@auction:subject_vendor_buyer")
        : toSeller ? "@auction:subject_instant_seller" : "@auction:subject_auction_buyer", text, line.id);
}

//=======================================================================================================================
// Fetching is for his zone to do: it knows where he stands and whether he has room.
void TradeManagerChatHandler::processRetrieveAuctionItemMessage(Message* message,DispatchClient* client)
{
    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    // Only for a player logged in (this returned for every one of them).
    if(accIt == mChatManager->getPlayerAccountMap().end()) {
		return;
    }

    Player*	player	= (*accIt).second;
    uint64	listing	= message->getUint64();
    uint64	place	= message->getUint64();

    // The client names the terminal the thing lies at, which can be another one in the
    // same town. Where he is, is the one he has opened.
    if(getBazaarInfo(place))
    {
        Bazaar* opened = player->getBazaar();
        place = opened ? opened->id : 0;
    }

    gChatMessageLib->sendTradeFetch(player, listing, place);
}

//=======================================================================================================================
void TradeManagerChatHandler::processBidAuctionMessage(Message* message,DispatchClient* client)
{
    TradeManagerAsyncContainer* asyncContainer;

    Player* player;
    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    if(accIt != mChatManager->getPlayerAccountMap().end())
        player = (*accIt).second;
    else
    {
		return;
    }

    //ID of the Auction that gets retrieved
    uint64	ItemID	= message->getUint64();
    uint32	MyBid	= message->getUint32();
    uint32	MyProxy	= message->getUint32();

    // 1 We have to Query the auction to find out If its an auction or an instant sale
    //

    int8 sql[490];
    //auction_bidhistory fields will be NULL when we have no bids

    sprintf(sql,"SELECT ca.auction_id, ca.owner_id, ca.type, ca.category, ca.price, ca.itemtype, ca.name, ca.bazaar_id, ca.bidder_name, c.firstname FROM %s.characters AS c INNER JOIN %s.commerce_auction AS ca ON (ca.owner_id = c.id) where ca.auction_id = %" PRIu64 "",mDatabase->galaxy(),mDatabase->galaxy(),ItemID);

    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_BidAuction,client);
    asyncContainer->MyBid = MyBid;
    asyncContainer->MyProxy = MyProxy;
    asyncContainer->AuctionID = ItemID;
    asyncContainer->BuyerID = player->getCharId();

    asyncContainer->BazaarID = player->getOpenPlace();

    mDatabase->executeSqlAsync(this,asyncContainer,sql);
    
    // client checks if we have enough money
    // cheaters (bot modified client )will be flagged in the zoneserver
}

//=======================================================================================================================
void TradeManagerChatHandler::processCancelLiveAuctionMessage(Message* message,DispatchClient* client)
{
    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    // Only for a player logged in (this returned for every one of them).
    if(accIt == mChatManager->getPlayerAccountMap().end()) {
		return;
    }

    const uint64	listing	= message->getUint64();
    const uint64	ownerId	= (*accIt).second->getCharId();

    callTrade(mDatabase, "sf_TradeWithdraw", "withdraw", listing, ownerId, {std::to_string(listing), std::to_string(ownerId)}, [this, listing, ownerId] (int64_t outcome)
    {
        uint32 answer = 0;
        switch(outcome > 0 ? 0 : outcome)
        {
            case  0:	break;
            case -2:	answer = 15;	break;	// That auction has already been completed.
            case -3:	answer = 8;		break;	// You must be the owner of an item to cancel the sale.
            default:	answer = 2;		break;	// You can't cancel that item because it is invalid.
        }

        // he may have logged out
        Player* player = gChatManager->getPlayerbyId(ownerId);
        if(player && player->getClient())
        {
            gChatMessageLib->sendCanceLiveAuctionResponseMessage(player->getClient(), answer, listing);
        }

        if(answer)
        {
            LOG(INFO) << "Bazaar: " << ownerId << " can't take back " << listing << " (" << outcome << ")";
            return;
        }

        _writeDueMails(outcome);
    });
}

//=======================================================================================================================
void TradeManagerChatHandler::processGetAuctionDetails(Message* message,DispatchClient* client)
{
    TradeManagerAsyncContainer* asyncContainer;

    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    // Only for a player logged in (this returned for every one of them).
    if(accIt == mChatManager->getPlayerAccountMap().end()) {
		return;
    }

    //the ID of the Auction we want to learn more about
    uint64 AuctionID = message->getUint64();

    //we'll need our item description, the iff data and the rest will be done by the items object
    asyncContainer = new TradeManagerAsyncContainer(TRMQuery_GetDetails,client);
    asyncContainer->AuctionID = AuctionID;

    mDatabase->executeProcedureAsync(this, asyncContainer, "CALL %s.sp_BazaarAuctionDetailsGet(%" PRIu64 ");", mDatabase->galaxy(),  AuctionID);
    
}

//=======================================================================================================================
// The part of a search's condition for kind of thing, price and words. Each ? in it is
// bound to one more of params.
std::string TradeManagerChatHandler::_filters(const AuctionSearch& search, BString& words, DatabaseParams& params)
{
    std::string where;

    // with its last byte 0 it is a whole group
    if(search.category & 0xFF)
    {
        where += " AND a.category = " + std::to_string(search.category);
    }
    else if(search.category)
    {
        where += " AND a.category >> 8 = " + std::to_string(search.category >> 8);
    }

    if(search.lowestPrice)
    {
        where += " AND a.price >= " + std::to_string(search.lowestPrice);
    }
    if(search.highestPrice)
    {
        where += " AND a.price <= " + std::to_string(search.highestPrice);
    }

    if(words.getLength())
    {
        // Most names are references into the client's texts: of these only the key is known.
        where += " AND LOCATE(?, a.name) > 0";
        params.push_back(words.getUtf8());
    }

    return where;
}

//=======================================================================================================================
// A player looks at the lists of a vendor. Whose vendor it is decides what he sees, not
// what the client says: the owner what he has for sale and in the stockroom, at this
// vendor or at all of his in the city, on the planet or in the galaxy; everybody else
// what is for sale at this one, and what he has bought there and not fetched yet.
void TradeManagerChatHandler::_searchVendor(uint64 playerId, const AuctionSearch& search, BString words)
{
    mDatabase->executePreparedAsync(std::string("SELECT owner_id, planet_id, region_id FROM ") + mDatabase->galaxy() + ".vendors WHERE id = ? AND state = 2",
        {std::to_string(search.place)}, [this, playerId, search, words] (DatabaseResult* result) mutable
    {
        if(!result || !result->getResultSet() || !result->getResultSet()->next())
        {
            _sendSearchResult(playerId, search, nullptr);
            return;
        }

        const bool			his		= result->getResultSet()->getUInt64(1) == playerId;
        const std::string	planet	= std::to_string(result->getResultSet()->getUInt(2));
        const std::string	region	= std::to_string(result->getResultSet()->getUInt(3));
        const std::string	mine	= " AND a.owner_id = " + std::to_string(playerId);
        const std::string	here	= " AND a.bazaar_id = " + std::to_string(search.place);
        std::string			where;

        switch(search.kind)
        {
        case TRMVendor_ForSale:			where = "a.type = 1" + (his ? mine : here); break;
        case TRMVendor_Stockroom:		where = his ? "a.type = 2 AND v.owner_id = a.owner_id" + mine : ""; break;
        case TRMVendor_AvailableItems:	where = "a.type = 2" + mine + here; break;
        default:						break;	// offers (6, 9): not there yet
        }
        if(where.empty())
        {
            _sendSearchResult(playerId, search, nullptr);
            return;
        }

        switch(his ? search.region : static_cast<uint32>(TRMVendor))
        {
        case TRMGalaxy:	break;
        case TRMPlanet:	where += " AND a.planet_id = " + planet; break;
        case TRMRegion:	where += " AND a.planet_id = " + planet + " AND a.region_id = " + region; break;
        default:		where += here; break;
        }

        DatabaseParams params;
        where += _filters(search, words, params);

        // the text of the place only for the rows that are shown
        const std::string galaxy = mDatabase->galaxy();
        mDatabase->executePreparedAsync("SELECT t.auction_id, t.owner_id, t.type, t.start, t.premium, t.category, t.price, t.name, '', t.firstname, " + galaxy + ".sf_VendorText(t.bazaar_id), 0, 0"
            " FROM (SELECT a.auction_id, a.owner_id, a.type, a.start, a.premium, a.category, a.price, a.name, a.bazaar_id, a.listed_at, owner.firstname FROM " + galaxy + ".commerce_auction a INNER JOIN "
            + galaxy + ".characters owner ON (owner.id = a.owner_id) INNER JOIN " + galaxy + ".vendors v ON (v.id = a.bazaar_id) WHERE a.place_kind = 1 AND " + where
            + " AND a.start > " + std::to_string(getGlobalTickCount() / 1000) + " ORDER BY a.listed_at, a.auction_id LIMIT " + std::to_string(search.first) + ", "
            + std::to_string(AuctionSearch::kPage + 1) + ") t ORDER BY t.listed_at, t.auction_id", params, [this, playerId, search] (DatabaseResult* result)
        {
            _sendSearchResult(playerId, search, result);
        });
    });
}

//=======================================================================================================================
// A player looks for something at a terminal. What only vendors have (searches 6 to 9) is an
// empty list there.
void TradeManagerChatHandler::processHandleopAuctionQueryHeadersMessage(Message* message,DispatchClient* client)
{
    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    if(accIt == mChatManager->getPlayerAccountMap().end())
    {
        return;
    }

    Player*			player	= (*accIt).second;
    const uint64	playerId	= player->getCharId();

    AuctionSearch search;
    search.region		= message->getUint32();
    search.request		= message->getUint32();
    search.kind			= message->getUint32();
    search.category		= message->getUint32();
    message->getUint32();		// always 0
    BString words;
    words.setType(BSTRType_Unicode16);
    message->getStringUnicode16(words);
    message->getUint32();		// always 0
    search.lowestPrice	= message->getUint32();
    search.highestPrice	= message->getUint32();
    message->getUint8();		// entrance fees: only vendors have them
    search.place		= message->getUint64();
    message->getUint8();		// 1: the window of the vendor's owner
    search.first		= message->getUint16();

    Bazaar* bazaar = getBazaarInfo(search.place);
    if(!bazaar && search.place)
    {
        _searchVendor(playerId, search, words);
        return;
    }

    // for sale (0 auction, 1 sale), or waiting for its owner (2)
    std::string where;
    switch(search.kind)
    {
    case TRMVendor_AllAuctions:		where = "a.type IN (0, 1)"; break;
    case TRMVendor_MySales:			where = "a.type IN (0, 1) AND a.owner_id = " + std::to_string(playerId); break;
    case TRMVendor_MyBids:			where = "a.type IN (0, 1) AND mine.auction_id IS NOT NULL"; break;
    case TRMVendor_AvailableItems:	where = "a.type = 2 AND a.owner_id = " + std::to_string(playerId); break;
    default:
        _sendSearchResult(playerId, search, nullptr);
        return;
    }

    switch(search.region)
    {
    case TRMGalaxy:	break;
    case TRMPlanet:	where += " AND a.planet_id = " + std::to_string(bazaar ? bazaar->planetid : player->getPlanetId()); break;
    case TRMRegion:	where += " AND a.region_id = " + std::to_string(bazaar ? bazaar->regionid : 0); break;
    default:		where += " AND a.bazaar_id = " + std::to_string(search.place); break;
    }

    DatabaseParams params = {player->getName().getUtf8()};
    where += _filters(search, words, params);

    // In the order they were listed: what is new comes at the end and doesn't move the pages.
    // One row more than a page tells whether there is another one.
    const std::string galaxy = mDatabase->galaxy();
    mDatabase->executePreparedAsync("SELECT a.auction_id, a.owner_id, a.type, a.start, a.premium, a.category, a.price, a.name, a.bidder_name, owner.firstname, "
        "place.bazaar_string, mine.proxy_bid, mine.max_bid FROM " + galaxy + ".commerce_auction a INNER JOIN " + galaxy + ".characters owner ON (owner.id = a.owner_id) INNER JOIN "
        + galaxy + ".commerce_bazaar place ON (place.bazaar_id = a.bazaar_id) LEFT JOIN " + galaxy + ".commerce_bidhistory mine ON (mine.auction_id = a.auction_id AND mine.bidder_name = ?)"
        " WHERE a.place_kind = 0 AND " + where + " AND a.start > " + std::to_string(getGlobalTickCount() / 1000)
        + " ORDER BY a.listed_at, a.auction_id LIMIT " + std::to_string(search.first) + ", " + std::to_string(AuctionSearch::kPage + 1), params,
        [this, playerId, search] (DatabaseResult* result)
    {
        _sendSearchResult(playerId, search, result);
    });
}

//=======================================================================================================================
// The texts come first, each of them once; the rows name them by their number.
void TradeManagerChatHandler::_sendSearchResult(uint64 playerId, const AuctionSearch& search, DatabaseResult* result)
{
    // he may have logged out
    Player* player = gChatManager->getPlayerbyId(playerId);
    if(!player || !player->getClient())
    {
        return;
    }

    struct Row
    {
        uint64	id, owner;
        int64	secondsLeft;
        uint32	type, premium, category, price, highBid, myProxy, myBid;
        uint32	name, place, seller, bidder;
    };

    std::vector<Row>				rows;
    std::vector<std::string>		texts(1), names;	// text 0, empty: nobody has bid
    std::map<std::string, uint32>	textNumbers, bidderNumbers, nameNumbers;
    bool							more	= false;
    const int64						now		= getGlobalTickCount() / 1000;

    // times: how often a new one is put into the list
    auto numberOf = [] (std::vector<std::string>& list, std::map<std::string, uint32>& numbers, const std::string& text, int times)
    {
        std::map<std::string, uint32>::iterator it = numbers.find(text);
        if(it == numbers.end())
        {
            list.insert(list.end(), times, text);
            it = numbers.insert(std::make_pair(text, static_cast<uint32>(list.size() - 1))).first;
        }
        return (*it).second;
    };

    while(result && result->getResultSet() && result->getResultSet()->next())
    {
        if(rows.size() == AuctionSearch::kPage)
        {
            more = true;
            break;
        }

        std::unique_ptr<sql::ResultSet>& line = result->getResultSet();
        const std::string bidder = line->getString(9);

        Row row;
        row.id			= line->getUInt64(1);
        row.owner		= line->getUInt64(2);
        row.type		= line->getUInt(3);
        row.secondsLeft	= std::max<int64>(line->getInt64(4) - now, 0);
        row.premium		= line->getUInt(5);
        row.category	= line->getUInt(6);
        row.price		= line->getUInt(7);
        row.highBid		= bidder.empty() ? 0 : row.price;
        row.myProxy		= line->getUInt(12);
        row.myBid		= line->getUInt(13);
        row.name		= numberOf(names, nameNumbers, line->getString(8), 1);
        row.place		= numberOf(texts, textNumbers, line->getString(11), 1);
        row.seller		= numberOf(texts, textNumbers, line->getString(10), 1);
        // Twice: some clients count this one number from 1, as this server did.
        row.bidder		= bidder.empty() ? 0 : numberOf(texts, bidderNumbers, bidder, 2);
        rows.push_back(row);
    }

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAuctionQueryHeadersResponseMessage);
    gMessageFactory->addUint32(search.request);
    gMessageFactory->addUint32(search.kind);

    gMessageFactory->addUint32(static_cast<uint32>(texts.size()));
    for(const std::string& text : texts)
    {
        gMessageFactory->addString(BString(text.c_str()));
    }

    gMessageFactory->addUint32(static_cast<uint32>(names.size()));
    for(const std::string& name : names)
    {
        gMessageFactory->addString(BString::fromUtf8(name));
    }

    gMessageFactory->addUint32(static_cast<uint32>(rows.size()));
    for(const Row& row : rows)
    {
        // The client offers to take back what runs, and to fetch what doesn't.
        const uint32 flags = (row.type == TRMVendor_Ended ? 0 : 0x800) | (row.premium == 1 ? 0x400 : 0);

        gMessageFactory->addUint64(row.id);
        gMessageFactory->addUint8(static_cast<uint8>(row.name));
        gMessageFactory->addUint32(row.price);
        gMessageFactory->addUint32(static_cast<uint32>(row.secondsLeft));
        gMessageFactory->addUint8(static_cast<uint8>(row.type));
        gMessageFactory->addUint16(static_cast<uint16>(row.place));
        gMessageFactory->addUint64(row.owner);
        gMessageFactory->addUint16(static_cast<uint16>(row.seller));
        gMessageFactory->addUint32(row.category);
        gMessageFactory->addUint16(static_cast<uint16>(row.bidder));
        gMessageFactory->addUint32(row.highBid);
        gMessageFactory->addUint32(row.myProxy);
        gMessageFactory->addUint32(row.myBid);
        gMessageFactory->addUint32(row.category);	// shown as its type
        gMessageFactory->addUint32(flags);
        gMessageFactory->addUint32(0);				// entrance fee
    }

    gMessageFactory->addUint16(search.first);
    gMessageFactory->addUint8(more ? 1 : 0);

    Message* newMessage = gMessageFactory->EndMessage();
    player->getClient()->SendChannelA(newMessage, player->getClient()->getAccountId(), CR_Client, 6);
}

//=======================================================================================================================
void TradeManagerChatHandler::ProcessRequestTypeList(Message* message,DispatchClient* client)
{
    /*
    TradeManagerAsyncContainer* asyncContainer;

    Player* player;

    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    if(accIt != mChatManager->getPlayerAccountMap().end())
        player = (*accIt).second;
    else
    {
        return;
    }

            BString servername;

            uint32 theCounter = 0;

            TypeListItem TypeListTemp;


            servername = "Wookiee.";//.4502";
            char buffer[12];
            itoa(Commodities->CommoditiesTypeCount,buffer,10);
            servername << buffer;

            gMessageFactory->StartMessage();
            gMessageFactory->addUint32(opCommoditiesTypeListResponse);
            gMessageFactory->addString(servername);//
            gMessageFactory->addUint32(Commodities->GetCount());

            CommoditiesTypeList::iterator it = Commodities->mCommoditiesTypeList.begin();

            while(it != Commodities->mCommoditiesTypeList.end())
            {
                gMessageFactory->addUint32((*it)->GetMask());
                gMessageFactory->addUint32((*it)->GetCount());

                CommoditiesItemList::iterator itItem = (*it)->mCommoditiesItemList.begin();
                while(itItem != (*it)->mCommoditiesItemList.end())
                {
                    gMessageFactory->addUint32((*itItem)->GetCRC());
                    gMessageFactory->addString((*itItem)->GetDirectory());
                    gMessageFactory->addUint32((*itItem)->GetUnknown());
                    gMessageFactory->addString((*itItem)->GetName());
                    itItem++;
                }
                it++;
            }
            Message* newMessage = gMessageFactory->EndMessage();
            client->SendChannelA(newMessage, client->getAccountId(),  CR_Client, 6);

    */
}

//=======================================================================================================================
void TradeManagerChatHandler::processHandleIsVendorMessage(Message* message,DispatchClient* client)
{

    Player* player;

    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    if(accIt != mChatManager->getPlayerAccountMap().end())
        player = (*accIt).second;
    else
    {
        return;
    }

    const uint64 placeId = message->getUint64();

    if(Bazaar* bazaar = getBazaarInfo(placeId))
    {
        player->setBazaar(bazaar);
        gChatMessageLib->sendIsVendorOwnerResponseMessage(client, BString(bazaar->string), TRMBazaar, 0, placeId);
        return;
    }

    // A vendor, or nothing at all. One that isn't initialized yet has nothing to open, and
    // the client says so with the bazaar's number for it.
    const uint64 playerId = player->getCharId();
    mDatabase->executePreparedAsync(std::string("SELECT v.state, v.owner_id, ") + mDatabase->galaxy() + ".sf_VendorText(v.id) FROM "
        + mDatabase->galaxy() + ".vendors v WHERE v.id = ? AND v.state IN (1, 2)", {std::to_string(placeId)}, [this, playerId, placeId] (DatabaseResult* result)
    {
        Player* player = gChatManager->getPlayerbyId(playerId);
        if(!player || !player->getClient())
        {
            return;
        }

        if(!result || !result->getResultSet() || !result->getResultSet()->next())
        {
            player->setBazaar(nullptr);
            gChatMessageLib->sendIsVendorOwnerResponseMessage(player->getClient(), "", TRMBazaar, 1, placeId);	// This market is unavailable.
            return;
        }

        std::unique_ptr<sql::ResultSet>& vendor = result->getResultSet();
        const bool	open	= vendor->getInt(1) == 2;
        const bool	his		= vendor->getUInt64(2) == playerId;
        player->setVendor(open ? placeId : 0);
        gChatMessageLib->sendIsVendorOwnerResponseMessage(player->getClient(), BString(vendor->getString(3).c_str()),
            !open ? TRMBazaar : his ? TRMOwner : TRMNotOwner, 0, placeId);
    });
}

//=======================================================================================================================
////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//every second we update the Global tickcount to the db
////////////////////////////////////////////////////////////////////////////////////////////////////////////////

void TradeManagerChatHandler::handleGlobalTickPreserve()
{
    // What hasn't been read yet isn't written either: it would set the galaxy's clock back.
    if(!mClockRuns)
    {
        return;
    }

    TradeManagerAsyncContainer* asyncContainer = new TradeManagerAsyncContainer(TRMQuery_SaveGlobalTick, 0);

    mDatabase->executeProcedureAsync(this, asyncContainer, "CALL %s.sp_ServerGlobalTickUpdate (%u, '%" PRIu64 "');", mDatabase->galaxy(),  2, getGlobalTickCount());
    
}

//=======================================================================================================================

////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Will be called every 10 seconds to find all expired auctions
////////////////////////////////////////////////////////////////////////////////////////////////////////////////
void TradeManagerChatHandler::handleCheckAuctions()
{
    // Not before the clock runs, and one at a time: the database may be slow.
    if(!mClockRuns || mExpiring)
    {
        return;
    }
    mExpiring = true;

    // An error (somebody traded with the same things) is made up for by the next call.
    mDatabase->executePreparedAsync(std::string("CALL ") + mDatabase->galaxy() + ".sp_TradeExpire()", {}, [this] (DatabaseResult* result)
    {
        mExpiring = false;
        _writeDueMails();
    }, true);
}

//=======================================================================================================================
// Every minute: the vendors' hours are charged, and empty ones warned of or removed. Each
// vendor is a step of its own, so that nobody waits long who is trading at one, and one
// follows the other: all of them pay into the same account. What goes wrong is made up
// for a minute later: the database knows until when it has charged.
void TradeManagerChatHandler::handleCheckVendors()
{
    if(!mClockRuns || mCheckingVendors)
    {
        return;
    }
    mCheckingVendors = true;

    mDatabase->executePreparedAsync(std::string("CALL ") + mDatabase->galaxy() + ".sp_VendorsDue()", {}, [this] (DatabaseResult* result)
    {
        while(result && result->getResultSet() && result->getResultSet()->next())
        {
            mVendorsDue.push_back(result->getResultSet()->getUInt64(1));
        }
        _nextVendor();
    }, true);
}

void TradeManagerChatHandler::_nextVendor()
{
    if(mVendorsDue.empty())
    {
        mCheckingVendors = false;
        _writeDueMails();
        return;
    }

    const std::string vendorId = std::to_string(mVendorsDue.front());
    mVendorsDue.pop_front();

    // also when it failed (logged by the database)
    mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_VendorTick(?)", {vendorId}, [this] (DatabaseResult* result)
    {
        _nextVendor();
    });
}

//=======================================================================================================================
////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//every second the server tick is advanced by one
////////////////////////////////////////////////////////////////////////////////////////////////////////////////

void TradeManagerChatHandler::handleGlobalTickUpdate()
{
    mGlobalTickCount += 1000; // in our case a 1 second time interval is sufficient
}

//=======================================================================================================================
void TradeManagerChatHandler::handleTimer(uint32 id, void* container)
{
    boost::mutex::scoped_lock lock(mTimerMutex);
    mTimerEventQueue.push(id);
}

//=======================================================================================================================
void TradeManagerChatHandler::processTimerEvents()
{
    uint64	startTime = Anh_Utils::Clock::getSingleton()->getLocalTime();
    uint64	processTime = 0;
    while(mTimerEventQueue.size() && processTime < mTimerQueueProcessTimeLimit)
    {
        boost::mutex::scoped_lock lock(mTimerMutex);
        uint32 id = mTimerEventQueue.front();
        mTimerEventQueue.pop();
        lock.unlock();

        switch(id)
        {
        case CMTimer_GlobalTick:
            handleGlobalTickUpdate();
            break;
        case CMTimer_TickPreserve:
            handleGlobalTickPreserve();
            break;
        case CMTimer_CheckAuctions:
            handleCheckAuctions();
            break;
        case CMTimer_CheckVendors:
            handleCheckVendors();
            break;

        default:
            break;
        }

        processTime = Anh_Utils::Clock::getSingleton()->getLocalTime() - startTime;
    }
}


//=======================================================================================================================
void TradeManagerChatHandler::Process()
{
    processTimerEvents();
}



//=======================================================================================================================
// Somebody's bank credits were changed in the database: his zone, if he is online, reads
// them again.
void TradeManagerChatHandler::bankChanged(uint64 characterId)
{
    Player* player = gChatManager->getPlayerbyId(characterId);
    if(player && player->getClient())
    {
        gChatMessageLib->sendBankChanged(player);
    }
}

//=======================================================================================================================
void TradeManagerChatHandler::ProcessBankChanged(Message* message,DispatchClient* client)
{
    bankChanged(message->getUint64());
}

//=======================================================================================================================
void TradeManagerChatHandler::ProcessBankTip(Message* message,DispatchClient* client)
{
    Player* player;
    PlayerAccountMap::iterator accIt = mChatManager->getPlayerAccountMap().find(client->getAccountId());

    if(accIt != mChatManager->getPlayerAccountMap().end())
        player = (*accIt).second;
    else
    {
        return;
    }

    uint64	recipientID	= message->getUint64();
    /*uint64	playerID	= */
    message->getUint64();
    uint32	amount		= message->getUint32();

    BString	receiverName;
    message->getStringAnsi(receiverName);

    //send the respective EMails
    gChatMessageLib->sendBanktipMail(client, player, receiverName,recipientID, amount);

    //the credits are in the bank already: show it to the recipient if online
    bankChanged(recipientID);
    Player* recipient = gChatManager->getPlayerbyId(recipientID);

    if(recipient)
    {
        gChatMessageLib->sendSystemMessageProper(recipient,0,L"","base_player","prose_tip_pass_target","","","",amount,"","","",player->getCharId(),0,0,"","","");

    }
    receiverName.convert(BSTRType_Unicode16);

    gChatMessageLib->sendSystemMessageProper(player,0,L"","base_player","prose_tip_pass_self","","","",amount,"","",receiverName.getUnicode16().c_str(),0,0,0,"","","");

    //send the respective sys messages

}

