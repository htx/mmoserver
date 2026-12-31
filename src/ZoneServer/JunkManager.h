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

#ifndef ANH_ZONESERVER_JUNK_MANAGER_H
#define ANH_ZONESERVER_JUNK_MANAGER_H

#include "UICallback.h"
#include "Utils/typedefs.h"

#include <map>
#include <set>
#include <string>
#include <vector>

class Database;
class Item;
class PlayerObject;

#define gJunkManager JunkManager::Instance()

//=============================================================================
//
// What the junk dealers buy and at what price (junk_dealers, junk_items), the
// sale window, and the loot kits (loot_kit_parts, loot_kit_results): the five
// a dealer hands out and the looted ones. All of it is data, migration 127;
// docs/JUNK_DEALERS.md.

class JunkManager : public UICallback
{
public:
    enum KitAnswer
    {
        Kit_Given,
        Kit_NoSpace,
        Kit_HasOne
    };

    static JunkManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    // The player has something this dealer buys: in the inventory itself,
    // not in a bag, and not worn.
    bool		hasGoods(PlayerObject* player, uint64 dealerId) const;

    // One who isn't in junk_dealers: an NPC of a script.
    void		addDealer(uint64 dealerId, const std::string& buyer) { mDealers[dealerId].insert(buyer); }

    void		openSale(PlayerObject* player, uint64 dealerId);

    // One of the dealers' kits (0-4). One at a time: not while the player
    // still has any of them.
    KitAnswer	giveKit(PlayerObject* player, uint32 index);

    // The item was put on another: if that is a loot kit, the kit takes or
    // refuses it, and true.
    bool		addToKit(PlayerObject* player, Item* kit, Item* part);

    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

private:
    explicit JunkManager(Database* database);

    struct Goods
    {
        std::string	buyer;
        uint32		price;
        bool		onlyLooted;
        std::string	name;
    };
    struct Kit
    {
        std::map<std::string, std::set<uint32> >	slots;	// attribute: the types it takes
        std::vector<uint32>							results;
    };
    struct Sale
    {
        uint64				dealer;
        std::vector<uint64>	items;		// in the window's order
    };

    std::vector<Item*>	_goods(PlayerObject* player, uint64 dealerId) const;
    const Goods*		_buys(uint64 dealerId, Item* item) const;
    void				_sell(PlayerObject* player, uint64 dealerId, const std::vector<uint64>& items);

    static JunkManager*						mSingleton;
    std::map<uint64, std::set<std::string> >	mDealers;	// what each buys
    std::map<uint32, Goods>					mGoods;		// by item type
    std::map<uint32, Kit>					mKits;		// by item type
    std::vector<uint32>						mDealerKits;	// their types, in the conversation's order
    std::map<uint32, uint32>				mFamilies;	// of the kits and their results
    std::map<uint64, Sale>					mSales;		// open windows, by player
};

#endif
