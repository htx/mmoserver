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
#include "PlayerStructureTerminal.h"
#include "DroidManager.h"
#include "PlayerStructure.h"

#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "TangibleObject.h"
#include "HouseObject.h"

#include "UIManager.h"
#include "VendorManager.h"
#include "AccessFees.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"



//=============================================================================

PlayerStructureTerminal::PlayerStructureTerminal() : Terminal()
{
    mStructure = 0;
    setStatic(true);


}

void PlayerStructureTerminal::prepareCustomRadialMenu(CreatureObject* player, uint8 itemCount)
{
    RadialMenuPtr radial(new RadialMenu());

    // any object with callbacks needs to handle those (received with menuselect messages) !
    radial->addItem(1,0,radId_examine,radAction_Default,"");
    radial->addItem(2,0,radId_serverTerminalManagement,radAction_ObjCallback,"@player_structure:management");
    radial->addItem(3,0,radId_serverTerminalPermissions,radAction_ObjCallback, "@player_structure:permissions");

    //test if the caller is on the permission list

    //radial->addItem(4,2,radId_serverTerminalManagementDestroy,radAction_ObjCallback,"@player_structure:permission_destroy ");//destroy

    HouseObject* house = dynamic_cast<HouseObject*>(gWorldManager->getObjectById(this->getStructure()));
    if(const common::CityStructureKind* civic = gPlayerCities->civicKind(house))
    {
        // "It only has a destroy structure option" (Advanced Guide to Player Cities); the status, and a garden's name (swganh wiki)
        radial.reset(new RadialMenu());
        radial->addItem(1,0,radId_examine,radAction_Default,"");
        radial->addItem(2,0,radId_serverTerminalManagement,radAction_ObjCallback,"@player_structure:management");
        radial->addItem(3,2,radId_serverTerminalManagementStatus,radAction_ObjCallback,"@player_structure:management_status");
        if(house->getOwner() == player->getId())
        {
            radial->addItem(4,2,radId_serverTerminalManagementDestroy,radAction_ObjCallback,"@player_structure:permission_destroy ");
            if(civic->kind.find("garden") != std::string::npos)
            {
                radial->addItem(5,2,radId_setName,radAction_ObjCallback,"@player_structure:management_name_structure");
            }
        }
    }
    else if(house)
    {
        radial->addItem(4,2,radId_serverTerminalManagementDestroy,radAction_ObjCallback,"@player_structure:permission_destroy ");//destroy
        radial->addItem(5,2,radId_serverTerminalManagementStatus,radAction_ObjCallback,"@player_structure:management_status");
        radial->addItem(6,2,radId_serverTerminalManagementPay,radAction_ObjCallback,"@player_structure:management_pay");
        radial->addItem(7,2,radId_serverTerminalManagementPrivacy,radAction_ObjCallback,"@player_structure:management_privacy");
        radial->addItem(8,2,radId_setName,radAction_ObjCallback,"@player_structure:management_name_structure");

        radial->addItem(9,3,radId_serverTerminalPermissionsAdmin,radAction_ObjCallback,"@player_structure:permission_admin");
        radial->addItem(10,3,radId_serverTerminalPermissionsBanned,radAction_ObjCallback,"@player_structure:permission_banned");
        radial->addItem(11,3,radId_serverTerminalPermissionsEnter,radAction_ObjCallback,"@player_structure:permission_enter");
        radial->addItem(12,3,radId_serverTerminalPermissionVendor,radAction_ObjCallback,"@player_structure:permission_vendor");

        PlayerObject* visitor = dynamic_cast<PlayerObject*>(player);
        if(visitor && gVendorManager->mayCreate(visitor, house))
        {
            radial->addItem(13,2,radId_serverTerminalCreateVendor,radAction_ObjCallback,"@player_structure:create_vendor");
        }
        if(house->getOwner() == player->getId())
        {
            radial->addItem(16,2,radId_serverTerminalManagementResidence,radAction_ObjCallback,"@player_structure:management_residence");
        }
        radial->addItem(14,2,radId_serverMenu10,radAction_ObjCallback,"@player_structure:map_vendors");
        radial->addItem(15,2,radId_serverMenu9,radAction_ObjCallback,"@player_structure:assign_droid");
        if(visitor)
        {
            uint8 next = gAccessFees->addToMenu(radial.get(), 17, 2, visitor, house);
            if(gStructureManager->mayChangeSign(visitor, house))
            {
                radial->addItem(next,2,radId_serverMenu7,radAction_ObjCallback,"@player_structure:management_change_sign");
            }
        }
    }

    mRadialMenu = radial;

}

//=============================================================================

PlayerStructureTerminal::~PlayerStructureTerminal()
{

}

//=============================================================================

void PlayerStructureTerminal::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{
    PlayerObject* player = (PlayerObject*)srcObject;

    if ((!player) ||(!player->isConnected()))
    {
        return;
    }

    PlayerStructure* structure = dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(this->getStructure()));
    //this->getStructure()->toggleStateOn(PlayerStructureState_StartDestruction);
    if(!structure)
    {
        assert(false&&"PlayerStructureTerminal::handleObjectMenuSelect:: Panik!!! No structure");
        return;
    }

    switch(messageType)
    {
    case radId_serverTerminalPermissionsBanned:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PermissionBan;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);
    }
    break;

    case radId_serverTerminalPermissionsEnter:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PermissionEntry;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);
    }
    break;

    case radId_serverTerminalPermissionsAdmin:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PermissionAdmin;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);
    }
    break;

    case radId_serverTerminalPermissionVendor:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PermissionVendor;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);
    }
    break;

    case radId_serverTerminalManagementPrivacy:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_Privacy;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);
    }
    break;

    case radId_serverTerminalManagementDestroy:
    {
        //one of the following states set???
        if((structure->checkStatesEither(PlayerStructureState_Destroy)))
        {
            //dont start structure destruction more than once
            return;
        }

        StructureAsyncCommand command;
        command.Command = Structure_Command_Destroy;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_serverTerminalManagementStatus:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_ViewStatus;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);


    }
    break;

    case radId_setName:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_RenameStructure;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);
    }
    break;

    case radId_serverTerminalManagementPay:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PayMaintenance;
        command.PlayerId = player->getId();
        command.StructureId = this->getStructure();

        gStructureManager->checkNameOnPermissionList(this->getStructure(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_serverTerminalManagementResidence:
        gPlayerCities->declareResidence(player, dynamic_cast<HouseObject*>(structure));
        break;

    case radId_serverTerminalCreateVendor:
        gVendorManager->startCreation(player, this);
        break;

    case radId_serverMenu9:
        gDroidManager->assignTo(player, dynamic_cast<PlayerStructure*>(gWorldManager->getObjectById(this->getStructure())));
        break;

    case radId_serverMenu8:
        gAccessFees->menuChosen(player, dynamic_cast<HouseObject*>(structure));
        break;

    case radId_serverMenu7:
        gStructureManager->askSign(player, dynamic_cast<HouseObject*>(structure));
        break;

    // his own vendors, wherever they stand
    case radId_serverMenu10:
        gVendorManager->showList(player, this);
        break;

    default:
        break;
    }

}


//=============================================================================

void PlayerStructureTerminal::handleUIEvent(uint32 action,int32 element,BString inputStr,UIWindow* window)
{
    // gLogger->log(LogManager::DEBUG,"InsuranceTerminal::handleUIEvent You are here!",MSG_NORMAL);

    if(window == NULL)
    {
        return;
    }

    PlayerObject* playerObject = window->getOwner(); // window owner

    if(playerObject == NULL || !playerObject->isConnected() || playerObject->getSamplingState() || playerObject->isIncapacitated() || playerObject->isDead())
    {
        return;
    }
    /*
    switch(window->getWindowType())
    {







    	default:
    	{
    	}
    	break;
    }
     */
    // gLogger->log(LogManager::DEBUG,"CloningTerminal::handleUIEvent You sure handled this UI-event!, Action = %d", action);
}
