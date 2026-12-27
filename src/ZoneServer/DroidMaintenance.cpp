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

#include "DroidManager.h"

#include "Bank.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "PlayerStructure.h"
#include "StructureManager.h"
#include "TreasuryManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "Common/PlayerNames.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <cmath>
#include <ctime>

// The structure maintenance module (docs/DROIDS.md): structures are given to a droid at their terminal; it is sent off
// with money for them, which they have at once, and is away for a while.

namespace {
const char* const kModules = "pet/droid_modules";

// "There will be a ...cr additional charge to maintain that structure because it's on a different planet": how much is
// our own choice.
const int32 kOtherPlanetCosts = 500;

void say(const PlayerObject* player, const char* key, const char* file = kModules)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key), player);
}

std::string text(const char* key)
{
    return std::string("@") + kModules + ":" + key;
}

std::string idList(const std::vector<uint64>& ids)
{
    std::string list = "0";
    for (uint64 id : ids)
    {
        list += "," + std::to_string(id);
    }
    return list;
}
}

//=============================================================================
//
// At the structure.

void DroidManager::assignTo(PlayerObject* player, PlayerStructure* structure)
{
    if (!structure || !structure->hasAdminRights(player->getId()))
    {
        return;
    }
    Question question;
    BStringVector rows;
    for (DroidDevice* device : _devicesOf(player))
    {
        if (device->data().part("struct_module_rating"))
        {
            question.list.push_back(device->getId());
            rows.push_back((device->data().name.empty() ? device->modelName() : device->data().name).c_str());
        }
    }
    if (question.list.empty())
    {
        say(player, "no_droids", "player_structure");
        return;
    }
    question.what = "assign";
    question.number = structure->getId();
    mQuestions[player->getId()] = question;
    gUIManager->createNewListBox(this, "droid", "@player_structure:assign_droid", "@player_structure:assign_droid", rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL);
}

void DroidManager::_assign(PlayerObject* player, DroidDevice* device, uint64 structureId)
{
    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(structureId));
    DroidData& data = device->data();
    if (!structure || !structure->hasAdminRights(player->getId()))
    {
        return;
    }
    if (std::find(data.structures.begin(), data.structures.end(), structureId) != data.structures.end())
    {
        say(player, "structure_on_list", "player_structure");
        return;
    }
    if (static_cast<int>(data.structures.size()) >= common::DroidStructures(data.rating("struct_module_rating")))
    {
        say(player, "droid_full", "player_structure");
        return;
    }
    data.structures.push_back(structureId);
    _save(device);
    gMessageLib->SendSystemMessage(L"The droid has been assigned to maintain this structure.", player);
}

//=============================================================================
//
// Its list. Those that are gone, or that he has no rights to any more, leave it ("Module becomes useless if a listed
// structure is destroyed" was a known bug of the game).

void DroidManager::_showMaintenance(PlayerObject* player, DroidDevice* device, bool edit)
{
    if (!device->data().part("struct_module_rating"))
    {
        return;
    }
    // what he has chosen so far, while the window comes back
    std::map<uint64, int32> amounts;
    const auto before = mQuestions.find(player->getId());
    if (before != mQuestions.end() && before->second.device == device->getId() && !edit)
    {
        amounts = before->second.amounts;
    }
    const uint64 playerId = player->getId(), deviceId = device->getId();
    const std::string db = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT s.ID, s.zone, s.x, s.z, IF(s.name = '', t.name, s.name), IFNULL((SELECT sa.value + 0 FROM " + db + ".structure_attributes sa WHERE sa.structure_id = s.ID AND sa.attribute_id = 382 LIMIT 1), 0), p.name"
        " FROM " + db + ".structures s LEFT JOIN " + db + ".structure_type_data t ON t.type = s.type LEFT JOIN " + db + ".planet p ON p.planet_id = s.zone"
        " WHERE s.ID IN (" + idList(device->data().structures) + ") AND (s.owner = " + std::to_string(playerId) + " OR EXISTS (SELECT 1 FROM " + db + ".structure_admin_data a WHERE a.StructureID = s.ID AND a.PlayerID = "
        + std::to_string(playerId) + " AND a.AdminType = 'ADMIN')) ORDER BY s.zone, s.ID",
        [this, playerId, deviceId, edit, amounts] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        DroidDevice* device = _deviceById(player, deviceId);
        if (!player || !device || !result || !result->getResultSet())
        {
            if (player)
            {
                say(player, "droid_maint_data_error");
            }
            return;
        }
        Question question;
        question.what = edit ? "maintenance_edit" : "maintenance";
        question.device = deviceId;
        BStringVector rows;
        const bool leaves = common::DroidLeavesPlanet(device->data().rating("struct_module_rating"));
        size_t kept = 0;
        while (result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            const uint64 id = row.getUInt64(1);
            const uint32 planet = row.getUInt(2);
            ++kept;
            if (!edit && planet != gWorldManager->getZoneId() && !leaves)
            {
                continue;
            }
            question.list.push_back(id);
            question.places[id] = planet == gWorldManager->getZoneId() ? glm::distance(glm::vec2(player->getWorldPosition().x, player->getWorldPosition().z),
                glm::vec2(static_cast<float>(row.getDouble(3)), static_cast<float>(row.getDouble(4)))) : -1.0f;
            char where[200];
            snprintf(where, sizeof(where), "%s, %s (%d, %d): %d credits", ::common::ReadableReference(row.getString(5).c_str()).c_str(), row.getString(7).c_str(), static_cast<int>(row.getDouble(3)), static_cast<int>(row.getDouble(4)), row.getInt(6));
            const auto amount = amounts.find(id);
            rows.push_back((std::string(where) + (amount != amounts.end() ? ", +" + std::to_string(amount->second) : "")).c_str());
        }
        question.amounts = amounts;
        if (question.list.empty())
        {
            say(player, kept ? "droid_maint_no_valid_struct" : "droid_maint_empty_list");
            if (!kept && !device->data().structures.empty())
            {
                device->data().structures.clear();
                _save(device);
            }
            return;
        }
        mQuestions[playerId] = question;
        gUIManager->createNewListBox(this, "droid", text(edit ? "droid_maint_edit_title" : "droid_maint_list_title").c_str(), text(edit ? "droid_maint_edit_prompt" : "droid_maint_list_prompt").c_str(),
            rows, player, SUI_Window_Droid, edit ? SUI_LB_OKCANCEL : SUI_LB_OTHER, 0, 0, NULL, edit ? "@ok" : "Add|Go");
    });
}

void DroidManager::_maintenanceAnswered(PlayerObject* player, DroidDevice* device, Question question, int32 element, const std::string& typed, bool other)
{
    if (question.what == "maintenance_edit")
    {
        if (element >= 0 && element < static_cast<int32>(question.list.size()))
        {
            std::vector<uint64>& structures = device->data().structures;
            structures.erase(std::remove(structures.begin(), structures.end(), question.list[static_cast<size_t>(element)]), structures.end());
            _save(device);
        }
        return;
    }
    if (question.what == "maintenance")
    {
        if (other)
        {
            _sendOff(player, device, question);
            return;
        }
        if (element < 0 || element >= static_cast<int32>(question.list.size()))
        {
            say(player, "droid_maint_select_struct");
            return;
        }
        question.what = "maintenance_amount";
        question.number = question.list[static_cast<size_t>(element)];
        mQuestions[player->getId()] = question;
        gUIManager->createNewInputBox(this, "droid", text("droid_maint_amount_title").c_str(), text("droid_maint_amount_prompt").c_str(), BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Droid, 8);
        return;
    }
    const int32 amount = typed.empty() || typed.find_first_not_of("0123456789") != std::string::npos ? 0 : atoi(typed.c_str());
    if (amount <= 0)
    {
        say(player, "droid_maint_invalid_amount");
        return;
    }
    question.what = "maintenance";
    question.amounts[question.number] = amount;
    mQuestions[player->getId()] = question;
    _showMaintenance(player, device, false);
}

void DroidManager::_sendOff(PlayerObject* player, DroidDevice* device, const Question& question)
{
    if (question.amounts.empty())
    {
        say(player, "droid_maint_empty_maint_run");
        return;
    }
    DroidObject* droid = calledBy(player->getId());
    if (!droid || droid->device() != device->getId() || droid->isIncapacitated() || device->data().power <= 0.0 || !_mayStore(player, droid))
    {
        return;
    }
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    const auto money = [&] { return static_cast<int64>(player->getInventory()->getCredits()) + (bank ? bank->credits() : 0); };
    int64 costs = 0;
    int seconds = 0, done = 0;
    for (const auto& amount : question.amounts)
    {
        const auto place = question.places.find(amount.first);
        if (place == question.places.end())
        {
            continue;
        }
        const bool far = place->second < 0.0f;
        const int32 travel = far ? kOtherPlanetCosts : 0;
        costs = static_cast<int64>(amount.second) + travel;
        if (money() < costs)
        {
            say(player, far && money() >= amount.second ? "droid_maint_cant_travel" : "droid_maint_not_enough_cash");
            break;
        }
        if (!far)
        {
            PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(amount.first));
            if (!structure || !structure->hasAdminRights(player->getId()))
            {
                continue;
            }
            gStructureManager->payMaintenance(player, structure, amount.second);
        }
        else
        {
            // Its zone reads the pool when somebody asks for it; the damage of a neglected one waits for its owner.
            const int64 fromBank = std::min<int64>(costs, bank ? bank->credits() : 0);
            if (!gTreasuryManager->changeCredits(player, fromBank - costs, -fromBank))
            {
                say(player, "droid_maint_not_enough_cash");
                break;
            }
            uint64 changed = 0;
            if (DatabaseResult* result = mDatabase->executeSynchSql("UPDATE %s.structure_attributes SET value = CAST(value AS SIGNED) + %d WHERE structure_id=%" PRIu64 " AND attribute_id=382",
                mDatabase->galaxy(), amount.second, amount.first))
            {
                changed = result->getChangedRows();
                mDatabase->destroyResult(result);
            }
            if (!changed)
            {
                gTreasuryManager->changeCredits(player, costs - fromBank, fromBank);
                say(player, "droid_maint_data_error");
                continue;
            }
        }
        seconds += common::MaintenanceSeconds(far, far ? 0.0 : place->second);
        ++done;
        LOG(INFO) << "Droid " << device->getId() << " brings " << amount.second << " to structure " << amount.first << (far ? " on another planet" : "");
    }
    if (!done)
    {
        return;
    }
    // "Droid Structure Maintenance Module Usage: 100%" of its power
    device->data().power = 0.0;
    device->data().awayUntil = static_cast<uint64>(time(NULL)) + static_cast<uint64>(seconds);
    _store(droid);
    gMessageLib->SendSystemMessage(L"Your droid is on its maintenance run. It will be back in " + std::to_wstring((seconds + 59) / 60) + L" minutes.", player);
}
