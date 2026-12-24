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

#ifndef ANH_ZONESERVER_TRADEMANAGERHELP_H
#define ANH_ZONESERVER_TRADEMANAGERHELP_H

#include <map>
#include <vector>

#include "Utils/typedefs.h"
#include "Utils/bstring.h"
//#include "ZoneServer/TradeManager.h"

class DispatchClient;

//======================================================================================================================

enum TRMTimer
{
    CMTimer_GlobalTick		=	0,
    CMTimer_TickPreserve	=	1,
    CMTimer_CheckAuctions	=	2,
    CMTimer_CheckVendors	=	3
};

//======================================================================================================================

struct ItemDescriptionAttributes
{
    int8			name[64];
    int8			value[128];
};

//======================================================================================================================

struct ResItemDescriptionAttributes
{
    uint64			id;
    uint32			amount;
    int8			name[32];
    int8			er[32];
    int8			cr[32];
    int8			cd[32];
    int8			dr[32];
    int8			fl[32];
    int8			hr[32];
    int8			ma[32];
    int8			oq[32];
    int8			sr[32];
    int8			ut[32];
    int8			pe[32];

};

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


//======================================================================================================================
//
//thats were the raw Auction db data goes
//

struct TypeListItem
{   uint32			crc;
    uint32			mask;
    int8			directory[40];
    int8			name[60];
};

//======================================================================================================================

enum TRMRegionType
{
    TRMGalaxy        	=	0,
    TRMPlanet	        =   1,
    TRMRegion           =   2,
    TRMVendor			=	3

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


enum TRMQueryType
{
    TRMQuery_NULL						=	0,
    TRMQuery_LoadBazaar					=	1,
    TRMQuery_GetDetails					=	4,
    TRMQuery_BidAuction					= 8,
    TRMQuery_ACKRetrieval				= 9,
    TRMQuery_MoneyTransaction			= 10,
    TRMQuery_BazaarMoneyTransaction		= 11,
    TRMQuery_ItemTableFrogQuery			= 13,
    TRMQuery_CheckListingsBazaar		= 14,

    TRMQuery_LoadGlobalTick =	15,
    TRMQuery_SaveGlobalTick =	16,
    TRMQuery_GetAttributeDetails		= 19,
    TRMQuery_ProcessBidAuction			= 20,
    TRMQuery_GetResAttributeDetails		= 22
};

struct AuctionItem
{
    uint64			ItemID;
    uint64			OwnerID;
    uint64			BazaarID;
    uint32          AuctionTyp;
    uint32			Category;
    uint32			ItemTyp;
    uint32			Price;
    int8			Name[128];
    uint64			BidderID;

    int8			bidder_name[32];
    uint32			HighProxy;
    uint32			HighBid;
    int8			Owner[32];

};

struct DescriptionItem
{
    uint64			ItemID;
    int8			Description[1024];
    int8			tang[128];
    int8			details[1024];
};


class TradeManagerAsyncContainer
{
public:

    TradeManagerAsyncContainer(TRMQueryType qt,DispatchClient* client) {
        mQueryType = qt;
        mClient = client;
    }
    ~TradeManagerAsyncContainer() {}


    uint64				BuyerID;
    DescriptionItem*	mItemDescription;
    AuctionItem*		AuctionTemp;

    TRMQueryType		mQueryType;
    DispatchClient*		mClient;

    uint64				AuctionID;
    uint64				BazaarID;
    uint32				MyBid;
    uint32				MyProxy;
    uint32				crc;
    uint32				time;
    BString				name;
    BString				mPlanet;
    BString				mRegion;
    BString				mOwner;

    //trading
    int32				amount1,amount2;//inv credits
    int32				amountbank,amountcash;
    int32				bank1;//bankcredits
    int32				bank2;

    uint64				sellerID;
    int32				mX;
    int32				mY;

    //TRMVendorType		mVendorType;
    TRMAuctionType		auctionType;

    uint8				premium;
    uint32				itemType;
    uint32				price;
    BString				description;
    BString				tang;
};

//======================================================================================================================

class CommoditiesItemClass
{
public:

    CommoditiesItemClass () {};
    ~CommoditiesItemClass () {};

    void AddCommoditie(TypeListItem theCommoditie) {
        Commoditie = theCommoditie;
    }
    BString GetName() {
        return(Commoditie.name);
    }
    BString GetDirectory() {
        return(Commoditie.directory);
    }
    uint32 GetMask() {
        return(Commoditie.mask );
    }
    uint32 GetCrc() {
        return(Commoditie.crc );
    }
    TypeListItem GetCommoditie() {
        return Commoditie;
    }
    uint32			getKey() {
        return mKey;
    }
    void			setKey(uint32 key) {
        mKey = key;
    }

    TypeListItem    Commoditie;
    uint32			mKey;

};

typedef std::vector<CommoditiesItemClass*> CommoditiesItemList;

class CommoditiesTypeClass
{
public:

    CommoditiesTypeClass () {};
    ~CommoditiesTypeClass ();

    CommoditiesItemClass*			CommoditiesItemHandler;
    CommoditiesItemList				mCommoditiesItemList;

    void InsertCommoditie(TypeListItem Commoditie);
    void InsertCommoditieClass(CommoditiesItemClass* CommoditiesClass);
    void InsertType(uint32 theMask) {
        Mask = theMask;
        CommoditiesItemCount = 0;
    }
    uint32 GetMask() {
        return(Mask);
    }
    uint32 GetCount() {
        return(CommoditiesItemCount);
    }

    uint32			CommoditiesItemCount;
    uint32			Mask;

};

typedef std::map<uint32,CommoditiesItemClass*>		CommoditiesItemHash;
typedef std::vector<CommoditiesTypeClass*>			CommoditiesTypeList;

class CommoditiesClass
{
public:

    CommoditiesItemClass*			CommoditiesHashHandler;
    CommoditiesItemHash				mCommoditiesHashList;

    CommoditiesItemClass*			CommoditiesItemHandler;
    CommoditiesItemList				mCommoditiesItemList;

    CommoditiesTypeClass*			CommoditiesTypeHandler;
    CommoditiesTypeList				mCommoditiesTypeList;




    CommoditiesClass() {}

    ~CommoditiesClass();

    void			AddCommoditie(TypeListItem Commoditie);//adds a Commoditie to the list
    TypeListItem	LookUpCommoditie(uint32 crc);
    uint32			getCategory(uint32 crc);

    uint32			GetCount() {
        return(CommoditiesTypeCount);
    }
    uint32			CommoditiesTypeCount;

};

#endif

