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
#include "WorldConfig.h"

#include "Utils/logger.h"

#include "UIManager.h"
#include "Common/atMacroString.h"
#include "PlayerObject.h"
#include "UICloneSelectListBox.h"
#include "UIInputBox.h"
#include "UIListBox.h"
#include "UIColorPicker.h"
#include "UIScriptWindow.h"
#include "UIMessageBox.h"
#include "UIOfferTeachBox.h"
#include "UIOpcodes.h"
#include "UIPlayerSelectBox.h"
#include "UIResourceSelectListBox.h"
#include "UITicketSelectListBox.h"
#include "UITransferBox.h"
#include "UISkillSelectBox.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageDispatch.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/rand.h"

#ifdef WIN32
#undef ERROR
#endif
//======================================================================================================================

bool		UIManager::mInsFlag		= false;
UIManager*	UIManager::mSingleton	= NULL;

//======================================================================================================================

UIManager::UIManager(Database* database,MessageDispatch* dispatch) :
    mDatabase(database),
    mMessageDispatch(dispatch)
{
    _registerCallbacks();
}

//======================================================================================================================

UIManager* UIManager::Init(Database* database,MessageDispatch* dispatch)
{
    if(mInsFlag == false)
    {
        mSingleton = new UIManager(database,dispatch);
        mInsFlag = true;
        return mSingleton;
    }
    else
        return mSingleton;
}

//======================================================================================================================

UIManager::~UIManager()
{
    mUIWindows.clear();

    _unregisterCallbacks();

    mInsFlag = false;
    delete(mSingleton);
}

//======================================================================================================================

void UIManager::_registerCallbacks()
{
    mMessageDispatch->RegisterMessageCallback(opSuiEventNotification,std::bind(&UIManager::_processEventNotification, this, std::placeholders::_1, std::placeholders::_2));
}

//======================================================================================================================

void UIManager::_unregisterCallbacks()
{
    mMessageDispatch->UnregisterMessageCallback(opSuiEventNotification);
}

//======================================================================================================================

UIWindow* UIManager::getUIWindow(uint32 id)
{
    UIWindowMap::iterator it = mUIWindows.find(id);

    if(it != mUIWindows.end())
        return((*it).second);

    return(NULL);
}

//======================================================================================================================

void UIManager::_processEventNotification(Message* message,DispatchClient* client)
{
    uint32		windowId	= message->getUint32();
    UIWindow*	window		= getUIWindow(windowId);

    if(window == NULL)
    {
    	LOG(ERR) << "Could not find window [" << windowId << "]";
        return;
    }

    // Only who has the window open answers it. What it does is done with his credits and
    // things, and the numbers of windows are easily guessed.
    if(!window->getOwner() || window->getOwner()->getAccountId() != client->getAccountId())
    {
        LOG(WARNING) << "Account " << client->getAccountId() << " answered window " << windowId << " of somebody else";
        return;
    }

    // the window stays open while its callback runs: a window the callback opens doesn't
    // close it (handleEvent removes it afterwards)
    uint32 handling = mHandlingWindowId;
    mHandlingWindowId = windowId;
    window->handleEvent(message);
    mHandlingWindowId = handling;
}

//======================================================================================================================

void UIManager::_openWindow(UIWindow* window,PlayerObject* playerObject)
{
    closeWindowsOfType(playerObject,window->getWindowType());

    uint32 id = window->getId();
    mUIWindows.insert(id,window);
    playerObject->addUIWindow(id);
    ++mWindowsCreated;

    window->sendCreate();
}

void UIManager::closeWindowsOfType(PlayerObject* playerObject,uint8 windowType)
{
    if(!playerObject || windowType == SUI_Window_MessageBox || windowType == SUI_Window_ListBox || windowType == SUI_Window_InputBox)
        return;

    std::vector<uint32> closing;
    UIWindowList* windows = playerObject->getUIWindowList();
    for(UIWindowList::iterator it = windows->begin(); it != windows->end(); ++it)
    {
        if(*it == mHandlingWindowId)
            continue;
        UIWindow* open = getUIWindow(*it);
        if(open && open->getWindowType() == windowType)
            closing.push_back(*it);
    }

    for(uint32 id : closing)
    {
        playerObject->removeUIWindow(id);
        destroyUIWindow(id,true);
    }
}

//======================================================================================================================
//
// create a message box
//

void UIManager::createNewMessageBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,PlayerObject* playerObject,ui_window_types windowType,uint8 mbType, void* container)
{
    uint32 mbId = _getFreeId();

    UIMessageBox* messageBox =  new UIMessageBox(callback,mbId,windowType,eventStr,caption,text,playerObject,mbType,container);

    _openWindow(messageBox,playerObject);
}

void UIManager::createColorPicker(UICallback* callback, uint64 thing, const std::string& variable, int last, PlayerObject* player, ui_window_types windowType)
{
    _openWindow(new UIColorPicker(callback, _getFreeId(), windowType, thing, variable, last, player), player);
}

uint32 UIManager::createScriptWindow(UICallback* callback, const std::string& page, const std::string& commands, PlayerObject* player)
{
    const uint32 id = _getFreeId();
    _openWindow(new UIScriptWindow(callback, id, SUI_Window_Script, page, commands, player), player);
    return id;
}

//======================================================================================================================
//
// create a listbox
//

uint32 UIManager::createNewListBox(UICallback* callback,const int8* eventStr,BString caption,BString prompt,const BStringVector dataItems,PlayerObject* playerObject,ui_window_types windowType,uint8 lbType, uint64 object, float distance, void* container, const std::string& ok, const std::string& cancel)
{
    if((!distance)&&object)
    {
        distance = gWorldConfig->getConfiguration<float>("Player_UI_Closure",(float)30.0);
    }

    uint32 lbId = _getFreeId();

    UIListBox* listBox =  new UIListBox(callback,lbId,windowType,eventStr,caption,prompt,dataItems,playerObject,lbType,distance, object, container, ok, cancel);

    _openWindow(listBox,playerObject);
    return lbId;
}

//======================================================================================================================
//
// create an input box
//

void UIManager::createNewInputBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,const BStringVector dropdownElements,PlayerObject* playerObject,uint8 ibType,ui_window_types windowType,uint16 maxInputLength)
{
    uint32 ibId = _getFreeId();

    UIInputBox* inputBox =  new UIInputBox(callback,ibId,windowType,eventStr,caption,text,dropdownElements,playerObject,ibType,maxInputLength);

    _openWindow(inputBox,playerObject);
}

//======================================================================================================================
//
// create a skill select box(teaching)
//

void UIManager::createNewSkillSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,PlayerObject* playerObject,uint8 lbType,uint64 pupilId)
{
    uint32 lbId = _getFreeId();

    UISkillSelectBox* listBox =  new UISkillSelectBox(callback,lbId,eventStr,caption,prompt,dataItems,playerObject,lbType,pupilId);

    _openWindow(listBox,playerObject);
}
//======================================================================================================================
//
// create a ticket select list box(travel - by command)
//

void UIManager::createNewTicketSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,PlayerObject* playerObject,BString port,Shuttle* shuttle,uint8 lbType)
{
    uint32 lbId = _getFreeId();

    UITicketSelectListBox* ticketSelectBox =  new UITicketSelectListBox(callback,lbId,eventStr,caption,prompt,dataItems,playerObject,port,shuttle,lbType);

    _openWindow(ticketSelectBox,playerObject);
}

//======================================================================================================================
//
// create a transfer box(trade)
//

void UIManager::createNewTransferBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,const int8* leftTitle,const int8* rightTitle,uint32 leftValue, uint32 rightValue,PlayerObject* playerObject, uint8 windowType)
{
    uint32 ibId = _getFreeId();

    UITransferBox* transferBox =  new UITransferBox(callback,ibId,eventStr,caption,text,leftTitle,rightTitle,leftValue,rightValue,playerObject,windowType);

    _openWindow(transferBox,playerObject);
}

//======================================================================================================================
//
// create a skill teach request message box(teaching)
//

void UIManager::createNewSkillTeachMessageBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,PlayerObject* playerObject,uint8 mbType,uint64 teacherId,Skill* skill)
{
    uint32 mbId = _getFreeId();

    UIOfferTeachBox* messageBox =  new UIOfferTeachBox(callback,mbId,eventStr,caption,text,playerObject,mbType,teacherId,skill);

    _openWindow(messageBox,playerObject);
}

//======================================================================================================================
//
// create a player select list box(group loot master)
//

void UIManager::createNewPlayerSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems, std::list<PlayerObject*> playerList,  PlayerObject* playerObject,uint8 lbType)
{
    uint32 lbId = _getFreeId();

    UIPlayerSelectBox* listBox =  new UIPlayerSelectBox(callback,lbId,eventStr,caption,prompt,dataItems,playerList,playerObject,lbType);

    _openWindow(listBox,playerObject);
}

//======================================================================================================================
//
// create a resource picker list box, used for all types(category,resourceType,resource)
//

void UIManager::createNewResourceSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,ResourceIdList resourceIdList,PlayerObject* playerObject,uint8 windowType,uint8 lbType)
{
    uint32 lbId = _getFreeId();

    UIResourceSelectListBox* listBox =  new UIResourceSelectListBox(callback,lbId,eventStr,caption,prompt,dataItems,resourceIdList,playerObject,windowType,lbType);

    _openWindow(listBox,playerObject);
}

//======================================================================================================================
//
// create a clone location select list box
//

void UIManager::createNewCloneSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,std::vector<BuildingObject*> buildingList,PlayerObject* playerObject,uint8 lbType)
{
    uint32 lbId = _getFreeId();

    UICloneSelectListBox* listBox =  new UICloneSelectListBox(callback,lbId,eventStr,caption,prompt,dataItems,buildingList,playerObject,lbType);

    _openWindow(listBox,playerObject);
}

//======================================================================================================================
//
// get a random window id
//

uint32 UIManager::_getFreeId()
{
    uint32 id;

    do
    {
#if defined(_MSC_VER)
        id = gRandom->getRand()%4294967294 + 1;
#else
        id = gRandom->getRand()%4294967294LLU + 1;
#endif
    }
    while(getUIWindow(id) != NULL);

    return(id);
}

//======================================================================================================================

void UIManager::destroyUIWindow(uint32 id,bool sendForceClose)
{
    UIWindowMap::iterator it = mUIWindows.find(id);

    if(it != mUIWindows.end())
    {
        if(sendForceClose)
        {
            sendForceCloseWindow((*it).second);
        }

        mUIWindows.erase(it);
    }
    else
    	LOG(ERR) << "Could not find window [" << id << "]";
}

//======================================================================================================================

void UIManager::forgetCallback(const UICallback* callback)
{
    for(UIWindowMap::iterator it = mUIWindows.begin(); it != mUIWindows.end(); ++it)
    {
        if((*it).second->getCallback() == callback)
            (*it).second->setCallback(NULL);
    }
}

//======================================================================================================================

void UIManager::sendForceCloseWindow(UIWindow* window)
{
    PlayerObject*	player = window->getOwner();
    if(!player ||( player->getConnectionState() != PlayerConnState_Connected))
        return;

    Message*		newMessage;


    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opSuiForceClosePage);
    gMessageFactory->addUint32(window->getId());

    newMessage = gMessageFactory->EndMessage();


    (player->getClient())->SendChannelA(newMessage,player->getAccountId(),CR_Client,2);
}

//======================================================================================================================
