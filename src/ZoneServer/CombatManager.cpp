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

#include "CombatManager.h"
#include "Inventory.h"
#include "CompanionObject.h"
#include "PlayerCityManager.h"
#include "SmugglerManager.h"
#include "ContainerManager.h"
#include "NpcManager.h"
#include "Faction.h"
#include "LairObject.h"
#include "LastingManager.h"

#include "AttackableCreature.h"
#include "CMWeaponGroup.h"
#include "ObjectControllerCommandMap.h"
#include "ObjectControllerOpcodes.h"
#include "PlayerObject.h"
#include "CraftingSession.h"
#include "Scout.h"
#include "ScoutManager.h"
#include "Sight.h"
#include "SkillManager.h"
#include "SkillEnums.h"
#include "ForceManager.h"
#include "BountyManager.h"
#include "VisibilityManager.h"
#include "GroupManager.h"
#include "SpatialIndexManager.h"
#include "StateManager.h"
#include "Trade.h"
#include "Weapon.h"
#include "PetManager.h"
#include "WeaponLastingManager.h"
#include "WorldManager.h"
#include "WorldConfig.h"

#include "Common/WornArmor.h"
#include "Common/MovementSkills.h"
#include "Common/ScoutRules.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/EachRow.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

#include "Utils/clock.h"
#include "Utils/rand.h"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <sstream>
#include <vector>
//=========================================================================================

bool			CombatManager::mInsFlag		= false;
CombatManager*	CombatManager::mSingleton	= NULL;

namespace {

// below
bool isThrownSaber(const ObjectControllerCmdProperties* command, Weapon* weapon);
bool saberMoveFits(ObjectControllerCmdProperties* command, Weapon* weapon);

// Marks the query for the weapon models' damage types.
int kDamageTypesQuery;
// Marks the query for the weapons' certificates.
int kCertificatesQuery;

std::string weaponSkill(Weapon* weapon);
bool isRanged(Weapon* weapon);

// Beside the buff "rallied": what it adds, and a squad leader's /steadyaim.
const char* const kSteadied = "steadied";
const char* const kRallyDefense = "rally.defense";
const char* const kRallyStates = "rally.states";
// A smuggler who waits for a hit to feign death.
const char* const kFeigning = "feigning";

bool isSilentBuff(const std::string& name)
{
    return name == kSteadied || name == kRallyDefense || name == kRallyStates || name == kFeigning;
}

struct ModelDamageType
{
    BString	model;
    BString	type;
};

struct Certificate
{
    uint32	itemType;
    uint32	skillId;
};
} // namespace

//=========================================================================================

CombatManager::CombatManager(Database* database) :
    mDatabase(database)
{
    //gLogger->log(LogManager::INFORMATION,"Start loading weapon groups.");
    // load default attack animations
    mDatabase->executeSqlAsync(this, 0, "SELECT id,defaultAttackAnimationCrc,defaultCombatSpam FROM %s.weapon_groups ORDER BY id",mDatabase->galaxy());
    mDatabase->executeSqlAsync(this, &kDamageTypesQuery,
        "SELECT t.object_string, d.attribute_value FROM %s.item_types t "
        "INNER JOIN %s.item_family_attribute_defaults d ON (d.item_type_id = t.id) "
        "INNER JOIN %s.attributes a ON (a.id = d.attribute_id) "
        "WHERE a.name = 'cat_wpn_damage.wpn_damage_type' AND d.attribute_value NOT IN ('', '-')",
        mDatabase->galaxy(), mDatabase->galaxy(), mDatabase->galaxy());
    mDatabase->executeSqlAsync(this, &kCertificatesQuery, "SELECT item_type, skill_id FROM %s.weapon_certificates", mDatabase->galaxy());

    eachRow(mDatabase, std::string("SELECT item_type, command, ideal_range, max_range, radius, uses, animation, spam, everybody FROM ") + mDatabase->galaxy()
        + ".thrown_weapons", [this] (const sql::ResultSet& row) {
        ThrownKind kind;
        const std::string command = row.getString(2).c_str();
        kind.command = command == "throwgrenade" ? opOCthrowgrenade : command == "fireheavyweapon" ? opOCfireheavyweapon : 0;
        kind.idealRange = static_cast<float>(row.getDouble(3));
        kind.maxRange = static_cast<float>(row.getDouble(4));
        kind.radius = static_cast<float>(row.getDouble(5));
        kind.uses = row.getInt(6);
        kind.animation = row.getString(7).c_str();
        kind.spam = row.getString(8).c_str();
        kind.everybody = row.getInt(9) != 0;
        mThrownKinds[row.getUInt(1)] = kind;
    });
    eachRow(mDatabase, std::string("SELECT name, value FROM ") + mDatabase->galaxy() + ".thrown_settings", [this] (const sql::ResultSet& row) {
        mThrownSettings[row.getString(1).c_str()] = static_cast<float>(row.getDouble(2));
    });

    // The rules come with the scripts (ZoneServer). Without them, attacks fall
    // back to the old fixed rules.

    // Stuns, dizziness and the like wear off (their durations: the special
    // moves table, migration 010).
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &CombatManager::_expireStates), 7, 1000, NULL);
}

//=========================================================================================

CombatManager* CombatManager::Init(Database* database)
{
    if(mInsFlag == false)
    {
        mSingleton = new CombatManager(database);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;
}

//======================================================================================================================

CombatManager::~CombatManager()
{
    WeaponGroups::iterator it = mWeaponGroups.begin();

    while(it != mWeaponGroups.end())
    {
        delete(*it);

        it = mWeaponGroups.erase(it);
    }

    mInsFlag = false;
    delete(mSingleton);
}

//======================================================================================================================
//
// database callback
//

void CombatManager::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    if (ref == &kDamageTypesQuery)
    {
        DataBinding* typeBinding = mDatabase->createDataBinding(2);
        typeBinding->addField(DFT_bstring, offsetof(ModelDamageType, model), 255, 0);
        typeBinding->addField(DFT_bstring, offsetof(ModelDamageType, type), 255, 1);
        for (uint64 i = 0; i < result->getRowCount(); i++)
        {
            ModelDamageType row;
            result->getNextRow(typeBinding, &row);
            mDamageTypes[row.model.getAnsi()] = row.type.getAnsi();
        }
        mDatabase->destroyDataBinding(typeBinding);
        return;
    }
    if (ref == &kCertificatesQuery)
    {
        DataBinding* certificateBinding = mDatabase->createDataBinding(2);
        certificateBinding->addField(DFT_uint32, offsetof(Certificate, itemType), 4, 0);
        certificateBinding->addField(DFT_uint32, offsetof(Certificate, skillId), 4, 1);
        for (uint64 i = 0; i < result->getRowCount(); i++)
        {
            Certificate row;
            result->getNextRow(certificateBinding, &row);
            mCertificates[row.itemType].push_back(row.skillId);
        }
        mDatabase->destroyDataBinding(certificateBinding);
        return;
    }

    CMWeaponGroup*	weaponGroup;
    DataBinding*	binding = mDatabase->createDataBinding(3);

    binding->addField(DFT_uint32,offsetof(CMWeaponGroup,mId),4,0);
    binding->addField(DFT_uint32,offsetof(CMWeaponGroup,mDefaultAttackAnimationCrc),4,1);
    binding->addField(DFT_bstring,offsetof(CMWeaponGroup,mDefaultCombatSpam),64,2);

    uint64 count = result->getRowCount();
    mWeaponGroups.reserve((uint32)count);

    for(uint64 i = 0; i < count; i++)
    {
        weaponGroup = new CMWeaponGroup();

        result->getNextRow(binding,weaponGroup);

        mWeaponGroups.push_back(weaponGroup);
    }

    mDatabase->destroyDataBinding(binding);
    //gLogger->log(LogManager::NOTICE,"Finished Loading weapon groups.");
}

//=============================================================================================================================
//
// get the animation crc for the default attack belonging to a weapon group
//

uint32 CombatManager::getDefaultAttackAnimation(uint32 weaponGroup)
{
    WeaponGroups::iterator it = mWeaponGroups.begin();

    while(it != mWeaponGroups.end())
    {
        if((*it)->mId == weaponGroup)
        {
            return((*it)->mDefaultAttackAnimationCrc);
        }

        ++it;
    }

    // default unarmed attack to be safe
    return(1136984016);
}

//=============================================================================================================================
//
// get the combat spam for the default attack belonging to a weapongroup
//

BString CombatManager::getDefaultSpam(uint32 weaponGroup)
{
    WeaponGroups::iterator it = mWeaponGroups.begin();

    while(it != mWeaponGroups.end())
    {
        if((*it)->mId == weaponGroup)
        {
            return((*it)->mDefaultCombatSpam.getAnsi());
        }

        ++it;
    }

    // default unarmed spam to be safe
    return("melee");
}

//=============================================================================================================================
//
// "Initiating Combat with a Lightsaber equipped" (docs/JEDI.md, "Seen as a Jedi").
//

static void showsSaber(PlayerObject* player)
{
	Weapon* held = dynamic_cast<Weapon*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
	if (held && held->getGroup() == WeaponGroup_Saber && !player->states.checkState(CreatureState_Combat))
	{
		gVisibilityManager->seen(player, VisibilityManager::Fight);
	}
}

//======================================================================================================================
//
// verify combat state
//

bool CombatManager::_verifyCombatState(CreatureObject* attacker, uint64 defenderId)
{
	PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);
	CreatureObject* defender = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(defenderId));

	if (!defender)
	{
		// No such object.
		return(false);
	}

	// Do not try to attack already incapped or dead objects.
	if (defender->isIncapacitated() || defender->isDead())
	{
		return false;
	}

	//Do not attack if we are incapped or already dead, or sit where nobody can fight.
	if (attacker->isIncapacitated() || attacker->isDead() || !playerAttacker || gForceManager->isGroggy(playerAttacker) || !gPetManager->mayFight(playerAttacker, true))
	{
		return false;
	}

	// make sure we got both objects
	if (playerAttacker && defender)
	{
		// A player target: a duel, or both Special Forces on opposing sides.
		if (PlayerObject* defenderPlayer = dynamic_cast<PlayerObject*>(defender))
		{
			// also return, if our target is incapacitated or dead
			if(!playersMayFight(playerAttacker, defenderPlayer))
			{
				return(false);
			}

			if(defenderPlayer->isIncapacitated())
			{
				// gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_incap");
				return(false);
			}
			else if(defenderPlayer->isDead())
			{
				// gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_dead");
				return(false);
			}

			gBountyManager->struck(playerAttacker, defenderPlayer);
			gForceManager->disturb(attacker);
			showsSaber(playerAttacker);
			// put us in combat state	
			gStateManager.setCurrentActionState(attacker, CreatureState_Combat);
            gStateManager.setCurrentActionState(attacker, CreatureState_CombatAttitudeNormal);
			// put our target in combat state
			if(!defenderPlayer->states.checkState(CreatureState_Combat))
			{

				gStateManager.setCurrentActionState(defender, CreatureState_Combat);
                gStateManager.setCurrentActionState(defender, CreatureState_CombatAttitudeNormal);
			}

			// update our defender list
			if (!playerAttacker->checkDefenderList(defenderPlayer->getId()))
			{
				playerAttacker->addDefender(defenderPlayer->getId());
				gMessageLib->sendDefenderUpdate(playerAttacker,1,playerAttacker->getDefenders()->size() - 1,defenderPlayer->getId());
			}

			// update our targets defender list
			if (!defenderPlayer->checkDefenderList(playerAttacker->getId()))
			{
				defenderPlayer->addDefender(playerAttacker->getId());
				gMessageLib->sendDefenderUpdate(defenderPlayer,1,defenderPlayer->getDefenders()->size() - 1,playerAttacker->getId());
			}

			if (!defenderPlayer->autoAttackEnabled())
			{
				// Player can/may start auto-attack if idle.
				defenderPlayer->getController()->enqueueAutoAttack(playerAttacker->getId());
			}

		}
		else
		{
			// our target is a creature
			if (defender->isIncapacitated())
			{
				// gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_incap");
				return(false);
			}
			else if (defender->isDead())
			{
				// gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_dead");
				return(false);
			}

			// Vefify that out target is attackable. It's not nice to spam attacks at innocent npc's.
			if (!defender->attackableFor(playerAttacker))
			{
				return(false);
			}

			// put us in combat state
			// if (!playerAttacker->states.checkState((CreatureState)(CreatureState_Combat + CreatureState_CombatAttitudeNormal)))
			{
				// playerAttacker->togglePvPStateOn((CreaturePvPStatus)(CreaturePvPStatus_Attackable + CreaturePvPStatus_Aggressive + CreaturePvPStatus_Enemy));
				showsSaber(playerAttacker);
				gMessageLib->sendUpdatePvpStatus(playerAttacker,playerAttacker, playerAttacker->getPvPStatus() | CreaturePvPStatus_Attackable);

				// TEST STATE MANAGER!
				gStateManager.setCurrentActionState(attacker, CreatureState_Combat);
                gStateManager.setCurrentActionState(attacker, CreatureState_CombatAttitudeNormal);
				
			}

			if (!defender->states.checkState((CreatureState_Combat)))
			{
				// Creature was NOT in combat before, and may very well be dormant.
				// Wake him up.
				gWorldManager->forceHandlingOfDormantNpc(defender->getId());
				gWorldManager->forceHandlingOfReadyNpc(defender->getId());

				// Creature may need some aggro built up before going into combat state??
			
				gStateManager.setCurrentActionState(defender, CreatureState_Combat);
                gStateManager.setCurrentActionState(defender, CreatureState_CombatAttitudeNormal);
			}

			gMessageLib->sendUpdatePvpStatus(defender, playerAttacker, defender->getPvPStatus() | CreaturePvPStatus_Attackable | CreaturePvPStatus_Enemy);

			// update our defender list
			if (!playerAttacker->checkDefenderList(defender->getId()))
			{
				playerAttacker->addDefender(defender->getId());
				gMessageLib->sendDefenderUpdate(playerAttacker,1,playerAttacker->getDefenders()->size() - 1,defender->getId());
			}

			// update our targets defender list
			if (!defender->checkDefenderList(playerAttacker->getId()))
			{
				defender->addDefender(playerAttacker->getId());
				gMessageLib->sendDefenderUpdate(defender,1, defender->getDefenders()->size() - 1,playerAttacker->getId());
			}
		}
	}
	else
	{
		return(false);
	}
	 
	return(true);
}

//======================================================================================================================

bool CombatManager::handleAttack(CreatureObject *attacker, uint64 targetId, ObjectControllerCmdProperties *cmdProperties, uint64* delayMs,
                                 uint32* failStatus, uint32* failDetail)
{
    // The command queue's statuses (the client's cmd_err lines): 1 locomotion,
    // 3 invalid target, 4 target out of range.
    auto fail = [&] (uint32 status, uint32 detail) {
        if (failStatus) *failStatus = status;
        if (failDetail) *failDetail = detail;
        return false;
    };

    CreatureObject* defender = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));

    // get the current weapon
    Weapon* weapon = dynamic_cast<Weapon*>(attacker->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
    if (!weapon)
    {
        return(false);
    }

    if (!defender || isUsedUp(weapon))
    {
        return fail(3, 0);
    }

    // An incapacitated or dead attacker: the client says nothing for these
    // locomotions (19 incapacitated, 20 dead).
    if (attacker->isIncapacitated())
    {
        return fail(1, 19);
    }
    if (attacker->isDead())
    {
        return fail(1, 20);
    }

    // From the saddle only plain attacks, from a vehicle none.
    PlayerObject* rider = dynamic_cast<PlayerObject*>(attacker);
    if (rider && !gPetManager->mayFight(rider, cmdProperties->mCmdCrc == 0xa8fef90a))
    {
        return fail(kRefused, 0);
    }

    // Surprise Shot works from cover only: its description in the client says so,
    // and is what the player reads. It leaves the cover as it is (the notes of
    // 4 September 2003).
    if (cmdProperties->mCmdCrc == opOCsurpriseshot && !attacker->states.checkState(CreatureState_Cover))
    {
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(attacker))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("cmd_d", "surpriseshot"), player);
        }
        return fail(kRefused, 0);
    }

    // The specials belong to weapons one has learned to use.
    PlayerObject* player = dynamic_cast<PlayerObject*>(attacker);
    if (player && cmdProperties->mCmdCrc != opOCattack && !isCertified(player, weapon))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("cbt_spam", "no_ability"), player);
        return fail(kRefused, 0);
    }

    // The acid rifle's own, which the command table can't tell from other rifles.
    const uint32 special = cmdProperties->mCmdCrc;
    if (player && (special == opOCfireacidsingle1 || special == opOCfireacidsingle2 || special == opOCfireacidcone1 || special == opOCfireacidcone2)
            && weaponSkill(weapon) != "heavy_rifle_acid")
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("cbt_spam", "no_ability"), player);
        return fail(kRefused, 0);
    }

    // A lightsaber's moves are for one kind of them each; the slashes and throws are for all.
    if (player && weapon->getGroup() == WeaponGroup_Saber && !saberMoveFits(cmdProperties, weapon))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("cbt_spam", "no_attack_wrong_weapon"), player);
        return fail(kRefused, 0);
    }

    // if we are out of range, skip this attack: the client tells the player
    // (cmd_err target_range_prose) from the queue's status. Some specials of ranged weapons don't reach as far as the weapon
    // (command_table.maxrangetotarget): those of the flamethrower "can only be used 16m or closer" (a commando's guide, 2004).
    // A thrown lightsaber flies further than it can strike.
    const float reach = isRanged(weapon) || isThrownSaber(cmdProperties, weapon) ? cmdProperties->mMaxRangeToTarget : 0;
    const float away = betweenBodies(attacker, defender);
    if ((!mRules.inRange(buildWeapon(weapon), away) && !isThrownSaber(cmdProperties, weapon)) || (reach > 0 && away > reach))
    {
        return fail(4, 0);
    }

    // Not for a corpse and the like: those end the attack below.
    if (_canFight(attacker, defender))
    {
        if (_tooClose(attacker, defender, cmdProperties, weapon))
        {
            _tellWhy(attacker, cmdProperties, "prone_ranged_too_close", kToldTooClose);
            return fail(kRefused, 0);
        }
        // Behind a hill or a wall: the swing is skipped as well, and the fight
        // goes on as soon as the target is in view.
        if (!_seesTarget(attacker, defender, cmdProperties))
        {
            return fail(kRefused, 0);
        }
    }

    if(!_verifyCombatState(attacker,defender->getId()))
    {
        return fail(3, 0);
    }

    // Execute the attack
    // An unpaid special does nothing: no other targets, no posture.
    if (_executeAttack(attacker,defender,cmdProperties,weapon,delayMs) != kNotPaid)
    {
        _attackArea(attacker, defender, cmdProperties, weapon);
        _endAim(attacker, weapon);
        _setAttackerEndPosture(attacker, cmdProperties);
    }

    return(true);
}

//======================================================================================================================

namespace {

std::string lowerCase(std::string text)
{
    std::transform(text.begin(), text.end(), text.begin(), ::tolower);
    return text;
}

// The posture a special leaves the attacker in (command_table.attacker_end_posture),
// -1 if it stays as it is.
int32 attackerEndPosture(ObjectControllerCmdProperties* cmdProperties)
{
    std::string posture = lowerCase(cmdProperties->mAttackerEndPosture.getAnsi());
    if (posture == "prone") return CreaturePosture_Prone;
    if (posture == "kneeling") return CreaturePosture_Crouched;
    if (posture == "standing") return CreaturePosture_Upright;
    return -1;
}

// A weapon's damage type ("Energy", "Heat", "Electricity"...) as the armour
// effectiveness key buildSide uses ("energy", "elemental_heat"...).
std::string damageTypeName(const std::string& type)
{
    std::string name = lowerCase(type);
    if (name == "heat" || name == "cold" || name == "acid" || name == "electrical")
    {
        return "elemental_" + name;
    }
    if (name == "electricity")
    {
        return "elemental_electrical";
    }
    if (name == "lightsaber")
    {
        return "restraint";			// what the client calls its protection
    }
    return name;
}

float numberAttribute(Object* object, const char* key, float fallback)
{
    if (!object->hasAttribute(key))
    {
        return fallback;
    }
    std::string value = object->getAttribute<std::string>(key);
    if (value.empty())
    {
        return fallback;
    }
    return static_cast<float>(atof(value.c_str()));
}

float internalNumberAttribute(Object* object, const char* key, float fallback)
{
    if (!object->hasInternalAttribute(key))
    {
        return fallback;
    }
    std::string value = object->getInternalAttribute<std::string>(key);
    if (value.empty())
    {
        return fallback;
    }
    return static_cast<float>(atof(value.c_str()));
}

const char* weaponGroupName(uint32 group)
{
    switch (group)
    {
    case WeaponGroup_Unarmed:		return "unarmed";
    case WeaponGroup_1h:			return "onehandmelee";
    case WeaponGroup_2h:			return "twohandmelee";
    case WeaponGroup_Polearm:		return "polearm";
    case WeaponGroup_Rifle:			return "rifle";
    case WeaponGroup_Pistol:		return "pistol";
    case WeaponGroup_Carbine:		return "carbine";
    case WeaponGroup_Flamethrower:	return "flamethrower";
    case WeaponGroup_Saber:			return "saber";
    case WeaponGroup_Launcher:		return "launcher";
    case WeaponGroup_Thrown:		return "thrown";
    default:						return "unarmed";
    }
}

// The name a heavy weapon's or a lightsaber's own skill mods begin with
// (skillmods), from its model; empty for the others, whose group has the skill.
const char* weaponSkillName(const std::string& model)
{
    static const struct { const char* part; const char* skill; } kSkills[] = {
        { "heavy_acid_beam", "heavy_acid_beam" }, { "heavy_lightning_beam", "heavy_lightning_beam" },
        { "heavy_particle_beam", "heavy_particle_beam" }, { "heavy_rocket_launcher", "heavy_rocket_launcher" },
        { "rifle_acid_beam", "heavy_rifle_acid" }, { "rifle_lightning", "heavy_rifle_lightning" },
        { "rifle_flame_thrower", "heavy_flame_thrower" },
    };
    for (const auto& entry : kSkills)
    {
        if (model.find(entry.part) != std::string::npos)
        {
            return entry.skill;
        }
    }
    if (model.find("lightsaber") != std::string::npos)
    {
        return model.find("/2h_sword/") != std::string::npos ? "twohandlightsaber"
             : model.find("/polearm/") != std::string::npos ? "polearmlightsaber" : "onehandlightsaber";
    }
    return "";
}

std::string weaponSkill(Weapon* weapon)
{
    return weaponSkillName(weapon->getModelString().getAnsi());
}

// The level of melee or ranged damage mitigation the creature has learned
// ("melee_damage_mitigation_1" to 3), 0 for none.
bool isThrownSaber(const ObjectControllerCmdProperties* command, Weapon* weapon)
{
    return command->mMaxRangeToTarget > 0 && weapon->getGroup() == WeaponGroup_Saber;
}

// "saber1hHit1" with a one-handed one, "saber2h..." and "saberPolearm..." with theirs.
bool saberMoveFits(ObjectControllerCmdProperties* command, Weapon* weapon)
{
    const std::string move = lowerCase(command->mCommandStr.getAnsi());
    const std::string skill = weaponSkill(weapon);
    return (move.rfind("saber1h", 0) != 0 || skill == "onehandlightsaber") && (move.rfind("saber2h", 0) != 0 || skill == "twohandlightsaber")
        && (move.rfind("saberpolearm", 0) != 0 || skill == "polearmlightsaber");
}

int mitigationLevel(CreatureObject* creature, const char* kind)
{
    for (int level = 3; level > 0; --level)
    {
        const std::string name = std::string(kind) + "_damage_mitigation_" + std::to_string(level);
        if (creature->verifyAbility(BString(name.c_str()).getCrc()))
        {
            return level;
        }
    }
    return 0;
}

// What the armour of a creature or an item protects from (the client's three
// categories): a special protection takes the place of the effectiveness for its
// damage type, and what it is vulnerable to goes through ("The Complete Guide to
// Armor and Armorcrafting", JaatoWaals, 6 April 2004).
CombatArmor armorOf(Object* object)
{
    static const char* const kDamageTypes[] = {
        "kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold",
        "elemental_acid", "elemental_electrical", "restraint"
    };
    CombatArmor armor;
    if (object->hasAttribute("armor_rating"))
    {
        armor.rating = common::ArmorLevel(object->getAttribute<std::string>("armor_rating"));
    }
    for (const char* type : kDamageTypes)
    {
        const std::string kind = std::string(".armor_eff_") + type;
        if (object->hasAttribute(("cat_armor_vulnerability" + kind).c_str()))
        {
            continue;
        }
        float effectiveness = numberAttribute(object, ("cat_armor_special_protection" + kind).c_str(), 0);
        if (effectiveness <= 0)
        {
            effectiveness = numberAttribute(object, ("cat_armor_effectiveness" + kind).c_str(), 0);
        }
        if (effectiveness > 0)
        {
            armor.effectiveness[type] = effectiveness;
        }
    }
    return armor;
}

// The armour a player wears, by the part of the body it covers.
std::map<std::string, Item*> wornArmor(PlayerObject* player)
{
    return common::ArmorByPart<Item>([player](uint64 slot) -> Item* {
        Item* item = dynamic_cast<Item*>(player->getEquipManager()->getEquippedObject(static_cast<CreatureEquipSlot>(slot)));
        const bool armor = item && item->hasAttribute("armor_rating") && common::ArmorLevel(item->getAttribute<std::string>("armor_rating")) > 0;
        return armor ? item : NULL;
    });
}

const char* postureName(uint64 posture)
{
    switch (posture)
    {
    case CreaturePosture_Upright:	return "standing";
    case CreaturePosture_Crouched:	return "kneeling";
    case CreaturePosture_Prone:		return "prone";
    case CreaturePosture_KnockedDown:	return "knocked_down";
    default:						return "other";
    }
}

} // namespace

float CombatManager::betweenBodies(const CreatureObject* one, const CreatureObject* other)
{
    // In the world: one of them may be in a building, whose rooms have
    // coordinates of their own.
    return std::max(glm::distance(one->getWorldPosition(), other->getWorldPosition()) - one->getBodyReach() - other->getBodyReach(), 0.0f);
}

// Heavy weapons are told by their model: half of them are in the group of the
// rifles. "Heavy Weapons" is what the Bounty Hunter's light lightning cannon
// earns as well (his skills cost it). Weapons without a type of their own, the
// grenades above all, earn combat experience only.
uint32 CombatManager::experienceType(Weapon* weapon)
{
    const std::string skill = weaponSkill(weapon);
    // The launcher pistol "initially gave pistol experience, instead of hw weapon experience ... This was fixed about a month or so after
    // launch" (History of the Commando profession, 2004).
    if (skill.compare(0, 6, "heavy_") == 0 || weapon->getItemType() == ItemType_Launcher_Pistol)
    {
        return XpType_combat_rangedspecialize_heavy;
    }
    if (skill == "twohandlightsaber")
    {
        return XpType_combat_meleespecialize_twohandlightsaber;
    }
    if (skill == "polearmlightsaber")
    {
        return XpType_combat_meleespecialize_polearmlightsaber;
    }
    switch (weapon->getGroup())
    {
    case WeaponGroup_Unarmed:		return XpType_combat_meleespecialize_unarmed;
    case WeaponGroup_1h:			return XpType_combat_meleespecialize_onehand;
    case WeaponGroup_2h:			return XpType_combat_meleespecialize_twohand;
    case WeaponGroup_Polearm:		return XpType_combat_meleespecialize_polearm;
    case WeaponGroup_Rifle:			return XpType_combat_rangedspecialize_rifle;
    case WeaponGroup_Pistol:		return XpType_combat_rangedspecialize_pistol;
    case WeaponGroup_Carbine:		return XpType_combat_rangedspecialize_carbine;
    case WeaponGroup_Flamethrower:
    case WeaponGroup_Launcher:		return XpType_combat_rangedspecialize_heavy;
    case WeaponGroup_Saber:			return XpType_combat_meleespecialize_onehandlightsaber;
    default:						return XpType_combat_general;
    }
}

CombatSide CombatManager::buildSide(CreatureObject* creature)
{
    CombatSide side;

    if (dynamic_cast<PlayerObject*>(creature))
    {
        side.kind = "player";
        side.meleeMitigation = mitigationLevel(creature, "melee");
        side.rangedMitigation = mitigationLevel(creature, "ranged");
        // Clients tell their speed several times a second while they move, but
        // not always that they stopped. Reconstructed.
        const uint64 kSpeedIsOld = 3000;
        if (Anh_Utils::Clock::getSingleton()->getLocalTime() - creature->getSpeedTime() < kSpeedIsOld)
        {
            side.speed = creature->getCurrentSpeed();
        }
    }
    else if (creature->getCreoGroup() == CreoGroup_AttackableObject)
    {
        side.kind = "object";
    }
    else
    {
        side.kind = "creature";
        side.humanoid = creature->hasInternalAttribute("creature_humanoid")
            && creature->getInternalAttribute<std::string>("creature_humanoid") != "0";
    }
    side.posture = postureName(creature->states.getPosture());
    side.level = creature->getCL();
    uint64 heldId = 0;
    if (Weapon* weapon = dynamic_cast<Weapon*>(creature->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left)))
    {
        heldId = weapon->getId();
        side.weapon = weaponGroupName(weapon->getGroup());
        side.weaponSkill = weaponSkill(weapon);
    }
    Ham* ham = creature->getHam();
    side.strength = static_cast<float>(ham->getPropertyValue(HamBar_Strength, HamProperty_CurrentHitpoints));
    side.quickness = static_cast<float>(ham->getPropertyValue(HamBar_Quickness, HamProperty_CurrentHitpoints));
    side.focus = static_cast<float>(ham->getPropertyValue(HamBar_Focus, HamProperty_CurrentHitpoints));
    struct { CreatureState state; const char* name; } kStates[] = {
        { CreatureState_Intimidated, "intimidated" }, { CreatureState_Stunned, "stunned" },
        { CreatureState_Blinded, "blinded" }, { CreatureState_Dizzy, "dizzy" },
        { CreatureState_Berserk, "berserk" }, { CreatureState_Aiming, "aiming" },
        { CreatureState_Cover, "cover" }, { CreatureState_Tumbling, "tumbling" },
    };
    for (size_t i = 0; i < sizeof(kStates) / sizeof(kStates[0]); ++i)
    {
        if (creature->states.checkState(kStates[i].state))
        {
            side.states.push_back(kStates[i].name);
        }
    }
    for (size_t i = 0; i < mBuffs.size(); ++i)
    {
        // Aimed with another weapon doesn't count: a fast one would aim for a slow one.
        if (mBuffs[i].creatureId == creature->getId() && (!mBuffs[i].weaponId || mBuffs[i].weaponId == heldId))
        {
            side.buffs[mBuffs[i].name] = mBuffs[i].strength;
        }
    }
    // Food: skill mods have it in them, but it goes beyond what a skill can reach.
    for (const auto& bonus : creature->getSkillBonuses())
    {
        side.buffs[gSkillManager->getSkillModById(bonus.first).getAnsi()] = static_cast<float>(bonus.second);
    }
    for (const char* food : { "dodge_attack_eff", "mitigate_damage_eff", "bleed_resist_eff", "fire_resist_eff",
                              "force_armor", "force_run_loss", "combat_haste", "resistance_states" })
    {
        if (const int32 amount = creature->getBuffAmount(food))
        {
            side.buffs[food] = static_cast<float>(amount);
        }
    }

    SkillModsList* mods = creature->getSkillMods();
    for (SkillModsList::iterator it = mods->begin(); it != mods->end(); ++it)
    {
        side.skillMods[gSkillManager->getSkillModById(it->first).getAnsi()] = it->second;
    }
    // What the leader of his group adds, wherever that one is, and a squad leader's orders.
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        side.skillMods["melee_defense"] += gGroupManager->getLeaderDefense(player, false);
        side.skillMods["ranged_defense"] += gGroupManager->getLeaderDefense(player, true);
    }
    if (const int accuracy = static_cast<int>(_buff(creature->getId(), kSteadied) + _buff(creature->getId(), "rallied")))
    {
        side.skillMods["melee_accuracy"] += accuracy;
        side.skillMods["ranged_accuracy"] += accuracy;
    }
    if (const int defense = static_cast<int>(_buff(creature->getId(), kRallyDefense)))
    {
        side.skillMods["melee_defense"] += defense;
        side.skillMods["ranged_defense"] += defense;
    }
    if (const int states = static_cast<int>(_buff(creature->getId(), kRallyStates)))
    {
        for (const char* mod : { "dizzy_defense", "stun_defense", "blind_defense", "intimidate_defense", "knockdown_defense", "posture_change_down_defense" })
        {
            side.skillMods[mod] += states;
        }
    }
    // Traps that took hold: a buff for each kind of defence, "trap_melee_def_1:melee_defense".
    for (const TimedBuff& buff : mBuffs)
    {
        const size_t mod = buff.name.find(':');
        if (buff.creatureId == creature->getId() && mod != std::string::npos)
        {
            side.skillMods[buff.name.substr(mod + 1)] -= static_cast<int>(buff.strength);
        }
    }

    // A creature's base chance to hit, from the guides' creature tables
    // (migration 011); it replaces the rules' base to-hit.
    if (side.kind == "creature" && creature->hasAttribute("creature_tohit"))
    {
        side.toHit = static_cast<float>(atof(creature->getAttribute<std::string>("creature_tohit").c_str()));
        // The guides' figures alone make for creatures that hardly ever hit: Creatures_Hit_More points on
        // top, our own choice. Not for pets and droids, whose figure is their maker's.
        if (!dynamic_cast<CompanionObject*>(creature))
        {
            side.toHit += gWorldConfig->getConfiguration<int32>("Creatures_Hit_More", (int32)20);
        }
    }

    // Creatures carry their armour as attributes, players wear theirs.
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        for (const auto& piece : wornArmor(player))
        {
            side.armorPieces[piece.first] = armorOf(piece.second);
        }
    }
    else
    {
        const CombatArmor own = armorOf(creature);
        side.armorRating = own.rating;
        side.armor = own.effectiveness;
    }

    return side;
}

CombatWeapon CombatManager::buildWeapon(Weapon* weapon)
{
    CombatWeapon w;
    w.group = weaponGroupName(weapon->getGroup());
    w.skill = weaponSkill(weapon);
    w.minDamage = numberAttribute(weapon, "cat_wpn_damage.wpn_damage_min", 0);
    w.maxDamage = numberAttribute(weapon, "cat_wpn_damage.wpn_damage_max", 0);
    if (weapon->hasAttribute("cat_wpn_damage.wpn_damage_type"))
    {
        w.damageType = damageTypeName(weapon->getAttribute<std::string>("cat_wpn_damage.wpn_damage_type"));
    }
    else
    {
        // An NPC's weapon is only a model (creature_weapon).
        std::map<std::string, std::string>::const_iterator type = mDamageTypes.find(weapon->getModelString().getAnsi());
        if (type != mDamageTypes.end())
        {
            w.damageType = damageTypeName(type->second);
        }
    }
    w.speed = numberAttribute(weapon, "wpn_attack_speed", 0);
    w.zeroMod = numberAttribute(weapon, "cat_wpn_rangemods.wpn_range_zero", 0);
    w.midMod = numberAttribute(weapon, "cat_wpn_rangemods.wpn_range_mid", 0);
    w.maxMod = numberAttribute(weapon, "cat_wpn_rangemods.wpn_range_max", 0);
    // Ranges in metres: internal attributes, migration 007.
    w.midRange = internalNumberAttribute(weapon, "combat_range_mid", 0);
    w.maxRange = internalNumberAttribute(weapon, "combat_range_max", 0);
    if (const ThrownKind* kind = thrownKind(weapon))
    {
        w.midRange = w.midRange > 0 ? w.midRange : kind->idealRange;
        w.maxRange = w.maxRange > 0 ? w.maxRange : kind->maxRange;
    }
    if (weapon->hasAttribute("wpn_armor_pierce_rating"))
    {
        w.armorPiercing = common::ArmorLevel(weapon->getAttribute<std::string>("wpn_armor_pierce_rating"));
    }
    // What a special costs is a multiple of these (p. 389).
    w.healthCost = numberAttribute(weapon, "cat_wpn_attack_cost.wpn_attack_cost_health", 0);
    w.actionCost = numberAttribute(weapon, "cat_wpn_attack_cost.wpn_attack_cost_action", 0);
    w.mindCost = numberAttribute(weapon, "cat_wpn_attack_cost.wpn_attack_cost_mind", 0);
    w.woundChance = numberAttribute(weapon, "cat_wpn_damage.wpn_wound_chance", 0);
    return w;
}

bool CombatManager::isCertified(PlayerObject* player, Weapon* weapon) const
{
    const auto skills = mCertificates.find(weapon->getItemType());
    if (skills == mCertificates.end())
    {
        return true;
    }
    return std::any_of(skills->second.begin(), skills->second.end(), [player] (uint32 id) {
        // A species' own skill counts whether or not the player has got it: those that
        // came through the tutorial haven't.
        const SpeciesList& species = gSkillManager->getSkillById(id)->mSpeciesRequired;
        return player->checkSkill(id) || std::find(species.begin(), species.end(), player->getRaceId()) != species.end();
    });
}

void CombatManager::sendWeaponRanges(PlayerObject* player)
{
    Weapon* weapon = dynamic_cast<Weapon*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
    if (!weapon)
    {
        return;
    }
    std::string layout;
    std::vector<double> values;
    if (!mRules.clientRanges(buildWeapon(weapon), layout, values))
    {
        return;
    }
    gMessageLib->sendWeaponRanges(player, weapon->getId(), layout, values);
}

namespace {
// The states with a time, their names in the rules and the client's texts for
// them: over the head (combat_effects go_*, no_*) and, for three of them, in the
// combat log (cbt_spam).
struct TimedState
{
    CreatureState	state;
    const char*		effect;
    const char*		text;
    bool			logged;
};
const TimedState kTimedStates[] = {
    { CreatureState_Stunned, "stun", "stunned", true },
    { CreatureState_Dizzy, "dizzy", "dizzy", true },
    { CreatureState_Blinded, "blind", "blind", true },
    { CreatureState_Intimidated, "intimidate", "intimidated", false },
    { CreatureState_Immobilized, "root", "rooted", false },
};

// What traps leave in a creature for a time that is no state: the buff and the client's texts
// over its head. "trap_" and TrapType::weakens for its defences.
const char* const kSnared = "snared";
const char* const kTrapBuff = "trap_";

void tell(CreatureObject* creature, const char* file, const char* text, bool logOnly = false)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand(file, text), player, logOnly);
    }
}

// Over the head: yellow for what comes, white for what goes or fails. The
// original's colours are not known: reconstructed.
void flyText(CreatureObject* creature, const std::string& text, bool comes)
{
    gMessageLib->sendFlyText(creature, "combat_effects", text, 255, 255, comes ? 0 : 255);
}

// The client's effect for a move or a state, once, for everybody who sees the creature: "attacker_berserk".
void showEffect(CreatureObject* creature, const std::string& what)
{
    gMessageLib->sendPlayClientEffectObjectMessage("clienteffect/combat_special_" + what + ".cef", "", creature);
}

// What happens to one creature, in everyone's combat log ("You feel dizzy!",
// "... looks dizzy!") and, for a player, on the screen.
void logForAll(CreatureObject* creature, const std::string& text)
{
    gMessageLib->sendCombatSpam(creature, NULL, 0, "cbt_spam", text.c_str());
    tell(creature, "cbt_spam", (text + "_single").c_str());
}

void showState(CreatureObject* creature, const TimedState& state, bool comes)
{
    const std::string text = std::string(comes ? "go_" : "no_") + state.text;
    flyText(creature, text, comes);
    if (state.logged)
    {
        logForAll(creature, text);
        // the client has effects for just these three; Intimidate's is its move's
        if (comes)
        {
            showEffect(creature, std::string("defender_") + state.effect);
        }
    }
}

// The self buffs that are a state of the creature too, and what is over its head
// when they end; Center of Being is none. The client has no text for Aiming.
struct StateBuff
{
    const char*		buff;
    CreatureState	state;
    const char*		over;
};
const StateBuff kStateBuffs[] = {
    { "berserk", CreatureState_Berserk, "no_berserk" },
    { "aiming", CreatureState_Aiming, NULL },
    { "tumbling", CreatureState_Tumbling, "no_tumbling" },
    { "rallied", CreatureState_Rallied, "no_rally" },
};

const StateBuff* stateBuff(const std::string& name)
{
    for (const StateBuff& entry : kStateBuffs)
    {
        if (name == entry.buff)
        {
            return &entry;
        }
    }
    return NULL;
}

bool isTrapBuff(const std::string& name)
{
    return name == kSnared || name.compare(0, strlen(kTrapBuff), kTrapBuff) == 0;
}

bool isRanged(Weapon* weapon)
{
    return (weapon->getGroup() & (WeaponGroup_Rifle | WeaponGroup_Pistol | WeaponGroup_Carbine | WeaponGroup_Flamethrower | WeaponGroup_Launcher | WeaponGroup_Thrown)) != 0;
}

uint8 barOf(const std::string& pool)
{
    return pool == "action" ? HamBar_Action : pool == "mind" ? HamBar_Mind : HamBar_Health;
}

// A CSR in god mode (/setGodMode) takes no harm.
bool isGodPlayer(CreatureObject* creature)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(creature);
    return player && player->isGod();
}
}

uint32 CombatManager::getDefaultAttackAnimation(Weapon* weapon, CreatureObject* defender, const CombatOutcome& outcome)
{
    if (weapon && isRanged(weapon))
    {
        return getDefaultAttackAnimation(weapon->getGroup());
    }

    // The swings of the client's combat/combat_manager.iff that every melee weapon
    // and every body have a move with a sound for: not attack_low_center, attack_mid_left
    // and attack_high_right_0. How the original chose isn't known: reconstructed.
    static const char* const kSwings[3][4] = {
        { "attack_high_center%s_0", "attack_high_left%s_0", "attack_high_left%s_1", "attack_high_right%s_1" },
        { "attack_mid_center%s_0", "attack_mid_center%s_1", "attack_mid_right%s_0", "attack_mid_right%s_1" },
        { "attack_low_left%s_0", "attack_low_left%s_1", "attack_low_right%s_0", "attack_low_right%s_1" },
    };

    // As high as it lands; one that doesn't, anywhere.
    int height = gRandom->getRand() % 3;
    if (!outcome.bodyHits.empty())
    {
        const std::string& part = outcome.bodyHits.front().part;
        height = part == "head" ? 0 : part == "legs" || part == "feet" ? 2 : 1;
    }
    // Bare hands only have sweeps down there, which take three seconds.
    if (height == 2 && (!weapon || weapon->getGroup() == WeaponGroup_Unarmed))
    {
        height = 1;
    }

    // A strong hit, for who takes it, shakes it more: a tenth of the pool. Reconstructed.
    const uint8 bar = barOf(outcome.pool);
    const bool strong = defender->getCreoGroup() != CreoGroup_AttackableObject
        && outcome.damage * 10 >= defender->getHam()->getPropertyValue(bar, HamProperty_MaxHitpoints);

    char name[40];
    snprintf(name, sizeof(name), kSwings[height][gRandom->getRand() % 4], strong ? "_medium" : "_light");
    return BString(name).getCrc();
}

bool CombatManager::wearsArmor(PlayerObject* player)
{
    return !wornArmor(player).empty();
}

CombatManager::Defense CombatManager::defenseOf(const CombatOutcome& outcome)
{
    if (!outcome.hit)
    {
        return Defense_Miss;
    }
    return outcome.defense == "block" ? Defense_Block
        : outcome.defense == "dodge" ? Defense_Evade
        : outcome.defense == "counterattack" ? Defense_Counterattack : Defense_Hit;
}

void CombatManager::tellOutcome(CreatureObject* attacker, CreatureObject* defender, const CombatOutcome& outcome, BString spam)
{
    // The log has the damage before the armour, then the wearer what it kept out;
    // over the head is what is left ("The Complete Guide to Armor and
    // Armorcrafting", JaatoWaals, 6 April 2004).
    int32 damage = beforeArmor(outcome);
    switch (defenseOf(outcome))
    {
    case Defense_Miss:
        gMessageLib->sendFlyText(defender, "combat_effects", "miss", 255, 255, 255);
        spam << "_miss";
        damage = 0;
        break;
    case Defense_Hit:
        spam << "_hit";
        break;
    case Defense_Block:
        gMessageLib->sendFlyText(defender, "combat_effects", "block", 0, 255, 0);
        spam << "_block";
        break;
    // "You use Body Shot on ... for N points of damage, but he evades it."
    case Defense_Evade:
        gMessageLib->sendFlyText(defender, "combat_effects", "dodge", 0, 255, 0);
        spam << "_evade";
        damage = outcome.averted;
        break;
    case Defense_Counterattack:
        gMessageLib->sendFlyText(defender, "combat_effects", "counterattack", 0, 255, 0);
        spam << "_counter";
        damage = outcome.averted;
        break;
    }
    gMessageLib->sendCombatSpam(attacker, defender, damage, "cbt_spam", spam);
    if (outcome.hit)
    {
        tellArmor(defender, outcome);
    }
}

int32 CombatManager::beforeArmor(const CombatOutcome& outcome)
{
    int32 damage = outcome.damage;
    for (const CombatBodyHit& hit : outcome.bodyHits)
    {
        damage += hit.absorbed;
    }
    return damage;
}

void CombatManager::tellArmor(CreatureObject* defender, const CombatOutcome& outcome)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(defender);
    if (!player)
    {
        return;
    }
    const std::map<std::string, Item*> worn = wornArmor(player);
    std::vector<std::pair<Item*, int32> > absorbed;
    for (const CombatBodyHit& hit : outcome.bodyHits)
    {
        const auto piece = worn.find(hit.part);
        if (piece == worn.end())
        {
            continue;
        }
        // A piece hit twice has one line.
        const auto told = std::find_if(absorbed.begin(), absorbed.end(),
            [&] (const std::pair<Item*, int32>& entry) { return entry.first == piece->second; });
        if (told != absorbed.end())
        {
            told->second += hit.absorbed;
        }
        else
        {
            absorbed.push_back(std::make_pair(piece->second, hit.absorbed));
        }
    }
    for (const auto& piece : absorbed)
    {
        if (piece.second > 0)
        {
            gMessageLib->sendOwnCombatSpam(player, piece.second, "cbt_spam", "armor_damaged", piece.first);
        }
    }
}

void CombatManager::applyDamage(CreatureObject* defender, const CombatOutcome& outcome, uint64 playerId, uint32 xpType)
{
    if (PlayerObject* jedi = dynamic_cast<PlayerObject*>(defender))
    {
        gForceManager->wasHit(jedi, outcome.damage);
    }
    // Synthsteak, Exo-Protein Wafers, Flameout: one attack less that they work against.
    if (defender->useBuffs("mitigate_damage_eff"))
    {
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(defender))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", "mitigate_damage", 0, 0, 0, outcome.mitigated), player, true);
        }
    }
    PlayerObject* feigning = _buff(defender->getId(), kFeigning) > 0 && outcome.damage > 0 ? dynamic_cast<PlayerObject*>(defender) : nullptr;
    if (outcome.bodyHits.empty())
    {
        applyDamage(defender, outcome.pool, outcome.damage, playerId, xpType);
        _feigns(feigning, outcome.damage);
        return;
    }
    MainPools pools = {};
    for (const CombatBodyHit& hit : outcome.bodyHits)
    {
        pools[0] += hit.health;
        pools[1] += hit.action;
        pools[2] += hit.mind;
    }
    _damagePools(defender, pools, playerId, xpType);
    _feigns(feigning, outcome.damage);
}

void CombatManager::_feigns(PlayerObject* player, int32 damage)
{
    if (player)
    {
        _dropBuff(player->getId(), kFeigning);
        gSmugglerManager->wasHit(player, damage);
    }
}

void CombatManager::applyDamage(CreatureObject* defender, const std::string& pool, int32 damage, uint64 playerId, uint32 xpType)
{
    MainPools pools = {};
    pools[pool == "action" ? 1 : pool == "mind" ? 2 : 0] = damage;
    _damagePools(defender, pools, playerId, xpType);
}

void CombatManager::_damagePools(CreatureObject* defender, MainPools damage, uint64 playerId, uint32 xpType)
{
    if (isGodPlayer(defender))
    {
        return;
    }
    if (playerId > common::DamageShares::kCompanions)
    {
        defender->setLastHitBy(playerId);
    }
    const int32 total = damage[0] + damage[1] + damage[2];
    const bool object = defender->getCreoGroup() == CreoGroup_AttackableObject;
    if (object)
    {
        damage = { { total, 0, 0 } };
    }
    if (NPCObject* npc = dynamic_cast<NPCObject*>(defender))
    {
        npc->creditDamage(playerId, xpType, damage);
    }
    else if (PlayerObject* player = dynamic_cast<PlayerObject*>(defender))
    {
        player->hurtBy(playerId, total);
    }
    if (object)
    {
        defender->getHam()->updateSingleHam(-total, true);
        return;
    }
    if (total > 0)
    {
        mTimedStates.End(defender->getId(), kDelayed);
    }
    defender->getHam()->damageMainPools(damage);
}

bool CombatManager::handleBrawlerMove(PlayerObject* attacker, uint64 targetId, ObjectControllerCmdProperties* cmdProperties)
{
    std::string name = lowerCase(cmdProperties->mCommandStr.getAnsi());
    std::string kind;
    float range = 0, radius = 0;
    if (!mRules.moveReach(name, kind, range, radius))
    {
        LOG(WARNING) << "Brawler move " << name << ": not in the combat rules (rules.MOVES)";
        return false;
    }
    if (attacker->isIncapacitated() || attacker->isDead())
    {
        return false;
    }

    // The targets: the one targeted, or every enemy around for Warcry.
    std::vector<CreatureObject*> targets;
    if (radius > 0)
    {
        ObjectSet around;
        gSpatialIndexManager->getObjectsInRange(attacker, &around, ObjType_Creature | ObjType_NPC | ObjType_Player, radius, true);
        for (ObjectSet::iterator it = around.begin(); it != around.end(); ++it)
        {
            CreatureObject* creature = dynamic_cast<CreatureObject*>(*it);
            if (creature && creature->getCreoGroup() != CreoGroup_AttackableObject && _canFight(attacker, creature)
                    && Sight::canSee(attacker, creature))
            {
                targets.push_back(creature);
            }
        }
        if (targets.empty())
        {
            tell(attacker, "combat_effects", "effect_not_hold");
            return false;
        }
    }
    else
    {
        CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));
        // Only someone the brawler may fight, as for an attack
        // (_verifyCombatState): a live, attackable creature or a duel opponent.
        PlayerObject* targetPlayer = dynamic_cast<PlayerObject*>(target);
        bool eligible = target && target != attacker && !target->isDead() && !target->isIncapacitated()
            && (targetPlayer ? playersMayFight(attacker, targetPlayer)
                             : target->attackableFor(attacker));
        if (!eligible)
        {
            // The Publish 14 client's error_message has no
            // target_type_prohibited: it showed the key itself.
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message",
                (target && target->isDead()) ? "target_already_dead" : "target_not_attackable"), attacker);
            return false;
        }
        if (kind == "taunt" && targetPlayer)
        {
            tell(attacker, "combat_effects", "taunt_no_player");
            return false;
        }
        if (glm::distance(attacker->getWorldPosition(), target->getWorldPosition()) > range)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), attacker);
            return false;
        }
        if (!_seesTarget(attacker, target, cmdProperties))
        {
            return false;
        }
        targets.push_back(target);
    }

    // The move's flat HAM cost (command_table).
    if (!_payFlatCosts(attacker, cmdProperties))
    {
        return false;
    }

    // The client has an effect for each move at who does it (once, however many are around), and for
    // Intimidate and Taunt at who it gets to.
    const std::string effect = kind == "delay" ? "warcry" : kind;
    const auto show = [&effect] (const char* side, CreatureObject* at) {
        showEffect(at, std::string(side) + "_" + effect);
    };
    show("attacker", attacker);

    for (size_t i = 0; i < targets.size(); ++i)
    {
        CreatureObject* defender = targets[i];
        // Using the move on someone starts the fight, as an attack does.
        if (!_verifyCombatState(attacker, defender->getId()))
        {
            continue;
        }
        if (cmdProperties->mAnimationCrc)
        {
            gMessageLib->sendCombatAction(attacker, defender, cmdProperties->mAnimationCrc);
        }

        if (isGodPlayer(defender) || _isImmune(defender, kind))
        {
            tell(attacker, "combat_effects", "immune_to_effect", true);
            continue;
        }

        CombatAttack attack;
        attack.attacker = buildSide(attacker);
        attack.defender = buildSide(defender);
        attack.distance = glm::distance(attacker->getWorldPosition(), defender->getWorldPosition());
        bool landed = false;
        float chance = 0, duration = 0;
        if (!mRules.move(name, attack, cmdProperties->mIntimidateChance, landed, chance, duration))
        {
            continue;
        }
        LOG(INFO) << "Brawler move " << name << " by " << attacker->getId() << " on " << defender->getId()
                  << ": " << chance << "% " << (landed ? "landed" : "failed");

        if (kind == "intimidate")
        {
            if (landed)
            {
                CombatOutcome outcome;
                outcome.effects.push_back(std::make_pair(std::string("intimidate"), duration));
                applyEffects(attacker, defender, outcome);
                show("defender", defender);
            }
            else
            {
                flyText(defender, "intimidated_miss", false);
                gMessageLib->sendCombatSpam(attacker, defender, 0, "cbt_spam", "intim_miss");
            }
        }
        else if (kind == "delay")
        {
            if (!landed)
            {
                flyText(defender, "warcry_miss", false);
                gMessageLib->sendCombatSpam(attacker, defender, 0, "cbt_spam", "warcry_miss");
                tell(attacker, "combat_effects", "combat_delay_resist", true);
            }
            // It ends when the target takes damage (the notes of 17 March 2004).
            else if (_delay(attacker, defender, static_cast<uint64>(duration * 1000.0f), kDelayed))
            {
                gMessageLib->sendCombatSpam(attacker, defender, 0, "cbt_spam", "warcry_hit");
                if (PlayerObject* player = dynamic_cast<PlayerObject*>(defender))
                {
                    gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", "delay_applied_self", 0, 0, 0, static_cast<int32>(duration)), player);
                }
            }
        }
        else if (kind == "taunt")
        {
            AttackableCreature* creature = dynamic_cast<AttackableCreature*>(defender);
            if (landed && creature)
            {
                creature->taunt(attacker->getId());
                show("defender", creature);
            }
            logForAll(attacker, landed ? "taunt_success" : "taunt_fail");
        }
    }
    return true;
}

bool CombatManager::handleTrap(PlayerObject* player, uint64 targetId, Scout* trap, ObjectControllerCmdProperties* cmdProperties)
{
    const ::common::TrapType* kind = trap ? gScoutManager->trapType(trap->getItemType()) : NULL;
    const int32 skill = player->getSkillModValue(SMod_trapping);
    const auto refuse = [player] (const char* text) {
        gMessageLib->SendSystemMessage(::common::OutOfBand("trap/trap", text), player);
        return false;
    };
    if (!kind || !CraftingSession::isCarried(player, trap) || player->getTrade()->isOffered(trap) || player->isIncapacitated()
        || player->isDead() || player->checkIfMounted())
    {
        return refuse("sys_cannot_throw");
    }
    if (skill < kind->trapping)
    {
        return refuse(skill > 0 ? "trap_no_skill_this" : "trap_no_skill");
    }
    AttackableCreature* target = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(targetId));
    if (!target || !ScoutManager::isAnimal(target) || target->getCreoGroup() == CreoGroup_AttackableObject)
    {
        return refuse("sys_creatures_only");
    }
    if (!mayTrap(player, target))
    {
        return refuse(target->isDead() ? "sys_cannot_throw" : "sys_no_pets");
    }
    if (betweenBodies(player, target) > gScoutManager->rules()["trap_range"])
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), player);
        return false;
    }
    if (!_seesTarget(player, target, cmdProperties) || !_payFlatCosts(player, cmdProperties))
    {
        return false;
    }

    gMessageLib->sendCreatureAnimation(player, BString("throw"));
    // the last one is gone after this; its kind stays
    trap->use(player);
    springTrap(player, NULL, target, *kind, skill);
    return true;
}

bool CombatManager::mayTrap(PlayerObject* player, AttackableCreature* target)
{
    return ScoutManager::isAnimal(target) && target->getCreoGroup() != CreoGroup_AttackableObject && _canFight(player, target);
}

// `thrower`: his droid, which the creature minds then, and which brings half of the experience ("The Scout still
// receives half of normal trapping exp", swganh wiki, Scout Trap Projectile Unit).
void CombatManager::springTrap(PlayerObject* player, CreatureObject* thrower, AttackableCreature* target, const ::common::TrapType& type, int32 skill)
{
    const ::common::TrapType* kind = &type;
    std::vector<AttackableCreature*> targets(1, target);
    if (kind->radius > 0)
    {
        ObjectSet around;
        gSpatialIndexManager->getObjectsInRange(target, &around, ObjType_Creature | ObjType_NPC, static_cast<float>(kind->radius), true);
        for (Object* object : around)
        {
            AttackableCreature* other = dynamic_cast<AttackableCreature*>(object);
            if (other && other != target && other->isSpawned() && mayTrap(player, other))
            {
                targets.push_back(other);
            }
        }
    }
    gMessageLib->sendPlayClientEffectObjectMessage(kind->effect, "", target);

    int32 experience = 0;
    bool worked = false, nothingNew = false;
    for (AttackableCreature* creature : targets)
    {
        const double chance = ::common::TrapChance(gScoutManager->rules(), skill, creature->getCL());
        const bool lands = gRandom->getRand() % 10000 < chance * 100;
        LOG(INFO) << "Trap " << kind->text << " by " << player->getId() << " on " << creature->getId() << " (level " << creature->getCL()
                  << "): " << chance << "% " << (lands ? "works" : "fails");
        // One it fails on doesn't mind it (notes, 13 November 2003).
        if (!lands || !(thrower ? NpcManager::Instance()->engage(creature, thrower->getId()) : _verifyCombatState(player, creature->getId())))
        {
            continue;
        }
        if (_trap(player, creature, *kind, chance))
        {
            worked = true;
            experience += ::common::CreatureExperience(gScoutManager->rules(), creature->getCL());
        }
        else
        {
            nothingNew = true;
        }
    }
    // The client has a text for some that hit in vain ("trap_webber_effect_no").
    const bool vain = !worked && nothingNew && !kind->radius && (!kind->state.empty() || kind->slows);
    gMessageLib->SendSystemMessage(::common::OutOfBand("trap/trap", worked ? kind->text : vain ? kind->text + "_no" : "sys_miss",
        0, target->getId(), 0), player);
    if (experience > 0)
    {
        gSkillManager->addExperience(XpType_trapping, thrower ? (experience + 1) / 2 : experience, player);
    }
}

bool CombatManager::_trap(PlayerObject* player, AttackableCreature* creature, const ::common::TrapType& trap, double chance)
{
    const uint64 id = creature->getId();
    bool something = false;
    CombatOutcome outcome;
    const std::vector<std::string> futile = futileEffects(creature);
    const auto affects = [&] (const std::string& effect, double seconds) {
        if (std::find(futile.begin(), futile.end(), effect) == futile.end())
        {
            outcome.effects.push_back(std::make_pair(effect, static_cast<float>(seconds)));
        }
    };
    std::istringstream states(trap.state);
    for (std::string state; std::getline(states, state, ','); )
    {
        affects(state, trap.seconds);
    }
    if (trap.slows >= 100)
    {
        affects("root", ::common::TrapHolds(gScoutManager->rules(), trap, chance, (gRandom->getRand() % 1001) / 1000.0));
    }
    else if (trap.slows > 0 && !_buff(id, kSnared))
    {
        _setBuff(id, kSnared, static_cast<float>(trap.slows), static_cast<float>(trap.seconds));
        flyText(creature, "go_snare", true);
        something = true;
    }
    if (!outcome.effects.empty())
    {
        applyEffects(player, creature, outcome);
        something = true;
    }

    const std::string weakens = kTrapBuff + trap.weakens;
    if (!trap.weakens.empty() && !_buff(id, weakens))
    {
        const float seconds = static_cast<float>(trap.seconds);
        _setBuff(id, weakens, 1, seconds);
        struct { const char* mod; int points; } const kMods[] = {
            { "melee_defense", trap.meleeDefense }, { "ranged_defense", trap.rangedDefense }, { "stun_defense", trap.stateDefense },
            { "dizzy_defense", trap.stateDefense }, { "blind_defense", trap.stateDefense }, { "intimidate_defense", trap.stateDefense },
        };
        for (const auto& entry : kMods)
        {
            if (entry.points)
            {
                _setBuff(id, weakens + ":" + entry.mod, static_cast<float>(entry.points), seconds);
            }
        }
        gMessageLib->sendFlyText(creature, "trap", trap.weakens + "_on", 255, 255, 0);
        something = true;
    }

    // Damage comes each time, but never kills.
    MainPools damage = {};
    const uint8 bars[] = { HamBar_Health, HamBar_Action, HamBar_Mind };
    for (size_t i = 0; i < damage.size(); ++i)
    {
        damage[i] = ::common::TrapDamage(trap.damage[i], creature->getHam()->getPropertyValue(bars[i], HamProperty_CurrentHitpoints));
    }
    if (damage[0] + damage[1] + damage[2] > 0)
    {
        _damagePools(creature, damage, player->getId(), XpType_combat_general);
    }
    return something;
}

float CombatManager::speedLeft(CreatureObject* creature) const
{
    return creature->states.checkState(CreatureState_Immobilized) ? 0 : std::max(1 - _buff(creature->getId(), kSnared) / 100, 0.0f);
}

bool CombatManager::handleRescue(PlayerObject* ranger, uint64 targetId, ObjectControllerCmdProperties* cmdProperties)
{
    std::string kind;
    float range = 0, radius = 0;
    if (!mRules.moveReach("rescue", kind, range, radius) || ranger->isIncapacitated() || ranger->isDead())
    {
        return false;
    }
    PlayerObject* friendly = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId));
    if (!friendly || friendly == ranger || friendly->isDead())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_not_player"), ranger);
        return false;
    }
    if (glm::distance(ranger->getWorldPosition(), friendly->getWorldPosition()) > range)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), ranger);
        return false;
    }
    // Never players: nobody is drawn into a fight between them (notes, 4 September 2003).
    std::vector<AttackableCreature*> enemies;
    for (uint64 id : *friendly->getDefenders())
    {
        AttackableCreature* enemy = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(id));
        if (enemy && enemy->getTargetId() == friendly->getId() && _canFight(ranger, enemy) && !_isImmune(enemy, "taunt")
            && !(friendly->autoAttackEnabled() && friendly->getCombatTargetId() == id))
        {
            enemies.push_back(enemy);
        }
    }
    if (enemies.empty())
    {
        gMessageLib->sendCombatSpam(ranger, friendly, 0, "cbt_spam", "rescue_fail");
        return false;
    }
    if (!_payFlatCosts(ranger, cmdProperties))
    {
        return false;
    }
    CombatAttack attack;
    attack.attacker = buildSide(ranger);
    bool landed = false;
    float chance = 0, duration = 0;
    mRules.move("rescue", attack, 0, landed, chance, duration);
    LOG(INFO) << "Rescue of " << friendly->getId() << " by " << ranger->getId() << " from " << enemies.size() << ": " << chance << "% "
              << (landed ? "landed" : "failed");
    if (cmdProperties->mAnimationCrc)
    {
        gMessageLib->sendCombatAction(ranger, friendly, cmdProperties->mAnimationCrc);
    }
    gMessageLib->sendCombatSpam(ranger, friendly, 0, "cbt_spam", landed ? "rescue_success" : "rescue_fail");
    for (AttackableCreature* enemy : enemies)
    {
        if (landed && _verifyCombatState(ranger, enemy->getId()))
        {
            enemy->taunt(ranger->getId());
        }
    }
    return landed;
}

void CombatManager::clearSelfBuffs(CreatureObject* creature)
{
    for (size_t i = 0; i < mBuffs.size(); )
    {
        if (mBuffs[i].creatureId == creature->getId())
        {
            mBuffs[i] = mBuffs.back();
            mBuffs.pop_back();
            continue;
        }
        ++i;
    }
}

void CombatManager::timeState(uint64 creatureId, uint64 state, uint64 durationMs)
{
    mTimedStates.Set(creatureId, state, Anh_Utils::Clock::getSingleton()->getLocalTime() + durationMs);
}

void CombatManager::endState(CreatureObject* creature, CreatureState state)
{
    mTimedStates.End(creature->getId(), state);
    if (!creature->states.checkState(state))
    {
        return;
    }
    gStateManager.removeActionState(creature, state);
    LOG(INFO) << "State " << state << " on " << creature->getId() << " taken away";
    for (const TimedState& timed : kTimedStates)
    {
        if (timed.state == state)
        {
            showState(creature, timed, false);
        }
    }
}

void CombatManager::endDelay(uint64 creatureId)
{
    mTimedStates.End(creatureId, kDelayed);
}

void CombatManager::statesCleared(uint64 creatureId)
{
    mTimedStates.Drop(creatureId);
    mBuffs.erase(std::remove_if(mBuffs.begin(), mBuffs.end(),
        [creatureId] (const TimedBuff& buff) { return buff.creatureId == creatureId && (stateBuff(buff.name) || isTrapBuff(buff.name) || isSilentBuff(buff.name)); }), mBuffs.end());
    mCoverSpots.erase(creatureId);
}

void CombatManager::flatCosts(CreatureObject* creature, const ObjectControllerCmdProperties* cmdProperties, int32& health, int32& action, int32& mind)
{
    health = cmdProperties->mHealthCost;
    action = cmdProperties->mActionCost;
    mind = cmdProperties->mMindCost;
    switch (cmdProperties->mCmdCrc)
    {
    case opOCintimidate1:
    case opOCintimidate2:
    case opOCwarcry1:
    case opOCwarcry2:
    case opOCtaunt:
    case opOCrescue:
    case opOCthrowtrap:
    case opOCberserk1:
    case opOCberserk2:
    case opOCcenterofbeing:
    case opOCaim:
    case opOCtakecover:
    case opOCtumbletokneeling:
    case opOCtumbletoprone:
    case opOCtumbletostanding:
        break;
    case opOCburstrun:
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
        {
            const int32 skill = player->getSkillModValue(SMod_burst_run) + gGroupManager->getLeaderBurstRun(player);
            health = common::BurstRunCost(health, skill);
            action = common::BurstRunCost(action, skill);
            mind = common::BurstRunCost(mind, skill);
        }
        return;
    default:
        return;
    }

    CombatAttack attack;
    attack.attacker = buildSide(creature);
    attack.healthCost = static_cast<float>(health);
    attack.actionCost = static_cast<float>(action);
    attack.mindCost = static_cast<float>(mind);
    int less[3] = {};
    if (mRules.costs(attack, less[0], less[1], less[2]))
    {
        health = less[0];
        action = less[1];
        mind = less[2];
    }
}

bool CombatManager::payOrder(CreatureObject* creature, int32 health, int32 action, int32 mind)
{
    CombatAttack attack;
    attack.attacker = buildSide(creature);
    attack.healthCost = static_cast<float>(health);
    attack.actionCost = static_cast<float>(action);
    attack.mindCost = static_cast<float>(mind);
    int less[3] = { health, action, mind };
    mRules.costs(attack, less[0], less[1], less[2]);
    return _pay(creature, less[0], less[1], less[2]);
}

bool CombatManager::_payFlatCosts(CreatureObject* creature, ObjectControllerCmdProperties* cmdProperties)
{
    int32 health = 0, action = 0, mind = 0;
    flatCosts(creature, cmdProperties, health, action, mind);
    return _pay(creature, health, action, mind);
}

bool CombatManager::_pay(CreatureObject* creature, int32 health, int32 action, int32 mind)
{
    Ham* ham = creature->getHam();
    if (!ham->checkMainPools(health, action, mind))
    {
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
        }
        return false;
    }
    if (health) ham->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, -health);
    if (action) ham->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -action);
    if (mind) ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -mind);
    return true;
}

CombatAttack CombatManager::_ownMove(PlayerObject* player)
{
    CombatAttack attack;
    attack.attacker = buildSide(player);
    Weapon* weapon = dynamic_cast<Weapon*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
    if (weapon)
    {
        attack.weapon = buildWeapon(weapon);
    }
    else
    {
        attack.weapon.group = "unarmed";
    }
    return attack;
}

bool CombatManager::handleSelfBuff(PlayerObject* player, ObjectControllerCmdProperties* cmdProperties)
{
    std::string name = lowerCase(cmdProperties->mCommandStr.getAnsi());
    if (player->isIncapacitated() || player->isDead())
    {
        return false;
    }

    const CombatAttack attack = _ownMove(player);
    std::string buff, reason;
    float strength = 0, duration = 0;
    if (!mRules.selfBuff(name, attack, buff, strength, duration, reason))
    {
        if (reason == "melee" || reason == "skill")
        {
            tell(player, "cbt_spam", "no_ability");
        }
        else
        {
            LOG(WARNING) << "Self buff " << name << ": not in the combat rules (rules.selfBuff)";
        }
        return false;
    }

    // Center of Being is for the weapon held ("You are already focusing on defense
    // with this weapon."): with another it does nothing and can be taken up anew.
    uint64 weaponId = 0;
    if (buff == "center_of_being")
    {
        const Object* weapon = player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left);
        weaponId = weapon ? weapon->getId() : 0;
    }

    // One at a time: it runs its course before it can be used again.
    for (size_t i = 0; i < mBuffs.size(); ++i)
    {
        if (mBuffs[i].creatureId == player->getId() && mBuffs[i].name == buff && mBuffs[i].weaponId == weaponId)
        {
            if (buff == "berserk")
            {
                tell(player, "cbt_spam", "berserk_fail_single");
            }
            else
            {
                tell(player, "combat_effects", "already_centered");
            }
            return false;
        }
    }

    if (!_payFlatCosts(player, cmdProperties))
    {
        return false;
    }

    _setBuff(player->getId(), buff, strength, duration, weaponId);
    if (buff == "berserk")
    {
        gStateManager.setCurrentActionState(player, CreatureState_Berserk);
        flyText(player, "go_berserk", true);
        logForAll(player, "berserk_success");
        showEffect(player, "attacker_berserk");
    }
    else
    {
        flyText(player, "center_start_fly", true);
        tell(player, "combat_effects", "center_start");
    }
    gScriptEngine->raiseEvent(ScriptEvent("special_used", player->getId()).set("special", std::string(cmdProperties->mCommandStr.getAnsi())));
    LOG(INFO) << "Self buff " << name << " on " << player->getId() << ": " << buff << " " << strength
              << " for " << duration << " s";
    return true;
}

void CombatManager::_setBuff(uint64 creatureId, const std::string& name, float strength, float seconds, uint64 weaponId)
{
    _dropBuff(creatureId, name);
    TimedBuff timed = { creatureId, name, strength,
        Anh_Utils::Clock::getSingleton()->getLocalTime() + static_cast<uint64>(seconds * 1000.0f), weaponId };
    mBuffs.push_back(timed);
}

void CombatManager::_dropBuff(uint64 creatureId, const std::string& name)
{
    mBuffs.erase(std::remove_if(mBuffs.begin(), mBuffs.end(),
        [&] (const TimedBuff& buff) { return buff.creatureId == creatureId && buff.name == name; }), mBuffs.end());
}

float CombatManager::_buff(uint64 creatureId, const std::string& name) const
{
    for (const TimedBuff& buff : mBuffs)
    {
        if (buff.creatureId == creatureId && buff.name == name)
        {
            return buff.strength;
        }
    }
    return 0;
}

void CombatManager::awaitHit(CreatureObject* creature, float seconds)
{
    _setBuff(creature->getId(), kFeigning, 1, seconds);
}

void CombatManager::takeMore(CreatureObject* creature, int32 damage)
{
    if (damage > 0)
    {
        _damagePools(creature, MainPools{ { damage / 3, damage / 3, damage - damage / 3 * 2 } }, 0, 0);
    }
}

void CombatManager::steady(CreatureObject* creature, float accuracy, float seconds)
{
    _setBuff(creature->getId(), kSteadied, accuracy, seconds);
    flyText(creature, "go_steady", true);
}

void CombatManager::rally(CreatureObject* creature, const ::common::PetSettings& numbers)
{
    const float seconds = static_cast<float>(numbers["rally_seconds"]);
    gStateManager.setCurrentActionState(creature, CreatureState_Rallied);
    _setBuff(creature->getId(), "rallied", static_cast<float>(numbers["rally_accuracy"]), seconds);
    _setBuff(creature->getId(), kRallyDefense, static_cast<float>(numbers["rally_defense"]), seconds);
    _setBuff(creature->getId(), kRallyStates, static_cast<float>(numbers["rally_states"]), seconds);
    flyText(creature, "go_rally", true);
    showEffect(creature, "defender_rally");
    LOG(INFO) << "Rallied: " << creature->getId() << " for " << seconds << " s";
}

bool CombatManager::handleAim(PlayerObject* player, uint64 targetId, ObjectControllerCmdProperties* cmdProperties, uint64* delayMs)
{
    if (player->isIncapacitated() || player->isDead() || player->checkIfMounted())
    {
        return false;
    }
    const CombatAttack attack = _ownMove(player);
    std::string buff, reason;
    float aims = 0, duration = 0, delay = 0;
    if (!mRules.selfBuff("aim", attack, buff, aims, duration, reason, &delay))
    {
        if (reason == "ranged")
        {
            tell(player, "cbt_spam", "no_attack_melee_single");
        }
        return false;
    }
    if (!_payFlatCosts(player, cmdProperties))
    {
        return false;
    }
    gStateManager.setCurrentActionState(player, CreatureState_Aiming);
    if (!player->states.checkState(CreatureState_Aiming))
    {
        return false;
    }
    Object* weapon = player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left);
    _setBuff(player->getId(), buff, aims, duration, weapon ? weapon->getId() : 0);
    showEffect(player, "attacker_aim");
    // It takes the time of an attack.
    *delayMs = static_cast<uint64>(delay * 1000.0f);

    // Everyone around reads who is aimed at, if it is somebody to shoot at.
    CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));
    if (_canFight(player, target)
        && mRules.inRange(attack.weapon, betweenBodies(player, target)))
    {
        gMessageLib->sendCombatSpam(player, target, 0, "cbt_spam", "aim");
    }
    LOG(INFO) << "Aim by " << player->getId() << ": " << aims << " times, " << delay << " s";
    return true;
}

bool CombatManager::handleTakeCover(PlayerObject* player, ObjectControllerCmdProperties* cmdProperties)
{
    if (player->isIncapacitated() || player->isDead() || player->checkIfMounted())
    {
        return false;
    }
    std::string buff, reason;
    float strength = 0, duration = 0;
    const bool covered = mRules.selfBuff("takecover", _ownMove(player), buff, strength, duration, reason);
    if ((!covered && reason != "failed") || !_payFlatCosts(player, cmdProperties))
    {
        return false;
    }
    LOG(INFO) << "Take cover by " << player->getId() << ": " << (covered ? "covered" : "failed");
    if (!covered)
    {
        logForAll(player, "cover_fail");
        return true;
    }

    // Cover is taken lying down ("Take Cover will automatically drop you to prone",
    // Mannon in "Sleek's Super Did you know?", July 2003).
    if (!player->states.checkPosture(CreaturePosture_Prone)
        && (dizzyFalls(player, 0) || !_takePosture(player, CreaturePosture_Prone)))
    {
        return true;
    }
    gStateManager.setCurrentActionState(player, CreatureState_Cover);
    if (!player->states.checkState(CreatureState_Cover))
    {
        return false;
    }
    mCoverSpots[player->getId()] = std::make_pair(player->getParentId(), player->mPosition);
    // Without the Sneak skill it can't move now.
    player->updateMovementProperties();
    gMessageLib->sendUpdateMovementProperties(player);
    flyText(player, "go_cover", true);
    logForAll(player, "cover_success");
    showEffect(player, "attacker_cover");
    return true;
}

bool CombatManager::handleTumble(PlayerObject* player, uint64 targetId, uint32 posture, ObjectControllerCmdProperties* cmdProperties)
{
    if (player->isIncapacitated() || player->isDead() || player->checkIfMounted() || !_payFlatCosts(player, cmdProperties))
    {
        return false;
    }
    if (dizzyFalls(player, 0))
    {
        return true;
    }

    // "This command will attack while rolling" (the client's descriptions; not the
    // one to standing): a plain shot. How strong it was isn't known: reconstructed.
    bool shot = false;
    ObjectControllerCmdProperties roll(*cmdProperties);
    roll.mAttackerEndPosture = posture == CreaturePosture_Prone ? "prone" : "kneeling";
    CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));
    Weapon* weapon = dynamic_cast<Weapon*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
    if (posture != CreaturePosture_Upright && weapon && isRanged(weapon) && _canFight(player, target)
        && mRules.inRange(buildWeapon(weapon), betweenBodies(player, target))
        && !_tooClose(player, target, &roll, weapon) && Sight::canSee(player, target)
        && _verifyCombatState(player, target->getId()))
    {
        roll.mAnimationCrc = BString("fire_acrobatic").getCrc();
        roll.mCbtSpam = getDefaultSpam(weapon->getGroup());
        shot = _executeAttack(player, target, &roll, weapon, NULL) != kNotPaid;
        _endAim(player, weapon);
    }
    if (!shot)
    {
        gMessageLib->sendCombatAction(player, NULL, cmdProperties->mAnimationCrc, 0, 0, 0, static_cast<int32>(posture));
    }
    if (!_takePosture(player, posture))
    {
        return true;
    }
    gMessageLib->sendCombatSpam(player, NULL, 0, "cbt_spam",
        posture == CreaturePosture_Upright ? "tum_standing" : posture == CreaturePosture_Prone ? "tum_prone" : "tum_kneel");

    // Harder to hit for a moment.
    std::string buff, reason;
    float strength = 0, duration = 0;
    if (mRules.selfBuff("tumble", _ownMove(player), buff, strength, duration, reason))
    {
        gStateManager.setCurrentActionState(player, CreatureState_Tumbling);
        if (player->states.checkState(CreatureState_Tumbling))
        {
            _setBuff(player->getId(), buff, strength, duration);
            flyText(player, "go_tumbling", true);
        }
    }
    LOG(INFO) << "Tumble by " << player->getId() << " to posture " << posture << (shot ? ", with a shot" : "");
    return true;
}

void CombatManager::playerMoved(PlayerObject* player)
{
    gForceManager->disturb(player);
    gSmugglerManager->moved(player);
    if (!player->states.checkState(CreatureState_Cover) || player->verifyAbility(BString("sneak").getCrc()))
    {
        return;
    }
    // The client holds the player, as for other postures that can't move; it may
    // slide a little until it knows. Reconstructed: 3 m.
    const float kSlide = 3.0f;
    const std::pair<uint64, glm::vec3> here(player->getParentId(), player->mPosition);
    const auto spot = mCoverSpots.insert(std::make_pair(player->getId(), here)).first->second;
    const glm::vec3 moved = here.second - spot.second;
    if (here.first == spot.first && moved.x * moved.x + moved.z * moved.z <= kSlide * kSlide)
    {
        return;
    }
    _leaveCover(player);
    logForAll(player, "sneak_fail");
}

void CombatManager::postureChanged(CreatureObject* creature, uint64 before)
{
    const uint64 ended = before & ~creature->states.getAction();
    if (ended & CreatureState_Cover)
    {
        mCoverSpots.erase(creature->getId());
        flyText(creature, "no_cover", false);
    }
    if (ended & CreatureState_Tumbling)
    {
        _dropBuff(creature->getId(), "tumbling");
        flyText(creature, "no_tumbling", false);
    }
}

void CombatManager::_leaveCover(CreatureObject* creature)
{
    gStateManager.removeActionState(creature, CreatureState_Cover);
    mCoverSpots.erase(creature->getId());
    flyText(creature, "no_cover", false);
    // It can move again.
    creature->updateMovementProperties();
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        gMessageLib->sendUpdateMovementProperties(player);
    }
}

void CombatManager::_endAim(CreatureObject* attacker, Weapon* weapon)
{
    // "Steady Aim lasts just one combat round" (swganh wiki), with any weapon
    _dropBuff(attacker->getId(), kSteadied);
    if (attacker->states.checkState(CreatureState_Aiming) && isRanged(weapon))
    {
        _dropBuff(attacker->getId(), "aiming");
        gStateManager.removeActionState(attacker, CreatureState_Aiming);
    }
}

void CombatManager::applyWounds(CreatureObject* attacker, CreatureObject* defender, const CombatOutcome& outcome, uint32 xpType)
{
    if (defender->getCreoGroup() == CreoGroup_AttackableObject || defender->isIncapacitated() || defender->isDead()
            || isGodPlayer(defender))
    {
        return;
    }
    for (const auto& wound : outcome.wounds)
    {
        defender->getHam()->updatePropertyValue(barOf(wound.first), HamProperty_Wounds, wound.second, false, true);
        addFatigue(defender, outcome.fatigue);
        LOG(INFO) << "Combat wound " << wound.second << " " << wound.first << " on " << defender->getId();
    }
    // One text for a hit, whichever of its wounds has something to tell first.
    const char* text = nullptr;
    for (const CombatLasting& each : outcome.lasting)
    {
        common::Lasting lasting;
        lasting.kind = each.fire ? common::LastingKind::Fire : common::LastingKind::Bleeding;
        lasting.bar = barOf(each.pool);
        lasting.damage = each.damage;
        lasting.interval = static_cast<uint64>(each.interval * 1000.0f);
        lasting.ticks = each.ticks;
        lasting.wound = each.wound;
        lasting.fatigue = each.fatigue;
        lasting.woundsGrow = each.woundsGrow;
        const char* started = gLastingManager->start(attacker, defender, lasting, xpType);
        text = text ? text : started;
    }
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(defender); player && text)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("dot_message", text), player);
    }
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(attacker); player && outcome.lastingResisted)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("dot_message", "dot_resisted", 0, defender->getId(), 0), player);
    }
}

// Battle fatigue only matters to players (it hampers wound healing). The rules
// give fractions; they add up until whole.
void CombatManager::addFatigue(CreatureObject* creature, float fatigue)
{
    if (fatigue <= 0 || creature->getType() != ObjType_Player)
    {
        return;
    }
    float& carry = mFatigueCarry[creature->getId()];
    carry += fatigue;
    const int32 whole = static_cast<int32>(carry);
    carry -= static_cast<float>(whole);
    if (whole > 0)
    {
        creature->getHam()->updateBattleFatigue(whole, true);
        gMessageLib->sendCombatSpam(creature, creature, whole, "cbt_spam", "shock_wound");
    }
}

bool CombatManager::roar(PlayerObject* player, float chance)
{
    static ObjectControllerCmdProperties properties;
    properties.mCommandStr = "wookieeroar";
    properties.mIntimidateChance = chance;
    properties.mHealthCost = properties.mActionCost = properties.mMindCost = 0;
    properties.mAnimationCrc = 0;
    return handleBrawlerMove(player, 0, &properties);
}

//======================================================================================================================

CombatAttack CombatManager::_buildAttack(CreatureObject* attacker, CreatureObject* defender, ObjectControllerCmdProperties* cmdProperties, Weapon* weapon)
{
	CombatAttack attack;
	attack.attacker = buildSide(attacker);
	attack.defender = buildSide(defender);
	attack.weapon = buildWeapon(weapon);
	if (PlayerObject* player = dynamic_cast<PlayerObject*>(attacker))
	{
		// "Militia members in a 'Stronghold' get a 50 point bonus to all defense rolls against other players" (client, city.stf)
		PlayerObject* militia = dynamic_cast<PlayerObject*>(defender);
		if (const int defense = militia && militia != player ? gPlayerCities->militiaDefense(militia) : 0)
		{
			attack.defender.skillMods["melee_defense"] += defense;
			attack.defender.skillMods["ranged_defense"] += defense;
		}
		attack.weapon.certified = isCertified(player, weapon);
	}
	attack.distance = betweenBodies(attacker, defender);
	if (cmdProperties->mDamageMultiplier)
	{
		attack.damageMultiplier = cmdProperties->mDamageMultiplier;
	}
	if (cmdProperties->mDelayMultiplier)
	{
		attack.delayMultiplier = cmdProperties->mDelayMultiplier;
	}
	if (cmdProperties->mHealthHitChance)
	{
		attack.pools.push_back("health");
	}
	if (cmdProperties->mActionHitChance)
	{
		attack.pools.push_back("action");
	}
	if (cmdProperties->mMindHitChance)
	{
		attack.pools.push_back("mind");
	}
	attack.parts = cmdProperties->mHitParts;
	attack.bleedPercent = cmdProperties->mBleedPercent;
	attack.bleedDuration = cmdProperties->mBleedDuration;
	attack.bleedParts = cmdProperties->mBleedParts;
	attack.firePercent = cmdProperties->mFirePercent;
	attack.fireDuration = cmdProperties->mFireDuration;

	// A special (anything but the default attack, 0xa8fef90a): its to-hit
	// modifier, costs and effects (command_table, migration 010).
	// A volley is a default attack as well.
	attack.special = cmdProperties->mCmdCrc != opOCattack && cmdProperties->mCmdCrc != opOCvolleyfireattack;
	attack.accuracyBonus = static_cast<float>(cmdProperties->mAccuracyBonus);
	attack.healthCostMultiplier = cmdProperties->mHealthCostMultiplier;
	attack.actionCostMultiplier = cmdProperties->mActionCostMultiplier;
	attack.mindCostMultiplier = cmdProperties->mMindCostMultiplier;
	struct { const char* name; float chance; float duration; } effects[] = {
		{ "knockdown", cmdProperties->mKnockdownChance, 0 },
		{ "posture_down", cmdProperties->mPostureDownChance, 0 },
		{ "posture_up", cmdProperties->mPostureUpChance, 0 },
		{ "stun", cmdProperties->mStunChance, cmdProperties->mStunDuration },
		{ "dizzy", cmdProperties->mDizzyChance, cmdProperties->mDizzyDuration },
		{ "blind", cmdProperties->mBlindChance, cmdProperties->mBlindDuration },
		{ "intimidate", cmdProperties->mIntimidateChance, 0 },
		{ cmdProperties->mDelayInCover ? "strafe" : "delay", cmdProperties->mDelayChance, cmdProperties->mDelayDuration },
	};
	for (size_t i = 0; i < sizeof(effects) / sizeof(effects[0]); ++i)
	{
		if (effects[i].chance > 0)
		{
			attack.effects[effects[i].name] = CombatEffect(effects[i].chance, effects[i].duration);
		}
	}
	return attack;
}

void CombatManager::_tellWhy(CreatureObject* attacker, ObjectControllerCmdProperties* cmdProperties, const char* text, uint64 told)
{
	const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	PlayerObject* player = dynamic_cast<PlayerObject*>(attacker);
	if (player && (cmdProperties->mCmdCrc != opOCattack || mTimedStates.Ends(player->getId(), told) <= now))
	{
		gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", text), player);
		mTimedStates.Set(player->getId(), told, now + 10000);
	}
}

bool CombatManager::_seesTarget(CreatureObject* attacker, CreatureObject* target, ObjectControllerCmdProperties* cmdProperties)
{
	std::string why;
	if (Sight::canSee(attacker, target, &why))
	{
		// Out of view again later on, he hears of it at once.
		mTimedStates.End(attacker->getId(), kToldUnseen);
		return true;
	}
	if (cmdProperties->mCmdCrc != opOCattack || mTimedStates.Ends(attacker->getId(), kToldUnseen) <= Anh_Utils::Clock::getSingleton()->getLocalTime())
	{
		// For whoever reports a target in plain view that was refused.
		const glm::vec3 a = attacker->getWorldPosition(), b = target->getWorldPosition();
		LOG(INFO) << "Sight: " << attacker->getId() << " at " << a.x << ", " << a.y << ", " << a.z << " (" << attacker->getParentId()
		          << ") can't see " << target->getId() << " at " << b.x << ", " << b.y << ", " << b.z << " (" << target->getParentId() << "): " << why;
	}
	_tellWhy(attacker, cmdProperties, "cansee_fail", kToldUnseen);
	return false;
}

bool CombatManager::_tooClose(CreatureObject* attacker, CreatureObject* defender, ObjectControllerCmdProperties* cmdProperties, Weapon* weapon)
{
	// Not for attacks that get the attacker up from the ground (Roll Shot, Kip Up
	// Shot, Tumble to Kneeling). Reconstructed.
	const int32 endPosture = attackerEndPosture(cmdProperties);
	return attacker->states.checkPosture(CreaturePosture_Prone)
		&& endPosture != CreaturePosture_Crouched && endPosture != CreaturePosture_Upright
		&& mRules.tooClose(_buildAttack(attacker, defender, cmdProperties, weapon));
}

bool CombatManager::_payCosts(CreatureObject* attacker, const CombatAttack& attack)
{
	int health = 0, action = 0, mind = 0;
	if (!attack.special || !mRules.costs(attack, health, action, mind) || (health + action + mind) == 0)
	{
		return true;
	}
	Ham* ham = attacker->getHam();
	if (!ham || !ham->checkMainPools(health, action, mind))
	{
		return false;
	}
	if (health) ham->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, -health);
	if (action) ham->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -action);
	if (mind) ham->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, -mind);
	return true;
}

bool CombatManager::beginFight(CreatureObject* player, CreatureObject* target)
{
    return target && _verifyCombatState(player, target->getId());
}

bool CombatManager::_canFight(CreatureObject* attacker, CreatureObject* target)
{
    if (!target || target == attacker || target->isDead() || target->isIncapacitated())
    {
        return false;
    }
    PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);
    if (PlayerObject* targetPlayer = dynamic_cast<PlayerObject*>(target))
    {
        return playersMayFight(playerAttacker, targetPlayer);
    }
    return playerAttacker ? target->attackableFor(playerAttacker) : (target->getPvPStatus() & CreaturePvPStatus_Attackable) != 0;
}

void CombatManager::_attackArea(CreatureObject* attacker, CreatureObject* defender, ObjectControllerCmdProperties* cmdProperties, Weapon* weapon)
{
    std::string shape = lowerCase(cmdProperties->mAreaShape.getAnsi());
    if (shape != "area" && shape != "cone")
    {
        return;
    }
    float reach = cmdProperties->mAreaLength;
    if (reach <= 0 && !mRules.maxRange(buildWeapon(weapon), reach))
    {
        return;
    }

    // A cone ends where the weapon's range does (a flamethrower's is short).
    float farthest = reach;
    float weaponRange = 0;
    if (shape == "cone" && !isThrownSaber(cmdProperties, weapon) && weapon->getGroup() != WeaponGroup_Saber
            && mRules.maxRange(buildWeapon(weapon), weaponRange) && weaponRange < farthest)
    {
        farthest = weaponRange;
    }

    // A cone points from the attacker at the main target and widens to its
    // width at its far end, wherever that is. Reconstructed.
    const glm::vec3 from = attacker->getWorldPosition();
    glm::vec3 forward = defender->getWorldPosition() - from;
    forward.y = 0;
    if (glm::length(forward) > 0.001f)
    {
        forward = glm::normalize(forward);
    }

    ObjectSet around;
    gSpatialIndexManager->getObjectsInRange(attacker, &around, ObjType_Creature | ObjType_NPC | ObjType_Player, farthest, true);
    int hits = 0;
    for (ObjectSet::iterator it = around.begin(); it != around.end(); ++it)
    {
        CreatureObject* other = dynamic_cast<CreatureObject*>(*it);
        if (!other || other == defender || !_canFight(attacker, other))
        {
            continue;
        }
        glm::vec3 offset = other->getWorldPosition() - from;
        offset.y = 0;
        if (glm::length(offset) > farthest)
        {
            continue;
        }
        if (shape == "cone")
        {
            float along = glm::dot(offset, forward);
            float halfWidth = cmdProperties->mAreaWidth * 0.5f * along / farthest;
            if (along <= 0 || glm::length(offset - forward * along) > halfWidth)
            {
                continue;
            }
        }
        // Not those behind a wall: nobody starts a fight with them either.
        if (!Sight::canSee(attacker, other))
        {
            continue;
        }
        if (_verifyCombatState(attacker, other->getId()))
        {
            _executeAttack(attacker, other, cmdProperties, weapon, NULL, true);
            ++hits;
        }
    }
    LOG(INFO) << "Special " << cmdProperties->mCommandStr.getAnsi() << " (" << shape << ", " << farthest
              << " m) by " << attacker->getId() << " also hit " << hits;
}

void CombatManager::_setAttackerEndPosture(CreatureObject* attacker, ObjectControllerCmdProperties* cmdProperties)
{
    const int32 posture = attackerEndPosture(cmdProperties);
    if (posture < 0 || attacker->isDead() || attacker->isIncapacitated())
    {
        return;
    }
    if (!attacker->states.checkPosture(static_cast<uint32>(posture)) && dizzyFalls(attacker, 0))
    {
        return;
    }
    _takePosture(attacker, static_cast<uint32>(posture));
}

bool CombatManager::_takePosture(CreatureObject* creature, uint32 posture)
{
    gStateManager.setCurrentPostureState(creature, static_cast<CreaturePosture>(posture));
    if (!creature->states.checkPosture(posture))
    {
        return false;
    }
    gStateManager.setCurrentLocomotionState(creature, posture == CreaturePosture_Prone ? CreatureLocomotion_Prone
        : posture == CreaturePosture_Crouched ? CreatureLocomotion_Kneeling : CreatureLocomotion_Standing);
    return true;
}

uint8 CombatManager::_executeAttack(CreatureObject* attacker,CreatureObject* defender,ObjectControllerCmdProperties *cmdProperties,Weapon* weapon, uint64* delayMs, bool secondary, ShownAttack* shown)
{
	int32	multipliedDamage		= 0;
	BString	combatSpam				= "melee";

	// The combat rules (data/script/combat/rules.cs) decide the outcome.
	CombatAttack attack = _buildAttack(attacker, defender, cmdProperties, weapon);

	// A lightsaber's special moves cost the Force, so often what the weapon says ("Force cost x special move"), and don't come in armor.
	if (!secondary && attack.special && weapon->getGroup() == WeaponGroup_Saber)
	{
		PlayerObject* jedi = dynamic_cast<PlayerObject*>(attacker);
		if (jedi && !gForceManager->payMove(jedi, static_cast<int32>(numberAttribute(weapon, "forcecost", 0) * cmdProperties->mForceCostMultiplier + 0.5f)))
		{
			if (delayMs)
			{
				*delayMs = 1000;
			}
			return kNotPaid;
		}
	}

	// A special the attacker cannot pay for does not happen. Its other
	// targets (an area or cone) were paid for with the first.
	if (!secondary && !_payCosts(attacker, attack))
	{
		if (PlayerObject* player = dynamic_cast<PlayerObject*>(attacker))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
		}
		if (delayMs)
		{
			*delayMs = 1000;
		}
		return kNotPaid;
	}

	CombatOutcome outcome = mRules.attack(attack);
	if (!outcome.ok)
	{
		// No rules: the old ones, two hits in three for the weapon's damage.
		outcome.hit = (gRandom->getRand() % 3) != 0;
		if (attack.weapon.maxDamage <= 0)
		{
			attack.weapon.minDamage = 10;
			attack.weapon.maxDamage = 20;
		}
		int32 range = static_cast<int32>(attack.weapon.maxDamage - attack.weapon.minDamage) + 1;
		outcome.damage = static_cast<int32>(attack.weapon.minDamage) + gRandom->getRand() % (range > 0 ? range : 1);
		static const char* kPools[] = { "health", "action", "mind" };
		outcome.pool = attack.pools.empty() ? kPools[gRandom->getRand() % 3] : attack.pools.front();
		// The client's attack has no default time (0): the old 2 s then.
		outcome.delay = cmdProperties->mDefaultTime ? cmdProperties->mDefaultTime / 1000.0f : 2.0f;
	}
	if (delayMs)
	{
		*delayMs = static_cast<uint64>(outcome.delay * 1000.0f);
	}

	const Defense defense = defenseOf(outcome);

	// An attacked lair calls its creatures to defend it.
	LairObject* lair = dynamic_cast<LairObject*>(defender);
	if (lair)
	{
		lair->attackedBy(attacker->getId());
		outcome.damage = lair->takes(outcome.damage);
	}

	// states: the effects that landed (rules.effects), also when the defender got
	// out of the way of the damage
	if (outcome.hit)
	{
		applyEffects(attacker, defender, outcome);
	}
	if (doesDamage(defense))
	{
		multipliedDamage = -outcome.damage;

		// Here is the deal. When a player makes damage to a npc, we have to register the player, its group and damage done.
		NPCObject* npc = dynamic_cast<NPCObject*>(defender);
		PlayerObject* player = dynamic_cast<PlayerObject*>(attacker);
		if (!defender->isDead() && npc)
		{
			if (player)
			{
                npc->updateDamage(player->getId(), player->getGroupId(), -multipliedDamage, player->states.getPosture(), glm::distance(defender->getWorldPosition(), player->getWorldPosition()));
			}
		}

		const uint64 playerId = player ? player->getId() : 0;
		const uint32 xpType = player ? experienceType(weapon) : 0;
		applyDamage(defender, outcome, playerId, xpType);
		applyWounds(attacker, defender, outcome, xpType);
		// ... and more creatures come out of it.
		if (lair)
		{
			lair->wasHit();
		}
		if (defender->isIncapacitated())
		{
			PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);
			if (playerAttacker && playerAttacker->isConnected())
			{
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_target_incap", 0, defender->getId(), 0), playerAttacker);
            }
        }
        if (defender->isDead())
        {
            PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);
            if (playerAttacker && playerAttacker->isConnected())
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "killer_target_dead"), playerAttacker, true);
            }
        }
    }
    // Dodged or countered: only bleeding and fire.
    else if (outcome.hit)
    {
        applyWounds(attacker, defender, outcome, dynamic_cast<PlayerObject*>(attacker) ? experienceType(weapon) : 0);
    }

    // What the weapon itself is poisoned with, only for who has learned it ("Weapon DoT effects now only work if you are
    // certified to use the weapon": the notes of 11 February 2004).
    if (outcome.hit && attack.weapon.certified)
    {
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(attacker))
        {
            gWeaponLastingManager->hit(player, weapon, defender, experienceType(weapon));
        }
    }


    // animations; default attack(s)
    if(shown)
    {
        shown->hits.push_back(std::make_pair(defender, static_cast<uint8>(defense)));
    }
    else if(cmdProperties->mCmdCrc == opOCattack || cmdProperties->mCmdCrc == opOCvolleyfireattack)
    {
        gMessageLib->sendCombatAction(attacker,defender,getDefaultAttackAnimation(weapon, defender, outcome),0,0,defense);
    }
    // special attack
    else
    {
        // The client picks the dive, the roll or the kip-up by it; the posture
        // itself is changed after the attack (_setAttackerEndPosture).
        const int32 endPosture = attackerEndPosture(cmdProperties);
        gMessageLib->sendCombatAction(attacker,defender,cmdProperties->mAnimationCrc,cmdProperties->mTrail1,cmdProperties->mTrail2,defense,endPosture);
    }

    // fly text and combat spam
    // default attack
    if(shown)
    {
        combatSpam = shown->spam.c_str();
    }
    else if(cmdProperties->mCmdCrc == opOCattack)
    {
        combatSpam = getDefaultSpam(weapon->getGroup());
    }
    // special attack
    else
    {
        if(cmdProperties->mCbtSpam.getLength())
        {
            combatSpam = cmdProperties->mCbtSpam.getAnsi();
        }
    }
    tellOutcome(attacker, defender, outcome, combatSpam);

    return(0);
}

//======================================================================================================================
//
// Grenades and the disposable heavy weapons (docs/COMBAT.md, "Grenades and heavy weapons"). They stay in the inventory: what is held doesn't
// matter. "Traps, Grenades and Heavy Weapons in nested containers will now function correctly" (notes, 29 June 2004).
//

const ThrownKind* CombatManager::thrownKind(const Weapon* weapon) const
{
    const auto kind = mThrownKinds.find(const_cast<Weapon*>(weapon)->getItemType());
    return kind != mThrownKinds.end() ? &kind->second : nullptr;
}

float CombatManager::_setting(const char* name) const
{
    const auto value = mThrownSettings.find(name);
    return value != mThrownSettings.end() ? value->second : 0;
}

namespace {
int32 usesLeft(const Weapon* weapon, const ThrownKind& kind)
{
    Weapon* item = const_cast<Weapon*>(weapon);
    return item->hasAttribute("counter_uses_remaining") ? static_cast<int32>(numberAttribute(item, "counter_uses_remaining", 0)) : kind.uses;
}
}

bool CombatManager::_mayUse(PlayerObject* player, Weapon* weapon, uint32 command)
{
    const ThrownKind* kind = weapon ? thrownKind(weapon) : nullptr;
    if (!kind || kind->command != command || !CraftingSession::isCarried(player, weapon) || player->getTrade()->isOffered(weapon) || usesLeft(weapon, *kind) <= 0
            || player->isIncapacitated() || player->isDead() || player->checkIfMounted())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
        return false;
    }
    // "none of these can be used indoors", "All of our Heavy AP weapons are outdoors only" (commandos, 2004)
    if (player->getParentId() && _setting("outdoors_only") > 0)
    {
        gMessageLib->SendSystemMessage(L"You can't use that inside a building.", player);
        return false;
    }
    // "They put the Commando in a very vulnerable position when they must stop motion to use them" (their list of issues, 2004)
    const uint64 kSpeedIsOld = 3000;
    if (command == opOCfireheavyweapon && _setting("heavy_stands_still") > 0 && player->getCurrentSpeed() > 0
            && Anh_Utils::Clock::getSingleton()->getLocalTime() - player->getSpeedTime() < kSpeedIsOld)
    {
        gMessageLib->SendSystemMessage(L"You have to stand still to fire that.", player);
        return false;
    }
    return true;
}

bool CombatManager::handleThrown(PlayerObject* player, uint64 targetId, uint64 weaponId, ObjectControllerCmdProperties* cmdProperties, uint64* delayMs)
{
    const uint32 command = cmdProperties->mCmdCrc;
    Weapon* weapon = dynamic_cast<Weapon*>(gWorldManager->getObjectById(weaponId));
    Inventory* inventory = player->getInventory();
    for (uint64 id : weaponId || !inventory ? ObjectIDList() : *inventory->getObjects())
    {
        Weapon* one = dynamic_cast<Weapon*>(gWorldManager->getObjectById(id));
        const ThrownKind* kind = one ? thrownKind(one) : nullptr;
        if (kind && kind->command == command && isCertified(player, one) && !player->getTrade()->isOffered(one))
        {
            weapon = one;
            break;
        }
    }
    if (!_mayUse(player, weapon, command))
    {
        return false;
    }
    CreatureObject* target = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId ? targetId : player->getCombatTargetId()));
    if (!_canFight(player, target))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", target && target->isDead() ? "target_already_dead" : "target_not_attackable"), player);
        return false;
    }
    const float distance = betweenBodies(player, target);
    if (!mRules.inRange(buildWeapon(weapon), distance))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "target_out_of_range"), player);
        return false;
    }
    if (!_seesTarget(player, target, cmdProperties) || !_verifyCombatState(player, target->getId()))
    {
        return false;
    }

    const ThrownKind& kind = *thrownKind(weapon);
    ShownAttack shown;
    shown.spam = kind.spam;
    // whoever is around the target is found before anybody falls
    std::vector<uint64> around;
    if (kind.radius > 0)
    {
        ObjectSet near;
        gSpatialIndexManager->getObjectsInRange(target, &near, ObjType_Creature | ObjType_NPC | ObjType_Player, kind.radius, true);
        for (Object* object : near)
        {
            CreatureObject* other = dynamic_cast<CreatureObject*>(object);
            if (other && other != target && other != player && _canFight(player, other) && Sight::canSee(target, other)
                    && glm::distance(target->getWorldPosition(), other->getWorldPosition()) <= kind.radius)
            {
                around.push_back(other->getId());
            }
        }
    }
    const glm::vec3 place = target->getWorldPosition();
    if (_executeAttack(player, target, cmdProperties, weapon, delayMs, false, &shown) == kNotPaid)
    {
        return false;
    }
    for (uint64 id : around)
    {
        CreatureObject* other = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(id));
        if (other && _canFight(player, other) && _verifyCombatState(player, id))
        {
            _executeAttack(player, other, cmdProperties, weapon, 0, true, &shown);
        }
    }
    const std::string animation = command == opOCthrowgrenade ? std::string("throw_grenade_") + throwName(distance) + "_" + kind.animation : kind.animation;
    gMessageLib->sendCombatAction(player, shown.hits, BString(animation.c_str()).getCrc(), command == opOCfireheavyweapon ? weapon->getId() : 0);
    LOG(INFO) << "Thrown: " << player->getId() << " uses " << weapon->getId() << " (" << animation << ") on " << shown.hits.size() << " at " << distance << " m";

    if (command == opOCthrowgrenade && _setting("grenade_hurts_thrower") > 0 && glm::distance(player->getWorldPosition(), place) <= kind.radius)
    {
        _hurtThrower(player, weapon, cmdProperties);
    }
    _endAim(player, weapon);
    _useUp(player, weapon, usesLeft(weapon, kind) - 1);
    return true;
}

// "Grenades damage the user if caught in the blast radius" (the commandos' list of issues, 2004); "incapped myself with my own grenade" was
// "working as intended".
void CombatManager::_hurtThrower(PlayerObject* player, Weapon* weapon, ObjectControllerCmdProperties* cmdProperties)
{
    CombatAttack attack = _buildAttack(player, player, cmdProperties, weapon);
    // no other player's grenade
    attack.attacker.kind = "creature";
    const CombatOutcome outcome = mRules.attack(attack);
    if (outcome.ok && outcome.hit && doesDamage(defenseOf(outcome)))
    {
        LOG(INFO) << "Thrown: " << player->getId() << " stands in his own blast, " << outcome.damage;
        applyDamage(player, outcome);
        gMessageLib->SendSystemMessage(L"You are caught in the blast of your own grenade for " + std::to_wstring(outcome.damage) + L" points of damage.", player);
    }
}

void CombatManager::_useUp(PlayerObject* player, Weapon* weapon, int32 left)
{
    if (left <= 0)
    {
        gContainerManager->deleteObject(weapon, gWorldManager->getObjectById(weapon->getParentId()));
        return;
    }
    if (weapon->hasAttribute("counter_uses_remaining"))
    {
        weapon->setAttributeIncDB("counter_uses_remaining", std::to_string(left));
    }
    else
    {
        weapon->addAttributeIncDB("counter_uses_remaining", std::to_string(left));
    }
    gMessageLib->sendUpdateUses(weapon, player);
}

//======================================================================================================================

void CombatManager::applyEffects(CreatureObject* attacker, CreatureObject* defender, const CombatOutcome& outcome)
{
	// Lairs and other attackable objects (debris, turrets) have no postures or
	// states: they can't be knocked down, stunned, blinded or intimidated.
	if (defender->getCreoGroup() == CreoGroup_AttackableObject || isGodPlayer(defender))
	{
		return;
	}

	uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	bool immune = false;

	for (size_t i = 0; i < outcome.effects.size(); ++i)
	{
		const std::string& name = outcome.effects[i].first;
		uint64 durationMs = static_cast<uint64>(outcome.effects[i].second * 1000.0f);

		LOG(INFO) << "Combat effect " << name << " on " << defender->getId() << " for " << outcome.effects[i].second
		          << " s, posture " << static_cast<uint32>(defender->states.getPosture());

		if (_isImmune(defender, name))
		{
			immune = true;
			continue;
		}
		if (name == "knockdown")
		{
			_knockDown(attacker, defender, durationMs);
			continue;
		}
		if (name == "posture_down" || name == "posture_up")
		{
			_changePosture(attacker, defender, name == "posture_down", durationMs);
			continue;
		}
		if (name == "delay")
		{
			if (_delay(attacker, defender, durationMs, kHeldUp))
			{
				if (PlayerObject* player = dynamic_cast<PlayerObject*>(defender))
				{
					gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", "delay_notify", 0, attacker->getId(), 0,
						static_cast<int32>(durationMs / 1000)), player);
				}
			}
			continue;
		}
		if (name == "strafe")
		{
			_leaveCover(defender);
			flyText(defender, "strafe", true);
			if (_delay(attacker, defender, durationMs, kHeldUp))
			{
				tell(defender, "combat_effects", "strafe_system");
			}
			continue;
		}

		for (const TimedState& timed : kTimedStates)
		{
			if (name != timed.effect)
			{
				continue;
			}
			gStateManager.setCurrentActionState(defender, timed.state);
			if (!defender->states.checkState(timed.state))
			{
				break;
			}
			// The state ends after its duration.
			mTimedStates.Set(defender->getId(), timed.state, now + durationMs);
			showState(defender, timed, true);
			if (timed.state == CreatureState_Intimidated)
			{
				gMessageLib->sendCombatSpam(attacker, defender, 0, "cbt_spam", "intim_hit");
			}
		}
	}

	if (immune)
	{
		tell(attacker, "combat_effects", "immune_to_effect", true);
	}
	for (const std::string& name : outcome.resisted)
	{
		if (name == "knockdown")
		{
			tell(attacker, "cbt_spam", "knockdown_fail", true);
		}
		else if (name == "posture_down" || name == "posture_up")
		{
			tell(attacker, "cbt_spam", "posture_change_fail", true);
		}
		else if (name == "delay" || name == "strafe")
		{
			tell(attacker, "combat_effects", "combat_delay_resist", true);
		}
	}
}

bool CombatManager::_isImmune(CreatureObject* defender, const std::string& effect)
{
	// "Made droids, vehicles and turrets immune to dizzy, blind and stun", and to
	// intimidation and the delays; walkers and vehicles to all posture changes too
	// (the notes of 17 March 2004). Lairs and other attackable objects take
	// nothing, not even a taunt.
	if (defender->getCreoGroup() == CreoGroup_AttackableObject)
	{
		return true;
	}
	const uint8 machine = defender->getMachine();
	const bool posture = effect == "knockdown" || effect == "posture_down" || effect == "posture_up";
	return effect != "taunt" && (machine > 1 || (machine == 1 && !posture));
}

std::vector<std::string> CombatManager::futileEffects(CreatureObject* defender)
{
	const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	const uint64 id = defender->getId();
	const bool standing = defender->states.checkPosture(CreaturePosture_Upright);
	const bool kneeling = defender->states.checkPosture(CreaturePosture_Crouched);
	const bool prone = defender->states.checkPosture(CreaturePosture_Prone);
	const bool postureRests = mTimedStates.Ends(id, kPostureRest) > now;
	const bool delayRests = mTimedStates.Ends(id, kDelayRest) > now;
	const bool god = isGodPlayer(defender);

	std::vector<std::string> futile;
	const auto check = [&] (const char* effect, bool useless)
	{
		if (useless || god || _isImmune(defender, effect))
		{
			futile.push_back(effect);
		}
	};
	check("knockdown", defender->states.checkPosture(CreaturePosture_KnockedDown) || mTimedStates.Ends(id, kKnockdownRest) > now);
	check("posture_down", postureRests || !(standing || kneeling));
	check("posture_up", postureRests || !(kneeling || prone));
	check("delay", delayRests);
	check("strafe", !defender->states.checkState(CreatureState_Cover));
	for (const TimedState& timed : kTimedStates)
	{
		check(timed.effect, defender->states.checkState(timed.state));
	}
	check("poison", !LastingManager::canSuffer(defender, ::common::LastingKind::Poison));
	check("disease", !LastingManager::canSuffer(defender, ::common::LastingKind::Disease));
	return futile;
}

uint64 CombatManager::_effectRest()
{
	float seconds = 30;
	mRules.effectRest(seconds);
	return static_cast<uint64>(seconds * 1000.0f);
}

void CombatManager::_dismount(CreatureObject* creature)
{
	if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
	{
		player->getOff();
	}
}

void CombatManager::_knockDown(CreatureObject* attacker, CreatureObject* defender, uint64 durationMs)
{
	const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	if (mTimedStates.Ends(defender->getId(), kKnockdownRest) > now)
	{
		tell(attacker, "cbt_spam", "knockdown_fail", true);
		return;
	}
	_dismount(defender);
	gStateManager.setCurrentPostureState(defender, CreaturePosture_KnockedDown);
	if (!defender->states.checkPosture(CreaturePosture_KnockedDown))
	{
		return;
	}
	gStateManager.setCurrentLocomotionState(defender, CreatureLocomotion_KnockedDown);
	mTimedStates.Set(defender->getId(), kKnockdownRest, now + _effectRest());
	mTimedStates.Set(defender->getId(), kRecovering, now + durationMs);
	_timeStandUp(defender, now + durationMs);
	tell(defender, "cbt_spam", "posture_knocked_down");
}

void CombatManager::_changePosture(CreatureObject* attacker, CreatureObject* defender, bool down, uint64 durationMs)
{
	// Down: standing to kneeling, kneeling to prone. Up: the other way.
	static const struct { CreaturePosture posture; CreatureLocomotion locomotion; const char* text; } kPostures[] = {
		{ CreaturePosture_Upright, CreatureLocomotion_Standing, "force_posture_change_0" },
		{ CreaturePosture_Crouched, CreatureLocomotion_Kneeling, "force_posture_change_1" },
		{ CreaturePosture_Prone, CreatureLocomotion_Prone, "force_posture_change_2" },
	};
	const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	int to = -1;
	for (int i = 0; i < 3; ++i)
	{
		if (defender->states.checkPosture(kPostures[i].posture))
		{
			to = down ? i + 1 : i - 1;
		}
	}
	if (to < 0 || to > 2 || mTimedStates.Ends(defender->getId(), kPostureRest) > now)
	{
		tell(attacker, "cbt_spam", "posture_change_fail", true);
		return;
	}
	// The client doesn't drive a kneeling rider (KNOWN_ISSUES #44).
	_dismount(defender);
	gStateManager.setCurrentPostureState(defender, kPostures[to].posture);
	if (!defender->states.checkPosture(kPostures[to].posture))
	{
		return;
	}
	gStateManager.setCurrentLocomotionState(defender, kPostures[to].locomotion);
	mTimedStates.Set(defender->getId(), kPostureRest, now + _effectRest());
	if (to > 0)
	{
		_timeStandUp(defender, now + durationMs);
	}
	tell(defender, "cbt_spam", kPostures[to].text);
}

bool CombatManager::_delay(CreatureObject* attacker, CreatureObject* defender, uint64 durationMs, uint64 pseudoState)
{
	const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	PlayerObject* player = dynamic_cast<PlayerObject*>(attacker);
	if (mTimedStates.Ends(defender->getId(), kDelayRest) > now)
	{
		tell(attacker, "combat_effects", "immune_to_effect", true);
		return false;
	}
	mTimedStates.Set(defender->getId(), pseudoState, now + durationMs);
	mTimedStates.Set(defender->getId(), kDelayRest, now + _effectRest());
	flyText(defender, "warcry_hit", true);
	if (player)
	{
		gMessageLib->SendSystemMessage(::common::OutOfBand("combat_effects", "delay_applied_other", 0, defender->getId(), 0,
			static_cast<int32>(durationMs / 1000)), player, true);
	}
	return true;
}

bool CombatManager::isDelayed(uint64 creatureId, uint64 now) const
{
	return mTimedStates.Ends(creatureId, kDelayed) > now || mTimedStates.Ends(creatureId, kHeldUp) > now;
}

bool CombatManager::isRecovering(uint64 creatureId, uint64 now) const
{
	return mTimedStates.Ends(creatureId, kRecovering) > now;
}

bool CombatManager::dizzyFalls(CreatureObject* creature, uint64 delayMs)
{
	bool falls = false;
	float seconds = 0;
	if (!creature->states.checkState(CreatureState_Dizzy) || !mRules.dizzyFall(falls, seconds) || !falls)
	{
		return false;
	}
	if (!creature->states.checkPosture(CreaturePosture_KnockedDown))
	{
		gStateManager.setCurrentPostureState(creature, CreaturePosture_KnockedDown);
		if (!creature->states.checkPosture(CreaturePosture_KnockedDown))
		{
			return false;
		}
		gStateManager.setCurrentLocomotionState(creature, CreatureLocomotion_KnockedDown);
	}
	const uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	if (delayMs)
	{
		mTimedStates.Set(creature->getId(), kHeldUp, now + delayMs);
	}
	_timeStandUp(creature, now + static_cast<uint64>(std::max(seconds, 1.0f) * 1000.0f));
	logForAll(creature, "dizzy_fall_down");
	LOG(INFO) << "Dizzy " << creature->getId() << " falls";
	return true;
}

void CombatManager::_timeStandUp(CreatureObject* creature, uint64 when)
{
	// Players get up themselves.
	if (creature->getType() == ObjType_Player)
	{
		return;
	}
	mTimedStates.Set(creature->getId(), kStandUp, when);
}

// A creature that was knocked down or brought to its knees gets up again, or
// falls if it is dizzy, and tries once more later.
void CombatManager::_standUp(CreatureObject* creature)
{
	const uint32 posture = creature->states.getPosture();
	if (posture != CreaturePosture_KnockedDown && posture != CreaturePosture_Crouched && posture != CreaturePosture_Prone)
	{
		return;
	}
	if (dizzyFalls(creature, 0))
	{
		return;
	}
	gStateManager.setCurrentPostureState(creature, CreaturePosture_Upright);
	if (!creature->states.checkPosture(CreaturePosture_Upright))
	{
		// Not now, then: it must not stay on the ground for good.
		_timeStandUp(creature, Anh_Utils::Clock::getSingleton()->getLocalTime() + 5000);
		return;
	}
	gStateManager.setCurrentLocomotionState(creature, CreatureLocomotion_Standing);
}

bool CombatManager::waitsToStand(CreatureObject* creature)
{
	const uint32 posture = creature->states.getPosture();
	if (posture != CreaturePosture_KnockedDown && posture != CreaturePosture_Crouched && posture != CreaturePosture_Prone)
	{
		return false;
	}
	if (mTimedStates.Ends(creature->getId(), kStandUp))
	{
		return true;
	}
	// One that kneels by itself doesn't wait for anything. Knocked down without
	// a time to get up shouldn't be; it gets one.
	if (posture != CreaturePosture_KnockedDown)
	{
		return false;
	}
	_timeStandUp(creature, Anh_Utils::Clock::getSingleton()->getLocalTime() + 5000);
	return true;
}

bool CombatManager::_expireStates(uint64 callTime, void* ref)
{
	uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
	for (const common::TimedStates::Entry& expired : mTimedStates.TakeExpired(now))
	{
		CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(expired.creatureId));
		if (creature && expired.state == kStandUp)
		{
			_standUp(creature);
		}
		else if (creature && expired.state < kDelayed && creature->states.checkState(static_cast<CreatureState>(expired.state)))
		{
			LOG(INFO) << "State " << expired.state << " on " << expired.creatureId << " ended";
			endState(creature, static_cast<CreatureState>(expired.state));
		}
	}

	for (size_t i = 0; i < mBuffs.size(); )
	{
		if (mBuffs[i].expires > now)
		{
			++i;
			continue;
		}
		CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(mBuffs[i].creatureId));
		if (creature && isTrapBuff(mBuffs[i].name))
		{
			if (mBuffs[i].name == kSnared)
			{
				flyText(creature, "no_snare", false);
			}
			else if (mBuffs[i].name.find(':') == std::string::npos)
			{
				gMessageLib->sendFlyText(creature, "trap", mBuffs[i].name.substr(strlen(kTrapBuff)) + "_off", 255, 255, 255);
			}
		}
		else if (creature && !isSilentBuff(mBuffs[i].name))
		{
			const StateBuff* ended = stateBuff(mBuffs[i].name);
			if (ended && creature->states.checkState(ended->state))
			{
				gStateManager.removeActionState(creature, ended->state);
			}
			if (!ended || ended->over)
			{
				flyText(creature, ended ? ended->over : "center_stop_fly", false);
			}
			if (!ended)
			{
				tell(creature, "combat_effects", "center_stop");
			}
			LOG(INFO) << "Self buff " << mBuffs[i].name << " on " << mBuffs[i].creatureId << " ended";
		}
		mBuffs[i] = mBuffs.back();
		mBuffs.pop_back();
	}
	return true;
}

//======================================================================================================================


