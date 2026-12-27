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

#include "Medicine.h"
#include "DroidManager.h"

#include "ContainerManager.h"
#include "Ham.h"
#include "MedicManager.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"

using ::common::LastingKind;

namespace
{
// The wound packs' item types: five grades of each kind, one kind after the other.
const int32 kGrades = 5;
const struct { uint8 bar; const char* attribute; } kWoundPacks[] = {
    { HamBar_Action,        "examine_heal_wound_action" },
    { HamBar_Constitution,  "examine_heal_wound_constitution" },
    { HamBar_Health,        "examine_heal_wound_health" },
    { HamBar_Quickness,     "examine_heal_wound_quickness" },
    { HamBar_Stamina,       "examine_heal_wound_stamina" },
    { HamBar_Strength,      "examine_heal_wound_strength" },
};
} // namespace

//=============================================================================

Medicine::Medicine(void)
{
}

Medicine::~Medicine(void)
{
}

//=============================================================================

bool Medicine::isStimpack() const
{
    return mItemType >= ItemType_Stimpack_A && mItemType <= ItemType_Stimpack_E;
}

bool Medicine::isRangedStimpack() const
{
    return mItemType >= ItemType_Ranged_Stimpack_A && mItemType <= ItemType_Ranged_Stimpack_E;
}

bool Medicine::isAreaStimpack() const
{
    return mItemType >= ItemType_Area_Stimpack_A && mItemType <= ItemType_Area_Stimpack_C;
}

bool Medicine::cures(LastingKind kind) const
{
    switch (kind)
    {
    case LastingKind::Fire:     return mItemType == ItemType_Fire_Blanket;
    case LastingKind::Poison:   return mItemType >= ItemType_Cure_Poison_A && mItemType <= ItemType_Cure_Poison_C;
    case LastingKind::Disease:  return mItemType >= ItemType_Cure_Disease_A && mItemType <= ItemType_Cure_Disease_C;
    default:                    return false;
    }
}

bool Medicine::isAreaCure() const
{
    return (mItemType >= ItemType_Area_Cure_Disease_A && mItemType <= ItemType_Area_Cure_Disease_C)
        || (mItemType >= ItemType_Area_Cure_Poison_A && mItemType <= ItemType_Area_Cure_Poison_C);
}

bool Medicine::resists(LastingKind kind) const
{
    return (kind == LastingKind::Poison && mItemType >= ItemType_Resist_Poison_A && mItemType <= ItemType_Resist_Poison_C)
        || (kind == LastingKind::Disease && mItemType >= ItemType_Resist_Disease_A && mItemType <= ItemType_Resist_Disease_C);
}

int32 Medicine::getWoundBar() const
{
    return mItemType >= ItemType_Wound_Action_A && mItemType <= ItemType_Wound_Strength_E
        ? kWoundPacks[(mItemType - ItemType_Wound_Action_A) / kGrades].bar : -1;
}

//=============================================================================
//handles the radial selection

void Medicine::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{
    if(PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject))
    {
        switch(messageType)
        {
        case radId_itemRotateRight:
        {
            // Rotate the item 90 degrees to the right
            rotateRight(90.0f);
            gMessageLib->sendDataTransform053(this);
        }
        break;

        case radId_itemRotateLeft:
        {
            // Rotate the item 90 degrees to the left
            rotateLeft(90.0f);
            gMessageLib->sendDataTransform053(this);
        }
        break;

        case radId_itemUse:
        case radId_itemUseSelf:
        case radId_itemUseOther:
        {
            if (gDroidManager->useKit(player, this, player->getTargetId()))
            {
                break;
            }
            ::common::HealingOrder order;
            order.patient = messageType == radId_itemUseSelf ? "self" : "";
            order.notSelf = messageType == radId_itemUseOther;
            gMedicManager->usePack(player, this, order);
        }
        break;

        default:
            break;
        }

    }
}

//=============================================================================

int32 Medicine::_number(const char* attribute) const
{
    return static_cast<int32>(getAttribute<float>(attribute));
}

int32 Medicine::getHealthHeal() const
{
    return _number("examine_heal_damage_health");
}

int32 Medicine::getActionHeal() const
{
    return _number("examine_heal_damage_action");
}

int32 Medicine::getWoundHeal() const
{
    return getWoundBar() < 0 ? 0 : _number(kWoundPacks[(mItemType - ItemType_Wound_Action_A) / kGrades].attribute);
}

int32 Medicine::getCure() const
{
    return _number("examine_dot_cure_power");
}

int32 Medicine::getResistance() const
{
    return _number(resists(LastingKind::Poison) ? "examine_enhance_poison" : "examine_enhance_disease");
}

int32 Medicine::getResistDuration() const
{
    return _number(resists(LastingKind::Poison) ? "examine_duration_poison" : "examine_duration_disease");
}

int32 Medicine::getAbsorption() const
{
    return _number("examine_heal_absorption");
}

int32 Medicine::getPower() const
{
    if (cures(LastingKind::Fire) || cures(LastingKind::Poison) || cures(LastingKind::Disease))
    {
        return getCure();
    }
    if (resists(LastingKind::Poison) || resists(LastingKind::Disease))
    {
        return getResistance();
    }
    return getWoundBar() < 0 ? getHealthHeal() + getActionHeal() : getWoundHeal();
}

int32 Medicine::getRange() const
{
    return _number("examine_heal_range");
}

int32 Medicine::getArea() const
{
    return _number("examine_heal_area");
}

int32 Medicine::getSkillRequired() const
{
    return _number(getSkillAsked() == SMod_combat_healing_ability ? "combat_healing_ability" : "healing_ability");
}

uint32 Medicine::getSkillAsked() const
{
    return hasAttribute("combat_healing_ability") ? SMod_combat_healing_ability : SMod_healing_ability;
}

int32 Medicine::getUsesRemaining() const
{
    return _number("counter_uses_remaining");
}

//=============================================================================

void Medicine::use(PlayerObject* player)
{
    const int32 left = getUsesRemaining() - 1;
    if(left > 0)
    {
        setAttribute("counter_uses_remaining", std::to_string(left));
        gWorldManager->getDatabase()->executeSqlAsync(0, 0, "UPDATE %s.item_attributes SET value='%d' WHERE item_id=%" PRIu64 " AND attribute_id=%u",
            gWorldManager->getDatabase()->galaxy(), left, getId(), AttrType_CounterUsesRemaining);
        gMessageLib->sendUpdateUses(this, player);
        return;
    }
    gContainerManager->deleteObject(this, gWorldManager->getObjectById(getParentId()));
}

//=============================================================================

void Medicine::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    RadialMenu* radial	= new RadialMenu();

    uint8 next = 1;
    radial->addItem(next++,0,radId_itemUse,radAction_ObjCallback,"");
    // "Choose from the Use Item on Self and Use Item on Target options" (swganh wiki, Cure Poison; Heal
    // Enhance). An area cure is for everybody around the healer. New players in the tutorial find one "Use".
    if (!isAreaCure() && !gWorldConfig->isTutorial())
    {
        radial->addItem(next++,1,radId_itemUseSelf,radAction_ObjCallback,"");
        radial->addItem(next++,1,radId_itemUseOther,radAction_ObjCallback,"");
    }
    radial->addItem(next++,0,radId_examine,radAction_ObjCallback,"");
    radial->addItem(next++,0,radId_itemDestroy,radAction_ObjCallback,"");
    RadialMenuPtr radialPtr(radial);
    mRadialMenu = radialPtr;

}
