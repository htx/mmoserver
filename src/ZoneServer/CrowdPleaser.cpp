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

#include "CrowdPleaser.h"

#include "BuildingObject.h"
#include "CellObject.h"
#include "ContainerManager.h"
#include "EntertainerManager.h"
#include "Inventory.h"
#include "Item.h"
#include "NonPersistentNpcFactory.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "SkillEnums.h"
#include "SkillManager.h"
#include "SpatialIndexManager.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cctype>
#include <cmath>
#include <ctime>
#include <functional>
#include <sstream>

#include <cppconn/resultset.h>

CrowdPleaser* CrowdPleaser::mSingleton = NULL;

namespace {
const char* const kMessages = "quest/crowd_pleaser/system_messages";

// The manager's pages (migration 128).
enum Page
{
    Page_NotAnEntertainer = 1,
    Page_NotSkilled = 2,
    Page_Offer = 3,
    Page_Audition = 12,
    Page_AuditionBusy = 15,
    Page_AuditionFailed = 16,
    Page_AuditionPassed = 17,
    Page_ShowBusy = 36,
    Page_ShowFailed = 38,
    Page_Another = 70,
    Page_AnotherMusic = 71,		// their dances are done
    Page_AnotherDance = 72,
    Page_AllDone = 76,
    Page_NoTime = 77,
    Page_BookedUp = 79
};
// For each show: promotion offered, going on, done, ready, played.
const uint32 kShowPages[4][5] = {{}, {20, 25, 26, 29, 37}, {40, 47, 48, 49, 51}, {55, 60, 61, 62, 66}};

// "Skilled enough to perform": this many dances or songs (reconstructed; an
// audition takes two, a show with some variety more).
const size_t kRepertoire = 4;

// A failure's wait, as the manager says.
const uint64 kDay = 24 * 60 * 60;

// The guild theaters (the same plan on every planet): the hall and stage are
// the building's sixth cell, the stage its far end, a step up.
const uint64 kHallCell = 6;
const float kStageFrom = 49.0f;

// The audience's mood (reconstructed): from -8, angry, to 8.
const int32 kMoodLimit = 8;
const int32 kSatisfied = 3;		// what a show takes
const uint64 kBoredAfter = 20000;	// ms of the same
const uint64 kSilentFor = 20000;	// ms without performing at all: over
const uint64 kMoodEvery = 20000;

const char* reaction(int32 mood)
{
    return mood >= 6 ? "reaction_1" : mood >= kSatisfied ? "reaction_2" : mood >= 0 ? "reaction_3"
        : mood >= -2 ? "reaction_3_5" : mood >= -4 ? "reaction_4" : mood >= -6 ? "reaction_5" : "reaction_6";
}

uint64 clockMs()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

uint32 dice(uint32 sides)
{
    return static_cast<uint32>(gRandom->getRand()) % sides;
}

std::string lower(std::string text)
{
    std::transform(text.begin(), text.end(), text.begin(), [] (unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return text;
}

// As it is written in a sentence.
std::string title(std::string name)
{
    if(!name.empty())
    {
        name[0] = static_cast<char>(std::toupper(static_cast<unsigned char>(name[0])));
    }
    return name;
}

std::wstring wide(const std::string& text)
{
    return std::wstring(text.begin(), text.end());
}

const char* const kPrefix[2] = {"startdance+", "startmusic+"};
}

//=============================================================================

void CrowdPleaser::Init(Database* database)
{
    if(!mSingleton)
    {
        mSingleton = new CrowdPleaser(database);
    }
}

CrowdPleaser::CrowdPleaser(Database* database) : mDatabase(database)
{
    const auto rows = [database] (const char* sql, std::function<void(sql::ResultSet&)> row) {
        if(DatabaseResult* result = database->executeSynchSql(sql, database->galaxy()))
        {
            while(result->getResultSet() && result->getResultSet()->next())
            {
                row(*result->getResultSet());
            }
            database->destroyResult(result);
        }
    };
    rows("SELECT show_number, people, wait_seconds, show_seconds, audience, payment FROM %s.crowd_pleaser_shows", [this] (sql::ResultSet& row) {
        if(row.getUInt(1) < 4)
        {
            mShows[row.getUInt(1)] = Show{row.getUInt(2), row.getUInt(3), row.getUInt(4), row.getUInt(5), row.getUInt(6)};
        }
    });
    rows("SELECT npc_template, judge FROM %s.crowd_pleaser_npcs", [this] (sql::ResultSet& row) {
        (row.getUInt(2) ? mJudges : mCrowd).push_back(row.getUInt64(1));
    });
    rows("SELECT x, y, z, facing FROM %s.crowd_pleaser_seats", [this] (sql::ResultSet& row) {
        mChairs.push_back(Chair{glm::vec3(row.getDouble(1), row.getDouble(2), row.getDouble(3)), static_cast<float>(row.getDouble(4))});
    });
    const glm::vec3 stage(0.0f, 2.1f, 52.0f);
    std::sort(mChairs.begin(), mChairs.end(), [&stage] (const Chair& a, const Chair& b) {
        return glm::distance(a.place, stage) < glm::distance(b.place, stage);
    });
    rows("SELECT item_type_id, command, minimum FROM %s.performance_scrolls", [this] (sql::ResultSet& row) {
        mScrolls[row.getUInt(1)].push_back(std::make_pair(std::string(row.getString(2).c_str()), row.getUInt(3)));
    });
}

//=============================================================================
//
// What is kept
//

void CrowdPleaser::loadPlayer(PlayerObject* player)
{
    const uint64 id = player->getId();
    mPlayers[id] = Progress();
    const std::string db = mDatabase->galaxy();

    std::stringstream progress;
    progress << "SELECT art, step, wait_until FROM " << db << ".crowd_pleaser_progress WHERE character_id = " << id;
    mDatabase->executeAsyncSql(progress, [this, id, db] (DatabaseResult* result) {
        Progress& loaded = mPlayers[id];
        while(result && result->getResultSet() && result->getResultSet()->next())
        {
            const uint32 art = result->getResultSet()->getUInt(1);
            if(art < 2)
            {
                loaded.tracks[art].step = result->getResultSet()->getUInt(2);
                loaded.tracks[art].waitUntil = result->getResultSet()->getUInt64(3);
            }
        }
        std::stringstream audience;
        audience << "SELECT art, audience_id FROM " << db << ".crowd_pleaser_audience WHERE character_id = " << id;
        mDatabase->executeAsyncSql(audience, [this, id] (DatabaseResult* result) {
            Progress& loaded = mPlayers[id];
            while(result && result->getResultSet() && result->getResultSet()->next())
            {
                const uint32 art = result->getResultSet()->getUInt(1);
                if(art < 2)
                {
                    loaded.tracks[art].entertained.insert(result->getResultSet()->getUInt64(2));
                }
            }
            loaded.loaded = true;
        });
    });

    std::stringstream commands;
    commands << "SELECT command FROM " << db << ".character_learned_commands WHERE character_id = " << id;
    mDatabase->executeAsyncSql(commands, [id] (DatabaseResult* result) {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
        bool any = false;
        while(player && result && result->getResultSet() && result->getResultSet()->next())
        {
            any = player->mLearnedCommands.insert(result->getResultSet()->getString(1).c_str()).second || any;
        }
        if(any)
        {
            player->prepareSkillCommands();
            gMessageLib->sendSkillCmdDeltasPLAY_9(player);
        }
    });
}

CrowdPleaser::Progress* CrowdPleaser::_progress(PlayerObject* player)
{
    auto it = mPlayers.find(player->getId());
    return it == mPlayers.end() || !it->second.loaded ? NULL : &it->second;
}

int32 CrowdPleaser::_active(const Progress& progress) const
{
    for(int32 art = 0; art < 2; ++art)
    {
        if(progress.tracks[art].step != Step_None && progress.tracks[art].step != Step_Done)
        {
            return art;
        }
    }
    return -1;
}

void CrowdPleaser::_save(PlayerObject* player, Art art, const Track& track)
{
    std::stringstream sql;
    sql << "REPLACE INTO " << mDatabase->galaxy() << ".crowd_pleaser_progress (character_id, art, step, wait_until) VALUES ("
        << player->getId() << "," << static_cast<uint32>(art) << "," << track.step << "," << track.waitUntil << ")";
    mDatabase->executeAsyncSql(sql);
}

//=============================================================================

std::vector<std::string> CrowdPleaser::_repertoire(PlayerObject* player, Art art) const
{
    std::vector<std::string> names;
    const std::string prefix = kPrefix[art];
    for(uint32 command : *player->getSkillCommands())
    {
        const std::string name = lower(gSkillManager->getSkillCmdById(command).getAnsi());
        if(name.compare(0, prefix.size(), prefix) == 0 && name.size() > prefix.size())
        {
            names.push_back(name.substr(prefix.size()));
        }
    }
    return names;
}

bool CrowdPleaser::knowsArt(PlayerObject* player, Art art) const
{
    return _repertoire(player, art).size() >= kRepertoire;
}

uint64 CrowdPleaser::_theater(CreatureObject* who) const
{
    Object* cell = who->getParentId() ? gWorldManager->getObjectById(who->getParentId()) : NULL;
    return cell ? cell->getParentId() : 0;
}

bool CrowdPleaser::_onStage(PlayerObject* player, uint64 theater) const
{
    return player->isConnected() && player->getParentId() == theater + kHallCell && player->mPosition.z >= kStageFrom;
}

void CrowdPleaser::_tell(PlayerObject* player, const char* message, int32 number, const std::string& text) const
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(kMessages, message, L"", L"", wide(text), number), player);
}

void CrowdPleaser::_pay(PlayerObject* player, uint32 show)
{
    const int32 payment = static_cast<int32>(mShows[show].payment);
    if(payment > 0 && player->getInventory()->updateCredits(payment))
    {
        _tell(player, "payout", payment);
    }
}

//=============================================================================
//
// The manager
//

uint32 CrowdPleaser::greeting(PlayerObject* player, NPCObject* manager)
{
    Progress* progress = _progress(player);
    if(!progress)
    {
        return Page_NoTime;
    }
    if(_repertoire(player, Art_Dance).empty() && _repertoire(player, Art_Music).empty())
    {
        return Page_NotAnEntertainer;
    }

    const auto stage = mStages.find(_theater(manager));
    const bool busy = stage != mStages.end() && stage->second.phase != Stage::Over;
    if(busy && stage->second.player == player->getId())
    {
        return Page_NoTime;
    }

    const int32 active = _active(*progress);
    if(active < 0)
    {
        const bool danced = progress->tracks[Art_Dance].step == Step_Done;
        const bool played = progress->tracks[Art_Music].step == Step_Done;
        if(danced && played)
        {
            return Page_AllDone;
        }
        if(danced || played)
        {
            return Page_Another;
        }
        if(!knowsArt(player, Art_Dance) && !knowsArt(player, Art_Music))
        {
            return Page_NotSkilled;
        }
        return busy ? Page_BookedUp : Page_Offer;
    }

    const Art art = static_cast<Art>(active);
    Track& track = progress->tracks[art];
    if(track.waitUntil > static_cast<uint64>(std::time(NULL)))
    {
        return track.step == Step_Audition ? Page_AuditionFailed : Page_ShowFailed;
    }
    if(track.step == Step_Audition)
    {
        return Page_Audition;
    }
    if(track.step == Step_Passed)
    {
        _pay(player, 0);
        track.step = 10 + Step_Offer;
        _save(player, art, track);
        return Page_AuditionPassed;
    }

    const uint32 show = std::min<uint32>(3, std::max<uint32>(1, track.step / 10));
    const uint32 step = std::min<uint32>(Step_Played, track.step % 10);
    if(step == Step_Buzz)
    {
        track.step = show * 10 + Step_Ready;
        _save(player, art, track);
    }
    else if(step == Step_Played)
    {
        if(show == 3)
        {
            // the scroll needs a place
            if(!player->getInventory()->checkSlots(1))
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "inv_full"), player);
                return Page_NoTime;
            }
            for(const auto& scroll : mScrolls)
            {
                if(!scroll.second.empty() && scroll.second.front().first.compare(0, std::string(kPrefix[art]).size(), kPrefix[art]) == 0)
                {
                    gObjectFactory->requestNewDefaultItem(player->getInventory(), 9, scroll.first, player->getInventory()->getId(), 99, glm::vec3(), "");
                    break;
                }
            }
        }
        _pay(player, show);
        track.step = show == 3 ? static_cast<uint32>(Step_Done) : (show + 1) * 10 + Step_Offer;
        _save(player, art, track);
        LOG(INFO) << "Crowd pleaser: player " << player->getId() << " paid for show " << show << (art == Art_Music ? " (music)" : " (dance)");
    }
    return kShowPages[show][step];
}

void CrowdPleaser::choose(PlayerObject* player, Art art)
{
    Progress* progress = _progress(player);
    if(!progress || _active(*progress) >= 0 || progress->tracks[art].step == Step_Done || !knowsArt(player, art))
    {
        return;
    }
    progress->tracks[art].step = Step_Audition;
    progress->tracks[art].waitUntil = 0;
    _save(player, art, progress->tracks[art]);
}

uint32 CrowdPleaser::another(PlayerObject* player)
{
    Progress* progress = _progress(player);
    if(!progress)
    {
        return Page_NoTime;
    }
    const bool danced = progress->tracks[Art_Dance].step == Step_Done;
    if(!knowsArt(player, danced ? Art_Music : Art_Dance))
    {
        return Page_NotSkilled;
    }
    return danced ? Page_AnotherMusic : Page_AnotherDance;
}

void CrowdPleaser::chooseOther(PlayerObject* player)
{
    if(Progress* progress = _progress(player))
    {
        choose(player, progress->tracks[Art_Dance].step == Step_Done ? Art_Music : Art_Dance);
    }
}

uint32 CrowdPleaser::startAudition(PlayerObject* player, NPCObject* manager, uint32 page)
{
    Progress* progress = _progress(player);
    const int32 art = progress ? _active(*progress) : -1;
    if(art < 0 || progress->tracks[art].step != Step_Audition)
    {
        return Page_NoTime;
    }
    if(!knowsArt(player, static_cast<Art>(art)))
    {
        return Page_NotSkilled;
    }
    if(mStages.count(_theater(manager)))
    {
        return Page_AuditionBusy;
    }
    _begin(player, _theater(manager), static_cast<Art>(art), 0);
    return page;
}

void CrowdPleaser::startPromotion(PlayerObject* player)
{
    Progress* progress = _progress(player);
    const int32 art = progress ? _active(*progress) : -1;
    if(art < 0 || progress->tracks[art].step < 10 || progress->tracks[art].step % 10 != Step_Offer)
    {
        return;
    }
    Track& track = progress->tracks[art];
    const uint32 show = track.step / 10;
    track.step += Step_Promoting;
    track.entertained.clear();
    std::stringstream sql;
    sql << "DELETE FROM " << mDatabase->galaxy() << ".crowd_pleaser_audience WHERE character_id = " << player->getId() << " AND art = " << art;
    mDatabase->executeAsyncSql(sql);
    _save(player, static_cast<Art>(art), track);
    _tell(player, "popularity_starting_message", static_cast<int32>(mShows[show].people));
}

uint32 CrowdPleaser::startShow(PlayerObject* player, NPCObject* manager, uint32 page)
{
    Progress* progress = _progress(player);
    const int32 art = progress ? _active(*progress) : -1;
    if(art < 0 || progress->tracks[art].step < 10 || progress->tracks[art].step % 10 != Step_Ready)
    {
        return Page_NoTime;
    }
    if(!knowsArt(player, static_cast<Art>(art)))
    {
        return Page_NotSkilled;
    }
    if(mStages.count(_theater(manager)))
    {
        return Page_ShowBusy;
    }
    _begin(player, _theater(manager), static_cast<Art>(art), progress->tracks[art].step / 10);
    return page;
}

//=============================================================================
//
// On stage
//

void CrowdPleaser::_begin(PlayerObject* player, uint64 theater, Art art, uint32 show)
{
    const uint64 now = clockMs();
    Stage& stage = mStages[theater];
    stage = Stage();
    stage.player = player->getId();
    stage.art = art;
    stage.show = show;
    stage.begins = now + mShows[show].wait * 1000;
    stage.told = mShows[show].wait;

    std::vector<std::string> pieces = _repertoire(player, art);
    for(size_t i = pieces.size(); i > 1; --i)
    {
        std::swap(pieces[i - 1], pieces[dice(static_cast<uint32>(i))]);
    }
    if(show == 0)
    {
        stage.pieces[0] = pieces[0];
        stage.pieces[1] = pieces[1];
        for(uint32& flourish : stage.flourishes)
        {
            flourish = dice(8) + 1;
        }
        _tell(player, "audition_time_remaining");
    }
    else
    {
        // What this audience hopes for, and what it is tired of.
        uint32 flourishes[8] = {1, 2, 3, 4, 5, 6, 7, 8};
        for(uint32 i = 8; i > 1; --i)
        {
            std::swap(flourishes[i - 1], flourishes[dice(i)]);
        }
        stage.liked = pieces[0];
        stage.disliked = pieces[1];
        stage.likedFlourish[0] = flourishes[0];
        stage.likedFlourish[1] = flourishes[1];
        stage.dislikedFlourish[0] = flourishes[2];
        stage.dislikedFlourish[1] = flourishes[3];
        _tell(player, "time_remaining", static_cast<int32>(mShows[show].wait));
    }

    // The judges take the seats nearest to the stage; the audience spreads
    // over the front of the hall. Some of it says what it likes, the others
    // make conversation.
    const std::vector<uint64>& templates = show ? mCrowd : mJudges;
    const uint32 count = templates.empty() ? 0 : std::min<uint32>(mShows[show].audience, static_cast<uint32>(mChairs.size()));
    std::vector<Chair> chairs(mChairs.begin(), mChairs.begin() + std::min<size_t>(mChairs.size(), show ? count + count / 2 : count));
    for(size_t i = chairs.size(); show && i > 1; --i)
    {
        std::swap(chairs[i - 1], chairs[dice(static_cast<uint32>(i))]);
    }
    const char piece = art == Art_Music ? 'm' : 'd';
    std::vector<std::pair<std::string, std::string> > lines;
    if(show)
    {
        const auto line = [&lines] (const char* kind, char about, const std::string& what) {
            lines.push_back(std::make_pair(std::string(kind) + "_" + std::to_string(dice(6)) + "_" + about, what));
        };
        line("positive", piece, title(stage.liked));
        line("negative", piece, title(stage.disliked));
        for(int32 i = 0; i < 2; ++i)
        {
            line("positive", 'f', std::to_string(stage.likedFlourish[i]));
            line("negative", 'f', std::to_string(stage.dislikedFlourish[i]));
        }
        while(lines.size() < count)
        {
            lines.push_back(std::make_pair("neutral_" + std::to_string(dice(41)), std::string()));
        }
        for(size_t i = lines.size(); i > 1; --i)
        {
            std::swap(lines[i - 1], lines[dice(static_cast<uint32>(i))]);
        }
    }

    for(uint32 i = 0; i < count; ++i)
    {
        Seat seat;
        seat.id = gWorldManager->getRandomNpNpcIdSequence();
        seat.judge = show == 0;
        if(show && i < lines.size())
        {
            seat.line = lines[i].first;
            seat.about = lines[i].second;
        }
        if(!seat.id)
        {
            continue;
        }
        stage.seats.push_back(seat);
        gNonPersistentNpcFactory->requestNpcObject(this, templates[dice(static_cast<uint32>(templates.size()))], seat.id,
                                                   theater + kHallCell, chairs[i].place,
                                                   glm::quat(std::cos(chairs[i].facing / 2.0f), 0.0f, std::sin(chairs[i].facing / 2.0f), 0.0f), 0);
    }
    LOG(INFO) << "Crowd pleaser: player " << player->getId() << (show ? " show " + std::to_string(show) : std::string(" audition"))
              << (art == Art_Music ? " (music)" : " (dance)") << " in theater " << theater << ", in " << mShows[show].wait << " s";
}

void CrowdPleaser::handleObjectReady(Object* object)
{
    NPCObject* npc = dynamic_cast<NPCObject*>(object);
    if(!npc)
    {
        return;
    }
    for(const auto& entry : mStages)
    {
        for(const Seat& seat : entry.second.seats)
        {
            if(seat.id == npc->getId())
            {
                npc->setParentId(npc->getCellIdForSpawn());
                npc->mPosition = npc->getSpawnPosition();
                npc->mDirection = npc->getSpawnDirection();
                npc->storeDefaultDirection();
                npc->states.setPosture(CreaturePosture_Sitting);
                npc->states.toggleActionOn(CreatureState_SittingOnChair);
                gSpatialIndexManager->createInWorld(npc);
                return;
            }
        }
    }
    gWorldManager->destroyObject(npc);		// the show is over already
}

bool CrowdPleaser::talkTo(PlayerObject* player, NPCObject* npc)
{
    for(const auto& entry : mStages)
    {
        for(const Seat& seat : entry.second.seats)
        {
            if(seat.id != npc->getId())
            {
                continue;
            }
            if(!seat.judge)
            {
                gMessageLib->SendSpatialChat(npc, ::common::OutOfBand("quest/crowd_pleaser/audience", seat.line, L"", L"", wide(seat.about)), player);
            }
            return true;
        }
    }
    return false;
}

//=============================================================================

void CrowdPleaser::update(void)
{
    const uint64 now = clockMs();
    for(auto it = mStages.begin(); it != mStages.end();)
    {
        Stage& stage = it->second;
        if(stage.phase != Stage::Over)
        {
            _run(it->first, stage, now);
        }
        else if(now >= stage.ends)
        {
            for(const Seat& seat : stage.seats)
            {
                if(Object* npc = gWorldManager->getObjectById(seat.id))
                {
                    gWorldManager->destroyObject(npc);
                }
            }
            it = mStages.erase(it);
            continue;
        }
        ++it;
    }
}

void CrowdPleaser::_run(uint64 theater, Stage& stage, uint64 now)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(stage.player));
    if(!player || !player->isConnected())
    {
        // Gone before it began: nothing happened. During it: a failure.
        if(stage.phase == Stage::Running && player)
        {
            _fail(stage, player, NULL, now);
        }
        stage.phase = Stage::Over;
        stage.ends = now;
        return;
    }

    if(stage.phase == Stage::Waiting)
    {
        if(now >= stage.begins)
        {
            if(!_onStage(player, theater))
            {
                _fail(stage, player, stage.show ? "fail_not_in_area" : "fail_not_in_audition_area", now);
                return;
            }
            stage.phase = Stage::Running;
            stage.lastPerformed = stage.lastNews = stage.moodToldAt = now;
            if(stage.show)
            {
                stage.ends = now + mShows[stage.show].length * 1000;
                _tell(player, "performance_begin", static_cast<int32>(mShows[stage.show].length));
                // what they are at already counts
                if(PerformanceStruct* going = player->getPerformingState() == (stage.art == Art_Music ? PlayerPerformance_Music : PlayerPerformance_Dance)
                    ? static_cast<PerformanceStruct*>(player->getPerformance()) : NULL)
                {
                    performing(player, stage.art == Art_Music, going->performanceName);
                }
            }
            else
            {
                _tell(player, "audition_begin");
                stage.nextInstruction = 1;
                stage.nextAt = now + 3000;
            }
            return;
        }
        const uint32 left = static_cast<uint32>((stage.begins - now + 999) / 1000);
        for(uint32 mark : {60u, 30u, 10u})
        {
            if(stage.show && left <= mark && stage.told > mark)
            {
                stage.told = mark;
                _tell(player, "time_remaining", static_cast<int32>(mark));
                break;
            }
        }
        return;
    }

    if(!_onStage(player, theater))
    {
        _fail(stage, player, stage.show ? "fail_left_performance_area" : "fail_left_audition_area", now);
        return;
    }

    if(!stage.show)
    {
        if(stage.instruction)
        {
            if(now >= stage.ends)
            {
                _fail(stage, player, "fail_audition", now);
            }
        }
        else if(now >= stage.nextAt)
        {
            _instruct(stage, player, now);
        }
        return;
    }

    const bool at = player->getPerformingState() == (stage.art == Art_Music ? PlayerPerformance_Music : PlayerPerformance_Dance);
    if(at)
    {
        stage.lastPerformed = now;
        if(now - stage.lastNews >= kBoredAfter)
        {
            stage.lastNews = now;
            _please(stage, player, -1);
        }
    }
    else if(now - stage.lastPerformed >= kSilentFor)
    {
        _fail(stage, player, "fail_not_playing", now);
        return;
    }
    if(stage.mood <= -kMoodLimit + 1)
    {
        _fail(stage, player, "fail_not_satisfied", now);
        return;
    }
    if(now >= stage.ends)
    {
        if(stage.mood >= kSatisfied)
        {
            _succeed(stage, player, now);
        }
        else
        {
            _fail(stage, player, "fail_not_satisfied", now);
        }
        return;
    }
    if(now - stage.moodToldAt >= kMoodEvery)
    {
        _please(stage, player, 0);
    }
}

// The next of the six instructions: a piece, two flourishes, another piece,
// two more.
void CrowdPleaser::_instruct(Stage& stage, PlayerObject* player, uint64 now)
{
    stage.instruction = stage.nextInstruction;
    stage.ends = now + mShows[0].length * 1000;
    const uint32 number = stage.instruction;
    const bool piece = number == 1 || number == 4;
    const std::string what = piece ? stage.pieces[number == 4] : std::string();
    const int32 flourish = piece ? 0 : static_cast<int32>(stage.flourishes[number < 4 ? number - 2 : number - 3]);
    const ::common::OutOfBand text(kMessages, "audition_step_" + std::to_string(number), L"", L"", wide(title(what)), flourish);

    CreatureObject* judge = stage.seats.empty() ? NULL
        : dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(stage.seats[number % stage.seats.size()].id));
    if(judge)
    {
        gMessageLib->SendSpatialChat(judge, text);
    }
    else
    {
        gMessageLib->SendSystemMessage(text, player);
    }

    // at it already
    if(piece && player->getPerformingState() == (stage.art == Art_Music ? PlayerPerformance_Music : PlayerPerformance_Dance))
    {
        PerformanceStruct* going = static_cast<PerformanceStruct*>(player->getPerformance());
        if(going && lower(going->performanceName) == what)
        {
            _followed(stage, player, now);
        }
    }
}

void CrowdPleaser::_followed(Stage& stage, PlayerObject* player, uint64 now)
{
    if(stage.instruction >= 6)
    {
        _succeed(stage, player, now);
        return;
    }
    stage.nextInstruction = stage.instruction + 1;
    stage.instruction = 0;
    stage.nextAt = now + 5000;
}

// The mood changes, or stays (0), and is told.
void CrowdPleaser::_please(Stage& stage, PlayerObject* player, int32 change)
{
    stage.mood = std::max(-kMoodLimit, std::min(kMoodLimit, stage.mood + change));
    stage.moodToldAt = clockMs();
    gMessageLib->SendSystemMessage(::common::OutOfBand(kMessages, "audience_reaction", "", "", "", "", kMessages, reaction(stage.mood)), player);
}

void CrowdPleaser::_fail(Stage& stage, PlayerObject* player, const char* why, uint64 now)
{
    if(why)
    {
        _tell(player, why);
    }
    if(Progress* progress = _progress(player))
    {
        Track& track = progress->tracks[stage.art];
        track.waitUntil = static_cast<uint64>(std::time(NULL)) + kDay;
        _save(player, stage.art, track);
    }
    stage.phase = Stage::Over;
    stage.ends = now + 10000;
    LOG(INFO) << "Crowd pleaser: player " << player->getId() << " failed (" << (why ? why : "left") << ")";
}

void CrowdPleaser::_succeed(Stage& stage, PlayerObject* player, uint64 now)
{
    _tell(player, stage.show ? "succeed_performance" : "succeed_audition");
    if(Progress* progress = _progress(player))
    {
        Track& track = progress->tracks[stage.art];
        track.step = stage.show ? stage.show * 10 + Step_Played : static_cast<uint32>(Step_Passed);
        track.waitUntil = 0;
        _save(player, stage.art, track);
    }
    for(const Seat& seat : stage.seats)
    {
        if(CreatureObject* npc = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(seat.id)))
        {
            gMessageLib->sendCreatureAnimation(npc, std::string(stage.show && stage.mood >= 6 ? "applause_excited" : "applause_polite"));
        }
    }
    stage.phase = Stage::Over;
    stage.ends = now + 15000;
    LOG(INFO) << "Crowd pleaser: player " << player->getId() << " succeeded, mood " << stage.mood;
}

//=============================================================================
//
// What performers do
//

void CrowdPleaser::performing(PlayerObject* performer, bool music, const std::string& performance)
{
    const std::string name = lower(performance);
    for(auto& entry : mStages)
    {
        Stage& stage = entry.second;
        if(stage.player != performer->getId() || stage.phase != Stage::Running || music != (stage.art == Art_Music))
        {
            continue;
        }
        const uint64 now = clockMs();
        if(!stage.show)
        {
            const uint32 number = stage.instruction;
            if(!number)
            {
                continue;
            }
            // while flourishes are asked for, the piece they are at
            const std::string& wanted = stage.pieces[number >= 4];
            if(name != wanted)
            {
                _fail(stage, performer, "fail_audition", now);
            }
            else if(number == 1 || number == 4)
            {
                _followed(stage, performer, now);
            }
            continue;
        }
        stage.lastPerformed = now;
        // Something new; what they have shown before is no news.
        if(stage.shown.insert(name).second)
        {
            stage.lastNews = now;
            _please(stage, performer, name == stage.liked ? 3 : name == stage.disliked ? -3 : 1);
        }
    }
}

void CrowdPleaser::flourished(PlayerObject* performer, uint32 flourish)
{
    for(auto& entry : mStages)
    {
        Stage& stage = entry.second;
        if(stage.player != performer->getId() || stage.phase != Stage::Running)
        {
            continue;
        }
        const uint64 now = clockMs();
        if(!stage.show)
        {
            const uint32 number = stage.instruction;
            if(!number || number == 1 || number == 4)
            {
                continue;
            }
            if(flourish == stage.flourishes[number < 4 ? number - 2 : number - 3])
            {
                _followed(stage, performer, now);
            }
            else
            {
                _fail(stage, performer, "fail_audition", now);
            }
            continue;
        }
        const bool repeated = std::find(stage.lastFlourishes.begin(), stage.lastFlourishes.end(), flourish) != stage.lastFlourishes.end();
        stage.lastFlourishes.push_back(flourish);
        if(stage.lastFlourishes.size() > 2)
        {
            stage.lastFlourishes.erase(stage.lastFlourishes.begin());
        }
        const bool liked = flourish == stage.likedFlourish[0] || flourish == stage.likedFlourish[1];
        const bool disliked = flourish == stage.dislikedFlourish[0] || flourish == stage.dislikedFlourish[1];
        if(disliked)
        {
            _please(stage, performer, -2);
        }
        else if(!repeated)
        {
            stage.lastNews = now;
            if(liked)
            {
                _please(stage, performer, 1);
            }
        }
    }
}

void CrowdPleaser::entertained(PlayerObject* performer, PlayerObject* audience, bool music)
{
    Progress* progress = _progress(performer);
    const int32 art = progress ? _active(*progress) : -1;
    if(art < 0 || music != (art == Art_Music) || performer == audience)
    {
        return;
    }
    Track& track = progress->tracks[art];
    if(track.step < 10 || track.step % 10 != Step_Promoting || !track.entertained.insert(audience->getId()).second)
    {
        return;
    }
    std::stringstream sql;
    sql << "INSERT IGNORE INTO " << mDatabase->galaxy() << ".crowd_pleaser_audience (character_id, art, audience_id) VALUES ("
        << performer->getId() << "," << art << "," << audience->getId() << ")";
    mDatabase->executeAsyncSql(sql);

    const uint32 show = track.step / 10;
    const std::string rank = "popularity_" + std::to_string(show);
    if(track.entertained.size() < mShows[show].people)
    {
        _tell(performer, (rank + "_remaining").c_str(), static_cast<int32>(mShows[show].people - track.entertained.size()), audience->getFirstName().getAnsi());
        return;
    }
    track.step = show * 10 + Step_Buzz;
    _save(performer, static_cast<Art>(art), track);
    _tell(performer, (rank + "_complete").c_str());
}

//=============================================================================
//
// The scrolls
//

void CrowdPleaser::useScroll(PlayerObject* player, Item* scroll)
{
    Inventory* inventory = player->getInventory();
    auto it = mScrolls.find(scroll->getItemType());
    if(it == mScrolls.end() || scroll->getParentId() != inventory->getId())
    {
        return;
    }
    const bool music = it->second.front().first.compare(0, std::string(kPrefix[Art_Music]).size(), kPrefix[Art_Music]) == 0;
    const int32 skill = player->getSkillModValue(music ? SMod_healing_music_ability : SMod_healing_dance_ability);
    std::vector<std::string> learned;
    for(const auto& command : it->second)
    {
        if(skill < static_cast<int32>(command.second))
        {
            gMessageLib->SendSystemMessage(music ? L"You are not experienced enough as a musician to learn this." : L"You are not experienced enough as a dancer to learn this.", player);
            return;
        }
        if(gSkillManager->getSkillCmdIdByName(command.first.c_str()) > 0 && player->mLearnedCommands.insert(command.first).second)
        {
            learned.push_back(command.first);
        }
    }
    if(learned.empty())
    {
        gMessageLib->SendSystemMessage(L"You already know this.", player);
        return;
    }
    for(const std::string& command : learned)
    {
        std::stringstream sql;
        sql << "INSERT IGNORE INTO " << mDatabase->galaxy() << ".character_learned_commands (character_id, command) VALUES ("
            << player->getId() << ",'" << command << "')";
        mDatabase->executeAsyncSql(sql);
        gMessageLib->SendSystemMessage(L"You have learned " + wide(title(command.substr(command.find('+') + 1))) + L".", player);
    }
    player->prepareSkillCommands();
    gMessageLib->sendSkillCmdDeltasPLAY_9(player);
    LOG(INFO) << "Player " << player->getId() << " learned " << learned.size() << " performance(s) from scroll " << scroll->getId();
    gContainerManager->deleteObject(scroll, inventory);
}
