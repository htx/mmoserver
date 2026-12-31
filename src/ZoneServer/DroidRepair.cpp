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
#include "ConsentManager.h"

#include "ContainerManager.h"
#include "CraftingSession.h"
#include "Faction.h"
#include "GroupManager.h"
#include "Inventory.h"
#include "Item.h"
#include "Medicine.h"
#include "PlayerObject.h"
#include "SkillEnums.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WaypointObject.h"
#include "Datapad.h"
#include "WorldManager.h"

#include "Common/ItemColors.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include <algorithm>

// What mends droids: repair and reconstruction kits, vitality packs, paint; and the answers of all the
// DroidManager's windows.

namespace {
const uint32 kNoviceDroidEngineer = 471;

// item_types
const uint32 kDamageKitA = 1931, kDamageKitD = 1934, kWoundKitA = 1935, kWoundKitD = 1938, kVitalityPackA = 1943, kVitalityPackC = 1945, kPaint = 2270;

// "Droid Healing" (swganh wiki): 6 meters, once every 15 seconds. The mind it costs is "what healing costs", for want
// of a number: that of Tend Damage's elder sister, 140.
const float kKitReach = 6.0f;
const uint64 kKitEvery = 15000;
const int32 kKitMind = 140;

// So many colours of the palette for everybody: our own choice.
const int32 kColorsForAll = 15;

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(const PlayerObject* player, const char* key, const char* file, int number = 0, Object* thing = NULL)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, thing ? thing->getId() : 0, number), player);
}

int32 numberOf(Item* item, const char* line)
{
    return item->hasAttribute(line) ? static_cast<int32>(atof(item->getAttribute<std::string>(line).c_str())) : 0;
}

bool between(uint32 value, uint32 from, uint32 to)
{
    return value >= from && value <= to;
}

float apart(const Object* a, const Object* b)
{
    return glm::distance(a->getWorldPosition(), b->getWorldPosition());
}

// One use less of it.
void useUp(PlayerObject* player, Item* kit, const char* line)
{
    const int32 left = numberOf(kit, line) - 1;
    if (left > 0)
    {
        kit->setAttributeIncDB(line, std::to_string(left));
        gMessageLib->sendUpdateUses(kit, player);
        return;
    }
    gContainerManager->deleteObject(kit, gWorldManager->getObjectById(kit->getParentId()) ? gWorldManager->getObjectById(kit->getParentId()) : player->getInventory());
}
}

//=============================================================================

bool DroidManager::isKit(Item* item) const
{
    const uint32 type = item ? item->getItemType() : 0;
    return between(type, kDamageKitA, kWoundKitD) || between(type, kVitalityPackA, kVitalityPackC) || type == kPaint;
}

bool DroidManager::useKit(PlayerObject* player, Item* kit, uint64 targetId)
{
    if (!isKit(kit))
    {
        return false;
    }
    if (player->isDead() || player->isIncapacitated() || !CraftingSession::isCarried(player, kit) || player->getTrade()->isOffered(kit))
    {
        return true;
    }
    const uint32 type = kit->getItemType();
    DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(targetId));
    if (between(type, kVitalityPackA, kVitalityPackC))
    {
        DroidDevice* device = droid && _masters(player, droid) ? deviceOf(droid) : NULL;
        if (!device)
        {
            say(player, "droid_repair_no_target", "error_message");
            return true;
        }
        _vitalityPack(player, device, kit);
        return true;
    }
    if (!droid)
    {
        if (type == kPaint)
        {
            say(player, "droid_pet_only", "tool/customizer");
        }
        else
        {
            say(player, gWorldManager->getObjectById(targetId) ? "droid_repair_target_not_droid" : "droid_repair_no_target", "error_message");
        }
        return true;
    }
    if (type == kPaint)
    {
        _paint(player, kit, droid);
        return true;
    }
    _repairKit(player, kit, droid, between(type, kWoundKitA, kWoundKitD));
    return true;
}

bool DroidManager::useFirstKit(PlayerObject* player, uint64 targetId, bool wounds)
{
    for (uint64 id : *player->getInventory()->getObjects())
    {
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        if (item && between(item->getItemType(), wounds ? kWoundKitA : kDamageKitA, wounds ? kWoundKitD : kDamageKitD) && !player->getTrade()->isOffered(item))
        {
            return useKit(player, item, targetId);
        }
    }
    say(player, wounds ? "droid_repair_no_wound_kit" : "droid_repair_no_damage_kit", "error_message");
    return false;
}

void DroidManager::_repairKit(PlayerObject* player, Item* kit, DroidObject* droid, bool wounds)
{
    const auto refuse = [&] (const char* key, int number = 0) { say(player, key, "error_message", number, droid); };
    if (wounds && !player->checkSkill(kNoviceDroidEngineer))
    {
        return refuse("droid_repair_not_droid_engineer");
    }
    if (player->states.checkState(CreatureState_Combat))
    {
        return refuse("droid_repair_you_in_combat");
    }
    if (droid->isFighting() || droid->states.checkState(CreatureState_Combat))
    {
        return refuse("droid_repair_droid_in_combat");
    }
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
    if (droid->attackableFor(player) || (master && master != player && areFactionEnemies(player, master)))
    {
        return refuse("droid_repair_opposite_faction");
    }
    if (apart(player, droid) > kKitReach)
    {
        say(player, "out_of_range", "system_msg");
        return;
    }
    const auto waits = mKitAt.find(player->getId());
    if (waits != mKitAt.end() && now() < waits->second)
    {
        return refuse("droid_repair_must_wait", static_cast<int>((waits->second - now()) / 1000) + 1);
    }

    Ham* ham = droid->getHam();
    std::vector<uint8> bars = {HamBar_Health, HamBar_Action};
    if (wounds)
    {
        bars.push_back(HamBar_Mind);
    }
    const auto missing = [ham, wounds] (uint8 bar) {
        const int32 wound = ham->getPropertyValue(bar, HamProperty_Wounds);
        return wounds ? wound : std::max(0, ham->getPropertyValue(bar, HamProperty_MaxHitpoints) - wound - ham->getPropertyValue(bar, HamProperty_CurrentHitpoints));
    };
    int32 all = 0;
    for (uint8 bar : bars)
    {
        all += missing(bar);
    }
    if (!all)
    {
        return refuse(wounds ? "droid_repair_no_wounds" : "droid_repair_no_damage");
    }
    if (player->getHam()->getPropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints) <= kKitMind)
    {
        say(player, "not_enough_mind", "healing_response");
        return;
    }
    int32 left = numberOf(kit, wounds ? "examine_repair_power" : "examine_repair_energy");
    if (left <= 0)
    {
        left = numberOf(kit, wounds ? "power" : "energy");
    }
    // The Force: "Increases your chances to repair" (players' guide, December 2004). A droid's kit always mends: with it it mends more.
    left += left * std::max(0, player->getSkillModValue(SMod_force_repair_bonus)) / 100;
    // Damage: half for each, and what one doesn't need for the other. Wounds: one after the other.
    std::map<uint8, int32> gives;
    if (!wounds)
    {
        for (uint8 bar : bars)
        {
            gives[bar] = std::min(missing(bar), left / 2);
        }
        left -= gives[HamBar_Health] + gives[HamBar_Action];
    }
    int32 healed = 0;
    for (uint8 bar : bars)
    {
        const int32 more = std::min(missing(bar) - gives[bar], left);
        left -= more;
        gives[bar] += more;
        if (gives[bar] > 0)
        {
            healed += gives[bar];
            ham->updatePropertyValue(bar, wounds ? HamProperty_Wounds : HamProperty_CurrentHitpoints, wounds ? -gives[bar] : gives[bar]);
        }
    }
    player->getHam()->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -kKitMind);
    mKitAt[player->getId()] = now() + kKitEvery;
    useUp(player, kit, "counter_uses_remaining");
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/healing_healdamage.cef", "", droid);
    say(player, wounds ? "droid_repair_wound_self" : "droid_repair_damage_self", "healing", healed, droid);
    if (master && master != player)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("healing", wounds ? "droid_repair_wound_other" : "droid_repair_damage_other", 0, player->getId(), droid->getId(), healed), master);
    }
    LOG(INFO) << "Droid " << droid->device() << " is repaired by " << player->getId() << ": " << healed << (wounds ? " wounds" : " points");
    if (DroidDevice* device = deviceOf(droid))
    {
        _save(device);
    }
}

// The best he has, unless he says which.
void DroidManager::_vitalityPack(PlayerObject* player, DroidDevice* device, Item* pack)
{
    DroidData& data = device->data();
    if (data.vitality >= data.mostVitality)
    {
        return;
    }
    DroidObject* droid = calledBy(player->getId());
    if (player->states.checkState(CreatureState_Combat) || (droid && droid->device() == device->getId() && droid->isFighting()))
    {
        say(player, "sys_cant_buff", "pet/pet_menu");
        return;
    }
    if (!pack)
    {
        for (uint64 id : *player->getInventory()->getObjects())
        {
            Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
            if (item && between(item->getItemType(), kVitalityPackA, kVitalityPackC) && !player->getTrade()->isOffered(item)
                && (!pack || numberOf(item, "power") > numberOf(pack, "power")))
            {
                pack = item;
            }
        }
    }
    if (!pack)
    {
        gMessageLib->SendSystemMessage(L"You have no vitality pack.", player);
        return;
    }
    // One that says nothing of its power is as good as its kind usually is.
    static const int32 usual[] = {25, 55, 85};
    const int32 power = numberOf(pack, "power") > 0 ? numberOf(pack, "power") : usual[pack->getItemType() - kVitalityPackA];
    data.vitality = data.mostVitality = common::VitalityAfterPack(data.vitality, data.mostVitality, power);
    LOG(INFO) << "Droid " << device->getId() << " has vitality " << data.vitality << " after a pack of " << power;
    gContainerManager->deleteObject(pack, gWorldManager->getObjectById(pack->getParentId()) ? gWorldManager->getObjectById(pack->getParentId()) : player->getInventory());
    if (droid && droid->device() == device->getId())
    {
        droid->remember(data.pools, data.wounds);
        droid->fitOut(device->type(), data);
        droid->putBack(data.pools, data.wounds);
        gMessageLib->sendMaxHitpointDeltasCreo6(droid, {HamBar_Health, HamBar_Action, HamBar_Mind});
        gMessageLib->sendCurrentHitpointDeltasCreo6(droid, {HamBar_Health, HamBar_Action, HamBar_Mind});
    }
    _save(device);
}

//=============================================================================
//
// Paint.

void DroidManager::_paint(PlayerObject* player, Item* kit, DroidObject* droid)
{
    DroidDevice* device = deviceOf(droid);
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
    // "Giving consent will allow the player with the tool to customize". A group will do as well, as it did before there was a
    // /consent here.
    if (!_masters(player, droid) && !gConsentManager->has(droid->owner(), player->getId())
            && !(master && player->getGroupId() && master->getGroupId() == player->getGroupId()))
    {
        say(player, "need_consent", "tool/customizer");
        return;
    }
    if (device->type().frame < 0)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("tool/customizer", "prose_no_customization", 0, droid->getId(), 0), player);
        return;
    }
    if (apart(player, droid) > kKitReach)
    {
        say(player, "out_of_range", "system_msg");
        return;
    }
    Question question;
    question.what = "paint";
    question.device = device->getId();
    question.number = kit->getId();
    BStringVector rows;
    rows.push_back("@tool/customizer:opt_color_frame");
    if (device->type().trim >= 0)
    {
        rows.push_back("@tool/customizer:opt_color_trim");
    }
    mQuestions[player->getId()] = question;
    gUIManager->createNewListBox(this, "droid", "@tool/customizer:mnu_customize", "@tool/customizer:var_select_prompt", rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL, droid->getId());
}

void DroidManager::_painted(PlayerObject* player, const Question& question, int32 element, const std::string& typed)
{
    DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(question.device + 1));
    DroidDevice* device = deviceOf(droid);
    Item* kit = dynamic_cast<Item*>(gWorldManager->getObjectById(question.number));
    if (!device || !kit || kit->getItemType() != kPaint || !CraftingSession::isCarried(player, kit) || player->getTrade()->isOffered(kit) || apart(player, droid) > kKitReach)
    {
        return;
    }
    // More colours for who knows how, as for clothes ("Droid engineers have a larger palette").
    const int highest = static_cast<int>(::common::HighestColor(63, kColorsForAll + player->getSkillModValue(SMod_droid_customization)));
    if (question.what == "paint")
    {
        if (element < 0 || element > (device->type().trim >= 0 ? 1 : 0))
        {
            return;
        }
        Question next = question;
        next.what = "color";
        next.list.push_back(static_cast<uint64>(element));
        mQuestions[player->getId()] = next;
        gUIManager->createNewInputBox(this, "droid", element ? "@tool/customizer:opt_color_trim" : "@tool/customizer:opt_color_frame", ("Color: 0 to " + std::to_string(highest)).c_str(), BStringVector(), player,
            SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Droid, 2);
        return;
    }
    const int color = atoi(typed.c_str());
    if (typed.empty() || typed.find_first_not_of("0123456789") != std::string::npos || color > highest || question.list.empty())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("tool/customizer", "prose_fail", 0, droid->getId(), 0), player);
        return;
    }
    DroidData& data = device->data();
    (question.list.front() ? data.trim : data.frame) = color;
    data.colorCalls = 2000;
    droid->wear(data.frame >= 0 ? data.frame : device->type().frame, data.trim >= 0 ? data.trim : device->type().trim);
    gMessageLib->sendCustomizationUpdateCreo3(droid);
    useUp(player, kit, "charges");
    gMessageLib->SendSystemMessage(::common::OutOfBand("tool/customizer", "prose_complete", 0, droid->getId(), 0), player);
    _save(device);
}

//=============================================================================
//
// The answers of its windows.

void DroidManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    const auto found = player ? mQuestions.find(player->getId()) : mQuestions.end();
    if (found == mQuestions.end())
    {
        return;
    }
    const Question question = found->second;
    mQuestions.erase(found);
    BString third = window->getOption3();
    third.convert(BSTRType_ANSI);
    const bool other = strcmp(third.getAnsi(), "true") == 0;
    if ((action != 0 && !other) || !player->isConnected() || player->isDead() || player->isIncapacitated())
    {
        return;
    }
    inputStr.convert(BSTRType_ANSI);
    const std::string typed = inputStr.getAnsi();
    if (question.what == "paint" || question.what == "color")
    {
        _painted(player, question, element, typed);
        return;
    }
    const bool chosen = element >= 0 && element < static_cast<int32>(question.list.size());
    if (question.what == "assign")
    {
        if (DroidDevice* device = chosen ? _deviceById(player, question.list[static_cast<size_t>(element)]) : NULL)
        {
            _assign(player, device, question.number);
        }
        return;
    }
    DroidDevice* device = _deviceById(player, question.device);
    DroidObject* droid = device ? dynamic_cast<DroidObject*>(gWorldManager->getObjectById(device->getId() + 1)) : NULL;
    if (!device)
    {
        return;
    }
    if (question.what.compare(0, 11, "maintenance") == 0)
    {
        _maintenanceAnswered(player, device, question, element, typed, other);
    }
    else if (question.what.compare(0, 6, "effect") == 0)
    {
        _effectAnswered(player, device, question, element, typed);
    }
    else if (question.what == "track" && droid && element >= 0)
    {
        _useTrack(player, droid, static_cast<size_t>(element), other);
    }
    else if (question.what == "harvest" && element >= 0 && element <= DroidHarvest_Bone)
    {
        static const char* const texts[] = {"interest_set_random", "interest_set_meat", "interest_set_hide", "interest_set_bone"};
        device->data().harvest = element;
        say(player, texts[element], "pet/droid_modules");
        _save(device);
    }
    else if (question.what == "stimpack" && droid && chosen)
    {
        if (Medicine* pack = dynamic_cast<Medicine*>(gWorldManager->getObjectById(question.list[static_cast<size_t>(element)])))
        {
            _loadStimpack(player, droid, pack);
        }
    }
    else if (question.what == "waypoint" && chosen)
    {
        WaypointObject* waypoint = player->getDataPad()->getWaypointById(question.list[static_cast<size_t>(element)]);
        if (waypoint)
        {
            BString name = waypoint->getName();
            name.convert(BSTRType_ANSI);
            DroidWaypoint& way = device->data().waypoint;
            way.planet = -1;
            for (int32 planet = 0; planet < static_cast<int32>(gWorldManager->getPlanetCount()); ++planet)
            {
                if (BString(gWorldManager->getPlanetNameById(static_cast<uint8>(planet))).getCrc() == waypoint->getPlanetCRC())
                {
                    way.planet = planet;
                }
            }
            const glm::vec3 place = waypoint->getCoords();
            way.x = place.x;
            way.y = place.y;
            way.z = place.z;
            way.name = name.getAnsi();
            say(player, "waypoint_set", "pet/droid_modules");
            _save(device);
        }
    }
}
