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

#ifndef ANH_ZONESERVER_SCRIPTED_ITEM_H
#define ANH_ZONESERVER_SCRIPTED_ITEM_H

#include "Item.h"

#include <map>
#include <memory>
#include <string>

class NPCObject;

// An item whose use is a C# script's (Script.OnUse, docs/SCRIPTING.md).
class ScriptedItem : public Item
{
public:
    // Whether a script handles the use of this type.
    static bool		is(uint32 itemType);

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);

    // An entry of a script's own in the menu of all items of a type, whatever they are
    // besides (a ring that is worn); used with it, the item is used. "@file:key".
    static void				setMenuText(uint32 itemType, const std::string& text);
    // Several lines: several entries, those with '>' under the one before that has none.
    // Which of them it is that is being used, from 0.
    static int32			chosenEntry();
    static RadialMenuPtr	menuFor(Item* item);
    static bool				menuChosen(PlayerObject* player, Item* item, uint8 messageType);
};

// An entry that a script puts at the end of a menu ("@file:key", empty: none), as radId_serverMenu10; the event object_used tells who has chosen it.
// Of one thing or creature for everybody, or for one player with every ticket droid.
void setObjectEntry(uint64 objectId, const std::string& text);
void setTicketDroidEntry(uint64 playerId, const std::string& text);
void addScriptEntry(PlayerObject* player, Object* object);

// Who speaks for something that is no NPC (an intercom, a space station): the talk is a script's.
std::unique_ptr<NPCObject> makeVoice(const Object* of, uint32 conversation);

// A thing in the world that a script has put there: its use is the script's
// (Script.OnUse), also what goes into it and comes out of it.
class ScriptedThing : public TangibleObject
{
public:
    ScriptedThing();
    virtual ~ScriptedThing();

    // What the menu calls its use ("@file:key"); empty: the client's own word.
    void			setMenuText(const std::string& text) { mMenuText = text; }
    // The same for one player; empty: what all see.
    void			setMenuTextFor(uint64 playerId, const std::string& text);
    // One can speak to it, as to an NPC with this conversation: it has a voice, which is
    // nowhere to be seen, with the thing's id for the client.
    void			setConversation(uint32 conversation);
    NPCObject*		voice() const { return mVoice.get(); }

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	prepareCustomRadialMenuInCell(CreatureObject* creatureObject, uint8 itemCount) { prepareCustomRadialMenu(creatureObject, itemCount); }

private:
    std::string					mMenuText;
    std::map<uint64, std::string>	mMenuTexts;		// by player
    std::unique_ptr<NPCObject>	mVoice;
};

#endif
