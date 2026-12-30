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

#include "NonPersistentNpcFactory.h"


#include "Utils/logger.h"

#include "PlayerEnums.h"
#include "AttackableCreature.h"
#include "AttackableStaticNpc.h"
#include "FillerNPC.h"
#include "Inventory.h"
#include "LairObject.h"
#include "NPCObject.h"
#include "ObjectFactoryCallback.h"
#include "QuestGiver.h"
#include "Trainer.h"
#include "Weapon.h"
#include "WorldConfig.h"
#include "WorldManager.h"

#include "Utils/utils.h"
#include "Utils/rand.h"
#include <algorithm>
#include <cassert>

//=============================================================================

namespace {
// Creatures and lairs made in one pass of the main loop: a crowd at once (a
// zone's start) must not hold it up.
const size_t kMostInAPass = 16;
}

//=============================================================================

NonPersistentNpcFactory*	NonPersistentNpcFactory::mSingleton  = NULL;

//======================================================================================================================

NonPersistentNpcFactory* NonPersistentNpcFactory::Instance(void)
{
    if (!mSingleton)
    {
        mSingleton = new NonPersistentNpcFactory(WorldManager::getSingletonPtr()->getDatabase());
    }
    return mSingleton;
}



NonPersistentNpcFactory::NonPersistentNpcFactory(Database* database)  :
    FactoryBase(database),
    mTemplates(database, gWorldManager->getZoneId())
{
}

//=============================================================================

NonPersistentNpcFactory::~NonPersistentNpcFactory()
{
    mSingleton = NULL;
}

//=============================================================================

void NonPersistentNpcFactory::process(void)
{
    // What is requested meanwhile waits for the next pass.
    for (size_t i = std::min(mRequests.size(), kMostInAPass); i > 0; --i)
    {
        const Request request = mRequests.front();
        mRequests.pop_front();

        Object* object = request.lair ? _createLair(request) : _createNpc(request);
        if (object && request.callback)
        {
            request.callback->handleObjectReady(object);
        }
    }
}

//=============================================================================

Object* NonPersistentNpcFactory::_createLair(const Request& request)
{
    const NpcTemplates::Lair* lair = mTemplates.lair(request.templateId);
    if (!lair)
    {
        LOG(ERR) << "No lair " << request.templateId << " on this planet";
        return NULL;
    }

    // We save the lairs-type... that's kinda a template for the complete lair.
    LairObject* npc	= new LairObject(request.templateId);

    // Set the new id of this temp object.
    npc->setId(request.id);

    // Register object with WorldManager.
    gWorldManager->addObject(npc, true);

    // May need the height also, in case of pre set (fixed) spawn position.
    npc->mPosition.x = lair->x;
    npc->mPosition.z = lair->z;

    if (npc->getParentId() == 0)
    {
        // Heightmap only works outside.
        npc->mPosition.y = npc->getHeightAt2DPosition(lair->x, lair->z, true);
    }
    else
    {
        // We do not have support for handling creatures inside.
        npc->mPosition.y = 0;
    }

    npc->mDirection.y = lair->directionY;
    npc->mDirection.w = lair->directionW;

    // The height as stored: for a lair in a cave or bunker (lair_cell) or
    // at a height of its own (lair_keep_height); see LairObject::respawn.
    npc->mStoredHeight = lair->y;

    // Let's get the spawn area.
    npc->setSpawnArea(gWorldManager->getSpawnArea(lair->spawnRegion));

    npc->setModelString(lair->model);
    npc->mSpecies		= lair->name;
    npc->mSpeciesGroup	= lair->nameFile;
    npc->mFaction		= lair->faction;

    Inventory*	npcInventory = new Inventory();
    npcInventory->setParent(npc);

    npc->mHam.mHealth.setCurrentHitPoints(500);
    npc->mHam.mAction.setCurrentHitPoints(500);
    npc->mHam.mMind.setCurrentHitPoints(500);
    npc->mHam.calcAllModifiedHitPoints();

    // inventory
    npcInventory->setId(npc->mId + INVENTORY_OFFSET);
    npcInventory->setParentId(npc->mId);
    npcInventory->setModelString("object/tangible/inventory/shared_creature_inventory.iff");

    npcInventory->setName("inventory");
    npcInventory->setNameFile("item_n");
    npcInventory->setTangibleGroup(TanGroup_Inventory);
    npcInventory->setTangibleType(TanType_CreatureInventory);
    npc->mEquipManager.addEquippedObject(CreatureEquipSlot_Inventory,npcInventory);

    npc->setType(ObjType_Creature);

    // This will ensure the use of the single H(am) bar.
    npc->setCreoGroup(CreoGroup_AttackableObject);
    npc->mTypeOptions = 0x0;
    npc->togglePvPStateOn((CreaturePvPStatus)(CreaturePvPStatus_Attackable));

    // Its kinds of creature, each as likely as the others.
    size_t count = lair->creatures.size();
    if (count > MaxCreatureTypes)
    {
        // More kinds than a lair holds: use the first ones rather than
        // assert (a crash at zone start).
        LOG(WARNING) << "Lair template " << request.templateId << ": " << count
                     << " kinds of creature, using the first " << MaxCreatureTypes;
    }
    if (count == 0)
    {
        LOG(ERR) << "Lair template " << request.templateId << " has no creatures";
    }
    else
    {
        const int32 spawnRateInc = 100 / static_cast<int32>(count);
        int32 spawnRate = -1;

        count = std::min<size_t>(count, MaxCreatureTypes);
        for (size_t i = 0; i < count; i++)
        {
            npc->setCreatureTemplate(static_cast<uint32>(i), lair->creatures[i]);

            spawnRate += spawnRateInc;
            npc->setCreatureSpawnRate(static_cast<uint32>(i), static_cast<uint32>(spawnRate));
        }
        if (spawnRate < 99)
        {
            npc->setCreatureSpawnRate(static_cast<uint32>(count) - 1, 99);
        }
    }

    NpcTemplates::addAttributes(npc, lair->attributes);
    return npc;
}

//=============================================================================

Object* NonPersistentNpcFactory::_createNpc(const Request& request)
{
    const NpcTemplates::Npc* npcTemplate = mTemplates.npc(request.templateId);
    //we can't assert here, as not all npc types are implemented (yet)
    NPCObject* npc = npcTemplate ? createNonPersistentNpc(*npcTemplate, request.templateId, request.id, request.parentLairId) : NULL;
    if (!npc)
    {
        LOG(ERR) << "Unable to create non-persistent npc from template " << request.templateId;
        return NULL;
    }

    // Spawn related data.
    npc->setCellIdForSpawn(request.spawnCellId);
    npc->setSpawnPosition(request.spawnPosition);
    npc->setSpawnDirection(request.spawnDirection);
    npc->setRespawnDelay(request.respawnDelay);

    NpcTemplates::addAttributes(npc, npcTemplate->attributes);
    npc->setQuestSign(npc->hasInternalAttribute("quest_sign"));
    if (AttackableCreature* creature = dynamic_cast<AttackableCreature*>(npc))
    {
        creature->mIsBaby = request.baby;		// AttackableCreature::respawn makes it one
    }
    return npc;
}

//=============================================================================

// Just placeholders to make the compiler happy: it asks the database nothing.
void NonPersistentNpcFactory::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    assert(false);
}

void NonPersistentNpcFactory::requestObject(ObjectFactoryCallback* ofCallback,uint64 id,uint16 subGroup,uint16 subType,DispatchClient* client)
{
    assert(false);
    // requestObject(ofCallback,id, 0);
}

//=============================================================================

NPCObject* NonPersistentNpcFactory::createNonPersistentNpc(const NpcTemplates::Npc& npcTemplate, uint64 templateId, uint64 npcNewId, uint64 controllingObject)
{
    const uint32	familyId = npcTemplate.family;
    NPCObject*		npc;

    switch(familyId)
    {
    case NpcFamily_Trainer:
    {
        npc	= new Trainer();
    }
    break;

    case NpcFamily_Filler:
    {
        npc	= new FillerNPC();
    }
    break;

    case NpcFamily_QuestGiver:
    {
        npc	= new QuestGiver();
    }
    break;

    case NpcFamily_AttackableObject:
    {
        // Stuff like Debris.
        npc	= new AttackableStaticNpc();
    }
    break;

    case NpcFamily_AttackableCreatures:
    {
        // Stuff like npc's and womp rats :).
        npc	= new AttackableCreature(templateId);
    }
    break;

    case NpcFamily_NaturalLairs:
    {
        // First time lairs.

        //Lairs are not supported here, at least not yet.
    	LOG(ERR) << "NaturalLairs family [" << familyId << "] not implemented";
        return NULL;
        //npc	= new LairObject(templateId);
    }
    break;

    default:
    {
    	LOG(ERR) << "Unknown family [" << familyId << "]";
        return NULL;
        //npc = new NPCObject();
    }
    break;
    }

    // Set the new temporarily id.
    npc->setId(npcNewId);

    // Register object with WorldManager.
    gWorldManager->addObject(npc, true);

    Inventory*	npcInventory = new Inventory();
    npcInventory->setCapacity(50);//we want to be able to fill something in our inventory
    npcInventory->setParent(npc);

    npc->mSpeciesId		= npcTemplate.speciesId;
    npc->mLootGroupId	= npcTemplate.lootGroupId;
    npc->mPosture		= npcTemplate.posture;
    npc->mState			= npcTemplate.state;
    npc->mCL			= npcTemplate.level;
    npc->setModelString(npcTemplate.model);
    npc->mSpecies		= npcTemplate.species;
    npc->mSpeciesGroup	= npcTemplate.speciesGroup;
    npc->mFaction		= npcTemplate.faction;
    npc->mMoodId		= npcTemplate.moodId;
    npc->mScale			= npcTemplate.scale;
    npc->mScaleMin		= npcTemplate.scaleMin;
    npc->mScaleMax		= npcTemplate.scaleMax;
    npc->mBodyRadius	= npcTemplate.bodyRadius;
    npc->mBodyLength	= npcTemplate.bodyLength;
    npc->mMachine		= npcTemplate.machine;
    npc->fitScale();

    // The template for this creature, in case of a respawn.
    npc->mNpcTemplateId = templateId;

    // Should bet fetched from attributes, these will do as defaults.
    npc->mHam.mHealth.setCurrentHitPoints(500);
    npc->mHam.mAction.setCurrentHitPoints(500);
    npc->mHam.mMind.setCurrentHitPoints(500);
    npc->mHam.calcAllModifiedHitPoints();

    // inventory
    npcInventory->setId(npc->mId + INVENTORY_OFFSET);
    npcInventory->setParentId(npc->mId);
    npcInventory->setModelString("object/tangible/inventory/shared_creature_inventory.iff");

    npcInventory->setName("inventory");
    npcInventory->setNameFile("item_n");
    npcInventory->setTangibleGroup(TanGroup_Inventory);
    npcInventory->setTangibleType(TanType_CreatureInventory);
    npc->mEquipManager.addEquippedObject(CreatureEquipSlot_Inventory,npcInventory);

    if (npc->getNpcFamily() == NpcFamily_AttackableObject)
    {
        // Dynamic spawned pve-enabled "static" creatures like debris.
        npc->setType(ObjType_Creature);
        npc->setCreoGroup(CreoGroup_AttackableObject);

        npc->mTypeOptions = 0x0;

        // Let's start as non-attackable.
        // npc->togglePvPStateOn((CreaturePvPStatus)(CreaturePvPStatus_Attackable));
    }
    else if (npc->getNpcFamily() == NpcFamily_NaturalLairs)
    {
        //Lairs are not supported here, at least not yet.
    	LOG(ERR) << "NaturalLairs family [" << familyId << "] not implemented";
        return NULL;

        // Dynamic spawned pve-enabled "static" creatures like lairs.
        npc->setType(ObjType_Creature);

        // This will ensure the use of the single H(am) bar.
        npc->setCreoGroup(CreoGroup_AttackableObject);
        npc->mTypeOptions = 0x0;
        npc->togglePvPStateOn((CreaturePvPStatus)(CreaturePvPStatus_Attackable));

        // npc->mHam.mHealth.setCurrentHitPoints(5000);
        // npc->mHam.mHealth.setMaxHitPoints(5000);
        // npc->mHam.mHealth.setBaseHitPoints(5000);
        // npc->mHam.calcAllModifiedHitPoints();

        // Let's put some credits in the inventory.
        // npcInventory->setCredits((gRandom->getRand()%25) + 10);
    }
    else if (npc->getNpcFamily() == NpcFamily_AttackableCreatures)
    {
        // Dynamic spawned pve-enabled creatures.
        npc->setType(ObjType_Creature);
        npc->setCreoGroup(CreoGroup_Creature);

        npc->mTypeOptions = 0x0;

        if (gWorldConfig->isTutorial())
        {
            npc->togglePvPStateOn((CreaturePvPStatus)(CreaturePvPStatus_Attackable + CreaturePvPStatus_Aggressive + CreaturePvPStatus_Enemy ));
        }
        else
        {
            npc->togglePvPStateOn((CreaturePvPStatus)(CreaturePvPStatus_Attackable));
        }

        AttackableCreature* attackableNpc = dynamic_cast<AttackableCreature*>(npc);
        assert(attackableNpc && "NonPersistentNpcFactory::createNonPersistent unable to cast npc to AttackableCreature instance");

        // Fix this later
        // Also set the owner (lair) who's controlling this creature.
        attackableNpc->setLairId(controllingObject);

        Weapon* defaultWeapon = new Weapon();
        defaultWeapon->setId(gWorldManager->getRandomNpId());

        defaultWeapon->setParentId(npc->mId);
        // A melee weapon, by the client's own templates: the client plays a
        // creature's attack_light as its ranged attack unless its weapon is
        // a melee one, and the ranged animations carry no attack sound
        // (KNOWN_ISSUES #54). The creature default weapon and the player's
        // bare hands (which derives from it) keep the base weapon's game
        // object type, 0x20000 (weapon), with effect "bolt"; the melee base
        // is 0x20001 (melee) and, like the base, has no appearance. Humanoid
        // npcs equip their own weapon at respawn (creature_weapon).
        defaultWeapon->setModelString("object/weapon/melee/base/shared_base_melee.iff");
        defaultWeapon->setGroup(WeaponGroup_Unarmed);
        defaultWeapon->setEquipSlotMask(CreatureEquipSlot_Hold_Left);
        defaultWeapon->addInternalAttribute("weapon_group","1");

        npc->mEquipManager.setDefaultWeapon(defaultWeapon);
        npc->mEquipManager.equipDefaultWeapon();

// Weapon to use should be gotten from attibutes or whereever we find that kind of info.
        // This little fellow may need a gun.
        Weapon* pistol = new Weapon();
        pistol->setId(gWorldManager->getRandomNpId());

        pistol->setParentId(npc->mId);
        pistol->setModelString("object/weapon/ranged/pistol/shared_pistol_cdef.iff");
        pistol->setGroup(WeaponGroup_Pistol);
        pistol->setEquipSlotMask(CreatureEquipSlot_Hold_Left);
        pistol->addInternalAttribute("weapon_group","32");
        attackableNpc->setPrimaryWeapon(pistol);


        // A saber can be handy, too.
        Weapon* saber = new Weapon();
        saber->setId(gWorldManager->getRandomNpId());

        saber->setParentId(npc->mId);
        saber->setModelString("object/weapon/melee/sword/shared_sword_lightsaber_vader.iff");
        saber->setGroup(WeaponGroup_2h);
        saber->setEquipSlotMask(CreatureEquipSlot_Hold_Left);
        saber->addInternalAttribute("weapon_group","4");
        attackableNpc->setSecondaryWeapon(saber);

        if (gWorldConfig->isTutorial())
        {
            attackableNpc->equipPrimaryWeapon();
        }
        else
        {
            // attackableNpc->equipSecondaryWeapon();
        }
    }
    else
    {
        npc->mTypeOptions = 0x108;
    }
    npc->setLoadState(LoadState_Attributes);

    // Save default direction, since player can make the npc change heading.
    // Can't apply this to a dynamically created npc.
    // npc->storeDefaultDirection();
    return npc;
}

//=============================================================================

// Both answer later, from process(): the callers don't expect to have it
// before they are done.
void NonPersistentNpcFactory::requestLairObject(ObjectFactoryCallback* ofCallback, uint64 lairsId, uint64 npcNewId)
{
    Request request = Request();
    request.callback	= ofCallback;
    request.lair		= true;
    request.templateId	= lairsId;
    request.id			= npcNewId;
    mRequests.push_back(request);
}

void NonPersistentNpcFactory::requestNpcObject(ObjectFactoryCallback* ofCallback,
        uint64 creatureTemplateId,
        uint64 npcNewId,
        uint64 spawnCellId,
        const glm::vec3& spawnPosition,
        const glm::quat&	spawnDirection,
        uint64 respawnDelay,
        uint64 parentLairId,
        bool baby)
{
    Request request = Request();
    request.callback		= ofCallback;
    request.lair			= false;
    request.templateId		= creatureTemplateId;
    request.id				= npcNewId;
    request.spawnCellId		= spawnCellId;
    request.spawnPosition	= spawnPosition;
    request.spawnDirection	= spawnDirection;
    request.respawnDelay	= respawnDelay;
    request.parentLairId	= parentLairId;
    request.baby			= baby;
    mRequests.push_back(request);
}
