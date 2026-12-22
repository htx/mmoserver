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

#include "ScriptedNpc.h"

#include "ActiveConversation.h"
#include "Conversation.h"
#include "NPC_Enums.h"
#include "PlayerObject.h"
#include "ScriptEngine/ScriptEngine.h"

ScriptedNpc::ScriptedNpc() : QuestGiver()
{
    mNpcFamily = NpcFamily_Scripted;
}

uint64 ScriptedNpc::_conversation()
{
    return hasInternalAttribute("base_conversation") ? getInternalAttribute<uint32>("base_conversation") : 0;
}

bool ScriptedNpc::preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player)
{
    int64_t page = 0;
    if(!gScriptEngine->dotNet().ask(ScriptQuestion::Greeting, {getId(), player->getId(), _conversation()}, page) || page <= 0)
    {
        return false;
    }
    av->setCurrentPage(static_cast<uint32>(page));
    return av->getCurrentPage() != NULL;
}

void ScriptedNpc::filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player)
{
    for(ConversationOption* option : page->mOptions)
    {
        int64_t shown = 1;
        if(option->mEvent)
        {
            gScriptEngine->dotNet().ask(ScriptQuestion::Offers, {getId(), player->getId(), _conversation(), option->mEvent}, shown);
        }
        if(shown)
        {
            filteredOptions->push_back(option);
        }
    }
}

uint32 ScriptedNpc::handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player)
{
    int64_t next = option->mPageLinkId;
    gScriptEngine->dotNet().ask(ScriptQuestion::Answered, {getId(), player->getId(), _conversation(), option->mEvent, option->mPageLinkId}, next);
    return static_cast<uint32>(next);
}
