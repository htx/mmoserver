/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "NewcomerPapers.h"

#include "Bank.h"
#include "Companions.h"
#include "ContainerManager.h"
#include "Datapad.h"
#include "Inventory.h"
#include "Item.h"
#include "ObjectFactory.h"
#include "PetManager.h"
#include "PlayerCityManager.h"
#include "PlayerObject.h"
#include "TravelTerminal.h"
#include "UIManager.h"
#include "VehicleController.h"
#include "VehicleControllerFactory.h"
#include "WorldConfig.h"
#include "WorldManager.h"

#include "Common/OutOfBand.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

#include <cppconn/resultset.h>

#include <algorithm>

namespace {
const char* const kUsesLeft = "new_player_vehicle_uses_left";
const int kUses = 5;
const int kLooksFor = 60;		// seconds: its owner is still on his way into the zone

void say(const PlayerObject* player, const char* file, const char* key, int number = 0)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(file, key, 0, 0, 0, number), player);
}

int usesLeft(const VehicleController* vehicle)
{
    VehicleController* device = const_cast<VehicleController*>(vehicle);
    return device->hasAttribute(kUsesLeft) ? std::max(0, atoi(device->getAttribute<std::string>(kUsesLeft).c_str())) : -1;
}
}

NewcomerPapers& NewcomerPapers::Instance()
{
    static NewcomerPapers instance;
    return instance;
}

void NewcomerPapers::init()
{
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &NewcomerPapers::_process), 7, 1000, NULL);
}

Item* NewcomerPapers::find(PlayerObject* player, Paper paper) const
{
    Inventory* inventory = player->getInventory();
    if (!inventory)
    {
        return NULL;
    }
    const auto is = [player, paper] (uint64 id) {
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        return item && item->getItemType() == paper && !player->getTrade()->isOffered(item) ? item : NULL;
    };
    for (uint64 id : *inventory->getObjects())
    {
        if (Item* found = is(id))
        {
            return found;
        }
        if (Item* bag = dynamic_cast<Item*>(gWorldManager->getObjectById(id)))
        {
            for (uint64 inside : *bag->getObjects())
            {
                if (Item* found = is(inside))
                {
                    return found;
                }
            }
        }
    }
    return NULL;
}

void NewcomerPapers::useUp(Item* paper) const
{
    LOG(INFO) << "Newcomer's paper " << paper->getId() << " (" << paper->getItemType() << ") is used up";
    gContainerManager->deleteObject(paper, gWorldManager->getObjectById(paper->getParentId()));
}

//=============================================================================
//
// Tickets.

void NewcomerPapers::order(PlayerObject* player, const Order& order)
{
    if (!find(player, Paper_Travel))
    {
        _buy(player, order, NULL);
        return;
    }
    mOrders[player->getId()] = order;
    const int32 price = order.ticket.price * (order.roundTrip ? 2 : 1);
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    const bool money = player->getInventory()->getCredits() >= price || (bank && bank->credits() >= price);
    gScriptEngine->raiseEvent(ScriptEvent("ticket_voucher", player->getId()).set("price", static_cast<double>(price)).set("money", money ? 1.0 : 0.0));
}

void NewcomerPapers::answer(PlayerObject* player, Answer answer)
{
    const auto found = mOrders.find(player->getId());
    if (found == mOrders.end())
    {
        return;
    }
    const Order order = found->second;
    mOrders.erase(found);
    if (answer == Answer_Cancel)
    {
        say(player, "new_player", "travel_coupon_cancelled");
        return;
    }
    // He may have walked away since, or given the voucher out of his hands.
    TravelTerminal* terminal = dynamic_cast<TravelTerminal*>(gWorldManager->getNearestTerminal(player, TanType_TravelTerminal));
    if (!terminal || order.from != terminal->getPosDescriptor().getAnsi()
        || glm::distance(terminal->mPosition, player->mPosition) > gWorldConfig->getConfiguration<float>("Player_TicketTerminalAccess_Distance", 10.0f))
    {
        say(player, "travel", "too_far");
        return;
    }
    Item* voucher = answer == Answer_Voucher ? find(player, Paper_Travel) : NULL;
    if (answer == Answer_Voucher && !voucher)
    {
        say(player, "new_player", "travel_coupon_invaild");
        return;
    }
    _buy(player, order, voucher);
}

// A voucher is for one ticket: of two, the way back costs what it always does.
void NewcomerPapers::_buy(PlayerObject* player, const Order& order, Item* voucher)
{
    Inventory* inventory = player->getInventory();
    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    const int tickets = order.roundTrip ? 2 : 1;
    const int paid = tickets - (voucher ? 1 : 0);
    if (!inventory || !bank || !inventory->checkSlots(static_cast<uint8>(tickets)))
    {
        say(player, "error_message", "inv_full");
        return;
    }
    const int32 price = order.ticket.price * paid;
    if (price && !inventory->updateCredits(-price) && !bank->updateCredits(-price))
    {
        gUIManager->createNewMessageBox(NULL, "ticketPurchaseFailed", "The Galactic Travel Commission", "You do not have enough money to complete the ticket purchase.", player);
        return;
    }
    if (voucher)
    {
        useUp(voucher);
    }
    if (paid)
    {
        gPlayerCities->feePaid(order.from, order.fee * paid, player);
    }
    if (!player->isConnected())
    {
        return;
    }
    if (price)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_pay_acct_success", "", "", "", "", "money/acct_n", "travelsystem", price), player);
    }
    TicketProperties ticket = order.ticket;
    gObjectFactory->requestNewTravelTicket(inventory, ticket, inventory->getId(), 99);
    if (order.roundTrip)
    {
        std::swap(ticket.srcPlanetId, ticket.dstPlanetId);
        std::swap(ticket.srcPoint, ticket.dstPoint);
        gObjectFactory->requestNewTravelTicket(inventory, ticket, inventory->getId(), 99);
    }
    gUIManager->createNewMessageBox(NULL, "handleSUI", "The Galactic Travel Commission", "@travel:ticket_purchase_complete", player);
}

//=============================================================================
//
// The rented vehicle.

void NewcomerPapers::rent(PlayerObject* player, Item* paper)
{
    Datapad* datapad = player->getDataPad();
    Inventory* inventory = player->getInventory();
    if (!datapad || !inventory || find(player, Paper_Vehicle) == NULL || paper->getItemType() != Paper_Vehicle)
    {
        return;
    }
    const bool may = gCompanions.mayCall(player, Companions::Kind_Vehicle, [datapad] (PlayerObject* player) -> std::string {
        return player->getMount() || gPetManager->hasMountOut(player->getId()) ? "at_max" : !datapad->getCapacity() ? "has_max_vehicle" : "";
    });
    if (!may)
    {
        return;
    }
    // out of his hands meanwhile
    Object* holder = gWorldManager->getObjectById(paper->getParentId());
    TangibleObject* container = dynamic_cast<TangibleObject*>(holder);
    if (!container)
    {
        return;
    }
    gContainerManager->removeObject(paper, container);
    const uint64 playerId = player->getId(), paperId = paper->getId(), containerId = container->getId();
    Database* database = gWorldManager->getDatabase();
    database->executePreparedAsync(std::string("SELECT ") + database->galaxy() + ".sf_RentalCreate(?, ?, ?)", {std::to_string(paperId), std::to_string(playerId), std::to_string(kUses)},
        [playerId, paperId, containerId] (DatabaseResult* result)
    {
        const int64 made = result && result->getResultSet() && result->getResultSet()->next() ? result->getResultSet()->getInt64(1) : 0;
        LOG(INFO) << "Rented vehicle " << made << " of paper " << paperId << " for " << playerId;
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        Object* paper = gWorldManager->getObjectById(paperId);
        TangibleObject* container = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(containerId));
        if (made <= 0 && paper && player && container)
        {
            container->addObjectSecure(paper);
            gContainerManager->createObjectToRegisteredPlayers(container, paper);
            return;
        }
        if (paper)
        {
            gWorldManager->destroyObject(paper);
        }
        // Who has left finds it in his datapad next time.
        if (made > 0 && player && player->getClient())
        {
            gVehicleControllerFactory->requestObject(gVehicleControllerFactory, static_cast<uint64>(made), 0, 0, player->getClient());
        }
    });
}

void NewcomerPapers::called(PlayerObject* player, VehicleController* vehicle) const
{
    const int uses = usesLeft(vehicle);
    if (uses < 0)
    {
        return;
    }
    const int left = std::max(0, uses - 1);
    vehicle->setAttribute(kUsesLeft, std::to_string(left));
    Database* database = gWorldManager->getDatabase();
    database->executeAsyncSql(std::string("UPDATE ") + database->galaxy() + ".vehicle_attributes v INNER JOIN " + database->galaxy() + ".attributes a ON (a.id = v.attribute_id) SET v.attribute_value = '"
        + std::to_string(left) + "' WHERE v.vehicles_id = " + std::to_string(vehicle->getId()) + " AND a.name = '" + kUsesLeft + "'");
    say(player, "pet/pet_menu", left == kUses - 1 ? "uses_left_new" : left ? "uses_left" : "uses_left_last", left);
}

void NewcomerPapers::stored(const VehicleController* vehicle)
{
    if (usesLeft(vehicle) == 0)
    {
        mExpired.insert(std::make_pair(vehicle->getId(), 0));
    }
}

bool NewcomerPapers::_process(uint64 callTime, void* ref)
{
    for (auto it = mExpired.begin(); it != mExpired.end();)
    {
        VehicleController* vehicle = dynamic_cast<VehicleController*>(gWorldManager->getObjectById(it->first));
        PlayerObject* owner = vehicle ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(vehicle->getParentId() - DATAPAD_OFFSET)) : NULL;
        if (!owner && ++it->second < kLooksFor)
        {
            ++it;
            continue;
        }
        it = mExpired.erase(it);
        if (owner)
        {
            LOG(INFO) << "Rented vehicle " << vehicle->getId() << " of " << owner->getId() << " has expired";
            say(owner, "pet/pet_menu", "uses_complete");
            gObjectFactory->deleteObjectFromDB(vehicle);
            gWorldManager->destroyObject(vehicle);
        }
    }
    return true;
}
