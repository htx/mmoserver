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

#ifndef ANH_ZONESERVER_SCRIPT_FUNCTIONS_H
#define ANH_ZONESERVER_SCRIPT_FUNCTIONS_H

#include "ObjectFactoryCallback.h"
#include "UICallback.h"
#include "ScriptEngine/DotNetScripts.h"
#include "Utils/typedefs.h"

#include <map>
#include <string>
#include <glm/glm.hpp>

class PlayerObject;

//=============================================================================
//
// What the C# scripts can do in the zone (docs/SCRIPTING.md, "What a script
// can do"): functions by name, which src/Scripting (World, Player, Npc...)
// calls. Things go by id; one that is gone is nothing: asking gives 0, telling
// does nothing. All on the main loop's thread.

class ScriptFunctions : public ObjectFactoryCallback, public UICallback
{
public:
    static ScriptFunctions& Instance();

    // For DotNetZoneApi.
    static int32_t	find(const char* name);
    static int32_t	call(int32_t function, const DotNetValue* values, int32_t count, DotNetValue* answer);

    // An NPC from a template, for a script; the event npc_ready tells when it
    // is in the world. A private one is seen by its owner only.
    struct Spawn
    {
        uint64		cell;
        glm::vec3	position;
        float		facing;
        bool		seated;
        uint64		owner;
        bool		calm;		// AttackableCreature::setCalm
        std::string	name;		// its own instead of its kind's; empty: none
    };
    uint64	createNpc(uint64 templateId, const Spawn& spawn);
    // A new item into what an NPC carries, for its corpse.
    uint64	carry(uint64 npcId, uint32 itemType, uint64 ownerId);

    // The player is gone, or lost the connection: so are their own NPCs.
    void	removeOwnedBy(PlayerObject* player);

    virtual void	handleObjectReady(Object* object);
    // what the item factory calls
    virtual void	handleObjectReady(Object* object, DispatchClient* client) { handleObjectReady(object); }

    // a list a script has shown (player_list) is answered
    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window);

private:
    ScriptFunctions() {}

    struct Carried
    {
        uint64	npc;
        uint64	owner;
    };
    std::map<uint64, Spawn>		mSpawns;		// asked for, not ready yet
    std::map<uint64, Carried>	mCarried;
    std::map<uint64, uint64>	mPrivate;		// NPC: its owner
};

#endif
