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
#include "PilotDroids.h"

#include "BuildingCollision.h"
#include "CellObject.h"
#include "ContainerManager.h"
#include "Datapad.h"
#include "Faction.h"
#include "Followers.h"
#include "Heightmap.h"
#include "HouseObject.h"
#include "Inventory.h"
#include "Item.h"
#include "ManufacturingSchematic.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "TangibleFactory.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"
#include "Utils/Scheduler.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <cmath>
#include <iterator>
#include <sstream>

DroidManager* DroidManager::mSingleton = NULL;

namespace {
// "There is a 15 second timer before the pet will be spawned", 30 s after a fight, "after 4 minutes if they are
// not revived", "logged out for longer than 2 minutes" ("Initializing Droids", swganh wiki).
const uint64 kCallTakes = 15000;
const uint64 kAfterFight = 30000;
const uint64 kLiesFor = 240000;
const uint64 kWaitsForMaster = 120000;

const uint64 kPeriod = 500;
const uint64 kSaveEvery = 300000;

// "When a droid is at 0% power, it will issue the Low Power message every 30 seconds"; before that once a minute from a
// tenth on: our own choice.
const uint64 kLowPowerEvery = 30000;
const double kLowPower = 10.0;

// So often its colours last ("Using Droid Customization Kits", swganh wiki).
const int kFadesFrom = 5;

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(const PlayerObject* player, const char* key, int number = 0, const char* file = "pet/pet_menu")
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

std::string number(double value)
{
    char text[32];
    snprintf(text, sizeof(text), "%.6g", value);
    return text;
}

std::vector<std::string> split(const std::string& text, char at)
{
    std::vector<std::string> parts;
    std::stringstream stream(text);
    for (std::string part; std::getline(stream, part, at);)
    {
        parts.push_back(part);
    }
    return parts;
}

template<typename A, typename B>
std::vector<std::pair<A, B> > pairs(const std::string& text)
{
    std::vector<std::pair<A, B> > found;
    for (const std::string& part : split(text, ';'))
    {
        const size_t colon = part.find(':');
        if (colon != std::string::npos)
        {
            found.emplace_back(static_cast<A>(strtoul(part.c_str(), NULL, 10)), static_cast<B>(strtoul(part.c_str() + colon + 1, NULL, 10)));
        }
    }
    return found;
}

template<typename Pairs>
std::string written(const Pairs& list)
{
    std::string text;
    for (const auto& each : list)
    {
        text += (text.empty() ? "" : ";") + std::to_string(each.first) + ":" + std::to_string(each.second);
    }
    return text;
}

bool isHis(PlayerObject* player, const DroidData& data)
{
    return player && player->getDataPad() && player->getDataPad()->getId() == data.parent;
}
}

//=============================================================================

void DroidManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new DroidManager(database);
    }
}

DroidManager::DroidManager(Database* database) : mDatabase(database)
{
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT deed, device, body, name, combat, least_pool, most_pool, advanced, talks, ranged, recharges, bomb_bonus,"
        " IFNULL(frame, -1), IFNULL(trim_color, -1) FROM %s.droid_types", mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            DroidType type;
            type.deed = row.getUInt(1);
            type.device = row.getString(2).c_str();
            type.body = row.getString(3).c_str();
            type.name = row.getString(4).c_str();
            type.combat = static_cast<common::DroidCombat>(row.getInt(5));
            type.leastPool = row.getInt(6);
            type.mostPool = row.getInt(7);
            type.advanced = row.getInt(8) != 0;
            type.talks = row.getInt(9) != 0;
            type.ranged = row.getInt(10) != 0;
            type.recharges = row.getInt(11) != 0;
            type.bombBonus = row.getInt(12);
            type.frame = row.getInt(13);
            type.trim = row.getInt(14);
            mTypes[type.deed] = type;
        }
        mDatabase->destroyResult(result);
    }
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT LOWER(name) FROM %s.name_profane UNION SELECT LOWER(name) FROM %s.name_reserved", mDatabase->galaxy(), mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mRefusedNames.insert(result->getResultSet()->getString(1).c_str());
        }
        mDatabase->destroyResult(result);
    }
    if (mTypes.empty())
    {
        LOG(ERR) << "DroidManager: no models, nobody can have a droid (has migration 267 run?)";
    }
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &DroidManager::_process), 7, kPeriod, NULL);
    LOG(INFO) << "DroidManager: " << mTypes.size() << " models";
}

const DroidType* DroidManager::typeOf(uint32 deed) const
{
    const auto found = mTypes.find(deed);
    return found != mTypes.end() ? &found->second : NULL;
}

bool DroidManager::makesDroid(const char* schematic)
{
    const char* name = strstr(schematic, "/droid/shared_droid_");
    return name && !strstr(name, "kit") && !strstr(name, "interplanetary");
}

int DroidManager::poolOf(const DroidType& type, const DroidData& data) const
{
    if (const int crafted = data.part("creature_health"))
    {
        return std::min(std::max(crafted, type.leastPool), type.mostPool);
    }
    const double level = data.rating("power_level");
    return common::DroidPool(type.leastPool, type.mostPool, level > 0 ? level : type.advanced ? 75.0 : 25.0);
}

bool DroidManager::canFight(const DroidType& type, const DroidData& data) const
{
    return type.combat == common::DroidCombat_Fighter || (type.combat != common::DroidCombat_None && data.rating("combat_rating") >= 1.0);
}

//=============================================================================
//
// From the database and back.

void DroidManager::load(PlayerObject* player)
{
    Datapad* datapad = player->getDataPad();
    if (!datapad || mTypes.empty())
    {
        return;
    }
    const uint64 playerId = player->getId();
    mDatabase->executePreparedAsync(std::string("SELECT * FROM ") + mDatabase->galaxy() + ".droids WHERE parent = ? ORDER BY nr", {std::to_string(datapad->getId())},
        [this, playerId] (DatabaseResult* result) { _loaded(playerId, result); });
}

void DroidManager::_loaded(uint64 playerId, DatabaseResult* result)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
    if (!player || !player->getDataPad() || !result || !result->getResultSet())
    {
        return;
    }
    while (result->getResultSet()->next())
    {
        DroidData data;
        if (_read(result, data) && !_deviceById(player, droidDeviceId(data.nr)))
        {
            _add(player, data, false);
        }
    }
    gPilotDroids->load(player);
}

bool DroidManager::_read(DatabaseResult* result, DroidData& data) const
{
    sql::ResultSet& row = *result->getResultSet();
    const auto text = [&row] (const char* column) { return std::string(row.getString(column).c_str()); };

    data.nr = row.getUInt64("nr");
    data.parent = row.getUInt64("parent");
    data.type = row.getUInt("type");
    for (const std::string& part : split(text("parts"), ';'))
    {
        const size_t is = part.find('=');
        if (is != std::string::npos)
        {
            data.parts[part.substr(0, is)] = atof(part.c_str() + is + 1);
        }
    }
    data.name = text("name");
    const DroidType* type = typeOf(data.type);
    if (!type)
    {
        return false;
    }
    if (row.isNull("words"))
    {
        data.words = common::DefaultDroidWords(canFight(*type, data), data.part("is_repair_droid") > 0);
        if (type->recharges)
        {
            data.words[common::DroidCommand_Recharge] = "recharge";
        }
    }
    for (const std::string& word : split(text("words"), '\n'))
    {
        const size_t is = word.find('=');
        if (is != std::string::npos)
        {
            data.words[atoi(word.c_str())] = word.substr(is + 1);
        }
    }
    data.taught = split(text("taught"), '\n');
    static const char* const pools[] = {"health", "action", "mind"};
    static const char* const wounds[] = {"health_wounds", "action_wounds", "mind_wounds"};
    for (int i = 0; i < 3; ++i)
    {
        data.pools[i] = row.getInt(pools[i]);
        data.wounds[i] = row.getInt(wounds[i]);
    }
    data.vitality = row.getInt("vitality");
    data.mostVitality = row.getInt("most_vitality");
    data.power = row.getDouble("power");
    data.frame = row.isNull("frame") ? -1 : row.getInt("frame");
    data.trim = row.isNull("trim_color") ? -1 : row.getInt("trim_color");
    data.colorCalls = row.getInt("color_calls");
    data.switches = row.getUInt("switches");
    data.harvest = row.getInt("harvest");
    data.stimpacks = pairs<int, int>(text("stimpacks"));
    data.trapType = row.getUInt("trap_type");
    data.traps = row.getInt("traps");
    data.barks = text("barks");
    const std::string waypoint = text("waypoint");
    int at = 0;
    if (sscanf(waypoint.c_str(), "%d %f %f %f %n", &data.waypoint.planet, &data.waypoint.x, &data.waypoint.y, &data.waypoint.z, &at) == 4)
    {
        data.waypoint.name = waypoint.substr(static_cast<size_t>(at));
    }
    else
    {
        data.waypoint.planet = -1;
    }
    data.effects = pairs<int, int>(text("effects"));
    data.effects.resize(kDroidEffectSlots, std::make_pair(0, 0));
    data.tracks = pairs<uint32, uint32>(text("tracks"));
    data.tracks.resize(static_cast<size_t>(data.part("playback_modules")), std::make_pair(0u, 0u));
    for (const std::string& structure : split(text("structures"), ';'))
    {
        data.structures.push_back(strtoull(structure.c_str(), NULL, 10));
    }
    data.awayUntil = row.getUInt64("away_until");
    return true;
}

// One statement at a time for each: they would overtake each other. What changes meanwhile goes with the next.
void DroidManager::_save(DroidDevice* device)
{
    if (device->saving)
    {
        device->unsaved = true;
        return;
    }
    _write(device);
}

void DroidManager::_write(DroidDevice* device)
{
    if (DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(device->getId() + 1)))
    {
        droid->remember(device->data());
    }
    const DroidData& data = device->data();
    std::string words, taught, structures;
    for (const auto& word : data.words)
    {
        words += std::to_string(word.first) + "=" + word.second + "\n";
    }
    for (const std::string& word : data.taught)
    {
        taught += word + "\n";
    }
    for (uint64 structure : data.structures)
    {
        structures += (structures.empty() ? "" : ";") + std::to_string(structure);
    }
    const DroidWaypoint& way = data.waypoint;
    const std::string waypoint = way.planet < 0 ? "" : std::to_string(way.planet) + " " + number(way.x) + " " + number(way.y) + " " + number(way.z) + " " + way.name;
    const auto color = [] (int value) { return value < 0 ? std::string("-1") : std::to_string(value); };

    device->saving = true;
    device->unsaved = false;
    const uint64 id = device->getId();
    const uint64 parent = data.parent;
    // `parent` once more: one that has changed hands since isn't his to write.
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".droids SET name = ?, words = ?, taught = ?, health = ?, action = ?, mind = ?,"
        " health_wounds = ?, action_wounds = ?, mind_wounds = ?, vitality = ?, most_vitality = ?, power = ?, frame = NULLIF(?, -1), trim_color = NULLIF(?, -1), color_calls = ?,"
        " switches = ?, harvest = ?, stimpacks = ?, trap_type = ?, traps = ?, barks = ?, waypoint = ?, effects = ?, tracks = ?, structures = ?, away_until = ?"
        " WHERE nr = ? AND parent = ?",
        {data.name, words, taught, std::to_string(data.pools[0]), std::to_string(data.pools[1]), std::to_string(data.pools[2]),
         std::to_string(data.wounds[0]), std::to_string(data.wounds[1]), std::to_string(data.wounds[2]), std::to_string(data.vitality), std::to_string(data.mostVitality),
         number(data.power), color(data.frame), color(data.trim), std::to_string(data.colorCalls), std::to_string(data.switches), std::to_string(data.harvest),
         written(data.stimpacks), std::to_string(data.trapType), std::to_string(data.traps), data.barks, waypoint, written(data.effects), written(data.tracks), structures,
         std::to_string(data.awayUntil), std::to_string(data.nr), std::to_string(parent)},
        [this, id] (DatabaseResult* result) {
            DroidDevice* device = dynamic_cast<DroidDevice*>(gWorldManager->getObjectById(id));
            if (!result)
            {
                LOG(ERR) << "Droid " << id << " couldn't be saved";
            }
            if (device)
            {
                device->saving = false;
                if (device->unsaved)
                {
                    _write(device);
                }
            }
        });
}

//=============================================================================
//
// Devices.

std::vector<DroidDevice*> DroidManager::_devicesOf(PlayerObject* player) const
{
    std::vector<DroidDevice*> devices;
    if (Datapad* datapad = player ? player->getDataPad() : NULL)
    {
        for (IntangibleObject* data : *datapad->getData())
        {
            if (DroidDevice* device = dynamic_cast<DroidDevice*>(data))
            {
                devices.push_back(device);
            }
        }
    }
    return devices;
}

DroidDevice* DroidManager::_deviceById(PlayerObject* player, uint64 id) const
{
    Datapad* datapad = player ? player->getDataPad() : NULL;
    return datapad ? dynamic_cast<DroidDevice*>(datapad->getDataById(id)) : NULL;
}

DroidDevice* DroidManager::_add(PlayerObject* player, const DroidData& data, bool isNew)
{
    Datapad* datapad = player->getDataPad();
    DroidDevice* device = new DroidDevice(*typeOf(data.type), data);
    device->storedAt = now();
    if (!datapad->addData(device))
    {
        // It stays in the database and is there again when there is room.
        LOG(WARNING) << "Droid " << device->getId() << " doesn't fit into datapad " << datapad->getId();
        delete device;
        return NULL;
    }
    gWorldManager->addObject(device, true);
    gMessageLib->sendCreateInTangible(device, datapad->getId(), player);
    if (isNew)
    {
        say(player, "device_added");
        gPilotDroids->load(player);
    }
    return device;
}

void DroidManager::_drawAnew(DroidDevice* device)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(device->data().parent - DATAPAD_OFFSET));
    if (player)
    {
        gMessageLib->sendDestroyObject(device->getId(), player);
        gMessageLib->sendCreateInTangible(device, device->getParentId(), player);
        gPilotDroids->show(player, device->getId());
    }
}

// The database makes the droid and takes the deed, both or neither.
void DroidManager::useDeed(PlayerObject* player, Item* deed)
{
    Datapad* datapad = player->getDataPad();
    Inventory* inventory = player->getInventory();
    if (!datapad || !inventory || deed->getParentId() != inventory->getId() || player->getTrade()->isOffered(deed))
    {
        say(player, "sys_cant_generate");
        return;
    }
    if (_devicesOf(player).size() >= kMostDroids || !datapad->getCapacity())
    {
        say(player, "sys_too_many_stored");
        return;
    }
    const uint64 playerId = player->getId(), deedId = deed->getId();
    // out of his hands meanwhile
    gContainerManager->removeObject(deed, inventory);
    mDatabase->executePreparedAsync(std::string("SELECT ") + mDatabase->galaxy() + ".sf_DroidCreate(?, ?, ?)",
        {std::to_string(deedId), std::to_string(playerId), std::to_string(kMostDroids)}, [this, playerId, deedId] (DatabaseResult* result)
    {
        const int64 made = result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
        LOG(INFO) << "Droid " << made << " of deed " << deedId << " for " << playerId;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        Object* deed = gWorldManager->getObjectById(deedId);
        if (made <= 0)
        {
            if (player && deed && player->getInventory())
            {
                player->getInventory()->addObjectSecure(deed);
                gContainerManager->createObjectToRegisteredPlayers(player->getInventory(), deed);
                say(player, made == -2 ? "sys_too_many_stored" : "sys_cant_generate");
            }
            else if (deed)
            {
                gWorldManager->destroyObject(deed);
            }
            return;
        }
        if (deed)
        {
            gWorldManager->destroyObject(deed);
        }
        mDatabase->executePreparedAsync(std::string("SELECT * FROM ") + mDatabase->galaxy() + ".droids WHERE nr = ?", {std::to_string(made)},
            [this, playerId] (DatabaseResult* result)
        {
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
            DroidData data;
            // Who has left finds it in his datapad next time.
            if (player && result && result->getResultSet() && result->getResultSet()->next() && _read(result, data) && isHis(player, data)
                && !_deviceById(player, droidDeviceId(data.nr)))
            {
                _add(player, data, true);
            }
        });
    });
}

void DroidManager::destroy(PlayerObject* player, DroidDevice* device, bool exploded)
{
    if (!_deviceById(player, device->getId()) || player->getTrade()->isHeld(device))
    {
        return;
    }
    if (DroidObject* droid = calledBy(player->getId()))
    {
        if (droid->device() == device->getId())
        {
            if (!exploded && !_mayStore(player, droid))
            {
                return;
            }
            _store(droid);
        }
    }
    LOG(INFO) << "Droid " << device->getId() << " is destroyed by " << player->getId();
    const uint64 id = device->getId(), nr = device->data().nr;
    mCalling.erase(player->getId());
    // what lies in it, too, however deep
    mDatabase->executePreparedAsync(std::string("DELETE d, i, c, g, r, s FROM (SELECT 1) one LEFT JOIN ") + mDatabase->galaxy() + ".droids d ON d.nr = ? LEFT JOIN " + mDatabase->galaxy()
        + ".items i ON i.parent_id = ? LEFT JOIN " + mDatabase->galaxy() + ".items c ON c.parent_id = i.id LEFT JOIN " + mDatabase->galaxy()
        + ".items g ON g.parent_id = c.id LEFT JOIN " + mDatabase->galaxy() + ".resource_containers r ON r.parent_id = i.id LEFT JOIN " + mDatabase->galaxy()
        + ".resource_containers s ON s.parent_id = c.id", {std::to_string(nr), std::to_string(id)},
        [id] (DatabaseResult* result) { if (!result) LOG(ERR) << "Droid " << id << " couldn't be deleted"; });
    gPilotDroids->forget(player, id, true);
    gWorldManager->destroyObject(device);
}

//=============================================================================
//
// Calling.

DroidObject* DroidManager::calledBy(uint64 playerId) const
{
    const auto found = mCalled.find(playerId);
    return found != mCalled.end() ? dynamic_cast<DroidObject*>(gWorldManager->getObjectById(found->second)) : NULL;
}

DroidDevice* DroidManager::deviceOf(DroidObject* droid) const
{
    return droid ? dynamic_cast<DroidDevice*>(gWorldManager->getObjectById(droid->device())) : NULL;
}

// A text of pet_menu, or empty.
std::string DroidManager::_whyNotCall(PlayerObject* player, DroidDevice* device, int& seconds) const
{
    if (calledBy(player->getId()))
    {
        return "at_max";
    }
    if (player->checkIfMounted())
    {
        return "mounted_call_warning";
    }
    if (player->states.checkState(CreatureState_Combat))
    {
        return "cant_call";
    }
    const auto fought = mFoughtAt.find(player->getId());
    if (fought != mFoughtAt.end() && now() - fought->second < kAfterFight)
    {
        seconds = static_cast<int>((kAfterFight - (now() - fought->second)) / 1000) + 1;
        return seconds == 1 ? "cant_call_1sec" : "prose_cant_call_yet";
    }
    CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
    HouseObject* house = cell ? dynamic_cast<HouseObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
    if (house && !house->hasAdminRights(player->getId()))
    {
        return "private_house";
    }
    return "";
}

void DroidManager::_call(PlayerObject* player, DroidDevice* device)
{
    if (!player->isConnected() || player->isDead() || player->isIncapacitated())
    {
        return;
    }
    // On offer or being handed over: what is in it was looked at when it was offered.
    if (player->getTrade()->isHeld(device) || player->getTrade()->ItemTradeCheck(device->getId()))
    {
        return;
    }
    if (device->data().awayUntil)
    {
        if (static_cast<uint64>(time(NULL)) < device->data().awayUntil)
        {
            say(player, "droid_maint_on_maint_run", 0, "pet/droid_modules");
            return;
        }
        device->data().awayUntil = 0;
    }
    const auto calling = mCalling.find(player->getId());
    if (calling != mCalling.end())
    {
        const uint64 left = calling->second.at > now() ? calling->second.at - now() : 0;
        say(player, "call_delay_finish_pet", static_cast<int>(left / 1000) + 1);
        return;
    }
    int seconds = 0;
    const std::string refusal = _whyNotCall(player, device, seconds);
    if (!refusal.empty())
    {
        say(player, refusal.c_str(), seconds);
        return;
    }
    mCalling[player->getId()] = Calling{device->getId(), now() + kCallTakes};
    say(player, "call_pet_delay", static_cast<int>(kCallTakes / 1000));
    _askThings(device);
}

void DroidManager::_processCalls(uint64 time)
{
    for (auto it = mCalling.begin(); it != mCalling.end();)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(it->first));
        DroidDevice* device = _deviceById(player, it->second.device);
        if (!player || !device || !player->isConnected() || player->isDead() || player->isIncapacitated())
        {
            it = mCalling.erase(it);
            continue;
        }
        if (player->states.checkState(CreatureState_Combat))
        {
            say(player, "cant_call");
            it = mCalling.erase(it);
            continue;
        }
        if (time < it->second.at)
        {
            ++it;
            continue;
        }
        it = mCalling.erase(it);
        int seconds = 0;
        const std::string refusal = _whyNotCall(player, device, seconds);
        if (refusal.empty())
        {
            _callNow(player, device);
        }
        else
        {
            say(player, refusal.c_str(), seconds);
        }
    }
}

void DroidManager::_callNow(PlayerObject* player, DroidDevice* device)
{
    DroidData& data = device->data();
    // A point a second comes back in the datapad as it does outside.
    const int healed = static_cast<int>((now() - device->storedAt) / 1000);
    for (int& pool : data.pools)
    {
        pool = pool < 0 ? pool : pool + healed;		// putBack knows the most
    }

    const bool colored = data.frame >= 0 || data.trim >= 0;
    if (colored && --data.colorCalls <= kFadesFrom)
    {
        if (data.colorCalls <= 0)
        {
            data.colorCalls = 0;
            data.frame = data.trim = -1;
        }
        say(player, data.colorCalls ? "customization_fading" : "customization_gone");
    }

    DroidObject* droid = new DroidObject(device, player->getId());
    droid->fitOut(device->type(), data);
    droid->putBack(data);

    // beside him, where he could go himself
    droid->mDirection = player->mDirection;
    droid->mPosition = player->mPosition;
    const uint64 room = player->getParentId();
    droid->setParentId(room);
    droid->moveForward(2.0f);
    if (room)
    {
        CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(room));
        Object* building = cell ? gWorldManager->getObjectById(cell->getParentId()) : NULL;
        glm::vec3 there;
        if (!building || !gBuildingCollision->nextStepInCell(building, BuildingCollision::cellIndex(building, room), player->mPosition, droid->mPosition, &there)
            || glm::distance(there, droid->mPosition) > 0.5f)
        {
            droid->mPosition = player->mPosition;
        }
    }
    else
    {
        if (!gBuildingCollision->straightWay(player->mPosition, droid->mPosition))
        {
            droid->mPosition = player->mPosition;
        }
        const float ground = gHeightmap->getCachedHeight(droid->mPosition.x, droid->mPosition.z);
        droid->mPosition.y = std::fabs(ground - player->mPosition.y) < 3.0f ? ground : player->mPosition.y;
    }

    if (!gWorldManager->addObject(droid, true))
    {
        delete droid;
        say(player, "cant_call");
        return;
    }
    mCalled[player->getId()] = droid->getId();
    droid->handleEvents();		// it is there, in its room, too
    droid->breakOff();
    gWorldManager->addDormantNpc(droid->getId(), 1000);
    for (uint64 thing : {device->storage, device->memory})
    {
        if (Object* container = gWorldManager->getObjectById(thing))
        {
            container->setParentId(droid->getId());
        }
    }
    droid->getHam()->updateRegenRates();
    droid->getHam()->checkForRegen();
    _follow(droid, player->getId());
    LOG(INFO) << "Droid " << device->getId() << " (" << device->type().name << ") is called by " << player->getId();
    _save(device);
}

// What it carries is loaded when it is needed.
void DroidManager::_askThings(DroidDevice* device)
{
    if (device->thingsAsked || (!device->data().part("storage_module_rating") && !device->data().part("data_module_rating")))
    {
        return;
    }
    device->thingsAsked = true;
    const uint64 id = device->getId();
    mDatabase->executePreparedAsync(std::string("SELECT id FROM ") + mDatabase->galaxy() + ".items WHERE parent_id = ? AND item_type BETWEEN 7301 AND 7316", {std::to_string(id)},
        [this, id] (DatabaseResult* result)
    {
        DroidDevice* device = dynamic_cast<DroidDevice*>(gWorldManager->getObjectById(id));
        PlayerObject* player = device ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(device->data().parent - DATAPAD_OFFSET)) : NULL;
        if (!device || !player || !player->getClient() || !result || !result->getResultSet())
        {
            if (device)
            {
                device->thingsAsked = false;
            }
            return;
        }
        while (result->getResultSet()->next())
        {
            gTangibleFactory->requestObject(this, result->getResultSet()->getUInt64(1), TanGroup_Item, 0, player->getClient());
        }
    });
}

void DroidManager::handleObjectReady(Object* object, DispatchClient* client)
{
    // What a schematic in its memory makes: that is the schematic's.
    if (ManufacturingSchematic* schematic = dynamic_cast<ManufacturingSchematic*>(gWorldManager->getObjectById(object->getParentId())))
    {
        if (schematic->getItem() || !dynamic_cast<Item*>(object))
        {
            delete object;
            return;
        }
        schematic->setItem(dynamic_cast<Item*>(object));
        return;
    }
    // Something harvested, or a schematic, for its storage or memory.
    if (TangibleObject* storage = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(object->getParentId())))
    {
        if (gWorldManager->getObjectById(object->getId()) || storage->hasObject(object->getId()))
        {
            delete object;
            return;
        }
        gWorldManager->addObject(object, true);
        storage->addObjectSecure(object);
        if (ManufacturingSchematic* schematic = dynamic_cast<ManufacturingSchematic*>(object))
        {
            _askItem(schematic, client);
        }
        gContainerManager->createObjectToRegisteredPlayers(storage, object);
        return;
    }
    // The device's number is its parent.
    DroidDevice* device = dynamic_cast<DroidDevice*>(gWorldManager->getObjectById(object->getParentId()));
    Item* item = dynamic_cast<Item*>(object);
    if (!device || !item || !device->thingsAsked || gWorldManager->getObjectById(object->getId()))
    {
        gWorldManager->destroyObject(object);
        return;
    }
    gWorldManager->addObject(object, true);
    (item->getItemType() < 7310 ? device->storage : device->memory) = item->getId();
    for (uint64 id : *item->getObjects())
    {
        if (ManufacturingSchematic* schematic = dynamic_cast<ManufacturingSchematic*>(gWorldManager->getObjectById(id)))
        {
            _askItem(schematic, client);
        }
    }
    DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(device->getId() + 1));
    if (droid)
    {
        item->setParentId(droid->getId());
    }
}

void DroidManager::_putThingsBack(DroidDevice* device, bool forGood)
{
    for (uint64* id : {&device->storage, &device->memory})
    {
        if (Object* container = gWorldManager->getObjectById(*id))
        {
            const PlayerObjectSet watchers = *container->getRegisteredWatchers();
            for (PlayerObject* watcher : watchers)
            {
                gContainerManager->unRegisterPlayerFromContainer(container, watcher);
                gMessageLib->sendDestroyObject(container->getId(), watcher);
            }
            container->setParentId(device->getId());
            gWorldManager->destroyObject(container);
        }
        *id = 0;
    }
    device->thingsAsked = false;
}

bool DroidManager::_mayStore(PlayerObject* player, DroidObject* droid)
{
    if (player->states.checkState(CreatureState_Combat) || droid->isFighting())
    {
        say(player, "prose_cant_store_yet", static_cast<int>(kAfterFight / 1000));
        return false;
    }
    if (droid->foughtAt && now() - droid->foughtAt < kAfterFight)
    {
        const int seconds = static_cast<int>((kAfterFight - (now() - droid->foughtAt)) / 1000) + 1;
        say(player, seconds == 1 ? "cant_store_1sec" : "prose_cant_store_yet", seconds);
        return false;
    }
    return true;
}

void DroidManager::_store(DroidObject* droid)
{
    DroidDevice* device = deviceOf(droid);
    const uint64 owner = droid->owner();
    if (droid->track >= 0)
    {
        _stopTrack(droid);
    }
    gFollowers.stop(droid->getId());
    droid->breakOff();
    droid->leaveCombat(false);
    if (device)
    {
        droid->remember(device->data());
        device->storedAt = now();
        _putThingsBack(device, false);
    }
    mCalled.erase(owner);
    LOG(INFO) << "Droid " << droid->device() << " of " << owner << " is stored";
    gWorldManager->destroyObject(droid);
    if (device)
    {
        _save(device);
    }
}

void DroidManager::leaves(PlayerObject* player)
{
    mCalling.erase(player->getId());
    mQuestions.erase(player->getId());
    mFoughtAt.erase(player->getId());
    mKitAt.erase(player->getId());
    if (DroidObject* droid = calledBy(player->getId()))
    {
        _store(droid);
    }
}

DroidObject* DroidManager::holderOf(Object* container) const
{
    Item* item = dynamic_cast<Item*>(container);
    return item && item->getItemType() > 7300 && item->getItemType() <= 7316 ? dynamic_cast<DroidObject*>(gWorldManager->getObjectById(item->getParentId())) : NULL;
}

//=============================================================================
//
// What it doesn't get over by itself. "Each time they receive a deathblow" two points of vitality, but not from players.

void DroidManager::disabled(DroidObject* droid, uint64 by)
{
    droid->disabledAt = now();
    droid->errand = DroidErrand_None;
    droid->corpses.clear();
    droid->bombLeft = -1;
    _chatter(droid, "death", 16);
    DroidDevice* device = deviceOf(droid);
    AttackableCreature* killer = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(by));
    if (device && killer && killer->isKiller() && device->data().vitality > 0)
    {
        device->data().vitality = std::max(0, device->data().vitality - common::kDroidDeathCosts);
        _save(device);
    }
}

//=============================================================================

bool DroidManager::_usePower(DroidDevice* device, double percent)
{
    DroidData& data = device->data();
    if (data.power <= 0.0)
    {
        return false;
    }
    data.power = std::max(0.0, data.power - percent);
    return true;
}

void DroidManager::_lowPower(DroidObject* droid)
{
    gMessageLib->sendFlyText(droid, "npc_reaction/flytext", "low_power", 204, 0, 0, 0);
}

bool DroidManager::_process(uint64 callTime, void* ref)
{
    const uint64 time = now();
    const double minutes = mProcessed ? (time - mProcessed) / 60000.0 : 0.0;
    mProcessed = time;
    for (const auto& entry : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* player = const_cast<PlayerObject*>(entry.second);
        if (player && player->states.checkState(CreatureState_Combat))
        {
            mFoughtAt[player->getId()] = time;
        }
    }
    _processCalls(time);

    const std::map<uint64, uint64> called = mCalled;
    for (const auto& entry : called)
    {
        DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(entry.second));
        DroidDevice* device = deviceOf(droid);
        if (!droid || !device)
        {
            mCalled.erase(entry.first);
            continue;
        }
        if (!droid->isIncapacitated())
        {
            double use = common::kDroidIdlePerMinute;
            use += device->data().has(DroidSwitch_AutoRepair) ? common::kDroidAutoRepairPerMinute : 0.0;
            use += common::kDroidShowPerMinute * (droid->effectsOn + (droid->track >= 0) + device->data().has(DroidSwitch_Bark));
            _usePower(device, use * minutes);
        }
        _processDroid(droid, time);
    }
    if (time - mSaved > kSaveEvery)
    {
        mSaved = time;
        for (const auto& entry : mCalled)
        {
            if (DroidDevice* device = deviceOf(dynamic_cast<DroidObject*>(gWorldManager->getObjectById(entry.second))))
            {
                _save(device);
            }
        }
    }
    return true;
}

void DroidManager::_processDroid(DroidObject* droid, uint64 time)
{
    DroidDevice* device = deviceOf(droid);
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
    if (!master || !master->isConnected())
    {
        droid->masterLeftAt = droid->masterLeftAt ? droid->masterLeftAt : time;
        if (time - droid->masterLeftAt > kWaitsForMaster)
        {
            _store(droid);
            return;
        }
    }
    else
    {
        droid->masterLeftAt = 0;
    }
    if (droid->isIncapacitated())
    {
        if (time - droid->disabledAt > kLiesFor)
        {
            _store(droid);
        }
        return;
    }

    const double power = device->data().power;
    if (power <= kLowPower && time - droid->lowPowerAt > (power <= 0.0 ? kLowPowerEvery : 2 * kLowPowerEvery))
    {
        droid->lowPowerAt = time;
        _lowPower(droid);
    }

    if (droid->states.checkState(CreatureState_Combat) || droid->isFighting())
    {
        droid->foughtAt = time;
    }
    if (droid->isFighting())
    {
        droid->fought = true;
        // out of power; or a duel or its enemy's part in the war is over
        CreatureObject* enemy = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(droid->getTargetId()));
        DroidObject* other = dynamic_cast<DroidObject*>(enemy);
        PlayerObject* player = dynamic_cast<PlayerObject*>(other ? gWorldManager->getObjectById(other->owner()) : enemy);
        const bool over = (player || other) && (!master || !player || !playersMayFight(master, player));
        if (power <= 0.0 || over)
        {
            droid->breakOff();
        }
        if (over)
        {
            droid->leaveCombat(false);
            gStateManager.endCombat(droid);
        }
    }
    else if (droid->fought)
    {
        droid->fought = false;
        droid->breakOff();
        _carryOn(droid);
        _chatter(droid, "gloat", 16, 2);
    }
    // "The droid will also randomly say something while it is called - usually 1-2 times per hour" (swganh wiki, Droid
    // Personality Chip Usage)
    if (time > droid->chatterAt)
    {
        if (droid->chatterAt)
        {
            _chatter(droid, "calm", 16);
        }
        droid->chatterAt = time + 1800000 + gRandom->getRand() % 1800000;
    }

    // Its enemies are gone, or have given up: it wasn't in the fight itself.
    if (!droid->isFighting() && droid->states.checkState(CreatureState_Combat))
    {
        const ObjectIDList* enemies = droid->getDefenders();
        const bool left = std::any_of(enemies->begin(), enemies->end(), [droid] (uint64 id) {
            CreatureObject* enemy = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(id));
            return enemy && !enemy->isDead() && !enemy->isIncapacitated() && enemy->checkDefenderList(droid->getId());
        });
        if (!left)
        {
            droid->leaveCombat(false);
            gStateManager.endCombat(droid);
        }
    }

    if (_processBomb(droid, time))
    {
        return;
    }
    if (power <= 0.0)
    {
        droid->effectsOn = false;
        if (droid->track >= 0)
        {
            if (master)
            {
                say(master, "music_out_of_power", 0, "performance");
            }
            _stopTrack(droid);
        }
        return;
    }
    if (!droid->isFighting())
    {
        _processErrand(droid, time);
        _processPatrol(droid);
    }
    _processGuard(droid);
    _autoRepair(droid, time);
    _processEffects(droid, time);
    _processTrack(droid, time);
    _processBarker(droid, time);
}

//=============================================================================
//
// Handing one over. The trade moves the line in the database.

bool DroidManager::mayGive(PlayerObject* player, DroidDevice* device) const
{
    const auto calling = mCalling.find(player->getId());
    return _deviceById(player, device->getId()) && !gWorldManager->getObjectById(device->getId() + 1) && device->data().awayUntil <= static_cast<uint64>(time(NULL))
        && (calling == mCalling.end() || calling->second.device != device->getId());
}

bool DroidManager::hasRoom(PlayerObject* player, int droids) const
{
    return static_cast<int>(_devicesOf(player).size()) + droids <= kMostDroids && player->getDataPad() && player->getDataPad()->getCapacity() >= droids;
}

bool DroidManager::offer(PlayerObject* player, PlayerObject* other, DroidDevice* device)
{
    if (!mayGive(player, device))
    {
        say(player, "bad_type");
        return false;
    }
    if (!hasRoom(other, 1))
    {
        say(player, "targ_too_many_stored");
        return false;
    }
    // What can't be given away can't be in it either: it has been bound to him when he put it there (no_trade_owner).
    if (device->data().part("storage_module_rating"))
    {
        const std::string galaxy = mDatabase->galaxy();
        std::string found;
        if (DatabaseResult* result = mDatabase->executePrepared("SELECT o.item_id, t.stf_file, t.stf_name FROM " + galaxy + ".items i LEFT JOIN " + galaxy + ".items c ON c.parent_id = i.id LEFT JOIN "
            + galaxy + ".items g ON g.parent_id = c.id INNER JOIN " + galaxy + ".item_attributes o ON o.item_id IN (c.id, g.id) INNER JOIN " + galaxy
            + ".attributes a ON a.id = o.attribute_id AND a.name = 'no_trade_owner' INNER JOIN " + galaxy + ".items x ON x.id = o.item_id INNER JOIN " + galaxy
            + ".item_types t ON t.id = x.item_type WHERE i.parent_id = ? LIMIT 1", {std::to_string(device->getId())}))
        {
            if (result->getResultSet() && result->getResultSet()->next())
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("pet/pet_menu", "pet_has_notrade", "", "", result->getResultSet()->getString(2).c_str(), result->getResultSet()->getString(3).c_str(), "", ""), player);
                found = "yes";
            }
            mDatabase->destroyResult(result);
        }
        if (!found.empty())
        {
            return false;
        }
    }
    return true;
}

void DroidManager::handOver(PlayerObject* giver, PlayerObject* receiver, uint64 deviceId)
{
    LOG(INFO) << "Droid " << deviceId << " goes from " << (giver ? giver->getId() : 0) << " to " << (receiver ? receiver->getId() : 0);
    DroidDevice* device = _deviceById(giver, deviceId);
    if (!receiver || !receiver->getDataPad())
    {
        if (device)
        {
            gWorldManager->destroyObject(device);
        }
        return;
    }
    if (!device)
    {
        load(receiver);
        return;
    }
    gPilotDroids->forget(giver, deviceId, false);
    giver->getDataPad()->removeData(device);
    gMessageLib->sendDestroyObject(deviceId, giver);
    device->data().parent = receiver->getDataPad()->getId();
    device->setParentId(receiver->getDataPad()->getId());
    device->ResetRadialMenu();
    if (!receiver->getDataPad()->addData(device))
    {
        giver->getDataPad()->addData(device);		// destroyObject looks for it there
        device->setParentId(giver->getDataPad()->getId());
        gWorldManager->destroyObject(device);
        return;
    }
    gMessageLib->sendCreateInTangible(device, device->getParentId(), receiver);
    say(giver, "pet_transfer_succeed");
    // What was on its way for its old owner hasn't been written.
    _save(device);
    gPilotDroids->load(receiver);
}
