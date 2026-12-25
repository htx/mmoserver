/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/


#ifndef ANH_ZONESERVER_ATTACHMENT_MANAGER_H
#define ANH_ZONESERVER_ATTACHMENT_MANAGER_H

#include <map>
#include <string>

#include "Common/WornMods.h"
#include "Utils/typedefs.h"

class Database;
class EquipManager;
class Item;
class Object;
class PlayerObject;

#define gAttachmentManager AttachmentManager::Instance()

//=============================================================================
//
// Skill mods on things (docs/LOOT.md): what everything a player wears and holds adds up to, the sockets a craftsman gives
// a piece, and what an attachment does that is dragged onto one. The rules are in Common/WornMods.h. Without the
// migrations 198 and 199 nothing has mods, sockets or attachments.

class AttachmentManager
{
public:
    static AttachmentManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    // By the skill mods' numbers, each no more than the limit.
    std::map<uint32, int32>	wornMods(EquipManager* worn) const;
    int32					mostWorn() const { return mMostWorn; }

    // A piece that has just been assembled, by the skill it was made with. In memory and in the database.
    void					giveSockets(Item* piece, int32 skill);

    // An attachment was dragged onto a piece of clothes or armor: true if that is what they are, whatever came of it.
    bool					putOn(PlayerObject* player, Item* attachment, Object* onto);

private:
    explicit AttachmentManager(Database* database);

    static ::common::ModValues	_modsOf(Object* thing);
    static int32			_socketsOf(Item* piece);
    // the client's text, "file:key", or "" if he may
    std::string				_whyNot(PlayerObject* player, Item* attachment, Item* piece, int& mod) const;
    int64					_ask(PlayerObject* player, Item* attachment, Item* piece, const ::common::ModValue& mod);

    static AttachmentManager*	mSingleton;
    Database*				mDatabase;
    std::map<uint32, uint32>	mModLines;		// a line's crc: the skill mod's number
    std::map<uint32, uint32>	mFits;			// type of a piece: type of the attachments for it
    ::common::SocketRule	mSockets;
    ::common::LootDice		mDice;
    int32					mMostWorn;
    uint32					mMostOnPiece;
};

#endif
