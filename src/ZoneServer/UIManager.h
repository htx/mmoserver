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

#ifndef ANH_ZONESERVER_UIMANAGER_H
#define ANH_ZONESERVER_UIMANAGER_H

#include "UIEnums.h"
#include "UIWindow.h"
#include <boost/ptr_container/ptr_map.hpp>
#include <list>


//======================================================================================================================

#define 	gUIManager	UIManager::getSingletonPtr()

typedef boost::ptr_map<uint32,UIWindow>	UIWindowMap;
typedef	std::vector<uint64>				ResourceIdList;

//======================================================================================================================

struct LBContainer
{
    BString port;
};

//======================================================================================================================

class Message;
class Shuttle;
class Database;
class MessageDispatch;
class DispatchClient;
class Skill;
class UICallback;
class UISkillSelectBox;
class UIOfferTeachBox;
class UIResourceSelectListBox;
class BuildingObject;
class UICloneSelectListBox;
class PlayerStructure;
class FactoryObject;

//======================================================================================================================

class UIManager
{
public:

    ~UIManager();
    static UIManager*	Init(Database* database,MessageDispatch* dispatch);
    static UIManager*	getSingletonPtr() {
        return mSingleton;
    }

    UIWindow*			getUIWindow(uint32 id);
    void				destroyUIWindow(uint32 id,bool sendForceClose = false);

    void				sendForceCloseWindow(UIWindow* window);

    // His windows of a type, except the general ones (message, list, input box)
    void				closeWindowsOfType(PlayerObject* playerObject,uint8 windowType);

    // It is about to be destroyed: whatever window it had opened, for anybody, does nothing now.
    void				forgetCallback(const UICallback* callback);

    // generic
    void				createNewMessageBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,PlayerObject* playerObject,ui_window_types windowType = SUI_Window_MessageBox,uint8 mbType = SUI_MB_OK, void* container = NULL);
    // returns the window's id
    uint32				createNewListBox(UICallback* callback,const int8* eventStr,BString caption,BString prompt,const BStringVector dataItems,PlayerObject* playerObject,ui_window_types windowType = SUI_Window_ListBox,uint8 lbType = SUI_LB_OK,uint64 object = 0, float distance = 0, void* container = NULL, const std::string& ok = "@ok", const std::string& cancel = "@cancel");
    // Any of the client's scripted windows (UIScriptWindow); its number.
    // UIColorPicker
    void				createColorPicker(UICallback* callback, uint64 thing, const std::string& variable, int last, PlayerObject* player, ui_window_types windowType);
    uint32				createScriptWindow(UICallback* callback, const std::string& page, const std::string& commands, PlayerObject* player);
    void				createNewInputBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,const BStringVector dropdownElements,PlayerObject* playerObject,uint8 ibType,ui_window_types windowType = SUI_Window_InputBox,uint16 maxInputLength = 127);
    void				createNewTransferBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,const int8* leftTitle,const int8* rightTitle,uint32 leftValue, uint32 rightValue,PlayerObject* playerObject, uint8 windowType = SUI_Window_Transfer_Box);

    // custom list boxes
    void				createNewSkillSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,PlayerObject* playerObject,uint8 lbType,uint64 pupilId);
    void				createNewPlayerSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems, std::list<PlayerObject*> playerList, PlayerObject* playerObject,uint8 lbType = SUI_LB_OK);
    void				createNewTicketSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,PlayerObject* playerObject,BString port,Shuttle* shuttle,uint8 lbType = SUI_LB_OK);
    void				createNewResourceSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,ResourceIdList resourceIdList,PlayerObject* playerObject,uint8 windowType,uint8 lbType = SUI_LB_OK);
    void				createNewCloneSelectListBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* prompt,const BStringVector dataItems,std::vector<BuildingObject*> buildingList,PlayerObject* playerObject,uint8 lbType = SUI_LB_OK);
    void				createNewDiagnoseListBox(UICallback* callback,PlayerObject* Medic,PlayerObject* Patient);



    // custom message boxes
    void				createNewSkillTeachMessageBox(UICallback* callback,const int8* eventStr,const int8* caption,const int8* text,PlayerObject* playerObject,uint8 mbType,uint64 teacherId,Skill* skill);

    // how many windows were opened so far (a callback can tell whether it opened one)
    uint32				getWindowsCreated() const { return mWindowsCreated; }

private:

    UIManager(Database* database,MessageDispatch* dispatch);

    void				_processEventNotification(Message* message,DispatchClient* client);
    void				_registerCallbacks();
    void				_unregisterCallbacks();
    uint32				_getFreeId();
    // registers and sends a new window; first force-closes the player's open windows of
    // its type (one window per purpose), except the generic message, list and input boxes, and the window whose event is
    // being handled
    void				_openWindow(UIWindow* window,PlayerObject* playerObject);

    static bool			mInsFlag;
    static UIManager*	mSingleton;

    Database*			mDatabase;
    MessageDispatch*    mMessageDispatch;

    UIWindowMap			mUIWindows;
    uint32				mHandlingWindowId = 0;
    uint32				mWindowsCreated = 0;
};

//======================================================================================================================

#endif



