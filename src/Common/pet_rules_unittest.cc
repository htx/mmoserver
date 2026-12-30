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

#include "Common/PetRules.h"

namespace {

using namespace common;

// as in migration 351
PetSettings rules()
{
	PetSettings all;
	for (const auto& value : std::map<std::string, double>({{"tame_peaceful", 45}, {"tame_aggressive", 15}, {"tame_per_level", 2}, {"tame_most", 95},
		{"tame_least", 15}, {"train_least", 50}, {"others_level", 10}, {"others_stored", 2}, {"kill_experience", 20}, {"kill_experience_small", 10},
		{"kill_small_level", 16}}))
	{
		all.set(value.first, value.second);
	}
	return all;
}

const PetKeeper kNobody = {false, 0, 0, 0, 0, 0};
const PetKeeper kNovice = {true, 12, 5, 0, 1, 4};
const PetKeeper kMaster = {true, 70, 90, 50, 3, 27};

const double kHours = 12;
const int64_t kDay = 86400;

int stepsAt(const PetCycles& cycles, int64_t seconds) { return cycles.steps(PetCycles::cycleAt(0, seconds, kHours)); }

TEST(PetRules, GrowsATenthForEachCycleWithItsOwner)
{
	PetCycles pet;
	EXPECT_EQ(0, stepsAt(pet, 0));
	EXPECT_EQ(3, PetLevel(30, 0));
	EXPECT_EQ(0, stepsAt(pet, kDay / 2 - 1));
	// The first is over: he was there when he tamed it, wherever he is now.
	EXPECT_EQ(1, stepsAt(pet, kDay / 2));
	EXPECT_EQ(6, PetLevel(30, 1));
	// He doesn't come for a week: nothing more, and it doesn't shrink.
	EXPECT_EQ(1, stepsAt(pet, 7 * kDay));
	// Back in cycle 14: it counts once that is over, whether he stays or not.
	EXPECT_TRUE(pet.attend(14));
	EXPECT_FALSE(pet.attend(14));
	EXPECT_EQ(1, stepsAt(pet, 7 * kDay));
	EXPECT_EQ(2, stepsAt(pet, 7 * kDay + kDay / 2));
	EXPECT_EQ(2, stepsAt(pet, 30 * kDay));
}

TEST(PetRules, OnlineAcrossTheChangeCountsForBoth)
{
	PetCycles pet;
	for (int64_t t = kDay / 2 - 600; t <= kDay / 2 + 600; t += 60)
	{
		pet.attend(PetCycles::cycleAt(0, t, kHours));
	}
	EXPECT_EQ(2, pet.attended);
	EXPECT_EQ(2, stepsAt(pet, kDay));
}

TEST(PetRules, GrownAfterFourAndAHalfDays)
{
	PetCycles pet;
	for (int64_t t = 0; t <= 20 * kDay; t += 3600)
	{
		pet.attend(PetCycles::cycleAt(0, t, kHours));
		const int whole = static_cast<int>(t / (kDay / 2));
		EXPECT_EQ(std::min(9, whole), stepsAt(pet, t)) << t;
	}
	EXPECT_EQ(30, PetLevel(30, 9));
	EXPECT_DOUBLE_EQ(9000, PetGrown(9000, 9));
	EXPECT_EQ(1, PetLevel(4, 0));
}

TEST(PetRules, Sizes)
{
	EXPECT_NEAR(0.4, PetSize(1, 0.4, 0), 1e-9);
	EXPECT_NEAR(1.0, PetSize(1, 0.4, 9), 1e-9);
	// A kaadu carries somebody from 0.8 on: at 70% of its growth. "50 to 75% of its total adult growth"
	EXPECT_LT(PetSize(1, 0.4, 5), 0.8);
	EXPECT_GE(PetSize(1, 0.4, 6), 0.8 - 1e-9);
	// Giant carrion spats at once, and at 41% it has to be decided.
	EXPECT_GE(PetSize(2.8, 0.4, 0), 0.8);
	for (int steps = 0; steps < 10; ++steps)
	{
		EXPECT_EQ(steps == 3, PetOutgrowsSaddle(2.8, 0.4, steps, 0.8, 1.8)) << steps;
		EXPECT_FALSE(PetOutgrowsSaddle(1.0, 0.4, steps, 0.8, 1.8));
	}
}

TEST(PetRules, WhoTamesWhat)
{
	const PetSettings r = rules();
	EXPECT_TRUE(CanTame(r, kNovice, false, 1, 12));
	EXPECT_FALSE(CanTame(r, kNobody, false, 1, 5));
	EXPECT_FALSE(CanTame(r, kNovice, true, 1, 5));		// no skill for vicious ones: 15 - 10
	// "+70 and taming wild creatures +10 tries to tame a CL 70 creature, then they would fail"
	EXPECT_FALSE(CanTame(r, {true, 70, 10, 0, 3, 27}, false, 7, 70));
	EXPECT_TRUE(CanTame(r, kMaster, true, 5, 50));
	EXPECT_FALSE(CanTame(r, kMaster, true, 5, 51));
	EXPECT_DOUBLE_EQ(95, TameChance(r, false, 90, 3));
	EXPECT_DOUBLE_EQ(50, TrainChance(r, false, 5, 12));
}

TEST(PetRules, WhoControlsWhat)
{
	const PetSettings r = rules();
	EXPECT_TRUE(CanControl(r, kNobody, false, 10, 10));
	EXPECT_FALSE(CanControl(r, kNobody, false, 11, 11));
	EXPECT_FALSE(CanControl(r, kNobody, true, 3, 3));
	EXPECT_TRUE(CanControl(r, kNovice, false, 12, 12));
	EXPECT_FALSE(CanControl(r, kNovice, false, 13, 13));
	EXPECT_FALSE(CanControl(r, kMaster, false, 71, 71));
	EXPECT_EQ(1, PetsCalled(kNobody));
	EXPECT_EQ(3, PetsCalled(kMaster));
	EXPECT_EQ(2, PetsStored(r, kNobody));
	EXPECT_EQ(29, PetsStored(r, kMaster));
}

// The swganh wiki's table: against level 80, 1360 at level 22 and 20 less for each level more.
TEST(PetRules, Experience)
{
	const PetSettings r = rules();
	for (int level = 22; level <= 70; ++level)
	{
		EXPECT_EQ(1360 - 20 * (level - 22), PetKillExperience(r, level, level, 80, 1));
	}
	EXPECT_EQ(1, PetKillExperience(r, 50, 50, 25, 1));
	// "A baby gurreck will be considered to be level 25 minimum"
	EXPECT_EQ(1, PetKillExperience(r, 5, 50, 12, 1));
	EXPECT_EQ(20, PetKillExperience(r, 5, 50, 16, 1));
	EXPECT_EQ(680, PetKillExperience(r, 22, 22, 80, 2));
	// "A cl 25 creature at adulthood would yield 155 experience per taming"
	EXPECT_EQ(155, PetTeachingExperience(25));
}

}
