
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
#include "ObjectFactory.h"
#include "DroidManager.h"
#include "HarvesterObject.h"
#include "PlayerObject.h"
#include "StructureManager.h"
#include "UIManager.h"

#include "MessageLib/MessageLib.h"

//=============================================================================

HarvesterObject::HarvesterObject() : PlayerStructure()
{
    mType = ObjType_Structure;
    mCurrentExtractionRate = 0.0;

}

//=============================================================================

HarvesterObject::~HarvesterObject()
{

}



//=============================================================================
// gets the spec extractionrate
bool HarvesterObject::checkResourceList(uint64 id)
{

    HResourceList::iterator it = mResourceList.begin();
    while (it != mResourceList.end())
    {
        if((*it).first == id)
        {
            return true;
        }
        it++;
    }
    return false;

}


//=============================================================================
// gets the spec extractionrate: the structure's own, in units per minute at a
// concentration of 100%. Generators have one too. The database harvests by what
// _selectResource makes of it.

float HarvesterObject::getSpecExtraction()
{
    if(this->hasInternalAttribute("examine_extractionrate"))
        return this->getInternalAttribute<float>("examine_extractionrate");

    // only without migration 139: every structure has a rate since then
    return 3.0f;
}

//=============================================================================
// gets the spec hoppersize: the structure's own, at which the database stops it

float HarvesterObject::getHopperSize()
{
    if(this->hasInternalAttribute("examine_hoppersize"))
        return this->getInternalAttribute<float>("examine_hoppersize");

    return 3000.0f;
}

//=============================================================================
// gets the current hoppersize

float HarvesterObject::getCurrentHopperSize()
{
    float resourceAmount = 0.0;
    //count all the resource data
    HResourceList::iterator it = mResourceList.begin();
    while (it != mResourceList.end())
    {
        resourceAmount += (*it).second;
        it++;

    }
    return   (resourceAmount);

}

//=============================================================================
//handles the radial selection

void HarvesterObject::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if(!player)
    {
        return;
    }

    switch(messageType)
    {
    case radId_serverMenu9:
        gDroidManager->assignTo(player, this);
        break;

    case radId_StructureStatus:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_ViewStatus;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_depositPower:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_DepositPower;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_payMaintenance:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PayMaintenance;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_serverTerminalManagementDestroy:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_Destroy;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;
    case radId_serverTerminalPermissionsAdmin:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PermissionAdmin;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_serverTerminalPermissionsHopper:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_PermissionHopper;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);

    }
    break;

    case radId_setName:
    {

        StructureAsyncCommand command;
        command.Command = Structure_Command_RenameStructure;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"ADMIN",command);


    }
    break;

    case radId_operateHarvester:
    {
        StructureAsyncCommand command;
        command.Command = Structure_Command_OperateHarvester;
        command.PlayerId = player->getId();
        command.StructureId = this->getId();

        gStructureManager->checkNameOnPermissionList(this->getId(),player->getId(),player->getFirstName().getAnsi(),"HOPPER",command);

    }
    break;

    }
}

//=============================================================================
// prepares the custom radial for our harvester
void HarvesterObject::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(creatureObject);
    if(!player)
    {
        return;
    }

    RadialMenu* radial	= new RadialMenu();

    //radId_serverHouseManage
    radial->addItem(1,0,radId_examine,radAction_Default,"");
    radial->addItem(2,0,radId_serverHarvesterManage,radAction_ObjCallback,"Structure Management");
    radial->addItem(3,0,radId_serverTerminalManagement,radAction_ObjCallback,"Structure Permissions");

    radial->addItem(4,2,radId_serverTerminalManagementDestroy,radAction_ObjCallback,"Destroy Structure");//destroy
    radial->addItem(5,2,radId_StructureStatus,radAction_ObjCallback,"Status");//destroy
    radial->addItem(6,2,radId_payMaintenance,radAction_ObjCallback,"Pay Maintenance");//destroy
    radial->addItem(7,2,radId_setName,radAction_ObjCallback,"Set Name");//destroy
    radial->addItem(8,2,radId_operateHarvester,radAction_ObjCallback,"Operate Harvester");//destroy


    //generators dont need power
    uint32 type = this->getHarvesterFamily();
    if((type != 41)&&(type != 42)&&(type != 43))
        radial->addItem(9,2,radId_depositPower,radAction_ObjCallback,"Deposit Power");//destroy


    radial->addItem(12,2,radId_serverMenu9,radAction_ObjCallback,"@player_structure:assign_droid");
    radial->addItem(10,3,radId_serverTerminalPermissionsAdmin,radAction_ObjCallback,"Admin List");//destroy
    radial->addItem(11,3,radId_serverTerminalPermissionsHopper,radAction_ObjCallback,"Hopper List");//destroy



    RadialMenuPtr radialPtr(radial);
    mRadialMenu = radialPtr;
}

