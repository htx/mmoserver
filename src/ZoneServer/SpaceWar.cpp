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

#include "Common/SpaceWar.h"
#include "DatabaseManager/Database.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"

#include "PlayerObject.h"
#include "ShipObject.h"
#include "WorldManager.h"

using common::OutOfBand;

//=============================================================================
//
// Players against players (docs/SPACE.md): by a duel, or as declared pilots of the Rebels and the Empire. Who may attack whom is Common/SpaceWar.h's to say. It is always the owner of a
// ship who decides, not who sits at its controls or in a turret.
//

namespace {

// "Your ship will begin broadcasting your Imperial affiliation in 30 seconds."
const uint64 kDeclares = 30000;
// So long nobody can hit a ship that has just come, unless it fires itself.
const uint64 kSafe = 10000;
// So long after a hit by another player, or on one, it counts as a fight.
const uint64 kFight = 30000;

uint64 now() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }

std::wstring nameOf(PlayerObject* player)
{
    const std::string name = player->getFirstName().getAnsi();
    return std::wstring(name.begin(), name.end());
}

}

//=============================================================================

SpaceManager::Flyer* SpaceManager::_flyerWith(uint64 ship)
{
    for(auto& f : mFlyers)
    {
        if(f.second.ship->getId() == ship) return &f.second;
    }
    return nullptr;
}

bool SpaceManager::_areDueling(uint64 one, uint64 other) const
{
    return mChallenges.count({one, other}) && mChallenges.count({other, one});
}

common::SpaceFighter SpaceManager::_fighter(const Flyer& flyer) const
{
    return common::SpaceFighter{_sideOf(flyer.player), flyer.declared, flyer.player->getGroupId()};
}

bool SpaceManager::_mayFight(const Flyer& one, const Flyer& other) const
{
    return &one != &other && common::mayFightInSpace(_fighter(one), _fighter(other), _areDueling(one.player->getId(), other.player->getId()));
}

// Whether a ship can be hit by another player's just now.
bool SpaceManager::_canBeHitBy(const Flyer& flyer, uint64 shooter)
{
    const Flyer* by = _flyerWith(shooter);
    return by && flyer.canBeHit() && flyer.safeUntil <= now() && _mayFight(*by, flyer);
}

//=============================================================================

// What clients are told of players' ships, whenever it changes: a declaration, a duel, a group.
void SpaceManager::_showStatus(ShipObject* ship, Viewer& viewer, bool anew)
{
    const Flyer* his = ship->pilot() ? _flyer(ship->pilot()) : nullptr;
    const Flyer* own = _hostOf(viewer.player);
    if(!his || !own)
    {
        return;
    }
    const common::SpaceFighter fighter = _fighter(*his);
    const uint32 status = common::shipStatusSeen(fighter, _mayFight(*own, *his));
    auto told = viewer.statuses.find(ship->getId());
    if(anew || told == viewer.statuses.end() || told->second != status)
    {
        viewer.statuses[ship->getId()] = status;
        gMessageLib->sendShipStatus(ship->getId(), status, viewer.player, his->declared ? fighter.side : "");
    }
}

void SpaceManager::_war(uint64 time)
{
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        if(flyer.declaresAt && flyer.declaresAt <= time)
        {
            flyer.declaresAt = 0;
            flyer.declared = true;
            LOG(INFO) << "Player " << flyer.player->getId() << " is a declared " << _sideOf(flyer.player) << " pilot";
            // the client has no words for it
            const std::wstring text = _sideOf(flyer.player) == "rebel" ? L"This ship broadcasts now that it is a declared Rebel one. Declared Imperial pilots can attack it, and it can attack them."
                                                                        : L"This ship broadcasts now that it is a declared Imperial one. Declared Rebel pilots can attack it, and it can attack them.";
            _forEachAboard(flyer, [&text] (Viewer& viewer) { gMessageLib->SendSystemMessage(text, viewer.player); });
        }
    }
    std::vector<Viewer*> viewers;
    _forEachViewer([&viewers] (Viewer& viewer) { viewers.push_back(&viewer); });
    for(Viewer* viewer : viewers)
    {
        if(!viewer->player->isConnected())
        {
            continue;
        }
        for(auto& f : mFlyers)
        {
            if(viewer->knows.count(f.second.ship->getId())) _showStatus(f.second.ship, *viewer, false);
        }
    }
}

//=============================================================================
//
// Declaring, at a station of his side (data/script/space/stations.cs). It lasts until he lands, or his ship is destroyed; a jump and a login change nothing.
//

// 0: he hasn't, 1: he has, 2: it isn't his ship, so he can't
int SpaceManager::declaration(PlayerObject* player)
{
    const Flyer* flyer = _hostOf(player);
    return !flyer || flyer->player != player ? 2 : flyer->declared || flyer->declaresAt ? 1 : 0;
}

bool SpaceManager::declare(PlayerObject* player)
{
    Flyer* flyer = _hostOf(player);
    const std::string side = _sideOf(player);
    if(declaration(player) != 0 || flyer->isAway() || (side != "rebel" && side != "imperial"))
    {
        return false;
    }
    flyer->declaresAt = now() + kDeclares;
    _setDeclared(*flyer, true);
    LOG(INFO) << "Player " << player->getId() << " declares himself: " << side;
    return true;
}

// For the other side of a jump, and the next login. A landing takes it away with the ship's place (transferApproved).
void SpaceManager::_setDeclared(const Flyer& flyer, bool declared)
{
    mDatabase->executeAsyncSql("UPDATE " + std::string(mDatabase->galaxy()) + ".ships SET declared = " + (declared ? "1" : "0") + " WHERE id = " + std::to_string(flyer.ship->getId()));
}

// His ship is destroyed.
void SpaceManager::_endWar(Flyer& flyer)
{
    if(flyer.declared || flyer.declaresAt)
    {
        _setDeclared(flyer, false);
        // the client has no words for it
        gMessageLib->SendSystemMessage(L"Your ship no longer broadcasts your affiliation.", flyer.player);
    }
    flyer.declared = false;
    flyer.declaresAt = 0;
    _endDuels(flyer.player->getId());
}

//=============================================================================
//
// Duels. The words name whoever it is, as the clients of the others don't know him: he is inside his ship.
//

void SpaceManager::_endDuels(uint64 player)
{
    for(auto i = mChallenges.begin(); i != mChallenges.end();)
    {
        if(i->first != player && i->second != player)
        {
            ++i;
            continue;
        }
        const uint64 other = i->first == player ? i->second : i->first;
        PlayerObject *he = _player(player), *his = _player(other);
        if(i->first < i->second && _areDueling(player, other) && he && his)
        {
            gMessageLib->SendSystemMessage(OutOfBand("duel", "end_self", L"", nameOf(his), L""), he);
            gMessageLib->SendSystemMessage(OutOfBand("duel", "end_target", L"", nameOf(he), L""), his);
        }
        i = mChallenges.erase(i);
    }
}

void SpaceManager::handleDuel(PlayerObject* player, uint64 target, bool begins)
{
    auto tell = [] (PlayerObject* to, const char* key, PlayerObject* about) { gMessageLib->SendSystemMessage(OutOfBand("duel", key, L"", nameOf(about), L""), to); };
    auto refuse = [player] (const char* file, const char* key) { gMessageLib->SendSystemMessage(OutOfBand(file, key), player); };
    Flyer* flyer = _hostOf(player);
    if(!flyer)
    {
        return;
    }
    // it is the ship that is shot at, and there is no duel inside of one
    if(flyer->player != player)
    {
        return refuse("duel", "not_here");
    }
    const uint64 aimed = target ? target : _aimOf(*flyer, player);
    Flyer* other = _flyerWith(aimed);
    if(!other)
    {
        auto by = mFlyers.find(aimed);
        other = by != mFlyers.end() ? &by->second : nullptr;
    }
    if(!other)
    {
        return refuse(_player(aimed) ? "duel" : "error_message", _player(aimed) ? "not_here" : "target_not_player");
    }
    if(other == flyer)
    {
        return refuse("error_message", "target_self_disallowed");
    }
    const uint64 me = player->getId(), him = other->player->getId();
    const bool mine = mChallenges.count({me, him}) != 0, his = mChallenges.count({him, me}) != 0;
    if(!begins)
    {
        if(!mine && !his)
        {
            return tell(player, "not_dueling", other->player);
        }
        mChallenges.erase({me, him});
        mChallenges.erase({him, me});
        tell(player, mine && his ? "end_self" : mine ? "cancel_self" : "reject_self", other->player);
        if(mine && !his)
        {
            // "%TT cancels %PT challenge.": the client makes nothing of the second name
            gMessageLib->SendSystemMessage(nameOf(player) + L" cancels the challenge.", other->player);
        }
        else
        {
            tell(other->player, mine ? "end_target" : "reject_target", player);
        }
        LOG(INFO) << "The duel of players " << me << " and " << him << " is over";
        _war(now());
        return;
    }
    if(mine)
    {
        return tell(player, his ? "already_dueling" : "already_challenged", other->player);
    }
    if(flyer->isAway() || other->isAway() || !other->player->isConnected())
    {
        return refuse("error_message", "target_offline");
    }
    BString name = player->getFirstName();
    name.toLower();
    if(!his && other->player->checkIgnoreList(name.getCrc()))
    {
        return tell(player, "reject_target", other->player);
    }
    mChallenges.insert({me, him});
    tell(player, his ? "accept_self" : "challenge_self", other->player);
    tell(other->player, his ? "accept_target" : "challenge_target", player);
    if(his)
    {
        LOG(INFO) << "Players " << me << " and " << him << " duel";
        _war(now());
    }
}

//=============================================================================

// One has hit the other: neither can log out safely for a while. Nor is anybody safe any more who shoots.
void SpaceManager::_fought(Flyer& flyer, uint64 shooter)
{
    if(Flyer* by = _flyerWith(shooter))
    {
        flyer.foughtAt = by->foughtAt = now();
    }
}

bool SpaceManager::isFighting(PlayerObject* player)
{
    const Flyer* flyer = _flyer(player);
    return flyer && flyer->foughtAt && now() - flyer->foughtAt < kFight;
}

void SpaceManager::_comesIn(Flyer& flyer)
{
    flyer.safeUntil = now() + kSafe;
}

// Those aboard the ship that did it hear whom they have destroyed.
void SpaceManager::_beaten(Flyer& flyer, uint64 shooter)
{
    const Flyer* by = _flyerWith(shooter);
    if(!by)
    {
        return;
    }
    LOG(INFO) << "Player " << by->player->getId() << " has destroyed the ship of player " << flyer.player->getId() << (_areDueling(by->player->getId(), flyer.player->getId()) ? " in a duel" : "");
    _tellCrew(*by, OutOfBand("base_player", "prose_target_dead", L"", nameOf(flyer.player), L""));
}

//=============================================================================

PlayerObject* SpaceManager::ownerOf(uint64 ship)
{
    const Flyer* flyer = _flyerWith(ship);
    return flyer ? flyer->player : nullptr;
}

bool SpaceManager::canSee(PlayerObject* player, PlayerObject* other)
{
    const Viewer* viewer = _viewer(player);
    const Flyer *own = _hostOf(player), *his = _hostOf(other);
    return viewer && own && his && (own == his || viewer->knows.count(his->ship->getId()) != 0);
}
