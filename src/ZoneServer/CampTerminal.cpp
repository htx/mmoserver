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
#include "CampTerminal.h"
#include "Camp.h"
#include "CampRegion.h"
#include "PlayerObject.h"
#include "ScoutManager.h"
#include "UIManager.h"
#include "ZoneServer/WorldManager.h"
#include "MessageLib/MessageLib.h"


//=============================================================================

CampTerminal::CampTerminal() : Terminal ()
{

}

//=============================================================================

CampTerminal::~CampTerminal()
{
}

//=============================================================================

void CampTerminal::handleObjectMenuSelect(uint8 messageType,Object* srcObject)
{
	PlayerObject* playerObject = dynamic_cast<PlayerObject*>(srcObject);

	if(!playerObject || !playerObject->isConnected() || playerObject->getSamplingState() || playerObject->isIncapacitated() || playerObject->isDead()|| playerObject->states.checkState(CreatureState_Combat))
	{
		return;
	}
	CampRegion* region = gScoutManager->campById(mCampRegionId);
	if(!region)
	{
		return;
	}

	switch(messageType)
	{
	case radId_serverTerminalManagementDestroy:
		if(region->getOwner() == playerObject->getId())
		{
			region->disband();
		}
		break;

	case radId_serverCampAssumeOwnership:
		if(!region->isAbandoned())
		{
			break;
		}
		if(gScoutManager->campOf(playerObject->getId()))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("camp", "sys_already_camping"), playerObject);
		}
		else if(!gScoutManager->mayCamp(playerObject, mKit))
		{
			gMessageLib->SendSystemMessage(::common::OutOfBand("camp", "error_too_big"), playerObject);
		}
		else
		{
			region->assume(playerObject);
		}
		break;

	case radId_serverTerminalManagementStatus:
	{
		mAttributesMenu.clear();
		mAttributesMenu.push_back(("Owner: " + region->getOwnerName()).c_str());

		const uint32 time = static_cast<uint32>(region->getUpTime());
		int8 text[96];
		sprintf(text,"Up-Time: %u hours, %u minutes, and %u seconds", time / 3600, time / 60 % 60, time % 60);
		mAttributesMenu.push_back(text);
		sprintf(text,"Total Visitors: %u", static_cast<uint32>(region->getVisitors()));
		mAttributesMenu.push_back(text);
		sprintf(text,"Current Visitors: %u", static_cast<uint32>(region->getCurrentVisitors()));
		mAttributesMenu.push_back(text);
		sprintf(text,"Heal Modifier: %.2f", region->getRating());
		mAttributesMenu.push_back(text);

		gUIManager->createNewListBox(this,"handleMainMenu","@camp:mnu_status","Below is a summary of the status of this camp.", mAttributesMenu,playerObject,SUI_Window_ListBox);
	}
	break;

	default:
		break;
	}
}

//=============================================================================

void CampTerminal::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    RadialMenu* radial = new RadialMenu();

    radial->addItem(1,0,radId_examine,radAction_Default);
    radial->addItem(2,0,radId_serverTerminalManagementStatus,radAction_ObjCallback,"@camp:mnu_status");

    const CampRegion* region = gScoutManager->campById(mCampRegionId);
    if(region && region->isAbandoned())
    {
        radial->addItem(3,0,radId_serverCampAssumeOwnership,radAction_ObjCallback,"@camp:mnu_assume_ownership");
    }
    else if(region && region->getOwner() == creatureObject->getId())
    {
        radial->addItem(3,0,radId_serverTerminalManagementDestroy,radAction_ObjCallback,"@camp:mnu_disband");
    }

    mRadialMenu = RadialMenuPtr(radial);
}

//=============================================================================
