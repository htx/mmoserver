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

#include "AccessFees.h"

#include "Bank.h"
#include "CellObject.h"
#include "Heightmap.h"
#include "HouseObject.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "RadialMenu.h"
#include "SkillEnums.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "VendorManager.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <cstdlib>
#include <ctime>

AccessFees* AccessFees::mSingleton = NULL;

namespace {
// how often it looks whose time is over, in milliseconds
const uint64 kWatchInterval = 3000;

const RadialIdentifier kMenu_Fee = radId_serverMenu8;

int64 seconds()
{
    return static_cast<int64>(time(NULL));
}

void tell(PlayerObject* player, const char* file, const std::string& key, int32 number = 0, const std::string& name = "")
{
    ::common::ProsePackage prose(file, key);
    prose.di_integer = number;
    prose.tt_custom_string = std::wstring(name.begin(), name.end());
    gMessageLib->SendSystemMessage(::common::OutOfBand(prose), player);
}

HouseObject* houseOf(const PlayerObject* player)
{
    CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
    return cell ? dynamic_cast<HouseObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
}

int32 number(const std::string& typed)
{
    return typed.empty() || typed.size() > 6 || typed.find_first_not_of("0123456789") != std::string::npos ? 0 : atoi(typed.c_str());
}
}

//=============================================================================

void AccessFees::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new AccessFees(database);
    }
}

AccessFees::AccessFees(Database* database) : mDatabase(database)
{
    const std::string db = std::string(mDatabase->galaxy()) + ".";
    // of houses that are gone, and of those whose time was over long ago
    mDatabase->executePreparedAsync("DELETE f FROM " + db + "structure_fees f LEFT JOIN " + db + "structures s ON (s.ID = f.structure_id) WHERE s.ID IS NULL", DatabaseParams(), [] (DatabaseResult*) {});
    mDatabase->executePreparedAsync("DELETE FROM " + db + "structure_access WHERE until < UNIX_TIMESTAMP() - 86400", DatabaseParams(), [] (DatabaseResult*) {});
    if (DatabaseResult* result = mDatabase->executePrepared("SELECT f.structure_id, f.fee, f.minutes, f.set_at FROM " + db + "structure_fees f INNER JOIN " + db
        + "structures s ON (s.ID = f.structure_id) WHERE s.zone = ?", {std::to_string(gWorldManager->getZoneId())}))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mFees[result->getResultSet()->getUInt64(1)] = Fee{result->getResultSet()->getInt(2), result->getResultSet()->getInt(3), result->getResultSet()->getInt64(4)};
        }
        mDatabase->destroyResult(result);
    }
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &AccessFees::_watch), 7, kWatchInterval, NULL);
    LOG(INFO) << "Access fees: " << mFees.size();
}

//=============================================================================

const AccessFees::Fee* AccessFees::_feeOf(uint64 house) const
{
    auto found = mFees.find(house);
    return found == mFees.end() || found->second.credits < 1 ? NULL : &found->second;
}

// Not its owner, nor who is on its admin or entry list, nor who has a vendor there; and only while it is public.
bool AccessFees::_mustPay(PlayerObject* player, HouseObject* house) const
{
    return house && house->getPublic() && _feeOf(house->getId()) && house->getOwner() != player->getId() && !house->hasAdminRights(player->getId()) && !house->hasVendorRights(player->getId())
        && !player->getCsrTag();
}

uint8 AccessFees::addToMenu(RadialMenu* menu, uint8 item, uint8 parent, PlayerObject* player, HouseObject* house) const
{
    // "This skill will allow you to put access fees on any house structure that you are the admin on" (guide to the merchant profession): Business I
    const bool his = house->getOwner() == player->getId() || house->hasAdminRights(player->getId());
    if (his && (_feeOf(house->getId()) || player->checkSkill(SMSkill_Artisan_Business_1)))
    {
        menu->addItem(item++, parent, kMenu_Fee, radAction_ObjCallback, _feeOf(house->getId()) ? "@player_structure:management_remove_turnstile" : "@player_structure:management_add_turnstile");
    }
    return item;
}

void AccessFees::menuChosen(PlayerObject* player, HouseObject* house)
{
    if (!house || !(house->getOwner() == player->getId() || house->hasAdminRights(player->getId())))
    {
        return;
    }
    if (_feeOf(house->getId()))
    {
        _set(player, house, 0, 0);
        return;
    }
    if (!player->checkSkill(SMSkill_Artisan_Business_1))
    {
        return;
    }
    if (!house->getPublic())
    {
        tell(player, "player_structure", "public_only");
        return;
    }
    // Reconstructed: one can't ask twice of those who have just paid, so as long as they may stay.
    auto last = mFees.find(house->getId());
    const int64 wait = last == mFees.end() ? 0 : last->second.setAt + last->second.minutes * 60 - seconds();
    if (wait > 0)
    {
        tell(player, "player_structure", "turnstile_wait", static_cast<int32>((wait + 59) / 60));
        return;
    }
    mGuests[player->getId()].house = house->getId();
    gUIManager->createNewInputBox(this, "accessFee", "@player_structure:access_fee_t", "@player_structure:access_fee", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Access_Fee, 5);
}

void AccessFees::_set(PlayerObject* player, HouseObject* house, int32 fee, int32 minutes)
{
    // taken away: how long it was for still counts for the next one
    Fee& now = mFees[house->getId()];
    if (fee)
    {
        now = Fee{fee, minutes, seconds()};
    }
    else
    {
        now.credits = 0;
    }
    mDatabase->executePreparedAsync(std::string("INSERT INTO ") + mDatabase->galaxy() + ".structure_fees (structure_id, fee, minutes, set_at) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE fee = VALUES(fee),"
        " minutes = VALUES(minutes), set_at = VALUES(set_at)", {std::to_string(house->getId()), std::to_string(now.credits), std::to_string(now.minutes), std::to_string(now.setAt)}, [] (DatabaseResult*) {});
    LOG(INFO) << "Access fee of " << house->getId() << ": " << fee << " for " << minutes << " minutes, by " << player->getId();
    const std::wstring words = fee ? L"Entering your structure costs " + std::to_wstring(fee) + L" credits for " + std::to_wstring(minutes) + L" minutes from now on." : std::wstring(L"The access fee has been removed.");
    gMessageLib->SendSystemMessage(words, player);
}

//=============================================================================

void AccessFees::entered(PlayerObject* player, BuildingObject* building, const glm::vec3& before)
{
    HouseObject* house = mFees.empty() ? NULL : dynamic_cast<HouseObject*>(building);
    if (!_mustPay(player, house))
    {
        return;
    }
    Guest& guest = mGuests[player->getId()];
    const bool known = guest.house == house->getId() && guest.until > seconds();
    guest.house = house->getId();
    guest.outside = before;
    if (known)
    {
        tell(player, "player/player_utility", "access_granted");
        return;
    }
    guest.until = 0;
    const uint64 who = player->getId();
    const uint64 where = house->getId();
    mDatabase->executePreparedAsync(std::string("SELECT IFNULL((SELECT a.until FROM ") + mDatabase->galaxy() + ".structure_access a WHERE a.structure_id = ? AND a.character_id = ?), 0),"
        " EXISTS (SELECT 1 FROM " + mDatabase->galaxy() + ".structure_admin_data d WHERE d.StructureID = ? AND d.PlayerID = ? AND d.AdminType = 'ENTRY')",
        {std::to_string(where), std::to_string(who), std::to_string(where), std::to_string(who)}, [this, who, where] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(who));
        HouseObject* house = player ? houseOf(player) : NULL;
        auto guest = mGuests.find(who);
        if (!house || house->getId() != where || guest == mGuests.end() || !result || !result->getResultSet() || !result->getResultSet()->next())
        {
            return;
        }
        const int64 until = result->getResultSet()->getInt64(1);
        if (result->getResultSet()->getInt(2))
        {
            return;
        }
        if (until > seconds())
        {
            guest->second.until = until;
            tell(player, "player/player_utility", "access_granted");
            return;
        }
        _putOut(player, house);
        _ask(player, house);
    });
}

void AccessFees::_putOut(PlayerObject* player, HouseObject* house)
{
    glm::vec3 place = mGuests[player->getId()].outside;
    if (mGuests[player->getId()].house != house->getId() || glm::distance(glm::vec2(place.x, place.z), glm::vec2(house->mPosition.x, house->mPosition.z)) > 64.0f || place == glm::vec3())
    {
        place = house->mPosition;
        place.y = gHeightmap ? gHeightmap->getHeight(place.x, place.z) : place.y;
    }
    player->updatePosition(0, place);
}

void AccessFees::_ask(PlayerObject* player, HouseObject* house)
{
    const Fee* fee = _feeOf(house->getId());
    if (!fee)
    {
        return;
    }
    mGuests[player->getId()].seen = fee->credits;
    gUIManager->createNewMessageBox(this, "accessPay", "@player_structure:access_fee_t", ("You must pay a fee of " + std::to_string(fee->credits) + " credits to enter this building. It lets you in for "
        + std::to_string(fee->minutes) + " minutes.\n\nDo you want to pay?").c_str(), player, SUI_Window_Access_Pay, SUI_MB_YESNO);
}

void AccessFees::_pay(PlayerObject* player, HouseObject* house)
{
    Inventory* inventory = player->getInventory();
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    Guest& guest = mGuests[player->getId()];
    const int32 fee = guest.seen;
    if (!inventory || !bank || inventory->getCredits() + static_cast<int64>(bank->credits()) < fee)
    {
        tell(player, "player/player_utility", "not_enough_money");
        return;
    }
    const int32 cash = inventory->getCredits();
    const int32 fromCash = std::min(cash, fee);
    int64 until = -1;
    // Somebody else can be at the owner's bank just then: the database undoes it all, and it is asked again.
    DatabaseResult* result = NULL;
    for (int i = 0; i < 3 && !result; ++i)
    {
        result = mDatabase->executePrepared(std::string("SELECT ") + mDatabase->galaxy() + ".sf_AccessPay(?, ?, ?, ?, ?)",
            {std::to_string(house->getId()), std::to_string(player->getId()), std::to_string(fee), std::to_string(fromCash), std::to_string(seconds())});
    }
    if (result)
    {
        until = result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : -1;
        mDatabase->destroyResult(result);
    }
    if (until == 0)
    {
        // another fee by now, or none
        _ask(player, house);
        return;
    }
    if (until < 0)
    {
        tell(player, "player/player_utility", "not_enough_money");
        return;
    }
    inventory->setCredits(cash - fromCash);
    gMessageLib->sendInventoryCreditsUpdate(player);
    if (fromCash < fee)
    {
        player->refreshBankCredits();
    }
    guest.house = house->getId();
    guest.until = until;
    if (PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(house->getOwner())))
    {
        owner->refreshBankCredits();
    }

    // as somebody's chat log of 2004 has it
    const uint64 who = player->getId();
    const Fee* now = _feeOf(house->getId());
    const std::wstring minutes = std::to_wstring(now ? now->minutes : 0);
    mDatabase->executePreparedAsync(std::string("SELECT firstname FROM ") + mDatabase->galaxy() + ".characters WHERE id = ?", {std::to_string(house->getOwner())}, [who, fee, minutes] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(who));
        if (player && player->isConnected())
        {
            const std::string owner = result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getString(1).c_str() : "the owner";
            tell(player, "base_player", "prose_pay_success", fee, owner);
            gMessageLib->SendSystemMessage(L"You may now access the building for " + minutes + L" minutes.", player);
        }
    });
}

//=============================================================================

bool AccessFees::_watch(uint64 callTime, void* ref)
{
    if (mFees.empty())
    {
        return true;
    }
    const int64 now = seconds();
    std::vector<PlayerObject*> over;
    for (const auto& guest : mGuests)
    {
        PlayerObject* player = guest.second.until && guest.second.until <= now ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(guest.first)) : NULL;
        if (player && player->isConnected() && houseOf(player) && houseOf(player)->getId() == guest.second.house && _mustPay(player, houseOf(player)))
        {
            over.push_back(player);
        }
    }
    for (PlayerObject* player : over)
    {
        HouseObject* house = houseOf(player);
        mGuests[player->getId()].until = 0;
        _putOut(player, house);
        tell(player, "player_structure", "turnstile_expire");
    }
    return true;
}

void AccessFees::leaves(uint64 player)
{
    mGuests.erase(player);
}

void AccessFees::forget(uint64 house)
{
    if (mFees.erase(house))
    {
        const std::string db = std::string(mDatabase->galaxy()) + ".";
        mDatabase->executePreparedAsync("DELETE FROM " + db + "structure_fees WHERE structure_id = ?", {std::to_string(house)}, [] (DatabaseResult*) {});
        mDatabase->executePreparedAsync("DELETE FROM " + db + "structure_access WHERE structure_id = ?", {std::to_string(house)}, [] (DatabaseResult*) {});
    }
}

//=============================================================================

void AccessFees::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    auto guest = player ? mGuests.find(player->getId()) : mGuests.end();
    HouseObject* house = guest == mGuests.end() ? NULL : dynamic_cast<HouseObject*>(gWorldManager->getObjectById(guest->second.house));
    if (action != 0 || !house || !player->isConnected() || player->isIncapacitated() || player->isDead())
    {
        return;
    }
    if (window->getWindowType() == SUI_Window_Access_Pay)
    {
        // from where he stands: before the door
        if (glm::distance(player->getWorldPosition(), house->mPosition) <= 64.0f)
        {
            _pay(player, house);
        }
        return;
    }

    if (!(house->getOwner() == player->getId() || house->hasAdminRights(player->getId())) || !house->getPublic() || !player->checkSkill(SMSkill_Artisan_Business_1))
    {
        return;
    }
    const int32 value = number(inputStr.getUtf8());
    if (window->getWindowType() == SUI_Window_Access_Fee)
    {
        if (value < 1 || value > gVendorManager->setting("access_fee_most", 50000))
        {
            gUIManager->createNewInputBox(this, "accessFee", "@player_structure:access_fee_t", "@player_structure:access_fee", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Access_Fee, 5);
            return;
        }
        guest->second.newFee = value;
        gUIManager->createNewInputBox(this, "accessTime", "@player_structure:access_time_t", "@player_structure:access_time", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Access_Time, 4);
    }
    else if (window->getWindowType() == SUI_Window_Access_Time && guest->second.newFee)
    {
        if (value < gVendorManager->setting("access_minutes_least", 15) || value > gVendorManager->setting("access_minutes_most", 2880))
        {
            gUIManager->createNewInputBox(this, "accessTime", "@player_structure:access_time_t", "@player_structure:access_time", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Access_Time, 4);
            return;
        }
        _set(player, house, guest->second.newFee, value);
        guest->second.newFee = 0;
    }
}
