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

#ifndef ANH_CHATSERVER_TradeManager_H
#define ANH_CHATSERVER_TradeManager_H

#include "ChatManager.h"
#include "ChatMessageLib.h"
#include "TradeManagerHelp.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseCallback.h"

#include "Utils/TimerCallback.h"

#include <boost/thread/mutex.hpp>

#include <deque>
#include <queue>
#include <string>
#include <vector>

#include <memory>

#define	gTradeManagerChat	TradeManagerChatHandler::getSingletonPtr()

//======================================================================================================================

typedef std::queue<uint32> TimerEventQueue;

class atMacroString;
class ChatManager;
class CommoditiesClass;
class Database;
class Message;
class MessageDispatch;
class Player;
class Timer;

struct AuctionItem;
struct Bazaar;

//typedef std::map<uint32,Player*>		PlayerAccountMap;
typedef std::vector<Bazaar*>		BazaarList;
//typedef std::vector<Timer*>			TimerList;
typedef std::vector<std::shared_ptr<Timer> > TimerList;

// A search as AuctionQueryHeadersMessage asks for it
struct AuctionSearch
{
    static const uint32	kPage = 100;	// rows the client shows at a time

    uint32	region;			// TRMRegionType
    uint32	request;		// the client's number, comes back in the answer
    uint32	kind;			// TRMAuctionWindowType
    uint32	category;		// 0 all
    uint32	lowestPrice;	// 0 any, the highest too
    uint32	highestPrice;
    uint64	place;
    uint16	first;			// row
};

// A line of trade_log somebody gets a mail about
struct TradeLine
{
    uint64		id;
    std::string	action;
    std::string	name;
    uint32		price;
    uint64		place;
    uint64		ownerId;
    std::string	owner;
    std::string	buyer;
    uint32		fee;
    std::string	vendor;		// its name, if that is where it was
    std::string	where;		// planet.region.name.id#x,z
};

// such a text in its parts
struct TradePlace
{
    std::string	planet;
    std::string	region;
    int			x;
    int			z;
};

//======================================================================================================================

class TradeManagerChatHandler : public DatabaseCallback, public TimerCallback
{
public:

    static TradeManagerChatHandler*	getSingletonPtr() {
        return mSingleton;
    }
    static TradeManagerChatHandler*	Init(Database* database,MessageDispatch* dispatch, ChatManager* chatManager);

    ~TradeManagerChatHandler();

    TradeManagerChatHandler(Database* database,MessageDispatch* dispatch, ChatManager* chatManager);

    void				Shutdown();
    void				Process();
    // TimerCallback
    virtual void		handleTimer(uint32 id, void* container);

    virtual void		handleDatabaseJobComplete(void* ref,DatabaseResult* result);

    uint64				getGlobalTickCount() {
        return mGlobalTickCount;
    }

    // after any change of a player's bank credits in the database
    void				bankChanged(uint64 characterId);

    CommoditiesClass*	Commodities;

    uint32				TerminalRegionbyID(uint64 id);
    uint32				getBazaarRegion(uint64 ID);
    BString				getBazaarString(uint64 ID);
    Bazaar*				getBazaarInfo(uint64 ID);


private:

    void				processRetrieveAuctionItemMessage(Message* message,DispatchClient* client);
    void				processHandleIsVendorMessage(Message* message,DispatchClient* client);
    void				processHandleopAuctionQueryHeadersMessage(Message* message,DispatchClient* client);
    void				processGetAuctionDetails(Message* message,DispatchClient* client);
    void				processCancelLiveAuctionMessage(Message* message,DispatchClient* client);
    void				processBidAuctionMessage(Message* message,DispatchClient* client);
    void				ProcessTradeDone(Message* message,DispatchClient* client);
    void				_sendSearchResult(uint64 playerId, const AuctionSearch& search, DatabaseResult* result);
    void				_writeDueMails(uint64 logId = 0);
    void				_writeMail(const TradeLine& line, uint64 receiver);
    void				_writeSaleMail(const TradeLine& line, uint64 receiver);
    void				_writeVendorMail(const TradeLine& line, uint64 receiver);
    void				_sendMail(uint64 receiver, const char* subject, atMacroString& text, uint64 tradeLine = 0, const std::string& words = "");
    std::string			_filters(const AuctionSearch& search, BString& words, DatabaseParams& params);
    void				_searchVendor(uint64 playerId, const AuctionSearch& search, BString words);
    void				processAuctionBid(TradeManagerAsyncContainer* asynContainer, Player* player);
    void				ProcessRequestTypeList(Message* message,DispatchClient* client);

    void				ProcessBankTip(Message* message,DispatchClient* client);
    void				ProcessBankChanged(Message* message,DispatchClient* client);

    // process chat timers
    void				handleGlobalTickPreserve();
    void				processTimerEvents();
    void				handleGlobalTickUpdate();
    void				handleCheckAuctions();
    void				handleCheckVendors();
    void				_nextVendor();



    static TradeManagerChatHandler*	mSingleton;
    static bool					mInsFlag;

    BazaarList					mBazaars;
    AttributesList				mAtrributesList;

    Database*					mDatabase;
    MessageDispatch*			mMessageDispatch;
    TRMPermissionType			mPermissionTyp;
    bool						mBazaarsLoaded;
    uint32						mBazaarCount;

    ChatManager*				mChatManager;

    uint64      				mGlobalTickCount;	// milliseconds the galaxy has run
    bool						mClockRuns;			// it is read from the database
    bool						mExpiring;			// sp_TradeExpire hasn't answered yet
    bool						mCheckingVendors;	// the vendors' minute isn't through yet
    std::deque<uint64>			mVendorsDue;		// those of it that are still to come
    TimerList					mTimers;
    TimerEventQueue				mTimerEventQueue;
    boost::mutex                mTimerMutex;
    uint64						mTimerQueueProcessTimeLimit;
    uint32						mBazaarMaxBid;
};

#endif

