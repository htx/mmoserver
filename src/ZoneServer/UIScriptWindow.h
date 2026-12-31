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

#ifndef ANH_ZONESERVER_UISCRIPTWINDOW_H
#define ANH_ZONESERVER_UISCRIPTWINDOW_H

#include <string>
#include <vector>

#include "UIWindow.h"

// Any of the client's scripted windows ("Script.calibration.game1"), as a C# script wants it
// (Script.Show, docs/SCRIPTING.md): what its parts look like, and which of their events it hears of, with
// what the parts have then.
class UIScriptWindow : public UIWindow
{
public:
    // One command a line of `commands` (lines end with \x1e, fields with \x1f):
    // "set" part property value; "on" part event (part property)...
    UIScriptWindow(UICallback* callback, uint32 id, uint8 windowType, const std::string& page, const std::string& commands, PlayerObject* player);

    virtual void	handleEvent(Message* message);
    virtual void	sendCreate();

private:
    // the client's numbers for what happens to a part
    enum Event { Event_ClosedOk = 9, Event_ClosedCancel = 10 };

    struct Command
    {
        bool						set = false;
        std::string					part;
        std::string					what;		// property, or the event's number
        std::vector<std::string>	rest;
    };
    std::vector<Command>	mCommands;
    std::vector<int>		mEvents;			// of each "on", in their order
};

#endif
