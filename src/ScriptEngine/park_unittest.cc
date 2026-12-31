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



// The rules of two theme parks (data/script/quests/nym, warren; docs/NYM.md, docs/WARREN.md): the informant's cards, the Warren's codes and how long its doors stay open.
// testdata/csharp/park_tests.cs does it and tells the result.

#include <gtest/gtest.h>

#include <algorithm>
#include <string>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"
#include "ScriptEngine/testdata/dotnet_test.h"

using dotnet_test::raised;
using dotnet_test::scripts;

namespace {

class ParkTest : public ::testing::Test {
protected:
    void SetUp() override {
        if (!dotnet_test::ready()) {
            FAIL() << "the test scripts are not there: build csharp_test_scripts";
        }
        raised.clear();
        dotnet_test::errors.clear();
    }

    void TearDown() override { EXPECT_TRUE(dotnet_test::errors.empty()) << dotnet_test::errors.front(); }

    // What the script says at once.
    static ScriptEvent run(const std::string& script, const std::string& event) {
        EXPECT_TRUE(scripts().run("script/test/" + script + ".cs"));
        const auto found = std::find_if(raised.begin(), raised.end(), [&event] (const ScriptEvent& e) { return e.name == event; });
        EXPECT_NE(raised.end(), found);
        return found != raised.end() ? *found : ScriptEvent(event, 0);
    }
};

TEST_F(ParkTest, NobodyGetsRichWithDesertDraw) {
    const ScriptEvent cards = run("park_rules", "cards");
    // thermal detonator, sarlacc, bounty hunter against each of them
    EXPECT_EQ("0 1 -1 -1 0 1 1 -1 0", cards.strings.at("all"));
    EXPECT_EQ(0, cards.numbers.at("sum"));
}

TEST_F(ParkTest, TheWarrensCodes) {
    const ScriptEvent codes = run("park_rules", "codes");
    EXPECT_EQ(500, codes.numbers.at("whole"));
    EXPECT_GT(codes.numbers.at("different"), 450);
    EXPECT_EQ(1, codes.numbers.at("said"));
    EXPECT_EQ(1, codes.numbers.at("loudly"));
    EXPECT_EQ(0, codes.numbers.at("half"));
    EXPECT_EQ(0, codes.numbers.at("none"));
    EXPECT_EQ(0, codes.numbers.at("other"));
}

TEST_F(ParkTest, WhatIsOpenShutsAgain) {
    // begun at 1 for 30 minutes, not longer for a second time, ends once, and can begin anew
    EXPECT_EQ("001101001011", run("park_rules", "open").strings.at("how"));
}

TEST_F(ParkTest, TheLaboratorysLocks) {
    const ScriptEvent locks = run("laboratory_rules", "locks");
    EXPECT_EQ("8", locks.strings.at("right"));
    EXPECT_EQ(1, locks.numbers.at("spaced"));
    EXPECT_EQ(0, locks.numbers.at("other"));
    EXPECT_EQ(0, locks.numbers.at("nothing"));
    EXPECT_EQ(0, locks.numbers.at("no_code"));
    EXPECT_EQ("24", locks.strings.at("keys"));
    EXPECT_EQ("0 50 70 95", locks.strings.at("slicing"));
}

TEST_F(ParkTest, EachOpensHisOwnDoorsUntilHeLeaves) {
    EXPECT_EQ("01001010101", run("laboratory_rules", "visits").strings.at("how"));
}

TEST_F(ParkTest, WhatLiesInTheLaboratory) {
    const ScriptEvent finds = run("laboratory_rules", "finds");
    EXPECT_EQ("1011101", finds.strings.at("again"));
    EXPECT_EQ("450 200 350", finds.strings.at("trash"));
    EXPECT_EQ("628:300 9731:200 9734:300 9738:200", finds.strings.at("shelf"));
    EXPECT_EQ(6, finds.numbers.at("relics"));
    EXPECT_EQ(0, finds.numbers.at("keys"));
}

TEST_F(ParkTest, TheFourPumps) {
    const ScriptEvent valves = run("bunker_rules", "valves");
    EXPECT_EQ(16, valves.numbers.at("solved"));
    EXPECT_EQ(0, valves.numbers.at("all_at_once"));
    EXPECT_EQ("1100", valves.strings.at("neighbours"));
}

TEST_F(ParkTest, TheDroidThatListens) {
    EXPECT_EQ("Go5,0 Go0,10 Go0,-3 Go-1,0 Reset Detonate - - - - -", run("bunker_rules", "orders").strings.at("heard"));
    const ScriptEvent drive = run("bunker_rules", "drive");
    EXPECT_EQ(1, drive.numbers.at("start"));
    EXPECT_EQ(1, drive.numbers.at("there"));
    EXPECT_EQ("80,-113.5", drive.strings.at("wall"));
    EXPECT_EQ("85,-121", drive.strings.at("free"));
}

TEST_F(ParkTest, WhatTheForgesTake) {
    const ScriptEvent craft = run("bunker_rules", "craft");
    EXPECT_EQ(4, craft.numbers.at("empty"));
    EXPECT_EQ(0, craft.numbers.at("full"));
    EXPECT_EQ("ok|making_something_else|already_has_component|", craft.strings.at("refused"));
    EXPECT_EQ(5, craft.numbers.at("jetpack"));
    EXPECT_EQ(0, craft.numbers.at("named"));
    EXPECT_EQ(10, craft.numbers.at("pieces"));
    EXPECT_EQ("25.0 50.0 60.0 25.0 1.0", craft.strings.at("protection"));
}

}  // namespace
