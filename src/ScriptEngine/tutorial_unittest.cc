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

// The tutorial (data/script/tutorial) played through in a station that isn't
// there (testdata/csharp/tutorial_tests.cs), by players who race ahead, skip
// what can be skipped, or wait for every prompt; and what its steps rely on:
// that what the player did is remembered, and the prompts' times.

#include <iostream>
#include <string>
#include <vector>

#include <gtest/gtest.h>

#include "ScriptEngine/testdata/dotnet_test.h"

using dotnet_test::raised;
using dotnet_test::scripts;

namespace {

const uint64_t kPlayer = 8589960593;
const uint64_t kDrum = 2533274790395904;

class TutorialTest : public ::testing::Test {
protected:
    static uint64_t& now() {
        static uint64_t time = 100000000;       // after the other tests of this process
        return time;
    }

    void SetUp() override {
        if (!dotnet_test::ready()) {
            FAIL() << "the test scripts are not there: build csharp_test_scripts";
        }
        raised.clear();
        dotnet_test::errors.clear();
        scripts().tick(now());
    }

    void TearDown() override {
        EXPECT_TRUE(dotnet_test::errors.empty()) << dotnet_test::errors.front();
        // the test's scripts end with the player
        if (scripts().started()) {
            scripts().event(ScriptEvent("player_left_zone", kPlayer));
        }
    }

    // What the scripts raised comes to them with the next tick, as in a zone.
    void tick(uint32_t ms) {
        for (uint32_t t = 0; t < ms; t += 250) {
            now() += 250;
            std::vector<ScriptEvent> events;
            events.swap(raised);
            for (const ScriptEvent& event : events) {
                if (event.name == "played" || event.name == "told" || event.name == "probe_done") {
                    told = event;
                }
                scripts().event(event);
            }
            scripts().tick(now());
        }
    }

    // Plays it to the end; the simulated seconds.
    int play(const std::string& script) {
        told = ScriptEvent();
        EXPECT_TRUE(scripts().run("script/test/" + script));
        int ms = 0;
        for (; told.name != "played" && ms < 31 * 60 * 1000; ms += 250) {
            tick(250);
        }
        EXPECT_EQ("played", told.name);
        std::cout << script << ": " << ms / 1000 << " s" << std::endl;
        return ms / 1000;
    }

    double number(const std::string& key) { return told.numbers.count(key) ? told.numbers.at(key) : -1; }
    bool heard(const std::string& key) { return told.strings["heard"].find(" " + key + " ") != std::string::npos; }

    ScriptEvent state() {
        raised.push_back(ScriptEvent("tell", 1));
        // told by the event itself: no time passes
        std::vector<ScriptEvent> events;
        events.swap(raised);
        for (const ScriptEvent& event : events) scripts().event(event);
        for (const ScriptEvent& event : raised) {
            if (event.name == "told") told = event;
        }
        return told;
    }

    ScriptEvent told;
};

TEST_F(TutorialTest, APlayerRacingAheadIsNeverKeptWaiting) {
    play("tutorial_racing");
    EXPECT_EQ(1, number("done")) << "stuck at step " << number("step") << ", room " << number("room");
    EXPECT_EQ(27, number("step"));
    // Not one reminder for something already done.
    for (const char* reminder : {"mousewheel_repeat", "repeatchatprompt", "repeat_item_room_prompt", "repeat_open_box", "swear_reminder"}) {
        EXPECT_FALSE(heard(reminder)) << reminder;
    }
    // The soldier, the mission officer and the Quartermaster do their part the
    // first time, however fast the player got to them.
    EXPECT_EQ(0, number("refusals"));
}

TEST_F(TutorialTest, APlayerSkippingCloningAndTrainingStillFinishes) {
    play("tutorial_skipping");
    EXPECT_EQ(1, number("done")) << "stuck at step " << number("step") << ", room " << number("room");
    EXPECT_EQ(27, number("step"));
    EXPECT_EQ(0, number("refusals"));
}

TEST_F(TutorialTest, APlayerFollowingThePromptsFinishes) {
    play("tutorial_slow");
    EXPECT_EQ(1, number("done")) << "stuck at step " << number("step") << ", room " << number("room");
    EXPECT_EQ(27, number("step"));
    EXPECT_TRUE(heard("tut_60"));
    EXPECT_TRUE(heard("open_status_prompt"));
}

// The page each talk begins with and the step it leaves the player at.
TEST_F(TutorialTest, TheStationsPeopleKnowHowFarThePlayerIs) {
    play("tutorial_talks");
    EXPECT_EQ("1:0>1 16:1>17 17:0>17 18:0>18 19:0>19 18:1>18", told.strings["soldier"]);
    EXPECT_EQ(1, number("pistols"));
    EXPECT_EQ("21:1>21 22:1>23 23:0>23 27:0>27", told.strings["officer"]);
    EXPECT_EQ("22:3>22 23:1>23 25:1>26 26:2>26 27:2>27", told.strings["quartermaster"]);
    for (const char* line : {"trooper_move_along", "receive_weapon", "convo_4_repeat", "good_job", "mission_1_waypoint"}) {
        EXPECT_TRUE(heard(line)) << line;
    }
}

TEST_F(TutorialTest, RemembersWhatThePlayerDidBeforeTheScriptAsked) {
    ASSERT_TRUE(scripts().run("script/test/probe_remember"));
    EXPECT_EQ("ask:zoomCamera ask:closeHolocron ask:openInventory ask:closeInventory "
              "ask:openCharacterSheet ask:closeCharacterSheet ask:openStatMigration", state().strings["log"]);
    // The player chats and opens the drum while the script is busy.
    raised.push_back(ScriptEvent("player_chat", kPlayer).set("text", std::string("hi")));
    raised.push_back(ScriptEvent("container_opened", kDrum, kPlayer));
    // Someone else's actions don't count.
    raised.push_back(ScriptEvent("food_eaten", 1, 12345));
    tick(1250);
    EXPECT_EQ("probe_done", told.name);     // it did not wait for them again
    const ScriptEvent now = state();
    EXPECT_EQ(1, now.numbers.at("chatted"));
    EXPECT_EQ(1, now.numbers.at("opened"));
    EXPECT_EQ(0, now.numbers.at("ate"));
}

TEST_F(TutorialTest, AsksAgainForAReportOnceItArrives) {
    ASSERT_TRUE(scripts().run("script/test/probe_sleep"));
    raised.push_back(ScriptEvent("clear", 1));
    raised.push_back(ScriptEvent("client_report", kPlayer).set("action", std::string("openInventory")));
    tick(500);
    EXPECT_EQ("ask:openInventory", state().strings["log"]);
    EXPECT_EQ(1, told.numbers.at("inventory"));
    raised.push_back(ScriptEvent("client_report", kPlayer).set("action", std::string("closeInventory")));
    tick(500);
    EXPECT_EQ(0, state().numbers.at("inventory"));
}

TEST_F(TutorialTest, PromptsDoNotTalkOverEachOther) {
    ASSERT_TRUE(scripts().run("script/test/probe_prompts"));
    EXPECT_EQ("say:first sound:100", state().strings["log"]);
    tick(1500);
    EXPECT_EQ("say:first sound:100", state().strings["log"]);
    tick(750);
    EXPECT_EQ("say:first sound:100 say:second", state().strings["log"]);
}

TEST_F(TutorialTest, RemindsOnlyAfterThePromptAndTheGracePeriod) {
    ASSERT_TRUE(scripts().run("script/test/probe_reminders"));
    tick(2750);     // 1 s of prompt, 1.75 s idle
    EXPECT_EQ(0, state().numbers.at("reminders"));
    tick(500);      // 2 s idle: the first
    EXPECT_EQ(1, state().numbers.at("reminders"));
    tick(3000);     // and every 3 s
    EXPECT_EQ(2, state().numbers.at("reminders"));
    raised.push_back(ScriptEvent("food_eaten", 77, kPlayer));
    tick(1000);
    EXPECT_EQ(1, state().numbers.at("ate"));
    EXPECT_EQ(2, told.numbers.at("reminders"));
}

TEST_F(TutorialTest, StopsWithThePlayer) {
    ASSERT_TRUE(scripts().run("script/test/probe_sleep"));
    raised.push_back(ScriptEvent("player_left_zone", kPlayer));
    tick(250);
    raised.push_back(ScriptEvent("food_eaten", 77, kPlayer));
    tick(250);
    EXPECT_EQ(0, state().numbers.at("ate"));
}

}
