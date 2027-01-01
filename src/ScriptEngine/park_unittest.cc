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

TEST_F(ParkTest, ThePapersForTheCorvette) {
    const ScriptEvent papers = run("corvette_rules", "papers");
    EXPECT_EQ(6, papers.numbers.at("all"));
    EXPECT_EQ(6, papers.numbers.at("orders"));
    EXPECT_EQ(2, papers.numbers.at("right_first"));
    EXPECT_EQ(9, papers.numbers.at("missions"));
    EXPECT_EQ(27, papers.numbers.at("places"));
    EXPECT_EQ(9, papers.numbers.at("badges"));
    EXPECT_EQ(9, papers.numbers.at("found"));
}

TEST_F(ParkTest, TheCorvettesMachines) {
    EXPECT_EQ("001+25 0-50 0001+25 000-75 000-25", run("corvette_rules", "engines").strings.at("how"));
}

TEST_F(ParkTest, TheCorvettesDoorsAndPrisoners) {
    const ScriptEvent doors = run("corvette_rules", "doors");
    EXPECT_EQ("00010+", doors.strings.at("freed"));
    EXPECT_EQ("False True False", doors.strings.at("officer"));
    EXPECT_EQ("True True False False False 5", doors.strings.at("codes"));
    EXPECT_EQ("False True False True", doors.strings.at("open"));
    EXPECT_EQ("True False True", doors.strings.at("taken"));
}

TEST_F(ParkTest, AnHourAboard) {
    const ScriptEvent clock = run("corvette_rules", "clock");
    EXPECT_EQ("55 50 45 40 35 30 25 20 15 10 9 8 7 6 5 4 3 2 90s 1 30s 10s", clock.strings.at("said"));
    EXPECT_EQ("timer_10s", clock.strings.at("late"));
}

TEST_F(ParkTest, TheCorvettesCupboards) {
    const ScriptEvent loot = run("corvette_rules", "loot");
    EXPECT_EQ(1000, loot.numbers.at("sum"));
    EXPECT_EQ(3, loot.numbers.at("plants"));
    EXPECT_EQ(1, loot.numbers.at("first"));
    EXPECT_EQ(7, loot.numbers.at("last"));
}

TEST_F(ParkTest, TheHelperDroidsTasks) {
    const ScriptEvent professions = run("helper_rules", "professions");
    EXPECT_EQ("6 5 6 5 6 6", professions.strings.at("tasks"));
    EXPECT_EQ("5 4 5 5 6 5", professions.strings.at("paid"));
    EXPECT_EQ("0 0 1 2 3 4", professions.strings.at("by_step"));
    EXPECT_EQ("Medic -", professions.strings.at("novice"));
    EXPECT_EQ("MonCalamari Wookiee Ithorian Sullustan", professions.strings.at("bald"));
}

TEST_F(ParkTest, WhatTheHelperDroidCounts) {
    const ScriptEvent counted = run("helper_rules", "counted");
    EXPECT_EQ(2, counted.numbers.at("bones"));
    EXPECT_EQ(89, counted.numbers.at("hides"));
    EXPECT_EQ(5, counted.numbers.at("two_ores"));
    EXPECT_EQ(0, counted.numbers.at("nothing"));
    EXPECT_EQ(2, counted.numbers.at("arts"));
    EXPECT_EQ("music", counted.strings.at("art"));
    EXPECT_EQ(2, counted.numbers.at("patients"));
    EXPECT_EQ(7, counted.numbers.at("kills"));
    EXPECT_EQ("combat_rangedspecialize_rifle combat_general -", counted.strings.at("shown"));
}

TEST_F(ParkTest, WhichSpecialsTheHelperDroidTakes) {
    EXPECT_EQ("True True False True False False False", run("helper_rules", "specials").strings.at("how"));
}

TEST_F(ParkTest, TheMuseumsContests) {
    const ScriptEvent draws = run("museum_rules", "draws");
    EXPECT_EQ(300, draws.numbers.at("good"));
    EXPECT_EQ(20, draws.numbers.at("kinds"));
    // one vote; most votes; as many each; none; votes for somebody who doesn't take part
    EXPECT_EQ("4 2 25 245 5", run("museum_rules", "winners").strings.at("who"));
    EXPECT_EQ("abc bc c c b", run("museum_rules", "pictures").strings.at("which"));
}

TEST_F(ParkTest, TheMuseumsClock) {
    const ScriptEvent clock = run("museum_rules", "clock");
    EXPECT_EQ("30 30 30 30 45 400", clock.strings.at("next"));
    EXPECT_EQ("60 60 61 62 63 64 65 66 66", clock.strings.at("pages"));
}

TEST_F(ParkTest, TheGovernorsElections) {
    const ScriptEvent elected = run("museum_rules", "elected");
    EXPECT_EQ("Visalis Trenwell Visalis/Trenwell Visalis/Trenwell", elected.strings.at("who"));
    EXPECT_EQ("Trenwell Visalis None", elected.strings.at("other"));
    EXPECT_EQ("50 51 52 53 54 55 56 57 57", elected.strings.at("pages"));
    const ScriptEvent rewards = run("museum_rules", "rewards");
    EXPECT_NEAR(7500, rewards.numbers.at("common"), 300);
    EXPECT_NEAR(2400, rewards.numbers.at("rare"), 300);
    EXPECT_NEAR(100, rewards.numbers.at("rarest"), 60);
    // not in office; in office; new; of the other one's; sent for something; his own; voted for him; for the other one; owed a disk; that doesn't matter after the vote
    EXPECT_EQ("1 2 3 4 5 6 7 8 9 7", run("museum_rules", "greetings").strings.at("pages"));

    // for the one in office: nothing yet, looks for it, the historian has seen it, Trenwell has, destroyed, rewarded, sold
    const auto errands = run("museum_rules", "errands");
    EXPECT_EQ("0111000", errands.strings.at("found"));
    EXPECT_EQ("60 68 74", errands.strings.at("work"));
    EXPECT_EQ("2332222 881", errands.strings.at("historian"));
    EXPECT_EQ("2113111 311", errands.strings.at("contact"));
    EXPECT_EQ("1112111 1", errands.strings.at("informant"));
}

}  // namespace
