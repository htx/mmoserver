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

#ifndef ANH_ZONESERVER_ANALYSIS_TOOL_H
#define ANH_ZONESERVER_ANALYSIS_TOOL_H

#include <map>
#include <string>
#include <vector>

#include "Item.h"
#include "UICallback.h"

//=============================================================================
//
// The shipwrights' component analysis tool (docs/SPACE.md, "Reverse engineering"): parts that were found go into it, and one better part comes out.
//
class AnalysisTool : public Item
{
public:
    static const uint32	kType = 2151;	// item_types.id

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);

    // Whether it goes in; if not, he is told why.
    bool			takes(PlayerObject* player, Object* thing);
};

// What happens between the choice in the menu and the new part. The tool may be gone meanwhile, so the windows belong to this.
class PartAnalysis : public UICallback
{
public:
    static PartAnalysis&	Instance();

    void			begin(PlayerObject* player, AnalysisTool* tool);
    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

private:
    // The parts in it, if they can be analysed; empty: he has been told why not.
    std::vector<Item*>	_parts(PlayerObject* player, AnalysisTool* tool) const;
    void			_make(PlayerObject* player, AnalysisTool* tool, const std::string& name);

    std::map<uint64, uint64>	mTools;		// by player: he is asked for a name
};

#endif
