/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "Lightsaber.h"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

#include "ContainerManager.h"
#include "CreatureEnums.h"
#include "EquipManager.h"
#include "Inventory.h"
#include "Item.h"
#include "Item_Enums.h"
#include "PlayerObject.h"
#include "Weapon.h"
#include "WorldManager.h"

#include "Common/ForceRules.h"
#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"
#include "Utils/logger.h"

using ::common::OutOfBand;

namespace
{

// Far above what the database counts to.
const uint64 kMark = 1ull << 61;

// The variable of the blade's colour ("/private/index_color_blade", client, customization_id_manager.iff), and one more than that: how many are sent.
const uint8 kBladeVariable = 74;
const uint8 kVariables = 75;

const char* const kText = "jedi_spam";

void tell(PlayerObject* player, const char* key)
{
    gMessageLib->SendSystemMessage(OutOfBand(kText, key), player);
}

bool flagged(Item* item, const char* key)
{
    return item->hasInternalAttribute(key) && item->getInternalAttribute<std::string>(key) != "" && item->getInternalAttribute<std::string>(key) != "0";
}

uint64 ownerOf(Item* item, const char* key)
{
    return item->hasInternalAttribute(key) ? strtoull(item->getInternalAttribute<std::string>(key).c_str(), NULL, 10) : 0;
}

// "@jedi_spam:saber_color_7": 7; -1 for one without.
int32 colorOf(Item* crystal)
{
    if (!crystal->hasAttribute("color"))
    {
        return -1;
    }
    const std::string color = crystal->getAttribute<std::string>("color");
    const size_t at = color.rfind('_');
    return at == std::string::npos ? -1 : atoi(color.c_str() + at + 1);
}

std::vector<Item*> crystalsIn(Object* saber)
{
    std::vector<Item*> crystals;
    for (uint64 id : *saber->getObjects())
    {
        if (Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id)))
        {
            crystals.push_back(item);
        }
    }
    return crystals;
}

// What crystals change: the saber's attribute, the crystal's, the digits, and the least that is left.
const struct Value
{
    const char*	saber;
    const char*	crystal;
    int			digits;
    double		least;
} kValues[] = {
    { "cat_wpn_damage.wpn_damage_min", "mindamage", 0, 1 },
    { "cat_wpn_damage.wpn_damage_max", "maxdamage", 0, 1 },
    { "wpn_attack_speed", "attackspeed", 2, 1 },
    { "cat_wpn_damage.wpn_wound_chance", "woundchance", 2, 0 },
    { "cat_wpn_attack_cost.wpn_attack_cost_health", "attackhealthcost", 0, 0 },
    { "cat_wpn_attack_cost.wpn_attack_cost_action", "attackactioncost", 0, 0 },
    { "cat_wpn_attack_cost.wpn_attack_cost_mind", "attackmindcost", 0, 0 },
    { "forcecost", "forcecost", 0, 0 },
};

double valueOf(Item* item, const char* key)
{
    return item->hasAttribute(key) ? atof(item->getAttribute<std::string>(key).c_str()) : 0.0;
}

} // namespace

namespace lightsaber
{

bool isCrafted(const Object* object)
{
    Weapon* weapon = const_cast<Weapon*>(dynamic_cast<const Weapon*>(object));
    return weapon && weapon->getGroup() == WeaponGroup_Saber && weapon->getCapacity() > 0;
}

bool isCrystal(Item* item)
{
    return item && item->hasInternalAttribute("crystal_owner_id");
}

uint64 shown(uint64 id)
{
    return !(id & kMark) && isCrafted(gWorldManager->getObjectById(id)) ? id | kMark : id;
}

uint64 real(uint64 id)
{
    return id & kMark ? id & ~kMark : id;
}

void sendInventory(const Object* saber, PlayerObject* target)
{
    // One crystal for a training saber, two for the first generation and one more for each after it: the client's templates have as much room.
    const uint16 room = const_cast<Object*>(saber)->getCapacity();
    const std::string kind = room > 1 ? std::to_string(std::min<int>(room, 5) - 1) : "training";
    TangibleObject inventory;
    inventory.setId(saber->getId() | kMark);
    inventory.setParentId(saber->getId());
    inventory.setModelString(("object/tangible/inventory/shared_lightsaber_inventory_" + kind + ".iff").c_str());
    gMessageLib->sendCreateObjectByCRC(&inventory, target, false);
    gMessageLib->sendContainmentMessage(inventory.getId(), saber->getId(), 4, target);
    gMessageLib->sendBaselinesTANO_3(&inventory, target);
    gMessageLib->sendBaselinesTANO_6(&inventory, target);
    gMessageLib->sendEndBaselines(inventory.getId(), target);
}

void open(PlayerObject* player, Weapon* saber)
{
    gContainerManager->registerPlayerToContainer(saber, player);
    gMessageLib->sendOpenedContainer(shown(saber->getId()), player);
}

bool mayWield(PlayerObject* player, Weapon* saber)
{
    if (!isCrafted(saber))
    {
        return true;
    }
    if (ownerOf(saber, "saber_owner_id") != player->getId())
    {
        tell(player, "not_your_lightsaber");
        return false;
    }
    for (Item* crystal : crystalsIn(saber))
    {
        if (colorOf(crystal) >= 0)
        {
            return true;
        }
    }
    tell(player, "lightsaber_no_color");
    return false;
}

bool mayChange(PlayerObject* player, const Object* saber)
{
    // In a hand; also in somebody else's.
    if (dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(saber->getParentId())))
    {
        tell(player, "saber_not_while_equpped");
        return false;
    }
    return true;
}

bool takes(PlayerObject* player, Object* saber, Object* thing)
{
    Item* crystal = dynamic_cast<Item*>(thing);
    if (!isCrystal(crystal))
    {
        tell(player, "saber_not_crystal");
        return false;
    }
    if (!mayChange(player, saber))
    {
        return false;
    }
    const uint64 owner = ownerOf(crystal, "crystal_owner_id");
    if (owner != player->getId())
    {
        tell(player, owner ? "saber_crystal_not_owner" : "saber_crystal_not_tuned");
        return false;
    }
    if (ownerOf(dynamic_cast<Item*>(saber), "saber_owner_id") != player->getId())
    {
        tell(player, "not_your_lightsaber");
        return false;
    }
    const std::vector<Item*> inside = crystalsIn(saber);
    if (colorOf(crystal) >= 0)
    {
        for (Item* each : inside)
        {
            if (colorOf(each) >= 0)
            {
                tell(player, "saber_already_has_color");
                return false;
            }
        }
    }
    if (inside.size() >= saber->getCapacity())
    {
        gMessageLib->SendSystemMessage(OutOfBand("container_error_message", "container03"), player);
        return false;
    }
    return true;
}

void setBlade(Weapon* saber)
{
    if (saber->hasInternalAttribute("blade_color"))
    {
        saber->setCustomization(kBladeVariable, static_cast<uint16>(std::max(atoi(saber->getInternalAttribute<std::string>("blade_color").c_str()), 0)), kVariables);
    }
}

void refit(Object* object)
{
    Weapon* saber = dynamic_cast<Weapon*>(object);
    if (!saber)
    {
        return;
    }
    // How much of each value is the crystals' is written down, so that it can be taken off again; a smuggler may have changed the rest meanwhile.
    const std::string before = saber->hasInternalAttribute("saber_crystals") ? saber->getInternalAttribute<std::string>("saber_crystals") : "";
    const std::vector<Item*> crystals = crystalsIn(saber);
    const char* at = before.c_str();
    std::string after;
    int32 color = -1;
    for (Item* crystal : crystals)
    {
        color = std::max(color, colorOf(crystal));
    }
    for (const Value& value : kValues)
    {
        char* end = nullptr;
        const double theirs = strtod(at, &end);
        at = end;
        const double own = valueOf(saber, value.saber) - theirs;
        double sum = own;
        for (Item* crystal : crystals)
        {
            sum += valueOf(crystal, value.crystal);
        }
        sum = std::max(sum, std::min(value.least, own));
        char text[32];
        snprintf(text, sizeof(text), "%.*f", value.digits, sum);
        if (!saber->hasAttribute(value.saber) || saber->getAttribute<std::string>(value.saber) != text)
        {
            saber->setAttributeIncDB(value.saber, text);
        }
        snprintf(text, sizeof(text), "%s%.2f", after.empty() ? "" : " ", atof(text) - own);
        after += text;
    }
    saber->setInternalAttributeIncDB("saber_crystals", after);
    if (color >= 0)
    {
        saber->setInternalAttributeIncDB("blade_color", std::to_string(color));
        setBlade(saber);
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(ownerOf(saber, "saber_owner_id"))))
        {
            gMessageLib->sendUpdateCustomization_InRange(saber, player);
        }
    }
    LOG(INFO) << "Lightsaber " << saber->getId() << " with " << crystals.size() << " crystals, colour " << color;
}

void made(PlayerObject* jedi, Item* saber)
{
    if (isCrafted(saber))
    {
        saber->setInternalAttributeIncDB("saber_owner_id", std::to_string(jedi->getId()));
        saber->setAttributeIncDB("forcecost", std::to_string(static_cast<int>(valueOf(saber, "forcecost") + 0.5)));
    }
}

void dismantle(PlayerObject* player, Weapon* saber)
{
    Inventory* inventory = dynamic_cast<Inventory*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    if (!inventory || saber->getParentId() != inventory->getId() || !mayChange(player, saber))
    {
        tell(player, "saber_cant_convert");
        return;
    }
    // Its own place becomes free.
    const std::vector<Item*> crystals = crystalsIn(saber);
    if (inventory->getCapacity() - inventory->getHeadCount() + 1 < static_cast<int>(crystals.size()))
    {
        tell(player, "saber_convert_full");
        return;
    }
    for (Item* crystal : crystals)
    {
        saber->removeObject(crystal);
        crystal->setParentIdIncDB(inventory->getId());
        gContainerManager->updateObjectPlayerRegistrations(inventory, saber, crystal, 0xffffffff);
        inventory->addObjectSecure(crystal);
    }
    gContainerManager->deleteObject(saber, inventory);
    tell(player, "saber_convert_complete");
}

} // namespace lightsaber
