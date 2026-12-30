/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#include "Common/BountyRules.h"

#include <map>

#include <gtest/gtest.h>

using namespace common;

namespace {
BountySettings Usual()
{
	BountySettings rules;
	for (const auto& one : std::map<std::string, double>{ {"offer_spread", 0}, {"pay_spread", 10}, {"experience", 2}, {"find_10", 420}, {"find_50", 240}, {"find_80", 120},
			{"find_90", 90}, {"find_least", 30}, {"track_40", 120}, {"track_70", 70}, {"track_80", 22}, {"track_least", 10}, {"time_spread", 0},
			{"quality_helps", 20}, {"tracks_most", 32}, {"hide_most", 550}, {"hide_least", 50} })
	{
		rules.set(one.first, one.second);
	}
	return rules;
}

std::vector<BountyLevel> Levels()
{
	std::vector<BountyLevel> levels(3);
	levels[1].boxes = 1; levels[1].tier = 2;
	levels[2].boxes = 3; levels[2].tier = 3;
	levels[0].levelLeast = 5; levels[0].levelMost = 15; levels[0].payLeast = 3000; levels[0].payMost = 8000;
	return levels;
}
}

TEST(BountyRulesTests, TheRowIsTheHighestHeHasTheBoxesFor)
{
	const std::vector<BountyLevel> levels = Levels();
	EXPECT_EQ(1, BountyLevelFor(levels, 0)->tier);
	EXPECT_EQ(2, BountyLevelFor(levels, 2)->tier);
	EXPECT_EQ(3, BountyLevelFor(levels, 5)->tier);
	EXPECT_EQ(NULL, BountyLevelFor(std::vector<BountyLevel>(), 5));
}

TEST(BountyRulesTests, OffersGoWithTheWeaponAndThePets)
{
	EXPECT_DOUBLE_EQ(0, HunterStrength(5, 0));
	EXPECT_DOUBLE_EQ(1, HunterStrength(25, 0));
	EXPECT_DOUBLE_EQ(1, HunterStrength(20, 30));
	EXPECT_DOUBLE_EQ(0.5, HunterStrength(5, 10));

	const std::vector<BountyLevel> levels = Levels();
	const BountyOffer least = OfferBounty(levels[0], Usual(), 0, 0.5, 0.5);
	EXPECT_EQ(5, least.level);
	EXPECT_EQ(3000, least.pay);
	const BountyOffer most = OfferBounty(levels[0], Usual(), 1, 0.5, 1);
	EXPECT_EQ(15, most.level);
	EXPECT_EQ(8000, most.pay);			// never more, whatever the dice
	EXPECT_EQ(160, BountyExperience(Usual(), 8000));
}

TEST(BountyRulesTests, DroidsAreAsFastAsTheWikiHasThem)
{
	const BountySettings rules = Usual();
	EXPECT_DOUBLE_EQ(420, FindSeconds(rules, 10, 0.5));
	EXPECT_DOUBLE_EQ(240, FindSeconds(rules, 50, 0.5));
	EXPECT_DOUBLE_EQ(120, FindSeconds(rules, 80, 0.5));
	EXPECT_DOUBLE_EQ(90, FindSeconds(rules, 90, 0.5));
	EXPECT_DOUBLE_EQ(330, FindSeconds(rules, 30, 0.5));
	EXPECT_DOUBLE_EQ(30, FindSeconds(rules, 115, 0.5));		// attachments: further, but not to nothing
	EXPECT_DOUBLE_EQ(420, FindSeconds(rules, 0, 0.5));
	EXPECT_DOUBLE_EQ(120, TrackSeconds(rules, 40, 0.5));
	EXPECT_DOUBLE_EQ(70, TrackSeconds(rules, 70, 0.5));
	EXPECT_DOUBLE_EQ(22, TrackSeconds(rules, 80, 0.5));
	EXPECT_DOUBLE_EQ(10, TrackSeconds(rules, 100, 0.5));
	EXPECT_DOUBLE_EQ(120, TrackSeconds(rules, 0, 0.5));
}

TEST(BountyRulesTests, DroidsGetLostLessOftenWithPrecisionAndQuality)
{
	const BountySettings rules = Usual();
	EXPECT_NEAR(53.3, DroidLossChance(rules, 70, 0), 0.1);
	EXPECT_NEAR(20, DroidLossChance(rules, 120, 0), 0.1);
	EXPECT_NEAR(13.3, DroidLossChance(rules, 130, 0), 0.1);
	EXPECT_NEAR(16, DroidLossChance(rules, 120, 100), 0.1);
	EXPECT_DOUBLE_EQ(5, DroidLossChance(rules, 200, 0));
	EXPECT_DOUBLE_EQ(95, DroidLossChance(rules, 0, 0));
	EXPECT_EQ(12, DroidTracks(rules, 12));
	EXPECT_EQ(32, DroidTracks(rules, 40));
}

TEST(BountyRulesTests, TheBetterTheTrackingTheNearerItStands)
{
	EXPECT_DOUBLE_EQ(275, HidingRadius(Usual(), 0));
	EXPECT_DOUBLE_EQ(150, HidingRadius(Usual(), 50));
	EXPECT_DOUBLE_EQ(25, HidingRadius(Usual(), 100));
	EXPECT_DOUBLE_EQ(25, HidingRadius(Usual(), 130));
}

TEST(BountyRulesTests, AMarkJumpsAndThenWalksStraightToATown)
{
	MarkWay way;
	way.fromX = 100;
	EXPECT_DOUBLE_EQ(100, MarkAt(way, 180, 1000).x);		// not found yet
	way.leaves = 1000; way.turnX = 2100; way.goalX = 2100; way.goalZ = 1800; way.gone = 2000;
	EXPECT_DOUBLE_EQ(100, MarkAt(way, 180, 999).x);
	EXPECT_DOUBLE_EQ(2100, MarkAt(way, 180, 1000).x);
	EXPECT_DOUBLE_EQ(0, MarkAt(way, 180, 1000).z);
	EXPECT_DOUBLE_EQ(900, MarkAt(way, 180, 1300).z);
	EXPECT_FALSE(MarkAt(way, 180, 1599).there);
	EXPECT_TRUE(MarkAt(way, 180, 1600).there);
	EXPECT_DOUBLE_EQ(1800, MarkAt(way, 180, 1900).z);
	EXPECT_FALSE(MarkAt(way, 180, 1999).gone);
	EXPECT_TRUE(MarkAt(way, 180, 2000).gone);
}

TEST(BountyRulesTests, NamesHaveTwoWordsAndFitTheSaying)
{
	for (uint32_t i = 0; i < 500; ++i)
	{
		const uint32_t dice[8] = { i, i * 7, i * 13, i * 5, i * 3, i, i * 11, 0 };
		const std::string name = MarkName(dice);
		EXPECT_GE(name.size(), 6u);
		EXPECT_LE(name.size(), 30u);
		EXPECT_EQ(1, std::count(name.begin(), name.end(), ' '));
	}
}
