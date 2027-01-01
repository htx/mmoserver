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

#include "DungeonManager.h"

#include <cinttypes>
#include <cmath>

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/logger.h"

#include "BuildingObject.h"
#include "ConversationManager.h"
#include "CraftingSession.h"
#include "CraftingSessionFactory.h"
#include "EntertainerManager.h"
#include "PlayerObject.h"
#include "TradeManager.h"
#include "WorldManager.h"

DungeonManager* DungeonManager::sInstance = nullptr;

DungeonManager* DungeonManager::Init(Database* database, uint32 zoneId)
{
    if(!sInstance)
    {
        sInstance = new DungeonManager(database, zoneId);
    }
    return sInstance;
}

DungeonManager::DungeonManager(Database* database, uint32 zoneId)
    : mDatabase(database)
    , mZoneId(zoneId)
{
    const std::string g = mDatabase->galaxy();
    DatabaseResult* result = mDatabase->executePrepared("SELECT b.id, b.x, b.z FROM " + g + ".dungeon_copies c INNER JOIN " + g + ".buildings b ON (b.id = c.building) WHERE b.planet_id = ? ORDER BY b.id",
                                                        {std::to_string(mZoneId)});
    if(!result)
    {
        return;	// without migration 392 there are none
    }
    while(result->getResultSet() && result->getResultSet()->next())
    {
        mCopies.insert(result->getResultSet()->getUInt64(1));
        mGrid.add(static_cast<float>(result->getResultSet()->getDouble(2)), static_cast<float>(result->getResultSet()->getDouble(3)));
    }
    mDatabase->destroyResult(result);
    if(!mCopies.empty())
    {
        LOG(WARNING) << mCopies.size() << " copies of dungeons here";
    }
}

BuildingObject* DungeonManager::copyAround(const Object* object) const
{
    if(mCopies.empty() || !object || !object->getParentId())
    {
        return nullptr;
    }
    BuildingObject* building = dynamic_cast<BuildingObject*>(const_cast<Object*>(object->getRootParent()));
    return building && mCopies.count(building->getId()) ? building : nullptr;
}

void DungeonManager::send(PlayerObject* player, uint32 planet, uint64 cell, const glm::vec3& place, float facing)
{
    if(!player || !player->isConnected() || planet == mZoneId)
    {
        return;
    }
    if(hasCopies())
    {
        // His time here is over, whatever he is at: he can't hold up those who come next.
        gTradeManager->abortTrade(player);
        gEntertainerManager->leaveImageDesign(player, true);
        if(player->getCraftingSession())
        {
            gCraftingSessionFactory->destroySession(player->getCraftingSession());
            player->setCraftingSession(nullptr);
        }
    }
    Journey journey;
    journey.planet = planet;
    journey.cell = cell;
    journey.place = place;
    journey.facing = facing;
    mJourneys[player->getId()] = journey;
    gMessageLib->sendClusterZoneTransferRequestByPosition(player, place, planet);
}

bool DungeonManager::transferApproved(PlayerObject* player, uint32 planet)
{
    const auto it = mJourneys.find(player->getId());
    if(it == mJourneys.end() || it->second.planet != planet)
    {
        return false;
    }
    const Journey journey = it->second;
    mJourneys.erase(it);
    LOG(INFO) << "Player " << player->getId() << " goes to planet " << planet << ", room " << journey.cell;
    gConversationManager->stopConversation(player, true);	// its window would come along
    gWorldManager->savePlayerSync(player->getAccountId(), false);
    mDatabase->destroyResult(mDatabase->executeSynchSql("UPDATE %s.characters SET parent_id = %" PRIu64 ", x = %f, y = %f, z = %f, oX = 0, oY = %f, oZ = 0, oW = %f, planet_id = %u WHERE id = %" PRIu64,
                              mDatabase->galaxy(), journey.cell, journey.place.x, journey.place.y, journey.place.z, std::sin(journey.facing / 2), std::cos(journey.facing / 2), planet, player->getId()));
    gMessageLib->sendClusterZoneTransferCharacter(player, planet);
    player->setConnectionState(PlayerConnState_LinkDead);
    gWorldManager->destroyObject(player);
    return true;
}

bool DungeonManager::transferDenied(PlayerObject* player)
{
    const auto it = mJourneys.find(player->getId());
    if(it == mJourneys.end())
    {
        return false;
    }
    LOG(WARNING) << "Player " << player->getId() << " stays: the zone of planet " << it->second.planet << " is not running";
    const double planet = it->second.planet;
    mJourneys.erase(it);
    gScriptEngine->raiseEvent(ScriptEvent("player_stays", player->getId()).set("planet", planet));
    return true;
}
