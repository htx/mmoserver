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

#include "SlicingManager.h"

#include "Buff.h"
#include "ContainerManager.h"
#include "CraftingTool.h"
#include "Inventory.h"
#include "LootManager.h"
#include "MissionTerminal.h"
#include "ObjectController.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "Trade.h"
#include "TradeManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "Weapon.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "Common/WornArmor.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>

#include <cppconn/resultset.h>

SlicingManager* SlicingManager::mSingleton = NULL;

namespace {
// The client has no number of its own for "Slice"; this one is for whatever a server wants.
const RadialIdentifier kMenu_Slice = radId_serverMenu1;

const char* const kFile = "slicing/slicing";

// The database didn't answer, twice.
const int64 kSliceFailed = -100;
// The thing had been sliced before.
const int64 kSliceTwice = -2;

// As for vendors: the zone waits with it, in seconds.
const char* const kNoLongWait = "SET STATEMENT innodb_lock_wait_timeout = 2, lock_wait_timeout = 2 FOR ";

const char* const kDamageMin = "cat_wpn_damage.wpn_damage_min";
const char* const kDamageMax = "cat_wpn_damage.wpn_damage_max";
const char* const kSpeed = "wpn_attack_speed";
const char* const kArmorRating = "armor_rating";
const char* const kUses = "counter_uses_remaining";
// internal: what has been made of a thing, or that it is spoilt
const char* const kMark = "slice";
const char* const kLock = "lock_mechanism";
const char* const kWrongState = "error_message:wrong_state";

// The special protections and what a piece is vulnerable to are lists of their own, which no
// slice touches (three guides of 2004).
const char* const kEffectiveness[] = {
    "cat_armor_effectiveness.armor_eff_kinetic", "cat_armor_effectiveness.armor_eff_energy", "cat_armor_effectiveness.armor_eff_blast",
    "cat_armor_effectiveness.armor_eff_stun", "cat_armor_effectiveness.armor_eff_restraint", "cat_armor_effectiveness.armor_eff_elemental_heat",
    "cat_armor_effectiveness.armor_eff_elemental_cold", "cat_armor_effectiveness.armor_eff_elemental_acid",
    "cat_armor_effectiveness.armor_eff_elemental_electrical"
};
const char* const kEncumbrance[] = {
    "cat_armor_encumbrance.armor_health_encumbrance", "cat_armor_encumbrance.armor_action_encumbrance", "cat_armor_encumbrance.armor_mind_encumbrance"
};

// Families of buffs: the next missions pay more, and no terminal for a while.
const char* const kPay = "slicing.pay";
const char* const kWait = "slicing.wait";

// As far as the client offers the entry in a terminal's menu, and keeps its window open.
const float kTerminalRange = 16.0f;
// For so long nobody else can slice the terminal that he is at (our own choice).
const uint64 kTerminalHeld = 2 * 60 * 1000;

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(PlayerObject* player, const std::string& key, const std::string& file = kFile, int32 number = 0)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

// "file:key"
void sayText(PlayerObject* player, const std::string& text, int32 number)
{
    const size_t colon = text.find(':');
    say(player, text.substr(colon + 1), text.substr(0, colon), number);
}

// the database refused what the zone would have done, or didn't answer: then it can have been
// done all the same
void sayFailed(PlayerObject* player, int64 outcome)
{
    gMessageLib->SendSystemMessage(outcome != kSliceFailed ? L"Nothing has been changed. Please try again later."
        : L"There was no answer: this may have been done or not. Please check before you try again.", player);
}

BString text(const std::string& key)
{
    return (std::string("@") + kFile + ":" + key).c_str();
}

bool canAct(PlayerObject* player)
{
    return player && player->isConnected() && player->getInventory() && !player->isIncapacitated() && !player->isDead();
}

bool isAt(PlayerObject* player, TangibleObject* terminal)
{
    return glm::distance(player->getWorldPosition(), terminal->getWorldPosition()) <= kTerminalRange;
}

int32 roll(int32 highest)
{
    return static_cast<int32>(gRandom->getRand() % (highest + 1));
}

std::string valueOf(Item* item, const char* name)
{
    return item->hasAttribute(name) ? item->getAttribute<std::string>(name) : "";
}

// The names and values are the server's own: nothing in them has to be escaped.
std::string asJson(const std::vector<std::pair<std::string, std::string> >& attributes)
{
    std::string json = "[";
    for (const auto& attribute : attributes)
    {
        json += (json.size() > 1 ? ", " : "") + std::string("{\"name\": \"") + attribute.first + "\", \"value\": \"" + attribute.second + "\"}";
    }
    return json + "]";
}
}

//=============================================================================

void SlicingManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new SlicingManager(database);
    }
}

SlicingManager::SlicingManager(Database* database) : mDatabase(database)
{
    // Loaded once at start; without migration 181 nothing can be sliced.
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT name, value FROM %s.slicing_settings", mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mSettings[result->getResultSet()->getString(1).c_str()] = result->getResultSet()->getInt64(2);
        }
        mDatabase->destroyResult(result);
    }
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT s.skill_id, r.what, r.lowest, r.highest FROM %s.slicing_results r INNER JOIN %s.skills s ON (s.skill_name = r.skill)",
        mDatabase->galaxy(), mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            sql::ResultSet& row = *result->getResultSet();
            mResults.push_back(Result{row.getUInt(1), row.getString(2).c_str(), common::SliceRange{row.getInt(3), row.getInt(4)}});
        }
        mDatabase->destroyResult(result);
    }
    // Without migration 182 there are no locked containers.
    if (DatabaseResult* result = mDatabase->executeSynchSql("SELECT pool, weight FROM %s.slicing_crate_pools", mDatabase->galaxy()))
    {
        while (result->getResultSet() && result->getResultSet()->next())
        {
            mCratePools.push_back(result->getResultSet()->getString(1).c_str());
            mCrateWeights.push_back(result->getResultSet()->getUInt(2));
        }
        mDatabase->destroyResult(result);
    }
    LOG(INFO) << "SlicingManager: " << mResults.size() << " results, " << mCratePools.size() << " pools for containers";
}

int64 SlicingManager::_setting(const std::string& name, int64 otherwise) const
{
    const auto setting = mSettings.find(name);
    return setting != mSettings.end() ? setting->second : otherwise;
}

void SlicingManager::_reward(PlayerObject* player, const std::string& setting, int64 otherwise) const
{
    gSkillManager->addExperience(XpType_slicing, static_cast<int32>(_setting(setting, otherwise)), player);
}

//=============================================================================
//
// One of the sf_Slice functions, once more if it failed with an error: it may have gone
// through all the same with only the answer lost, and they answer the same the second time.

int64 SlicingManager::_ask(const std::string& function, PlayerObject* player, Item* item, const DatabaseParams& more)
{
    DatabaseParams params = {std::to_string(player->getId()), std::to_string(item->getId())};
    params.insert(params.end(), more.begin(), more.end());
    std::string places;
    for (size_t i = 0; i < params.size(); ++i)
    {
        places += i ? ", ?" : "?";
    }
    int64 outcome = kSliceFailed;
    for (int i = 0; i < 2 && outcome == kSliceFailed; ++i)
    {
        if (DatabaseResult* result = mDatabase->executePrepared(std::string(kNoLongWait) + "SELECT " + mDatabase->galaxy() + "." + function + "(" + places + ")", params))
        {
            if (result->getResultSet() && result->getResultSet()->next())
            {
                outcome = result->getResultSet()->getInt64(1);
            }
            mDatabase->destroyResult(result);
        }
    }
    LOG(INFO) << "Slicing: " << function << " of " << item->getId() << ", asked by " << player->getId() << ": " << outcome;
    return outcome;
}

//=============================================================================
//
// What can be sliced. Lightsabers can't (patch notes, Publish 9); grenades and heavy weapons
// can ("From Novice to Master", a Commando's guide of 2003 and 2004). Of what is worn only
// armor: no clothes (patch notes, Publish 5), nor belts and the like that protect from nothing.

bool SlicingManager::_kindOf(TangibleObject* thing, common::SliceKind& kind) const
{
    if (MissionTerminal* terminal = dynamic_cast<MissionTerminal*>(thing))
    {
        kind = common::SliceKind_Terminal;
        return terminal->givesMissions();
    }
    Item* item = dynamic_cast<Item*>(thing);
    if (item && item->getItemType() == ItemType_LockedContainer)
    {
        kind = common::SliceKind_Container;
        return !mCratePools.empty();
    }
    if (item && item->getItemFamily() == ItemFamily_Wearable)
    {
        kind = common::SliceKind_Armor;
        return common::ArmorLevel(valueOf(item, kArmorRating)) > 0;
    }
    Weapon* weapon = dynamic_cast<Weapon*>(thing);
    if (!weapon || weapon->getGroup() == WeaponGroup_Saber || std::string(weapon->getModelString().getAnsi()).find("lightsaber") != std::string::npos)
    {
        return false;
    }
    kind = common::SliceKind_Weapon;
    return common::CanSliceWeapon(valueOf(weapon, kDamageMin), valueOf(weapon, kDamageMax), valueOf(weapon, kSpeed));
}

// In his inventory or a bag: not worn or held, not in a house, nor packed in a factory crate
// (our own choice for the first), nor just being made.
bool SlicingManager::_hasWithHim(PlayerObject* player, Item* item) const
{
    return player->getTrade()->hasWithHim(item) && !dynamic_cast<CraftingTool*>(gWorldManager->getObjectById(item->getParentId()));
}

//=============================================================================

RadialMenuPtr SlicingManager::menuFor(PlayerObject* player, TangibleObject* thing) const
{
    common::SliceKind kind;
    if (mResults.empty() || !_kindOf(thing, kind) || !player->verifyAbility(BString(common::SliceTexts(kind).ability).getCrc())
            || (kind != common::SliceKind_Terminal && !_hasWithHim(player, dynamic_cast<Item*>(thing))))
    {
        return RadialMenuPtr();
    }

    RadialMenuPtr menu(new RadialMenu());
    uint8 last = 0;
    if (MenuItemList* own = thing->getMenuList())
    {
        for (const MenuItem* entry : *own)
        {
            menu->addItem(entry->sItem, entry->sSubMenu, static_cast<RadialIdentifier>(entry->sIdentifier), entry->sOption);
            last = std::max(last, entry->sItem);
        }
    }
    menu->addItem(last + 1, 0, kMenu_Slice, radAction_ObjCallback, text("slice").getAnsi());
    return menu;
}

void SlicingManager::menuChosen(PlayerObject* player, TangibleObject* thing, uint32 entry)
{
    common::SliceKind kind;
    if (entry != kMenu_Slice || mResults.empty() || !_kindOf(thing, kind))
    {
        return;
    }
    const Refusal refusal = _whyNot(player, kind, thing);
    if (!refusal.text.empty())
    {
        sayText(player, refusal.text, refusal.number);
        return;
    }
    // What he was at before is dropped: his client may have lost its window.
    // A terminal he had begun at stays his only for what is left of the time.
    _openWindow(player, Job{kind, thing->getId(), roll(1) ? common::SliceWire_Red : common::SliceWire_Blue, false, std::string(common::SliceTexts(kind).name) + "_0", 0,
        kind == common::SliceKind_Terminal ? mHolds.until(player->getId(), thing->getId(), now(), kTerminalHeld) : 0});
}

void SlicingManager::forget(PlayerObject* player)
{
    mJobs.erase(player->getId());
}

//=============================================================================
//
// The client offers nothing that it can't do, but it is the client's word: anything can
// have changed since the menu or the last window.

SlicingManager::Refusal SlicingManager::_whyNot(PlayerObject* player, common::SliceKind kind, TangibleObject* thing) const
{
    if (!canAct(player) || !player->verifyAbility(BString(common::SliceTexts(kind).ability).getCrc()))
    {
        return Refusal{kWrongState, 0};
    }
    return kind == common::SliceKind_Terminal ? _whyNotTerminal(player, thing) : _whyNotItem(player, kind, dynamic_cast<Item*>(thing));
}

SlicingManager::Refusal SlicingManager::_whyNotItem(PlayerObject* player, common::SliceKind kind, Item* item) const
{
    if (!_hasWithHim(player, item) || player->getTrade()->isOffered(item) || player->getTrade()->isHeld(item))
    {
        return Refusal{kWrongState, 0};
    }
    const std::string file = std::string(kFile) + ":";
    if (item->hasInternalAttribute(kMark))
    {
        return Refusal{file + (kind == common::SliceKind_Container ? "broken" : "already_sliced"), 0};
    }
    const common::SliceKindTexts& texts = common::SliceTexts(kind);
    if (_kitFor(kind) && !_findTool(player, _kitFor(kind)))
    {
        return Refusal{file + texts.noKit, 0};
    }
    if (kind == common::SliceKind_Container)
    {
        // The open one takes the place of the locked one in his inventory; out of a bag it
        // needs a place of its own.
        Inventory* inventory = player->getInventory();
        const int64 places = _setting("container_items", 3) + (item->getParentId() == inventory->getId() ? 0 : 1);
        if (!inventory->checkCapacity(static_cast<uint8>(places), player, false))
        {
            return Refusal{"error_message:inv_full", 0};
        }
    }
    return Refusal{"", 0};
}

// The wait goes for all terminals ("two minute delay per player", patch notes of July 2003).
// A slicer who is dead, incapacitated, gone or just doing nothing keeps nobody from the
// terminal.
SlicingManager::Refusal SlicingManager::_whyNotTerminal(PlayerObject* player, TangibleObject* terminal) const
{
    const std::string file = std::string(kFile) + ":";
    for (const Buff& buff : player->getBuffs())
    {
        if (buff.family == kWait && buff.ends > now())
        {
            return Refusal{file + "not_yet", common::SecondsLeft(buff.ends, now())};
        }
    }
    for (const auto& other : mJobs)
    {
        if (other.second.thing != terminal->getId() || other.first == player->getId() || other.second.holdsUntil <= now())
        {
            continue;
        }
        PlayerObject* slicer = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(other.first));
        if (canAct(slicer) && isAt(slicer, terminal))
        {
            return Refusal{file + "slicing_underway", 0};
        }
    }
    return Refusal{isAt(player, terminal) ? "" : "system_msg:out_of_range", 0};
}

int32 SlicingManager::_usesOf(Item* tool)
{
    return tool->hasAttribute(kUses) ? tool->getAttribute<int>(kUses) : 1;
}

Item* SlicingManager::_findTool(PlayerObject* player, uint32 type) const
{
    Item* found = NULL;
    for (Item* item : player->getInventory()->belongings())
    {
        if (item->getItemType() == type && _hasWithHim(player, item) && !player->getTrade()->isOffered(item) && !player->getTrade()->isHeld(item)
                && (!found || _usesOf(item) < _usesOf(found)))
        {
            found = item;
        }
    }
    return found;
}

//=============================================================================

void SlicingManager::_openWindow(PlayerObject* player, Job job)
{
    BStringVector rows;
    for (const std::string& row : job.cut ? common::SliceSecondRows(job.right) : common::SliceFirstRows())
    {
        rows.push_back(text(row));
    }
    // the client closes it when he walks away from the terminal
    const bool terminal = job.kind == common::SliceKind_Terminal;
    job.window = gUIManager->createNewListBox(this, "slicing", text("title"), text(job.prompt), rows, player, SUI_Window_Slicing, SUI_LB_OKCANCEL,
        terminal ? job.thing : 0, terminal ? kTerminalRange : 0);
    mJobs[player->getId()] = job;
}

void SlicingManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    const auto open = player ? mJobs.find(player->getId()) : mJobs.end();
    if (open == mJobs.end() || open->second.window != window->getId())
    {
        return;
    }
    const Job job = open->second;
    mJobs.erase(open);
    // closed: he hasn't tried, and can begin again
    if (action != 0)
    {
        return;
    }

    TangibleObject* thing = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(job.thing));
    common::SliceKind kind;
    const Refusal refusal = thing && _kindOf(thing, kind) && kind == job.kind ? _whyNot(player, job.kind, thing) : Refusal{kWrongState, 0};
    if (!refusal.text.empty())
    {
        sayText(player, refusal.text, refusal.number);
        return;
    }
    if (job.cut)
    {
        _secondWindow(player, job, thing, element);
    }
    else
    {
        _firstWindow(player, job, thing, element);
    }
}

void SlicingManager::_firstWindow(PlayerObject* player, Job job, TangibleObject* thing, int32 row)
{
    const common::SliceStep step = common::SliceFirstStep(row, job.right);
    if (step == common::SliceStep_None)
    {
        return;
    }
    if (step == common::SliceStep_Clamp || step == common::SliceStep_Analyzer)
    {
        const bool clamp = step == common::SliceStep_Clamp;
        Item* tool = _findTool(player, clamp ? ItemType_MolecularClamp : ItemType_FlowAnalyzerNode);
        if (!tool)
        {
            say(player, clamp ? "no_clamp" : "no_node");
        }
        else if (_use(player, tool))
        {
            say(player, clamp ? "used_clamp" : "used_node");
            job.prompt = common::SliceToolText(job.kind, clamp,
                clamp ? job.right : common::SliceNodeSays(job.right, 1 + roll(99), static_cast<int>(_setting("analyzer_chance", 75))));
        }
        else
        {
            return;
        }
        _openWindow(player, job);
        return;
    }

    Item* knife = _findTool(player, ItemType_PrecisionLaserKnife);
    if (!knife)
    {
        say(player, "no_knife");
        _openWindow(player, job);
        return;
    }
    if (job.kind != common::SliceKind_Terminal && !_mayCut(player, job.kind, dynamic_cast<Item*>(thing), knife))
    {
        return;
    }
    if (step == common::SliceStep_CutWrong)
    {
        if (job.kind == common::SliceKind_Terminal)
        {
            _endAtTerminal(player, false);
            return;
        }
        // Examining it tells of it: a container says so by its lock, weapons and armor look altered
        // too, as players saw it in January 2005. It warns a buyer that nobody can slice it
        // any more.
        Attributes changes;
        if (job.kind == common::SliceKind_Container)
        {
            changes.push_back(std::make_pair(kLock, "@obj_attr_n:broken"));
        }
        if (_end(player, job, dynamic_cast<Item*>(thing), "failed", 0, changes))
        {
            say(player, common::SliceTexts(job.kind).failed);
        }
        return;
    }
    if (_useKnife(player, knife))
    {
        job.cut = true;
        job.prompt = std::string(common::SliceTexts(job.kind).name) + "_1";
        _openWindow(player, job);
    }
}

void SlicingManager::_secondWindow(PlayerObject* player, Job job, TangibleObject* thing, int32 row)
{
    const common::SliceStep step = common::SliceSecondStep(row, job.right);
    if (step == common::SliceStep_None)
    {
        return;
    }
    if (step == common::SliceStep_Look)
    {
        job.prompt = std::string(common::SliceTexts(job.kind).name) + "_examine";
        _openWindow(player, job);
        return;
    }
    if (!_findTool(player, ItemType_PrecisionLaserKnife))
    {
        say(player, "no_knife");
        _openWindow(player, job);
        return;
    }
    switch (job.kind)
    {
    case common::SliceKind_Terminal:
        _endAtTerminal(player, true);
        break;
    case common::SliceKind_Container:
        _openCrate(player, dynamic_cast<Item*>(thing));
        break;
    default:
        _improve(player, job, dynamic_cast<Item*>(thing));
        break;
    }
}

//=============================================================================
//
// Damage or speed, effectiveness or encumbrance: one as likely as the other (players' counts:
// 885 to 886 and 1199 to 1214).

void SlicingManager::_improve(PlayerObject* player, const Job& job, Item* item)
{
    if (job.kind == common::SliceKind_Armor)
    {
        _improveArmor(player, job, item);
        return;
    }

    const int32 percent = _rollPercent(player, "weapon");
    const bool damage = roll(1) == 0;
    Attributes changes;
    if (damage)
    {
        changes.push_back(std::make_pair(kDamageMin, common::SlicedDamage(valueOf(item, kDamageMin), percent)));
        changes.push_back(std::make_pair(kDamageMax, common::SlicedDamage(valueOf(item, kDamageMax), percent)));
    }
    else
    {
        changes.push_back(std::make_pair(kSpeed, common::SlicedSpeed(valueOf(item, kSpeed), percent)));
    }

    if (_end(player, job, item, damage ? "damage" : "speed", percent, changes))
    {
        say(player, damage ? "dam_mod" : "spd_mod", kFile, percent);
        _reward(player, "experience_item", 250);
    }
}

// Ready-made armor has no encumbrance, "-". Half of its slices make that less all the same
// and change nothing, as a shield generator without any could get one (Smuggler FAQ v1.47).

void SlicingManager::_improveArmor(PlayerObject* player, const Job& job, Item* item)
{
    bool weighs = false;
    for (const char* name : kEncumbrance)
    {
        weighs = weighs || common::EncumbranceOf(valueOf(item, name)) > 0;
    }
    const bool effectiveness = roll(1) == 0 || (!weighs && !_setting("armor_no_encumbrance", 1));
    const int32 percent = _rollPercent(player, effectiveness ? "effectiveness" : "encumbrance");
    const int limit = static_cast<int>(_setting("effectiveness_max", 90));

    Attributes changes;
    if (effectiveness)
    {
        for (const char* name : kEffectiveness)
        {
            if (item->hasAttribute(name))
            {
                changes.push_back(std::make_pair(name, common::SlicedEffectiveness(valueOf(item, name), percent, limit)));
            }
        }
    }
    else
    {
        for (const char* name : kEncumbrance)
        {
            if (item->hasAttribute(name))
            {
                changes.push_back(std::make_pair(name, common::SlicedEncumbrance(valueOf(item, name), percent)));
            }
        }
    }

    if (_end(player, job, item, effectiveness ? "effectiveness" : "encumbrance", percent, changes))
    {
        say(player, effectiveness ? "eff_mod" : "enc_mod", kFile, percent);
        _reward(player, "experience_item", 250);
    }
}

// The best of his skills says how much.
int32 SlicingManager::_rollPercent(PlayerObject* player, const std::string& what) const
{
    std::vector<common::SliceRange> his;
    for (const Result& result : mResults)
    {
        if (result.what == what && player->checkSkill(result.skill))
        {
            his.push_back(result.range);
        }
    }
    const common::SliceRange range = common::BestSliceRange(his);
    const common::SliceRolls rolls = common::SliceRollsFor(range.lowest, range.highest);
    return range.lowest + roll(rolls.first) + roll(rolls.second);
}

//=============================================================================
//
// A locked container becomes an open one, with room for more. What is in it is only rolled
// now: until here there was nothing that somebody could have taken out.

void SlicingManager::_openCrate(PlayerObject* player, Item* crate)
{
    Item* knife = _findTool(player, ItemType_PrecisionLaserKnife);
    const int32 charges = _usesOf(knife);
    const int64 opened = _ask("sf_SliceCrate", player, crate, {std::to_string(knife->getId()), std::to_string(charges), _rollContents()});
    if (opened <= 0)
    {
        _refused(player, common::SliceKind_Container, crate, opened);
        return;
    }
    _used(player, knife, charges - 1);
    say(player, charges == 1 ? "used_up_knife" : "used_knife");
    // the database has replaced it already
    _used(player, crate, 0);
    say(player, "container_success");
    _reward(player, "experience_item", 250);
    // It comes like what is fetched at the bazaar. Whoever leaves meanwhile finds it at his
    // next login.
    gObjectFactory->createIteminInventory(gTradeManager, opened, TanGroup_Item);
}

// As sf_SliceCrate reads it.
std::string SlicingManager::_rollContents() const
{
    uint32 all = 0;
    for (uint32 weight : mCrateWeights)
    {
        all += weight;
    }
    const int32 most = std::max(static_cast<int32>(_setting("container_items", 3)), 1);
    const int things = common::ThingsInCrate(1 + roll(99), static_cast<int>(_setting("container_empty", 1)), 1 + roll(most - 1));
    std::string json = "[";
    for (int i = 0; i < things && all; ++i)
    {
        const int pool = common::PickByWeight(mCrateWeights, roll(all - 1));
        uint32 family = 0, type = 0;
        if (pool >= 0 && gLootManager->pick(mCratePools[pool], family, type))
        {
            json += (json.size() > 1 ? ", " : "") + std::string("{\"family\": ") + std::to_string(family) + ", \"type\": " + std::to_string(type) + "}";
        }
    }
    return json + "]";
}

//=============================================================================
//
// Nothing changes at the terminal: it is the smuggler whose next missions pay more, by one
// percentage for the whole list (MissionManager::listRequest). Several don't add up, the
// highest counts (our own choice). It ends with his death, the wait doesn't.

void SlicingManager::_endAtTerminal(PlayerObject* player, bool right)
{
    if (!_useKnife(player, _findTool(player, ItemType_PrecisionLaserKnife)))
    {
        return;
    }

    // whoever cuts has not just kept others away
    mHolds.forget(player->getId());

    Buff wait;
    wait.family = kWait;
    // takes the place of one that has just run out
    wait.same = common::SameBuff::StrongerWins;
    wait.lasts = _setting("terminal_wait", 120) * 1000;
    wait.outlivesDeath = true;
    player->addBuff(wait);

    if (!right)
    {
        say(player, common::SliceTexts(common::SliceKind_Terminal).failed);
        return;
    }
    const int32 lowest = static_cast<int32>(_setting("terminal_pay_lowest", 25));
    Buff pay;
    pay.family = kPay;
    pay.same = common::SameBuff::StrongerWins;
    pay.strength = lowest + roll(std::max(static_cast<int32>(_setting("terminal_pay_highest", 50)) - lowest, 0));
    pay.lasts = _setting("terminal_pay_minutes", 60) * 60 * 1000;
    pay.uses = 1;
    pay.amounts[kSlicedPay] = pay.strength;
    player->addBuff(pay);
    say(player, "terminal_success");
    _reward(player, "experience_terminal", 100);
}

//=============================================================================
//
// First the database, all of it at once, then what the zone has in memory. The knife's charge
// is told before the result.

bool SlicingManager::_end(PlayerObject* player, const Job& job, Item* item, const std::string& outcome, int32 percent, Attributes changes)
{
    if (*common::SliceTexts(job.kind).altered)
    {
        changes.push_back(std::make_pair(common::SliceTexts(job.kind).altered, ""));
    }
    Item* knife = _findTool(player, ItemType_PrecisionLaserKnife);
    Item* kit = _kitFor(job.kind) ? _findTool(player, _kitFor(job.kind)) : NULL;
    const int32 charges = _usesOf(knife);

    const int64 answer = _ask("sf_SliceEnd", player, item, {std::to_string(knife->getId()), std::to_string(charges),
        std::to_string(kit ? kit->getId() : 0), common::SliceTexts(job.kind).name, outcome, std::to_string(percent), asJson(changes)});
    if (answer != 1)
    {
        _refused(player, job.kind, item, answer);
        return false;
    }

    _used(player, knife, charges - 1);
    say(player, charges == 1 ? "used_up_knife" : "used_knife");
    if (kit)
    {
        _used(player, kit, 0);
    }

    // It is written already. The mark is internal: no client gets it.
    const bool failed = outcome == "failed";
    item->addInternalAttribute(kMark, failed ? outcome : outcome + " " + std::to_string(percent));
    for (const auto& change : changes)
    {
        if (item->hasAttribute(change.first.c_str()))
        {
            item->setAttribute(change.first.c_str(), change.second);
        }
        else
        {
            item->addAttribute(change.first.c_str(), change.second);
        }
    }
    if (!failed && item->hasInternalAttribute("insured") && item->getInternalAttribute<bool>("insured"))
    {
        item->setInternalAttribute("insured", "0");
        item->setTypeOptions(item->getTypeOptions() & ~static_cast<uint32>(4));
        (void)gMessageLib->sendUpdateTypeOption(item, player);
    }
    item->sendAttributes(player);
    return true;
}

void SlicingManager::_refused(PlayerObject* player, common::SliceKind kind, Item* item, int64 answer)
{
    if (answer != kSliceTwice)
    {
        sayFailed(player, answer);
        return;
    }
    // the database knows better: its values come with the next login
    item->addInternalAttribute(kMark, "failed");
    say(player, kind == common::SliceKind_Container ? "broken" : "already_sliced");
}

//=============================================================================
//
// Asked before anything tells him whether it is the right wire. The zone knows of what has
// just been moved before the database does, and the two cuts change different things: if only the
// wrong one were refused, he could try until he is not.

bool SlicingManager::_mayCut(PlayerObject* player, common::SliceKind kind, Item* item, Item* knife)
{
    Item* kit = _kitFor(kind) ? _findTool(player, _kitFor(kind)) : NULL;
    const int64 charges = _ask("sf_SliceCheck", player, item, {std::to_string(knife->getId()), std::to_string(kit ? kit->getId() : 0), common::SliceTexts(kind).name});
    if (charges < 1)
    {
        _refused(player, kind, item, charges);
        return false;
    }
    // an answer about the last charge got lost
    if (charges != _usesOf(knife))
    {
        _used(player, knife, static_cast<int32>(charges));
    }
    return true;
}

uint32 SlicingManager::_kitFor(common::SliceKind kind)
{
    return kind == common::SliceKind_Weapon ? ItemType_WeaponUpgradeKit : kind == common::SliceKind_Armor ? ItemType_ArmorUpgradeKit : 0;
}

//=============================================================================

bool SlicingManager::_use(PlayerObject* player, Item* tool)
{
    const int64 left = _ask("sf_SliceUse", player, tool, {std::to_string(_usesOf(tool))});
    if (left < 0)
    {
        sayFailed(player, left);
        return false;
    }
    _used(player, tool, static_cast<int32>(left));
    return true;
}

bool SlicingManager::_useKnife(PlayerObject* player, Item* knife)
{
    const bool lastCharge = _usesOf(knife) == 1;
    if (!_use(player, knife))
    {
        return false;
    }
    say(player, lastCharge ? "used_up_knife" : "used_knife");
    return true;
}

void SlicingManager::_used(PlayerObject* player, Item* tool, int32 left)
{
    if (left > 0)
    {
        tool->setAttribute(kUses, std::to_string(left));
        gMessageLib->sendUpdateUses(tool, player);
        tool->sendAttributes(player);
        return;
    }
    // the database has deleted it already
    if (Object* parent = gWorldManager->getObjectById(tool->getParentId()))
    {
        gContainerManager->removeObject(tool, parent);
    }
    gWorldManager->destroyObject(tool);
}
