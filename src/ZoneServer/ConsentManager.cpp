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

#include "ConsentManager.h"

#include <algorithm>
#include <cstring>
#include <sstream>
#include <vector>

#include <cppconn/resultset.h>

#include "PlayerObject.h"
#include "UIListBox.h"
#include "UIManager.h"
#include "WorldManager.h"
#include "Common/HealingOrder.h"
#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"

ConsentManager* ConsentManager::mSingleton = NULL;

namespace
{
// Nobody needs more, and each costs a row: our own choice.
const size_t kMost = 50;

std::string nameOf(PlayerObject* player)
{
    return player->getFirstName().getAnsi();
}

void say(PlayerObject* player, const char* table, const char* text, const std::string& to = "")
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(table, text, L"", L"", std::wstring(to.begin(), to.end())), player);
}

PlayerObject* inZone(const std::string& name)
{
    for (const auto& each : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* player = const_cast<PlayerObject*>(each.second);
        if (player && player->isConnected() && ::common::SmallLetters(nameOf(player)) == name)
        {
            return player;
        }
    }
    return NULL;
}

// "optionally, use commas to seperate several player names"; of "Mira Sunfall" the first name.
std::vector<std::string> firstNames(const std::string& typed)
{
    std::vector<std::string> names;
    std::istringstream all(typed);
    std::string one, name;
    while (std::getline(all, one, ',') && names.size() < kMost)
    {
        std::istringstream words(::common::SmallLetters(one));
        if (words >> name)
        {
            names.push_back(name);
        }
    }
    return names;
}
}

//=============================================================================

void ConsentManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new ConsentManager(database);
    }
}

void ConsentManager::load(PlayerObject* player)
{
    const uint64 playerId = player->getId();
    mDatabase->executePreparedAsync(std::string("SELECT c.consented_id, h.firstname FROM ") + mDatabase->galaxy() + ".character_consent c JOIN " + mDatabase->galaxy()
        + ".characters h ON h.id = c.consented_id WHERE c.character_id = ?", {std::to_string(playerId)}, [this, playerId] (DatabaseResult* result)
    {
        if (!gWorldManager->getObjectById(playerId))
        {
            return;
        }
        std::map<uint64, std::string>& given = mGiven[playerId];
        while (result && result->getResultSet() && result->getResultSet()->next())
        {
            given[result->getResultSet()->getUInt64(1)] = std::string(result->getResultSet()->getString(2));
        }
    });
}

bool ConsentManager::has(uint64 from, uint64 to) const
{
    const auto given = mGiven.find(from);
    return given != mGiven.end() && given->second.count(to);
}

//=============================================================================
//
// "a player must use the /consent command while having the recipient targeted. Alternatively players may enter the name ...
// Players may review who is on their consent list by using the /consent command without a paramater" (swganh wiki, Consent).
//

void ConsentManager::give(PlayerObject* player, const std::string& typed, uint64 targetId)
{
    const std::vector<std::string> names = firstNames(typed);
    std::vector<PlayerObject*> others;
    for (const std::string& name : names)
    {
        if (PlayerObject* other = inZone(name))
        {
            others.push_back(other);
        }
        else
        {
            gMessageLib->SendSystemMessage(L"There is nobody called " + std::wstring(name.begin(), name.end()) + L" here.", player);
        }
    }
    if (names.empty())
    {
        PlayerObject* target = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId));
        if (!target || target == player)
        {
            _list(player, false);
            return;
        }
        others.push_back(target);
    }
    std::map<uint64, std::string>& given = mGiven[player->getId()];
    for (PlayerObject* other : others)
    {
        if (other == player || given.size() >= kMost)
        {
            continue;
        }
        const bool fresh = given.emplace(other->getId(), nameOf(other)).second;
        say(player, "base_player", "prose_consent", nameOf(other));
        if (fresh)
        {
            mDatabase->executePreparedAsync(std::string("INSERT IGNORE INTO ") + mDatabase->galaxy() + ".character_consent (character_id, consented_id) VALUES (?, ?)",
                {std::to_string(player->getId()), std::to_string(other->getId())}, [] (DatabaseResult*) {});
            say(other, "base_player", "prose_got_consent", nameOf(player));
        }
    }
}

void ConsentManager::_take(PlayerObject* player, uint64 to)
{
    std::map<uint64, std::string>& given = mGiven[player->getId()];
    const auto found = given.find(to);
    if (found == given.end())
    {
        return;
    }
    say(player, "base_player", "prose_unconsent", found->second);
    if (PlayerObject* other = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(to)))
    {
        say(other, "base_player", "prose_lost_consent", nameOf(player));
    }
    given.erase(found);
    mDatabase->executePreparedAsync(std::string("DELETE FROM ") + mDatabase->galaxy() + ".character_consent WHERE character_id = ? AND consented_id = ?",
        {std::to_string(player->getId()), std::to_string(to)}, [] (DatabaseResult*) {});
}

void ConsentManager::take(PlayerObject* player, const std::string& typed)
{
    const std::vector<std::string> names = firstNames(typed);
    if (names.empty())
    {
        _list(player, true);
        return;
    }
    const std::map<uint64, std::string> given = mGiven[player->getId()];
    bool any = false;
    for (const auto& each : given)
    {
        if (std::find(names.begin(), names.end(), ::common::SmallLetters(each.second)) != names.end())
        {
            _take(player, each.first);
            any = true;
        }
    }
    if (!any)
    {
        say(player, "error_message", given.empty() ? "consent_to_empty" : "syntax_unconsent");
    }
}

void ConsentManager::_list(PlayerObject* player, bool chosen)
{
    BStringVector names;
    for (const auto& each : mGiven[player->getId()])
    {
        names.push_back(each.second.c_str());
    }
    if (names.empty())
    {
        say(player, "error_message", "consent_to_empty");
        return;
    }
    gUIManager->createNewListBox(this, chosen ? "unconsent" : "consent", "Consent", chosen ? "Whose consent do you want to revoke?" : "They have your consent.",
        names, player, SUI_Window_ListBox, chosen ? SUI_LB_OKCANCEL : SUI_LB_OK);
}

void ConsentManager::handleUIEvent(uint32 action, int32 element, BString, UIWindow* window)
{
    UIListBox* list = dynamic_cast<UIListBox*>(window);
    PlayerObject* player = window ? window->getOwner() : NULL;
    if (!list || !player || action != 0 || strcmp(window->getEventStr().getAnsi(), "unconsent") != 0 || element < 0
            || element >= static_cast<int32>(list->getDataItems()->size()))
    {
        return;
    }
    // by the name: the list may have changed meanwhile
    take(player, (*list->getDataItems())[element].getAnsi());
}

//=============================================================================
//
// /haveconsent: whether the one who is named or targeted has given his; without anybody, who has.
//

void ConsentManager::ask(PlayerObject* player, const std::string& typed, uint64 targetId)
{
    const std::vector<std::string> names = firstNames(typed);
    PlayerObject* other = names.empty() ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId)) : inZone(names.front());
    if (other && other != player)
    {
        say(player, "base_player", has(other->getId(), player->getId()) ? "haveconsent_true" : "haveconsent_false");
        return;
    }
    BStringVector from;
    for (const auto& each : mGiven)
    {
        PlayerObject* giver = each.second.count(player->getId()) ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(each.first)) : NULL;
        if (giver)
        {
            from.push_back(nameOf(giver).c_str());
        }
    }
    if (from.empty())
    {
        say(player, "error_message", "consent_from_empty");
        return;
    }
    gUIManager->createNewListBox(this, "haveconsent", "Consent", "You have their consent.", from, player);
}
