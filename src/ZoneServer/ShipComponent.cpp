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

#include "ShipComponent.h"

#include <cstdlib>
#include <string>
#include <utility>
#include <vector>

#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"

#include "PlayerObject.h"
#include "RadialMenu.h"
#include "SpaceManager.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

namespace {

// ours, the client's, by how much, digits behind the point
struct Line
{
    const char*	name;
    const char*	shown;
    double		factor;
    int			digits;
};

const Line kLines[] = {
    {"energy_maintenance", "ship_component_energy_required", 1, 1},
    {"mass", "ship_component_mass", 1, 1},
    {"shield_max_front_hp", "ship_component_shield_hitpoints_front", 1, 1},
    {"shield_max_back_hp", "ship_component_shield_hitpoints_back", 1, 1},
    {"shield_recharge", "ship_component_shield_recharge_rate", 0.001, 2},
    {"effective_shields", "ship_component_weapon_effectiveness_shields", 0.001, 3},
    {"effective_armor", "ship_component_weapon_effectiveness_armor", 0.001, 3},
    {"energy_per_shot", "ship_component_weapon_energy_per_shot", 1, 1},
    {"refire_rate", "ship_component_weapon_refire_rate", 0.001, 3},
    {"cap_max_energy", "ship_component_capacitor_energy", 1, 1},
    {"cap_recharge_rate", "ship_component_capacitor_energy_recharge_rate", 1, 1},
    {"energy_gen_rate", "ship_component_reactor_generation_rate", 1, 1},
    {"engine_speed", "ship_component_engine_speed_maximum", 1, 1},
    {"engine_pitch", "ship_component_engine_pitch_rate_maximum", 1, 1},
    {"engine_yaw", "ship_component_engine_yaw_rate_maximum", 1, 1},
    {"engine_roll", "ship_component_engine_roll_rate_maximum", 1, 1},
    {"booster_energy", "ship_component_booster_energy", 1, 1},
    {"booster_recharge", "ship_component_booster_energy_recharge_rate", 1, 1},
    {"booster_consumption", "ship_component_booster_energy_consumption_rate", 1, 1},
    {"booster_acceleration", "ship_component_booster_acceleration", 1, 1},
    {"booster_speed", "ship_component_booster_speed_maximum", 1, 1},
    {"droid_command_speed", "ship_component_droidinterface_speed", 1, 1},
    {"fltmaxammo", "ship_component_weapon_ammo", 1, 0},
    {"fltrefirerate", "ship_component_weapon_refire_rate", 0.001, 3},
    {"fltmineffectiveness", "chaff_effectiveness_min", 1, 1},
    {"fltmaxeffectiveness", "chaff_effectiveness_max", 1, 1},
    {"hp", "chassishitpoints", 1, 1},
    {"massmax", "chassismassmax", 1, 1},
};

std::string number(double value, int digits)
{
    char text[48];
    snprintf(text, sizeof(text), "%.*f", digits, value);
    return text;
}

}  // namespace

//=============================================================================

ShipComponent::ShipComponent()
{
}

ShipComponent::~ShipComponent()
{
}

void ShipComponent::sendAttributes(PlayerObject* player)
{
    if(!player->isConnected())
    {
        return;
    }

    std::vector<std::pair<std::string, std::string>> lines;
    auto value = [this] (const char* name) { return atof(getAttribute<std::string>(BString(name)).c_str()); };
    auto left = [&, this] (const char* most, const char* now, const char* shown) {
        if(hasAttribute(most))
        {
            const double all = value(most);
            const double is = hasInternalAttribute(now) ? atof(getInternalAttribute<std::string>(now).c_str()) : all;
            lines.push_back({shown, number(is, 1) + "/" + number(all, 1)});
        }
    };
    left("armorhpmax", "ship_part_armor", "ship_component_armor");
    left("hitpointsmax", "ship_part_hits", "ship_component_hitpoints");
    const SpaceManager::Component* component = gSpaceManager->componentOf(this);
    if(hasInternalAttribute("ship_part_ammo"))
    {
        lines.push_back({"ship_component_weapon_ammo", number(atof(getInternalAttribute<std::string>("ship_part_ammo").c_str()), 0)});
    }
    const char* least = hasAttribute("damage_min") ? "damage_min" : "fltmindamage";
    const char* most = hasAttribute("damage_max") ? "damage_max" : "fltmaxdamage";
    if(hasAttribute(least) && hasAttribute(most) && component && component->ordnance == common::ShipPart::Countermeasures)
    {
        lines.push_back({"chaff_effectiveness_min", number(value(least), 1)});
        lines.push_back({"chaff_effectiveness_max", number(value(most), 1)});
    }
    else if(hasAttribute(least) && hasAttribute(most))
    {
        lines.push_back({"ship_component_weapon_damage", number(value(least), 1) + "-" + number(value(most), 1)});
    }
    const SpaceManager::Ammunition* ammunition = gSpaceManager->ammunitionOf(this);
    if(ammunition && ammunition->onShields > 0)
    {
        lines.push_back({"ship_component_weapon_effectiveness_shields", number(ammunition->onShields, 3)});
        lines.push_back({"ship_component_weapon_effectiveness_armor", number(ammunition->onArmor, 3)});
    }
    for(const Line& line : kLines)
    {
        if(hasAttribute(line.name))
        {
            lines.push_back({line.shown, number(value(line.name) * line.factor, line.digits)});
        }
    }
    // what has nothing to do with ships, as it is
    for(uint32 key : mAttributeOrderList)
    {
        const BString name = gWorldManager->getAttributeKey(key);
        bool isShown = false;
        for(const char* other : {"armorhpmax", "hitpointsmax", "damage_min", "damage_max", "fltmindamage", "fltmaxdamage"})
        {
            isShown |= name.getCrc() == BString(other).getCrc();
        }
        for(const Line& line : kLines)
        {
            isShown |= name.getCrc() == BString(line.name).getCrc();
        }
        auto it = mAttributeMap.find(key);
        if(!isShown && it != mAttributeMap.end())
        {
            lines.push_back({BString(name).getAnsi(), it->second});
        }
    }

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAttributeListMessage);
    gMessageFactory->addUint64(mId);
    gMessageFactory->addUint32(static_cast<uint32>(lines.size()));
    for(const auto& line : lines)
    {
        gMessageFactory->addString(BString(line.first.c_str()));
        BString text(line.second.c_str());
        text.convert(BSTRType_Unicode16);
        gMessageFactory->addString(text);
    }
    player->getClient()->SendChannelAUnreliable(gMessageFactory->EndMessage(), player->getAccountId(), CR_Client, 9);
}

//=============================================================================

std::string RepairKit::kind()
{
    const std::string model = getModelString().getAnsi(), begins = "repair_kit_";
    const size_t at = model.rfind(begins), end = model.rfind(".iff");
    return at == std::string::npos || end == std::string::npos ? "" : model.substr(at + begins.size(), end - at - begins.size());
}

void RepairKit::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    mRadialMenu->addItem(1, 0, radId_itemUse, radAction_ObjCallback, "");
    mRadialMenu->addItem(2, 0, radId_examine, radAction_Default, "");
    mRadialMenu->addItem(3, 0, radId_itemDestroy, radAction_Default, "");
}

void RepairKit::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if(player && messageType == radId_itemUse)
    {
        gSpaceManager->useKit(this, player);
        return;
    }
    Item::handleObjectMenuSelect(messageType, srcObject);
}
