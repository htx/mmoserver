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

#include "FillerNPC.h"
#include "Tutorial.h"
#include "Conversation.h"
#include "PlayerObject.h"
#include "WorldConfig.h"
#include "WorldManager.h"

#include "Utils/rand.h"
#include "MessageLib/MessageLib.h"


static const uint64	tutorialPlayersPeriodUpdateTime = 5000;		// 5000ms

//=============================================================================

FillerNPC::FillerNPC() : NPCObject()
{
    mNpcFamily	= NpcFamily_Filler;

    mRadialMenu = RadialMenuPtr(new RadialMenu());

    mRadialMenu->addItem(1,0,radId_converseStart,radAction_Default);
    mRadialMenu->addItem(2,0,radId_examine,radAction_Default);
}

//=============================================================================

FillerNPC::~FillerNPC()
{
}

//=============================================================================

void FillerNPC::filterConversationOptions(ConversationPage* page,std::vector<ConversationOption*>* filteredOptions,PlayerObject* player)
{
    // no filtering for now
    std::vector<ConversationOption*>::iterator optionIt = page->mOptions.begin();

    while(optionIt != page->mOptions.end())
    {
        filteredOptions->push_back(*optionIt);
        ++optionIt;
    }
}

//=============================================================================

void FillerNPC::postProcessfilterConversation(ActiveConversation* av,ConversationPage* page,PlayerObject* player)
{

}

//=============================================================================

bool FillerNPC::preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player)
{
    return false;
}
