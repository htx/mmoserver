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

#include "JunkDealer.h"

#include "Conversation.h"
#include "JunkManager.h"
#include "NPC_Enums.h"
#include "PlayerObject.h"

namespace {
// The options' events (conversation_event_types, migration 127).
enum JunkDealerEvent
{
    Event_Sell = 30,
    Event_FirstKit = 31,             // orange rug, blue rug, sculpture, table, gong
    Event_LastKit = 35
};

// The general dealer's answers when there is no kit to have.
enum JunkDealerPage
{
    Page_NoSpace = 10,               // s_5b10c0b9
    Page_HasKit = 11                 // s_3df21ea0
};
}

JunkDealer::JunkDealer() : QuestGiver()
{
    mNpcFamily = NpcFamily_JunkDealer;
}

JunkDealer::~JunkDealer()
{
}

void JunkDealer::filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player)
{
    for (ConversationOption* option : page->mOptions)
    {
        // Selling is offered to somebody with something to sell (swganh
        // wiki, "Junk Dealers").
        if (option->mEvent == Event_Sell && !gJunkManager->hasGoods(player, getId()))
        {
            continue;
        }
        filteredOptions->push_back(option);
    }
}

uint32 JunkDealer::handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player)
{
    if (option->mEvent == Event_Sell)
    {
        gJunkManager->openSale(player, getId());
    }
    else if (option->mEvent >= Event_FirstKit && option->mEvent <= Event_LastKit)
    {
        switch (gJunkManager->giveKit(player, option->mEvent - Event_FirstKit))
        {
        case JunkManager::Kit_NoSpace:
            return Page_NoSpace;
        case JunkManager::Kit_HasOne:
            return Page_HasKit;
        default:
            break;
        }
    }
    return option->mPageLinkId;
}
