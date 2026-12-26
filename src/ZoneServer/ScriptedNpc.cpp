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

namespace {
uint64 conversationOf(NPCObject* npc)
{
    return npc->hasInternalAttribute("base_conversation") ? npc->getInternalAttribute<uint32>("base_conversation") : 0;
}
}

bool ScriptedNpc::greet(NPCObject* npc, ActiveConversation* av, PlayerObject* player)
{
    int64_t page = 0;
    if(!gScriptEngine->dotNet().ask(ScriptQuestion::Greeting, {npc->getId(), player->getId(), conversationOf(npc)}, page) || page <= 0)
    {
        return false;
    }
    av->setCurrentPage(static_cast<uint32>(page));
    return av->getCurrentPage() != NULL;
}

void ScriptedNpc::offer(NPCObject* npc, ConversationPage* page, std::vector<ConversationOption*>* offered, PlayerObject* player)
{
    for(ConversationOption* option : page->mOptions)
    {
        int64_t shown = 1;
        if(option->mEvent)
        {
            gScriptEngine->dotNet().ask(ScriptQuestion::Offers, {npc->getId(), player->getId(), conversationOf(npc), option->mEvent}, shown);
        }
        if(shown)
        {
            offered->push_back(option);
        }
    }
}

uint32 ScriptedNpc::answer(NPCObject* npc, ConversationOption* option, PlayerObject* player)
{
    int64_t next = option->mPageLinkId;
    gScriptEngine->dotNet().ask(ScriptQuestion::Answered, {npc->getId(), player->getId(), conversationOf(npc), option->mEvent, option->mPageLinkId}, next);
    return static_cast<uint32>(next);
}

//=============================================================================

bool ScriptedNpc::preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player)
{
    return greet(this, av, player);
}

void ScriptedNpc::filterConversationOptions(ConversationPage* page, std::vector<ConversationOption*>* filteredOptions, PlayerObject* player)
{
    offer(this, page, filteredOptions, player);
}

uint32 ScriptedNpc::handleConversationEvent(ActiveConversation* av, ConversationPage* page, ConversationOption* option, PlayerObject* player)
{
    return answer(this, option, player);
}
