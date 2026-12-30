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

const char* const kArmorTypes[] = { "kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical" };
}

//=============================================================================

DroidObject::DroidObject(DroidDevice* device, uint64 owner) : CompanionObject(device, owner)
{
    setSpeciesGroup("droid_name");
    setSpeciesString(device->type().name.c_str());
    setFirstName(device->data().name.c_str());
    mMachine = 1;
    mBodyRadius = 0.5f;
    mBodyLength = 1.0f;
    setRanged(false);
}

DroidObject::~DroidObject()
{
}

void DroidObject::setRanged(bool ranged)
{
    _setRanged(ranged, ranged ? kRangedReach : kMeleeReach);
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

void DroidObject::_down(uint64 by)
{
    gDroidManager->disabled(this, by);
}

//=============================================================================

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
