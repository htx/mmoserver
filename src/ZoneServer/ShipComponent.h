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

#ifndef ANH_ZONESERVER_SHIP_COMPONENT_H
#define ANH_ZONESERVER_SHIP_COMPONENT_H

#include "Item.h"

//=============================================================================
//
// A part of a ship that somebody carries, a set of a chassis' blueprints, or something else of the item family "ship" (docs/SPACE.md,
// "Parts"). Its values are in the lines that shipwrights experiment with; whoever examines it gets the client's lines for ships' parts.
//
class ShipComponent : public Item
{
    friend class ItemFactory;

public:
    ShipComponent();
    virtual ~ShipComponent();

    void			sendAttributes(PlayerObject* playerObject);
};

// A shipwright's repair kit. Using it mends what the pilot looks at.
class RepairKit : public ShipComponent
{
public:
    static bool		isKit(uint32 itemType) { return itemType >= 2140 && itemType <= 2150; }	// item_types.id

    // What it is for: "engine", "armor", "chassis", "plasma_conduit", "ship" for every part.
    std::string		kind();

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);
};

#endif
