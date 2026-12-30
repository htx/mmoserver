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
#include "StructureManager.h"

#include "Utils/logger.h"

#include "AccessFees.h"
#include "WorldConfig.h"
#include "Bank.h"
#include "PlayerStructureTerminal.h"
#include "FactoryFactory.h"
#include "nonPersistantObjectFactory.h"
#include "HarvesterObject.h"
#include "HouseObject.h"
#include "HouseSign.h"
#include "FactoryObject.h"
#include "Inventory.h"
#include "Datapad.h"
#include "ResourceContainer.h"
#include "ResourceManager.h"
#include "ResourceType.h"
#include "CurrentResource.h"
#include "ObjectFactory.h"
#include "ManufacturingSchematic.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "PlayerStructure.h"

#include "WorldManager.h"
#include "ContainerManager.h"
#include "RegionObject.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "Deed.h"
#include "StructureHeightmapAsyncContainer.h"
#include "Trade.h"
#include "TreasuryManager.h"
#include "VendorManager.h"
#include "Heightmap.h"

#include "Common/OutOfBand.h"
#include "Common/StructurePower.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Utils/rand.h"
#include "Utils/MathFunctions.h"
#include "SpatialIndexManager.h"

#include <algorithm>
#include <limits>
#include <memory>
#include <sstream>

#include <cppconn/resultset.h>
#include <glm/gtc/quaternion.hpp>

#include <cassert>

using ::common::OutOfBand;

bool						StructureManager::mInsFlag    = false;
StructureManager*			StructureManager::mSingleton  = NULL;


//======================================================================================================================

StructureManager::StructureManager(Database* database,MessageDispatch* dispatch)
{
    LOG(INFO) << "Beginning structure manager initialization";
    
    mBuildingFenceInterval = gWorldConfig->getConfiguration<uint16>("Zone_BuildingFenceInterval",(uint16)10000);
    //uint32 structureCheckIntervall = gWorldConfig->getConfiguration("Zone_structureCheckIntervall",(uint32)3600);
    uint32 structureCheckIntervall = gWorldConfig->getConfiguration<uint32>("Zone_structureCheckIntervall",(uint32)30);

    mDatabase = database;
    mMessageDispatch = dispatch;
    StructureManagerAsyncContainer* asyncContainer;

    // first of all, before anything is placed or spawned
    mPlaces.load(mDatabase, gWorldManager->getZoneId());

    // load our structure data
    //todo load buildings from building table and use appropriate stfs there
    //are harvesters on there too
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_LoadDeedData, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT sdd.StructureType, sdd.DeedType, sdd.SkillRequirement, s_td.object_string, s_td.lots_used, s_td.stf_name, s_td.stf_file, s_td.healing_modifier, s_td.repair_cost, s_td.fp_length, s_td.fp_width, s_td.planetMask from %s.structure_deed_data sdd INNER JOIN %s.structure_type_data s_td ON sdd.StructureType = s_td.type",mDatabase->galaxy(),mDatabase->galaxy());

    //items
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_LoadstructureItem, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT sit.structure_id, sit.cell, sit.item_type , sit.relX, sit.relY, sit.relZ, sit.dirX, sit.dirY, sit.dirZ, sit.dirW, sit.tan_type, it.object_string, it.stf_name, it.stf_file from %s.structure_item_template sit INNER JOIN %s.item_types it ON (it.id = sit.item_type) WHERE sit.tan_type = %u",mDatabase->galaxy(),mDatabase->galaxy(),TanGroup_Item);

    //statics
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_LoadstructureItem, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT sit.structure_id, sit.cell, sit.item_type , sit.relX, sit.relY, sit.relZ, sit.dirX, sit.dirY, sit.dirZ, sit.dirW, sit.tan_type, st.object_string, st.name, st.file from %s.structure_item_template sit INNER JOIN %s.static_types st ON (st.id = sit.item_type) WHERE sit.tan_type = %u",mDatabase->galaxy(),mDatabase->galaxy(),TanGroup_Static);


    //terminals
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_LoadstructureItem, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT sit.structure_id, sit.cell, sit.item_type , sit.relX, sit.relY, sit.relZ, sit.dirX, sit.dirY, sit.dirZ, sit.dirW, sit.tan_type, tt.object_string, tt.name, tt.file from %s.structure_item_template sit INNER JOIN %s.terminal_types tt ON (tt.id = sit.item_type) WHERE sit.tan_type = %u",mDatabase->galaxy(),mDatabase->galaxy(),TanGroup_Terminal);

    // house signs (KNOWN_ISSUES #30)
    loadHouseSigns();

    // load our NoBuildRegions
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_NoBuildRegionData, 0);
    mDatabase->executeProcedureAsync(this,asyncContainer,"CALL %s.sp_PlanetNoBuildRegions", mDatabase->galaxy());

    //=========================
    //check regularly the harvesters - they might have been turned off by the db, harvesters without condition might need to be deleted
    //do so every hour if no other timeframe is set
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this,&StructureManager::_handleStructureDBCheck),7,structureCheckIntervall*1000,NULL);
    
    LOG(INFO) << "Structure Manager initialization complete";
}


//======================================================================================================================
StructureManager::~StructureManager()
{
    mInsFlag = false;
    delete(mSingleton);

}
//======================================================================================================================
StructureManager*	StructureManager::Init(Database* database, MessageDispatch* dispatch)
{
    if(!mInsFlag)
    {
        mSingleton = new StructureManager(database,dispatch);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;

}

//======================================================================================================================

void StructureManager::loadHouseSigns()
{
    std::stringstream sql;
    sql << "SELECT s.object_string, h.sign_template, h.x, h.y, h.z, h.heading FROM "
        << mDatabase->galaxy() << ".house_sign_placement h INNER JOIN " << mDatabase->galaxy()
        << ".structure_type_data s ON (s.type = h.structure_type)";
    mDatabase->executeAsyncSql(sql, [this] (DatabaseResult* result) {
        if(!result || !result->getResultSet())
        {
            LOG(WARNING) << "House signs: no house_sign_placement table (has migration 022 run?)";
            return;
        }
        std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
        while(rows->next())
        {
            HouseSignPlacement placement;
            placement.signTemplate = rows->getString(2);
            placement.offset = glm::vec3(static_cast<float>(rows->getDouble(3)), static_cast<float>(rows->getDouble(4)), static_cast<float>(rows->getDouble(5)));
            placement.heading = static_cast<float>(rows->getDouble(6));
            mHouseSigns[std::string(rows->getString(1))] = placement;
        }

        if(DatabaseResult* signs = mDatabase->executePrepared(std::string("SELECT structure_id, sign FROM ") + mDatabase->galaxy() + ".structure_signs", DatabaseParams()))
        {
            while(signs->getResultSet() && signs->getResultSet()->next())
            {
                mShopSigns[signs->getResultSet()->getUInt64(1)] = signs->getResultSet()->getInt(2);
            }
            mDatabase->destroyResult(signs);
        }
        if(DatabaseResult* rebates = mDatabase->executePrepared(std::string("SELECT structure_id FROM ") + mDatabase->galaxy() + ".structure_rebates", DatabaseParams()))
        {
            while(rebates->getResultSet() && rebates->getResultSet()->next())
            {
                mRebates.insert(rebates->getResultSet()->getUInt64(1));
            }
            mDatabase->destroyResult(rebates);
        }

        // Houses that entered the world before this arrived.
        ObjectIDList* structures = gWorldManager->getStructureList();
        uint32 houses = 0;
        for(uint64 id : *structures)
        {
            if(HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(id)))
            {
                ++houses;
                spawnHouseSign(house);
            }
        }
        LOG(INFO) << "House signs: " << mHouseSigns.size() << " house types; " << houses << " houses already loaded";
    });
}

//=======================================================================================================================
// The sign stands at its house type's offset, turned with the house, and
// shows the house's name. It is not saved: it is made again whenever the
// house enters the world.

void StructureManager::spawnHouseSign(HouseObject* house)
{
    if(!house || house->getSign())
    {
        return;
    }
    if(mHouseSigns.empty())
    {
        // Not loaded yet: loadHouseSigns puts it up when it arrives.
        return;
    }
    auto it = mHouseSigns.find(std::string(house->getModelString().getAnsi()));
    if(it == mHouseSigns.end())
    {
        LOG(INFO) << "House signs: no sign for house " << house->getId() << " (" << house->getModelString().getAnsi() << ")";
        return;
    }
    const HouseSignPlacement& placement = it->second;
    auto shop = mShopSigns.find(house->getId());

    TangibleObject* sign = new HouseSign();
    sign->setId(gWorldManager->getRandomNpId());
    sign->setParentId(0);
    sign->setModelString(shop == mShopSigns.end() ? placement.signTemplate.c_str() : ("object/tangible/sign/player/shared_shop_sign_s0" + std::to_string(shop->second) + ".iff").c_str());
    sign->setName("sign");
    sign->setNameFile("sign_name");
    sign->setCustomName(house->getCustomName().getAnsi());
    sign->setMaxCondition(1000);
    sign->setStatic(true);

    sign->mPosition = house->mPosition + (house->mDirection * placement.offset);
    sign->mDirection = house->mDirection * glm::angleAxis(glm::radians(placement.heading), glm::vec3(0.0f, 1.0f, 0.0f));

    gWorldManager->addObject(sign, true);
    gSpatialIndexManager->createInWorld(sign);
    house->setSign(sign);
    LOG(INFO) << "House signs: sign " << sign->getId() << " for house " << house->getId()
              << " (" << house->getModelString().getAnsi() << ") at " << sign->mPosition.x << ", " << sign->mPosition.z
              << "; house at " << house->mPosition.x << ", " << house->mPosition.z;
}

//=======================================================================================================================
// "Management grants you the use of a new sign for housing structures" (guide to the merchant profession): one with each box, of the client's four. The mod is shop_sign.

bool StructureManager::mayChangeSign(PlayerObject* player, HouseObject* house) const
{
    return house && (house->getOwner() == player->getId() || house->hasAdminRights(player->getId())) && mHouseSigns.count(house->getModelString().getAnsi())
        && (player->getSkillModValue(SMod_shop_sign) > 0 || mShopSigns.count(house->getId()));
}

void StructureManager::askSign(PlayerObject* player, HouseObject* house)
{
    if(!mayChangeSign(player, house))
    {
        return;
    }
    BStringVector rows;
    rows.push_back("House Sign");
    for(int32 i = 1; i <= std::min<int32>(player->getSkillModValue(SMod_shop_sign), 4); ++i)
    {
        rows.push_back(("@player_structure:shop_sign" + std::to_string(i)).c_str());
    }
    gUIManager->createNewListBox(house, "structureSign", "@player_structure:changesign_title", "@player_structure:changesign_prompt", rows, player, SUI_Window_Structure_Sign, SUI_LB_OKCANCEL, house->getId());
}

void StructureManager::changeSign(PlayerObject* player, HouseObject* house, int32 element)
{
    if(!mayChangeSign(player, house) || element < 0 || element > std::min<int32>(player->getSkillModValue(SMod_shop_sign), 4))
    {
        return;
    }
    const std::string id = std::to_string(house->getId());
    if(element)
    {
        mShopSigns[house->getId()] = element;
        mDatabase->executePreparedAsync(std::string("INSERT INTO ") + mDatabase->galaxy() + ".structure_signs (structure_id, sign) VALUES (?, ?) ON DUPLICATE KEY UPDATE sign = VALUES(sign)", {id, std::to_string(element)}, [] (DatabaseResult*) {});
    }
    else
    {
        mShopSigns.erase(house->getId());
        mDatabase->executePreparedAsync(std::string("DELETE FROM ") + mDatabase->galaxy() + ".structure_signs WHERE structure_id = ?", {id}, [] (DatabaseResult*) {});
    }
    reloadHouseSign(house);
}

//=======================================================================================================================
// Reads the house type's sign placement again, then puts the sign up again:
// renaming a house does this, so a placement changed in the database can be
// tried without restarting the zone.

void StructureManager::reloadHouseSign(HouseObject* house)
{
    const uint64 houseId = house->getId();
    const std::string model = house->getModelString().getAnsi();
    std::stringstream sql;
    sql << "SELECT h.sign_template, h.x, h.y, h.z, h.heading FROM "
        << mDatabase->galaxy() << ".house_sign_placement h INNER JOIN " << mDatabase->galaxy()
        << ".structure_type_data s ON (s.type = h.structure_type) WHERE s.object_string = '" << model << "'";
    mDatabase->executeAsyncSql(sql, [this, houseId, model] (DatabaseResult* result) {
        if(result && result->getResultSet() && result->getResultSet()->next())
        {
            std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
            HouseSignPlacement placement;
            placement.signTemplate = rows->getString(1);
            placement.offset = glm::vec3(static_cast<float>(rows->getDouble(2)), static_cast<float>(rows->getDouble(3)), static_cast<float>(rows->getDouble(4)));
            placement.heading = static_cast<float>(rows->getDouble(5));
            mHouseSigns[model] = placement;
        }
        if(HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(houseId)))
        {
            removeHouseSign(house);
            spawnHouseSign(house);
        }
    });
}

//=======================================================================================================================

void StructureManager::removeHouseSign(HouseObject* house)
{
    if(!house || !house->getSign())
    {
        return;
    }
    TangibleObject* sign = house->getSign();
    house->setSign(NULL);
    gSpatialIndexManager->RemoveObjectFromWorld(sign);
    gWorldManager->destroyObject(sign);
}

//=======================================================================================================================

void StructureManager::Shutdown()
{

}


//=======================================================================================================================
// after altering a structures permission list we will update the permissions of the players
// on the structures KnownObjectsList
//

void StructureManager::updateKownPlayerPermissions(PlayerStructure* structure)
{
    HouseObject* house = dynamic_cast<HouseObject*>(structure);
    if(!house)    {
        LOG(WARNING) << "Structure is not a HouseObject";
        return;
    }

	//get all players in range and alter their permissionlists
	PlayerObjectSet resultSet;

	gSpatialIndexManager->getPlayersInRange(structure,&resultSet, true);
	PlayerObjectSet::iterator it = resultSet.begin();

	while(it != resultSet.end())	{
		PlayerObject* player = dynamic_cast<PlayerObject*>(*it);
		
		if(player)	{
			house->checkCellPermission(player);
		}
		it++;
	}
}

//=======================================================================================================================
//checks for a name on a permission list
//=======================================================================================================================
void StructureManager::checkNameOnPermissionList(uint64 structureId, uint64 playerId, BString name, BString list, StructureAsyncCommand command)
{
    // A city's own buildings are the mayor's to destroy, and that is all: "You can no longer use structure related slash commands in civic buildings" (publish 5).
    HouseObject* civic = gPlayerCities ? dynamic_cast<HouseObject*>(gWorldManager->getObjectById(structureId)) : NULL;
    if(civic && gPlayerCities->civicKind(civic) && command.Command != Structure_Command_CellEnter && command.Command != Structure_Command_CellEnterDenial)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if(!player)
        {
            return;
        }
        // "Gardens have the ability to be renamed" (swganh wiki)
        const std::string kind = gPlayerCities->civicKind(civic)->kind;
        const bool garden = kind.find("garden") != std::string::npos;
        if(command.Command == Structure_Command_Destroy)
        {
            gPlayerCities->destroyCivic(player, civic);
            return;
        }
        if(command.Command != Structure_Command_ViewStatus && !(garden && command.Command == Structure_Command_RenameStructure))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "civic_structure_alert"), player);
            return;
        }
    }

    StructureManagerAsyncContainer* asyncContainer;

    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Check_Permission, 0);

    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;
    asyncContainer->command = command;
    snprintf(asyncContainer->name, sizeof(asyncContainer->name), "%s", name.getAnsi());

    mDatabase->executePreparedAsync(this, asyncContainer,
        std::string("SELECT ") + mDatabase->galaxy() + ".sf_CheckPermissionList(" + std::to_string(structureId) + ", ?, ?)",
        {name.getAnsi(), list.getAnsi()});


    // 0 is Name on list
    // 1 name doesnt exist
    // 2 name not on list
    // 3 Owner
}


//=======================================================================================================================
//removes a name from a permission list
//=======================================================================================================================
void StructureManager::removeNamefromPermissionList(uint64 structureId, uint64 playerId, BString name, BString list)
{
    StructureManagerAsyncContainer* asyncContainer;

    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Remove_Permission, 0);
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;
    snprintf(asyncContainer->name, sizeof(asyncContainer->name), "%s", name.getAnsi());

    mDatabase->executePreparedAsync(this, asyncContainer,
        std::string("SELECT ") + mDatabase->galaxy() + ".sf_RemovePermissionList(" + std::to_string(structureId) + ", ?, ?)",
        {name.getAnsi(), list.getAnsi()});

    // 0 is sucess
    // 1 name doesnt exist
    // 2 name not on list
    // 3 Owner cannot be removed
}



//=======================================================================================================================
//adds a name to a permission list
//=======================================================================================================================
void StructureManager::addNametoPermissionList(uint64 structureId, uint64 playerId, BString name, BString list)
{
    //we have shown that we are on the admin list, so the name we proposed now will get added

    StructureManagerAsyncContainer* asyncContainer;

    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Add_Permission, 0);
    
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;
    snprintf(asyncContainer->name, sizeof(asyncContainer->name), "%s", name.getAnsi());

    mDatabase->executePreparedAsync(this, asyncContainer,
        std::string("SELECT ") + mDatabase->galaxy() + ".sf_AddPermissionList(" + std::to_string(structureId) + ", ?, ?)",
        {name.getAnsi(), list.getAnsi()});


    // 0 is sucess
    // 1 name doesnt exist
    // 2 name already on list


}



//=======================================================================================================================
//handles callbacks of db creation of items
//=======================================================================================================================
void StructureManager::getDeleteStructureMaintenanceData(uint64 structureId, uint64 playerId)
{
    // load our structures maintenance data
    // that means the maintenance attribute and the energy attribute

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_UpdateAttributes, 0);
    mDatabase->executeSqlAsync(this,asyncContainer, "(SELECT \'power\', sa.value FROM %s.structure_attributes sa WHERE sa.structure_id = %" PRIu64 " AND sa.attribute_id = 384) UNION (SELECT \'maintenance\'	, sa.value FROM structure_attributes sa WHERE sa.structure_id = %" PRIu64 " AND sa.attribute_id = 382)  ",mDatabase->galaxy(),structureId, structureId);


    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;
    asyncContainer->command.Command = Structure_Command_Destroy;

    //382 = examine_maintenance
    //384 = examine_power
}


//======================================================================================================================
//looks up the data for a specific deed
//======================================================================================================================

StructureDeedLink* StructureManager::getDeedData(uint32 type)
{
    DeedLinkList::iterator it = mDeedLinkList.begin();
    //bool found = false;
    while(it != mDeedLinkList.end())
    {
        if ((*it)->item_type == type )
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

// "You must have Efficiency IV: Structures, to place a merchant tent!" What belongs to cities: PlayerCityManager.
bool StructureManager::mayPlaceKind(PlayerObject* player, const std::string& model) const
{
    if(model.find("/shared_player_merchant_tent_") != std::string::npos && player->getSkillModValue(SMod_private_place_merchant_tent) <= 0)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "place_merchant_tent"), player);
        return false;
    }
    return true;
}

bool StructureManager::isForThisPlanet(const StructureDeedLink* data) const
{
    return (data->placementMask >> gWorldManager->getZoneId()) & 1;
}

//======================================================================================================================
// returns true when we are NOT within 25m of a campregion!!
// so that camps are not to close to each other

bool StructureManager::checkCampRadius(PlayerObject* player)
{
    return !gSpatialIndexManager->findRegionNear(player->getWorldPosition(), Region_Camp, 25.0f);
}

//======================================================================================================================
//returns true when we are NOT within 5m of a city
//======================================================================================================================

bool StructureManager::checkCityRadius(PlayerObject* player)
{
    return !gSpatialIndexManager->findRegionNear(player->getWorldPosition(), Region_City, 5.0f);
}

//======================================================================================================================
//returns true when we are within a camp
//======================================================================================================================

bool StructureManager::checkinCamp(PlayerObject* player)
{
    return gSpatialIndexManager->findRegionAt(player->getWorldPosition(), Region_Camp) != nullptr;
}
//======================================================================================================================
//override
//returns true if we're in a no build region
bool StructureManager::checkNoBuildRegion(PlayerObject* player)
{
    if (checkNoBuildRegion(player->mPosition) /*||!checkCityRadius(player)*/)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("faction_perk", "no_build_area"), player);
        return true;
    }

    return false;
}
//======================================================================================================================
//returns true if we're in a no build region
//======================================================================================================================
bool StructureManager::checkNoBuildRegion(const glm::vec3& vec3)
{
    NoBuildRegionList* regionList = gStructureManager->getNoBuildRegionList();
    NoBuildRegionList::iterator it = regionList->begin();
    while(it != regionList->end())
    {
        if (gWorldManager->getZoneId() == (*it)->planet_id)
        {
            float pX = vec3.x;
            float pZ = vec3.z;
            float rX = (*it)->mPosition.x;
            float rZ = (*it)->mPosition.z;

            float height = (*it)->height;
            float width = (*it)->width;
            float radiusSq = (*it)->mRadiusSq;

            // are we a circle
            if ((*it)->isCircle)
            {
                // formula, we do it this way to avoid the costly square root
                if ((((pX - rX)*(pX - rX)) + ((pZ - rZ)*(pZ - rZ))) <= radiusSq)
                {
                    return true;
                }
            }
            else
            {
                // this is a rectangle region.

                // Convert the player position to a vec 2.
                glm::vec2 player_position(vec3.x, vec3.z);
                glm::vec2 region_center(rX, rZ);

                if (IsPointInRectangle(player_position, region_center, width, height)) {
                    return true;
                }
            }
        }
        ++it;
    }
    return false;
}

bool StructureManager::nearNoBuildRegion(const glm::vec3& position, float margin)
{
    const glm::vec2 point(position.x, position.z);
    for (const auto& region : *getNoBuildRegionList())
    {
        if (gWorldManager->getZoneId() != region->planet_id)
        {
            continue;
        }
        const glm::vec2 centre(region->mPosition.x, region->mPosition.z);
        if (region->isCircle
            ? glm::distance(point, centre) <= std::sqrt(static_cast<float>(region->mRadiusSq)) + margin
            : IsPointInRectangle(point, centre, region->width + 2.0f * margin, region->height + 2.0f * margin))
        {
            return true;
        }
    }
    return false;
}
//=========================================================================================0
// gets the code to confirm structure destruction
//
BString StructureManager::getCode()
{
    int8	serial[12],chance[9];
    bool	found = false;
    uint8	u;

    for(uint8 i = 0; i < 6; i++)
    {
        while(!found)
        {
            found = true;
            u = static_cast<uint8>(static_cast<double>(gRandom->getRand()) / (RAND_MAX + 1.0f) * (122.0f - 48.0f) + 48.0f);

            //only 1 to 9 or a to z
            if(u >57)
                found = false;

            if(u < 48)
                found = false;

        }
        chance[i] = u;
        found = false;
    }
    chance[6] = 0;

    sprintf(serial,"%s",chance);

    return(BString(serial));
}

//======================================================================================================================
//
// What would be lost if the structure were destroyed now, as the client's text that asks
// to take it out first (player_structure); empty if nothing. The database is asked, not only the
// zone: a factory's hoppers are loaded when somebody opens them, and a harvester's are
// filled by the ChatServer. What the zone knows comes first, for what is still being
// written.
//
std::string StructureManager::whatIsLeftIn(PlayerStructure* structure)
{
	if(BuildingObject* building = dynamic_cast<BuildingObject*>(structure))
	{
		for(Object* object : building->getAllCellChilds())
		{
			TangibleObject* tangible = dynamic_cast<TangibleObject*>(object);
			if(tangible && (tangible->getTangibleGroup() == TanGroup_Item || tangible->getTangibleGroup() == TanGroup_ResourceContainer || tangible->getTangibleGroup() == TanGroup_Container))
				return "clear_building_for_delete";
		}
	}

	if(FactoryObject* factory = dynamic_cast<FactoryObject*>(structure))
	{
		TangibleObject* input = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(factory->getIngredientHopper()));
		TangibleObject* output = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(factory->getOutputHopper()));

		if(factory->getManSchemID())
			return "remove_schematic_for_delete";
		if(input && input->getObjects()->size())
			return "clear_input_hopper_for_delete";
		if(output && output->getObjects()->size())
			return "clear_output_hopper_for_delete";
	}

	// Less than a unit of a resource can't be taken out of a harvester.
	const std::string db = mDatabase->galaxy();
	const std::string id = std::to_string(structure->getId());
	const std::string inCells = " x INNER JOIN " + db + ".structure_cells c ON (c.id = x.parent_id) WHERE c.parent_id = " + id + ")";
	const std::string inHopper = " x INNER JOIN " + db + ".items h ON (h.id = x.parent_id) WHERE h.parent_id = " + id + " AND h.item_type = ";
	std::stringstream sql;
	sql << "SELECT CASE"
		<< " WHEN EXISTS (SELECT 1 FROM " << db << ".items" << inCells
		<< " OR EXISTS (SELECT 1 FROM " << db << ".resource_containers" << inCells
		<< " OR EXISTS (SELECT 1 FROM " << db << ".containers" << inCells
		<< " OR EXISTS (SELECT 1 FROM " << db << ".persistent_npcs n INNER JOIN " << db << ".structure_cells c ON (c.id = n.parentId) WHERE c.parent_id = " << id << ")"
		<< " OR EXISTS (SELECT 1 FROM " << db << ".vendors WHERE structure_id = " << id << " AND state < 3)"
		<< " THEN 'clear_building_for_delete'"
		<< " WHEN EXISTS (SELECT 1 FROM " << db << ".factories WHERE ID = " << id << " AND ManSchematicID <> 0) THEN 'remove_schematic_for_delete'"
		<< " WHEN EXISTS (SELECT 1 FROM " << db << ".items" << inHopper << "2773) OR EXISTS (SELECT 1 FROM " << db << ".resource_containers" << inHopper << "2773) THEN 'clear_input_hopper_for_delete'"
		<< " WHEN EXISTS (SELECT 1 FROM " << db << ".items" << inHopper << "2774) OR EXISTS (SELECT 1 FROM " << db << ".resource_containers" << inHopper << "2774) THEN 'clear_output_hopper_for_delete'"
		<< " WHEN EXISTS (SELECT 1 FROM " << db << ".harvesters WHERE ID = " << id << " AND active <> 0) THEN 'destroy_deactivate_first'"
		<< " WHEN EXISTS (SELECT 1 FROM " << db << ".harvester_resources WHERE ID = " << id << " AND quantity >= 1) THEN 'destroy_empty_hopper'"
		<< " ELSE '' END";

	// what can't be asked isn't destroyed
	std::string answer = "structure_destroy_failed";
	if(DatabaseResult* result = mDatabase->executeSynchSql("%s", sql.str().c_str()))
	{
		if(result->getResultSet() && result->getResultSet()->next())
			answer = result->getResultSet()->getString(1);
		mDatabase->destroyResult(result);
	}

	if(!answer.empty())
		LOG(INFO) << "Structure " << structure->getId() << " isn't destroyed: " << answer;
	return answer;
}

//======================================================================================================================
//
// Handle deletion of destroyed Structures / building fences and other stuff
//

bool StructureManager::_handleStructureObjectTimers(uint64 callTime, void* ref)
{
	//iterate through all harvesters to delete
	ObjectIDList* objectList = gStructureManager->getStrucureDeleteList();
	ObjectIDList::iterator it = objectList->begin();

	while(it != objectList->end())
	{
		PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById((*it)));

		if(!structure)
		{
			DLOG(INFO) << "StructureManager::_handleStructureObjectTimers: No structure";
			it = objectList->erase(it);
			continue;
		}


		if(structure->getTTS()->todo == ttE_Delete)
		{
			// he may have left the zone since he confirmed it
			PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById( structure->getTTS()->playerId ));

			// he may have handed it over since: it is somebody else's now
			if(structure->getTTS()->playerId != structure->getOwner())
			{
				structure->toggleStateOff(PlayerStructureState_Destroy);
				it = objectList->erase(it);
				continue;
			}

			// Something can have been put into it since. From here on nothing can: it
			// is gone before the zone does anything else.
			const std::string left = whatIsLeftIn(structure);
			if(!left.empty())
			{
				if(player)
				{
					gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", left), player);
				}
				structure->toggleStateOff(PlayerStructureState_Destroy);
				it = objectList->erase(it);
				continue;
			}

			if(structure->canRedeed())
			{	
				Inventory* inventory	= player ? dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)) : NULL;
				if(!inventory || !inventory->checkSlots(1))
				{
					// No place for the deed, or nobody to ask: the structure
					// stays, and can be destroyed another time.
					if(inventory)
					{
						gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "inventory_full"), player);
					}
					structure->toggleStateOff(PlayerStructureState_Destroy);
					it = objectList->erase(it);
					continue;
				}

				//update the deeds attributes and set the new owner id (owners inventory = characterid +1)
				StructureManagerAsyncContainer asyncContainer(Structure_UpdateStructureDeed, 0);
				asyncContainer.mPlayerId	= structure->getOwner();
				asyncContainer.mStructureId	= structure->getId();
				DatabaseResult* result = mDatabase->executeSynchSql("SELECT %s.sf_DefaultHarvesterUpdateDeed(%" PRIu64 ",%" PRIu64 ")", mDatabase->galaxy(), structure->getId(), structure->getOwner()+1);
				if(!result)
				{
					// the structure stays, and can be destroyed another time
					gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "deed_reclaimed_failed"), player);
					structure->toggleStateOff(PlayerStructureState_Destroy);
					it = objectList->erase(it);
					continue;
				}

				_HandleStructureRedeedCallBack(&asyncContainer, result);
				mDatabase->destroyResult(result);
				gPlayerCities->look();
				it = objectList->erase(it);
				continue;

			}
			else
			//delete the deed
			{

				if(player)
				{
					gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "structure_destroyed"), player);
				}
				
				//deletes the deed
				int8 sql[200];
				sprintf(sql,"DELETE FROM %s.items WHERE parent_id = %" PRIu64 " AND item_family = 15",mDatabase->galaxy(),structure->getId());
				mDatabase->executeSqlAsync(NULL,NULL,sql);
				
				gObjectFactory->deleteObjectFromDB(structure);
				
				const uint64 ownerId = structure->getOwner();

				gSpatialIndexManager->RemoveObjectFromWorld(structure);
				gWorldManager->destroyObject(structure);	// frees it
				
				UpdateCharacterLots(ownerId);
				gPlayerCities->look();

				it = objectList->erase(it);
				continue;
			}
		}

		if(structure->getTTS()->todo == ttE_BuildingFence)
		{
			if(Anh_Utils::Clock::getSingleton()->getLocalTime() < structure->getTTS()->projectedTime)
			{
				DLOG(INFO) << "StructureManager::_handleStructureObjectTimers: intervall to short - delayed";
				break;
			}

			//gLogger->log(LogManager::DEBUG,"StructureManager::_handleStructureObjectTimers: building fence");

			PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById( structure->getTTS()->playerId ));
			PlayerStructure* fence = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(structure->getTTS()->buildingFence));

			if(!fence)
			{
				DLOG(INFO) << "StructureManager::_handleStructureObjectTimers: No fence";
				it = objectList->erase(it);
				continue;
				return false;
			}

			//destroy the fence
			gSpatialIndexManager->RemoveObjectFromWorld(fence);
			gWorldManager->destroyObject(fence);

			//create the structure in the world
			gSpatialIndexManager->createInWorld(structure);
			if(HouseObject* house = dynamic_cast<HouseObject*>(structure))
			{
				spawnHouseSign(house);
				gPlayerCities->raise(house);
			}

			//send the EMail, unless the owner has left meanwhile
			if(player)
			{
				gMessageLib->sendConstructionComplete(player,structure);
			}

			/*
			if(structure->getPlayerStructureFamily() == PlayerStructure_House)
			{
				float x,y,z;
				x = structure->mPosition.x+7;
				y = structure->mPosition.y+1;
				z = structure->mPosition.z+7;
				PlayerStructure* sign = gNonPersistantObjectFactory->requestBuildingSignObject(x,y,z,player,"sign","sign_name",structure->getCustomName());
				HouseObject* house = dynamic_cast<HouseObject*>(structure);
				house->setSign(sign);
			}
			*/
			

		}


		it = objectList->erase(it);
	
	}

	return (false);
}


//=======================================================================================================================
//handles callback of altering the hopper Permission list
//

void StructureManager::OpenStructureHopperList(uint64 structureId, uint64 playerId)
{
    // load our structures Admin data
    //

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Hopper_Permission_Data, 0);
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;

    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT c.firstname FROM %s.structure_admin_data sad  "
            "INNER JOIN %s.characters c ON (sad.PlayerID = c.ID)where sad.StructureID = %" PRIu64 " AND sad.AdminType like 'HOPPER'",
            mDatabase->galaxy(),mDatabase->galaxy(),structureId);
}

//=======================================================================================================================
//handles callback of altering the admin list
//

void StructureManager::OpenStructureAdminList(uint64 structureId, uint64 playerId)
{
    // load our structures Admin data
    //

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Admin_Permission_Data, 0);
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;

    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT c.firstname FROM %s.structure_admin_data sad  "
        "INNER JOIN %s.characters c ON (sad.PlayerID = c.ID)where sad.StructureID = %" PRIu64 " AND sad.AdminType like 'ADMIN'",
        mDatabase->galaxy(),mDatabase->galaxy(),structureId);

}

//=======================================================================================================================
//handles callback of altering the admin list
//

void StructureManager::OpenStructureEntryList(uint64 structureId, uint64 playerId)
{
    // load our structures Admin data
    //

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Entry_Permission_Data, 0);
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;

    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT IFNULL(c.firstname, CONCAT('guild:', g.abbreviation)) FROM %s.structure_admin_data sad "
        "LEFT JOIN %s.characters c ON (sad.PlayerID = c.ID) LEFT JOIN %s.guilds g ON (sad.PlayerID = g.id) "
        "WHERE sad.StructureID = %" PRIu64 " AND sad.AdminType LIKE 'Entry' AND (c.ID IS NOT NULL OR g.id IS NOT NULL)",
        mDatabase->galaxy(),mDatabase->galaxy(),mDatabase->galaxy(),structureId);

}


//=======================================================================================================================
//handles callback of altering the admin list
//

void StructureManager::OpenStructureBanList(uint64 structureId, uint64 playerId)
{
    // load our structures Admin data
    //

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Ban_Permission_Data, 0);
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;

    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT IFNULL(c.firstname, CONCAT('guild:', g.abbreviation)) FROM %s.structure_admin_data sad "
        "LEFT JOIN %s.characters c ON (sad.PlayerID = c.ID) LEFT JOIN %s.guilds g ON (sad.PlayerID = g.id) "
        "WHERE sad.StructureID = %" PRIu64 " AND sad.AdminType LIKE 'BAN' AND (c.ID IS NOT NULL OR g.id IS NOT NULL)",
        mDatabase->galaxy(),mDatabase->galaxy(),mDatabase->galaxy(),structureId);


}


//=======================================================================================================================
//handles callback of altering the vendor list
//

void StructureManager::OpenStructureVendorList(uint64 structureId, uint64 playerId)
{
    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_Query_Vendor_Permission_Data, 0);
    asyncContainer->mStructureId = structureId;
    asyncContainer->mPlayerId = playerId;

    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT c.firstname FROM %s.structure_admin_data sad  "
        "INNER JOIN %s.characters c ON (sad.PlayerID = c.ID)where sad.StructureID = %" PRIu64 " AND sad.AdminType like 'VENDOR'",
        mDatabase->galaxy(),mDatabase->galaxy(),structureId);

}


//=======================================================================================================================
//processes a succesfull PermissionList verification
//=======================================================================================================================

void StructureManager::processVerification(StructureAsyncCommand command, bool owner)
{
	PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.PlayerId));

	if(!player)
	{
		DLOG(INFO) << "StructureManager::processVerification : No Player";
		return;
	}

	switch(command.Command)
	{

		case Structure_Command_CellEnterDenial:
		{
			//our structure is public
			//we just queried the ban list
			//make sure were not the owner, however
			if(owner)
			{
				//building->updateCellPermissions(player,true);
				return;
			}

			BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!building)
			{
				DLOG(INFO) << "StructureManager::processVerification : No building (Structure_Command_CellEnterDenial) ";
				return;
			}
			//now send cell permission update to the player

			building->updateCellPermissions(player,false);
		
		}
		break;

		case Structure_Command_CellEnter:
		{
			//we just queried the access list as the structure is private
			//owner and everyone on entry and admin list may enter
			
			BuildingObject* building = dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!building)
			{
				DLOG(INFO) << "StructureManager::processVerification : No building (Structure_Command_CellEnter) ";
				return;
			}
			//now send cell permission update to the player

			building->updateCellPermissions(player,true);
		
		}
		break;

		case Structure_Command_Privacy:
		{
			HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!house)
			{
				DLOG(INFO) << "StructureManager::processVerification : No Player Building ";
				return;
			}
			//set to private
			if(house->getPublic())
			{
				// "The tent is meant to be a public building so you cannot make it private" (guide to the merchant profession)
				if(std::string(house->getModelString().getAnsi()).find("_merchant_tent_") != std::string::npos)
				{
					gMessageLib->SendSystemMessage(L"A merchant tent is always open to the public.",player);
					return;
				}
				if(gVendorManager->isInside(house))
				{
					gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","vendor_no_private"),player);
					return;
				}

				mDatabase->executeSqlAsync(0,0,"UPDATE %s.houses h SET h.private = 0 WHERE h.ID = %" PRIu64 "",mDatabase->galaxy(),command.StructureId);
				house->setPublic(false);
				gAccessFees->forget(house->getId());
				gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","structure_now_private"),player);
				updateKownPlayerPermissions(house);
				return;
			}

			house->setPublic(true);
			gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","structure_now_public"),player);
			mDatabase->executeSqlAsync(0,0,"UPDATE %s.houses h SET h.private = 1 WHERE h.ID = %" PRIu64 "",mDatabase->galaxy(),command.StructureId);
			updateKownPlayerPermissions(house);
		}
		break;

		
		case Structure_Command_StopFactory:
		{
			FactoryObject* factory = dynamic_cast<FactoryObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!factory)
			{
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_StopFactory) ";
				return;
			}

			gMessageLib->SendSystemMessage(L"You stop manufacturing items", player);
			_switchFactory(factory, false);

		}
		break;

		case Structure_Command_StartFactory:
		{
			FactoryObject* factory = dynamic_cast<FactoryObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!factory)
			{
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_AccessInHopper) ";
				return;
			}

			//is a schematic installed?
			if(!factory->getManSchemID())
			{
				gMessageLib->SendSystemMessage(L"You need to add a schematic before you can start producing items.", player);
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_AccessInHopper) ";
				return;
			}

			switchOn(factory, player);

		}
		break;

		case Structure_Command_AccessOutHopper:
		{
		 	FactoryObject* factory = dynamic_cast<FactoryObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!factory)
			{
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_AccessInHopper) ";
				return;
			}

			Item* outHopper = dynamic_cast<Item*>(gWorldManager->getObjectById(factory->getOutputHopper()));
			if(!outHopper)
			{
				DLOG(INFO) << "StructureManager::processVerification : No outHopper (Structure_Command_AccessInHopper) ";
				return;
			}

			//create the outputhoppers contents


			gContainerManager->registerPlayerToContainer(outHopper,player);
			

			gFactoryFactory->upDateHopper(factory,factory->getOutputHopper(),player->getClient(),factory);
			return;


		}
		break;

		case Structure_Command_AccessInHopper:
		{
			FactoryObject* factory = dynamic_cast<FactoryObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!factory)
			{
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_AccessInHopper) ";
				return;
			}

			//send the hopper as tangible if we havnt done that already ...
			Item* inHopper = dynamic_cast<Item*>(gWorldManager->getObjectById(factory->getIngredientHopper()));
			if(!inHopper)
			{
				DLOG(INFO) << "StructureManager::processVerification : No inHopper (Structure_Command_AccessInHopper) ";
				return;
			}

			//now register the hopper with the player who opened it
			gContainerManager->registerPlayerToContainer(inHopper,player);


			gFactoryFactory->upDateHopper(factory,factory->getIngredientHopper(),player->getClient(),factory);
			return;
		
		}
		break;

		case Structure_Command_RemoveSchem:
		{
			FactoryObject* factory = dynamic_cast<FactoryObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!factory)
			{
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_AddSchem) ";
				return;
			}

			//do we have a schematic that needs to be put back into the inventory???

			if(!factory->getManSchemID())
			{
				//nothing to do for us
				return;
			}

			//return the old schematic to the Datapad
			Datapad* datapad			= player->getDataPad();
			//Inventory*	inventory	= dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
			
			if(!datapad->getCapacity())	{
				gMessageLib->SendSystemMessage(::common::OutOfBand("manf_station","schematic_not_removed"),player);
				return;
			}
			
			//change the ManSchems Owner ID and load it into the datapad
			gObjectFactory->requestTanoNewParent(datapad,factory->getManSchemID() ,datapad->getId(),TanGroup_ManufacturingSchematic);
			// A factory without a schematic can't run: stop it as Stop
			// Manufacturing does (it kept showing as running before).
			mDatabase->executeSqlAsync(0,0,"UPDATE %s.factories SET ManSchematicID = 0, active = 0 WHERE ID = %" PRIu64 "",mDatabase->galaxy(),command.StructureId);

			// "Schematic %TT has been removed from the station": its name
			BString custom = factory->getSchematicCustomName();
			custom.convert(BSTRType_Unicode16);
			const std::wstring schematicCustomName = custom.getLength() ? std::wstring(custom.getUnicode16()) : std::wstring();

			//finally reset the schem ID in the factory
			factory->setManSchemID(0);
			if(factory->getActive())
			{
				factory->setActive(false);
				gMessageLib->SendUpdateFactoryWorkAnimation(factory);
			}
			gMessageLib->SendSystemMessage(::common::OutOfBand("manf_station", "schematic_removed",
				0, "", "", L"",
				0, factory->getSchematicFile().getAnsi(), factory->getSchematicName().getAnsi(), schematicCustomName), player);
			
		}
		break;

		case Structure_Command_AddSchem:
		{
			FactoryObject* factory = dynamic_cast<FactoryObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!factory)	{
				gMessageLib->SendSystemMessage(::common::OutOfBand("manf_station","schematic_not_added"),player);
				DLOG(INFO) << "StructureManager::processVerification : No Factory (Structure_Command_AddSchem) ";
				return;
			}

			// It can have left his datapad since the window was opened. The
			// window only offers what fits; what comes back is only what the
			// client says.
			ManufacturingSchematic* offered = player->getDataPad()->getManufacturingSchematicById(command.SchematicId);
			if(factory->getManSchemID() != command.SchematicId && (!offered || !fitsFactory(factory, offered)))
			{
				gMessageLib->SendSystemMessage(::common::OutOfBand("manf_station","schematic_not_added"),player);
				return;
			}

			//do we have a schematic that needs to be put back into the inventory???

			if(factory->getManSchemID())
			{
				if(factory->getManSchemID() == command.SchematicId)
				{
					//nothing to do for us
					return;
				}

				//first return the old schematic to the Datapad
				Datapad* datapad			= player->getDataPad();
				//Inventory*	inventory	= dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
				
				//change the ManSchems Owner ID and load it into the datapad
				gObjectFactory->requestTanoNewParent(datapad,factory->getManSchemID() ,datapad->getId(),TanGroup_ManufacturingSchematic);
		
			}

			
			PlayerObject* player	= dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.PlayerId));
			Datapad* datapad			= player->getDataPad();
			
			TangibleObject* tO = dynamic_cast<TangibleObject*>(datapad->getManufacturingSchematicById(command.SchematicId));
			factory->setManSchemID(command.SchematicId);

			// The schematic's name, for the message below; read it before the
			// datapad lets go of the schematic.
			const std::string schematicNameFile = tO->getNameFile().getAnsi();
			const std::string schematicName = tO->getName().getAnsi();
			BString custom = tO->getCustomName();
			custom.convert(BSTRType_Unicode16);
			const std::wstring schematicCustomName = custom.getLength() ? std::wstring(custom.getUnicode16()) : std::wstring();
			
			//link the schematic to the factory in the db
			mDatabase->executeSqlAsync(0,0,"UPDATE %s.factories SET ManSchematicID = %" PRIu64 " WHERE ID = %" PRIu64 "",mDatabase->galaxy(),command.SchematicId,command.StructureId);
			mDatabase->executeSqlAsync(0,0,"UPDATE %s.items SET parent_id = %" PRIu64 " WHERE ID = %" PRIu64 "",mDatabase->galaxy(),command.StructureId,command.SchematicId);
			
			//remove the schematic from the player
			

			datapad->removeManufacturingSchematic(command.SchematicId);
			gMessageLib->sendDestroyObject(command.SchematicId,player);

			
			// "Schematic %TT has been inserted into the station": TT is the
			// schematic's name (its custom name if it has one).
			gMessageLib->SendSystemMessage(common::OutOfBand("manf_station", "schematic_added",
				0, "", "", L"",
				0, schematicNameFile, schematicName, schematicCustomName), player);
			//gMessageLib->sendSystemMessage(player,
			
			//remove the added Manufacturing schematic
			datapad->removeManufacturingSchematic(command.SchematicId);

		}
		break;

		case Structure_Command_AccessSchem:
		{
			PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));

			StructureManagerAsyncContainer* asyncContainer = new StructureManagerAsyncContainer(Structure_UpdateAttributes,player->getClient());
			asyncContainer->mStructureId	= command.StructureId;
			asyncContainer->mPlayerId		= command.PlayerId;
			asyncContainer->command			= command;
			mDatabase->executeSqlAsync(this,asyncContainer,
				 "		(SELECT \'schematicCustom\', i.customName FROM %s.factories f INNER JOIN %s.items i ON (i.id = f.ManSchematicID) WHERE f.ID = %" PRIu64 ")"
				 "UNION (SELECT \'schematicName\', it.stf_name FROM %s.factories f INNER JOIN %s.items i ON (i.id = f.ManSchematicID) INNER JOIN %s.item_types it ON (i.item_type = it.id) WHERE f.ID = %" PRIu64 ")"
				 "UNION (SELECT \'schematicFile\', it.stf_file FROM %s.factories f INNER JOIN %s.items i ON (i.id = f.ManSchematicID) INNER JOIN %s.item_types it ON (i.item_type = it.id) WHERE f.ID = %" PRIu64 ")",
				mDatabase->galaxy(),mDatabase->galaxy(),command.StructureId,
                mDatabase->galaxy(),mDatabase->galaxy(),mDatabase->galaxy(),command.StructureId,
                mDatabase->galaxy(),mDatabase->galaxy(),mDatabase->galaxy(),command.StructureId);
			
		}
		break;

		case Structure_Command_ViewStatus:
		{
			PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
			
			//the structure might have been deleted between the last and the current refresh
			if(!structure)	{
				gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","no_valid_structurestatus"),player);
				return;
			}
			if(player->getTargetId() != structure->getId())
			{
				PlayerStructureTerminal* terminal = dynamic_cast<PlayerStructureTerminal*>(gWorldManager->getObjectById(player->getTargetId()));
				if(!terminal||(terminal->getStructure() != command.StructureId))	{
					gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","changed_structurestatus"),player);
					return;
				}
			}

			//read the relevant attributes in then display the status page
			StructureManagerAsyncContainer* asyncContainer = new StructureManagerAsyncContainer(Structure_UpdateAttributes,player->getClient());
			asyncContainer->mStructureId	= command.StructureId;
			asyncContainer->mPlayerId		= command.PlayerId;
			asyncContainer->command			= command;
			
			mDatabase->executeSqlAsync(this,asyncContainer,
				            "(SELECT \'name\', c.firstname  FROM %s.characters c WHERE c.id = %" PRIu64 ")"
				            "UNION (SELECT \'power\', sa.value FROM %s.structure_attributes sa WHERE sa.structure_id = %" PRIu64 " AND sa.attribute_id = 384)"
				            "UNION (SELECT \'maintenance\', sa.value FROM %s.structure_attributes sa WHERE sa.structure_id = %" PRIu64 " AND sa.attribute_id = 382) ",
                            mDatabase->galaxy(),structure->getOwner(),
                            mDatabase->galaxy(),command.StructureId,
                            mDatabase->galaxy(),command.StructureId);


			
		}
		break;

		case Structure_Command_DepositPower:
		{
			PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
			// generators have no power pool
			if(!structure || !structure->getPowerConsumption())
				return;

			StructureManagerAsyncContainer* asyncContainer = new StructureManagerAsyncContainer(Structure_UpdateAttributes,player->getClient());
			asyncContainer->mStructureId	= command.StructureId;
			asyncContainer->mPlayerId		= command.PlayerId;
			asyncContainer->command			= command;
			mDatabase->executeSqlAsync(this,asyncContainer,
				"(SELECT \'power\', sa.value FROM %s.structure_attributes sa WHERE sa.structure_id = %" PRIu64 " AND sa.attribute_id = 384)"
				,mDatabase->galaxy(),structure->getId());
		}
		break;

		case Structure_Command_PayMaintenance:
		{
			PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));

			StructureManagerAsyncContainer* asyncContainer = new StructureManagerAsyncContainer(Structure_UpdateAttributes,player->getClient());
			asyncContainer->mStructureId	= command.StructureId;
			asyncContainer->mPlayerId		= command.PlayerId;
			asyncContainer->command			= command;
			mDatabase->executeSqlAsync(this,asyncContainer,"(SELECT \'maintenance\', sa.value FROM %s.structure_attributes sa WHERE sa.structure_id = %" PRIu64 " AND sa.attribute_id = 382)"
														 " UNION (SELECT \'condition\', s.condition FROM %s.structures s WHERE s.id = %" PRIu64 ")",
                                                         mDatabase->galaxy(),structure->getId(),
                                                         mDatabase->galaxy(),structure->getId());
		}
		break;

		// a variable amount of one resource in the hopper
		case Structure_Command_RetrieveResource:
		case Structure_Command_DiscardResource:
		{
			_emptyHopper(command);
		}
		break;

		case Structure_Command_GetResourceData:
		{
			_loadHopper(command.StructureId, command.PlayerId, [] (HarvesterObject* harvester, PlayerObject* player) {
				gMessageLib->sendHarvesterResourceData(harvester,player);
				gMessageLib->sendBaselinesHINO_7(harvester,player);
			});
		}
		break;

		case Structure_Command_DiscardHopper:
		{
			if(!dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(command.StructureId)))
				return;

			std::stringstream sql;
			sql << "SELECT " << mDatabase->galaxy() << ".sf_DiscardHopper(" << command.StructureId << ")";
			mDatabase->executeAsyncSql(sql, [this, command] (DatabaseResult*) {
				_loadHopper(command.StructureId, command.PlayerId, [] (HarvesterObject* harvester, PlayerObject* player) {
					gMessageLib->SendHarvesterHopperUpdate(harvester,player);
				});
			});
		}
		break;

		case Structure_Command_OperateHarvester:
		{
			HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(command.StructureId));
			if(harvester)
				gMessageLib->sendOperateHarvester(harvester,player);
		}
		return;

		case Structure_Command_SelectResource:
		{
			HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(command.StructureId));
			if(harvester)
				_selectResource(harvester, command.ResourceId, player);
		}
		return;

		case Structure_Command_StartHarvester:
		{
			HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(command.StructureId));
			if(!harvester)
				return;

			Resource* resource = gResourceManager->getResourceById(harvester->getCurrentResource());
			if(!resource || !resource->getCurrent())
			{
				gMessageLib->SendSystemMessage(::common::OutOfBand("ui","res_activatedwithoutresource"),player);

				// one that has run out: the client still shows it as chosen
				if(harvester->getCurrentResource())
				{
					harvester->setCurrentResource(0);
					harvester->setCurrentExtractionRate(0.0f);
					gMessageLib->sendCurrentResourceUpdate(harvester,player);
					gMessageLib->sendCurrentExtractionRate(harvester,player);
				}
				_switchHarvester(harvester, false);
				return;
			}

			switchOn(harvester, player);
		}
		return;

		case Structure_Command_StopHarvester:
		{
			HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(command.StructureId));
			if(harvester)
				_switchHarvester(harvester, false);
		}
		return;

		case Structure_Command_RenameStructure:
		{
			if(owner)
			{
				PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
				createRenameStructureBox(player, structure);
			}
			else	{
				gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","rename_must_be_owner"),player);
			}
			
		}
		return;

		case Structure_Command_TransferStructure:
		{
			if(owner)
				gStructureManager->TransferStructureOwnership(command);
			else	{
				gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","not_owner"),player);
			}
			
		}
		return;

		case Structure_Command_Destroy: 
		{		
			if(owner)
			{
				// asked again when it goes (_handleStructureObjectTimers)
				PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
				const std::string left = structure ? whatIsLeftIn(structure) : "";
				if(!left.empty())
				{
					gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", left), player);
					return;
				}

				gStructureManager->getDeleteStructureMaintenanceData(command.StructureId, command.PlayerId);
			}
			else	{
				gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure","destroy_must_be_owner"),player);
			}
			
			
		}
		break;

		case Structure_Command_PermissionBan:
		{
			player->setStructurePermissionId(command.StructureId);
			OpenStructureBanList(command.StructureId, command.PlayerId);
		}
		break;

		case Structure_Command_PermissionEntry:
		{
			player->setStructurePermissionId(command.StructureId);
			OpenStructureEntryList(command.StructureId, command.PlayerId);
		}
		break;

		case Structure_Command_PermissionAdmin:
		{
			player->setStructurePermissionId(command.StructureId);
			OpenStructureAdminList(command.StructureId, command.PlayerId);

		}
		break;

		case Structure_Command_PermissionVendor:
		{
			player->setStructurePermissionId(command.StructureId);
			OpenStructureVendorList(command.StructureId, command.PlayerId);

		}
		break;

		case Structure_Command_PermissionHopper:
		{
			player->setStructurePermissionId(command.StructureId);
			OpenStructureHopperList(command.StructureId, command.PlayerId);

		}
		break;

		case Structure_Command_AddPermission:
		{
			//make sure we do not add ourselves to the ban list

			addNametoPermissionList(command.StructureId, command.PlayerId, command.PlayerStr, command.List);

		}
		break;

		case Structure_Command_RemovePermission:
		{

			removeNamefromPermissionList(command.StructureId, command.PlayerId, command.PlayerStr, command.List);
	
		}
	
	}
}


//=======================================================================================================================
// Its owner hands a structure over. Whether it is still his and the receiver has lots for it
// is part of the statement that does it. One after the other: a receiver is always in this
// zone, and of two at the same moment the first counts.
//=======================================================================================================================

void StructureManager::TransferStructureOwnership(StructureAsyncCommand command)
{
    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(command.StructureId));
    if(!structure)
    {
        return;
    }
    PlayerObject* donor = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.PlayerId));
    // "Structures will no longer be transferable to players who are banned from the city" (update notes of 16 November 2004)
    if(gPlayerCities->isBannedAt(command.RecipientId, structure->mPosition))
    {
        if(donor)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("city/city", "cant_transfer_to_city_banned"), donor);
        }
        return;
    }
    // "A commercial structure may be transferred to another player at any time, provided the player qualifies to own the building" (guide to player cities, 26 Feb 2005)
    HouseObject* place = dynamic_cast<HouseObject*>(structure);
    const common::CityStructureKind* placeKind = place ? gPlayerCities->kindOf(place->getHouseFamily()) : NULL;
    PlayerObject* heir = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.RecipientId));
    if(placeKind && (!heir || heir->getSkillModValue(placeKind->mod) <= 0))
    {
        if(donor && heir)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_able_to_own", 0, heir->getId(), 0), donor);
        }
        return;
    }
    if(structure->checkStatesEither(PlayerStructureState_Destroy))
    {
        // its owner confirmed it a moment ago: he would get the deed, and the other one nothing
        if(PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(command.PlayerId)))
        {
            gMessageLib->SendSystemMessage(L"That structure is being destroyed.", owner);
        }
        return;
    }
    mTransfers.push_back(command);
    if(mTransfers.size() == 1)
    {
        _transferNext(true);
    }
}

uint32 StructureManager::_lotsBeingPlaced(uint64 playerId) const
{
    uint32 lots = 0;
    for(const auto& placing : mPlacing)
    {
        if(placing.second.first == playerId)
        {
            lots += placing.second.second;
        }
    }
    return lots;
}

void StructureManager::_transferNext(bool again)
{
    const StructureAsyncCommand& command = mTransfers.front();
    // without those of what he is placing just now
    const uint32 maxLots = gWorldConfig->getConfiguration<uint32>("Player_Max_Lots",(uint32)10);
    const uint32 lots = maxLots - std::min(maxLots, _lotsBeingPlaced(command.RecipientId));
    const std::string db = mDatabase->galaxy();
    mDatabase->executePreparedAsync("UPDATE " + db + ".structures s INNER JOIN " + db + ".structure_type_data t ON (t.type = s.type)"
        " INNER JOIN (SELECT IFNULL(SUM(ot.lots_used), 0) AS lots FROM " + db + ".structures o INNER JOIN " + db + ".structure_type_data ot ON (ot.type = o.type) WHERE o.owner = ?) used"
        " SET s.owner = ? WHERE s.ID = ? AND s.owner = ? AND used.lots + t.lots_used <= ?",
        { std::to_string(command.RecipientId), std::to_string(command.RecipientId), std::to_string(command.StructureId), std::to_string(command.PlayerId),
        std::to_string(lots) }, [=] (DatabaseResult* result)
    {
        if(!result && again)
        {
            // somebody else was at work on the structures
            _transferNext(false);
            return;
        }

        const StructureAsyncCommand done = mTransfers.front();
        mTransfers.pop_front();
        if(result && result->getChangedRows() > 0)
        {
            _structureTransferred(done);
        }
        else
        {
            _structureNotTransferred(done,!result);
        }
        if(!mTransfers.empty())
        {
            _transferNext(true);
        }
    });
}

//=======================================================================================================================
//
// The energy resources in the player's inventory. Not what is in the trade
// window, nor a resource this zone doesn't know.
//
static std::vector<ResourceContainer*> energyCratesOf(PlayerObject* player, common::EnergyCrates* crates)
{
    std::vector<ResourceContainer*> containers;

    Inventory* inventory = dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    if(!inventory)
        return containers;

    for(uint64 id : *inventory->getObjects())
    {
        ResourceContainer* container = dynamic_cast<ResourceContainer*>(gWorldManager->getObjectById(id));
        if(!container || !container->getResource() || player->getTrade()->isOffered(container))
            continue;

        // radioactive and energy
        const uint16 category = container->getResource()->getType()->getCategoryId();
        if((category >= 475 && category <= 477) || (category >= 618 && category <= 651) || category == 903 || category == 904)
        {
            containers.push_back(container);
            crates->push_back({container->getAmount(), container->getResource()->getAttribute(ResAttr_PE)});
        }
    }

    return containers;
}

uint32 StructureManager::getCurrentPower(PlayerObject* player)
{
    common::EnergyCrates crates;
    energyCratesOf(player, &crates);
    return common::PowerIn(crates);
}

//=======================================================================================================================
//
// The answer of the deposit window. The amount is only what the client says,
// and the crates can have changed since the window was opened.
//
void StructureManager::depositPower(PlayerObject* player, PlayerStructure* structure, int64 amount)
{
    // generators have no power pool
    if(amount <= 0 || !structure->getPowerConsumption())
    {
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", "error_power_deposit"), player);
        return;
    }

    const int32 asked = static_cast<int32>(std::min<int64>(amount, std::numeric_limits<int32>::max()));

    common::EnergyCrates crates;
    common::PowerTaken taken;
    const std::vector<ResourceContainer*> containers = energyCratesOf(player, &crates);
    if(!common::TakePower(crates, asked, &taken))
    {
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", "not_enough_energy", 0, "", "", L"", 0, "", "", L"", 0, "", "", L"", asked), player);
        return;
    }

    // The pool first, and wait for it: without it nothing is taken. The
    // database adds to its own value, which the ChatServer charges every hour.
    int64 pool = -1;
    if(DatabaseResult* result = mDatabase->executeSynchSql("SELECT %s.sf_StructureDepositPower(%" PRIu64 ",%u)", mDatabase->galaxy(), structure->getId(), taken.power))
    {
        if(result->getResultSet() && result->getResultSet()->next() && !result->getResultSet()->isNull(1))
            pool = result->getResultSet()->getInt64(1);
        mDatabase->destroyResult(result);
    }
    if(pool < 0)
    {
        LOG(ERR) << "No power deposited in structure " << structure->getId() << " (has migration 138 run?)";
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", "power_deposit_failed"), player);
        return;
    }
    structure->setCurrentPower(static_cast<uint32>(pool));

    for(size_t i = 0; i < containers.size(); ++i)
    {
        const uint32 units = taken.units[i];
        if(!units)
            continue;

        ResourceContainer* container = containers[i];
        container->setAmount(container->getAmount() - units);
        if(!container->getAmount())
        {
            gContainerManager->deleteObject(container, gWorldManager->getObjectById(container->getParentId()));
            continue;
        }

        gMessageLib->sendResourceContainerUpdateAmount(container, player);
        mDatabase->executeSqlAsync(NULL,NULL,"UPDATE %s.resource_containers SET amount=amount-%u WHERE id=%" PRIu64 "",mDatabase->galaxy(),units,container->getId());
    }
}

//=======================================================================================================================
//
// The answer of the maintenance window: the bank pays, then the cash. The amount is only
// what the client says; what is in the pool can't be taken out again.
//
void StructureManager::payMaintenance(PlayerObject* player, PlayerStructure* structure, int64 amount)
{
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    if(!bank || amount == 0)
        return;

    const int64 fromBank = std::min<int64>(amount, bank->credits());
    if(amount < 0 || structure->getCurrentMaintenance() + amount > std::numeric_limits<int32>::max()
        || !gTreasuryManager->changeCredits(player, fromBank - amount, -fromBank))
    {
        LOG(INFO) << "Maintenance of " << amount << " for structure " << structure->getId() << " from " << player->getId() << " refused";
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", "insufficient_funds"), player);
        return;
    }

    // a damaged structure is repaired from the pool first
    const int64 pool = structure->getCurrentMaintenance() + amount;
    const int64 damage = structure->getDamage();
    const int64 cost = damage ? structure->getRepairCost() : 0;
    const int64 repair = std::min(pool, cost * damage);

    // The database adds to its own value, which the ChatServer charges every hour.
    if(repair != amount)
    {
        uint64 changed = 0;
        if(DatabaseResult* result = mDatabase->executeSynchSql("UPDATE %s.structure_attributes SET value = GREATEST(0, CAST(value AS SIGNED) + (%" PRId64 "))"
            " WHERE structure_id=%" PRIu64 " AND attribute_id=382", mDatabase->galaxy(), amount - repair, structure->getId()))
        {
            changed = result->getChangedRows();
            mDatabase->destroyResult(result);
        }
        if(!changed)
        {
            LOG(ERR) << "No maintenance paid for structure " << structure->getId() << ": it has no pool";
            gTreasuryManager->changeCredits(player, amount - fromBank, fromBank);
            gMessageLib->SendSystemMessage(OutOfBand("error_message", "bank_error"), player);
            return;
        }
    }
    structure->setCurrentMaintenance(static_cast<uint32>(pool - repair));

    // Who pays decides what it costs from now on: less with a merchant's Efficiency IV.
    const uint64 structureId = structure->getId();
    mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_StructureRebate(?, ?)", {std::to_string(structureId), std::to_string(player->getId())}, [this, structureId] (DatabaseResult* result)
    {
        if(result && result->getResultSet() && result->getResultSet()->next())
        {
            if(result->getResultSet()->getInt(1))
            {
                mRebates.insert(structureId);
            }
            else
            {
                mRebates.erase(structureId);
            }
        }
    });

    if(damage)
    {
        const uint32 left = cost ? static_cast<uint32>((cost * damage - repair) / cost) : 0;
        mDatabase->executeSqlAsync(0,0,"UPDATE %s.structures s SET s.condition= %u WHERE s.ID=%" PRIu64 "",mDatabase->galaxy(),left,structure->getId());
        structure->setDamage(left);
        gMessageLib->sendHarvesterCurrentConditionUpdate(structure);
    }
}

//=======================================================================================================================
//
// Turns a harvester or factory on, if it has power for an hour; generators
// need none. The pool is read from the database: the ChatServer charges it
// there, and stops what has run out, without the zone knowing at once.
//
void StructureManager::switchOn(PlayerStructure* structure, PlayerObject* player)
{
    const uint64 structureId = structure->getId();
    const uint64 playerId = player->getId();

    // for a factory also what its schematic makes (craft_tool_typemask)
    const bool isFactory = dynamic_cast<FactoryObject*>(structure) != NULL;
    std::stringstream sql;
    sql << "SELECT x.active, (SELECT sa.value FROM " << mDatabase->galaxy() << ".structure_attributes sa"
        << " WHERE sa.structure_id = x.ID AND sa.attribute_id = 384 LIMIT 1)";
    if(isFactory)
        sql << ", (SELECT ia.value FROM " << mDatabase->galaxy() << ".item_attributes ia"
            << " WHERE ia.item_id = x.ManSchematicID AND ia.attribute_id = 19 LIMIT 1)";
    sql << " FROM " << mDatabase->galaxy() << (isFactory ? ".factories" : ".harvesters") << " x WHERE x.ID = " << structureId;

    mDatabase->executeAsyncSql(sql, [this, structureId, playerId] (DatabaseResult* result) {
        // both can be gone by now
        PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(structureId));
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if(!structure || !result || !result->getResultSet() || !result->getResultSet()->next())
            return;

        const bool running = result->getResultSet()->getInt(1) != 0;
        // no pool, no power
        const int64 pool = std::max<int64>(result->getResultSet()->getInt64(2), 0);
        if(structure->getPowerConsumption())
            structure->setCurrentPower(static_cast<uint32>(pool));

        // one that is running already has paid for this hour
        const bool enough = running || pool >= structure->getPowerConsumption();

        if(HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(structure))
        {
            if(!enough)
                gMessageLib->SendSystemMessage(OutOfBand("shared", "harvester_no_power"), player);
            _switchHarvester(harvester, enough);
        }
        else if(FactoryObject* factory = dynamic_cast<FactoryObject*>(structure))
        {
            // the schematic can have been taken out meanwhile
            if(!factory->getManSchemID())
                return;

            // put in before factories were particular about it
            if(!running && !factory->makes(result->getResultSet()->getUInt(3)))
            {
                gMessageLib->SendSystemMessage(OutOfBand("manf_station", "no_valid_schematic"), player);
                _switchFactory(factory, false);
                return;
            }

            if(enough)
            {
                gMessageLib->SendSystemMessage(L"You start manufacturing items", player);
            }
            else
            {
                BString custom = factory->getCustomName();
                custom.convert(BSTRType_Unicode16);
                gMessageLib->SendSystemMessage(OutOfBand("system_msg", "manf_no_power", 0, "", "", L"", 0,
                    factory->getNameFile().getAnsi(), factory->getName().getAnsi(),
                    custom.getLength() ? std::wstring(custom.getUnicode16()) : std::wstring()), player);
            }
            _switchFactory(factory, enough);
        }
    });
}

//=======================================================================================================================
//
// The clients are told also when nothing has changed for the server: what they
// show can be older than what the database says.
//
void StructureManager::_switchHarvester(HarvesterObject* harvester, bool on)
{
    harvester->setActive(on);
    gMessageLib->sendHarvesterActive(harvester);

    // The resource goes with it: the database forgets it when it runs out,
    // and doesn't tell the zone.
    if(on)
    {
        mDatabase->executeSqlAsync(0,0,"UPDATE %s.harvesters SET active = 1, ResourceID = %" PRIu64 ", rate = %f WHERE ID = %" PRIu64 "",
            mDatabase->galaxy(),harvester->getCurrentResource(),harvester->getCurrentExtractionRate(),harvester->getId());
    }
    else
    {
        mDatabase->executeSqlAsync(0,0,"UPDATE %s.harvesters SET active = 0 WHERE ID = %" PRIu64 "",mDatabase->galaxy(),harvester->getId());
    }
}

void StructureManager::_switchFactory(FactoryObject* factory, bool on)
{
    factory->setActive(on);
    gMessageLib->SendUpdateFactoryWorkAnimation(factory);
    mDatabase->executeSqlAsync(0,0,"UPDATE %s.factories SET active = %u WHERE ID = %" PRIu64 "",mDatabase->galaxy(),on ? 1 : 0,factory->getId());
}

//=======================================================================================================================
//
// Sets what the harvester digs for, with its rate at this place.
//
void StructureManager::_selectResource(HarvesterObject* harvester, uint64 resourceId, PlayerObject* player)
{
    Resource* resource = gResourceManager->getResourceById(resourceId);
    if(!resource || !resource->getCurrent())
    {
        DLOG(INFO) << "StructureManager::_selectResource: no valid resource";
        return;
    }

    // what is current was loaded as a CurrentResource
    const float ratio = std::min(reinterpret_cast<CurrentResource*>(resource)->getDistribution(harvester->mPosition.x, harvester->mPosition.z), 1.0f);

    harvester->setCurrentResource(resourceId);
    harvester->setCurrentExtractionRate(harvester->getSpecExtraction() * ratio);

    // It gets its place in the hopper. The list the zone has of it isn't added
    // to, it comes from the database; so it can be old, and the row be there.
    mDatabase->executeSqlAsync(0,0,"INSERT IGNORE INTO %s.harvester_resources VALUES(%" PRIu64 ",%" PRIu64 ",0,0)",mDatabase->galaxy(),harvester->getId(),resourceId);

    // for sf_HarvestResource
    mDatabase->executeSqlAsync(0,0,"UPDATE %s.harvesters SET ResourceID = %" PRIu64 ", rate = %f WHERE ID = %" PRIu64 "",
        mDatabase->galaxy(),resourceId,harvester->getCurrentExtractionRate(),harvester->getId());

    gMessageLib->sendCurrentResourceUpdate(harvester,player);
    gMessageLib->sendCurrentExtractionRate(harvester,player);
}

//=======================================================================================================================
//
// Reads what is in the hopper: the ChatServer fills it in the database, and the
// zone isn't told. Harvester and player can be gone when the answer comes.
//
void StructureManager::_loadHopper(uint64 harvesterId, uint64 playerId, std::function<void (HarvesterObject*, PlayerObject*)> show)
{
    std::stringstream sql;
    sql << "SELECT hr.resourceID, hr.quantity FROM " << mDatabase->galaxy() << ".harvester_resources hr WHERE hr.ID = " << harvesterId;

    mDatabase->executeAsyncSql(sql, [harvesterId, playerId, show] (DatabaseResult* result) {
        HarvesterObject* harvester = dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(harvesterId));
        if(!harvester || !result || !result->getResultSet())
            return;

        HResourceList* hopper = harvester->getResourceList();
        hopper->clear();
        while(result->getResultSet()->next())
            hopper->push_back(std::make_pair(result->getResultSet()->getUInt64(1), static_cast<float>(result->getResultSet()->getDouble(2))));

        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if(player && player->isConnected())
            show(harvester, player);
    });
}

//=======================================================================================================================
//
// Puts units of a resource into the player's inventory: into the crates of it
// that have room, the rest into new ones (see handleObjectReady).
//
static void giveResource(PlayerObject* player, uint64 resourceId, uint32 amount)
{
    static const uint32 kCrateSize = 100000;

    Inventory* inventory = dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    Database* database = gWorldManager->getDatabase();

    for(uint64 id : *inventory->getObjects())
    {
        ResourceContainer* container = dynamic_cast<ResourceContainer*>(gWorldManager->getObjectById(id));
        if(!container || container->getResourceId() != resourceId || container->getAmount() >= container->getMaxAmount())
            continue;

        const uint32 units = std::min<uint32>(amount, container->getMaxAmount() - container->getAmount());
        if(!units)
            break;

        container->setAmount(container->getAmount() + units);
        gMessageLib->sendResourceContainerUpdateAmount(container, player);
        database->executeSqlAsync(NULL,NULL,"UPDATE %s.resource_containers SET amount=amount+%u WHERE id=%" PRIu64 "",database->galaxy(),units,container->getId());
        amount -= units;
    }

    for(; amount; amount -= std::min(amount, kCrateSize))
    {
        gObjectFactory->requestNewResourceContainer(gStructureManager, resourceId, inventory->getId(), 99, std::min(amount, kCrateSize));
    }
}

//=======================================================================================================================
//
// Resource and amount are only what the client says; the window can also be
// old, somebody else may have emptied the hopper meanwhile. The database knows.
//
void StructureManager::_emptyHopper(const StructureAsyncCommand& command)
{
    const uint64 harvesterId = command.StructureId;
    const uint64 playerId = command.PlayerId;
    const uint64 resourceId = command.ResourceId;
    const uint32 amount = command.Amount;
    const bool take = command.Command == Structure_Command_RetrieveResource;

    if(!dynamic_cast<HarvesterObject*>(gWorldManager->getObjectById(harvesterId)))
        return;

    // 0 done, else refused; with what is really there, so an old window is right again
    const uint8 b1 = command.b1, b2 = command.b2;
    auto answer = [this, harvesterId, playerId, b1, b2] (uint32 error) {
        _loadHopper(harvesterId, playerId, [error, b1, b2] (HarvesterObject* harvester, PlayerObject* player) {
            gMessageLib->SendHarvesterHopperUpdate(harvester, player);
            gMessageLib->sendResourceEmptyHopperResponse(harvester, player, error, error ? b1 : b2, b2);
        });
    };

    // there are no crates of a resource the zone doesn't know
    if(!amount || (take && !gResourceManager->getResourceById(resourceId)))
    {
        answer(1);
        return;
    }

    std::stringstream sql;
    sql << "SELECT " << mDatabase->galaxy() << ".sf_DiscardResource(" << harvesterId << "," << resourceId << "," << amount << ")";

    mDatabase->executeAsyncSql(sql, [this, harvesterId, playerId, resourceId, amount, take, answer] (DatabaseResult* result) {
        uint32 error = 1;
        if(result && result->getResultSet() && result->getResultSet()->next() && !result->getResultSet()->isNull(1))
            error = result->getResultSet()->getUInt(1);

        if(!error && take)
        {
            if(PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId)))
            {
                giveResource(player, resourceId, amount);
            }
            // He has left the zone meanwhile: back into the hopper, if that is still there.
            else if(gWorldManager->getObjectById(harvesterId))
            {
                mDatabase->executeSqlAsync(0,0,"INSERT INTO %s.harvester_resources (ID, resourceID, quantity, `update`) VALUES (%" PRIu64 ",%" PRIu64 ",%u,0)"
                    " ON DUPLICATE KEY UPDATE quantity = quantity + %u",mDatabase->galaxy(),harvesterId,resourceId,amount,amount);
            }
        }

        answer(error);
    });
}

//======================================================================================================================
//
// Handle deletion of destroyed Structures / building fences and other stuff
//


//======================================================================================================================
//
// Handle deletion of destroyed Structures / building fences and other stuff
//

bool StructureManager::_handleStructureDBCheck(uint64 callTime, void* ref)
{
    //iterate through all harvesters which are marked inactive in the db

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_GetInactiveHarvesters, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT h.ID, s.condition FROM %s.harvesters h INNER JOIN %s.structures s ON (h.ID = s.ID) WHERE active = 0 AND s.zone = %u",mDatabase->galaxy(),mDatabase->galaxy(), gWorldManager->getZoneId());

    asyncContainer = new StructureManagerAsyncContainer(Structure_GetDestructionStructures, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT h.ID, s.condition FROM %s.harvesters h INNER JOIN %s.structures s ON (h.ID = s.ID) WHERE active = 0 AND( s.condition >= 1000) AND s.zone = %u", mDatabase->galaxy(),mDatabase->galaxy(),gWorldManager->getZoneId());

    return (true);
}


//==========================================================================================0
//asynchronously updates the lot count of a player
void StructureManager::UpdateCharacterLots(uint64 charId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(charId));

    if(!player)
        return;

    StructureManagerAsyncContainer* asyncContainer;
    asyncContainer = new StructureManagerAsyncContainer(Structure_UpdateCharacterLots, 0);
    asyncContainer->mPlayerId = charId;
    // only the latest one is right: an older one may miss what was placed meanwhile
    asyncContainer->mTargetId = mNextLotCount;
    mLotCounts[charId] = mNextLotCount++;

    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT %s.sf_getLotCount(%" PRIu64 ")",mDatabase->galaxy(),charId);

}

//======================================================================================================================
//
// The player has clicked on a place for a deed's structure. The client showed
// him whether it fits and only sends what does, so a refusal here is for what
// it couldn't know (a building ban, a structure placed meanwhile) and for
// clients that don't ask. Nothing is taken before everything is checked.
//
// How far from the player: the original's view may be moved 32 m from him
// along each axis (45 m), and its picture, taken from 50 m above, reaches some
// 110 m on level ground even on a screen twice as wide as usual, more where
// the ground falls away.
static const float kPlacementReach = 256.0f;

bool StructureManager::HandlePlaceStructure(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	player	= dynamic_cast<PlayerObject*>(object);

    // the command map binds this handler before the manager exists, so `this`
    // is null here (#48); the tutorial has no manager at all
    StructureManager* manager = gStructureManager;
    if(!player || !manager)
    {
        return false;
    }

    //find out where our structure is
    BString dataStr;
    message->getStringUnicode16(dataStr);

    float dir;
    float x = 0;
    float z = 0;
    uint64 deedId;

    if(swscanf(dataStr.getUnicode16().c_str(),L"%" WidePRIu64 L" %f %f %f",&deedId, &x, &z, &dir) != 4)
    {
        LOG(INFO) << "Placement refused: unreadable request from " << player->getId();
        return false;
    }
    return manager->placeStructure(player, deedId, x, z, dir);
}

// name: a city hall's city. Without one he is asked for it first, and this comes again with it.
bool StructureManager::placeStructure(PlayerObject* player, uint64 deedId, float x, float z, float dir, const std::string& name)
{
    StructureManager* manager = this;
    glm::vec3 pVec(x, 0.0f, z);

    // The deed names the kind, the client the place: a quarter turn and a
    // point it could have shown. (Not a number fails every comparison.)
    const bool turned = dir == 0.0f || dir == 1.0f || dir == 2.0f || dir == 3.0f;
    const float away = glm::distance(glm::vec2(pVec.x, pVec.z), glm::vec2(player->getWorldPosition().x, player->getWorldPosition().z));
    if(!turned || !(away <= kPlacementReach))
    {
        LOG(INFO) << "Placement refused: " << player->getId() << " asked for " << pVec.x << ", " << pVec.z << " (" << away << " m away), turned " << dir;
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_permitted"), player);
        return false;
    }

    Deed* deed = dynamic_cast<Deed*>(gWorldManager->getObjectById(deedId));

    // The client names the deed itself. It has to be his own, still there, and
    // not on its way to somebody else or into a structure already.
    if(!deed || deed->isBeingPlaced() || !player->getTrade()->hasWithHim(deed))
    {
        LOG(INFO) << "Placement refused: " << player->getId() << " can't use deed " << deedId;
        return false;
    }

    if(player->getTrade()->isOffered(deed))
    {
        LOG(INFO) << "Placement refused: deed " << deedId << " is being traded";
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
        return false;
    }

    // without the heights of the ground nothing can be placed
    if(!gHeightmap || !gHeightmap->Open())
    {
        LOG(WARNING) << "Placement refused: no height map";
        return false;
    }

    StructureDeedLink* lotsData = manager->getDeedData(deed->getItemType());
    if(!lotsData)
    {
        LOG(WARNING) << "Placement refused: no structure for item type " << deed->getItemType();
        return false;
    }

    // The deed checked these when it was used; the player may have gone
    // somewhere else since.
    if(player->getParentId())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_inside"), player);
        return false;
    }
    if(!manager->isForThisPlanet(lotsData))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "wrong_planet"), player);
        return false;
    }

    //check the region whether were allowed to build
    if(manager->checkNoBuildRegion(pVec) /*|| !checkCityRadius(player)*/)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("faction_perk", "no_build_area"), player);
        return false;
    }

    // What the cities say: who may build there, and what (docs/CITIES.md)
    const std::string model = lotsData->structureObjectString.getAnsi();
    const int32 quarters = static_cast<int32>(dir);
    if(!mayPlaceKind(player, model) || !gPlayerCities->mayPlace(player, lotsData, pVec, quarters))
    {
        return false;
    }

    // Is there room? No other structure's lots, no water, no steep ground, off
    // the no-build circles: one answer for all, as the client has no others.
    const StructurePlaces::Room room = manager->places().room(model, pVec.x, pVec.z, quarters, player);
    if(room != StructurePlaces::Room_Free)
    {
        LOG(INFO) << "Placement refused: no room for " << model << " of " << player->getId() << " at " << pVec.x << ", " << pVec.z
                  << ", turned " << quarters << ": " << StructurePlaces::describe(room);
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "no_room"), player);
        return false;
    }

    const common::CityStructureKind* cityKind = gPlayerCities->kindOf(lotsData->structure_type);
    if(cityKind && cityKind->kind == "cityhall" && name.empty())
    {
        gPlayerCities->askName(player, deedId, pVec, dir);
        return true;
    }

    // One that is being handed to him may take the lots he still has here.
    for(const StructureAsyncCommand& transfer : manager->mTransfers)
    {
        if(transfer.RecipientId == player->getId())
        {
            gMessageLib->SendSystemMessage(L"A structure is being handed over to you. Please try again in a moment.", player);
            return false;
        }
    }

    // The lots are taken now that the structure is being placed (the deed
    // only checked them), and given back if placement fails below.
    const uint8 lots = static_cast<uint8>(lotsData->requiredLots);
    if(!player->useLots(lots))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_enough_lots", 0, 0, 0, lots, 0.0f), player);
        return false;
    }

    // until the database has made the structure
    deed->setBeingPlaced(true);
    manager->mPlacing[deed->getId()] = { player->getId(), lots };
    manager->places().reserve(deed->getId(), model, pVec.x, pVec.z, quarters);

    // every other building of a player's, as the houses
    const bool building = model.compare(0, 23, "object/building/player/") == 0;

    switch(building ? ItemType_deed_generic_small_house_1 : deed->getItemType())
    {
    case	ItemType_generator_fusion_personal:
    case	ItemType_generator_solar_personal:
    case	ItemType_generator_wind_personal:

    case	ItemType_harvester_flora_personal:
    case	ItemType_harvester_flora_heavy:
    case	ItemType_harvester_flora_medium:
    case	ItemType_harvester_gas_personal:
    case	ItemType_harvester_gas_heavy:
    case	ItemType_harvester_gas_medium:
    case	ItemType_harvester_liquid_personal:
    case	ItemType_harvester_liquid_heavy:
    case	ItemType_harvester_liquid_medium:

    case	ItemType_harvester_moisture_personal:
    case	ItemType_harvester_moisture_heavy:
    case	ItemType_harvester_moisture_medium:

    case	ItemType_harvester_ore_personal:
    case	ItemType_harvester_ore_heavy:
    case	ItemType_harvester_ore_medium:
    {
        StructureHeightmapAsyncContainer* container = new StructureHeightmapAsyncContainer(gStructureManager, HeightmapCallback_StructureHarvester);

        container->oCallback = gObjectFactory;
        container->ofCallback = gStructureManager;
        container->deedId = deed->getId();
        container->deedType = deed->getItemType();
        container->dir = dir;
        container->x = pVec.x;
        container->z = pVec.z;
        container->customName = "";
        container->playerId = player->getId();
        container->playerHeight = player->mPosition.y;

        container->addToBatch(pVec.x,pVec.z);

        gHeightmap->addNewHeightMapJob(container);
    }
    break;

    case	ItemType_factory_clothing:
    case	ItemType_factory_food:
    case	ItemType_factory_item:
    case	ItemType_factory_structure:
    {
        StructureHeightmapAsyncContainer* container = new StructureHeightmapAsyncContainer(gStructureManager, HeightmapCallback_StructureFactory);

        container->oCallback = gObjectFactory;
        container->ofCallback = gStructureManager;
        container->deedId = deed->getId();
        container->deedType = deed->getItemType();
        container->dir = dir;
        container->x = pVec.x;
        container->z = pVec.z;
        container->customName = "";
        container->playerId = player->getId();
        container->playerHeight = player->mPosition.y;

        container->addToBatch(pVec.x,pVec.z);

        gHeightmap->addNewHeightMapJob(container);
    }
    break;

    case	ItemType_deed_cityhall_corellia:
    case	ItemType_deed_cityhall_naboo:
    case	ItemType_deed_cityhall_tatooine:

    case	ItemType_deed_guildhall_corellian:
    case	ItemType_deed_guildhall_generic:
    case	ItemType_deed_guildhall_naboo:
    case	ItemType_deed_guildhall_tatooine:
    case	ItemType_deed_naboo_large_house:
    case	ItemType_deed_naboo_medium_house:
    case	ItemType_deed_naboo_small_house_2:
    case	ItemType_deed_naboo_small_house:

    case	ItemType_deed_corellia_large_house:
    case	ItemType_deed_corellia_large_house_2:
    case	ItemType_deed_corellia_medium_house:
    case	ItemType_deed_corellia_medium_house_2:

    case	ItemType_deed_corellia_small_house_1:
    case	ItemType_deed_corellia_small_house_2:
    case	ItemType_deed_corellia_small_house_3:
    case	ItemType_deed_corellia_small_house_4:

    case	ItemType_deed_generic_large_house_1:
    case	ItemType_deed_generic_large_house_2:
    case	ItemType_deed_generic_medium_house_1:
    case	ItemType_deed_generic_medium_house_2:
    case	ItemType_deed_generic_small_house_1:
    case	ItemType_deed_generic_small_house_2:
    case	ItemType_deed_generic_small_house_3:
    case	ItemType_deed_generic_small_house_4:

    case	ItemType_deed_tatooine_large_house:
    case	ItemType_deed_tatooine_medium_house:
    case	ItemType_deed_tatooine_small_house:
    case	ItemType_deed_tatooine_small_house_2:
    {
        StructureHeightmapAsyncContainer* container = new StructureHeightmapAsyncContainer(gStructureManager, HeightmapCallback_StructureHouse);

        container->oCallback = gObjectFactory;
        container->ofCallback = gStructureManager;
        container->deedId = deed->getId();
        container->deedType = deed->getItemType();
        container->x = pVec.x;
        container->z = pVec.z;
        container->dir = dir;
        container->customName = name.c_str();
        container->playerId = player->getId();
        container->playerHeight = player->mPosition.y;

        //We need to give the thing several points to grab (because we want the max height)
        StructureDeedLink* deedLink;
        deedLink = gStructureManager->getDeedData(deed->getItemType());

        uint32 halfLength = (deedLink->length/2);
        uint32 halfWidth = (deedLink->width/2);

        container->addToBatch(pVec.x, pVec.z);

        if(dir == 0 || dir == 2)
        {
            //Orientation 1
            container->addToBatch(pVec.x-halfLength, pVec.z-halfWidth);
            container->addToBatch(pVec.x+halfLength, pVec.z-halfWidth);
            container->addToBatch(pVec.x-halfLength, pVec.z+halfWidth);
            container->addToBatch(pVec.x+halfLength, pVec.z+halfWidth);
        }
        else if(dir == 1 || dir == 3)
        {
            //Orientation 2
            container->addToBatch(pVec.x-halfWidth, pVec.z-halfLength);
            container->addToBatch(pVec.x+halfWidth, pVec.z-halfLength);
            container->addToBatch(pVec.x-halfWidth, pVec.z+halfLength);
            container->addToBatch(pVec.x+halfWidth, pVec.z+halfLength);
        }

        gHeightmap->addNewHeightMapJob(container);
    }
    break;

    default:
        // A deed this code doesn't place (the generic guild hall wasn't
        // listed, and its lots were lost).
        DLOG(INFO) << "StructureManager::HandlePlaceStructure: no placement for item type " << deed->getItemType();
        player->regainLots(lots);
        manager->mPlacing.erase(deed->getId());
        deed->setBeingPlaced(false);
        manager->places().release(deed->getId());
        break;
    }
    return true;
}

//======================================================================================================================
//
// The structure is there, and the deed belongs to it: it gives the deed back
// when it is packed up. Nobody else may keep it, whoever has it by now.
//

void StructureManager::deedPlaced(uint64 playerId, uint64 deedId, uint64 structureId)
{
    mPlacing.erase(deedId);
    mPlaces.reservedIs(deedId, structureId);

    mDatabase->executeSqlAsync(NULL,NULL,"UPDATE %s.items SET parent_id=%" PRIu64 " WHERE id=%" PRIu64 "",mDatabase->galaxy(),structureId,deedId);

    if(Object* deed = gWorldManager->getObjectById(deedId))
    {
        if(Object* container = gWorldManager->getObjectById(deed->getParentId()))
        {
            gContainerManager->removeObject(deed,container);
        }
        gContainerManager->unRegisterWatchersFromObject(deed);
        gWorldManager->destroyObject(deed);
    }

    UpdateCharacterLots(playerId);
    gPlayerCities->look();
}

//======================================================================================================================
//
// No structure: the lots that were taken go back, and the deed can be used again.
//

void StructureManager::placementFailed(uint64 playerId, uint64 deedId, uint32 deedType)
{
    mPlacing.erase(deedId);
    mPlaces.release(deedId);

    if(Deed* deed = dynamic_cast<Deed*>(gWorldManager->getObjectById(deedId)))
    {
        deed->setBeingPlaced(false);
    }

    PlayerObject*		player	= dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    StructureDeedLink*	data	= getDeedData(deedType);
    if(player && data)
    {
        player->regainLots(static_cast<uint8>(data->requiredLots));
    }
}

//======================================================================================================================
//
// Runs in the height map's thread: it only passes on what the job knows.
//

void StructureManager::HeightmapStructureHandler(HeightmapAsyncContainer* ref)
{
    // it is ours, the height map is done with it
    const std::unique_ptr<StructureHeightmapAsyncContainer> container(static_cast<StructureHeightmapAsyncContainer*>(ref));

    switch(container->type)
    {
    case HeightmapCallback_StructureHouse:
    {
        HeightResultMap* mapping = container->getResults();
        HeightResultMap::iterator it = mapping->begin();

        float highest = 0;
        bool worked = false;
        while(it != mapping->end() && it->second != NULL)
        {
            worked = true;

            if(it->second->height > highest)
                highest = it->second->height;

            it++;
        }

        //TODO: Remove this patch when heightmaps are corrected!
        float hmapHighest = highest;
        highest = gHeightmap->compensateForInvalidHeightmap(highest, container->playerHeight, (float)10.0);
        if(hmapHighest != highest) {
            DLOG(INFO) << "StructureManager::HeightmapStructureHandler: PlayerID("<< container->playerId << ") placing structure...Heightmap found inconsistent, compensated height.";
        }
        //end TODO

        if(worked)
        {
            container->oCallback->requestnewHousebyDeed(container->ofCallback,container->deedId,container->deedType,
                    container->x,highest,container->z,container->dir,container->customName,
                    container->playerId);
        }
        break;
    }

    case HeightmapCallback_StructureFactory:
    {
        HeightResultMap* mapping = container->getResults();
        HeightResultMap::iterator it = mapping->begin();
        if(it != mapping->end() && it->second != NULL)
        {
            container->oCallback->requestnewFactorybyDeed(container->ofCallback,container->deedId,container->deedType,
                    it->first.first,it->second->height,it->first.second,container->dir,
                    container->customName, container->playerId);
        }
        break;
    }
    case HeightmapCallback_StructureHarvester:
    {
        HeightResultMap* mapping = container->getResults();
        HeightResultMap::iterator it = mapping->begin();
        if(it != mapping->end() && it->second != NULL)
        {
            container->oCallback->requestnewHarvesterbyDeed(container->ofCallback,container->deedId,container->deedType,
                    it->first.first,it->second->height,it->first.second,container->dir,container->customName,
                    container->playerId);
        }
        break;
    }
    default:
        break;
    }
}
