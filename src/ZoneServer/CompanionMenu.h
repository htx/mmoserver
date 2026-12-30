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

#ifndef ANH_ZONESERVER_COMPANIONMENU_H
#define ANH_ZONESERVER_COMPANIONMENU_H

#include "RadialMenu.h"

#include <string>
#include <utility>
#include <vector>

class PlayerObject;

// A menu as the client numbers it: entries from 1, an entry under another names that one's number.
class CompanionMenu
{
public:
	CompanionMenu() : mMenu(new RadialMenu()) {}
	uint8 add(RadialIdentifier id, const std::string& text = "", uint8 under = 0)
	{
		mMenu->addItem(++mCount, under, id, text.empty() ? radAction_Default : radAction_ObjCallback, text.c_str());
		return mCount;
	}
	RadialMenuPtr take() const { return mMenu; }
private:
	RadialMenuPtr	mMenu;
	uint8			mCount = 0;
};

// The lines of the client's examine window: its names of them (obj_attr_n) and what they say.
typedef std::vector<std::pair<std::string, std::string> >	ExamineRows;
void	sendExamineRows(PlayerObject* player, uint64 id, const ExamineRows& rows);

#endif
