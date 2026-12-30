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

#include "Faction.h"
#include "NpcManager.h"
#include "AttackableCreature.h"
#include "CombatManager.h"
#include "Companions.h"
#include "LairObject.h"
#include "CreatureObject.h"
#include "LastingManager.h"
#include "PlayerObject.h"
#include "Weapon.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "StateManager.h"
#include "ZoneServer/NonPersistentNpcFactory.h"
#include "MessageLib/MessageLib.h"


#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

#include "Utils/utils.h"
#include "Utils/rand.h"

#include <cassert>
#include <cmath>
#include <sstream>

#include <cppconn/resultset.h>

//=============================================================================

// Basic lair data when loading from DB.

class NpcLairEntity
{
public:
    NpcLairEntity() {}

    uint64	mLairsId;
    uint64	mLairTemplateId;
    uint32	mNumberOfLairs;
};


//=============================================================================

NpcManager* NpcManager::mInstance  = NULL;


//======================================================================================================================

NpcManager* NpcManager::Instance(void)
{
    if (!mInstance)
    {
        mInstance = new NpcManager(WorldManager::getSingletonPtr()->getDatabase());
    }
    return mInstance;
}


// This constructor prevents the default constructor to be used, as long as the constructor is keept private.

NpcManager::NpcManager()
{
}

//=============================================================================


NpcManager::NpcManager(Database* database) :mDatabase(database)
{
    // _setupDatabindings();
    this->loadLairs();
}


//=============================================================================

NpcManager::~NpcManager()
{
    // _destroyDatabindings();
    mInstance = NULL;
}

//=============================================================================


//=============================================================================
//
//	Here we start the real stuff.
//

/*
void NpcManager::addCreature(uint64 creatureId, const SpawnData *spawn)
{

	AttackableCreature* npc = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(creatureId));
	if (!npc)
	{
		return;
	}

	// Update npc with spawn data. The Npc will be the owner of this data.
	npc->setSpawnData(spawn);
	// npc->setAiState(NpcIsDormant);

	// Activate npc.
	// gWorldManager->addReadyNpc(creatureId, spawn->mBasic.timeToFirstSpawn);

	gWorldManager->addDormantNpc(creatureId, spawn->mBasic.timeToFirstSpawn);
}
*/

//=============================================================================
//
//	Handle npc.
//
//	Main purposes are to get the npc in suitable timer queue and handling generall issues

uint64 NpcManager::handleNpc(NPCObject* npc, uint64 timeOverdue, NPCObject::Npc_AI_State queue)
{
    uint64 waitTime;
    uint64 newWaitTime;

    // Handle events.
    npc->handleEvents();

    newWaitTime = npc->handleState(timeOverdue);
    waitTime = newWaitTime;

    NPCObject::Npc_AI_State newState = npc->getAiState();
    // Not only a change just now: others change it too (its pack or its lair
    // call it into a fight), and it was then dropped from every queue at the
    // fight's end, standing still for good.
    if (newState != queue)
    {
        waitTime = 0;
        if (newState == AttackableCreature::NpcIsDormant)
        {
            gWorldManager->addDormantNpc(npc->getId(), newWaitTime);
        }
        else if (newState == AttackableCreature::NpcIsReady)
        {
            gWorldManager->addReadyNpc(npc->getId(), newWaitTime);
        }
        else if (newState == AttackableCreature::NpcIsActive)
        {
            gWorldManager->addActiveNpc(npc->getId(), newWaitTime);
        }
        else
        {
            assert(false && "NpcManager::handleNpc invalid AI state");
        }
    }
    return waitTime;
}


void NpcManager::handleExpiredCreature(uint64 creatureId)
{
    CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(creatureId));
    if (creature)
    {
        creature->killEvent();
    }
}

void NpcManager::handleObjectReady(Object* object)
{
    CreatureObject* creature = dynamic_cast<CreatureObject*>(object);
    if (creature)
    {
        // Its lair went while it was being loaded: nobody would ever count
        // or remove it.
        AttackableCreature* called = dynamic_cast<AttackableCreature*>(object);
        if (called && called->getLairId() && !gWorldManager->getObjectById(called->getLairId()))
        {
            gWorldManager->destroyObject(called);
            return;
        }
        creature->respawn();
    }
}


//=============================================================================================================================
//
// This part is where the natural lairs are loaded from DB.
//
//=============================================================================================================================
void NpcManager::loadLairs(void)
{
    // The planet's cities first: random lairs keep to a distance from them
    // (docs/SPAWNS.md). A city's area is a circle (width 0, height its
    // diameter) or a rectangle; the larger side gives its radius.
    std::stringstream sql;
    sql << "SELECT r.x, r.z, GREATEST(r.width, r.height) / 2, c.city_name FROM " << mDatabase->galaxy() << ".cities c INNER JOIN "
        << mDatabase->galaxy() << ".planet_regions r ON (r.region_id = c.city_region) WHERE c.planet_id = " << gWorldManager->getZoneId();
    mDatabase->executeAsyncSql(sql, [this] (DatabaseResult* result) {
        if(result && result->getResultSet())
        {
            std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
            while(rows->next())
            {
                CityCircle city;
                city.x = static_cast<float>(rows->getDouble(1));
                city.z = static_cast<float>(rows->getDouble(2));
                city.radius = static_cast<float>(rows->getDouble(3));
                city.name = rows->getString(4);
                mCities.push_back(city);
            }
        }
        LOG(INFO) << "Lairs: " << mCities.size() << " cities to keep their distance from";
        mWildLairs.load(mDatabase, [this] () { _loadLairRows(); });
    });
}

float NpcManager::distanceToNearestCity(const glm::vec3& position) const
{
    float nearest = 1.0e9f;
    for(const CityCircle& city : mCities)
    {
        float dx = position.x - city.x;
        float dz = position.z - city.z;
        float distance = std::sqrt(dx * dx + dz * dz) - city.radius;
        if(distance < nearest)
        {
            nearest = distance;
        }
    }
    return nearest;
}

std::string NpcManager::nearestCityName(const glm::vec3& position, float within) const
{
    const CityCircle* nearest = NULL;
    float best = within;
    for(const CityCircle& city : mCities)
    {
        float dx = position.x - city.x;
        float dz = position.z - city.z;
        float distance = std::sqrt(dx * dx + dz * dz) - city.radius;
        if(distance <= best)
        {
            best = distance;
            nearest = &city;
        }
    }
    return nearest ? nearest->name : std::string();
}

void NpcManager::_loadLairRows(void)
{
    //load lair and creature spawn, and optionally heightmaps cache.
    // NpcFamily_NaturalLairs

    mDatabase->executeSqlAsync(this,new NpcAsyncContainer(NpcQuery_Lairs), "SELECT lairs.id, lairs.lair_template, lairs.count FROM %s.lairs "
                "INNER JOIN %s.spawns ON (lairs.creature_spawn_region = spawns.id) WHERE spawns.spawn_planet=%u AND lairs.family=%u ORDER BY lairs.id;",
                mDatabase->galaxy(),mDatabase->galaxy(),gWorldManager->getZoneId(), NpcFamily_NaturalLairs);
   
}

void NpcManager::handleDatabaseJobComplete(void* ref, DatabaseResult* result)
{
    NpcAsyncContainer* asyncContainer = reinterpret_cast<NpcAsyncContainer*>(ref);
    switch(asyncContainer->mQuery)
    {
    case NpcQuery_Lairs:
    {
        // warning... this assumes that someone has called the Init()-function before we execute the line below.
        // For now, it's done at ZoneServer::Startup().
        NonPersistentNpcFactory* nonPersistentNpcFactory = NonPersistentNpcFactory::Instance();

        NpcLairEntity lair;

        // Here we will get the lair type.
        DataBinding* lairSpawnBinding = mDatabase->createDataBinding(3);
        lairSpawnBinding->addField(DFT_uint64,offsetof(NpcLairEntity,mLairsId),8,0);
        lairSpawnBinding->addField(DFT_uint64,offsetof(NpcLairEntity,mLairTemplateId),8,1);
        lairSpawnBinding->addField(DFT_uint32,offsetof(NpcLairEntity,mNumberOfLairs),4,2);

        uint64 count = result->getRowCount();

        for (uint64 i = 0; i < count; i++)
        {
            result->getNextRow(lairSpawnBinding,&lair);
            if (mWildLairs.handles(lair.mLairsId))
            {
                continue;		// near players, when there are any
            }

            for (uint64 lairs = 0; lairs < lair.mNumberOfLairs; lairs++)
            {
                // We need two id's in sequence, since nps'c have an inventory.
                uint64 npcNewId = gWorldManager->getRandomNpNpcIdSequence();

                if (npcNewId != 0)
                {
                    nonPersistentNpcFactory->requestLairObject(this, lair.mLairsId, npcNewId);
                }
            }
        }
        mDatabase->destroyDataBinding(lairSpawnBinding);
    }
    break;

    default:
    {
    }
    break;
    }

}


//=============================================================================================================================
//
// This is temp code that shall be integrated with the CombatManager.
//
//=============================================================================================================================







//=============================================================================================================================
//
// verify combat state
//

bool NpcManager::_verifyCombatState(CreatureObject* attacker, uint64 defenderId)
{
	if (!attacker || !defenderId)
	{
		return false;
	}

	CreatureObject* defender = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(defenderId));
	if (!defender)
	{
		return false;
	}

	// If the target (defender) do have me in his defender list, we should not bother.
	/*
	if (defender->checkDefenderList(attacker->getId()))
	{
		return true;
	}
	*/

	PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);

	// make sure we got both objects
	if (playerAttacker && defender)
	{
		// if our target is a player, he must be dueling us or both need to be overt(TODO)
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

			// put us in combat state
			if(!playerAttacker->states.checkState(CreatureState_Combat))
			{
                gStateManager.setCurrentActionState(playerAttacker,CreatureState_Combat);
                gStateManager.setCurrentActionState(playerAttacker,CreatureState_CombatAttitudeNormal);
			}

			// put our target in combat state
			if(!defenderPlayer->states.checkState(CreatureState_Combat))
			{
				gStateManager.setCurrentActionState(defenderPlayer,CreatureState_Combat);
                gStateManager.setCurrentActionState(defenderPlayer,CreatureState_CombatAttitudeNormal);
			}

			// update our defender list
			if (!playerAttacker->checkDefenderList(defenderPlayer->getId())) // or if (!playerAttacker->checkDefenderList(defenderId)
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

			// Vefify that our target is attackable. It's not nice to spam attacks at innocent npc's.
			if (!defender->attackableFor(playerAttacker))
			{
				return(false);
			}

			// put us in combat state
			if (!playerAttacker->states.checkState(CreatureState_Combat))
			{
				gStateManager.setCurrentActionState(playerAttacker,CreatureState_Combat);
                gStateManager.setCurrentActionState(playerAttacker,CreatureState_CombatAttitudeNormal);
			}

			// put our target in combat state
			if (!defender->states.checkState(CreatureState_Combat))
			{
				gStateManager.setCurrentActionState(defender,CreatureState_Combat);
                gStateManager.setCurrentActionState(defender,CreatureState_CombatAttitudeNormal);
			}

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
				gMessageLib->sendDefenderUpdate(defender,1,defender->getDefenders()->size() - 1,playerAttacker->getId());
			}
		}
		return(true);
	}
	else if (AttackableCreature* attackerNpc = dynamic_cast<AttackableCreature*>(attacker))
	{
		// The dead don't attack (KNOWN_ISSUES #5i).
		if (attackerNpc->isDead() || attackerNpc->isIncapacitated())
		{
			return(false);
		}

		// make sure we got both objects
		if (attackerNpc && defender)
		{
			// Our target can be a player or another npc.
			if (PlayerObject* defenderPlayer = dynamic_cast<PlayerObject*>(defender))
			{
				// The target (defender) is a player. Kill him!

				if (defenderPlayer->isIncapacitated())
				{
					// gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_incap");
					return(false);
				}
				else if(defenderPlayer->isDead())
				{
					return(false);
				}

				/*
				if (!defenderPlayer->checkPvPState(CreaturePvPStatus_Attackable))
				{
					// Player is not attackable
					return(false);
				}
				*/

				// put us in combat state
				if (!attackerNpc->states.checkState(CreatureState_Combat))
				{
					gStateManager.setCurrentActionState(attackerNpc,CreatureState_Combat);
                    gStateManager.setCurrentActionState(attackerNpc,CreatureState_CombatAttitudeNormal);
				}

				// put our target in combat stance
				if (!defenderPlayer->states.checkState(CreatureState_Combat))
				{
					gMessageLib->sendUpdatePvpStatus(defenderPlayer,defenderPlayer, defenderPlayer->getPvPStatus() | CreaturePvPStatus_Attackable | CreaturePvPStatus_Aggressive); //  | CreaturePvPStatus_Enemy);

					gStateManager.setCurrentActionState(defenderPlayer,CreatureState_Combat);
                    gStateManager.setCurrentActionState(defenderPlayer,CreatureState_CombatAttitudeNormal);

				}

				// If the target (defender) is not on our list, update pvp-status.

				if (!attackerNpc->checkDefenderList(defenderPlayer->getId()))
				{

					// May not be neeeded, since the pvp-status is changed when getting enough aggro.
					// gMessageLib->sendUpdatePvpStatus(attackerNpc,defenderPlayer, attackerNpc->getPvPStatus() | CreaturePvPStatus_Attackable | CreaturePvPStatus_Aggressive | CreaturePvPStatus_Enemy);

					// update our defender list
					attackerNpc->addDefender(defenderPlayer->getId());
					gMessageLib->sendDefenderUpdate(attackerNpc,1,attackerNpc->getDefenders()->size() - 1,defenderPlayer->getId());

					// Update player and all his group mates currently in range.
					/*
					PlayerList inRangeMembers = defenderPlayer->getInRangeGroupMembers(true);
					PlayerList::iterator it	= inRangeMembers.begin();
					while (it != inRangeMembers.end())
					{
						PlayerObject* player = (*it);

						// If player online, send emote.
						if (player && player->isConnected())
						{
							MessageLib->sendUpdatePvpStatus(attackerNpc,player);
						}
					}
					*/
				}

				// update our targets defender list
				if (!defenderPlayer->checkDefenderList(attackerNpc->getId()))
				{
					defenderPlayer->addDefender(attackerNpc->getId());
					gMessageLib->sendDefenderUpdate(defenderPlayer,1,defenderPlayer->getDefenders()->size() - 1, attackerNpc->getId());
				}

				// Player can/may start auto-attack if idle.
				if (!defenderPlayer->autoAttackEnabled())
				{
					defenderPlayer->getController()->enqueueAutoAttack(attackerNpc->getId());
				}
			}
			else if (dynamic_cast<NPCObject*>(defender))
			{
				// The target (defender) is another npc: a battle (lair_enemies), or what a pet is sent to, a lair too.
				// It used the player branch's pointer, null here, and would have
				// crashed the zone at the first npc-on-npc attack.

				if (defender->isIncapacitated())
				{
					// gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_incap");
					return(false);
				}
				else if(defender->isDead())
				{
					return(false);
				}

				// put us in combat state
				if (!attackerNpc->states.checkState(CreatureState_Combat))
				{
					gStateManager.setCurrentActionState(attackerNpc,CreatureState_Combat);
                    gStateManager.setCurrentActionState(attackerNpc,CreatureState_CombatAttitudeNormal);
				}

				// put our target in combat state
				if (!defender->states.checkState(CreatureState_Combat))
				{
					gStateManager.setCurrentActionState(defender,CreatureState_Combat);
                    gStateManager.setCurrentActionState(defender,CreatureState_CombatAttitudeNormal);
				}

				// update our defender list
				if (!attackerNpc->checkDefenderList(defender->getId()))
				{
					attackerNpc->addDefender(defender->getId());
					gMessageLib->sendDefenderUpdate(attackerNpc,1,attackerNpc->getDefenders()->size() - 1,defender->getId());
				}

				// update our targets defender list
				if (!defender->checkDefenderList(attackerNpc->getId()))
				{
					defender->addDefender(attackerNpc->getId());
					gMessageLib->sendDefenderUpdate(defender,1,defender->getDefenders()->size() - 1, attackerNpc->getId());
				}
			}
			return(true);
		}
		return(false);
	}
	return false;
}


//======================================================================================================================

bool NpcManager::handleAttack(CreatureObject *attacker, uint64 targetId) // , ObjectControllerCmdProperties *cmdProperties)
{
    CreatureObject* defender = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));

    if (_verifyCombatState(attacker, targetId))
    {
        // get the current weapon
        Weapon* weapon = dynamic_cast<Weapon*>(attacker->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));

        if (!weapon)
        {
            return(false);
        }

        // do the attack
        /*uint8 attackResult = */_executeAttack(attacker, defender, weapon);

        return(true);
    }

    return(false);
}

//======================================================================================================================

void NpcManager::hitBy(CreatureObject* attacker, CreatureObject* bystander)
{
    if (Weapon* weapon = dynamic_cast<Weapon*>(attacker->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left)))
    {
        _executeAttack(attacker, bystander, weapon);
    }
}

//======================================================================================================================

namespace {
// A creature's moves in the client's combat/combat_manager.iff: creature_attack,
// creature_attack_special_1 and _2, each _light. creature_attack_medium is not used:
// the client moves for it as for special 1, and many bodies are silent in that.
const uint32 kCreatureMoves[3] = { 0x8BF5B8B6, 0xDEB2E613, 0x0F4B5E20 };
}

int NpcManager::_chooseSpecial(AttackableCreature* attacker, CreatureObject* defender, CombatAttack& attack, CreatureSpecial& poison)
{
    // New players only learn to fight in the tutorial.
    if (gWorldConfig->isTutorial())
    {
        return -1;
    }
    std::vector<std::string> names;
    std::vector<int> numbers;
    static const char* const kAttributes[] = { "spec_atk_1", "spec_atk_2" };
    for (int i = 0; i < 2; ++i)
    {
        if (attacker->hasAttribute(kAttributes[i]))
        {
            names.push_back(attacker->getAttribute<std::string>(kAttributes[i]));
            numbers.push_back(i);
        }
    }
    // A pet uses them when it is told to.
    CompanionObject* companion = dynamic_cast<CompanionObject*>(attacker);
    if (companion)
    {
        const int wanted = companion->special;
        companion->special = -1;
        const auto known = std::find(numbers.begin(), numbers.end(), wanted);
        names = known != numbers.end() ? std::vector<std::string>(1, names[known - numbers.begin()]) : std::vector<std::string>();
        numbers = std::vector<int>(names.size(), wanted);
    }
    CreatureSpecial special;
    if (names.empty() || !gCombatManager->rules().creatureSpecial(names, gCombatManager->futileEffects(defender), special, companion != NULL)
            || special.which < 0 || special.which >= static_cast<int>(names.size()))
    {
        return -1;
    }
    const int which = special.which;
    attack.special = true;
    if (special.name.empty())
    {
        poison = special;
    }
    else
    {
        attack.effects[special.name] = special.effect;
    }

    // What it tries, over its head. The colour is reconstructed.
    if (const AttackableCreature::SpecialAttackName* text = AttackableCreature::specialAttackName(names[which]))
    {
        gMessageLib->sendFlyText(attacker, "combat_effects", text->key, 255, 255, 0);
    }
    LOG(INFO) << "Creature " << attacker->getId() << " uses " << names[which] << " on " << defender->getId();
    return numbers[which];
}

// A creature's poison or disease.
void NpcManager::_poison(AttackableCreature* attacker, CreatureObject* defender, const CreatureSpecial& poison, const std::string& hit,
                         const std::string& name)
{
    const std::string pool = poison.pool.empty() ? hit : poison.pool;
    const AttackableCreature::SpecialAttackName* known = AttackableCreature::specialAttackName(name);
    LastingCause cause;
    cause.kind = poison.kind;
    cause.bar = pool == "action" ? HamBar_Action : pool == "mind" ? HamBar_Mind : HamBar_Health;
    cause.strength = poison.strength;
    cause.seconds = poison.seconds;
    cause.interval = poison.interval;
    cause.potency = poison.potency;
    cause.source = known ? known->key : "creature";     // "mildpoison"
    cause.addsUp = poison.addsUp;
    gLastingManager->inflict(attacker, defender, cause);
}

// uint8 CombatManager::_executeAttack(CreatureObject* attacker,CreatureObject* defender,ObjectControllerCmdProperties *cmdProperties,Weapon* weapon)
uint8 NpcManager::_executeAttack(CreatureObject* attacker,CreatureObject* defender,Weapon* weapon)
{
    BString	combatSpam				= "melee";

    AttackableCreature* attackerNpc = dynamic_cast<AttackableCreature*>(attacker);
    if (!attackerNpc)
    {
        return 0;
    }

    // The combat rules (data/script/combat/rules.cs) decide the outcome.
    // A creature's damage is its own, not its weapon's; what kind of damage it
    // is comes from the weapon.
    CombatAttack attack;
    attack.attacker = gCombatManager->buildSide(attacker);
    attack.defender = gCombatManager->buildSide(defender);
    attack.weapon.group = "unarmed";
    if (weapon)
    {
        attack.weapon = gCombatManager->buildWeapon(weapon);
        attack.weapon.zeroMod = attack.weapon.midMod = attack.weapon.maxMod = 0;
    }
    attack.weapon.minDamage = static_cast<float>(attackerNpc->getMinDamage());
    attack.weapon.maxDamage = static_cast<float>(attackerNpc->getMaxDamage());
    attack.distance = CombatManager::betweenBodies(attacker, defender);
    CreatureSpecial poison;
    const int special = _chooseSpecial(attackerNpc, defender, attack, poison);

    CombatOutcome outcome = gCombatManager->rules().attack(attack);
    if (!outcome.ok)
    {
        // No rules: the old ones, two hits in three, a random pool.
        outcome.hit = (gRandom->getRand() % 3) != 0;
        int32 range = attackerNpc->getMaxDamage() - attackerNpc->getMinDamage() + 1;
        outcome.damage = attackerNpc->getMinDamage() + gRandom->getRand() % (range > 0 ? range : 1);
        static const char* kPools[] = { "health", "action", "mind" };
        outcome.pool = kPools[gRandom->getRand() % 3];
    }

    const CombatManager::Defense defense = CombatManager::defenseOf(outcome);

    // "Pets can now attack creature lairs" (notes of publish 1): it calls for help against them as well.
    CompanionObject* companion = dynamic_cast<CompanionObject*>(attacker);
    LairObject* lair = companion ? dynamic_cast<LairObject*>(defender) : NULL;
    if (lair)
    {
        lair->attackedBy(attacker->getId());
        outcome.damage = lair->takes(outcome.damage);
    }

    // The effects land also when the defender got out of the way of the damage.
    if (outcome.hit)
    {
        gCombatManager->applyEffects(attacker, defender, outcome);
    }
    if (CombatManager::doesDamage(defense))
    {
        defender->setLastHitBy(attacker->getId());
        if (companion)
        {
            // Its master has a right to what it kills, but the weapon experience of its part is nobody's.
            gCompanions.hits(companion, defender, outcome.damage);
        }
        gCombatManager->applyDamage(defender, outcome, companion ? ::common::DamageShares::kCompanions : ::common::DamageShares::kNobody);
        gCombatManager->applyWounds(attacker, defender, outcome);
        if (lair)
        {
            lair->wasHit();
        }
        /*
        if (defender->isIncapacitated())
        {
        	PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);
        	if (playerAttacker && playerAttacker->isConnected())
        	{
        		if (defender->getType() == ObjType_Player)
        		{
        			int8 str[128];
        			if (defender->getLastName().getLength())
        			{
        				sprintf(str,"%s %s", defender->getFirstName().getAnsi(), defender->getLastName().getAnsi());
        			}
        			else
        			{
        				sprintf(str,"%s", defender->getFirstName().getAnsi());
        			}
        			BString playerName(str);
        			playerName.convert(BSTRType_Unicode16);

        			gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_incap", "", "", L"", 0, "", "", playerName);
        		}
        		else
        		{
        			gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_incap", "", "", L"", 0, defender->getSpeciesGroup(), defender->getSpeciesString());
        		}
        	}
        }

        if (defender->isDead())
        {
        	PlayerObject* playerAttacker = dynamic_cast<PlayerObject*>(attacker);
        	if (playerAttacker && playerAttacker->isConnected())
        	{
        		if (defender->getType() == ObjType_Player)
        		{
        			int8 str[128];
        			if (defender->getLastName().getLength())
        			{
        				sprintf(str,"%s %s", defender->getFirstName().getAnsi(), defender->getLastName().getAnsi());
        			}
        			else
        			{
        				sprintf(str,"%s", defender->getFirstName().getAnsi());
        			}
        			BString playerName(str);
        			playerName.convert(BSTRType_Unicode16);
        			gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_dead", "", "", L"", 0, "", "", playerName);
        		}
        		else
        		{
        			gMessageLib->sendSystemMessage(playerAttacker,L"","base_player","prose_target_dead", "", "", L"", 0, defender->getSpeciesGroup(), defender->getSpeciesString());
        		}
        	}
        }
        */
    }
    // Dodged or countered: only bleeding and fire, and poison.
    else if (outcome.hit)
    {
        gCombatManager->applyWounds(attacker, defender, outcome);
    }
    if (outcome.hit && poison.strength > 0)
    {
        _poison(attackerNpc, defender, poison, outcome.pool, attackerNpc->getAttribute<std::string>(special ? "spec_atk_2" : "spec_atk_1"));
    }

    // animations
    // default attack(s)
    // Assume we only use the default attack for now.
    // if (cmdProperties->mCmdCrc == 0xa8fef90a)
    {
        // This is just a temp fix, we need to solve how to differ creatures from human npc's.
        uint32 animCrc;
        // A humanoid NPC (creature_humanoid) attacks as a person does with
        // its weapon, not with a creature's attack (docs/SPAWNS.md).
        if (gWorldConfig->isTutorial() || attackerNpc->hasInternalAttribute("creature_humanoid"))
        {
            animCrc = gCombatManager->getDefaultAttackAnimation(weapon, defender, outcome);
        }
        else
        {
            animCrc = kCreatureMoves[special + 1];
        }
        // Not used: creature_attack_ranged_light 0x90FC498D, creature_attack_ranged_medium 0x3C48E059

        gMessageLib->sendCombatAction(attacker,defender,animCrc,0,0,defense);
    }

    // fly text and combat spam
    // default attack
    // if(cmdProperties->mCmdCrc == 0xa8fef90a)
    {
        // A humanoid NPC's spam is its weapon's, as a player's ("shoots at
        // you and hits"); a creature's is the creature one.
        if (weapon && attackerNpc->hasInternalAttribute("creature_humanoid"))
        {
            combatSpam = gCombatManager->getDefaultSpam(weapon->getGroup());
        }
        else
        {
            combatSpam = "creature";
        }
    }
    gCombatManager->tellOutcome(attacker, defender, outcome, combatSpam);

    return(0);
}
