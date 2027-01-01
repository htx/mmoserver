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


#include "EntertainerManager.h"
#include "Bank.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "UIManager.h"
#include "WorldConfig.h"
#include "TreasuryManager.h"
#include "WorldManager.h"

#include "ContainerManager.h"
#include "SpatialIndexManager.h"
#include "Common/ImageDesignRules.h"
#include "Common/ItemColors.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"




#include "Utils/logger.h"

#include "DatabaseManager/Database.h"

#include "NetworkManager/MessageFactory.h"

#include "Utils/clock.h"

#include <algorithm>
#include <cmath>
#include <limits>

using ::common::OutOfBand;

namespace
{

// how far apart the two may be, at the start and when the customer accepts (m)
const float kDesignRange = 16.0f;

// what a stat migration takes. The clients count the 240 s from their windows' opening,
// in whole seconds and a little after us: some of it is left to them.
const uint64 kMigrationMs = (240 - 5) * 1000;

// A designer's window closes with his commit. If he commits something else after it, an
// accept already on its way is for what the customer saw before: it doesn't count for so
// long (ms). Reconstructed.
const uint64 kLookAgainMs = 2000;

// What a hair style and a holo-emote are worth (swganh wiki, "Image Design Experience (Game
// Mechanics)", read 2026-12-23); the other changes: id_attributes.
const uint32 kHairExperience = 100;
const uint32 kHoloEmoteExperience = 100;
const uint32 kMigrationExperience = 2000;

const uint32 kHoloEmoteCharges = 20;

// what a session takes of the designer's mind
const int32 kMindCost = 66;

// the variable of a female's chest, and where its two bytes are kept
const uint8 kChestVariable = 43;
const uint8 kChestLow = 171;
const uint8 kChestHigh = 172;

// The rank of a designer, by the first of the four skills that gets there, and the
// colours of a palette it opens (palette_columns.iff: 96, 32 more for each rank).
struct DesignRank { int32 face, body, hair, markings; };
const DesignRank kDesignRanks[] =
{
    { 4, 1, 5, 2 }, { 5, 2, 6, 2 }, { 6, 3, 8, 3 }, { 8, 5, 10, 5 }, { 10, 7, 12, 7 }, { 12, 9, 13, 9 }
};

// how many colours of the control's palette the designer may choose from
int32 colorsOpen(PlayerObject* designer, const DesignControl& control)
{
    int32 open = 0;
    for(const DesignRank& rank : kDesignRanks)
    {
        if(designer->getSkillModValue(SMod_face) < rank.face && designer->getSkillModValue(SMod_body) < rank.body
            && designer->getSkillModValue(SMod_hair) < rank.hair && designer->getSkillModValue(SMod_markings) < rank.markings)
            break;
        open = open ? open + 32 : 96;
    }
    return open ? std::min(open, static_cast<int32>(control.colors)) : static_cast<int32>(control.creationColors);
}

// "human_male", from the player's model
std::string speciesOf(PlayerObject* player)
{
    std::string model = player->getModelString().getAnsi();
    model.erase(0, std::min<size_t>(model.size(), 30));		// "object/creature/player/shared_"
    return model.substr(0, model.find('.'));
}

// the image designer's salon the player is in, 0: none
uint64 salonOf(PlayerObject* player)
{
    Object* cell = player->getParentId() ? gWorldManager->getObjectById(player->getParentId()) : NULL;
    Object* building = cell ? gWorldManager->getObjectById(cell->getParentId()) : NULL;
    return building && strstr(building->getModelString().getAnsi(), "salon") ? building->getId() : 0;
}

PlayerObject* playerById(uint64 id)
{
    return dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(id));
}

void leaveSession(PlayerObject* player)
{
    player->setIDPartner(0);
    player->SetImageDesignSession(IDSessionNONE);
}

bool hasWounds(PlayerObject* player)
{
    for(uint8 bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
    {
        if(player->getHam()->getPropertyValue(bar, HamProperty_Wounds) > 0)
            return true;
    }
    return false;
}

// Sets a variable of the body and adds its column; whether it was something else before.
bool putVariable(PlayerObject* customer, uint32 variable, const std::string& column, int32 value, DesignColumns& columns)
{
    const uint8		index	= static_cast<uint8>(variable);
    const uint16	stored	= ::common::StoredColor(value);
    const bool		changed	= customer->getCustomization()[index] != stored;

    customer->setCustomization(index, stored);
    columns.push_back("`" + column + "` = " + std::to_string(stored));
    return changed;
}

}

//======================================================================================================================
// the image design the player is in; NULL if none
//

ImageDesign* EntertainerManager::_findImageDesign(PlayerObject* player)
{
    if(player->getImageDesignSession() == IDSessionNONE)
        return NULL;

    auto it = mImageDesigns.find(player->getImageDesignSession() == IDSessionID ? player->getId() : player->getIDPartner());
    if(it == mImageDesigns.end())
        return NULL;

    // the partner may have found somebody else since
    return it->second.designer == player->getId() || it->second.customer == player->getId() ? &it->second : NULL;
}

//======================================================================================================================
// ends an image design, with its timer, and hands out what it was. Nobody is told.
//

ImageDesign EntertainerManager::_endImageDesign(uint64 designerId)
{
    auto it = mImageDesigns.find(designerId);
    ImageDesign design = std::move(it->second);
    mImageDesigns.erase(it);

    gWorldManager->removeImagedesignerToProcess(design.timeOutTask);
    design.timeOutTask = 0;

    for(uint64 id : { design.designer, design.customer })
    {
        if(PlayerObject* player = playerById(id))
            leaveSession(player);
    }
    return design;
}

//======================================================================================================================
// both are free and near enough (ObjectController::_handleImageDesign)
//

void EntertainerManager::startImageDesign(PlayerObject* designer, PlayerObject* customer)
{
    customer->SetImageDesignSession(IDSessionPREY);
    customer->setIDPartner(designer->getId());
    designer->SetImageDesignSession(IDSessionID);
    designer->setIDPartner(customer->getId());

    ImageDesign design;
    design.designer = designer->getId();
    design.customer = customer->getId();
    design.terminal = salonOf(customer);
    design.started	= Anh_Utils::Clock::getSingleton()->getLocalTime();
    mImageDesigns[design.designer] = design;

    // a stat migration is possible: what he wants must be known when he accepts
    if(design.terminal && designer != customer && common::SumOfStats(customer->getHam()->getTargetStats()) == 0)
        loadStatTargets(customer, false);

    gMessageLib->sendImageDesignStartMessage(designer, customer, design.terminal);
}

//======================================================================================================================
// Something new from one of the two. The designer says what is changed, for how much, and
// commits; the customer offers and accepts. Whatever else they say (their client repeats
// the whole of it every time) is not listened to.
//

void EntertainerManager::changeImageDesign(PlayerObject* sender, const ImageDesignChange& change)
{
    ImageDesign* design = _findImageDesign(sender);

    // the original client may still send something when it is over
    if(!design)
        return;

    if(change.designer != design->designer || change.customer != design->customer)
    {
        LOG(WARNING) << "Image design: " << sender->getId() << " named " << change.designer << " and " << change.customer
            << ", not his partner";
        return;
    }

    PlayerObject* designer = playerById(design->designer);
    PlayerObject* customer = playerById(design->customer);
    if(!designer || !customer)
    {
        leaveImageDesign(sender, true);
        return;
    }

    design->type		= change.type;
    design->startTime	= change.startTime;

    if(sender == designer)
    {
        _takeDesignerChange(*design, designer, customer, change);

        if(designer != customer)
        {
            gMessageLib->sendIDChangeMessage(customer, designer, *design, design->committed, false);
            return;
        }

        // nobody else has to agree
        if(!design->committed)
        {
            gMessageLib->sendIDChangeMessage(designer, designer, *design, false, false);
            return;
        }
        if(!_mayCompleteImageDesign(*design, designer, customer))
        {
            // the window closed with the commit
            leaveImageDesign(designer, true);
            return;
        }
        ImageDesign done = _endImageDesign(design->designer);
        _completeImageDesign(done, designer, customer);
        return;
    }

    design->offer = change.offer;

    if(!change.accepted)
    {
        gMessageLib->sendIDChangeMessage(designer, designer, *design, false, true);
        return;
    }

    // refused: it stays open, until the commit's time is over
    if(!_mayCompleteImageDesign(*design, designer, customer))
        return;

    ImageDesign done = _endImageDesign(design->designer);
    if(done.offer > 0)
        _payImageDesign(done, designer, customer);
    else
        _completeImageDesign(done, designer, customer);
}

//======================================================================================================================
// The designer's changes take the place of those before. What he lacks the skill for is
// left out, as the client doesn't offer it either, and the customer doesn't see it.
//

void EntertainerManager::_takeDesignerChange(ImageDesign& design, PlayerObject* designer, PlayerObject* customer, const ImageDesignChange& change)
{
    const std::string	species = speciesOf(customer);
    const int32			hairSkill = designer->getSkillModValue(SMod_hair);
    uint32				refused = 0;

    // hair
    design.hairSet	= false;
    design.hair		= "";
    if(change.hairSet)
    {
        auto style = mDesignHair.find(std::make_pair(species, change.hair));
        if(style != mDesignHair.end() && hairSkill >= static_cast<int32>(style->second))
        {
            design.hairSet	= true;
            design.hair		= change.hair.c_str();
        }
        else
            ++refused;
    }

    // holo-emote
    design.holoEmote = "";
    if(!change.holoEmote.empty())
    {
        auto holo = std::find_if(mHoloList.begin(), mHoloList.end(), [&change](const HoloStruct* known) {
            return change.holoEmote == std::string("holoemote_") + known->pEmoteName;
        });
        if(holo != mHoloList.end() && hairSkill >= static_cast<int32>((*holo)->pHairSkill))
            design.holoEmote = change.holoEmote.c_str();
        else
            ++refused;
    }

    // The control's data; NULL if the species hasn't got it or the designer not the skill.
    // Only names of the table get on to getIDAttribute.
    auto open = [&](const std::string& name) -> const DesignControl* {
        auto control = mDesignControls.find(std::make_pair(species, name));
        if(control == mDesignControls.end()
            || designer->getSkillModValue(control->second.skillMod) < static_cast<int32>(control->second.skillValue)
            || !getIDAttribute(BString(name.c_str()).getCrc(), BString(species.c_str()).getCrc()))
        {
            ++refused;
            return NULL;
        }
        return &control->second;
    };

    // the last one counts, if one comes twice
    auto put = [](auto& list, const std::string& name, auto value) {
        BString key(name.c_str());
        list.remove_if([&key](const auto& had) { return had.first.getCrc() == key.getCrc(); });
        list.push_back(std::make_pair(key, value));
    };

    design.attributes.clear();
    for(const auto& attribute : change.attributes)
    {
        const DesignControl* control = open(attribute.first);
        if(!control)
            continue;
        if(control->colors || !std::isfinite(attribute.second))
        {
            ++refused;
            continue;
        }
        put(design.attributes, attribute.first, std::max(0.0f, std::min(1.0f, attribute.second)));
    }

    design.colors.clear();
    for(const auto& color : change.colors)
    {
        const DesignControl* control = open(color.first);
        if(!control)
            continue;
        if(!control->colors || color.second < 0 || color.second >= colorsOpen(designer, *control))
        {
            ++refused;
            continue;
        }
        put(design.colors, color.first, static_cast<uint16>(color.second));
    }

    if(refused)
        LOG(WARNING) << "Image design: left out " << refused << " changes " << designer->getId() << " may not make to " << customer->getId();

    design.fee			= change.fee;
    design.migrateStats	= change.migrateStats;

    // Any later change takes a commit back. Committed, the customer has a while to accept.
    if(change.accepted)
    {
        if(design.committedBefore)
            design.acceptFrom = Anh_Utils::Clock::getSingleton()->getLocalTime() + kLookAgainMs;
        design.committedBefore = true;
    }
    design.committed	= change.accepted;
    gWorldManager->removeImagedesignerToProcess(design.timeOutTask);
    design.timeOutTask	= 0;
    if(design.committed && designer != customer)
        design.timeOutTask = gWorldManager->addImageDesignerToProcess(designer, gWorldConfig->getConfiguration<uint32>("Player_Timer_IDSessionTimeOut",(uint32)60000));
}

//======================================================================================================================
// All that must be true when it comes to it; the customer is told what isn't.
//

bool EntertainerManager::_mayCompleteImageDesign(const ImageDesign& design, PlayerObject* designer, PlayerObject* customer)
{
    if(!design.committed)
    {
        gMessageLib->SendSystemMessage(L"The Image Designer has not committed the changes.", customer);
        return false;
    }
    if(Anh_Utils::Clock::getSingleton()->getLocalTime() < design.acceptFrom)
    {
        gMessageLib->SendSystemMessage(L"The Image Designer has just changed something. Look at it before you accept.", customer);
        return false;
    }

    for(PlayerObject* player : { customer, designer })
    {
        if(player->isDead() || player->isIncapacitated() || !player->isConnected())
        {
            gMessageLib->SendSystemMessage(OutOfBand("image_designer", "target_dead", 0, player->getId(), 0), customer);
            return false;
        }
        if(player->states.checkState(CreatureState_Combat))
        {
            gMessageLib->SendSystemMessage(L"You cannot do that while one of you is in combat.", customer);
            return false;
        }
    }

    if(glm::distance(designer->getWorldPosition(), customer->getWorldPosition()) > kDesignRange)
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer", "out_of_range_target"), customer);
        if(designer != customer)
            gMessageLib->SendSystemMessage(OutOfBand("image_designer", "out_of_range_designer"), designer);
        return false;
    }

    if(!designer->getHam()->checkMainPools(0, 0, kMindCost))
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer", "insufficient_mind"), designer);
        if(designer != customer)
            gMessageLib->SendSystemMessage(L"The Image Designer does not have enough mind to do that.", customer);
        return false;
    }

    // nobody pays himself: there is no offer then, and no fee either
    if(design.fee < 0 || design.offer < design.fee)
    {
        gMessageLib->SendSystemMessage(L"The offered credits do not cover the required payment.", customer);
        return false;
    }

    if(design.offer > 0)
    {
        Bank*		bank		= dynamic_cast<Bank*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
        Inventory*	inventory	= dynamic_cast<Inventory*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
        Bank*		getsIt		= dynamic_cast<Bank*>(designer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));

        if(!bank || !inventory || static_cast<int64>(inventory->getCredits()) + bank->credits() < design.offer)
        {
            gMessageLib->SendSystemMessage(L"You do not have as many credits as you offered.", customer);
            return false;
        }
        if(!getsIt || static_cast<int64>(getsIt->credits()) + design.offer > std::numeric_limits<int32>::max())
        {
            gMessageLib->SendSystemMessage(L"The Image Designer's bank account cannot take that many credits.", customer);
            return false;
        }
    }

    return !design.migrateStats || _mayMigrateStats(design, designer, customer);
}

//======================================================================================================================
// A stat migration: by an image designer, both in the salon the session started in, never
// on yourself, after four minutes, and not with wounds (swganh wiki, "Image Design Stat
// Migration (Game Mechanics)", read 2026-12-23; ui_imagedesigner:must_be_at_booth).
//

bool EntertainerManager::_mayMigrateStats(const ImageDesign& design, PlayerObject* designer, PlayerObject* customer)
{
    if(designer == customer || !design.terminal || salonOf(designer) != design.terminal || salonOf(customer) != design.terminal)
    {
        gMessageLib->SendSystemMessage(OutOfBand("ui_imagedesigner", "must_be_at_booth"), customer);
        return false;
    }
    if(!designer->checkSkill(SMSkill_NoviceImageDesigner))
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer", "insufficient_skill"), designer);
        gMessageLib->SendSystemMessage(L"The Image Designer lacks the skill to migrate your stats.", customer);
        return false;
    }
    if(Anh_Utils::Clock::getSingleton()->getLocalTime() - design.started < kMigrationMs)
    {
        gMessageLib->SendSystemMessage(L"A stat migration takes four minutes.", customer);
        return false;
    }
    if(hasWounds(customer))
    {
        gMessageLib->SendSystemMessage(L"You cannot migrate your stats while you have wounds.", customer);
        return false;
    }

    // before he pays for nothing
    const common::Stats targets = customer->getHam()->getTargetStats();
    if(targets == customer->getHam()->getBaseStats() || !mayHaveStats(customer, targets))
    {
        gMessageLib->SendSystemMessage(L"You have not set any targets for a stat migration.", customer);
        return false;
    }
    return true;
}

//======================================================================================================================

void EntertainerManager::loadStatTargets(PlayerObject* player, bool tell)
{
    EntertainerManagerAsyncContainer* asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_StatTargets,0);
    asyncContainer->statPlayer	= player->getId();
    asyncContainer->tellStats	= tell;

    mDatabase->executeSqlAsync(this, asyncContainer, "SELECT target_health, target_strength, target_constitution, target_action, target_quickness, target_stamina, target_mind, target_focus, target_willpower"
        " FROM %s.character_stat_migration WHERE character_id = %" PRIu64 "", mDatabase->galaxy(), player->getId());
}

//======================================================================================================================
// targets: NULL if he has set none
//

void EntertainerManager::_statTargetsLoaded(const EntertainerManagerAsyncContainer* asyncContainer, const common::Stats* targets)
{
    // he may have left meanwhile
    PlayerObject* player = playerById(asyncContainer->statPlayer);
    if(!player)
        return;

    // none, or not possible (any more): what he has
    const common::Stats stats = targets && mayHaveStats(player, *targets) ? *targets : player->getHam()->getBaseStats();
    for(uint8 bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
        player->getHam()->setTargetStatValue(bar, stats[bar]);

    if(asyncContainer->tellStats)
        gMessageLib->sendStatMigrationStartMessage(player);
}

//======================================================================================================================
// what a stat migration may make of the player
//

bool EntertainerManager::mayHaveStats(PlayerObject* player, const common::Stats& targets) const
{
    auto limits = mStatLimits.find(player->getRaceId());
    return limits != mStatLimits.end() && common::MayHaveStats(targets, player->getHam()->getBaseStats(), limits->second);
}

//======================================================================================================================
// The player's stats become his targets. If not, or if they are that already, he is told and
// it is false.
//

bool EntertainerManager::migrateStats(PlayerObject* player, const common::Stats& targets)
{
    static const char* const kColumns[] = { "health", "strength", "constitution", "action", "quickness", "stamina", "mind", "focus", "willpower" };

    Ham* ham = player->getHam();
    const common::Stats current = ham->getBaseStats();

    // he may have been hurt, or have set others, since the accept
    if(hasWounds(player))
    {
        gMessageLib->SendSystemMessage(L"You cannot migrate your stats while you have wounds.", player);
        return false;
    }
    if(!mayHaveStats(player, targets))
    {
        LOG(WARNING) << "Stat migration: " << player->getId() << " may not have the targets he has set";
        gMessageLib->SendSystemMessage(L"Your stat migration targets are not possible. Set them again.", player);
        return false;
    }
    if(targets == current)
    {
        gMessageLib->SendSystemMessage(L"Your stats are what you have set as their targets already.", player);
        return false;
    }

    std::string columns;
    for(uint8 bar = HamBar_Health; bar <= HamBar_Willpower; ++bar)
    {
        ham->updatePropertyValue(bar, HamProperty_BaseHitpoints, targets[bar] - current[bar]);

        const std::string value = std::to_string(targets[bar]);
        columns += std::string(columns.empty() ? "" : ", ") + kColumns[bar] + "_max = " + value + ", " + kColumns[bar] + "_current = " + value;
    }
    mDatabase->executeSqlAsync(NULL, NULL, "UPDATE %s.character_attributes SET %s WHERE character_id = %" PRIu64 "",
        mDatabase->galaxy(), columns.c_str(), player->getId());
    return true;
}

//======================================================================================================================
// The customer pays the offer, cash first. The database comes first; until it has answered
// the cash is off his hands, and nothing is changed (_imageDesignPaid).
//

void EntertainerManager::_payImageDesign(const ImageDesign& design, PlayerObject* designer, PlayerObject* customer)
{
    Inventory* inventory = dynamic_cast<Inventory*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));

    EntertainerManagerAsyncContainer* asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_IDFinances,0);
    asyncContainer->customer	= customer;
    asyncContainer->performer	= designer;
    asyncContainer->amountcash	= std::min(design.offer, static_cast<int32>(inventory->getCredits()));
    asyncContainer->amountbank	= design.offer - asyncContainer->amountcash;
    asyncContainer->design.reset(new ImageDesign(design));

    Transaction* transaction = mDatabase->startTransaction(this,asyncContainer);
    transaction->addQuery("UPDATE %s.inventories SET credits=credits-%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),asyncContainer->amountcash, customer->getId()+INVENTORY_OFFSET);
    transaction->addQuery("UPDATE %s.banks SET credits=credits-%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),asyncContainer->amountbank, customer->getId()+BANK_OFFSET);
    transaction->addQuery("UPDATE %s.banks SET credits=credits+%i WHERE id=%" PRIu64 "",mDatabase->galaxy(),design.offer, designer->getId()+BANK_OFFSET);

    mDesignPayments.insert(design.designer);
    mDesignPayments.insert(design.customer);

    if(asyncContainer->amountcash)
        customer->getTrade()->updateCash(-asyncContainer->amountcash);

    transaction->execute();
}

//======================================================================================================================
// The database has answered. Who has left the zone meanwhile has the right amount there;
// the same if he is back already, and another object than the one that paid.
//

void EntertainerManager::_imageDesignPaid(EntertainerManagerAsyncContainer* asyncContainer, bool paid)
{
    ImageDesign&	design		= *asyncContainer->design;
    PlayerObject*	designer	= playerById(design.designer);
    PlayerObject*	customer	= playerById(design.customer);

    for(uint64 id : { design.designer, design.customer })
    {
        auto pending = mDesignPayments.find(id);
        if(pending != mDesignPayments.end())
            mDesignPayments.erase(pending);
    }

    if(designer != asyncContainer->performer)
        designer = NULL;
    if(customer != asyncContainer->customer)
        customer = NULL;

    if(paid)
    {
        if(customer)
            customer->refreshBankCredits();
        gTreasuryManager->bankChanged(design.designer, customer);

        if(customer)
            _completeImageDesign(design, designer, customer);
        else
            LOG(WARNING) << "Image design: " << design.customer << " paid " << design.offer << " and left before anything was changed";
        return;
    }

    LOG(ERR) << "Image design: the payment of " << design.customer << " to " << design.designer << " failed, nothing is changed";

    if(customer)
    {
        if(asyncContainer->amountcash)
            customer->getTrade()->updateCash(asyncContainer->amountcash);
        customer->refreshBankCredits();

        gMessageLib->sendIDEndMessage(customer, design, false);
        gMessageLib->SendSystemMessage(L"The payment failed. Nothing has been changed.", customer);
    }
    if(designer)
    {
        gMessageLib->sendIDEndMessage(designer, design, false);
        gMessageLib->SendSystemMessage(L"The payment failed. Nothing has been changed.", designer);
    }
}

//======================================================================================================================
// agreed and paid: the changes, and a last word to the designer's client
//

void EntertainerManager::_completeImageDesign(ImageDesign& design, PlayerObject* designer, PlayerObject* customer)
{
    commitIdChanges(customer, designer, design);

    if(designer)
    {
        design.attributes.clear();
        design.colors.clear();
        gMessageLib->sendIDChangeMessage(designer, designer, design, true, designer != customer);
    }
}

//======================================================================================================================
// one of the two closed his window
//

void EntertainerManager::cancelImageDesign(PlayerObject* sender, uint64 designerId, uint64 customerId)
{
    ImageDesign* design = _findImageDesign(sender);

    if(design && design->designer == designerId && design->customer == customerId)
        leaveImageDesign(sender);
}

//======================================================================================================================

void EntertainerManager::leaveImageDesign(PlayerObject* player, bool tellPlayer)
{
    ImageDesign* open = _findImageDesign(player);
    if(!open)
        return;

    const ImageDesign	design		= _endImageDesign(open->designer);
    const bool			byCustomer	= player->getId() != design.designer;

    // he may be out of the world already
    leaveSession(player);

    if(tellPlayer)
        gMessageLib->sendIDEndMessage(player, design, byCustomer);

    if(design.designer == design.customer)
        return;

    if(PlayerObject* partner = playerById(byCustomer ? design.designer : design.customer))
    {
        gMessageLib->sendIDEndMessage(partner, design, byCustomer);
        if(byCustomer)
            gMessageLib->SendSystemMessage(L"The Customer cancelled the session.", partner);
    }
}

//======================================================================================================================
//gets the information on a holoemote from the loaded db data
//
HoloStruct* EntertainerManager::getHoloEmoteByCRC(uint32 crc)
{

    HoloEmoteEffects::iterator it = mHoloList.begin();
    //bool found = false;
    while(it != mHoloList.end())
    {
        if ((*it)->pCRC == crc)
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

//======================================================================================================================
//gets the information on a holoemote from the loaded db data
//
HoloStruct* EntertainerManager::getHoloEmoteByClientCRC(uint32 crc)
{

    HoloEmoteEffects::iterator it = mHoloList.begin();
    //bool found = false;
    while(it != mHoloList.end())
    {
        if ((*it)->pClientCRC == crc)
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

//======================================================================================================================

HoloStruct* EntertainerManager::getHoloEmoteIdbyName(BString name)
{

    HoloEmoteEffects::iterator it = mHoloList.begin();
    //bool found = false;
    while(it != mHoloList.end())
    {
        if (BString((*it)->pEmoteName).getCrc() == name.getCrc())
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

//=============================================================================
// One change of the body: applied, with its columns of character_appearance for the
// database. What it is worth, 0 if the customer looked like that already.
//

uint32 EntertainerManager::commitIdheight(PlayerObject* customer, float value, DesignColumns& columns)
{
    const std::string			species	= speciesOf(customer);
    const common::DesignHeight*	height	= common::FindDesignHeight(species);
    const IDStruct*				control	= getIDAttribute(BString("height").getCrc(), BString(species.c_str()).getCrc());
    if(!height || !control)
        return 0;

    const float	scale	= common::DesignScale(*height, value);
    const bool	changed	= std::fabs(customer->getScale() - scale) > 0.0005f;
    customer->setScale(scale);

    int8 column[32];
    snprintf(column, sizeof(column), "scale = %.4f", scale);
    columns.push_back(column);
    return changed ? control->XP : 0;
}

//=============================================================================

uint32 EntertainerManager::commitIdColor(PlayerObject* customer, BString attribute, uint16 value, DesignColumns& columns)
{
    const IDStruct* control = getIDAttribute(attribute.getCrc(), BString(speciesOf(customer).c_str()).getCrc());
    if(!control)
        return 0;

    if(!control->hair)
        return putVariable(customer, control->Atr1ID, control->Atr1Name, value, columns) ? control->XP : 0;

    TangibleObject* hair = dynamic_cast<TangibleObject*>(customer->getHair());
    if(!hair)
        return 0;

    const uint8		index	= static_cast<uint8>(control->Atr1ID);
    const uint16	stored	= ::common::StoredColor(value);
    const bool		changed	= hair->getCustomization(index) != stored;

    hair->setCustomization(index, stored, 3);
    columns.push_back(std::string(control->Atr1Name) + " = " + std::to_string(stored));

    //update object clientside
    // now update the hair customization string
    gMessageLib->sendUpdateCustomization_InRange(hair,customer);

    //Udate equiplist
    //the equiplist is what makes us have the right hair and clothes in the ID ui
    //additionally it updates the hair properly on the login ui after change

    //make sure were not wearing a helmet
    TangibleObject* hairSlot = dynamic_cast<TangibleObject*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hair));
    if(hairSlot&&hairSlot->getTangibleType() == TanType_Hair)
    {
        customer->getEquipManager()->removeEquippedObject(CreatureEquipSlot_Hair);
        gMessageLib->sendEquippedListUpdate_InRange(customer);

        customer->getEquipManager()->addEquippedObject(CreatureEquipSlot_Hair,hair);
        gMessageLib->sendEquippedListUpdate_InRange(customer);
    }
    //sends to inRange by default
    //cant get the update to work as intended :(
    //gMessageLib->sendEquippedItemUpdate_InRange(customer,hair->getId());

    return changed ? control->XP : 0;
}

//=============================================================================
// Two variables are the two sides of one feature, like thin and fat: the slider's middle is
// neither of them.
//

uint32 EntertainerManager::commitIdAttribute(PlayerObject* customer, BString attribute, float value, DesignColumns& columns)
{
    const IDStruct* control = getIDAttribute(attribute.getCrc(), BString(speciesOf(customer).c_str()).getCrc());
    if(!control)
        return 0;

    bool changed = false;
    if(control->Atr1ID == kChestVariable)
    {
        // a signed number of two bytes, each with a column of its own
        const uint16 chest = static_cast<uint16>(common::DesignChestValue(value));
        changed = putVariable(customer, kChestLow, "ABFF", chest & 0xff, columns);
        if(putVariable(customer, kChestHigh, "AB2FF", chest >> 8, columns))
            changed = true;

        // as one byte it would come later in the string and count instead
        customer->setCustomization(kChestVariable, 0);
        columns.push_back("`2BFF` = 0");
    }
    else if(control->Atr2ID)
    {
        const common::DesignPair pair = common::DesignPairValues(value, control->divider);
        changed = putVariable(customer, control->Atr1ID, control->Atr1Name, pair.right, columns);
        if(putVariable(customer, control->Atr2ID, control->Atr2Name, pair.left, columns))
            changed = true;
    }
    else
        changed = putVariable(customer, control->Atr1ID, control->Atr1Name, common::DesignSliderValue(value, 0, control->divider), columns);

    return changed ? control->XP : 0;
}

//=============================================================================
//gets called by commitIdChanges to
//apply the Hair changes; false if it is the style he has
//
bool EntertainerManager::applyHair(PlayerObject* customer,BString newHairString, DesignColumns& columns)
{
	// The hair template comes from the client: it must be at least the
	// "object/tangible/hair/<species>/" prefix (its file name is read from
	// after it) and short enough for the model string.
	const uint32 hairPrefix = 22 + customer->getSpeciesString().getLength();
	if(newHairString.getLength() && (newHairString.getLength() <= hairPrefix || newHairString.getLength() > 100))
	{
		LOG(WARNING) << "Image design: refused hair template of " << newHairString.getLength() << " characters";
		return false;
	}

	int8 tmpHair[128] = "";
	if(newHairString.getLength())
		snprintf(tmpHair,sizeof(tmpHair),"object/tangible/hair/%s/shared_%s",customer->getSpeciesString().getAnsi(),&newHairString.getAnsi()[hairPrefix]);

	//the reason the hair is unequipped when wearing a helmet is because otherwise parts of the hair looked out of the helmet, which plainly looks stupid

	//hark the equiplist might contain a helmet at this spot
	TangibleObject*				playerHair		= dynamic_cast<TangibleObject*>(customer->getHair());//dynamic_cast<TangibleObject*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hair));
	TangibleObject*				playerHairSlot	= dynamic_cast<TangibleObject*>(customer->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hair));

	if(playerHair ? !strcmp(tmpHair, playerHair->getModelString().getAnsi()) : !newHairString.getLength())
		return false;

	bool hairEquipped;
	//do we need to equip the hair or are we wearing a helmet????
	if(!playerHairSlot)
		hairEquipped = true;//not technically equipped BUT were NOT wearing a helmet
	else
		hairEquipped = (playerHairSlot->getTangibleType() == TanType_Hair);

	// the new hair keeps the old one's colours
	uint16						colors[3]		= { 0, 0, 0 };

	if(playerHair)
	{
		colors[1] = playerHair->getCustomization(1);
		colors[2] = playerHair->getCustomization(2);

		//are we wearing a helmet ? if not we need to update the world
		if(hairEquipped)
		{
			//Udate equiplist
			customer->getEquipManager()->removeEquippedObject(CreatureEquipSlot_Hair);
			
			gContainerManager->updateEquipListToRegisteredPlayers(customer);
		}
		// Unregister the old hair from everyone watching the customer (which
		// also destroys it on their clients) before deleting it.
		// destroyObjectToRegisteredPlayers looked the hair up in the world's
		// object map, where hair isn't, so nobody was unregistered: the
		// players kept a dangling pointer, and the new hair, often given the
		// same address, failed the "already known" assert in
		// registerPlayerToContainer.
		gContainerManager->sendToRegisteredWatchers(customer, [playerHair] (PlayerObject* const watcher) {
			gContainerManager->unRegisterPlayerFromContainer(playerHair, watcher);
		});

		//destroy serverside
		delete(playerHair);
		customer->setHair(NULL);

	}

	//do we have new hair ??
	if(newHairString.getLength())
	{
		playerHair		= new TangibleObject();
		customer->setHair(playerHair);

		playerHair->setId(customer->getId() + 8);
		playerHair->setParentId(customer->getId());
		playerHair->setModelString(tmpHair);
		playerHair->setTangibleGroup(TanGroup_Hair);
		playerHair->setTangibleType(TanType_Hair);
		playerHair->setName("hair");
		playerHair->setNameFile("hair_name");
		playerHair->setCustomization(1, colors[1], 3);
		playerHair->setCustomization(2, colors[2], 3);

		// now update the modelstring in the creo6 equipped list and the corresponding tano
		//are we wearing a helmet ? if not we need to update the world
		if(hairEquipped)
		{
			customer->getEquipManager()->addEquippedObject(CreatureEquipSlot_Hair,playerHair);
			
			gContainerManager->updateEquipListToRegisteredPlayers(customer);
			gContainerManager->createObjectToRegisteredPlayers(customer,playerHair);

		}
	}

	// update the db, also when a helmet hides it. The colours go with the other
	// changes: a new one comes after them there.
	mDatabase->executePreparedAsync(NULL, NULL,
		std::string("UPDATE ") + mDatabase->galaxy() + ".character_appearance set hair = ? where character_id = " + std::to_string(customer->getId()),
		{newHairString.getAnsi()});
	columns.push_back("hair1 = " + std::to_string(colors[1]));
	columns.push_back("hair2 = " + std::to_string(colors[2]));
	return true;
}

//=============================================================================
// The customer has not accepted in time. The designer's window closed with the commit.
//
bool EntertainerManager::handleImagedesignTimeOut(CreatureObject* designer)
{
    auto it = mImageDesigns.find(designer->getId());
    if(it == mImageDesigns.end())
        return false;

    const ImageDesign design = _endImageDesign(it->first);
    if(PlayerObject* customer = playerById(design.customer))
        gMessageLib->sendIDEndMessage(customer, design, false);
    return false;
}

//=============================================================================
//commits the changes of the ID session
//
void EntertainerManager::commitIdChanges(PlayerObject* customer,PlayerObject* designer, const ImageDesign& design)
{
    if(designer && designer->getHam()->checkMainPools(0,0,kMindCost))
        designer->getHam()->updatePropertyValue(HamBar_Mind,HamProperty_CurrentHitpoints,-kMindCost);

    // Whatever is changed in one session, the experience is for one change, and only if there
    // is one (swganh wiki, "Image Design Experience (Game Mechanics)", read 2026-12-23). The wiki
    // has the first; which that was the messages don't tell, so it is the one worth most.
    // Nothing for what the customer has already: reconstructed.
    uint32			xP = 0;
    DesignColumns	columns;

    std::string     changed;    // for the scripts
    const auto better = [&xP, &changed] (const std::string& what, uint32 experience) {
        changed += experience ? (changed.empty() ? "" : " ") + what : "";
        xP = std::max(xP, experience);
    };

    //the hair first, the colors may be for it
    if(design.hairSet && applyHair(customer,design.hair,columns))
        better("hair", kHairExperience);

    for(const auto& attribute : design.attributes)
    {
        if(attribute.first.getCrc() == BString("height").getCrc())
            better("height", commitIdheight(customer, attribute.second, columns));
        else
            better(attribute.first.getAnsi(), commitIdAttribute(customer, attribute.first, attribute.second, columns));
    }
    for(const auto& color : design.colors)
        better(color.first.getAnsi(), commitIdColor(customer, color.first, color.second, columns));

    if(!columns.empty())
    {
        std::string set;
        for(const std::string& column : columns)
            set += (set.empty() ? "" : ", ") + column;
        mDatabase->executeSqlAsync(NULL, NULL, "UPDATE %s.character_appearance SET %s WHERE character_id = %" PRIu64 "",
            mDatabase->galaxy(), set.c_str(), customer->getId());
    }

    //build plus send customization
    //please note that hair object customizatio is send updated and maintained b ycommitIdColor
    customer->buildCustomization(customer->getCustomization());

    gMessageLib->sendCustomizationUpdateCreo3(customer);
    gMessageLib->sendScaleUpdateCreo3(customer);

    //Holoemotes
    if(design.holoEmote.getLength() && applyHoloEmote(customer,design.holoEmote))
        xP = std::max(xP, kHoloEmoteExperience);

    //only half XP if you design yourself
    if(designer == customer)
        xP /= 2;

    if(design.migrateStats && migrateStats(customer, customer->getHam()->getTargetStats()))
        xP = std::max(xP, kMigrationExperience);

    if(designer && xP)
        gSkillManager->addExperience(XpType_imagedesigner,xP,designer);

    if(designer && !changed.empty())
        gScriptEngine->raiseEvent(ScriptEvent("image_designed", designer->getId(), customer->getId()).set("changed", changed));
}

//=============================================================================
//Holoemot data is retrieved and the HoloEmote applied to the player Object
//false if he has it already, with all its charges

bool EntertainerManager::applyHoloEmote(PlayerObject* customer,BString holoEmote)
{
    //get the Data
    HoloStruct* myEmote = getHoloEmoteByClientCRC(holoEmote.getCrc());
    if(!myEmote)
    {
        return false;
    }

    const bool changed = customer->getHoloEmote() != myEmote->pCRC || customer->getHoloCharge() != kHoloEmoteCharges;

    //update the PlayerObject
    customer->setHoloEmote(myEmote->pCRC);
    customer->setHoloCharge(kHoloEmoteCharges);

    //update the db
    int8 sql[512];
    EntertainerManagerAsyncContainer* asyncContainer;
    asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_NULL,0);
    asyncContainer->customer = customer;

    sprintf(sql,"call %s.sp_CharacterHoloEmoteCreate(%" PRIu64 ",%u,%u)",mDatabase->galaxy(), customer->getId(),myEmote->pCRC,kHoloEmoteCharges);
    mDatabase->executeProcedureAsync(this,asyncContainer,sql);


    //send message box holoemote bought

    bool lotsOfStuff = false;

    if(!strcmp(myEmote->pEmoteName,"all"))
    {
        lotsOfStuff = true;
    }

    //just give help
    int8 sql1[512];

    if(lotsOfStuff)
    {
        sprintf(sql1,"Your Holo-Emote generator can play all Holo-Emotes available. You have %u charges remaining."
                "\xa To play your Holo-Emote type \x2fholoemote \x3cname\x3e.\xa To delete your Holo-Emote type \x2fholoemote delete. "
                "\xa Purchasing a new Holo-Emote will automatically delete your current Holo-Emote.",customer->getHoloCharge());

        sprintf(sql,"%s \xa \xa The available Holo-Emote names are: \xa \xa"
                "Beehive \x9 \x9 Blossom \x9 Brainstorm \xa"
                "Bubblehead \x9 Bullhorns \x9 Butterflies \xa"
                "Champagne \x9 Haunted \x9 Hearts \xa"
                "Hologlitter \x9 \x9 Holonotes \x9 Imperial \xa"
                "Kitty \x9 \x9 \x9 Phonytail \x9 Rebel \xa"
                "Sparky",sql1);
    }
    else
    {
        sprintf(sql,"Your current Holo Emote is %s.\xa You have %u charges remaining."
                "\xa To play your Holo-Emote type \x2fholoemote %s.\xa To delete your Holo-Emote type \x2fholoemote delete. "
                "\xa Purchasing a new Holo-Emote will automatically delete your current Holo-Emote.",myEmote->pEmoteName,customer->getHoloCharge(),myEmote->pEmoteName);
    }



    gUIManager->createNewMessageBox(NULL,"holoHelpOff","Holo-Emote Help",sql,customer);
    return changed;
}

//=============================================================================


