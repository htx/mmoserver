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

#include "HelperDroid.h"

#include "CompanionMenu.h"
#include "Companions.h"
#include "Datapad.h"
#include "Followers.h"
#include "PlayerObject.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

#include <iterator>

namespace {
const uint64 kPeriod = 1000;
const int32 kPool = 1000;		// nothing ever takes any of it

struct Profession { RadialIdentifier entry; uint32 skill; const char* name; };
// Those with which one can begin, in the order of the client's texts (new_player.stf, submenu_*).
const Profession kProfessions[] = {
    { radId_serverMenu4, 91, "brawler" },
    { radId_serverMenu5, 110, "marksman" },
    { radId_serverMenu6, 31, "scout" },
    { radId_serverMenu7, 71, "artisan" },
    { radId_serverMenu8, 11, "entertainer" },
    { radId_serverMenu9, 51, "medic" },
};
const struct { RadialIdentifier entry; const char* name; } kTopics[] = {
    { radId_serverMenu10, "cloning" },
    { radId_serverHarvesterManage, "travel" },
    { radId_serverHouseManage, "vehicle" },
};
const RadialIdentifier kMenu_Options = radId_serverMenu1;
const RadialIdentifier kMenu_Quests = radId_serverMenu2;
const RadialIdentifier kMenu_Help = radId_serverMenu3;

void say(const PlayerObject* player, const char* key)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("pet/pet_menu", key), player);
}

std::string text(const std::string& key) { return "@new_player:" + key; }

void tell(const char* what, uint64 player, uint64 droid, const char* field = "", const char* value = "")
{
    ScriptEvent event(what, player, droid);
    gScriptEngine->raiseEvent(*field ? event.set(field, std::string(value)) : event);
}
}

//=============================================================================

HelperDevice::HelperDevice(const PlayerObject* owner, const std::string& name) : IntangibleObject()
{
    mItnoGroup = ItnoGroup_Droid;
    setId(idFor(owner->getId()));
    setModelString("object/intangible/pet/shared_nhelper_droid.iff");
    // its green is in the client's own file
    setPhysicalModelString("object/mobile/shared_nhelper_droid.iff");
    setNameFile("mob/creature_names");
    setName("nhelper_droid");
    setDetailFile("new_player");
    setDetail("calling_stored_helper_droid");
    setCustomName(name.c_str());
    setLoadState(LoadState_Loaded);
}

void HelperDevice::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        mRadialMenu = gHelpers.deviceMenu(player, this);
    }
}

void HelperDevice::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(source))
    {
        gHelpers.deviceChosen(player, this, messageType);
    }
}

//=============================================================================

HelperObject::HelperObject(HelperDevice* device, uint64 owner) : CompanionObject(device, owner)
{
    setSpeciesGroup("mob/creature_names");
    setSpeciesString("nhelper_droid");
    setFirstName(device->getCustomName().getAnsi());
    mMachine = 1;
    mBodyRadius = 0.5f;
    mBodyLength = 1.0f;
    for (uint8 bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
    {
        mHam.setPropertyValue(bar, HamProperty_BaseHitpoints, kPool);
        mHam.setPropertyValue(bar, HamProperty_MaxHitpoints, kPool);
        mHam.setPropertyValue(bar, HamProperty_CurrentHitpoints, kPool);
    }
    mHam.calcAllModifiedHitPoints();
    setCL(1);
}

void HelperObject::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        mRadialMenu = gHelpers.bodyMenu(player, this);
    }
}

void HelperObject::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(source))
    {
        gHelpers.bodyChosen(player, this, messageType);
    }
}

//=============================================================================

HelperDroids& HelperDroids::Instance()
{
    static HelperDroids instance;
    return instance;
}

void HelperDroids::init()
{
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &HelperDroids::_process), 7, kPeriod, NULL);
}

HelperDevice* HelperDroids::deviceOf(PlayerObject* player) const
{
    Datapad* datapad = player ? player->getDataPad() : NULL;
    return datapad ? dynamic_cast<HelperDevice*>(datapad->getDataById(HelperDevice::idFor(player->getId()))) : NULL;
}

HelperObject* HelperDroids::calledBy(uint64 playerId) const
{
    const auto found = mCalled.find(playerId);
    return found != mCalled.end() ? dynamic_cast<HelperObject*>(gWorldManager->getObjectById(found->second)) : NULL;
}

bool HelperDroids::give(PlayerObject* player, const std::string& name)
{
    Datapad* datapad = player->getDataPad();
    if (!datapad || deviceOf(player))
    {
        return datapad != NULL;
    }
    if (!datapad->getCapacity())
    {
        return false;
    }
    HelperDevice* device = new HelperDevice(player, name);
    device->setParentId(datapad->getId());
    datapad->addData(device);
    gWorldManager->addObject(device, true);
    gMessageLib->sendCreateInTangible(device, datapad->getId(), player);
    LOG(INFO) << "Helper droid of " << player->getId() << ": " << name;
    return true;
}

bool HelperDroids::come(PlayerObject* player)
{
    return calledBy(player->getId()) || (gCompanions.mayAppear(player) && _place(player));
}

bool HelperDroids::_place(PlayerObject* player)
{
    HelperDevice* device = deviceOf(player);
    // No droid walks through space, nor through a ship.
    if (!device || calledBy(player->getId()) || gWorldManager->isSpace())
    {
        return false;
    }
    HelperObject* helper = new HelperObject(device, player->getId());
    gCompanions.placeBeside(helper, player);
    if (!gWorldManager->addObject(helper, true))
    {
        delete helper;
        return false;
    }
    mCalled[player->getId()] = helper->getId();
    device->setOut(true);
    helper->handleEvents();		// it is there, in its room, too
    helper->breakOff();
    gWorldManager->addDormantNpc(helper->getId(), 1000);
    gCompanions.follow(helper, player->getId());
    return true;
}

void HelperDroids::store(PlayerObject* player, const char* why)
{
    HelperObject* helper = calledBy(player->getId());
    if (!helper)
    {
        return;
    }
    const uint64 id = helper->getId();
    mCalled.erase(player->getId());
    gFollowers.stop(id);
    if (HelperDevice* device = deviceOf(player))
    {
        device->setOut(false);
    }
    gWorldManager->destroyObject(helper);
    tell("helper_stored", player->getId(), id, "why", why);
}

void HelperDroids::take(PlayerObject* player)
{
    store(player, "journey");
    if (HelperDevice* device = deviceOf(player))
    {
        gWorldManager->destroyObject(device);
    }
}

void HelperDroids::destroyedBy(PlayerObject* player, HelperDevice* device)
{
    if (device != deviceOf(player))
    {
        return;
    }
    const uint64 id = device->getId();
    take(player);
    LOG(INFO) << "Helper droid of " << player->getId() << " is destroyed by him";
    tell("helper_destroyed", player->getId(), id);
}

// It waits for a player who has lost his connection as long as a pet does.
bool HelperDroids::_process(uint64 callTime, void* ref)
{
    const uint64 time = Anh_Utils::Clock::getSingleton()->getLocalTime();
    for (auto it = mCalled.begin(); it != mCalled.end();)
    {
        const uint64 playerId = it->first;
        HelperObject* helper = dynamic_cast<HelperObject*>(gWorldManager->getObjectById(it->second));
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        it = helper ? std::next(it) : mCalled.erase(it);
        if (!helper && player)
        {
            // gone with a house that was taken down around it
            if (HelperDevice* device = deviceOf(player))
            {
                device->setOut(false);
            }
            tell("helper_stored", playerId, HelperDevice::idFor(playerId) + 1, "why", "alone");
        }
        else if (helper && player && !gCompanions.waitsFor(helper, time))
        {
            store(player, "alone");
        }
    }
    return true;
}

//=============================================================================
//
// Menus.

RadialMenuPtr HelperDroids::deviceMenu(PlayerObject* player, HelperDevice* device) const
{
    const bool out = calledBy(player->getId()) != NULL;
    CompanionMenu menu;
    menu.add(out ? radId_petStore : radId_petCall, out ? "@pet/pet_menu:menu_store" : "@pet/pet_menu:menu_call");
    menu.add(radId_itemDestroy);
    menu.add(radId_examine);
    return menu.take();
}

void HelperDroids::deviceChosen(PlayerObject* player, HelperDevice* device, uint32 item)
{
    if (device != deviceOf(player) || (item != radId_petCall && item != radId_petStore) || player->isDead() || player->isIncapacitated())
    {
        return;
    }
    if (calledBy(player->getId()))
    {
        _storeByHand(player);
        return;
    }
    gCompanions.call(player, device->getId(), Companions::Kind_Helper, [this] (PlayerObject* player) -> std::string {
        if (gWorldManager->isSpace())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("new_player", "space_cannot_call"), player);
            return "-";
        }
        return deviceOf(player) ? "" : "-";
    }, [this] (PlayerObject* player) {
        if (_place(player))
        {
            tell("helper_called", player->getId(), HelperDevice::idFor(player->getId()) + 1);
        }
    });
}

void HelperDroids::_storeByHand(PlayerObject* player)
{
    if (gCompanions.mayStore(player, false, 0))
    {
        store(player, "hand");
    }
}

RadialMenuPtr HelperDroids::bodyMenu(PlayerObject* player, HelperObject* helper) const
{
    CompanionMenu menu;
    menu.add(radId_examine);
    if (helper->owner() != player->getId())
    {
        return menu.take();
    }
    const uint8 options = menu.add(kMenu_Options, "@pet/pet_menu:droid_options");
    menu.add(radId_petStore, "@pet/pet_menu:menu_store", options);
    const uint8 quests = menu.add(kMenu_Quests, text("menu_quests"));
    for (const Profession& profession : kProfessions)
    {
        if (player->checkSkill(profession.skill))
        {
            menu.add(profession.entry, text(std::string("submenu_") + profession.name), quests);
        }
    }
    const uint8 help = menu.add(kMenu_Help, text("menu_other"));
    for (const auto& topic : kTopics)
    {
        menu.add(topic.entry, text(std::string("submenu_") + topic.name), help);
    }
    return menu.take();
}

void HelperDroids::bodyChosen(PlayerObject* player, HelperObject* helper, uint32 item)
{
    if (helper != calledBy(player->getId()) || player->isDead() || player->isIncapacitated())
    {
        return;
    }
    if (item == radId_petStore)
    {
        _storeByHand(player);
        return;
    }
    const char* what = item == kMenu_Options ? "options" : item == kMenu_Quests ? "quests" : item == kMenu_Help ? "help" : NULL;
    for (const Profession& profession : kProfessions)
    {
        what = profession.entry == item && player->checkSkill(profession.skill) ? profession.name : what;
    }
    for (const auto& topic : kTopics)
    {
        what = topic.entry == item ? topic.name : what;
    }
    if (what)
    {
        tell("helper_asked", player->getId(), helper->getId(), "what", what);
    }
}
