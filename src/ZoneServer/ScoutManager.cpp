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
#include "PlayerCityManager.h"
#include "nonPersistantObjectFactory.h"
#include "ObjectFactory.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "DroidManager.h"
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
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/rand.h"

ScoutManager*	ScoutManager::mSingleton = NULL;


ScoutManager::ScoutManager() : mHidden(mRules), mAreaTrack(mRules), mWildGoods(mRules)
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
            mCampTypes[row.getUInt(1)] = CampType{row.getInt(2), static_cast<double>(row.getDouble(3))};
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
    mWildGoods.process();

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
    // nor in a player city (publish 6)
    if (!gStructureManager->checkCityRadius(player) || gPlayerCities->cityAt(here))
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
	gScriptEngine->raiseEvent(ScriptEvent("camp_placed", player->getId(), camp->getId()).set("kit", static_cast<double>(typeId)));
	return true;
}

//================================================================================
//FORAGING!
//================================================================================
namespace {
// What there is to find besides bait: more kinds on the five planets where players begin.
const uint32 kStarterFinds[] = {
    ItemType_Foraged_Berries, ItemType_Foraged_Bugs, ItemType_Sijjo_Sewi, ItemType_Flurr_Cle_Onion, ItemType_Schule_Nef,
    ItemType_Alever_Twethpek, ItemType_Jar_Foraged_Fungus, ItemType_Jar_Foraged_Grubs, ItemType_Ko_Do_Fruit, ItemType_Maroj_Melon,
    ItemType_Sosi_Hodor, ItemType_Maroj_Melon, ItemType_Ko_Do_Fruit
};
const uint32 kAdventureFinds[] = {
    ItemType_Alever_Twethpek, ItemType_Jar_Foraged_Fungus, ItemType_Jar_Foraged_Grubs, ItemType_Ko_Do_Fruit, ItemType_Maroj_Melon,
    ItemType_Alever_Twethpek, ItemType_Jar_Foraged_Fungus, ItemType_Jar_Foraged_Grubs, ItemType_Ko_Do_Fruit, ItemType_Maroj_Melon,
    ItemType_Sosi_Hodor, ItemType_EsostEw_Zann, ItemType_Wild_Snaff
};
const uint32 kBaits[] = { ItemType_Insect_Bait, ItemType_Worm_Bait, ItemType_Grub_Bait };
}

bool ScoutManager::forage(PlayerObject* player)
{
    const int32 skill = player->getSkillModValue(SMod_foraging);
    const bool builtUp = !gStructureManager->checkCityRadius(player) || gStructureManager->places().isNear(player->mPosition, 5.0f, false);
    Inventory* inventory = player->getInventory();
    if (!inventory || gRandom->getRand() % 10000 >= common::ForageChance(skill, builtUp) * 100)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", "sys_forage_fail"), player);
        return false;
    }

    const uint32 zone = gWorldManager->getZoneId();
    const bool starter = zone == 0 || (zone >= 5 && zone <= 8);		// Corellia, Naboo, Rori, Talus, Tatooine
    const int things = common::ForagedThings(mRules, skill, !starter, (gRandom->getRand() % 10000) / 100.0);
    int found = 0;
    for (; found < things && inventory->checkCapacity(found + 1, player, false); ++found)
    {
        if (gRandom->getRand() % 4 == 1)
        {
            const uint32 type = starter ? kStarterFinds[gRandom->getRand() % 13] : kAdventureFinds[gRandom->getRand() % 13];
            gObjectFactory->requestNewDefaultItemWithUses(inventory, ItemFamily_Foods, type, inventory->getId(), 99, glm::vec3(), "", 0);
            continue;
        }
        // "1-2 with Scout w/Survival I, 4-5 with Master Ranger"
        const int32 most = skill <= 25 ? 2 : skill <= 50 ? 3 : skill <= 75 ? 4 : 5;
        gObjectFactory->requestNewDefaultItemWithUses(inventory, ItemFamily_BugJar, kBaits[gRandom->getRand() % 3], inventory->getId(), 99,
                                                      glm::vec3(), "", most - (gRandom->getRand() & 1));
    }
    gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", found < things ? "sys_forage_noroom" : "sys_forage_success"), player);
    LOG(INFO) << "Forage by " << player->getId() << ": " << found << " of " << things << (builtUp ? ", built up" : "");
    return true;
}

//================================================================================
//Harvesting!
//================================================================================
namespace {
// How close a scout must stand to harvest a corpse, in metres.
const float kHarvestRange = 10.0f;
// skills.skill_id
const uint32 kNoviceRanger = 319;
const uint32 kMasterRanger = 320;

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

bool ScoutManager::giveFlora(PlayerObject* player)
{
    static const char* const kPlants[] = { "wheat_", "corn_", "oats_", "rice_", "vegetable_", "fruit_" };
    std::vector<Resource*> plants;
    for (const auto& entry : *gResourceManager->getResourceIdMap())
    {
        Resource* resource = entry.second;
        const std::string type = resource && resource->getCurrent() && resource->getType() ? resource->getType()->getDescriptor().getAnsi() : "";
        if (std::any_of(std::begin(kPlants), std::end(kPlants), [&type] (const char* plant) { return type.compare(0, strlen(plant), plant) == 0; }))
        {
            plants.push_back(resource);
        }
    }
    if (plants.empty())
    {
        return false;
    }
    Resource* resource = plants[gRandom->getRand() % plants.size()];
    if (!fitsInExistingContainers(player, resource, 1) && !player->getInventory()->checkCapacity(1, player))
    {
        return false;
    }
    addToInventory(player, resource, 1);
    return true;
}

namespace {
// The bonus of a group in percent, and the text that goes with it: more with a ranger in it, most
// with a master. Himself he doesn't count, nor who is too far away.
double groupHarvestBonus(PlayerObject* player, const common::ScoutSettings& rules, const char*& text)
{
    double bonus = 0;
    for (PlayerObject* member : gGroupManager->getZoneMembers(player->getGroupId()))
    {
        if (member == player || glm::distance(member->getWorldPosition(), player->getWorldPosition()) > rules["harvest_group_range"])
        {
            continue;
        }
        const bool master = member->checkSkill(kMasterRanger);
        const bool ranger = master || member->checkSkill(kNoviceRanger);
        const double his = rules[master ? "harvest_master_ranger" : ranger ? "harvest_ranger" : "harvest_group"];
        if (his > bonus)
        {
            bonus = his;
            text = master ? "group_harvest_bonus_masterranger" : ranger ? "group_harvest_bonus_ranger" : "group_harvest_bonus";
        }
    }
    return bonus;
}
}

bool ScoutManager::give(PlayerObject* player, const std::string& typeKey, int amount)
{
    Resource* resource = currentResource(typeKey);
    if (!resource)
    {
        LOG(WARNING) << "No current spawn of " << typeKey;
        return false;
    }
    if (!fitsInExistingContainers(player, resource, static_cast<uint32>(amount)) && !player->getInventory()->checkCapacity(1, player))
    {
        return false;
    }
    addToInventory(player, resource, static_cast<uint32>(amount));
    LOG(INFO) << player->getId() << " gathers " << amount << " " << typeKey << " (" << resource->getName().getAnsi() << ")";
    return true;
}

bool ScoutManager::isHarvestedFor(const AttackableCreature* creature, uint64 playerId) const
{
    // 0: it died of a sample
    return creature->isHarvestedBy(playerId) || creature->isHarvestedBy(0) || (mRules["harvest_best"] <= 0 && creature->isHarvested());
}

// A scout harvests a corpse's meat, hide or bone (or whichever it has, for "harvest corpse") as the
// planet's current spawn of that resource type (docs/SCOUT.md). Each scout of the group once.
void ScoutManager::handleHarvestCorpse(PlayerObject* player, CreatureObject* target, HarvestSelection harvest, DroidObject* droid, double droidBonus)
{
    AttackableCreature* creature = dynamic_cast<AttackableCreature*>(target);
    if (!player || !creature || player->isDead() || player->isIncapacitated() || !creature->isDead() || !player->checkSkill(31))
    {
        return;
    }
    const auto refuse = [player] (const char* file, const char* text) {
        gMessageLib->SendSystemMessage(::common::OutOfBand(file, text), player);
    };
    if (!creature->allowedToLoot(player->getId(), player->getGroupId()))
    {
        refuse("error_message", "no_corpse_permission");
        return;
    }
    if (glm::distance((droid ? static_cast<Object*>(droid) : player)->getWorldPosition(), creature->getWorldPosition()) > kHarvestRange)
    {
        refuse("error_message", "target_out_of_range");
        return;
    }

    struct Part { HarvestSelection selection; const char* kind; const char* attribute; const char* quantity; };
    const Part parts[] = {
        { HARVEST_MEAT, "meat", "res_meat", "creature_meat_qty" },
        { HARVEST_HIDE, "hide", "res_hide", "creature_hide_qty" },
        { HARVEST_BONE, "bone", "res_bone", "creature_bone_qty" },
    };
    std::vector<const Part*> available;
    bool hasAny = false;
    for (const Part& part : parts)
    {
        if (creature->hasAttribute(part.attribute) && creature->hasInternalAttribute(part.quantity)
                && creature->getInternalAttribute<int32>(part.quantity) > 0)
        {
            hasAny = true;
            if (harvest == HARVEST_ANY || harvest == part.selection)
            {
                available.push_back(&part);
            }
        }
    }
    if (isHarvestedFor(creature, player->getId()) || available.empty())
    {
        const bool other = hasAny && !isHarvestedFor(creature, player->getId());
        if (droid)
        {
            refuse("pet/droid_modules", other ? "target_type_not_found" : isHarvestedFor(creature, player->getId()) ? "already_harvested" : "no_resources_to_harvest");
            return;
        }
        refuse(other ? "error_message" : "skl_use", other ? "no_resource" : "nothing_to_harvest");
        return;
    }
    // Without a kind: what he took the last time, else any ("Harvest Corpse", swganh wiki).
    HarvestSelection& last = mLastHarvest[player->getId()];
    const auto same = std::find_if(available.begin(), available.end(), [last] (const Part* p) { return p->selection == last; });
    const Part* part = same != available.end() ? *same : available[gRandom->getRand() % available.size()];

    std::string typeKey = resourceTypeKey(part->kind, creature->getAttribute<std::string>(part->attribute),
                                          gWorldManager->getPlanetNameThis());
    Resource* resource = currentResource(typeKey);
    if (!resource)
    {
        LOG(WARNING) << "Harvest: no current spawn of " << typeKey;
        refuse("skl_use", "nothing_to_harvest");
        return;
    }

    // "Baby creatures now yield 1/4th the resources and xp of an adult when harvested" (notes of publish 1).
    const PetKind* grown = creature->mIsBaby ? gPetManager->kind(creature->getTemplateId()) : NULL;
    const int level = grown ? grown->level : creature->getCL();
    const double yields = grown ? gPetManager->rules()["baby_yield"] : 1.0;
    const int32 quantity = creature->getInternalAttribute<int32>(part->quantity);
    const int32 skill = player->getSkillModValue(SMod_creature_harvesting);
    int amount = quantity, xp = quantity;
    const char* bonusText = NULL;
    common::HarvestYield yield;
    if (mRules["harvest_best"] > 0)
    {
        const glm::vec3 where = creature->getWorldPosition();
        const CurrentResource* spread = resource->getCurrent() ? static_cast<CurrentResource*>(resource) : NULL;
        common::HarvestPlace place;
        place.quantity = quantity;
        place.level = level;
        place.skill = skill;
        place.richness = spread ? spread->getRichness(where.x, where.z) : 0.5;
        // "Droids do not gain the group harvest bonus that other players get" (Publish 13.1)
        place.groupBonus = droid ? 0 : groupHarvestBonus(player, mRules, bonusText);
        place.indoors = creature->getParentId() != 0;
        yield = common::HarvestOf(mRules, place);
        amount = yield.amount;
        xp = common::CreatureExperience(mRules, level);
    }
    else if (gCombatManager)
    {
        // without migration 207
        gCombatManager->rules().harvest(quantity, skill, amount, xp);
    }
    if (amount <= 0)
    {
        refuse("skl_use", "nothing_to_harvest");
        return;
    }

    amount = std::max(1, static_cast<int>(amount * yields * (1.0 + droidBonus) + 0.5));
    xp = static_cast<int>(xp * yields + 0.5);
    const std::string name = resource->getType() ? resource->getType()->getName().getAnsi() : resource->getName().getAnsi();
    const bool stored = droid && gDroidManager->storeResource(droid, resource, static_cast<uint32>(amount));

    // No room for a new container: nothing is harvested (checkCapacity tells
    // the player the inventory is full).
    if (!stored && !fitsInExistingContainers(player, resource, static_cast<uint32>(amount))
            && !player->getInventory()->checkCapacity(1, player))
    {
        return;
    }

    last = part->selection;
    creature->setHarvestedBy(player->getId());
    if (!stored)
    {
        addToInventory(player, resource, static_cast<uint32>(amount));
    }
    static const char* const kTexts[] = {"creature_quality_scrawny", "creature_quality_medium", "creature_quality_fat"};
    gMessageLib->SendSystemMessage(droid ? ::common::OutOfBand("pet/droid_modules", "droid_harvest", std::wstring(name.begin(), name.end()), L"", L"", amount)
        : ::common::OutOfBand("skl_use", kTexts[static_cast<int>(yield.quality)], std::wstring(name.begin(), name.end()), L"", L"", amount), player);
    if (bonusText)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("skl_use", bonusText), player);
    }
    if (xp > 0)
    {
        gSkillManager->addExperience(XpType_scout, xp, player);
    }
    if (!droid)
    {
        gScriptEngine->raiseEvent(ScriptEvent("resource_harvested", player->getId(), creature->getId()).set("kind", std::string(part->kind)).set("amount", static_cast<double>(amount)));
    }
    LOG(INFO) << "Harvest by " << player->getId() << " from " << creature->getId() << " (level " << creature->getCL() << "): " << amount
              << " " << typeKey << " (" << resource->getName().getAnsi() << "), table " << quantity << ", skill " << skill << ", quality "
              << static_cast<int>(yield.quality) << ", " << xp << " scout XP";
}
