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

#include <gtest/gtest.h>

#include "Common/ScoutRules.h"

namespace {

using namespace common;

// as in migration 203
ScoutSettings rules()
{
    ScoutSettings all;
    for (const auto& value : std::map<std::string, double>({
             {"hide_range", 64}, {"hide_base", 50}, {"hide_level_max", 122}, {"hide_most", 95}, {"conceal_most", 98},
             {"conceal_bonus", 3}, {"conceal_other", 10}, {"hide_prone", 25}, {"hide_kneeling", 10}, {"hide_running", 10},
             {"hide_near", 20}, {"mask_seconds_point", 6}, {"conceal_seconds", 300}, {"conceal_seconds_point", 12},
             {"hide_wait", 70}, {"hide_wait_point", .5}, {"hide_wait_least", 5}, {"mask_experience", 3},
             {"conceal_experience", 2}, {"creature_experience_most", 2000}, {"trap_level", 20}, {"trap_chance", 50},
             {"trap_chance_level", 2}, {"trap_most", 95}, {"camp_visitor", 1}, {"camp_basic_rating", .65}, {"camp_faster", 1},
             {"camp_away", 120}}))
    {
        all.set(value.first, value.second);
    }
    return all;
}

HideLook look(double skill, int level, double metres = 64)
{
    HideLook look;
    look.skill = skill;
    look.level = level;
    look.metres = metres;
    return look;
}

TEST(ScoutRulesTest, WithoutSettingsNothingHides) {
    EXPECT_TRUE(ScoutSettings().empty());
    EXPECT_EQ(0, ScoutSettings()["hide_base"]);
    EXPECT_EQ(0, HideChance(ScoutSettings(), look(100, 5)));
    EXPECT_FALSE(rules().empty());
}

TEST(ScoutRulesTest, LevelAndSkillDecideWhoIsNoticed) {
    const ScoutSettings r = rules();
    EXPECT_EQ(95, HideChance(r, look(100, 25)));
    EXPECT_EQ(60, HideChance(r, look(100, 90)));
    EXPECT_EQ(28, HideChance(r, look(100, 122)));
    EXPECT_EQ(0, HideChance(r, look(125, 123)));
    EXPECT_EQ(60, HideChance(r, look(20, 10)));
    EXPECT_EQ(0, HideChance(r, look(20, 90)));
}

TEST(ScoutRulesTest, MovingAndNearness) {
    const ScoutSettings r = rules();
    HideLook how = look(70, 60);
    how.runs = true;
    EXPECT_EQ(50, HideChance(r, how));
    how.kneeling = true;
    EXPECT_EQ(70, HideChance(r, how));
    how.prone = true;
    EXPECT_EQ(85, HideChance(r, how));
    EXPECT_EQ(50, HideChance(r, look(70, 60, 32)));
    EXPECT_EQ(40, HideChance(r, look(70, 60, 0)));
    EXPECT_EQ(60, HideChance(r, look(70, 60, 100)));
}

TEST(ScoutRulesTest, CamouflageIsALittleBetterAndLessForOthers) {
    const ScoutSettings r = rules();
    HideLook how = look(100, 80);
    how.camouflage = true;
    EXPECT_EQ(73, HideChance(r, how));
    how.byOther = true;
    EXPECT_EQ(63, HideChance(r, how));
    how.level = 5;
    EXPECT_EQ(98, HideChance(r, how));
}

TEST(ScoutRulesTest, HowLongAndHowSoonAgain) {
    const ScoutSettings r = rules();
    EXPECT_EQ(600, HideSeconds(r, false, 100));
    EXPECT_EQ(420, HideSeconds(r, false, 70));
    EXPECT_EQ(1500, HideSeconds(r, true, 100));
    EXPECT_EQ(780, HideSeconds(r, true, 40));
    EXPECT_EQ(60, HideWait(r, 20));
    EXPECT_EQ(20, HideWait(r, 100));
    EXPECT_EQ(5, HideWait(r, 200));
    EXPECT_EQ(75, HideExperience(r, false, 25));
    EXPECT_EQ(50, HideExperience(r, true, 25));
}

TEST(ScoutRulesTest, Directions) {
    EXPECT_STREQ("north", CompassDirection(0, 10));
    EXPECT_STREQ("northeast", CompassDirection(10, 10));
    EXPECT_STREQ("east", CompassDirection(10, 1));
    EXPECT_STREQ("south", CompassDirection(0, -10));
    EXPECT_STREQ("south", CompassDirection(-1, -10));
    EXPECT_STREQ("west", CompassDirection(-10, 0));
    EXPECT_STREQ("northwest", CompassDirection(-10, 11));
    EXPECT_STREQ("north", CompassDirection(-1, 10));
    EXPECT_STREQ("north", CompassDirection(0, 0));
}

TEST(ScoutRulesTest, NamesOfKeys) {
    EXPECT_EQ("a flesh eating chuba", NameFromKey("flesh_eating_chuba"));
    EXPECT_EQ("an ancient krayt dragon", NameFromKey("ancient_krayt_dragon"));
    EXPECT_EQ("", NameFromKey(""));
}

TEST(ScoutRulesTest, TrapsReachAsHighAsTheSkill) {
    const ScoutSettings r = rules();
    EXPECT_EQ(95, TrapChance(r, 5, 2));
    EXPECT_EQ(80, TrapChance(r, 5, 10));
    EXPECT_EQ(50, TrapChance(r, 5, 25));
    EXPECT_EQ(0, TrapChance(r, 5, 26));
    EXPECT_EQ(95, TrapChance(r, 100, 95));
    EXPECT_EQ(50, TrapChance(r, 100, 120));
    EXPECT_EQ(0, TrapChance(r, 100, 121));
}

TEST(ScoutRulesTest, HowLongATrapHoldsAndWhatItLeaves) {
    const ScoutSettings r = rules();
    TrapType mesh;
    mesh.seconds = 30;
    EXPECT_EQ(30, TrapHolds(r, mesh, 95, 1));
    EXPECT_NEAR(15, TrapHolds(r, mesh, 95, .5), .001);
    EXPECT_NEAR(15.79, TrapHolds(r, mesh, 50, 1), .01);
    EXPECT_EQ(1, TrapHolds(r, mesh, 95, 0));
    EXPECT_EQ(900, TrapDamage(900, 1000));
    EXPECT_EQ(99, TrapDamage(900, 100));
    EXPECT_EQ(0, TrapDamage(900, 1));
    EXPECT_EQ(0, TrapDamage(900, 0));
}

TEST(ScoutRulesTest, WhatACampBrings) {
    const ScoutSettings r = rules();
    EXPECT_EQ(0, CampExperience(r, .65, 0));
    EXPECT_EQ(1, CampExperience(r, .65, 1));
    EXPECT_EQ(4, CampExperience(r, .65, 4));
    EXPECT_NEAR(1.35, CampExperience(r, 1, 1), .001);
    // away for as long as he was there, two minutes at the most
    EXPECT_EQ(0u, CampMayBeAway(r, 0));
    EXPECT_EQ(30000u, CampMayBeAway(r, 30000));
    EXPECT_EQ(120000u, CampMayBeAway(r, 600000));
}

TEST(ScoutRulesTest, WhatACreatureIsWorth) {
    const ScoutSettings r = rules();
    EXPECT_EQ(0, CreatureExperience(r, 0));
    EXPECT_EQ(7, CreatureExperience(r, 1));
    EXPECT_EQ(34, CreatureExperience(r, 5));
    EXPECT_EQ(206, CreatureExperience(r, 20));
    EXPECT_EQ(371, CreatureExperience(r, 30));
    EXPECT_EQ(956, CreatureExperience(r, 57));
    EXPECT_EQ(2000, CreatureExperience(r, 95));
    EXPECT_EQ(2000, CreatureExperience(r, 300));
    for (int level = 1; level < 300; ++level)
    {
        EXPECT_LE(CreatureExperience(r, level), CreatureExperience(r, level + 1)) << level;
    }
}

}  // namespace
