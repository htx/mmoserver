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

#include "SpaceManager.h"

#include <algorithm>
#include <cmath>

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/rand.h"

#include "PlayerObject.h"
#include "ShipObject.h"

using common::Nebula;
using common::OutOfBand;

//=============================================================================
//
// Lightning in nebulas, and the pilots' command for there (docs/SPACE.md). Its numbers are the client's; where it strikes is reconstructed.
//

namespace {

// A lightning is told so long before it strikes, that all clients begin with it at once.
const uint64 kAhead = 700;
// It strikes that near a ship at most, and is that long to both sides of it.
const float kBeside = 450.0f, kShortest = 250.0f, kLongest = 700.0f;
// So far from its middle it still hits.
const float kThick = 4.0f;

float chance() { return (gRandom->getRand() % 10001) / 10000.0f; }
float between(float a, float b) { return a + (b - a) * chance(); }
glm::vec3 anywhere()
{
    for(;;)
    {
        const glm::vec3 way(between(-1, 1), between(-1, 1), between(-1, 1));
        const float length = glm::length(way);
        if(length > 0.1f && length <= 1) return way / length;
    }
}

}

//=============================================================================

void SpaceManager::_loadNebulas()
{
    std::stringstream sql;
    sql << "SELECT number, x, y, z, radius, strikes, seconds, min_damage, max_damage FROM " << mDatabase->galaxy() << ".space_nebulas WHERE zone = " << mZoneId << " ORDER BY number";
    mDatabase->executeAsyncSql(sql, [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            auto number = [&row] (int column) { return static_cast<float>(row->getDouble(column)); };
            Nebula nebula;
            nebula.number = row->getInt(1);
            nebula.place = glm::vec3(number(2), number(3), number(4));
            nebula.radius = number(5);
            nebula.strikes = number(6);
            nebula.seconds = number(7);
            nebula.minDamage = number(8);
            nebula.maxDamage = number(9);
            mNebulas.push_back(nebula);
        }
        LOG(INFO) << "Loaded " << mNebulas.size() << " nebulas";
    });
}

bool SpaceManager::_isInNebula(const glm::vec3& place) const
{
    return std::any_of(mNebulas.begin(), mNebulas.end(), [&place] (const Nebula& n) { return n.holds(place); });
}

//=============================================================================
//
// Lightning
//

// Each nebula has its lightnings beside the players in it, whoever that is: nobody else would see them.
void SpaceManager::_lightning(uint64 now, float seconds)
{
    for(const Nebula& nebula : mNebulas)
    {
        if(nebula.strikes <= 0 || chance() >= nebula.strikes * seconds)
        {
            continue;
        }
        std::vector<ShipObject*> inside;
        for(auto& f : mFlyers)
        {
            if(f.second.ready && f.second.canBeHit() && nebula.holds(f.second.ship->movement().place)) inside.push_back(f.second.ship);
        }
        if(inside.empty())
        {
            continue;
        }
        ShipObject* ship = inside[gRandom->getRand() % inside.size()];
        const glm::vec3 way = anywhere();
        glm::vec3 aside = glm::cross(way, anywhere());
        aside = glm::length(aside) > 0.01f ? glm::normalize(aside) : glm::vec3(0);
        const glm::vec3 beside = ship->movement().place + ship->movement().velocity * (kAhead / 1000.0f) + aside * between(0, kBeside);
        Lightning strike;
        strike.number = ++mLastLightning;
        strike.nebula = &nebula;
        strike.from = beside - way * between(kShortest, kLongest);
        strike.to = beside + way * between(kShortest, kLongest);
        strike.begins = now + kAhead;
        strike.ends = strike.begins + static_cast<uint64>(1000 * between(nebula.seconds / 2, nebula.seconds));
        _broadcast(ship->getId(), [&strike] (PlayerObject* player) {
            gMessageLib->sendNebulaLightning(strike.number, strike.nebula->number, static_cast<uint32>(strike.begins), static_cast<uint32>(strike.ends), strike.from, strike.to, player);
        });
        mLightning.push_back(strike);
    }

    for(Lightning& strike : mLightning)
    {
        if(strike.begins > now)
        {
            continue;
        }
        for(auto& f : mFlyers)
        {
            ShipObject* ship = f.second.ship;
            if(!f.second.ready || !f.second.canBeHit() || ship->body().destroyed() || strike.hit.count(ship->getId())
                || common::distanceToLine(ship->movement().place, strike.from, strike.to) > ship->radius() + kThick)
            {
                continue;
            }
            strike.hit.insert(ship->getId());
            Shot shot;
            shot.velocity = anywhere();
            shot.weapon.minDamage = strike.nebula->minDamage;
            shot.weapon.maxDamage = strike.nebula->maxDamage;
            shot.weapon.onShields = shot.weapon.onArmor = 1;
            shot.aimedAt = common::ShipSlot_None;
            shot.lightning = strike.number;
            _hit(ship, shot);
        }
    }
    mLightning.erase(std::remove_if(mLightning.begin(), mLightning.end(), [now] (const Lightning& l) { return l.ends <= now; }), mLightning.end());
}

// All around it that aren't friends; the ship itself takes its share.
void SpaceManager::_nebulaBlast(Flyer& flyer)
{
    ShipObject* ship = flyer.ship;
    PlayerObject* player = _player(flyer.blastBy);
    const float well = flyer.blast;
    flyer.blastAt = 0;
    auto say = [player] (const char* key) { if(player) gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", key), player); };
    if(flyer.isAway() || ship->body().disabled() || !_isInNebula(ship->movement().place))
    {
        say("nblast_unknown_failure");
        return;
    }
    if(well < 0 && well > common::kBadMiss)
    {
        say("nblast_skill_abort");
        return;
    }
    say(well < 0 ? "nblast_skill_abort_fail" : "nblast_execute");
    const common::NebulaBlast blast = common::makeNebulaBlast(&ship->body(), well);
    _tellCrew(ship, ShipChange_Capacitor);
    _broadcast(ship->getId(), [ship] (PlayerObject* other) { gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/space_command/cbt_nebulae_fire.cef", "", ship, other); });

    const glm::vec3 here = ship->movement().place;
    Shot shot;
    shot.shooter = ship->getId();
    shot.player = flyer.blastBy;
    shot.weapon.minDamage = shot.weapon.maxDamage = blast.damage;
    shot.weapon.onShields = shot.weapon.onArmor = 1;
    shot.aimedAt = common::ShipSlot_None;
    flyer.safeUntil = 0;
    std::vector<ShipObject*> near;
    for(auto& f : mFlyers)
    {
        ShipObject* other = f.second.ship;
        if(blast.damage > 0 && _canBeHitBy(f.second, ship->getId()) && !other->body().destroyed() && glm::distance(here, other->movement().place) < blast.reach + other->radius()) near.push_back(other);
    }
    for(auto& one : mNpcs)
    {
        ShipObject* other = one.second.ship;
        if(blast.damage > 0 && !one.second.goneAt && !(one.second.orders && one.second.orders->ward) && glm::distance(here, other->movement().place) < blast.reach + other->radius()) near.push_back(other);
    }
    for(ShipObject* other : near)
    {
        shot.velocity = other->movement().place - here;
        shot.velocity = glm::length(shot.velocity) > 0.1f ? glm::normalize(shot.velocity) : anywhere();
        _hit(other, shot);
    }
    LOG(INFO) << "The nebula blast of ship " << ship->getId() << " has " << blast.damage << " points, hits " << near.size() << " and costs it " << blast.own;
    if(blast.own > 0)
    {
        shot.player = 0;
        shot.velocity = anywhere();
        shot.weapon.minDamage = shot.weapon.maxDamage = blast.own;
        _hit(ship, shot);
    }
}
