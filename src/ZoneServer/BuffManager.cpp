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

#include "BuffManager.h"

#include <algorithm>
#include <sstream>
#include <vector>

#include <cppconn/resultset.h>

#include "Buff.h"
#include "ForceManager.h"
#include "MedicManager.h"
#include "MissionManager.h"
#include "PlayerObject.h"
#include "Stomach.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

namespace {

double roll()
{
    return gRandom->getRand() / (RAND_MAX + 1.0);
}

} // namespace

//======================================================================================================================

BuffManager*	BuffManager::mSingleton = NULL;

//======================================================================================================================

BuffManager* BuffManager::Init(Database* database)
{
    if(!mSingleton)
    {
        mSingleton = new BuffManager(database);
    }
    return mSingleton;
}

//======================================================================================================================

void BuffManager::destroySingleton()
{
    delete mSingleton;
    mSingleton = NULL;
}

//======================================================================================================================

void BuffManager::schedule(CreatureObject* creature, Buff& buff)
{
    // Steps of five seconds: our own choice. Each tells the client the new maxima.
    const int64 kStep = 5000;
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    buff.due = buff.ends > now ? now + common::NextInDowner(buff.ends - now, buff.downer, kStep) : buff.ends;
    if(buff.sick)
    {
        buff.due = std::min(buff.due, buff.sick);
    }
    mDue.insert(std::make_tuple(buff.due, creature->getId(), buff.id));
}

//======================================================================================================================

uint64 BuffManager::sickAgain() const
{
    return static_cast<uint64>(gMedicManager->rules().sickAgain(roll(), roll()) * 1000);
}

//======================================================================================================================
//
// The buff may be over already, and its creature gone: they are looked for when it is time.
//

void BuffManager::process()
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    while(!mDue.empty() && std::get<0>(*mDue.begin()) <= now)
    {
        const auto due = *mDue.begin();
        mDue.erase(mDue.begin());
        if(CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(std::get<1>(due))))
        {
            creature->buffIsDue(std::get<2>(due), std::get<0>(due));
        }
    }
}

//======================================================================================================================

void BuffManager::ended(CreatureObject* creature, const Buff& buff, BuffEnd why)
{
    if(why == BuffEnd::Time && buff.family == kPerformanceTimer)
    {
        gMissionManager->missionCompleteEntertainer(dynamic_cast<PlayerObject*>(creature), buff.id);
    }
    gForceManager->buffEnded(creature, buff, why);
}

//======================================================================================================================

std::string BuffManager::saveStatement(PlayerObject* player) const
{
    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    std::vector<common::SavedBuff> saved;
    for(const Buff& buff : player->getBuffs())
    {
        if(!buff.saved)
        {
            continue;
        }
        common::SavedBuff one;
        one.family = buff.family;
        one.icon = buff.icon;
        one.strength = buff.strength;
        one.uses = buff.uses;
        one.left = static_cast<int64>(buff.ends) - static_cast<int64>(now);
        one.outlivesDeath = buff.outlivesDeath;
        one.amounts = buff.amounts;
        one.downer = buff.downer;
        // Not only a downer leaves a pool owing something: a radioactive sample does too.
        const bool takes = std::any_of(buff.amounts.begin(), buff.amounts.end(), [] (const auto& amount) { return amount.second < 0; });
        if(buff.downer.lasts || takes)
        {
            one.downer.owed = player->getOwed();
        }
        saved.push_back(one);
    }

    const std::string buffs = mDatabase->escapeString(common::WriteBuffs(saved));
    std::ostringstream sql;
    sql << "INSERT INTO " << mDatabase->galaxy() << ".character_condition (character_id, food, drink, buffs, saved_at) VALUES ("
        << player->getId() << "," << player->getStomach()->getFood() << "," << player->getStomach()->getDrink() << ",'" << buffs
        << "',UNIX_TIMESTAMP()) ON DUPLICATE KEY UPDATE"
        << " food=VALUES(food), drink=VALUES(drink), buffs=VALUES(buffs), saved_at=VALUES(saved_at)";
    return sql.str();
}

//======================================================================================================================

std::string BuffManager::loadStatement(uint64 playerId) const
{
    std::ostringstream sql;
    sql << "SELECT buffs, GREATEST(CAST(UNIX_TIMESTAMP() AS SIGNED) - saved_at, 0), food, drink FROM "
        << mDatabase->galaxy() << ".character_condition WHERE character_id=" << playerId;
    return sql.str();
}

//======================================================================================================================

void BuffManager::load(PlayerObject* player, DatabaseResult* result)
{
    std::vector<common::SavedBuff> saved;
    int64 away = 0;
    if(result && result->getResultSet() && result->getResultSet()->next())
    {
        saved = common::ReadBuffs(result->getResultSet()->getString(1).c_str());
        away = result->getResultSet()->getInt64(2) * 1000;
        player->getStomach()->restore(result->getResultSet()->getDouble(3), result->getResultSet()->getDouble(4), away / 1000.0);
    }

    const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
    std::vector<uint64> over;
    for(const common::SavedBuff& one : saved)
    {
        Buff buff;
        buff.family = one.family;
        buff.icon = one.icon;
        buff.strength = one.strength;
        buff.uses = one.uses;
        buff.outlivesDeath = one.outlivesDeath;
        buff.amounts = one.amounts;
        buff.downer = one.downer;
        buff.id = nextId();
        buff.ends = now + std::max<int64>(one.left - away, 0);
        player->restoreBuff(buff);
        if(one.left <= away)
        {
            over.push_back(buff.id);
        }
    }
    for(const common::SavedBuff& one : saved)
    {
        player->setOwed(one.downer.owed);
    }
    player->buffsRestored(over);
    if(!saved.empty())
    {
        LOG(INFO) << "Player " << player->getId() << " comes back after " << away / 1000 << " s with " << saved.size()
                  << " buffs, " << over.size() << " of them over";
    }
}
