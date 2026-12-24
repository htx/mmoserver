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

#include "Common/ServerOnlyMessages.h"

#include <gtest/gtest.h>

#include <fstream>
#include <map>
#include <regex>
#include <set>
#include <string>

using common::IsServerOnlyMessage;
using common::kServerOnlyMessages;

namespace {

// What the servers' opcode headers name: number -> names. Two servers often
// name the same message, and not always alike.
std::map<uint32_t, std::set<std::string>> NamedMessages()
{
    const std::string file = __FILE__;
    const std::string source = file.substr(0, file.rfind("Common"));
    const std::regex line("^\\s*(op\\w+)\\s*=\\s*(0x[0-9a-fA-F]+)");
    std::map<uint32_t, std::set<std::string>> names;

    for (const char* header : {"NetworkManager/MessageOpcodes.h", "ConnectionServer/ConnectionServerOpcodes.h",
                               "ChatServer/ChatOpcodes.h", "ChatServer/CSROpcodes.h", "ZoneServer/ZoneOpcodes.h"})
    {
        std::ifstream in(source + header);
        std::string text;
        std::smatch match;
        while (std::getline(in, text))
        {
            if (std::regex_search(text, match, line))
            {
                names[static_cast<uint32_t>(std::stoul(match[2], nullptr, 16))].insert(match[1]);
            }
        }
    }
    return names;
}

// Named as a message between servers.
bool SoundsInternal(const std::string& name)
{
    static const std::regex internal(
        "op(Cluster|Ism|ISM|NotifyChat|FindFriend|BankTip|TutorialServer).*"
        "|op(DeductMoneyMessage|BidAuctionAcceptedMessage|SendSystemMailMessage|ProcessSendCreateItem"
        "|ProcessCreateAuction|ChatNotifySceneReady)");
    return std::regex_match(name, internal);
}

}  // namespace

// Nothing between servers is missing in the list, and nothing else is in it.
TEST(ServerOnlyMessagesTest, ListMatchesTheOpcodeHeaders)
{
    const auto names = NamedMessages();
    if (names.empty())
    {
        GTEST_SKIP() << "the source folder isn't there";
    }

    for (const auto& message : names)
    {
        for (const std::string& name : message.second)
        {
            EXPECT_EQ(SoundsInternal(name), IsServerOnlyMessage(message.first)) << name;
        }
    }
    for (uint32_t opcode : kServerOnlyMessages)
    {
        EXPECT_EQ(1u, names.count(opcode)) << std::hex << opcode;
    }
}

TEST(ServerOnlyMessagesTest, EachIsListedOnce)
{
    const std::set<uint32_t> unique(std::begin(kServerOnlyMessages), std::end(kServerOnlyMessages));
    EXPECT_EQ(unique.size(), sizeof(kServerOnlyMessages) / sizeof(kServerOnlyMessages[0]));
}

TEST(ServerOnlyMessagesTest, WhatTheClientSendsPasses)
{
    for (uint32_t opcode : {
             0xD5899226u,  // ClientIdMsg
             0xB5098D76u,  // SelectCharacter
             0x43FD1C22u,  // CmdSceneReady
             0x80CE5E46u,  // ObjControllerMessage
             0x7CA18726u,  // ObjectMenuSelectMessage
             0x84BB21F7u,  // ChatInstantMessageToCharacter
             0x20E4DBE3u,  // ChatSendToRoom
             0x25A29FA6u,  // ChatPersistentMessageToServer
             0x21B55A3Bu,  // IsVendorOwnerMessage
             0x1E9CE308u,  // CreateImmediateAuctionMessage
             0x91125453u,  // BidAuctionMessage
             0x12B0D449u,  // RetrieveAuctionItemMessage
             0x325932D8u,  // BeginTradeMessage
             0xA16CF9AFu,  // HeartBeat
         })
    {
        EXPECT_FALSE(IsServerOnlyMessage(opcode)) << std::hex << opcode;
    }
}
