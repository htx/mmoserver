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

    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT k.hull, k.hull AS max_hull, k.max_mass, k.chassis, k.model, k.name_file, k.name_key, k.radius, k.starter, k.hyperdrive, k.speed_share, k.turn_share, k.gain, k.brake, k.yaw_gain, k.pitch_gain, k.roll_gain, k.wing_speed, p.*, p.armor AS armor_now, p.hits AS hits_now, p.ammo AS ammo_most,"
        " cs.hit_weight, cs.targetable, c.ordnance, c.projectile, c.reach, c.speed AS bolt_speed FROM " + g + ".ship_kits k"
        " LEFT JOIN " + g + ".ship_kit_parts p ON p.kit = k.kit"
        " LEFT JOIN " + g + ".ship_chassis_slots cs ON cs.chassis = k.chassis AND cs.slot = p.slot"
        " LEFT JOIN " + g + ".ship_components c ON c.name = p.component"
        " WHERE k.kit = '" + mDatabase->escapeString(haunt.kit) + "' ORDER BY p.slot", [this, &haunt, due, kind] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        std::vector<ShipObject*> ships;
        for(int i = 0; i < due; ++i) ships.push_back(new ShipObject());
        while(row && row->next())
        {
            for(ShipObject* ship : ships) ship->addRow(row.get());
        }
        for(ShipObject* ship : ships)
        {
            if(ship->chassis().empty())
            {
                LOG(ERR) << "There is no kit " << haunt.kit << " (tables space_spawns, ship_kits)";
                delete ship;
                continue;
            }
            ship->setId(gWorldManager->getRandomNpId());
            ship->setNumber(_newNumber());
            ship->kind = kind->second.type;
            ship->side = kind->second.side;
            ShipMovement& movement = ship->movement();
            movement.number = ship->number();
            movement.place = inside(haunt.place + anywhere() * (haunt.radius * chance()));
            movement.rotation = common::turnNose(glm::quat(1, 0, 0, 0), anywhere(), 10);
            ship->mPosition = movement.place;
            ship->mDirection = movement.rotation;
            gWorldManager->addObject(ship, true);

            Npc& npc = mNpcs[ship->getId()];
            npc.ship = ship;
            npc.haunt = &haunt;
            npc.kind = &kind->second;
            npc.way = movement.place;
        }
    });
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
        if(flyer.ready && !flyer.isAway() && to < distance && (npc.kind->enemy == "all" || npc.kind->enemy == _sideOf(flyer.player)) && _mayJoin(npc, flyer))
        {
            nearest = &flyer;
            distance = to;
        }
    }
    return nearest;
}

bool SpaceManager::_mayJoin(const Npc& npc, const Flyer& flyer) const
{
    if(!npc.kind->attackers)
    {
        return true;
    }
    if(flyer.leftAloneUntil > clockMs())
    {
        return false;
    }
    const uint64 player = flyer.player->getId();
    return std::count_if(mNpcs.begin(), mNpcs.end(), [player] (const std::pair<const uint64, Npc>& n) {
        return n.second.enemy == player && !n.second.goneAt && (n.second.state == Npc::Attacks || n.second.state == Npc::Breaks);
    }) < npc.kind->attackers;
}

void SpaceManager::_think(Npc& npc, uint64 now, float seconds)
{
    ShipObject* ship = npc.ship;
    const glm::vec3 here = ship->movement().place;
    const float fromHome = glm::distance(here, npc.haunt->place);

    auto enemy = npc.enemy ? mFlyers.find(npc.enemy) : mFlyers.end();
    const bool there = enemy != mFlyers.end() && !enemy->second.isAway() && enemy->second.player->isConnected();
    if((npc.state == Npc::Attacks || npc.state == Npc::Breaks)
        && (!there || fromHome > kLeash || glm::distance(here, enemy->second.ship->movement().place) > kLost))
    {
        npc.state = Npc::Returns;
        npc.enemy = 0;
    }
    _setWings(ship, npc.state == Npc::Attacks || npc.state == Npc::Breaks);
    _ordnance(npc, npc.enemy && there ? enemy->second.ship : nullptr, now);

    switch(npc.state)
    {
    case Npc::Roams:
    case Npc::Returns:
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
        const ShipMovement& his = enemy->second.ship->movement();
        const ShipPart* weapon = nullptr;
        int slot = 0;
        for(const auto& p : ship->body().parts)
        {
            if(p.second.works() && p.second.isGun())
            {
                slot = p.first;
                weapon = &p.second;
                break;
            }
        }
        const float to = glm::distance(here, his.place);
        if(to < kTooNear || !weapon)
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
        if(to < kFireFrom && std::acos(glm::clamp(glm::dot(way, nose), -1.0f, 1.0f)) < kAim && ship->body().capacitor >= weapon->shotEnergy
            && now - npc.fired >= weapon->shotSeconds * 1000)
        {
            npc.fired = now;
            _shoot(ship, 0, slot, here + nose * ship->radius(), glm::normalize(way + anywhere() * (npc.kind->spread * chance())), common::ShipSlot_None, 0);
        }
        break;
    }
    }
}

void SpaceManager::_npcs(uint64 now, float seconds)
{
    if(mFlyers.empty())
    {
        return;	// nobody is here to see them
    }
    for(auto& haunt : mHaunts)
    {
        _spawn(*haunt);
    }

    std::vector<uint64> gone;
    for(auto& n : mNpcs)
    {
        Npc& npc = n.second;
        if(npc.goneAt)
        {
            if(npc.goneAt <= now)
            {
                gone.push_back(n.first);
            }
            continue;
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
    for(uint64 id : gone)
    {
        Npc npc = mNpcs[id];
        mNpcs.erase(id);
        npc.haunt->due.push_back(now + npc.haunt->respawnSeconds * 1000ull);
        _removeShip(npc.ship);
    }
}

void SpaceManager::_removeShip(ShipObject* ship)
{
    const uint64 id = ship->getId();
    for(auto& flyer : mFlyers)
    {
        if(flyer.second.knows.erase(id))
        {
            gMessageLib->sendDestroyObject(id, flyer.second.player);
        }
    }
    gWorldManager->eraseObject(id);
}

//=============================================================================
//
// Shots. Everybody tells what he fires; whether it hits is the zone's to say. A bolt flies straight and is looked at as
// often as the zone goes round.
//

void SpaceManager::_processBolt(Message* message, DispatchClient* client)
{
    Flyer* flyer = _flyer(gWorldManager->getPlayerByAccId(client->getAccountId()));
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
    if(weapon && weapon->ordnance && !ship->body().disabled())
    {
        // the same message for all that a ship fires
        if(weapon->ordnance == ShipPart::Missiles)
        {
            _fireMissile(*flyer, slot, bolt.aimedAt, now);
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
    if(ship->body().capacitor < weapon->shotEnergy)
    {
        gMessageLib->sendShipChange(ship, ShipChange_Capacitor, flyer->player);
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
    _shoot(ship, flyer->player->getId(), slot, bolt.place, glm::normalize(bolt.way), bolt.aimedAt, static_cast<uint32>(now) - bolt.time > 60000 ? 0 : late);
}

void SpaceManager::_shoot(ShipObject* ship, uint64 player, int slot, const glm::vec3& from, const glm::vec3& way, int aimedAt, float late)
{
    const ShipPart& weapon = *ship->body().part(slot);
    ship->body().capacitor -= weapon.shotEnergy;
    if(ship->pilot())
    {
        gMessageLib->sendShipChange(ship, ShipChange_Capacitor, ship->pilot());
    }

    Shot shot;
    shot.velocity = way * weapon.boltSpeed;
    shot.place = from + shot.velocity * late;
    shot.left = weapon.boltSpeed > 0 ? weapon.reach / weapon.boltSpeed - late : 0;
    shot.shooter = ship->getId();
    shot.player = player;
    shot.weapon = weapon;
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
            // players don't hit each other yet, and pirates only players
            const bool his = ship->pilot() != nullptr;
            const Flyer* flyer = his ? _flyer(ship->pilot()) : nullptr;
            if(ship->getId() == shot.shooter || his == (shot.player != 0) || ship->body().destroyed() || ship->voice() || (flyer && flyer->isAway()))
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
    const float damage = between(shot.weapon.minDamage, shot.weapon.maxDamage);
    const auto effects = common::hitShip(&ship->body(), shot.weapon, damage, back, shot.aimedAt, chance());

    const glm::vec3 from = glm::inverse(turned) * (-way * ship->radius());
    bool shields = false, parts = false;
    for(const common::ShipHitEffect& effect : effects)
    {
        shields = shields || effect.what == common::ShipHitEffect::Shield;
        parts = parts || effect.what != common::ShipHitEffect::Shield;
        _broadcast(ship->getId(), [&] (PlayerObject* player) { gMessageLib->sendShipHit(ship->getId(), effect, from, player); });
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
        if(flyer && ship->body().destroyed() && !flyer->rescueAt)
        {
            LOG(INFO) << "The ship of player " << flyer->player->getId() << " is destroyed";
            _broadcast(ship->getId(), [ship] (PlayerObject* player) { gMessageLib->sendDestroyShip(ship->getId(), player); });
            flyer->rescueAt = clockMs() + kRescue;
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
    if(ship->body().destroyed())
    {
        _destroyed(npc);
        return;
    }
    if(npc.state != Npc::Attacks && npc.state != Npc::Breaks)
    {
        npc.enemy = shot.player;
        npc.state = Npc::Attacks;
        // his friends have seen it
        auto shooter = mFlyers.find(shot.player);
        for(auto& other : mNpcs)
        {
            if(other.second.haunt == npc.haunt && !other.second.goneAt && other.second.state == Npc::Roams && shooter != mFlyers.end() && _mayJoin(other.second, shooter->second))
            {
                other.second.enemy = shot.player;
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

    float all = 0, most = 0;
    uint64 best = 0;
    for(const auto& one : npc.hurtBy)
    {
        all += one.second;
        if(one.second > most)
        {
            most = one.second;
            best = one.first;
        }
    }
    for(const auto& one : npc.hurtBy)
    {
        auto flyer = mFlyers.find(one.first);
        const int experience = static_cast<int>(npc.kind->experience * one.second / all);
        if(flyer != mFlyers.end() && experience > 0)
        {
            gSkillManager->addExperience(XpType_space_combat_general, experience, flyer->second.player, false);
        }
    }
    auto winner = mFlyers.find(best);
    if(winner != mFlyers.end())
    {
        winner->second.leftAloneUntil = clockMs() + npc.kind->pause;
    }
    const int credits = static_cast<int>(between(static_cast<float>(npc.kind->minCredits), static_cast<float>(npc.kind->maxCredits)));
    if(winner != mFlyers.end() && credits > 0 && winner->second.player->getInventory())
    {
        winner->second.player->getInventory()->updateCredits(credits);
        gMessageLib->SendSystemMessage(OutOfBand("space/space_loot", "looted_credits_you", 0, 0, 0, credits), winner->second.player);
    }
    if(winner != mFlyers.end() && chance() * 100 < npc.kind->partPercent)
    {
        _findPart(winner->second.player, std::min(10, npc.kind->partLevel + (chance() < 0.5f ? 0 : 1)));
    }
}

// A part from a wreck, into the inventory of the pilot who has done most to it.
void SpaceManager::_findPart(PlayerObject* player, int level)
{
    if(!player->getInventory() || !player->getInventory()->checkCapacity(1, player, false))
    {
        gMessageLib->SendSystemMessage(OutOfBand("space/space_loot", "no_more_loot"), player);
        return;
    }
    const uint64 playerId = player->getId();
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT " + g + ".sf_ShipPartFound(" + std::to_string(player->getInventory()->getId()) + ", " + std::to_string(level) + ")", [this, playerId, g, level] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        const uint64 thing = row && row->next() ? row->getUInt64(1) : 0;
        LOG(INFO) << "Player " << playerId << " finds part " << thing << " of level " << level;
        if(!thing)
        {
            return;
        }
        mDatabase->executeAsyncSql("SELECT t.stf_file, t.stf_name FROM " + g + ".items i INNER JOIN " + g + ".item_types t ON t.id = i.item_type WHERE i.id = " + std::to_string(thing),
                                   [playerId, thing] (DatabaseResult* result) {
            std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
            if(!player || !player->getInventory() || !row || !row->next())
            {
                return;	// it is there when he comes back
            }
            gObjectFactory->createIteminInventory(player->getInventory(), thing, TanGroup_Item);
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
        if(ship->pilot() && energy != ship->body().capacitor)
        {
            gMessageLib->sendShipChange(ship, ShipChange_Capacitor, ship->pilot());
        }
        if(ship->pilot() && booster != ship->body().booster)
        {
            gMessageLib->sendShipChange(ship, ShipChange_Booster, ship->pilot());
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
                gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", empty ? "booster_energy_depleted" : "booster_disabled"), flyer.player);
            }
            gMessageLib->sendShipChange(flyer.ship, ShipChange_Booster, flyer.player);
        }
        recharge(flyer.ship);
    }
    for(auto& npc : mNpcs) recharge(npc.second.ship);
}

// His ship is a wreck: he is brought to the station with what can be made to fly again. His client begins the scene anew.
void SpaceManager::_rescue(Flyer& flyer)
{
    ShipObject* ship = flyer.ship;
    PlayerObject* player = flyer.player;
    flyer.rescueAt = 0;
    common::rescueShip(&ship->body());
    _saveShip(flyer);

    _toStation(flyer);
    _beginScene(flyer);
    gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", "your_ship_esploded"), player);
}

bool SpaceManager::handleEscapePod(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Flyer* flyer = _flyer(player);
    if(!flyer)
    {
        return false;
    }
    auto tell = [player] (const char* key) { gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", key), player); };
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    if(!strstr(words.getAnsi(), "yes"))
    {
        tell("say_yes");
        return false;
    }
    if(flyer->ejectAt)
    {
        tell("already_ejecting");
        return false;
    }
    flyer->ejectAt = clockMs() + 30000;
    if(flyer->jump.zone && !flyer->jump.gone)
    {
        _abortJump(*flyer);
    }
    flyer->ejectSaid = 30;
    tell("eject_in_30");
    return true;
}
