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

#include "TreasuryManager.h"
#include "Bank.h"
#include "BankTerminal.h"
#include "ContainerManager.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "TangibleFactory.h"
#include "UIManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"

#include <limits>
#include <sstream>

#include <cppconn/resultset.h>


//======================================================================================================================

bool TreasuryManager::mInsFlag = false;
TreasuryManager* TreasuryManager::mSingleton = NULL;

//======================================================================================================================

TreasuryManager::TreasuryManager(Database* database) :
    mDatabase(database)
{

}

//======================================================================================================================

TreasuryManager* TreasuryManager::Init(Database* database)
{
    if(mInsFlag == false)
    {
        mSingleton = new TreasuryManager(database);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;
}

//======================================================================================================================

TreasuryManager::~TreasuryManager()
{
    mInsFlag = false;
    delete(mSingleton);
}

//======================================================================================================================

std::shared_ptr<RadialMenu> TreasuryManager::bankBuildTerminalRadialMenu(CreatureObject* creatureObject)
{
    std::shared_ptr<RadialMenu> radial(new RadialMenu());

    Bank*		bank	= dynamic_cast<Bank*>(creatureObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));

    radial->addItem(1,0,radId_itemUse,radAction_ObjCallback);
    radial->addItem(2,1,radId_bankTransfer,radAction_ObjCallback,"@sui:bank_credits");

    // case its our bank
    if(static_cast<uint32>(bank->planet()) == gWorldManager->getZoneId())
    {
        radial->addItem(3,1,radId_bankItems,radAction_ObjCallback,"@sui:bank_items");
        radial->addItem(4,1,radId_bankQuit,radAction_ObjCallback,"@sui:bank_quit");
        radial->addItem(5,1,radId_bankWithdrawAll,radAction_ObjCallback,"@sui:bank_withdrawall");
        radial->addItem(6,1,radId_bankDepositAll,radAction_ObjCallback,"@sui:bank_depositall");
    }

    // case we have no binded bank
    // Do not allow to join bank in tutorial, player will never be able to quit that bank when he/she has left tutorial.
    else if ((bank->planet() < 0) && (!gWorldConfig->isTutorial()))
    {
        radial->addItem(3,1,radId_bankJoin,radAction_ObjCallback,"@sui:bank_join");
        radial->addItem(4,1,radId_bankWithdrawAll,radAction_ObjCallback,"@sui:bank_withdrawall");
        radial->addItem(5,1,radId_bankDepositAll,radAction_ObjCallback,"@sui:bank_depositall");
    }

    // case its not our bank
    else
    {
        radial->addItem(3,1,radId_bankWithdrawAll,radAction_ObjCallback,"@sui:bank_withdrawall");
        radial->addItem(4,1,radId_bankDepositAll,radAction_ObjCallback,"@sui:bank_depositall");
    }

    return radial;
}

//======================================================================================================================

//
// Changes a player's cash and bank credits together, or neither. The database
// decides and gets the change, not a total: a tip, a sale or the hourly
// maintenance changes the same account from elsewhere, and a total written from
// here would undo it. False, and nothing has changed, if there is not enough of
// one, or more than either can hold.
//
bool TreasuryManager::changeCredits(PlayerObject* playerObject, int64 cash, int64 bankCredits)
{
    Bank*		bank		= dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    Inventory*	inventory	= dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

    if(!bank || !inventory)
    {
        return false;
    }
    if(!cash && !bankCredits)
    {
        return true;
    }

    // what is already spent here may not be written there yet
    if(inventory->getCredits() + cash < 0)
    {
        return false;
    }

    const int8* galaxy = mDatabase->galaxy();
    DatabaseResult* result = mDatabase->executeSynchSql(
        "UPDATE %s.inventories i INNER JOIN %s.banks b ON (b.id = %" PRIu64 ")"
        " SET i.credits = CAST(i.credits AS SIGNED) + (%" PRId64 "), b.credits = CAST(b.credits AS SIGNED) + (%" PRId64 ")"
        " WHERE i.id = %" PRIu64
        " AND CAST(i.credits AS SIGNED) + (%" PRId64 ") BETWEEN 0 AND 2147483647"
        " AND CAST(b.credits AS SIGNED) + (%" PRId64 ") BETWEEN 0 AND 2147483647",
        galaxy, galaxy, bank->getId(), cash, bankCredits, inventory->getId(), cash, bankCredits);
    const bool done = result && result->getChangedRows() > 0;
    if(result)
    {
        mDatabase->destroyResult(result);
    }

    if(!done)
    {
        LOG(INFO) << "Credits of " << playerObject->getId() << " not changed: cash " << inventory->getCredits() << " by " << cash
                  << ", bank " << bank->credits() << " by " << bankCredits;
    }
    else if(cash)
    {
        inventory->setCredits(static_cast<int32>(inventory->getCredits() + cash));
        gMessageLib->sendInventoryCreditsUpdate(playerObject);
    }

    // also when it was refused: what is shown here may be wrong
    bank->refresh();
    return done;
}

//======================================================================================================================

void TreasuryManager::bankChanged(uint64 playerId, PlayerObject* here)
{
    if(PlayerObject* playerObject = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId)))
    {
        playerObject->refreshBankCredits();
        return;
    }

    gMessageLib->sendBankChanged(here, playerId);
}

//======================================================================================================================

void TreasuryManager::bankDepositAll(PlayerObject* playerObject)
{
    if(Inventory* inventory = dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)))
    {
        bankTransfer(inventory->getCredits(), playerObject);
    }
}

//======================================================================================================================

void TreasuryManager::bankWithdrawAll(PlayerObject* playerObject)
{
    if(Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank)))
    {
        // all there is, not all that was shown
        bank->refresh();
        const int32 credits = bank->credits();
        if(credits > 0)
        {
            bankTransfer(-static_cast<int64>(credits), playerObject);
        }
        else
        {
            //There has been an error during an attempt to withdraw funds from your bank account. Verify you have sufficient funds for the desired transaction.
            gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "bank_withdraw"), playerObject);
        }
    }
}

//======================================================================================================================

// Cash into the bank, or, with a negative amount, out of it.

void TreasuryManager::bankTransfer(int64 toBank, PlayerObject* playerObject)
{
    const bool deposit = toBank >= 0;

    if(!toBank || !changeCredits(playerObject, -toBank, toBank))
    {
        //There has been an error during an attempt to deposit funds to (withdraw funds from) your bank account. Verify you have sufficient funds for the desired transaction.
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", deposit ? "bank_deposit" : "bank_withdraw"), playerObject);
        return;
    }

    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", deposit ? "prose_deposit_success" : "prose_withdraw_success",
        0, 0, 0, static_cast<int32>(deposit ? toBank : -toBank)), playerObject);
}

//======================================================================================================================

// The bank's safe deposit box (KNOWN_ISSUES #27). The bank is a container
// the client already has (it is created with the other equipped objects at
// login, and its owner is registered to it), so opening it is: load what is
// in it the first time, then tell the client it is open. Items moved in or
// out go through the ordinary transfer, which saves the new parent.
void TreasuryManager::bankOpenSafetyDepositContainer(PlayerObject* playerObject)
{
    Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    if(!bank)
    {
        return;
    }

    // The box is kept at the bank you are a member of.
    if(static_cast<uint32>(bank->planet()) != gWorldManager->getZoneId())
    {
        gMessageLib->SendSystemMessage(L"You are not a member of this bank.", playerObject);
        return;
    }

    if(bank->getLoadState() == LoadState_Loaded)
    {
        _openLoadedSafetyDeposit(bank);
        return;
    }

    // Already loading: it opens when the last item arrives.
    if(mSafetyDepositLoads.find(bank->getId()) != mSafetyDepositLoads.end())
    {
        return;
    }
    mSafetyDepositLoads[bank->getId()] = 0;

    const uint64 bankId = bank->getId();
    std::stringstream sql;
    sql << "(SELECT 'containers', containers.id FROM " << mDatabase->galaxy() << ".containers INNER JOIN " << mDatabase->galaxy()
        << ".container_types ON (containers.container_type = container_types.id) WHERE container_types.name NOT LIKE 'unknown' AND containers.parent_id = " << bankId << ")"
        << " UNION (SELECT 'items', id FROM " << mDatabase->galaxy() << ".items WHERE parent_id = " << bankId << ")"
        << " UNION (SELECT 'resource_containers', id FROM " << mDatabase->galaxy() << ".resource_containers WHERE parent_id = " << bankId << ")";

    mDatabase->executeAsyncSql(sql, [this, bankId] (DatabaseResult* result) {
        std::vector<std::pair<uint16, uint64>> contents;
        if(result && result->getResultSet())
        {
            std::unique_ptr<sql::ResultSet>& rows = result->getResultSet();
            while(rows->next())
            {
                const std::string table = rows->getString(1);
                const uint16 group = (table == "items") ? TanGroup_Item
                                   : (table == "containers") ? TanGroup_Container : TanGroup_ResourceContainer;
                contents.push_back(std::make_pair(group, rows->getUInt64(2)));
            }
        }

        Bank* bank = dynamic_cast<Bank*>(gWorldManager->getObjectById(bankId));
        if(!bank)
        {
            // The owner has gone.
            mSafetyDepositLoads.erase(bankId);
            return;
        }

        if(contents.empty())
        {
            mSafetyDepositLoads.erase(bankId);
            bank->setLoadState(LoadState_Loaded);
            _openLoadedSafetyDeposit(bank);
            return;
        }

        PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(bank->getParentId()));
        DispatchClient* client = owner ? owner->getClient() : NULL;

        mSafetyDepositLoads[bankId] = static_cast<uint32>(contents.size());
        for(auto& entry : contents)
        {
            gTangibleFactory->requestObject(this, entry.second, entry.first, 0, client);
        }
    });
}

//======================================================================================================================

void TreasuryManager::handleObjectReady(Object* object,DispatchClient* client)
{
    const uint64 bankId = object->getParentId();
    auto load = mSafetyDepositLoads.find(bankId);
    if(load == mSafetyDepositLoads.end())
    {
        LOG(WARNING) << "TreasuryManager: item " << object->getId() << " loaded for no safe deposit box (" << bankId << ")";
        delete object;
        return;
    }

    Bank* bank = dynamic_cast<Bank*>(gWorldManager->getObjectById(bankId));
    if(!bank)
    {
        // The owner logged out while the box loaded.
        delete object;
        if(--load->second == 0)
        {
            mSafetyDepositLoads.erase(load);
        }
        return;
    }

    if(!gWorldManager->existObject(object))
    {
        bank->addObject(object);
        gWorldManager->addObject(object, true);
        // The owner is registered to the bank: this creates the item for them.
        gContainerManager->createObjectToRegisteredPlayers(bank, object);
    }
    else
    {
        delete object;
    }

    if(--load->second == 0)
    {
        mSafetyDepositLoads.erase(load);
        bank->setLoadState(LoadState_Loaded);
        _openLoadedSafetyDeposit(bank);
    }
}

//======================================================================================================================

void TreasuryManager::_openLoadedSafetyDeposit(Bank* bank)
{
    PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(bank->getParentId()));
    if(!owner || !owner->isConnected())
    {
        return;
    }

    // Normally done at login; a no-op when it is.
    gContainerManager->registerPlayerToContainer(bank, owner);
    gMessageLib->sendOpenedContainer(bank->getId(), owner);
}

//======================================================================================================================

void TreasuryManager::bankQuit(PlayerObject* playerObject)
{
    if(Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank)))
    {
        // check if the player is really binded to this bank
        if(static_cast<uint32>(bank->planet()) != gWorldManager->getZoneId())
        {
            gMessageLib->SendSystemMessage(L"You are not a member of this bank.", playerObject);
            return;
        }

        // The safe deposit box must be empty (KNOWN_ISSUES #27): its items
        // are kept at this bank.
        const uint64 bankId = bank->getId();
        std::stringstream sql;
        sql << "SELECT (SELECT COUNT(*) FROM " << mDatabase->galaxy() << ".items WHERE parent_id = " << bankId << ")"
            << " + (SELECT COUNT(*) FROM " << mDatabase->galaxy() << ".resource_containers WHERE parent_id = " << bankId << ")"
            << " + (SELECT COUNT(*) FROM " << mDatabase->galaxy() << ".containers WHERE parent_id = " << bankId << ")";

        mDatabase->executeAsyncSql(sql, [this, bankId] (DatabaseResult* result) {
            Bank* bank = dynamic_cast<Bank*>(gWorldManager->getObjectById(bankId));
            if(!bank)
            {
                return;
            }
            PlayerObject* owner = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(bank->getParentId()));
            if(!owner || !owner->isConnected())
            {
                return;
            }

            uint64 stored = 0;
            if(result && result->getResultSet() && result->getResultSet()->next())
            {
                stored = result->getResultSet()->getUInt64(1);
            }
            // Items moved in this session are counted too, should their
            // save not have reached the database yet.
            if(stored > 0 || (bank->getLoadState() == LoadState_Loaded && !bank->getObjects()->empty()))
            {
                gMessageLib->SendSystemMessage(L"You must empty your safe deposit box before you can quit this bank.", owner);
                return;
            }

            // update the playerObject
            bank->planet(-1);

            // save to db
            mDatabase->executeSqlAsync(NULL,NULL,"UPDATE %s.banks SET planet_id = -1 WHERE id=%" PRIu64 "",mDatabase->galaxy(),bank->getId());

            //This message has a period added to the end as it was missing from client.
            gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "succesfully_quit_bank"), owner);
        });
    }
}

//======================================================================================================================

void TreasuryManager::bankJoin(PlayerObject* playerObject)
{
    if(Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank)))
    {
        // check if we're not already binded here
        if(static_cast<uint32>(bank->planet()) == gWorldManager->getZoneId())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "already_member_of_bank"), playerObject);
            return;
        }

        // check if we are not binded to any other bank
        if(!(bank->planet() < 0))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "member_of_different_bank"), playerObject);
            return;
        }

        bank->planet((int8)gWorldManager->getZoneId());

        // save to db
        mDatabase->executeSqlAsync(NULL,NULL,"UPDATE %s.banks SET planet_id=%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),bank->planet(),bank->getId());

        //This message period added at the end as its missing from client.
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "succesfully_joined_bank"), playerObject);
    }
}

//======================================================================================================================

void TreasuryManager::bankTipOffline(int32 amount,PlayerObject* playerObject,BString targetName)
{

    //============================================
    //check whether we have sufficient funds
    //dont forget the surcharge
    Bank* bank = dynamic_cast<Bank*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    int32 surcharge = (int32)((amount/100)*5);

    if(static_cast<int64>(amount) + surcharge > bank->credits())
    {
        BString uniName = targetName;
        uniName.convert(BSTRType_Unicode16);

        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_tip_nsf_bank", L"", L"", uniName.getUnicode16(), amount), playerObject);
        return;
    }
    //now get the player
    std::string sql = std::string("SELECT id FROM ") + mDatabase->galaxy() + ".characters WHERE firstname = ?";

    TreasuryManagerAsyncContainer* asyncContainer;
    asyncContainer = new TreasuryManagerAsyncContainer(TREMQuery_BankTipgetId,playerObject->getClient());
    asyncContainer->amount = amount;
    asyncContainer->surcharge = surcharge;
    asyncContainer->targetName = targetName;
    asyncContainer->playerId = playerObject->getId();

    mDatabase->executePreparedAsync(this, asyncContainer, sql, {targetName.getAnsi()});
}

//======================================================================================================================

void TreasuryManager::inventoryTipOnline(int32 amount, PlayerObject* playerObject,PlayerObject* targetObject )
{
    if(!targetObject)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "tip_error"), playerObject);
        return;

    }

    //check if we have enough money
    if(amount > dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory))->getCredits())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_tip_nsf_cash", 0, targetObject->getId(), 0, amount), playerObject);
        return;
    }

    if( glm::distance(playerObject->mPosition, targetObject->mPosition) > 10.0)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_tip_range", 0, targetObject->getId(), 0, amount), playerObject);
        return;
    }

    Inventory* playerInventory = dynamic_cast<Inventory*>(playerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
    Inventory* targetInventory = dynamic_cast<Inventory*>(targetObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

    // more than he can carry
    if(static_cast<int64>(targetInventory->getCredits()) + amount > std::numeric_limits<int32>::max())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "tip_error"), playerObject);
        return;
    }

    // one statement: if one side can't be written, the other isn't either
    playerInventory->setCredits(playerInventory->getCredits() - amount);
    targetInventory->setCredits(targetInventory->getCredits() + amount);
    gMessageLib->sendInventoryCreditsUpdate(playerObject);
    gMessageLib->sendInventoryCreditsUpdate(targetObject);
    mDatabase->executeSqlAsync(NULL, NULL, "UPDATE %s.inventories f INNER JOIN %s.inventories t ON (t.id = %" PRIu64 ")"
        " SET f.credits = f.credits - %i, t.credits = t.credits + %i WHERE f.id = %" PRIu64, mDatabase->galaxy(), mDatabase->galaxy(),
        targetInventory->getId(), amount, amount, playerInventory->getId());

    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_tip_pass_self", 0, targetObject->getId(), 0, amount), playerObject);
    gMessageLib->SendSystemMessage(::common::OutOfBand("base_player", "prose_tip_pass_target", 0, playerObject->getId(), 0, amount), targetObject);
}

//======================================================================================================================
// The sender agreed to the surcharge. One statement moves the credits: both accounts
// change, or neither does, whatever else happens to them meanwhile.
//
void TreasuryManager::handleBankTipSurchargeConfirmed(TreasuryManagerAsyncContainer* asyncContainer, PlayerObject* playerObject)
{
    const int8* galaxy = mDatabase->galaxy();
    const uint32 total = asyncContainer->amount + asyncContainer->surcharge;

    DatabaseResult* result = mDatabase->executeSynchSql(
        "UPDATE %s.banks f INNER JOIN %s.banks t ON (t.id = %" PRIu64 ")"
        " SET f.credits = f.credits - %u, t.credits = t.credits + %u"
        " WHERE f.id = %" PRIu64 " AND f.credits >= %u AND t.credits + %u <= 2147483647",
        galaxy, galaxy, asyncContainer->targetId + BANK_OFFSET, total, asyncContainer->amount,
        playerObject->getId() + BANK_OFFSET, total, asyncContainer->amount);
    const bool done = result && result->getChangedRows() > 0;
    if(result)
    {
        mDatabase->destroyResult(result);
    }

    playerObject->refreshBankCredits();

    if(!done)
    {
        LOG(INFO) << "Bank tip of " << asyncContainer->amount << " from " << playerObject->getId() << " to " << asyncContainer->targetId << " refused";
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "bank_error"), playerObject);
        return;
    }

    // the ChatServer writes the mails and tells the recipient, on whatever planet
    gMessageLib->sendBankTipDustOff(playerObject, asyncContainer->targetId, asyncContainer->amount, asyncContainer->targetName);

    if(asyncContainer->surcharge)
    {
        //CAVE galaxy id is hardcoded!!!!!!1
        mDatabase->executeProcedureAsync(this, new TreasuryManagerAsyncContainer(TREMQuery_BankTipUpdateGalaxyAccount, 0),
            "CALL %s.sp_GalaxyAccountDepositCredits(%u, %u, %" PRIu64 ", %u)", galaxy, 2, Account_TipSurcharge, playerObject->getId(), asyncContainer->surcharge);
    }
}

//======================================================================================================================

void TreasuryManager::handleUIEvent(uint32 action,int32 element,BString inputStr,UIWindow* window)
{
    // gLogger->logMsgF("CloningTerminal::handleUIEvent You are here!",MSG_NORMAL);

    if(window == NULL)
    {
        return;
    }

    PlayerObject* playerObject = window->getOwner(); // window owner

    if(playerObject == NULL || !playerObject->isConnected() || playerObject->getSamplingState() || playerObject->isIncapacitated() || playerObject->isDead() || playerObject->states.checkState(CreatureState_Combat))
    {
        return;
    }

    switch(window->getWindowType())
    {
    case SUI_Window_Trade_BankTip_ConfirmSurcharge:
    {
        if (action == 1)
        {
            // That's the Cancel.
            //what
        }
        else
        {
            // This is the OK.  (action == 0)

            TreasuryManagerAsyncContainer* asynContainer = (TreasuryManagerAsyncContainer*) window->getAsyncContainer();
            handleBankTipSurchargeConfirmed(asynContainer, playerObject);
        }
    }
    break;
    }
}


//======================================================================================================================

void TreasuryManager::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    TreasuryManagerAsyncContainer* asynContainer = (TreasuryManagerAsyncContainer*)ref;

    // A prepared statement that failed (logged) has no result.
    if (!result)
    {
        delete(asynContainer);
        return;
    }

    switch(asynContainer->mQueryType)
    {

    case TREMQuery_BankTipgetId:
    {
        // he may have left the zone since
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asynContainer->playerId));
        if(!player)
        {
            break;
        }

        uint64 id = 0;
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint64,0,8);
        result->getNextRow(binding,&id);
        mDatabase->destroyDataBinding(binding);

        if(!id || id == player->getId())
        {
            gMessageLib->SendSystemMessage(L"You may only /tip or /tip bank to other players.", player);
            break;
        }

        //ok we just established that our target exists
        //we now need to update the bank on the db side
        TreasuryManagerAsyncContainer* asyncContainer = new TreasuryManagerAsyncContainer(TREMQuery_NULL,player->getClient());

        asyncContainer->amount		= asynContainer->amount;
        asyncContainer->surcharge	= asynContainer->surcharge;
        asyncContainer->playerId	= asynContainer->playerId;
        asyncContainer->targetId	= id;
        asyncContainer->targetName = asynContainer->targetName;

        //=======================================================
        //now remind the other player of the surcharge
        gUIManager->createNewMessageBox(this,"","@base_player:tip_wire_title","@base_player:tip_wire_prompt",player, SUI_Window_Trade_BankTip_ConfirmSurcharge, SUI_MB_OKCANCEL,asyncContainer);

        break;


    }
    break;

    case TREMQuery_BankTipUpdateGalaxyAccount:
    {
        uint32 error = 0;
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);
        result->getNextRow(binding,&error);
        mDatabase->destroyDataBinding(binding);

        if (error > 0)
        {
            LOG(WARNING) << "TreasuryManager::Account_TipSurcharge: error " << error;
        }
    }
    break;
    case TREMQuery_NULL:
    {

    }
    break;

    default:
        break;
    }

    delete(asynContainer);
}

//======================================================================================================================


