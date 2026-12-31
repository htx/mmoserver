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

#include "MissionManager.h"
#include "BountyManager.h"
#include "FactionManager.h"
#include "NonPersistentNpcFactory.h"
#include "LairObject.h"

#include "Bank.h"
#include "ContainerManager.h"
#include "DraftSchematic.h"
#include "Inventory.h"
#include "Item.h"
#include "ObjectFactory.h"
#include "PlayerCityManager.h"
#include "SchematicManager.h"
#include "SlicingManager.h"
#include "Buff.h"
#include "CreatureObject.h"
#include "Datapad.h"
#include "GroupManager.h"
#include "Heightmap.h"
#include "MissionBag.h"
#include "MissionObject.h"
#include "NPCObject.h"
#include "NpcManager.h"
#include "PlayerObject.h"
#include "ResourceManager.h"
#include "ResourceType.h"
#include "Resource.h"
#include "Utils/clock.h"
#include <algorithm>
#include <vector>
#include "Terminal.h"
#include "TreasuryManager.h"
#include "UIManager.h"
#include "WaypointObject.h"
#include "WorldManager.h"
#include "SpatialIndexManager.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"


#ifdef ERROR
#undef ERROR
#endif

#include "Utils/logger.h"

#include "Utils/rand.h"
#include <cmath>
#include <cstdio>
#include <sstream>

#include <cppconn/resultset.h>

using ::common::OutOfBand;

//======================================================================================================================

namespace {

// Returns a horizontal (y = 0) offset in a random direction whose length is
// between min_distance and max_distance.
glm::vec3 randomGroundOffset(float min_distance, float max_distance)
{
    const float two_pi = 6.2831853f;
    // rand() goes up to RAND_MAX: 32767 with MSVC, 2147483647 with glibc.
    // Dividing by 32767 sent Linux missions thousands of kilometres away.
    float angle = static_cast<float>(two_pi * (gRandom->getRand() / (RAND_MAX + 1.0)));
    float distance = static_cast<float>(min_distance + (max_distance - min_distance) * (gRandom->getRand() / static_cast<double>(RAND_MAX)));

    return glm::vec3(std::cos(angle) * distance, 0.0f, std::sin(angle) * distance);
}

// A destroy mission's place: 500 m to 1.5 km away (reconstructed), where a
// wild lair could be too (docs/SPAWNS.md).
bool chooseLairSpot(const glm::vec3& from, glm::vec3* spot)
{
    for(int attempt = 0; attempt < 60; ++attempt)
    {
        const glm::vec3 there = from + randomGroundOffset(500.0f, 1500.0f);
        if(NpcManager::Instance()->wildLairs().isClear(there))
        {
            *spot = glm::vec3(there.x, 0.0f, there.z);
            return true;
        }
    }
    return false;
}

// A recon mission's: somewhere to walk to, in town or out of it, on land and
// not at anybody's house.
bool chooseReconSpot(const glm::vec3& from, float nearest, float furthest, glm::vec3* spot)
{
    for(int attempt = 0; attempt < 60; ++attempt)
    {
        const glm::vec3 there = from + randomGroundOffset(nearest, furthest);
        if(std::fabs(there.x) < 7600.0f && std::fabs(there.z) < 7600.0f && !NpcManager::Instance()->wildLairs().isBuiltUp(there)
            && !(gHeightmap && gHeightmap->isWater(there.x, there.z)))
        {
            *spot = glm::vec3(there.x, gHeightmap ? gHeightmap->getHeight(there.x, there.z) : from.y, there.z);
            return true;
        }
    }
    return false;
}

// On the ground only: a place is chosen, and saved, without its height.
float groundDistance(const glm::vec3& a, const glm::vec3& b)
{
    return glm::distance(glm::vec2(a.x, a.z), glm::vec2(b.x, b.z));
}

// Outdoor townsfolk (filler NPCs) within `range` of `from`. The spatial
// index's range query covers only three grid cells (about 150 m) whatever
// range it is given, which at many terminals held fewer than the two NPCs a
// deliver mission needs, so this goes through the zone's objects instead.
void townsfolkInRange(const Object* from, float range, ObjectSet* result)
{
    const glm::vec3 position = from->getWorldPosition();
    ObjectMap* objects = gWorldManager->getWorldObjectMap();
    for(ObjectMap::iterator it = objects->begin(); it != objects->end(); ++it)
    {
        NPCObject* npc = dynamic_cast<NPCObject*>(it->second);
        if(npc && npc->getParentId() == 0 && npc->getNpcFamily() == NpcFamily_Filler
                && glm::distance(position, npc->mPosition) <= range)
        {
            result->insert(npc);
        }
    }
}

// Whether npc is the one a mission sends its owner to: the NPC picked when it
// was offered, or for a mission brought back at a login the townsfolk standing
// at that place.
bool isMissionNpc(NPCObject* npc, NPCObject* picked, const Location& place)
{
    if(picked)
    {
        return picked == npc;
    }
    return npc->getParentId() == 0 && npc->getNpcFamily() == NpcFamily_Filler
           && glm::distance(npc->mPosition, place.Coordinates) < 5.0f;
}

}

namespace {

// Crafting missions (KNOWN_ISSUES #28). From the Publish 14 client: the five
// mission schematics object/draft_schematic/item/quest_item/shared_<part>.iff,
// each with three slots named after the part that fills it,
// object/tangible/component/item/quest_item/shared_<slot>.iff, and making
// object/tangible/mission/quest_item/shared_<part>.iff. Data: migration 021.
struct CraftingPart
{
    const char* name;
    const char* slots[3];
};

const CraftingPart kCraftingParts[] =
{
    {"attunement_grid",     {"particle_sensor", "spin_alignment_inducer", "momentum_compensator"}},
    {"current_alternator",  {"cycle_control", "transductive_shunt", "directional_sensor"}},
    {"feedback_controller", {"loop_auditor", "variance_throttle", "corrective_inducer"}},
    {"output_governor",     {"decoherence_sensor", "signal_cleanup_unit", "signal_rerouter"}},
    {"power_regulator",     {"voltage_inducer", "current_motivator", "tuning_cell"}},
};
const int kCraftingPartCount = sizeof(kCraftingParts) / sizeof(kCraftingParts[0]);

std::string craftedPartTemplate(int part)
{
    return std::string("object/tangible/mission/quest_item/shared_") + kCraftingParts[part].name + ".iff";
}

std::string slotPartTemplate(int part, int slot)
{
    return std::string("object/tangible/component/item/quest_item/shared_") + kCraftingParts[part].slots[slot] + ".iff";
}

// How long an entertainer has to perform: 10 minutes, as the missions say.
const uint64 kPerformanceTime = 600000;

// A buff tells when the time is over (BuffManager::ended). It doesn't outlast the mission's
// progress, which isn't saved either.
uint64 startPerformanceTimer(PlayerObject* player)
{
    Buff timer;
    timer.family = kPerformanceTimer;
    timer.lasts = kPerformanceTime;
    timer.saved = false;
    return player->addBuff(timer);
}

}

bool MissionManager::mInsFlag = false;
MissionManager* MissionManager::mSingleton = NULL;

//======================================================================================================================

//TEMPORARY
//This is here only for testing purposes

//Generic
struct missionData
{
    char* mSTF;
    int num;
};

struct missionTargets
{
    unsigned int crc;
    char* name;
};

char md[250];
char mo[250];
char mt[50];

const char* creators[9] =
{
    "The Office of the Governor of Naboo",
    "The Royal Security Forces",
    "Galactic Pest Authority",
    "Open Shipping Consortium",
    "The Royal Advisory Council",
    "The Portmaster of Kwilaan Starport",
    "Thanus March, Freelance Spacer",
    "Hipan Voge, Textile Merchant",
    "Kanlee Fentetta, Prominent Naboo Citizen",
};

//END TEMPORARY


MissionManager::MissionManager(Database* database, uint32 zone) :
    mDatabase(database)
{

    MissionManagerAsyncContainer* asyncContainer;
    asyncContainer = new MissionManagerAsyncContainer(MissionQuery_Load_Types, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT id, type, content, name FROM %s.mission_types",mDatabase->galaxy());


    asyncContainer = new MissionManagerAsyncContainer(MissionQuery_Load_Names, 0);
    mDatabase->executeSqlAsync(this,asyncContainer,"SELECT name FROM %s.mission_names WHERE planet = %u",mDatabase->galaxy(), zone);

    // Crafting missions: the parts' item types (migration 021).
    std::stringstream sql;
    sql << "SELECT id, object_string FROM " << mDatabase->galaxy() << ".item_types"
        << " WHERE object_string LIKE 'object/tangible/component/item/quest_item/%'"
        << " OR object_string LIKE 'object/tangible/mission/quest_item/%'";
    mDatabase->executeAsyncSql(sql, [this] (DatabaseResult* result) {
        if(!result || !result->getResultSet())
        {
            return;
        }
        std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
        while(rows->next())
        {
            mCraftingItemTypes[std::string(rows->getString(2))] = rows->getUInt(1);
        }
    });


}

//======================================================================================================================

MissionManager* MissionManager::Init(Database* database, uint32 zone)
{
    if(mInsFlag == false)
    {
        mSingleton = new MissionManager(database, zone);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;
}

//======================================================================================================================

MissionManager::~MissionManager()
{
    mInsFlag = false;
    delete(mSingleton);
}

//======================================================================================================================
//static bool printed = false;
static bool failed = false;
void MissionManager::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    MissionManagerAsyncContainer* asynContainer = (MissionManagerAsyncContainer*)ref;

    switch(asynContainer->mQueryType)
    {

    case MissionQuery_Load_Names_File:
    {
        DataBinding* binding = mDatabase->createDataBinding(3);
        binding->addField(DFT_uint32,offsetof(Mission_Names,type),4,0);
        binding->addField(DFT_bstring,offsetof(Mission_Names,mission_name),64,1);
        binding->addField(DFT_bstring,offsetof(Mission_Names,name),64,2);


        uint64 count;
        count = result->getRowCount();
        Mission_Names* names;

        MissionMap::iterator it;
        for(uint64 i = 0; i < count; i++)
        {
            names = new(Mission_Names);
            result->getNextRow(binding,names);

            if(names->name.getLength() > 2)
            {
                names->id = names->mission_name.getCrc();

                it = mMissionMap.find(names->type);
                if(it != mMissionMap.end())
                {
                    (*it).second->names.insert(std::make_pair(names->id,names));
                }
                else
                {
                    failed=true;
                }
            }
            //mNameMap.insert(std::make_pair(i,names));
        }

        // not all missions have associated names ...
        if(result->getRowCount())
            DLOG(WARNING) << "Loaded mission STFs.";

    }
    break;

    case MissionQuery_Load_Names:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_bstring,offsetof(Mission_Names,name),64,0);


        uint64 count;
        count = result->getRowCount();
        Mission_Names* names;

        for(uint64 i = 0; i < count; i++)
        {
            names = new(Mission_Names);
            result->getNextRow(binding,names);
            names->id = static_cast<uint32>(i);
            mNameMap.insert(std::make_pair(static_cast<uint32>(i),names));
        }

        if(result->getRowCount())
            DLOG(WARNING) << "Loaded mission names.";


    }
    break;

    case MissionQuery_Load_Types:
    {
        //these is the list of the stf files together with the amount of entries they have

        DataBinding* binding = mDatabase->createDataBinding(4);
        binding->addField(DFT_uint32,offsetof(Mission_Types,id),4,0);
        binding->addField(DFT_bstring,offsetof(Mission_Types,stf),128,1);
        binding->addField(DFT_uint32,offsetof(Mission_Types,content),4,2);
        binding->addField(DFT_uint32,offsetof(Mission_Types,nameprovided),4,3);

        uint64 count;
        count = result->getRowCount();
        Mission_Types* mission;

        for(uint64 i = 0; i < count; i++)
        {
            mission = new(Mission_Types);
            result->getNextRow(binding,mission);
            mMissionMap.insert(std::make_pair(static_cast<uint32>(mission->id),mission));
        }

        MissionManagerAsyncContainer*  asyncContainer = new MissionManagerAsyncContainer(MissionQuery_Load_Terminal_Type, 0);
        mDatabase->executeSqlAsync(this,asyncContainer,"SELECT mtmt.id, mtmt.terminal, mtmt.mission_type,mt.content, mt.name FROM %s.mission_terminal_mission_types mtmt INNER JOIN %s.mission_types mt ON (mt.id = mtmt.mission_type)",mDatabase->galaxy(),mDatabase->galaxy());

        asyncContainer = new MissionManagerAsyncContainer(MissionQuery_Load_Names_File, 0);
        mDatabase->executeSqlAsync(this,asyncContainer,"SELECT m_t.mission_type, m_t.mission_name, m_t.mission_text FROM %s.mission_text m_t "
                                                                  "INNER JOIN %s.mission_types mty ON mty.id = m_t.mission_type WHERE mission_name like 'm%o' AND (mty.type NOT like 'mission_npc_%')",
                                                                  mDatabase->galaxy(),mDatabase->galaxy());

        if(result->getRowCount())
            DLOG(WARNING) << "Loaded mission types.";

    }
    break;

    case MissionQuery_Load_Terminal_Type:
    {
        //this links the stffiles for missions to the respective missionterminals
        DataBinding* binding = mDatabase->createDataBinding(5);
        binding->addField(DFT_uint32,offsetof(Terminal_Mission_Link,id),4,0);
        binding->addField(DFT_uint64,offsetof(Terminal_Mission_Link,terminal),8,1);
        binding->addField(DFT_uint32,offsetof(Terminal_Mission_Link,mission_type),4,2);
        binding->addField(DFT_uint32,offsetof(Terminal_Mission_Link,content),4,3);
        binding->addField(DFT_uint32,offsetof(Terminal_Mission_Link,name),4,4);

        uint64 count;
        count = result->getRowCount();
        Terminal_Mission_Link* terminalMissionLink;

        for(uint64 i = 0; i < count; i++)
        {
            terminalMissionLink = new(Terminal_Mission_Link);
            result->getNextRow(binding,terminalMissionLink);

            MissionMap::iterator it = mMissionMap.find(terminalMissionLink->mission_type);

            if(it != mMissionMap.end())
                terminalMissionLink->missiontype = (*it).second;
            else
            {
                continue;
            }

            _describeLink(terminalMissionLink);

            //do we have the terminal already in our list?

            TerminalMap::iterator terminalMapIt = mTerminalMap.find(terminalMissionLink->terminal);
            if(terminalMapIt != mTerminalMap.end())
            {
                Terminal_Type* terminal = (*terminalMapIt).second;
                terminal->list.push_back(terminalMissionLink);

            }
            else
            {
                Terminal_Type* terminal = new(Terminal_Type);
                mTerminalMap.insert(std::make_pair(terminalMissionLink->terminal,terminal));
                terminal->id = terminalMissionLink->terminal;
                terminal->list.push_back(terminalMissionLink);

            }
        }

        if(result->getRowCount())
            DLOG(WARNING) << "Loading "<< result->getRowCount() <<" mission terminal links...";


    }
    break;

    default:
        break;
    }

    delete(asynContainer);
}

//======================================================================================================================

/*
 * Player opened a mission terminal or pressed refresh
*/
void MissionManager::listRequest(PlayerObject* player, uint64 terminal_id,uint8 refresh_count)
{
    Terminal*	terminal		= dynamic_cast<Terminal*> (gWorldManager->getObjectById(terminal_id));
    //uint32		terminal_type	= terminal->getTerminalType();
    if(!terminal)
    {
        LOG(WARNING) << "Mission list: " << terminal_id << " is not a terminal";
        return;
    }

    int8		terminal_name[255];
    strcpy(terminal_name,terminal->getName().getAnsi());

    int count = 0;
    MissionBag* mission_bag = dynamic_cast<MissionBag*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Mission));
    if(!mission_bag)
    {
        LOG(WARNING) << "Mission list: player " << player->getId() << " has no mission bag";
        return;
    }

    // A bounty hunters' terminal has nothing for others.
    const bool bounties = !strcmp(terminal_name, "terminal_mission_bounty");
    const bool mayHunt = bounties && gBountyManager->mayUseTerminal(player);
    if (mayHunt)
    {
        gBountyManager->lists(player);
    }

    // A smuggler has sliced a terminal: this list pays more, the next one doesn't.
    const int32 more = player->getBuffAmount(kSlicedPay);
    bool paysMore = false;

    // "Missions taken in a city with an 'Improved Job Market' grant" more credits (client, city.stf): shown in the list too
    const int32 city = gPlayerCities->bonus(player, "missions", "bonus_missions");

    MissionList::iterator it = mission_bag->getMissions()->begin();
    while(it != mission_bag->getMissions()->end())
    {
        MissionObject* mission = dynamic_cast<MissionObject*>(*it);
        mission->clear();
        mission->setIssuingTerminal(terminal);
        mission->setRefreshCount(refresh_count);
        MissionObject* generated = NULL;
        // By the terminal's name (its length told the kinds apart before,
        // and terminal_mission_rebel is as long as terminal_mission_scout).
        const std::string kind = terminal_name;
        if (kind == "terminal_mission")
        {
            generated = count < 5 ? generateDestroyMission(mission,terminal_id) : generateDeliverMission(mission,terminal_id);
        }
        else if (kind == "terminal_mission_scout")
        {
            if (count >= 5) {
                generated = generateReconMission(mission);
            }
        }
        else if (kind == "terminal_mission_artisan")
        {
            generated = count < 5 ? generateCraftingMission(mission) : generateSurveyMission(mission);
        }
        else if (kind == "terminal_mission_entertainer")
        {
            generated = generateEntertainerMission(mission,count);
        }
        else if (bounties)
        {
            generated = mayHunt ? generateBountyMission(mission, terminal_id) : NULL;
        }
        else if (kind == "terminal_mission_imperial" || kind == "terminal_mission_rebel")
        {
            // The other side's members get nothing from it.
            const std::string side = kind == "terminal_mission_imperial" ? "imperial" : "rebel";
            const std::string playerSide = player->getFaction().getAnsi();
            if (playerSide != "imperial" && playerSide != "rebel" ? true : playerSide == side)
            {
                generated = generateDeliverMission(mission,terminal_id);
            }
        }

        // A mission that could not be generated keeps an old refresh count,
        // so the client leaves it out of this list. Otherwise it showed with
        // the previous list's title and creator: the delta below sends only
        // the fields that are set.
        if(!generated)
        {
            LOG(INFO) << "Mission list: terminal " << terminal_id << " (" << terminal_name
                      << ") could not generate mission " << count;
            mission->clear();
            mission->setRefreshCount(0);
        }
        else if(more || city)
        {
            // more faction points too (Smuggler FAQ v1.47); the same percentage is our own choice
            mission->setReward(static_cast<int>(common::RaisedPay(common::RaisedPay(mission->getReward(), more), city)));
            mission->setFaction(mission->getFaction(), static_cast<int32>(common::RaisedPay(mission->getFactionPoints(), more)));
            paysMore = more != 0;
        }

        gMessageLib->sendMISO_Delta(mission, player);

        count++;
        ++it;
    }

    // Kept if nothing came of it: the other side's terminal gives him no missions.
    if(paysMore)
    {
        player->useBuffs(kSlicedPay);
        LOG(INFO) << "Mission list: " << more << "% more for player " << player->getId() << " at the sliced terminal " << terminal_id;
    }

}

//======================================================================================================================

void MissionManager::detailsRequest(PlayerObject* player)
{
    DLOG(INFO) << "Player id " << player->getId() << " requested mission details";

    // this request likely requires a MissionDetailsResponse (000000F8) packet response
}

//======================================================================================================================

void MissionManager::createRequest(PlayerObject* player)
{
    DLOG(INFO) << "Player id " << player->getId() << " accepted mission ";
}

//======================================================================================================================

/*
 * Player Accepted Mission
*/
uint32 MissionManager::_craftingItemType(const std::string& objectString) const
{
    auto it = mCraftingItemTypes.find(objectString);
    return (it == mCraftingItemTypes.end()) ? 0 : it->second;
}

//======================================================================================================================

uint64 MissionManager::_craftingSchematicId(int part) const
{
    if(part < 0 || part >= kCraftingPartCount)
    {
        return 0;
    }
    std::string schematic = std::string("object/draft_schematic/item/quest_item/shared_") + kCraftingParts[part].name + ".iff";
    DraftSchematic* draft = gSchematicManager->getSchematicBySlotId(BString(schematic.c_str()).getCrc());
    return draft ? draft->getId() : 0;
}

//======================================================================================================================

void MissionManager::_returnCraftingSchematic(PlayerObject* player, MissionObject* mission)
{
    if(mission->getMissionType() != crafting || mission->getCraftingPart() < 0)
    {
        return;
    }
    if(uint64 schematicId = _craftingSchematicId(mission->getCraftingPart()))
    {
        player->removeMissionSchematic(schematicId);
    }
    mission->setCraftingPart(-1);
}

//======================================================================================================================

void MissionManager::missionRequest(PlayerObject* player, uint64 mission_id)
{
    Datapad* datapad			= player->getDataPad();

    //Move the mission from the player's mission bag to his datapad.
    MissionBag* mission_bag = dynamic_cast<MissionBag*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Mission));
    if(!mission_bag || !datapad)
    {
        LOG(WARNING) << "Mission accept: player " << player->getId() << " has no mission bag or datapad";
        return;
    }
    MissionObject* mission =  mission_bag->getMissionById(mission_id);
    if(mission == NULL)
    {
        DLOG(WARNING) << "ERROR: Failed to retrieve mission with id " << mission_id << " Unable to accept mission!";
        return;
    }

    // Their saved missions are on their way: which numbers are free is not
    // known yet.
    if(datapad->getMissionsState() != Datapad::Missions_Loaded)
    {
        LOG(INFO) << "Mission accept: the saved missions of player " << player->getId() << " are still loading";
        return;
    }

    // "Bounty hunters are allowed only 1 bounty mission at a time however they may also pick up another mission type" (swganh wiki).
    const bool bounty = BountyManager::isBounty(mission);
    if(bounty && BountyManager::bountyOf(player))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "too_many_missions"), player);
        return;
    }

    //automatically checks the datapads capacity
    if(!datapad->addMission(mission))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "too_many_missions"), player);
        return;
    }
    mission_bag->removeMission(mission);
    gMessageLib->sendContainmentMessage(mission->getId(), datapad->getId(), 0xffffffff, player);


    //Replace it with a new mission.
    mission_bag->spawnNAdd();

    //Send MissionGenericResponse to tell the client its been accepted
    gMessageLib->sendMissionGenericResponse(mission,player);

    //Update the name and mission waypoint
    mission->setNameFile(mission->getTitleFile().getRawData());
    mission->setName(mission->getTitle().getRawData());
    // It may have been offered a while ago. Without room now, the checks on
    // the way there look again.
    bool moved = false;
    _makeRoom(mission, &moved);
    if(mission->getMissionType() == survey || bounty)
    {
        // No waypoint: where a mark is, the informant tells, or a droid.
        MissionObject updater;
        updater.clear();
        updater.setId(mission->getId());
        updater.setNameFile(mission->getNameFile().getRawData());
        updater.setName(mission->getName().getRawData());
        gMessageLib->sendMISO_Delta(&updater,player);
        if(!bounty)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "survey_start"), player);
        }
    }
    else if(mission->getMissionType() == deliver || mission->getMissionType() == crafting)
    {
        _moveWaypoint(player, mission, mission->getStart().Coordinates, mission->getStart().PlanetCRC);
    }
    else if(mission->getMissionType() == destroy && mission->getLairsTypeId() != 0)
    {
        // Near the target, not on it: the exact location comes as the
        // player gets close (checkDestroyMission).
        _moveWaypoint(player, mission, mission->getDestination().Coordinates + randomGroundOffset(20.0f, 60.0f), mission->getDestination().PlanetCRC);
    }
    else
    {
        _moveWaypoint(player, mission, mission->getDestination().Coordinates, mission->getDestination().PlanetCRC);
    }

    // Its saved number: the lowest the others don't have.
    uint8 number = 1;
    for(bool taken = true; taken;)
    {
        taken = false;
        for(MissionObject* other : *datapad->getMissions())
        {
            if(other != mission && other->getSaveNumber() == number)
            {
                taken = true;
                ++number;
                break;
            }
        }
    }
    mission->setSaveNumber(number);
    mission->setGroupSize(static_cast<uint32>(gGroupManager->getZoneMembers(player->getGroupId()).size()));
    _saveMission(player, mission);
    if(bounty)
    {
        gBountyManager->accepted(player, mission);
    }

    //Accept the mission let the player know
    gMessageLib->sendPlayMusicMessage(WMSound_Mission_Accepted,player); //3887, 'sound/music_mission_accepted.snd'
    mission->sendAttributes(mission->getOwner());

    // Crafting missions: the giver hands over the part's schematic.
    if(mission->getMissionType() == crafting && mission->getCraftingPart() >= 0)
    {
        if(uint64 schematicId = _craftingSchematicId(mission->getCraftingPart()))
        {
            player->addMissionSchematic(schematicId);
            gMessageLib->SendSystemMessage(L"You have been given the schematic for this part. Collect its components at the waypoint.", player);
        }
    }

    if(mission->getMissionType() == recon)	mission->setTaskId(gWorldManager->addMissionToProcess(mission));
    if(mission->getMissionType() == destroy && mission->getLairsTypeId() != 0)
    {
        mission->setTaskId(gWorldManager->addMissionToProcess(mission));
    }


    //check if we need to inform our group
    if((mission->getMissionType() == destroy)&&(player->getGroupId() != 0))
    {
        // we are in a group and just accepted a destroy mission
        // check the missions and update the nearest waypoint
        GroupObject* group = gGroupManager->getGroupObject(player->getGroupId());
        gGroupManager->sendGroupMissionUpdate(group);

    }

    return;
}
//======================================================================================================================


void MissionManager::missionComplete(PlayerObject* player, MissionObject* mission)
{
    //remove mission
    _forgetMission(player, mission);
    gMessageLib->sendSetWaypointActiveStatus(mission->getWaypoint(),false,player);
    gMessageLib->sendDestroyObject(mission->getId(),player);
    gMessageLib->sendMissionComplete(player);

    _payReward(player, mission);
}
//======================================================================================================================
// A mission's reward goes to the owner's group, whatever its kind: the client
// has "Group Mission Success! Reward credits have been transmitted to the bank
// account of all group members in the immediate area", "They have been
// recalculated to reflect the newly added members" and "Some group members are
// too far away from the group to receive their reward" (mission/
// mission_generic). It is divided by the group's size when the mission was
// accepted, or by its present size if it has grown; the shares of members who
// are too far away are not paid. The immediate area (reconstructed): 128 m
// from the owner, as near as a destroy mission's lair appears.

void MissionManager::_payReward(PlayerObject* owner, MissionObject* mission)
{
    const float kRewardRange = 128.0f;

    std::vector<PlayerObject*> rewarded(1, owner);
    bool tooFar = false;
    const std::vector<PlayerObject*> members = gGroupManager->getZoneMembers(owner->getGroupId());
    for(PlayerObject* member : members)
    {
        if(member == owner)
        {
            continue;
        }
        if(member->isConnected() && glm::distance(member->getWorldPosition(), owner->getWorldPosition()) <= kRewardRange)
        {
            rewarded.push_back(member);
        }
        else
        {
            tooFar = true;
        }
    }

    const uint32 size = std::max<uint32>(1, static_cast<uint32>(members.size()));
    const int32 shares = static_cast<int32>(std::max(size, mission->getGroupSize()));
    const bool grouped = size > 1;

    for(PlayerObject* player : rewarded)
    {
        // what doesn't divide is the owner's
        const int32 credits = mission->getReward() / shares + (player == owner ? mission->getReward() % shares : 0);
        if(grouped)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", size > mission->getGroupSize() ? "group_expanded" : "group_success"), player);
            gMessageLib->SendSystemMessage(::common::OutOfBand("group", "prose_split", 0, 0, 0, credits), player);
            if(tooFar)
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "group_too_far"), player);
            }
        }
        else
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "success_w_amount", 0, 0, 0, credits), player);
        }
        gMessageLib->sendPlayMusicMessage(2501,player); //sound/music_mission_complete.snd

        Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
        if(bank)
        {
            bank->updateCredits(credits);
        }
        else
        {
            LOG(WARNING) << "Mission complete: player " << player->getId() << " has no bank for the reward";
        }

        // A faction terminal's mission pays standing too ("faction mission
        // terminals give credits and faction points", An Empire Divided
        // p. 380), but not to the other side's members.
        if (!mission->getFaction().empty() && gFactionManager)
        {
            const char* ansi = player->getFaction().getAnsi();
            const std::string side = ansi ? ansi : "";
            if ((side != "imperial" && side != "rebel") || side == mission->getFaction())
            {
                gFactionManager->adjustStanding(player, mission->getFaction(), std::max<int32>(1, mission->getFactionPoints() / shares));
            }
        }
    }
    if (!mission->getFaction().empty() && gFactionManager)
    {
        gFactionManager->addWarScore(mission->getFaction(), mission->getFactionPoints());
    }

    LOG(INFO) << "Mission reward of " << mission->getReward() << ": " << rewarded.size() << " paid, " << shares << " share(s)"
              << (tooFar ? ", some too far away" : "");
}
//======================================================================================================================
// A mission link's kind, difficulty, side, target and giver, from its
// mission type's name (e.g. mission_deliver_imperial_easy).

void MissionManager::_describeLink(Terminal_Mission_Link* terminalMissionLink)
{
    terminalMissionLink->faction = MissionFaction_Neutral;
    terminalMissionLink->difficulty = MissionDifficulty_Easy;
    terminalMissionLink->type = MissionTypeDestroy;
    if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"creature")!= NULL)
    {
        terminalMissionLink->target= MissionTarget_Creature;
    }
    else
        terminalMissionLink->target= MissionTarget_NPC;

    if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"from_npc")!= NULL)
    {
        terminalMissionLink->giver= MissionGiver_NPC;
    }
    else
        terminalMissionLink->giver = MissionGiver_NameProvided;



    if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"destroy")!= NULL)
    {
        terminalMissionLink->type = MissionTypeDestroy;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"bounty")!= NULL)
    {
        terminalMissionLink->type = MissionTypeBounty;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"deliver")!= NULL)
    {
        terminalMissionLink->type = MissionTypeDeliver;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"dancer")!= NULL)
    {
        terminalMissionLink->type = MissionTypeDancer;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"escorttocreator")!= NULL)
    {
        terminalMissionLink->type = MissionTypeEscorttoCreator;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"escort")!= NULL)
    {
        terminalMissionLink->type = MissionTypeEscort;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"musician")!= NULL)
    {
        terminalMissionLink->type = MissionTypeMusician;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"hunting")!= NULL)
    {
        terminalMissionLink->type = MissionTypeHunting;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"recon")!= NULL)
    {
        terminalMissionLink->type = MissionTypeRecon;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"survey")!= NULL)
    {
        terminalMissionLink->type = MissionTypeSurvey;
    }


    if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"easy")!= NULL)
    {
        terminalMissionLink->difficulty = MissionDifficulty_Easy;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"medium")!= NULL)
    {
        terminalMissionLink->difficulty = MissionDifficulty_Medium;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"hard")!= NULL)
    {
        terminalMissionLink->difficulty = MissionDifficulty_Hard;
    }


    if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"rebel")!= NULL)
    {
        terminalMissionLink->faction = MissionFaction_Rebel;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"neutral")!= NULL)
    {
        terminalMissionLink->faction = MissionFaction_Neutral;
    }
    else if(strstr(terminalMissionLink->missiontype->stf.getAnsi(),"imperial")!= NULL)
    {
        terminalMissionLink->faction = MissionFaction_Imperial;
    }


}

//======================================================================================================================
// The missions a terminal offers: its own links (mission_terminal_mission_
// types, which the base data has for one terminal), else those of its
// kind, by the terminal's name (docs/FACTIONS.md, faction missions).

Terminal_Type* MissionManager::_terminalMissions(uint64 terminalId)
{
    TerminalMap::iterator it = mTerminalMap.find(terminalId);
    if (it != mTerminalMap.end())
    {
        return it->second;
    }
    Terminal* terminal = dynamic_cast<Terminal*>(gWorldManager->getObjectById(terminalId));
    if (!terminal)
    {
        return NULL;
    }
    const std::string kind = terminal->getName().getAnsi();
    std::map<std::string, Terminal_Type*>::iterator kindIt = mKindTerminals.find(kind);
    if (kindIt != mKindTerminals.end())
    {
        return kindIt->second;
    }
    // Built on first use: the mission types whose names suit the kind.
    Terminal_Type* type = new Terminal_Type;
    type->id = 0;
    std::vector<std::string> wanted;
    const char* levels[3] = {"easy", "medium", "hard"};
    for (const char* level : levels)
    {
        if (kind == "terminal_mission")
        {
            wanted.push_back(std::string("mission_deliver_neutral_") + level);
            // Destroy missions only where there are lairs, or camps, for them.
            if (NpcManager::Instance()->wildLairs().missionKind(false, 0, 1000))
            {
                wanted.push_back(std::string("mission_destroy_neutral_") + level + "_creature");
            }
            if (NpcManager::Instance()->wildLairs().missionKind(true, 0, 1000))
            {
                wanted.push_back(std::string("mission_destroy_neutral_") + level + "_npc");
            }
        }
        else if (kind == "terminal_mission_imperial" || kind == "terminal_mission_rebel")
        {
            // Deliveries; the destroy missions (enemy depots and outposts)
            // wait for the sides' camps to target.
            const std::string side = kind == "terminal_mission_imperial" ? "imperial" : "rebel";
            wanted.push_back("mission_deliver_" + side + "_" + level);
        }
        else if (kind == "terminal_mission_bounty")
        {
            wanted.push_back(std::string("mission_bounty_neutral_") + level);
        }
    }
    for (MissionMap::iterator mt = mMissionMap.begin(); mt != mMissionMap.end(); ++mt)
    {
        const std::string name = mt->second->stf.getAnsi();
        if (std::find(wanted.begin(), wanted.end(), name) == wanted.end() || !mt->second->content)
        {
            continue;
        }
        Terminal_Mission_Link* link = new Terminal_Mission_Link;
        link->id = 0;
        link->terminal = 0;
        link->mission_type = mt->second->id;
        link->content = mt->second->content;
        link->name = mt->second->nameprovided;
        link->missiontype = mt->second;
        _describeLink(link);
        type->list.push_back(link);
    }
    LOG(INFO) << "Missions: " << type->list.size() << " mission types for " << kind << " terminals";
    mKindTerminals[kind] = type;
    return type;
}

//======================================================================================================================


void MissionManager::entertainerStopped(PlayerObject* player)
{
    Datapad* datapad = player ? player->getDataPad() : NULL;
    if(!datapad || !datapad->hasMission())
        return;

    MissionList::iterator it = datapad->getMissions()->begin();
    for(; it != datapad->getMissions()->end(); ++it)
    {
        MissionObject* mission = dynamic_cast<MissionObject*>(*it);
        if(!mission || !mission->getInProgress()
                || (mission->getMissionType() != dancer && mission->getMissionType() != musician))
            continue;

        // In its last seconds the timer is as good as done: let it end.
        if(mission->getEntertainingTimer() && mission->getPerformanceStart()
                && Anh_Utils::Clock::getSingleton()->getLocalTime() + 2000 >= mission->getPerformanceStart() + kPerformanceTime)
            continue;

        const uint64 timer = mission->getEntertainingTimer();
        mission->setInProgress(false);
        mission->setEntertainingTimer(0);
        player->endBuff(timer, BuffEnd::Removed);
        gMessageLib->SendSystemMessage(L"You stopped performing before your mission's time was up. Perform at the mission's location again to start over.", player);
    }
}

void MissionManager::missionCompleteEntertainer(PlayerObject* player,uint64 timer)
{
    // Only a connected player with a datapad can complete anything.
    if(!player || !player->isConnected())
        return;

    Datapad* datapad			= player->getDataPad();

    if(datapad && datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getInProgress() == false) {
                ++it;
                continue;
            }
            if(mission->getMissionType() == dancer || mission->getMissionType() == musician)
            {
                // Only this mission's own timer ending counts. Stopping
                // early already cancelled it (entertainerStopped), so the
                // player performed the whole time; a stop in the last
                // seconds (out of action as the timer ended) still counts.
                if(mission->getEntertainingTimer() != timer) { ++it; continue; }

                if(glm::distance(player->mPosition, mission->getDestination().Coordinates) < 20)
                {
                    missionComplete(player,mission);
                    datapad->removeMission(mission);
                    delete mission;
                    return;
                }

                // Moved away: the performance doesn't count.
                mission->setInProgress(false);
                mission->setEntertainingTimer(0);
                gMessageLib->SendSystemMessage(L"You must stay at the mission's location to complete it. Perform there again to try once more.", player);
                return;
            }
            ++it;
        }
    }

    return;
}
//======================================================================================================================


/*
 * Player aborted the mission
*/
void MissionManager::missionAbort(PlayerObject* player, uint64 mission_id)
{
    Datapad* datapad			= player->getDataPad();
    if(!datapad)
    {
        return;
    }

    MissionObject* mission = datapad->getMissionById(mission_id);
    if(mission)
    {
        //If we failed an entertainer mission then we need to remove the timer associated with it.
        if(mission->getMissionType() == dancer || mission->getMissionType() == musician)
        {
            if(mission->getInProgress())
            {
                const uint64 timer = mission->getEntertainingTimer();
                mission->setInProgress(false);
                mission->setEntertainingTimer(0);
                player->endBuff(timer, BuffEnd::Removed);
            }
        }

        _returnCraftingSchematic(player, mission);
        _forgetMission(player, mission);
        if(mission->getMissionType() == destroy && mission->getLairId())
        {
            NpcManager::Instance()->wildLairs().abandon(mission->getLairId(), mission->getDestination().Coordinates);
        }

        datapad->removeMission(mission);
        gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "incomplete"), player);
        gMessageLib->sendSetWaypointActiveStatus(mission->getWaypoint(),false,player);
        gMessageLib->sendMissionAbort(mission,player);
        gMessageLib->sendContainmentMessage(mission->getId(), datapad->getId(), 4, player);
        gMessageLib->sendDestroyObject(mission_id,player);

        delete mission;
    }
    else
    {
        DLOG(WARNING) << "ERROR: Attempt to abort an invalid mission, with id "<<static_cast<int>(mission_id)<< ", from the datapad.";
    }

    return;
}
//======================================================================================================================


void MissionManager::missionFailed(PlayerObject* player, MissionObject* mission)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "failed"), player);


    //If we failed an entertainer mission then we need to remove the timer associated with it.
    if(mission->getMissionType() == dancer || mission->getMissionType() == musician)
    {
        if(mission->getInProgress())
        {
            const uint64 timer = mission->getEntertainingTimer();
            mission->setInProgress(false);
            mission->setEntertainingTimer(0);
            player->endBuff(timer, BuffEnd::Removed);
        }
    }

    _returnCraftingSchematic(player, mission);
    _forgetMission(player, mission);

    //remove mission
    gMessageLib->sendSetWaypointActiveStatus(mission->getWaypoint(),false,player);
    gMessageLib->sendDestroyObject(mission->getId(),player);

}
//======================================================================================================================


void MissionManager::missionFailedEntertainer(PlayerObject* player)
{
    Datapad* datapad			= player->getDataPad();

    if(datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getMissionType() == dancer || mission->getMissionType() == musician)
            {
                if(!mission->getInProgress()) {
                    ++it;
                    continue;
                }
                if(glm::distance(player->mPosition, mission->getDestination().Coordinates) < 20)
                {
                    missionFailed(player,mission);
                    it = datapad->removeMission(it);
                    delete mission;
                    return;
                }
            }
            ++it;
        }
    }
}
//======================================================================================================================


bool MissionManager::checkDeliverMission(PlayerObject* player,NPCObject* npc)
{
    Datapad* datapad			= player->getDataPad();

    if(datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getMissionType() == deliver && mission->isHere())
            {
                if(!mission->getPickedUp() && isMissionNpc(npc, mission->getStartNPC(), mission->getStart()))
                {
                    //This is the start npc for the deliver mission
                    char mp[10];
                    sprintf(mp,"m%dp",mission->getNum());
                    gMessageLib->SendSpatialChat(npc, OutOfBand(mission->getTitleFile().getAnsi(), mp), NULL, player->getId());
                    mission->setStartNPC(NULL);
                    mission->setPickedUp(true);
                    gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "deliver_received_data"), player);
                    _moveWaypoint(player, mission, mission->getDestination().Coordinates, mission->getDestination().PlanetCRC);
                    _saveMission(player, mission);
                    return true;
                }
                else if(mission->getPickedUp() && isMissionNpc(npc, mission->getDestinationNPC(), mission->getDestination()))
                {
                    //This is the end npc for the deliver mission.
                    char mr[10];
                    sprintf(mr,"m%dr",mission->getNum());
                    gMessageLib->SendSpatialChat(npc, OutOfBand(mission->getTitleFile().getAnsi(), mr), NULL, player->getId());
                    missionComplete(player,mission);
                    mission->setDestinationNPC(NULL);
                    it = datapad->removeMission(it);
                    delete mission;
                    return true;
                }
            }

            ++it;
        }
    }

    return false;
}
//======================================================================================================================

void MissionManager::checkMusicianMission(PlayerObject* player)
{
    Datapad* datapad			= player->getDataPad();

    if(datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getMissionType() == musician)
            {
                if(mission->getInProgress())
                {
                    ++it;
                    continue;
                }

                if(mission->isHere() && glm::distance(player->mPosition, mission->getDestination().Coordinates) < 20)
                {
                    mission->setEntertainingTimer(startPerformanceTimer(player));
                    mission->setPerformanceStart(Anh_Utils::Clock::getSingleton()->getLocalTime());
                    // The timer buff has no icon: say that it started.
                    gMessageLib->SendSystemMessage(L"You start performing for your mission. Keep it up here for 10 minutes.", player);
                    mission->setInProgress(true);
                }
            }
            ++it;
        }
    }
}
//======================================================================================================================


void MissionManager::checkDancerMission(PlayerObject* player)
{
    Datapad* datapad			= player->getDataPad();

    if(datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getMissionType() == dancer)
            {
                if(mission->getInProgress()) {
                    ++it;
                    continue;
                }
                if(mission->isHere() && glm::distance(player->mPosition, mission->getDestination().Coordinates) < 20)
                {
                    mission->setEntertainingTimer(startPerformanceTimer(player));
                    mission->setPerformanceStart(Anh_Utils::Clock::getSingleton()->getLocalTime());
                    // The timer buff has no icon: say that it started.
                    gMessageLib->SendSystemMessage(L"You start performing for your mission. Keep it up here for 10 minutes.", player);
                    mission->setInProgress(true);
                }
            }
            ++it;
        }
    }

    return;
}
//======================================================================================================================


void MissionManager::checkSurveyMission(PlayerObject* player,CurrentResource* resource,ResourceLocation highestDist)
{
    Datapad* datapad			= player->getDataPad();

    if(datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getMissionType() == survey && mission->isHere())
            {
                if(mission->getTargetResource() == resource->getType())
                {
                    if(mission->getDifficulty() <= (highestDist.ratio*100))
                    {
                        if(glm::distance(mission->getStart().Coordinates, highestDist.position) > 1024)
                        {
                            missionComplete(player,mission);
                            it = datapad->removeMission(it);
                            delete mission;
                            return;
                        }
                        else
                        {


                            int8 sm[500];
                            sprintf(sm,"That resource pocket is too close (%" PRIu32" meters) to the mission giver to be useful to them. Go find one at least %" PRIu32" meters away to complete your survey mission. ",
                                    static_cast<uint32>(glm::distance(mission->getStart().Coordinates, highestDist.position)),
                                    (1024 - (int)glm::distance(mission->getStart().Coordinates, highestDist.position)));

                            BString s = BString(sm);
                            s.convert(BSTRType_Unicode16);
                            gMessageLib->SendSystemMessage(s.getUnicode16(), player);
                        }
                    }
                }
            }
            ++it;
        }

    }

}
//======================================================================================================================


bool MissionManager::checkCraftingMission(PlayerObject* player,NPCObject* npc)
{
    Datapad* datapad			= player->getDataPad();

    if(datapad->hasMission()) //player has a mission
    {
        MissionList::iterator it = datapad->getMissions()->begin();
        while(it != datapad->getMissions()->end())
        {
            MissionObject* mission = dynamic_cast<MissionObject*>(*it);
            if(mission->getMissionType() == crafting && mission->isHere())
            {
                if(!mission->getPickedUp() && isMissionNpc(npc, mission->getStartNPC(), mission->getStart()))
                {
                    //This is the supplier: the part's three components.
                    const int part = mission->getCraftingPart();
                    Inventory* inventory = player->getInventory();
                    if(part >= 0 && inventory)
                    {
                        if(!inventory->checkCapacity(3, player, true))
                        {
                            return true;
                        }
                        for(int slot = 0; slot < 3; ++slot)
                        {
                            uint32 type = _craftingItemType(slotPartTemplate(part, slot));
                            if(type)
                            {
                                gObjectFactory->requestNewDefaultItem(inventory, ItemFamily_Component, type, inventory->getId(), 99, glm::vec3(), "");
                            }
                        }
                    }
                    char mp[10];
                    sprintf(mp,"m%dp",mission->getNum());
                    gMessageLib->SendSpatialChat(npc, OutOfBand(mission->getTitleFile().getAnsi(), mp), NULL, player->getId());
                    mission->setStartNPC(NULL);
                    mission->setPickedUp(true);
                    if(part >= 0)
                        gMessageLib->SendSystemMessage(L"You have received the components. Assemble the part with a crafting tool, then take it to the waypoint.", player);
                    else
                        gMessageLib->SendSystemMessage(::common::OutOfBand("mission/mission_generic", "deliver_received_data"), player);
                    _moveWaypoint(player, mission, mission->getDestination().Coordinates, mission->getDestination().PlanetCRC);
                    _saveMission(player, mission);
                    return true;
                }
                else if(mission->getPickedUp() && isMissionNpc(npc, mission->getDestinationNPC(), mission->getDestination()))
                {
                    //This is the customer: they take the finished part.
                    const int part = mission->getCraftingPart();
                    Inventory* inventory = player->getInventory();
                    if(part >= 0 && inventory)
                    {
                        const uint32 partType = _craftingItemType(craftedPartTemplate(part));
                        Item* finished = NULL;
                        for(uint64 id : *inventory->getObjects())
                        {
                            Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
                            if(item && item->getItemFamily() == ItemFamily_Mission && item->getItemType() == partType)
                            {
                                finished = item;
                                break;
                            }
                        }
                        if(!finished)
                        {
                            gMessageLib->SendSystemMessage(L"You do not have the finished part in your inventory.", player);
                            return true;
                        }
                        gContainerManager->deleteObject(finished, inventory);
                        _returnCraftingSchematic(player, mission);
                    }
                    char mr[10];
                    sprintf(mr,"m%dr",mission->getNum());
                    gMessageLib->SendSpatialChat(npc, OutOfBand(mission->getTitleFile().getAnsi(), mr), NULL, player->getId());
                    missionComplete(player,mission);
                    mission->setDestinationNPC(NULL);
                    it = datapad->removeMission(it);
                    delete mission;
                    return true;
                }
            }

            ++it;
        }
    }

    return false;
}
//======================================================================================================================


bool MissionManager::checkReconMission(MissionObject* mission)
{
    if (mission->getMissionType() != recon) return false;

    PlayerObject* owner = mission->getOwner();
    bool moved = false;
    if(groundDistance(owner->getWorldPosition(), mission->getDestination().Coordinates) < 128.0f && _makeRoom(mission, &moved) && moved)
    {
        _moveWaypoint(owner, mission, mission->getDestination().Coordinates, mission->getDestination().PlanetCRC);
        _saveMission(owner, mission);
    }

    if(groundDistance(owner->getWorldPosition(), mission->getDestination().Coordinates) < 20)
    {
        Datapad* datapad			= mission->getOwner()->getDataPad();
        missionComplete(mission->getOwner(),mission);
        gWorldManager->removeMissionFromProcess(mission->getTaskId());
        datapad->removeMission(mission);
        delete mission;
    }



    return true;
}
//======================================================================================================================


bool MissionManager::checkDestroyMission(MissionObject* mission)
{
    PlayerObject* owner = mission->getOwner();
    if(mission->getMissionType() != destroy || mission->getLairsTypeId() == 0 || !owner)
    {
        mission->setTaskId(0);	// the scheduler drops the task
        return false;
    }

    // keep checking until the owner is close (outside, positions are world)
    if(owner->getParentId() != 0 ||
       groundDistance(owner->mPosition, mission->getDestination().Coordinates) > 128.0f)
    {
        return true;
    }

    // Somebody has built there on the player's way: another place, where he
    // may have to walk on to.
    bool moved = false;
    if(!_makeRoom(mission, &moved))
    {
        return true;	// no room now, try again next time
    }
    if(moved)
    {
        _moveWaypoint(owner, mission, mission->getDestination().Coordinates, mission->getDestination().PlanetCRC);
        _saveMission(owner, mission);
        if(groundDistance(owner->mPosition, mission->getDestination().Coordinates) > 128.0f)
        {
            return true;
        }
    }

    uint64 lairId = gWorldManager->getRandomNpNpcIdSequence();
    if(lairId == 0)
    {
        return true;	// no id free now, try again next time
    }

    PendingLair pending;
    pending.missionId = mission->getId();
    pending.ownerId = owner->getId();
    pending.number = mission->getSaveNumber();
    pending.position = mission->getDestination().Coordinates;
    mPendingLairs[lairId] = pending;
    mission->setLairId(lairId);
    gNonPersistentNpcFactory->requestLairObject(this, mission->getLairsTypeId(), lairId);

    // The exact location.
    _moveWaypoint(owner, mission, mission->getDestination().Coordinates, mission->getDestination().PlanetCRC);
    _saveMission(owner, mission);

    LOG(INFO) << "Destroy mission " << mission->getId() << ": lair " << lairId << " (lairs " << mission->getLairsTypeId()
              << ") requested at " << pending.position.x << ", " << pending.position.z;

    mission->setTaskId(0);	// done: the scheduler drops the task
    return false;
}

//======================================================================================================================

void MissionManager::handleObjectReady(Object* object)
{
    LairObject* lair = dynamic_cast<LairObject*>(object);
    if(!lair)
    {
        return;
    }

    std::map<uint64, PendingLair>::iterator it = mPendingLairs.find(lair->getId());
    if(it == mPendingLairs.end())
    {
        LOG(WARNING) << "Mission lair " << lair->getId() << " has no mission";
        lair->respawn();
        return;
    }
    PendingLair pending = it->second;
    mPendingLairs.erase(it);

    // The owner may have left and come back meanwhile, their mission with
    // another id.
    PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pending.ownerId));
    if(Datapad* datapad = owner ? owner->getDataPad() : NULL)
    {
        for(MissionObject* mission : *datapad->getMissions())
        {
            if(mission->getSaveNumber() == pending.number && mission->getMissionType() == destroy)
            {
                pending.missionId = mission->getId();
                mission->setLairId(lair->getId());
            }
        }
    }
    mMissionLairs[std::make_pair(pending.ownerId, pending.number)] = lair->getId();
    lair->setMission(pending.missionId, pending.ownerId);
    lair->mPosition.x = pending.position.x;
    lair->mPosition.z = pending.position.z;
    lair->mPosition.y = lair->getHeightAt2DPosition(pending.position.x, pending.position.z, true);
    lair->respawn();
}

//======================================================================================================================

bool MissionManager::_makeRoom(MissionObject* mission, bool* moved)
{
    *moved = false;
    const bool lair = mission->getMissionType() == destroy && mission->getLairsTypeId() != 0;
    const WildLairs& lairs = NpcManager::Instance()->wildLairs();
    Location destination = mission->getDestination();
    if((!lair && mission->getMissionType() != recon) || !mission->isHere() || !lairs.isBuiltUp(destination.Coordinates))
    {
        return true;
    }

    const glm::vec3 before = destination.Coordinates;
    bool found = lair ? lairs.findClearNear(before, &destination.Coordinates) : chooseReconSpot(before, 32.0f, 128.0f, &destination.Coordinates);
    if(!found && lair)
    {
        found = chooseLairSpot(before, &destination.Coordinates);
    }
    else if(!found)
    {
        found = chooseReconSpot(before, 50.0f, 500.0f, &destination.Coordinates);
    }
    if(!found)
    {
        LOG(INFO) << "Mission " << mission->getId() << ": built up at " << before.x << ", " << before.z << " and no room elsewhere now";
        return false;
    }
    mission->setDestination(destination);
    *moved = true;
    LOG(INFO) << "Mission " << mission->getId() << ": built up at " << before.x << ", " << before.z << ", now at "
              << destination.Coordinates.x << ", " << destination.Coordinates.z;
    return true;
}

//======================================================================================================================

void MissionManager::missionLairHasNoRoom(uint64 missionId, uint64 ownerId, uint64 lairId)
{
    for(auto it = mMissionLairs.begin(); it != mMissionLairs.end();)
    {
        it = it->second == lairId ? mMissionLairs.erase(it) : std::next(it);
    }

    // Logged off: at the next login the mission gets a new lair.
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(ownerId));
    Datapad* datapad = player ? player->getDataPad() : NULL;
    MissionObject* mission = datapad ? datapad->getMissionById(missionId) : NULL;
    if(mission && mission->getMissionType() == destroy && mission->getLairId() == lairId)
    {
        mission->setLairId(0);
        mission->setTaskId(gWorldManager->addMissionToProcess(mission));
    }
}

//======================================================================================================================

void MissionManager::missionLairDestroyed(uint64 missionId, uint64 ownerId, uint64 lairId)
{
    for(auto it = mMissionLairs.begin(); it != mMissionLairs.end();)
    {
        it = it->second == lairId ? mMissionLairs.erase(it) : std::next(it);
    }

    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(ownerId));
    if(!player)
    {
        return;	// logged off: at the next login the mission gets a new lair
    }
    Datapad* datapad = player->getDataPad();
    MissionObject* mission = datapad ? datapad->getMissionById(missionId) : NULL;
    if(!mission || mission->getMissionType() != destroy)
    {
        return;	// aborted meanwhile
    }

    LOG(INFO) << "Destroy mission " << missionId << " completed by " << ownerId;
    missionComplete(player, mission);
    datapad->removeMission(mission);
    delete mission;
}

//======================================================================================================================

// Saved missions (character_missions, migration 122): a row for each mission
// in the datapad, written when it is accepted and when its goods are picked
// up, deleted when it ends. They come back when the player's client has the
// scene, after a login or a trip to another planet.

void MissionManager::_moveWaypoint(PlayerObject* player, MissionObject* mission, const glm::vec3& position, uint32 planet)
{
    char name[300];
    snprintf(name, sizeof(name), "@%s:%s", mission->getTitleFile().getRawData(), mission->getTitle().getRawData());

    MissionObject updater;
    updater.clear();
    updater.setId(mission->getId());
    updater.setNameFile(mission->getNameFile().getRawData());
    updater.setName(mission->getName().getRawData());
    updater.getWaypoint()->setId(mission->getId() + 1);
    for(WaypointObject* waypoint : {mission->getWaypoint(), updater.getWaypoint()})
    {
        waypoint->setCoords(position);
        waypoint->setPlanetCRC(planet);
        waypoint->setName(name);
        waypoint->setActive(true);
    }
    gMessageLib->sendMISO_Delta(&updater, player);
}

//======================================================================================================================

void MissionManager::showWaypoint(PlayerObject* player, MissionObject* mission, const glm::vec3& position, uint32 planet)
{
    _moveWaypoint(player, mission, position, planet);
    _saveMission(player, mission);
}

//======================================================================================================================

void MissionManager::bountyDone(PlayerObject* player, MissionObject* mission)
{
    Datapad* datapad = player->getDataPad();
    missionComplete(player, mission);
    datapad->removeMission(mission);
    delete mission;
}

void MissionManager::bountyFailed(PlayerObject* player, MissionObject* mission)
{
    missionFailed(player, mission);
    player->getDataPad()->removeMission(mission);
    delete mission;
}

//======================================================================================================================

void MissionManager::_saveMission(PlayerObject* player, MissionObject* mission)
{
    if(!mission->getSaveNumber())
    {
        return;
    }
    const Location start = mission->getStart();
    const Location destination = mission->getDestination();
    const glm::vec3 waypoint = mission->getWaypoint()->getCoords();
    ResourceType* resource = mission->getTargetResource();
    BString creator = mission->getCreator();
    creator.convert(BSTRType_ANSI);

    // Only survey missions set their resource; clear() leaves an old one.
    const uint32 resourceId = mission->getMissionType() == survey && resource ? resource->getId() : 0;

    mDatabase->executePreparedAsync(0, 0,
        std::string("REPLACE INTO ") + mDatabase->galaxy() + ".character_missions"
        " (character_id, number, type, text_number, title_file, title, detail_file, detail, creator, target, target_model,"
        " difficulty, reward, faction, faction_points, start_x, start_y, start_z, start_planet,"
        " destination_x, destination_y, destination_z, destination_planet, waypoint_x, waypoint_y, waypoint_z, waypoint_planet,"
        " picked_up, resource_type, crafting_part, lairs_id, group_size)"
        " VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
        {std::to_string(player->getId()), std::to_string(mission->getSaveNumber()), std::to_string(mission->getMissionType()),
         std::to_string(mission->getNum()), mission->getTitleFile().getAnsi(), mission->getTitle().getAnsi(),
         mission->getDetailFile().getAnsi(), mission->getDetail().getAnsi(), creator.getAnsi(), mission->getTarget().getAnsi(),
         std::to_string(mission->getTargetModel()), std::to_string(mission->getDifficulty()), std::to_string(mission->getReward()),
         mission->getFaction(), std::to_string(mission->getFactionPoints()),
         std::to_string(start.Coordinates.x), std::to_string(start.Coordinates.y), std::to_string(start.Coordinates.z), std::to_string(start.PlanetCRC),
         std::to_string(destination.Coordinates.x), std::to_string(destination.Coordinates.y), std::to_string(destination.Coordinates.z),
         std::to_string(destination.PlanetCRC), std::to_string(waypoint.x), std::to_string(waypoint.y), std::to_string(waypoint.z),
         std::to_string(mission->getWaypoint()->getPlanetCRC()), std::to_string(mission->getPickedUp() ? 1 : 0),
         std::to_string(resourceId), std::to_string(mission->getCraftingPart()), std::to_string(mission->getLairsTypeId()),
         std::to_string(mission->getGroupSize())});
}

//======================================================================================================================

void MissionManager::_forgetMission(PlayerObject* player, MissionObject* mission)
{
    if(!mission->getSaveNumber())
    {
        return;
    }
    if(BountyManager::isBounty(mission))
    {
        gBountyManager->ended(player->getId());
    }
    mDatabase->executeAsyncSql(std::string("DELETE FROM ") + mDatabase->galaxy() + ".character_missions WHERE character_id = "
                               + std::to_string(player->getId()) + " AND number = " + std::to_string(mission->getSaveNumber()));

    // An aborted mission's lair stays, but is no other mission's: ids and
    // numbers are used again.
    auto it = mMissionLairs.find(std::make_pair(player->getId(), mission->getSaveNumber()));
    if(it != mMissionLairs.end())
    {
        if(LairObject* lair = dynamic_cast<LairObject*>(gWorldManager->getObjectById(it->second)))
        {
            lair->setMission(mission->getId(), 0);
        }
        mMissionLairs.erase(it);
    }
    mission->setSaveNumber(0);
}

//======================================================================================================================

void MissionManager::loadMissions(PlayerObject* player)
{
    Datapad* datapad = player->getDataPad();
    if(!datapad || datapad->getMissionsState() != Datapad::Missions_NotLoaded)
    {
        return;
    }
    datapad->setMissionsState(Datapad::Missions_Loading);

    const uint64 playerId = player->getId();
    mDatabase->executeAsyncSql(std::string("SELECT number, type, text_number, title_file, title, detail_file, detail, creator, target,"
        " target_model, difficulty, reward, faction, faction_points, start_x, start_y, start_z, start_planet,"
        " destination_x, destination_y, destination_z, destination_planet, waypoint_x, waypoint_y, waypoint_z, waypoint_planet,"
        " picked_up, resource_type, crafting_part, lairs_id, group_size FROM ") + mDatabase->galaxy()
        + ".character_missions WHERE character_id = " + std::to_string(playerId) + " ORDER BY number",
        [this, playerId] (DatabaseResult* result) { _restoreMissions(playerId, result); });
}

//======================================================================================================================

void MissionManager::_restoreMissions(uint64 playerId, DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    Datapad* datapad = player ? player->getDataPad() : NULL;
    if(!datapad || datapad->getMissionsState() != Datapad::Missions_Loading)
    {
        return;		// gone again
    }
    datapad->setMissionsState(Datapad::Missions_Loaded);
    if(!result || !result->getResultSet())
    {
        LOG(WARNING) << "Missions of player " << playerId << " could not be loaded (have migrations 122 and 123 run?)";
        return;
    }

    uint32 count = 0;
    std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
    while(rows->next())
    {
        MissionObject* mission = new MissionObject(player, datapad->getId());
        if(!datapad->addMission(mission))
        {
            LOG(WARNING) << "Mission " << rows->getUInt("number") << " of player " << playerId << " does not fit the datapad";
            delete mission;
            break;
        }
        auto place = [&rows] (const std::string& name)
        {
            Location location;
            location.Coordinates = glm::vec3(static_cast<float>(rows->getDouble(name + "_x")), static_cast<float>(rows->getDouble(name + "_y")),
                                             static_cast<float>(rows->getDouble(name + "_z")));
            location.CellID = 0;
            location.PlanetCRC = rows->getUInt(name + "_planet");
            return location;
        };
        auto text = [&rows] (const char* name) { return std::string(rows->getString(name).c_str()); };

        mission->setSaveNumber(static_cast<uint8>(rows->getUInt("number")));
        mission->setMissionType(rows->getUInt("type"));
        mission->setNum(rows->getInt("text_number"));
        mission->setTitleFile(text("title_file").c_str());
        mission->setTitle(text("title").c_str());
        mission->setNameFile(text("title_file").c_str());
        mission->setName(text("title").c_str());
        mission->setDetailFile(text("detail_file").c_str());
        mission->setDetail(text("detail").c_str());
        mission->setCreator(text("creator").c_str());
        mission->setTarget(text("target").c_str());
        mission->setTargetModel(rows->getUInt("target_model"));
        mission->setDifficulty(rows->getInt("difficulty"));
        mission->setReward(rows->getInt("reward"));
        mission->setFaction(text("faction"), rows->getInt("faction_points"));
        mission->setStart(place("start"));
        mission->setDestination(place("destination"));
        mission->setPickedUp(rows->getUInt("picked_up") != 0);
        mission->setTargetResource(gResourceManager->getResourceTypeById(rows->getUInt("resource_type")));
        mission->setCraftingPart(rows->getInt("crafting_part"));
        mission->setLairsTypeId(rows->getUInt64("lairs_id"));
        mission->setGroupSize(rows->getUInt("group_size"));

        const Location waypoint = place("waypoint");
        if(waypoint.PlanetCRC)
        {
            const std::string name = "@" + text("title_file") + ":" + text("title");
            mission->getWaypoint()->setCoords(waypoint.Coordinates);
            mission->getWaypoint()->setPlanetCRC(waypoint.PlanetCRC);
            mission->getWaypoint()->setName(name.c_str());
            mission->getWaypoint()->setActive(true);
        }

        gMessageLib->sendCreateMission(mission, datapad->getId(), player);
        mission->sendAttributes(player);

        // What the zone did for it: the schematic lent for a crafting
        // mission, watching for the player at a recon's or destroy's place.
        if(mission->getMissionType() == crafting)
        {
            if(uint64 schematicId = _craftingSchematicId(mission->getCraftingPart()))
            {
                player->addMissionSchematic(schematicId);
            }
        }
        if(BountyManager::isBounty(mission))
        {
            gBountyManager->restored(player, mission);
        }
        if(mission->isHere() && mission->getMissionType() == recon)
        {
            mission->setTaskId(gWorldManager->addMissionToProcess(mission));
        }
        if(mission->isHere() && mission->getMissionType() == destroy && mission->getLairsTypeId() != 0)
        {
            auto standing = mMissionLairs.find(std::make_pair(playerId, mission->getSaveNumber()));
            LairObject* lair = standing == mMissionLairs.end() ? NULL : dynamic_cast<LairObject*>(gWorldManager->getObjectById(standing->second));
            if(lair)
            {
                lair->setMission(mission->getId(), playerId);
                mission->setLairId(lair->getId());
            }
            else
            {
                mission->setTaskId(gWorldManager->addMissionToProcess(mission));
            }
        }
        ++count;
    }
    if(count)
    {
        LOG(INFO) << "Brought back " << count << " mission(s) of player " << playerId;
    }
}

//======================================================================================================================

MissionObject* MissionManager::generateDestroyMission(MissionObject* mission, uint64 terminal_id)
{


    mission->setMissionType(destroy); //crc = destroy

    //find the missiondata for the respective terminal
    Terminal_Mission_Link* link = NULL;

    // One of the terminal's destroy missions (easy, medium or hard; against a
    // creature's lair or an NPC camp).
    if(Terminal_Type* terminal = _terminalMissions(terminal_id))
    {
        std::vector<Terminal_Mission_Link*> links;
        for(Terminal_Mission_Link* offered : terminal->list)
        {
            if(offered->type == MissionTypeDestroy)
            {
                links.push_back(offered);
            }
        }
        if(!links.empty())
        {
            link = links[gRandom->getRand() % links.size()];
        }
    }

    int mission_num;

    if(link)
    {
        //now set the stf
        char s[255];
        sprintf(s,"mission/%s",link->missiontype->stf.getAnsi());
        mission->setTitleFile(s);

        //the mission within the stf
        mission_num = (gRandom->getRand() % link->content)+1;
        mission->setNum(mission_num);

        //Mission Title
        sprintf(mt,"m%dt",mission_num);
        mission->setTitle(mt);


        //Mission Description
        sprintf(md,"m%dd",mission_num);

        mission->setDetailFile(s);
        mission->setDetail(md);

        //still have to sort out the names of the mission givers
    }
    else
    {
        DLOG(INFO) << "MissionManager : No mission file associated";

        return NULL;

    }


    // Its target: one of the planet's own kinds of lair or camp, of a level
    // that suits the text (reconstructed: easy to 11, as far as the 2004
    // guide's creatures go; medium to 20; hard above).
    const std::string text = link->missiontype->stf.getAnsi();
    int32 minLevel = 1;
    int32 maxLevel = 11;
    if(text.find("_medium") != std::string::npos)
    {
        minLevel = 12;
        maxLevel = 20;
    }
    else if(text.find("_hard") != std::string::npos)
    {
        minLevel = 21;
        maxLevel = 1000;
    }
    WildLairs& lairs = NpcManager::Instance()->wildLairs();
    const WildLairs::Kind* target = lairs.missionKind(text.find("_npc") != std::string::npos, minLevel, maxLevel);
    if(!target)
    {
        return NULL;
    }

    // Where: 500 m to 1.5 km away (reconstructed), out of town and on land.
    const glm::vec3 from = mission->getOwner()->getWorldPosition();
    Location destination;
    destination.CellID = 0;
    destination.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
    if(!chooseLairSpot(from, &destination.Coordinates))
    {
        return NULL;
    }
    mission->setDestination(destination);
    mission->setLairsTypeId(target->lairsId);
    mission->setTargetModel(BString(target->model.c_str()).getCrc());
    mission->setTarget(target->name.c_str());

    //Creator

    sprintf(mo,"m%do",mission_num);
    BString moS(mo);
    NameMap nameMap = link->missiontype->names;
    NameMap::iterator NameMapIt = nameMap.find(moS.getCrc());
    if(NameMapIt != nameMap.end())
    {
        sprintf(mo,"%s",(*NameMapIt).second->name.getAnsi());
        mission->setCreator(mo);
        //mo = (*NameMapIt).second->name.getAnsi();
    }
    else if (!mNameMap.empty())
    {
        uint32 selected = gRandom->getRand() % this->mNameMap.size();

        NameMap::iterator it = mNameMap.find(selected);
        mission->setCreator((*it).second->name.getAnsi());
    }
    else
    {
        mission->setCreator(creators[gRandom->getRand() % 9]);
    }

    // Difficulty and pay by the target's level: about 100 credits a level
    // (reconstructed, no source gives the pay).
    mission->setDifficulty(target->level);
    mission->setReward(100 + target->level * (80 + gRandom->getRand() % 41));

    return mission;
}
//=============================================================================


// A bounty (docs/BOUNTY_HUNTER.md): one of the client's 25 easy, 50 medium or 25 hard ones, by what the hunter has learned. "Bounty missions do not
// display locations" (swganh wiki).

MissionObject* MissionManager::generateBountyMission(MissionObject* mission, uint64 terminal)
{
    if (gBountyManager->offerJedi(mission->getOwner(), mission))
    {
        // One of the client's six for Jedi; two of them say who asks for it.
        const int number = gRandom->getRand() % 6 + 1;
        const std::string key = "m" + std::to_string(number);
        mission->setMissionType(bountry);
        mission->setNum(number);
        mission->setTitleFile("mission/mission_bounty_jedi");
        mission->setTitle((key + "t").c_str());
        mission->setDetailFile("mission/mission_bounty_jedi");
        mission->setDetail((key + "d").c_str());
        mission->setCreator(number == 1 ? "Jake the Fixer" : "Anonymous");
        return mission;
    }
    const ::common::BountyLevel* level = gBountyManager->offer(mission->getOwner(), mission);
    Terminal_Type* type = level ? _terminalMissions(terminal) : NULL;
    Terminal_Mission_Link* link = NULL;
    for(size_t i = 0; type && i < type->list.size(); ++i)
    {
        if(type->list[i]->type == MissionTypeBounty && static_cast<int>(type->list[i]->difficulty) + 1 == level->tier)
        {
            link = type->list[i];
        }
    }
    if(!link || !link->content)
    {
        return NULL;
    }
    mission->setMissionType(bountry);
    const int number = gRandom->getRand() % link->content + 1;
    const std::string file = std::string("mission/") + link->missiontype->stf.getAnsi();
    const std::string key = "m" + std::to_string(number);
    mission->setNum(number);
    mission->setTitleFile(file.c_str());
    mission->setTitle((key + "t").c_str());
    mission->setDetailFile(file.c_str());
    mission->setDetail((key + "d").c_str());
    const auto creator = link->missiontype->names.find(BString((key + "o").c_str()).getCrc());
    mission->setCreator(creator != link->missiontype->names.end() ? creator->second->name.getAnsi() : "Bounty Hunters' Guild");
    return mission;
}
//=============================================================================


MissionObject* MissionManager::generateDeliverMission(MissionObject* mission, uint64 terminal)
{
    mission->setMissionType(deliver);

    // The text: one of the terminal's delivery types (a faction terminal's
    // own side's, docs/FACTIONS.md), else the old neutral ones.
    missionData mission_deliver_hard[2] =
    {
        {"mission/mission_deliver_neutral_hard",25},
        {"mission/mission_deliver_neutral_hard_non_persistent_from_npc",15},
    };
    std::string stfName;
    int mission_num = 0;
    Terminal_Mission_Link* link = NULL;
    if (Terminal_Type* type = terminal ? _terminalMissions(terminal) : NULL)
    {
        std::vector<Terminal_Mission_Link*> deliveries;
        for (Terminal_Mission_Link* candidate : type->list)
        {
            if (candidate->type == MissionTypeDeliver && candidate->content)
            {
                deliveries.push_back(candidate);
            }
        }
        if (!deliveries.empty())
        {
            link = deliveries[gRandom->getRand() % deliveries.size()];
            stfName = std::string("mission/") + link->missiontype->stf.getAnsi();
            mission_num = (gRandom->getRand() % link->content) + 1;
        }
    }
    if (!link)
    {
        int stf_file = gRandom->getRand() % 2;
        stfName = mission_deliver_hard[stf_file].mSTF;
        mission_num = (gRandom->getRand() % mission_deliver_hard[stf_file].num)+1;
    }
    mission->setNum(mission_num);
    if (link && link->faction != MissionFaction_Neutral)
    {
        // Standing paid on completion: per difficulty (easy 1, medium 2,
        // hard 3) times factionMissionPoints (reconstructed).
        mission->setFaction(link->faction == MissionFaction_Imperial ? "imperial" : "rebel",
                            (static_cast<int32>(link->difficulty) + 1) * gFactionManager->missionPoints());
    }

    ObjectSet inRangeNPCs;

    // The pickup and drop-off NPCs are townsfolk within reach, as for
    // crafting missions; 30 m around the terminal rarely held two.
    townsfolkInRange(mission->getOwner(),1500,&inRangeNPCs);
    ObjectSet::iterator it = inRangeNPCs.begin();

    //Start & End
    bool found = false;
    Location mission_start;
    // glm leaves a vec3 uninitialised: the loop below tests for x == 0.
    mission_start.Coordinates = glm::vec3(0.0f);
    mission_start.CellID = 0;
    mission_start.PlanetCRC = 0;
    Location mission_dest;
    // glm leaves a vec3 uninitialised: the loop below tests for x == 0.
    mission_dest.Coordinates = glm::vec3(0.0f);
    mission_dest.CellID = 0;
    mission_dest.PlanetCRC = 0;

    //we may stall the main thread with the way it was done ???? however often enough the mission generation never finished!!!!!!!!!!!!!!!


    //get a list containing all suitable npcs and generate a random number corresponding to one of the npcs

    if(inRangeNPCs.size() < 2)
    {
        LOG(INFO) << "Deliver mission: " << inRangeNPCs.size() << " townsfolk within 1500 m of the player";
        return NULL;
    }


    uint32 count = 0;

    while(!found && !inRangeNPCs.empty())
    {
        count ++;
        // Fewer than two suitable NPCs (or resources) in range: give up rather
        // than loop for ever.
        if(count > 4 * inRangeNPCs.size() + 8)
        {
            LOG(INFO) << "MissionManager: nothing suitable in range for this mission (" << inRangeNPCs.size() << " candidates)";
            return NULL;
        }
        ++it;
        if(it == inRangeNPCs.end())
            it = inRangeNPCs.begin();

        // Outdoor townsfolk only: an NPC in a building has its position in
        // the room's coordinates, which would put the waypoint elsewhere.
        NPCObject* npc = dynamic_cast<NPCObject*>(*it);
        if(npc && npc->getParentId() == 0 && npc->getNpcFamily() == NpcFamily_Filler)
        {
            uint32 roll		= static_cast<uint32>(gRandom->getRand() / (RAND_MAX + 1.0) * (9 - 1) + 1);
            if((roll == 5)||(count > inRangeNPCs.size()))
            {
                if(mission_dest.Coordinates.x == 0)
                {
                    mission->setDestinationNPC(npc);
                    mission_dest.Coordinates = npc->mPosition;
                    mission_dest.CellID = 0;
                    mission_dest.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
                    mission->setDestination(mission_dest);
                }
                else if(mission_start.Coordinates.x == 0 && mission->getDestinationNPC() != npc)
                {
                    mission->setStartNPC(npc);
                    mission_start.Coordinates = npc->mPosition;
                    mission_start.CellID = 0;
                    mission_start.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
                    mission->setStart(mission_start);
                    found = true;
                }

            }
        }
    }

    //Creator: the mission text's own giver (e.g. the Imperial Security
    // Bureau) when it has one, else one of the planet's (mission_names).
    if (!mNameMap.empty())
    {
        NameMap::iterator pick = mNameMap.find(gRandom->getRand() % mNameMap.size());
        mission->setCreator(pick != mNameMap.end() ? pick->second->name.getAnsi() : creators[gRandom->getRand() % 9]);
    }
    else
    {
        mission->setCreator(creators[gRandom->getRand() % 9]);
    }
    if (link)
    {
        sprintf(mo,"m%do",mission_num);
        NameMap::iterator named = link->missiontype->names.find(BString(mo).getCrc());
        if (named != link->missiontype->names.end())
        {
            mission->setCreator(named->second->name.getAnsi());
        }
        else if (link->faction != MissionFaction_Neutral)
        {
            // A faction mission with no giver of its own: one of its side's,
            // as the client's faction mission files name them.
            static const char* const kImperial[5] = {"Imperial Security Bureau", "Imperial Intelligence",
                                                     "Imperial Army", "Imperial Navy", "COMPNOR"};
            static const char* const kRebel[4] = {"The Alliance to Restore the Republic", "Alliance High Command",
                                                  "Alliance Intelligence", "Alliance Procurement and Supply"};
            mission->setCreator(link->faction == MissionFaction_Imperial ? kImperial[gRandom->getRand() % 5]
                                                                         : kRebel[gRandom->getRand() % 4]);
        }
    }

    //Mission Title
    sprintf(mt,"m%dt",mission_num);

    mission->setTitleFile(stfName.c_str());
    mission->setTitle(mt);

    //Mission Description
    sprintf(md,"m%dd",mission_num);

    mission->setDetailFile(stfName.c_str());
    mission->setDetail(md);

    //Diffaculty
    mission->setDifficulty((gRandom->getRand() % 10)+3);

    //Payment
    mission->setReward((gRandom->getRand() % 300)+50);

    //Mission Target
    mission->setTargetModel(0xE191DBAB); //crc = object/tangible/mission/shared_mission_datadisk.iff

    return mission;
}
//=============================================================================


MissionObject* MissionManager::generateEntertainerMission(MissionObject* mission,int count)
{
    count < 5 ?
    mission->setMissionType(musician):
    mission->setMissionType(dancer);

    //Randomly choose an entertainer mission
    int mission_num = (gRandom->getRand() % 50)+1;
    mission->setNum(mission_num);

    ObjectSet inRangeNPCs;

    townsfolkInRange(mission->getOwner(),3000,&inRangeNPCs);
    //Start
    uint32 cntLoop = 0;
    bool found = false;
    Location mission_dest;
    // glm leaves a vec3 uninitialised: the loop below tests for x == 0.
    mission_dest.Coordinates = glm::vec3(0.0f);
    mission_dest.CellID = 0;
    mission_dest.PlanetCRC = 0;
    ObjectSet::iterator it = inRangeNPCs.begin();
    while(!found && !inRangeNPCs.empty())
    {
        cntLoop++;
        // Fewer than two suitable NPCs (or resources) in range: give up rather
        // than loop for ever.
        if(cntLoop > 4 * inRangeNPCs.size() + 8)
        {
            LOG(INFO) << "MissionManager: nothing suitable in range for this mission (" << inRangeNPCs.size() << " candidates)";
            return NULL;
        }
        ++it;
        if(it == inRangeNPCs.end())
            it = inRangeNPCs.begin();

        // Outdoor townsfolk only: an NPC in a building has its position in
        // the room's coordinates, which would put the waypoint elsewhere.
        NPCObject* npc = dynamic_cast<NPCObject*>(*it);
        if(npc && npc->getParentId() == 0 && npc->getNpcFamily() == NpcFamily_Filler)
        {
            uint32 roll		= static_cast<uint32>(gRandom->getRand() / (RAND_MAX + 1.0) * (9 - 1) + 1);
            if((roll == 5)||(cntLoop > inRangeNPCs.size()))
            {
                if(mission_dest.Coordinates.x == 0 && mission->getDestinationNPC() != npc)
                {
                    mission->setStartNPC(npc);
                    mission_dest.Coordinates = npc->mPosition;
                    mission_dest.CellID = 0;
                    mission_dest.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
                    mission->setDestination(mission_dest);
                    mission->setDestinationNPC(npc);
                    found = true;
                }
            }
        }
    }

    //Creator
    mission->setCreator(creators[gRandom->getRand() % 9]);

    //Mission Title
    sprintf(mt,"m%dt",mission_num);

    count < 5 ?
    mission->setTitleFile("mission/mission_npc_musician_neutral_easy") :
    mission->setTitleFile("mission/mission_npc_dancer_neutral_easy");
    mission->setTitle(mt);

    //Mission Description
    sprintf(md,"m%do",mission_num);

    count < 5 ?
    mission->setDetailFile("mission/mission_npc_musician_neutral_easy") :
    mission->setDetailFile("mission/mission_npc_dancer_neutral_easy");
    mission->setDetail(md);

    //Diffaculty
    mission->setDifficulty((gRandom->getRand() % 90)+3);

    //Payment
    mission->setReward((gRandom->getRand() % 2500)+500);

    //Target Name
    mission->setTarget("Entertainer");

    //Mission Target
    mission->setTargetModel(0x491099A6); //crc = object/tangible/instrument/shared_organ_max_rebo.iff

    return mission;
}
//=============================================================================


MissionObject* MissionManager::generateSurveyMission(MissionObject* mission)
{

    mission->setMissionType(survey);

    //Randomly choose a survey mission
    int mission_num = (gRandom->getRand() % 50)+1;
    mission->setNum(mission_num);

    //Creator
    mission->setCreator(creators[gRandom->getRand() % 9]);

    //Title
    sprintf(mt,"m%dt",mission_num);
    mission->setTitleFile("mission/mission_npc_survey_neutral_easy");
    mission->setTitle(mt);

    //Details
    sprintf(md,"m%do",mission_num);
    mission->setDetailFile("mission/mission_npc_survey_neutral_easy");
    mission->setDetail(md);

    // A mineral spawned on this planet now: the mission picked any mineral
    // type, often one not spawned anywhere, so it couldn't be completed. The
    // zone loads only this planet's spawns, marked current.
    std::vector<ResourceType*> spawned;
    ResourceIdMap* resources = gResourceManager->getResourceIdMap();
    for(ResourceIdMap::iterator rit = resources->begin(); rit != resources->end(); ++rit)
    {
        Resource* resource = rit->second;
        if(!resource || !resource->getCurrent() || !resource->getType())
            continue;
        ResourceType* type = resource->getType();
        if(strcmp(type->getResourceType().getRawData(), "mineral_resource") != 0)
            continue;
        if(std::find(spawned.begin(), spawned.end(), type) == spawned.end())
            spawned.push_back(type);
    }
    if(spawned.empty())
    {
        LOG(INFO) << "MissionManager: no mineral spawned on this planet for a survey mission";
        return NULL;
    }
    ResourceType* target = spawned[gRandom->getRand() % spawned.size()];
    mission->setTarget(target->getName().getRawData());
    mission->setTargetModel(target->getContainerModel().getCrc());
    mission->setTargetResource(target);

    //efficiency - A range from 30 - 70 is the best I can do without
    //knowning the min and max concentration of the given resource.
    //The CurrentResouce class needs to be modified to provide these values.
    mission->setDifficulty((gRandom->getRand() % 41) + 30); //value from 30 - 70

    //Reward
    mission->setReward(mission->getDifficulty() * ((gRandom->getRand() % 14) + 15)); //Difficulty * rand: 15-28

    Location destination;
    destination.Coordinates = mission->getOwner()->mPosition;
    destination.CellID = 0;
    destination.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
    mission->setStart(destination);
    // The mission list and details show the destination's planet: without
    // one, survey missions read "Unknown Planet". The survey can be done
    // anywhere on this planet, so the destination is where it was taken.
    mission->setDestination(destination);


    return mission;
}
//=============================================================================


MissionObject* MissionManager::generateCraftingMission(MissionObject* mission)
{
    mission->setMissionType(crafting);

    // The part to build: one whose schematic and items are loaded
    // (migration 021).
    int parts[kCraftingPartCount];
    int partCount = 0;
    for(int part = 0; part < kCraftingPartCount; ++part)
    {
        bool ready = _craftingSchematicId(part) && _craftingItemType(craftedPartTemplate(part));
        for(int slot = 0; ready && slot < 3; ++slot)
            ready = _craftingItemType(slotPartTemplate(part, slot)) != 0;
        if(ready)
            parts[partCount++] = part;
    }
    if(!partCount)
    {
        LOG(WARNING) << "MissionManager: no crafting mission parts loaded (has migration 021 run?)";
        return NULL;
    }
    const int target_part = parts[gRandom->getRand() % partCount];
    mission->setCraftingPart(target_part);

    // Title, description and creator: mission_npc_crafting_neutral_easy has
    // m1t-m50t (title) and m1d-m50d (description) in the Publish 14 client.
    int mission_num = (gRandom->getRand() % 50)+1;
    mission->setNum(mission_num);
    mission->setCreator(creators[gRandom->getRand() % 9]);
    sprintf(mt,"m%dt",mission_num);
    mission->setTitleFile("mission/mission_npc_crafting_neutral_easy");
    mission->setTitle(mt);
    sprintf(md,"m%dd",mission_num);
    mission->setDetailFile("mission/mission_npc_crafting_neutral_easy");
    mission->setDetail(md);

    ObjectSet inRangeNPCs;
    townsfolkInRange(mission->getOwner(),1500,&inRangeNPCs);

    uint32 cntLoop = 0;
    //Start & End
    bool found = false;
    Location mission_start;
    // glm leaves a vec3 uninitialised: the loop below tests for x == 0.
    mission_start.Coordinates = glm::vec3(0.0f);
    mission_start.CellID = 0;
    mission_start.PlanetCRC = 0;
    Location mission_dest;
    // glm leaves a vec3 uninitialised: the loop below tests for x == 0.
    mission_dest.Coordinates = glm::vec3(0.0f);
    mission_dest.CellID = 0;
    mission_dest.PlanetCRC = 0;
    ObjectSet::iterator it = inRangeNPCs.begin();
    while(!found && !inRangeNPCs.empty())
    {
        cntLoop++;
        // Fewer than two suitable NPCs (or resources) in range: give up rather
        // than loop for ever.
        if(cntLoop > 4 * inRangeNPCs.size() + 8)
        {
            LOG(INFO) << "MissionManager: nothing suitable in range for this mission (" << inRangeNPCs.size() << " candidates)";
            return NULL;
        }
        ++it;

        if(it == inRangeNPCs.end())
            it = inRangeNPCs.begin();

        // Outdoor townsfolk only: an NPC in a building has its position in
        // the room's coordinates, which would put the waypoint elsewhere.
        NPCObject* npc = dynamic_cast<NPCObject*>(*it);
        if(npc && npc->getParentId() == 0 && npc->getNpcFamily() == NpcFamily_Filler)
        {
            uint32 roll		= static_cast<uint32>(gRandom->getRand() / (RAND_MAX + 1.0) * (9 - 1) + 1);
            if((roll == 5)||(cntLoop > inRangeNPCs.size()))
            {
                if(mission_dest.Coordinates.x == 0)
                {
                    mission->setDestinationNPC(npc);
                    mission_dest.Coordinates = npc->mPosition;
                    mission_dest.CellID = 0;
                    mission_dest.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
                    mission->setDestination(mission_dest);
                }
                else if(mission_start.Coordinates.x == 0 && mission->getDestinationNPC() != npc)
                {
                    mission->setStartNPC(npc);
                    mission_start.Coordinates = npc->mPosition;
                    mission_start.CellID = 0;
                    mission_start.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
                    mission->setStart(mission_start);
                }
                else
                {
                    found = true;
                }
            }
        }
    }

    //Difficulty
    mission->setDifficulty((gRandom->getRand() % 41) + 40); //value from 30 - 80

    //Reward
    mission->setReward(mission->getDifficulty() * ((gRandom->getRand() % 14) + 15)); //Difficulty * rand: 15-28

    //Target: the part, as the client names it and its template's crc
    std::string targetName = std::string("@item_n:") + kCraftingParts[target_part].name;
    mission->setTarget(targetName.c_str());
    mission->setTargetModel(BString(craftedPartTemplate(target_part).c_str()).getCrc());

    return mission;
}
//=============================================================================


MissionObject* MissionManager::generateReconMission(MissionObject* mission)
{
    mission->setMissionType(recon);

    //TEMP

    //First is a stf file, second is number of missions in that file
    missionData mission_recon[3] =
    {
        {"mission/mission_npc_recon_neutral_easy",25},
        {"mission/mission_npc_recon_neutral_medium",50},
        {"mission/mission_npc_recon_neutral_hard",25},
    };

    //Randomly choose a stf file
    int stf_file = gRandom->getRand() % 3;

    //Randomly choose a mission in that file
    int mission_num = (gRandom->getRand() % mission_recon[stf_file].num)+1;
    mission->setNum(mission_num);

    //END TEMP

    //Position
    //int radius = 500; //500m radius
    Location destination;

    if(!chooseReconSpot(mission->getOwner()->getWorldPosition(), 50.0f, 500.0f, &destination.Coordinates))
    {
        return NULL;
    }
    destination.CellID = 0;
    destination.PlanetCRC = BString(gWorldManager->getPlanetNameThis()).getCrc();
    mission->setDestination(destination);

    //Creator
    mission->setCreator(creators[gRandom->getRand() % 9]);

    //Mission Title
    sprintf(mt,"m%dt",mission_num);

    mission->setTitleFile(mission_recon[stf_file].mSTF);
    mission->setTitle(mt);

    //Mission Description
    sprintf(md,"m%do",mission_num);

    mission->setDetailFile(mission_recon[stf_file].mSTF);
    mission->setDetail(md);

    //Difficulty
    mission->setDifficulty((gRandom->getRand() % 70)+20);

    //Payment
    mission->setReward((gRandom->getRand() % 10000)+1000);

    //Target
    mission->setTargetModel(0x45788EE2); //crc = object/tangible/mission/shared_mission_recon_target.iff

    return mission;
}
//=============================================================================
