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

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

#include "ActiveConversation.h"
#include "ConversationManager.h"
#include "NPCObject.h"
#include "PlayerObject.h"
#include "ShipObject.h"
#include "WorldManager.h"

using common::OutOfBand;

//=============================================================================
//
// What pilots call out to each other in a fight (docs/SPACE.md, "Taunts"). The words of the NPCs are the client's (string/en/space/taunts), one of five for each occasion; when they
// say them is reconstructed.
//

namespace {

const int kWords = 5;
// How often, by occasion: it attacks him, has been hit by him, has hit him, is destroyed.
const float kSays[] = {0.6f, 0.12f, 0.12f, 0.6f};
const char* const kOccasions[] = {"entercombat", "gothit", "hityou", "death"};
// So long nobody says anything more to a ship; what is said last may come sooner.
const uint64 kQuiet = 12000, kLastWords = 3000;
const uint64 kPlayersQuiet = 10000;
const uint64 kSeen = 2000;
// a station answers so far away (data/script/space/stations.cs)
const float kTalks = 1100;
const size_t kLongest = 64;
// Below this rank they have words of their own.
const int kGood = 3;

uint64 now() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }
OutOfBand say(const char* key) { return OutOfBand("space/space_interaction", key); }

// "blacksun_light_s01_tier3": 3
int rankOf(const std::string& type)
{
    const size_t at = type.rfind("_tier");
    return at == std::string::npos ? kGood : atoi(type.c_str() + at + 5);
}

}

//=============================================================================

void SpaceManager::_loadVoices()
{
    mDatabase->executeAsyncSql("SELECT side, texts, looks FROM " + std::string(mDatabase->galaxy()) + ".space_taunts ORDER BY side, number", [this] (DatabaseResult* result) {
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        while(row && row->next())
        {
            mVoices[row->getString(1).c_str()].push_back(Voice{row->getString(2).c_str(), BString(row->getString(3).c_str()).getCrc()});
        }
    });
}

const SpaceManager::Voice* SpaceManager::_voiceOf(const Npc& npc) const
{
    const auto his = mVoices.find(npc.kind->side);
    return his == mVoices.end() ? nullptr : &his->second[npc.ship->getId() / 7 % his->second.size()];	// always the same one
}

// To everybody aboard who wants to hear it. Who is choosing what to answer a station does so in the same window; a client doesn't tell when it closes that, so it counts only near by.
void SpaceManager::_callOut(const Flyer& to, uint64 ship, uint32 looks, const std::function<OutOfBand (PlayerObject*)>& what)
{
    _forEachAboard(to, [&] (Viewer& viewer) {
        ActiveConversation* talk = gConversationManager->getActiveConversation(viewer.player->getId());
        const bool talks = talk && !talk->getFilteredOptions()->empty() && talk->getNpc() && glm::distance(talk->getNpc()->getWorldPosition(), to.ship->movement().place) < kTalks;
        if(viewer.ready && !viewer.noTaunts && !talks)
        {
            gMessageLib->sendTaunt(ship, what(viewer.player), looks, viewer.player);
        }
    });
}

void SpaceManager::_taunt(const Npc& npc, Flyer* to, Occasion occasion)
{
    const uint64 time = now();
    const bool last = occasion == Occasion::Dies;
    // freighters and shuttles have nothing to say
    if(!to || to->isAway() || _foreGun(npc.ship) < 0 || time < to->tauntedAt + (last ? kLastWords : kQuiet) || (gRandom->getRand() % 1000) / 1000.0f >= kSays[static_cast<int>(occasion)])
    {
        return;
    }
    const Voice* voice = _voiceOf(npc);
    if(!voice)
    {
        return;
    }
    const std::string file = "space/taunts/" + voice->texts + (rankOf(npc.kind->type) < kGood ? "_low" : "");
    const std::string key = kOccasions[static_cast<int>(occasion)] + std::to_string(1 + gRandom->getRand() % kWords);
    _say(npc, *to, file, key);
}

// A script has just called the ship, as a rule: it is said when the ship is there, and those who are to hear it have seen it.
void SpaceManager::taunt(uint64 ship, PlayerObject* player, const std::string& file, const std::string& key)
{
    Orders* orders = _ordersOf(ship);
    if(!orders || !player)
    {
        return;
    }
    orders->callsTo = player->getId();
    orders->callsAt = now() + kSeen;
    orders->callsFile = file;
    orders->callsKey = key;
}

void SpaceManager::_say(const Npc& npc, Flyer& to, const std::string& file, const std::string& key)
{
    to.tauntedAt = now();
    const Voice* voice = _voiceOf(npc);
    // the words call him by every name a text can have
    const std::string first = to.player->getFirstName().getAnsi();
    const std::wstring name(first.begin(), first.end());
    _callOut(to, npc.ship->getId(), voice ? voice->looks : 0, [&] (PlayerObject*) { return OutOfBand(file, key, name, name, name); });
}

//=============================================================================

// "/taunt <message>", to the ship he aims at. Players hear it. NPCs answer: our own choice, as the client has nothing to say about them.
bool SpaceManager::handleTaunt(Object* object, Object* target, Message* message)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Viewer* viewer = _viewer(player);
    Flyer* flyer = _hostOf(player);
    if(!viewer || !flyer || flyer->isAway())
    {
        return false;
    }
    BString words;
    message->getStringUnicode16(words);
    std::wstring text = words.getUnicode16();
    text.erase(0, text.find_first_not_of(L" \t"));
    text.erase(text.find_last_not_of(L" \t") + 1);
    auto refuse = [player] (const OutOfBand& why) { gMessageLib->SendSystemMessage(why, player); return false; };
    if(text.empty()) return refuse(say("blank_taunt"));
    if(text.size() > kLongest) return refuse(say("taunt_too_long"));
    if(now() < viewer->tauntAgainAt) return refuse(say("wait_for_taunt"));

    const uint64 aimed = target && _isShip(target->getId()) ? target->getId() : _aimOf(*flyer, player);
    ShipObject* ship = aimed == flyer->ship->getId() ? nullptr : _shipById(aimed);
    if(!ship || ship->voice())
    {
        return refuse(OutOfBand("combat_effects", "taunt_no_player"));
    }
    viewer->tauntAgainAt = now() + kPlayersQuiet;
    LOG(INFO) << "Player " << player->getId() << " taunts ship " << aimed;
    if(ship->pilot())
    {
        if(const Flyer* other = _flyer(ship->pilot()))
        {
            // a text of the client that is nothing but %TO
            _callOut(*other, flyer->ship->getId(), 0, [&text] (PlayerObject*) { return OutOfBand("spacequest/escort_duty/tatooine_privateer_7", "duty_update", L"", L"", text); });
        }
        return true;
    }
    const auto npc = mNpcs.find(aimed);
    if(npc != mNpcs.end() && !npc->second.goneAt && npc->second.enemy == flyer->player->getId())
    {
        const Voice* voice = _voiceOf(npc->second);
        if(voice && _foreGun(ship) >= 0)
        {
            _say(npc->second, *flyer, "space/taunts/" + voice->texts + (rankOf(npc->second.kind->type) < kGood ? "_low" : ""), "entercombat" + std::to_string(1 + gRandom->getRand() % kWords));
        }
    }
    return true;
}

// "/toggleCombatTaunts", on the ground and in space; it is kept.
bool SpaceManager::handleToggleTaunts(Object* object)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    if(!player)
    {
        return false;
    }
    _wantsTaunts(player, [this] (PlayerObject* he, bool wants) {
        const std::string id = std::to_string(he->getId()), table = std::string(mDatabase->galaxy()) + ".space_taunts_off";
        mDatabase->executeAsyncSql(wants ? "INSERT IGNORE INTO " + table + " (character_id) VALUES (" + id + ")" : "DELETE FROM " + table + " WHERE character_id = " + id);
        if(Viewer* viewer = _viewer(he))
        {
            viewer->noTaunts = wants;
        }
        gMessageLib->SendSystemMessage(say(wants ? "taunt_off" : "taunt_on"), he);
    });
    return true;
}

// What he has chosen is asked of the database, and told if he is still there.
void SpaceManager::_wantsTaunts(PlayerObject* player, const std::function<void (PlayerObject*, bool)>& then)
{
    const uint64 id = player->getId();
    mDatabase->executeAsyncSql("SELECT 1 FROM " + std::string(mDatabase->galaxy()) + ".space_taunts_off WHERE character_id = " + std::to_string(id), [id, then] (DatabaseResult* result) {
        const bool off = result->getResultSet() && result->getResultSet()->next();
        if(PlayerObject* he = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id)))
        {
            then(he, !off);
        }
    });
}
