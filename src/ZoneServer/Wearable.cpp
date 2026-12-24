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

#include "Wearable.h"
#include "PlayerObject.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"


//=============================================================================

Wearable::Wearable() : Item()
{
}

//=============================================================================

Wearable::~Wearable()
{
}

//=============================================================================

void Wearable::sendAttributes(PlayerObject* playerObject)
{
    if(!playerObject || !playerObject->isConnected())
    {
        return;
    }

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAttributeListMessage);
    gMessageFactory->addUint64(mId);

    // The condition first, and once: most have it among their attributes, too.
    const uint32 conditionKey = BString("condition").getCrc();

    gMessageFactory->addUint32(static_cast<uint32>(mAttributeMap.size()) + (hasAttribute("condition") ? 0 : 1));

    BString	value = getConditionText().c_str();
    value.convert(BSTRType_Unicode16);

    gMessageFactory->addString(BString("condition"));
    gMessageFactory->addString(value);

    AttributeMap::iterator			mapIt;
    AttributeOrderList::iterator	orderIt = mAttributeOrderList.begin();

    while(orderIt != mAttributeOrderList.end())
    {
        if(*orderIt == conditionKey)
        {
            ++orderIt;
            continue;
        }

        mapIt = mAttributeMap.find(*orderIt);

        gMessageFactory->addString(gWorldManager->getAttributeKey((*mapIt).first));

        value = (*mapIt).second.c_str();
        value.convert(BSTRType_Unicode16);

        gMessageFactory->addString(value);

        ++orderIt;
    }

    (playerObject->getClient())->SendChannelAUnreliable(gMessageFactory->EndMessage(), playerObject->getAccountId(), CR_Client, 9);
}

//=============================================================================


