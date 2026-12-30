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

#include "MessageLib.h"

#include <set>
#include <string>

#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"

#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/ZoneOpcodes.h"

// What clients are shown of guilds (docs/GUILDS.md; swganh wiki, "Guilds", GILD03, GILD06, CREO06, GuildResponseMessage).

namespace {
// One object for all guilds, with a number of its own among those the wiki's "ID System" sets aside for guilds.
const uint64 kGuildObject       = 0x0000000C00000001ull;
const uint32 kGuildObjectModel  = 0x7D40E2E6;   // object/guild/shared_guild_object.iff

// The number of a guild in the creature's shared part 6.
const uint16 kCreatureGuildField = 8;
}

//======================================================================================================================
//
// Every guild's "id:abbreviation": the client looks a creature's guild up in it for the name over its head. changes: how often the list has changed so far.

void MessageLib::sendGuildObject(const std::set<std::string>& tags, uint32 changes, const PlayerObject* const target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opSceneCreateObjectByCrc);
    mMessageFactory->addUint64(kGuildObject);
    mMessageFactory->addFloat(0);
    mMessageFactory->addFloat(0);
    mMessageFactory->addFloat(0);
    mMessageFactory->addFloat(1);
    mMessageFactory->addFloat(0);
    mMessageFactory->addFloat(0);
    mMessageFactory->addFloat(0);
    mMessageFactory->addUint32(kGuildObjectModel);
    mMessageFactory->addUint8(0);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);

    mMessageFactory->StartMessage();
    mMessageFactory->addUint16(5);
    mMessageFactory->addFloat(1.0f);
    mMessageFactory->addString(std::string("string_id_table"));
    mMessageFactory->addUint32(0);
    mMessageFactory->addString(std::string());
    mMessageFactory->addUint32(0);          // no name of its own
    mMessageFactory->addUint32(0);          // volume
    mMessageFactory->addUint32(static_cast<uint32>(tags.size()));
    mMessageFactory->addUint32(changes);
    for (const std::string& tag : tags)
    {
        mMessageFactory->addString(tag);
    }
    Message* shared = mMessageFactory->EndMessage();

    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opBaselinesMessage);
    mMessageFactory->addUint64(kGuildObject);
    mMessageFactory->addUint32(opGILD);
    mMessageFactory->addUint8(3);
    mMessageFactory->addUint32(shared->getSize());
    mMessageFactory->addData(shared->getData(), shared->getSize());
    shared->setPendingDelete(true);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);

    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opBaselinesMessage);
    mMessageFactory->addUint64(kGuildObject);
    mMessageFactory->addUint32(opGILD);
    mMessageFactory->addUint8(6);
    mMessageFactory->addUint32(6);
    mMessageFactory->addUint16(1);
    mMessageFactory->addUint32(0x3B);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);

    sendEndBaselines(kGuildObject, target);
}

// What has gone from the list and what is new in it; changes counts them too.
void MessageLib::sendGuildTagsUpdate(const std::set<std::string>& gone, const std::set<std::string>& added, uint32 changes, const PlayerObject* const target) const
{
    if (!_checkPlayer(target) || gone.size() + added.size() == 0)
    {
        return;
    }
    uint32 size = 2 + 2 + 4 + 4;
    for (const std::string& tag : gone)
    {
        size += 1 + 2 + static_cast<uint32>(tag.size());
    }
    for (const std::string& tag : added)
    {
        size += 1 + 2 + static_cast<uint32>(tag.size());
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opDeltasMessage);
    mMessageFactory->addUint64(kGuildObject);
    mMessageFactory->addUint32(opGILD);
    mMessageFactory->addUint8(3);
    mMessageFactory->addUint32(size);
    mMessageFactory->addUint16(1);
    mMessageFactory->addUint16(4);
    mMessageFactory->addUint32(static_cast<uint32>(gone.size() + added.size()));
    mMessageFactory->addUint32(changes);
    for (const std::string& tag : gone)
    {
        mMessageFactory->addUint8(0);
        mMessageFactory->addString(tag);
    }
    for (const std::string& tag : added)
    {
        mMessageFactory->addUint8(1);
        mMessageFactory->addString(tag);
    }
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

//======================================================================================================================
//
// Creature Deltas Type 6
// update: guild
//

void MessageLib::sendGuildIdUpdate(CreatureObject* creature, uint32 guild) const
{
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opDeltasMessage);
    mMessageFactory->addUint64(creature->getId());
    mMessageFactory->addUint32(opCREO);
    mMessageFactory->addUint8(6);
    mMessageFactory->addUint32(8);
    mMessageFactory->addUint16(1);
    mMessageFactory->addUint16(kCreatureGuildField);
    mMessageFactory->addUint32(guild);

    _sendToInRange(mMessageFactory->EndMessage(), creature, 5);
}

//======================================================================================================================
//
// For the character sheet and the examine window: the guild's name, empty for none, and his title in it.

void MessageLib::sendGuildResponse(uint64 character, const std::string& guild, const std::string& title, const PlayerObject* const target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opGuildResponseMessage);
    mMessageFactory->addUint64(character);
    mMessageFactory->addString(guild);
    mMessageFactory->addString(title);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 3);
}
