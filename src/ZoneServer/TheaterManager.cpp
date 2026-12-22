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

#include "TheaterManager.h"

#include "ActiveConversation.h"
#include "Conversation.h"
#include "CrowdPleaser.h"
#include "NPC_Enums.h"
#include "PlayerObject.h"

namespace {
// The answers' events (conversation_event_types, migration 128).
enum TheaterManagerEvent
{
    Event_Music = 40,
    Event_Dance = 41,
    Event_Audition = 42,
    Event_Promote = 43,
    Event_Show = 44,
    Event_Another = 45,
    Event_OtherArt = 46
};
}

TheaterManager::TheaterManager() : QuestGiver()
{
    mNpcFamily = NpcFamily_TheaterManager;
}

TheaterManager::~TheaterManager()
{
}

bool TheaterManager::preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player)
{
    av->setCurrentPage(gCrowdPleaser->greeting(player, this));
    return av->getCurrentPage() != NULL;
}

void TheaterManager::filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player)
{
    for (ConversationOption* option : page->mOptions)
    {
        if ((option->mEvent == Event_Music && !gCrowdPleaser->knowsArt(player, CrowdPleaser::Art_Music))
            || (option->mEvent == Event_Dance && !gCrowdPleaser->knowsArt(player, CrowdPleaser::Art_Dance)))
        {
            continue;
        }
        filteredOptions->push_back(option);
    }
}

uint32 TheaterManager::handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player)
{
    switch (option->mEvent)
    {
    case Event_Music:
        gCrowdPleaser->choose(player, CrowdPleaser::Art_Music);
        break;
    case Event_Dance:
        gCrowdPleaser->choose(player, CrowdPleaser::Art_Dance);
        break;
    case Event_Audition:
        return gCrowdPleaser->startAudition(player, this, option->mPageLinkId);
    case Event_Promote:
        gCrowdPleaser->startPromotion(player);
        break;
    case Event_Show:
        return gCrowdPleaser->startShow(player, this, option->mPageLinkId);
    case Event_Another:
        return gCrowdPleaser->another(player);
    case Event_OtherArt:
        gCrowdPleaser->chooseOther(player);
        break;
    default:
        break;
    }
    return option->mPageLinkId;
}
