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

#include "ChatMessageLib.h"
#include "ChatOpcodes.h"
#include "Player.h"
#include "TradeManagerHelp.h"
#include "StructureManagerChat.h"




#include "Utils/logger.h"

#include "Common/atMacroString.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"

#include <cstring>

void ChatMessageLib::sendCanceLiveAuctionResponseMessage(DispatchClient* client, uint32 error, uint64 mAuctionID) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opCanceLiveAuctionResponseMessage);
    //AuctionID
    gMessageFactory->addUint64(mAuctionID);
    gMessageFactory->addUint32(error);
    gMessageFactory->addUint8(0);// ??
    Message* newMessage = gMessageFactory->EndMessage();
    client->SendChannelA(newMessage, client->getAccountId(),  CR_Client, 6);
}

//=======================================================================================================================

void ChatMessageLib::sendBidAuctionResponse(DispatchClient* client, uint32 mError, uint64 mAuctionID) const
{
    Message* newMessage;
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opBidAuctionResponseMessage);
    gMessageFactory->addUint64(mAuctionID);
    gMessageFactory->addUint32(mError);
    newMessage = gMessageFactory->EndMessage();
    client->SendChannelA(newMessage,client->getAccountId(),CR_Client,6);
}

//=======================================================================================================================

void ChatMessageLib::sendIsVendorOwnerResponseMessage(DispatchClient* client, BString mBazaarString, uint32 mPermission, uint32 mError, uint64 mId) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsVendorOwnerResponseMessage);

    //permissionflag
    gMessageFactory->addUint32(mPermission);

    //some kind of error message at this time no error anticipated, we could
    gMessageFactory->addUint32(mError);

    //our terminals / or vendors ID
    //0 if vendor hasnt been initialized
    gMessageFactory->addUint64(mId);

    //string containing Bazaar Id, location, etc
    gMessageFactory->addString(mBazaarString);
    gMessageFactory->addUint64(0);


    Message* newMessage = gMessageFactory->EndMessage();
    client->SendChannelA(newMessage,client->getAccountId(),  CR_Client, 6);
}

//=======================================================================================================================
// The bazaar's messages to a player's zone go through his connection, so the zone knows
// whose request it is.
void ChatMessageLib::sendTradeBuy(Player* player, uint64 listing, uint64 place, uint32 price, uint32 limit, uint32 held) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsmTradeBuy);
    gMessageFactory->addUint64(listing);
    gMessageFactory->addUint64(place);
    gMessageFactory->addUint32(price);
    gMessageFactory->addUint32(limit);
    gMessageFactory->addUint32(held);

    Message* newMessage = gMessageFactory->EndMessage();
    player->getClient()->SendChannelA(newMessage, player->getClient()->getAccountId(), static_cast<uint8>(player->getPlanetId())+8, 6);
}

//=======================================================================================================================
void ChatMessageLib::sendTradeFetch(Player* player, uint64 listing, uint64 place) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsmTradeFetch);
    gMessageFactory->addUint64(listing);
    gMessageFactory->addUint64(place);

    Message* newMessage = gMessageFactory->EndMessage();
    player->getClient()->SendChannelA(newMessage, player->getClient()->getAccountId(), static_cast<uint8>(player->getPlanetId())+8, 6);
}

//=======================================================================================================================
void ChatMessageLib::SendGetAuctionDetailsResponse(TradeManagerAsyncContainer* asynContainer, AttributesList* mAttributesList) const
{

    BString mDescriptionString = BString::fromUtf8(asynContainer->mItemDescription->Description);

    // default reply
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opGetAuctionDetailsResponse);
    gMessageFactory->addUint64(asynContainer->mItemDescription->ItemID);
    gMessageFactory->addString(mDescriptionString);



    AttributesList::iterator it = mAttributesList->begin();
    BString value,name;
    uint32 size = mAttributesList->size();
    gMessageFactory->addUint32(size);

    while(it != mAttributesList->end())
    {
        gMessageFactory->addString(BString((*it)->name));
        value = (*it)->value;
        value.convert(BSTRType_Unicode16);
        gMessageFactory->addString(value);
        it++;
    }

    gMessageFactory->addString(BString(asynContainer->mItemDescription->tang));
    gMessageFactory->addString(BString(asynContainer->mItemDescription->colors.c_str()));
    gMessageFactory->addUint16(0);

    Message* newMessage = gMessageFactory->EndMessage();
    asynContainer->mClient->SendChannelA(newMessage, asynContainer->mClient->getAccountId(),  CR_Client, 4);

}

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//tells a player's zone that the credits in his bank were changed in the database. It goes
//through his own connection: the zone drops messages for an account it doesn't have
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//=======================================================================================================================
void ChatMessageLib::sendBankChanged(Player* player) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opIsmBankChanged);
    gMessageFactory->addUint64(player->getCharId());

    Message* newMessage = gMessageFactory->EndMessage();
    player->getClient()->SendChannelA(newMessage, player->getClient()->getAccountId(), static_cast<uint8>(player->getPlanetId())+8 , 6);
}

//=======================================================================================================================
//
// sends the relevant delta to the client to update hopper contents
//
void ChatMessageLib::SendHarvesterHopperUpdate(StructureManagerAsyncContainer* asynContainer, HopperResourceList* mHopperList) const
{

    HopperResourceList::iterator it = mHopperList->begin();

    gMessageFactory->StartMessage();
    gMessageFactory->addUint16(2);														// 2 updated vars
    gMessageFactory->addUint16(12);														// var Nr 12 = hopper update flag
    gMessageFactory->addUint8(1);														//
    gMessageFactory->addUint16(13);														// var Nr 12 = hopper resourcelist
    gMessageFactory->addUint32(mHopperList->size());
    gMessageFactory->addUint32(asynContainer->updateCounter+mHopperList->size());

    gMessageFactory->addUint8(3);
    gMessageFactory->addUint16(mHopperList->size());

    asynContainer->updateCounter += mHopperList->size();
    while(it != mHopperList->end())
    {
		gMessageFactory->addUint64((*it)->ResourceID);
        //gMessageFactory->addFloat((*it)->Quantity);
        gMessageFactory->addFloat((float)asynContainer->updateCounter);
        it++;
    }

    Message* fragment = gMessageFactory->EndMessage();

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opDeltasMessage);
    gMessageFactory->addUint64(asynContainer->harvesterID);
    gMessageFactory->addUint32(opHINO);
    gMessageFactory->addUint8(7);
    gMessageFactory->addUint32(fragment->getSize());
    gMessageFactory->addData(fragment->getData(),fragment->getSize());

    fragment->setPendingDelete(true);
    asynContainer->mClient->SendChannelA(gMessageFactory->EndMessage(), asynContainer->mClient->getAccountId(),  CR_Client, 4);

}

//=======================================================================================================================
void ChatMessageLib::sendStructureConditionActiveUpdate(DispatchClient* client, uint64 structureID, uint32 mPlanetID, uint32 condition) const
{
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opISMUpdateStructureCondition);
    gMessageFactory->addUint64(structureID);
    gMessageFactory->addUint32(condition);
    gMessageFactory->addUint32(0);
    Message* newMessage = gMessageFactory->EndMessage();
    //planetID+8 is the zones ID
    client->SendChannelA(newMessage, client->getAccountId(), static_cast<uint8>(mPlanetID)+8, 6);

}
