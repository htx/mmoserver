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

#include "VehiclePaint.h"

#include "ConsentManager.h"
#include "CraftingSession.h"
#include "DroidManager.h"
#include "Inventory.h"
#include "Item.h"
#include "MountObject.h"
#include "PlayerObject.h"
#include "TradeManager.h"
#include "UIManager.h"
#include "VehicleController.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"

#include <glm/glm.hpp>

#include <cstdlib>
#include <string>

namespace {
const uint32 kKit = 2271;				// item_types
const uint32 kJetPack = VehicleType_JetPack;
const float kReach = 6.0f;				// as for droids
const int kLastColor = 255;				// "some vehicles will have a wider variety of colors": the client shows as many as the palette has

void say(const PlayerObject* player, const char* key, const Object* vehicle = NULL)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("tool/customizer", key, 0, vehicle ? vehicle->getId() : 0, 0), player);
}

// What the owner hears of it when somebody else paints: "%TU has completed customizing %TT."
void tellOwner(const MountObject* vehicle, const PlayerObject* painter, const char* key)
{
    PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(vehicle->owner()));
    if (owner && owner != painter)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("tool/customizer", key, painter->getId(), vehicle->getId(), 0), owner);
    }
}

bool ready(PlayerObject* player, Item* kit)
{
    return kit && kit->getItemType() == kKit && player->isConnected() && !player->isDead() && !player->isIncapacitated() && CraftingSession::isCarried(player, kit)
        && !player->getTrade()->isOffered(kit);
}
}

VehiclePaint& VehiclePaint::Instance()
{
    static VehiclePaint instance;
    return instance;
}

MountObject* VehiclePaint::_paintable(PlayerObject* player, uint64 targetId) const
{
    MountObject* vehicle = dynamic_cast<MountObject*>(gWorldManager->getObjectById(targetId));
    VehicleController* controller = vehicle ? dynamic_cast<VehicleController*>(gWorldManager->getObjectById(vehicle->controller())) : NULL;
    if (!controller)
    {
        say(player, "vehicle_only");
        return NULL;
    }
    if (vehicle->owner() != player->getId() && !gConsentManager->has(vehicle->owner(), player->getId()))
    {
        say(player, "need_consent_vehicle");
        return NULL;
    }
    if (controller->type_id() == kJetPack)
    {
        say(player, "prose_no_customization", vehicle);
        return NULL;
    }
    if (glm::distance(player->getWorldPosition(), vehicle->getWorldPosition()) > kReach)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return NULL;
    }
    return vehicle;
}

bool VehiclePaint::use(PlayerObject* player, Item* kit, uint64 targetId)
{
    if (!kit || kit->getItemType() != kKit)
    {
        return false;
    }
    MountObject* vehicle = ready(player, kit) ? _paintable(player, targetId) : NULL;
    if (!vehicle)
    {
        return true;
    }
    Question question;
    question.vehicle = targetId;
    question.kit = kit->getId();
    mQuestions[player->getId()] = question;
    BStringVector parts;
    parts.push_back("@tool/customizer:opt_color_frame");
    parts.push_back("@tool/customizer:opt_color_trim");
    gUIManager->createNewListBox(this, "vehicle", "@tool/customizer:mnu_customize", "@tool/customizer:var_select_prompt", parts, player, SUI_Window_VehiclePaint, SUI_LB_OKCANCEL, targetId);
    return true;
}

void VehiclePaint::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : NULL;
    const auto found = player ? mQuestions.find(player->getId()) : mQuestions.end();
    if (found == mQuestions.end())
    {
        return;
    }
    Question question = found->second;
    mQuestions.erase(found);
    Item* kit = dynamic_cast<Item*>(gWorldManager->getObjectById(question.kit));
    MountObject* vehicle = ready(player, kit) ? _paintable(player, question.vehicle) : NULL;
    if (!vehicle)
    {
        return;
    }
    if (action != 0 || (question.part < 0 && (element < 0 || element > 1)))
    {
        say(player, "prose_cancelled", vehicle);
        tellOwner(vehicle, player, "prose_cancelled_owner");
        return;
    }
    if (question.part < 0)
    {
        question.part = element;
        mQuestions[player->getId()] = question;
        gUIManager->createColorPicker(this, question.vehicle, element ? "private/index_color_2" : "private/index_color_1", kLastColor, player, SUI_Window_VehiclePaint);
        return;
    }
    inputStr.convert(BSTRType_ANSI);
    const std::string typed = inputStr.getAnsi();
    if (typed.empty() || typed.size() > 3 || typed.find_first_not_of("0123456789") != std::string::npos || atoi(typed.c_str()) > kLastColor)
    {
        say(player, "prose_fail", vehicle);
        tellOwner(vehicle, player, "prose_fail_owner");
        return;
    }
    dynamic_cast<VehicleController*>(gWorldManager->getObjectById(vehicle->controller()))->Paint(question.part == 1, atoi(typed.c_str()));
    say(player, "prose_complete", vehicle);
    tellOwner(vehicle, player, "prose_complete_owner");
    DroidManager::useUp(player, kit, "charges");
}
