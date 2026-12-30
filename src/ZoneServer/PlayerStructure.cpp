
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

#include "PlayerStructure.h"
#include "GuildManager.h"
#include "HouseObject.h"
#include "StructureManager.h"
#include "PlayerObject.h"
#include "Inventory.h"
#include "CellObject.h"
#include "Bank.h"
#include "UICallback.h"
#include "UIManager.h"
#include "UITransferBox.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"

#include "Common/PlayerNames.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

#include <algorithm>
#include <cstdlib>

#include <cppconn/resultset.h>
//=============================================================================

PlayerStructure::PlayerStructure() : TangibleObject()
{
    mMaxCondition	= 1000;
    mCondition		= 1000;
    mWillRedeed		= false;

    mState			= 0;

    mHousingAdminList.clear();
}

//=============================================================================
//
//
PlayerStructure::~PlayerStructure()
{

}

//=============================================================================
// gets the maintenance paid into the harvester - CAVE we need to query this asynch!
// as we modify the maintenance pool minutely  through the chatserver
uint32 PlayerStructure::getCurrentMaintenance()
{
    if (this->hasAttribute("examine_maintenance"))
    {
        uint32 maintenance = this->getAttribute<uint32>("examine_maintenance");
        return maintenance;
    }

    setCurrentMaintenance(0);
    return 0;
}


//=============================================================================
//
//
void PlayerStructure::setCurrentMaintenance(uint32 maintenance)
{
    if (this->hasAttribute("examine_maintenance"))
    {
        this->setAttribute("examine_maintenance",boost::lexical_cast<std::string>(maintenance));
        return;

    }


    this->addAttribute("examine_maintenance",boost::lexical_cast<std::string>(maintenance));
}

//=============================================================================
// gets the maintenance paid into the harvester - CAVE we need to query this asynch!
// as we modify the maintenance pool minutely  through the chatserver
uint32 PlayerStructure::getCurrentPower()
{
    if (this->hasAttribute("examine_power"))
    {
        uint32 power = this->getAttribute<uint32>("examine_power");
        return power;
    }

    setCurrentPower(0);
    return 0;
}



//=============================================================================
//
//
void PlayerStructure::setCurrentPower(uint32 power)
{
    if (this->hasAttribute("examine_power"))
    {
        this->setAttribute("examine_power",boost::lexical_cast<std::string>(power));
        return;

    }


    this->addAttribute("examine_power",boost::lexical_cast<std::string>(power));

}

//=============================================================================
//
//
bool PlayerStructure::canRedeed()
{
    if(!(this->getCondition() == this->getMaxCondition()))
    {
        setRedeed(false);
        return(false);
    }

    if(!(this->getCurrentMaintenance() >= (this->getMaintenanceRate()*45)))
    {
        setRedeed(false);
        return(false);
    }
    setRedeed(true);
    return true;
}



//=============================================================================
// now we have the maintenance data we can proceed with the delete UI
//
void PlayerStructure::deleteStructureDBDataRead(uint64 playerId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));

    gStructureManager->createNewStructureDestroyBox(player, this, canRedeed());

}


//=============================================================================
// now we have the adminlist we can proceed to display it
//
void PlayerStructure::sendStructureAdminList(uint64 playerId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));

    gMessageLib->sendAdminList(this,player);


}

//=============================================================================
// now we have the adminlist we can proceed to display it
//
void PlayerStructure::sendStructureBanList(uint64 playerId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));

    gMessageLib->sendBanList(this,player);


}

//=============================================================================
// now we have the adminlist we can proceed to display it
//
void PlayerStructure::sendStructureEntryList(uint64 playerId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));

    gMessageLib->sendEntryList(this,player);


}



//=============================================================================
// now we have the hopperlist we can proceed to display it
//
void PlayerStructure::sendStructureHopperList(uint64 playerId)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));

    gMessageLib->sendHopperList(this,player);


}

//=============================================================================
// thats for the transferbox
//

void PlayerStructure::handleUIEvent(BString strCharacterCash, BString strHarvesterCash, UIWindow* window)
{

    PlayerObject* player = window->getOwner();

    if(!player)
    {
        return;
    }

    switch(window->getWindowType())
    {
    case SUI_Window_Deposit_Power:
    {
        // what stays in the inventory is on the left, what goes on the right
        strHarvesterCash.convert(BSTRType_ANSI);
        const int8* amount = strHarvesterCash.getAnsi();
        gStructureManager->depositPower(player, this, amount ? strtoll(amount, NULL, 10) : 0);
    }
    break;

    case SUI_Window_Pay_Maintenance:
    {
        // The window sends what should be in the pool afterwards; it showed what was in it.
        UITransferBox* transferBox = dynamic_cast<UITransferBox*>(window);
        strHarvesterCash.convert(BSTRType_ANSI);
        if(transferBox && strHarvesterCash.getLength())
        {
            gStructureManager->payMaintenance(player, this, static_cast<int64>(atoi(strHarvesterCash.getAnsi())) - transferBox->getRightStart());
        }
    }
    break;

    }
}


//=============================================================================
//

void PlayerStructure::handleUIEvent(uint32 action,int32 element,BString inputStr,UIWindow* window)
{

    PlayerObject* player = window->getOwner();

    // action is zero for ok !!!

    if(!player || (action) || player->isIncapacitated() || player->isDead())
    {
        return;
    }

    // These are the owner's alone, and he can have handed the structure over while the
    // window was open.
    const auto type = window->getWindowType();
    if((type == SUI_Window_Structure_Delete || type == SUI_Window_Structure_Delete_Confirm || type == SUI_Window_Structure_Rename)
        && getOwner() != player->getId())
    {
        if(type == SUI_Window_Structure_Rename)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "rename_must_be_owner"), player);
        }
        else
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "destroy_must_be_owner"), player);
        }
        return;
    }

    switch(window->getWindowType())
    {
    case SUI_Window_Factory_Schematics:
    {
        uint64 ManSchemId = 0;
        //check for use schematic
        BString b = window->getOption3();
        b.convert(BSTRType_ANSI);
        if(strcmp(b.getAnsi(),"false") == 0)
        {
            WindowAsyncContainerCommand* asyncContainer = (WindowAsyncContainerCommand*)window->getAsyncContainer();
            if(!asyncContainer)
            {
                return;
            }
            if(asyncContainer->SortedList.size())
                ManSchemId = asyncContainer->SortedList.at(element);
            else
            {
                SAFE_DELETE(asyncContainer);
                gMessageLib->SendSystemMessage(::common::OutOfBand("manf_station", "schematic_not_added"), player);
                return;
            }

            SAFE_DELETE(asyncContainer);

            StructureAsyncCommand command;
            command.Command = Structure_Command_AddSchem;
            command.PlayerId = player->getId();
            command.StructureId = this->getId();
            command.SchematicId = ManSchemId;

            gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"HOPPER",command);
        }
        else if(strcmp(b.getAnsi(),"true") == 0) //remove schematic pressed
        {

            WindowAsyncContainerCommand* asyncContainer = (WindowAsyncContainerCommand*)window->getAsyncContainer();
            SAFE_DELETE(asyncContainer);

            StructureAsyncCommand command;
            command.Command = Structure_Command_RemoveSchem;
            command.PlayerId = player->getId();
            command.StructureId = this->getId();
            command.SchematicId = ManSchemId;

            gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"HOPPER",command);
        }



    }
    break;

    case SUI_Window_Structure_Status:
    {
        //we want to refresh
        StructureAsyncCommand command;
        command.Command = Structure_Command_ViewStatus;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case SUI_Window_Structure_Sign:
        gStructureManager->changeSign(player, dynamic_cast<HouseObject*>(this), element);
        break;

    case SUI_Window_Structure_Delete:
    {
        gStructureManager->createNewStructureDeleteConfirmBox(player,this );

    }
    break;

    case SUI_Window_Structure_Rename:
    {

        inputStr.convert(BSTRType_ANSI);

        // no answer, or OK on the name the window showed: it keeps its name
        if(!inputStr.getLength() || ::common::NameReference(getNameFile().getAnsi(), getName().getAnsi()) == inputStr.getAnsi())
        {
            return;
        }

        const std::string newName = ::common::CleanName(inputStr.getAnsi(), 68);
        if(inputStr.getLength() > 68 || newName.empty())
        {
            //hmmm no answer - remain as it is?
            gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", "not_valid_name"), player);
            return;

        }

        this->setCustomName(newName.c_str());

        gMessageLib->sendNewHarvesterName(this);

        // A house's sign shows its name: put it up again with the new one,
        // re-reading where it goes (so a changed placement can be tried).
        if(HouseObject* house = dynamic_cast<HouseObject*>(this))
        {
            gStructureManager->reloadHouseSign(house);
        }

        //update db!!!
        // pull the db query


        Database* db = gWorldManager->getDatabase();
        db->executePreparedAsync(0, 0,
            std::string("UPDATE ") + db->galaxy() + ".structures SET structures.name = ? WHERE structures.ID = " + std::to_string(this->getId()),
            {newName});
        

    }
    break;

    case SUI_Window_Structure_Delete_Confirm:
    {
        inputStr.convert(BSTRType_ANSI);
        if(inputStr.getCrc() == this->getCode().getCrc())
        {
            if((this->checkStatesEither(PlayerStructureState_Destroy)))
            {
                //dont start structure destruction more than once
                return;
            }
            this->toggleStateOn(PlayerStructureState_Destroy);

            //delete it
            mTTS.todo		= ttE_Delete;
            mTTS.playerId	= player->getId();
            gStructureManager->addStructureforDestruction(this->getId());
        }
        else
        {
            int8 text[255];
            sprintf(text,"@player_structure:incorrect_destroy_code");
            gUIManager->createNewMessageBox(NULL,"","SWG::ANH",text,player);
        }
        //we need to get the input
    }
    }
}

//=============================================================================
//
//

bool PlayerStructure::hasAdminRights(uint64 id)
{
    ObjectIDList::iterator it = mHousingAdminList.begin();

    while(it != mHousingAdminList.end())
    {
        if((*it) == id)
            return(true);

        ++it;
    }
    return false;
}

//=============================================================================

bool PlayerStructure::hasVendorRights(uint64 id)
{
    return mOwner == id || hasAdminRights(id) || std::find(mHousingVendorList.begin(), mHousingVendorList.end(), id) != mHousingVendorList.end();
}

//=============================================================================

bool PlayerStructure::isBanned(uint64 id)
{
    // by name, or with his guild (migration 349)
    const uint64 guild = gGuildManager->guildIdOf(id);
    return mOwner != id && (std::find(mHousingBanList.begin(), mHousingBanList.end(), id) != mHousingBanList.end()
        || (guild && std::find(mHousingBanList.begin(), mHousingBanList.end(), guild) != mHousingBanList.end()));
}

//=============================================================================

void PlayerStructure::readRights(DatabaseResult* result)
{
    if(!result || !result->getResultSet())
        return;

    mHousingAdminList.clear();
    mHousingVendorList.clear();
    mHousingBanList.clear();
    while(result->getResultSet()->next())
    {
        const uint64 playerId = result->getResultSet()->getUInt64(1);
        const int32 list = result->getResultSet()->getInt(2);
        (list == 1 ? mHousingAdminList : list == 2 ? mHousingVendorList : mHousingBanList).push_back(playerId);
    }
}

//=============================================================================

void PlayerStructure::transferRights(uint64 donor, uint64 recipient)
{
    mHousingAdminList.remove(donor);
    mHousingVendorList.remove(donor);
    if(!hasAdminRights(recipient))
        mHousingAdminList.push_back(recipient);
}
