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

#include <cppconn/resultset.h>

#include "Common/Hyperspace.h"
#include "Common/ShipFlight.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "PlayerObject.h"
#include "ShipObject.h"
#include "SpatialIndexManager.h"
#include "WorldManager.h"

// Hyperspace: from one point of the client's galaxy map to another, in this system or in another one (docs/SPACE.md, "Hyperspace").

using common::OutOfBand;

namespace {

// Until the drive can be used again, after a jump and after one that was aborted: 40 seconds ("Pilot command", SWG wiki).
const uint64 kRecharge = 40000;
// How far from the point he comes out, each way, and how near he already is there: our own choice; about as recorded.
const int kOff = 250;
const float kThere = 600.0f;

uint64 clockMs() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }
OutOfBand say(const char* key) { return OutOfBand("space/space_interaction", key); }

}  // namespace

//=============================================================================

void SpaceManager::_loadPoints()
{
    const std::string g = mDatabase->galaxy();
    mDatabase->executeAsyncSql("SELECT h.name, p.planet_id, p.name, h.x, h.y, h.z FROM " + g + ".hyperspace_points h INNER JOIN " + g + ".planet p ON p.name = h.scene", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mPoints[row->getString(1).c_str()] = Point{row->getUInt(2), row->getString(3).c_str(), glm::vec3(row->getDouble(4), row->getDouble(5), row->getDouble(6))};
        }
        LOG(INFO) << "Loaded " << mPoints.size() << " hyperspace points";
    });
    mDatabase->executeAsyncSql("SELECT name, planet_id FROM " + g + ".planet WHERE name LIKE 'space%'", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mSystems[row->getString(1).c_str()] = row->getUInt(2);
        }
    });
    mDatabase->executeAsyncSql("SELECT zone, side FROM " + g + ".space_stations WHERE lands_on = " + std::to_string(mZoneId) + " AND zone <> lands_on ORDER BY id", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mEntrances.push_back(Entrance{row->getUInt(1), row->getString(2).c_str()});
        }
    });
}

//=============================================================================

// "space_naboo_0": the client's map says it, or the player himself.
bool SpaceManager::handleHyperspace(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Flyer* flyer = _flownBy(player);
    if(!flyer || flyer->rescueAt)
    {
        return false;
    }
    auto refuse = [player] (const OutOfBand& why) { gMessageLib->SendSystemMessage(why, player); return false; };

    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    char name[64] = "";
    sscanf(words.getAnsi(), "%63s", name);

    if(!flyer->ship->hasHyperdrive())
    {
        return refuse(say("no_hyperdrive"));
    }
    if(flyer->jump.zone)
    {
        return refuse(say("hyperspace_in_progress"));
    }
    if(flyer->ejectAt)
    {
        return false;	// the escape pod counts already
    }
    if(flyer->ship->body().disabled())
    {
        return refuse(say("no_hyperspace_ship_damaged"));
    }
    const uint64 now = clockMs();
    if(flyer->driveReadyAt > now)
    {
        return refuse(OutOfBand("space/space_interaction", "hyperspace_not_ready", 0, 0, 0, static_cast<int32>((flyer->driveReadyAt - now + 999) / 1000)));
    }
    auto point = mPoints.find(name);
    if(point == mPoints.end())
    {
        return refuse(OutOfBand("shared_hyperspace", "not_cleared_for_point"));
    }
    if(point->second.zone == mZoneId && glm::distance(point->second.place, flyer->ship->movement().place) < kThere)
    {
        return refuse(OutOfBand("shared_hyperspace", "already_at_point"));
    }

    LOG(INFO) << "Player " << player->getId() << " wants to jump to " << name;
    _beginJump(*flyer, point->second);
    return true;
}

void SpaceManager::_beginJump(Flyer& flyer, const Point& point)
{
    Jump& jump = flyer.jump;
    jump = Jump();
    jump.zone = point.zone;
    jump.scene = point.scene;
    jump.point = point.place;
    if(jump.zone == mZoneId)
    {
        jump.begunAt = clockMs();
        return;
    }
    // whether there is anybody: the connection server knows (_jumpAnswered)
    jump.asks = true;
    gMessageLib->sendClusterZoneTransferRequestByPosition(flyer.player, glm::vec3(0), jump.zone);
}

// For a system that isn't on the galaxy map: somebody opens the way there for him, and his ship needs no drive.
bool SpaceManager::openJump(PlayerObject* player, const std::string& scene, const glm::vec3& place)
{
    Flyer* flyer = _flownBy(player);
    auto zone = mSystems.find(scene);
    if(!flyer || zone == mSystems.end() || flyer->rescueAt || flyer->ejectAt || flyer->jump.zone || flyer->ship->body().disabled())
    {
        return false;
    }
    LOG(INFO) << "Player " << player->getId() << " is let through to " << scene;
    _beginJump(*flyer, Point{zone->second, scene, place});
    return true;
}

// From a system without a station a wreck is brought to the one it has come from.
void SpaceManager::_toEntrance(Flyer& flyer)
{
    const std::string side = _sideOf(flyer.player);
    const Entrance* way = nullptr;
    for(const Entrance& entrance : mEntrances)
    {
        if(!way || entrance.side == (side.empty() ? "neutral" : side)) way = &entrance;
    }
    _tellCrew(flyer, OutOfBand("space/space_interaction", "your_ship_esploded"));
    _stand(flyer, flyer.ship->movement().place, common::noseOf(flyer.ship->movement().rotation));
    if(!way)
    {
        _beginScene(flyer);
        return;
    }
    Jump& jump = flyer.jump;
    jump = Jump();
    jump.zone = way->zone;
    jump.begunAt = clockMs();
    jump.gone = jump.asks = jump.isRescue = true;
    _hide(flyer, false);
    gMessageLib->sendClusterZoneTransferRequestByPosition(flyer.player, glm::vec3(0), jump.zone);
}

bool SpaceManager::handleAbortHyperspace(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* properties)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Flyer* flyer = _flownBy(player);
    if(!flyer)
    {
        return false;
    }
    if(!flyer->jump.begunAt || flyer->jump.gone)
    {
        gMessageLib->SendSystemMessage(say("not_hyperspacing"), player);
        return false;
    }
    _abortJump(*flyer);
    return true;
}

//=============================================================================

// He stays. From "5" on his client has turned the ship and lets him do nothing, and only gives that back with a new scene.
void SpaceManager::_abortJump(Flyer& flyer)
{
    const bool isLocked = flyer.jump.said >= common::HyperspaceStep_Ready;
    flyer.jump = Jump();
    flyer.driveReadyAt = clockMs() + kRecharge;
    if(isLocked && !flyer.rescueAt)
    {
        _stand(flyer, flyer.ship->movement().place, common::noseOf(flyer.ship->movement().rotation));
        _beginScene(flyer);
    }
    _tellCrew(flyer, say("hyperspace_aborted"));
}

// Every step of everybody who is on his way.
void SpaceManager::_jumps(uint64 now)
{
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        if(flyer.driveReadyAt && flyer.driveReadyAt <= now)
        {
            flyer.driveReadyAt = 0;
            _tellCrew(flyer, say("hyperdrive_recharged"));
        }
        Jump& jump = flyer.jump;
        if(!jump.begunAt || jump.asks)
        {
            continue;
        }
        if(!flyer.player->isConnected())
        {
            // he stays here, or is on his way: on the other side when he comes back
            if(!jump.gone)
            {
                jump = Jump();
            }
            continue;
        }
        PlayerObject* pilot = _pilotOf(flyer);
        if(!jump.gone && (flyer.rescueAt || flyer.ship->body().disabled() || !pilot))
        {
            _abortJump(flyer);
            continue;
        }
        if(!jump.gone && jump.said == common::HyperspaceStep_Gone - 1 && jump.zone != mZoneId)
        {
            // everybody aboard has to be able to leave this zone
            const std::vector<PlayerObject*> guests = _guestsOf(f.first);
            if(_isBusy(flyer.player) || std::any_of(guests.begin(), guests.end(), [this] (PlayerObject* guest) { return _isBusy(guest); }))
            {
                gMessageLib->SendSystemMessage(L"Somebody aboard has something to finish first.", pilot);
                _abortJump(flyer);
                continue;
            }
        }

        const uint64 since = now - jump.begunAt;
        while(jump.said < common::hyperspaceStep(since))
        {
            static const char* const kSaid[] = {"hyperspace_route_begin", "hyperspace_route_calculation_1", "hyperspace_route_calculation_2", "hyperspace_route_calculation_3",
                "hyperspace_route_calculation_4", "hyperspace_route_calculation_5", "hyperspace_route_calculation_6", "hyperspace_route_calculation_7", "hyperspace_route_calculation_8"};
            ++jump.said;
            _tellCrew(flyer, say(kSaid[jump.said]));
            if(jump.said == common::HyperspaceStep_Ready)
            {
                gMessageLib->sendHyperspace(jump.scene, jump.point, false, pilot);
            }
            else if(jump.said == common::HyperspaceStep_Gone)
            {
                auto off = [] () { return static_cast<float>(gRandom->getRand() % (2 * kOff + 1) - kOff); };
                const float edge = common::kSpaceEdge - 200;
                jump.exit = glm::clamp(jump.point + glm::vec3(off(), off(), off()), glm::vec3(-edge), glm::vec3(edge));
                jump.gone = true;
                _forEachAboard(flyer, [&jump] (Viewer& viewer) { gMessageLib->sendHyperspace(jump.scene, jump.exit, true, viewer.player); });
                _hide(flyer, true);
            }
        }
        if(!common::isThroughHyperspace(since))
        {
            continue;
        }
        if(jump.zone != mZoneId)
        {
            jump.asks = true;
            gMessageLib->sendClusterZoneTransferRequestByPosition(flyer.player, glm::vec3(0), jump.zone);
            continue;
        }
        LOG(INFO) << "Player " << flyer.player->getId() << " has jumped within the system";
        const glm::vec3 exit = jump.exit;
        jump = Jump();
        flyer.driveReadyAt = now + kRecharge;
        _stand(flyer, exit, -exit);
        flyer.ship->comesOut(now);
        _beginScene(flyer);
    }
}

//=============================================================================
//
// The other zone runs, or it doesn't: asked twice, before the calculation and at its end. False: he hasn't asked.
//
bool SpaceManager::_jumpAnswered(PlayerObject* player, uint32 zone, bool runs, std::string* exitSql)
{
    Flyer* flyer = _flyer(player);
    if(!flyer || !flyer->jump.asks || (runs && flyer->jump.zone != zone))
    {
        return false;
    }
    Jump& jump = flyer->jump;
    jump.asks = false;
    if(!runs)
    {
        LOG(WARNING) << "Player " << player->getId() << " can't jump: zone " << jump.zone << " is not running";
        const bool wasGone = jump.gone;
        jump = Jump();
        if(wasGone)
        {
            flyer->driveReadyAt = clockMs() + kRecharge;
            _stand(*flyer, flyer->ship->movement().place, common::noseOf(flyer->ship->movement().rotation));
            flyer->ship->comesOut(flyer->told);
            _beginScene(*flyer);
        }
        _forEachAboard(*flyer, [] (Viewer& viewer) { gMessageLib->SendSystemMessage(L"Nobody answers from there: hyperspace to that system is closed at this time.", viewer.player); });
        return true;
    }
    if(!jump.begunAt)
    {
        jump.begunAt = clockMs();
        return true;
    }
    const common::ShipBody& body = flyer->ship->body();
    std::stringstream sql;
    if(jump.isRescue)
    {
        *exitSql = "flies = " + std::to_string(zone) + ", exit_x = NULL";	// to the station there
        return true;
    }
    sql << "flies = " << zone << ", exit_x = " << jump.exit.x << ", exit_y = " << jump.exit.y << ", exit_z = " << jump.exit.z << ", exit_front = " << body.shield[0]
        << ", exit_back = " << body.shield[1] << ", exit_capacitor = " << body.capacitor << ", exit_turn_w = NULL";
    *exitSql = sql.str();
    return true;
}

// Out of hyperspace, or back after a logout: it is written down where, and how his ship is.
void SpaceManager::_comeOut(Flyer& flyer, const Exit& exit)
{
    common::ShipBody& body = flyer.ship->body();
    body.shield[0] = std::min(body.shield[0], exit.front);
    body.shield[1] = std::min(body.shield[1], exit.back);
    body.capacitor = std::min(body.capacitor, exit.capacitor);
    if(!exit.jumped)
    {
        body.booster = std::min(body.booster, exit.booster);
        flyer.ship->openWings(exit.wings);
        // that he is where he was, and not a bit further back with every logout
        flyer.behind = exit.behind;
        _stand(flyer, _freePlace(flyer.ship, exit.place) + common::noseOf(exit.rotation) * (exit.behind ? kBehind : 0.0f), common::noseOf(exit.rotation));
        flyer.ship->movement().rotation = flyer.ship->mDirection = exit.rotation;
        return;
    }
    flyer.driveReadyAt = clockMs() + kRecharge;
    _stand(flyer, _freePlace(flyer.ship, exit.place), -exit.place);
    flyer.ship->comesOut(flyer.told);
    mDatabase->executeAsyncSql(std::string("UPDATE ") + mDatabase->galaxy() + ".ships SET exit_x = NULL WHERE id = " + std::to_string(flyer.ship->getId()));
}

//=============================================================================

// There, or beside it if another ship is there now.
glm::vec3 SpaceManager::_freePlace(const ShipObject* ship, glm::vec3 place)
{
    const glm::vec3 wanted = place;
    for(int i = 0; i < 20; ++i)
    {
        bool isFree = true;
        _forEachShip([&] (ShipObject* other) {
            isFree = isFree && (other == ship || other->voice() || glm::distance(other->movement().place, place) > other->radius() + ship->radius() + 5);
        });
        if(isFree)
        {
            break;
        }
        const float edge = common::kSpaceEdge - 50, far = 30.0f + 15 * i;
        auto off = [far] () { return (static_cast<float>(gRandom->getRand() % 2001) / 1000 - 1) * far; };
        place = glm::clamp(wanted + glm::vec3(off(), off(), off()), glm::vec3(-edge), glm::vec3(edge));
    }
    return place;
}

//=============================================================================

void SpaceManager::_stand(Flyer& flyer, const glm::vec3& place, const glm::vec3& way)
{
    flyer.arrives = true;
    flyer.told = clockMs();
    ShipObject* ship = flyer.ship;
    common::ShipMovement& movement = ship->movement();
    movement = common::ShipMovement();
    movement.number = ship->number();
    movement.place = place;
    movement.rotation = glm::length(way) > 0.1f ? common::turnNose(glm::quat(1, 0, 0, 0), glm::normalize(way), 10) : glm::quat(1, 0, 0, 0);
    movement.time = static_cast<uint32>(flyer.told);
    ship->mPosition = movement.place;
    ship->mDirection = movement.rotation;
    ship->setSpeed(0);
}

// The others don't have his ship any more.
void SpaceManager::_hide(Flyer& flyer, bool hyperspace)
{
    const uint64 id = flyer.ship->getId();
    _forEachViewer([this, &flyer, id, hyperspace] (Viewer& viewer) {
        if(_hostOf(viewer.player) != &flyer && viewer.knows.erase(id))
        {
            gMessageLib->sendDestroyObject(id, viewer.player, hyperspace);
        }
    });
}

// The clients of all aboard begin the scene anew, with their ship where it stands now.
void SpaceManager::_beginScene(Flyer& flyer)
{
    _hide(flyer);
    _forEachAboard(flyer, [this] (Viewer& viewer) {
        if(viewer.player->isConnected())
        {
            gMessageLib->sendStartScene(mZoneId, viewer.player);
            gMessageLib->sendServerTime(gWorldManager->getServerTime(), viewer.player->getClient());
            gSpatialIndexManager->sendCreatePlayer(viewer.player, viewer.player);
        }
    });
}
