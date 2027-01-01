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
#include "NewcomerPapers.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "MountObject.h"
#include "Heightmap.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "Common/VehicleColors.h"
#include "DatabaseManager/Database.h"
#include "MessageLib/MessageLib.h"


namespace {
void tell(const PlayerObject* player, const char* key)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("pet/pet_menu", key), player);
}
}

VehicleController::VehicleController()
    : IntangibleObject()
    , owner_(0)
    , body_(0)
    , flat_acceleration_(0)
    , hit_point_loss_(0)
    , incline_acceleration_(0)
    , frame_(-1)
    , trim_(-1)
    , paint_lasts_(0) {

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

    body_->setCustomizationStr(::common::VehicleCustomization(frame_, trim_, isWorn() ? ::common::kJetpackHoverHeight : ::common::kHoverHeight).c_str());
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
    body_->getHam()->setPropertyValue(HamBar_Health, HamProperty_MaxHitpoints,atoi(con.substr(con.find_first_of("/")+1).c_str()));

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
    Fade();
    gPapers.called(owner_, this);

    // "Once you call it, you will automatically mount it. If you dismount, it will also store instantly" (players' guide, December 2004).
    if (isWorn())
    {
        takeOn(owner_);
    }
}

// A jetpack stands nowhere without somebody in it.
bool VehicleController::isWorn() const
{
    return type_id_ == VehicleType_JetPack;
}

void VehicleController::hasGotOff(PlayerObject* rider)
{
    if (isWorn() && rider == owner_)
    {
        putAway();
    }
}

//===============================================================================================
//its paint

void VehicleController::Paint(bool trim, int color) {
    (trim ? trim_ : frame_) = color;
    paint_lasts_ = ::common::kPaintLasts;
    SavePaint();
    if (body_) {
        body_->setCustomizationStr(::common::VehicleCustomization(frame_, trim_, isWorn() ? ::common::kJetpackHoverHeight : ::common::kHoverHeight).c_str());
        gMessageLib->sendCustomizationUpdateCreo3(body_);
    }
}

// Each call takes some of it. After the last one it still looks like that, until it is stored.
void VehicleController::Fade() {
    if (paint_lasts_ <= 0) {
        return;
    }
    if (--paint_lasts_ <= 0) {
        frame_ = trim_ = -1;
        tell(owner_, "customization_gone_veh");
    } else if (paint_lasts_ <= ::common::kPaintFadesFrom) {
        tell(owner_, "customization_fading_veh");
    }
    SavePaint();
}

void VehicleController::SavePaint() {
    Database* database = gWorldManager->getDatabase();
    const std::string table = std::string(database->galaxy()) + ".vehicle_paint", id = std::to_string(getId());
    // what he sees of it in his datapad
    if (owner_ && owner_->isConnected()) {
        sendAttributes(owner_);
    }
    if (paint_lasts_ <= 0) {
        database->executeAsyncSql("DELETE FROM " + table + " WHERE vehicle_id = " + id);
        return;
    }
    database->executeAsyncSql("INSERT INTO " + table + " (vehicle_id, frame_color, trim_color, lasts) VALUES (" + id + ", NULLIF(" + std::to_string(frame_) + ", -1), NULLIF("
                              + std::to_string(trim_) + ", -1), " + std::to_string(paint_lasts_)
                              + ") ON DUPLICATE KEY UPDATE frame_color = VALUES(frame_color), trim_color = VALUES(trim_color), lasts = VALUES(lasts)");
}

// "Customization Lifespan"
void VehicleController::sendAttributes(PlayerObject* player) {
    const bool shown = hasAttribute("customization_cnt");
    if (paint_lasts_ > 0) {
        const std::string left = std::to_string(paint_lasts_);
        shown ? setAttribute("customization_cnt", left) : addAttribute("customization_cnt", left);
    } else if (shown) {
        removeAttribute("customization_cnt");
    }
    IntangibleObject::sendAttributes(player);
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
    gPapers.stored(this);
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
