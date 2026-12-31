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

#include "SmugglerManager.h"

#include <algorithm>
#include <cstring>
#include <vector>

#include "AttackableCreature.h"
#include "Bank.h"
#include "CombatManager.h"
#include "Faction.h"
#include "FactionManager.h"
#include "GroupManager.h"
#include "Ham.h"
#include "Inventory.h"
#include "LastingManager.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"
#include "Sight.h"
#include "SkillManager.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "TradeManager.h"
#include "TreasuryManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "DatabaseManager/EachRow.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/rand.h"

SmugglerManager* SmugglerManager::mSingleton = NULL;

namespace
{
const char* const kUnderworld[] = { "combat_smuggler_underworld_01", "combat_smuggler_underworld_02", "combat_smuggler_underworld_03", "combat_smuggler_underworld_04" };
const char* const kSearchTexts = "imperial_presence/contraband_search";

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(PlayerObject* player, const char* table, const char* text)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(table, text), player);
}

bool rolls(double percent)
{
    return gRandom->getRand() % 10000 < percent * 100;
}

bool knows(PlayerObject* player, const char* skill)
{
    const Skill* found = gSkillManager->getSkillByName(skill);
    return found && player->checkSkill(found->mId);
}

std::string otherSide(const std::string& side)
{
    return side == "imperial" ? "rebel" : "imperial";
}
} // namespace

//=============================================================================

void SmugglerManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new SmugglerManager(database);
    }
}

SmugglerManager::SmugglerManager(Database* database) : mDatabase(database)
{
    eachRow(database, std::string("SELECT name, value FROM ") + database->galaxy() + ".smuggler_settings", [this] (const sql::ResultSet& row) {
        mRules.set(row.getString(1).c_str(), row.getDouble(2));
    });
    if (mRules.empty())
    {
        LOG(ERR) << "SmugglerManager: no smuggler_settings (migration 357)";
        return;
    }
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &SmugglerManager::_process), 7, 1000, NULL);
}

//=============================================================================
//
// /feignDeath: "The next time they are hit after Feign is queued up, they will perform an incapacitation animation" (swganh wiki, Feign Death). "You
// prepare to take a hit in order to feign incapacitation, but you're not in the right frame of mind" is what the client has for the others.
//

bool SmugglerManager::feign(PlayerObject* player, const ObjectControllerCmdProperties* command)
{
    if (mRules.empty() || player->isIncapacitated() || player->isDead() || player->checkIfMounted() || !player->verifyAbility(command->mAbilityCrc))
    {
        say(player, "error_message", "wrong_state");
        return false;
    }
    if (!player->states.checkState(CreatureState_Combat) || player->getDefenders()->empty())
    {
        say(player, "combat_effects", "feign_no_combat");
        return false;
    }
    if (!gCombatManager->payOrder(player, command->mHealthCost, command->mActionCost, command->mMindCost))
    {
        return false;
    }
    const double chance = common::FeignChance(mRules, player->getSkillModValue(SMod_feign_death), static_cast<int>(player->getDefenders()->size()));
    const bool ready = rolls(chance);
    LOG(INFO) << "Smuggler: " << player->getId() << " prepares to feign death, " << chance << "%: " << (ready ? "ready" : "not ready");
    say(player, "cbt_spam", ready ? "feign_get_hit_single" : "feign_fail_single");
    gMessageLib->sendCombatSpam(player, player, 0, "cbt_spam", ready ? "feign_get_hit" : "feign_fail");
    if (ready)
    {
        gCombatManager->awaitHit(player, static_cast<float>(mRules["feign_waits"]));
    }
    return true;
}

void SmugglerManager::wasHit(PlayerObject* player, int32 damage)
{
    // "The damage penalty for taking a hit while using /feigndeath has been reduced by a significant amount" (notes, 4 September 2003): there is one.
    gCombatManager->takeMore(player, static_cast<int32>(damage * mRules["feign_damage"] / 100.0 + 0.5));
    if (player->isIncapacitated() || player->isDead())
    {
        return;     // that was no play
    }
    LOG(INFO) << "Smuggler: " << player->getId() << " feigns death";
    player->disableAutoAttack();
    player->setCombatTargetId(0);
    player->getController()->clearCombatQueue();
    gTradeManager->abortTrade(player);
    // "the NPC's and creatures will lose interest"
    player->leaveCombat(false);
    gStateManager.removeActionState(player, CreatureState_Combat);
    // The client has no picture for the posture LyingDown: he would go on standing there. From this one it lets him get up as well.
    gStateManager.setCurrentPostureState(player, CreaturePosture_KnockedDown);
    gStateManager.setCurrentActionState(player, CreatureState_FeignDeath);
    mLies[player->getId()] = std::make_pair(now() + static_cast<uint64>(mRules["feign_seconds"] * 1000), player->getWorldPosition());
    player->getHam()->updateRegenRates();
    player->getHam()->checkForRegen();
}

// "Players have to wait for a period of at least 5 seconds after they have initiated a feign death before they can take another action that would
// clear feign death such as standing back up."
bool SmugglerManager::getUp(PlayerObject* player)
{
    if (!player->feigns())
    {
        return true;
    }
    const auto lies = mLies.find(player->getId());
    if (lies != mLies.end() && now() < lies->second.first)
    {
        say(player, "error_message", "wrong_state");
        return false;
    }
    mLies.erase(player->getId());
    player->getController()->clearCombatQueue();    // what he wanted to do lying there isn't done now
    gStateManager.removeActionState(player, CreatureState_FeignDeath);
    LOG(INFO) << "Smuggler: " << player->getId() << " gets up again";
    return true;
}

void SmugglerManager::moved(PlayerObject* player)
{
    const auto lies = mLies.find(player->getId());
    if (lies == mLies.end() || !player->feigns() || glm::distance(lies->second.second, player->getWorldPosition()) < 2)
    {
        return;
    }
    // His client lets nobody move who lies there; and to be dragged isn't to move.
    mLies.erase(lies);
    gStateManager.removeActionState(player, CreatureState_FeignDeath);
    gStateManager.setCurrentPostureState(player, CreaturePosture_Upright);
}

//=============================================================================
//
// "With the 'Selling Out' skill, a Smuggler can trade faction points for cash at any opposing faction recruiter" (the client, Underworld III). "The
// smuggler loses 25FP and gains 210-300 credits on average, but sometimes they pay you nothing" (swganh wiki).
//

bool SmugglerManager::sells(PlayerObject* player) const
{
    return !mRules.empty() && knows(player, kUnderworld[2]);
}

bool SmugglerManager::buys(PlayerObject* player) const
{
    return !mRules.empty() && knows(player, kUnderworld[3]);
}

int32 SmugglerManager::sellSecrets(PlayerObject* player, const std::string& side)
{
    const std::string own = otherSide(side);
    const int32 points = static_cast<int32>(mRules["sell_points"]);
    if (!sells(player) || player->getFaction().getAnsi() == side || gFactionManager->standing(player, FactionManager::factionId(own)) < points
            || gFactionManager->adjustStanding(player, own, -points) == 0)
    {
        return -1;
    }
    const int32 least = static_cast<int32>(mRules["sell_least"]), most = static_cast<int32>(mRules["sell_most"]);
    const int32 credits = rolls(mRules["sell_nothing"]) ? 0 : least + gRandom->getRand() % std::max(most - least + 1, 1);
    if (credits > 0 && gTreasuryManager->changeCredits(player, credits, 0))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("faction_recruiter", "prose_reward", 0, 0, 0, credits), player);
        return credits;
    }
    return 0;
}

//=============================================================================
//
// Underworld IV: "20,000c = 200FP or 100,000c = 1000FP", not "if your enemy faction is over 200" nor "from an opposing recruiter if you're aligned with the
// opposing faction", and no further than one's rank allows (wiki; notes of 10 February 2005: "The cap is their actual point cap").
//

bool SmugglerManager::mayDonate(PlayerObject* player, const std::string& side) const
{
    const std::string other = otherSide(side);
    return player->getFaction().getAnsi() != other && gFactionManager->standing(player, FactionManager::factionId(other)) <= mRules["buy_enemy_most"];
}

bool SmugglerManager::donate(PlayerObject* player, const std::string& side, bool large)
{
    const int32 credits = static_cast<int32>(mRules[large ? "buy_large" : "buy_small"]);
    const int32 points = static_cast<int32>(mRules[large ? "buy_large_points" : "buy_small_points"]);
    if (!buys(player) || !mayDonate(player, side) || credits <= 0)
    {
        return false;
    }
    if (gFactionManager->standingRoom(player, FactionManager::factionId(side), points) <= 0)
    {
        gFactionManager->adjustStanding(player, side, points);      // "can't have more": and nothing is paid
        return true;
    }
    if (!_pay(player, credits))
    {
        return false;
    }
    gFactionManager->adjustStanding(player, side, points);
    LOG(INFO) << "Smuggler: " << player->getId() << " gives the " << side << " side " << credits;
    return true;
}

// First what he carries, then what he has in the bank.
bool SmugglerManager::_pay(PlayerObject* player, int32 credits)
{
    Inventory* inventory = player->getInventory();
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    if (!inventory || !bank)
    {
        return false;
    }
    const int32 cash = std::min(inventory->getCredits(), credits);
    return static_cast<int64>(bank->credits()) >= credits - cash && gTreasuryManager->changeCredits(player, -cash, cash - credits);
}

// "It also reduces the cost of all faction perks by 10% for the smuggler" (the client, Underworld I); "the MS 25% discount" of a master (wiki).
int32 SmugglerManager::perkDiscount(PlayerObject* player) const
{
    return static_cast<int32>(knows(player, "combat_smuggler_master") ? mRules["perks_master"] : knows(player, kUnderworld[0]) ? mRules["perks_less"] : 0);
}

//=============================================================================
//
// Searches. "The Empire will be searching for members of the Rebel Alliance and anyone with contraband throughout the galaxy" (notes, 11 February 2004). The
// client has all the words for it, for the troops of both sides (imperial_presence/contraband_search); a log on the swganh wiki (Contraband) has them in their
// order: "Attention citizen!", "Halt! ... You have ten seconds to comply!", "Wise decision citizen", 50 points of standing for who runs, "This one is clean".
//

void SmugglerManager::leaves(uint64 playerId)
{
    mSearches.erase(playerId);
    mLies.erase(playerId);
}

void SmugglerManager::_says(const Search& search, PlayerObject* player, const char* key) const
{
    if (CreatureObject* trooper = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(search.by)))
    {
        gMessageLib->SendSpatialChat(trooper, ::common::OutOfBand(kSearchTexts, std::string(key) + "_" + search.side), NULL, player->getId());
    }
}

void SmugglerManager::_tells(const Search& search, PlayerObject* player, const char* key) const
{
    say(player, kSearchTexts, (std::string(key) + "_" + search.side).c_str());
}

bool SmugglerManager::_process(uint64, void*)
{
    const uint64 time = now();
    for (auto it = mSearches.begin(); it != mSearches.end(); )
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(it->first));
        it = player && _go(player, it->second, time) ? std::next(it) : mSearches.erase(it);
    }
    if (++mLooks % 3 == 0 && mRules["search_chance"] > 0 && !gWorldConfig->isTutorial())
    {
        for (const auto& each : *gWorldManager->getPlayerAccMap())
        {
            if (PlayerObject* player = const_cast<PlayerObject*>(each.second))
            {
                _lookFor(player, time);
            }
        }
    }
    return true;
}

void SmugglerManager::_lookFor(PlayerObject* player, uint64 time)
{
    uint64& next = mSearchedNext[player->getId()];
    if (time < next || mSearches.count(player->getId()) || !player->isConnected() || !player->getReady() || player->getParentId() || player->isDead() || player->isIncapacitated()
            || player->states.checkState(CreatureState_Combat))
    {
        return;
    }
    ObjectSet near;
    gSpatialIndexManager->getObjectsInRange(player, &near, ObjType_Creature | ObjType_NPC, static_cast<float>(mRules["search_range"]), false);
    for (Object* object : near)
    {
        // The troops of the crackdown, in the towns (docs/FACTIONS.md, "City garrisons").
        AttackableCreature* trooper = dynamic_cast<AttackableCreature*>(object);
        if (!trooper || trooper->isDead() || trooper->states.checkState(CreatureState_Combat) || trooper->masterId()
                || strncmp(trooper->getSpeciesString().getAnsi(), "crackdown_", 10) != 0 || !common::IsFactionMember(trooper->getFaction().getAnsi())
                || areFactionEnemies(trooper, player) || !Sight::canSee(trooper, player))
        {
            continue;
        }
        if (rolls(mRules["search_chance"]))
        {
            next = time + static_cast<uint64>(mRules["search_again"] * 1000);
            _begin(player, trooper, time);
        }
        else
        {
            next = time + static_cast<uint64>(mRules["search_passed"] * 1000);
        }
        return;
    }
}

void SmugglerManager::_begin(PlayerObject* player, AttackableCreature* trooper, uint64 time)
{
    Search search;
    search.by = trooper->getId();
    search.side = trooper->getFaction().getAnsi();
    search.place = player->getWorldPosition();
    search.until = time + static_cast<uint64>(mRules["search_seconds"] * 1000);
    // "There is no need to scan a fellow Imperial": for who is known as one, and high enough.
    if (player->getFaction().getAnsi() == search.side && player->getFactionStatus() != common::kFactionOnLeave && player->getFactionRank() >= mRules["search_rank"])
    {
        _says(search, player, "business");
        return;
    }
    _says(search, player, player->checkIfMounted() ? "dismount" : "scan_greeting");
    _tells(search, player, "contraband_scan");
    if (const double chance = _evade(player))
    {
        search.evaded = rolls(chance);
        say(player, "base_player", search.evaded ? "smuggler_scan_success" : "smuggler_scan_fail");
    }
    LOG(INFO) << "Search: " << search.by << " of the " << search.side << " side searches " << player->getId() << (search.evaded ? ", in vain" : "");
    mSearches[player->getId()] = search;
}

// "Players in both the wilderness and cantinas may avoid shakedown searches if grouped with smugglers for the same bonuses ... the smuggler must be within range (35m)":
// the best of them counts.
double SmugglerManager::_evade(PlayerObject* player) const
{
    std::vector<PlayerObject*> all = gGroupManager->getZoneMembers(player->getGroupId());
    all.push_back(player);
    double best = 0;
    for (PlayerObject* one : all)
    {
        if (one != player && (!one->isConnected() || glm::distance(one->getWorldPosition(), player->getWorldPosition()) > mRules["evade_range"]))
        {
            continue;
        }
        const int boxes = static_cast<int>(std::count_if(std::begin(kUnderworld), std::end(kUnderworld), [one] (const char* skill) { return knows(one, skill); }));
        best = std::max(best, common::EvadeChance(mRules, knows(one, "combat_smuggler_novice"), boxes, knows(one, "combat_smuggler_master")));
    }
    // "Better chance to pass contraband scans" for whoever persuades with the Force: his own
    return std::max(best, 0.0) + (100.0 - std::max(best, 0.0)) * std::max(0, std::min(player->getSkillModValue(SMod_force_persuade), 100)) / 100.0;
}

bool SmugglerManager::_go(PlayerObject* player, Search& search, uint64 time)
{
    AttackableCreature* trooper = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(search.by));
    if (!trooper || trooper->isDead() || trooper->states.checkState(CreatureState_Combat) || player->isDead() || player->isIncapacitated())
    {
        return false;
    }
    const uint64 seconds = static_cast<uint64>(mRules["search_seconds"] * 1000);
    if (search.stage == Stage_Fined)
    {
        if (time < search.until)
        {
            return true;
        }
        gUIManager->closeWindowsOfType(player, SUI_Window_Contraband);
        _refuses(player, search);
        return false;
    }
    const bool away = glm::distance(player->getWorldPosition(), search.place) > mRules["search_leash"];
    if (search.stage == Stage_Searching && away)
    {
        _says(search, player, "return_request");
        search.stage = Stage_Warned;
        search.until = time + seconds;
        return true;
    }
    if (search.stage == Stage_Warned && !away)
    {
        _says(search, player, "return_thank");
        search.stage = Stage_Searching;
        search.until = time + seconds;
        return true;
    }
    if (time < search.until)
    {
        return true;
    }
    if (search.stage == Stage_Warned)
    {
        // "Failure to comply with a direct Imperial order has lowered your standing with the Empire. You have lost 50 points of Imperial faction standing!"
        _says(search, player, "return_false");
        _tells(search, player, "ran_away");
        gFactionManager->adjustStanding(player, search.side, -static_cast<int32>(mRules["ran_away_points"]));
        LOG(INFO) << "Search: " << player->getId() << " ran away";
        return false;
    }
    return _found(player, search, time);
}

// "Contraband is: Rebel Faction Equipment, Spice, Sliced weapons and armor. Player items are not confiscated." For the Rebels' troops the other side's equipment.
void SmugglerManager::_contraband(PlayerObject* player, Search& search) const
{
    Inventory* inventory = player->getInventory();
    for (Item* item : inventory ? inventory->belongings() : std::vector<Item*>())
    {
        const std::string model = item->getModelString().getAnsi();
        search.spice += model.find("/spice/") != std::string::npos ? 1 : 0;
        search.sliced += item->hasInternalAttribute("slice") && item->getInternalAttribute<std::string>("slice").find("failed") == std::string::npos ? 1 : 0;
        search.goods += gFactionManager->isGoodsOf(item->getItemType(), otherSide(search.side)) ? 1 : 0;
    }
}

bool SmugglerManager::_found(PlayerObject* player, Search& search, uint64 time)
{
    if (!search.evaded)
    {
        _contraband(player, search);
    }
    const int32 things = search.spice + search.sliced + search.goods;
    const std::string theirs = player->getFaction().getAnsi();
    LOG(INFO) << "Search: " << player->getId() << " has " << search.spice << " spice, " << search.sliced << " sliced, " << search.goods << " of the other side"
              << (search.evaded ? " (evaded)" : "");
    // "Players that are On Leave can be scanned by NPC forces of opposing factions and if discovered will have their status changed to that of Combatant and attacked."
    if (!search.evaded && theirs == otherSide(search.side) && player->getFactionStatus() == common::kFactionOnLeave)
    {
        _says(search, player, "discovered_chat");
        _tells(search, player, "discovered");
        gFactionManager->uncover(player);
        return false;
    }
    if (!things)
    {
        _says(search, player, "clean_target");
        return false;
    }
    search.fine = common::SearchFine(mRules, things);
    // One of their own is asked.
    if (theirs == search.side)
    {
        _says(search, player, "pay_fine");
        // imp_fine_text, the credits and imp_fine_text2: a window takes one text
        const std::string fined = "For violation of local contraband law, a fine of " + std::to_string(search.fine)
            + (search.side == "imperial" ? " credits has been issued. Failure to pay this fine will result in negative standing within the Empire.\n\n\nDo you wish to pay this fine and avoid the loss of Imperial faction?"
                                         : " credits has been issued. Failure to pay this fine will result in negative standing within the Rebellion.\n\n\nDo you wish to pay this fine and avoid the loss of Rebel faction?");
        gUIManager->createNewMessageBox(this, "contrabandFine", ("@" + std::string(kSearchTexts) + ":imp_fine_title").c_str(), fined.c_str(), player, SUI_Window_Contraband,
            SUI_MB_YESNO);
        search.stage = Stage_Fined;
        search.until = time + static_cast<uint64>(mRules["fine_seconds"] * 1000);
        return true;
    }
    if (_pay(player, search.fine))
    {
        _says(search, player, "fined");
        gMessageLib->SendSystemMessage(L"You have paid a fine of " + std::to_wstring(search.fine) + L" credits.", player);
        return false;
    }
    _says(search, player, "failure_to_pay");
    _punish(player, search);
    return false;
}

// spice_found, slice_found: "... Your faction standing with the Empire has been decreased."
void SmugglerManager::_punish(PlayerObject* player, const Search& search)
{
    if (search.side == "imperial" && (search.spice || search.sliced))
    {
        say(player, kSearchTexts, search.spice ? "spice_found" : "slice_found");
    }
    gFactionManager->adjustStanding(player, search.side, -static_cast<int32>(mRules["found_points"]));
}

void SmugglerManager::_refuses(PlayerObject* player, const Search& search)
{
    _says(search, player, "punish");
    _punish(player, search);
}

void SmugglerManager::handleUIEvent(uint32 action, int32, BString, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    const auto found = player ? mSearches.find(player->getId()) : mSearches.end();
    if (found == mSearches.end() || found->second.stage != Stage_Fined || window->getWindowType() != SUI_Window_Contraband)
    {
        return;
    }
    const Search search = found->second;
    mSearches.erase(found);
    if (action != 0)
    {
        _refuses(player, search);
    }
    else if (_pay(player, search.fine))
    {
        _says(search, player, "warning");
    }
    else
    {
        _says(search, player, "failure_to_pay");
        _punish(player, search);
    }
}
