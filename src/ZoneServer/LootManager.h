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

#ifndef ANH_ZONESERVER_LOOTMANAGER_H
#define ANH_ZONESERVER_LOOTMANAGER_H

#include <functional>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "Common/LootRules.h"
#include "Utils/typedefs.h"

class AttackableCreature;
class Database;
class Item;
class NPCObject;
class PlayerObject;

#define gLootManager LootManager::Instance()

// Loot on corpses (docs/LOOT.md, KNOWN_ISSUES #62 and #160): when a creature
// or NPC that players have killed dies, its credits and things are rolled from
// the loot tables (common::LootTables) into its corpse, the things as
// temporary items with their own values; looting one makes the real item with
// the same. Pools and chances are reconstructed data.
class LootManager
{
public:
    static LootManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    // Rolls a dead creature's loot into its corpse.
    void dropLoot(AttackableCreature* creature);

    // Rolls so many things as somebody of that level would have them, and gives each a name for the chest it lies in; the
    // things themselves are made when they are taken. What of other chests is gone is forgotten.
    struct ChestThing { uint64 id; std::string model, nameFile, name, ownName; };
    std::vector<ChestThing> fillChest(int32 level, size_t things, const std::function<uint64 (const ChestThing&)>& put);
    // The thing with that number in a chest goes into his inventory. False: there is none, or he has no room.
    bool takeFromChest(uint64 id, PlayerObject* player);

    // One thing of a pool; false if there is none.
    bool pick(const std::string& pool, uint32& family, uint32& type);

    // The corpse's credits go to the looter and the members of his group around him. How many there were.
    int32 shareCredits(AttackableCreature* corpse, PlayerObject* looter);

    // Whether things of one kind differ (migration 197).
    bool hasQualities() const { return mTables.qualities.there(); }

    // Near enough to a corpse to take something from it.
    static bool inReach(PlayerObject* looter, NPCObject* corpse);

    // Percent of the damage that players must have done, or there is no loot.
    double playersShare() const { return mPlayersShare; }

private:
    explicit LootManager(Database* database);

    static LootManager* mSingleton;
    common::LootTables	mTables;
    common::LootDice	mDice;
    double				mPlayersShare;
    double				mSharingRange;	// metres
    std::map<uint64, std::shared_ptr<Item>>	mInChests;		// by what stands for it in the world
};

#endif
