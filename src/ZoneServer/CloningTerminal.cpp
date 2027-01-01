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

#include "CloningTerminal.h"
#include "Bank.h"
#include "Item.h"
#include "NewcomerPapers.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "TreasuryManager.h"
#include "ZoneServer/Tutorial.h"
#include "UIManager.h"
#include "ZoneServer/WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"

#include "DatabaseManager/Database.h"
#include "ScriptEngine/ScriptEngine.h"


const int32 kCloningCost = 1000;

namespace {
// The window that asks for the newcomer's release, not for credits.
const char* const kPaperQuestion = "cloneWithRelease";
}

//=============================================================================

CloningTerminal::CloningTerminal() : Terminal()
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());

    // any object with callbacks needs to handle those (received with menuselect messages) !
    mRadialMenu->addItem(1,0,radId_itemUse,radAction_ObjCallback);
    mRadialMenu->addItem(2,0,radId_examine,radAction_Default);
}

//=============================================================================

CloningTerminal::~CloningTerminal()
{
}

//=============================================================================

void CloningTerminal::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{
    PlayerObject* playerObject = (PlayerObject*)srcObject;

    switch(messageType)
    {
    case radId_itemUse:
    {
        if (playerObject)
        {
            if (playerObject->isConnected())
            {
                if (gWorldConfig->isTutorial())
                {
                    if (this->getParentId() && gWorldManager->getObjectById(this->getParentId())->getParentId())
                    {
                        // We are located inside a building.

                        _bind(playerObject);

                        gScriptEngine->raiseEvent(ScriptEvent("clone_saved", getId(), playerObject->getId()));
                    }
                }
                else
                {
                    _ask(playerObject, gPapers.find(playerObject, NewcomerPapers::Paper_Cloning) != NULL);
                }
            }
        }
    }
    break;

    default:
        break;
    }
}


//=============================================================================

void CloningTerminal::_ask(PlayerObject* player, bool withPaper)
{
    gUIManager->createNewMessageBox(this, withPaper ? kPaperQuestion : "", withPaper ? "@base_player:clone_confirm_coupon_title" : "@base_player:clone_confirm_title",
        withPaper ? "@base_player:clone_confirm_coupon_prompt" : "@base_player:clone_confirm_prompt", player, SUI_Window_MessageBox, SUI_MB_OKCANCEL);
}

// Here he is cloned from now on.
void CloningTerminal::_bind(PlayerObject* player)
{
    // It's a terminal in a cell in a building...
    player->setPreDesignatedCloningFacilityId(gWorldManager->getObjectById(this->getParentId())->getParentId());
    player->setBindPlanet((uint8)gWorldManager->getZoneId());
    player->setBindCoords(gWorldManager->getObjectById(player->getPreDesignatedCloningFacilityId())->mPosition);

    Database* db = gWorldManager->getDatabase();
    db->executeProcedureAsync(NULL, NULL, "CALL %s.sp_CharacterCreateClone(%" PRIu64 ",%" PRIu64 ")", db->galaxy(), player->getId(), player->getPreDesignatedCloningFacilityId());

    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "clone_success"), player);
}

//=============================================================================


// void CloningTerminal::handleUIEvent(BString strInventoryCash, string strBankCash, UIWindow* window)
void CloningTerminal::handleUIEvent(uint32 action,int32 element,BString inputStr,UIWindow* window)
{
    if(window == NULL)
    {
        return;
    }

    PlayerObject* playerObject = window->getOwner(); // window owner

    if(playerObject == NULL || !playerObject->isConnected() || playerObject->getSamplingState() || playerObject->isIncapacitated() || playerObject->isDead() || playerObject->states.checkState(CreatureState_Combat))
    {
        return;
    }

    if (gPlayerCities->refuses(playerObject, this))
    {
        return;
    }

    if (this->getParentId() && gWorldManager->getObjectById(this->getParentId())->getParentId())
    {
        // We are located inside a building.

        const bool withPaper = window->getEventStr() == kPaperQuestion;
        if (action == 1 && withPaper)
        {
            _ask(playerObject, false);
        }
        else if (action != 1)
        {
            // This is the OK.  (action == 0)
            if (withPaper)
            {
                Item* paper = gPapers.find(playerObject, NewcomerPapers::Paper_Cloning);
                if (paper)
                {
                    gPapers.useUp(paper);
                    _bind(playerObject);
                }
                else
                {
                    _ask(playerObject, false);		// he has parted with it meanwhile
                }
                return;
            }

            int32 creditsAtBank = (dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank))->credits());

            // "The cost of clone insurance in a city with the 'Clone Lab' specialization is reduced by 20%."
            const int32 cloningCost = kCloningCost - kCloningCost * gPlayerCities->bonus(playerObject, "cloning", "bonus_cloning") / 100;
            if (creditsAtBank < cloningCost)
            {
                if (creditsAtBank == cloningCost - 1)
                {
                    // nsf_clone1       You lack the 1 additional credit required to cover the cost of cloning.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "nsf_clone1"), playerObject);
                }
                else
                {
                    // You lack the %DI additional credits required to cover the cost of cloning.
                    gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "nsf_clone", 0, 0, 0, cloningCost - creditsAtBank, 0.0f), playerObject);
                }
            }
            else if ((dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank))->updateCredits(-cloningCost)))
            {
                // The credits is drawn from the player bank.
                // System message: You successfully make a payment of %DI credits to %TO.
                ::common::ProsePackage prose("base_player", "prose_pay_acct_success");
                prose.to_stf_file = "terminal_name";
                prose.to_stf_label = "terminal_cloning";
                prose.di_integer = cloningCost;

                gMessageLib->SendSystemMessage(::common::OutOfBand(prose), playerObject);

                _bind(playerObject);
            }
            else
            {
                // This is a system error.
                // The player had no credits in his/her bank.

                // You lack the bank funds to complete this transaction request
                gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "insufficient_funds_bank"), playerObject);
            }
        }
    }
}
//=============================================================================
