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
#include "NetworkManager/Message.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "ContainerManager.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "ShipObject.h"
#include "Trade.h"
#include "WorldManager.h"

using common::MissileKind;
using common::OutOfBand;
using common::ShipPart;

//=============================================================================
//
// Missiles, what is thrown at them, boosters and wings (docs/SPACE.md). The client holds its target until the launcher has it and says then
// that it fires, with the message of all other weapons; the zone says that a missile flies and for how long, and what became of it.
//

namespace {

// Such a share of the time a client needs to have its target the zone asks for as well: it hears of the target a little later than the pilot sees it.
const float kLockShare = 0.6f;
// So many degrees more than the client's cone: the ship has turned since it was last heard of.
const float kLockSlack = 20.0f;
// Until a booster can be lit again.
const uint64 kBoosterRests = 5000;

float chance() { return (gRandom->getRand() % 10001) / 10000.0f; }
float between(float a, float b) { return a + (b - a) * chance(); }
uint64 clockMs() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }
OutOfBand say(const char* key) { return OutOfBand("space/space_interaction", key); }

float degreesOffNose(ShipObject* ship, const glm::vec3& at)
{
    const glm::vec3 to = at - ship->movement().place;
    const float far = glm::length(to);
    return far < 1 ? 0 : glm::degrees(std::acos(glm::clamp(glm::dot(common::noseOf(ship->movement().rotation), to / far), -1.0f, 1.0f)));
}

// So far away it can be launched: the launcher's own number, or what the missile can do.
float launchReach(const ShipPart& launcher, const MissileKind& kind) { return launcher.reach > 0 ? std::min(launcher.reach, kind.reach()) : kind.reach(); }

}  // namespace

//=============================================================================

void SpaceManager::_loadOrdnance()
{
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT model, launcher, on_shields, on_armor FROM " + g + ".ship_ammunition", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mAmmunition[row->getString("model").c_str()] = Ammunition{row->getString("launcher").c_str(), static_cast<float>(row->getDouble("on_shields")), static_cast<float>(row->getDouble("on_armor"))};
        }
    });
    mDatabase->executeAsyncSql("SELECT id, min_seconds, max_seconds, speed, counter_factor, lock_seconds, lock_angle, difficulty FROM " + g + ".ship_missiles", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            auto number = [&row] (const char* column) { return static_cast<float>(row->getDouble(column)); };
            MissileKind& kind = mMissileKinds[row->getInt("id")];
            kind.minSeconds		= number("min_seconds");
            kind.maxSeconds		= number("max_seconds");
            kind.speed			= number("speed");
            kind.counterFactor	= number("counter_factor");
            kind.lockSeconds	= number("lock_seconds");
            kind.lockAngle		= number("lock_angle");
            kind.difficulty		= number("difficulty");
        }
        if(mMissileKinds.empty())
        {
            LOG(WARNING) << "No missiles (migration 297)";
        }
    });
}

const SpaceManager::Ammunition* SpaceManager::ammunitionOf(Object* thing) const
{
    auto it = thing ? mAmmunition.find(thing->getModelString().getAnsi()) : mAmmunition.end();
    return it == mAmmunition.end() ? nullptr : &it->second;
}

// "<ship> <slot> <pack>", at the terminal where the ship stands. What was left in the launcher is lost ("Piloting Tips for Beginners", SWG wiki); a full
// one is left alone.
bool SpaceManager::handleLoad(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    unsigned long long shipId = 0, packId = 0;
    int slot = -1;
    if(!player || mInSpace || sscanf(words.getAnsi(), "%llu %d %llu", &shipId, &slot, &packId) != 3)
    {
        return false;
    }
    ShipDevice* device = _shipToChange(player, target, shipId);
    if(!device)
    {
        return false;
    }
    ShipObject* ship = device->ship();
    auto refuse = [player] (const char* key) { gMessageLib->SendSystemMessage(say(key), player); return false; };

    Inventory* inventory = player->getInventory();
    TangibleObject* pack = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(packId));
    if(!inventory || !pack || pack->getParentId() != inventory->getId() || player->getTrade()->isOffered(pack))
    {
        gMessageLib->SendSystemMessage(L"That has to be in your inventory.", player);
        return false;
    }
    const Ammunition* ammunition = ammunitionOf(pack);
    if(!ammunition)
    {
        return refuse("not_ammo");
    }
    const ShipPart* launcher = ship->body().part(slot);
    if(!launcher || launcher->name != ammunition->launcher)
    {
        return refuse("no_ammo_allowed");
    }
    const bool missiles = launcher->ordnance == ShipPart::Missiles;
    if(launcher->ammo > 0 && launcher->ammo >= launcher->maxAmmo)
    {
        return refuse(missiles ? "missile_full_no_reload" : "countermeasure_full_no_reload");
    }

    const std::string file = pack->getNameFile().getAnsi(), name = pack->getName().getAnsi();
    const uint64 rounds = _askParts("sf_ShipAmmoLoad(" + std::to_string(shipId) + ", " + std::to_string(slot) + ", " + std::to_string(packId) + ", " + std::to_string(inventory->getId()) + ")");
    if(!rounds)
    {
        LOG(ERR) << "Player " << player->getId() << " couldn't load " << packId << " into slot " << slot << " of ship " << shipId;
        gMessageLib->SendSystemMessage(L"Nothing has been changed. Please try again later.", player);
        return false;
    }
    LOG(INFO) << "Player " << player->getId() << " loads " << rounds << " of " << name << " into slot " << slot << " of ship " << shipId;
    gContainerManager->removeObject(pack, inventory);
    gWorldManager->destroyObject(pack);
    _partChanged(player, ship, slot);
    gMessageLib->SendSystemMessage(OutOfBand("space/space_interaction", missiles ? "reloaded_x_missile_ammo" : "reloaded_x_countermeasure_ammo", "", "", "", "", file, name, static_cast<int32>(rounds)), player);
    return true;
}

//=============================================================================

ShipObject* SpaceManager::_shipById(uint64 id)
{
    auto npc = mNpcs.find(id);
    if(npc != mNpcs.end())
    {
        return npc->second.goneAt ? nullptr : npc->second.ship;
    }
    for(auto& f : mFlyers)
    {
        if(f.second.ship->getId() == id)
        {
            return !f.second.canBeHit() || f.second.ship->body().destroyed() ? nullptr : f.second.ship;
        }
    }
    return nullptr;
}

// His client has had its target long enough, as it sees it; what the zone can see of that it looks at, too.
void SpaceManager::_fireMissile(Flyer& flyer, PlayerObject* player, int slot, int aimedAt, uint64 now)
{
    ShipObject* ship = flyer.ship;
    const ShipPart& launcher = *ship->body().part(slot);
    auto refuse = [player] (const char* key) { gMessageLib->SendSystemMessage(say(key), player); };
    if(!launcher.works())
    {
        return refuse("wpn_fire_fail_disabled");
    }
    if(launcher.ammo <= 0)
    {
        return refuse("wpn_fire_fail_ammo");
    }
    auto kind = mMissileKinds.find(launcher.ammoKind);
    if(kind == mMissileKinds.end() || now - flyer.fired[slot] < launcher.shotSeconds * 1000 * 0.9f)
    {
        return;
    }
    if(ship->target() == ship->getId())
    {
        return refuse("wpn_fire_fail_missile_self");
    }
    ShipObject* target = _shipById(ship->target());
    const Flyer* his = target && target->pilot() ? _flyer(target->pilot()) : nullptr;
    if(!target || (target->pilot() && !(his && _mayFight(flyer, *his))))
    {
        return refuse("wpn_fire_fail_missile_target");
    }
    if(glm::distance(ship->movement().place, target->movement().place) > launchReach(launcher, kind->second) + target->radius())
    {
        return refuse("wpn_fire_fail_missile_range");
    }
    if(now - flyer.targetSince < kind->second.lockSeconds * 1000 * kLockShare || degreesOffNose(ship, target->movement().place) > kind->second.lockAngle + kLockSlack)
    {
        return refuse("wpn_fire_fail_missile_acquire");
    }
    flyer.fired[slot] = now;
    _launch(ship, player->getId(), target, slot, aimedAt);
}

void SpaceManager::_launch(ShipObject* ship, uint64 player, ShipObject* target, int slot, int aimedAt)
{
    ShipPart& launcher = ship->body().parts[slot];
    --launcher.ammo;
    _tellCrew(ship, ShipChange_Ammunition);

    Missile missile;
    missile.id		= ++mLastMissile;
    missile.shooter	= ship->getId();
    missile.target	= target->getId();
    missile.player	= player;
    missile.weapon	= launcher;
    missile.kind	= mMissileKinds[launcher.ammoKind];
    missile.from	= ship->movement().place;
    missile.aimedAt	= aimedAt;
    // the clients take whole seconds
    const uint32 seconds = std::max(1u, static_cast<uint32>(std::lround(common::missileSeconds(missile.kind, missile.from, target->movement().place, target->movement().velocity))));
    missile.arrives = clockMs() + seconds * 1000;
    mMissiles.push_back(missile);
    LOG(INFO) << "Missile " << missile.id << " of kind " << launcher.ammoKind << " from ship " << missile.shooter << " at " << missile.target << ", " << seconds << " s, " << launcher.ammo << " left";

    _forEachViewer([&] (Viewer& other) {
        if(other.player->isConnected() && (other.knows.count(missile.shooter) || other.knows.count(missile.target)))
        {
            gMessageLib->sendMissile(missile.id, missile.shooter, missile.target, missile.from, target->movement().place, seconds, launcher, slot - common::ShipSlot_Weapon0, aimedAt, other.player);
        }
    });

    auto npc = mNpcs.find(target->getId());
    if(npc != mNpcs.end() && chance() * 100 < npc->second.kind->counterPercent)
    {
        npc->second.throwsAt = clockMs() + static_cast<uint64>(between(500, seconds * 600.0f));
    }
}

// Everything that is after this ship gets one chance to lose it.
void SpaceManager::_throw(ShipObject* ship, int slot)
{
    ShipPart& launcher = ship->body().parts[slot];
    --launcher.ammo;
    _tellCrew(ship, ShipChange_Ammunition);
    const uint64 id = ship->getId();
    const uint32 kind = static_cast<uint32>(launcher.ammoKind);
    _broadcast(id, [id, kind] (PlayerObject* player) { gMessageLib->sendMissileEnd(0, id, kind, ShipMissileEnd_Thrown, player); });

    std::vector<Missile> flying;
    flying.swap(mMissiles);
    for(const Missile& missile : flying)
    {
        const float effectiveness = between(launcher.minDamage, launcher.maxDamage);
        if(missile.target != id || !common::isMissileCountered(missile.kind, effectiveness))
        {
            mMissiles.push_back(missile);
            continue;
        }
        LOG(INFO) << "Missile " << missile.id << " is thrown off by a countermeasure of ship " << id;
        _missileEnds(missile, id, launcher.ammoKind, ShipMissileEnd_Countered);
    }
}

void SpaceManager::_missileEnds(const Missile& missile, uint64 thrower, int countermeasure, ShipMissileEnd what)
{
    _forEachViewer([&] (Viewer& viewer) {
        // also who has lost sight of both meanwhile: his client would keep it
        if(viewer.player->isConnected())
        {
            gMessageLib->sendMissileEnd(missile.id, thrower, static_cast<uint32>(countermeasure), what, viewer.player);
        }
    });
}

void SpaceManager::_missiles(uint64 now)
{
    std::vector<Missile> flying;
    flying.swap(mMissiles);
    for(const Missile& missile : flying)
    {
        if(missile.arrives > now)
        {
            mMissiles.push_back(missile);
            continue;
        }
        ShipObject* target = _shipById(missile.target);
        const Flyer* his = target && target->pilot() ? _flyer(target->pilot()) : nullptr;
        if(!target || (missile.player && target->pilot() && !(his && _canBeHitBy(*his, missile.shooter))) || !common::missileArrives(missile.kind, missile.from, target->movement().place, target->radius()))
        {
            _missileEnds(missile, 0, 0, ShipMissileEnd_Lost);
            continue;
        }
        _missileEnds(missile, 0, 0, ShipMissileEnd_Hit);

        Shot shot;
        const glm::vec3 way = target->movement().place - missile.from;
        shot.velocity	= (glm::length(way) > 1 ? glm::normalize(way) : glm::vec3(0, 0, 1)) * missile.kind.speed;
        shot.place		= target->movement().place;
        shot.shooter	= missile.shooter;
        shot.player		= missile.player;
        shot.weapon		= missile.weapon;
        shot.aimedAt	= missile.aimedAt;
        _hit(target, shot);
    }
}

// What an NPC does with its launchers, whatever else it is doing.
void SpaceManager::_ordnance(Npc& npc, ShipObject* enemy, uint64 now)
{
    ShipObject* ship = npc.ship;
    const bool throws = npc.throwsAt && npc.throwsAt <= now;
    if(throws)
    {
        npc.throwsAt = 0;
    }
    if(ship->body().disabled())
    {
        return;
    }
    for(const auto& p : ship->body().parts)
    {
        const ShipPart& launcher = p.second;
        if(!launcher.ordnance || !launcher.works() || launcher.ammo <= 0)
        {
            continue;
        }
        if(launcher.ordnance == ShipPart::Countermeasures)
        {
            if(throws && now - npc.thrown >= launcher.shotSeconds * 1000)
            {
                npc.thrown = now;
                _throw(ship, p.first);
            }
            continue;
        }
        auto kind = mMissileKinds.find(launcher.ammoKind);
        if(!enemy || kind == mMissileKinds.end() || glm::distance(ship->movement().place, enemy->movement().place) > launchReach(launcher, kind->second)
            || degreesOffNose(ship, enemy->movement().place) > kind->second.lockAngle)
        {
            npc.lockedSince = 0;
            continue;
        }
        if(!npc.lockedSince)
        {
            npc.lockedSince = now;
        }
        if(now - npc.lockedSince >= kind->second.lockSeconds * 1000 && now - npc.launched >= launcher.shotSeconds * 1000)
        {
            npc.launched = now;
            npc.lockedSince = 0;
            _launch(ship, 0, enemy, p.first, common::ShipSlot_None);
        }
    }
}

//=============================================================================

void SpaceManager::_setBooster(Flyer& flyer, bool on)
{
    flyer.ship->body().boosts = on;
    if(!on)
    {
        flyer.boosterOffAt = clockMs();
    }
    _changed(flyer.ship, ShipChange_Switched);
    _changed(flyer.ship, ShipChange_Flight);
}

bool SpaceManager::handleBooster(Object* object, bool on)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Flyer* flyer = _hostOf(player);
    if(!flyer || flyer->isAway())
    {
        return false;
    }
    if(_pilotOf(*flyer) != player)
    {
        gMessageLib->SendSystemMessage(say("booster_pilot_only"), player);
        return false;
    }
    const common::ShipBody& body = flyer->ship->body();
    if(body.boosts || !on)
    {
        if(body.boosts && !on)
        {
            _setBooster(*flyer, false);
        }
        return true;
    }
    const char* key = !body.part(common::ShipSlot_Booster) ? "no_booster" : !body.works(common::ShipSlot_Booster) || body.disabled() ? "booster_disabled"
        : clockMs() - flyer->boosterOffAt < kBoosterRests ? "booster_not_ready" : !common::canBoost(body) ? "booster_low_energy" : nullptr;
    if(key)
    {
        gMessageLib->SendSystemMessage(say(key), player);
        return false;
    }
    _setBooster(*flyer, true);
    return true;
}

void SpaceManager::_setWings(ShipObject* ship, bool open)
{
    if(!ship->hasWings() || ship->areWingsOpen() == open)
    {
        return;
    }
    ship->openWings(open);
    _changed(ship, ShipChange_Wings);
    _changed(ship, ShipChange_Flight);
}

bool SpaceManager::handleWings(Object* object, bool open)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Flyer* flyer = _flownBy(player);
    if(!flyer || flyer->isAway())
    {
        return false;
    }
    if(!flyer->ship->hasWings())
    {
        // the client has no words for it
        gMessageLib->SendSystemMessage(L"Your ship has no wings that open.", player);
        return false;
    }
    _setWings(flyer->ship, open);
    return true;
}
