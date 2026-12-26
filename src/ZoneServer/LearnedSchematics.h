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

#ifndef ANH_ZONESERVER_LEARNEDSCHEMATICS_H
#define ANH_ZONESERVER_LEARNEDSCHEMATICS_H

#include <map>
#include <memory>
#include <string>
#include <vector>

#include "Common/LootDice.h"
#include "Common/SchematicRules.h"
#include "Utils/typedefs.h"

class Database;
class Item;
class PlayerObject;
class RadialMenu;

typedef std::shared_ptr<RadialMenu> RadialMenuPtr;

#define gLearnedSchematics LearnedSchematics::Instance()

//=============================================================================
//
// Draft schematics that no skill brings: a thing that was looted or given teaches one and is used up, most of them for a few
// uses (docs/SCHEMATICS.md). What a player has is in his PlayerObject::mLearnedSchematics; the rules are in Common/SchematicRules.h.
// Schematics go by the checksum of their name (schem_crc). Without migration 243 and its functions there are none.

class LearnedSchematics
{
public:
    // What there is to know about one.
    struct Learnable
    {
        uint32		skill;			// needed to learn it and to use it
        uint32		uses;			// 0: as often as he likes
        bool		factory;		// a schematic for factories can be made with it
        uint32		assemblyMod;
        uint32		experimentMod;
        std::string	draft;			// "clothing/clothing_belt_field_05_quest"
        std::string	nameFile;		// of what it makes
        std::string	name;
        std::vector<std::pair<std::string, std::string>>	bonuses;	// lines its thing has besides
    };

    enum Use
    {
        Use_Free,		// a skill brings it, or it has no limit
        Use_Taken,		// one use less: the session has to say when it is over (made)
        Use_Refused		// nothing changed
    };

    static LearnedSchematics* Instance() { return mSingleton; }
    static void Init(Database* database);

    // NULL for a skill's
    const Learnable*		find(uint32 schematic) const;
    bool					canManufacture(uint32 schematic) const;

    // At the login: from the database, a moment later.
    void					load(uint64 playerId);
    // Numbers for the player's list, those he has the skill for.
    std::vector<uint64>		usable(PlayerObject* player) const;

    // The menu of a thing that teaches one; empty for everything else.
    RadialMenuPtr			menuFor(Item* thing) const;
    // True if it is such a thing, whatever came of it.
    bool					menuChosen(PlayerObject* player, Item* thing, uint32 entry);
    // By its name, for scripts: without a skill, without a thing.
    bool					teach(PlayerObject* player, const std::string& draft);
    int32					usesOf(PlayerObject* player, const std::string& draft) const;

    // Something is assembled with it. session: the number of its manufacturing schematic.
    Use						takeUse(PlayerObject* player, uint32 schematic, uint64 session);
    // The session's thing is made or given up. As a statement for the transaction that makes it, or at once.
    std::string				madeStatement(PlayerObject* player, uint64 session) const;
    void					made(PlayerObject* player, uint64 session);

private:
    explicit LearnedSchematics(Database* database);

    uint32					_byName(const std::string& draft) const;
    bool					_bySkill(PlayerObject* player, uint32 schematic) const;
    void					_learned(PlayerObject* player, uint32 schematic);
    int64					_ask(const std::string& call, const std::vector<std::string>& values, bool twice);

    static LearnedSchematics*	mSingleton;
    Database*				mDatabase;
    std::map<uint32, Learnable>	mLearnable;
    std::map<uint32, std::vector<uint32>>	mTaughtBy;		// by the type of the thing
    ::common::LootDice		mDice;
};

#endif
