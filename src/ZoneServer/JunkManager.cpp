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

#include "JunkManager.h"

#include "ContainerManager.h"
#include "Inventory.h"
#include "Item.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cstring>
#include <functional>
#include <memory>
#include <sstream>

#include <cppconn/resultset.h>

JunkManager* JunkManager::mSingleton = NULL;

namespace {
// As far as a conversation reaches, and some steps.
const float kSaleRange = 16.0f;

// The query names the database (%s) up to three times. It is formatted twice
// on its way (Database::executeSynchSql): no other % in it.
void forRows(Database* database, const char* sql, std::function<void(sql::ResultSet&)> row)
{
    DatabaseResult* result = database->executeSynchSql(sql, database->galaxy(), database->galaxy(), database->galaxy());
    if (!result)
    {
        return;
    }
    if (result->getResultSet())
    {
        while (result->getResultSet()->next())
        {
            row(*result->getResultSet());
        }
    }
    database->destroyResult(result);
}

// Better than ordinary (LootManager): the dealers pay by the kind, so "Sell All" passes it over. Alone it can be sold.
bool isSpecial(Item* item)
{
    return item->hasInternalAttribute("loot_quality");
}

bool isYes(const std::string& value)
{
    return value == "Yes" || value == "1";
}
}

//=============================================================================

void JunkManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new JunkManager(database);
    }
}

JunkManager::JunkManager(Database* database)
{
    // Loaded once at start; without migration 127 there are no dealers.
    forRows(database, "SELECT npc_id, buys FROM %s.junk_dealers", [this] (sql::ResultSet& row) {
        std::stringstream buys(row.getString(2).c_str());
        std::string buyer;
        while (std::getline(buys, buyer, ','))
        {
            mDealers[row.getUInt64(1)].insert(buyer);
        }
    });
    forRows(database, "SELECT item_type_id, buyer, price, only_looted, name FROM %s.junk_items", [this] (sql::ResultSet& row) {
        mGoods[row.getUInt(1)] = Goods{row.getString(2).c_str(), row.getUInt(3), row.getUInt(4) != 0, row.getString(5).c_str()};
    });
    forRows(database, "SELECT kit_type, slot, part_type FROM %s.loot_kit_parts", [this] (sql::ResultSet& row) {
        mKits[row.getUInt(1)].slots[row.getString(2).c_str()].insert(row.getUInt(3));
    });
    forRows(database, "SELECT kit_type, result_type FROM %s.loot_kit_results", [this] (sql::ResultSet& row) {
        mKits[row.getUInt(1)].results.push_back(row.getUInt(2));
    });
    forRows(database, "SELECT DISTINCT d.item_type_id, d.family_id FROM %s.item_family_attribute_defaults d WHERE d.item_type_id IN"
            " (SELECT kit_type FROM %s.loot_kit_parts UNION SELECT result_type FROM %s.loot_kit_results)", [this] (sql::ResultSet& row) {
        mFamilies[row.getUInt(1)] = row.getUInt(2);
    });
    const char* const kits[] = {"orange_rug", "blue_rug", "sculpture", "light_table", "gong"};
    mDealerKits.resize(sizeof(kits) / sizeof(kits[0]), 0);
    forRows(database, "SELECT id, object_string FROM %s.item_types WHERE id IN (SELECT kit_type FROM %s.loot_kit_parts)",
        [this, &kits] (sql::ResultSet& row) {
        for (size_t i = 0; i < mDealerKits.size(); ++i)
        {
            if (row.getString(2).asStdString().find(std::string("shared_") + kits[i] + "_kit") != std::string::npos)
            {
                mDealerKits[i] = row.getUInt(1);
            }
        }
    });
    if (!mKits.empty() && std::count(mDealerKits.begin(), mDealerKits.end(), 0u))
    {
        LOG(WARNING) << "JunkManager: a dealers' loot kit has no item type";
    }
    LOG(INFO) << "JunkManager: " << mDealers.size() << " dealers, " << mGoods.size() << " kinds of goods, " << mKits.size() << " loot kits";
}

//=============================================================================

const JunkManager::Goods* JunkManager::_buys(uint64 dealerId, Item* item) const
{
    auto dealer = mDealers.find(dealerId);
    auto goods = mGoods.find(item->getItemType());
    if (dealer == mDealers.end() || goods == mGoods.end() || !dealer->second.count(goods->second.buyer))
    {
        return NULL;
    }
    return goods->second.onlyLooted && !item->hasInternalAttribute("looted") ? NULL : &goods->second;
}

std::vector<Item*> JunkManager::_goods(PlayerObject* player, uint64 dealerId) const
{
    std::vector<Item*> goods;
    if (Inventory* inventory = player->getInventory())
    {
        for (uint64 id : *inventory->getObjects())
        {
            Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
            if (item && item->getParentId() == inventory->getId() && _buys(dealerId, item))
            {
                goods.push_back(item);
            }
        }
    }
    return goods;
}

bool JunkManager::hasGoods(PlayerObject* player, uint64 dealerId) const
{
    return !_goods(player, dealerId).empty();
}

//=============================================================================

void JunkManager::openSale(PlayerObject* player, uint64 dealerId)
{
    const std::vector<Item*> goods = _goods(player, dealerId);
    if (goods.empty())
    {
        mSales.erase(player->getId());
        gMessageLib->SendSystemMessage(::common::OutOfBand("loot_dealer", "no_items"), player);
        return;
    }
    Sale sale;
    sale.dealer = dealerId;
    BStringVector rows;
    for (Item* item : goods)
    {
        const Goods* price = _buys(dealerId, item);
        sale.items.push_back(item->getId());
        const std::string name = isSpecial(item) && item->getCustomName().getLength() ? item->getCustomName().getAnsi() : price->name;
        rows.push_back(("[" + std::to_string(price->price) + "] " + name).c_str());
    }
    mSales[player->getId()] = sale;
    gUIManager->createNewListBox(this, "handleJunkSale", "@loot_dealer:sell_title", "@loot_dealer:sell_prompt", rows, player,
                                 SUI_Window_JunkSale_ListBox, SUI_LB_SELL);
}

void JunkManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    if (!player)
    {
        return;
    }
    auto it = mSales.find(player->getId());
    if (it == mSales.end())
    {
        return;
    }
    const Sale sale = it->second;
    mSales.erase(it);

    BString other = window->getOption3();
    other.convert(BSTRType_ANSI);
    const bool all = strcmp(other.getAnsi(), "true") == 0;
    if (action != 0 || (!all && (element < 0 || element >= static_cast<int32>(sale.items.size()))))
    {
        return;		// closed
    }
    NPCObject* dealer = dynamic_cast<NPCObject*>(gWorldManager->getObjectById(sale.dealer));
    if (!dealer || glm::distance(dealer->getWorldPosition(), player->getWorldPosition()) > kSaleRange)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return;
    }
    std::vector<uint64> chosen;
    if (all)
    {
        for (uint64 id : sale.items)
        {
            Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
            if (item && !isSpecial(item))
            {
                chosen.push_back(id);
            }
        }
        if (chosen.empty())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("loot_dealer", "no_items"), player);
        }
    }
    else
    {
        chosen.push_back(sale.items[element]);
    }
    _sell(player, sale.dealer, chosen);

    // More to sell: the window again.
    if (!all && hasGoods(player, sale.dealer))
    {
        openSale(player, sale.dealer);
    }
}

void JunkManager::_sell(PlayerObject* player, uint64 dealerId, const std::vector<uint64>& items)
{
    Inventory* inventory = player->getInventory();
    NPCObject* dealer = dynamic_cast<NPCObject*>(gWorldManager->getObjectById(dealerId));
    int32 total = 0;
    uint32 sold = 0;
    for (uint64 id : items)
    {
        // Still there: the window may have been open for a while.
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        const Goods* goods = item && item->getParentId() == inventory->getId() ? _buys(dealerId, item) : NULL;
        if (!goods)
        {
            continue;
        }
        if (items.size() == 1)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("loot_dealer", "prose_sold_junk", "", "", item->getNameFile().getAnsi(),
                                                               item->getName().getAnsi(), "", "", goods->price), player);
        }
        total += goods->price;
        ++sold;
        gContainerManager->deleteObject(item, inventory);
    }
    if (!sold)
    {
        return;
    }
    inventory->updateCredits(total);
    if (items.size() > 1)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("loot_dealer", "prose_sold_all_junk", 0, dealer ? dealer->getId() : 0, 0, total), player);
    }
    LOG(INFO) << "Player " << player->getId() << " sold " << sold << " item(s) to junk dealer " << dealerId << " for " << total;
}

//=============================================================================

JunkManager::KitAnswer JunkManager::giveKit(PlayerObject* player, uint32 index)
{
    Inventory* inventory = player->getInventory();
    if (index >= mDealerKits.size() || !mDealerKits[index])
    {
        return Kit_NoSpace;
    }
    for (uint64 id : *inventory->getObjects())
    {
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        if (item && std::find(mDealerKits.begin(), mDealerKits.end(), item->getItemType()) != mDealerKits.end())
        {
            return Kit_HasOne;
        }
    }
    if (!inventory->checkSlots(1))
    {
        return Kit_NoSpace;
    }
    gObjectFactory->requestNewDefaultItem(inventory, mFamilies[mDealerKits[index]], mDealerKits[index], inventory->getId(), 99, glm::vec3(), "");
    return Kit_Given;
}

bool JunkManager::addToKit(PlayerObject* player, Item* kit, Item* part)
{
    auto found = kit != part ? mKits.find(kit->getItemType()) : mKits.end();
    if (found == mKits.end())
    {
        return false;
    }
    Inventory* inventory = player->getInventory();
    if (kit->getParentId() != inventory->getId() || part->getParentId() != inventory->getId())
    {
        return true;		// a kit works in the inventory itself
    }

    const auto value = [kit] (const std::string& slot) {
        return kit->hasAttribute(slot.c_str()) ? kit->getAttribute<std::string>(slot.c_str())
            : kit->hasInternalAttribute(slot.c_str()) ? kit->getInternalAttribute<std::string>(slot.c_str()) : std::string();
    };
    std::string free;
    bool fits = false;
    size_t filled = 0;
    for (const auto& slot : found->second.slots)
    {
        const bool full = isYes(value(slot.first));
        filled += full ? 1 : 0;
        if (slot.second.count(part->getItemType()))
        {
            fits = true;
            if (!full)
            {
                free = slot.first;
            }
        }
    }
    if (free.empty())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("loot_kit", fits ? "already_contains" : "incorrect_item"), player);
        return true;
    }

    gContainerManager->deleteObject(part, inventory);
    gMessageLib->SendSystemMessage(::common::OutOfBand("loot_kit", "item_used"), player);
    ++filled;
    if (filled < found->second.slots.size())
    {
        if (kit->hasAttribute(free.c_str()))
        {
            kit->setAttributeIncDB(free.c_str(), "Yes");
        }
        else
        {
            kit->setInternalAttributeIncDB(free.c_str(), "1");
        }
        kit->setAttributeIncDB("contents", std::to_string(filled) + "/" + std::to_string(found->second.slots.size()));
        kit->sendAttributes(player);
        return true;
    }

    // The last part: the kit becomes what it makes.
    const std::vector<uint32>& results = found->second.results;
    LOG(INFO) << "Player " << player->getId() << " completed loot kit " << kit->getId() << " (type " << kit->getItemType() << ")";
    gContainerManager->deleteObject(kit, inventory);
    if (!results.empty())
    {
        const uint32 result = results[gRandom->getRand() % results.size()];
        gObjectFactory->requestNewDefaultItem(inventory, mFamilies[result], result, inventory->getId(), 99, glm::vec3(), "");
        gMessageLib->SendSystemMessage(::common::OutOfBand("loot_kit", "new_item_created"), player);
    }
    return true;
}
