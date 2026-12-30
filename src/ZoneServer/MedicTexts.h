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

#ifndef ANH_ZONESERVER_MEDICTEXTS_H
#define ANH_ZONESERVER_MEDICTEXTS_H

#include <string>

#include <glm/glm.hpp>

#include "CellObject.h"
#include "CreatureObject.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"
#include "WorldManager.h"
#include "Common/OutOfBand.h"
#include "MessageLib/MessageLib.h"

// What the files of the MedicManager have in common: texts for healers and patients, and where they are.
namespace medic {

inline void tell(PlayerObject* player, const char* table, const char* text, uint64 about = 0, int32 number = 0)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand(table, text, 0, about, 0, number), player);
}

// "%NO heals you for %DI ..."
inline void tellPatient(CreatureObject* patient, const char* text, PlayerObject* medic, int32 number)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(patient))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("healing_response", text, 0, 0, medic->getId(), number), player);
    }
}

// Some of the client's texts are only parts of a sentence, "You apply first aid to " and " applies
// first aid to you.": the server has to put the name to them.
inline void tellWithName(PlayerObject* player, const wchar_t* before, PlayerObject* named, const wchar_t* after)
{
    const std::string name = named->getFirstName().getAnsi();
    gMessageLib->SendSystemMessage(before + std::wstring(name.begin(), name.end()) + after, player);
}

inline const ObjectControllerCmdProperties* commandOf(uint32 opcode)
{
    const auto found = gObjControllerCmdPropertyMap.find(opcode);
    return found == gObjControllerCmdPropertyMap.end() ? nullptr : found->second;
}

// The building he is in, NULL outdoors.
inline Object* buildingOf(CreatureObject* player)
{
    const CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(player->getParentId()));
    return cell ? gWorldManager->getObjectById(cell->getParentId()) : nullptr;
}

inline void showHealing(PlayerObject* medic, CreatureObject* patient, const char* effect)
{
    gMessageLib->sendCreatureAnimation(medic, BString(medic == patient ? "heal_self" : "heal_other"));
    gMessageLib->sendPlayClientEffectObjectMessage(effect, "", patient);
}

inline double distanceOf(CreatureObject* one, CreatureObject* other)
{
    return glm::distance(one->getWorldPosition(), other->getWorldPosition());
}

} // namespace medic

#endif
