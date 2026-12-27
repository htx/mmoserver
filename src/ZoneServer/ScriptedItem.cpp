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

#include "ScriptedItem.h"

#include "ConversationManager.h"
#include "PlayerObject.h"
#include "ScriptedNpc.h"
#include "ScriptEngine/ScriptEngine.h"

#include <algorithm>
#include <map>
#include <string>

bool ScriptedItem::is(uint32 itemType)
{
    int64_t used = 0;
    return gScriptEngine && gScriptEngine->dotNet().ask(ScriptQuestion::UsesItem, {itemType}, used);
}

void ScriptedItem::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    mRadialMenu->addItem(1, 0, radId_itemUse, radAction_ObjCallback, "");
    mRadialMenu->addItem(2, 0, radId_examine, radAction_Default, "");
    mRadialMenu->addItem(3, 0, radId_itemDestroy, radAction_Default, "");
}

void ScriptedItem::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    int64_t done = 0;
    // The script may take it away: nothing of it after that.
    if(player && messageType == radId_itemUse
            && gScriptEngine->dotNet().ask(ScriptQuestion::UseItem, {getId(), player->getId(), getItemType()}, done))
    {
        return;
    }
    Item::handleObjectMenuSelect(messageType, srcObject);
}

//=============================================================================

namespace {
std::map<uint32, std::string>& menuTexts()
{
    static std::map<uint32, std::string> texts;
    return texts;
}
}

void ScriptedItem::setMenuText(uint32 itemType, const std::string& text)
{
    menuTexts()[itemType] = text;
}

RadialMenuPtr ScriptedItem::menuFor(Item* item)
{
    const auto text = menuTexts().find(item->getItemType());
    if(text == menuTexts().end() || !is(item->getItemType()))
    {
        return RadialMenuPtr();
    }
    // after the client's own entries (wear, destroy)
    RadialMenuPtr menu(new RadialMenu());
    uint8 last = 0;
    if(MenuItemList* own = item->getMenuList())
    {
        for(const MenuItem* entry : *own)
        {
            menu->addItem(entry->sItem, entry->sSubMenu, static_cast<RadialIdentifier>(entry->sIdentifier), entry->sOption);
            last = std::max(last, entry->sItem);
        }
    }
    menu->addItem(last + 1, 0, radId_serverMenu1, radAction_ObjCallback, text->second.c_str());
    return menu;
}

bool ScriptedItem::menuChosen(PlayerObject* player, Item* item, uint8 messageType)
{
    int64_t done = 0;
    return messageType == radId_serverMenu1 && menuTexts().count(item->getItemType())
        && gScriptEngine->dotNet().ask(ScriptQuestion::UseItem, {item->getId(), player->getId(), item->getItemType()}, done);
}

//=============================================================================

namespace {
class ThingsVoice : public ScriptedNpc
{
public:
    // it doesn't turn to anybody
    virtual void	prepareConversation(PlayerObject* player) {}
    virtual void	stopConversation(PlayerObject* player) {}
    virtual void	restorePosition(PlayerObject* player) {}
};
// the client's "conversable" among an object's options
const uint32 kConversable = 0x8;
}

ScriptedThing::ScriptedThing()
{
    mTanGroup = TanGroup_None;
    mTanType = TanType_None;
}

ScriptedThing::~ScriptedThing()
{
    if(mVoice)
    {
        gConversationManager->forget(mVoice.get());
    }
}

std::unique_ptr<NPCObject> makeVoice(const Object* of, uint32 conversation)
{
    std::unique_ptr<NPCObject> voice(new ThingsVoice());
    voice->setId(of->getId());
    voice->setParentId(of->getParentId());
    voice->mPosition = of->mPosition;
    voice->addInternalAttribute("base_conversation", std::to_string(conversation));
    return voice;
}

void ScriptedThing::setConversation(uint32 conversation)
{
    mVoice = makeVoice(this, conversation);
    setTypeOptions(getTypeOptions() | kConversable);
}

void ScriptedThing::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    if(mVoice)
    {
        mRadialMenu->addItem(1, 0, radId_converseStart, radAction_Default, "");
    }
    else if(getCapacity())
    {
        mRadialMenu->addItem(1, 0, radId_itemOpen, radAction_Default, "");
    }
    else
    {
        mRadialMenu->addItem(1, 0, mMenuText.empty() ? radId_itemUse : radId_serverMenu1, radAction_ObjCallback, mMenuText.c_str());
    }
    mRadialMenu->addItem(2, 0, radId_examine, radAction_Default, "");
}
