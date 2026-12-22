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


#include "Tutorial.h"
#include "Buff.h"
#include "BuildingObject.h"
#include "CharSheetManager.h"
#include "Container.h"
#include "Datapad.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "ObjectFactory.h"
#include "SampleEvent.h"
#include "SchematicManager.h"
#include "UICloneSelectListBox.h"
#include "UIManager.h"
#include "UISkillSelectBox.h"
#include "UIOfferTeachBox.h"
#include "UIPlayerSelectBox.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "WaypointObject.h"
#include "SendSystemMailMessage.h"
#include "SocialChatTypes.h"

#include "Utils/EventHandler.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"
#include "Common/atMacroString.h"
#include "ChatServer/Mail.h"
#include "ChatServer/ChatOpcodes.h"

#ifdef _MSC_VER
#include <regex>  // NOLINT
#else
#include <boost/regex.hpp>  // NOLINT
#endif

#ifdef WIN32
using ::std::wregex;
using ::std::wsmatch;
using ::std::regex_search;
#else
using ::boost::wregex;
using ::boost::wsmatch;
using ::boost::regex_search;
#endif

#include "Utils/rand.h"

class TutorialQueryContainer
{
public:
    uint32 mQueryType;
    uint64 mId;
};

class TutorialStartingLocation
{
public:
    uint32 destinationPlanet;
    float  destX;
    float  destY;
    float  destZ;
};

#if defined(_MSC_VER)
const uint64 StartingRoom = 2203318222960;
#else
const uint64 StartingRoom = 2203318222960LLU;
#endif

// The weapon the Covard officer hands over: the noob CDEF pistol (An Empire
// Divided p. 392: 50-80, 4 s), the one new characters start with
// (migration 007), not the plain CDEF at the bottom of its crafting ranges.
const uint32 DefaultQuestWeaponFamily = 10;
const uint32 DefaultQuestWeaponType = 2755;


// const uint64 ItemOfficerRoom = (StartingRoom + 1);
// const uint64 BankAndBazzzarOfficerRoom = (ItemOfficerRoom + 1);
// const uint64 CloningAndInsuranceRoom = (BankAndBazzzarOfficerRoom + 1);

//=============================================================================
Tutorial::Tutorial(PlayerObject* player) :
    mPlayerObject(player),
    mState(0),
    mSubState(1),
    mCellId(0),
    mQuestWeaponFamily(DefaultQuestWeaponFamily),
    mQuestWeaponType(DefaultQuestWeaponType)
{
    // State shall be stored/fetched to/from DB.

    // query tutorial
    TutorialQueryContainer* asContainer = new TutorialQueryContainer();
    // asContainer->mObject = playerObject;
    asContainer->mQueryType = TutorialQuery_MainData;
    asContainer->mId = player->getId();

    (gWorldManager->getDatabase())->executeSqlAsync(this,asContainer,"SELECT character_state, character_substate, starting_profession FROM %s.character_tutorial WHERE character_id = %" PRIu64 "",gWorldManager->getDatabase()->galaxy(),player->getId());
    
}

Tutorial::~Tutorial()
{

    gScriptEngine->raiseEvent(ScriptEvent("tutorial_ended", mPlayerObject->getId()));

    // Save-update the state.
    gWorldManager->getDatabase()->executeSqlAsync(0,0,"UPDATE %s.character_tutorial SET character_state=%u,character_substate=GREATEST(character_substate,%u) WHERE character_id=%" PRIu64 "",gWorldManager->getDatabase()->galaxy(),mState, mSubState, mPlayerObject->getId());
}

void Tutorial::warpToStartingLocation(BString startingLocation)
{
    TutorialQueryContainer* asContainer = new TutorialQueryContainer();
    asContainer->mQueryType = TutorialQuery_PlanetLocation;
    asContainer->mId = mPlayerObject->getId();

    // The name comes from the client: escape it and match exactly.
    std::string location = gWorldManager->getDatabase()->escapeString(startingLocation.getAnsi());
    (gWorldManager->getDatabase())->executeSqlAsync(this,asContainer,"SELECT planet_id, x, y, z FROM %s.starting_location WHERE location = '%s'",gWorldManager->getDatabase()->galaxy(), location.c_str());
    
}

void Tutorial::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    TutorialQueryContainer* asyncContainer = reinterpret_cast<TutorialQueryContainer*>(ref);

    switch(asyncContainer->mQueryType)
    {
    case TutorialQuery_MainData:
    {
        DataBinding* binding = gWorldManager->getDatabase()->createDataBinding(3);
        binding->addField(DFT_uint32,offsetof(Tutorial,mState),4,0);
        binding->addField(DFT_int32,offsetof(Tutorial,mSubState),4,1);
        binding->addField(DFT_bstring,offsetof(Tutorial,mStartingProfession),64,2);

        uint64 count = result->getRowCount();

        if (count == 1)
        {
            result->getNextRow(binding,this);
        }
        else if (count == 0)
        {
            // First time, no tutorial data saved.
            mSubState = 1;
            mState = 1;

            // Save the state.
            (gWorldManager->getDatabase())->executeSqlAsync(0,0,"INSERT INTO %s.character_tutorial VALUES (%" PRIu64 ",%u,%u)",gWorldManager->getDatabase()->galaxy(),asyncContainer->mId,mState, mSubState);
    
        }
        gWorldManager->getDatabase()->destroyDataBinding(binding);

        // Here we go...
        this->startScript();
    }
    break;

    case TutorialQuery_PlanetLocation:
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(asyncContainer->mId));
        // An unknown starting location returns no row; reading it anyway sent
        // the player to a garbage planet id.
        if (!result || !result->getRowCount())
        {
            LOG(WARNING) << "Tutorial: unknown starting location for player " << asyncContainer->mId;
            break;
        }
        if (player)
        {
            DataBinding* binding = gWorldManager->getDatabase()->createDataBinding(4);
            TutorialStartingLocation startingLocation;

            binding->addField(DFT_uint32, offsetof(TutorialStartingLocation, destinationPlanet), 4, 0);
            binding->addField(DFT_float, offsetof(TutorialStartingLocation, destX), 4, 1);
            binding->addField(DFT_float, offsetof(TutorialStartingLocation, destY), 4, 2);
            binding->addField(DFT_float, offsetof(TutorialStartingLocation, destZ), 4, 3);

            result->getNextRow(binding, &startingLocation);

            startingLocation.destX += (gRandom->getRand()%5 - 2);
            startingLocation.destZ += (gRandom->getRand()%5 - 2);

            gMessageLib->sendClusterZoneTransferRequestByPosition(player,
                    glm::vec3(startingLocation.destX, startingLocation.destY, startingLocation.destZ),
                    startingLocation.destinationPlanet);

            // create waypoint at starting location.
            glm::vec3 position;
            position.x = startingLocation.destX;
            position.z = startingLocation.destZ;

            Datapad* datapad = player->getDataPad();

            WaypointObject* wp = datapad->getWaypointByName("@ui:cpt_avatar_location");
            if(wp)
            {
                datapad->removeWaypoint(wp->getId());
            }

            datapad->requestNewWaypoint("@ui:cpt_avatar_location", position, startingLocation.destinationPlanet, Waypoint_blue);

            //send starting emails
            sendStartingMails();
        }
        else
        {
        }
    }
    break;

    default:
    {
    }
    break;
    }
    delete asyncContainer;

}

//======================================================================================================================
//
// available for scripts
//
uint32 Tutorial::getState()
{
    return mState;
}

//======================================================================================================================
//
// Start the script.
//
// The rest is the script's (data/script/tutorial).
void Tutorial::startScript(void)
{
    gScriptEngine->raiseEvent(ScriptEvent("tutorial_started", mPlayerObject->getId()));
}


//======================================================================================================================
//
// available for scripts
//
uint32 Tutorial::getSubState()
{
    return mSubState;
}

//======================================================================================================================
//
// available for scripts
//
void Tutorial::setSubState(uint32 subState)
{
    // It never goes back: of two saves close together the later may come first.
    mSubState = subState;

    // Save-update the state.
    gWorldManager->getDatabase()->executeSqlAsync(0,0,"UPDATE %s.character_tutorial SET character_state=%u,character_substate=GREATEST(character_substate,%u) WHERE character_id=%" PRIu64 "",gWorldManager->getDatabase()->galaxy(),mState, mSubState, mPlayerObject->getId());
    

}

void Tutorial::setCellId(uint64 cellId)
{
    mCellId = cellId;
}

uint32 Tutorial::getRoom()
{
    if (mCellId == 0)
    {
        // We need to manually update the cell id since we have not passed any cell borders yet.
        if (mPlayerObject && mPlayerObject->isConnected())
        {
            mCellId = mPlayerObject->getParentId();
        }
    }
    return static_cast<uint32>(mCellId + 1 - StartingRoom); // First room is 1.
}

void Tutorial::addQuestWeapon(uint32 familyId, uint32 typeId)
{
    // gLogger->log(LogManager::DEBUG,"Tutorial::addItem Invoked",MSG_NORMAL);
    if (mPlayerObject && mPlayerObject->isConnected())
    {
        Inventory* inventory = dynamic_cast<Inventory*>(mPlayerObject->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory));
        if (inventory)
        {
            if ((familyId != 0) && (typeId != 0))
            {
                // Set new default weapon
                mQuestWeaponFamily = familyId;
                mQuestWeaponType = typeId;
            }
            gObjectFactory->requestNewDefaultItem(inventory,mQuestWeaponFamily,mQuestWeaponType,inventory->getId(),99, glm::vec3(), "");
        }
    }
}

uint32 Tutorial::getQuestWeaponFamily(void)
{
    return mQuestWeaponFamily;
}

uint32 Tutorial::getQuestWeaponType(void)
{
    return mQuestWeaponType;
}


void Tutorial::sendStartingLocationList(void)
{

    (void)gMessageLib->sendTutorialServerStatusRequest(mPlayerObject->getClient(), mPlayerObject->getId(), mPlayerObject->getAccountId());

    // "Select your destination by clicking on one of the planets on the screen.  When you have selected the planet, select which city you wish to travel to by clicking on the picture to the right of the screen.  When you are ready to travel to the city, click on the arrow in the lower right-hand corner of the screen."
    gMessageLib->SendSystemMessage(L"@newbie_tutorial/system_messages:select_dest", mPlayerObject);

}

void Tutorial::sendStartingMails(void)
{
    BString startingProfession = mStartingProfession;
    BString subject = "@newbie_tutorial/newbie_mail:welcome_subject";
    BString bodyDir = "newbie_tutorial/newbie_mail";
    BString bodyStr = "welcome_body";

    //sends the starting email
    SendSystemMailMessage* message = new SendSystemMailMessage();
    message->SendNewbieMailMessage(mPlayerObject, subject, bodyDir, bodyStr);

    if (strcmp(startingProfession.getAnsi(), "crafting_artisan") == 0)
    {
        subject = "@newbie_tutorial/newbie_mail:crafting_artisan_subject";
        bodyDir = "newbie_tutorial/newbie_mail";
        bodyStr = "crafting_artisan_body";
    }
    else if (strcmp(startingProfession.getAnsi(), "combat_brawler") == 0)
    {
        subject = "@newbie_tutorial/newbie_mail:combat_brawler_subject";
        bodyDir = "newbie_tutorial/newbie_mail";
        bodyStr = "combat_brawler_body";
    }
    else if (strcmp(startingProfession.getAnsi(), "social_entertainer") == 0)
    {
        subject = "@newbie_tutorial/newbie_mail:social_entertainer_subject";
        bodyDir = "newbie_tutorial/newbie_mail";
        bodyStr = "social_entertainer_body";
    }
    else if (strcmp(startingProfession.getAnsi(), "combat_marksman") == 0)
    {
        subject = "@newbie_tutorial/newbie_mail:combat_marksman_subject";
        bodyDir = "newbie_tutorial/newbie_mail";
        bodyStr = "combat_marksman_body";

    }
    else if (strcmp(startingProfession.getAnsi(), "science_medic") == 0)
    {
        subject = "@newbie_tutorial/newbie_mail:science_medic_subject";
        bodyDir = "newbie_tutorial/newbie_mail";
        bodyStr = "science_medic_body";
    }
    else if (strcmp(startingProfession.getAnsi(), "outdoors_scout") == 0)
    {
        subject = "@newbie_tutorial/newbie_mail:outdoors_scout_subject";
        bodyDir = "newbie_tutorial/newbie_mail";
        bodyStr = "outdoors_scout_body";
    }
    else
    {
        subject = "";
        bodyDir = "";
        bodyStr = "";
    }
    //sends the starting profession email
    message->SendNewbieMailMessage(mPlayerObject, subject, bodyDir, bodyStr);
    delete message;
}
