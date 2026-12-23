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

#ifndef ANH_ZONESERVER_NPC_TEMPLATES_H
#define ANH_ZONESERVER_NPC_TEMPLATES_H

#include "Utils/bstring.h"
#include "Utils/typedefs.h"

#include <string>
#include <unordered_map>
#include <vector>

class Database;
class Object;

//=============================================================================
//
// What creatures and lairs are made from: non_persistent_npcs, lairs and their
// attributes. Read once at the zone's start, as only migrations change them;
// changes need a restart of the zone.
//

class NpcTemplates
{
public:

    struct AttributeKey
    {
        BString	name;
        bool	internal;
    };

    struct Attribute
    {
        const AttributeKey*	key;		// in mKeys, whose entries stay where they are
        std::string			value;
    };
    typedef std::vector<Attribute> Attributes;

    struct Npc
    {
        uint64		speciesId;
        uint64		lootGroupId;
        uint8		posture;
        uint64		state;
        uint16		level;
        BString		model;
        BString		species;
        BString		speciesGroup;
        BString		faction;
        uint8		moodId;
        float		scale;
        uint32		family;
        float		scaleMin;
        float		scaleMax;
        float		bodyRadius;
        float		bodyLength;
        uint8		machine;
        Attributes	attributes;
    };

    struct Lair
    {
        uint64				spawnRegion;
        float				x, y, z;
        float				directionY, directionW;
        BString				model;
        BString				name;
        BString				nameFile;
        BString				faction;
        std::vector<uint64>	creatures;		// their templates
        Attributes			attributes;
    };

    // Lairs: those of the zone only. Waits for the database.
    NpcTemplates(Database* database, uint32 zoneId);

    // NULL: there is none.
    const Npc*	npc(uint64 id) const;
    const Lair*	lair(uint64 id) const;

    // Gives the object the attributes, and marks it loaded.
    static void	addAttributes(Object* object, const Attributes& attributes);

private:

    NpcTemplates(const NpcTemplates&) = delete;
    NpcTemplates& operator=(const NpcTemplates&) = delete;

    std::unordered_map<uint32, AttributeKey>	mKeys;
    std::unordered_map<uint64, Npc>				mNpcs;
    std::unordered_map<uint64, Lair>			mLairs;
};

//=============================================================================

#endif
