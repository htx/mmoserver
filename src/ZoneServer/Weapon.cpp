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

#include "Weapon.h"
#include "CombatManager.h"
#include "Lightsaber.h"
#include "ObjectController.h"
#include "PlayerObject.h"
#include "RadialEnums.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"

//=============================================================================

Weapon::Weapon() : Item(),
    mGroup(0)
{
}

//=============================================================================

Weapon::~Weapon()
{
}

//=============================================================================

// The client has the entry ("Throw", "Fire") among its own, but tells us that it was chosen only if it is one of ours.
void Weapon::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    Item::prepareCustomRadialMenu(creatureObject, itemCount);
    if(lightsaber::isCrafted(this))
    {
        if(!mRadialMenu)
        {
            mRadialMenu = RadialMenuPtr(new RadialMenu());
            mRadialMenu->addItem(1, 0, radId_examine, radAction_Default, "");
            mRadialMenu->addItem(2, 0, radId_itemDestroy, radAction_Default, "");
        }
        uint8 last = 0;
        for(const RadialMenuItem* item : *mRadialMenu->getItemList())
        {
            last = std::max(last, item->mIndex);
        }
        mRadialMenu->addItem(last + 1, 0, radId_serverMenu5, radAction_ObjCallback, "@jedi_spam:open_saber");
        mRadialMenu->addItem(last + 2, 0, radId_serverMenu6, radAction_ObjCallback, "@jedi_spam:dismantle_saber");
        return;
    }
    const ThrownKind* kind = gCombatManager->thrownKind(this);
    if(!kind || !kind->command)
    {
        return;
    }
    RadialMenuPtr menu(new RadialMenu());
    menu->addItem(1, 0, radId_itemUse, radAction_ObjCallback, "");
    menu->addItem(2, 0, radId_examine, radAction_Default, "");
    menu->addItem(3, 0, radId_itemDestroy, radAction_Default, "");
    uint8 last = 3;
    for(RadialMenuItem* item : mRadialMenu ? *mRadialMenu->getItemList() : RadialItemList())
    {
        if(item->mAction == radAction_ObjCallback)      // to slice it
        {
            menu->addItem(++last, 0, item->mIdentifier, item->mAction, item->mExtendedDescription.getAnsi());
        }
    }
    mRadialMenu = menu;
}

//=============================================================================

// Into the combat queue, for his target.
void Weapon::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* jedi = dynamic_cast<PlayerObject*>(srcObject);
    if(jedi && lightsaber::isCrafted(this) && (messageType == radId_serverMenu5 || messageType == radId_serverMenu6))
    {
        messageType == radId_serverMenu5 ? lightsaber::open(jedi, this) : lightsaber::dismantle(jedi, this);
        return;
    }
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    const ThrownKind* kind = gCombatManager->thrownKind(this);
    if(player && kind && kind->command && messageType == radId_itemUse)
    {
        player->getController()->enqueueOwnCommand(kind->command, player->getTargetId(), std::to_string(getId()));
        return;
    }
    Item::handleObjectMenuSelect(messageType, srcObject);
}

//=============================================================================

void Weapon::sendAttributes(PlayerObject* playerObject)
{
    if(!(playerObject->isConnected()))
        return;

    Message* newMessage;

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAttributeListMessage);
    gMessageFactory->addUint64(mId);

    // one line for the condition: most have it among their attributes
    const bool ownLine = !hasAttribute("condition");
    gMessageFactory->addUint32((ownLine ? 1 : 0) + mAttributeMap.size());

    wchar_t tempValue[64];
    BString	value;

    swprintf(tempValue, 20, L"%u/%u",mMaxCondition - mDamage,mMaxCondition);

    if(ownLine)
    {
        gMessageFactory->addString(BString("condition"));
        gMessageFactory->addString(tempValue);
    }

    AttributeMap::iterator			mapIt;
    AttributeOrderList::iterator	orderIt = mAttributeOrderList.begin();
    // Empty in the data: it depends on who looks.
    const uint32 certifiedKey = BString("weapon_cert_status").getCrc();

    while(orderIt != mAttributeOrderList.end())
    {
        mapIt = mAttributeMap.find(*orderIt);

        gMessageFactory->addString(gWorldManager->getAttributeKey((*mapIt).first));

        if((*mapIt).first == certifiedKey)
            value = gCombatManager->isCertified(playerObject, this) ? "Yes" : "No";
        else
            value = (*mapIt).second.c_str();
        value.convert(BSTRType_Unicode16);

        gMessageFactory->addString(value);

        ++orderIt;
    }

    newMessage = gMessageFactory->EndMessage();

    (playerObject->getClient())->SendChannelAUnreliable(newMessage, playerObject->getAccountId(), CR_Client, 9);
}

//=============================================================================


