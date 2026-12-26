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
#include "Camp.h"
#include "CampRegion.h"
#include "CampTerminal.h"
#include "Heightmap.h"
#include "Item_Enums.h"
#include "MedicManager.h"
#include "nonPersistantObjectFactory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "Scout.h"
#include "StructureManager.h"
#include "TangibleObject.h"
#include "UIManager.h"
#include "WorldManager.h"
#include "WorldManager.h"
#include "AttackableCreature.h"
#include "Inventory.h"
#include "GroupManager.h"
#include "CombatManager.h"
#include "CurrentResource.h"
#include "CraftingSession.h"
#include "Trade.h"
#include "Resource.h"
#include "ResourceContainer.h"
#include "ResourceManager.h"
#include "ResourceType.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include <cppconn/resultset.h>
#include "SkillManager.h"
#include "SkillEnums.h"
#include <algorithm>
#include <cctype>
#include <cstring>
#include <sstream>

#include "MessageLib/MessageLib.h"
#include "Utils/rand.h"

ScoutManager*	ScoutManager::mSingleton = NULL;


ScoutManager::ScoutManager() : mHidden(mRules), mAreaTrack(mRules)
{
    Database* database = gWorldManager->getDatabase();
    if (DatabaseResult* result = database->executeSynchSql("SELECT name, value FROM %s.scout_settings", database->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mRules.set(result->getResultSet()->getString(1).c_str(), result->getResultSet()->getDouble(2));
        }
        database->destroyResult(result);
    }
    if (DatabaseResult* result = database->executeSynchSql(
        "SELECT item_type, trapping, state, weakens, melee_defense, ranged_defense, state_defense, slows, health, action, mind, seconds,"
        " radius, effect, text FROM %s.trap_types", database->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            common::TrapType& trap = mTraps[row.getUInt(1)];
            trap.trapping = row.getInt(2);
            trap.state = row.getString(3).c_str();
            trap.weakens = row.getString(4).c_str();
            trap.meleeDefense = row.getInt(5);
            trap.rangedDefense = row.getInt(6);
            trap.stateDefense = row.getInt(7);
            trap.slows = row.getInt(8);
            for (int i = 0; i < 3; ++i)
            {
                trap.damage[i] = row.getInt(9 + i);
            }
            trap.seconds = row.getDouble(12);
            trap.radius = row.getDouble(13);
            trap.effect = row.getString(14).c_str();
            trap.text = row.getString(15).c_str();
        }
        database->destroyResult(result);
    }
    if (DatabaseResult* result = database->executeSynchSql("SELECT item_type, camping, max_experience FROM %s.camp_types", database->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            mCampTypes[row.getUInt(1)] = CampType{row.getInt(2), row.getDouble(3)};
        }
        database->destroyResult(result);
    }
    if (DatabaseResult* result = database->executeSynchSql("SELECT stf_name, name FROM %s.creature_names", database->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mNames[result->getResultSet()->getString(1).c_str()] = result->getResultSet()->getString(2).c_str();
        }
        database->destroyResult(result);
    }
}

//================================================================================

bool ScoutManager::isAnimal(AttackableCreature* creature)
{
    return !creature->getMachine()
        && !(creature->hasInternalAttribute("creature_humanoid") && creature->getInternalAttribute<std::string>("creature_humanoid") != "0");
}

std::string ScoutManager::nameOf(CreatureObject* creature) const
{
    const std::string key = creature->getSpeciesString().getLength() ? creature->getSpeciesString().getAnsi() : "";
    const auto name = mNames.find(key);
    return name != mNames.end() ? name->second : common::NameFromKey(key);
}

//================================================================================

const common::TrapType* ScoutManager::trapType(uint32 itemType) const
{
    const auto trap = mTraps.find(itemType);
    return trap != mTraps.end() ? &trap->second : NULL;
}

void ScoutManager::process()
{
    mHidden.process();
    mAreaTrack.process();

    // Every camp_tick seconds.
    if (++mTicks % std::max(static_cast<uint32>(mRules["camp_tick"]), 1u))
    {
        return;
    }
    for (size_t i = 0; i < mCamps.size(); )
    {
        const std::shared_ptr<CampRegion> camp = mCamps[i];
        camp->update();
        if (!camp->isGone())
        {
            ++i;
            continue;
        }
        gSpatialIndexManager->RemoveRegion(camp);
        mCamps.erase(mCamps.begin() + i);
    }
}

Scout* ScoutManager::findItem(PlayerObject* player, const std::function<bool(const Scout*)>& willDo) const
{
    Inventory* inventory = player->getInventory();
    std::vector<Object*> holders(inventory ? 1 : 0, inventory);
    for (size_t i = 0; i < holders.size(); ++i)
    {
        for (uint64 id : *holders[i]->getObjects())
        {
            TangibleObject* thing = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(id));
            Scout* item = dynamic_cast<Scout*>(thing);
            if (item && willDo(item) && CraftingSession::isCarried(player, item) && !player->getTrade()->isOffered(item))
            {
                return item;
            }
            if (thing && !thing->getObjects()->empty() && holders.size() < 100)
            {
                holders.push_back(thing);
            }
        }
    }
    return NULL;
}

ScoutManager::~ScoutManager(void)
{
}

//================================================================================
//CAMPS!
//================================================================================
namespace {
// How long a camp's sides are, in metres: its pieces and 2 on each side.
void campSize(uint32 typeId, float& width, float& height)
{
	switch(typeId)
	{
	case ItemType_Camp_basic:		width = 15.0f; height = 15.0f; break;
	case ItemType_Camp_elite:		width = 18.0f; height = 26.0f; break;
	case ItemType_Camp_improved:	width = 21.0f; height = 18.0f; break;
	case ItemType_Camp_luxury:		width = 46.0f; height = 45.0f; break;
	case ItemType_Camp_multi:		width = 32.0f; height = 34.0f; break;
	case ItemType_Camp_quality:		width = 24.0f; height = 25.0f; break;
	default:						width = 5.0f; height = 5.0f; break;
	}
}
}

CampRegion* ScoutManager::campOf(uint64 playerId) const
{
    for (const std::shared_ptr<CampRegion>& camp : mCamps)
    {
        if (camp->getOwner() == playerId && !camp->isAbandoned())
        {
            return camp.get();
        }
    }
    return NULL;
}

CampRegion* ScoutManager::campById(uint64 regionId) const
{
    for (const std::shared_ptr<CampRegion>& camp : mCamps)
    {
        if (camp->getId() == regionId)
        {
            return camp.get();
        }
    }
    return NULL;
}

bool ScoutManager::mayCamp(PlayerObject* player, uint32 typeId) const
{
    const auto type = mCampTypes.find(typeId);
    if (type != mCampTypes.end())
    {
        return player->getSkillModValue(SMod_camp) >= type->second.camping;
    }
    // without migration 206
    const StructureDeedLink* deedData = gStructureManager->getDeedData(typeId);
    return deedData && player->checkSkill(deedData->skill_Requirement);
}

void ScoutManager::healedInCamp(PlayerObject* patient, int32 points)
{
    for (const std::shared_ptr<CampRegion>& camp : mCamps)
    {
        if (points > 0 && camp->checkVisitor(patient))
        {
            camp->healed(points);
        }
    }
}

const char* ScoutManager::whyNoCamp(PlayerObject* player, uint32 typeId) const
{
    if (!gStructureManager->getDeedData(typeId))
    {
        return "sys_cant_camp";
    }
    if (player->states.checkState(CreatureState_Combat))
    {
        return "sys_not_in_combat";
    }
    if (player->getParentId())
    {
        return "error_inside";
    }
    if (!player->states.checkPosture(CreaturePosture_Upright) || player->checkIfMounted() || player->states.checkState(CreatureState_Crafting))
    {
        return "sys_cant_camp";
    }
    if (!mayCamp(player, typeId))
    {
        return "sys_nsf_skill";
    }
    if (campOf(player->getId()))
    {
        return "sys_already_camping";
    }
    const glm::vec3 here = player->mPosition;
    if (player->states.checkState(CreatureState_Swimming) || (gHeightmap && gHeightmap->isWater(here.x, here.z)))
    {
        return "error_in_water";
    }
    if (!gStructureManager->checkCityRadius(player))
    {
        return "error_muni_true";
    }
    if (gStructureManager->checkNoBuildRegion(here))
    {
        return "error_nobuild";
    }
    if (!gStructureManager->checkCampRadius(player))
    {
        return "error_camp_too_close";
    }
    if (gStructureManager->places().isLairNear(player))
    {
        return "error_lair_too_close";
    }
    float width, height;
    campSize(typeId, width, height);
    if (gStructureManager->places().isNear(here, std::max(width, height) / 2, false))
    {
        return "error_building_too_close";
    }
    return NULL;
}

bool ScoutManager::createCamp(uint32 typeId,uint64 parentId, const glm::vec3& position, const BString& customName, PlayerObject* player)
{
    if (const char* why = whyNoCamp(player, typeId))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("camp", why), player);
        return false;
    }
    //get blueprint out of the db
    StructureDeedLink*	deedData = 	gStructureManager->getDeedData(typeId);
    gMessageLib->SendSystemMessage(::common::OutOfBand("camp", "sys_deploy"), player);

	Camp* camp = new (Camp);
	camp->mPosition = position;

	// Unturned. The client places the camp's own pieces (tent, torches,
	// cot, pots: the poi's clientdata .cdf) at offsets from the camp in its
	// frame, and the camp's rows in structure_item_template are offsets in
	// the same frame (KNOWN_ISSUES #43). This was (0, 1, 0, 1), not a unit
	// quaternion, which put the client's pieces and ours apart.
	camp->mDirection = glm::quat(1.0f, 0.0f, 0.0f, 0.0f);

	camp->setParentId(parentId);
	camp->setCustomName(customName.getAnsi());
	camp->setMaxCondition(100);

	camp->setPlayerStructureFamily(PlayerStructure_Camp);
	camp->setTangibleGroup(TanGroup_Structure);

	camp->setId(gWorldManager->getRandomNpId());

	camp->setOwner(player->getId());

	camp->setModelString(deedData->structureObjectString);
	camp->setName(deedData->stf_name.getAnsi());
	camp->setNameFile(deedData->stf_file.getAnsi());

	//create it in the world
	gWorldManager->addObject(camp);	

	//now get all the respective templates chairs/fires/torches and stuff

	StructureItemList*	sIL = gStructureManager->getStructureItemList();
	StructureItemList::iterator sILIt = sIL->begin();

	CampTerminal* terminal(0);

	while(sILIt != sIL->end())
	{
		if((*sILIt)->structure_id == deedData->structure_type)
		{
			//is this our terminal???
			TangibleObject* tO;
			if((*sILIt)->tanType == TanGroup_Terminal)
			{
				tO = gNonPersistantObjectFactory->spawnTerminal((*sILIt),0,player->mPosition,"",player,deedData);
				terminal = dynamic_cast<CampTerminal*>(tO);
				terminal->setOwner(player->getId());
				terminal->setCamp(camp->getId());

			}
			else
				tO = gNonPersistantObjectFactory->spawnTangible((*sILIt),0,player->mPosition,"",player);

			if(tO)
			{
				camp->getItemList()->push_back(tO);
			}
		}
		sILIt++;
	}

	const double rating = gMedicManager ? gMedicManager->rules().placeRating(HealingSite::Camp, camp->getModelString().getAnsi()) : 0;
	std::shared_ptr<CampRegion> region = std::make_shared<CampRegion>(mRules, player, camp->getId(), terminal ? terminal->getId() : 0,
		mCampTypes.count(typeId) ? mCampTypes.at(typeId).maxExperience : 0, rating);
	region->setId(gWorldManager->getRandomNpId());
	region->mPosition = player->mPosition;
	float width, height;
	campSize(typeId, width, height);
	region->setWidth(width);
	region->setHeight(height);
	region->setParentId(0);
	if(terminal)
	{
		terminal->setCampRegion(region->getId());
		terminal->setKit(typeId);
	}

	mCamps.push_back(region);
	gSpatialIndexManager->addRegion(region);

	// Those who are there already have entered it.
	PlayerObjectSet around;
	gSpatialIndexManager->getPlayersInRange(player, &around, false);
	around.insert(player);
	for (PlayerObject* visitor : around)
	{
		gSpatialIndexManager->getGrid()->updateRegions(visitor);
	}
	return true;
}

//================================================================================
//FORAGING!
//================================================================================
void ScoutManager::successForage(PlayerObject* player)
{
    //gLogger->log(LogManager::DEBUG,"FORAGING ATTEMPT SUCCESS!", FOREGROUND_RED);
    //Chance of success = sqrt(skill)/20 + 0.15
    //Chance in down = chance/2

    //First lets calc our chance to 'win'
    //This is the magic formula!
    double chance = std::sqrt((double)player->getSkillModValue(9))/20 + 0.15;

    if(!gStructureManager->checkCityRadius(player))
        chance = chance*50;
    else
        chance = chance*100;

    if((gRandom->getRand() % 100) <= chance)
    {
        // YOU WIN!

        //There are two types of item to get. Bait (not rare) and Items (rare)

        //Determine Bait or Item

        uint32 itemType = 0;
        uint32 itemFamily = 0;

        uint itemCount = 0;

        if(gRandom->getRand() % 4 == 1) //Item
        {
            itemFamily = ItemFamily_Foods;

            //uint MaxItemCount = 0;
            ////Determine #
            //uint32 skillModValue = player->getSkillModValue(9);
            //
            //if(skillModValue < 25)
            //    MaxItemCount = 1;
            //else if(skillModValue < 50)
            //    MaxItemCount = 2;
            //else
            //    MaxItemCount = 3;

            //Determine Type

            uint32 temp = gRandom->getRand() % 13;

            switch(gWorldManager->getZoneId())
            {
            case 0://Corellia
            case 5://Naboo
            case 6://Rori
            case 7://Talus
            case 8://Tatooine
            {
                //Starter Planets (11 possible items)
                switch(temp)
                {
                case 0:
                    itemType = ItemType_Foraged_Berries;
                    break;
                case 1:
                    itemType = ItemType_Foraged_Bugs;
                    break;
                case 2:
                    itemType = ItemType_Sijjo_Sewi;
                    break;
                case 3:
                    itemType = ItemType_Flurr_Cle_Onion;
                    break;
                case 4:
                    itemType = ItemType_Schule_Nef;
                    break;
                case 5:
                    itemType = ItemType_Alever_Twethpek;
                    break;
                case 6:
                    itemType = ItemType_Jar_Foraged_Fungus;
                    break;
                case 7:
                    itemType = ItemType_Jar_Foraged_Grubs;
                    break;
                case 8:
                case 12:
                    itemType = ItemType_Ko_Do_Fruit;
                    break;
                case 9:
                case 11:
                    itemType = ItemType_Maroj_Melon;
                    break;
                case 10:
                    itemType = ItemType_Sosi_Hodor;
                    break;
                }
                break;
            }
            default:
            {
                //Adventure Planets (8 possible items)
                switch(temp)
                {
                case 5:
                case 0:
                    itemType = ItemType_Alever_Twethpek;
                    break;
                case 6:
                case 1:
                    itemType = ItemType_Jar_Foraged_Fungus;
                    break;
                case 7:
                case 2:
                    itemType = ItemType_Jar_Foraged_Grubs;
                    break;
                case 8:
                case 3:
                    itemType = ItemType_Ko_Do_Fruit;
                    break;
                case 9:
                case 4:
                    itemType = ItemType_Maroj_Melon;
                    break;
                case 10:
                    itemType = ItemType_Sosi_Hodor;
                    break;
                case 11:
                    itemType = ItemType_EsostEw_Zann;
                    break;
                case 12:
                    itemType = ItemType_Wild_Snaff;
                    break;
                }
                break;
            }
            }
        }
        else //Bait
        {
            itemFamily = ItemFamily_BugJar;
            uint MaxItemCount = 0;
            //Determine #
            uint32 skillModValue = player->getSkillModValue(9);

            if(skillModValue <= 25)
                MaxItemCount = 2;
            else if(skillModValue <= 50)
                MaxItemCount = 3;
            else if(skillModValue <= 75)
                MaxItemCount = 4;
            else
                MaxItemCount = 5;

            itemCount = gRandom->getRand() & 1; //Faster than rand % 2 but means same thing.
            if(itemCount == 0)
                itemCount = MaxItemCount - 1;//Lower
            if(itemCount == 1)
                itemCount = MaxItemCount; //Upper

            //Determine Type

            switch(gRandom->getRand() % 3)
            {
            case 0:
                itemType = ItemType_Insect_Bait;
                break;
            case 1:
                itemType = ItemType_Worm_Bait;
                break;
            case 2:
                itemType = ItemType_Grub_Bait;
                break;
            }
        }

        //gMessageLib->sendSystemMessage(player, L"", "skl_use","sys_forage_success");
        //gMessageLib->sendSystemMessage(player, L"", "skl_use","sys_forage_noroom");

        Inventory* inventory = dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

        if(!inventory)
            return;

        if(!inventory->checkCapacity(1, player, false))
            gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_noroom"), player);
        else
            gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_success"), player);

        gObjectFactory->requestNewDefaultItemWithUses(inventory, itemFamily, itemType, inventory->getId(),99, glm::vec3(),"",itemCount);
    }
    else
    {
        //YOU LOSE! GOOD DAY SIR!
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_fail"), player);
    }

    player->setForaging(false);
}






//================================================================================
//Harvesting!
//================================================================================
namespace {
// How close a scout must stand to harvest a corpse, in metres.
const float kHarvestRange = 10.0f;

// "Wild Meat" -> "meat_wild_tatooine": the planet's resource type of a
// creature's meat, hide or bone (resource_template.type_swg).
std::string resourceTypeKey(const std::string& kind, const std::string& value, const std::string& planet)
{
    std::string word = value.substr(0, value.find(' '));
    std::transform(word.begin(), word.end(), word.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    if (word == "domestic." || word == "domestic")
    {
        word = "domesticated";
    }
    return kind + "_" + word + "_" + planet;
}

// The planet's current spawn of a resource type, if any.
Resource* currentResource(const std::string& typeKey)
{
    ResourceIdMap* resources = gResourceManager->getResourceIdMap();
    for (ResourceIdMap::iterator it = resources->begin(); it != resources->end(); ++it)
    {
        Resource* resource = it->second;
        if (resource && resource->getCurrent() && resource->getType()
                && typeKey == resource->getType()->getDescriptor().getAnsi())
        {
            return resource;
        }
    }
    return NULL;
}

// Whether the amount fits in containers of this resource already in the
// inventory; if not, a new container needs a free inventory slot.
bool fitsInExistingContainers(PlayerObject* player, Resource* resource, uint32 amount)
{
    ObjectIDList* objects = player->getInventory()->getObjects();
    uint32 room = 0;
    for (ObjectIDList::iterator it = objects->begin(); it != objects->end(); ++it)
    {
        ResourceContainer* container = dynamic_cast<ResourceContainer*>(gWorldManager->getObjectById(*it));
        if (container && container->getResourceId() == resource->getId() && container->getAmount() < container->getMaxAmount())
        {
            room += container->getMaxAmount() - container->getAmount();
        }
    }
    return room >= amount;
}

// Puts an amount of a resource in the player's inventory: tops up a
// container of the same resource, then starts new ones.
void addToInventory(PlayerObject* player, Resource* resource, uint32 amount)
{
    Inventory* inventory = player->getInventory();
    ObjectIDList* objects = inventory->getObjects();
    for (ObjectIDList::iterator it = objects->begin(); it != objects->end() && amount > 0; ++it)
    {
        ResourceContainer* container = dynamic_cast<ResourceContainer*>(gWorldManager->getObjectById(*it));
        if (!container || container->getResourceId() != resource->getId() || container->getAmount() >= container->getMaxAmount())
        {
            continue;
        }
        uint32 add = std::min(amount, container->getMaxAmount() - container->getAmount());
        container->setAmount(container->getAmount() + add);
        amount -= add;
        gMessageLib->sendResourceContainerUpdateAmount(container, player);
        std::stringstream query;
        query << "UPDATE " << gWorldManager->getDatabase()->galaxy() << ".resource_containers SET amount="
              << container->getAmount() << " WHERE id=" << container->getId();
        gWorldManager->getDatabase()->executeAsyncSql(query);
    }
    if (amount > 0)
    {
        gObjectFactory->requestNewResourceContainer(inventory, resource->getId(), inventory->getId(), 99, amount);
    }
}
}

// A scout harvests a corpse's meat, hide or bone (or whichever it has, for
// "harvest corpse"): the creature table's quantity (creature_meat_qty...)
// plus the creature_harvesting skill mod (rules.harvest), as the planet's
// current spawn of that resource type. Once per corpse.
void ScoutManager::handleHarvestCorpse(PlayerObject* player, CreatureObject* target, HarvestSelection harvest)
{
    AttackableCreature* creature = dynamic_cast<AttackableCreature*>(target);
    if (!player || !creature || player->isDead() || player->isIncapacitated())
    {
        return;
    }
    if (!creature->isDead() || !player->checkSkill(31) || !creature->allowedToLoot(player->getId(), player->getGroupId()))
    {
        return;
    }
    if (glm::distance(player->mPosition, creature->mPosition) > kHarvestRange)
    {
        gMessageLib->SendSystemMessage(L"You are too far away to harvest that corpse.", player);
        return;
    }
    if (creature->isHarvested())
    {
        gMessageLib->SendSystemMessage(L"That corpse has already been harvested.", player);
        return;
    }

    struct Part { HarvestSelection selection; const char* kind; const char* attribute; const char* quantity; };
    const Part parts[] = {
        { HARVEST_MEAT, "meat", "res_meat", "creature_meat_qty" },
        { HARVEST_HIDE, "hide", "res_hide", "creature_hide_qty" },
        { HARVEST_BONE, "bone", "res_bone", "creature_bone_qty" },
    };
    std::vector<const Part*> available;
    for (const Part& part : parts)
    {
        if ((harvest == HARVEST_ANY || harvest == part.selection) && creature->hasAttribute(part.attribute)
                && creature->hasInternalAttribute(part.quantity) && creature->getInternalAttribute<int32>(part.quantity) > 0)
        {
            available.push_back(&part);
        }
    }
    if (available.empty())
    {
        gMessageLib->SendSystemMessage(L"There is nothing of that kind to harvest from this corpse.", player);
        return;
    }
    const Part* part = available[gRandom->getRand() % available.size()];

    std::string typeKey = resourceTypeKey(part->kind, creature->getAttribute<std::string>(part->attribute),
                                          gWorldManager->getPlanetNameThis());
    Resource* resource = currentResource(typeKey);
    if (!resource)
    {
        LOG(WARNING) << "Harvest: no current spawn of " << typeKey;
        gMessageLib->SendSystemMessage(L"There is nothing of that kind to harvest from this corpse.", player);
        return;
    }

    int32 quantity = creature->getInternalAttribute<int32>(part->quantity);
    int32 skill = player->getSkillModValue(SMod_creature_harvesting);
    int amount = quantity, xp = quantity;
    if (gCombatManager)
    {
        gCombatManager->rules().harvest(quantity, skill, amount, xp);
    }
    if (amount <= 0)
    {
        gMessageLib->SendSystemMessage(L"There is nothing of that kind to harvest from this corpse.", player);
        return;
    }

    // No room for a new container: nothing is harvested (checkCapacity tells
    // the player the inventory is full).
    if (!fitsInExistingContainers(player, resource, static_cast<uint32>(amount))
            && !player->getInventory()->checkCapacity(1, player))
    {
        return;
    }

    creature->setHarvested();
    addToInventory(player, resource, static_cast<uint32>(amount));
    if (xp > 0)
    {
        gSkillManager->addExperience(XpType_scout, xp, player);
    }
    std::string name = resource->getName().getAnsi();
    gMessageLib->SendSystemMessage(L"You harvest " + std::to_wstring(amount) + L" units of "
        + std::wstring(name.begin(), name.end()) + L".", player);
    LOG(INFO) << "Harvest by " << player->getId() << " from " << creature->getId() << ": " << amount
              << " " << typeKey << " (" << resource->getName().getAnsi() << "), " << xp << " scout XP";
}

uint32 ScoutManager::getHarvestSkillFactor(CreatureObject* object)
{
    return 0;
}


uint32 ScoutManager::getCreatureFactor(CreatureObject* object)
{
    if(!object)
        return 0;

    uint16 CL = object->getCL();

    if(CL < 9)
    {
        //Equation Adjustments
        switch(CL)
        {
        case 1:
            return 7;
        case 2:
            return 16;
        case 3:
            return 23;
        case 4:
            return 27;
        case 5:
            return 34;
        case 6:
            return 42;
        case 7:
            return 50;
        case 8:
            return 59;
        default:
        {   //Actual Equation:
            // Creature Factor = 0.1322(Challenge Level)^2 + 9.6078(Challenge Level) - 28.103
            double temp = (0.1322*(CL*CL)) + 9.6078*CL - 28.103;

            if(temp > 2000)
                return 2000;
            else
                return (uint32)temp;
        }
        }
    }
    return 0;
}

