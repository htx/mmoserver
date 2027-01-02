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
#include "TicketCollector.h"
#include "ScriptEngine/ScriptEngine.h"

#include <algorithm>
#include <map>
#include <sstream>
#include <string>

bool ScriptedItem::is(uint32 itemType)
{
    int64_t used = 0;
    return gScriptEngine && gScriptEngine->dotNet().ask(ScriptQuestion::UsesItem, {itemType}, used);
}

void ScriptedItem::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    if(RadialMenuPtr own = menuFor(this))
    {
        mRadialMenu = own;
        return;
    }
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
const int kMostEntries = 10;		// radId_serverMenu1 to 10
int32 gChosen = 0;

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
    // A line for each entry; those that begin with '>' are under the one before that doesn't.
    std::istringstream lines(text->second);
    uint8 above = 0, number = 0;
    for(std::string line; number < kMostEntries && std::getline(lines, line); ++number)
    {
        const bool under = !line.empty() && line[0] == '>';
        ++last;
        menu->addItem(last, under ? above : 0, static_cast<RadialIdentifier>(radId_serverMenu1 + number), radAction_ObjCallback, line.substr(under ? 1 : 0).c_str());
        above = under ? above : last;
    }
    return menu;
}

int32 ScriptedItem::chosenEntry()
{
    return gChosen;
}

bool ScriptedItem::menuChosen(PlayerObject* player, Item* item, uint8 messageType)
{
    int64_t done = 0;
    if(messageType < radId_serverMenu1 || messageType >= radId_serverMenu1 + kMostEntries)
    {
        return false;
    }
    gChosen = messageType - radId_serverMenu1;
    return menuTexts().count(item->getItemType())
        && gScriptEngine->dotNet().ask(ScriptQuestion::UseItem, {item->getId(), player->getId(), item->getItemType()}, done);
}

//=============================================================================

namespace {
std::map<uint64, std::string> gObjectEntries, gTicketEntries;

void keep(std::map<uint64, std::string>& entries, uint64 id, const std::string& text)
{
    if(text.empty())
    {
        entries.erase(id);
    }
    else
    {
        entries[id] = text;
    }
}
}

void setObjectEntry(uint64 objectId, const std::string& text)
{
    keep(gObjectEntries, objectId, text);
}

void setTicketDroidEntry(uint64 playerId, const std::string& text)
{
    keep(gTicketEntries, playerId, text);
}

void addScriptEntry(PlayerObject* player, Object* object)
{
    std::string text;
    const auto own = gObjectEntries.find(object->getId());
    if(own != gObjectEntries.end())
    {
        text = own->second;
    }
    else if(dynamic_cast<TicketCollector*>(object))
    {
        const auto his = gTicketEntries.find(player->getId());
        text = his != gTicketEntries.end() ? his->second : "";
    }
    if(text.empty())
    {
        return;
    }
    // Another menu for him: the thing's own may be the same for all.
    RadialMenuPtr menu(new RadialMenu());
    uint8 last = 0;
    if(RadialMenuPtr own = object->getRadialMenu())
    {
        for(const RadialMenuItem* entry : *own->getItemList())
        {
            menu->addItem(entry->mIndex, entry->mParentItem, entry->mIdentifier, entry->mAction, entry->mExtendedDescription.getAnsi());
            last = std::max(last, entry->mIndex);
        }
    }
    else if(MenuItemList* before = object->getMenuList())
    {
        for(const MenuItem* entry : *before)
        {
            menu->addItem(entry->sItem, entry->sSubMenu, static_cast<RadialIdentifier>(entry->sIdentifier), entry->sOption);
            last = std::max(last, entry->sItem);
        }
    }
    menu->addItem(last + 1, 0, radId_serverMenu10, radAction_ObjCallback, text.c_str());
    object->setRadialMenu(menu);
}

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
    // as a terminal's: without it the Publish 14 client shows its own menu and doesn't ask for this one
    setTypeOptions(0x100);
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

void ScriptedThing::setMenuTextFor(uint64 playerId, const std::string& text)
{
    keep(mMenuTexts, playerId, text);
}

void ScriptedThing::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    const auto his = creatureObject ? mMenuTexts.find(creatureObject->getId()) : mMenuTexts.end();
    const std::string& text = his != mMenuTexts.end() ? his->second : mMenuText;
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    if(mVoice)
    {
        mRadialMenu->addItem(1, 0, radId_converseStart, radAction_Default, "");
    }
    else if(getCapacity() || text == "@ui_radial:item_open")
    {
        // The client has an "Open" of its own for whatever has the shape of a container: that one, not a second.
        mRadialMenu->addItem(1, 0, radId_itemOpen, radAction_Default, "");
    }
    else
    {
        mRadialMenu->addItem(1, 0, text.empty() ? radId_itemUse : radId_serverMenu1, radAction_ObjCallback, text.c_str());
    }
    mRadialMenu->addItem(2, 0, radId_examine, radAction_Default, "");
}
