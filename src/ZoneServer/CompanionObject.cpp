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

#include "CompanionObject.h"

#include "CombatManager.h"
#include "Companions.h"
#include "Faction.h"
#include "Followers.h"
#include "IntangibleObject.h"
#include "Inventory.h"
#include "LastingManager.h"
#include "PlayerObject.h"
#include "Weapon.h"
#include "WorldManager.h"

#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include <algorithm>

namespace {
const uint64 kForcedWait = 120000;

// So far from its master it goes after somebody.
const float kCompanionLeash = 64.0f;
}

//=============================================================================

CompanionObject::CompanionObject(IntangibleObject* device, uint64 owner) : AttackableCreature(0), mOwner(owner), mDevice(device->getId())
{
    setId(device->getId() + 1);
    setType(ObjType_Creature);
    setCreoGroup(CreoGroup_Creature);
    setModelString(device->getPhysicalModelString());
    mFaction = "";
    mScale = 1.0f;
    mStalkerDistanceMax = kCompanionLeash;
    states.setPosture(CreaturePosture_Upright);

    Inventory* inventory = new Inventory();
    inventory->setCapacity(0);
    inventory->setParent(this);
    inventory->setId(getId() + INVENTORY_OFFSET);
    inventory->setParentId(getId());
    inventory->setModelString("object/tangible/inventory/shared_creature_inventory.iff");
    inventory->setName("inventory");
    inventory->setNameFile("item_n");
    inventory->setTangibleGroup(TanGroup_Inventory);
    inventory->setTangibleType(TanType_CreatureInventory);
    mEquipManager.addEquippedObject(CreatureEquipSlot_Inventory, inventory);

    Weapon* weapon = new Weapon();
    weapon->setId(gWorldManager->getRandomNpId());
    weapon->setParentId(getId());
    weapon->setEquipSlotMask(CreatureEquipSlot_Hold_Left);
    mEquipManager.setDefaultWeapon(weapon);
    mEquipManager.equipDefaultWeapon();
    setLoadState(LoadState_Loaded);
    gCompanions.isOut(this, true);
}

CompanionObject::~CompanionObject()
{
    gCompanions.isOut(this, false);
}

// The client plays a creature's attack as one from afar unless its weapon is one for close fights
// (NonPersistentNpcFactory has the same).
void CompanionObject::_setRanged(bool ranged, float range)
{
    Weapon* weapon = mEquipManager.getDefaultWeapon();
    weapon->setModelString(ranged ? "object/weapon/creature/shared_creature_default_weapon.iff" : "object/weapon/melee/base/shared_base_melee.iff");
    weapon->setGroup(ranged ? WeaponGroup_Pistol : WeaponGroup_Unarmed);
    weapon->setInternalAttribute("weapon_group", ranged ? "32" : "1");
    if (!weapon->hasInternalAttribute("weapon_group"))
    {
        weapon->addInternalAttribute("weapon_group", ranged ? "32" : "1");
    }
    mWeaponMaxRange = range;
    mMaxAggroRange = kCompanionLeash;
}

void CompanionObject::putBack(const int (&pools)[3], const int (&wounds)[3])
{
    for (int i = 0; i < 3; ++i)
    {
        const uint8 bar = kMainPoolBars[i];
        const int32 most = mHam.getPropertyValue(bar, HamProperty_MaxHitpoints);
        const int32 lost = std::min(wounds[i], most - 1);
        mHam.setPropertyValue(bar, HamProperty_Wounds, lost);
        mHam.setPropertyValue(bar, HamProperty_CurrentHitpoints, pools[i] < 0 ? most - lost : std::max(1, std::min(pools[i], most - lost)));
    }
    mHam.calcAllModifiedHitPoints();
}

void CompanionObject::remember(int (&pools)[3], int (&wounds)[3])
{
    for (int i = 0; i < 3; ++i)
    {
        const uint8 bar = kMainPoolBars[i];
        wounds[i] = mHam.getPropertyValue(bar, HamProperty_Wounds);
        const int32 now = mHam.getPropertyValue(bar, HamProperty_CurrentHitpoints);
        pools[i] = now >= mHam.getPropertyValue(bar, HamProperty_MaxHitpoints) - wounds[i] ? -1 : std::max(1, now);
    }
}

//=============================================================================
//
// Nobody can kill it.

void CompanionObject::incap()
{
    if (isIncapacitated() || isDead())
    {
        return;
    }
    LOG(INFO) << "Companion " << getId() << " of " << mOwner << " is brought down by " << mLastHitBy;
    breakOff();
    gFollowers.stop(getId());
    leaveCombat(false);
    states.unblock();
    states.clearAllStates();
    gCombatManager->statesCleared(getId());
    gLastingManager->clear(this);
    states.setPosture(CreaturePosture_Incapacitated);
    states.setLocomotion(CreatureLocomotion_Incapacitated);
    mHam.updateRegenRates();
    gWorldManager->removeCreatureHamToProcess(mHam.getTaskId());
    mHam.setTaskId(0);
    gMessageLib->sendPostureAndStateUpdate(this);
    _down(mLastHitBy);
}

void CompanionObject::getUp()
{
    if (!isIncapacitated())
    {
        return;
    }
    states.unblock();
    states.setPosture(CreaturePosture_Upright);
    states.setLocomotion(CreatureLocomotion_Standing);
    mHam.recover();
    mHam.updateRegenRates();
    mHam.checkForRegen();
    disabledAt = 0;
    gMessageLib->sendPostureAndStateUpdate(this);
}

uint64 CompanionObject::waitsToWake() const
{
    const uint64 since = Anh_Utils::Clock::getSingleton()->getLocalTime() - disabledAt;
    return since < kForcedWait ? kForcedWait - since : 0;
}

bool CompanionObject::wakeUp()
{
    if (!isIncapacitated() || waitsToWake() || !mHam.checkMainPools(0, 0, 0))
    {
        return false;
    }
    getUp();
    gCompanions.carryOn(this);
    return true;
}

// By those who may fight its master.
bool CompanionObject::attackableFor(PlayerObject* attacker)
{
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(mOwner));
    return attacker && master && !isIncapacitated() && playersMayFight(attacker, master);
}

bool CompanionObject::attack(CreatureObject* target)
{
    if (!mFights || isIncapacitated() || !target)
    {
        return false;
    }
    gFollowers.stop(getId());
    fight(target->getId());
    return isFighting();
}

void CompanionObject::breakOff()
{
    setCalm(true);
    // Calm ones are spoken to, and out of everybody's reach: not this one.
    const uint32 options = _idleOptions();
    if (mTypeOptions != options)
    {
        mTypeOptions = options;
        for (PlayerObject* player : *getRegisteredWatchers())
        {
            gMessageLib->sendUpdateTypeOption(this, player);
        }
    }
}

//=============================================================================

void CompanionObject::handleEvents(void)
{
    // Its home is where its master is: that far it goes from him.
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(mOwner));
    if (master && master->getParentId() == getParentId())
    {
        mHomePosition = master->mPosition;
    }
    AttackableCreature::handleEvents();
}
