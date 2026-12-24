/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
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

// The lengths inside a packet are the sender's: none of them may make the
// server read or keep more than the packet holds. And how a session begins and
// ends when packets come twice or late.

#include <memory>
#include <string>
#include <vector>

#include <gtest/gtest.h>

#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/NetworkConfig.h"
#include "NetworkManager/NetworkManager.h"
#include "NetworkManager/Packet.h"
#include "NetworkManager/PacketFactory.h"
#include "NetworkManager/Service.h"
#include "NetworkManager/Session.h"
#include "Utils/clock.h"

namespace {

typedef std::string Bytes;

Bytes B(std::initializer_list<int> bytes)
{
    return Bytes(bytes.begin(), bytes.end());
}

class SessionTest : public ::testing::Test
{
protected:
    SessionTest()
        : config_(496, 496, 496, 496, 100, 100, 128)
    {
        Anh_Utils::Clock::Init();
        network_.reset(new NetworkManager(config_));
        service_ = network_->GenerateService(const_cast<char*>("127.0.0.1"), 0, 1024 * 1024, false);
        packets_.reset(new PacketFactory(false, config_));
        messages_.reset(new MessageFactory(1024 * 1024, 0));
        session_.reset(new Session());
        session_->setService(service_);
        session_->setPacketFactory(packets_.get());
        session_->setMessageFactory(messages_.get());
    }

    ~SessionTest()
    {
        network_->DestroyService(service_);
        session_.reset();
    }

    // A packet as it is after decryption; behind it lies what an earlier one left there.
    void Receive(const Bytes& bytes, bool unreliable = false)
    {
        Packet* packet = packets_->CreatePacket();
        memset(packet->getData(), 0xEE, 496);
        packet->addData(const_cast<char*>(bytes.data()), static_cast<uint16>(bytes.size()));
        if (unreliable)
        {
            session_->HandleFastpathPacket(packet);
        }
        else
        {
            session_->HandleSessionPacket(packet);
        }
    }

    // One with the next sequence.
    void Sequenced(int type, const Bytes& rest)
    {
        Receive(B({0, type, sequence_ >> 8, sequence_ & 0xff}) + rest);
        ++sequence_;
    }

    // The messages that came up since the last time.
    std::vector<Bytes> Messages()
    {
        std::vector<Bytes> all;
        while (Message* message = session_->getIncomingQueueMessage())
        {
            all.push_back(Bytes(message->getData(), message->getSize()));
            message->setPendingDelete(true);
        }
        return all;
    }

    typedef std::vector<Bytes> List;

    NetworkConfig config_;
    std::unique_ptr<NetworkManager> network_;
    Service* service_;
    std::unique_ptr<PacketFactory> packets_;
    std::unique_ptr<MessageFactory> messages_;
    std::unique_ptr<Session> session_;
    int sequence_ = 0;
};

const int kMulti = 3, kData = 9, kRoutedData = 10, kFragment = 13, kRoutedFragment = 14;

TEST_F(SessionTest, OrdinaryPackets)
{
    Sequenced(kData, B({5, 0}) + "hello!");
    EXPECT_EQ(List({"hello!"}), Messages());
    Sequenced(kData, B({5, 0x19, 7, 5, 0}) + "first" + B({8, 5, 0}) + "second");
    EXPECT_EQ(List({"first", "second"}), Messages());
    Sequenced(kRoutedData, B({5, 1, 6, 1, 0, 0, 0}) + "routed");
    EXPECT_EQ(List({"routed"}), Messages());
    Sequenced(kRoutedData, B({5, 0x19, 10, 5, 1, 6, 1, 0, 0, 0}) + "one" + B({10, 5, 1, 6, 1, 0, 0, 0}) + "two");
    EXPECT_EQ(List({"one", "two"}), Messages());
    Receive(B({5, 0}) + "unreliable", true);
    EXPECT_EQ(List({"unreliable"}), Messages());
    Receive(B({0, kMulti, 6, 5, 0}) + "fast" + B({7, 6, 0}) + "faste");
    EXPECT_EQ(List({"fast", "faste"}), Messages());
}

TEST_F(SessionTest, OrdinaryFragments)
{
    const Bytes text(1000, 'x');
    for (int type : {kFragment, kRoutedFragment})
    {
        const Bytes header = type == kFragment ? B({5, 0}) : B({5, 1, 6, 1, 0, 0, 0});
        const int total = static_cast<int>(header.size() + text.size());
        Sequenced(type, B({0, 0, total >> 8, total & 0xff}) + header + text.substr(0, 400));
        Sequenced(type, text.substr(400, 400));
        EXPECT_EQ(List(), Messages());
        Sequenced(type, text.substr(800));
        EXPECT_EQ(List({text}), Messages());
    }
}

TEST_F(SessionTest, FirstFragmentShorterThanItsHeader)
{
    // routed, and cut off behind that: 15 bytes of header were taken off 10 to 14
    for (int type : {kFragment, kRoutedFragment})
    {
        for (int length = 0; length < 11; ++length)
        {
            Sequenced(type, B({0, 0, 0, 100, 5, 1, 6, 1, 0, 0, 0}).substr(0, length));
            Sequenced(type, Bytes(200, 'x'));
            EXPECT_EQ(List(), Messages()) << type << ", " << length;
        }
    }
    // and the connection goes on
    Sequenced(kData, B({5, 0}) + "hello!");
    EXPECT_EQ(List({"hello!"}), Messages());
}

TEST_F(SessionTest, FragmentsWithoutEnd)
{
    // sizes no message has, or that the first fragment has already
    for (const Bytes& size : {B({0xff, 0xff, 0xff, 0xff}), B({0, 1, 0, 0}), B({0, 0, 0, 0}), B({0, 0, 0, 12})})
    {
        Sequenced(kFragment, size + B({5, 0}) + "0123456789");
        EXPECT_EQ(List(), Messages());
    }
    // one without anything in it ends the message
    Sequenced(kFragment, B({0, 0, 1, 0, 5, 0}) + "0123456789");
    Sequenced(kFragment, "");
    EXPECT_EQ(List(), Messages());
    Sequenced(kFragment, B({0, 0, 0, 14, 5, 0}) + "0123456789");
    Sequenced(kFragment, "AB");
    EXPECT_EQ(List({"0123456789AB"}), Messages());
}

TEST_F(SessionTest, MessagesLongerThanTheirPacket)
{
    // in a group: nothing of the wrong one, but those before it
    Sequenced(kData, B({5, 0x19, 7, 5, 0}) + "first" + B({200, 5, 0}) + "second");
    EXPECT_EQ(List({"first"}), Messages());
    for (int size : {0, 1})
    {
        Sequenced(kData, B({5, 0x19, size, 5, 0}) + "first");
        EXPECT_EQ(List(), Messages());
    }
    Sequenced(kData, B({5, 0x19, 0xff, 0xff, 0xff, 5, 0}) + "first");
    EXPECT_EQ(List(), Messages());
    for (int size : {0, 6, 40})
    {
        Sequenced(kRoutedData, B({5, 0x19, size, 5, 1, 6, 1, 0, 0, 0}) + "first");
        EXPECT_EQ(List(), Messages());
    }
    Receive(B({0, kMulti, 6, 5, 0}) + "fast" + B({200, 6, 0}) + "faste");
    EXPECT_EQ(List({"fast"}), Messages());
    Receive(B({0, kMulti, 0, 0, 0, 0}));
    EXPECT_EQ(List(), Messages());
}

TEST_F(SessionTest, PacketsShorterThanTheirHeader)
{
    Receive("");
    Receive(B({0}));
    Receive(B({0, kData}));
    Receive(B({0, kData, 0}));
    Receive(B({5}), true);
    Receive(B({5, 1, 6, 1}), true);     // routed
    EXPECT_EQ(List(), Messages());
    Sequenced(kData, "");
    Sequenced(kData, B({5}));
    Sequenced(kData, B({5, 1, 6, 1, 0, 0}));
    Sequenced(kRoutedData, B({5, 1, 6, 1, 0, 0}));
    EXPECT_EQ(List(), Messages());
    Sequenced(kData, B({5, 0}) + "hello!");
    EXPECT_EQ(List({"hello!"}), Messages());
}

// Asked again, the other side gets the same answer, and the session goes on.
TEST_F(SessionTest, ARepeatedRequestDoesNotStartOver)
{
    const Bytes request = B({0, 1, 0, 0, 0, 2, 1, 2, 3, 4, 0, 0, 1, 240});
    Receive(request);
    EXPECT_EQ(SSTAT_Connecting, session_->getStatus());
    session_->setStatus(SSTAT_Connected);
    const uint32 key = session_->getEncryptKey();
    Sequenced(kData, B({5, 0}) + "one");
    Receive(request);
    EXPECT_EQ(SSTAT_Connected, session_->getStatus());
    EXPECT_EQ(key, session_->getEncryptKey());
    Sequenced(kData, B({5, 0}) + "two");
    EXPECT_EQ(List({"one", "two"}), Messages());
}

TEST_F(SessionTest, AnAnswerNobodyAskedForIsIgnored)
{
    const Bytes answer = B({0, 2, 1, 2, 3, 4, 9, 9, 9, 9, 2, 1, 4, 0, 0, 1, 240});
    Receive(answer);
    EXPECT_EQ(SSTAT_Initialize, session_->getStatus());
    // while we ask: only with the number we have sent
    session_->setOutgoing(false);
    session_->setCommand(SCOM_Connect);
    boost::this_thread::sleep(boost::posix_time::milliseconds(510));	// an idle one looks twice a second
    session_->ProcessWriteThread();
    EXPECT_EQ(SSTAT_Connecting, session_->getStatus());
    Receive(answer);
    EXPECT_EQ(SSTAT_Connecting, session_->getStatus());
    Packet* request = nullptr;
    ASSERT_TRUE(session_->getOutgoingUnreliablePacket(request));
    ASSERT_EQ(14, request->getSize());
    Receive(B({0, 2}) + Bytes(request->getData() + 6, 4) + B({9, 9, 9, 9, 2, 1, 4, 0, 0, 1, 240}));
    EXPECT_EQ(SSTAT_Connected, session_->getStatus());
    EXPECT_EQ(0x09090909u, session_->getEncryptKey());
}

// One that is on its way out stays there, whatever still arrives.
TEST_F(SessionTest, ALateGoodbyeDoesNotStartOver)
{
    session_->setStatus(SSTAT_Destroy);
    Receive(B({0, 5, 0, 0, 0, 0, 0, 6}));
    EXPECT_EQ(SSTAT_Destroy, session_->getStatus());
}

}  // namespace
