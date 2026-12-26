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

#include "AreaTrack.h"

#include <algorithm>
#include <cmath>

#include "Common/OutOfBand.h"
#include "Common/ScoutRules.h"

#include "AttackableCreature.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "SpatialIndexManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "MessageLib/MessageLib.h"

using ::common::OutOfBand;

namespace
{
// Who has gone further than this has moved, in metres. Our own choice.
const float kStaysWithin = 1.0f;
// No list is longer; the nearest are on it. Our own choice.
const size_t kMostRows = 200;

struct Trace
{
    std::string	name;
    glm::vec3	way;
    float		metres;
};

void tell(PlayerObject* player, const char* text)
{
    gMessageLib->SendSystemMessage(OutOfBand("skl_use", text), player);
}

bool knows(PlayerObject* player, const char* ability)
{
    return player->verifyAbility(BString(ability).getCrc());
}

std::string fullName(CreatureObject* creature)
{
    std::string name = creature->getFirstName().getLength() ? creature->getFirstName().getAnsi() : "";
    const std::string last = creature->getLastName().getLength() ? creature->getLastName().getAnsi() : "";
    return last.empty() ? name : name + " " + last;
}
} // namespace

//=============================================================================

std::vector<AreaTrack::Kind> AreaTrack::_kinds(PlayerObject* player)
{
    std::vector<Kind> kinds;
    if (knows(player, "areatrack_animal"))
    {
        kinds.push_back(Animals);
    }
    if (knows(player, "areatrack_npc"))
    {
        kinds.push_back(People);
    }
    if (knows(player, "areatrack_player"))
    {
        kinds.push_back(Players);
    }
    return kinds;
}

void AreaTrack::start(PlayerObject* player)
{
    if (mSearches.count(player->getId()))
    {
        tell(player, "sys_scan_already");
        return;
    }
    if (player->getParentId())
    {
        tell(player, "sys_scan_inside");
        return;
    }
    static const char* const kRows[] = {"@skl_use:st_animals", "@skl_use:st_people", "@skl_use:st_players"};
    BStringVector rows;
    for (Kind kind : _kinds(player))
    {
        rows.push_back(kRows[kind]);
    }
    if (!rows.empty())
    {
        gUIManager->createNewListBox(this, "handleAreaTrack", "@skl_use:scan_type_t", "@skl_use:scan_type_d", rows, player,
                                     SUI_Window_AreaTrack_ListBox, SUI_LB_OKCANCEL);
    }
}

void AreaTrack::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    if (!player || action != 0 || window->getWindowType() != SUI_Window_AreaTrack_ListBox)
    {
        return;
    }
    // He may have done something else meanwhile.
    const std::vector<Kind> kinds = _kinds(player);
    if (element < 0 || element >= static_cast<int32>(kinds.size()) || player->isDead() || player->isIncapacitated())
    {
        return;
    }
    if (mSearches.count(player->getId()))
    {
        tell(player, "sys_scan_already");
        return;
    }
    if (player->getParentId() || player->states.checkState(CreatureState_Combat))
    {
        tell(player, player->getParentId() ? "sys_scan_inside" : "sys_scan_combat");
        return;
    }
    Search search;
    search.kind = kinds[element];
    search.where = player->getWorldPosition();
    search.ends = gWorldManager->GetCurrentGlobalTick() + static_cast<uint64>(mRules["track_seconds"] * 1000);
    mSearches[player->getId()] = search;
    tell(player, "sys_scan_begin");
    gMessageLib->sendCreatureAnimation(player, BString("forage"));
}

//=============================================================================

void AreaTrack::process()
{
    const uint64 now = gWorldManager->GetCurrentGlobalTick();
    for (auto next = mSearches.begin(); next != mSearches.end(); )
    {
        const auto search = next++;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(search->first));
        if (player && player->states.checkState(CreatureState_Combat))
        {
            tell(player, "sys_scan_combat");
        }
        else if (player && glm::distance(player->getWorldPosition(), search->second.where) > kStaysWithin)
        {
            tell(player, "sys_scan_moved");
        }
        else if (player && !player->isDead() && !player->isIncapacitated())
        {
            if (search->second.ends > now)
            {
                continue;
            }
            _tell(player, search->second.kind);
        }
        mSearches.erase(search);
    }
}

void AreaTrack::_tell(PlayerObject* player, Kind kind)
{
    const glm::vec3 here = player->getWorldPosition();
    const float range = static_cast<float>(mRules["track_range"]);

    zmap* grid = gSpatialIndexManager->getGrid();
    ObjectListType around;
    grid->GetCustomRangeCellContents(grid->getCellId(here.x, here.z), static_cast<uint32>(range / (MAPWIDTH / GRIDWIDTH)) + 1, &around,
                                     Bucket_Creatures);
    // Each once: the grid's lists overlap.
    std::vector<Trace> traces;
    for (Object* object : ObjectSet(around.begin(), around.end()))
    {
        CreatureObject* creature = dynamic_cast<CreatureObject*>(object);
        if (!creature || creature == player || creature->isDead() || creature->getParentId())
        {
            continue;
        }
        const glm::vec3 way = creature->getWorldPosition() - here;
        const float metres = std::sqrt(way.x * way.x + way.z * way.z);
        if (metres > range)
        {
            continue;
        }
        std::string name;
        if (PlayerObject* other = dynamic_cast<PlayerObject*>(creature))
        {
            // A CSR in god mode leaves no tracks.
            name = kind == Players && other->isConnected() && !other->isGod() ? fullName(other) : "";
        }
        else if (kind != Players && (creature->getType() == ObjType_Creature || creature->getType() == ObjType_NPC)
            && creature->getCreoGroup() != CreoGroup_AttackableObject && creature->getCreoGroup() != CreoGroup_Vehicle
            && creature->getCreoGroup() != CreoGroup_Shuttle)
        {
            AttackableCreature* wild = dynamic_cast<AttackableCreature*>(creature);
            const bool animal = wild && ScoutManager::isAnimal(wild);
            if (animal == (kind == Animals) && (!wild || wild->isSpawned()))
            {
                name = fullName(creature);
                name = name.empty() ? gScoutManager->nameOf(creature) : name;
            }
        }
        if (!name.empty())
        {
            traces.push_back(Trace{name, way, metres});
        }
    }
    if (traces.empty())
    {
        tell(player, "sys_scan_nothing");
        return;
    }
    // By distance only for whom the window tells it.
    const bool distance = knows(player, "areatrack_distance");
    std::sort(traces.begin(), traces.end(), [] (const Trace& one, const Trace& other) { return one.metres < other.metres; });
    traces.resize(std::min(traces.size(), kMostRows));
    if (!distance)
    {
        std::stable_sort(traces.begin(), traces.end(), [] (const Trace& one, const Trace& other) { return one.name < other.name; });
    }
    const bool direction = knows(player, "areatrack_direction");
    BStringVector rows;
    for (const Trace& trace : traces)
    {
        std::string row = trace.name;
        if (direction)
        {
            row += std::string(" (") + ::common::CompassDirection(trace.way.x, trace.way.z);
            row += distance ? " " + std::to_string(static_cast<int32>(trace.metres)) + "m)" : ")";
        }
        rows.push_back(row.c_str());
    }
    gUIManager->createNewListBox(this, "handleAreaTrackResults", "@skl_use:scan_results_t", "@skl_use:scan_results_d", rows, player,
                                 SUI_Window_AreaTrackResults_ListBox, SUI_LB_OKCANCEL);
}
