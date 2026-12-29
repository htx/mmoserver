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
#include "PilotDroids.h"

#include "CombatManager.h"
#include "Datapad.h"
#include "Faction.h"
#include "Followers.h"
#include "GroupManager.h"
#include "GroupObject.h"
#include "Item.h"
#include "PlayerObject.h"
#include "SkillEnums.h"
#include "SpatialIndexManager.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

#include "Common/VendorRules.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cmath>

using common::DroidCommand;

namespace {
// The skills the modules ask for ("Droid Modules", swganh wiki).
const uint32 kNoviceScout = 31, kNoviceMedic = 51, kPharmacology4 = 68, kNoviceDancer = 262, kNoviceMusician = 281,
	kAdvertising4 = 495, kNoviceSmuggler = 509, kNoviceBountyHunter = 528;

// "Pets can be issued commands from up to 90 meters away by using /tellpet"; spoken ones reach as far as speech does.
const float kTellReach = 90.0f;
const float kHeardReach = 45.0f;		// reconstructed

const float kColumnBehind = 2.5f;		// reconstructed, with the next one
const float kWedgeBehind = 6.0f;

const size_t kPatrolPoints = 10;		// "up to 10 patrol points", "up to 50 meters apart"
const float kPatrolApart = 50.0f;
const float kPatrolSpeed = 1.5f;		// reconstructed
const float kErrandSpeed = 6.0f;
const float kErrandReach = 3.0f;
const uint64 kErrandTakes = 60000;

// What the client has no number of its own for.
const RadialIdentifier kMenu_List		= radId_serverMenu1;
const RadialIdentifier kMenu_Vitality	= radId_serverMenu2;
const RadialIdentifier kMenu_Awaken		= radId_serverMenu3;
const RadialIdentifier kMenu_Options	= radId_serverMenu4;
const RadialIdentifier kMenu_AutoRepair	= radId_serverMenu5;
const RadialIdentifier kMenu_Harvest	= radId_serverMenu6;
const RadialIdentifier kMenu_HarvestAuto	= radId_serverMenu7;
const RadialIdentifier kMenu_HarvestSet	= radId_serverMenu8;
const RadialIdentifier kMenu_Trap		= radId_serverMenu9;
const RadialIdentifier kMenu_TrapClear	= radId_serverMenu10;
const RadialIdentifier kMenu_Effects	= radId_cityAdmin1;
const RadialIdentifier kMenu_EffectsSet	= radId_cityAdmin2;
const RadialIdentifier kMenu_Playback	= radId_cityAdmin3;
const RadialIdentifier kMenu_Structures	= radId_cityAdmin4;
const RadialIdentifier kMenu_StructuresGo	= radId_cityAdmin5;
const RadialIdentifier kMenu_StructuresEdit	= radId_cityAdmin6;
const RadialIdentifier kMenu_Stimpack	= radId_serverMedToolDiagnose;
const RadialIdentifier kMenu_StimpackLoad	= radId_serverMedToolTendWound;
const RadialIdentifier kMenu_Bomb		= radId_serverMedToolTendDamage;
const RadialIdentifier kMenu_Waypoint	= radId_serverCampDisband;
const RadialIdentifier kMenu_BarkRecord	= radId_serverCampAssumeOwnership;
const RadialIdentifier kMenu_BarkOn		= radId_serverHarvesterManage;
const RadialIdentifier kMenu_BarkWaypoint	= radId_serverHouseManage;
const RadialIdentifier kMenu_Bark		= radId_serverFactionHallManage;
const RadialIdentifier kMenu_Recharge	= radId_petFeed;

struct Entry
{
	DroidCommand		command;
	RadialIdentifier	id;
	const char*			text;		// pet/pet_menu
};

// In the order of the game's own list ("Droid Commands", swganh wiki).
const Entry kEntries[] = {
	{common::DroidCommand_Follow,		radId_petFollow,			"menu_follow"},
	{common::DroidCommand_FollowOther,	radId_petSpecialAttackOne,	"menu_follow_other"},
	{common::DroidCommand_Stay,			radId_petStay,				"menu_stay"},
	{common::DroidCommand_Friend,		radId_petFriend,			"menu_friend"},
	{common::DroidCommand_Column,		radId_petAssumeFormation2,	"menu_assume_formation_2"},
	{common::DroidCommand_Wedge,		radId_petAssumeFormation1,	"menu_assume_formation_1"},
	{common::DroidCommand_Patrol,		radId_petPatrol,			"menu_patrol"},
	{common::DroidCommand_GetPatrol,	radId_petGetPatrolPoint,	"menu_get_patrol_point"},
	{common::DroidCommand_ClearPatrol,	radId_petClearPatrolPoint,	"menu_clear_patrol_points"},
	{common::DroidCommand_Group,		radId_petGroup,				"menu_group"},
	{common::DroidCommand_Store,		radId_petRelease,			"menu_release"},
	{common::DroidCommand_Guard,		radId_petGuard,				"menu_guard"},
	{common::DroidCommand_Attack,		radId_petAttack,			"menu_attack"},
	{common::DroidCommand_Repair,		radId_petTrick2,			"menu_repair_other"},
	{common::DroidCommand_Recharge,		radId_petTrick1,			"menu_recharge_other"},
	{common::DroidCommand_Ranged,		radId_petRangedAttack,		"menu_ranged_attack"},
};

uint64 now()
{
	return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(const PlayerObject* player, const char* key, int number = 0, const char* file = "pet/pet_menu")
{
	gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

float apart(const Object* a, const Object* b)
{
	return glm::distance(a->getWorldPosition(), b->getWorldPosition());
}

bool canAct(PlayerObject* player)
{
	return player && player->isConnected() && !player->isIncapacitated() && !player->isDead();
}

std::string narrow(const std::wstring& text)
{
	std::string out;
	for (wchar_t c : text)
	{
		out += c > 0 && c < 128 ? static_cast<char>(c) : '?';
	}
	return out;
}

const char* chip(int number)
{
	static const char* const names[] = {"", "geek", "prissy", "sarcastic", "slang", "stupid", "worshipful"};
	return number > 0 && number < 7 ? names[number] : "";
}

// A menu as the client numbers it: entries from 1, an entry under another names that one's number.
class Menu
{
public:
	Menu() : mMenu(new RadialMenu()) {}
	uint8 add(RadialIdentifier id, const std::string& text = "", uint8 under = 0)
	{
		mMenu->addItem(++mCount, under, id, text.empty() ? radAction_Default : radAction_ObjCallback, text.c_str());
		return mCount;
	}
	RadialMenuPtr take() const { return mMenu; }
private:
	RadialMenuPtr	mMenu;
	uint8			mCount = 0;
};

std::string menuText(const char* key) { return std::string("@pet/pet_menu:") + key; }
std::string moduleText(const char* key) { return std::string("@pet/droid_modules:") + key; }

void sendRows(PlayerObject* player, uint64 id, const std::vector<std::pair<std::string, std::string> >& rows)
{
	if (!player->isConnected())
	{
		return;
	}
	gMessageFactory->StartMessage();
	gMessageFactory->addUint32(opAttributeListMessage);
	gMessageFactory->addUint64(id);
	gMessageFactory->addUint32(static_cast<uint32>(rows.size()));
	for (const auto& row : rows)
	{
		gMessageFactory->addString(BString(row.first.c_str()));
		BString value(row.second.c_str());
		value.convert(BSTRType_Unicode16);
		gMessageFactory->addString(value);
	}
	player->getClient()->SendChannelAUnreliable(gMessageFactory->EndMessage(), player->getAccountId(), CR_Client, 9);
}
}

//=============================================================================
//
// Menus.

bool DroidManager::_masters(PlayerObject* player, DroidObject* droid) const
{
	return player && droid && droid->owner() == player->getId();
}

RadialMenuPtr DroidManager::deviceMenu(PlayerObject* player, DroidDevice* device)
{
	DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(device->getId() + 1));
	Menu menu;
	menu.add(droid ? radId_petStore : radId_petCall, menuText(droid ? "menu_release" : "menu_call"));
	menu.add(kMenu_List, menuText("menu_commandlist"));
	if (gPilotDroids->memoryOf(player, device->getId()))
	{
		menu.add(radId_programDroid);	// the client's own window
	}
	if (device->data().vitality < device->data().mostVitality)
	{
		menu.add(kMenu_Vitality, menuText("menu_vitapack"));
	}
	if (droid && droid->isIncapacitated())
	{
		menu.add(kMenu_Awaken, menuText("awaken"));
	}
	menu.add(radId_itemDestroy);
	menu.add(radId_examine);
	return menu.take();
}

void DroidManager::deviceChosen(PlayerObject* player, DroidDevice* device, uint32 item)
{
	if (!canAct(player) || !_deviceById(player, device->getId()))
	{
		return;
	}
	DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(device->getId() + 1));
	switch (item)
	{
	case radId_petCall:
	case radId_petStore:
	{
		if (!droid)
		{
			_call(player, device);
		}
		else if (_mayStore(player, droid))
		{
			_store(droid);
		}
	}
	break;

	case kMenu_List:
	{
		_listCommands(player, device);
	}
	break;

	case kMenu_Vitality:
	{
		_vitalityPack(player, device, NULL);
	}
	break;

	case kMenu_Awaken:
	{
		// "Recapacitation for pets is set to a forced 2 minute wait"
		const uint64 kForced = 120000;
		if (droid && droid->isIncapacitated() && now() - droid->disabledAt >= kForced)
		{
			droid->getUp();
			_carryOn(droid);
		}
		else if (droid && droid->isIncapacitated())
		{
			gMessageLib->SendSystemMessage(L"Your droid can't be reactivated yet. Wait for " + std::to_wstring((kForced - (now() - droid->disabledAt)) / 1000 + 1) + L" seconds.", player);
		}
	}
	break;

	default:
		break;
	}
}

// What it can be taught, by this player: some of it is for a module's profession only.
std::vector<int> DroidManager::_programs(PlayerObject* player, DroidDevice* device) const
{
	std::vector<int> commands;
	const DroidData& data = device->data();
	const bool fights = canFight(device->type(), data);
	for (const Entry& entry : kEntries)
	{
		const DroidCommand command = entry.command;
		const bool fighting = command == common::DroidCommand_Guard || command == common::DroidCommand_Attack;
		if ((fighting && !fights) || (command == common::DroidCommand_Repair && !data.part("is_repair_droid"))
			|| (command == common::DroidCommand_Recharge && !device->type().recharges)
			|| (command == common::DroidCommand_Ranged && !(fights && device->type().combat == common::DroidCombat_Astromech)))
		{
			continue;
		}
		commands.push_back(command);
	}
	if (data.part("harvest_power") && player->checkSkill(kNoviceScout))
	{
		commands.push_back(common::DroidCommand_Harvest);
	}
	if (data.part("trap_bonus") && player->checkSkill(kNoviceScout))
	{
		commands.push_back(common::DroidCommand_Trap);
	}
	return commands;
}

std::vector<int> DroidManager::programs(PlayerObject* player, DroidObject* droid) const
{
	DroidDevice* device = deviceOf(droid);
	return device && _masters(player, droid) ? _programs(player, device) : std::vector<int>();
}

void DroidManager::teach(PlayerObject* player, DroidObject* droid, int command)
{
	if (_masters(player, droid) && canAct(player) && !droid->isIncapacitated())
	{
		_program(player, droid, static_cast<DroidCommand>(command));
	}
}

bool DroidManager::listens(PlayerObject* player, DroidObject* droid)
{
	DroidDevice* device = deviceOf(droid);
	if (!device || !_masters(player, droid) || droid->isIncapacitated())
	{
		return false;
	}
	if (device->data().power <= 0.0)
	{
		_lowPower(droid);
		return false;
	}
	return true;
}

void DroidManager::_chatter(DroidObject* droid, const char* what, int kinds, int oneIn)
{
	DroidDevice* device = deviceOf(droid);
	const int personality = device && device->type().talks ? device->data().part("ai_diction") : 0;
	if (personality && gRandom->getRand() % static_cast<uint32>(oneIn) == 0)
	{
		gMessageLib->SendSpatialChat(droid, ::common::OutOfBand(std::string("npc_reaction/droid_") + chip(personality), std::string(what) + "_" + std::to_string(1 + gRandom->getRand() % static_cast<uint32>(kinds))));
	}
}

RadialMenuPtr DroidManager::bodyMenu(PlayerObject* player, DroidObject* droid)
{
	DroidDevice* device = deviceOf(droid);
	Menu menu;
	menu.add(radId_examine);
	if (!device)
	{
		return menu.take();
	}
	const DroidData& data = device->data();
	const bool his = _masters(player, droid);
	const bool grouped = player->getGroupId() && [&] {
		PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
		return master && master->getGroupId() == player->getGroupId();
	}();

	if (data.part("merchant_barker") && data.waypoint.planet >= 0)
	{
		menu.add(kMenu_Waypoint, moduleText("merchant_barker"));
	}
	if (data.part("stimpack_capacity") && (his || grouped))
	{
		const uint8 root = menu.add(kMenu_Stimpack, moduleText("request_stimpack"));
		if (his && player->checkSkill(kPharmacology4))
		{
			menu.add(kMenu_StimpackLoad, moduleText("load_stimpack"), root);
		}
	}
	if (!his)
	{
		return menu.take();
	}

	const uint8 options = menu.add(kMenu_Options, menuText("droid_options"));
	menu.add(radId_petStore, menuText("menu_release"), options);
	menu.add(kMenu_Recharge, menuText("menu_recharge"), options);
	if (data.part("storage_module_rating"))
	{
		menu.add(radId_serverPetOpen, menuText("menu_command_open"), options);
	}
	if (data.part("data_module_rating"))
	{
		menu.add(radId_serverPetDpad, menuText("menu_dpad"), options);
	}
	if (data.part("auto_repair_power"))
	{
		menu.add(kMenu_AutoRepair, moduleText("toggle_autorepair"), options);
	}

	// Who has a personality is spoken to.
	const std::vector<int> programs = _programs(player, device);
	if (data.part("ai_diction") && device->type().talks)
	{
		menu.add(radId_converseStart);
	}
	else
	{
		const uint8 program = menu.add(radId_petCommand, menuText("menu_command_droid"));
		for (const Entry& entry : kEntries)
		{
			if (std::find(programs.begin(), programs.end(), entry.command) != programs.end())
			{
				menu.add(entry.id, menuText(entry.text), program);
			}
		}
	}
	if (std::find(programs.begin(), programs.end(), common::DroidCommand_Harvest) != programs.end())
	{
		const uint8 harvest = menu.add(kMenu_Harvest, moduleText("harvest_options"));
		menu.add(radId_petTrick3, moduleText("program_target_harvest"), harvest);
		menu.add(kMenu_HarvestSet, moduleText("set_harvest_interest"), harvest);
		menu.add(kMenu_HarvestAuto, moduleText("toggle_auto_harvest"), harvest);
	}
	if (std::find(programs.begin(), programs.end(), common::DroidCommand_Trap) != programs.end())
	{
		const uint8 trap = menu.add(kMenu_Trap, moduleText("throw_trap_options"));
		menu.add(radId_petTrick4, moduleText("train_throw_one"), trap);
		menu.add(kMenu_TrapClear, moduleText("clear_trap"), trap);
	}
	if (data.part("struct_module_rating"))
	{
		const uint8 structures = menu.add(kMenu_Structures, moduleText("struct_maint_root"));
		menu.add(kMenu_StructuresGo, moduleText("struct_maint_perform"), structures);
		menu.add(kMenu_StructuresEdit, moduleText("struct_maint_edit"), structures);
	}
	if (std::any_of(data.parts.begin(), data.parts.end(), [] (const std::pair<const std::string, double>& part) { return part.first.compare(0, 13, "droid_effect_") == 0; })
		&& (player->checkSkill(kNoviceDancer) || player->checkSkill(kNoviceMusician)))
	{
		const uint8 effects = menu.add(kMenu_Effects, moduleText("toggle_effects"));
		menu.add(kMenu_EffectsSet, moduleText("effects_set_up"), effects);
	}
	if (data.part("playback_modules"))
	{
		menu.add(kMenu_Playback, moduleText(droid->track >= 0 ? "playback_menu_stop_playback" : "playback_menu_playback"));
	}
	if (data.part("merchant_barker") && player->checkSkill(kAdvertising4))
	{
		const uint8 bark = menu.add(kMenu_Bark, "@obj_attr_n:merchant_barker");
		menu.add(kMenu_BarkRecord, moduleText("record_message"), bark);
		menu.add(kMenu_BarkWaypoint, moduleText("store_waypoint"), bark);
		menu.add(kMenu_BarkOn, moduleText("barker_on_off"), bark);
	}
	if (data.part("bomb_level") && (player->checkSkill(kNoviceSmuggler) || player->checkSkill(kNoviceBountyHunter)))
	{
		menu.add(kMenu_Bomb, moduleText("detonate_droid"));
	}
	return menu.take();
}

void DroidManager::bodyChosen(PlayerObject* player, DroidObject* droid, uint32 item)
{
	DroidDevice* device = deviceOf(droid);
	const float kReach = 20.0f;		// as far as the client offers most of them
	if (!canAct(player) || !device || apart(player, droid) > kReach)
	{
		return;
	}
	DroidData& data = device->data();
	if (item == kMenu_Waypoint)
	{
		_giveWaypoint(player, droid);
		return;
	}
	if (item == kMenu_Stimpack)
	{
		_askStimpack(player, droid);
		return;
	}
	if (!_masters(player, droid))
	{
		return;
	}
	const auto refused = [&] {
		say(player, "not_enough_power", 0, "pet/droid_modules");
		_lowPower(droid);
	};
	// Without power these work all the same: storing, a battery, the storage and the memory.
	const bool free = item == radId_petStore || item == kMenu_Recharge || item == radId_serverPetOpen || item == radId_serverPetDpad || item == kMenu_TrapClear;
	if (data.power <= 0.0 && !free)
	{
		refused();
		return;
	}
	if (droid->isIncapacitated() && item != radId_petStore)
	{
		return;
	}
	for (const Entry& entry : kEntries)
	{
		if (item == static_cast<uint32>(entry.id))
		{
			_program(player, droid, entry.command);
			return;
		}
	}
	switch (item)
	{
	case radId_petStore:
	{
		if (_mayStore(player, droid))
		{
			_store(droid);
		}
	}
	break;

	case kMenu_Options:
	{
		// "On a normal droid, clicking Droid Options will default to the recharge option" (the client, helper_default_reminder)
		_recharge(player, droid);
	}
	break;

	case kMenu_Recharge:		_recharge(player, droid);						break;
	case radId_serverPetOpen:	_openThings(player, droid, device->storage);	break;
	case radId_serverPetDpad:	_openThings(player, droid, device->memory);		break;
	case radId_petTrick3:		_program(player, droid, common::DroidCommand_Harvest);	break;
	case radId_petTrick4:		_program(player, droid, common::DroidCommand_Trap);		break;

	case kMenu_AutoRepair:
	{
		if (data.part("auto_repair_power"))
		{
			data.set(DroidSwitch_AutoRepair, !data.has(DroidSwitch_AutoRepair));
			say(player, data.has(DroidSwitch_AutoRepair) ? "autorepair_on" : "autorepair_off", 0, "pet/droid_modules");
			_save(device);
		}
	}
	break;

	case kMenu_HarvestAuto:
	{
		if (data.part("harvest_power") && player->checkSkill(kNoviceScout))
		{
			data.set(DroidSwitch_AutoHarvest, !data.has(DroidSwitch_AutoHarvest));
			say(player, data.has(DroidSwitch_AutoHarvest) ? "auto_harvest_enabled" : "auto_harvest_disabled", 0, "pet/droid_modules");
			_save(device);
		}
	}
	break;

	case kMenu_HarvestSet:
	{
		if (data.part("harvest_power") && player->checkSkill(kNoviceScout))
		{
			_ask(player, "harvest", device);
			BStringVector rows;
			for (const char* row : {"set_interest_random", "set_interest_meat", "set_interest_hide", "set_interest_bone"})
			{
				rows.push_back(moduleText(row).c_str());
			}
			gUIManager->createNewListBox(this, "droid", moduleText("set_interest_d").c_str(), moduleText("set_interest_t").c_str(), rows, player, SUI_Window_Droid, SUI_LB_OKCANCEL, droid->getId());
		}
	}
	break;

	case kMenu_TrapClear:
	{
		if (data.part("trap_bonus"))
		{
			data.traps = 0;
			data.trapType = 0;
			say(player, "trap_matrix_cleared", 0, "pet/droid_modules");
			_save(device);
		}
	}
	break;

	case kMenu_StructuresGo:	_showMaintenance(player, device, false);	break;
	case kMenu_Structures:		_showMaintenance(player, device, false);	break;
	case kMenu_StructuresEdit:	_showMaintenance(player, device, true);		break;
	case kMenu_Effects:			_toggleEffects(player, droid);				break;
	case kMenu_EffectsSet:		_configureEffects(player, device);			break;
	case kMenu_StimpackLoad:	stimpackFor(player, NULL);					break;
	case kMenu_Bomb:			detonate(player, droid->getId(), "");		break;

	case kMenu_Playback:
	{
		if (droid->track >= 0)
		{
			_stopTrack(droid);
		}
		else
		{
			_showTracks(player, device);
		}
	}
	break;

	case kMenu_BarkRecord:
	{
		if (data.part("merchant_barker") && player->checkSkill(kAdvertising4))
		{
			const auto question = mQuestions.find(player->getId());
			if (question != mQuestions.end() && question->second.what == "record")
			{
				mQuestions.erase(question);
				say(player, "recording_message_off", 0, "pet/droid_modules");
				return;
			}
			_ask(player, "record", device);
			say(player, "recording_message_on", 0, "pet/droid_modules");
		}
	}
	break;

	case kMenu_BarkOn:
	{
		if (!data.part("merchant_barker") || !player->checkSkill(kAdvertising4))
		{
			break;
		}
		if (data.barks.empty())
		{
			say(player, "no_message_to_bark", 0, "pet/droid_modules");
			break;
		}
		data.set(DroidSwitch_Bark, !data.has(DroidSwitch_Bark));
		droid->barkAt = now() + 10000;		// "10 seconds after having the barker toggle turned on"
		droid->near.clear();
		say(player, data.has(DroidSwitch_Bark) ? "barking_on" : "barking_off", 0, "pet/droid_modules");
		_save(device);
	}
	break;

	case kMenu_BarkWaypoint:
	{
		if (data.part("merchant_barker") && player->checkSkill(kAdvertising4))
		{
			_askWaypoint(player, droid);
		}
	}
	break;

	default:
		break;
	}
}

DroidManager::Question& DroidManager::_ask(PlayerObject* player, const std::string& what, DroidDevice* device)
{
	Question& question = mQuestions[player->getId()];
	question = Question();
	question.what = what;
	question.device = device->getId();
	return question;
}

//=============================================================================
//
// Examine: the lines of "Droid Model Attributes" on the swganh wiki, by the client's names.

void DroidManager::sendDeviceAttributes(PlayerObject* player, DroidDevice* device)
{
	const DroidData& data = device->data();
	const DroidType& type = device->type();
	std::vector<std::pair<std::string, std::string> > rows;
	const auto add = [&rows] (const std::string& key, const std::string& value) { rows.push_back(std::make_pair(key, value)); };

	const int most = poolOf(type, data);
	const int pool = std::max(1, static_cast<int>(most * common::VitalityFactor(data.vitality)));
	add("challenge_level", std::to_string(common::DroidChallenge(type.combat, most, data.rating("combat_rating"))));
	add("creature_vitality", std::to_string(data.vitality) + "/" + std::to_string(data.mostVitality));
	static const char* const pools[] = {"creature_health", "creature_action", "creature_mind"};
	DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(device->getId() + 1));
	DroidData current = data;
	if (droid)
	{
		droid->remember(current);
	}
	for (int i = 0; i < 3; ++i)
	{
		const int full = pool - current.wounds[i];
		const int healed = droid ? 0 : static_cast<int>((now() - device->storedAt) / 1000);
		add(pools[i], std::to_string(current.pools[i] < 0 ? full : std::min(full, current.pools[i] + healed)) + "/" + std::to_string(full));
	}
	char text[64];
	if (canFight(type, data))
	{
		const common::DroidFight fight = common::DroidFighting(type.combat, most, type.mostPool, data.rating("combat_rating"));
		snprintf(text, sizeof(text), "%.2f", fight.seconds);
		add("creature_attack", text);
		snprintf(text, sizeof(text), "%.2f", fight.toHit);
		add("creature_tohit", text);
		add("creature_damage", std::to_string(fight.minDamage) + " - " + std::to_string(fight.maxDamage));
	}
	add("battery_power", std::to_string(static_cast<int>(std::ceil(data.power))) + "%");

	// what is built in, the ratings as whole numbers
	for (const auto& part : data.parts)
	{
		const std::string& name = part.first;
		const int value = data.part(name.c_str());
		if (value <= 0 || name.compare(0, 9, "creature_") == 0 || name == "power_level" || name == "combat_rating")
		{
			continue;
		}
		if (name == "ai_diction")
		{
			add(name, chip(value));
		}
		else if (name.compare(0, 16, "crafting_station") == 0 || name.compare(0, 13, "droid_effect_") == 0 || name == "is_repair_droid" || name == "merchant_barker")
		{
			add(name, "Installed");
		}
		else if (name == "storage_module_rating" || name == "medpower" || name == "data_module_rating")
		{
			const double worth = name == "medpower" ? common::DroidMedical(part.second) * 100.0 + 0.5 : name == "data_module_rating" ? common::DroidData(part.second) : common::DroidStorage(part.second);
			add(name, std::to_string(static_cast<int>(worth)));
		}
		else if (name == "stimpack_capacity")
		{
			add(name, std::to_string(data.stimpackUses()) + "/" + std::to_string(value));
		}
		else if (name == "trap_bonus")
		{
			add(name, std::to_string(value));
			add("max_trap_load", std::to_string(data.traps) + "/" + std::to_string(common::DroidTraps(part.second)));
		}
		else
		{
			add(name, std::to_string(value));
		}
	}
	if (data.part("data_module_rating") && type.combat == common::DroidCombat_Astromech)
	{
		add("data_module_cert_needed", std::to_string(common::DroidLevel(data.rating("data_module_rating"))));
	}
	if (data.frame >= 0 || data.trim >= 0)
	{
		add("customization_cnt", std::to_string(data.colorCalls));
	}
	add("pet_command", "");
	for (const auto& word : data.words)
	{
		add("pet_command_" + std::to_string(word.first), word.second);
	}
	gPilotDroids->addAttributes(player, device->getId(), &rows);
	sendRows(player, device->getId(), rows);
}

void DroidManager::sendBodyAttributes(PlayerObject* player, DroidObject* droid)
{
	DroidDevice* device = deviceOf(droid);
	if (!device)
	{
		return;
	}
	const DroidData& data = device->data();
	std::vector<std::pair<std::string, std::string> > rows;
	if (!data.name.empty())
	{
		rows.push_back(std::make_pair("original_name_creature", device->modelName()));
	}
	rows.push_back(std::make_pair("armorrating", "None"));
	if (const int percent = common::DroidArmor(data.rating("armor_module")))
	{
		for (const char* kind : {"kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical"})
		{
			rows.push_back(std::make_pair(std::string("cat_armor_effectiveness.armor_eff_") + kind, std::to_string(percent) + "%"));
		}
	}
	if (PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner())))
	{
		rows.push_back(std::make_pair("owner", std::string(master->getFirstName().getAnsi()) + (master->getLastName().getLength() ? std::string(" ") + master->getLastName().getAnsi() : "")));
	}
	if (_masters(player, droid))
	{
		rows.push_back(std::make_pair("battery_power", std::to_string(static_cast<int>(std::ceil(data.power))) + "%"));
		if (const int most = data.part("stimpack_capacity"))
		{
			rows.push_back(std::make_pair("stimpack_power", std::to_string(data.stimpacks.empty() ? 0 : data.stimpacks.front().first)));
			rows.push_back(std::make_pair("stimpack_capacity", std::to_string(data.stimpackUses()) + "/" + std::to_string(most)));
			rows.push_back(std::make_pair("stimpack_speed", std::to_string(data.part("stimpack_speed"))));
		}
		if (data.part("trap_bonus"))
		{
			rows.push_back(std::make_pair("max_trap_load", std::to_string(data.traps) + "/" + std::to_string(common::DroidTraps(data.rating("trap_bonus")))));
		}
	}
	sendRows(player, droid->getId(), rows);
}

void DroidManager::_listCommands(PlayerObject* player, DroidDevice* device)
{
	BStringVector rows;
	for (const auto& word : device->data().words)
	{
		rows.push_back(("@obj_attr_n:pet_command_" + std::to_string(word.first)).c_str());
		rows.push_back(("    " + word.second).c_str());
	}
	_ask(player, "list", device);
	gUIManager->createNewListBox(this, "droid", "@obj_attr_n:pet_command", device->modelName().c_str(), rows, player, SUI_Window_Droid, SUI_LB_OK);
}

//=============================================================================
//
// Teaching: he chooses a command, and the next he says is the word for it.

void DroidManager::_program(PlayerObject* player, DroidObject* droid, DroidCommand command)
{
	DroidDevice* device = deviceOf(droid);
	const std::vector<int> programs = _programs(player, device);
	if (std::find(programs.begin(), programs.end(), command) == programs.end())
	{
		return;
	}
	droid->learns = command;
	gMessageLib->sendFlyText(droid, "npc_reaction/flytext", "alert", 204, 204, 0, 0);
}

void DroidManager::_learn(DroidObject* droid, PlayerObject* player, const std::string& word)
{
	DroidDevice* device = deviceOf(droid);
	DroidData& data = device->data();
	const int command = droid->learns;
	droid->learns = common::DroidCommand_None;
	const bool taken = std::any_of(data.words.begin(), data.words.end(), [&] (const std::pair<const int, std::string>& each) { return each.first != command && each.second == word; });
	if (word.size() < common::kShortestDroidWord || word.size() > common::kLongestDroidWord || word.find_first_of("\n=?") != std::string::npos || taken)
	{
		say(player, "pet_nolearn");
		_showConfused(droid);
		return;
	}
	data.words[command] = word;
	gMessageLib->sendFlyText(droid, "npc_reaction/flytext", "threaten", 0, 204, 0, 0);
	say(player, "pet_learn");

	data.taught.push_back(word);
	if (data.taught.size() > common::kDroidNameTimes)
	{
		data.taught.erase(data.taught.begin());
	}
	const std::string name = common::DroidNameFrom(data.taught);
	if (!name.empty() && !device->type().talks)
	{
		data.taught.clear();
		// The list of refused names is for players' names, and good enough for theirs.
		if (name.size() <= 20 && !common::IsObscene(name, mRefusedNames))
		{
			data.name = name;
			droid->setFirstName(name.c_str());
			device->setCustomName(name.c_str());
			gMessageLib->SendSpatialChat(droid, std::wstring(name.begin(), name.end()) + L"?");
			for (PlayerObject* watcher : *droid->getRegisteredWatchers())
			{
				gMessageLib->sendCreatureName(droid, watcher);
			}
			_drawAnew(device);
			LOG(INFO) << "Droid " << device->getId() << " is called " << name << " by " << player->getId();
		}
	}
	_save(device);
}

//=============================================================================
//
// Hearing.

void DroidManager::heard(PlayerObject* speaker, const std::wstring& said)
{
	const auto question = mQuestions.find(speaker->getId());
	if (question != mQuestions.end() && question->second.what == "record")
	{
		DroidDevice* device = _deviceById(speaker, question->second.device);
		if (said.size() > 128)
		{
			say(speaker, "message_too_long", 0, "pet/droid_modules");
			return;
		}
		mQuestions.erase(question);
		if (device)
		{
			std::string text;
			for (wchar_t c : said)
			{
				text += c >= 32 && c < 127 ? static_cast<char>(c) : '?';
			}
			device->data().barks = text;
			say(speaker, "message_saved", 0, "pet/droid_modules");
			_save(device);
		}
		return;
	}
	for (const auto& entry : mCalled)
	{
		DroidObject* droid = dynamic_cast<DroidObject*>(gWorldManager->getObjectById(entry.second));
		DroidDevice* device = deviceOf(droid);
		const bool his = droid && droid->owner() == speaker->getId();
		if (!device || (!his && droid->friendId != speaker->getId()) || apart(speaker, droid) > kHeardReach)
		{
			continue;
		}
		const std::string text = narrow(said);
		if (his && droid->learns != common::DroidCommand_None)
		{
			_learn(droid, speaker, text);
			continue;
		}
		const DroidCommand command = common::DroidCommandFor(device->data().words, device->data().name, text);
		if (command != common::DroidCommand_None)
		{
			_obey(droid, speaker, command, speaker->getTargetId());
		}
	}
}

void DroidManager::tellPet(PlayerObject* player, uint64 targetId, const std::string& said)
{
	DroidObject* droid = calledBy(player->getId());
	DroidDevice* device = deviceOf(droid);
	if (!device || !canAct(player) || apart(player, droid) > kTellReach || said.size() < common::kShortestDroidWord)
	{
		return;
	}
	if (droid->learns != common::DroidCommand_None)
	{
		_learn(droid, player, said);
		return;
	}
	const DroidCommand command = common::DroidCommandFor(device->data().words, device->data().name, said);
	if (command != common::DroidCommand_None)
	{
		_obey(droid, player, command, targetId);
	}
}

void DroidManager::_showConfused(DroidObject* droid)
{
	gMessageLib->sendFlyText(droid, "npc_reaction/flytext", "confused", 204, 204, 0, 0);
}

//=============================================================================
//
// Doing it.

void DroidManager::_obey(DroidObject* droid, PlayerObject* player, DroidCommand command, uint64 targetId)
{
	DroidDevice* device = deviceOf(droid);
	if (!canAct(player) || droid->isIncapacitated())
	{
		return;
	}
	DroidData& data = device->data();
	if (command == common::DroidCommand_Store)
	{
		if (_masters(player, droid) && _mayStore(player, droid))
		{
			_store(droid);
		}
		return;
	}
	if (data.power <= 0.0)
	{
		_lowPower(droid);
		return;
	}
	LOG(INFO) << "Droid " << droid->getId() << " does " << command << " for " << player->getId() << ", target " << targetId;
	gMessageLib->sendFlyText(droid, "npc_reaction/flytext", "threaten", 0, 204, 0, 0);
	CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));

	switch (command)
	{
	case common::DroidCommand_Follow:
	case common::DroidCommand_FollowOther:
	{
		PlayerObject* leader = command == common::DroidCommand_Follow ? player : dynamic_cast<PlayerObject*>(target);
		if (!leader)
		{
			_showConfused(droid);
			return;
		}
		droid->breakOff();
		droid->fought = false;
		droid->errand = DroidErrand_None;
		_follow(droid, leader->getId());
	}
	break;

	case common::DroidCommand_Stay:
	{
		droid->breakOff();
		droid->fought = false;
		droid->errand = DroidErrand_None;
		droid->task = DroidTask_Stay;
		_carryOn(droid);
	}
	break;

	case common::DroidCommand_Friend:
	{
		PlayerObject* other = dynamic_cast<PlayerObject*>(target);
		if (!other || !_masters(player, droid) || other == player)
		{
			_showConfused(droid);
			return;
		}
		droid->friendId = other->getId();
	}
	break;

	case common::DroidCommand_Column:
	case common::DroidCommand_Wedge:
	{
		droid->behind = command == common::DroidCommand_Column ? kColumnBehind : kWedgeBehind;
		if (droid->task == DroidTask_Follow && droid->errand == DroidErrand_None && !droid->isFighting())
		{
			_follow(droid, droid->leader ? droid->leader : player->getId());
		}
	}
	break;

	case common::DroidCommand_GetPatrol:
	{
		const DroidPlace place = {player->getParentId(), player->mPosition, player->getWorldPosition()};
		if (droid->patrol.size() >= kPatrolPoints || (!droid->patrol.empty() && glm::distance(droid->patrol.back().world, place.world) > kPatrolApart))
		{
			_showConfused(droid);
			return;
		}
		droid->patrol.push_back(place);
		say(player, "patrol_added");
	}
	break;

	case common::DroidCommand_ClearPatrol:
	{
		droid->patrol.clear();
		say(player, "patrol_removed");
		if (droid->task == DroidTask_Patrol)
		{
			droid->task = DroidTask_Stay;
			_carryOn(droid);
		}
	}
	break;

	case common::DroidCommand_Patrol:
	{
		if (droid->patrol.empty())
		{
			_showConfused(droid);
			return;
		}
		droid->breakOff();
		droid->fought = false;
		droid->task = DroidTask_Patrol;
		droid->patrolNext = 0;
		_carryOn(droid);
	}
	break;

	case common::DroidCommand_Guard:
	{
		// Again with nobody chosen, or with an enemy: its master, or no longer.
		PlayerObject* other = dynamic_cast<PlayerObject*>(target);
		const uint64 guards = other && !playersMayFight(player, other) ? other->getId() : player->getId();
		droid->guards = droid->guards == guards ? 0 : guards;
	}
	break;

	case common::DroidCommand_Attack:
	{
		_attack(droid, player, targetId);
	}
	break;

	case common::DroidCommand_Ranged:
	{
		if (!canFight(device->type(), data) || !device->type().ranged)
		{
			_showConfused(droid);
			return;
		}
		data.set(DroidSwitch_Ranged, !data.has(DroidSwitch_Ranged));
		droid->setRanged(data.has(DroidSwitch_Ranged));
		say(player, data.has(DroidSwitch_Ranged) ? "ranged_attack_toggled" : "ranged_attack_toggled_off");
		_save(device);
	}
	break;

	case common::DroidCommand_Group:
	{
		// The group list knows players only (docs/DROIDS.md, "What is open").
		_showConfused(droid);
	}
	break;

	case common::DroidCommand_Repair:
	case common::DroidCommand_Recharge:
	{
		DroidObject* other = dynamic_cast<DroidObject*>(target);
		if (!other || other == droid || apart(droid, other) > kTellReach)
		{
			_showConfused(droid);
			return;
		}
		_goFor(droid, command == common::DroidCommand_Repair ? DroidErrand_Repair : DroidErrand_Recharge, other->getId(), player->getId());
	}
	break;

	case common::DroidCommand_Harvest:
	{
		_goFor(droid, DroidErrand_Harvest, targetId, player->getId());
	}
	break;

	case common::DroidCommand_Trap:
	{
		droid->askedBy = player->getId();
		droid->errandFor = targetId;
		_fireTrap(droid);
	}
	break;

	default:
		_showConfused(droid);
		break;
	}
}

void DroidManager::_follow(DroidObject* droid, uint64 leader)
{
	droid->task = DroidTask_Follow;
	droid->leader = leader;
	CreatureObject* body = droid;
	gFollowers.follow(body, leader, 0, droid->behind);
}

// Back to what it did before the fight or the errand.
void DroidManager::_carryOn(DroidObject* droid)
{
	if (droid->isIncapacitated())
	{
		return;
	}
	switch (droid->task)
	{
	case DroidTask_Follow:
		_follow(droid, droid->leader);
		break;
	case DroidTask_Stay:
		gFollowers.stop(droid->getId());
		break;
	case DroidTask_Patrol:
		gFollowers.stop(droid->getId());		// the next look sends it on
		break;
	}
}

void DroidManager::_processPatrol(DroidObject* droid)
{
	if (droid->task != DroidTask_Patrol || droid->errand != DroidErrand_None || droid->patrol.empty() || gFollowers.isWalking(droid->getId()))
	{
		return;
	}
	const DroidPlace& place = droid->patrol[droid->patrolNext % droid->patrol.size()];
	droid->patrolNext = (droid->patrolNext + 1) % droid->patrol.size();
	gFollowers.walk(droid, place.room, place.position, kPatrolSpeed);
}

// It goes there first. False: it can't.
bool DroidManager::_goFor(DroidObject* droid, DroidErrand errand, uint64 target, uint64 askedBy)
{
	Object* goal = gWorldManager->getObjectById(target);
	if (!goal)
	{
		_showConfused(droid);
		return false;
	}
	droid->breakOff();
	droid->fought = false;
	droid->errand = errand;
	droid->errandFor = target;
	droid->askedBy = askedBy;
	droid->errandUntil = now() + kErrandTakes;
	if (apart(droid, goal) > kErrandReach)
	{
		gFollowers.walk(droid, goal->getParentId(), goal->mPosition, kErrandSpeed);
	}
	return true;
}

void DroidManager::_processErrand(DroidObject* droid, uint64 time)
{
	if (droid->errand == DroidErrand_None)
	{
		if (!droid->corpses.empty())
		{
			const uint64 corpse = droid->corpses.front();
			droid->corpses.erase(droid->corpses.begin());
			if (gWorldManager->getObjectById(corpse))
			{
				_goFor(droid, DroidErrand_Harvest, corpse, droid->owner());
			}
		}
		return;
	}
	Object* goal = gWorldManager->getObjectById(droid->errandFor);
	const bool there = goal && apart(droid, goal) <= kErrandReach;
	if (goal && !there && time < droid->errandUntil)
	{
		if (!gFollowers.isWalking(droid->getId()))
		{
			gFollowers.walk(droid, goal->getParentId(), goal->mPosition, kErrandSpeed);
		}
		return;
	}
	const DroidErrand errand = droid->errand;
	droid->errand = DroidErrand_None;
	gFollowers.stop(droid->getId());
	if (there)
	{
		switch (errand)
		{
		case DroidErrand_Harvest:	_harvest(droid);		break;
		case DroidErrand_Repair:	_repairOther(droid);	break;
		case DroidErrand_Recharge:	_rechargeOther(droid);	break;
		case DroidErrand_Stimpack:	_giveStimpack(droid);	break;
		default:	break;
		}
	}
	if (droid->errand == DroidErrand_None && droid->corpses.empty())
	{
		_carryOn(droid);
	}
}

//=============================================================================
//
// Fighting for him.

void DroidManager::_attack(DroidObject* droid, PlayerObject* player, uint64 targetId)
{
	CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));
	PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
	PlayerObject* other = dynamic_cast<PlayerObject*>(target);
	DroidObject* droids = dynamic_cast<DroidObject*>(target);
	const bool allowed = target && master && target != droid && !target->isDead() && !target->isIncapacitated()
		&& (other ? playersMayFight(master, other) : target->attackableFor(master)) && (!droids || droids->owner() != master->getId());
	if (!allowed || apart(droid, target) > 64.0f || !droid->attack(target))
	{
		_showConfused(droid);
		return;
	}
	droid->fought = true;
	droid->foughtAt = now();
	_chatter(droid, "attacked", 14);
}

// "Your pet will attack anyone who attacks the guarded target."
void DroidManager::_processGuard(DroidObject* droid)
{
	if (!droid->guards || droid->isFighting())
	{
		return;
	}
	PlayerObject* guarded = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->guards));
	PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(droid->owner()));
	if (!guarded || !master || apart(droid, guarded) > 64.0f)
	{
		return;
	}
	for (uint64 id : *guarded->getDefenders())
	{
		CreatureObject* enemy = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(id));
		if (enemy && !enemy->isDead() && !enemy->isIncapacitated() && (enemy->getTargetId() == guarded->getId() || enemy->checkDefenderList(guarded->getId())))
		{
			PlayerObject* other = dynamic_cast<PlayerObject*>(enemy);
			if ((other ? playersMayFight(master, other) : enemy->attackableFor(master)) && droid->attack(enemy))
			{
				droid->fought = true;
				return;
			}
		}
	}
}
