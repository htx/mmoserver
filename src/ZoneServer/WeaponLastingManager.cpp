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

#include "WeaponLastingManager.h"

#include <algorithm>
#include <array>
#include <cctype>
#include <sstream>

#include "LastingManager.h"
#include "PlayerObject.h"
#include "Weapon.h"
#include "WorldManager.h"
#include "Common/OutOfBand.h"
#include "Common/WeaponLasting.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

using ::common::WeaponLasting;

WeaponLastingManager*	WeaponLastingManager::mSingleton = nullptr;

namespace
{
const uint32 kSaveInterval = 10000;		// ms; what is lost at most if the zone is killed
const int kUses = 5;					// of WeaponLastingParts

// The attributes' keys, once: every hit asks for them.
const std::array<BString, 6>& keysOf(int place)
{
    static const auto keys = [] {
        std::array<std::array<BString, 6>, ::common::kWeaponLastings> all;
        for (int i = 0; i < ::common::kWeaponLastings; ++i)
        {
            for (size_t j = 0; j < 6; ++j)
            {
                all[i][j] = ::common::WeaponLastingKey(i, ::common::WeaponLastingParts()[j]).c_str();
            }
        }
        return all;
    }();
    return keys[place];
}

bool read(Weapon* weapon, int place, WeaponLasting& lasting)
{
    if (!weapon->hasAttribute(keysOf(place)[kUses]))
    {
        return false;
    }
    return ::common::ReadWeaponLasting(place, [weapon] (const std::string& name) {
        return weapon->hasAttribute(name.c_str()) ? weapon->getAttribute<std::string>(name.c_str()) : std::string();
    }, lasting);
}

// Its lines in the examine window.
void remove(Weapon* weapon, int place)
{
    for (const BString& key : keysOf(place))
    {
        weapon->getAttributeMap()->erase(key.getCrc());
        weapon->getAttributeOrder()->remove(key.getCrc());
    }
}
}

//=============================================================================

WeaponLastingManager::WeaponLastingManager(Database* database)
    : mDatabase(database)
{
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &WeaponLastingManager::_process), 7, kSaveInterval, NULL);
}

WeaponLastingManager* WeaponLastingManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new WeaponLastingManager(database);
    }
    return mSingleton;
}

//=============================================================================
//
// "Each successful hit on a target consumes one dot usage from the weapon" (swganh wiki, Poison). Weapons "will not stack with
// one another unless the weapon used are of different damage types" (the same): so the damage type is the source.
//

void WeaponLastingManager::hit(PlayerObject* player, Weapon* weapon, CreatureObject* target, uint32 xpType)
{
    for (int place = 0; place < ::common::kWeaponLastings; ++place)
    {
        WeaponLasting lasting;
        if (!read(weapon, place, lasting) || !LastingManager::canSuffer(target, lasting.kind))
        {
            continue;
        }
        LastingCause cause;
        cause.kind = lasting.kind;
        cause.bar = lasting.bar;
        cause.strength = lasting.strength;
        cause.seconds = static_cast<float>(lasting.seconds);
        cause.potency = lasting.potency;
        cause.xpType = xpType;
        cause.source = weapon->hasAttribute("cat_wpn_damage.wpn_damage_type") ? weapon->getAttribute<std::string>("cat_wpn_damage.wpn_damage_type") : "";
        cause.source.erase(std::remove_if(cause.source.begin(), cause.source.end(), [] (unsigned char c) { return !std::isalpha(c); }), cause.source.end());
        std::transform(cause.source.begin(), cause.source.end(), cause.source.begin(), [] (unsigned char c) { return static_cast<char>(std::tolower(c)); });
        cause.source = cause.source.empty() ? "weapon" : cause.source;

        gLastingManager->inflict(player, target, cause);

        ++mUsed[std::make_pair(weapon->getId(), place)];
        if (lasting.uses > 1)
        {
            weapon->setAttribute(keysOf(place)[kUses], std::to_string(lasting.uses - 1));
            continue;
        }
        remove(weapon, place);
        save();
        std::string kind = ::common::LastingKindNames()[static_cast<size_t>(lasting.kind)];
        kind[0] = static_cast<char>(std::tolower(static_cast<unsigned char>(kind[0])));
        // no text of the client fits
        gMessageLib->SendSystemMessage(L"The " + std::wstring(kind.begin(), kind.end()) + L" of your weapon is used up.", player);
        LOG(INFO) << "Weapon " << weapon->getId() << " of " << player->getId() << " has used up its " << kind;
    }
}

//=============================================================================

std::string WeaponLastingManager::_statement() const
{
    std::ostringstream sql;
    for (const auto& used : mUsed)
    {
        sql << (sql.tellp() > 0 ? ", " : "SELECT ") << mDatabase->galaxy() << ".sf_WeaponLastingUsed(" << used.first.first << "," << used.first.second << ","
            << used.second << ")";
    }
    return sql.str();
}

void WeaponLastingManager::save(std::function<void ()> then)
{
    const std::string sql = _statement();
    if (sql.empty())
    {
        if (then)
        {
            then();
        }
        return;
    }
    const auto told = mUsed;
    mUsed.clear();
    mDatabase->executeAsyncSql(sql, [this, told, then] (DatabaseResult* result) {
        if (!result || !result->getResultSet())
        {
            // next time then
            LOG(WARNING) << "The uses of " << told.size() << " weapons weren't saved";
            for (const auto& used : told)
            {
                mUsed[used.first] += used.second;
            }
        }
        if (then)
        {
            then();
        }
    });
}

void WeaponLastingManager::saveAndWait()
{
    const std::string sql = _statement();
    if (!sql.empty())
    {
        mUsed.clear();
        mDatabase->destroyResult(mDatabase->executePrepared(sql, {}));
    }
}

bool WeaponLastingManager::_process(uint64 callTime, void* ref)
{
    save();
    return true;
}
