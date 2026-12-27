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

#include "EntertainerManager.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include <algorithm>

// The entertainer's modules: effects and playback (docs/DROIDS.md).

namespace {
const char* const kModules = "pet/droid_modules";
const uint32 kNoviceDancer = 262, kNoviceMusician = 281;

// "Effects Module Usage" (swganh wiki)
const uint64 kFirstEffect = 6000;
const int kShortestDelay = 3, kLongestDelay = 60;

// "Playback Module Usage" there: 30 seconds; how long it waits for the song: reconstructed.
const uint64 kTrackTakes = 30000;
const uint64 kWaitsForSong = 60000;

// The effects by their number in a slot; the client has an effect and a name for each.
const char* const kEffects[] = {"", "droid_effect_doves", "droid_effect_foam", "droid_effect_electric_fog", "droid_effect_confetti", "droid_effect_mind_bloom", "droid_effect_jawa_dance"};
const int kLastEffect = 6;

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(const PlayerObject* player, const char* key, int number = 0, const char* file = kModules)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

std::string text(const char* key)
{
    return std::string("@") + kModules + ":" + key;
}

bool entertains(PlayerObject* player)
{
    return player->checkSkill(kNoviceDancer) || player->checkSkill(kNoviceMusician);
}
}

//=============================================================================
//
// Effects: ten slots, played one after the other, each followed by its time.

void DroidManager::_toggleEffects(PlayerObject* player, DroidObject* droid)
{
    DroidDevice* device = deviceOf(droid);
    if (!entertains(player))
    {
        say(player, "no_skill_for_effects");
        return;
    }
    if (droid->effectsOn)
    {
        droid->effectsOn = false;
        say(player, "effects_off");
        return;
    }
    const std::vector<std::pair<int, int> >& effects = device->data().effects;
    if (effects.empty() || !effects.front().first)
    {
        say(player, "no_effects_program");
        return;
    }
    droid->effectsOn = true;
    droid->effectNext = 0;
    droid->effectAt = now() + kFirstEffect;
    say(player, "effects_started");
}

void DroidManager::_processEffects(DroidObject* droid, uint64 time)
{
    if (!droid->effectsOn || time < droid->effectAt)
    {
        return;
    }
    DroidDevice* device = deviceOf(droid);
    const std::vector<std::pair<int, int> >& effects = device->data().effects;
    // the next slot with something in it
    for (size_t i = 0; i < effects.size(); ++i)
    {
        const std::pair<int, int>& effect = effects[(droid->effectNext + i) % effects.size()];
        if (effect.first > 0 && effect.first <= kLastEffect && device->data().part(kEffects[effect.first]))
        {
            droid->effectNext = (droid->effectNext + i + 1) % effects.size();
            droid->effectAt = time + static_cast<uint64>(std::max(effect.second, kShortestDelay)) * 1000;
            gMessageLib->sendPlayClientEffectObjectMessage(std::string("clienteffect/") + kEffects[effect.first] + ".cef", "", droid);
            return;
        }
    }
    droid->effectsOn = false;
}

void DroidManager::_configureEffects(PlayerObject* player, DroidDevice* device)
{
    if (!entertains(player))
    {
        say(player, "no_skill_for_effects");
        return;
    }
    BStringVector rows;
    for (const std::pair<int, int>& effect : device->data().effects)
    {
        // The client looks up a text only if it stands alone.
        rows.push_back((effect.first > 0 && effect.first <= kLastEffect ? text(kEffects[effect.first]) : text("empty_slot")).c_str());
    }
    _ask(player, "effect_slot", device);
    gUIManager->createNewListBox(this, "droid", text("effects_set_up").c_str(), text("effects_set_up").c_str(), rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL, device->getId() + 1);
}

// The three windows: a slot, what is in it, for how long.
void DroidManager::_effectAnswered(PlayerObject* player, DroidDevice* device, const Question& question, int32 element, const std::string& typed)
{
    DroidData& data = device->data();
    if (question.what == "effect_slot")
    {
        if (element < 0 || element >= static_cast<int32>(data.effects.size()))
        {
            return;
        }
        Question& next = _ask(player, "effect", device);
        next.number = static_cast<uint64>(element);
        BStringVector rows;
        next.list.push_back(0);
        rows.push_back(text("empty_slot").c_str());
        for (int i = 1; i <= kLastEffect; ++i)
        {
            if (data.part(kEffects[i]))
            {
                next.list.push_back(static_cast<uint64>(i));
                rows.push_back(text(kEffects[i]).c_str());
            }
        }
        gUIManager->createNewListBox(this, "droid", text("effects_set_up").c_str(), text("effects_set_up").c_str(), rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL, device->getId() + 1);
        return;
    }
    if (question.what == "effect")
    {
        if (element < 0 || element >= static_cast<int32>(question.list.size()) || question.number >= data.effects.size())
        {
            return;
        }
        const uint64 chosen = question.list[static_cast<size_t>(element)];
        if (!chosen)
        {
            data.effects[question.number] = std::make_pair(0, 0);
            _save(device);
            _configureEffects(player, device);
            return;
        }
        Question& next = _ask(player, "effect_delay", device);
        next.number = question.number;
        next.list.push_back(chosen);
        gUIManager->createNewInputBox(this, "droid", text(kEffects[chosen]).c_str(), "Seconds until the next effect (3 to 60)", BStringVector(), player, SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Droid, 2);
        return;
    }
    const int seconds = atoi(typed.c_str());
    if (typed.empty() || typed.find_first_not_of("0123456789") != std::string::npos || seconds < kShortestDelay || seconds > kLongestDelay)
    {
        say(player, "invalid_delay_time");
    }
    else if (question.number < data.effects.size() && question.list.size() == 1)
    {
        data.effects[question.number] = std::make_pair(static_cast<int>(question.list.front()), seconds);
        _save(device);
    }
    _configureEffects(player, device);
}

//=============================================================================
//
// Playback. The client plays a performance's music for those who listen to the performer.

void DroidManager::_showTracks(PlayerObject* player, DroidDevice* device)
{
    if (!device->data().part("playback_modules"))
    {
        return;
    }
    BStringVector rows;
    for (const auto& track : device->data().tracks)
    {
        const PerformanceStruct* song = track.first ? gEntertainerManager->songByAudio(track.first) : NULL;
        rows.push_back(song ? song->performanceName : text("playback_blank_track").c_str());
    }
    _ask(player, "track", device);
    gUIManager->createNewListBox(this, "droid", text("playback_list_title").c_str(), text("playback_list_prompt").c_str(), rows, player, SUI_Window_Droid, SUI_LB_OTHER,
        device->getId() + 1, 0, NULL, text("playback_btn_play_record") + "|" + text("playback_btn_delete"));
}

void DroidManager::_useTrack(PlayerObject* player, DroidObject* droid, size_t track, bool erase)
{
    DroidDevice* device = deviceOf(droid);
    DroidData& data = device->data();
    if (track >= data.tracks.size() || droid->track >= 0)
    {
        return;
    }
    if (erase)
    {
        if (!data.tracks[track].first)
        {
            say(player, "playback_msg_del_track_already_empty");
            return;
        }
        data.tracks[track] = std::make_pair(0u, 0u);
        say(player, "playback_msg_del_track_deleted");
        _save(device);
        return;
    }
    if (data.power <= 0.0)
    {
        say(player, "playback_msg_play_out_of_power");
        return;
    }
    if (data.tracks[track].first)
    {
        _startTrack(droid, track);
        return;
    }
    // "While novice musician is required to program the droid, any player may use the droid"
    if (!player->checkSkill(kNoviceMusician))
    {
        gMessageLib->SendSystemMessage(L"You must be a Novice Musician to record a song.", player);
        return;
    }
    if (player->getPerformingState() != PlayerPerformance_None)
    {
        say(player, "playback_msg_rec_fail_already_playing");
        return;
    }
    droid->track = static_cast<int>(track);
    droid->records = true;
    droid->recorded = 0;
    droid->trackUntil = now() + kWaitsForSong;
    say(player, "playback_msg_rec_start");
}

// He has begun or changed a song, or stopped.
void DroidManager::plays(PlayerObject* player, bool begins)
{
    DroidObject* droid = calledBy(player->getId());
    if (!droid || droid->track < 0 || !droid->records)
    {
        return;
    }
    const PerformanceStruct* song = static_cast<PerformanceStruct*>(player->getPerformance());
    if (begins && player->getPerformingState() == PlayerPerformance_Music && song && !droid->recorded)
    {
        droid->recorded = song->instrumentAudioId;
        droid->trackUntil = now() + kTrackTakes;
        say(player, "playback_msg_rec_begun");
        return;
    }
    if (droid->recorded)
    {
        droid->track = -1;
        droid->records = false;
        say(player, begins ? "playback_msg_rec_fail_corrupted" : "playback_msg_rec_fail_not_finished");
    }
}

void DroidManager::_startTrack(DroidObject* droid, size_t track)
{
    DroidDevice* device = deviceOf(droid);
    droid->track = static_cast<int>(track);
    droid->records = false;
    droid->trackUntil = now() + kTrackTakes;
    droid->setPerformanceId(device->data().tracks[track].first);
    gMessageLib->sendPerformanceId(droid);
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
    if (master && master->getPerformingState() == PlayerPerformance_None && !master->getEntertainerListenToId())
    {
        master->setEntertainerListenToId(droid->getId());
        gMessageLib->sendListenToId(master);
    }
    LOG(INFO) << "Droid " << device->getId() << " plays " << device->data().tracks[track].first;
}

void DroidManager::_stopTrack(DroidObject* droid)
{
    if (droid->track < 0)
    {
        return;
    }
    droid->track = -1;
    droid->records = false;
    droid->setPerformanceId(0);
    gMessageLib->sendPerformanceId(droid);
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
    if (master && master->getEntertainerListenToId() == droid->getId())
    {
        master->setEntertainerListenToId(0);
        gMessageLib->sendListenToId(master);
    }
}

void DroidManager::_processTrack(DroidObject* droid, uint64 time)
{
    if (droid->track < 0 || time < droid->trackUntil)
    {
        return;
    }
    DroidDevice* device = deviceOf(droid);
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
    if (!droid->records)
    {
        // The song goes on until it is stopped; the client repeats it by itself.
        droid->trackUntil = time + kTrackTakes;
        return;
    }
    const size_t track = static_cast<size_t>(droid->track);
    droid->track = -1;
    droid->records = false;
    if (droid->recorded && track < device->data().tracks.size())
    {
        device->data().tracks[track] = std::make_pair(droid->recorded, 0u);
        _save(device);
    }
    if (master)
    {
        say(master, droid->recorded ? "playback_msg_rec_complete" : "playback_msg_rec_timeout");
    }
}
