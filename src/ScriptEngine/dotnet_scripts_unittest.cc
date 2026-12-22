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

// C# scripts through the real runtime: testdata/csharp/tests.cs, built to
// dotnet/test/scripts by src/Scripting/CMakeLists.txt.

#include <chrono>
#include <filesystem>
#include <string>
#include <thread>
#include <vector>

#include <gtest/gtest.h>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"
#include "ScriptEngine/testdata/dotnet_test.h"

namespace fs = std::filesystem;

namespace {

using dotnet_test::directory;
using dotnet_test::errors;
using dotnet_test::messages;
using dotnet_test::raised;
using dotnet_test::scripts;

uint64_t now = 1000;

class DotNetScriptsTest : public ::testing::Test {
protected:
    void SetUp() override {
        if (!dotnet_test::ready()) {
            FAIL() << "the test scripts are not there: build csharp_test_scripts";
        }
        raised.clear();
        messages.clear();
        errors.clear();
    }

    static int count(const std::string& name) {
        int found = 0;
        for (const ScriptEvent& event : raised) found += event.name == name;
        return found;
    }

    static void tick(uint64_t ms) {
        now += ms;
        scripts().tick(now);
    }
};

TEST_F(DotNetScriptsTest, FindsAScriptByItsPath) {
    EXPECT_FALSE(scripts().run("script/test/nothing.cs"));
    EXPECT_TRUE(scripts().run("script/test/delay.cs"));
    EXPECT_EQ(1, count("started"));
}

TEST_F(DotNetScriptsTest, DelaysFollowTheTick) {
    tick(0);
    ASSERT_TRUE(scripts().run("script/test/delay.cs"));
    tick(499);
    const int before = count("first");
    tick(1);
    EXPECT_EQ(before + 1, count("first"));
    const int second = count("second");
    tick(499);
    tick(1);
    EXPECT_LT(second, count("second"));
    EXPECT_TRUE(errors.empty());
}

TEST_F(DotNetScriptsTest, WaitsForAnEventAboutItsSubject) {
    const uint64_t creature = 0xFEDCBA9876543210;       // more than a double holds
    tick(0);
    ASSERT_TRUE(scripts().run("script/test/wait.cs"));
    scripts().event(ScriptEvent("creature_died", creature + 1));
    scripts().event(ScriptEvent("creature_died", creature, 7).set("weight", 2.5).set("name", std::string("Gr\xc3\xb6\xc3\x9f" "e")));
    EXPECT_EQ(0, count("waited"));      // the second wait is not for the same event
    tick(9999);
    EXPECT_EQ(0, count("waited"));
    tick(1);
    ASSERT_EQ(1, count("waited"));
    const ScriptEvent& waited = raised.back();
    EXPECT_EQ(creature, waited.subject);
    EXPECT_EQ(7u, waited.source);
    EXPECT_EQ("never", waited.strings.at("again"));
    EXPECT_EQ("Gr\xc3\xb6\xc3\x9f" "e", waited.strings.at("name"));
    EXPECT_DOUBLE_EQ(5.0, waited.numbers.at("double"));
}

TEST_F(DotNetScriptsTest, AFailingHandlerLeavesTheOthers) {
    tick(0);
    ASSERT_TRUE(scripts().run("script/test/listen.cs"));
    scripts().event(ScriptEvent("bang", 3));
    ASSERT_EQ(1u, errors.size());
    EXPECT_NE(std::string::npos, errors[0].find("on purpose"));
    EXPECT_NE(std::string::npos, errors[0].find("tests.cs:line"));
    EXPECT_EQ(1, count("heard"));
    EXPECT_EQ(1, count("heard_once"));
    EXPECT_EQ(0, count("heard_late"));
    scripts().event(ScriptEvent("bang", 3));
    EXPECT_EQ(2, count("heard"));
    EXPECT_EQ(1, count("heard_once"));
    tick(100);
    EXPECT_EQ(2, count("heard_late"));
}

TEST_F(DotNetScriptsTest, ComesBackToTheZonesThread) {
    ASSERT_TRUE(scripts().run("script/test/thread.cs"));
    for (int i = 0; i < 200 && count("refused") == 0; ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
        tick(1);
    }
    ASSERT_EQ(1u, messages.size());
    EXPECT_EQ("tatooine 8: 5050 \xc3\xa4", messages[0]);
    EXPECT_EQ(1, count("refused"));
}

TEST_F(DotNetScriptsTest, TakesOverANewVersion) {
    ASSERT_TRUE(scripts().run("script/test/stop.cs"));
    EXPECT_EQ(1, count("up"));
    const fs::path file = directory() / "scripts" / "Scripts.dll";
    fs::last_write_time(file, fs::last_write_time(file) + std::chrono::seconds(2));
    tick(1000);
    EXPECT_EQ(0, count("down"));        // it may still be being written
    tick(1000);
    EXPECT_EQ(1, count("down"));
    EXPECT_EQ(2, count("up"));
    tick(1000);
    tick(1000);
    EXPECT_EQ(2, count("up"));
}

}
