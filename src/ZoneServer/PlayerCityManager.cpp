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

#include "PlayerCityManager.h"

#include "BuildingObject.h"
#include "CellObject.h"
#include "ContainerManager.h"
#include "Datapad.h"
#include "Heightmap.h"
#include "HouseObject.h"
#include "Inventory.h"
#include "Item.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "SpatialIndexManager.h"
#include "StructureManager.h"
#include "Terminal.h"
#include "UIManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/CityStore.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

#include <algorithm>
#include <cstdio>
#include <ctime>

using common::City;
using common::CityObject;
using common::CityStructure;
using common::CityStructureKind;
using common::CityThing;
using common::OutOfBand;

PlayerCityManager* PlayerCityManager::mSingleton = NULL;

namespace {
// How often it looks for changes that it hasn't been told of, and where everybody is, in milliseconds.
const uint64 kLookInterval = 60000;
const uint64 kWatchInterval = 2000;

// how long a decoration may be on its way to the city, in seconds
const int64 kGoingTime = 10;

// of these watches: how often what is owed to somebody is looked for
const uint32 kExperienceTurns = 10;

int64 seconds()
{
    return static_cast<int64>(time(NULL));
}

std::wstring wide(const std::string& text)
{
    return std::wstring(text.begin(), text.end());
}

PlayerObject* online(uint64 character)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(character));
    return player && player->isConnected() ? player : NULL;
}

BuildingObject* buildingOf(const Object* object)
{
    CellObject* cell = object ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(object->getParentId())) : NULL;
    return cell ? dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
}

// A streetlamp, statue or fountain that stands in a city. It is the thing from the mayor's inventory, which the database has at the city hall meanwhile.
class CityDecoration : public TangibleObject
{
};
}

//=============================================================================

void PlayerCityManager::Init(Database* database, MessageDispatch* dispatch)
{
    if (!mSingleton)
    {
        mSingleton = new PlayerCityManager(database, dispatch);
    }
}

PlayerCityManager::PlayerCityManager(Database* database, MessageDispatch* dispatch) : mDatabase(database), mLoaded(false), mWatches(0)
{
    mLoaded = citystore::loadBook(mDatabase, mBook) && citystore::load(mDatabase, 0, mCities);
    if (!mLoaded)
    {
        LOG(WARNING) << "Cities: the tables can't be read (migration 365)";
        mCities.clear();
    }
    dispatch->RegisterMessageCallback(opIsmCityChanged, std::bind(&PlayerCityManager::_processChanged, this, std::placeholders::_1, std::placeholders::_2));
    if (!mLoaded || !gWorldManager->hasGround() || gWorldConfig->isTutorial())
    {
        return;
    }

    const std::string db = std::string(mDatabase->galaxy()) + ".";
    const std::string planet = std::to_string(gWorldManager->getZoneId());
    auto each = [this] (const std::string& sql, std::function<void (sql::ResultSet&)> row)
    {
        if (DatabaseResult* result = mDatabase->executePrepared(sql, DatabaseParams()))
        {
            while (result->getResultSet() && result->getResultSet()->next())
            {
                row(*result->getResultSet());
            }
            mDatabase->destroyResult(result);
        }
    };
    each("SELECT LOWER(name) FROM " + db + "name_profane", [this] (sql::ResultSet& row) { mRefusedWords.insert(row.getString(1).c_str()); });
    each("SELECT LOWER(city_name) FROM " + db + "cities WHERE planet_id = " + planet + " UNION SELECT LOWER(dataStr) FROM " + db + "terminals WHERE terminal_type = 16 AND planet_id = " + planet
        + " AND dataStr IS NOT NULL", [this] (sql::ResultSet& row) { mTownNames.insert(row.getString(1).c_str()); });
    each("SELECT c.city_name, r.region_file, r.region_name, r.x, r.z, r.width, r.height FROM " + db + "cities c INNER JOIN " + db + "planet_regions r ON (r.region_id = c.city_region)"
        " WHERE c.planet_id = " + planet, [this] (sql::ResultSet& row)
    {
        Town town;
        town.name = row.getString(1).c_str();
        town.file = row.getString(2).c_str();
        town.key = row.getString(3).c_str();
        town.middle = glm::vec2(row.getDouble(4), row.getDouble(5));
        // a circle has no width, and is as high as it is across
        const float width = static_cast<float>(row.getDouble(6)), height = static_cast<float>(row.getDouble(7));
        town.radius = width > 0 ? 0.5f * std::hypot(width, height) : 0.5f * height;
        mTowns.push_back(town);
    });
    each("SELECT kind, fixture, cell, x, y, z, heading FROM " + db + "city_fixtures ORDER BY id", [this] (sql::ResultSet& row)
    {
        Fixture one;
        one.what = row.getString(2).c_str();
        one.cell = row.getInt(3);
        one.place = glm::vec3(row.getDouble(4), row.getDouble(5), row.getDouble(6));
        one.heading = static_cast<float>(row.getDouble(7));
        mFixtures[row.getString(1).c_str()].push_back(one);
    });
    each("SELECT x, z FROM " + db + "parking_garage WHERE planet = " + planet, [this] (sql::ResultSet& row) { mTownGarages.push_back(glm::vec2(row.getDouble(1), row.getDouble(2))); });
    // nobody is on duty after a restart
    each("DELETE FROM " + db + "map_manned WHERE planet_id = " + planet, [] (sql::ResultSet&) {});

    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &PlayerCityManager::_lookForMissed), 7, kLookInterval, NULL);
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &PlayerCityManager::_watch), 7, kWatchInterval, NULL);
    LOG(INFO) << "Cities: " << mCities.size() << ", " << mTowns.size() << " towns here";
}

//=============================================================================

const City* PlayerCityManager::_city(uint32 id) const
{
    auto found = mCities.find(id);
    return found == mCities.end() ? NULL : &found->second;
}

const City* PlayerCityManager::_cityOfMayor(uint64 character) const
{
    for (const auto& one : mCities)
    {
        if (character && one.second.mayor == character)
        {
            return &one.second;
        }
    }
    return NULL;
}

const City* PlayerCityManager::cityOfCitizen(uint64 character) const
{
    for (const auto& one : mCities)
    {
        if (one.second.citizen(character))
        {
            return &one.second;
        }
    }
    return NULL;
}

const City* PlayerCityManager::cityAt(const glm::vec3& place) const
{
    return common::CityAt(mCities, mBook, gWorldManager->getZoneId(), place.x, place.z);
}

const City* PlayerCityManager::cityOf(const PlayerObject* player) const
{
    return mCities.empty() || !player ? NULL : cityAt(player->getWorldPosition());
}

bool PlayerCityManager::isBannedAt(uint64 character, const glm::vec3& place) const
{
    const City* city = mCities.empty() ? NULL : cityAt(place);
    return city && city->isBanned(character);
}

int PlayerCityManager::bonus(const PlayerObject* player, const char* specialization, const char* setting) const
{
    return mCities.empty() || !common::HasCitySpecialization(cityOf(player), mBook, specialization) ? 0 : static_cast<int>(mBook.setting(setting, 0));
}

// "Militia members in a 'Stronghold' get a 50 point bonus to all defense rolls against other players."
int PlayerCityManager::militiaDefense(const PlayerObject* player) const
{
    const City* city = mCities.empty() ? NULL : cityOf(player);
    return city && city->isMilitia(player->getId()) && common::HasCitySpecialization(city, mBook, "stronghold") ? static_cast<int>(mBook.setting("bonus_defense", 50)) : 0;
}

const CityStructureKind* PlayerCityManager::civicKind(const Object* structure) const
{
    const HouseObject* house = dynamic_cast<const HouseObject*>(structure);
    const CityStructureKind* kind = house ? mBook.structure(const_cast<HouseObject*>(house)->getHouseFamily()) : NULL;
    return kind && kind->civic ? kind : NULL;
}

bool PlayerCityManager::isKind(const Object* building, const char* wanted) const
{
    const HouseObject* house = dynamic_cast<const HouseObject*>(building);
    const CityStructureKind* kind = house ? mBook.structure(const_cast<HouseObject*>(house)->getHouseFamily()) : NULL;
    return kind && kind->kind == wanted;
}

std::string PlayerCityManager::_typeName(const CityStructure& structure) const
{
    const CityStructureKind* kind = mBook.structure(structure.type);
    return !structure.name.empty() ? structure.name : kind ? "@" + kind->file + ":" + kind->text : "Structure";
}

bool PlayerCityManager::_knows(PlayerObject* player, const std::string& ability) const
{
    return player->verifyAbility(BString(ability.c_str()).getCrc()) || player->verifyAbility(BString(common::GuildLowered(ability).c_str()).getCrc());
}

//=============================================================================

void PlayerCityManager::_ask(PlayerObject* player, common::CityRequest what, uint32 city, uint64 who, uint32 number, const std::string& first, const std::string& second) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsmCityRequest);
    gMessageFactory->addUint8(what);
    gMessageFactory->addUint32(city);
    gMessageFactory->addUint64(who);
    gMessageFactory->addUint32(number);
    gMessageFactory->addString(first);
    gMessageFactory->addString(second);
    player->getClient()->SendChannelA(gMessageFactory->EndMessage(), player->getAccountId(), CR_Chat, 2);
}

// Through the client of anybody who is here; if nobody is, the ChatServer looks itself within 20 seconds.
void PlayerCityManager::look() const
{
    if (!mLoaded)
    {
        return;
    }
    for (const auto& one : *gWorldManager->getPlayerAccMap())
    {
        if (one.second->isConnected())
        {
            _ask(const_cast<PlayerObject*>(one.second), common::CityRequest_Look, 0);
            return;
        }
    }
}

// key: of city.stf, or "file:key". tt and to: "@file:key" is a text of the client's.
void PlayerCityManager::_say(PlayerObject* player, const std::string& key, const std::string& tt, const std::string& to, int32 di) const
{
    const size_t colon = key.find(':');
    common::ProsePackage prose(colon == std::string::npos ? "city/city" : key.substr(0, colon), colon == std::string::npos ? key : key.substr(colon + 1));
    auto fill = [] (const std::string& text, std::string& file, std::string& name, std::wstring& words)
    {
        const size_t at = text.find(':');
        if (!text.empty() && text[0] == '@' && at != std::string::npos)
        {
            file = text.substr(1, at - 1);
            name = text.substr(at + 1);
        }
        else
        {
            words = wide(text);
        }
    };
    fill(tt, prose.tt_stf_file, prose.tt_stf_label, prose.tt_custom_string);
    fill(to, prose.to_stf_file, prose.to_stf_label, prose.to_custom_string);
    prose.di_integer = di;
    gMessageLib->SendSystemMessage(OutOfBand(prose), player);
}

//=============================================================================
//
// The copy follows the database.

void PlayerCityManager::_processChanged(Message* message, DispatchClient* client)
{
    if (mLoaded)
    {
        _reload(message->getUint32());
    }
}

void PlayerCityManager::_reload(uint32 id)
{
    const uint32 turn = ++mReloads[id];
    citystore::loadAsync(mDatabase, id, [this, id, turn] (bool answered, common::Cities& found)
    {
        if (answered && mReloads[id] == turn)
        {
            mReloads.erase(id);
            _replace(id, found.count(id) ? &found[id] : NULL);
        }
    });
}

bool PlayerCityManager::_lookForMissed(uint64 callTime, void* ref)
{
    mDatabase->executePreparedAsync(std::string("SELECT id, version FROM ") + mDatabase->galaxy() + ".player_cities", DatabaseParams(), [this] (DatabaseResult* result)
    {
        if (!result || !result->getResultSet())
        {
            return;
        }
        std::set<uint32> stale;
        for (const auto& one : mCities)
        {
            stale.insert(one.first);
        }
        while (result->getResultSet()->next())
        {
            const uint32 id = result->getResultSet()->getUInt(1);
            const City* known = _city(id);
            if (known && known->version == result->getResultSet()->getUInt(2))
            {
                stale.erase(id);
            }
            else
            {
                stale.insert(id);
            }
        }
        for (uint32 id : stale)
        {
            // one that is just being read again is on its way
            if (!mReloads.count(id))
            {
                _reload(id);
            }
        }
    });
    return true;
}

void PlayerCityManager::_replace(uint32 id, const City* now)
{
    const auto found = mCities.find(id);
    const City old = found == mCities.end() ? City() : found->second;
    if (now)
    {
        mCities[id] = *now;
        mComingNames.erase(common::GuildLowered(now->name));
    }
    else
    {
        mCities.erase(id);
    }
    if (gWorldManager->isSpace() || (now ? now->planet : old.planet) != gWorldManager->getZoneId())
    {
        return;
    }

    // structures that are no more, and those that have another owner
    for (const auto& one : old.structures)
    {
        if (!now || !now->structures.count(one.first))
        {
            _takeDown(one.first);
        }
    }
    if (now)
    {
        for (const auto& one : now->structures)
        {
            HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(one.first));
            if (!house)
            {
                continue;
            }
            house->setDamage(one.second.damage);
            if (house->getOwner() != now->mayor)
            {
                const uint64 before = house->getOwner();
                house->setOwner(now->mayor);
                house->transferRights(before, now->mayor);
            }
            if (mPorts.count(one.first) && mPorts[one.first].name != now->name)
            {
                _hidePort(one.first);
                _showPort(house);
            }
        }
    }

    // what the mayor has placed
    for (const auto& one : old.objects)
    {
        const auto still = now ? now->objects.find(one.first) : old.objects.end();
        const bool stays = now && still != now->objects.end();
        if (!stays || still->second.oy != one.second.oy || still->second.ow != one.second.ow)
        {
            _hideObject(one.first);
        }
        auto back = mComingBack.find(one.second.object);
        if (!stays && back != mComingBack.end())
        {
            _bringBack(one.second.object, back->second);
            mComingBack.erase(back);
        }
    }
    if (now)
    {
        for (const auto& one : now->objects)
        {
            if (!mShown.count(one.first))
            {
                _showObject(*now, one.second);
            }
        }
    }

    std::set<uint64> changed;
    const std::set<uint64> none;
    const std::set<uint64>& banned = now ? now->banned : none;
    std::set_symmetric_difference(old.banned.begin(), old.banned.end(), banned.begin(), banned.end(), std::inserter(changed, changed.begin()));
    _updateBans(changed);
}

// Banned or pardoned: the doors of the city's own buildings.
void PlayerCityManager::_updateBans(const std::set<uint64>& changed)
{
    for (uint64 character : changed)
    {
        PlayerObject* player = online(character);
        if (!player)
        {
            continue;
        }
        for (const auto& one : mCities)
        {
            if (one.second.planet != gWorldManager->getZoneId())
            {
                continue;
            }
            for (const auto& structure : one.second.structures)
            {
                HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(structure.first));
                if (house && !house->getCellList()->empty() && (house->checkRegisteredWatchers(player) || buildingOf(player) == house))
                {
                    house->updateCellPermissions(player, !one.second.isBanned(character));
                }
            }
        }
    }
}

// Who is in it stands where it was; so do those who logged out in it.
void PlayerCityManager::_takeDown(uint64 structure)
{
    HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(structure));
    if (!house)
    {
        return;
    }
    const uint64 owner = house->getOwner();
    LOG(INFO) << "Cities: structure " << structure << " is no more";
    for (Object* child : house->getAllCellChilds())
    {
        if (PlayerObject* somebody = dynamic_cast<PlayerObject*>(child))
        {
            glm::vec3 place = house->mPosition;
            place.y = gHeightmap ? gHeightmap->getHeight(place.x, place.z) : place.y;
            somebody->updatePosition(0, place);
        }
    }
    // Whoever still knows it, wherever he is by now: nobody may keep its address.
    const PlayerObjectSet watchers = *house->getRegisteredWatchers();
    gContainerManager->unRegisterWatchersFromObject(house);
    for (PlayerObject* watcher : watchers)
    {
        gMessageLib->sendDestroyObject(house->getId(), watcher);
    }
    gSpatialIndexManager->RemoveObjectFromWorld(house);
    gWorldManager->destroyObject(house);
    auto back = mComingBack.find(structure);
    if (back != mComingBack.end())
    {
        // his deed
        const uint64 who = back->second;
        mComingBack.erase(back);
        mDatabase->executePreparedAsync(std::string("SELECT i.id FROM ") + mDatabase->galaxy() + ".items i WHERE i.parent_id = ? AND i.item_family = 15", {std::to_string(who + INVENTORY_OFFSET)},
            [who] (DatabaseResult* result)
        {
            PlayerObject* player = online(who);
            while (player && player->getInventory() && result && result->getResultSet() && result->getResultSet()->next())
            {
                const uint64 deed = result->getResultSet()->getUInt64(1);
                if (!gWorldManager->getObjectById(deed))
                {
                    gObjectFactory->createIteminInventory(player->getInventory(), deed, TanGroup_Item);
                }
            }
        });
    }
    gStructureManager->UpdateCharacterLots(owner);
}

//=============================================================================
//
// Terminals, trainers and decorations

void PlayerCityManager::_showObject(const City& city, const CityObject& object)
{
    const CityThing* thing = mBook.thing(object.thing);
    if (!thing || (object.cell && !gWorldManager->getObjectById(object.cell)))
    {
        // the building isn't loaded yet: raise() comes back to it
        return;
    }
    mShown[object.id] = 0;
    if (thing->kind == common::CityThing_Decoration)
    {
        CityDecoration* decoration = new CityDecoration();
        decoration->setId(gWorldManager->getRandomNpId());
        decoration->setParentId(object.cell);
        decoration->setModelString(thing->model.c_str());
        decoration->setName(thing->name.c_str());
        decoration->setNameFile(thing->file.c_str());
        decoration->setMaxCondition(100);
        decoration->setStatic(true);
        decoration->mPosition = glm::vec3(object.x, object.y, object.z);
        decoration->mDirection = glm::quat(object.ow, 0, object.oy, 0);
        mShown[object.id] = decoration->getId();
        gWorldManager->addObject(decoration, true);
        gSpatialIndexManager->createInWorld(decoration);
        return;
    }
    mAwaited[object.object] = object;
    if (thing->kind == common::CityThing_Trainer)
    {
        gObjectFactory->requestObject(ObjType_NPC, CreoGroup_PersistentNpc, 0, this, object.object, NULL);
    }
    else
    {
        gObjectFactory->requestObject(ObjType_Tangible, TanGroup_Terminal, 0, this, object.object, NULL);
    }
}

void PlayerCityManager::handleObjectReady(Object* object, DispatchClient* client)
{
    auto awaited = object ? mAwaited.find(object->getId()) : mAwaited.end();
    if (awaited == mAwaited.end())
    {
        return;
    }
    const CityObject place = awaited->second;
    mAwaited.erase(awaited);
    CellObject* cell = place.cell ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(place.cell)) : NULL;
    if (!mShown.count(place.id) || (place.cell && !cell) || gWorldManager->getObjectById(object->getId()))
    {
        // removed again before it was there
        delete object;
        return;
    }
    object->setParentId(place.cell);
    object->mPosition = glm::vec3(place.x, place.y, place.z);
    object->mDirection = glm::quat(place.ow, 0, place.oy, 0);
    mShown[place.id] = object->getId();
    gWorldManager->addObject(object, true);
    if (CreatureObject* creature = dynamic_cast<CreatureObject*>(object))
    {
        if (NPCObject* npc = dynamic_cast<NPCObject*>(creature))
        {
            npc->storeDefaultDirection();
        }
        gSpatialIndexManager->createInWorld(creature);
    }
    else
    {
        if (cell)
        {
            static_cast<TangibleObject*>(object)->setStatic(true);
            cell->addObjectSecure(object);
        }
        gSpatialIndexManager->createInWorld(object);
    }
}

void PlayerCityManager::_hideObject(uint64 id)
{
    auto shown = mShown.find(id);
    if (shown == mShown.end())
    {
        return;
    }
    Object* object = shown->second ? gWorldManager->getObjectById(shown->second) : NULL;
    mShown.erase(shown);
    if (!object)
    {
        return;
    }
    if (CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(object->getParentId())))
    {
        if (!dynamic_cast<CreatureObject*>(object))
        {
            gContainerManager->destroyObjectToRegisteredPlayers(cell, object->getId());
        }
        cell->removeObject(object);
    }
    gSpatialIndexManager->RemoveObjectFromWorld(object);
    gWorldManager->destroyObject(object);
}

//=============================================================================
//
// Every two seconds: who has come into a city or left one, and what they are owed

bool PlayerCityManager::_watch(uint64 callTime, void* ref)
{
    for (auto one = mGoing.begin(); one != mGoing.end();)
    {
        const uint64 item = one->first;
        const bool there = std::any_of(mCities.begin(), mCities.end(), [item] (const std::pair<const uint32, City>& city)
        {
            return std::any_of(city.second.objects.begin(), city.second.objects.end(), [item] (const std::pair<const uint64, CityObject>& object) { return object.second.object == item; });
        });
        if (!there && one->second.second + kGoingTime > seconds())
        {
            ++one;
            continue;
        }
        if (!there)
        {
            _bringBack(item, one->second.first);
        }
        one = mGoing.erase(one);
    }
    const bool experience = ++mWatches % kExperienceTurns == 0;
    for (const auto& one : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* player = const_cast<PlayerObject*>(one.second);
        if (!player->isConnected())
        {
            continue;
        }
        const City* city = cityOf(player);
        uint32& before = mWhere[player->getId()];
        const uint32 now = city ? city->id : 0;
        if (before != now)
        {
            const City* left = _city(before);
            if (left)
            {
                _say(player, "city_leave_city", "", left->name);
            }
            before = now;
            if (city)
            {
                // "a system message appears stating the city name, the city rank designation, and the city's specialization"
                std::string what = "@city/city:rank" + std::to_string(city->state == common::CityState_New ? 0 : city->rank);
                if (!city->specialization.empty())
                {
                    what = "@city/city:city_spec_" + city->specialization;
                }
                _say(player, "city_enter_city", city->name, what);
                if (city->isBanned(player->getId()))
                {
                    _say(player, "youre_city_banned");
                }
            }
        }
        // near a garage, or not any more
        const bool garage = player->checkIfMounted() && _garageNear(player->getWorldPosition());
        const uint32 atGarage = static_cast<uint32>(-1);
        uint32& ride = mWhere[player->getId() | 0x8000000000000000ULL];
        if (garage && ride != atGarage)
        {
            _say(player, "pet/pet_menu:garage_proximity");
        }
        ride = garage ? atGarage : 0;
        if (experience)
        {
            _giveExperience(player);
        }
    }
    return true;
}

// If the database has it in his inventory (and not here) he has it again.
void PlayerCityManager::_bringBack(uint64 item, uint64 who)
{
    mDatabase->executePreparedAsync(std::string("SELECT 1 FROM ") + mDatabase->galaxy() + ".items WHERE id = ? AND parent_id = ?", {std::to_string(item), std::to_string(who + INVENTORY_OFFSET)},
        [item, who] (DatabaseResult* result)
    {
        PlayerObject* player = online(who);
        if (player && player->getInventory() && !gWorldManager->getObjectById(item) && result && result->getResultSet() && result->getResultSet()->next())
        {
            gObjectFactory->createIteminInventory(player->getInventory(), item, TanGroup_Item);
        }
    });
}

// For votes, a term as mayor, vendors: what happened without him (character_experience_due). First the lines go, then he has it.
void PlayerCityManager::_giveExperience(PlayerObject* player)
{
    const uint64 id = player->getId();
    const std::string db = std::string(mDatabase->galaxy()) + ".";
    mDatabase->executePreparedAsync("SELECT xp_id, SUM(amount), MAX(id) FROM " + db + "character_experience_due WHERE character_id = ? GROUP BY xp_id", {std::to_string(id)}, [this, id, db] (DatabaseResult* result)
    {
        while (result && result->getResultSet() && result->getResultSet()->next())
        {
            const uint32 type = result->getResultSet()->getUInt(1);
            const int32 amount = result->getResultSet()->getInt(2);
            const std::string last = std::to_string(result->getResultSet()->getUInt64(3));
            mDatabase->executePreparedAsync("DELETE FROM " + db + "character_experience_due WHERE character_id = ? AND xp_id = ? AND id <= ?", {std::to_string(id), std::to_string(type), last},
                [id, type, amount] (DatabaseResult* gone)
            {
                PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
                if (gone && gone->getChangedRows() > 0 && player)
                {
                    LOG(INFO) << "Cities: " << id << " gets " << amount << " experience of type " << type;
                    gSkillManager->addExperience(type, amount, player, false);
                }
            });
        }
    });
}

void PlayerCityManager::leaves(uint64 player)
{
    mTalks.erase(player);
    mWhere.erase(player);
    mWhere.erase(player | 0x8000000000000000ULL);
    mResidences.erase(player);
    for (auto one = mComingBack.begin(); one != mComingBack.end();)
    {
        one = one->second == player ? mComingBack.erase(one) : std::next(one);
    }
    mDatabase->executePreparedAsync(std::string("DELETE FROM ") + mDatabase->galaxy() + ".map_manned WHERE character_id = ?", {std::to_string(player)}, [] (DatabaseResult*) {});
}

//=============================================================================
//
// Deeds. What he has learned and is comes first; the place comes with the placement.

bool PlayerCityManager::mayUseDeed(PlayerObject* player, const StructureDeedLink* data)
{
    const CityStructureKind* kind = mBook.structure(data->structure_type);
    if (!kind)
    {
        return true;
    }
    if (!mLoaded)
    {
        gMessageLib->SendSystemMessage(OutOfBand("player_structure", "not_permitted"), player);
        return false;
    }
    if (!kind->mod || player->getSkillModValue(kind->mod) <= 0)
    {
        _say(player, "player_structure:" + kind->refusal);
        return false;
    }
    if (kind->kind == "cityhall")
    {
        if (_cityOfMayor(player->getId()))
        {
            _say(player, "already_mayor");
            return false;
        }
        int cities = _comingHalls();
        for (const auto& one : mCities)
        {
            cities += one.second.planet == gWorldManager->getZoneId() ? 1 : 0;
        }
        auto limit = mBook.planets.find(gWorldManager->getZoneId());
        if (limit == mBook.planets.end() || cities >= limit->second.most)
        {
            _say(player, "player_structure:max_cities");
            return false;
        }
        return true;
    }
    const City* city = cityOf(player);
    if (kind->civic && (!city || city->mayor != player->getId()))
    {
        _say(player, "player_structure:cant_place_civic");
        return false;
    }
    if (!city)
    {
        _say(player, "build_no_city");
        return false;
    }
    if (city->rank < kind->rank)
    {
        _say(player, "rank_req", "", "@city/city:rank" + std::to_string(kind->rank), kind->rank);
        return false;
    }
    return true;
}

bool PlayerCityManager::mayPlace(PlayerObject* player, const StructureDeedLink* data, const glm::vec3& place, int32 quarters)
{
    const CityStructureKind* kind = mBook.structure(data->structure_type);
    const City* city = cityAt(place);
    const uint64 who = player->getId();
    if (kind && !mayUseDeed(player, data))
    {
        return false;
    }

    if (kind && kind->kind == "cityhall")
    {
        const float apart = static_cast<float>(mBook.setting("hall_distance", 1000));
        for (const auto& one : mCities)
        {
            if (one.second.planet == gWorldManager->getZoneId() && common::CityDistance(place.x, place.z, one.second.x, one.second.z) < apart)
            {
                _say(player, "player_structure:city_too_close", "", one.second.name);
                return false;
            }
        }
        for (const Town& town : mTowns)
        {
            const float away = glm::distance(town.middle, glm::vec2(place.x, place.z));
            if (away < apart || away < town.radius + mBook.setting("town_distance", 450))
            {
                _say(player, "player_structure:city_too_close", "", "@" + town.file + ":" + town.key);
                return false;
            }
        }
        return true;
    }

    if (kind && kind->civic)
    {
        // where the structure will be, not where he stands
        if (!city || city->mayor != who || !common::FitsIntoCity(*city, mBook, place.x, place.z, static_cast<float>(data->length), static_cast<float>(data->width), quarters))
        {
            _say(player, "player_structure:cant_place_civic");
            return false;
        }
        const int most = common::MostCivicStructures(mBook, city->rank);
        if (common::CountCivicStructures(*city) >= most)
        {
            _say(player, "civic_count", "", "", most);
            return false;
        }
        for (const auto& one : city->structures)
        {
            const CityStructureKind* other = mBook.structure(one.second.type);
            if (kind->single && other && other->kind == kind->kind)
            {
                _say(player, "player_structure:cant_place_unique");
                return false;
            }
        }
        if (kind->kind == "garage")
        {
            const float apart = static_cast<float>(mBook.setting("garage_distance", 200));
            for (const auto& one : mCities)
            {
                for (const auto& structure : one.second.structures)
                {
                    const CityStructureKind* other = mBook.structure(structure.second.type);
                    if (one.second.planet == gWorldManager->getZoneId() && other && other->kind == "garage"
                        && common::CityDistance(place.x, place.z, structure.second.x, structure.second.z) < apart)
                    {
                        _say(player, "player_structure:proximity_build_failed");
                        return false;
                    }
                }
            }
        }
        return true;
    }

    if (kind && (!city || city->rank < kind->rank))
    {
        _say(player, city ? "rank_req" : "build_no_city", "", "@city/city:rank" + std::to_string(kind->rank), kind->rank);
        return false;
    }
    // "In a Player City with zoning enabled, this command is the only way that structures may be placed in the city limits." The mayor and the militia give the rights.
    if (city && (city->isBanned(who) || (city->zoned && !city->isMilitia(who) && !city->hasRights(who, seconds()))))
    {
        _say(player, city->isBanned(who) ? "banned_services" : "player_structure:no_rights");
        return false;
    }
    return true;
}

int PlayerCityManager::_comingHalls() const
{
    const int64 now = seconds();
    return static_cast<int>(std::count_if(mComingNames.begin(), mComingNames.end(), [now] (const std::pair<const std::string, int64>& one) { return one.second > now; }));
}

std::string PlayerCityManager::_nameFault(const std::string& name, uint32 own) const
{
    std::set<std::string> taken = mTownNames;
    for (const auto& one : mComingNames)
    {
        if (one.second > seconds())
        {
            taken.insert(one.first);
        }
    }
    for (const auto& one : mCities)
    {
        if (one.first != own && one.second.planet == gWorldManager->getZoneId())
        {
            taken.insert(common::GuildLowered(one.second.name));
        }
    }
    return common::CityNameFault(name, mRefusedWords, taken);
}

// "Following agreeing to this the player is then prompted to Input a Name for the city. When a city name is given, the city hall is placed."
void PlayerCityManager::askName(PlayerObject* player, uint64 deed, const glm::vec3& place, float direction)
{
    Talk& talk = _open(player, Window::Name, 0, 0);
    talk.about = deed;
    talk.place = place;
    talk.direction = direction;
    _input(player, "@city/city:city_name_t", "@city/city:city_name_d", common::kLongestCityName);
}

//=============================================================================
//
// Residences

void PlayerCityManager::declareResidence(PlayerObject* player, HouseObject* house)
{
    if (!mLoaded)
    {
        return;
    }
    if (civicKind(house))
    {
        _say(player, _cityOfMayor(player->getId()) ? "mayor_residence_change" : "player_structure:residence_must_be_building");
        return;
    }
    if (house->getOwner() != player->getId())
    {
        _say(player, "player_structure:declare_must_be_owner");
        return;
    }
    mResidences.erase(player->getId());
    _ask(player, common::CityRequest_Residence, 0, house->getId());
}

// "If a player already owns a residence within the borders of your new city, they will be made a citizen the next time they enter their residence."
void PlayerCityManager::entered(PlayerObject* player, BuildingObject* building)
{
    HouseObject* house = mCities.empty() ? NULL : dynamic_cast<HouseObject*>(building);
    if (house && civicKind(house) && isBannedAt(player->getId(), house->mPosition))
    {
        // a client that has let him in all the same
        house->updateCellPermissions(player, false);
        return;
    }
    if (!house || house->getOwner() != player->getId() || civicKind(house))
    {
        return;
    }
    const City* city = cityAt(house->mPosition);
    if (city && !city->citizen(player->getId()) && !city->isBanned(player->getId()))
    {
        const uint64 id = player->getId();
        const uint64 structure = house->getId();
        mDatabase->executePreparedAsync(std::string("SELECT 1 FROM ") + mDatabase->galaxy() + ".character_residences WHERE character_id = ? AND structure_id = ?",
            {std::to_string(id), std::to_string(structure)}, [this, id, structure] (DatabaseResult* result)
        {
            PlayerObject* player = online(id);
            if (player && result && result->getResultSet() && result->getResultSet()->next())
            {
                _ask(player, common::CityRequest_Residence, 0, structure, 1);
            }
        });
    }
}

void PlayerCityManager::readResidence(PlayerObject* player, std::function<void (PlayerObject*)> then)
{
    const uint64 id = player->getId();
    if (!mLoaded)
    {
        then(player);
        return;
    }
    mDatabase->executePreparedAsync(std::string("SELECT r.planet_id, r.x, r.y, r.z FROM ") + mDatabase->galaxy() + ".character_residences r INNER JOIN " + mDatabase->galaxy()
        + ".structures s ON (s.ID = r.structure_id) WHERE r.character_id = ?", {std::to_string(id)}, [id, then] (DatabaseResult* result)
    {
        PlayerObject* player = online(id);
        if (!player)
        {
            return;
        }
        if (result && result->getResultSet() && result->getResultSet()->next())
        {
            player->setHomePlanet(static_cast<int8>(result->getResultSet()->getInt(1)));
            player->setHomeCoords(glm::vec3(result->getResultSet()->getDouble(2), result->getResultSet()->getDouble(3), result->getResultSet()->getDouble(4)));
        }
        else
        {
            player->setHomePlanet(-1);
        }
        then(player);
    });
}

//=============================================================================
//
// Commands

namespace {
// By what he has targeted, or by the name he has typed: somebody who is here.
PlayerObject* playerMeant(PlayerObject* player, Object* target, const std::string& typed)
{
    const std::string wanted = common::GuildLowered(common::GuildText(typed));
    if (wanted.empty())
    {
        return dynamic_cast<PlayerObject*>(target);
    }
    for (const auto& one : *gWorldManager->getPlayerAccMap())
    {
        PlayerObject* other = const_cast<PlayerObject*>(one.second);
        std::string name = common::GuildLowered(other->getFirstName().getAnsi());
        const std::string whole = other->getLastName().getLength() ? name + " " + common::GuildLowered(other->getLastName().getAnsi()) : name;
        if (other->isConnected() && (name == wanted || whole == wanted))
        {
            return other;
        }
    }
    return dynamic_cast<PlayerObject*>(target);
}
}

// "/cityban and /citypardon may only be done in the city limits with the person targeted."
void PlayerCityManager::ban(PlayerObject* player, Object* target, const std::string& typed, bool on)
{
    const City* city = cityOf(player);
    if (!city)
    {
        _say(player, "not_in_city");
        return;
    }
    if (!city->isMilitia(player->getId()))
    {
        _say(player, "not_militia");
        return;
    }
    PlayerObject* other = playerMeant(player, target, typed);
    if (!other || other == player || cityOf(other) != city)
    {
        _say(player, "player_structure:target_not_player");
        return;
    }
    if (on && other->getCsrTag())
    {
        _say(player, "not_csr_ban");
        _say(other, "csr_ban_attempt_msg", player->getFirstName().getAnsi(), city->name);
        return;
    }
    if (on && city->citizen(other->getId()))
    {
        _say(player, "not_citizen_ban");
        return;
    }
    _ask(player, common::CityRequest_Ban, city->id, other->getId(), on ? 1 : 0);
}

void PlayerCityManager::grantRights(PlayerObject* player, Object* target, const std::string& typed)
{
    const City* city = cityOf(player);
    if (!city || !city->isMilitia(player->getId()))
    {
        _say(player, city ? "grant_rights_fail" : "not_in_city");
        return;
    }
    PlayerObject* other = playerMeant(player, target, typed);
    if (!other || other == player || cityOf(other) != city)
    {
        _say(player, "player_structure:target_not_player");
        return;
    }
    _ask(player, common::CityRequest_Rights, city->id, other->getId());
}

// "City Hacks (GODMODE ONLY)": the client's own words for it
void PlayerCityManager::staff(PlayerObject* player, const std::string& typed)
{
    const City* city = cityOf(player);
    if (!city)
    {
        _say(player, "not_in_city");
        return;
    }
    const std::string word = common::GuildLowered(common::GuildText(typed));
    const uint32 what = word == "update" ? 1 : word == "election" ? 2 : word == "up" ? 3 : word == "down" ? 4 : 0;
    if (what)
    {
        _ask(player, common::CityRequest_Force, city->id, 0, what);
        return;
    }
    _showStatus(player, 0, *city);
}
