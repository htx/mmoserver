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

#include "AnalysisTool.h"

#include <cstdio>
#include <cstdlib>
#include <memory>

#include "Common/OutOfBand.h"
#include "Common/PartAnalysis.h"
#include "Common/PlayerNames.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"

#include "ContainerManager.h"
#include "Inventory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "SpaceManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include <cppconn/resultset.h>

using ::common::OutOfBand;

namespace {

const char* const kLevel = "reverseengineeringlevel";

// The values that parts have, and what the client's report calls them.
const std::map<std::string, const char*> kValues = {
    {"mass", "Mass"}, {"armorhpmax", "Armor Points"}, {"hitpointsmax", "Hitpoints"}, {"energy_maintenance", "Energy Maintenance"},
    {"energy_gen_rate", "Reactor Generation"}, {"engine_speed", "Engine Speed"}, {"engine_pitch", "Engine Max Pitch"}, {"engine_yaw", "Engine Max Yaw"}, {"engine_roll", "Engine Max Roll"},
    {"shield_max_front_hp", "Shield Front Hitpoints"}, {"shield_max_back_hp", "Shield Back Hitpoints"}, {"shield_recharge", "Shield Recharge"},
    {"cap_max_energy", "Capacitor Energy"}, {"cap_recharge_rate", "Capacitor Recharge"}, {"droid_command_speed", "Droid Interface Command Speed"},
    {"booster_energy", "Booster Energy"}, {"booster_recharge", "Booster Recharge"}, {"booster_consumption", "Booster Consumption"}, {"booster_acceleration", "Booster Acceleration"},
    {"booster_speed", "Booster Speed"}, {"damage_min", "Weapon Min Damage"}, {"damage_max", "Weapon Max Damage"}, {"effective_shields", "Weapon Shield Effectiveness"},
    {"effective_armor", "Weapon Armor Effectiveness"}, {"energy_per_shot", "Energy Per Shot"}, {"refire_rate", "Refire Rate"}};

// These are thousandths for the server.
bool isThousandths(const std::string& name)
{
    return name == "shield_recharge" || name == "effective_shields" || name == "effective_armor" || name == "refire_rate";
}

void tell(PlayerObject* player, const char* key)
{
    gMessageLib->SendSystemMessage(OutOfBand("reverse_engineering_tool", key), player);
}

int levelOf(Object* thing)
{
    return thing->hasAttribute(kLevel) ? atoi(thing->getAttribute<std::string>(kLevel).c_str()) : 0;
}

// What a part that was found fits into ("eng_0"); empty: it is none that can be analysed, ever.
std::string placeOf(Object* thing)
{
    const SpaceManager::Component* component = gSpaceManager->componentOf(thing);
    return component && !::common::analysisSkill(component->fits).empty() ? component->fits : "";
}

int skillFor(PlayerObject* player, const std::string& fits)
{
    return player->getSkillModValue(gSkillManager->getSkillModId(::common::analysisSkill(fits)));
}

std::string number(double value)
{
    char text[48];
    snprintf(text, sizeof(text), "%.2f", value);
    return text;
}

}  // namespace

//=============================================================================

void AnalysisTool::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    mRadialMenu->addItem(1, 0, radId_itemOpen, radAction_Default, "");
    mRadialMenu->addItem(2, 0, radId_serverMenu1, radAction_ObjCallback, "@sui:analyze_loot");
    mRadialMenu->addItem(3, 0, radId_examine, radAction_Default, "");
    mRadialMenu->addItem(4, 0, radId_itemDestroy, radAction_Default, "");
}

void AnalysisTool::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if(player && messageType == radId_serverMenu1)
    {
        PartAnalysis::Instance().begin(player, this);
        return;
    }
    Item::handleObjectMenuSelect(messageType, srcObject);
}

bool AnalysisTool::takes(PlayerObject* player, Object* thing)
{
    const std::string fits = placeOf(thing);
    const int level = levelOf(thing);
    const char* why = nullptr;
    if(fits.empty() || (!level && !thing->hasInternalAttribute("looted")))	// shipwrights' own parts have none
    {
        why = "not_a_component";
    }
    else if(!level)
    {
        why = "already_engineered";
    }
    else if(skillFor(player, fits) < level)
    {
        why = "not_skilled";
    }
    else if(!getObjects()->empty())
    {
        Object* other = gWorldManager->getObjectById(getObjects()->front());
        if(other && (placeOf(other) != fits || levelOf(other) != level))
        {
            why = "invalid";
        }
        else if(static_cast<int>(getObjects()->size()) >= level)
        {
            why = "too_many";
        }
    }
    if(why)
    {
        tell(player, why);
    }
    return !why;
}

//=============================================================================

PartAnalysis& PartAnalysis::Instance()
{
    static PartAnalysis instance;
    return instance;
}

std::vector<Item*> PartAnalysis::_parts(PlayerObject* player, AnalysisTool* tool) const
{
    std::vector<Item*> parts;
    if(!player->isConnected() || player->isDead() || player->isIncapacitated())
    {
        return parts;
    }
    if(!player->getInventory() || tool->getParentId() != player->getInventory()->getId() || player->getTrade()->isOffered(tool))
    {
        gMessageLib->SendSystemMessage(OutOfBand("error_message", "wrong_state"), player);
        return parts;
    }
    std::string fits;
    int level = 0;
    const char* why = nullptr;
    for(uint64 id : *tool->getObjects())
    {
        Item* part = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        const std::string its = part ? placeOf(part) : "";
        if(its.empty() || !levelOf(part))
        {
            why = "not_a_component";
            break;
        }
        if(parts.empty())
        {
            fits = its;
            level = levelOf(part);
        }
        else if(its != fits || levelOf(part) != level)
        {
            why = "invalid";
            break;
        }
        parts.push_back(part);
    }
    if(!why)
    {
        const int count = static_cast<int>(parts.size());
        why = !count || count < level ? "too_few" : count > level ? "too_many" : skillFor(player, fits) < level ? "level" : nullptr;
    }
    if(!why && !player->getInventory()->checkCapacity(1))
    {
        why = "invfull";
    }
    if(why)
    {
        tell(player, why);
        parts.clear();
    }
    return parts;
}

void PartAnalysis::begin(PlayerObject* player, AnalysisTool* tool)
{
    if(_parts(player, tool).empty())
    {
        return;
    }
    mTools[player->getId()] = tool->getId();
    gUIManager->createNewInputBox(this, "handleAnalysisName", "@reverse_engineering_tool:title2", "@reverse_engineering_tool:prompt2", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL,
                                  SUI_Window_InputBox, ::common::kLongestItemName);
}

void PartAnalysis::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : nullptr;
    auto asked = player ? mTools.find(player->getId()) : mTools.end();
    if(asked == mTools.end())
    {
        return;
    }
    AnalysisTool* tool = dynamic_cast<AnalysisTool*>(gWorldManager->getObjectById(asked->second));
    mTools.erase(asked);
    if(action == 0 && tool)
    {
        inputStr.convert(BSTRType_ANSI);
        _make(player, tool, ::common::CleanName(inputStr.getAnsi(), ::common::kLongestItemName));
    }
}

void PartAnalysis::_make(PlayerObject* player, AnalysisTool* tool, const std::string& name)
{
    const std::vector<Item*> parts = _parts(player, tool);	// it may be another load than before
    if(parts.empty())
    {
        return;
    }
    const int level = levelOf(parts.front());
    std::vector<std::map<std::string, double>> values;
    std::vector<uint64> ids;
    for(Item* part : parts)
    {
        std::map<std::string, double> its;
        for(const auto& value : kValues)
        {
            const BString key(value.first.c_str());
            if(part->hasAttribute(key))
            {
                its[value.first] = atof(part->getAttribute<std::string>(key).c_str());
            }
        }
        values.push_back(its);
        ids.push_back(part->getId());
    }

    Database* database = gWorldManager->getDatabase();
    std::string lines = "[", report;
    for(const ::common::AnalysedValue& value : ::common::analyseParts(values, level, placeOf(parts.front())))
    {
        const double shown = isThousandths(value.name) ? 0.001 : 1;
        lines += "{\"name\":\"" + value.name + "\",\"value\":\"" + number(value.result) + "\"},";
        report += "\\#FFFFFF Optimal " + std::string(kValues.at(value.name)) + ": " + number(value.best * shown) + "\nBonus Applied: " + std::to_string(value.bonus) + "%\n\\#00ff00 Final Output: "
            + number(value.result * shown) + "\n\n";
    }
    // without a level: it can't be analysed again
    lines += "{\"name\":\"crafter\",\"value\":\"" + std::string(player->getFirstName().getAnsi()) + "\"}]";

    // The new one looks like the first and needs the same certificate. It is made first: if that fails, he has his parts.
    const uint64 playerId = player->getId(), toolId = tool->getId(), inventoryId = player->getInventory()->getId();
    const std::string g = database->galaxy();
    database->executeAsyncSql("SELECT " + g + ".sf_LootedItemCreate(26, " + std::to_string(parts.front()->getItemType()) + ", " + std::to_string(inventoryId) + ", '" + database->escapeString(name)
        + "', 0, 0, '', '" + database->escapeString(lines) + "')", [playerId, toolId, ids, report, g, database] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        const int64 made = row && row->next() ? row->getInt64(1) : 0;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        AnalysisTool* tool = dynamic_cast<AnalysisTool*>(gWorldManager->getObjectById(toolId));
        bool there = made > 0 && player && player->getInventory() && tool;
        for(uint64 id : ids)
        {
            Object* part = gWorldManager->getObjectById(id);
            there = there && part && part->getParentId() == toolId;
        }
        if(!there)
        {
            LOG(WARNING) << "Analysis of " << ids.size() << " parts of player " << playerId << " came to nothing (" << made << ")";
            if(made > 0)
            {
                database->executeAsyncSql("DELETE i, a FROM " + g + ".items i LEFT JOIN " + g + ".item_attributes a ON a.item_id = i.id WHERE i.id = " + std::to_string(made));
            }
            return;
        }
        for(uint64 id : ids)
        {
            gContainerManager->deleteObject(gWorldManager->getObjectById(id), tool);
        }
        LOG(INFO) << "Player " << playerId << " made part " << made << " of " << ids.size() << " others";
        gObjectFactory->createIteminInventory(player->getInventory(), static_cast<uint64>(made), TanGroup_Item);
        tell(player, "improved");
        gUIManager->createNewMessageBox(&PartAnalysis::Instance(), "handleAnalysisReport", "@reverse_engineering_tool:title", report.c_str(), player);
    });
}
