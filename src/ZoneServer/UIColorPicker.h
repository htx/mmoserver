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

#ifndef ANH_ZONESERVER_UICOLORPICKER_H
#define ANH_ZONESERVER_UICOLORPICKER_H

#include "UIScriptWindow.h"

// The client's own window for a colour of a thing, out of that thing's palette (Script.ColorPicker). The callback gets the number of the colour as
// text, as from an input box.
class UIColorPicker : public UIScriptWindow
{
public:
    // variable: "private/index_color_1"; last: the last colour that can be picked
    UIColorPicker(UICallback* callback, uint32 id, uint8 windowType, uint64 thing, const std::string& variable, int last, PlayerObject* player);

    void	handleEvent(Message* message) override;
};

#endif
