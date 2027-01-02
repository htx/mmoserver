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

// The quest manager (src/Scripting/Quests.cs) without a zone and a database: what it
// asks the database, and what it does with the answers. What the database does itself is in
// mmoserverdb/tests/quest_test.py.

#include <gtest/gtest.h>

#include <algorithm>
#include <deque>
#include <map>
#include <string>
#include <vector>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"
#include "ScriptEngine/testdata/dotnet_test.h"

using dotnet_test::raised;
using dotnet_test::scripts;

namespace {

const uint64_t kPlayer = 8589934593;
const char kHere[] = "8";                       // the planet of dotnet_test.h

typedef std::vector<std::vector<std::string>> Rows;

class QuestsTest : public ::testing::Test {
protected:
    struct Query {
        uint64_t id;
        std::string sql;
    };

    static uint64_t& now() {
        static uint64_t time = 500000000;       // after the other tests of this process
        return time;
    }

    void SetUp() override {
        if (!dotnet_test::ready()) {
            FAIL() << "the test scripts are not there: build csharp_test_scripts";
        }
        raised.clear();
        dotnet_test::errors.clear();
        queries.clear();
        done.clear();
        room = true;
        dotnet_test::called = [this] (const std::string& function, const DotNetValue* values, int32_t count, DotNetValue* answer) {
            answer->kind = DotNetValue::Integer;
            answer->integer = function == "player_room" ? room : 1;
            if (function == "query") {
                queries.push_back({values[0].integer, values[1].text});
            } else if (function == "database") {
                answer->kind = DotNetValue::Text;
                answer->text = "swganh";
            } else if (function == "player_experience_room") {
                answer->integer = std::min<uint64_t>(values[2].integer, 70);
            } else if (function != "object_exists" && function != "player_room") {
                std::string text = function;
                for (int32_t i = 1; i < count; ++i) {
                    text += " " + (values[i].text ? values[i].text : std::to_string(values[i].integer));
                }
                done.push_back(text);
            }
        };
        scripts().tick(now());
        static const bool running = scripts().run("script/test/quest.cs");
        ASSERT_TRUE(running);
    }

    void TearDown() override {
        if (scripts().started()) {
            scripts().event(ScriptEvent("player_left_zone", kPlayer));
            while (!queries.empty()) answer({});
        }
        dotnet_test::called = nullptr;
    }

    // What the oldest query waits for.
    std::string asked() { return queries.empty() ? "" : queries.front().sql; }

    void answer(const Rows& rows) {
        ASSERT_FALSE(queries.empty());
        const uint64_t id = queries.front().id;
        queries.pop_front();
        std::vector<const char*> cells;
        for (const auto& row : rows) {
            for (const std::string& cell : row) cells.push_back(cell == "NULL" ? NULL : cell.c_str());
        }
        scripts().rows(id, rows.empty() ? 0 : static_cast<int32_t>(rows[0].size()), cells);
        tick();
    }

    // What the scripts raised comes to them with the next tick, as in a zone.
    void tick(uint64_t ms = 10) {
        now() += ms;
        std::vector<ScriptEvent> events;
        events.swap(raised);
        for (const ScriptEvent& event : events) {
            if (event.name != "did" && event.name != "told") happened.push_back(event);
            last[event.name] = event;
            scripts().event(event);
        }
        scripts().tick(now());
    }

    // The player comes, with one quest's row or none.
    void enter(const Rows& quests = {}, const Rows& counts = {}) {
        scripts().event(ScriptEvent("player_entered_zone", kPlayer));
        // the quests themselves are read once
        if (asked().find("quest_definitions") != std::string::npos) {
            answer({{"10", "hunt", "0", "0", "33", "quest/lf_safety1"}, {"11", "broken", "0", "0", "NULL", "NULL"},
                    {"12", "job_1", "0", "0", "NULL", "NULL"}, {"13", "job_2", "0", "0", "NULL", "NULL"}, {"14", "job_3", "0", "0", "NULL", "NULL"},
                    {"15", "war_1", "0", "0", "NULL", "NULL"}, {"16", "war_2", "0", "0", "NULL", "NULL"},
                    {"17", "smith_1", "0", "0", "NULL", "NULL"}, {"18", "miner_1", "0", "0", "NULL", "NULL"}, {"19", "baker_1", "0", "0", "NULL", "NULL"},
                    {"20", "records", "0", "0", "NULL", "NULL"}, {"21", "gangs", "0", "0", "NULL", "quest/c_sink_imp"}, {"22", "painter_1", "0", "0", "NULL", "NULL"},
                    {"23", "noble_1", "1", "0", "NULL", "NULL"}, {"24", "noble_2", "1", "0", "NULL", "NULL"}, {"25", "thug_1", "1", "0", "NULL", "NULL"}});
            ASSERT_NE(std::string::npos, asked().find("quest_rewards"));
            answer({{"hunt", "1", "credits", "", "0", "0", "500", "0", "0", "0", "0"}, {"hunt", "1", "item", "", "9", "3401", "1", "3401", "0", "0", "0"},
                    {"hunt", "2", "experience", "combat_general", "0", "0", "100", "8", "0", "0", "0"}, {"broken", "1", "badge", "nobody", "0", "0", "1", "NULL", "0", "0", "0"},
                    // one of three by chance, one of two by choice, one always
                    {"hunt", "4", "item", "", "9", "1", "1", "1", "1", "0", "0"}, {"hunt", "4", "item", "", "9", "2", "1", "2", "1", "0", "0"}, {"hunt", "4", "item", "", "9", "3", "1", "3", "1", "0", "0"},
                    {"hunt", "5", "credits", "", "0", "0", "11", "0", "1", "1", "0"}, {"hunt", "5", "credits", "", "0", "0", "22", "0", "1", "1", "0"}, {"hunt", "5", "credits", "", "0", "0", "5", "0", "0", "0", "0"},
                    // by chance one pair of two
                    {"hunt", "6", "item", "", "9", "11", "1", "11", "1", "0", "1"}, {"hunt", "6", "item", "", "9", "12", "1", "12", "1", "0", "1"},
                    {"hunt", "6", "item", "", "9", "13", "1", "13", "1", "0", "2"}, {"hunt", "6", "item", "", "9", "14", "1", "14", "1", "0", "2"}});
            EXPECT_EQ(1u, dotnet_test::errors.size());      // broken
            dotnet_test::errors.clear();
            // rows of the client's journal by step: always, at the first, at the second, and when it is done
            ASSERT_NE(std::string::npos, asked().find("information_schema"));
            answer({{"1"}});
            ASSERT_NE(std::string::npos, asked().find("quest_journal_rows"));
            answer({{"records", "0", "74"}, {"records", "1", "126"}, {"records", "2", "169"}, {"records", "1000", "78"}, {"nobody's", "0", "5"}});
        }
        ASSERT_NE(std::string::npos, asked().find("FROM swganh.character_quests WHERE character_id = 8589934593"));
        answer(quests);
        answer(counts);
        done.clear();
        happened.clear();
    }

    void tell(const std::string& what, double number = 0) {
        last.erase("did");
        scripts().event(ScriptEvent("do", kPlayer).set("what", what).set("number", number));
        tick();
    }

    // -1 as long as it isn't over.
    double did() { return last.count("did") ? last["did"].numbers["done"] : -1; }

    ScriptEvent& state() {
        scripts().event(ScriptEvent("ask", kPlayer));
        tick();
        return last["told"];
    }

    bool paid(const std::string& what) { return std::count(done.begin(), done.end(), what) == 1; }

    std::deque<Query> queries;
    std::vector<std::string> done;              // the zone's functions that were called
    std::vector<ScriptEvent> happened;
    std::map<std::string, ScriptEvent> last;
    bool room = true;
};

TEST_F(QuestsTest, NothingBeforeThePlayersQuestsAreThere) {
    tell("start");
    EXPECT_EQ(0, did());
    scripts().event(ScriptEvent("player_entered_zone", kPlayer));
    tell("ready");
    EXPECT_EQ(0, did());
}

TEST_F(QuestsTest, AStepHasItsRowInTheJournal) {
    const auto journal = [this] (const std::string& state, const std::string& step) {
        enter({{"20", state, step, "0", "1", "0", "1", state == "done" ? "1" : "0", "0"}});
        tell("start");
        answer({{"1"}});
        std::string found;
        for (const std::string& text : done) {
            if (text.compare(0, 14, "player_journal") == 0) found = text;
        }
        scripts().event(ScriptEvent("player_left_zone", kPlayer));
        return found;
    };
    // what is on, then what is over
    EXPECT_EQ("player_journal 74 126 33  quest/lf_safety1 1 0 0 1", journal("active", "1"));
    EXPECT_EQ("player_journal 74 169 33 126 quest/lf_safety1 1 0 0 1", journal("active", "2"));
    EXPECT_EQ("player_journal 33 74 126 169 78 quest/lf_safety1 1 0 0 1", journal("done", "2"));
}

TEST_F(QuestsTest, AScriptSaysWhichTasksTheJournalShows) {
    enter({{"21", "active", "3", "0", "1", "0", "1", "0", "0"}});
    tell("tasks");
    EXPECT_TRUE(paid("player_journal   quest/c_sink_imp 6 1 0 1"));
    EXPECT_TRUE(paid("player_journal_task quest/c_sink_imp 1 @quest/groundquests:destroy_counter 1 15"));
    EXPECT_TRUE(paid("player_journal   quest/c_sink_imp 4 3 0 1"));
}

TEST_F(QuestsTest, AStepIsPaidWhenTheDatabaseHasIt) {
    enter();
    EXPECT_EQ(1, state().numbers["can_start"]);
    tell("start");
    EXPECT_EQ("SELECT swganh.sf_QuestStart(8589934593, 10, 1)", asked());
    EXPECT_EQ("Active", state().strings["state"]);      // seen at once
    EXPECT_EQ(-1, did());
    answer({{"1"}});
    EXPECT_EQ(1, did());
    EXPECT_TRUE(paid("player_journal 33  quest/lf_safety1 1 0 0 1")) << done.back();

    tell("advance", 2);
    EXPECT_NE(std::string::npos, asked().find("sf_QuestStep(8589934593, 10, 1, 1, 'active', 2, 0, '[{")) << asked();
    EXPECT_LT(asked().find("credits"), asked().find("item"));
    EXPECT_FALSE(paid("player_pay 500 1"));             // not yet
    answer({{"1 777"}});
    EXPECT_EQ(1, did());
    EXPECT_TRUE(paid("player_pay 500 1"));
    EXPECT_TRUE(paid("player_item_ready 777"));
    ASSERT_FALSE(happened.empty());
    EXPECT_EQ("quest_advanced", happened.back().name);
    EXPECT_EQ("hunt", happened.back().strings["quest"]);
    EXPECT_EQ(1, happened.back().numbers["from_step"]);

    tell("finish");
    EXPECT_NE(std::string::npos, asked().find("\\\"amount\\\":70")) << asked();     // as much as there is room for
    answer({{"1"}});
    EXPECT_TRUE(paid("player_experience combat_general 70 1"));
    EXPECT_EQ("Done", state().strings["state"]);
    EXPECT_EQ(0, state().numbers["can_start"]);
    EXPECT_TRUE(dotnet_test::errors.empty());
}

TEST_F(QuestsTest, TwoStepsAtOnceGoInTheirOrder) {
    enter({{"10", "active", "1", "0", "5", "0", "1", "0", "0"}});
    tell("advance", 2);
    tell("finish");
    EXPECT_EQ(1u, queries.size());
    EXPECT_NE(std::string::npos, asked().find("10, 1, 1, 'active', 2,"));
    answer({{"1 5"}});
    EXPECT_NE(std::string::npos, asked().find("10, 1, 2, 'done', 2,"));
    answer({{"1"}});
    EXPECT_EQ("Done", state().strings["state"]);
}

TEST_F(QuestsTest, WhatWasPaidBeforeIsNotHandedOut) {
    enter({{"10", "active", "1", "0", "5", "0", "2", "0", "1"}});
    tell("advance", 2);
    EXPECT_NE(std::string::npos, asked().find("'[]')")) << asked();
    answer({{"2"}});
    EXPECT_EQ(1, did());
    EXPECT_FALSE(paid("player_pay 500 1"));
}

TEST_F(QuestsTest, ARefusalLeavesItAsTheDatabaseHasIt) {
    enter({{"10", "active", "1", "0", "5", "0", "1", "0", "0"}});
    tell("advance", 2);
    answer({{"-2"}});
    ASSERT_NE(std::string::npos, asked().find("AND quest_id = 10"));
    answer({{"10", "active", "3", "0", "5", "0", "1", "0", "2"}});
    answer({});
    EXPECT_EQ(0, did());
    EXPECT_EQ(3, state().numbers["step"]);
    EXPECT_TRUE(done.empty() || !paid("player_pay 500 1"));
    EXPECT_EQ(1u, dotnet_test::errors.size());
}

TEST_F(QuestsTest, ALostAnswerIsLookedUp) {
    enter({{"10", "active", "1", "0", "5", "0", "1", "0", "0"}});
    tell("advance", 2);
    const std::string first = asked();
    answer({});                                         // a deadlock
    EXPECT_EQ(first, asked());
    answer({{"-2"}});                                   // it went through after all
    answer({{"10", "active", "2", "0", "5", "0", "1", "0", "1"}});
    answer({});
    EXPECT_EQ(1, did());
    EXPECT_FALSE(paid("player_pay 500 1"));             // there at the next login

    // the database is gone altogether: as it was
    tell("finish");
    for (int i = 0; i < 5; ++i) answer({});
    EXPECT_EQ(0, did());
    EXPECT_EQ(2, state().numbers["step"]);
    EXPECT_TRUE(queries.empty());
}

TEST_F(QuestsTest, TheNextStepWaitsUntilTheOneBeforeIsClear) {
    enter({{"10", "active", "1", "0", "5", "0", "1", "0", "0"}});
    tell("advance", 2);
    tell("count", 7);
    tell("finish");
    answer({});
    EXPECT_NE(std::string::npos, asked().find("'active', 2,")) << asked();
    answer({{"-2"}});
    answer({{"10", "active", "2", "0", "5", "0", "1", "0", "1"}});
    answer({});
    EXPECT_NE(std::string::npos, asked().find("character_quest_counts")) << asked();
    answer({});
    EXPECT_NE(std::string::npos, asked().find("'done', 2,")) << asked();
    EXPECT_EQ("Done", state().strings["state"]);
    answer({{"1"}});
    EXPECT_EQ("Done", state().strings["state"]);
    EXPECT_TRUE(queries.empty());
}

TEST_F(QuestsTest, AFullInventoryIsAskedForFirst) {
    enter({{"10", "active", "1", "0", "5", "0", "1", "0", "0"}});
    room = false;
    tell("advance", 2);
    EXPECT_EQ(0, did());
    EXPECT_TRUE(queries.empty());
    EXPECT_EQ(1, state().numbers["step"]);
    ASSERT_FALSE(done.empty());
    EXPECT_EQ(0u, done.back().find("player_tell_message error_message inv_full"));
}

TEST_F(QuestsTest, Counts) {
    enter({{"10", "active", "2", "0", "5", "0", "1", "0", "1"}}, {{"10", "7", "2"}});
    tell("count", 7);
    EXPECT_EQ(1, did());
    EXPECT_NE(std::string::npos, asked().find("state = 'active' AND step = 2 AND times_taken = 1"));
    answer({});
    tell("once", 8);
    EXPECT_EQ(1, did());
    answer({});
    tell("once", 8);
    EXPECT_EQ(0, did());
    EXPECT_TRUE(queries.empty());
    EXPECT_EQ(4, state().numbers["counted"]);
    EXPECT_EQ(2, state().numbers["different"]);
    tell("advance", 3);
    EXPECT_EQ(0, state().numbers["counted"]);
}

TEST_F(QuestsTest, WaitsAreToldOnce) {
    // over while the player was away
    enter({{"10", "failed", "2", "1000", "5", "900", "1", "0", "1"}});
    tick(1000);
    tick(1000);
    tick(1000);
    EXPECT_EQ(1, std::count_if(happened.begin(), happened.end(), [] (const ScriptEvent& e) { return e.name == "quest_wait_over"; }));
    EXPECT_EQ(1, state().numbers["can_start"]);
}

TEST_F(QuestsTest, AFailedOneWaits) {
    enter({{"10", "active", "2", "0", "5", "0", "1", "0", "1"}});
    tell("fail", 600);
    answer({{"1"}});
    EXPECT_EQ(1, did());
    EXPECT_EQ(1, state().numbers["waiting"]);
    EXPECT_EQ(0, state().numbers["can_start"]);
    tell("start");
    EXPECT_EQ(0, did());
    EXPECT_TRUE(queries.empty());
}

// The one that chance gives stays the same, however often it is asked for: after a full
// inventory, and in a zone that has just come up again.
TEST_F(QuestsTest, ChanceDrawsOnce) {
    std::map<std::string, int> drawn;
    for (int taken = 1; taken <= 60; ++taken) {
        std::string first;
        for (int attempt = 0; attempt < 3; ++attempt) {
            enter({{"10", "active", "4", "0", "5", "0", std::to_string(taken), "0", "3"}});
            room = attempt > 0;
            tell("finish");
            if (!room) {
                EXPECT_EQ(0, did());
                EXPECT_TRUE(queries.empty());
                room = true;
                tell("finish");
            }
            const std::string sql = asked();
            EXPECT_EQ(1, std::count(sql.begin(), sql.end(), '{')) << sql;
            if (first.empty()) {
                first = sql;
            }
            EXPECT_EQ(first, sql);
            answer({{"1 5"}});
            scripts().event(ScriptEvent("player_left_zone", kPlayer));
            tick();
        }
        ++drawn[first.substr(first.find("[{"))];
    }
    ASSERT_EQ(3u, drawn.size());
    for (const auto& each : drawn) EXPECT_GT(each.second, 8) << each.first;
}

// What belongs together comes together: a helmet and its suit.
TEST_F(QuestsTest, ABundleComesAsOne) {
    std::map<std::string, int> drawn;
    for (int taken = 1; taken <= 40; ++taken) {
        enter({{"10", "active", "6", "0", "5", "0", std::to_string(taken), "0", "5"}});
        tell("finish");
        const std::string sql = asked();
        EXPECT_EQ(2, std::count(sql.begin(), sql.end(), '{')) << sql;
        ++drawn[sql.substr(sql.find("[{"))];
        answer({{"1 5 6"}});
        scripts().event(ScriptEvent("player_left_zone", kPlayer));
        tick();
    }
    ASSERT_EQ(2u, drawn.size());
    for (const auto& each : drawn) {
        EXPECT_GT(each.second, 8) << each.first;
        const bool first = each.first.find("\"type\":11") != std::string::npos || each.first.find("11") != std::string::npos;
        EXPECT_EQ(first, each.first.find("12") != std::string::npos) << each.first;
        EXPECT_NE(first, each.first.find("13") != std::string::npos) << each.first;
        EXPECT_NE(first, each.first.find("14") != std::string::npos) << each.first;
    }
}

TEST_F(QuestsTest, ThePlayerChooses) {
    enter({{"10", "active", "5", "0", "5", "0", "1", "0", "4"}});
    tell("finish");                                     // without a choice
    EXPECT_EQ(0, did());
    EXPECT_TRUE(queries.empty());
    EXPECT_EQ("Active", state().strings["state"]);
    EXPECT_EQ(1u, dotnet_test::errors.size());
    dotnet_test::errors.clear();
    tell("choose", 22);
    EXPECT_NE(std::string::npos, asked().find("\\\"amount\\\":22")) << asked();
    EXPECT_NE(std::string::npos, asked().find("\\\"amount\\\":5}")) << asked();
    EXPECT_EQ(std::string::npos, asked().find("\\\"amount\\\":11")) << asked();
    answer({{"1"}});
    EXPECT_EQ(1, did());
}

// A series of jobs (data/script/quests/jobs.cs): the first giver has two, the second one.
class JobsTest : public QuestsTest {
protected:
    void SetUp() override {
        QuestsTest::SetUp();
        const auto quests = dotnet_test::called;
        dotnet_test::called = [this, quests] (const std::string& function, const DotNetValue* values, int32_t count, DotNetValue* answer) {
            quests(function, values, count, answer);
            if (function == "player_standing") {
                answer->integer = static_cast<uint64_t>(static_cast<int64_t>(standing));
            } else if (function == "object_parent") {
                answer->integer = values[0].integer == 777 ? kPlayer + 1 : 0;       // the thing, in his inventory
            } else if (function == "player_side") {
                answer->kind = DotNetValue::Text;
                answer->text = side;
            } else if (function == "player_on_leave") {
                answer->integer = onLeave;
            } else if (function == "player_has") {
                answer->integer = shows && values[2].integer == 42;
            } else if (function == "players" || function == "clear_ground") {
                answer->kind = DotNetValue::Text;
                answer->text = "";
            }
        };
        static const bool running = scripts().run("script/quests/jobs.cs");
        ASSERT_TRUE(running);
        tick();
        if (asked().find("quest_series") != std::string::npos) {
            answer({{"test", "jabba", "-1000", "500", "0", "0", "0", "home", "900", "done", kHere, "0", "0", "0", "0", "", "850", "1250", "", "0", "0"},
                    // only for rebels; its second giver is on another planet
                    {"war", "rebel", "0", "600", "0", "0", "0", "@war:return", "910", "done", kHere, "1", "5", "6", "0", "", "850", "1250", "", "0", "0"},
                    // people in a town, each by himself: the baker after the miner; their records can be cleared once
                    {"smith", "", "0", "0", "0", "0", "0", "@smith:return", "940", "done", kHere, "0", "0", "0", "1", "", "400", "1100", "records", "9", "0"},
                    {"miner", "", "0", "0", "0", "0", "0", "@miner:return", "940", "done", kHere, "0", "0", "0", "1", "", "400", "1100", "records", "9", "0"},
                    {"baker", "", "0", "0", "0", "0", "0", "@baker:return", "0", "done", kHere, "0", "0", "0", "1", "miner", "400", "1100", "", "0", "0"},
                    {"painter", "", "0", "0", "0", "0", "0", "@painter:return", "0", "done", kHere, "0", "0", "0", "0", "", "400", "1100", "", "0", "0"},
                    // many nobles, and many thugs, who all have the same jobs
                    {"nobles", "", "0", "0", "0", "0", "0", "", "0", "texts/noble:return", "0", "0", "0", "0", "0", "", "300", "800", "", "0", "1"},
                    {"thugs", "", "0", "0", "0", "0", "0", "", "0", "texts/thug:return", "0", "0", "0", "0", "0", "", "300", "800", "", "0", "1"}});
            answer({{"1", "test", "1", "901", "texts/one", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"}, {"2", "test", "2", "902", "texts/two", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"},
                    {"3", "war", "1", "911", "texts/three", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"}, {"4", "war", "2", "912", "texts/four", "99", "700", "0", "0", "0", "@war:return"},
                    {"5", "smith", "1", "921", "texts/smith", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"}, {"6", "miner", "1", "922", "texts/miner", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"},
                    {"7", "baker", "1", "923", "texts/baker", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"},
                    {"8", "painter", "1", "924", "texts/painter", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"},
                    {"9", "nobles", "1", "925", "texts/noble", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"}, {"10", "thugs", "1", "926", "texts/thug", "NULL", "NULL", "NULL", "NULL", "NULL", "NULL"}});
            // the painter wants to see something first
            ASSERT_NE(std::string::npos, asked().find("information_schema"));
            answer({{"1"}});
            ASSERT_NE(std::string::npos, asked().find("quest_giver_wants"));
            answer({{"8", "9", "42", "0"}});
            const auto job = [] (const char* name, const char* giver, const char* number, const char* kind, const char* brings, const char* page) {
                return std::vector<std::string>{name, giver, number, kind, "5", "", "0", "0", "0", "0", "", brings[0] == '0' ? "0" : "9", brings, "0", "0", "there", "0",
                                                "0", "0", "0", "", page, "0", "", "0", "NULL", "NULL"};
            };
            answer({job("job_1", "1", "1", "kill", "0", "0"), job("job_2", "1", "2", "take", "3015", "0"), job("job_3", "2", "1", "kill", "0", "0"),
                    job("war_1", "3", "1", "take", "3015", "20"), job("war_2", "4", "1", "kill", "0", "0"),
                    job("smith_1", "5", "1", "kill", "0", "0"), job("miner_1", "6", "1", "kill", "0", "0"), job("baker_1", "7", "1", "kill", "0", "0"),
                    job("painter_1", "8", "1", "kill", "0", "0"), job("noble_1", "9", "1", "kill", "0", "0"), job("noble_2", "9", "2", "take", "3015", "20"),
                    job("thug_1", "10", "1", "kill", "0", "0")});
            answer({{"test", "501", "1", "@warning", "0", "0", "0", "500", "0", "0", ""}, {"war", "601", "0", "@members", "0", "0", "0", "600", "1", "1", ""}});
        }
    }

    int64_t greeting(uint64_t conversation) {
        int64_t page = -1;
        scripts().ask(ScriptQuestion::Greeting, {4711, kPlayer, conversation}, page);
        return page;
    }

    void TearDown() override {
        EXPECT_TRUE(dotnet_test::errors.empty()) << dotnet_test::errors.front();
        QuestsTest::TearDown();
    }

    static std::vector<std::string> quest(const char* id, const char* state, const char* step) {
        const std::string done = std::string(state) == "done" ? "1" : "0";
        return {id, state, step, "0", "5", "0", "1", done, "0"};
    }

    int64_t answered(uint64_t conversation, int64_t what, int64_t page) {
        int64_t next = page;
        scripts().ask(ScriptQuestion::Answered, {4711, kPlayer, conversation, static_cast<uint64_t>(what), static_cast<uint64_t>(page)}, next);
        return next;
    }

    // One of those who have a number in persistent_npcs.
    int64_t asks(ScriptQuestion question, uint64_t npc, uint64_t conversation, uint64_t what = 0, uint64_t to = 0) {
        int64_t page = static_cast<int64_t>(to);
        scripts().ask(question, {47513000000 + npc, kPlayer, conversation, what, to}, page);
        return page;
    }

    int standing = 0;
    const char* side = "neutral";
    bool onLeave = false;
    bool shows = false;                         // he has with him what the painter wants to see
};

TEST_F(JobsTest, SomeWantToSeeAThingFirst) {
    enter();
    EXPECT_EQ(7 + 1, greeting(924));
    EXPECT_EQ(0, answered(924, 47, 2));
    shows = true;
    EXPECT_EQ(1, greeting(924));
    scripts().event(ScriptEvent("player_left_zone", kPlayer));
    // who is on the job has shown it
    shows = false;
    enter({quest("22", "active", "1")});
    EXPECT_EQ(5, greeting(924));
}

TEST_F(JobsTest, OneGiverAfterTheOther) {
    enter();
    EXPECT_EQ(1, greeting(901));            // the first job's offer
    EXPECT_EQ(7 + 1, greeting(902));        // not yet
    EXPECT_EQ(1, greeting(900));            // the record keeper: nothing done
    standing = -1001;
    EXPECT_EQ(14 + 3, greeting(901));       // he doesn't deal with him
    standing = -1000;

    enter({quest("12", "done", "2"), quest("13", "active", "1")});
    EXPECT_EQ(7 + 5, greeting(901));        // still at it
    EXPECT_EQ(7 + 1, greeting(902));
    EXPECT_EQ(2, greeting(900));

    enter({quest("12", "done", "2"), quest("13", "done", "2")});
    EXPECT_EQ(14 + 2, greeting(901));       // go and see the next
    EXPECT_EQ(1, greeting(902));

    enter({quest("12", "done", "2"), quest("13", "done", "2"), quest("14", "done", "2")});
    EXPECT_EQ(7 + 2, greeting(902));
}

TEST_F(JobsTest, OnlyWhoTakesPartInTheWar) {
    enter();
    EXPECT_EQ(7 + 7, greeting(911));        // nobody's side
    EXPECT_EQ(6, greeting(910));
    side = "imperial";
    EXPECT_EQ(7 + 7, greeting(911));
    side = "rebel";
    EXPECT_EQ(1, greeting(911));
    EXPECT_EQ(1, greeting(910));
    onLeave = true;
    EXPECT_EQ(7 + 7, greeting(911));
    EXPECT_EQ(1, greeting(901));            // where everybody gets work
}

TEST_F(JobsTest, GiversOnOtherPlanets) {
    side = "rebel";
    enter({quest("15", "active", "2")});
    EXPECT_EQ(20, greeting(911));           // a page of this job's own: where is it?
    EXPECT_EQ(5, greeting(910));            // begun, not through
    EXPECT_NE(7 + 1, greeting(912));        // he isn't here: nobody speaks for him
    enter({quest("15", "done", "2"), quest("16", "active", "1")});
    EXPECT_EQ(7 + 2, greeting(911));        // go and see the next
    EXPECT_EQ(5, greeting(910));
    enter({quest("15", "done", "2"), quest("16", "done", "2")});
    EXPECT_EQ(2, greeting(910));
}

// Whoever works for somebody in a town has to leave him before another one has work for him.
TEST_F(JobsTest, OneEmployerAtATime) {
    enter({quest("17", "active", "1")});
    EXPECT_EQ(5, greeting(921));            // still at it
    EXPECT_EQ(7 + 4, greeting(922));        // he works for the smith
    EXPECT_EQ(7 + 1, greeting(923));        // first the miner's
    EXPECT_EQ(1, greeting(901));            // a theme park doesn't mind
    EXPECT_EQ(1, answered(922, 50, 1));     // he leaves the smith
    EXPECT_NE(std::string::npos, asked().find("(8589934593, 17, 1")) << asked();
    answer({{"1"}});
    EXPECT_EQ(1, greeting(922));
    EXPECT_EQ(1, greeting(921));

    enter({quest("12", "active", "1")});
    EXPECT_EQ(1, greeting(921));            // nor do they mind a theme park
    enter({quest("18", "done", "2")});
    EXPECT_EQ(1, greeting(921));
    EXPECT_EQ(7 + 2, greeting(922));        // he has no more
    EXPECT_EQ(1, greeting(923));
}

TEST_F(JobsTest, RecordsAreClearedOnce) {
    enter();
    EXPECT_EQ(1, greeting(940));            // nothing to clear
    enter({quest("17", "done", "2")});
    EXPECT_EQ(2, greeting(940));
    enter({quest("17", "done", "2"), quest("20", "done", "1")});
    EXPECT_EQ(9, greeting(940));            // he has decided
}

TEST_F(JobsTest, HasToBringWhatItWasAbout) {
    enter({quest("12", "done", "2"), quest("13", "active", "2")});
    EXPECT_EQ(14 + 6, greeting(901));       // where is it?
    EXPECT_TRUE(queries.empty());
    enter({quest("12", "done", "2"), quest("13", "active", "2")}, {{"13", "4294967999", "1"}});
    EXPECT_EQ(14 + 6, greeting(901));       // somewhere else
}

TEST_F(JobsTest, AFailureIsHeardOfOnce) {
    enter({quest("12", "active", "3")});
    EXPECT_EQ(6, greeting(901));
    EXPECT_NE(std::string::npos, asked().find("'failed'")) << asked();
    answer({{"1"}});
    EXPECT_EQ(1, greeting(901));            // and he offers it again
}

// Many people have the same jobs: each time another one, and only to him who gave it does one come back.
TEST_F(JobsTest, OneOfMany) {
    enter();
    const int64_t first = asks(ScriptQuestion::Greeting, 7, 925);
    EXPECT_TRUE(first == 1 || first == 7 + 1) << first;
    EXPECT_EQ(8 + 1 - first, asks(ScriptQuestion::Greeting, 7, 925));       // not the same one again
    EXPECT_EQ(1, asks(ScriptQuestion::Greeting, 9, 926));
    EXPECT_EQ(1, asks(ScriptQuestion::Greeting, 9, 926));                   // he has only the one
    EXPECT_EQ(0, asks(ScriptQuestion::Answered, 8, 926, 47, 2));            // that was another one
    EXPECT_EQ(6, asks(ScriptQuestion::Answered, 9, 926, 47, 2));            // there is no place for it just now
    EXPECT_TRUE(queries.empty());

    enter({quest("24", "active", "1")}, {{"24", "3", "7"}});
    EXPECT_EQ(7 + 5, asks(ScriptQuestion::Greeting, 7, 925));               // still at it
    EXPECT_EQ(14 + 1, asks(ScriptQuestion::Greeting, 8, 925));              // another noble
    EXPECT_EQ(7 + 1, asks(ScriptQuestion::Greeting, 9, 926));               // works for somebody else
    EXPECT_EQ(1, greeting(901));                                            // where everybody gets work
    enter({quest("24", "active", "2")}, {{"24", "3", "7"}});
    EXPECT_EQ(20, asks(ScriptQuestion::Greeting, 7, 925));                  // where is it?
    EXPECT_EQ(14 + 1, asks(ScriptQuestion::Greeting, 8, 925));
    enter({quest("24", "active", "2")});
    EXPECT_EQ(20, asks(ScriptQuestion::Greeting, 8, 925));                  // nobody knows any more who it was: everyone will do
    EXPECT_EQ(3, asks(ScriptQuestion::Answered, 8, 925, 48, 3));            // he lets it be
    EXPECT_NE(std::string::npos, asked().find("'abandoned'")) << asked();
    answer({{"1"}});
}

}
