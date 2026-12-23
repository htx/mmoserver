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
#include "ScriptEngine/ScriptEngine.h"

#include "Utils/logger.h"

#include "Buff.h"
#include "Instrument.h"
#include "MissionManager.h"
#include "nonPersistantObjectFactory.h"
#include "PlayerObject.h"
#include "PlayerEnums.h"
#include "StateManager.h"
#include "UIManager.h"
#include "UIListBox.h"
#include "WorldManager.h"
#include "Weapon.h"

#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"
#include "Utils/utils.h"

namespace
{
    // a dance or song begun, or changed to
    void tellScripts(PlayerObject *performer, bool music, const std::string &name)
    {
        gScriptEngine->raiseEvent(ScriptEvent("performance_started", performer->getId())
            .set("music", music ? 1.0 : 0.0)
            .set("performance", name));
    }

    // how far an audience stays entertained (m)
    const float kAudienceRange = 60.0f;

    // the performance buffs (wiki "Mind Buffing (Game Mechanics)"; the minute since Publish 13)
    const uint32 kBuffMaxSeconds = 2 * 60 * 60;
    const int32 kBuffMaxPercent = 125;
    const uint32 kBuffFlourishesPerTick = 5;
    const uint64 kBuffMinWatchMs = 60 * 1000;
    // how far a placed instrument is reached to play it (m; not verified)
    const float kInstrumentRange = 6.0f;

    PlayerObject *performerById(uint64 id)
    {
        return id ? dynamic_cast<PlayerObject *>(gWorldManager->getObjectById(id)) : nullptr;
    }

    // a player's name, for messages that can reach clients after they no longer know it (the
    // performer logging out: its object is gone there before its performance ends here)
    std::wstring nameOf(CreatureObject *creature)
    {
        std::string name = creature->getFirstName().getAnsi() ? creature->getFirstName().getAnsi() : "";
        if (creature->getLastName().getLength() > 0)
            name += std::string(" ") + creature->getLastName().getAnsi();
        return std::wstring(name.begin(), name.end());
    }

    // "<performer> ..." to someone else: by id and name
    ::common::OutOfBand aboutPerformer(const char *entry, PlayerObject *performer)
    {
        return ::common::OutOfBand("performance", entry, performer->getId(), "", "", nameOf(performer));
    }

    // the instruments placed where they're played (an omni box, a nalargon), not held
    bool isPlaceableInstrument(uint32 itemType)
    {
        return itemType == ItemType_Nalargon || itemType == ItemType_omni_box || itemType == ItemType_nalargon_max_reebo;
    }

    // the instrument in the player's hand; NULL if none
    Item *equippedInstrument(PlayerObject *player)
    {
        Item *item = dynamic_cast<Item *>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left));
        return item && item->getItemFamily() == ItemFamily_Instrument ? item : nullptr;
    }

    // something other than the unarmed default weapon in hand (a weapon, an instrument)
    bool holdsSomethingBesidesDefaultWeapon(PlayerObject *player)
    {
        Object *held = player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Hold_Left);
        return held && held != player->getEquipManager()->getDefaultWeapon();
    }
}


#ifdef WIN32
#undef ERROR
#endif

bool EntertainerManager::mInsFlag = false;
EntertainerManager *EntertainerManager::mSingleton = NULL;

//======================================================================================================================

EntertainerManagerAsyncContainer::EntertainerManagerAsyncContainer(EMQueryType qt, DispatchClient *client) : mQueryType(qt),
                                                                                                             mClient(client)
{
}

//======================================================================================================================

EntertainerManagerAsyncContainer::~EntertainerManagerAsyncContainer()
{
}

//======================================================================================================================

EntertainerManager::EntertainerManager(Database *database, MessageDispatch *dispatch)
{
    mDatabase = database;
    mMessageDispatch = dispatch;
    EntertainerManagerAsyncContainer *asyncContainer;

    // load our performance Data
    asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_LoadPerformances, 0);
    mDatabase->executeSqlAsync(this, asyncContainer, "SELECT performanceName, instrumentAudioId, InstrumenType, danceVisualId,	actionPointPerLoop"
                                                     ",loopDuration,	florushXpMod,	healMindWound,	healShockWound, MusicVisualId FROM %s.entertainer_performances",
                               mDatabase->galaxy());

    // load our attribute data for ID
    asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_LoadIDAttributes, 0);
    mDatabase->executeSqlAsync(this, asyncContainer, "SELECT CustomizationCRC, SpeciesCRC, Atr1ID, Atr1Name, Atr2ID, Atr2Name, XP, Hair, divider FROM %s.id_attributes",
                               mDatabase->galaxy());

    // load our holoemote Data
    asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_LoadHoloEmotes, 0);
    mDatabase->executeSqlAsync(this, asyncContainer, "SELECT crc, effect_id, name, hair_skill FROM %s.holoemote", mDatabase->galaxy());

    // what an image designer needs for each change
    asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_LoadDesignControls, 0);
    mDatabase->executeSqlAsync(this, asyncContainer, "SELECT species, control, skillmod_id, skill_value, colors, creation_colors FROM %s.image_design_controls", mDatabase->galaxy());
    asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_LoadDesignHair, 0);
    mDatabase->executeSqlAsync(this, asyncContainer, "SELECT species, template, skill_value FROM %s.image_design_hair", mDatabase->galaxy());
}

//======================================================================================================================

EntertainerManager::~EntertainerManager()
{
    Shutdown();
    mInsFlag = false;
    mSingleton = NULL;
}
//======================================================================================================================

EntertainerManager *EntertainerManager::Init(Database *database, MessageDispatch *dispatch)
{
    if (!mInsFlag)
    {
        mSingleton = new EntertainerManager(database, dispatch);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;
}

//======================================================================================================================

void EntertainerManager::Shutdown()
{
    for (PerformanceStruct *performance : mPerformanceList)
        delete performance;
    mPerformanceList.clear();
    for (IDStruct *attribute : mIDList)
        delete attribute;
    mIDList.clear();
    for (HoloStruct *holo : mHoloList)
        delete holo;
    mHoloList.clear();
}

bool EntertainerManager::checkAudience(PlayerObject *entertainer, CreatureObject *audience)
{
    AudienceList *list = entertainer->getAudienceList();
    uint64 id = audience->getId();
    return std::any_of(list->begin(), list->end(), [id](CreatureObject *member) { return member->getId() == id; });
}

//======================================================================================================================
// adds a player to the entertainers audience
//======================================================================================================================

void EntertainerManager::addAudience(PlayerObject *entertainer, CreatureObject *audience)
{
    entertainer->getAudienceList()->push_back(audience);
}

//======================================================================================================================
// shows a list of all the outcasts
//======================================================================================================================

void EntertainerManager::showOutcastList(PlayerObject *entertainer)
{
    DenyServiceList *deniedAudienceList = entertainer->getDenyAudienceList();
    if (deniedAudienceList->empty())
    {
        gMessageLib->SendSystemMessage(L"Your deny service list is empty.", entertainer);
        return;
    }

    std::string sql = std::string("SELECT firstname FROM ") + mDatabase->galaxy() + ".characters WHERE id IN (";
    for (DenyServiceList::iterator it = deniedAudienceList->begin(); it != deniedAudienceList->end(); ++it)
    {
        if (it != deniedAudienceList->begin())
            sql += ",";
        sql += std::to_string(*it);
    }
    sql += ")";

    EntertainerManagerAsyncContainer *asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_DenyServiceListNames, 0);
    asyncContainer->performer = entertainer;
    mDatabase->executeSqlAsyncNoArguments(this, asyncContainer, sql.c_str());
}

//======================================================================================================================
// toggle a player on the entertainers denyServiceList
//======================================================================================================================

void EntertainerManager::toggleOutcastId(PlayerObject *entertainer, uint64 outCastId, BString outCastName)
{
    // check if the player is already on our list - add or remove the player

    DenyServiceList *deniedAudienceList = entertainer->getDenyAudienceList();
    DenyServiceList::iterator denieIt = deniedAudienceList->begin();

    bool found = false;
    while (denieIt != deniedAudienceList->end())
    {
        if (outCastId == (*denieIt))
        {
            found = true;
            // found it already on our list?????? -> remove it
            deniedAudienceList->erase(denieIt);
            break;
        }
        denieIt++;
    }

    if (found)
    {
        // tell its gone and dustoff
        PlayerObject *outCast = (PlayerObject *)gWorldManager->getObjectById(outCastId);
        if (outCast)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "deny_service_remove_other", entertainer->getId(), 0, 0, 0, 0.0f), outCast);
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "deny_service_remove_self", 0, outCastId, 0, 0, 0.0f), entertainer);
        }
        else
        {
            outCastName.convert(BSTRType_Unicode16);
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "deny_service_remove_self", L"", outCastName.getUnicode16(), L"", 0, 0.0f), entertainer);
        }
        // remove it from the db
        int8 sql[150];
        sprintf(sql, "DELETE FROM %s.entertainer_deny_service WHERE entertainer_id = '%" PRIu64 "' and outcast_id = '%" PRIu64 "'", mDatabase->galaxy(), entertainer->getId(), outCastId);

        EntertainerManagerAsyncContainer *asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_NULL, 0);
        mDatabase->executeSqlAsync(this, asyncContainer, sql);

        return;
    }

    // add it
    PlayerObject *outCast = (PlayerObject *)gWorldManager->getObjectById(outCastId);
    if (outCast)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "deny_service_add_other", entertainer->getId(), 0, 0, 0, 0.0f), outCast);
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "deny_service_add_self", 0, outCastId, 0, 0, 0.0f), entertainer);
    }
    else
    {
        outCastName.convert(BSTRType_Unicode16);
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "deny_service_add_self", L"", outCastName.getUnicode16(), L"", 0, 0.0f), entertainer);
    }
    deniedAudienceList->push_back(outCastId);

    // add it to the db
    int8 sql[100];
    sprintf(sql, "INSERT INTO %s.entertainer_deny_service VALUES(%" PRIu64 ",%" PRIu64 ")", mDatabase->galaxy(), entertainer->getId(), outCastId);

    EntertainerManagerAsyncContainer *asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_NULL, 0);
    mDatabase->executeSqlAsync(this, asyncContainer, sql);
}

//======================================================================================================================
// verifies if a player is on an entertainers denyservice List
//======================================================================================================================
bool EntertainerManager::checkDenyServiceList(PlayerObject *audience, PlayerObject *entertainer)
{
    DenyServiceList *deniedAudienceList = entertainer->getDenyAudienceList();
    return std::find(deniedAudienceList->begin(), deniedAudienceList->end(), audience->getId()) != deniedAudienceList->end();
}

//======================================================================================================================
// verifies if a player exists in the db
//======================================================================================================================
void EntertainerManager::verifyOutcastName(PlayerObject *entertainer, BString outCastName)
{
    // we'll need the id only
    std::string sql = std::string("SELECT id FROM ") + mDatabase->galaxy() + ".characters c WHERE c.firstname = ?";

    EntertainerManagerAsyncContainer *asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_DenyServiceFindName, 0);
    asyncContainer->performer = entertainer;
    asyncContainer->outCastName = outCastName;

    mDatabase->executePreparedAsync(this, asyncContainer, sql, {outCastName.getAnsi()});
}

//======================================================================================================================
// removes a player from the audiencelist of an entertainer
//======================================================================================================================
void EntertainerManager::removeAudience(PlayerObject *entertainer, CreatureObject *audience)
{
    uint64 id = audience->getId();
    entertainer->getAudienceList()->remove_if([id](CreatureObject *member) { return member->getId() == id; });
}

//======================================================================================================================
// looks up the data for a specific performance
//======================================================================================================================
PerformanceStruct *EntertainerManager::getPerformance(BString performance, uint32 type)
{
    PerformanceList::iterator it = mPerformanceList.begin();
    while (it != mPerformanceList.end())
    {
        if (BString((*it)->performanceName).getCrc() == performance.getCrc())
        {
            if ((*it)->requiredInstrument == type)
            {
                return (*it);
            }
        }
        it++;
    }

    return NULL;
}

//======================================================================================================================
// looks up the data for a specific ImageDesign Attribute
//======================================================================================================================
IDStruct *EntertainerManager::getIDAttribute(uint32 CustomizationCRC, uint32 SpeciesCRC)
{
    IdList::iterator it = mIDList.begin();
    while (it != mIDList.end())
    {
        if (((*it)->CustomizationCRC == CustomizationCRC) && ((*it)->SpeciesCRC == SpeciesCRC))
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

IDStruct *EntertainerManager::getIDAttribute(uint32 CustomizationCRC)
{
    IdList::iterator it = mIDList.begin();
    while (it != mIDList.end())
    {
        if ((*it)->CustomizationCRC == CustomizationCRC)
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

//======================================================================================================================
// looks up the data for a specific performance
//======================================================================================================================

PerformanceStruct *EntertainerManager::getPerformance(BString performance)
{

    PerformanceList::iterator it = mPerformanceList.begin();
    while (it != mPerformanceList.end())
    {
        if (BString((*it)->performanceName).getCrc() == performance.getCrc())
        {
            return (*it);
        }
        it++;
    }

    return NULL;
}

//=======================================================================================================================
void EntertainerManager::handleDatabaseJobComplete(void *ref, DatabaseResult *result)
{
    EntertainerManagerAsyncContainer *asynContainer = (EntertainerManagerAsyncContainer *)ref;

    // A prepared statement that failed (logged) has no result.
    if (!result)
    {
        if (asynContainer->mQueryType == EMQuery_IDFinances)
            _imageDesignPaid(asynContainer, false);
        SAFE_DELETE(asynContainer);
        return;
    }

    switch (asynContainer->mQueryType)
    {
    case EMQuery_IDFinances:
    {
        uint32 error = 1;
        DataBinding *binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32, 0, 4);
        result->getNextRow(binding, &error);
        mDatabase->destroyDataBinding(binding);

        _imageDesignPaid(asynContainer, error == 0);
    }
    break;

    case EMQuery_LoadHoloEmotes:
    {
        HoloStruct *holo;

        DataBinding *binding = mDatabase->createDataBinding(4);
        binding->addField(DFT_uint32, offsetof(HoloStruct, pCRC), 4, 0);
        binding->addField(DFT_uint32, offsetof(HoloStruct, pId), 4, 1);
        binding->addField(DFT_string, offsetof(HoloStruct, pEmoteName), 32, 2);
        binding->addField(DFT_uint32, offsetof(HoloStruct, pHairSkill), 4, 3);

        uint64 count;
        count = result->getRowCount();

        for (uint64 i = 0; i < count; i++)
        {
            holo = new (HoloStruct);
            result->getNextRow(binding, holo);
            mHoloList.push_back(holo);
            BString emote("holoemote_");
            emote << holo->pEmoteName;
            holo->pClientCRC = emote.getCrc();

            emote = holo->pEmoteName;
            holo->pCRC = emote.getCrc();
        }
        mDatabase->destroyDataBinding(binding);

        if (count)
        {
            LOG(INFO) << "Loaded " << count << " holo emotes";
        }
    }
    break;

    case EMQuery_LoadDesignControls:
    {
        DataBinding *binding = mDatabase->createDataBinding(6);
        binding->addField(DFT_string, offsetof(DesignControl, species), 32, 0);
        binding->addField(DFT_string, offsetof(DesignControl, control), 48, 1);
        binding->addField(DFT_uint32, offsetof(DesignControl, skillMod), 4, 2);
        binding->addField(DFT_uint32, offsetof(DesignControl, skillValue), 4, 3);
        binding->addField(DFT_uint32, offsetof(DesignControl, colors), 4, 4);
        binding->addField(DFT_uint32, offsetof(DesignControl, creationColors), 4, 5);

        uint64 count = result->getRowCount();
        for (uint64 i = 0; i < count; i++)
        {
            DesignControl control;
            result->getNextRow(binding, &control);
            mDesignControls[std::make_pair(std::string(control.species), std::string(control.control))] = control;
        }
        mDatabase->destroyDataBinding(binding);

        LOG(INFO) << "Loaded " << count << " image design controls";
    }
    break;

    case EMQuery_LoadDesignHair:
    {
        DataBinding *binding = mDatabase->createDataBinding(3);
        binding->addField(DFT_string, offsetof(DesignHair, species), 32, 0);
        binding->addField(DFT_string, offsetof(DesignHair, hair), 100, 1);
        binding->addField(DFT_uint32, offsetof(DesignHair, skillValue), 4, 2);

        uint64 count = result->getRowCount();
        for (uint64 i = 0; i < count; i++)
        {
            DesignHair hair;
            result->getNextRow(binding, &hair);
            mDesignHair[std::make_pair(std::string(hair.species), std::string(hair.hair))] = hair.skillValue;
        }
        mDatabase->destroyDataBinding(binding);

        LOG(INFO) << "Loaded " << count << " image design hair styles";
    }
    break;

    case EMQuery_IDMigrateStats:
    {
        // either may have left meanwhile
        PlayerObject *customer = dynamic_cast<PlayerObject *>(gWorldManager->getObjectById(asynContainer->design->customer));
        PlayerObject *designer = dynamic_cast<PlayerObject *>(gWorldManager->getObjectById(asynContainer->design->designer));

        int8 sql[1024];
        StatTargets theTargets;

        DataBinding *binding = mDatabase->createDataBinding(9);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetHealth), 4, 0);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetStrength), 4, 1);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetConstitution), 4, 2);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetAction), 4, 3);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetQuickness), 4, 4);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetStamina), 4, 5);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetMind), 4, 6);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetFocus), 4, 7);
        binding->addField(DFT_uint32, offsetof(StatTargets, TargetWillpower), 4, 8);

        uint64 count = result->getRowCount();
        // make sure we have some values set in case the statmigration table wont hold anything on us
        if (count != 1 || !customer)
        {
            // no stats set, do nothing
        }
        else
        {

            // stats set update ham plus check
            result->getNextRow(binding, &theTargets);
            Ham *pHam = customer->getHam();
            uint64 currentAmount = pHam->getTotalHamCount();

            // 64 bits: nine numbers from the client can wrap 32
            uint64 nextAmount = theTargets.TargetHealth;
            nextAmount += theTargets.TargetStrength;
            nextAmount += theTargets.TargetConstitution;
            nextAmount += theTargets.TargetAction;
            nextAmount += theTargets.TargetQuickness;
            nextAmount += theTargets.TargetStamina;
            nextAmount += theTargets.TargetMind;
            nextAmount += theTargets.TargetFocus;
            nextAmount += theTargets.TargetWillpower;

            if (currentAmount == nextAmount)
            {
                int32 value;

                value = theTargets.TargetHealth - pHam->getPropertyValue(HamBar_Health, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Health, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetStrength - pHam->getPropertyValue(HamBar_Strength, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Strength, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetConstitution - pHam->getPropertyValue(HamBar_Constitution, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Constitution, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetAction - pHam->getPropertyValue(HamBar_Action, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Action, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetQuickness - pHam->getPropertyValue(HamBar_Quickness, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Quickness, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetStamina - pHam->getPropertyValue(HamBar_Stamina, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Stamina, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetMind - pHam->getPropertyValue(HamBar_Mind, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Mind, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetFocus - pHam->getPropertyValue(HamBar_Focus, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Focus, HamProperty_BaseHitpoints, value, true);

                value = theTargets.TargetWillpower - pHam->getPropertyValue(HamBar_Willpower, HamProperty_BaseHitpoints);
                pHam->updatePropertyValue(HamBar_Willpower, HamProperty_BaseHitpoints, value, true);

                // now the db
                EntertainerManagerAsyncContainer *asyncContainer;

                asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_NULL, 0);
                sprintf(sql, "UPDATE %s.character_attributes SET health_max = %i, strength_max = %i, constitution_max = %i, action_max = %i, quickness_max = %i, stamina_max = %i, mind_max = %i, focus_max = %i, willpower_max = %i where character_id = %" PRIu64 "", mDatabase->galaxy(), theTargets.TargetHealth, theTargets.TargetStrength, theTargets.TargetConstitution, theTargets.TargetAction, theTargets.TargetQuickness, theTargets.TargetStamina, theTargets.TargetMind, theTargets.TargetFocus, theTargets.TargetWillpower, customer->getId());
                mDatabase->executeSqlAsync(this, asyncContainer, sql);

                asyncContainer = new EntertainerManagerAsyncContainer(EMQuery_NULL, 0);
                sprintf(sql, "UPDATE %s.character_attributes SET health_current = %i, strength_current = %i, constitution_current = %i, action_current = %i, quickness_current = %i, stamina_current = %i, mind_current = %i, focus_current = %i, willpower_current = %i where character_id = %" PRIu64 "", mDatabase->galaxy(), theTargets.TargetHealth, theTargets.TargetStrength, theTargets.TargetConstitution, theTargets.TargetAction, theTargets.TargetQuickness, theTargets.TargetStamina, theTargets.TargetMind, theTargets.TargetFocus, theTargets.TargetWillpower, customer->getId());
                mDatabase->executeSqlAsync(this, asyncContainer, sql);

                if (designer)
                    gSkillManager->addExperience(XpType_imagedesigner, 2000, designer);
            }
            else
            {
                // somebodies trying to cheat here
                LOG(ERR) << "newHamCount != oldHamCount ";
            }
        }

        mDatabase->destroyDataBinding(binding);
    }
    break;

    case EMQuery_DenyServiceListNames:
    {
        BString outCast;
        outCast.setLength(40);
        BStringVector availableOutCasts;

        DataBinding *binding;
        binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_bstring, 0, 36);
        uint64 count;
        count = result->getRowCount();
        if (count > 0)
        {
            for (uint64 i = 0; i < count; i++)
            {
                result->getNextRow(binding, &outCast);
                availableOutCasts.push_back(outCast);
            }

            gUIManager->createNewListBox(asynContainer->performer, "handleselectoutcast", "select whom to delete from your deny service list", "", availableOutCasts, asynContainer->performer, SUI_Window_SelectOutcast_Listbox, SUI_LB_OK);
        }
        mDatabase->destroyDataBinding(binding);
    }
    break;
    case EMQuery_DenyServiceFindName:
    {
        uint64 outCastId;
        outCastId = 0;

        DataBinding *binding;
        binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint64, 0, 8);
        uint64 count;
        count = result->getRowCount();
        if (count == 1)
        {
            result->getNextRow(binding, &outCastId);
        }

        mDatabase->destroyDataBinding(binding);

        PlayerObject *entertainer = asynContainer->performer;
        // is it valid?
        if (outCastId != 0)
        {
            // ok the player exists and will now be added to / removed from our DenyserviceList
            toggleOutcastId(entertainer, outCastId, asynContainer->outCastName);
        }
        else
        {
            int8 str[111];
            snprintf(str, sizeof(str), "'%s' does not exist in the known universe", asynContainer->outCastName.getAnsi());
            BString sstr;
            sstr = BString(str);
            sstr.convert(BSTRType_Unicode16);
            gMessageLib->SendSystemMessage(sstr.getUnicode16(), entertainer);
        }
    }
    break;

    case EMQuery_LoadIDAttributes:
    {

        DataBinding *binding;
        binding = mDatabase->createDataBinding(9);
        binding->addField(DFT_uint32, offsetof(IDStruct, CustomizationCRC), 4, 0);
        binding->addField(DFT_uint32, offsetof(IDStruct, SpeciesCRC), 4, 1);
        binding->addField(DFT_uint32, offsetof(IDStruct, Atr1ID), 4, 2);
        binding->addField(DFT_string, offsetof(IDStruct, Atr1Name), 10, 3);
        binding->addField(DFT_uint32, offsetof(IDStruct, Atr2ID), 4, 4);
        binding->addField(DFT_string, offsetof(IDStruct, Atr2Name), 10, 5);
        binding->addField(DFT_uint32, offsetof(IDStruct, XP), 4, 6);
        binding->addField(DFT_uint8, offsetof(IDStruct, hair), 1, 7);
        binding->addField(DFT_uint32, offsetof(IDStruct, divider), 4, 8);

        uint64 count;
        count = result->getRowCount();
        for (uint64 i = 0; i < count; i++)
        {
            IDStruct *idData = new (IDStruct);
            result->getNextRow(binding, idData);
            mIDList.push_back(idData);
        }
        mDatabase->destroyDataBinding(binding);

        if (count)
        {
            LOG(INFO) << "Loaded " << count << " image designer attributes";
        }
    }
    break;

    case EMQuery_LoadPerformances:
    {
        DataBinding *binding;
        binding = mDatabase->createDataBinding(10);
        binding->addField(DFT_string, offsetof(PerformanceStruct, performanceName), 32, 0);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, instrumentAudioId), 4, 1);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, requiredInstrument), 4, 2);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, danceVisualId), 4, 3);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, actionPointPerLoop), 4, 4);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, loopDuration), 4, 5);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, florishXpMod), 4, 6);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, healMindWound), 4, 7);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, healShockWound), 4, 8);
        binding->addField(DFT_uint32, offsetof(PerformanceStruct, musicVisualId), 4, 9);

        uint64 count;
        count = result->getRowCount();
        for (uint64 i = 0; i < count; i++)
        {
            PerformanceStruct *performanceData = new (PerformanceStruct);
            result->getNextRow(binding, performanceData);
            mPerformanceList.push_back(performanceData);
        }
        mDatabase->destroyDataBinding(binding);

        if (count)
        {
            LOG(INFO) << "Loaded " << count << " performances";
        }
    }
    break;

    default:
        break;
    }
    SAFE_DELETE(asynContainer);
}

//=======================================================================================================================
// changes the entertainers dance
//=======================================================================================================================
void EntertainerManager::changeDance(PlayerObject *pEntertainer, BString performance)
{
    PerformanceStruct *mPerformance;
    if (pEntertainer->getPerformingState() == PlayerPerformance_Dance)
    {
        mPerformance = getPerformance(performance);
        if (mPerformance != NULL)
        {
            pEntertainer->setPerformance(mPerformance);

            // dance
            int8 text[32];
            snprintf(text, sizeof(text), "dance_%u", mPerformance->danceVisualId);
            pEntertainer->setCurrentAnimation(BString(text));

            // performancecounter
            gMessageLib->UpdateEntertainerPerfomanceCounter(pEntertainer);
            gMessageLib->sendAnimationString(pEntertainer);
            tellScripts(pEntertainer, false, mPerformance->performanceName);
        }
    }
}

//=======================================================================================================================
// changes the entertainers music
//=======================================================================================================================
void EntertainerManager::changeMusic(PlayerObject *entertainer, BString songString)
{
    PerformanceStruct *performance;

    // look up the old performance - get the Instrumenttype and then
    // grab the new performance for the respective Instrument
    if (entertainer->getPerformingState() == PlayerPerformance_Music)
    {
        PerformanceStruct *perStruct = (PerformanceStruct *)entertainer->getPerformance();
        performance = getPerformance(songString, perStruct->requiredInstrument);
        if (performance != NULL)
        {
            entertainer->setPerformance(performance);

            entertainer->setPerformanceId(performance->instrumentAudioId);
            gMessageLib->sendPerformanceId(entertainer);
            tellScripts(entertainer, true, performance->performanceName);
        }
    }
}

//=======================================================================================================================
// starts a music performance for the specified entertainer
//=======================================================================================================================
void EntertainerManager::startMusicPerformance(PlayerObject *entertainer, BString performance, bool announce)
{
    entertainer->setFlourishCount(0);
    PerformanceStruct *performanceStruct;

    // a musician listens to itself (below): no longer to whom it listened to
    endListening(entertainer, true);

    // need to get the equipped or targeted instrument

    // do we have an instrument?
    uint64 instrumentId = getInstrument(entertainer);
    if (instrumentId == 0)
    {
        entertainer->setPerformingState(PlayerPerformance_None);
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_no_instrument"), entertainer);
        return;
    }

    // check if we are skilled enough to use the instrument
    if (!checkInstrumentSkill(entertainer, instrumentId))
    {
        entertainer->setPerformingState(PlayerPerformance_None);
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_lack_skill_instrument"), entertainer);
        return;
    }

    // get instrument and performance specific information out of the entertainer_performances table

    Item *instrument = dynamic_cast<Item *>(gWorldManager->getObjectById(instrumentId));

    if (instrument)
    {
        performanceStruct = getPerformance(performance, instrument->getItemType());

        if (performanceStruct == NULL)
        {
            entertainer->setPerformingState(PlayerPerformance_None);
            gMessageLib->SendSystemMessage(L"Your instrument cannot be initialized.", entertainer);
            return;
        }
        // music

        // Approach the instrument (a placed one: the musician steps to it).
        if (!approachInstrument(entertainer, instrumentId))
        {
            // out of the instrument's reach (6 m): not playing
            entertainer->setPerformingState(PlayerPerformance_None);
            gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), entertainer);
            return;
        }

        entertainer->setPerformance(performanceStruct);
        // the instrument it plays, for what it plays later (band flourishes, song changes)
        entertainer->setActiveInstrumentId(instrumentId);

        // make sure we get the proper animation
        int8 text[32];
        snprintf(text, sizeof(text), "music_%u", performanceStruct->musicVisualId);
        entertainer->setCurrentAnimation(BString(text));
        gMessageLib->sendAnimationString(entertainer);

        entertainer->setPerformanceId(performanceStruct->instrumentAudioId);
        gMessageLib->sendPerformanceId(entertainer);

        // The musician listens to themselves, as a dancer watches themselves:
        // the client plays a performance's music only for its listeners, so
        // the musician heard nothing (KNOWN_ISSUES #47).
        entertainer->setEntertainerListenToId(entertainer->getId());
        gMessageLib->sendListenToId(entertainer);

        // performancecounter
        gMessageLib->UpdateEntertainerPerfomanceCounter(entertainer);

        // posture
        entertainer->states.setPosture(CreaturePosture_SkillAnimating);
        gMessageLib->sendPostureUpdate(entertainer);
        gMessageLib->sendSelfPostureUpdate(entertainer);

        if (announce)
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_start_self"), entertainer);

        // now add our scheduler
        entertainer->setEntertainerTaskId(gWorldManager->addEntertainerToProccess(entertainer, performanceStruct->loopDuration * 1000));

        // If we have a mission in the current spot start the timer
        if (gMissionManager)
            gMissionManager->checkMusicianMission(entertainer);
        tellScripts(entertainer, true, performanceStruct->performanceName);
    }
    else
    {
        entertainer->setPerformingState(PlayerPerformance_None);
    }
}

//=======================================================================================================================
// starts a dancing performance for the specified Entertainer
//=======================================================================================================================
void EntertainerManager::startDancePerformance(PlayerObject *entertainer, BString performance)
{
    entertainer->setFlourishCount(0);
    PerformanceStruct *performanceStruct;

    performanceStruct = getPerformance(performance);
    if (performanceStruct != NULL)
    {
        entertainer->setPerformance(performanceStruct);
        // dance
        int8 text[32];
        snprintf(text, sizeof(text), "dance_%u", performanceStruct->danceVisualId);
        entertainer->setCurrentAnimation(BString(text));

        // performancecounter
        gMessageLib->UpdateEntertainerPerfomanceCounter(entertainer);

        // performance id: only music has one
        entertainer->setPerformanceId(0);
        gMessageLib->sendPerformanceId(entertainer);

        // posture
        entertainer->states.setPosture(CreaturePosture_SkillAnimating);
        gMessageLib->sendPostureUpdate(entertainer);
        gMessageLib->sendSelfPostureUpdate(entertainer);

        gMessageLib->sendAnimationString(entertainer);

        // a dancer watches (and listens to) itself: no longer whom it watched or listened to,
        // so it leaves their audiences
        endWatching(entertainer, true);
        endListening(entertainer, true);
        entertainer->setEntertainerWatchToId(entertainer->getId());
        entertainer->setEntertainerListenToId(entertainer->getId());
        gMessageLib->sendListenToId(entertainer);

        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_start_self"), entertainer);

        // now add our scheduler
        entertainer->setEntertainerTaskId(gWorldManager->addEntertainerToProccess(entertainer, performanceStruct->loopDuration * 1000));

        // If we have a mission in the current spot start the timer
        if (gMissionManager)
            gMissionManager->checkDancerMission(entertainer);
        tellScripts(entertainer, false, performanceStruct->performanceName);
    }
    else
    {
        entertainer->setPerformingState(PlayerPerformance_None);
    }
}

//=======================================================================================================================
// stops the performance and removes all lists and ticks
//=======================================================================================================================
void EntertainerManager::stopEntertaining(PlayerObject *entertainer)
{

    // check if we are performing - if yes stop it

    entertainer->setPerformingOutro(false);
    // a /stopband outro ending: the one who stopped the band tells the band; the other
    // members stop quietly
    uint8 bandStopRole = entertainer->getBandStopRole();
    entertainer->setBandStopRole(0);
    if (entertainer->getPerformingState() == PlayerPerformance_None)
        return;

    // Stopping early cancels an entertainer mission's timer.
    if (gMissionManager)
        gMissionManager->entertainerStopped(entertainer);

    // remove us from the scheduler
    gWorldManager->removeEntertainerToProcess(entertainer->getEntertainerTaskId());

    // stop our performance

    if (entertainer->getPerformingState() == PlayerPerformance_Music)
    {
        if (bandStopRole == 1)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_stop_band_self"), entertainer);
            PlayerList band = bandMembers(entertainer);
            for (PlayerObject *member : band)
            {
                if (member != entertainer)
                    gMessageLib->SendSystemMessage(aboutPerformer("music_stop_band_members", entertainer), member);
            }
        }
        else if (bandStopRole == 0)
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_stop_self"), entertainer);
    }
    else
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_stop_self"), entertainer);
    }

    entertainer->setPerformance(NULL);
    entertainer->setCurrentAnimation("");

    // posture
    if (entertainer->states.getPosture() == CreaturePosture_SkillAnimating)
    {
        gStateManager.setCurrentPostureState(entertainer, CreaturePosture_Upright);
    }

    // performance id
    entertainer->setPerformanceId(0);
    gMessageLib->sendPerformanceId(entertainer);

    // its own music isn't heard any more, nor its dance watched (what it watches or listens
    // to of others stays)
    if (entertainer->getEntertainerListenToId() == entertainer->getId())
    {
        entertainer->setEntertainerListenToId(0);
        gMessageLib->sendListenToId(entertainer);
    }
    if (entertainer->getEntertainerWatchToId() == entertainer->getId())
        entertainer->setEntertainerWatchToId(0);
    entertainer->setActiveInstrumentId(0);

    // the audience is released (the performer stopping ends watching / listening)
    AudienceList audienceList;
    audienceList.swap(*entertainer->getAudienceList());
    for (CreatureObject *member : audienceList)
    {
        PlayerObject *audience = dynamic_cast<PlayerObject *>(member);
        if (audience && audience->isConnected())
        {
            if (entertainer->getPerformingState() == PlayerPerformance_Dance)
            {
                gMessageLib->SendSystemMessage(aboutPerformer("dance_stop_other", entertainer), audience);
                audience->setEntertainerWatchToId(0);
            }
            else
            {
                gMessageLib->SendSystemMessage(aboutPerformer(bandStopRole != 0 ? "music_stop_band_other" : "music_stop_other", entertainer), audience);
                audience->setEntertainerListenToId(0);
                gMessageLib->sendListenToId(audience);
            }

            // the buff it gathered so far, and its clapping stops unless someone else entertains it
            applyAudienceBuff(entertainer, audience, entertainer->getPerformingState() == PlayerPerformance_Music);
            updateEntertainedMood(audience);
        }
    }

    // the buffs still gathering (audience that left) end with the performance
    BuffMap *buffs = entertainer->getEntertainerBuffMap();
    for (BuffMap::iterator buffIt = buffs->begin(); buffIt != buffs->end(); ++buffIt)
        delete buffIt->second;
    buffs->clear();

    // now that everythings set back set the performingstate to None
    entertainer->setPerformingState(PlayerPerformance_None);
}

//=======================================================================================================================
// Gives Music / DanceXP
//=======================================================================================================================

void EntertainerManager::grantXP(PlayerObject *entertainer)
{
    // grant some xp

    float mPerformXP = 0;
    uint32 FlourishCount = entertainer->getFlourishCount();
    // since we can spam flourishes without them being executed (thats indeed working as intended since that was the case in precu to)
    // to make sure that the numbers are actually possible
    if ((entertainer->getPerformingState() == PlayerPerformance_Music) && (FlourishCount > 1))
        FlourishCount = 1;

    if ((entertainer->getPerformingState() == PlayerPerformance_Dance) && (FlourishCount > 2))
        FlourishCount = 2;

    mPerformXP = static_cast<float>(FlourishCount * ((PerformanceStruct *)entertainer->getPerformance())->florishXpMod);
    entertainer->setFlourishCount(0);

    if (mPerformXP == 0)
    {
        // automatically deducts 1
        mPerformXP = entertainer->getLastEntertainerXP();
    }
    else
    {
        // modify for watchers

        uint16 audienceNumbers = entertainer->getAudienceList()->size();

        // modify for performing groupmembers

        // iterate through the group: the other members (its own audience is counted above)
        uint32 performingMembers = 0;
        PlayerList members;
        members = entertainer->getInRangeGroupMembers(false);
        PlayerList::iterator memberIt = members.begin();
        while (memberIt != members.end())
        {
            // check if we are performing
            if ((*memberIt))
            {
                if ((*memberIt)->getPerformingState() != PlayerPerformance_None)
                {
                    performingMembers++;
                    audienceNumbers += (*memberIt)->getAudienceList()->size();
                }
            }
            memberIt++;
        }

        uint32 bonusAudienceXp = static_cast<uint32>((mPerformXP / 20) * audienceNumbers);
        uint32 bonusMembersXp = static_cast<uint32>((mPerformXP / 20) * performingMembers);

        mPerformXP += bonusAudienceXp;
        mPerformXP += bonusMembersXp;

        mPerformXP += performingMembers;
    }

    if (mPerformXP != 0)
    {

        if (entertainer->getPerformingState() == PlayerPerformance_Music)
        {
            gSkillManager->addExperience(XpType_music, (uint32)mPerformXP, entertainer);
        }

        if (entertainer->getPerformingState() == PlayerPerformance_Dance)
        {
            gSkillManager->addExperience(XpType_dance, (uint32)mPerformXP, entertainer);
        }
    }
    entertainer->setLastEntertainerXP(mPerformXP);
}

//=======================================================================================================================
// iterates through the Group and Pools the skillmods
//=======================================================================================================================
ModifierStruct EntertainerManager::getGroupHealSkillValues(PlayerObject *entertainer)
{
    ModifierStruct modStruct;

    modStruct.pHealingDanceMindMod = 0;
    modStruct.pHealingDanceShockMod = 0;
    modStruct.pHealingDanceWoundMod = 0;
    modStruct.pHealingMusicMindMod = 0;
    modStruct.pHealingMusicShockMod = 0;
    modStruct.pHealingMusicWoundMod = 0;

    // iterate through the audience
    PlayerList members;
    members = entertainer->getInRangeGroupMembers(true);
    PlayerList::iterator memberIt = members.begin();
    while (memberIt != members.end())
    {
        // check if we are performing
        if ((*memberIt))
        {
            if ((*memberIt)->getPerformingState() != PlayerPerformance_None)
            {
                // now pool the modifiers: each performing member's own (wiki "Entertainer
                // Healing": a grouped entertainer's tick sums the group's modifiers)
                PlayerObject *member = *memberIt;
                modStruct.pHealingDanceMindMod += member->getSkillModValue(SMod_healing_dance_mind);
                modStruct.pHealingDanceShockMod += member->getSkillModValue(SMod_healing_dance_shock);
                modStruct.pHealingDanceWoundMod += member->getSkillModValue(SMod_healing_dance_wound);

                modStruct.pHealingMusicMindMod += member->getSkillModValue(SMod_healing_music_mind);
                modStruct.pHealingMusicShockMod += member->getSkillModValue(SMod_healing_music_shock);
                modStruct.pHealingMusicWoundMod += member->getSkillModValue(SMod_healing_music_wound);
            }
        }
        memberIt++;
    }
    return modStruct;
}

// a tick of the buffs the audience gathers (wiki "Mind Buffing (Game Mechanics)"): each still in
// this audience, grouped with the entertainer or its buff target, gets one minute more (and one
// a flourish, at most 5 a tick; at most 2 hours) and the performance's strength in percent (the
// performance table's healShockWound; a flourish five times it), in an entertainment place, up
// to the entertainer's mind enhancement (healing_dance_mind / healing_music_mind, at most 125).
// The natural tick's part earns entertainer healing experience, one a percent.
void EntertainerManager::buff(PlayerObject *entertainer)
{
    PerformanceStruct *performance = (PerformanceStruct *)entertainer->getPerformance();
    if (!performance)
        return;
    bool music = entertainer->getPerformingState() == PlayerPerformance_Music;
    bool place = entertainer->getPlayerLocation() != EMLocation_NULL;
    float cap = static_cast<float>(std::min<int32>(entertainer->getSkillModValue(music ? SMod_healing_music_mind : SMod_healing_dance_mind), kBuffMaxPercent));
    uint32 flourishes = std::min<uint32>(entertainer->getFlourishCount(), kBuffFlourishesPerTick);
    float strength = static_cast<float>(performance->healShockWound);
    uint32 xp = 0;

    BuffMap *buffs = entertainer->getEntertainerBuffMap();
    for (BuffMap::iterator it = buffs->begin(); it != buffs->end();)
    {
        BuffStruct *gathering = it->second;
        PlayerObject *audience = dynamic_cast<PlayerObject *>(gWorldManager->getObjectById(it->first));
        if (!audience || !checkAudience(entertainer, audience) || checkDenyServiceList(audience, entertainer) || !receivesBuff(entertainer, audience))
        {
            delete gathering;
            it = buffs->erase(it);
            continue;
        }
        ++it;
        if (!place || cap <= 0)
            continue;
        gathering->buffLengthSeconds = std::min<uint32>(gathering->buffLengthSeconds + 60 * (1 + flourishes), kBuffMaxSeconds);
        float before = gathering->buffValuePercent;
        float natural = std::min(before + strength, cap);
        gathering->buffValuePercent = std::min(natural + strength * 5 * flourishes, cap);
        if (natural > before)
            xp += static_cast<uint32>(natural - before);
    }
    if (xp != 0)
        gSkillManager->addExperience(XpType_entertainer_healing, xp, entertainer);
}

// who gathers a buff from an entertainer: its group, and the one it directs its performance to
bool EntertainerManager::receivesBuff(PlayerObject *entertainer, PlayerObject *audience)
{
    bool grouped = entertainer->getGroupId() != 0 && entertainer->getGroupId() == audience->getGroupId();
    return grouped || entertainer->getPerformanceBuffTarget() == audience->getId();
}
//=======================================================================================================================
// iterates through the audience heals mind wounds and BF due to stats and gives associated xp
//=======================================================================================================================
void EntertainerManager::heal(PlayerObject *entertainer)
{

    // are we in a group???
    // If yes iterate through groupmembers of our profession (dancer musician or entertainer)
    // see if they are performing and stack the healing modifiers
    // please note that dance modifiers dont stack on musician modifiers
    // http://wiki2.swganh.org/index.php/Entertainer_%28Game_Mechanics%29

    /*
    battlefatigue exp = bf_amount healed x 2

    primary wound healing experience = primary_amount healed x 0.5

    secondary wound experience = secondary_amount healed x 0.1

    buffing experience = every 1% of pool buffed grants 1 experience point.

    For information on buffing experience, see dancer and musician sections on the wik
    */

    // healing only in the entertainment places (EMLocationType); battle fatigue not in camps
    EMLocationType loc = entertainer->getPlayerLocation();
    if (loc == EMLocation_NULL)
    {
        return;
    }

    ModifierStruct modStruct = getGroupHealSkillValues(entertainer);
    uint32 pBaseHealingMind = ((PerformanceStruct *)entertainer->getPerformance())->healMindWound;
    uint32 pBaseHealingShock = ((PerformanceStruct *)entertainer->getPerformance())->healShockWound;

    float pTotalMindHeal = 0;
    float pTotalShockHeal = 0;

    if (entertainer->getPerformingState() == PlayerPerformance_Dance)
    {
        // total healed per tick = base healing amount x ( (100 + healingmodifier) / 100 )

        // Mindwound		//willpower		//focus
        pTotalMindHeal = pBaseHealingMind * (100.0f + modStruct.pHealingDanceWoundMod) / 100.0f;

        // bf
        pTotalShockHeal = pBaseHealingShock * (100.0f + modStruct.pHealingDanceShockMod) / 100.0f;
    }
    else
    {
        // Mindwound		//willpower		//focus
        pTotalMindHeal = pBaseHealingMind * (100.0f + modStruct.pHealingMusicWoundMod) / 100.0f;

        // bf
        pTotalShockHeal = pBaseHealingShock * (100.0f + modStruct.pHealingMusicShockMod) / 100.0f;
    }

    // half the heal without flourishes
    if (entertainer->getFlourishCount() == 0)
    {
        pTotalMindHeal = pTotalMindHeal / 2;
        pTotalShockHeal = pTotalShockHeal / 2;
    }

    // battle fatigue: in a building (wiki "Battle Fatigue": structures, not camps)
    if (loc == EMLocation_Camp)
    {
        pTotalShockHeal = 0;
    }

    // the entertainer heals too, without experience for it
    healMind(entertainer, pTotalMindHeal, pTotalShockHeal);

    // the audience (denied service: watches, but isn't healed); the experience is for what
    // was healed (wiki "Entertainer Healing": battle fatigue x 2, mind wounds x 0.5, focus and
    // willpower wounds x 0.1), once per tick
    HealedAmounts healed;
    for (CreatureObject *member : *entertainer->getAudienceList())
    {
        PlayerObject *audience = dynamic_cast<PlayerObject *>(member);
        if (!audience || checkDenyServiceList(audience, entertainer))
            continue;
        HealedAmounts one = healMind(audience, pTotalMindHeal, pTotalShockHeal);
        healed.mind += one.mind;
        healed.secondary += one.secondary;
        healed.fatigue += one.fatigue;
    }

    uint32 xp = healed.fatigue * 2 + healed.mind / 2 + healed.secondary / 10;
    if (xp != 0)
        gSkillManager->addExperience(XpType_entertainer_healing, xp, entertainer);
}

// heals mind, focus and willpower wounds and battle fatigue, up to what there is; the amounts
// healed
EntertainerManager::HealedAmounts EntertainerManager::healMind(CreatureObject *creature, float woundHeal, float fatigueHeal)
{
    HealedAmounts healed;
    Ham *ham = creature->getHam();
    int32 wound = static_cast<int32>(woundHeal);
    int32 fatigue = static_cast<int32>(fatigueHeal);
    if (wound > 0)
    {
        int32 mind = std::min(wound, ham->mMind.getWounds());
        int32 focus = std::min(wound, ham->mFocus.getWounds());
        int32 willpower = std::min(wound, ham->mWillpower.getWounds());
        if (mind > 0)
            ham->updatePropertyValue(HamBar_Mind, HamProperty_Wounds, -mind);
        if (focus > 0)
            ham->updatePropertyValue(HamBar_Focus, HamProperty_Wounds, -focus);
        if (willpower > 0)
            ham->updatePropertyValue(HamBar_Willpower, HamProperty_Wounds, -willpower);
        healed.mind = std::max(mind, 0);
        healed.secondary = std::max(focus, 0) + std::max(willpower, 0);
    }
    if (fatigue > 0)
    {
        int32 bf = std::min(fatigue, ham->getBattleFatigue());
        if (bf > 0)
        {
            ham->updateBattleFatigue(-bf);
            healed.fatigue = bf;
        }
    }
    return healed;
}

//=======================================================================================================================
// checks the distance between entertainer and audience and
// determines if we still can watch or listen
//=======================================================================================================================
void EntertainerManager::CheckDistances(PlayerObject *entertainer)
{
    std::vector<CreatureObject *> far;
    for (CreatureObject *member : *entertainer->getAudienceList())
    {
        if (glm::distance(entertainer->getWorldPosition(), member->getWorldPosition()) > kAudienceRange)
            far.push_back(member);
    }
    for (CreatureObject *member : far)
    {
        if (PlayerObject *audience = dynamic_cast<PlayerObject *>(member))
        {
            if (entertainer->getPerformingState() == PlayerPerformance_Dance)
                stopWatching(audience, true);
            else
                stopListening(audience, true);
        }
        removeAudience(entertainer, member);
    }
}

//=======================================================================================================================
// The audience: a player watches one dancer and listens to one musician, the command's target. A new one ends
// the last; no target stops. NPCs and players not performing are refused; being denied service
// only keeps the healing and buffs away (heal, buff). The performer's tick drops the audience
// further than kAudienceRange (out of range); a performer who stops releases it
// (stopEntertaining). The audience claps (the "entertained" mood) while it's entertained.
//=======================================================================================================================

// claps while watching a dancer or listening to a musician who performs (a musician's listen
// target is itself)
void EntertainerManager::updateEntertainedMood(PlayerObject *audience)
{
    bool entertained = false;
    if (PlayerObject *dancer = performerById(audience->getEntertainerWatchToId()))
        entertained = dancer->getPerformingState() == PlayerPerformance_Dance;
    uint64 listenTo = audience->getEntertainerListenToId();
    if (!entertained && listenTo != audience->getId())
    {
        if (PlayerObject *musician = performerById(listenTo))
            entertained = musician->getPerformingState() == PlayerPerformance_Music;
    }
    gMessageLib->sendMoodString(audience, BString(entertained ? "entertained" : ""));
    // CM_objectMenuDirty: its Watch / Listen entries changed
    gMessageLib->sendWatchEntertainer(audience);
}

// the buff a watcher gathered, given when it stops watching or listening: after a minute of it,
// a percent of the base mind (dancers) or focus and willpower (musicians); one the watcher
// already has from an entertainer stays
void EntertainerManager::applyAudienceBuff(PlayerObject *entertainer, PlayerObject *audience, bool music)
{
    BuffMap *buffs = entertainer->getEntertainerBuffMap();
    BuffMap::iterator buffIt = buffs->find(audience->getId());
    if (buffIt == buffs->end())
        return;
    BuffStruct gathered = *buffIt->second;
    delete buffIt->second;
    buffs->erase(buffIt);

    uint64 now = gWorldManager->GetCurrentGlobalTick();
    if (now - gathered.buffStart < kBuffMinWatchMs)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "buff_time_failed"), audience);
        return;
    }
    if (gathered.buffValuePercent <= 0 || gathered.buffLengthSeconds < 10)
        return;

    float percentage = gathered.buffValuePercent / 100.0f;
    uint64 duration = static_cast<uint64>(gathered.buffLengthSeconds) * 1000;
    Ham *ham = audience->getHam();
    auto give = [&](BarIndex bar, uint64 attribute, uint32 icon)
    {
        int32 amount = static_cast<int32>(ham->getPropertyValue(bar, HamProperty_BaseHitpoints) * percentage);
        if (amount <= 0)
            return;
        Buff *buff = Buff::SimpleBuff(audience, audience, duration, icon, now);
        buff->AddAttribute(new BuffAttribute(attribute, +amount, 0, -amount));
        audience->AddBuff(buff, false);
    };
    if (music)
    {
        give(HamBar_Focus, attr_focus, opBACRC_PerformanceFocus);
        give(HamBar_Willpower, attr_willpower, opBACRC_PerformanceWill);
    }
    else
    {
        give(HamBar_Mind, attr_mind, opBACRC_PerformanceMind);
    }
}

// a watcher who gets the entertainer's buffs starts gathering one (the watch time counts from now)
void EntertainerManager::startAudienceBuff(PlayerObject *entertainer, PlayerObject *audience, bool music)
{
    if (!receivesBuff(entertainer, audience))
        return;
    BuffMap *buffs = entertainer->getEntertainerBuffMap();
    if (buffs->find(audience->getId()) != buffs->end())
        return;
    BuffStruct *buff = new BuffStruct();
    buff->buffLengthSeconds = 0;
    buff->buffStart = gWorldManager->GetCurrentGlobalTick();
    buff->buffType = music ? EMBuff_Secondary : EMBuff_Primary;   // musicians: focus / willpower, dancers: mind
    buff->buffValuePercent = 0;
    buff->customer = audience->getId();
    buff->passive = entertainer->getPerformanceBuffTarget() != audience->getId();
    buffs->insert(std::make_pair(audience->getId(), buff));
}

// /setPerformanceBuffTarget: the one player outside the group the entertainer's performance
// buffs (the command's target, else one nearby by name)
void EntertainerManager::setPerformanceBuffTarget(PlayerObject *entertainer, PlayerObject *target)
{
    if (!target || target == entertainer)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "buff_invalid_target_self"), entertainer);
        return;
    }
    // the last one stops gathering, unless it's grouped
    uint64 last = entertainer->getPerformanceBuffTarget();
    entertainer->setPerformanceBuffTarget(target->getId());
    if (last != 0 && last != target->getId())
    {
        BuffMap *buffs = entertainer->getEntertainerBuffMap();
        BuffMap::iterator it = buffs->find(last);
        PlayerObject *lastTarget = performerById(last);
        if (it != buffs->end() && (!lastTarget || !receivesBuff(entertainer, lastTarget)))
        {
            delete it->second;
            buffs->erase(it);
        }
    }
    gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "buff_set_target_self", 0, target->getId(), 0), entertainer);
    gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "buff_set_target_other", entertainer->getId(), "", "", nameOf(entertainer)), target);
    if (checkAudience(entertainer, target))
        startAudienceBuff(entertainer, target, entertainer->getPerformingState() == PlayerPerformance_Music);
}
// stops watching, without a word
void EntertainerManager::endWatching(PlayerObject *audience, bool applyBuff)
{
    uint64 dancerId = audience->getEntertainerWatchToId();
    if (dancerId == 0)
        return;
    audience->setEntertainerWatchToId(0);
    if (PlayerObject *dancer = performerById(dancerId))
    {
        removeAudience(dancer, audience);
        if (applyBuff)
            applyAudienceBuff(dancer, audience, false);
    }
}

// stops listening, without a word; a musician's own music isn't listened to
void EntertainerManager::endListening(PlayerObject *audience, bool applyBuff)
{
    uint64 musicianId = audience->getEntertainerListenToId();
    if (musicianId == 0 || musicianId == audience->getId())
        return;
    audience->setEntertainerListenToId(0);
    gMessageLib->sendListenToId(audience);
    if (PlayerObject *musician = performerById(musicianId))
    {
        removeAudience(musician, audience);
        if (applyBuff)
            applyAudienceBuff(musician, audience, true);
    }
}

// /stopwatching, or out of range
void EntertainerManager::stopWatching(PlayerObject *audience, bool ooRange)
{
    uint64 dancerId = audience->getEntertainerWatchToId();
    endWatching(audience, true);
    if (ooRange && dancerId)
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_watch_out_of_range", 0, dancerId, 0), audience);
    else
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_watch_stop_self"), audience);
    updateEntertainedMood(audience);
}

// /stoplistening, or out of range
void EntertainerManager::stopListening(PlayerObject *audience, bool ooRange)
{
    uint64 musicianId = audience->getEntertainerListenToId();
    endListening(audience, true);
    if (ooRange && musicianId)
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_listen_out_of_range", 0, musicianId, 0), audience);
    else
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_listen_stop_self"), audience);
    updateEntertainedMood(audience);
}

// a player leaving the world leaves the audiences it's in (the performers' lists keep no
// pointer to it)
void EntertainerManager::leaveAudience(PlayerObject *audience)
{
    endWatching(audience, false);
    endListening(audience, false);
}

// /listen <target>
void EntertainerManager::startListening(PlayerObject *audience, Object *target)
{
    endListening(audience, true);
    if (!target)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_listen_stop_self"), audience);
        updateEntertainedMood(audience);
        return;
    }
    PlayerObject *musician = dynamic_cast<PlayerObject *>(target);
    if (!musician)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_listen_npc"), audience);
        return;
    }
    if (musician == audience)
        return;
    if (musician->getPerformingState() != PlayerPerformance_Music)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_listen_not_playing", 0, musician->getId(), 0), audience);
        updateEntertainedMood(audience);
        return;
    }

    audience->setEntertainerListenToId(musician->getId());
    gMessageLib->sendListenToId(audience);
    if (!checkAudience(musician, audience))
        addAudience(musician, audience);
    gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_listen_self", 0, musician->getId(), 0), audience);
    updateEntertainedMood(audience);
    startAudienceBuff(musician, audience, true);
    gScriptEngine->raiseEvent(ScriptEvent("performance_attended", musician->getId(), audience->getId()).set("music", 1.0));
}

// /watch <target>
void EntertainerManager::startWatching(PlayerObject *audience, Object *target)
{
    endWatching(audience, true);
    if (!target)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_watch_stop_self"), audience);
        updateEntertainedMood(audience);
        return;
    }
    PlayerObject *dancer = dynamic_cast<PlayerObject *>(target);
    if (!dancer)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_watch_npc"), audience);
        return;
    }
    if (dancer == audience)
        return;
    if (dancer->getPerformingState() != PlayerPerformance_Dance)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_watch_not_dancing", 0, dancer->getId(), 0), audience);
        updateEntertainedMood(audience);
        return;
    }

    audience->setEntertainerWatchToId(dancer->getId());
    if (!checkAudience(dancer, audience))
        addAudience(dancer, audience);
    gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_watch_self", 0, dancer->getId(), 0), audience);
    updateEntertainedMood(audience);
    startAudienceBuff(dancer, audience, false);
    gScriptEngine->raiseEvent(ScriptEvent("performance_attended", dancer->getId(), audience->getId()).set("music", 0.0));
}

//=======================================================================================================================
// checks if we still are skillanimating
// invokes the healing and xp subroutines
// checks if we have enough action in our pool
//=======================================================================================================================
bool EntertainerManager::handlePerformanceTick(CreatureObject *mObject)
{
    // check if we are still performing otherwise delete the tick and
    // stop performing if our state != 9 (dancing)
    PlayerObject *entertainer = dynamic_cast<PlayerObject *>(mObject);
    if (!entertainer)
        return false;

    // /stopmusic's outro is over: end the performance
    if (entertainer->isPerformingOutro())
    {
        stopEntertaining(entertainer);
        return false;
    }

    // the performance stopped (the posture left skill-animating)
    if (entertainer->states.getPosture() != CreaturePosture_SkillAnimating)
    {
        // stop our performance for ourselves and all watchers
        stopEntertaining(entertainer);
        return (false);
    }

    // check distance and remove offending audience
    CheckDistances(entertainer);

    // heal BF and Mindwounds
    // put it before grantXp so the flourishcount is unaffected by the XPs resetting it
    heal(entertainer);

    buff(entertainer);

    // grant xp
    grantXP(entertainer);

    // check ham costs
    Ham *ham = entertainer->getHam();

    if (ham->checkMainPools(0, ((PerformanceStruct *)entertainer->getPerformance())->actionPointPerLoop, 0))
    {
        PerformanceStruct *pStruct = (PerformanceStruct *)entertainer->getPerformance();
        int32 actionCost = pStruct->actionPointPerLoop;
        entertainer->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -(actionCost));
    }
    else
    {
        // not enough action stop dancing

        ::common::ProsePackage prose;

        if (entertainer->getPerformingState() == PlayerPerformance_Dance)
        {
            prose.base_stf_file = "performance";
            prose.base_stf_label = "dance_too_tired";
        }
        else
        {
            prose.base_stf_file = "performance";
            prose.base_stf_label = "music_too_tired";
        }

        // do the sys message before that so we get it right
        stopEntertaining(entertainer);

        gMessageLib->SendSystemMessage(::common::OutOfBand(prose), entertainer);

        return (false);
    }
    return (true);
}

//=======================================================================================================================
//
// places an instrument when selected and used in the inventory
//

void EntertainerManager::useInstrument(PlayerObject *entertainer, Item *usedInstrument)
{
    // we dont want to do this inmidst a performance
    if (entertainer->getPerformingState() != PlayerPerformance_None)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_fail"), entertainer);
        return;
    }

    // we still need to check whether we have the appropriate skill
    if (!checkInstrumentSkillbyType(entertainer, usedInstrument->getItemType()))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_lack_skill_instrument"), entertainer);
        stopEntertaining(entertainer);
        return;
    }

    // is the instrument already placed
    if (usedInstrument->getPlaced())
    {
        // if yes, is it ours ?
        if (entertainer->getId() != usedInstrument->getOwner())
        {
            // Nope.
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_fail"), entertainer);
            return;
        }

        playPlacedInstrument(entertainer);
        return;
    }

    // we have an other instrument placed already
    if (entertainer->getPlacedInstrumentId())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_must_unequip"), entertainer);
        return;
    }

    // place it

    // find out what instrument we are dealing with
    // we know at this point already that its an instrument, however we do not know whether we
    // are allowed to place it and whether we have the necessary skill

    usedInstrument->setPlaced(true);
    usedInstrument->setNonPersistantCopy(0);

    // mark the object we are placing right now its the permant one(!)
    entertainer->setPlacedInstrumentId(usedInstrument->getId());

    gNonPersistantObjectFactory->createTangible(this, ItemFamily_Instrument, usedInstrument->getItemType(), entertainer->getId(), entertainer->mPosition, "", entertainer->getClient());
}

//=======================================================================================================================
// handles callbacks of db creation of items
//=======================================================================================================================

void EntertainerManager::handleObjectReady(Object *object, DispatchClient *client)
{
    if (Item *placedInstrument = dynamic_cast<Item *>(object))
    {
        // Due to ugly hack, the newly created instrumment have the entertainer as parent.
        // Parent should be Inventory, cell or in world, as long as it's not equipped.

        // This kind of hack does not make the code eaiser to handle and maintain.
        // Why not use the client, already provided to this method, to get the actual player handling this object?
        PlayerObject *player = gWorldManager->getPlayerByAccId(client->getAccountId());
        if (player)
        {
            // link the inventory object to the placed temporary object and vice versa
            Item *permanentinstrument = dynamic_cast<Item *>(gWorldManager->getObjectById(player->getPlacedInstrumentId()));

            if (!permanentinstrument)
            {
                return;
            }

            placedInstrument->setPersistantCopy(permanentinstrument->getId());
            permanentinstrument->setNonPersistantCopy(placedInstrument->getId());
            placedInstrument->setPlaced(true);
            placedInstrument->setStatic(false);

            // now set the nonpersistant Instrument in the playerObject
            player->setPlacedInstrumentId(placedInstrument->getId());

            // place it in the gameworld
            placedInstrument->setParentId(player->getParentId());
            placedInstrument->setOwner(player->getId());

            placedInstrument->mPosition = player->mPosition;
            placedInstrument->mDirection = player->mDirection;

            // add it to MainObjectMap and SI it will be created for all players nearby
            gWorldManager->addObject(object);
        }
        else
        {
            // I wan't to know when this happens
            assert(false && "EntertainerManager::handleObjectReady WorldManager unable to find player");
        }
    }
    else
    {
        // I wan't to know when this happens
        assert(false && "EntertainerManager::handleObjectReady WorldManager unable to find instrument");
    }
}

//=======================================================================================================================
// handles the start of the individual performances for dancers on starting a band
//=======================================================================================================================
bool EntertainerManager::handleStartBandDanceIndividual(PlayerObject *performer, BString performance)
{
    if (!knowsDance(performer, performance))
    {
        // no we cannot perform the dance
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "dance_fail"), performer);
        return false;
    }
    performer->setPerformingState(PlayerPerformance_Dance);
    startDancePerformance(performer, performance);
    return true;
}

//======================================================================================================
// returns the Id of the targeted Instrument
//======================================================================================================
uint64 EntertainerManager::gettargetedInstrument(PlayerObject *entertainer)
{
    // check if we have something targeted

    Item *instrument = dynamic_cast<Item *>(gWorldManager->getObjectById(entertainer->getTargetId()));
    if (!instrument)
        return 0;

    if (instrument->getItemFamily() == ItemFamily_Instrument)
    {
        return instrument->getId();
    }
    return 0;
}

bool EntertainerManager::checkInstrumentSkill(PlayerObject *entertainer, uint64 instrumentId)
{
    Item *instrument = dynamic_cast<Item *>(gWorldManager->getObjectById(instrumentId));
    return instrument && checkInstrumentSkillbyType(entertainer, instrument->getItemType());
}

//======================================================================================================
// checks whether we are able to play the given Instrument
//======================================================================================================
bool EntertainerManager::checkInstrumentSkillbyType(PlayerObject *entertainer, uint32 instrumentType)
{
    switch (instrumentType)
    {

    case ItemType_bandfill: // chidinkalu horn
    {
        return (entertainer->checkSkill(SMSkill_Musician_Knowledge_2));
    }
    break;

    case ItemType_flute_droopy: // chidinkalu horn
    {
        return (entertainer->checkSkill(SMSkill_Musician_Knowledge_3));
    }
    break;

    case ItemType_omni_box:
    {
        return (entertainer->checkSkill(SMSkill_Musician_Knowledge_4));
    }
    break;

    case ItemType_nalargon_max_reebo:
    {
        return (entertainer->checkSkill(SMSkill_MasterMusician));
    }
    break;

    case ItemType_Nalargon:
    {
        return (entertainer->checkSkill(SMSkill_MasterMusician));
    }
    break;

    case ItemType_Slitherhorn:
    {
        return (entertainer->checkSkill(SMSkill_NoviceEntertainer));
    }
    break;

    case ItemType_fizzz:
    {
        return (entertainer->checkSkill(SMSkill_EntertainerMusic1));
    }
    break;

    case ItemType_fanfar:
    {
        return (entertainer->checkSkill(SMSkill_EntertainerMusic3));
    }
    break;

    case ItemType_Kloo_Horn:
    {
        return (entertainer->checkSkill(SMSkill_EntertainerMusic4));
    }
    break;

    case ItemType_mandoviol:
    {
        return (entertainer->checkSkill(SMSkill_MasterEntertainer));
    }
    break;

    case ItemType_traz:
    {
        return (entertainer->checkSkill(SMSkill_MusicianNovice));
    }
    break;

    default:
        return (true);
    }

    return true;
}

//======================================================================================================
// reports the id of our equipped instrument
//======================================================================================================
uint64 EntertainerManager::getInstrument(PlayerObject *entertainer)
{
    if (Item *held = equippedInstrument(entertainer))
        return held->getId();

    // else the targeted one; a placed omni box / nalargon only for its owner (its copy, or an
    // original whose owner tag stands in for the missing building permissions)
    uint64 instrumentId = gettargetedInstrument(entertainer);
    Instrument *instrument = instrumentId ? dynamic_cast<Instrument *>(gWorldManager->getObjectById(instrumentId)) : nullptr;
    if (instrument && isPlaceableInstrument(instrument->getItemType()) &&
        entertainer->getPlacedInstrumentId() != instrument->getId() && instrument->getOwner() != entertainer->getId())
        return 0;
    return instrumentId;
}

uint64 EntertainerManager::playedInstrument(PlayerObject *entertainer)
{
    if (entertainer->getPerformingState() == PlayerPerformance_Music && entertainer->getActiveInstrumentId() != 0)
        return entertainer->getActiveInstrumentId();
    return getInstrument(entertainer);
}

//======================================================================================================
//
//	Moves the player to the selected instrument, if in range. Returns true if moved succeeded (instrument was in range).
//
//======================================================================================================
bool EntertainerManager::approachInstrument(PlayerObject *entertainer, uint64 instrumentId)
{
    bool moveSucceeded = false;

    // make sure the instrument is placed properly.
    if (instrumentId != 0)
    {
        Instrument *instrument = dynamic_cast<Instrument *>(gWorldManager->getObjectById(instrumentId));
        if (instrument)
        {
            // We have a selected instrument.
            if (isPlaceableInstrument(instrument->getItemType()))
            {
                // a placed instrument: the musician steps to it (within 6 m)
                if (gWorldManager->objectsInRange(entertainer->getId(), instrumentId, kInstrumentRange))
                {
                    moveSucceeded = true;
                    // updatePosition turns the musician toward where it goes: the
                    // instrument's facing after it
                    entertainer->updatePosition(instrument->getParentId(), instrument->mPosition);
                    entertainer->mDirection = instrument->mDirection;
                }
            }
            else
            {
                // We approach the instrument to the entertainer, if we have it equipped.
                Item *item = equippedInstrument(entertainer);
                if (item)
                {
                    if (item->getId() == instrumentId)
                    {
                        moveSucceeded = true;
                        instrument->mPosition = entertainer->mPosition;
                        instrument->mDirection = entertainer->mDirection;

                        gMessageLib->sendDataTransform053(instrument);
                    }
                }
            }
        }
    }
    return moveSucceeded;
}

//=============================================================================
//
// manages flourishes
//

void EntertainerManager::flourish(PlayerObject *entertainer, uint32 mFlourishId)
{
    // no flourishes over the outro
    if (entertainer->isPerformingOutro())
        return;

    // check ham
    int32 pActionPoints;
    Ham *ham = entertainer->getHam();

    if (entertainer->getPerformingState() == PlayerPerformance_Dance)
    {
        pActionPoints = (((PerformanceStruct *)entertainer->getPerformance())->actionPointPerLoop) * 2;
    }
    else
        pActionPoints = (((PerformanceStruct *)entertainer->getPerformance())->actionPointPerLoop) / 2;

    if (!ham->checkMainPools(0, pActionPoints, 0))
    {
        // not enough action -> no flourish
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "flourish_too_tired"), entertainer);
        return;
    }

    // make sure we cant spam flourishes for fast xp
    entertainer->setFlourishCount(entertainer->getFlourishCount() + 1);
    if (entertainer->getFlourishCount() > 5)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "flourish_wait_self"), entertainer);
        return;
    }

    // being here means that we are performing and have enough ham
    gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "flourish_perform"), entertainer);

    // update ham
    if (entertainer->getFlourishCount() < 2)
    {
        ham->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -pActionPoints);
    }

    if (entertainer->getPerformingState() == PlayerPerformance_Dance)
    {
        // send NPCAnimate
        int8 mAnimation[32];
        snprintf(mAnimation, sizeof(mAnimation), "skill_action_%u", mFlourishId);

        gMessageLib->sendCreatureAnimation(entertainer, BString(mAnimation));
    }
    else
    {
        gMessageLib->sendperformFlourish(entertainer, mFlourishId);
    }
    gScriptEngine->raiseEvent(ScriptEvent("flourish", entertainer->getId()).set("number", static_cast<double>(mFlourishId)));
}

//=======================================================================================================================
// a placed instrument's radial Use (its copy, or an original placed in a building)
//=======================================================================================================================

void EntertainerManager::usePlacedInstrument(PlayerObject *entertainer, Item *usedInstrument)
{
    if (entertainer->getPerformingState() != PlayerPerformance_None)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "already_performing_self"), entertainer);
        return;
    }

    // If we don't have the skills for playing the instrument,
    // we don't have to bother if it's placed or in use or whatever....
    if (!checkInstrumentSkillbyType(entertainer, usedInstrument->getItemType()))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_lack_skill_instrument"), entertainer);
        return;
    }

    if (isPlaceableInstrument(usedInstrument->getItemType()))
        playPlacedInstrument(entertainer);
}

//=======================================================================================================================
// a placed instrument: the songs known for it; nothing may be in hand but the bare hands
//=======================================================================================================================

void EntertainerManager::playPlacedInstrument(PlayerObject *entertainer)
{
    if (entertainer->getPerformingState() != PlayerPerformance_None)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "already_performing_self"), entertainer);
        return;
    }
    if (holdsSomethingBesidesDefaultWeapon(entertainer))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_must_unequip"), entertainer);
        return;
    }

    // the songs known for this instrument
    if (!showSongList(entertainer, false, false))
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_lack_skill_song_self"), entertainer);
}

void EntertainerManager::_handleCompleteStartBand(PlayerObject *performer, BString dataStr)
{
    PlayerList members = performer->getInRangeGroupMembers(true);

    // nobody of the band may be playing music
    for (PlayerObject *member : members)
    {
        if (member->getPerformingState() == PlayerPerformance_Music)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_still_playing"), performer);
            return;
        }
    }

    // every idle entertainer of the band starts the dance
    bool skillCheck = true;
    for (PlayerObject *member : members)
    {
        if (member->getPerformingState() != PlayerPerformance_None || member->getConnectionState() != PlayerConnState_Connected)
            continue;
        if (member->checkSkill(SMSkill_NoviceEntertainer) && !handleStartBandDanceIndividual(member, dataStr))
            skillCheck = false;
    }

    if (!skillCheck)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_lack_skill_band_member"), performer);
    }
}

namespace
{
    // who /startband and /bandflourish reach (m)
    const float kBandMemberRange = 50.0f;
    // the outro plays this long before the performance ends
    const uint64 kBandOutroMs = 15000;
    // the instruments a band command can name (the instrument table's names)
    const char *const kInstrumentNames[] = {"slitherhorn", "fizz", "fanfar", "kloo_horn", "mandoviol", "traz",
                                            "bandfill", "flute_droopy", "omni_box", "nalargon"};

    bool knowsSkillCommand(PlayerObject *player, const char *prefix, BString name)
    {
        if (!name.getLength())
            return false;
        int8 command[96];
        snprintf(command, sizeof(command), "%s%s", prefix, name.getAnsi());
        uint32 wanted = BString(command).getCrc();
        SkillCommandList *commands = player->getSkillCommands();
        for (SkillCommandList::iterator it = commands->begin(); it != commands->end(); ++it)
        {
            if (gSkillManager->getSkillCmdById(*it).getCrc() == wanted)
                return true;
        }
        return false;
    }

    BString songOf(PlayerObject *musician)
    {
        PerformanceStruct *performance = static_cast<PerformanceStruct *>(musician->getPerformance());
        return performance ? BString(performance->performanceName) : BString("");
    }

    void bandMessage(PlayerObject *to, const char *key, uint64 tu = 0, uint64 tt = 0)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", key, tu, tt, 0), to);
    }
}

PlayerList EntertainerManager::bandMembers(PlayerObject *player, float range)
{
    PlayerList members;
    members.push_back(player);
    uint64 group = player->getGroupId();
    if (group == 0)
        return members;

    glm::vec3 at = player->getWorldPosition();
    const PlayerAccMap *players = gWorldManager->getPlayerAccMap();
    for (PlayerAccMap::const_iterator it = players->begin(); it != players->end(); ++it)
    {
        PlayerObject *other = const_cast<PlayerObject *>(it->second);
        if (!other || other == player || other->getGroupId() != group)
            continue;
        if (other->getConnectionState() != PlayerConnState_Connected)
            continue;
        if (range > 0.0f && glm::distance(at, other->getWorldPosition()) > range)
            continue;
        members.push_back(other);
    }
    return members;
}

PlayerObject *EntertainerManager::bandMusician(PlayerObject *player)
{
    PlayerList band = bandMembers(player);
    for (PlayerObject *member : band)
    {
        if (member != player && member->getPerformingState() == PlayerPerformance_Music &&
            !member->isPerformingOutro() && member->getPerformance())
            return member;
    }
    return NULL;
}

bool EntertainerManager::knowsSong(PlayerObject *player, const BString &song)
{
    return knowsSkillCommand(player, "startmusic+", song);
}

bool EntertainerManager::knowsDance(PlayerObject *player, const BString &dance)
{
    return knowsSkillCommand(player, "startdance+", dance);
}

bool EntertainerManager::isInstrumentName(const BString &instrument)
{
    BString wanted = instrument;
    wanted.toLower();
    if (!wanted.getLength())
        return false;
    for (const char *name : kInstrumentNames)
    {
        if (strncmp(name, wanted.getAnsi(), wanted.getLength()) == 0)
            return true;
    }
    return false;
}

bool EntertainerManager::playsInstrument(PlayerObject *musician, const BString &instrument)
{
    if (!instrument.getLength())
        return true;
    Item *item = dynamic_cast<Item *>(gWorldManager->getObjectById(playedInstrument(musician)));
    if (!item)
        return false;
    BString model = item->getModelString();
    model.toLower();
    BString wanted = instrument;
    wanted.toLower();
    int8 pattern[96];
    snprintf(pattern, sizeof(pattern), "shared_%s", wanted.getAnsi());
    return strstr(model.getAnsi(), pattern) != NULL;
}

void EntertainerManager::startMusicOutro(PlayerObject *musician)
{
    if (musician->getPerformingState() != PlayerPerformance_Music || musician->isPerformingOutro())
        return;

    // The song's outro first (music flourish -1; the clients play the outro sample), the
    // performance ends when it's over. The performance tick (XP, healing, action) stops now;
    // the next one, after the outro, ends the performance (handlePerformanceTick).
    gWorldManager->removeEntertainerToProcess(musician->getEntertainerTaskId());
    musician->setPerformingOutro(true);
    gMessageLib->sendperformFlourish(musician, static_cast<uint32>(-1));
    musician->setEntertainerTaskId(gWorldManager->addEntertainerToProccess(musician, kBandOutroMs));
}

void EntertainerManager::startBand(PlayerObject *issuer, BString song)
{
    // the command's checks (here: the song list's pick comes here too)
    if (issuer->states.checkStatesEither(CreatureState_Combat | CreatureState_Tumbling | CreatureState_Swimming))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), issuer);
        return;
    }
    if (issuer->getPerformingState() != PlayerPerformance_None)
    {
        bandMessage(issuer, "already_performing_self");
        return;
    }

    // a dance the leader knows: mmoserver's dance troupe (the band's dancers start together)
    if (!knowsSong(issuer, song) && knowsDance(issuer, song) && !bandMusician(issuer))
    {
        _handleCompleteStartBand(issuer, song);
        return;
    }

    if (getInstrument(issuer) == 0)
    {
        bandMessage(issuer, "music_no_instrument");
        return;
    }
    if (issuer->isPerformingOutro())
    {
        bandMessage(issuer, "music_outro_wait");
        return;
    }

    // the band plays already: the band joins in with its song
    PlayerObject *playing = bandMusician(issuer);
    bool joining = playing != NULL;
    if (joining)
        song = songOf(playing);

    // no song and no band song: the song list
    if (!joining && !song.getLength())
    {
        if (!showSongList(issuer, true, false))
            bandMessage(issuer, "music_lack_skill_song_self");
        return;
    }

    if (!song.getLength() || getPerformance(song) == NULL)
    {
        bandMessage(issuer, "music_invalid_song");
        return;
    }
    if (!knowsSong(issuer, song))
    {
        bandMessage(issuer, joining ? "music_lack_skill_song_band" : "music_lack_skill_song_self");
        return;
    }

    issuer->setPerformingState(PlayerPerformance_Music);
    startMusicPerformance(issuer, song, false);
    if (issuer->getPerformingState() != PlayerPerformance_Music)
        return;

    // the idle members in range with an instrument and the song start with it (at the same
    // time: the same performance start); who lacks the song is told, the leader too
    bool lacking = false;
    PlayerList band = bandMembers(issuer, kBandMemberRange);
    for (PlayerObject *member : band)
    {
        if (member == issuer || member->getPerformingState() != PlayerPerformance_None || getInstrument(member) == 0)
            continue;
        if (!knowsSong(member, song))
        {
            bandMessage(member, "music_lack_skill_song_band");
            lacking = true;
            continue;
        }
        member->setPerformingState(PlayerPerformance_Music);
        startMusicPerformance(member, song, false);
    }

    bandMessage(issuer, joining ? "music_band_join_song_self" : "music_start_band_self");
    PlayerList everyone = bandMembers(issuer);
    for (PlayerObject *member : everyone)
    {
        if (member != issuer)
            bandMessage(member, joining ? "music_band_join_song_members" : "music_start_band_members", issuer->getId());
    }
    if (lacking)
        bandMessage(issuer, "music_lack_skill_band_member");
}

void EntertainerManager::stopBand(PlayerObject *issuer)
{
    PlayerList band = bandMembers(issuer);
    bandMessage(issuer, "music_prepare_stop_band_self");
    for (PlayerObject *member : band)
    {
        if (member != issuer)
            bandMessage(member, "music_prepare_stop_band_members", issuer->getId());
    }

    // every member playing music plays its outro; when the leader's ends, it tells the band
    // (stopEntertaining). Dancers dance on.
    for (PlayerObject *member : band)
    {
        if (member->getPerformingState() != PlayerPerformance_Music || member->isPerformingOutro())
            continue;
        member->setBandStopRole(member == issuer ? 1 : 2);
        startMusicOutro(member);
    }
}

void EntertainerManager::bandFlourish(PlayerObject *issuer, uint32 flourishId, const BString &instrument)
{
    if (issuer->getPerformingState() == PlayerPerformance_None)
    {
        bandMessage(issuer, "flourish_not_performing");
        return;
    }
    // the PreCU flourishes: 1..8
    if (flourishId < 1 || flourishId > 8)
    {
        bandMessage(issuer, "flourish_not_valid");
        return;
    }
    if (instrument.getLength() && !isInstrumentName(instrument))
    {
        bandMessage(issuer, "flourish_instrument_unknown");
        return;
    }

    // the band in range performing what the leader performs (or playing the named
    // instrument), that accepts band flourishes
    PlayerList band = bandMembers(issuer, kBandMemberRange);
    for (PlayerObject *member : band)
    {
        if (!member->getAcceptBandFlourishes() || member->isPerformingOutro())
            continue;
        if (member->getPerformingState() == PlayerPerformance_None)
            continue;
        if (instrument.getLength())
        {
            if (member->getPerformingState() != PlayerPerformance_Music || !playsInstrument(member, instrument))
                continue;
        }
        else if (member->getPerformingState() != issuer->getPerformingState())
            continue;

        flourish(member, flourishId);
        if (member == issuer)
            bandMessage(issuer, "flourish_perform_band_self");
        else
            bandMessage(member, "flourish_perform_band_member", 0, issuer->getId());
    }
}

void EntertainerManager::changeBandMusic(PlayerObject *issuer, BString song)
{
    if (issuer->getPerformingState() != PlayerPerformance_Music)
    {
        bandMessage(issuer, "music_must_be_performing_self");
        return;
    }
    if (issuer->isPerformingOutro())
    {
        bandMessage(issuer, "music_outro_wait");
        return;
    }
    if (playedInstrument(issuer) == 0)
    {
        bandMessage(issuer, "music_no_instrument");
        return;
    }
    // no song: the song list
    if (!song.getLength())
    {
        if (!showSongList(issuer, true, true))
            bandMessage(issuer, "music_lack_skill_song_self");
        return;
    }
    if (getPerformance(song) == NULL)
    {
        bandMessage(issuer, "music_invalid_song");
        return;
    }
    if (!knowsSong(issuer, song))
    {
        bandMessage(issuer, "music_lack_skill_song_self");
        return;
    }

    // every member playing music plays the new song on its instrument; who lacks it stops,
    // and the leader hears of it
    bool lacking = false;
    PlayerList band = bandMembers(issuer);
    for (PlayerObject *member : band)
    {
        if (member->getPerformingState() != PlayerPerformance_Music || member->isPerformingOutro())
            continue;
        if (member != issuer && !knowsSong(member, song))
        {
            bandMessage(member, "music_lack_skill_song_band");
            stopEntertaining(member);
            lacking = true;
            continue;
        }
        changeMusic(member, song);
    }
    if (lacking)
        bandMessage(issuer, "music_lack_skill_band_member");
}

bool EntertainerManager::joinBand(PlayerObject *musician)
{
    PlayerObject *playing = bandMusician(musician);
    if (!playing)
        return false;

    BString song = songOf(playing);
    if (!knowsSong(musician, song))
    {
        bandMessage(musician, "music_lack_skill_song_band");
        return true;
    }
    musician->setPerformingState(PlayerPerformance_Music);
    startMusicPerformance(musician, song, false);
    if (musician->getPerformingState() == PlayerPerformance_Music)
        bandMessage(musician, "music_join_band_self");
    return true;
}

void EntertainerManager::checkBandOnGroupJoin(PlayerObject *player)
{
    if (player->getPerformingState() != PlayerPerformance_Music || player->isPerformingOutro())
        return;
    PlayerObject *playing = bandMusician(player);
    if (!playing)
        return;
    BString mine = songOf(player);
    BString theirs = songOf(playing);
    if (strcmp(mine.getAnsi(), theirs.getAnsi()) == 0)
        return;
    bandMessage(player, "music_join_band_stop");
    stopEntertaining(player);
}

//======================================================================================================================
//
// the performance commands with their argument (startMusic, changeMusic, startDance,
// changeDance): the command handlers and the selection lists both run them
//

namespace
{

    void performanceMessage(PlayerObject *player, const char *message)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", message), player);
    }

    BString lowered(BString name)
    {
        name.convert(BSTRType_ANSI);
        name.toLower();
        return name;
    }

    // the list text: the name with its first letter upper case, the rest lower case
    BString displayName(const BString &name)
    {
        std::string text = name.getAnsi();
        for (char &c : text)
            c = static_cast<char>(::tolower(static_cast<unsigned char>(c)));
        if (!text.empty())
            text[0] = static_cast<char>(::toupper(static_cast<unsigned char>(text[0])));
        return BString(text.c_str());
    }

    const char *kSelectMusic = "selectMusic";
    const char *kSelectMusicChange = "selectMusicChange";
    const char *kSelectMusicBand = "selectMusicBand";
    const char *kSelectMusicBandChange = "selectMusicBandChange";
    const char *kSelectDance = "selectDance";
    const char *kSelectDanceChange = "selectDanceChange";
}

void EntertainerManager::cmdStartMusic(PlayerObject *performer, BString song)
{
    song = lowered(song);

    // the last song's outro still plays (music_outro_wait)
    if (performer->isPerformingOutro())
    {
        performanceMessage(performer, "music_outro_wait");
        return;
    }
    if (performer->getPerformingState() != PlayerPerformance_None)
    {
        performanceMessage(performer, "already_performing_self");
        return;
    }
    if (performer->states.checkStatesEither(CreatureState_Combat | CreatureState_Tumbling | CreatureState_Swimming))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), performer);
        return;
    }

    // the band plays: join its song, whatever was asked
    if (joinBand(performer))
        return;

    if (!song.getLength())
    {
        if (!showSongList(performer, false, false))
            performanceMessage(performer, "music_lack_skill_song_self");
        return;
    }
    if (getPerformance(song) == NULL)
    {
        performanceMessage(performer, "music_invalid_song");
        return;
    }
    if (!knowsSong(performer, song))
    {
        performanceMessage(performer, "music_lack_skill_song_self");
        return;
    }

    performer->setPerformingState(PlayerPerformance_Music);
    startMusicPerformance(performer, song);
}

void EntertainerManager::cmdChangeMusic(PlayerObject *performer, BString song)
{
    song = lowered(song);

    if (performer->getPerformingState() != PlayerPerformance_Music)
    {
        performanceMessage(performer, "music_must_be_performing_self");
        return;
    }
    if (performer->isPerformingOutro())
    {
        performanceMessage(performer, "music_outro_wait");
        return;
    }
    // in a playing band only /changebandmusic changes the song
    if (bandMusician(performer))
    {
        performanceMessage(performer, "music_must_match_band");
        return;
    }
    if (!song.getLength())
    {
        if (!showSongList(performer, false, true))
            performanceMessage(performer, "music_lack_skill_song_self");
        return;
    }
    if (getPerformance(song) == NULL)
    {
        performanceMessage(performer, "music_invalid_song");
        return;
    }
    if (!knowsSong(performer, song))
    {
        performanceMessage(performer, "music_lack_skill_song_self");
        return;
    }

    changeMusic(performer, song);
}

void EntertainerManager::cmdStartDance(PlayerObject *performer, BString dance)
{
    dance = lowered(dance);

    // no dance: the list of the dances known
    if (!dance.getLength())
    {
        showDanceList(performer, false);
        return;
    }
    if (performer->getPerformingState() != PlayerPerformance_None)
    {
        performanceMessage(performer, "already_performing_self");
        return;
    }

    if (performer->getSamplingState())
    {
        performer->getSampleData()->mPendingSample = false;
        gMessageLib->SendSystemMessage(::common::OutOfBand("survey", "sample_cancel"), performer);
    }

    if (performer->states.checkStatesEither(CreatureState_Combat | CreatureState_Tumbling | CreatureState_Swimming | CreatureState_Crafting))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), performer);
        return;
    }

    PerformanceStruct *performance = getPerformance(dance);
    if (performance == NULL || performance->requiredInstrument != 0)
    {
        performanceMessage(performer, "dance_unknown_self");
        return;
    }
    if (!knowsDance(performer, dance))
    {
        performanceMessage(performer, "dance_lack_skill_self");
        return;
    }

    performer->setPerformingState(PlayerPerformance_Dance);
    startDancePerformance(performer, dance);
}

void EntertainerManager::cmdChangeDance(PlayerObject *performer, BString dance)
{
    dance = lowered(dance);

    if (!dance.getLength())
    {
        showDanceList(performer, true);
        return;
    }
    if (performer->getPerformingState() != PlayerPerformance_Dance)
    {
        performanceMessage(performer, "dance_must_be_performing_self");
        return;
    }
    PerformanceStruct *performance = getPerformance(dance);
    if (performance == NULL || performance->requiredInstrument != 0)
    {
        performanceMessage(performer, "dance_unknown_self");
        return;
    }
    if (!knowsDance(performer, dance))
    {
        performanceMessage(performer, "dance_lack_skill_self");
        return;
    }

    changeDance(performer, dance);
}

//======================================================================================================================
//
// the selection lists: the songs the player knows for the instrument in hand, the dances the
// player knows, in the performance table's order; the pick runs the command that opened the
// list. The window's event string keeps which.
//

bool EntertainerManager::showSongList(PlayerObject *player, bool band, bool change)
{
    Item *instrument = dynamic_cast<Item *>(gWorldManager->getObjectById(playedInstrument(player)));
    if (!instrument)
    {
        performanceMessage(player, "music_no_instrument");
        return true;
    }

    BStringVector songs;
    for (PerformanceList::iterator it = mPerformanceList.begin(); it != mPerformanceList.end(); ++it)
    {
        PerformanceStruct *performance = *it;
        if (performance->requiredInstrument == 0 || performance->requiredInstrument != instrument->getItemType())
            continue;
        BString name(performance->performanceName);
        if (!knowsSong(player, name))
            continue;
        BString shown = displayName(name);
        bool listed = false;
        for (BStringVector::iterator song = songs.begin(); song != songs.end() && !listed; ++song)
            listed = strcmp(song->getAnsi(), shown.getAnsi()) == 0;
        if (!listed)
            songs.push_back(shown);
    }
    if (songs.empty())
        return false;

    const char *event = band ? (change ? kSelectMusicBandChange : kSelectMusicBand) : (change ? kSelectMusicChange : kSelectMusic);
    gUIManager->createNewListBox(player, event, "@performance:available_songs", "@performance:select_song", songs, player,
                                 SUI_Window_SelectMusic_Listbox, SUI_LB_OKCANCEL);
    return true;
}

bool EntertainerManager::showDanceList(PlayerObject *player, bool change)
{
    BStringVector dances;
    for (PerformanceList::iterator it = mPerformanceList.begin(); it != mPerformanceList.end(); ++it)
    {
        PerformanceStruct *performance = *it;
        if (performance->requiredInstrument != 0)
            continue;
        BString name(performance->performanceName);
        if (knowsDance(player, name))
            dances.push_back(displayName(name));
    }
    if (dances.empty())
        return false;

    gUIManager->createNewListBox(player, change ? kSelectDanceChange : kSelectDance, "@performance:available_dances", "@performance:select_dance",
                                 dances, player, SUI_Window_SelectDance_Listbox, SUI_LB_OKCANCEL);
    return true;
}

void EntertainerManager::performanceSelected(PlayerObject *player, UIWindow *window, int32 element)
{
    UIListBox *list = dynamic_cast<UIListBox *>(window);
    if (!list || element < 0 || static_cast<size_t>(element) >= list->getDataItems()->size())
        return;

    BString name = lowered(list->getDataItems()->at(element));
    BString event = window->getEventStr();
    event.convert(BSTRType_ANSI);
    const char *mode = event.getAnsi();

    if (strcmp(mode, kSelectMusic) == 0)
        cmdStartMusic(player, name);
    else if (strcmp(mode, kSelectMusicChange) == 0)
        cmdChangeMusic(player, name);
    else if (strcmp(mode, kSelectMusicBand) == 0)
        startBand(player, name);
    else if (strcmp(mode, kSelectMusicBandChange) == 0)
        changeBandMusic(player, name);
    else if (strcmp(mode, kSelectDance) == 0)
        cmdStartDance(player, name);
    else if (strcmp(mode, kSelectDanceChange) == 0)
        cmdChangeDance(player, name);
}
