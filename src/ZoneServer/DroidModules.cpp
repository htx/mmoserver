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

#include "DroidManager.h"

#include "CombatManager.h"
#include "ContainerManager.h"
#include "CraftingSession.h"
#include "Datapad.h"
#include "GroupManager.h"
#include "Inventory.h"
#include "ManufacturingSchematic.h"
#include "Medicine.h"
#include "NpcManager.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "Resource.h"
#include "ResourceContainer.h"
#include "Scout.h"
#include "ScoutManager.h"
#include "SpatialIndexManager.h"
#include "TangibleFactory.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WaypointObject.h"
#include "WorldManager.h"

#include "Common/ScoutRules.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "ObjectControllerOpcodes.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <iterator>

namespace {
const char* const kModules = "pet/droid_modules";
const char* const kBattery = "object/tangible/droid_battery/shared_battery.iff";
const char* const kStimpackA = "stimpack_sm_s1_a";

const uint32 kNoviceScout = 31, kPharmacology4 = 68, kAdvertising4 = 495, kNoviceSmuggler = 509, kNoviceBountyHunter = 528;

// "Droid Crafting Station Module Usage", "Droid Medical Module Usage" (swganh wiki)
const float kStationReach = 15.0f;
const float kMedicalReach = 15.0f;
const float kBatteryReach = 7.0f;		// "Get within 7 meters of the droid"
const float kStorageReach = 8.0f;		// as the client offers it
const float kAutoRepairReach = 32.0f;
const uint64 kAutoRepairEvery = 10000;
const float kStimpackReach = 30.0f;
const float kTrapReach = 64.0f;
const uint64 kTrapEvery = 5000;
const float kHarvestReach = 64.0f;
// "Detonation Module Usage" there
const float kBombMenuReach = 16.0f;
const float kBombReach = 90.0f;
const float kBlast = 17.0f;
const uint64 kBombWarmsUp = 10000;
const float kBombOnPlayers = 0.25f;
// "Merchant Module Usage" there
const float kBarkReach = 20.0f;
const uint64 kBarksEvery = 60000;

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(const PlayerObject* player, const char* key, int number = 0, const char* file = kModules)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

float apart(const Object* a, const Object* b)
{
    return glm::distance(a->getWorldPosition(), b->getWorldPosition());
}

PlayerObject* playerOf(uint64 id)
{
    return dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
}

bool sameGroup(PlayerObject* a, PlayerObject* b)
{
    return a && b && (a == b || (a->getGroupId() && a->getGroupId() == b->getGroupId()));
}

bool isModel(Item* item, const char* part)
{
    return item && strstr(item->getModelString().getAnsi(), part) != NULL;
}

int32 usesOf(Item* item, const char* line)
{
    return item->hasAttribute(line) ? std::max(0, static_cast<int32>(atof(item->getAttribute<std::string>(line).c_str()))) : 0;
}

std::string packs(const DroidData& data)
{
    std::string text;
    for (const auto& pack : data.stimpacks)
    {
        text += (text.empty() ? "" : ";") + std::to_string(pack.first) + ":" + std::to_string(pack.second);
    }
    return text;
}
}

//=============================================================================
//
// Power: batteries and power droids.

void DroidManager::_recharge(PlayerObject* player, DroidObject* droid)
{
    DroidDevice* device = deviceOf(droid);
    if (player->states.checkState(CreatureState_Combat) || droid->isFighting() || droid->states.checkState(CreatureState_Combat))
    {
        say(player, "sys_cant_buff", 0, "pet/pet_menu");
        return;
    }
    if (apart(player, droid) > kBatteryReach)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return;
    }
    Item* battery = NULL;
    for (uint64 id : *player->getInventory()->getObjects())
    {
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        if (isModel(item, kBattery) && !player->getTrade()->isOffered(item))
        {
            battery = item;
            break;
        }
    }
    if (!battery)
    {
        say(player, "nobattery", 0, "npc_reaction/flytext");
        return;
    }
    // One without a number of charges has a single one.
    const int32 left = usesOf(battery, "charge") - 1;
    if (left > 0)
    {
        battery->setAttributeIncDB("charge", std::to_string(left));
    }
    else
    {
        gContainerManager->deleteObject(battery, player->getInventory());
    }
    device->data().power = 100.0;
    droid->lowPowerAt = 0;
    // "Recharging your droid will heal all accumulated mind wound damage" ("Droid Power Usage", swganh wiki), and the mind
    // itself ("Droid Healing").
    Ham* ham = droid->getHam();
    if (const int32 wounds = ham->getPropertyValue(HamBar_Mind, HamProperty_Wounds))
    {
        ham->updatePropertyValue(HamBar_Mind, HamProperty_Wounds, -wounds);
    }
    ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, ham->getPropertyValue(HamBar_Mind, HamProperty_MaxHitpoints));
    gMessageLib->sendFlyText(droid, "npc_reaction/flytext", "recharged", 0, 204, 0, 0);
    LOG(INFO) << "Droid " << device->getId() << " is recharged by " << player->getId() << ", " << std::max(left, 0) << " charges left";
    _save(device);
}

void DroidManager::_rechargeOther(DroidObject* droid)
{
    DroidObject* other = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(droid->errandFor));
    DroidDevice* device = deviceOf(droid);
    DroidDevice* others = deviceOf(other);
    if (!others || !device->type().recharges || !_usePower(device, common::kDroidChargeCosts))
    {
        return;
    }
    others->data().power = 100.0;
    other->lowPowerAt = 0;
    Ham* ham = other->getHam();
    if (const int32 wounds = ham->getPropertyValue(HamBar_Mind, HamProperty_Wounds))
    {
        ham->updatePropertyValue(HamBar_Mind, HamProperty_Wounds, -wounds);
    }
    if (!other->isIncapacitated())
    {
        ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, ham->getPropertyValue(HamBar_Mind, HamProperty_MaxHitpoints));
    }
    gMessageLib->sendFlyText(other, "npc_reaction/flytext", "recharged", 0, 204, 0, 0);
    _save(others);
    _save(device);
}

//=============================================================================
//
// Item storage and memory.

void DroidManager::_openThings(PlayerObject* player, DroidObject* droid, uint64 id)
{
    TangibleObject* container = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(id));
    if (!container || holderOf(container) != droid)
    {
        // it is still being loaded
        _askThings(deviceOf(droid));
        return;
    }
    if (apart(player, droid) > kStorageReach)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return;
    }
    if (!container->checkRegisteredWatchers(player))
    {
        gMessageLib->sendCreateTano(container, player);
        gContainerManager->registerPlayerToContainer(container, player);
    }
    gMessageLib->sendOpenedContainer(id, player);
}

// Its lines are those of what it makes, which lies in it.
void DroidManager::_askItem(ManufacturingSchematic* schematic, DispatchClient* client)
{
    schematic->setPrivateOwner(0);		// the tool it was made with: nobody would be shown it
    const uint64 id = schematic->getId();
    const uint32 account = client ? client->getAccountId() : 0;
    mDatabase->executePreparedAsync(std::string("SELECT id FROM ") + mDatabase->galaxy() + ".items WHERE parent_id = ? LIMIT 1", {std::to_string(id)},
        [this, account] (DatabaseResult* result)
    {
        PlayerObject* player = gWorldManager->getPlayerByAccId(account);
        if (player && player->getClient() && result && result->getResultSet() && result->getResultSet()->next())
        {
            gTangibleFactory->requestObject(this, result->getResultSet()->getUInt64(1), TanGroup_Item, 0, player->getClient());
        }
    });
}

// "You can only place Manufacturing Schematics, Data Disk items [...] and Droid Command Programs in the Data Module" ("Droid
// Data Module Usage", swganh wiki). The programs came with the space expansion, the disks belong to a dungeon.
bool DroidManager::moveSchematic(PlayerObject* player, uint64 schematicId, uint64 containerId)
{
    Datapad* datapad = player->getDataPad();
    if (!datapad)
    {
        return false;
    }
    const auto refuse = [player] (const char* text) {
        gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", text), player);
        return true;
    };

    // out of it
    if (ManufacturingSchematic* schematic = dynamic_cast<ManufacturingSchematic*>(gWorldManager->getObjectById(schematicId)))
    {
        Object* memory = gWorldManager->getObjectById(schematic->getParentId());
        DroidObject* droid = holderOf(memory);
        if (!droid)
        {
            return false;
        }
        if (!_masters(player, droid) || player->isDead() || player->isIncapacitated() || apart(player, droid) > kStorageReach || containerId != datapad->getId())
        {
            return refuse("container08");
        }
        if (!datapad->getCapacity())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("ui_craft", "err_datapad_full_prose"), player);
            return true;
        }
        gContainerManager->removeObject(schematic, memory);
        gWorldManager->destroyObject(schematic);
        gObjectFactory->requestTanoNewParent(datapad, schematicId, datapad->getId(), TanGroup_ManufacturingSchematic);
        LOG(INFO) << "Schematic " << schematicId << " goes from droid " << droid->device() << " to " << player->getId();
        return true;
    }

    // into it
    if (!datapad->getManufacturingSchematicById(schematicId))
    {
        return false;
    }
    DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(containerId));
    if (DroidDevice* device = deviceOf(droid))
    {
        containerId = device->memory;
    }
    TangibleObject* memory = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(containerId));
    droid = holderOf(memory);
    if (!droid || deviceOf(droid)->memory != containerId)
    {
        return droid ? refuse("container28") : false;
    }
    if (!_masters(player, droid) || player->isDead() || player->isIncapacitated() || apart(player, droid) > kStorageReach)
    {
        return refuse("container08");
    }
    if (memory->getObjects()->size() >= memory->getCapacity())
    {
        return refuse("container03");
    }
    datapad->removeManufacturingSchematic(schematicId);
    gMessageLib->sendDestroyObject(schematicId, player);
    LOG(INFO) << "Schematic " << schematicId << " goes into droid " << droid->device();
    const uint64 playerId = player->getId();
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".items SET parent_id = ? WHERE id = ?", {std::to_string(containerId), std::to_string(schematicId)},
        [this, playerId, containerId, schematicId] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        if (result && player && player->getClient() && gWorldManager->getObjectById(containerId))
        {
            gTangibleFactory->requestObject(this, schematicId, TanGroup_Item, 0, player->getClient());
        }
    });
    return true;
}

// Into the client's droid itself: a trap, a stimpack, else its storage. "Droids allow a person to drag an item on top of
// their pet droid to store an item in it" ("Initializing Droids", swganh wiki).
uint64 DroidManager::dropOn(PlayerObject* player, DroidObject* droid, Object* thing)
{
    DroidDevice* device = deviceOf(droid);
    if (!device || !_masters(player, droid))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), player);
        return 0;
    }
    if (Scout* trap = dynamic_cast<Scout*>(thing); trap && device->data().part("trap_bonus") && gScoutManager->trapType(trap->getItemType()))
    {
        _loadTrap(player, droid, trap);
        return 0;
    }
    Medicine* pack = dynamic_cast<Medicine*>(thing);
    if (pack && device->data().part("stimpack_capacity") && isModel(pack, kStimpackA) && player->checkSkill(kPharmacology4))
    {
        _loadStimpack(player, droid, pack);
        return 0;
    }
    if (!device->storage || !gWorldManager->getObjectById(device->storage))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), player);
        return 0;
    }
    return device->storage;
}

bool DroidManager::storeResource(DroidObject* droid, Resource* resource, uint32 amount)
{
    DroidDevice* device = deviceOf(droid);
    TangibleObject* storage = device && device->storage ? dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(device->storage)) : NULL;
    if (!storage)
    {
        return false;
    }
    PlayerObject* master = playerOf(droid->owner());
    for (uint64 id : *storage->getObjects())
    {
        ResourceContainer* container = dynamic_cast<ResourceContainer*>(gWorldManager->getObjectById(id));
        if (container && container->getResourceId() == resource->getId() && container->getAmount() + amount <= container->getMaxAmount())
        {
            container->setAmount(container->getAmount() + amount);
            if (master && storage->checkRegisteredWatchers(master))
            {
                gMessageLib->sendResourceContainerUpdateAmount(container, master);
            }
            mDatabase->executeSqlAsync(0, 0, "UPDATE %s.resource_containers SET amount=%u WHERE id=%" PRIu64, mDatabase->galaxy(), container->getAmount(), id);
            return true;
        }
    }
    if (!storage->checkCapacity(1))
    {
        return false;
    }
    gObjectFactory->requestNewResourceContainer(this, resource->getId(), storage->getId(), 99, amount);
    return true;
}

//=============================================================================
//
// Places to work at.

DroidObject* DroidManager::stationFor(PlayerObject* player, uint32 toolType) const
{
    const char* part = NULL;
    switch (toolType)
    {
    case ItemType_ClothingTool:		part = "crafting_station_clothing";		break;
    case ItemType_WeaponTool:		part = "crafting_station_weapon";		break;
    case ItemType_FoodTool:			part = "crafting_station_food";			break;
    case ItemType_StructureTool:	part = "crafting_station_structure";	break;
    case ItemType_SpaceTool:		part = "crafting_station_space";		break;
    default:						return NULL;
    }
    // "The only modules that will work when your droid has no power are the Crafting Station module, data modules and item storage".
    DroidObject* droid = calledBy(player->getId());
    DroidDevice* device = deviceOf(droid);
    return device && !droid->isIncapacitated() && device->data().part(part) && apart(player, droid) <= kStationReach ? droid : NULL;
}

double DroidManager::medicalPlace(PlayerObject* player) const
{
    DroidObject* droid = calledBy(player->getId());
    DroidDevice* device = deviceOf(droid);
    return device && !droid->isIncapacitated() && device->data().power > 0.0 && apart(player, droid) <= kMedicalReach ? common::DroidMedical(device->data().rating("medpower")) : 0.0;
}

//=============================================================================
//
// Repairing.

// "every 10 seconds, to all droids within a 32 meter area", of those he is grouped with, and itself.
void DroidManager::_autoRepair(DroidObject* droid, uint64 time)
{
    DroidDevice* device = deviceOf(droid);
    const int points = device->data().part("auto_repair_power");
    if (!points || !device->data().has(DroidSwitch_AutoRepair) || time < droid->repairsAt)
    {
        return;
    }
    droid->repairsAt = time + kAutoRepairEvery;
    PlayerObject* master = playerOf(droid->owner());
    for (const auto& entry : mCalled)
    {
        DroidObject* other = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(entry.second));
        if (!other || other->isIncapacitated() || (other != droid && !sameGroup(master, playerOf(entry.first))) || apart(droid, other) > kAutoRepairReach)
        {
            continue;
        }
        bool healed = false;
        for (uint8 bar : kMainPoolBars)
        {
            healed = other->getHam()->updatePropertyValue(bar, HamProperty_CurrentHitpoints, points) > 0 || healed;
        }
        if (healed)
        {
            gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/healing_healdamage.cef", "", other);
        }
    }
}

// "the repair module will instantly heal all health and action wound damage on the target droid"
void DroidManager::_repairOther(DroidObject* droid)
{
    DroidObject* other = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(droid->errandFor));
    DroidDevice* device = deviceOf(droid);
    DroidDevice* others = deviceOf(other);
    if (!others || !device->data().part("is_repair_droid") || !_usePower(device, common::kDroidUseCosts))
    {
        return;
    }
    for (uint8 bar : {HamBar_Health, HamBar_Action})
    {
        if (const int32 wounds = other->getHam()->getPropertyValue(bar, HamProperty_Wounds))
        {
            other->getHam()->updatePropertyValue(bar, HamProperty_Wounds, -wounds);
        }
    }
    gMessageLib->sendFlyText(other, "npc_reaction/flytext", "repaired", 0, 204, 0, 0);
    _save(others);
}

//=============================================================================
//
// Harvesting.

void DroidManager::killed(AttackableCreature* creature)
{
    for (const auto& entry : mCalled)
    {
        PlayerObject* master = playerOf(entry.first);
        DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(entry.second));
        DroidDevice* device = deviceOf(droid);
        if (master && device && device->data().has(DroidSwitch_AutoHarvest) && device->data().part("harvest_power") && master->checkSkill(kNoviceScout)
            && creature->allowedToLoot(master->getId(), master->getGroupId()) && !droid->isIncapacitated() && apart(droid, creature) <= kHarvestReach && gScoutManager->isAnimal(creature))
        {
            droid->corpses.push_back(creature->getId());
        }
    }
}

void DroidManager::_harvest(DroidObject* droid)
{
    AttackableCreature* corpse = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(droid->errandFor));
    PlayerObject* master = playerOf(droid->owner());
    DroidDevice* device = deviceOf(droid);
    const int rating = device->data().part("harvest_power");
    if (!master || !rating || !master->checkSkill(kNoviceScout))
    {
        return;
    }
    if (!corpse || !corpse->isDead())
    {
        say(master, "invalid_harvest_target");
        return;
    }
    if (!_usePower(device, common::kDroidUseCosts))
    {
        _lowPower(droid);
        return;
    }
    gScoutManager->handleHarvestCorpse(master, corpse, static_cast<HarvestSelection>(device->data().harvest), droid,
        common::DroidHarvestBonus(rating, master->getSkillModValue(SMod_creature_harvesting)));
}

//=============================================================================
//
// Traps.

bool DroidManager::_fill(PlayerObject* player, DroidDevice* device, Item* thing, const char* line, int32 left, const DroidData& after)
{
    int64 outcome = 0;
    if (DatabaseResult* result = mDatabase->executePrepared(std::string("SELECT ") + mDatabase->galaxy() + ".sf_DroidFill(?, ?, ?, ?, ?, ?, ?, ?)",
        {std::to_string(after.nr), std::to_string(after.parent), std::to_string(thing->getId()), line, std::to_string(left), packs(after), std::to_string(after.trapType), std::to_string(after.traps)}))
    {
        outcome = result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
        mDatabase->destroyResult(result);
    }
    if (outcome != 1)
    {
        LOG(ERR) << "Droid " << device->getId() << " couldn't be filled with " << thing->getId() << ": " << outcome;
        return false;
    }
    device->data().stimpacks = after.stimpacks;
    device->data().trapType = after.trapType;
    device->data().traps = after.traps;
    // what is on its way to the database is older
    device->unsaved = device->saving;
    if (left > 0)
    {
        thing->setAttribute(line, std::to_string(left));
        gMessageLib->sendUpdateUses(thing, player);
    }
    else
    {
        gContainerManager->removeObject(thing, gWorldManager->getObjectById(thing->getParentId()) ? gWorldManager->getObjectById(thing->getParentId()) : player->getInventory());
        gWorldManager->destroyObject(thing);
    }
    return true;
}

bool DroidManager::equipTrap(PlayerObject* player, Scout* trap)
{
    DroidObject* droid = calledBy(player->getId());
    DroidDevice* device = deviceOf(droid);
    if (!device || !device->data().part("trap_bonus") || apart(player, droid) > kStorageReach)
    {
        return false;
    }
    _loadTrap(player, droid, trap);
    return true;
}

bool DroidManager::takesTraps(PlayerObject* player) const
{
    DroidDevice* device = deviceOf(calledBy(player->getId()));
    return device && device->data().part("trap_bonus");
}

void DroidManager::_loadTrap(PlayerObject* player, DroidObject* droid, Scout* trap)
{
    DroidDevice* device = deviceOf(droid);
    const common::TrapType* kind = gScoutManager->trapType(trap->getItemType());
    if (!kind || !CraftingSession::isCarried(player, trap) || player->getTrade()->isOffered(trap) || apart(player, droid) > kStorageReach)
    {
        return;
    }
    if (player->getSkillModValue(SMod_trapping) < kind->trapping || !player->checkSkill(kNoviceScout))
    {
        say(player, "insufficient_skill");
        return;
    }
    DroidData after = device->data();
    if (after.traps && after.trapType != trap->getItemType())
    {
        say(player, "already_loaded");
        return;
    }
    const int room = common::DroidTraps(after.rating("trap_bonus")) - after.traps;
    if (room <= 0)
    {
        say(player, "trap_max_reached");
        return;
    }
    const int32 uses = trap->uses();
    const int32 taken = std::min<int32>(room, uses);
    after.trapType = trap->getItemType();
    after.traps += taken;
    const std::string name = "@" + std::string(trap->getNameFile().getAnsi()) + ":" + trap->getName().getAnsi();
    if (_fill(player, device, trap, "quantity", uses - taken, after))
    {
        ::common::ProsePackage prose(kModules, "trap_module_initialize");
        prose.tu_custom_string = std::wstring(name.begin(), name.end());
        prose.di_integer = after.traps;
        gMessageLib->SendSystemMessage(::common::OutOfBand(prose), player);
    }
}

void DroidManager::_fireTrap(DroidObject* droid)
{
    PlayerObject* master = playerOf(droid->askedBy);
    DroidDevice* device = deviceOf(droid);
    AttackableCreature* target = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(droid->errandFor));
    DroidData& data = device->data();
    if (!master || !data.part("trap_bonus"))
    {
        return;
    }
    const common::TrapType* kind = data.traps ? gScoutManager->trapType(data.trapType) : NULL;
    if (!kind)
    {
        say(master, "no_trap_loaded");
        return;
    }
    if (!master->checkSkill(kNoviceScout) || master->getSkillModValue(SMod_trapping) < kind->trapping)
    {
        say(master, "insufficient_skill");
        return;
    }
    if (!target || !gCombatManager->mayTrap(master, target))
    {
        say(master, "invalid_trap_target");
        return;
    }
    if (apart(droid, target) > kTrapReach)
    {
        say(master, "target_too_far");
        return;
    }
    if (now() < droid->trapAt)
    {
        say(master, "cant_throw_yet", static_cast<int>((droid->trapAt - now()) / 1000) + 1);
        return;
    }
    if (!_usePower(device, common::kDroidUseCosts))
    {
        _lowPower(droid);
        return;
    }
    droid->trapAt = now() + kTrapEvery;
    --data.traps;
    const common::TrapType thrown = *kind;
    if (!data.traps)
    {
        data.trapType = 0;
    }
    _save(device);
    droid->faceTo(target);
    // "A higher attribute is believed to stack with the player's own trapping modifier"
    gCombatManager->springTrap(master, droid, target, thrown, master->getSkillModValue(SMod_trapping) + data.part("trap_bonus"));
}

//=============================================================================
//
// Stimpacks.

DroidObject* DroidManager::_dispenserFor(PlayerObject* player, uint64 targetId, const std::string& name) const
{
    DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(targetId));
    if (!name.empty())
    {
        droid = NULL;
        for (const auto& entry : mCalled)
        {
            DroidObject* other = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(entry.second));
            DroidDevice* device = deviceOf(other);
            if (device && device->data().name == name && (!droid || entry.first == player->getId()))
            {
                droid = other;
            }
        }
    }
    else if (!droid)
    {
        droid = calledBy(player->getId());
    }
    return droid;
}

void DroidManager::requestStimpack(PlayerObject* player, uint64 targetId, const std::string& name)
{
    DroidObject* droid = _dispenserFor(player, targetId, name);
    if (!droid)
    {
        say(player, "stimpack_no_target");
        return;
    }
    _askStimpack(player, droid);
}

void DroidManager::_askStimpack(PlayerObject* player, DroidObject* droid)
{
    DroidDevice* device = deviceOf(droid);
    if (!device->data().part("stimpack_capacity"))
    {
        say(player, "not_stimpack_droid");
        return;
    }
    if (!sameGroup(player, playerOf(droid->owner())))
    {
        say(player, "stimpack_cant_use_droid");
        return;
    }
    if (apart(player, droid) > kStimpackReach)
    {
        say(player, "stimpack_too_far_away");
        return;
    }
    if (device->data().power <= 0.0)
    {
        say(player, "not_enough_power");
        _lowPower(droid);
        return;
    }
    if (droid->isIncapacitated())
    {
        say(player, "stimpack_error");
        return;
    }
    if (device->data().stimpacks.empty())
    {
        say(player, "stimpack_supply_empty");
        return;
    }
    if (now() < droid->stimpackAt || droid->errand == DroidErrand_Stimpack)
    {
        say(player, "stimpack_not_ready");
        return;
    }
    const auto missing = [player] (uint8 bar) {
        Ham* ham = player->getHam();
        return ham->getPropertyValue(bar, HamProperty_ModifiedHitpoints) - ham->getPropertyValue(bar, HamProperty_CurrentHitpoints) > 0;
    };
    if (!missing(HamBar_Health) && !missing(HamBar_Action))
    {
        say(player, "stimpack_no_damage");
        return;
    }
    droid->askedBy = player->getId();
    droid->errandFor = player->getId();
    if (droid->isFighting())
    {
        _giveStimpack(droid);
        return;
    }
    _goFor(droid, DroidErrand_Stimpack, player->getId(), player->getId());
}

// "Droid heals do not gain any bonus from player injury treatment modifiers"
void DroidManager::_giveStimpack(DroidObject* droid)
{
    PlayerObject* patient = playerOf(droid->askedBy);
    DroidDevice* device = deviceOf(droid);
    DroidData& data = device->data();
    if (!patient || patient->isDead() || patient->isIncapacitated() || data.stimpacks.empty() || !_usePower(device, common::kDroidUseCosts))
    {
        return;
    }
    const int power = data.stimpacks.front().first;
    if (--data.stimpacks.front().second <= 0)
    {
        data.stimpacks.erase(data.stimpacks.begin());
    }
    droid->stimpackAt = now() + static_cast<uint64>(common::StimpackWait(data.part("stimpack_speed"))) * 1000;
    const int32 health = patient->getHam()->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, power);
    const int32 action = patient->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, power);
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/healing_healdamage.cef", "", patient);
    LOG(INFO) << "Droid " << device->getId() << " heals " << patient->getId() << " of " << health << " and " << action << ", " << data.stimpackUses() << " left";
    _save(device);
}

// A list of what he has with him, or one of it.
bool DroidManager::stimpackFor(PlayerObject* player, Medicine* pack)
{
    DroidObject* droid = calledBy(player->getId());
    DroidDevice* device = deviceOf(droid);
    if (!device || !device->data().part("stimpack_capacity") || !player->checkSkill(kPharmacology4))
    {
        return false;
    }
    if (pack)
    {
        _loadStimpack(player, droid, pack);
        return true;
    }
    Question question;
    BStringVector rows;
    for (uint64 id : *player->getInventory()->getObjects())
    {
        Medicine* medicine = dynamic_cast<Medicine*>(gWorldManager->getObjectById(id));
        if (isModel(medicine, kStimpackA) && !player->getTrade()->isOffered(medicine))
        {
            question.list.push_back(id);
            const std::string name = medicine->getCustomName().getLength() ? medicine->getCustomName().getAnsi()
                : "@" + std::string(medicine->getNameFile().getAnsi()) + ":" + medicine->getName().getAnsi();
            rows.push_back(name.c_str());
        }
    }
    if (question.list.empty())
    {
        say(player, "no_stimpacks");
        return true;
    }
    _ask(player, "stimpack", device).list = question.list;
    gUIManager->createNewListBox(this, "droid", "@pet/droid_modules:load_stimpack", "@pet/droid_modules:load_stimpack", rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL, droid->getId());
    return true;
}

void DroidManager::_loadStimpack(PlayerObject* player, DroidObject* droid, Medicine* pack)
{
    DroidDevice* device = deviceOf(droid);
    if (!isModel(pack, kStimpackA) || !CraftingSession::isCarried(player, pack) || player->getTrade()->isOffered(pack))
    {
        say(player, "invalid_stimpack");
        return;
    }
    DroidData after = device->data();
    const int room = after.part("stimpack_capacity") - after.stimpackUses();
    // Its line holds so many different ones, too.
    if (room <= 0 || after.stimpacks.size() >= 20)
    {
        say(player, "stimpack_capacity_full");
        return;
    }
    const int32 uses = std::max(1, pack->getUsesRemaining());
    const int32 taken = std::min<int32>(room, uses);
    const int power = usesOf(pack, "examine_heal_damage_health");
    const auto same = std::find_if(after.stimpacks.begin(), after.stimpacks.end(), [power] (const std::pair<int, int>& each) { return each.first == power; });
    if (same != after.stimpacks.end())
    {
        same->second += taken;
    }
    else
    {
        after.stimpacks.push_back(std::make_pair(power, taken));
        std::sort(after.stimpacks.rbegin(), after.stimpacks.rend());
    }
    if (_fill(player, device, pack, "counter_uses_remaining", uses - taken, after))
    {
        say(player, "stimpack_loaded");
    }
}

//=============================================================================
//
// The bomb.

void DroidManager::detonate(PlayerObject* player, uint64 targetId, const std::string& name)
{
    DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(targetId));
    if (!name.empty() || !droid)
    {
        DroidObject* his = calledBy(player->getId());
        DroidDevice* device = deviceOf(his);
        droid = device && (name.empty() ? !droid && !targetId : device->data().name == name) ? his : NULL;
    }
    DroidDevice* device = deviceOf(droid);
    if (!device)
    {
        say(player, "invalid_droid_bomb");
        return;
    }
    if (!player->checkSkill(kNoviceSmuggler) && !player->checkSkill(kNoviceBountyHunter))
    {
        say(player, "insufficient_skill_detonate");
        return;
    }
    if (!_masters(player, droid))
    {
        say(player, "must_be_owner_droid_bomb");
        return;
    }
    if (!device->data().part("bomb_level"))
    {
        say(player, "no_bomb_module");
        return;
    }
    if (droid->isIncapacitated())
    {
        say(player, "droid_disabled_detonate");
        return;
    }
    // "You cannot issue the detonation command while feigned or prone"
    if (player->states.checkPosture(CreaturePosture_Prone) || player->states.checkState(CreatureState_FeignDeath) || apart(player, droid) > kBombReach)
    {
        say(player, "droid_bomb_failed");
        return;
    }
    if (device->data().power <= 0.0)
    {
        say(player, "not_enough_power");
        return;
    }
    if (droid->bombLeft >= 0)
    {
        say(player, "countdown_already_started");
        return;
    }
    droid->bombBy = player->getId();
    droid->bombLeft = 3;
    droid->bombAt = now();
    if (!device->data().has(DroidSwitch_BombReady))
    {
        say(player, "detonation_warmup");
        droid->bombAt += kBombWarmsUp;
        device->data().set(DroidSwitch_BombReady, true);
        _save(device);
    }
    say(player, "countdown_started");
    LOG(INFO) << "Droid " << device->getId() << " is detonated by " << player->getId();
}

// True: it is gone.
bool DroidManager::_processBomb(DroidObject* droid, uint64 time)
{
    if (droid->bombLeft < 0 || time < droid->bombAt)
    {
        return false;
    }
    if (droid->bombLeft > 0)
    {
        gMessageLib->sendFlyText(droid, kModules, "countdown_" + std::to_string(droid->bombLeft), 204, 0, 0, 5);
        --droid->bombLeft;
        droid->bombAt = time + 1000;
        return false;
    }
    return _explode(droid);
}

bool DroidManager::_explode(DroidObject* droid)
{
    DroidDevice* device = deviceOf(droid);
    PlayerObject* master = playerOf(droid->owner());
    droid->bombLeft = -1;
    const int power = device->data().part("bomb_level");

    // Gone first, then its damage: never the other way round.
    bool gone = false;
    if (DatabaseResult* result = mDatabase->executeSynchSql("DELETE FROM %s.droids WHERE nr = %" PRIu64, mDatabase->galaxy(), device->data().nr))
    {
        gone = result->getChangedRows() > 0;
        mDatabase->destroyResult(result);
    }
    if (!gone || !master)
    {
        if (master)
        {
            say(master, "droid_bomb_failed");
        }
        return false;
    }
    ObjectSet around;
    gSpatialIndexManager->getObjectsInRange(droid, &around, ObjType_Creature | ObjType_NPC | ObjType_Player, kBlast, true);
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/combat_grenade_large_01.cef", "", droid);
    for (Object* object : around)
    {
        CreatureObject* victim = dynamic_cast<CreatureObject*>(object);
        if (!victim || victim == droid || victim == master || victim->isDead() || victim->isIncapacitated() || apart(droid, victim) > kBlast
            || victim->getCreoGroup() == CreoGroup_AttackableObject || !gCombatManager->canFight(master, victim))
        {
            continue;
        }
        // 150 to 200 points for each of its own; armour against blasts counts, and players take a quarter.
        double damage = power * (150 + gRandom->getRand() % 51);
        const CombatSide side = gCombatManager->buildSide(victim);
        std::map<std::string, float> armor = side.armor;
        if (!side.armorPieces.empty())
        {
            armor = std::next(side.armorPieces.begin(), gRandom->getRand() % side.armorPieces.size())->second.effectiveness;
        }
        damage *= 1.0 - std::min(armor["blast"], 100.0f) / 100.0;
        PlayerObject* player = dynamic_cast<PlayerObject*>(victim);
        damage *= player ? kBombOnPlayers : 1.0;
        const int points = std::max(1, static_cast<int>(damage));
        // "spread randomly across the targets HAM bars, but will generally affect Health most often"
        static const char* const pools[] = {"health", "health", "health", "action", "mind"};
        if (AttackableCreature* creature = dynamic_cast<AttackableCreature*>(victim))
        {
            NpcManager::Instance()->engage(creature, master->getId());
        }
        gMessageLib->SendSystemMessage(::common::OutOfBand(kModules, "hit_by_detonation_master", 0, victim->getId(), 0, points), master);
        if (player)
        {
            say(player, "hit_by_detonation", points);
        }
        LOG(INFO) << "Droid " << device->getId() << " explodes: " << points << " on " << victim->getId();
        victim->setLastHitBy(master->getId());
        gCombatManager->applyDamage(victim, pools[gRandom->getRand() % 5], points);
    }
    // what was in it, too: its line is gone already
    destroy(master, device, true);
    return true;
}

//=============================================================================
//
// The barker.

void DroidManager::_processBarker(DroidObject* droid, uint64 time)
{
    DroidDevice* device = deviceOf(droid);
    DroidData& data = device->data();
    if (!data.has(DroidSwitch_Bark) || data.barks.empty() || !data.part("merchant_barker") || time < droid->barkAt)
    {
        return;
    }
    // Whoever comes near hears it, once.
    std::map<uint64, bool> near;
    bool somebody = false;
    for (PlayerObject* player : *droid->getRegisteredWatchers())
    {
        if (player->getId() != droid->owner() && player->isConnected() && apart(player, droid) <= kBarkReach)
        {
            near[player->getId()] = true;
            somebody = somebody || !droid->near.count(player->getId());
        }
    }
    droid->near.swap(near);
    if (somebody)
    {
        droid->barkAt = time + kBarksEvery;
        gMessageLib->SendSpatialChat(droid, std::wstring(data.barks.begin(), data.barks.end()));
    }
}

void DroidManager::_askWaypoint(PlayerObject* player, DroidObject* droid)
{
    Question question;
    BStringVector rows;
    for (WaypointObject* waypoint : *player->getDataPad()->getWaypoints())
    {
        BString name = waypoint->getName();
        name.convert(BSTRType_ANSI);
        question.list.push_back(waypoint->getId());
        rows.push_back(name);
    }
    if (question.list.empty())
    {
        say(player, "no_waypoints_in_datapad");
        return;
    }
    _ask(player, "waypoint", deviceOf(droid)).list = question.list;
    gUIManager->createNewListBox(this, "droid", "@pet/droid_modules:store_waypoint", "@pet/droid_modules:select_waypoint", rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL, droid->getId());
}

void DroidManager::_giveWaypoint(PlayerObject* player, DroidObject* droid)
{
    const DroidData& data = deviceOf(droid)->data();
    if (!data.part("merchant_barker") || data.waypoint.planet < 0)
    {
        say(player, "no_waypoint");
        return;
    }
    if (data.power <= 0.0)
    {
        _lowPower(droid);
        return;
    }
    player->getDataPad()->requestNewWaypoint(data.waypoint.name.c_str(), glm::vec3(data.waypoint.x, data.waypoint.y, data.waypoint.z), static_cast<uint16>(data.waypoint.planet), Waypoint_blue);
    say(player, "waypoint_sent");
}
