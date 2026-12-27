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

#include "DroidObject.h"

#include "CombatManager.h"
#include "Conversation.h"
#include "DroidDevice.h"
#include "DroidManager.h"
#include "Faction.h"
#include "Followers.h"
#include "Inventory.h"
#include "LastingManager.h"
#include "PlayerObject.h"
#include "Weapon.h"
#include "WorldManager.h"

#include "Common/ItemColors.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include <algorithm>
#include <cmath>

namespace {
const uint8 kStats[] = { HamBar_Strength, HamBar_Constitution, HamBar_Quickness, HamBar_Stamina, HamBar_Focus, HamBar_Willpower };
// As creatures of which nothing else is known (AttackableCreature::respawn): a point a second comes back.
const int32 kStat = 500;

const float kMeleeReach = 4.0f;
const float kRangedReach = 40.0f;		// reconstructed

// So far from its master it goes after somebody.
const float kDroidLeash = 64.0f;

const char* const kArmorTypes[] = { "kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical" };
}

//=============================================================================

DroidObject::DroidObject(DroidDevice* device, uint64 owner) : AttackableCreature(0), mOwner(owner), mDevice(device->getId())
{
    setId(device->getId() + 1);
    setType(ObjType_Creature);
    setCreoGroup(CreoGroup_Creature);
    setModelString(device->getPhysicalModelString());
    setSpeciesGroup("droid_name");
    setSpeciesString(device->type().name.c_str());
    setFirstName(device->data().name.c_str());
    mFaction = "";
    mScale = 1.0f;
    mMachine = 1;
    mBodyRadius = 0.5f;
    mBodyLength = 1.0f;
    mStalkerDistanceMax = kDroidLeash;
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
    setRanged(false);
    setLoadState(LoadState_Loaded);
}

DroidObject::~DroidObject()
{
}

//=============================================================================

// The client plays a creature's attack as one from afar unless its weapon is one for close fights
// (NonPersistentNpcFactory has the same).
void DroidObject::setRanged(bool ranged)
{
    Weapon* weapon = mEquipManager.getDefaultWeapon();
    weapon->setModelString(ranged ? "object/weapon/creature/shared_creature_default_weapon.iff" : "object/weapon/melee/base/shared_base_melee.iff");
    weapon->setGroup(ranged ? WeaponGroup_Pistol : WeaponGroup_Unarmed);
    weapon->setInternalAttribute("weapon_group", ranged ? "32" : "1");
    if (!weapon->hasInternalAttribute("weapon_group"))
    {
        weapon->addInternalAttribute("weapon_group", ranged ? "32" : "1");
    }
    mWeaponMaxRange = ranged ? kRangedReach : kMeleeReach;
    mMaxAggroRange = kDroidLeash;
}

void DroidObject::fitOut(const DroidType& type, const DroidData& data)
{
    const int most = gDroidManager->poolOf(type, data);
    const int pool = std::max(1, static_cast<int>(most * common::VitalityFactor(data.vitality)));
    for (uint8 bar : kMainPoolBars)
    {
        mHam.setPropertyValue(bar, HamProperty_BaseHitpoints, pool);
        mHam.setPropertyValue(bar, HamProperty_MaxHitpoints, pool);
        mHam.setPropertyValue(bar, HamProperty_CurrentHitpoints, pool);
    }
    for (uint8 bar : kStats)
    {
        mHam.setPropertyValue(bar, HamProperty_BaseHitpoints, kStat);
        mHam.setPropertyValue(bar, HamProperty_MaxHitpoints, kStat);
        mHam.setPropertyValue(bar, HamProperty_CurrentHitpoints, kStat);
    }
    mHam.calcAllModifiedHitPoints();

    const double rating = data.rating("combat_rating");
    const common::DroidFight fight = common::DroidFighting(type.combat, most, type.mostPool, rating);
    mFights = gDroidManager->canFight(type, data);
    mTalks = type.talks && data.part("ai_diction") > 0;
    if (mTalks && !hasInternalAttribute("base_conversation"))
    {
        addInternalAttribute("base_conversation", std::to_string(2600 + data.part("ai_diction")));
    }
    mMinDamage = fight.minDamage;
    mMaxDamage = fight.maxDamage;
    mAttackSpeed = static_cast<int64>(fight.seconds * 1000.0);
    setCL(static_cast<uint16>(common::DroidChallenge(type.combat, most, rating)));

    if (mFights && !hasAttribute("creature_tohit"))
    {
        addAttribute("creature_tohit", std::to_string(static_cast<int>(std::lround(fight.toHit * 100.0))));
    }
    const int percent = common::DroidArmor(data.rating("armor_module"));
    for (const char* kind : kArmorTypes)
    {
        const std::string key = std::string("cat_armor_effectiveness.armor_eff_") + kind;
        if (percent && !hasAttribute(key.c_str()))
        {
            addAttribute(key.c_str(), std::to_string(percent) + "%");
        }
    }
    setRanged(type.ranged && data.has(DroidSwitch_Ranged));
    wear(data.frame >= 0 ? data.frame : type.frame, data.trim >= 0 ? data.trim : type.trim);
}

// The client's variables 2 and 1: index_color_1 and index_color_2.
void DroidObject::wear(int frame, int trim)
{
    const uint16_t colors[] = {0, ::common::StoredColor(trim), ::common::StoredColor(frame)};
    const uint16_t shown[] = {0, static_cast<uint16_t>(trim < 0 ? 0 : colors[1]), static_cast<uint16_t>(frame < 0 ? 0 : colors[2])};
    setCustomizationStr(::common::CustomizationText(shown, 3).c_str());
}

void DroidObject::putBack(const DroidData& data)
{
    for (int i = 0; i < 3; ++i)
    {
        const uint8 bar = kMainPoolBars[i];
        const int32 most = mHam.getPropertyValue(bar, HamProperty_MaxHitpoints);
        const int32 wounds = std::min(data.wounds[i], most - 1);
        mHam.setPropertyValue(bar, HamProperty_Wounds, wounds);
        mHam.setPropertyValue(bar, HamProperty_CurrentHitpoints, data.pools[i] < 0 ? most - wounds : std::max(1, std::min(data.pools[i], most - wounds)));
    }
    mHam.calcAllModifiedHitPoints();
}

void DroidObject::remember(DroidData& data)
{
    for (int i = 0; i < 3; ++i)
    {
        const uint8 bar = kMainPoolBars[i];
        data.wounds[i] = mHam.getPropertyValue(bar, HamProperty_Wounds);
        const int32 now = mHam.getPropertyValue(bar, HamProperty_CurrentHitpoints);
        data.pools[i] = now >= mHam.getPropertyValue(bar, HamProperty_MaxHitpoints) - data.wounds[i] ? -1 : std::max(1, now);
    }
}

//=============================================================================
//
// Nobody can kill it.

void DroidObject::incap()
{
    if (isIncapacitated() || isDead())
    {
        return;
    }
    LOG(INFO) << "Droid " << getId() << " of " << mOwner << " is disabled by " << mLastHitBy;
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
    gDroidManager->disabled(this, mLastHitBy);
}

void DroidObject::getUp()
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

// By those who may fight its master.
bool DroidObject::attackableFor(PlayerObject* attacker)
{
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(mOwner));
    return attacker && master && !isIncapacitated() && playersMayFight(attacker, master);
}

bool DroidObject::attack(CreatureObject* target)
{
    if (!mFights || isIncapacitated() || !target)
    {
        return false;
    }
    gFollowers.stop(getId());
    fight(target->getId());
    return isFighting();
}

void DroidObject::breakOff()
{
    setCalm(true);
    // Only one with a personality is spoken to (8 for the client), and it isn't out of everybody's reach.
    const uint32 options = mTalks ? 0x8 : 0;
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

void DroidObject::handleEvents(void)
{
    // Its home is where its master is: that far it goes from him.
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(mOwner));
    if (master && master->getParentId() == getParentId())
    {
        mHomePosition = master->mPosition;
    }
    AttackableCreature::handleEvents();
}

void DroidObject::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        mRadialMenu = gDroidManager->bodyMenu(player, this);
    }
}

void DroidObject::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(source))
    {
        gDroidManager->bodyChosen(player, this, messageType);
    }
}

void DroidObject::sendAttributes(PlayerObject* player)
{
    gDroidManager->sendBodyAttributes(player, this);
}

//=============================================================================
//
// Migration 268: an option's number ends with 11 to 15 for a group of commands, with 20 and more for a command.

namespace {
uint32 talkGroup(int command)
{
    switch (command)
    {
    case common::DroidCommand_Guard:
    case common::DroidCommand_Attack:		return 12;
    case common::DroidCommand_Patrol:
    case common::DroidCommand_GetPatrol:
    case common::DroidCommand_ClearPatrol:	return 13;
    case common::DroidCommand_Wedge:
    case common::DroidCommand_Column:		return 14;
    case common::DroidCommand_Friend:
    case common::DroidCommand_Group:		return 15;
    default:								return 11;
    }
}
}

void DroidObject::filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player)
{
    const std::vector<int> commands = gDroidManager->programs(player, this);
    for (ConversationOption* option : page->mOptions)
    {
        const uint32 number = option->mId % 100;
        const bool shown = std::any_of(commands.begin(), commands.end(), [&] (int command) {
            return number < 11 || (number < 20 ? talkGroup(command) == number : command == static_cast<int>(number) - 20 && talkGroup(command) == mTalkGroup);
        });
        if (shown)
        {
            filteredOptions->push_back(option);
        }
    }
}

uint32 DroidObject::handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player)
{
    const uint32 number = option->mId % 100;
    if (number < 20)
    {
        mTalkGroup = number;
    }
    else
    {
        gDroidManager->teach(player, this, static_cast<int>(number) - 20);
    }
    return option->mPageLinkId;
}

bool DroidObject::preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player)
{
    return mTalks && gDroidManager->listens(player, this);
}
