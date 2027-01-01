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



// The rules of the Village of Aurilia (data/script/jedi, docs/VILLAGE.md): who feels the Force, what its boxes cost, where the Shadows' bases are, the calibrator's
// games, the core and the plant. testdata/csharp/village_tests.cs does it and tells the result.

#include <gtest/gtest.h>

#include <algorithm>
#include <string>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"
#include "ScriptEngine/testdata/dotnet_test.h"

using dotnet_test::raised;
using dotnet_test::scripts;

namespace {

class VillageTest : public ::testing::Test {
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

TEST_F(VillageTest, HowMuchOfTheForceSomebodyFeels) {
    const ScriptEvent levels = run("force_levels", "levels");
    EXPECT_EQ(0, levels.numbers.at("none"));
    EXPECT_EQ(0, levels.numbers.at("seven"));
    EXPECT_EQ(1, levels.numbers.at("eight"));
    EXPECT_EQ(2, levels.numbers.at("eleven"));
    // fifteen of sixteen: it matters which one is missing
    EXPECT_EQ(3, levels.numbers.at("content"));
    EXPECT_EQ(4, levels.numbers.at("master"));
    EXPECT_EQ(5, levels.numbers.at("all"));
    // more of one kind is no use
    EXPECT_EQ(0, levels.numbers.at("more"));
    EXPECT_EQ("0 1 2 3 4 5 5", levels.strings.at("mastered"));
    EXPECT_EQ(5, levels.numbers.at("needs none"));
}

TEST_F(VillageTest, TheOldManTakesHisTime) {
    const ScriptEvent levels = run("force_levels", "levels");
    EXPECT_EQ(1, levels.numbers.at("soonest"));
    EXPECT_EQ(72, levels.numbers.at("latest"));
    EXPECT_EQ(5, levels.numbers.at("upside down"));
    EXPECT_EQ("1 2 3 4 1 2 3 4 1", levels.strings.at("phases"));
}

TEST_F(VillageTest, SixteenBranchesOfTheForce) {
    const ScriptEvent boxes = run("force_boxes", "boxes");
    EXPECT_EQ(16, boxes.numbers.at("branches"));
    EXPECT_EQ(16, boxes.numbers.at("quests"));
    // four in each phase, and one of each tree
    EXPECT_EQ("4 4 4 4", boxes.strings.at("a phase"));
    EXPECT_EQ("4 4 4 4", boxes.strings.at("trees"));
    EXPECT_EQ(72, boxes.numbers.at("all"));
    EXPECT_EQ(64, boxes.numbers.at("points"));
    EXPECT_EQ(1, boxes.numbers.at("order"));
    EXPECT_EQ(50000, boxes.numbers.at("novice"));
    EXPECT_EQ(1225000, boxes.numbers.at("branch"));
    EXPECT_EQ("force_sensitive_heightened_senses_healing_04 force_sensitive_heightened_senses_luck_04 force_sensitive_heightened_senses_persuasion_04 "
              "force_sensitive_heightened_senses_surveying_04", boxes.strings.at("master needs"));
}

TEST_F(VillageTest, SixteenTrialsInAnOrderOfHisOwn) {
    const ScriptEvent trials = run("trials", "trials");
    EXPECT_EQ(15, trials.numbers.at("trials"));
    EXPECT_EQ(15, trials.numbers.at("all"));
    EXPECT_EQ(-1, trials.numbers.at("saber"));
    EXPECT_EQ(-2, trials.numbers.at("none"));
    EXPECT_EQ(1, trials.numbers.at("same"));
    EXPECT_EQ(0, trials.numbers.at("another time"));
    EXPECT_EQ(0, trials.numbers.at("another player"));
    EXPECT_EQ(1224, trials.numbers.at("step"));
    EXPECT_EQ(1, trials.numbers.at("back"));
    EXPECT_EQ(0, trials.numbers.at("invited"));
    EXPECT_EQ(0, trials.numbers.at("over"));
    EXPECT_EQ(146, trials.numbers.at("trainers"));
    EXPECT_EQ(0, trials.numbers.at("least"));
}

TEST_F(VillageTest, WhatACrystalTurnsOutToBe) {
    const ScriptEvent crystals = run("crystals", "crystals");
    EXPECT_EQ(50, crystals.numbers.at("flawless"));
    EXPECT_EQ(7, crystals.numbers.at("poor"));
    EXPECT_NEAR(-0.6, crystals.numbers.at("speed"), 0.011);
    EXPECT_EQ(-9, crystals.numbers.at("force"));
    EXPECT_GE(crystals.numbers.at("least"), 3);
    EXPECT_EQ(0, crystals.numbers.at("twice"));
    EXPECT_EQ(0, crystals.numbers.at("condition"));
    EXPECT_EQ(0, crystals.numbers.at("red"));
    EXPECT_EQ(-1, crystals.numbers.at("none"));
    EXPECT_EQ(-1, crystals.numbers.at("other"));
}

TEST_F(VillageTest, TheTrialsOfAKnightHaveAnOrder) {
    const ScriptEvent knights = run("knights", "knights");
    EXPECT_EQ(4, knights.numbers.at("steps"));
    EXPECT_EQ(0, knights.numbers.at("invited"));
    EXPECT_EQ(14, knights.numbers.at("count"));
    EXPECT_EQ(1, knights.numbers.at("undecided"));
    EXPECT_EQ("enemy_soldier_light", knights.strings.at("light"));
    EXPECT_EQ("enemy_soldier_dark", knights.strings.at("dark"));
    EXPECT_EQ(1, knights.numbers.at("last"));
    // "journey to another part of the galaxy", and the same way until he begins anew
    EXPECT_EQ(0, knights.numbers.at("same_planet"));
    EXPECT_EQ(840, knights.numbers.at("again"));
    EXPECT_GT(knights.numbers.at("other_time"), 500);
}

TEST_F(VillageTest, TheRanksOfTheCouncils) {
    const ScriptEvent ranks = run("ranks", "ranks");
    // as many as the light enclave's rooms have seats
    EXPECT_EQ("40 27 16 11 1", ranks.strings.at("seats"));
    EXPECT_EQ(1490000, ranks.numbers.at("costs"));
    EXPECT_EQ("force_rank_light_novice force_rank_dark_rank_03 force_rank_light_rank_10 force_rank_dark_master", ranks.strings.at("skills"));
    EXPECT_EQ(4, ranks.numbers.at("voters_3"));
    EXPECT_EQ(2, ranks.numbers.at("voters_8"));
    EXPECT_EQ(2, ranks.numbers.at("voters_11"));
    EXPECT_EQ(0, ranks.numbers.at("lowest_votes"));
    EXPECT_EQ(2, ranks.numbers.at("double"));
    EXPECT_EQ(1, ranks.numbers.at("single"));
    EXPECT_EQ(2, ranks.numbers.at("tie"));
    EXPECT_EQ(0, ranks.numbers.at("third"));
    EXPECT_EQ("2 3", ranks.strings.at("two"));
    EXPECT_EQ(1, ranks.numbers.at("waits"));
    EXPECT_EQ(1, ranks.numbers.at("passes"));
    EXPECT_EQ(0, ranks.numbers.at("fails"));
    EXPECT_EQ(750, ranks.numbers.at("kill_lowest"));
    EXPECT_EQ(5000, ranks.numbers.at("kill_leader"));
    EXPECT_EQ(75, ranks.numbers.at("kill_lower"));
    EXPECT_EQ(1250, ranks.numbers.at("kill_other"));
    EXPECT_EQ(0, ranks.numbers.at("met"));
    EXPECT_EQ(0, ranks.numbers.at("none"));
    EXPECT_EQ(-6, ranks.numbers.at("missed"));
    EXPECT_EQ("120003004050", ranks.strings.at("robes"));
    EXPECT_EQ("25:01:01", ranks.strings.at("clock"));
}

TEST_F(VillageTest, TheBasesAreElsewhereEveryTime) {
    const ScriptEvent bases = run("force_bases", "bases");
    EXPECT_EQ(100, bases.numbers.at("whole"));
    EXPECT_EQ(100, bases.numbers.at("found"));
    EXPECT_GT(bases.numbers.at("first"), 15);
    EXPECT_EQ(-1, bases.numbers.at("unknown"));
}

TEST_F(VillageTest, EveryCalibrationCanBeDone) {
    const ScriptEvent puzzles = run("force_puzzles", "puzzles");
    EXPECT_EQ(300, puzzles.numbers.at("games"));
    EXPECT_EQ(300, puzzles.numbers.at("unsolved"));
    EXPECT_EQ(300, puzzles.numbers.at("kept"));
    EXPECT_EQ(300, puzzles.numbers.at("triangles"));
    EXPECT_EQ(900, puzzles.numbers.at("sliders"));
}

TEST_F(VillageTest, TheCoreSaysHowManyWiresAreRight) {
    const ScriptEvent things = run("force_things", "things");
    EXPECT_EQ("4/0", things.strings.at("right"));
    EXPECT_EQ("0/4", things.strings.at("moved"));
    EXPECT_EQ("0/0", things.strings.at("none"));
    EXPECT_EQ("1/2", things.strings.at("once"));
    EXPECT_EQ("100 98 88 73 0 0 0", things.strings.at("integrity"));
}

TEST_F(VillageTest, WhatAMedicineIsForAndHowAPlantGrows) {
    const ScriptEvent things = run("force_things", "things");
    EXPECT_EQ("0 0 1 6 11 11 11", things.strings.at("symptoms"));
    EXPECT_EQ("9 9 9 9 7 2 0 73000", things.strings.at("a day"));
    EXPECT_EQ(1, things.numbers.at("not yet"));
    EXPECT_EQ(1, things.numbers.at("wilts"));
    EXPECT_EQ(1, things.numbers.at("fruit"));
    EXPECT_EQ(1, things.numbers.at("a year"));
    EXPECT_EQ(1, things.numbers.at("again"));
    EXPECT_EQ(1, things.numbers.at("nonsense"));
}

}  // namespace
