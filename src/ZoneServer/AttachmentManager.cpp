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


#include "AttachmentManager.h"

#include "ContainerManager.h"
#include "CraftingTool.h"
#include "EquipManager.h"
#include "Item.h"
#include "PlayerObject.h"
#include "Trade.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"

#include <algorithm>
#include <random>
#include <set>

AttachmentManager* AttachmentManager::mSingleton = NULL;

namespace {
// The database didn't answer, twice.
const int64 kNoAnswer = -100;

// "The item would not improve the object you're trying to use it on."
const char* const kNoBetter = "shared:gem_not_inserted";
const char* const kWrongState = "error_message:wrong_state";
// "You do not have permission to access that container."
const char* const kNotHis = "container_error_message:container08";

void say(PlayerObject* player, const std::string& text)
{
    const size_t colon = text.find(':');
    gMessageLib->SendSystemMessage(::common::OutOfBand(text.substr(0, colon), text.substr(colon + 1)), player);
}

uint64 seed()
{
    std::random_device random;
    return (static_cast<uint64>(random()) << 32) | random();
}
}

//=============================================================================

void AttachmentManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new AttachmentManager(database);
    }
}

AttachmentManager::AttachmentManager(Database* database)
    : mDatabase(database)
    , mDice(seed())
    , mMostWorn(25)
    , mMostOnPiece(6)
{
    // Loaded once at start.
    const std::string db = std::string(database->galaxy()) + ".";
    const auto there = [&] (const std::string& kind, const std::string& name) {
        bool found = false;
        eachRow(database, "SELECT 1 FROM information_schema." + kind + "s WHERE " + kind + "_schema = '" + database->galaxy() + "' AND " + kind + "_name = '"
            + name + "'", [&found] (sql::ResultSet&) { found = true; });
        return found;
    };
    eachRow(database, "SELECT a.name, s.skillmod_id FROM " + db + "attributes a INNER JOIN " + db + "skillmods s ON (a.name = CONCAT('" + ::common::kModLine
        + "', s.skillmod_name)) WHERE a.internal = 0", [this] (sql::ResultSet& row) {
            mModLines[BString(row.getString(1).c_str()).getCrc()] = row.getUInt(2);
        });
    if (there("table", "loot_settings"))
    {
        eachRow(database, "SELECT name, value FROM " + db + "loot_settings", [this] (sql::ResultSet& row) {
            const std::string name = row.getString(1).c_str();
            const double value = std::max(static_cast<double>(row.getDouble(2)), 0.0);
            if (name == "mods_most") mMostWorn = static_cast<int32>(value);
            else if (name == "piece_mods_most") mMostOnPiece = static_cast<uint32>(value);
            else if (name == "sockets_most") mSockets.most = std::min(value, 100.0);
            else if (name == "sockets_skill") mSockets.skill = value;
            else if (name == "sockets_chance") mSockets.chance = value / 100;
            else if (name == "sockets_chance_most") mSockets.chanceMost = value / 100;
        });
    }
    if (there("table", "attachment_fits"))
    {
        // What nobody can put on needs no sockets either.
        if (there("routine", "sf_AttachmentInsert"))
        {
            eachRow(database, "SELECT item_type_id, attachment_type FROM " + db + "attachment_fits", [this] (sql::ResultSet& row) {
                mFits[row.getUInt(1)] = row.getUInt(2);
            });
        }
        else
        {
            LOG(WARNING) << "AttachmentManager: no sf_AttachmentInsert (setup.sh update-procedures), no attachments and no sockets";
        }
    }
    LOG(INFO) << "AttachmentManager: " << mModLines.size() << " skill mods, " << mFits.size() << " kinds of clothes and armor can have sockets";
}

//=============================================================================

std::map<uint32, int32> AttachmentManager::wornMods(EquipManager* worn) const
{
    ::common::WornMods<uint32> all;
    if (!mModLines.empty())
    {
        // an object has a slot for each place it takes
        std::set<Object*> counted;
        for (const auto& slot : *worn->getSlotMap())
        {
            if (!slot.second || !counted.insert(slot.second).second)
            {
                continue;
            }
            for (const auto& line : *slot.second->getAttributeMap())
            {
                const auto mod = mModLines.find(line.first);
                if (mod != mModLines.end())
                {
                    all.add(mod->second, atoi(line.second.c_str()));
                }
            }
        }
    }
    return all.sums(mMostWorn);
}

//=============================================================================

::common::ModValues AttachmentManager::_modsOf(Object* thing)
{
    ::common::ModValues mods;
    for (uint32 line : *thing->getAttributeOrder())
    {
        const std::string mod = ::common::ModOfLine(gWorldManager->getAttributeKey(line).getAnsi());
        const auto value = thing->getAttributeMap()->find(line);
        if (!mod.empty() && value != thing->getAttributeMap()->end())
        {
            mods.push_back(::common::ModValue{mod, atoi(value->second.c_str())});
        }
    }
    return mods;
}

// "-" and "" on armor that wasn't crafted here.
int32 AttachmentManager::_socketsOf(Item* piece)
{
    return piece->hasAttribute(::common::kSocketsLine) ? atoi(piece->getAttribute<std::string>(::common::kSocketsLine).c_str()) : 0;
}

void AttachmentManager::giveSockets(Item* piece, int32 skill)
{
    if (!mFits.count(piece->getItemType()))
    {
        return;
    }
    const int sockets = ::common::RollSockets(mSockets, skill, mDice);
    if (sockets || piece->hasAttribute(::common::kSocketsLine))
    {
        piece->setAttributeIncDB(::common::kSocketsLine, std::to_string(sockets));
    }
    LOG(INFO) << "Sockets: " << piece->getId() << " (type " << piece->getItemType() << "), made with " << skill << ": " << sockets;
}

//=============================================================================

std::string AttachmentManager::_whyNot(PlayerObject* player, Item* attachment, Item* piece, int& mod) const
{
    Trade* trade = player->getTrade();
    if (player->isDead() || player->isIncapacitated())
    {
        return kWrongState;
    }
    // Worn or held is what lies in a slot: his bare hands aren't an item of his, and other people's clothes aren't his.
    const bool worn = piece->getParentId() == player->getId() && player->getEquipManager()->isEquipped(piece);
    if (!trade->hasWithHim(attachment) || (!worn && !trade->hasWithHim(piece)))
    {
        return kNotHis;
    }
    for (Item* each : {attachment, piece})
    {
        if (trade->isOffered(each) || trade->isHeld(each) || dynamic_cast<CraftingTool*>(gWorldManager->getObjectById(each->getParentId())))
        {
            return kWrongState;
        }
    }
    const auto fits = mFits.find(piece->getItemType());
    if (fits == mFits.end() || fits->second != attachment->getItemType() || _socketsOf(piece) < 1)
    {
        return kNoBetter;
    }
    mod = ::common::PickMod(_modsOf(attachment), _modsOf(piece), mMostOnPiece);
    return mod < 0 ? kNoBetter : "";
}

bool AttachmentManager::putOn(PlayerObject* player, Item* attachment, Object* onto)
{
    const auto isOne = [attachment] (const std::pair<const uint32, uint32>& fits) { return fits.second == attachment->getItemType(); };
    Item* piece = dynamic_cast<Item*>(onto);
    // a bag takes it like anything else
    if (!piece || piece == attachment || piece->getCapacity() || (piece->getItemFamily() != ItemFamily_Wearable && piece->getItemFamily() != ItemFamily_Weapon)
        || std::none_of(mFits.begin(), mFits.end(), isOne))
    {
        return false;
    }
    int which = -1;
    const std::string refusal = _whyNot(player, attachment, piece, which);
    if (!refusal.empty())
    {
        LOG(INFO) << "Attachment " << attachment->getId() << " onto " << piece->getId() << " by " << player->getId() << " refused: " << refusal;
        say(player, refusal);
        return true;
    }

    // First the database, all of it at once, then what the zone has in memory.
    const ::common::ModValue mod = _modsOf(attachment)[which];
    const int64 answer = _ask(player, attachment, piece, mod);
    if (answer != 1)
    {
        gMessageLib->SendSystemMessage(answer != kNoAnswer ? L"Nothing has been changed. Please try again later."
            : L"There was no answer: this may have been done or not. Please check before you try again.", player);
        return true;
    }
    const std::string line = ::common::kModLine + mod.mod;
    if (piece->hasAttribute(line.c_str()))
    {
        piece->setAttribute(line.c_str(), std::to_string(mod.value));
    }
    else
    {
        piece->addAttribute(line.c_str(), std::to_string(mod.value));
    }
    piece->setAttribute(::common::kSocketsLine, std::to_string(_socketsOf(piece) - 1));
    if (Object* parent = gWorldManager->getObjectById(attachment->getParentId()))
    {
        gContainerManager->removeObject(attachment, parent);
    }
    gWorldManager->destroyObject(attachment);

    piece->sendAttributes(player);
    say(player, "shared:gem_inserted");
    // it counts at once if he wears it
    player->getEquipManager()->updateWorn();
    return true;
}

// Once more if it failed with an error: it may have gone through all the same with only the answer lost.
int64 AttachmentManager::_ask(PlayerObject* player, Item* attachment, Item* piece, const ::common::ModValue& mod)
{
    int64 answer = kNoAnswer;
    for (int i = 0; i < 2 && answer == kNoAnswer; ++i)
    {
        if (DatabaseResult* result = mDatabase->executePrepared(std::string("SET STATEMENT innodb_lock_wait_timeout = 2, lock_wait_timeout = 2 FOR SELECT ")
            + mDatabase->galaxy() + ".sf_AttachmentInsert(?, ?, ?, ?, ?, ?, ?)", {std::to_string(player->getId()), std::to_string(attachment->getId()),
            std::to_string(piece->getId()), ::common::kModLine + mod.mod, std::to_string(mod.value), std::to_string(mMostOnPiece), std::to_string(i)}))
        {
            if (result->getResultSet() && result->getResultSet()->next())
            {
                answer = result->getResultSet()->getInt64(1);
            }
            mDatabase->destroyResult(result);
        }
    }
    LOG(INFO) << "Attachment " << attachment->getId() << " onto " << piece->getId() << " by " << player->getId() << ": " << mod.mod << " +" << mod.value
              << ", answer " << answer;
    return answer;
}
