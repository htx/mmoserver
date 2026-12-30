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

#include "PetManager.h"
#include "BioEngineer.h"

#include "CompanionMenu.h"
#include "Companions.h"
#include "Followers.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"

#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cmath>

using pets::apart;
using pets::canAct;
using pets::happens;
using pets::now;
using pets::say;

namespace {
// "Pets can be issued commands from up to 90 meters away by using /tellpet"; spoken ones reach as far as speech does.
const float kTellReach = 90.0f;
const float kHeardReach = 45.0f;		// reconstructed
const float kMenuReach = 20.0f;			// as far as the client offers most of it

// What the client has no number of its own for.
const RadialIdentifier kMenu_List		= radId_serverMenu1;
const RadialIdentifier kMenu_Vitality	= radId_serverMenu2;
const RadialIdentifier kMenu_Awaken		= radId_serverMenu3;

struct Entry
{
    int					command;
    RadialIdentifier	id;
    const char*			text;		// pet/pet_menu
    const char*			ability;	// that lets somebody teach it
};

// In the order of the game's own list ("Creature Pet Commands", swganh wiki).
const Entry kEntries[] = {
    {common::DroidCommand_Follow,		radId_petFollow,			"menu_follow",				"pet_follow"},
    {common::DroidCommand_FollowOther,	radId_serverMenu5,			"menu_follow_other",		"pet_followother"},
    {common::DroidCommand_Stay,			radId_petStay,				"menu_stay",				"pet_stay"},
    {common::DroidCommand_Guard,		radId_petGuard,				"menu_guard",				"pet_guard"},
    {common::DroidCommand_Friend,		radId_petFriend,			"menu_friend",				"pet_friend"},
    {common::DroidCommand_Attack,		radId_petAttack,			"menu_attack",				"pet_attack"},
    {common::DroidCommand_Patrol,		radId_petPatrol,			"menu_patrol",				"pet_patrol"},
    {common::DroidCommand_GetPatrol,	radId_petGetPatrolPoint,	"menu_get_patrol_point",	"pet_patrol"},
    {common::DroidCommand_ClearPatrol,	radId_petClearPatrolPoint,	"menu_clear_patrol_points",	"pet_patrol"},
    {common::DroidCommand_Wedge,		radId_petAssumeFormation1,	"menu_assume_formation_1",	"pet_formation"},
    {common::DroidCommand_Column,		radId_petAssumeFormation2,	"menu_assume_formation_2",	"pet_formation"},
    {common::PetCommand_Transfer,		radId_petTransfer,			"menu_transfer",			"pet_transfer"},
    {common::DroidCommand_Store,		radId_petRelease,			"menu_store",				"pet_release"},
    {common::PetCommand_Trick1,			radId_petTrick1,			"menu_trick_1",				"trick1"},
    {common::PetCommand_Trick2,			radId_petTrick2,			"menu_trick_2",				"trick2"},
    {common::DroidCommand_Group,		radId_petGroup,				"menu_group",				"pet_group"},
    {common::PetCommand_Special1,		radId_petSpecialAttackOne,	"menu_specialattack_one",	"pet_specialattack1"},
    {common::PetCommand_Special2,		radId_petSpecialAttackTwo,	"menu_specialattack_two",	"pet_specialattack2"},
    {common::DroidCommand_Ranged,		radId_petRangedAttack,		"menu_ranged_attack",		"pet_rangedattack"},
};

std::string menuText(const char* key) { return std::string("@pet/pet_menu:") + key; }
}

//=============================================================================
//
// Menus.

RadialMenuPtr PetManager::deviceMenu(PlayerObject* player, PetDevice* device)
{
    PetObject* pet = _bodyOf(device);
    CompanionMenu menu;
    if (!_deviceById(player, device->getId()))
    {
        menu.add(radId_examine);
        return menu.take();
    }
    menu.add(pet ? radId_petStore : radId_petCall, menuText(pet ? "menu_store" : "menu_call"));
    menu.add(kMenu_List, menuText("menu_commandlist"));
    if (device->data().vitality < device->data().mostVitality)
    {
        menu.add(kMenu_Vitality, menuText("menu_vitapack"));
    }
    if (pet && pet->isIncapacitated())
    {
        menu.add(kMenu_Awaken, menuText("awaken"));
    }
    menu.add(radId_itemDestroy);
    menu.add(radId_examine);
    return menu.take();
}

void PetManager::deviceChosen(PlayerObject* player, PetDevice* device, uint32 item)
{
    if (!canAct(player) || !_deviceById(player, device->getId()))
    {
        return;
    }
    PetObject* pet = _bodyOf(device);
    switch (item)
    {
    case radId_petCall:
    case radId_petStore:
    {
        if (!pet)
        {
            _call(player, device);
        }
        else if (gCompanions.mayStore(player, pet->isFighting(), pet->foughtAt))
        {
            _store(pet);
        }
    }
    break;

    case kMenu_List:	_listCommands(player, device);	break;
    case kMenu_Vitality:	_vitalityPack(player, device, NULL);	break;
    case kMenu_Awaken:	_awaken(player, pet);			break;
    default:	break;
    }
}

RadialMenuPtr PetManager::bodyMenu(PlayerObject* player, PetObject* pet)
{
    PetDevice* device = deviceOf(pet);
    CompanionMenu menu;
    if (!device || pet->owner() != player->getId())
    {
        menu.add(radId_examine);
        return menu.take();
    }
    const PetData& data = device->data();
    // "Double-clicking on your mount will mount or dismount you" (notes of publish 14): the client takes the first entry.
    if (data.mount && !pet->isIncapacitated())
    {
        const bool rides = player->checkIfMounted();
        menu.add(rides ? radId_serverPetDismount : radId_serverPetMount, menuText(rides ? "menu_dismount" : "menu_mount"));
    }
    menu.add(radId_examine);
    if (pet->isIncapacitated())
    {
        menu.add(kMenu_Awaken, menuText("awaken"));
        menu.add(radId_petStore, menuText("menu_store"));
        return menu.take();
    }
    menu.add(radId_petStore, menuText("menu_store"));
    menu.add(radId_petFeed, menuText("menu_feed"));

    std::vector<const Entry*> entries;
    for (const Entry& entry : kEntries)
    {
        if (_canTeach(player, device, entry.command))
        {
            entries.push_back(&entry);
        }
    }
    const bool saddle = !data.mount && player->verifyAbility(BString("train_mount").getCrc()) && _fitsSaddle(device->kind(), data);
    if (!entries.empty() || saddle)
    {
        const uint8 train = menu.add(radId_petCommand, menuText("menu_command"));
        for (const Entry* entry : entries)
        {
            menu.add(entry->id, menuText(entry->text), train);
        }
        if (saddle)
        {
            menu.add(radId_serverPetTrainMount, menuText("menu_train_mount"), train);
        }
    }
    return menu.take();
}

void PetManager::bodyChosen(PlayerObject* player, PetObject* pet, uint32 item)
{
    if (!canAct(player) || pet->owner() != player->getId() || apart(player, pet) > kMenuReach)
    {
        return;
    }
    if (item == kMenu_Awaken)
    {
        _awaken(player, pet);
        return;
    }
    if (item == radId_petStore)
    {
        if (gCompanions.mayStore(player, pet->isFighting(), pet->foughtAt))
        {
            _store(pet);
        }
        return;
    }
    if (pet->isIncapacitated())
    {
        return;
    }
    switch (item)
    {
    case radId_serverPetMount:		ride(player, pet);			return;
    case radId_serverPetDismount:	player->getOff();			return;
    case radId_serverPetTrainMount:	_trainMount(player, pet);	return;
    case radId_petFeed:				_feed(player, pet);			return;
    default:	break;
    }
    for (const Entry& entry : kEntries)
    {
        if (item == static_cast<uint32>(entry.id))
        {
            _program(player, pet, entry.command);
            return;
        }
    }
}

// "Regeneration doesn't bring it back, and nothing for two minutes" (notes of publish 5).
void PetManager::_awaken(PlayerObject* player, PetObject* pet)
{
    if (!pet || !pet->isIncapacitated())
    {
        return;
    }
    if (const uint64 waits = pet->waitsToWake())
    {
        gMessageLib->SendSystemMessage(L"Your pet can't be revived yet. Wait for " + std::to_wstring(waits / 1000 + 1) + L" seconds.", player);
        return;
    }
    pet->getUp();
    gCompanions.carryOn(pet);
}

void PetManager::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    const auto asked = player ? mGrowthAsked.find(player->getId()) : mGrowthAsked.end();
    if (asked == mGrowthAsked.end())
    {
        return;
    }
    PetDevice* device = _deviceById(player, asked->second);
    mGrowthAsked.erase(asked);
    if (!device || device->data().asked)
    {
        return;
    }
    // Yes, it shall stop: with its size, the rest grows on. "This is the players only chance to decide."
    PetData& data = device->data();
    data.asked = true;
    const bool stops = action == 0;
    if (stops)
    {
        data.sizeSteps = _lastRideable(device->kind(), data);
    }
    else if (data.mount && _steps(data) > _lastRideable(device->kind(), data))
    {
        _loseSaddle(player, device);
    }
    LOG(INFO) << "Pet " << device->getId() << (stops ? " stops growing at " : " grows on after ") << _lastRideable(device->kind(), data);
    if (PetObject* pet = _bodyOf(device))
    {
        _refit(device, pet);
    }
    _save(device);
}

//=============================================================================
//
// Examine: the lines that the game showed ("PCD will display damage and other combat stats for pets", 23 March 2004).

void PetManager::sendDeviceAttributes(PlayerObject* player, PetDevice* device)
{
    const PetData& data = device->data();
    const PetFigures figures = figuresOf(device->kind(), data);
    ExamineRows rows;
    const auto add = [&rows] (const std::string& key, const std::string& value) { rows.push_back(std::make_pair(key, value)); };
    if (!data.name.empty())
    {
        add("original_name_creature", "@mob/creature_names:" + device->kind().species);
    }
    add("challenge_level", std::to_string(figures.level));
    add("creature_vitality", std::to_string(data.vitality) + "/" + std::to_string(data.mostVitality));
    static const char* const pools[] = {"creature_health", "creature_action", "creature_mind"};
    static const char* const stats[] = {"creature_strength", "creature_constitution", "creature_quickness", "creature_stamina", "creature_focus", "creature_willpower"};
    int current[3], wounds[3];
    std::copy(data.pools, data.pools + 3, current);
    std::copy(data.wounds, data.wounds + 3, wounds);
    PetObject* pet = _bodyOf(device);
    if (pet)
    {
        pet->remember(current, wounds);
    }
    for (int i = 0; i < 3; ++i)
    {
        // with what food and /emboldenpets add
        const int pool = std::max(1, static_cast<int>(figures.pools[i] * common::VitalityFactor(data.vitality)));
        const int full = std::max(1, (pet ? pet->getHam()->getPropertyValue(kMainPoolBars[i], HamProperty_MaxHitpoints) : pool) - wounds[i]);
        add(pools[i], std::to_string(current[i] < 0 ? full : std::min(full, current[i])) + "/" + std::to_string(full));
        add(stats[2 * i], std::to_string(figures.stats[2 * i]));
        add(stats[2 * i + 1], std::to_string(figures.stats[2 * i + 1]));
    }
    char text[64];
    snprintf(text, sizeof(text), "%.2f", figures.seconds);
    add("creature_attack", text);
    snprintf(text, sizeof(text), "%.2f", figures.toHit / 100.0);
    add("creature_tohit", text);
    add("creature_damage", std::to_string(figures.minDamage) + " - " + std::to_string(figures.maxDamage));
    for (const char* key : {"spec_atk_1", "spec_atk_2"})
    {
        const auto line = figures.lines.find(key);
        const AttackableCreature::SpecialAttackName* special = line != figures.lines.end() ? AttackableCreature::specialAttackName(line->second) : NULL;
        add(key, special ? special->name : "---");
    }
    add("pet_command", "");
    for (const auto& word : data.words)
    {
        add("pet_command_" + std::to_string(word.first), word.second);
    }
    sendExamineRows(player, device->getId(), rows);
}

void PetManager::sendBodyAttributes(PlayerObject* player, PetObject* pet)
{
    PetDevice* device = deviceOf(pet);
    if (!device)
    {
        return;
    }
    const PetFigures figures = figuresOf(device->kind(), device->data());
    ExamineRows rows;
    if (!device->data().name.empty())
    {
        rows.push_back(std::make_pair("original_name_creature", "@mob/creature_names:" + device->kind().species));
    }
    rows.push_back(std::make_pair("armorrating", "None"));
    for (const auto& line : figures.lines)
    {
        if (line.first.compare(0, 9, "cat_armor") == 0 && (atof(line.second.c_str()) != 0 || line.second == "-"))
        {
            rows.push_back(std::make_pair(line.first, line.second + (line.second == "-" || line.second.find('%') != std::string::npos ? "" : "%")));
        }
    }
    rows.push_back(std::make_pair("challenge_level", std::to_string(figures.level)));
    if (PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pet->owner())))
    {
        rows.push_back(std::make_pair("owner", std::string(master->getFirstName().getAnsi()) + (master->getLastName().getLength() ? std::string(" ") + master->getLastName().getAnsi() : "")));
    }
    sendExamineRows(player, pet->getId(), rows);
}

void PetManager::_listCommands(PlayerObject* player, PetDevice* device)
{
    BStringVector rows;
    for (const auto& word : device->data().words)
    {
        rows.push_back(("@obj_attr_n:pet_command_" + std::to_string(word.first)).c_str());
        rows.push_back(("    " + word.second).c_str());
    }
    const std::string name = nameOf(device->kind(), device->data());
    gUIManager->createNewListBox(NULL, "pet", "@obj_attr_n:pet_command", (name.empty() ? "@mob/creature_names:" + device->kind().species : name).c_str(), rows, player, SUI_Window_ListBox, SUI_LB_OK);
}

//=============================================================================
//
// Teaching: he chooses a command, and the next he says is the word for it.

bool PetManager::_canTeach(PlayerObject* player, PetDevice* device, int command) const
{
    const auto entry = std::find_if(std::begin(kEntries), std::end(kEntries), [command] (const Entry& each) { return each.command == command; });
    if (entry == std::end(kEntries) || !player->verifyAbility(BString(entry->ability).getCrc()))
    {
        return false;
    }
    const PetFigures figures = figuresOf(device->kind(), device->data());
    switch (command)
    {
    case common::PetCommand_Special1:	return figures.lines.count("spec_atk_1") != 0;
    case common::PetCommand_Special2:	return figures.lines.count("spec_atk_2") != 0;
    case common::DroidCommand_Ranged:	return figures.ranged;
    default:	return true;
    }
}

void PetManager::_program(PlayerObject* player, PetObject* pet, int command)
{
    PetDevice* device = deviceOf(pet);
    if (device && _canTeach(player, device, command))
    {
        pet->learns = command;
        gCompanions.showLearning(pet);
    }
}

void PetManager::_learn(PetObject* pet, PlayerObject* player, const std::string& word)
{
    PetDevice* device = deviceOf(pet);
    PetData& data = device->data();
    const int command = pet->learns;
    pet->learns = common::DroidCommand_None;
    const PetFigures figures = figuresOf(device->kind(), data);
    const common::PetKeeper keeper = _keeperOf(player);
    const bool taken = std::any_of(data.words.begin(), data.words.end(), [&] (const std::pair<const int, std::string>& each) { return each.first != command && each.second == word; });
    const bool understands = happens(common::TrainChance(mRules, figures.aggressive, figures.aggressive ? keeper.aggressive : keeper.peaceful, figures.adultLevel)
        + figures.dependable / 100.0 * gBioEngineer->rules()["train_dependability"]);
    if (!_canTeach(player, device, command) || word.size() < common::kShortestDroidWord || word.size() > common::kLongestDroidWord
        || word.find_first_of("\n=?") != std::string::npos || taken || !understands)
    {
        say(player, "pet_nolearn");
        gCompanions.showConfused(pet);
        return;
    }
    data.words[command] = word;
    gCompanions.showUnderstood(pet);
    say(player, "pet_learn");
    _moreExperience(player, device, 1u << command);

    data.taught.push_back(word);
    if (data.taught.size() > common::kDroidNameTimes)
    {
        data.taught.erase(data.taught.begin());
    }
    const std::string name = common::DroidNameFrom(data.taught);
    if (!name.empty())
    {
        data.taught.clear();
        if (name != data.name && gCompanions.mayBeNamed(name))
        {
            data.name = name;
            gCompanions.named(pet, name);
            _drawAnew(device);
            _moreExperience(player, device, kPetNamePaid);
            LOG(INFO) << "Pet " << device->getId() << " is called " << name << " by " << player->getId();
        }
    }
    _save(device);
}

//=============================================================================
//
// Hearing.

void PetManager::_tell(PetObject* pet, PlayerObject* player, const std::string& said, uint64 targetId)
{
    // "Commands cannot be issued to pets if the pet is outside of a building and the player issuing a command is inside of a building."
    if (player->getParentId() && !pet->getParentId())
    {
        return;
    }
    PetDevice* device = deviceOf(pet);
    if (pet->owner() == player->getId() && pet->learns != common::DroidCommand_None)
    {
        _learn(pet, player, said);
        return;
    }
    const int command = common::DroidCommandFor(device->data().words, device->data().name, said);
    if (command != common::DroidCommand_None)
    {
        _obey(pet, player, command, targetId);
    }
}

void PetManager::heard(PlayerObject* speaker, const std::string& said)
{
    const std::map<uint64, std::vector<uint64> > called = mCalled;
    for (const auto& entry : called)
    {
        for (uint64 id : entry.second)
        {
            PetObject* pet = dynamic_cast<PetObject*>(gWorldManager->getObjectById(id));
            if (pet && deviceOf(pet) && (pet->owner() == speaker->getId() || pet->friendId == speaker->getId()) && apart(speaker, pet) <= kHeardReach)
            {
                _tell(pet, speaker, said, speaker->getTargetId());
            }
        }
    }
}

void PetManager::tellPet(PlayerObject* player, uint64 targetId, const std::string& said)
{
    if (!canAct(player) || said.size() < common::kShortestDroidWord)
    {
        return;
    }
    const std::vector<PetObject*> pets = calledBy(player->getId());
    const bool one = std::any_of(pets.begin(), pets.end(), [targetId] (PetObject* pet) { return pet->getId() == targetId; });
    std::string rest = said;
    const std::string name = common::NamedPet(rest);
    for (PetObject* pet : pets)
    {
        PetDevice* device = deviceOf(pet);
        // One that waits for a word: it alone hears it.
        const bool meant = !name.empty() ? device && device->data().name == name : !one || pet->getId() == targetId;
        if (device && meant && apart(player, pet) <= kTellReach)
        {
            _tell(pet, player, name.empty() ? said : rest, targetId);
        }
    }
}

//=============================================================================
//
// Doing it.

void PetManager::_obey(PetObject* pet, PlayerObject* player, int command, uint64 targetId)
{
    if (!canAct(player) || pet->isIncapacitated() || pet->rider)
    {
        return;
    }
    if (command == common::DroidCommand_Store)
    {
        if (pet->owner() == player->getId() && gCompanions.mayStore(player, pet->isFighting(), pet->foughtAt))
        {
            _store(pet);
        }
        return;
    }
    LOG(INFO) << "Pet " << pet->getId() << " does " << command << " for " << player->getId() << ", target " << targetId;
    gCompanions.showUnderstood(pet);
    if (command != common::PetCommand_Trick1 && command != common::PetCommand_Trick2)
    {
        pet->standUp();
    }
    if (gCompanions.obey(pet, player, command, targetId))
    {
        return;
    }
    switch (command)
    {
    case common::PetCommand_Special1:
    case common::PetCommand_Special2:
    case common::DroidCommand_Attack:
    {
        // "Special attacks will only work on command if the pet isn't in combat; else it will trigger after the pet's next attack."
        const bool fights = pet->isFighting();
        if (command != common::DroidCommand_Attack)
        {
            pet->special = command == common::PetCommand_Special1 ? 0 : 1;
        }
        if ((!fights || command == common::DroidCommand_Attack) && (_swims(pet) || !gCompanions.attack(pet, targetId)))
        {
            pet->special = -1;
            gCompanions.showConfused(pet);
        }
    }
    break;

    case common::PetCommand_Trick1:		_trick(pet, player, 1);				break;
    case common::PetCommand_Trick2:		_trick(pet, player, 2);				break;
    case common::PetCommand_Transfer:	_transfer(pet, player, targetId);	break;

    case common::DroidCommand_Ranged:
    {
        PetDevice* device = deviceOf(pet);
        const PetFigures figures = figuresOf(device->kind(), device->data());
        if (!figures.ranged)
        {
            gCompanions.showConfused(pet);
            break;
        }
        device->data().ranged = !device->data().ranged;
        pet->setRanged(device->data().ranged, figures.reach);
        say(player, device->data().ranged ? "ranged_attack_toggled" : "ranged_attack_toggled_off");
        _save(device);
    }
    break;

    default:
        gCompanions.showConfused(pet);
        break;
    }
}
