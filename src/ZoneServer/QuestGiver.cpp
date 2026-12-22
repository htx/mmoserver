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

#include "QuestGiver.h"
#include "ActiveConversation.h"
#include "Conversation.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "Tutorial.h"
#include "WorldManager.h"
#include "WorldConfig.h"
#include "MessageLib/MessageLib.h"

//=============================================================================

QuestGiver::QuestGiver() : NPCObject()
{
    mNpcFamily	= NpcFamily_QuestGiver;

    mRadialMenu = RadialMenuPtr(new RadialMenu());

    mRadialMenu->addItem(1,0,radId_converseStart,radAction_Default);
    mRadialMenu->addItem(2,0,radId_examine,radAction_Default);
}

//=============================================================================

QuestGiver::~QuestGiver()
{
}

//=============================================================================

void QuestGiver::filterConversationOptions(ConversationPage* page,std::vector<ConversationOption*>* filteredOptions,PlayerObject* player)
{
    std::vector<ConversationOption*>::iterator optionIt = page->mOptions.begin();

    // gLogger->log(LogManager::DEBUG,"QuestGiver::filterConversationOptions: page->mId = %u",page->mId);
    switch(page->mId)
    {

        // By default, don't filter.
    case 0:
    default:
    {
        // gLogger->log(LogManager::DEBUG,"Trainer::filterConversationOptions: default");
        while(optionIt != page->mOptions.end())
        {
            // gLogger->log(LogManager::DEBUG,"Trainer::filterConversationOptions: pushed something");
            filteredOptions->push_back(*optionIt);
            ++optionIt;
        }
    }
    break;
    }
}

//=============================================================================


void QuestGiver::postProcessfilterConversation(ActiveConversation* av,ConversationPage* page,PlayerObject* player)
{

}

//=============================================================================

bool QuestGiver::preProcessfilterConversation(ActiveConversation* av, Conversation* conversation, PlayerObject* player)
{
    return true;
}

//=============================================================================

void QuestGiver::prepareConversation(PlayerObject* player)
{
    // Let's turn to the player asking for my attention.
    faceObject(player);

    // send out position updates to known players
    // @TODO This should not be a part of the Object's responsibility
    //  since in theory simulation objects shouldn't know about the methods
    //  used to transport data. Consider abstracting this into a layer similar
    //  to the one proposed for deltas.
    this->setInMoveCount(this->getInMoveCount() + 1);

    if (!gWorldConfig->isInstance())
    {
        if (this->getParentId())
        {
            // We are inside a cell.
            gMessageLib->sendDataTransformWithParent053(this);
            gMessageLib->sendUpdateTransformMessageWithParent(this);
        }
        else
        {
            gMessageLib->sendDataTransform053(this);
            gMessageLib->sendUpdateTransformMessage(this);
        }
    }
    else
    {
        if (this->getParentId())
        {
            // We are inside a cell.
            gMessageLib->sendDataTransformWithParent(this, player);
            gMessageLib->sendUpdateTransformMessageWithParent(this, player);
        }
        else
        {
            gMessageLib->sendDataTransform(this, player);
            gMessageLib->sendUpdateTransformMessage(this, player);
        }
    }
    // gLogger->log(LogManager::DEBUG,"%f %f %f %f", this->mDirection.x, this->mDirection.y, this->mDirection.z, this->mDirection.w);

    setLastConversationTarget(player->getId());

    // Start the conversation timeout in case we disconnect.
    gWorldManager->addNpcConversation(300000, this);	// Trainer will restore it's facing after 5 min.
}


//=============================================================================

void QuestGiver::stopConversation(PlayerObject* player)
{
    if (player)
    {
        if (player->getId() == getLastConversationTarget())
        {
            gWorldManager->addNpcConversation(15000, this);	// NPC will restore it's facing 15 seconds after finished conversation.
        }
        else if (gWorldConfig->isInstance())
        {
            if (player->getGroupId())
            {
                if (PlayerObject* lastPlayer = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(getLastConversationTarget())))
                {
                    if (lastPlayer->getGroupId() != player->getGroupId())
                    {
                        // Last target was not in my group (so it's another instance).
                        gWorldManager->addNpcConversation(15000, this);	// NPC will restore it's facing 15 seconds after finished conversation.
                    }
                }
            }
            else
            {
                // We are alone in the instance.
                gWorldManager->addNpcConversation(15000, this);	// NPC will restore it's facing 15 seconds after finished conversation.
            }
        }
    }
}

//=============================================================================

void QuestGiver::restorePosition(PlayerObject* player)
{
    restoreDefaultDirection();

    // send out position updates to known players
    this->setInMoveCount(this->getInMoveCount() + 1);

    if (!gWorldConfig->isInstance())
    {
        if (this->getParentId())
        {
            // We are inside a cell.
            gMessageLib->sendDataTransformWithParent053(this);
            gMessageLib->sendUpdateTransformMessageWithParent(this);
        }
        else
        {
            gMessageLib->sendDataTransform053(this);
            gMessageLib->sendUpdateTransformMessage(this);
        }
    }
    else
    {
        // Le't see if player still around.
        if (player->isConnected())
        {
            if (this->getParentId())
            {
                // We are inside a cell.
                gMessageLib->sendDataTransformWithParent(this, player);
                gMessageLib->sendUpdateTransformMessageWithParent(this, player);
            }
            else
            {
                gMessageLib->sendDataTransform(this, player);
                gMessageLib->sendUpdateTransformMessage(this, player);
            }
        }
    }
}

// Return pageLink for next conversation.
uint32 QuestGiver::handleConversationEvent(ActiveConversation* av,ConversationPage* page,ConversationOption* option,PlayerObject* player)
{
    return page->mId;
}


