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
#include "BankTerminal.h"
#include "CraftingTool.h"
#include "CurrentResource.h"
#include "EntertainerManager.h"
#include "Item.h"
#include "NPCObject.h"
#include "ObjectController.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"
#include "SurveyTool.h"
#include "TravelMapHandler.h"
#include "UIManager.h"
#include "Wearable.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "MessageLib/MessageLib.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"
#include <algorithm>
#include <sstream>
#include <string>
#include "Common/OutOfBand.h"
#include "ContainerManager.h"
#include "Common/atMacroString.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"

using ::common::OutOfBand;



//======================================================================================================================
//
// stop listening
//

void ObjectController::_handlestoplistening(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* audience = dynamic_cast<PlayerObject*>(mObject))
        gEntertainerManager->stopListening(audience);
}

//======================================================================================================================
//
// stop watching
//

void ObjectController::_handlestopwatching(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if (PlayerObject* audience = dynamic_cast<PlayerObject*>(mObject))
        gEntertainerManager->stopWatching(audience);
}

//======================================================================================================================
//
// watch: the command's target
//

void ObjectController::_handlewatch(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* audience = dynamic_cast<PlayerObject*>(mObject);
    if (!audience)
        return;
    gEntertainerManager->startWatching(audience, targetId ? gWorldManager->getObjectById(targetId) : nullptr);
}

//======================================================================================================================
//
// listen: the command's target
//

void ObjectController::_handlelisten(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* audience = dynamic_cast<PlayerObject*>(mObject);
    if (!audience)
        return;
    gEntertainerManager->startListening(audience, targetId ? gWorldManager->getObjectById(targetId) : nullptr);
}

//======================================================================================================================
//
// stop dance
//

void ObjectController::_handlestopdance(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);

    // the performance ends for the dancer and its audience (stopEntertaining also ends its tick)
    if (entertainer->getPerformingState() == PlayerPerformance_Dance)
        gEntertainerManager->stopEntertaining(entertainer);

}

//======================================================================================================================
//
// stop music
//

void ObjectController::_handlestopmusic(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);

    if (entertainer->getPerformingState() == PlayerPerformance_Music)
    {
        // Already ending: the outro plays on.
        if (entertainer->isPerformingOutro())
            return;

        // Like the original servers: the song's outro first, the performance ends when it's
        // over (EntertainerManager::startMusicOutro)
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_prepare_stop_self"), entertainer);
        gEntertainerManager->startMusicOutro(entertainer);
    }
}

//======================================================================================================================
//
// flourish
//
// /pausedance: the client's command table runs the stop dance command for it
void ObjectController::_handlePauseDance(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    _handlestopdance(targetId, message, cmdProperties);
}

void ObjectController::_handlePauseMusic(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{

    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);

    if(entertainer->getPerformingState() != PlayerPerformance_Music)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "music_fail"), entertainer);
        return;
    }

    gMessageLib->sendperformFlourish(entertainer, 0);

}

void ObjectController::_handleflourish(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{

    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);

    //are we performing???
    if(entertainer->getPerformingState() == PlayerPerformance_None)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "flourish_not_performing"), entertainer);
        return;
    }
    // no flourishes over the outro
    if(entertainer->isPerformingOutro())
        return;
    uint8 flourishMax = 8;

    if(entertainer->getPerformingState() == PlayerPerformance_Dance)
        flourishMax = 9;

    //find out what flourish we are supposed to play
    BString dataStr;
    message->getStringUnicode16(dataStr);
    uint32 mFlourishId = 0;
    swscanf(dataStr.getUnicode16().c_str(),L"%u",&mFlourishId);

    if((mFlourishId < 1)||(mFlourishId > flourishMax))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "flourish_not_valid"), entertainer);
        return;
    }

    //give notice
    gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "flourish_perform"), entertainer);
    gEntertainerManager->flourish(entertainer,mFlourishId);
}

//======================================================================================================================
// change the dance
//======================================================================================================================

void ObjectController::_handleChangeDance(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // no dance: the list of the dances known
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);
    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);

    gEntertainerManager->cmdChangeDance(entertainer, dataStr);
}

//======================================================================================================================
// Add or remove somebody to or from our denyservice List
//======================================================================================================================

void ObjectController::_handleDenyService(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);
    //either add or remove a player from the list if one is added to the commandline
    //or show a list box with all Players on the List to select one to be removed

    BString dataStr;
    dataStr.setType(BSTRType_Unicode16);
    PlayerObject* outcast;
    //find out the id of the player if he should happen to be near
    message->setIndex(32);
    outcast = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(message->getUint64()));
    if(!outcast)
    {
        //if the poor sod is not known to the client by either being offline or somewhere else
        message->getStringUnicode16(dataStr);
        dataStr.convert(BSTRType_ANSI);
        //whatever they may have entered we will now have to check if it exists...
        //entertainers / players targetedwill not be send by the client
        //let the entertainermanager check it
        if (dataStr.getLength() >0)
        {
            gEntertainerManager->verifyOutcastName(entertainer,dataStr.getAnsi());
            return;
        }

    }
    else
    {
        //poor sod is near and will now be added to our list (or removed)
        gEntertainerManager->toggleOutcastId(entertainer,outcast->getId(),outcast->getFirstName());
        return;
    }

    //No valid player : show us a list of all players on our List
    gEntertainerManager->showOutcastList(entertainer);

}

//======================================================================================================================
// change the music
//======================================================================================================================

void ObjectController::_handleChangeMusic(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // no song: the list of the songs known for the instrument
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);
    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);

    gEntertainerManager->cmdChangeMusic(entertainer, dataStr);
}

//======================================================================================================================
// start dance
//======================================================================================================================

void ObjectController::_handlestartdance(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // no dance: the list of the dances known
    PlayerObject*	performer	= dynamic_cast<PlayerObject*>(mObject);
    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);

    gEntertainerManager->cmdStartDance(performer, dataStr);
}

//======================================================================================================================
// start music
//======================================================================================================================

void ObjectController::_handlestartmusic(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // no song: the list of the songs known for the instrument
    PlayerObject*	performer	= dynamic_cast<PlayerObject*>(mObject);
    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);

    gEntertainerManager->cmdStartMusic(performer, dataStr);
}

//======================================================================================================================
//stops the band (instruments) from playing
//======================================================================================================================

void ObjectController::_handleStopBand(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // any band member; every member playing music plays its outro
    PlayerObject*	performer	= dynamic_cast<PlayerObject*>(mObject);
    gEntertainerManager->stopBand(performer);
}

//======================================================================================================================
//starts the band (instruments)
//======================================================================================================================

void ObjectController::_handleStartBand(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	performer	= dynamic_cast<PlayerObject*>(mObject);

    //get song
    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);

    // any band member (alone when ungrouped)
    gEntertainerManager->startBand(performer, dataStr);
}

//======================================================================================================================
//performs a bandflourish
//======================================================================================================================

void ObjectController::_handleBandFlourish(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    // /bandFlourish <on|off|status>, <number> [instrument]
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);

    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);
    std::string params = dataStr.getLength() ? dataStr.getAnsi() : "";
    std::string first, second;
    {
        std::istringstream tokens(params);
        tokens >> first >> second;
    }
    std::string lower = first;
    std::transform(lower.begin(), lower.end(), lower.begin(), ::tolower);

    if (first.empty())
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "band_flourish_format"), entertainer);
        return;
    }

    bool numeric = std::all_of(first.begin(), first.end(), ::isdigit);
    if (!numeric)
    {
        if (lower == "on")
        {
            entertainer->setAcceptBandFlourishes(true);
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "band_flourish_on"), entertainer);
        }
        else if (lower == "off")
        {
            entertainer->setAcceptBandFlourishes(false);
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "band_flourish_off"), entertainer);
        }
        else
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance",
                entertainer->getAcceptBandFlourishes() ? "band_flourish_status_on" : "band_flourish_status_off"), entertainer);
            if (lower != "status")
                gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "band_flourish_format"), entertainer);
        }
        return;
    }

    uint32 flourishId = first.size() > 2 ? 99 : static_cast<uint32>(std::stoul(first));
    gEntertainerManager->bandFlourish(entertainer, flourishId, BString(second.c_str()));
}

//======================================================================================================================
// change the band's song
//======================================================================================================================

void ObjectController::_handleChangeBandMusic(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	entertainer	= dynamic_cast<PlayerObject*>(mObject);

    BString dataStr;
    message->getStringUnicode16(dataStr);
    dataStr.convert(BSTRType_ANSI);

    // any band member
    gEntertainerManager->changeBandMusic(entertainer, dataStr);
}

//=============================================================================================================================
//
// image design
//

void ObjectController::_handleImageDesign(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{

    PlayerObject* designObject = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId));
    PlayerObject*	imageDesigner	= dynamic_cast<PlayerObject*>(mObject);

    if(!designObject)
        return;

    if(!imageDesigner)
        return;

    if(designObject->states.getPosture() == CreaturePosture_Dead)
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer","target_dead", 0, designObject->getId(), 0), imageDesigner);
        return;
    }

    if(designObject->isIncapacitated())
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer","target_dead", 0, designObject->getId(), 0), imageDesigner);
        return;
    }

    if(!imageDesigner->checkSkill(SMSkill_NoviceEntertainer))
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer","not_an_image_designer"), imageDesigner);
        return;
    }
    //Sch we need to add more states and checks - Rouse
    if(imageDesigner->states.checkStatesEither(CreatureState_Combat | CreatureState_Tumbling | CreatureState_Swimming | CreatureState_Crafting))
    {
        gMessageLib->SendSystemMessage(L"You cannot perform that action on this target", imageDesigner);
        return;
    }

    if(imageDesigner->getImageDesignSession() != IDSessionNONE)
    {
        if(imageDesigner->getImageDesignSession() == IDSessionID)
            gMessageLib->SendSystemMessage(OutOfBand("image_designer","already_image_designing"), imageDesigner);
        else
            gMessageLib->SendSystemMessage(OutOfBand("image_designer","already_being_image_designed"), imageDesigner);
        return;
    }

    if(designObject->getImageDesignSession() != IDSessionNONE)
    {
        if(designObject->getImageDesignSession() == IDSessionID)
            gMessageLib->SendSystemMessage(OutOfBand("image_designer","target_is_image_designing"), imageDesigner);
        else
            gMessageLib->SendSystemMessage(OutOfBand("image_designer","outstanding_offer"), imageDesigner);
        return;
    }

    if(glm::distance(designObject->getWorldPosition(), imageDesigner->getWorldPosition()) > 16)
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer","out_of_range"), imageDesigner);
        return;
    }

    if((designObject != imageDesigner) && (designObject->getGroupId() != imageDesigner->getGroupId() ))
    {
        gMessageLib->SendSystemMessage(OutOfBand("image_designer","not_in_same_group"), imageDesigner);
        return;
    }

    designObject->SetImageDesignSession(IDSessionPREY);
    designObject->setIDPartner(imageDesigner->getId());
    imageDesigner->SetImageDesignSession(IDSessionID);
    imageDesigner->setIDPartner(designObject->getId());

    gMessageLib->sendImageDesignStartMessage(imageDesigner,designObject);

}

void ObjectController::handleImageDesignChangeMessage(Message* message,uint64 targetId)
{
    message->getUint32();

    uint64 dsgObjectId	= message->getUint64();//Id of the one being Ided
    uint64 idObjectId	= message->getUint64(); // our object id?

    uint64 buildingId	= message->getUint64();//probably the buildings ID

    uint32 ColorCounter;
    uint32 AttributeCounter;
    BString hair;
    BString holoEmote;

    PlayerObject*	messageGenerator	=	dynamic_cast<PlayerObject*>(mObject);
    PlayerObject*	imageDesigner		=	dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(dsgObjectId));
    PlayerObject*	customer			=	dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(idObjectId));


    if(!customer)
        return;

    if(!imageDesigner)
        return;

    uint8 designerCommit,statMigration,flagHair;
    uint32 customerAccept;

    uint16 unknown1;
    uint32 smTimer;//timer statMigration
    uint32 sessionId;
    uint32 creditsDemanded,creditsOffered;
    uint32 skillLevel1,skillLevel2,skillLevel3,skillLevel4;


    message->getUint8(flagHair);
    message->getStringAnsi(hair);


    message->getUint16(unknown1); //string only relevant to ID, plain uint16 for customer
    message->getUint32(smTimer);//bitmap timer for statMigration(only 4 minutes available)
    message->getUint32(sessionId);//some sort of Id session identification?
    message->getUint32(creditsDemanded);
    message->getUint32(creditsOffered);

    message->getUint8(designerCommit);//comited by designer
    message->getUint32(customerAccept);//comitted by customer
    message->getUint8(statMigration);

    //we could test here for cheaters :P
    message->getUint32(skillLevel1);
    message->getUint32(skillLevel2);
    message->getUint32(skillLevel3);
    message->getUint32(skillLevel4);

    message->getUint32(AttributeCounter);
    BString attribute;
    float value;
    for(uint32 i=0; i<AttributeCounter; i++)
    {
        message->getStringAnsi(attribute);
        value = message->getFloat();

        customer->UpdateIdAttributes(attribute,value);
    }

    uint32 colorvalue;
    message->getUint32(ColorCounter);
    for(uint32 i=0; i<ColorCounter; i++)
    {
        message->getStringAnsi(attribute);
        colorvalue = message->getUint32();

        customer->UpdateIdColors(attribute,static_cast<uint16>(colorvalue));
    }

    message->getStringAnsi(holoEmote);

    if(((imageDesigner == customer) || customerAccept) && designerCommit)
    {
        if(imageDesigner->getImageDesignSession() == IDSessionNONE)
            return;

        imageDesigner->setIDPartner(0);
        customer->setIDPartner(0);

        imageDesigner->SetImageDesignSession(IDSessionNONE);
        customer->SetImageDesignSession(IDSessionNONE);
        //changelists get deleted
        gEntertainerManager->commitIdChanges(customer,imageDesigner,hair,creditsOffered, statMigration,holoEmote,flagHair);
    }

    if((imageDesigner == messageGenerator) && designerCommit)
    {
        uint32 idTimer	= gWorldConfig->getConfiguration<uint32>("Player_Timer_IDSessionTimeOut",(uint32)60000);
        messageGenerator->setImageDesignerTaskId(gWorldManager->addImageDesignerToProcess(messageGenerator,idTimer));
    }

    //if(imageDesigner->getImageDesignSession() == IDSessionPREY)
    //gMessageLib->sendIDChangeMessage(customer,customer,imageDesigner,hair, sessionId,creditsOffered, creditsDemanded,customerAccept,designerCommit,statMigration,smTimer,flagHair,buildingId,holoEmote);

    //if(imageDesigner->getImageDesignSession() == IDSessionID)
    //{
    // Pass the update to the other side of the session: the customer's
    // offer and acceptance to the designer, the designer's changes, fee and
    // commit to the customer. It only ever went to the customer, so the
    // designer never saw the offer and couldn't commit with a fee set.
    PlayerObject* recipient = (messageGenerator == customer) ? imageDesigner : customer;
    // (Designing yourself: it goes back to you, as it always did.)
    gMessageLib->sendIDChangeMessage(recipient,imageDesigner,customer,hair, sessionId,creditsOffered, creditsDemanded,customerAccept,designerCommit,statMigration,smTimer,flagHair,buildingId,holoEmote);
    //}

}

void ObjectController::handleImageDesignStopMessage(Message* message,uint64 targetId)
{

    message->getUint32(); // unknown
    uint64 dsgObjectId = message->getUint64();//Id of the one being Ided
    uint64 idObjectId = message->getUint64(); // our object id?
    message->getUint64();

    //the one who send the message - either id or customer
    PlayerObject*	messageGenerator	=	dynamic_cast<PlayerObject*>(mObject);

    //the imagedesigner
    PlayerObject*	imageDesigner		=	dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(dsgObjectId));//

    //the customer
    PlayerObject*	customer			=	dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(idObjectId));


    if(!customer)
    {
        return;
    }

    if(!imageDesigner)
        return;
    uint8 flag1,flag2,flag3;


    //always remember id and prey are swapped here
    message->getUint8(flag1);
    BString hair;
    message->getStringAnsi(hair);
    uint16 unknown1;
    uint32 counter1,counter2,creditsDemanded,creditsOffered;

    message->getUint16(unknown1);
    message->getUint32(counter1);
    message->getUint32(counter2);//some sort of Id session identification?
    message->getUint32(creditsDemanded);
    message->getUint32(creditsOffered);

    uint32 unknown2;
    message->getUint8(flag2);
    message->getUint32(unknown2);
    message->getUint8(flag3);

    uint32 skillLevel1,skillLevel2,skillLevel3,skillLevel4;

    message->getUint32(skillLevel1);
    message->getUint32(skillLevel2);
    message->getUint32(skillLevel3);
    message->getUint32(skillLevel4);

    if(messageGenerator->getImageDesignSession() == IDSessionPREY)
    {
        gMessageLib->sendIDEndMessage(imageDesigner,customer,imageDesigner,hair, counter2,creditsOffered, 0,unknown2,flag2,flag3,counter1);
        gMessageLib->SendSystemMessage(L"The Customer cancelled the session.", imageDesigner);
    }

    if(messageGenerator->getImageDesignSession() == IDSessionID)
    {
        gMessageLib->sendIDEndMessage(customer,customer,imageDesigner,hair, counter2,creditsOffered, 0,unknown2,flag2,flag3,counter1);

    }

    imageDesigner->setIDPartner(0);
    customer->setIDPartner(0);
    imageDesigner->SetImageDesignSession(IDSessionNONE);
    customer->SetImageDesignSession(IDSessionNONE);



}

//=============================================================================================================================
void ObjectController::_handleRequestStatMigrationData(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	we	= dynamic_cast<PlayerObject*>(mObject);
    BString dataStr;
    message->getStringUnicode16(dataStr);

    uint32 value1,value2,value3,value4,value5,value6,value7,value8,value9;

    swscanf(dataStr.getUnicode16().c_str(),L"%u %u %u %u %u %u %u %u %u",&value1,&value2,&value3,&value4,&value5,&value6,&value7,&value8,&value9);

    we->getHam()->setTargetStatValue(HamBar_Health,value1);
    we->getHam()->setTargetStatValue(HamBar_Strength,value2);
    we->getHam()->setTargetStatValue(HamBar_Constitution,value3);

    we->getHam()->setTargetStatValue(HamBar_Action,value4);
    we->getHam()->setTargetStatValue(HamBar_Quickness,value5);
    we->getHam()->setTargetStatValue(HamBar_Stamina,value6);

    we->getHam()->setTargetStatValue(HamBar_Mind,value7);
    we->getHam()->setTargetStatValue(HamBar_Focus,value8);
    we->getHam()->setTargetStatValue(HamBar_Willpower,value9);

    //add it to the db
    int8 sql[400];
    sprintf(sql, "call %s.sp_CharacterStatMigrationCreate (%" PRIu64 ",%u,%u,%u,%u,%u,%u,%u,%u,%u,0)", mDatabase->galaxy(), we->getId(),value1,value2,value3,value4,value5,value6,value7,value8,value9);
    ObjControllerAsyncContainer* asyncContainer;
    asyncContainer = new ObjControllerAsyncContainer(OCQuery_Nope);
    mDatabase->executeProcedureAsync(this,asyncContainer,sql);

    //We need to check to see if we're in the tutorial. If so these changes are INSTANT!
    if(gWorldConfig->isTutorial())
    {
        Ham* pHam = we->getHam();
        uint32 currentAmount = pHam->getTotalHamCount();

        uint32 nextAmount = pHam->getTargetStatValue(HamBar_Health);
        nextAmount += pHam->getTargetStatValue(HamBar_Strength);
        nextAmount += pHam->getTargetStatValue(HamBar_Constitution);
        nextAmount += pHam->getTargetStatValue(HamBar_Action);
        nextAmount += pHam->getTargetStatValue(HamBar_Quickness);
        nextAmount += pHam->getTargetStatValue(HamBar_Stamina);
        nextAmount += pHam->getTargetStatValue(HamBar_Mind);
        nextAmount += pHam->getTargetStatValue(HamBar_Focus);
        nextAmount += pHam->getTargetStatValue(HamBar_Willpower);

        if(currentAmount == nextAmount)
        {
            int32 value;

            value = pHam->getTargetStatValue(HamBar_Health) - pHam->getPropertyValue(HamBar_Health,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Health,HamProperty_BaseHitpoints,value,true);

            value = pHam->getTargetStatValue(HamBar_Strength) - pHam->getPropertyValue(HamBar_Strength,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Strength,HamProperty_BaseHitpoints,value,true);

            value = pHam->getTargetStatValue(HamBar_Constitution) - pHam->getPropertyValue(HamBar_Constitution,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Constitution,HamProperty_BaseHitpoints,value,true);



            value = pHam->getTargetStatValue(HamBar_Action) - pHam->getPropertyValue(HamBar_Action,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Action,HamProperty_BaseHitpoints,value,true);

            value = pHam->getTargetStatValue(HamBar_Quickness) - pHam->getPropertyValue(HamBar_Quickness,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Quickness,HamProperty_BaseHitpoints,value,true);

            value = pHam->getTargetStatValue(HamBar_Stamina) - pHam->getPropertyValue(HamBar_Stamina,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Stamina,HamProperty_BaseHitpoints,value,true);



            value = pHam->getTargetStatValue(HamBar_Mind) - pHam->getPropertyValue(HamBar_Mind,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Mind,HamProperty_BaseHitpoints,value,true);

            value = pHam->getTargetStatValue(HamBar_Focus) - pHam->getPropertyValue(HamBar_Focus,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Focus,HamProperty_BaseHitpoints,value,true);

            value = pHam->getTargetStatValue(HamBar_Willpower) - pHam->getPropertyValue(HamBar_Willpower,HamProperty_BaseHitpoints);
            pHam->updatePropertyValue(HamBar_Willpower,HamProperty_BaseHitpoints,value,true);

            //now the db
            ObjControllerAsyncContainer* asyncContainer2;

            int8 sql[1024];
            asyncContainer2 = new ObjControllerAsyncContainer(OCQuery_Null);
            sprintf(sql,"UPDATE %s.character_attributes SET health_max = %i, strength_max = %i, constitution_max = %i, action_max = %i, quickness_max = %i, stamina_max = %i, mind_max = %i, focus_max = %i, willpower_max = %i where character_id = %" PRIu64 "",mDatabase->galaxy(),pHam->getTargetStatValue(HamBar_Health),pHam->getTargetStatValue(HamBar_Strength),pHam->getTargetStatValue(HamBar_Constitution), pHam->getTargetStatValue(HamBar_Action),pHam->getTargetStatValue(HamBar_Quickness),pHam->getTargetStatValue(HamBar_Stamina),pHam->getTargetStatValue(HamBar_Mind) ,pHam->getTargetStatValue(HamBar_Focus) ,pHam->getTargetStatValue(HamBar_Willpower) ,we->getId());
            mDatabase->executeSqlAsync(this,asyncContainer2,sql);
            

            asyncContainer2 = new ObjControllerAsyncContainer(OCQuery_Null);
            sprintf(sql,"UPDATE %s.character_attributes SET health_current = %i, strength_current = %i, constitution_current = %i, action_current = %i, quickness_current = %i, stamina_current = %i, mind_current = %i, focus_current = %i, willpower_current = %i where character_id = %" PRIu64 "",mDatabase->galaxy(),pHam->getTargetStatValue(HamBar_Health),pHam->getTargetStatValue(HamBar_Strength),pHam->getTargetStatValue(HamBar_Constitution), pHam->getTargetStatValue(HamBar_Action),pHam->getTargetStatValue(HamBar_Quickness),pHam->getTargetStatValue(HamBar_Stamina),pHam->getTargetStatValue(HamBar_Mind) ,pHam->getTargetStatValue(HamBar_Focus) ,pHam->getTargetStatValue(HamBar_Willpower) ,we->getId());
            mDatabase->executeSqlAsync(this,asyncContainer2,sql);
            
        }
    }
}

//=============================================================================================================================
void ObjectController::_handleStatMigration(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject*	we	= dynamic_cast<PlayerObject*>(mObject);

    int8 sql[500];

    ObjControllerAsyncContainer* asyncContainer;

    asyncContainer = new ObjControllerAsyncContainer(OCQuery_StatRead);
    asyncContainer->playerObject = we;

    sprintf(sql,"SELECT target_health, target_strength, target_constitution, target_action, target_quickness, target_stamina, target_mind, target_focus, target_willpower FROM %s.character_stat_migration where character_id = %" PRIu64,mDatabase->galaxy(), we->getId());
    mDatabase->executeSqlAsync(this,asyncContainer,sql);
    
}


void ObjectController::_handlePlayHoloEmote(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    //start parsing the commandline
    //either we need to give help
    //or we have a request for a specific emote
    BString dataStr;
    message->getStringUnicode16(dataStr);

    // Have to convert BEFORE using toLower, since the conversion done there is removed It will assert().
    // Either do the conversion HERE, or better fix the toLower so it handles unicode also.
    dataStr.convert(BSTRType_ANSI);
    dataStr.toLower();

    PlayerObject*	we	= dynamic_cast<PlayerObject*>(mObject);

    if(!we)
        return;

    HoloStruct* myEmote = gEntertainerManager->getHoloEmoteByCRC(we->getHoloEmote());

    if(!myEmote)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("image_designer", "no_holoemote"), we);
        return;
    }

    if(we->getHoloCharge()<= 0)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("image_designer", "no_charges_holoemote"), we);
        return;
    }

    int8 cmdLine[32] = {0};
    sscanf(dataStr.getAnsi(),"%31s",cmdLine);

    if(!strcmp(cmdLine,"remove"))
    {
        //remove from playerObject
        gMessageLib->SendSystemMessage(::common::OutOfBand("image_designer", "remove_holoemote"), we);
        we->setHoloCharge(0);
        we->setHoloEmote(0);
        //dont forget to remove from db, too
        return;
    }

    bool lotsOfStuff = false;

    if(!strcmp(cmdLine,"help"))
    {
        if(!strcmp(myEmote->pEmoteName,"all"))
        {
            lotsOfStuff = true;
        }

        //just give help
        int8 sql[512], sql1[512];

        if(lotsOfStuff)
        {
            sprintf(sql1,"Your Holo-Emote generator can play all Holo-Emotes available. You have %u charges remaining."
                    "\xa To play your Holo-Emote type \x2fholoemote \x3cname\x3e.\xa To delete your Holo-Emote type \x2fholoemote delete. "
                    "\xa Purchasing a new Holo-Emote will automatically delete your current Holo-Emote.",we->getHoloCharge());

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
                    "\xa Purchasing a new Holo-Emote will automatically delete your current Holo-Emote.",myEmote->pEmoteName,we->getHoloCharge(),myEmote->pEmoteName);
        }



        gUIManager->createNewMessageBox(NULL,"holoHelpOff","Holo-Emote Help",sql,we);

        return;
    }

    HoloStruct* requestedEmote = gEntertainerManager->getHoloEmoteIdbyName(cmdLine);

    if(!requestedEmote)
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("image_designer", "holoemote_help"), we);
        return;
    }

    //its *not* all
    //only play if we own the relevant generator and havnt requested holoemote all
    if(((requestedEmote->pId == myEmote->pId)||(myEmote->pId == 0))&& (requestedEmote->pId != 0))
    {
        if(we->decHoloCharge())
        {
            std::string effect = gWorldManager->getClientEffect(requestedEmote->pId);
            gMessageLib->sendPlayClientEffectObjectMessage(effect,"head",we);
            int8 sql[256];
            sprintf(sql,"update %s.character_holoemotes set charges = charges-1 where character_id = %" PRIu64 "",mDatabase->galaxy(), we->getId());
            mDatabase->executeSqlAsync(this,new(mDBAsyncContainerPool.malloc()) ObjControllerAsyncContainer(OCQuery_Nope),sql);
            
        }
        else
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("image_designer", "no_charges_holoemote"), we);
            return;
        }
    }
    else
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("image_designer", "holoemote_help"), we);
        return;
    }

}

//======================================================================================================================
//
// the entertainer effects (/distract, /firejet, /dazzle, /colorlights, /smokebomb, /spotlight,
// /ventriloquism): show only, while performing the right kind. Their levels, costs and
// waits are the client's datatables/performance/perform_effect.iff (Publish 14): a level
// needs the performer's healing_dance_ability (dancing) or healing_music_ability (playing);
// one asked above the skill steps down ("effect_level_too_high"), none asked is the highest
// the skill allows. It costs action, and the next effect waits for this one's duration.
//

namespace
{
    enum EffectTarget { Effect_Stationary = 1, Effect_Target = 2, Effect_Self = 3 };

    struct EffectLevel { int32 skill; float duration; int32 action; };

    struct EffectInfo
    {
        const char* name;           // clienteffect/entertainer_<name>_level_<n>.cef
        const char* message;        // performance:effect_perform_<...>
        bool dance, music;          // the performance kinds it works in
        EffectTarget target;
        EffectLevel levels[3];
    };

    const EffectInfo kDazzle        = { "dazzle", "effect_perform_dazzle", true, true, Effect_Self, {{10, 5.0f, 30}, {30, 5.0f, 60}, {75, 5.0f, 90}} };
    const EffectInfo kDistract      = { "distract", "effect_perform_distract", true, false, Effect_Self, {{20, 2.0f, 30}, {50, 5.0f, 60}, {75, 5.0f, 90}} };
    const EffectInfo kSpotLight     = { "spot_light", "effect_perform_spot_light", true, true, Effect_Self, {{10, 2.0f, 30}, {20, 2.0f, 60}, {30, 2.0f, 90}} };
    const EffectInfo kColorLights   = { "color_lights", "effect_perform_color_lights", true, true, Effect_Self, {{10, 2.0f, 30}, {20, 2.0f, 60}, {50, 2.0f, 90}} };
    const EffectInfo kSmokeBomb     = { "smoke_bomb", "effect_perform_smoke_bomb", true, false, Effect_Stationary, {{30, 5.0f, 30}, {50, 5.0f, 60}, {75, 5.0f, 90}} };
    const EffectInfo kFireJets      = { "fire_jets", "effect_perform_fire_jets", false, true, Effect_Stationary, {{20, 5.0f, 30}, {50, 5.0f, 60}, {75, 5.0f, 90}} };
    const EffectInfo kVentriloquism = { "ventriloquism", "effect_perform_ventriloquism", false, true, Effect_Target, {{30, 10.0f, 30}, {50, 10.0f, 60}, {75, 10.0f, 90}} };

    void performEffect(PlayerObject* we, Message* message, uint64 targetId, const EffectInfo& effect)
    {
        BString dataStr;
        message->getStringUnicode16(dataStr);
        dataStr.convert(BSTRType_ANSI);

        PerformingState performing = we->getPerformingState();
        if(performing == PlayerPerformance_None)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_not_performing"), we);
            return;
        }
        bool dancing = performing == PlayerPerformance_Dance;
        if(dancing ? !effect.dance : !effect.music)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_not_performing_correct"), we);
            return;
        }

        // the level asked (1-3; none or another: the highest), down to what the skill allows
        int level = 0;
        bool asked = dataStr.getLength() && sscanf(dataStr.getAnsi(), "%d", &level) == 1 && level >= 1 && level <= 3;
        if(!asked)
            level = 3;
        int32 skill = we->getSkillModValue(dancing ? SMod_healing_dance_ability : SMod_healing_music_ability);
        bool told = false;
        while(level > 0 && skill < effect.levels[level - 1].skill)
        {
            --level;
            if(asked && !told)
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_level_too_high"), we);
                told = true;
            }
        }
        if(level == 0)
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_lack_skill_self"), we);
            return;
        }
        const EffectLevel& at = effect.levels[level - 1];

        uint64 now = gWorldManager->GetCurrentGlobalTick();
        if(now < we->getEffectReadyAt())
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_wait_self"), we);
            return;
        }

        // ventriloquism: the command's target, else the selected one (a creature)
        Object* on = we;
        if(effect.target == Effect_Target)
        {
            if(targetId == 0)
                targetId = we->getTargetId();
            CreatureObject* creature = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(targetId));
            if(!creature || creature == we)
            {
                gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_need_target"), we);
                return;
            }
            on = creature;
        }

        if(!we->getHam()->checkMainPools(0, at.action, 0))
        {
            gMessageLib->SendSystemMessage(::common::OutOfBand("performance", "effect_too_tired"), we);
            return;
        }
        we->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, -at.action);
        we->setEffectReadyAt(now + static_cast<uint64>(at.duration * 1000.0f));

        gMessageLib->SendSystemMessage(::common::OutOfBand("performance", effect.message), we);
        char effectStr[96];
        snprintf(effectStr, sizeof(effectStr), "clienteffect/entertainer_%s_level_%d.cef", effect.name, level);
        // stationary ones play where the performer stands: on the performer, who can't move
        // without ending the performance (and so they play in a cell too)
        gMessageLib->sendPlayClientEffectObjectMessage(effectStr, "", on);
    }
}

void ObjectController::_handleDistract(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kDistract);
}

void ObjectController::_handleFireJet(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kFireJets);
}

void ObjectController::_handleDazzle(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kDazzle);
}

void ObjectController::_handleColorLights(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kColorLights);
}

void ObjectController::_handleSmokeBomb(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kSmokeBomb);
}

void ObjectController::_handleSpotLight(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kSpotLight);
}

void ObjectController::_handleVentriloquism(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    if(PlayerObject* we = dynamic_cast<PlayerObject*>(mObject))
        performEffect(we, message, targetId, kVentriloquism);
}

//======================================================================================================================
//
// /setPerformanceBuffTarget [name]: the command's target, else the player of that name nearby
//

void ObjectController::_handleSetPerformanceBuffTarget(uint64 targetId,Message* message,ObjectControllerCmdProperties* cmdProperties)
{
    PlayerObject* entertainer = dynamic_cast<PlayerObject*>(mObject);
    if (!entertainer)
        return;
    PlayerObject* target = targetId ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId)) : nullptr;
    if (!target)
    {
        BString dataStr;
        message->getStringUnicode16(dataStr);
        dataStr.convert(BSTRType_ANSI);
        std::string name = dataStr.getLength() ? dataStr.getAnsi() : "";
        std::string first = name.substr(0, name.find(' '));
        std::transform(first.begin(), first.end(), first.begin(), ::tolower);
        if (!first.empty())
        {
            gContainerManager->sendToRegisteredPlayers(entertainer, [&] (PlayerObject* const player)
            {
                std::string candidate = player->getFirstName().getAnsi() ? player->getFirstName().getAnsi() : "";
                std::transform(candidate.begin(), candidate.end(), candidate.begin(), ::tolower);
                if (!target && candidate == first)
                    target = player;
            });
        }
    }
    gEntertainerManager->setPerformanceBuffTarget(entertainer, target);
}
