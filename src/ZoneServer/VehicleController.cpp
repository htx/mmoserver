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

#include "VehicleController.h"
#include "Companions.h"
#include "CreatureObject.h"
#include "IntangibleObject.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "MountObject.h"
#include "Heightmap.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"


//very temp
unsigned char Swoop_Customization[99] =	{ 0x61, 0x00, 0x02, 0x11, 0xC3, //customization data
                                        0x9D, 0x28, 0xC3, 0xBF, 0x01, 0xC3, 0x9E, 0xC3, 0x8D, 0xC3, 0xBF, 0x01,
                                        0xC3, 0xA2, 0x1E, 0xC3, 0xBF, 0x01, 0xC3, 0x9B, 0x1D, 0xC3, 0xBF, 0x01,
                                        0xC3, 0x98, 0x2D, 0xC3,	0xBF, 0x01, 0xC3, 0x9A, 0x63, 0xC3, 0xBF, 0x01,
                                        0xC3, 0x99, 0x05, 0xC3, 0xBF, 0x01, 0xC3, 0xA1, 0x19, 0xC3, 0xBF, 0x01,
                                        0xC3, 0xA0, 0x14, 0xC3, 0xBF, 0x01, 0xC3, 0x9F, 0x05, 0xC3, 0xBF, 0x01,
                                        0xC3, 0x9C, 0x46, 0xC3, 0xBF, 0x01, 0xC3, 0x95, 0x19, 0xC3, 0xBF, 0x01,
                                        0x01, 0x04, 0xC3, 0x96, 0x67, 0xC3, 0xBF, 0x01, 0x22, 0x11, 0xC3, 0x97,
                                        0xC3, 0x9B, 0xC3, 0xBF, 0x01, 0x02, 0x11, 0xC3, 0xBF, 0x03
                                        };


VehicleController::VehicleController()
    : IntangibleObject()
    , owner_(0)
    , body_(0)
    , flat_acceleration_(0)
    , hit_point_loss_(0)
    , incline_acceleration_(0) {

    // Over-ride base settings.
    mType       = ObjType_Intangible;
    mItnoGroup  = ItnoGroup_Vehicle;
    mName       = L"";
}

VehicleController::~VehicleController() {
    if (body_)	{
        gWorldManager->destroyObject(body_);
    }
}

//=============================================================================
//handles the radial selection

void VehicleController::handleObjectMenuSelect(uint8_t message_type, Object* source_object) {

    // Whatever else a client sends is nothing for it.
    if(dynamic_cast<PlayerObject*>(source_object) == owner_ && owner_ && (message_type == radId_vehicleGenerate || message_type == radId_vehicleStore)) {
        // If a body for the vehicle exists then store it, if it doesn't then call it.
        if (body_) {
            Store();
        } else {
            Call();
        }
    }
}

//=============================================================================
//handles the radial selection
void VehicleController::prepareCustomRadialMenu(CreatureObject* creature, uint8_t item_count) {

	mRadialMenu = std::make_shared<RadialMenu>();

    mRadialMenu->addItem(1, 0, body_ ? radId_vehicleStore : radId_vehicleGenerate, radAction_ObjCallback, body_ ? "@pet/pet_menu:menu_store" : "@pet/pet_menu:menu_call");
    mRadialMenu->addItem(2, 0, radId_itemDestroy, radAction_Default);
    mRadialMenu->addItem(3, 0, radId_examine, radAction_Default);
}


//===============================================================================================
//spawns the physical body (CreatureObject)

void VehicleController::Call() {
    const uint64 id = getId();
    gCompanions.call(owner_, id, Companions::Kind_Vehicle, [id] (PlayerObject* player) -> std::string {
        // One vehicle or mount at a time.
        return player->getMount() || gPetManager->hasMountOut(player->getId()) ? "at_max" : "";
    }, [id] (PlayerObject* player) {
        VehicleController* vehicle = dynamic_cast<VehicleController*>(gWorldManager->getObjectById(id));
        if (vehicle && vehicle->owner() == player) {
            vehicle->Arrive();
        }
    });
}

void VehicleController::Arrive() {
    if (body_ || owner_->getMount() || !owner_->isConnected() || owner_->isDead() || owner_->isIncapacitated() || owner_->getParentId()) {
        return;
    }

    body_ = new MountObject();

    BString cust;
    cust.initRawBSTR((int8*)Swoop_Customization, BSTRType_ANSI);
    body_->setCustomizationStr(cust.getAnsi());
    body_->setCreoGroup(CreoGroup_Vehicle);
    body_->setTypeOptions(0x1080);
    body_->setMoodId(0);
    body_->setCL(0);

    body_->setId(mId + 1);	// Vehicles are created by the VehicleControllerFactory with +2 step for IDs

    body_->set_controller(this->getId());

    body_->set_owner(owner_->getId());
    body_->setParentId(0);
    body_->setModelString(mPhysicalModel);
    body_->setSpeciesGroup(mNameFile.getAnsi());
    body_->setSpeciesString(mName.getAnsi());
    body_->states.setPosture(0);
    body_->setScale(1.0f);


    std::string con = this->getAttribute<std::string>("condition");
    body_->getHam()->setPropertyValue(HamBar_Health, HamProperty_CurrentHitpoints,atoi(con.substr(0,con.find_first_of("/")).c_str()));
    body_->getHam()->setPropertyValue(HamBar_Health, HamProperty_MaxHitpoints,atoi(con.substr(con.find_first_of("/")+1,con.find_first_of("/")).c_str()));

    owner_->setMount(body_);
    owner_->setMounted(false);
    owner_->setMountCalled(false);

    // Set default direction and position for the body.
    body_->mDirection = owner_->mDirection;
    body_->mPosition  = owner_->mPosition;

    // Move it forward 2 meters
    body_->moveForward(2);

    // And drop it a little below the terrain to allow the client to normalize it.
    //body_->mPosition.y = Heightmap::getSingletonPtr()->getHeight(body_->mPosition.x, body_->mPosition.z) - 0.3f;
    //TODO: Remove this patch when heightmaps are corrected!
    if(owner_) {
        float hmapHighest = Heightmap::getSingletonPtr()->getHeight(body_->mPosition.x, body_->mPosition.z) - 0.3f;
        body_->mPosition.y = gHeightmap->compensateForInvalidHeightmap(hmapHighest, body_->mPosition.y, (float)10.0);
        if(hmapHighest != body_->mPosition.y) {
            DLOG(INFO) << " VehicleController::Call: PlayerID("<<owner_->getId() << ") calling vehicle... Heightmap found inconsistent, compensated height.";
        }
    }//end TODO

    // Finally rotate it perpendicular to the player.
    body_->rotateRight(90.0f);

    // add to world
    if(!gWorldManager->addObject(body_)) {
		DLOG(INFO) << "void Vehicle::call() creating vehicle with id "<<body_->getId()<<" failed : couldnt add to world";
        SAFE_DELETE(body_);
        owner_->setMount(NULL);
        return;
    }

	//currently done by gWorldManager->addObject(body_)
	//gSpatialIndexManager->createInWorld(body_);

    gMessageLib->sendUpdateTransformMessage(body_);

    owner_->setMountCalled(true);
    setOut(true);
}


//===============================================================================================
//stores the physical body

// Not in a fight nor for 30 seconds after one, as with pets (swganh wiki, "Store Pet (Game Messages)").
void VehicleController::Store()
{
    if(body_ && !owner_->isDead() && !owner_->isIncapacitated() && gCompanions.mayStore(owner_, false, 0))
    {
        putAway();
    }
}

void VehicleController::putAway()
{
    if(!body_ || !owner_)
    {
        return;
    }
    letOff(owner_);

	//the body is a creature_object!!!
	gSpatialIndexManager->RemoveObjectFromWorld(body_);

    owner_->setMount(NULL);
    owner_->setMountCalled(false);

    // finally unload & destroy the vehicle creature
    CreatureObject* body = body_;
    body_ = NULL;
    gWorldManager->destroyObject(body);
    setOut(false);
}


//===============================================================================================
//its owner on it and off again

void VehicleController::takeOn(PlayerObject* rider)
{
    if(body_ && !rider->checkIfMounted())
    {
        seat(rider, body_);
    }
}

void VehicleController::letOff(PlayerObject* rider)
{
    if(body_ && rider->checkIfMounted() && rider->getMount() == body_)
    {
        unseat(rider, body_);
    }
}

//===============================================================================================
