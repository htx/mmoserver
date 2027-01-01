/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#ifndef ANH_ZONESERVER_NEWCOMERPAPERS_H
#define ANH_ZONESERVER_NEWCOMERPAPERS_H

#include "TravelMapHandler.h"

#include <map>
#include <string>

class Item;
class PlayerObject;
class VehicleController;

#define gPapers NewcomerPapers::Instance()

// What a newcomer gets from his helper droid (docs/HELPER_DROID.md): a release for one cloning, a voucher for one ticket, and a
// rented speederbike that can be called five times.
class NewcomerPapers
{
public:
    // item_types, migration 396
    enum Paper { Paper_Cloning = 9941, Paper_Travel = 9942, Paper_Vehicle = 9943 };

    static NewcomerPapers& Instance();
    void			init();

    // One that he has with him, in his bags as well; NULL: none.
    Item*			find(PlayerObject* player, Paper paper) const;
    void			useUp(Item* paper) const;

    struct Order
    {
        TicketProperties	ticket;			// its price is for one way, with the city's fee
        bool				roundTrip = false;
        int32				fee = 0;		// of it, the city's
        std::string			from;
    };
    // He buys it; whoever has a voucher is asked first (event ticket_voucher: `price`, `money` 1 if he could pay it).
    void			order(PlayerObject* player, const Order& order);
    enum Answer { Answer_Cancel, Answer_Voucher, Answer_Pay };
    void			answer(PlayerObject* player, Answer answer);
    void			leaves(uint64 playerId) { mOrders.erase(playerId); }

    // A rented vehicle for the paper, called at once. Where none can be called he keeps the paper, and is told why.
    void			rent(PlayerObject* player, Item* paper);
    // It has been called: one use less.
    void			called(PlayerObject* player, VehicleController* vehicle) const;
    // The last call is over: it goes, a moment later.
    void			stored(const VehicleController* vehicle);

private:
    void			_buy(PlayerObject* player, const Order& order, Item* voucher);
    bool			_process(uint64 callTime, void* ref);

    std::map<uint64, Order>	mOrders;		// by player
    std::map<uint64, int>	mExpired;		// rented vehicles, and how often they have been looked for
};

#endif
