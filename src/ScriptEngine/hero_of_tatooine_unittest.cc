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


// The logic of the quest "Hero of Tatooine" (data/script/quests/hero): the smugglers' puzzle, and
// how long the ring waits. testdata/csharp/hero_tests.cs does it and tells the result.

#include <gtest/gtest.h>

#include <algorithm>
#include <string>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"
#include "ScriptEngine/testdata/dotnet_test.h"

using dotnet_test::raised;
using dotnet_test::scripts;

namespace {

class HeroOfTatooineTest : public ::testing::Test {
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

TEST_F(HeroOfTatooineTest, EveryPuzzleOfTheSmugglersHasOneAnswer) {
    const ScriptEvent liars = run("liars", "liars");
    EXPECT_EQ(2000, liars.numbers.at("puzzles"));
    EXPECT_EQ(2000, liars.numbers.at("solved"));
    EXPECT_EQ(2000, liars.numbers.at("named"));
    // the thief stands anywhere, and so does everybody else
    EXPECT_EQ(5, liars.numbers.at("places"));
    EXPECT_EQ(5, liars.numbers.at("first"));
    EXPECT_EQ(0, liars.numbers.at("stranger"));
}

TEST_F(HeroOfTatooineTest, TheRingSaysHowLongItWaits) {
    const ScriptEvent time = run("ring_time", "ring_time");
    EXPECT_EQ("23 hours", time.strings.at("day"));
    EXPECT_EQ("1 hour and 2 minutes", time.strings.at("both"));
    EXPECT_EQ("1 hour and 1 minute", time.strings.at("one"));
    EXPECT_EQ("12 minutes", time.strings.at("minutes"));
    EXPECT_EQ("1 minute", time.strings.at("seconds"));
}

}  // namespace
