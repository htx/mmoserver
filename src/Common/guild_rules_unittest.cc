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

#include "Common/GuildRules.h"

#include <gtest/gtest.h>

using common::Guild;
using common::GuildElectionWinner;
using common::GuildTextFault;
using common::GuildWarSign;

namespace {
Guild Make(uint32_t id, uint64_t leader, int members)
{
    Guild guild;
    guild.id = id;
    guild.leader = leader;
    guild.abbreviation = "ABC";
    for (int i = 0; i < members; ++i)
    {
        guild.members[leader + i].id = leader + i;
        guild.members[leader + i].joined = 1000 + i;
    }
    return guild;
}

std::string Fault(const std::string& text, size_t least = 1, size_t longest = common::kLongestGuildName)
{
    return GuildTextFault(text, least, longest, {"dung"}, {"rebel", "darthvader"});
}
}

TEST(GuildRulesTest, NamesHaveOneTo25Characters) {
    EXPECT_EQ("bad_length", Fault(""));
    EXPECT_EQ("", Fault("A"));
    EXPECT_EQ("", Fault(std::string(25, 'x')));
    EXPECT_EQ("bad_length", Fault(std::string(26, 'x')));
    EXPECT_EQ("bad_length", Fault("ABCDEF", 1, common::kLongestGuildAbbreviation));
    EXPECT_EQ("", Fault("", 0, common::kLongestGuildTitle));
}

// Names that guilds had: "- K -", "-WSA-", "'Sydi", "Daela' Es'embley".
TEST(GuildRulesTest, SignsAreAllowedButNotThoseTheClientReads) {
    EXPECT_EQ("", Fault("- K -"));
    EXPECT_EQ("", Fault("'Sydi"));
    EXPECT_EQ("", Fault("Daela' Es'embley"));
    EXPECT_EQ("not_allowed", Fault("a:b"));
    EXPECT_EQ("not_allowed", Fault("@guild:title"));
    EXPECT_EQ("not_allowed", Fault("50%TU"));
    EXPECT_EQ("not_allowed", Fault("\\#ff0000Red"));
    EXPECT_EQ("not_allowed", Fault("a\nb"));
    EXPECT_EQ("not_allowed", Fault("K\xc3\xa4se"));
    EXPECT_EQ("not_allowed", Fault("---"));
}

TEST(GuildRulesTest, RefusedWords) {
    EXPECT_EQ("not_allowed", Fault("The Dung Eaters"));
    EXPECT_EQ("not_allowed", Fault("d.u.n.g"));
    EXPECT_EQ("", Fault("Dungeoneers"));
    EXPECT_EQ("not_allowed", Fault("Rebel"));
    EXPECT_EQ("not_allowed", Fault("Darth Vader"));
    EXPECT_EQ("", Fault("Rebel Scum"));
}

TEST(GuildRulesTest, PermissionsAndTheLeader) {
    Guild guild = Make(7, 100, 3);
    EXPECT_TRUE(guild.may(100, common::GuildPermission_War));
    EXPECT_FALSE(guild.may(101, common::GuildPermission_War));
    EXPECT_FALSE(guild.may(500, common::GuildPermission_War));
    guild.members[101].permissions = common::GuildPermission_Kick;
    EXPECT_TRUE(guild.mayKick(101, 102));
    EXPECT_FALSE(guild.mayKick(101, 100));
    EXPECT_FALSE(guild.mayKick(101, 101));
    EXPECT_FALSE(guild.mayKick(101, 500));
    EXPECT_FALSE(guild.mayKick(102, 101));
    EXPECT_EQ("7:ABC", guild.tag());
}

TEST(GuildRulesTest, WarNeedsBoth) {
    Guild one = Make(1, 100, 1), other = Make(2, 200, 1);
    EXPECT_EQ(0, GuildWarSign(one, other));
    one.enemies.insert(2);
    EXPECT_EQ('>', GuildWarSign(one, other));
    EXPECT_EQ('<', GuildWarSign(other, one));
    EXPECT_FALSE(AreGuildsAtWar(&one, &other));
    other.enemies.insert(1);
    EXPECT_EQ('=', GuildWarSign(one, other));
    EXPECT_TRUE(AreGuildsAtWar(&one, &other));
    EXPECT_FALSE(AreGuildsAtWar(&one, &one));
    EXPECT_FALSE(AreGuildsAtWar(&one, nullptr));
}

TEST(GuildRulesTest, Elections) {
    Guild guild = Make(1, 100, 6);
    // nobody runs: the leader stays; without one there is nobody
    EXPECT_EQ(100u, GuildElectionWinner(guild));
    guild.leader = 0;
    EXPECT_EQ(0u, GuildElectionWinner(guild));
    guild.leader = 100;

    // votes for who doesn't run don't count
    guild.members[101].vote = guild.members[102].vote = 105;
    EXPECT_EQ(100u, GuildElectionWinner(guild));
    guild.members[105].candidate = true;
    EXPECT_EQ(105u, GuildElectionWinner(guild));
    EXPECT_EQ(2, GuildVotes(guild)[105]);

    // as many for the leader: he stays, if he runs
    guild.members[103].vote = guild.members[104].vote = 100;
    EXPECT_EQ(105u, GuildElectionWinner(guild));
    guild.members[100].candidate = true;
    EXPECT_EQ(100u, GuildElectionWinner(guild));

    // without a leader the one who has been there longer
    guild.leader = 0;
    EXPECT_EQ(100u, GuildElectionWinner(guild));
    guild.members[100].joined = 5000;
    EXPECT_EQ(105u, GuildElectionWinner(guild));
}
