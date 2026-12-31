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

#include "UIColorPicker.h"

#include "PlayerObject.h"
#include "UICallback.h"
#include "UIManager.h"

#include "NetworkManager/Message.h"

namespace {
// The first event of the page is OK, the second one Cancel.
std::string commands(uint64 thing, const std::string& variable, int last)
{
    const auto set = [] (const std::string& part, const std::string& what, const std::string& value) { return "set\x1f" + part + "\x1f" + what + "\x1f" + value; };
    const std::string picker = "ColorPicker", answer = "\x1f" + picker + "\x1fSelectedIndex";
    return "on\x1f\x1f" "9" + answer + "\x1e" "on\x1f\x1f" "10" + answer
        + "\x1e" + set(picker, "TargetNetworkId", std::to_string(thing)) + "\x1e" + set(picker, "TargetVariable", variable)
        + "\x1e" + set(picker, "TargetRangeMax", std::to_string(last)) + "\x1e" + set("bg.caption.lblTitle", "Text", "@base_player:swg");
}
}

UIColorPicker::UIColorPicker(UICallback* callback, uint32 id, uint8 windowType, uint64 thing, const std::string& variable, int last, PlayerObject* player)
    : UIScriptWindow(callback, id, windowType, "Script.ColorPicker", commands(thing, variable, last), player)
{
}

void UIColorPicker::handleEvent(Message* message)
{
    const uint32 action = message->getUint32();
    BString color;
    if(message->getUint32())
    {
        message->getUint32();	// how many, again
        message->getStringUnicode16(color);
    }
    if(mUICallback)
    {
        mUICallback->handleUIEvent(action, 0, color, this);
    }
    mOwner->removeUIWindow(mId);
    gUIManager->destroyUIWindow(mId);
}
