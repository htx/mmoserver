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

ScoutSettings harvest(double byLevel)
{
    ScoutSettings all = rules();
    all.set("harvest_least", 6);
    all.set("harvest_best", 16);
    all.set("harvest_scrawny", 9);
    all.set("harvest_fat", 13.5);
    all.set("harvest_by_level", byLevel);
    return all;
}

TEST(ScoutRulesTest, HarvestByTheCreaturesTable) {
    HarvestPlace place;
    place.quantity = 100;
    place.richness = .525;      // 11.25 percent: the middle
    EXPECT_EQ(100, HarvestOf(harvest(0), place).amount);
    EXPECT_EQ(BodyQuality::Medium, HarvestOf(harvest(0), place).quality);
    place.skill = 50;
    place.groupBonus = 20;
    EXPECT_EQ(180, HarvestOf(harvest(0), place).amount);
    place.richness = 0;
    EXPECT_EQ(96, HarvestOf(harvest(0), place).amount);
    EXPECT_EQ(BodyQuality::Scrawny, HarvestOf(harvest(0), place).quality);
    place.richness = 1;
    EXPECT_EQ(BodyQuality::Fat, HarvestOf(harvest(0), place).quality);
    place.indoors = true;
    EXPECT_EQ(1, HarvestOf(harvest(0), place).amount);
    // without the numbers for the place: the table's
    HarvestPlace plain;
    plain.quantity = 40;
    plain.skill = 25;
    EXPECT_EQ(50, HarvestOf(rules(), plain).amount);
}

TEST(ScoutRulesTest, HarvestByLevel) {
    // players' example: level 30 and 45 points are 48 units at 9 percent and 72 at 13.5
    HarvestPlace place;
    place.level = 30;
    place.skill = 45;
    place.richness = .3;
    EXPECT_EQ(48, HarvestOf(harvest(1), place).amount);
    place.richness = .75;
    EXPECT_EQ(72, HarvestOf(harvest(1), place).amount);
    place.level = 1;
    place.richness = 0;
    EXPECT_EQ(1, HarvestOf(harvest(1), place).amount);
}

TEST(ScoutRulesTest, HarvestWhatIsMore) {
    // a herd animal is worth what its table says, a predator with little in it what its level says
    HarvestPlace place;
    place.richness = .525;
    place.level = 5;
    place.quantity = 120;
    EXPECT_EQ(120, HarvestOf(harvest(2), place).amount);
    place.level = 30;
    place.quantity = 4;
    EXPECT_EQ(HarvestOf(harvest(1), place).amount, HarvestOf(harvest(2), place).amount);
    EXPECT_LT(30, HarvestOf(harvest(2), place).amount);
}

TEST(ScoutRulesTest, Foraging) {
    EXPECT_NEAR(26.2, ForageChance(5, false), .1);
    EXPECT_NEAR(13.1, ForageChance(5, true), .1);
    EXPECT_NEAR(65, ForageChance(100, false), .1);
    ScoutSettings r;
    for (const auto& value : std::map<std::string, double>({{"forage_two", 25}, {"forage_three", 50}, {"forage_two_poor", 1},
             {"forage_three_poor", 1}, {"forage_two_rich", 4}, {"forage_three_rich", 3}}))
    {
        r.set(value.first, value.second);
    }
    EXPECT_EQ(1, ForagedThings(r, 24, true, 0));
    EXPECT_EQ(2, ForagedThings(r, 25, true, 0));
    EXPECT_EQ(1, ForagedThings(r, 25, true, 4));
    EXPECT_EQ(3, ForagedThings(r, 50, true, 2.9));
    EXPECT_EQ(2, ForagedThings(r, 50, true, 3));
    EXPECT_EQ(1, ForagedThings(r, 50, true, 7));
    EXPECT_EQ(3, ForagedThings(r, 100, false, .5));
    EXPECT_EQ(1, ForagedThings(r, 100, false, 2));
}

}  // namespace
