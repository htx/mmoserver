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

#include "UIScriptWindow.h"

#include "PlayerObject.h"
#include "UICallback.h"
#include "UIManager.h"
#include "UIOpcodes.h"

#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/logger.h"

#include <algorithm>
#include <cstdlib>

namespace {
const uint32 kMostValues = 64;		// more than any of these windows asks for

std::vector<std::string> split(const std::string& text, char by)
{
    std::vector<std::string> parts;
    size_t from = 0;
    for(size_t at = text.find(by); at != std::string::npos; at = text.find(by, from))
    {
        parts.push_back(text.substr(from, at - from));
        from = at + 1;
    }
    parts.push_back(text.substr(from));
    return parts;
}
}

UIScriptWindow::UIScriptWindow(UICallback* callback, uint32 id, uint8 windowType, const std::string& page, const std::string& commands, PlayerObject* player)
    : UIWindow(callback, id, windowType, page.c_str(), "handleScriptWindow")
{
    mOwner = player;
    for(const std::string& line : split(commands, '\x1e'))
    {
        const std::vector<std::string> fields = split(line, '\x1f');
        if(fields.size() < 3)
        {
            continue;
        }
        Command command;
        command.set = fields[0] == "set";
        command.part = fields[1];
        command.what = fields[2];
        command.rest.assign(fields.begin() + 3, fields.end());
        if(!command.set)
        {
            mEvents.push_back(atoi(command.what.c_str()));
        }
        mCommands.push_back(command);
    }
}

void UIScriptWindow::sendCreate()
{
    if(!mOwner || mOwner->getConnectionState() != PlayerConnState_Connected)
    {
        return;
    }
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opSuiCreatePageMessage);
    gMessageFactory->addUint32(mId);
    gMessageFactory->addString(mWindowTypeStr);
    gMessageFactory->addUint32(static_cast<uint32>(mCommands.size()));
    for(const Command& command : mCommands)
    {
        if(command.set)
        {
            BString value(command.rest.empty() ? "" : command.rest[0].c_str());
            value.convert(BSTRType_Unicode16);
            gMessageFactory->addUint8(3);
            gMessageFactory->addUint32(1);
            gMessageFactory->addString(value);
            gMessageFactory->addUint32(2);
            gMessageFactory->addString(BString(command.part.c_str()));
            gMessageFactory->addString(BString(command.what.c_str()));
            continue;
        }
        // Whom it is about, what happens (a character with its number), who is told, and what comes along.
        gMessageFactory->addUint8(5);
        gMessageFactory->addUint32(0);
        gMessageFactory->addUint32(static_cast<uint32>(3 + command.rest.size()));
        gMessageFactory->addString(BString(command.part.c_str()));
        gMessageFactory->addUint16(1);
        gMessageFactory->addUint8(static_cast<uint8>(atoi(command.what.c_str())));
        gMessageFactory->addString(mEventStr);
        for(const std::string& more : command.rest)
        {
            gMessageFactory->addString(BString(more.c_str()));
        }
    }
    gMessageFactory->addUint64(0);
    gMessageFactory->addFloat(0.0f);
    gMessageFactory->addUint64(0);
    mOwner->getClient()->SendChannelA(gMessageFactory->EndMessage(), mOwner->getAccountId(), CR_Client, 5);
}

void UIScriptWindow::handleEvent(Message* message)
{
    const uint32 which = message->getUint32();
    uint32 count = std::min(message->getUint32(), kMostValues);		// as many as the client says: it could say anything
    std::string values;
    if(count)
    {
        message->getUint32();	// again
        for(; count > 0; --count)
        {
            BString value;
            message->getStringUnicode16(value);
            value.convert(BSTRType_ANSI);
            values += std::string(value.getAnsi()) + (count > 1 ? "\x1f" : "");
        }
    }
    const int event = which < mEvents.size() ? mEvents[which] : Event_ClosedCancel;
    gScriptEngine->raiseEvent(ScriptEvent("window_answered", mOwner->getId())
        .set("window", static_cast<double>(mId)).set("event", static_cast<double>(which)).set("values", values)
        .set("closed", event == Event_ClosedOk || event == Event_ClosedCancel ? 1.0 : 0.0));

    // Whoever has pressed something in it still has it: the script shows a new one.
    mOwner->removeUIWindow(mId);
    gUIManager->destroyUIWindow(mId, event != Event_ClosedOk && event != Event_ClosedCancel);
}
