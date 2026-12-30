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

#include "Vendor.h"

#include "NPCObject.h"
#include "PlayerObject.h"
#include "TangibleObject.h"
#include "VendorManager.h"
#include "WorldManager.h"
#include "DatabaseManager/Database.h"

//=============================================================================

Vendor::Vendor() : Item(), mState(VendorState_Removed)
{
}

Vendor::~Vendor()
{
}

void Vendor::setState(VendorState state)
{
    mState = state;
    setStatic(state == VendorState_Initialized);
}

//=============================================================================

bool Vendor::isPerson() const
{
    return mModel.getLength() && strstr(mModel.getAnsi(), "object/mobile/vendor/") != NULL;
}

void Vendor::setLooks(const common::VendorLooks& looks)
{
    mLooks = looks;
    mBody.reset();
}

CreatureObject* Vendor::shownAs()
{
    if (!isPerson())
    {
        return NULL;
    }
    if (!mBody)
    {
        mBody.reset(new NPCObject());
        mBody->setId(getId());
        mBody->setModelString(mModel);
        mBody->setSpeciesGroup("npc_name");
        mBody->setSpeciesString("human_base_male");
        mBody->setFaction("neutral");
        // can't be hurt, and is a vendor: the client offers "Use Vendor" and not "Converse"
        mBody->setTypeOptions(0x102);
        mBody->setScale(mLooks.scale);
        for (uint8 bar : {HamBar_Health, HamBar_Action, HamBar_Mind})
        {
            mBody->getHam()->setPropertyValue(bar, HamProperty_MaxHitpoints, 500);
            mBody->getHam()->setPropertyValue(bar, HamProperty_CurrentHitpoints, 500);
        }
        for (const auto& color : mLooks.body)
        {
            mBody->setCustomization(static_cast<uint8>(color.first), static_cast<uint16>(color.second));
        }
        mBody->buildCustomization(mBody->getCustomization());
        // Whoever sees him makes his clothes from the list that he is sent with, so they need no numbers that mean anything.
        uint64 slot = 1;
        for (const common::VendorGarment& garment : mLooks.garments)
        {
            TangibleObject* cloth = new TangibleObject();
            cloth->setId(gWorldManager->getRandomNpId());
            cloth->setParentId(getId());
            cloth->setModelString(garment.model.c_str());
            for (const auto& color : garment.colors)
            {
                cloth->setCustomization(static_cast<uint8>(color.first), static_cast<uint16>(color.second), 50);
            }
            mBody->getEquipManager()->addEquippedObject(slot, cloth);
            slot <<= 1;
        }
    }
    mBody->setFirstName(getCustomName().getAnsi());
    mBody->setParentId(getParentId());
    mBody->mPosition = mPosition;
    mBody->mDirection = mDirection;
    return mBody.get();
}

//=============================================================================

void Vendor::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject))
    {
        mRadialMenu = gVendorManager->menuFor(player, this);
    }
}

void Vendor::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject))
    {
        gVendorManager->menuChosen(player, this, messageType);
    }
}

//=============================================================================
//
// It has been turned. Only that is written, and only if it is still there: a write that
// comes late must not put it back where it was.

void Vendor::updateWorldPosition()
{
    Database* database = gWorldManager->getDatabase();
    database->executeSqlAsync(0, 0, "UPDATE %s.items SET oX=%f, oY=%f, oZ=%f, oW=%f WHERE id=%" PRIu64 " AND parent_id=%" PRIu64 "",
        database->galaxy(), mDirection.x, mDirection.y, mDirection.z, mDirection.w, getId(), getParentId());
}
