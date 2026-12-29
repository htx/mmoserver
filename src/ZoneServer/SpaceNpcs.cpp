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

#include "SpaceManager.h"

#include <algorithm>
#include <cmath>

#include <cppconn/resultset.h>

#include "Common/ShipFlight.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "Inventory.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "ShipObject.h"
#include "SkillEnums.h"
#include "SkillManager.h"
#include "SpatialIndexManager.h"
#include "WorldManager.h"

using common::OutOfBand;
using common::ShipBolt;
using common::ShipMovement;
using common::ShipPart;

// Ships that nobody flies, and the fighting in space (docs/SPACE.md, "Fighting" and "NPCs' ships"). How a hit is worked
// out is in Common/ShipRules.h.

namespace {

// A pirate goes no further from where he belongs, and gives up who is so far ahead of him.
const float kLeash = 4500.0f, kLost = 2200.0f;
// So near he turns off, or they would ram each other.
const float kTooNear = 140.0f;
// He shoots when his nose is as near to where he has to aim (radians), and misses a little (space_npcs.spread).
const float kAim = 0.07f;
const float kFireFrom = 420.0f;
// How often others hear of an NPC's ship.
const uint64 kTellEvery = 200;
// How long the wreck of a ship stays for the clients to blow up.
const uint64 kWreck = 4000;
const uint64 kDismissed = 1;	// goneAt of one that a script or a command has sent away: it jumps
// So near to a place that it was told to fly to a ship is there.
const float kArrived = 120;
// So far from whom it waits to attack a ship circles.
const float kCircle = 600;
// The time from the end of a ship until its pilot is at the station.
const uint64 kRescue = 7000;

float chance() { return (gRandom->getRand() % 10001) / 10000.0f; }
float between(float a, float b) { return a + (b - a) * chance(); }
glm::vec3 anywhere()
{
    glm::vec3 v;
    do
    {
        v = glm::vec3(between(-1, 1), between(-1, 1), between(-1, 1));
    } while(glm::length(v) > 1 || glm::length(v) < 0.1f);
    return glm::normalize(v);
}
glm::vec3 inside(glm::vec3 v)
{
    const float edge = common::kSpaceEdge - 100;
    return glm::clamp(v, glm::vec3(-edge), glm::vec3(edge));
}

uint64 clockMs() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }

}  // namespace

//=============================================================================

void SpaceManager::_loadHaunts()
{
    _loadVoices();
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT kit, side, enemy, sight, experience, min_credits, max_credits, type, part_level, part_percent, attackers, spread, pause_seconds, counter_percent FROM " + g + ".space_npcs", [this, g] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            Kind& kind = mKinds[row->getString(1).c_str()];
            kind.side = row->getString(2).c_str();
            kind.enemy = row->getString(3).c_str();
            kind.sight = static_cast<float>(row->getDouble(4));
            kind.experience = row->getInt(5);
            kind.minCredits = row->getInt(6);
            kind.maxCredits = row->getInt(7);
            kind.type = row->getString(8).c_str();
            kind.partLevel = row->getInt(9);
            kind.partPercent = static_cast<float>(row->getDouble(10));
            kind.attackers = row->getInt(11);
            kind.spread = static_cast<float>(row->getDouble(12));
            kind.pause = row->getUInt(13) * 1000;
            kind.counterPercent = static_cast<float>(row->getDouble(14));
        }

        mDatabase->executeAsyncSql("SELECT kit, x, y, z, radius, ships, respawn_seconds FROM " + g + ".space_spawns WHERE zone = " + std::to_string(mZoneId), [this] (DatabaseResult* result) {
            std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
            while(row && row->next())
            {
                std::unique_ptr<Haunt> haunt(new Haunt());
                haunt->kit = row->getString(1).c_str();
                haunt->place = glm::vec3(row->getDouble(2), row->getDouble(3), row->getDouble(4));
                haunt->radius = static_cast<float>(row->getDouble(5));
                haunt->count = row->getInt(6);
                haunt->respawnSeconds = row->getUInt(7);
                haunt->due.assign(haunt->count, 0);
                mHaunts.push_back(std::move(haunt));
            }
            LOG(INFO) << "Loaded " << mHaunts.size() << " places of NPCs' ships";
        });
    });
}

// Those of a haunt that are due: read like a player's ship, with nothing damaged.
void SpaceManager::_spawn(Haunt& haunt)
{
    const uint64 now = clockMs();
    int due = 0;
    for(auto it = haunt.due.begin(); it != haunt.due.end();)
    {
        if(*it <= now)
        {
            ++due;
            it = haunt.due.erase(it);
        }
        else
        {
            ++it;
        }
    }
    auto kind = mKinds.find(haunt.kit);
    if(!due || kind == mKinds.end())
    {
        return;
    }

    const Kind* its = &kind->second;
    _loadKit(haunt.kit, due, [this, &haunt, its] (const std::vector<ShipObject*>& ships) {
        for(ShipObject* ship : ships)
        {
            ship->setId(gWorldManager->getRandomNpId());
            _addNpc(ship, haunt.kit, *its, inside(haunt.place + anywhere() * (haunt.radius * chance())), anywhere()).haunt = &haunt;
        }
    });
}

// So many ships of a kit. None if there is no such.
void SpaceManager::_loadKit(const std::string& kit, int count, const std::function<void (const std::vector<ShipObject*>&)>& done)
{
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT k.hull, k.hull AS max_hull, k.max_mass, k.chassis, k.model, k.name_file, k.name_key, k.radius, k.starter, k.hyperdrive, k.missions, k.speed_share, k.turn_share, k.gain, k.brake, k.yaw_gain, k.pitch_gain, k.roll_gain, k.wing_speed, p.*, p.armor AS armor_now, p.hits AS hits_now, p.ammo AS ammo_most,"
        " cs.hit_weight, cs.targetable, c.ordnance, c.projectile, c.reach, c.speed AS bolt_speed FROM " + g + ".ship_kits k"
        " LEFT JOIN " + g + ".ship_kit_parts p ON p.kit = k.kit"
        " LEFT JOIN " + g + ".ship_chassis_slots cs ON cs.chassis = k.chassis AND cs.slot = p.slot"
        " LEFT JOIN " + g + ".ship_components c ON c.name = p.component"
        " WHERE k.kit = '" + mDatabase->escapeString(kit) + "' ORDER BY p.slot", [kit, count, done] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        std::vector<ShipObject*> ships;
        for(int i = 0; i < count; ++i) ships.push_back(new ShipObject());
        while(row && row->next())
        {
            for(ShipObject* ship : ships) ship->addRow(row.get());
        }
        if(!ships.empty() && ships[0]->chassis().empty())
        {
            LOG(ERR) << "There is no kit " << kit << " (table ship_kits)";
            for(ShipObject* ship : ships) delete ship;
            ships.clear();
        }
        done(ships);
    });
}

SpaceManager::Npc& SpaceManager::_addNpc(ShipObject* ship, const std::string& kit, const Kind& kind, const glm::vec3& place, const glm::vec3& way)
{
    ship->setNumber(_newNumber());
    ship->kind = kind.type;
    ship->side = kind.side;
    ShipMovement& movement = ship->movement();
    movement.number = ship->number();
    movement.place = place;
    movement.rotation = common::turnNose(glm::quat(1, 0, 0, 0), way, 10);
    ship->mPosition = movement.place;
    ship->mDirection = movement.rotation;
    gWorldManager->addObject(ship, true);

    Npc& npc = mNpcs[ship->getId()];
    npc.ship = ship;
    npc.kit = kit;
    npc.kind = &kind;
    npc.way = movement.place;
    return npc;
}

//=============================================================================
//
// Ships that a script has called (docs/SPACE.md, "Missions")
//

uint64 SpaceManager::callShip(PlayerObject* player, const std::string& kit, const glm::vec3& place, const glm::vec3& to, bool ward, int attackers)
{
    auto kind = mKinds.find(kit);
    if(!mInSpace || kind == mKinds.end())
    {
        LOG(ERR) << "The ship " << kit << " can't be called (table space_npcs)";
        return 0;
    }
    const uint64 id = gWorldManager->getRandomNpId();
    std::unique_ptr<Orders> orders(new Orders());
    orders->player = player ? player->getId() : 0;
    orders->ward = ward;
    orders->attackers = attackers;
    orders->place = inside(place);
    orders->to = to;
    mCalled[id] = std::move(orders);

    const Kind* its = &kind->second;
    _loadKit(kit, 1, [this, id, kit, its] (const std::vector<ShipObject*>& ships) {
        auto called = mCalled.find(id);
        std::unique_ptr<Orders> orders = called != mCalled.end() ? std::move(called->second) : nullptr;
        mCalled.erase(id);
        if(ships.empty())
        {
            return;
        }
        if(!orders)	// sent away already
        {
            delete ships[0];
            return;
        }
        ships[0]->setId(id);
        ships[0]->comesOut(clockMs());
        const glm::vec3 way = orders->to - orders->place;
        Npc& npc = _addNpc(ships[0], kit, *its, orders->place, glm::length(way) > 1 ? glm::normalize(way) : anywhere());
        npc.orders = std::move(orders);
        if(npc.orders->callsAt)
        {
            npc.orders->callsAt = clockMs() + 2000;	// when his client has it
        }
        npc.speed = ships[0]->flight().speed * 0.5f;	// it comes flying
        _markForPilot(npc, true);
    });
    return id;
}

// The client of the pilot whose mission it is about shows it to him.
void SpaceManager::_markForPilot(const Npc& npc, bool isThere)
{
    PlayerObject* player = npc.orders && npc.orders->isMissions ? _player(npc.orders->player) : nullptr;
    if(player && player->setMissionObject(npc.ship->getId(), isThere))
    {
        gMessageLib->sendMissionObject(npc.ship->getId(), isThere, player);
    }
}

SpaceManager::Orders* SpaceManager::_ordersOf(uint64 ship)
{
    auto called = mCalled.find(ship);
    if(called != mCalled.end())
    {
        return called->second.get();
    }
    auto npc = mNpcs.find(ship);
    return npc != mNpcs.end() ? npc->second.orders.get() : nullptr;
}

void SpaceManager::orderAttack(uint64 ship, uint64 target)
{
    if(Orders* orders = _ordersOf(ship))
    {
        const bool isPlayer = _player(target) != nullptr;
        orders->hunts = isPlayer ? target : 0;
        orders->prey = isPlayer ? 0 : target;
        auto npc = mNpcs.find(ship);
        if(npc != mNpcs.end())
        {
            npc->second.enemy = 0;	// from now on it is this one
            npc->second.state = Npc::Roams;
        }
    }
}

void SpaceManager::orderRoute(uint64 ship, float share, const std::vector<glm::vec3>& route)
{
    if(Orders* orders = _ordersOf(ship))
    {
        orders->share = share;
        orders->route = route;
        for(glm::vec3& place : orders->route) place = inside(place);
    }
}

void SpaceManager::dismissShip(uint64 ship)
{
    mCalled.erase(ship);
    auto npc = mNpcs.find(ship);
    if(npc != mNpcs.end() && npc->second.orders && !npc->second.goneAt)
    {
        npc->second.goneAt = kDismissed;
    }
}

bool SpaceManager::isCalled(uint64 ship) const
{
    auto npc = mNpcs.find(ship);
    return npc != mNpcs.end() ? !npc->second.goneAt : mCalled.count(ship) != 0;
}

glm::vec2 SpaceManager::conditionOf(uint64 ship) const
{
    auto npc = mNpcs.find(ship);
    if(npc == mNpcs.end() || npc->second.goneAt)
    {
        return glm::vec2(mCalled.count(ship) ? 1.0f : 0.0f);
    }
    const common::ShipBody& body = npc->second.ship->body();
    const float most = body.maxShield[0] + body.maxShield[1];
    return glm::vec2(body.maxHull > 0 ? body.hull / body.maxHull : 0, most > 0 ? (body.shield[0] + body.shield[1]) / most : 0);
}

bool SpaceManager::isCrippled(uint64 ship) const
{
    auto npc = mNpcs.find(ship);
    return npc != mNpcs.end() && !npc->second.goneAt && npc->second.ship->body().disabled();
}

// What clients are told about a ship: 1 it can be shot at, 2 it attacks by itself. 0 for one that no player can hit, or they would show it as an enemy.
uint32 SpaceManager::_statusOf(const Npc& npc)
{
    return npc.orders && npc.orders->ward ? 0 : npc.kind->enemy.empty() ? 1 : 3;
}

void SpaceManager::tendShip(uint64 ship, bool ward, float share)
{
    Orders* orders = _ordersOf(ship);
    auto npc = mNpcs.find(ship);
    if(!orders)
    {
        return;
    }
    orders->ward = ward;
    if(npc == mNpcs.end())
    {
        return;
    }
    npc->second.enemy = 0;
    npc->second.state = Npc::Roams;
    npc->second.hurtBy.clear();
    ShipObject* its = npc->second.ship;
    if(share > 0)
    {
        common::mendShip(&its->body(), share);
        _changed(its, ShipChange_Damage);
        _changed(its, ShipChange_Flight);
        _changed(its, ShipChange_Shields);
    }
    const uint32 status = _statusOf(npc->second);
    _broadcast(ship, [ship, status] (PlayerObject* player) { gMessageLib->sendShipStatus(ship, status, player); });
}

bool SpaceManager::handleShipCommand(Object* object, uint64 target, const std::string& command)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    if(!_viewer(player))
    {
        return false;
    }
    gScriptEngine->raiseEvent(ScriptEvent("ship_command", player->getId(), target).set("command", command));
    return true;
}

// What one that was called does while it doesn't attack: it attacks if it may, or is on its way, or circles.
void SpaceManager::_obey(Npc& npc, uint64 now, float seconds)
{
    Orders& orders = *npc.orders;
    const glm::vec3 here = npc.ship->movement().place;

    if(!orders.player && _foreGun(npc.ship) >= 0)
    {
        if(Flyer* flyer = _findEnemy(npc))
        {
            npc.enemy = flyer->player->getId();
            npc.state = Npc::Attacks;
            return;
        }
    }

    glm::vec3 centre = orders.place;
    float round = 250;
    auto hunted = orders.hunts ? mFlyers.find(orders.hunts) : mFlyers.end();
    if(hunted != mFlyers.end() && hunted->second.canBeHit())
    {
        if(_mayJoin(npc, hunted->second))
        {
            npc.enemy = orders.hunts;
            npc.state = Npc::Attacks;
            return;
        }
        centre = hunted->second.ship->movement().place;
        round = kCircle;
    }
    else if(orders.prey && _shipById(orders.prey))
    {
        npc.state = Npc::Attacks;
        return;
    }
    else if(!orders.route.empty())
    {
        if(glm::distance(here, orders.route.front()) < kArrived)
        {
            orders.place = orders.route.front();
            orders.route.erase(orders.route.begin());
            if(orders.route.empty())
            {
                gScriptEngine->raiseEvent(ScriptEvent("ship_arrived", npc.ship->getId()));
            }
            return;
        }
        _flyTo(npc, orders.route.front(), orders.share, seconds);
        return;
    }
    if(glm::distance(here, npc.way) < 80 || npc.until < now)
    {
        npc.way = inside(centre + anywhere() * round);
        npc.until = now + 15000;
    }
    _flyTo(npc, npc.way, 0.6f, seconds);
}

// What it attacks: a player's ship, or what its orders name. Null: that can't be attacked now.
ShipObject* SpaceManager::_enemyOf(const Npc& npc)
{
    if(npc.enemy)
    {
        auto flyer = mFlyers.find(npc.enemy);
        return flyer != mFlyers.end() && flyer->second.canBeHit() ? flyer->second.ship : nullptr;
    }
    const uint64 other = npc.orders && npc.orders->prey ? npc.orders->prey : npc.foe;
    return other ? _shipById(other) : nullptr;
}

//=============================================================================
//
// Where an NPC goes and what it does. Its ship turns and speeds up as it can, and flies where its nose points.
//

void SpaceManager::_flyTo(Npc& npc, const glm::vec3& where, float share, float seconds)
{
    ShipObject* ship = npc.ship;
    const ShipObject::Flight flight = ship->flight();
    ShipMovement& movement = ship->movement();
    const glm::vec3 to = where - movement.place;
    if(glm::length(to) > 1 && flight.speed > 0)
    {
        const glm::vec3 nose = common::noseOf(movement.rotation);
        const glm::vec3 way = glm::normalize(to);
        movement.rotation = common::turnNose(movement.rotation, way, flight.turn.x * seconds);
        // Slower while it turns, or it would only fly circles.
        const float ahead = glm::dot(nose, way);
        share *= ahead > 0.7f ? 1.0f : 0.6f;
    }
    const float wanted = flight.speed * share;
    npc.speed = npc.speed < wanted ? std::min(wanted, npc.speed + flight.acceleration * seconds) : std::max(wanted, npc.speed - std::max(flight.braking, 5.0f) * seconds);
    movement.velocity = common::noseOf(movement.rotation) * npc.speed;
    movement.place = inside(movement.place + movement.velocity * seconds);
    ship->mPosition = movement.place;
    ship->mDirection = movement.rotation;
}

// "rebel", "imperial" or "": whom a pilot flies for.
std::string SpaceManager::_sideOf(PlayerObject* player)
{
    for(const char* side : {"rebel", "imperial"})
    {
        Skill* skill = gSkillManager->getSkillByName(BString((std::string("pilot_") + side + "_navy_novice").c_str()));
        if(skill && player->checkSkill(skill->mId))
        {
            return side;
        }
    }
    return "";
}

SpaceManager::Flyer* SpaceManager::_findEnemy(const Npc& npc)
{
    if(npc.kind->enemy.empty())
    {
        return nullptr;
    }
    Flyer* nearest = nullptr;
    float distance = npc.kind->sight;
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        const float to = glm::distance(flyer.ship->movement().place, npc.ship->movement().place);
        if(flyer.ready && flyer.canBeHit() && to < distance && (npc.kind->enemy == "all" || npc.kind->enemy == _sideOf(flyer.player)) && _mayJoin(npc, flyer))
        {
            nearest = &flyer;
            distance = to;
        }
    }
    return nearest;
}

bool SpaceManager::_mayJoin(const Npc& npc, const Flyer& flyer) const
{
    if(flyer.scrambledUntil > clockMs())
    {
        return false;
    }
    const int most = npc.orders ? npc.orders->attackers : npc.kind->attackers;
    if(!most)
    {
        return true;
    }
    if(!npc.orders && flyer.leftAloneUntil > clockMs())
    {
        return false;
    }
    const uint64 player = flyer.player->getId();
    // The weakest leave a pilot alone who has to do with the ships of a mission.
    if(!npc.orders && std::any_of(mNpcs.begin(), mNpcs.end(), [player] (const std::pair<const uint64, Npc>& n) { return n.second.orders && n.second.orders->isMissions && n.second.orders->player == player && !n.second.goneAt; }))
    {
        return false;
    }
    return std::count_if(mNpcs.begin(), mNpcs.end(), [player] (const std::pair<const uint64, Npc>& n) {
        return n.second.enemy == player && !n.second.goneAt && (n.second.state == Npc::Attacks || n.second.state == Npc::Breaks);
    }) < most;
}

void SpaceManager::_think(Npc& npc, uint64 now, float seconds)
{
    ShipObject* ship = npc.ship;
    const glm::vec3 here = ship->movement().place;
    const float fromHome = npc.haunt ? glm::distance(here, npc.haunt->place) : 0;

    ShipObject* enemy = _enemyOf(npc);
    // one that was called follows its enemy as long as its script lets it
    if((npc.state == Npc::Attacks || npc.state == Npc::Breaks)
        && (!enemy || (npc.haunt && fromHome > kLeash) || ((npc.haunt || !npc.orders->player) && glm::distance(here, enemy->movement().place) > kLost)))
    {
        npc.state = npc.haunt ? Npc::Returns : Npc::Roams;
        npc.enemy = npc.foe = 0;
        npc.called = false;
        enemy = nullptr;
    }
    _setWings(ship, npc.state == Npc::Attacks || npc.state == Npc::Breaks);
    _ordnance(npc, enemy, now);
    _turrets(npc, enemy, now);

    switch(npc.state)
    {
    case Npc::Roams:
    case Npc::Returns:
        if(npc.orders)
        {
            _obey(npc, now, seconds);
            break;
        }
        if(Flyer* flyer = npc.state == Npc::Roams ? _findEnemy(npc) : nullptr)
        {
            npc.enemy = flyer->player->getId();
            npc.state = Npc::Attacks;
            break;
        }
        if(npc.state == Npc::Returns && fromHome < npc.haunt->radius)
        {
            npc.state = Npc::Roams;
            npc.hurtBy.clear();
        }
        if(glm::distance(here, npc.way) < 80 || npc.until < now)
        {
            npc.way = inside(npc.haunt->place + anywhere() * (npc.haunt->radius * between(0.3f, 1)));
            npc.until = now + 60000;
        }
        _flyTo(npc, npc.way, npc.state == Npc::Returns ? 1.0f : 0.5f, seconds);
        break;

    case Npc::Breaks:
        if(npc.until < now)
        {
            npc.state = Npc::Attacks;
        }
        _flyTo(npc, npc.way, 1, seconds);
        break;

    case Npc::Attacks:
    {
        const ShipMovement& his = enemy->movement();
        const int slot = _foreGun(ship);
        const ShipPart* weapon = slot >= 0 ? ship->body().part(slot) : nullptr;
        const float to = glm::distance(here, his.place);
        if(!npc.called && npc.enemy)
        {
            npc.called = true;
            if(!npc.orders || !npc.orders->isMissions)	// those have words of their own
            {
                _taunt(npc, _flyer(enemy->pilot()), Occasion::Attacks);
            }
        }
        if(to < kTooNear + enemy->radius() || !weapon)
        {
            // past him and away, to come back at him
            npc.state = Npc::Breaks;
            npc.until = now + static_cast<uint64>(between(3000, 6000));
            npc.way = inside(here + glm::normalize(common::noseOf(ship->movement().rotation) + anywhere() * 1.2f) * 900.0f);
            break;
        }
        const glm::vec3 aim = common::leadTarget(here, his.place, his.velocity, weapon->boltSpeed);
        _flyTo(npc, aim, to > 350 ? 1.0f : 0.65f, seconds);

        const glm::vec3 way = glm::normalize(aim - here), nose = common::noseOf(ship->movement().rotation);
        if(to < kFireFrom && std::acos(glm::clamp(glm::dot(way, nose), -1.0f, 1.0f)) < kAim && ship->body().capacitor >= weapon->shotNeeds()
            && now - npc.fired >= weapon->shotSeconds * 1000)
        {
            npc.fired = now;
            _shoot(ship, 0, slot, here + nose * ship->radius(), glm::normalize(way + anywhere() * (npc.kind->spread * chance())), common::ShipSlot_None, 0);
            if(!npc.enemy)
            {
                mShots.back().only = enemy->getId();	// what is meant for a freighter doesn't hit the pilot beside it
            }
        }
        break;
    }
    }
}

int SpaceManager::_foreGun(const ShipObject* ship) const
{
    for(const auto& p : ship->body().parts)
    {
        if(p.second.works() && p.second.isGun() && !mTurrets.count({ship->chassis(), p.first}))
        {
            return p.first;
        }
    }
    return -1;
}

// Its turrets shoot at what it attacks, or at who has hit it, wherever it flies itself.
void SpaceManager::_turrets(Npc& npc, ShipObject* enemy, uint64 now)
{
    ShipObject* ship = npc.ship;
    if(npc.orders && npc.orders->ward)
    {
        return;
    }
    const glm::vec3 here = ship->movement().place;
    for(const auto& p : ship->body().parts)
    {
        auto turret = mTurrets.find({ship->chassis(), p.first});
        const ShipPart& gun = p.second;
        if(turret == mTurrets.end() || !gun.works() || !gun.isGun() || ship->body().capacitor < gun.shotNeeds() || now - npc.turretFired[p.first] < gun.shotSeconds * 1000)
        {
            continue;
        }
        ShipObject* target = enemy;
        for(auto one = npc.hurtBy.begin(); !target && one != npc.hurtBy.end(); ++one)
        {
            Flyer* flyer = _hostOf(_player(one->first));
            target = flyer && flyer->canBeHit() ? flyer->ship : nullptr;
        }
        if(!target && npc.orders && !npc.orders->player)
        {
            Flyer* flyer = _findEnemy(npc);
            target = flyer ? flyer->ship : nullptr;
        }
        if(!target || glm::distance(here, target->movement().place) > kFireFrom)
        {
            continue;
        }
        const glm::vec3 aim = common::leadTarget(here, target->movement().place, target->movement().velocity, gun.boltSpeed);
        const glm::vec3 way = glm::normalize(aim - here);
        glm::vec3 local = glm::inverse(ship->movement().rotation) * way;
        if(turret->second.back)
        {
            local = glm::vec3(-local.x, local.y, -local.z);
        }
        const float yaw = glm::degrees(std::atan2(local.x, local.z)), pitch = -glm::degrees(std::asin(glm::clamp(local.y, -1.0f, 1.0f)));
        if(yaw < turret->second.minYaw || yaw > turret->second.maxYaw || pitch < turret->second.minPitch || pitch > turret->second.maxPitch)
        {
            continue;
        }
        npc.turretFired[p.first] = now;
        _shoot(ship, 0, p.first, here + way * ship->radius(), glm::normalize(way + anywhere() * (npc.kind->spread * chance())), common::ShipSlot_None, 0);
    }
}

void SpaceManager::_npcs(uint64 now, float seconds)
{
    _clearNpcs(now);	// also when the last pilot has gone, whose helpers they were
    if(mFlyers.empty())
    {
        return;	// nobody is here to see them
    }
    for(auto& haunt : mHaunts)
    {
        _spawn(*haunt);
    }

    for(auto& n : mNpcs)
    {
        Npc& npc = n.second;
        if(npc.goneAt)
        {
            continue;
        }
        if(npc.orders && npc.orders->callsAt && npc.orders->callsAt <= now)
        {
            npc.orders->callsAt = 0;
            if(Flyer* to = _hostOf(_player(npc.orders->callsTo))) _say(npc, *to, npc.orders->callsFile, npc.orders->callsKey);
        }
        _think(npc, now, seconds);
        if(now - npc.told >= kTellEvery)
        {
            npc.told = now;
            ShipMovement& movement = npc.ship->movement();
            movement.time = static_cast<uint32>(now);
            _broadcast(n.first, [&movement] (PlayerObject* player) { gMessageLib->sendShipMovement(movement, player); });
        }
    }
}

// Wrecks, and who has been sent away.
void SpaceManager::_clearNpcs(uint64 now)
{
    std::vector<uint64> gone;
    for(const auto& n : mNpcs)
    {
        if(n.second.goneAt && n.second.goneAt <= now)
        {
            gone.push_back(n.first);
        }
    }
    for(uint64 id : gone)
    {
        ShipObject* ship = mNpcs[id].ship;
        if(Haunt* haunt = mNpcs[id].haunt)
        {
            haunt->due.push_back(now + haunt->respawnSeconds * 1000ull);
        }
        const bool dismissed = mNpcs[id].goneAt == kDismissed;
        _markForPilot(mNpcs[id], false);
        mNpcs.erase(id);
        _removeShip(ship, dismissed);
    }
}

void SpaceManager::_removeShip(ShipObject* ship, bool hyperspace)
{
    const uint64 id = ship->getId();
    _forEachViewer([id, hyperspace] (Viewer& viewer) {
        if(viewer.knows.erase(id))
        {
            gMessageLib->sendDestroyObject(id, viewer.player, hyperspace);
        }
    });
    gWorldManager->eraseObject(id);
}

//=============================================================================
//
// Shots. Everybody tells what he fires; whether it hits is the zone's to say. A bolt flies straight and is looked at as
// often as the zone goes round.
//

void SpaceManager::_processBolt(Message* message, DispatchClient* client)
{
    PlayerObject* player = gWorldManager->getPlayerByAccId(client->getAccountId());
    Flyer* flyer = _hostOf(player);
    if(!flyer || flyer->isAway() || message->getSize() - message->getIndex() < ShipBolt::kSize)
    {
        return;
    }
    ShipBolt bolt;
    bolt.read(reinterpret_cast<const uint8_t*>(message->getData() + message->getIndex()));

    ShipObject* ship = flyer->ship;
    const int slot = common::ShipSlot_Weapon0 + bolt.weapon;
    const ShipPart* weapon = ship->body().part(slot);
    const uint64 now = clockMs();
    flyer->safeUntil = 0;
    if(!common::mayFire(_seatOf(player), slot, mTurrets.count({ship->chassis(), slot}) != 0))
    {
        return;
    }
    if(weapon && weapon->ordnance && !ship->body().disabled())
    {
        // the same message for all that a ship fires
        if(weapon->ordnance == ShipPart::Missiles)
        {
            _fireMissile(*flyer, player, slot, bolt.aimedAt, now);
        }
        else if(weapon->works() && weapon->ammo > 0 && now - flyer->fired[slot] >= weapon->shotSeconds * 1000 * 0.9f)
        {
            flyer->fired[slot] = now;
            _throw(ship, slot);
        }
        return;
    }
    if(!weapon || !weapon->works() || weapon->maxDamage <= 0 || ship->body().disabled())
    {
        return;
    }
    if(ship->body().capacitor < weapon->shotNeeds())
    {
        gMessageLib->sendShipChange(ship, ShipChange_Capacitor, player);
        return;
    }
    // no faster than it can, but for what the network does to the times
    uint64& last = flyer->fired[slot];
    if(now - last < weapon->shotSeconds * 1000 * 0.7f)
    {
        return;
    }
    last = now;

    // from his ship, wherever he says
    if(glm::distance(bolt.place, ship->movement().place) > 150 || glm::length(bolt.way) < 0.5f)
    {
        bolt.place = ship->movement().place;
    }
    const float late = glm::clamp((static_cast<uint32>(now) - bolt.time) / 1000.0f, 0.0f, 0.4f);
    _shoot(ship, player->getId(), slot, bolt.place, glm::normalize(bolt.way), bolt.aimedAt, static_cast<uint32>(now) - bolt.time > 60000 ? 0 : late);
}

void SpaceManager::_shoot(ShipObject* ship, uint64 player, int slot, const glm::vec3& from, const glm::vec3& way, int aimedAt, float late)
{
    const ShipPart& weapon = *ship->body().part(slot);
    ship->body().capacitor -= weapon.shotNeeds();
    _tellCrew(ship, ShipChange_Capacitor);

    Shot shot;
    shot.velocity = way * weapon.boltSpeed;
    shot.place = from + shot.velocity * late;
    shot.left = weapon.boltSpeed > 0 ? weapon.reach / weapon.boltSpeed - late : 0;
    shot.shooter = ship->getId();
    shot.player = player;
    shot.weapon = weapon;
    shot.weapon.minDamage *= weapon.general;
    shot.weapon.maxDamage *= weapon.general;
    shot.aimedAt = aimedAt;
    mShots.push_back(shot);

    ShipBolt bolt;
    bolt.number = ship->number();
    bolt.weapon = static_cast<uint8>(slot - common::ShipSlot_Weapon0);
    bolt.projectile = static_cast<uint8>(weapon.projectile);
    bolt.aimedAt = static_cast<uint8>(aimedAt);
    bolt.place = from;
    bolt.way = way;
    bolt.time = static_cast<uint32>(clockMs() - static_cast<uint64>(late * 1000));
    _broadcast(ship->getId(), [&bolt, player] (PlayerObject* other) {
        if(other->getId() != player)	// his own client shows it already
        {
            gMessageLib->sendShipBolt(bolt, other);
        }
    });
}

void SpaceManager::_shots(float seconds)
{
    std::vector<Shot> flying;
    flying.swap(mShots);
    for(Shot& shot : flying)
    {
        const float time = std::min(seconds, shot.left);
        ShipObject* hit = nullptr;
        float when = time;
        _forEachShip([&] (ShipObject* ship) {
            // players hit NPCs, but not who flies with one of them, and each other when both have agreed to it (SpaceWar.cpp); NPCs hit only those
            if(shot.only && ship->getId() != shot.only)
            {
                return;
            }
            const Orders* orders = _ordersOf(ship->getId());
            const bool his = ship->pilot() != nullptr || (orders && orders->ward);
            const Flyer* flyer = ship->pilot() ? _flyer(ship->pilot()) : nullptr;
            const bool enemy = flyer && shot.player && ship->getId() != shot.shooter && _canBeHitBy(*flyer, shot.shooter);
            if(ship->getId() == shot.shooter || (!shot.only && !enemy && his == (shot.player != 0)) || ship->body().destroyed() || ship->voice() || (flyer && !flyer->canBeHit()))
            {
                return;
            }
            const float at = common::boltHits(shot.place, shot.velocity, time, ship->movement().place, ship->movement().velocity, ship->radius());
            if(at >= 0 && at <= when)
            {
                hit = ship;
                when = at;
            }
        });
        if(hit)
        {
            _hit(hit, shot);
            continue;
        }
        shot.place += shot.velocity * time;
        shot.left -= seconds;
        if(shot.left > 0)
        {
            mShots.push_back(shot);
        }
    }
}

void SpaceManager::_hit(ShipObject* ship, const Shot& shot)
{
    const glm::quat turned = ship->movement().rotation;
    const glm::vec3 way = glm::normalize(shot.velocity);
    const bool back = glm::dot(common::noseOf(turned), way) > 0;
    const bool worked = !ship->body().disabled();
    const bool byPlayer = ship->pilot() && shot.player && shot.shooter && shot.shooter != ship->getId();
    const float damage = between(shot.weapon.minDamage, shot.weapon.maxDamage) * (byPlayer ? common::kAgainstPlayers : 1);
    const auto effects = common::hitShip(&ship->body(), shot.weapon, damage, back, shot.aimedAt, chance());

    const glm::vec3 from = glm::inverse(turned) * (-way * ship->radius());
    bool shields = false, parts = false;
    for(const common::ShipHitEffect& effect : effects)
    {
        shields = shields || effect.what == common::ShipHitEffect::Shield;
        parts = parts || effect.what != common::ShipHitEffect::Shield;
        if(shot.lightning < 0) _broadcast(ship->getId(), [&] (PlayerObject* player) { gMessageLib->sendShipHit(ship->getId(), effect, from, player); });
    }
    if(shot.lightning >= 0)
    {
        _broadcast(ship->getId(), [&] (PlayerObject* player) { gMessageLib->sendLightningHit(ship->getId(), static_cast<uint16>(shot.lightning), back, damage, player); });
    }
    if(shields) _changed(ship, ShipChange_Shields);
    if(parts)
    {
        _changed(ship, ShipChange_Damage);
        _changed(ship, ShipChange_Flight);
    }

    if(ship->pilot())
    {
        Flyer* flyer = _flyer(ship->pilot());
        if(flyer && shot.shooter && shot.shooter != ship->getId())
        {
            const glm::vec3 place = ship->movement().place - way * ship->radius();
            _forEachAboard(*flyer, [&] (Viewer& viewer) { gMessageLib->sendShipDamage(ship->getId(), shot.shooter, place, damage, viewer.player); });
        }
        if(flyer && flyer->rooms && !ship->body().destroyed())
        {
            _hitInside(*flyer, effects);
        }
        const auto by = mNpcs.find(shot.shooter);
        if(flyer && by != mNpcs.end() && !by->second.goneAt && shot.lightning < 0)
        {
            _taunt(by->second, flyer, Occasion::Hits);
        }
        if(flyer && byPlayer)
        {
            _fought(*flyer, shot.shooter);
        }
        if(flyer && ship->body().destroyed() && !flyer->rescueAt)
        {
            if(byPlayer)
            {
                _beaten(*flyer, shot.shooter);
            }
            _endWar(*flyer);
            LOG(INFO) << "The ship of player " << flyer->player->getId() << " is destroyed";
            _broadcast(ship->getId(), [ship] (PlayerObject* player) { gMessageLib->sendDestroyShip(ship->getId(), player); });
            flyer->rescueAt = clockMs() + kRescue;
            gScriptEngine->raiseEvent(ScriptEvent("ship_lost", flyer->player->getId()));
        }
        return;
    }

    auto it = mNpcs.find(ship->getId());
    if(it == mNpcs.end())
    {
        return;
    }
    Npc& npc = it->second;
    npc.hurtBy[shot.player] += damage;
    if(shot.player && !(npc.orders && npc.orders->ward))
    {
        _taunt(npc, _hostOf(_player(shot.player)), ship->body().destroyed() ? Occasion::Dies : Occasion::IsHit);
    }
    if(ship->body().destroyed())
    {
        _destroyed(npc);
        return;
    }
    if(!shot.player && npc.state == Npc::Roams && !(npc.orders && (npc.orders->ward || npc.orders->prey)) && _foreGun(ship) >= 0)
    {
        npc.foe = shot.shooter;		// another NPC's ship
        npc.state = Npc::Attacks;
    }
    if(shot.player && !(npc.orders && npc.orders->ward) && ((npc.state != Npc::Attacks && npc.state != Npc::Breaks) || !npc.enemy))
    {
        // the ship is what they attack, whoever aboard has fired
        const Flyer* host = _hostOf(_player(shot.player));
        // who has come for another ship lets not more than so many turn away from it (Orders::attackers)
        const uint64 foe = host ? host->player->getId() : shot.player;
        // and one that has only turrets, or none, keeps to its way
        if((!npc.orders || !npc.orders->prey || !host || _mayJoin(npc, *host)) && _foreGun(ship) >= 0)
        {
            npc.enemy = foe;
            npc.state = Npc::Attacks;
        }
        // his friends have seen it
        auto shooter = mFlyers.find(foe);
        for(auto& other : mNpcs)
        {
            const bool friends = npc.haunt ? other.second.haunt == npc.haunt
                                           : other.second.orders && other.second.orders->player == npc.orders->player && other.second.kind->side == npc.kind->side && !other.second.orders->ward && !other.second.orders->prey;
            if(friends && !other.second.goneAt && other.second.state == Npc::Roams && _foreGun(other.second.ship) >= 0 && shooter != mFlyers.end() && _mayJoin(other.second, shooter->second))
            {
                other.second.enemy = foe;
                other.second.state = Npc::Attacks;
            }
        }
    }
    if(worked && ship->body().disabled())
    {
        LOG(INFO) << "Ship " << ship->getId() << " (" << ship->nameKey() << ") is disabled";
    }
}

// Experience for everybody by his share of the damage, the credits for who has done the most.
void SpaceManager::_destroyed(Npc& npc)
{
    ShipObject* ship = npc.ship;
    LOG(INFO) << "Ship " << ship->getId() << " (" << ship->nameKey() << ") is destroyed";
    _broadcast(ship->getId(), [ship] (PlayerObject* player) { gMessageLib->sendDestroyShip(ship->getId(), player); });
    npc.goneAt = clockMs() + kWreck;
    _markForPilot(npc, false);

    float all = 0, most = 0;
    uint64 best = 0;
    std::string by;
    for(const auto& one : npc.hurtBy)
    {
        all += one.second;
        if(one.first)
        {
            by += (by.empty() ? "" : " ") + std::to_string(one.first);
        }
        if(one.second > most && one.first)
        {
            most = one.second;
            best = one.first;
        }
    }
    gScriptEngine->raiseEvent(ScriptEvent("ship_destroyed", ship->getId(), best).set("kit", npc.kit).set("by", by));
    for(const auto& one : npc.hurtBy)
    {
        PlayerObject* player = _player(one.first);
        const int experience = static_cast<int>(npc.kind->experience * one.second / all);
        if(player && experience > 0)
        {
            gSkillManager->addExperience(XpType_space_combat_general, experience, player, false);
        }
    }
    PlayerObject* winner = _player(best);
    if(Flyer* flyer = _hostOf(winner))
    {
        flyer->leftAloneUntil = clockMs() + npc.kind->pause;
    }
    const int credits = static_cast<int>(between(static_cast<float>(npc.kind->minCredits), static_cast<float>(npc.kind->maxCredits)));
    if(winner && credits > 0 && winner->getInventory())
    {
        winner->getInventory()->updateCredits(credits);
        gMessageLib->SendSystemMessage(OutOfBand("space/space_loot", "looted_credits_you", 0, 0, 0, credits), winner);
    }
    if(winner && chance() * 100 < npc.kind->partPercent)
    {
        _findPart(winner, std::min(10, npc.kind->partLevel + (chance() < 0.5f ? 0 : 1)));
    }
}

// A part from a wreck, for the pilot or gunner who has done most to it: into the loot box of the ship he is in, or into his inventory if it has none.
void SpaceManager::_findPart(PlayerObject* player, int level)
{
    _handOver(player, "sf_ShipPartFound", std::to_string(level), true);
}

void SpaceManager::givePart(PlayerObject* player, int level) { _handOver(player, "sf_ShipPartFound", std::to_string(level)); }
void SpaceManager::giveThing(PlayerObject* player, const std::string& name) { _handOver(player, "sf_ShipThingMake", "'" + mDatabase->escapeString(name) + "'"); }

// What a function of the database makes in his inventory, which it is given first.
void SpaceManager::_handOver(PlayerObject* player, const std::string& function, const std::string& what, bool found)
{
    if(!player->getInventory())
    {
        return;
    }
    Flyer* flyer = found ? _hostOf(player) : nullptr;
    TangibleObject* box = flyer && flyer->rooms ? dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(flyer->rooms->lootBox)) : nullptr;
    if(box && !box->checkCapacity(1))
    {
        _tellCrew(*flyer, OutOfBand("space/space_loot", "loot_box_full"));
        return;
    }
    if(!box && !player->getInventory()->checkCapacity(1, player, false))
    {
        gMessageLib->SendSystemMessage(OutOfBand("space/space_loot", "no_more_loot"), player);
        return;
    }
    const uint64 playerId = player->getId();
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT " + g + "." + function + "(" + std::to_string(box ? box->getId() : player->getInventory()->getId()) + ", " + what + ")", [this, playerId, g, what, inBox = box != nullptr] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        const uint64 thing = row && row->next() ? row->getUInt64(1) : 0;
        LOG(INFO) << "Player " << playerId << " gets " << thing << " (" << what << ")";
        if(!thing)
        {
            return;
        }
        if(inBox)
        {
            gObjectFactory->requestObject(ObjType_Tangible, TanGroup_Item, 0, this, thing);
        }
        mDatabase->executeAsyncSql("SELECT t.stf_file, t.stf_name FROM " + g + ".items i INNER JOIN " + g + ".item_types t ON t.id = i.item_type WHERE i.id = " + std::to_string(thing),
                                   [playerId, thing, inBox] (DatabaseResult* result) {
            std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
            if(!player || !player->getInventory() || !row || !row->next())
            {
                return;	// it is there when he comes back
            }
            if(!inBox) gObjectFactory->createIteminInventory(player->getInventory(), thing, TanGroup_Item);
            gMessageLib->SendSystemMessage(OutOfBand("space/space_loot", "looted_item_you", "", "", "", "", row->getString(1).c_str(), row->getString(2).c_str()), player);
        });
    });
}

//=============================================================================

void SpaceManager::_recharge(float seconds)
{
    auto recharge = [this, seconds] (ShipObject* ship) {
        const float front = ship->body().shield[0], back = ship->body().shield[1], energy = ship->body().capacitor, booster = ship->body().booster;
        if(ship->body().destroyed() || !common::rechargeShip(&ship->body(), seconds))
        {
            return;
        }
        if(front != ship->body().shield[0] || back != ship->body().shield[1])
        {
            _changed(ship, ShipChange_Shields);
        }
        if(energy != ship->body().capacitor)
        {
            _tellCrew(ship, ShipChange_Capacitor);
        }
        if(booster != ship->body().booster)
        {
            _tellCrew(ship, ShipChange_Booster);
        }
    };
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        if(flyer.ship->body().boosts)
        {
            if(!common::burnBooster(&flyer.ship->body(), seconds))
            {
                const bool empty = flyer.ship->body().booster <= 0;
                _setBooster(flyer, false);
                if(PlayerObject* pilot = _pilotOf(flyer))
                {
                    gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", empty ? "booster_energy_depleted" : "booster_disabled"), pilot);
                }
            }
            _tellCrew(flyer.ship, ShipChange_Booster);
        }
        recharge(flyer.ship);
    }
    for(auto& npc : mNpcs) recharge(npc.second.ship);
}

// His ship is a wreck: he is brought to the station with what can be made to fly again. His client begins the scene anew.
void SpaceManager::_rescue(Flyer& flyer)
{
    ShipObject* ship = flyer.ship;
    flyer.rescueAt = 0;
    flyer.strainUntil = flyer.pulseAt = flyer.blastAt = 0;
    common::resetShip(&ship->body());
    common::rescueShip(&ship->body());
    _mendInside(flyer);
    _comesIn(flyer);
    _saveShip(flyer);

    if(mStations.empty())
    {
        _toEntrance(flyer);
        return;
    }
    _toStation(flyer);
    _beginScene(flyer);
    _tellCrew(flyer, OutOfBand("space/space_interaction", "your_ship_esploded"));
}

bool SpaceManager::handleEscapePod(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    if(!_viewer(player))
    {
        return false;
    }
    auto tell = [player] (const char* key) { gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", key), player); };
    if(isGuest(player) && _hostOf(player)->rooms)
    {
        // only the hatch is for him, and it has no command
        tell("use_escape_hatch");
        return false;
    }
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    if(!strstr(words.getAnsi(), "yes"))
    {
        tell("say_yes");
        return false;
    }
    return _eject(player);
}

// A guest goes alone; whose ship it is goes with all of it.
bool SpaceManager::_eject(PlayerObject* player)
{
    Viewer* viewer = _viewer(player);
    if(!viewer)
    {
        return false;
    }
    if(viewer->ejectAt)
    {
        gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", "already_ejecting"), player);
        return false;
    }
    viewer->ejectAt = clockMs() + 30000;
    viewer->ejectSaid = 30;
    Flyer* flyer = _flyer(player);
    if(flyer && flyer->jump.zone && !flyer->jump.gone)
    {
        _abortJump(*flyer);
    }
    gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", "eject_in_30"), player);
    return true;
}
