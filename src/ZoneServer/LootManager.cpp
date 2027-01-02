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

#include "LootManager.h"

#include <memory>
#include <random>
#include <set>
#include <vector>

#include "AttackableCreature.h"
#include "CombatManager.h"
#include "Inventory.h"
#include "Item.h"
#include "LootLoader.h"
#include "NonPersistentItemFactory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

LootManager* LootManager::mSingleton = NULL;

namespace {
// In metres, from body to body: maxRangeToTarget of loot in the client's command table.
const float kLootRange = 16.0f;

uint64 seed()
{
    std::random_device random;
    return (static_cast<uint64>(random()) << 32) | random();
}

Inventory* inventoryOf(CreatureObject* creature)
{
    return creature ? dynamic_cast<Inventory*>(creature->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)) : NULL;
}

std::string attribute(AttackableCreature* creature, const char* name, const char* otherwise)
{
    return creature->hasInternalAttribute(name) ? creature->getInternalAttribute<std::string>(name) : otherwise;
}

// The thing in the corpse shows what the real one will have.
void rollOn(Item* item, const std::shared_ptr<const common::RolledLoot>& rolled)
{
    item->setRolledLoot(rolled);
    for (const auto& one : rolled->values)
    {
        const BString name = one.first.c_str();
        if (item->hasAttribute(name))
        {
            item->setAttribute(name, one.second);
        }
        else
        {
            item->addAttribute(name, one.second);
        }
    }
    if (rolled->whole)
    {
        item->setMaxCondition(rolled->whole);
        item->setDamage(rolled->damage);
    }
    if (!rolled->name.empty())
    {
        item->setCustomName(rolled->name.c_str());
    }
}

common::LootCreature describe(AttackableCreature* creature)
{
    common::LootCreature it;
    it.name = creature->getSpeciesString().getAnsi();
    it.group = attribute(creature, "creature_social_group", "");
    it.humanoid = attribute(creature, "creature_humanoid", "0") != "0";
    common::SetLootLevels(it, creature->getCL(), atoi(attribute(creature, "creature_loot_level", "-1").c_str()),
        atoi(attribute(creature, "creature_credits_level", "-1").c_str()));
    return it;
}
}

void LootManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new LootManager(database);
    }
}

LootManager::LootManager(Database* database)
    : mDice(seed())
    , mPlayersShare(50)
    , mSharingRange(200)
{
    // Loaded once at start.
    std::vector<std::string> problems;
    mTables = LootLoader(database).load(mPlayersShare, mSharingRange, problems);
    for (const std::string& problem : problems)
    {
        LOG(WARNING) << "LootManager: " << problem << "; left out";
    }
    // What was rolled on a thing needs one function to become a real one, and its poison another to be used up (setup.sh
    // brings both with the others).
    int functions = 0;
    eachRow(database, "SELECT 1 FROM information_schema.routines WHERE routine_schema = '" + std::string(database->galaxy())
        + "' AND routine_name IN ('sf_LootedItemCreate', 'sf_WeaponLastingUsed')", [&functions] (sql::ResultSet&) { ++functions; });
    if (functions < 2 || !hasQualities())
    {
        LOG(WARNING) << "LootManager: no " << (functions < 2 ? "sf_LootedItemCreate or sf_WeaponLastingUsed" : "loot_quality (migration 197)")
                     << ", things have the standard values of their kind";
        mTables.qualities = common::LootQualities();
        // neither skill mods: a real thing couldn't get them
        mTables.mods = common::LootMods();
    }
    std::set<uint32> types;
    for (const auto& pool : mTables.pools)
    {
        for (const common::LootItem& item : pool.second)
        {
            types.insert(item.type);
        }
    }
    NonPersistentItemFactory::Instance()->loadTypes(types);
    LOG(INFO) << "LootManager: " << types.size() << " kinds of things in " << mTables.pools.size() << " pools, " << mTables.rules.size()
              << " rules, " << mTables.bands.size() << " level bands, " << mTables.groupPools.size() << " groups with a list of their own";
    if (mTables.bands.empty() || !mTables.creditsByLevel)
    {
        LOG(WARNING) << "LootManager: no loot_bands or loot_credits (migration 195), loot doesn't go by level";
    }
}

bool LootManager::pick(const std::string& pool, uint32& family, uint32& type)
{
    common::LootItem item;
    if (!mTables.pick(pool, mDice, item))
    {
        return false;
    }
    family = item.family;
    type = item.type;
    return true;
}

void LootManager::dropLoot(AttackableCreature* creature)
{
    Inventory* inventory = inventoryOf(creature);
    if (!inventory)
    {
        return;
    }
    const common::LootCreature it = describe(creature);
    common::Loot loot = mTables.roll(it, mDice);
    // "Increases your luck while looting, including credits" (players' guide, December 2004). How much is our own choice: for each
    // point of force_luck of whoever fought best 5 % more credits, and one in a hundred corpses has as much again.
    PlayerObject* lucky = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(creature->bestFighter()));
    if (const int32 luck = lucky ? std::max(0, lucky->getSkillModValue(SMod_force_luck)) : 0)
    {
        loot.credits += loot.credits * luck * 5 / 100;
        if (gRandom->getRand() % 100 < luck)
        {
            const common::Loot more = mTables.roll(it, mDice);
            loot.items.insert(loot.items.end(), more.items.begin(), more.items.end());
        }
    }
    inventory->setCredits(loot.credits);
    std::string things;
    for (const common::LootDrop& drop : loot.items)
    {
        if (Item* item = NonPersistentItemFactory::Instance()->createItem(drop.item.type, gWorldManager->getRandomNpId()))
        {
            const auto rolled = std::make_shared<const common::RolledLoot>(mTables.rollQuality(drop, mDice));
            rollOn(item, rolled);
            inventory->handleObjectReady(item, NULL);
            things += ", " + drop.pool + " " + std::to_string(drop.item.type);
            if (drop.quality != common::LootQuality::Ordinary)
            {
                things += " " + common::LootQualityNames()[static_cast<size_t>(drop.quality)];
            }
            for (const auto& one : rolled->values)
            {
                const std::string mod = common::ModOfLine(one.first);
                things += mod.empty() ? "" : " " + mod + " +" + one.second;
            }
        }
    }
    // One line for each corpse, to count (docs/LOOT.md).
    LOG(INFO) << "Loot: " << it.name << " " << creature->getId() << " (" << it.group << "), level " << it.level << ": "
              << loot.credits << " credits" << things;
}

std::vector<LootManager::ChestThing> LootManager::fillChest(int32 level, size_t things, const std::function<uint64 (const ChestThing&)>& put)
{
    for (auto one = mInChests.begin(); one != mInChests.end();)
    {
        one = gWorldManager->getObjectById(one->first) ? std::next(one) : mInChests.erase(one);
    }
    common::LootCreature owner;
    owner.name = "treasure_chest";
    owner.humanoid = true;
    owner.level = owner.creditLevel = level;
    std::vector<ChestThing> in;
    // most rolls give nothing
    for (int tries = 0; tries < 2000 && in.size() < things; ++tries)
    {
        for (const common::LootDrop& drop : mTables.roll(owner, mDice).items)
        {
            std::shared_ptr<Item> item(in.size() < things ? NonPersistentItemFactory::Instance()->createItem(drop.item.type, gWorldManager->getRandomNpId()) : NULL);
            if (!item)
            {
                continue;
            }
            rollOn(item.get(), std::make_shared<const common::RolledLoot>(mTables.rollQuality(drop, mDice)));
            const auto text = [] (BString one) { return one.getLength() ? std::string(one.getAnsi()) : std::string(); };
            ChestThing thing{0, text(item->getModelString()), text(item->getNameFile()), text(item->getName()), text(item->getCustomName())};
            if ((thing.id = put(thing)))
            {
                mInChests[thing.id] = item;
                in.push_back(thing);
            }
        }
    }
    return in;
}

bool LootManager::takeFromChest(uint64 id, PlayerObject* player)
{
    const auto found = mInChests.find(id);
    Inventory* inventory = player ? player->getInventory() : NULL;
    if (found == mInChests.end() || !inventory || !inventory->checkSlots(1))
    {
        return false;
    }
    gObjectFactory->requestNewLootedItem(inventory, found->second.get(), inventory->getId());
    mInChests.erase(found);
    return true;
}

bool LootManager::inReach(PlayerObject* looter, NPCObject* corpse)
{
    return CombatManager::betweenBodies(looter, corpse) <= kLootRange;
}

int32 LootManager::shareCredits(AttackableCreature* corpse, PlayerObject* looter)
{
    Inventory* from = inventoryOf(corpse);
    Inventory* his = inventoryOf(looter);
    if (!from || !his || from->getCredits() <= 0)
    {
        return 0;
    }
    const int32 credits = from->getCredits();
    from->setCredits(0);

    // Those the zone knows around him may be a kilometre away.
    PlayerList others;
    for (PlayerObject* member : looter->getInRangeGroupMembers(false))
    {
        if (glm::distance(member->getWorldPosition(), looter->getWorldPosition()) <= mSharingRange)
        {
            others.push_back(member);
        }
    }
    const common::CreditShares shares = common::ShareCredits(credits, others.size());
    int32 left = shares.looter;
    if (shares.each > 0)
    {
        for (PlayerObject* member : others)
        {
            Inventory* theirs = inventoryOf(member);
            if (theirs && theirs->updateCredits(shares.each))
            {
                // "[GROUP] You receive %DI credits as your share."
                gMessageLib->SendSystemMessage(::common::OutOfBand("group", "prose_split", 0, 0, 0, shares.each), member);
            }
            else
            {
                left += shares.each;
            }
        }
    }
    his->updateCredits(left);

    if (shares.each > 0 && left < credits)
    {
        // "[GROUP] You split %TU credits and receive %TT credits as your share."
        const std::string all = std::to_string(credits), own = std::to_string(left);
        gMessageLib->SendSystemMessage(::common::OutOfBand("group", "prose_split_coins_self", std::wstring(all.begin(), all.end()),
            std::wstring(own.begin(), own.end()), L""), looter);
        return credits;
    }
    if (!others.empty())
    {
        // "There are insufficient group funds to split"
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "nsf_to_split"), looter);
    }
    // "You loot %DI credits from %TT."
    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_coin_loot", "", "", corpse->getSpeciesGroup().getAnsi(),
        corpse->getSpeciesString().getAnsi(), "", "", left, 0.0f), looter);
    return credits;
}
