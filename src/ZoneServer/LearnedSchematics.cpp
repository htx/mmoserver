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

#include "LearnedSchematics.h"

#include "ContainerManager.h"
#include "CraftingTool.h"
#include "DraftSchematic.h"
#include "Item.h"
#include "DraftSchematic.h"
#include "PlayerObject.h"
#include "SchematicManager.h"
#include "Skill.h"
#include "SkillManager.h"
#include "Trade.h"
#include "WorldManager.h"

#include "Common/DnaRules.h"
#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"

#include <random>

using ::common::OutOfBand;
using ::common::SchematicBook;

LearnedSchematics* LearnedSchematics::mSingleton = NULL;

namespace {
// The database didn't answer, twice.
const int64 kNoAnswer = -100;

void say(PlayerObject* player, const char* file, const char* text)
{
    gMessageLib->SendSystemMessage(OutOfBand(file, text), player);
}
}

//=============================================================================

void LearnedSchematics::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new LearnedSchematics(database);
    }
}

LearnedSchematics::LearnedSchematics(Database* database)
    : mDatabase(database)
    , mDice(std::random_device()())
{
    // Loaded once at start.
    const std::string db = std::string(database->galaxy()) + ".", schema = std::string("'") + database->galaxy() + "'";
    uint32 there = 0;
    eachRow(database, "SELECT (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = " + schema + " AND table_name IN "
        "('learnable_schematics', 'schematic_items', 'schematic_bonuses', 'character_schematics')) + (SELECT COUNT(*) FROM information_schema.routines "
        "WHERE routine_schema = " + schema + " AND routine_name IN ('sf_SchematicLearn', 'sf_SchematicUse', 'sf_SchematicMade', 'sf_SchematicsRestore'))",
        [&there] (sql::ResultSet& row) { there = row.getUInt(1); });
    if (there != 8)
    {
        LOG(WARNING) << "LearnedSchematics: without migration 243 and its functions (setup.sh update) nothing teaches a schematic";
        return;
    }
    // the name without "object/draft_schematic/" and ".iff"
    eachRow(database, "SELECT l.schematic, l.skill_id, l.uses, l.factory, l.assembly_mod, l.experiment_mod, SUBSTRING(c.object_string, 24, CHAR_LENGTH(c.object_string) - 27), "
        "t.stf_file, t.stf_name FROM " + db + "learnable_schematics l INNER JOIN " + db + "schem_crc c ON (c.crc = l.schematic) INNER JOIN " + db
        + "draft_schematic_item_link i ON (i.schematic_id = l.schematic) INNER JOIN " + db + "item_types t ON (t.id = i.item_type)", [this] (sql::ResultSet& row) {
            mLearnable[row.getUInt(1)] = Learnable{row.getUInt(2), row.getUInt(3), row.getUInt(4) != 0, row.getUInt(5), row.getUInt(6), row.getString(7).c_str(),
                row.getString(8).c_str(), row.getString(9).c_str(), {}};
        });
    eachRow(database, "SELECT schematic, attribute, value FROM " + db + "schematic_bonuses ORDER BY schematic, attribute", [this] (sql::ResultSet& row) {
        const auto of = mLearnable.find(row.getUInt(1));
        if (of != mLearnable.end())
        {
            of->second.bonuses.emplace_back(row.getString(2).c_str(), row.getString(3).c_str());
        }
    });
    eachRow(database, "SELECT item_type_id, schematic FROM " + db + "schematic_items ORDER BY item_type_id, schematic", [this] (sql::ResultSet& row) {
        if (find(row.getUInt(2)))
        {
            mTaughtBy[row.getUInt(1)].push_back(row.getUInt(2));
        }
    });
    LOG(INFO) << "LearnedSchematics: " << mTaughtBy.size() << " kinds of things teach " << mLearnable.size() << " schematics";
}

//=============================================================================

const LearnedSchematics::Learnable* LearnedSchematics::find(uint32 schematic) const
{
    const auto found = mLearnable.find(schematic);
    return found != mLearnable.end() ? &found->second : NULL;
}

bool LearnedSchematics::canManufacture(uint32 schematic) const
{
    // "You cannot currently use schematics involving DNA or clones" in a factory (players' guide of February 2005).
    DraftSchematic* draft = gSchematicManager->getSchematicBySlotId(schematic);
    if (draft && (common::MakesDnaTemplate(draft->getModel().getAnsi()) || common::MakesClone(draft->getModel().getAnsi())))
    {
        return false;
    }
    const Learnable* learnable = find(schematic);
    return !learnable || learnable->factory;
}

uint32 LearnedSchematics::_byName(const std::string& draft) const
{
    for (const auto& each : mLearnable)
    {
        if (each.second.draft == draft)
        {
            return each.first;
        }
    }
    return 0;
}

// One of his skills brings it, or a mission lends it: then no use is taken.
bool LearnedSchematics::_bySkill(PlayerObject* player, uint32 schematic) const
{
    DraftSchematic* draft = gSchematicManager->getSchematicBySlotId(schematic);
    return draft && !player->mLearnedSchematics.knows(schematic) && player->checkSchematicId(draft->getId());
}

//=============================================================================
//
// First what a server that went down has left undone, then the list.
//

void LearnedSchematics::load(uint64 playerId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    // once for each time he is loaded: whoever comes back to a zone that still had him may be in the middle of something
    if (mLearnable.empty() || !player || player->mSchematicsLoaded)
    {
        return;
    }
    player->mSchematicsLoaded = true;

    std::stringstream restore;
    restore << "SELECT " << mDatabase->galaxy() << ".sf_SchematicsRestore(" << playerId << ")";
    mDatabase->executeAsyncSql(restore, [this, playerId] (DatabaseResult* restored) {
        if (restored && restored->getResultSet() && restored->getResultSet()->next() && restored->getResultSet()->getInt(1) > 0)
        {
            LOG(INFO) << "Schematics: player " << playerId << " has a use back of what was never made";
        }
        std::stringstream sql;
        sql << "SELECT schematic, uses FROM " << mDatabase->galaxy() << ".character_schematics WHERE character_id = " << playerId;
        mDatabase->executeAsyncSql(sql, [this, playerId] (DatabaseResult* result) {
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
            bool any = false;
            while (player && result && result->getResultSet() && result->getResultSet()->next())
            {
                const uint32 schematic = result->getResultSet()->getUInt(1);
                if (const Learnable* learnable = find(schematic))
                {
                    player->mLearnedSchematics.learn(schematic, learnable->uses ? result->getResultSet()->getInt(2) : SchematicBook::kNoLimit);
                    any = true;
                }
            }
            if (any)
            {
                player->prepareSchematicIds();
                gMessageLib->sendSchematicDeltasPLAY_9(player);
            }
        });
    });
}

std::vector<uint64> LearnedSchematics::usable(PlayerObject* player) const
{
    std::vector<uint64> all;
    for (uint32 schematic : player->mLearnedSchematics.usable([this, player] (uint32 each) {
        const Learnable* learnable = find(each);
        return learnable && (!learnable->skill || player->checkSkill(learnable->skill));	// 0: anybody
    }))
    {
        if (DraftSchematic* draft = gSchematicManager->getSchematicBySlotId(schematic))
        {
            all.push_back(draft->getId());
        }
    }
    return all;
}

//=============================================================================

RadialMenuPtr LearnedSchematics::menuFor(Item* thing) const
{
    if (!mTaughtBy.count(thing->getItemType()))
    {
        return RadialMenuPtr();
    }
    RadialMenuPtr menu(new RadialMenu());
    menu->addItem(1, 0, radId_itemUse, radAction_ObjCallback, "@loot_schematic:use_schematic");
    menu->addItem(2, 0, radId_examine, radAction_Default, "");
    menu->addItem(3, 0, radId_itemDestroy, radAction_Default, "");
    return menu;
}

bool LearnedSchematics::menuChosen(PlayerObject* player, Item* thing, uint32 entry)
{
    const auto taught = mTaughtBy.find(thing->getItemType());
    if (entry != radId_itemUse || taught == mTaughtBy.end())
    {
        return false;
    }

    Trade* trade = player->getTrade();
    if (player->isDead() || player->isIncapacitated())
    {
        say(player, "error_message", "wrong_state");
        return true;
    }
    if (!trade->hasWithHim(thing))
    {
        say(player, "loot_schematic", "must_be_holding");
        return true;
    }
    if (trade->isOffered(thing) || trade->isHeld(thing) || dynamic_cast<CraftingTool*>(gWorldManager->getObjectById(thing->getParentId())))
    {
        say(player, "error_message", "wrong_state");
        return true;
    }
    const uint32 schematic = ::common::PickSchematic(taught->second, [this, player] (uint32 each) {
        return player->mLearnedSchematics.knows(each) || _bySkill(player, each);
    }, mDice);
    if (!schematic)
    {
        say(player, "loot_schematic", "already_have_schematic");
        return true;
    }
    const Learnable* learnable = find(schematic);
    if (!gSchematicManager->getSchematicBySlotId(schematic))
    {
        say(player, "loot_schematic", "nothing_to_learn");
        return true;
    }
    if (learnable->skill && !player->checkSkill(learnable->skill))
    {
        Skill* skill = gSkillManager->getSkillById(learnable->skill);
        gMessageLib->SendSystemMessage(OutOfBand("loot_schematic", "not_enough_skill", "", "", "", "", "skl_n", skill ? skill->mName.getAnsi() : ""), player);
        return true;
    }

    // First the database, both at once, then what the zone has in memory.
    const int64 answer = _ask("sf_SchematicLearn(?, ?, ?, ?)", {std::to_string(player->getId()), std::to_string(thing->getId()), std::to_string(schematic)}, true);
    LOG(INFO) << "Schematics: player " << player->getId() << " learns " << learnable->draft << " from " << thing->getId() << ", answer " << answer;
    if (answer == -4)
    {
        say(player, "loot_schematic", "already_have_schematic");
        return true;
    }
    if (answer != 1)
    {
        gMessageLib->SendSystemMessage(answer != kNoAnswer ? L"Nothing has been changed. Please try again later."
            : L"There was no answer: this may have been done or not. Please log in again before you go on.", player);
        return true;
    }
    if (Object* parent = gWorldManager->getObjectById(thing->getParentId()))
    {
        gContainerManager->removeObject(thing, parent);
    }
    gWorldManager->destroyObject(thing);
    _learned(player, schematic);
    return true;
}

bool LearnedSchematics::teach(PlayerObject* player, const std::string& draft)
{
    const uint32 schematic = _byName(draft);
    if (!schematic || player->mLearnedSchematics.knows(schematic) || _bySkill(player, schematic))
    {
        return false;
    }
    const int64 answer = _ask("sf_SchematicLearn(?, ?, ?, ?)", {std::to_string(player->getId()), "0", std::to_string(schematic)}, true);
    LOG(INFO) << "Schematics: player " << player->getId() << " is taught " << draft << ", answer " << answer;
    if (answer != 1)
    {
        return false;
    }
    _learned(player, schematic);
    return true;
}

int32 LearnedSchematics::usesOf(PlayerObject* player, const std::string& draft) const
{
    const uint32 schematic = _byName(draft);
    return schematic ? player->mLearnedSchematics.usesOf(schematic) : 0;
}

void LearnedSchematics::_learned(PlayerObject* player, uint32 schematic)
{
    const Learnable* learnable = find(schematic);
    player->mLearnedSchematics.learn(schematic, learnable->uses ? static_cast<int32>(learnable->uses) : SchematicBook::kNoLimit);
    player->prepareSchematicIds();
    gMessageLib->sendSchematicDeltasPLAY_9(player);
    say(player, "loot_schematic", "schematic_learned");
    if (learnable->uses)
    {
        gMessageLib->SendSystemMessage(OutOfBand("temp_schematic", "prose_uses_left", "", "", "", "", learnable->nameFile, learnable->name, learnable->uses), player);
    }
}

//=============================================================================

LearnedSchematics::Use LearnedSchematics::takeUse(PlayerObject* player, uint32 schematic, uint64 session)
{
    const Learnable* learnable = find(schematic);
    if (!learnable || _bySkill(player, schematic) || player->mLearnedSchematics.usesOf(schematic) == SchematicBook::kNoLimit)
    {
        return Use_Free;
    }
    const int64 left = _ask("sf_SchematicUse(?, ?, ?)", {std::to_string(player->getId()), std::to_string(schematic), std::to_string(session)}, false);
    LOG(INFO) << "Schematics: player " << player->getId() << " makes something with " << learnable->draft << ", uses left " << left;
    if (left < 0)
    {
        return Use_Refused;
    }
    player->mLearnedSchematics.used(schematic, static_cast<int32>(left));
    gMessageLib->SendSystemMessage(left ? OutOfBand("temp_schematic", "prose_uses_left", "", "", "", "", learnable->nameFile, learnable->name, static_cast<int32>(left))
        : OutOfBand("temp_schematic", "prose_schematic_expired", "", "", "", "", learnable->nameFile, learnable->name), player);
    if (!left)
    {
        player->prepareSchematicIds();
        gMessageLib->sendSchematicDeltasPLAY_9(player);
    }
    return Use_Taken;
}

std::string LearnedSchematics::madeStatement(PlayerObject* player, uint64 session) const
{
    // SET, not DO, which goes on after an error
    return std::string("SET @made = ") + mDatabase->galaxy() + ".sf_SchematicMade(" + std::to_string(player->getId()) + "," + std::to_string(session) + ",1)";
}

void LearnedSchematics::made(PlayerObject* player, uint64 session)
{
    // Waits for the answer: he may be on his way to another zone, which would give it back.
    if (_ask("sf_SchematicMade(?, ?, 0)", {std::to_string(player->getId()), std::to_string(session)}, false) == kNoAnswer)
    {
        LOG(WARNING) << "Schematics: no answer for player " << player->getId() << ", session " << session << ": he has the use back at his next login";
    }
}

// Once more if it failed with an error: it may have gone through all the same with only the answer lost.
// twice: the function has a last value that says that it is asked again.
int64 LearnedSchematics::_ask(const std::string& call, const std::vector<std::string>& values, bool twice)
{
    int64 answer = kNoAnswer;
    for (int i = 0; i < 2 && answer == kNoAnswer; ++i)
    {
        DatabaseParams params(values.begin(), values.end());
        if (twice)
        {
            params.push_back(std::to_string(i));
        }
        if (DatabaseResult* result = mDatabase->executePrepared(std::string("SET STATEMENT innodb_lock_wait_timeout = 2, lock_wait_timeout = 2 FOR SELECT ")
            + mDatabase->galaxy() + "." + call, params))
        {
            if (result->getResultSet() && result->getResultSet()->next())
            {
                answer = result->getResultSet()->getInt64(1);
            }
            mDatabase->destroyResult(result);
        }
    }
    return answer;
}
