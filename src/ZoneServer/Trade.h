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

#ifndef ANH_ZONESERVER_Trade_H
#define ANH_ZONESERVER_Trade_H

#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "DatabaseManager/Transaction.h"

class IntangibleObject;
class Item;
class Object;
class PlayerObject;
class Skill;
class TangibleObject;

//=============================================================================
typedef std::map<uint32_t, Skill*> mySkillList;

class SkillTeachContainer
{
public:
    SkillTeachContainer();
    ~SkillTeachContainer();

    void            addSkill(uint32_t nr, uint32_t id);
    mySkillList*    getList();
    Skill*          getEntry(uint32_t nr);

private:
    mySkillList mTradeSkills;
};


// Something in the trade window. It is kept by its id: the object can be used
// up, split, destroyed or moved while it is in there.
struct TradeItem
{
    uint64_t		mId;
    uint32_t		mGroup;		// its TangibleGroup, or kTradeDroid
    std::string		mState;		// what the partner agrees to: amounts, uses, contents
    uint64_t		mTakenFrom;	// while it is being handed over: the container it was in
};

// a droid's control device: it stays in the datapads, and has a table of its own
const uint32_t kTradeDroid = 0xffff;
// and a pet's
const uint32_t kTradePet = 0xfffe;

typedef std::vector<TradeItem> ItemTradeList;

// who asked for a trade, and until when he can be answered
typedef std::map<uint64_t, uint64_t> TradeInvitationMap;

// One player's side of a trade: what he offers, and whether he agrees.
class Trade
{

public:

    Trade(PlayerObject* playerobject);
    ~Trade();

    void				beginTradeSession(PlayerObject* partner);
    void				cancelTradeSession();
    void				endTradeSession();
    void				updateCash(uint32_t amount);

    // the final OK
    bool				getTradeFinishedStatus() {
        return mTradingFin;
    }
    void				setTradeFinishedStatus(bool tradeStatus) {
        mTradingFin = tradeStatus;
    }
    bool				getAcceptStatus() {
        return mAcceptTrade;
    }
    void				setAcceptStatus(bool acceptStatus) {
        mAcceptTrade = acceptStatus;
    }

    // Both have given their OK and the database is at work. Nothing can be
    // changed or cancelled until it has answered.
    bool				isCompleting() {
        return mCompleting;
    }
    void				setCompleting(bool completing) {
        mCompleting = completing;
    }

    void				setTradeCredits(int32_t credits) {
        mMoney = credits;   //sets the amount of credits we want to give
    }
    int32_t				getTradeCredits() {
        return mMoney;
    }

    // is just this one in the trade window?
    bool				ItemTradeCheck(uint64_t ItemId);
    // is it, or something it is in, or something in it?
    bool				isOffered(Object* object);
    // is it being handed over at the moment, or sold at the bazaar?
    bool				isHeld(Object* object);
    // false if it can't be traded
    bool				ItemTradeAdd(TangibleObject* addedItem);
    bool				ItemTradeAdd(IntangibleObject* device, uint32_t group);
    const ItemTradeList&	getItems() {
        return mItemTradeList;
    }

    // does he have it with him: in the inventory, in a container in it or in a
    // backpack he wears? Not what he wears itself.
    bool				hasWithHim(Object* object);

    // Why he can't sell this at the bazaar, as the number the client has a text
    // for; 0 if he can.
    uint32_t			checkSale(TangibleObject* thing, bool filled = false);

    // He sells, buys or fetches something at the bazaar, and the database is at
    // work: one thing at a time. What he sells is out of his reach until then.
    bool				isAtBazaar() {
        return mAtBazaar.mId != 0;
    }
    void				startAtBazaar(uint64_t listing, Object* sold = NULL);
    // False if it wasn't he: he left the zone meanwhile and is here again.
    bool				finishAtBazaar(uint64_t listing);

    // one of the two: he may not leave the zone until the database has answered
    bool				isWaiting() {
        return isCompleting() || isAtBazaar();
    }

    // is all that was offered still there, unchanged?
    bool				checkOffer();
    // Out of the player's reach while it is being handed over: whatever goes
    // through his inventory doesn't find it any more. Back again after that.
    void				takeOffered();
    void				putBackOffered();
    // the same with what he sells at the bazaar: he leaves the zone
    void				putBackEverything();
    // does what the partner offers fit into the inventory?
    bool				checkTradeListtoInventory(Trade* partnerTrade);
    void				processTradeListPreTransaction(Transaction* mTransaction, PlayerObject* receiver);

    void				deleteTradeInvitation(PlayerObject* player);
    void				tradeInvitationAdded(PlayerObject* player);
    bool				verifyInvitation(PlayerObject* player);
    PlayerObject*		getPlayerObject() {
        return mPlayerObject;
    }
    // who is choosing something to teach this player, or waiting for the answer to an offer (SkillManager::offerTeaching); 0: nobody
    uint64_t				getTeacherId() const {
        return mTeacherId;
    }
    uint64_t				getTaughtSince() const {
        return mTaughtSince;
    }
    void				setTeacher(uint64_t id, uint64_t now) {
        mTeacherId = id;
        mTaughtSince = now;
    }

private:

    // where a player has something
    enum Place
    {
        Place_Elsewhere,		// not with him: in the bank, a crafting slot, a house, somebody else's
        Place_Inventory,		// in the inventory or in a container in it
        Place_InWorn,			// in a backpack he wears
        Place_Worn				// worn or in the hands
    };

    Place				_findPlace(Object* object);
    bool				_concerns(const TradeItem& item, Object* object);
    void				_takeOut(TradeItem& item);
    void				_putBack(TradeItem& item);
    bool				_mayBeTraded(Object* object);
    bool				_takeOff(Item* item);
    void				_reset();

    TradeInvitationMap	mInvitations;
    bool				mTradingFin;
    bool				mAcceptTrade;
    bool				mCompleting;
    PlayerObject*		mPlayerObject;
    uint64_t				mTeacherId;
    uint64_t				mTaughtSince;       // global tick, ms
    ItemTradeList		mItemTradeList;
    TradeItem			mAtBazaar;
    int32_t				mMoney;
};

//=============================================================================

#endif

