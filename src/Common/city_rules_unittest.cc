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

#include "Common/CityRules.h"

#include <gtest/gtest.h>

using namespace common;

namespace {

CityBook testBook()
{
    CityBook book;
    book.settings["civic_per_rank"] = 6;
    book.settings["civic_penalty"] = 75000;
    book.settings["decorations_per_rank"] = 10;
    book.settings["thing_upkeep"] = 1500;
    book.settings["registration_upkeep"] = 5000;
    const int citizens[] = {10, 20, 35, 55, 85};
    const int radius[] = {150, 200, 300, 400, 450};
    const int upkeep[] = {35000, 60000, 85000, 110000, 135000};
    for (int i = 0; i < kCityRanks; ++i)
    {
        CityRank& rank = book.ranks[i + 1];
        rank.citizens = citizens[i];
        rank.radius = radius[i];
        rank.upkeep = upkeep[i];
    }
    CityPlanet& planet = book.planets[8];
    planet.most = 20;
    planet.mostRank3 = 15;
    planet.mostRank4 = 10;
    book.specializations["doctor"].upkeep = 80000;
    book.specializations["master_healing"].upkeep = 175000;
    book.specializations["master_healing"].master = "doctor entertainer";
    CityStructureKind& bank = book.structures[7];
    bank.kind = "bank";
    bank.civic = true;
    bank.upkeep = 1500;
    CityThing& fountain = book.things[1000];
    fountain.kind = CityThing_Decoration;
    return book;
}

City testCity(int citizens)
{
    City city;
    city.id = 1;
    city.planet = 8;
    city.hall = 5;
    city.mayor = 100;
    city.structures[5].type = 1;
    for (int i = 0; i < citizens; ++i)
    {
        CityCitizen& one = city.citizens[100 + i];
        one.id = 100 + i;
        one.joined = 1000 + i;
    }
    return city;
}

bool anybody(uint64_t) { return true; }

}  // namespace

TEST(CityRulesTests, RanksGoOneStepAWeek)
{
    const CityBook book = testBook();
    EXPECT_EQ(1, NextCityRank(book, 1, 19, 8, 0, 0).rank);
    EXPECT_EQ(2, NextCityRank(book, 1, 20, 8, 0, 0).rank);
    EXPECT_EQ(2, NextCityRank(book, 1, 90, 8, 0, 0).rank);
    EXPECT_EQ(5, NextCityRank(book, 5, 85, 8, 0, 0).rank);
    EXPECT_EQ(4, NextCityRank(book, 5, 84, 8, 0, 0).rank);
    EXPECT_EQ(4, NextCityRank(book, 5, 12, 8, 0, 0).rank);
}

TEST(CityRulesTests, TooFewCitizensMakeItInvalid)
{
    const CityRanking next = NextCityRank(testBook(), 4, 9, 8, 0, 0);
    EXPECT_EQ(1, next.rank);
    EXPECT_TRUE(next.invalid);
    EXPECT_FALSE(NextCityRank(testBook(), 1, 10, 8, 0, 0).invalid);
}

TEST(CityRulesTests, APlanetHasOnlySoManyLargeCities)
{
    const CityBook book = testBook();
    EXPECT_EQ(3, NextCityRank(book, 2, 40, 8, 14, 0).rank);
    EXPECT_EQ(2, NextCityRank(book, 2, 40, 8, 15, 0).rank);
    EXPECT_TRUE(NextCityRank(book, 2, 40, 8, 15, 0).capped);
    EXPECT_EQ(3, NextCityRank(book, 3, 60, 8, 15, 10).rank);
    EXPECT_EQ(5, NextCityRank(book, 4, 90, 8, 15, 10).rank);
}

TEST(CityRulesTests, Upkeep)
{
    const CityBook book = testBook();
    City city = testCity(10);
    EXPECT_EQ(35000, UpkeepOf(city, book).all());
    city.registered = true;
    city.specialization = "doctor";
    city.objects[1].thing = 1000;
    for (int i = 0; i < 7; ++i)
    {
        city.structures[10 + i].type = 7;
    }
    const CityUpkeep upkeep = UpkeepOf(city, book);
    EXPECT_EQ(1, upkeep.over);      // 8 of the 7 that rank 1 supports
    EXPECT_EQ(35000 + 80000 + 5000 + 75000, upkeep.first());
    EXPECT_EQ(7 * 1500, upkeep.structures);
    EXPECT_EQ(1500, upkeep.decorations);
    EXPECT_EQ(upkeep.first() + 8 * 1500, upkeep.all());
}

TEST(CityRulesTests, DecayIsInProportionToWhatIsMissing)
{
    EXPECT_EQ(0u, CityDecay(30000, 30000, 1000, 4));
    EXPECT_EQ(250u, CityDecay(30000, 0, 1000, 4));
    EXPECT_EQ(167u, CityDecay(30000, 10000, 1000, 4));
    EXPECT_EQ(0u, CityDecay(0, 0, 1000, 4));
    EXPECT_EQ(250u, CityDecay(30000, -5, 1000, 4));
}

TEST(CityRulesTests, TaxesHaveLimits)
{
    CityBook book = testBook();
    EXPECT_TRUE(IsCityTax(book, "income", 2000));
    EXPECT_FALSE(IsCityTax(book, "income", 2001));
    EXPECT_FALSE(IsCityTax(book, "sales", -1));
    EXPECT_FALSE(IsCityTax(book, "sales", 21));
    EXPECT_FALSE(IsCityTax(book, "treasury", 1));
    book.settings["tax_most_travel"] = 1000;
    EXPECT_TRUE(IsCityTax(book, "travel", 1000));
    EXPECT_EQ(20, CityShare(100, 20));
    EXPECT_EQ(1, CityShare(3, 5));
    EXPECT_EQ(0, CityShare(0, 5));
    EXPECT_EQ(0, CityShare(100, 0));
}

TEST(CityRulesTests, AStructureFitsWithAllItsCorners)
{
    const CityBook book = testBook();
    City city = testCity(10);
    EXPECT_TRUE(IsInCity(city, book, 8, 150, 0));
    EXPECT_FALSE(IsInCity(city, book, 8, 150.5f, 0));
    EXPECT_FALSE(IsInCity(city, book, 5, 0, 0));
    EXPECT_TRUE(FitsIntoCity(city, book, 120, 0, 40, 40, 0));
    EXPECT_FALSE(FitsIntoCity(city, book, 140, 0, 40, 10, 0));
    EXPECT_TRUE(FitsIntoCity(city, book, 140, 0, 40, 10, 1));
}

TEST(CityRulesTests, Names)
{
    std::set<std::string> taken;
    taken.insert("dustville");
    const std::set<std::string> words;
    EXPECT_EQ("", CityNameFault("New Hope", words, taken));
    EXPECT_EQ("cityname_not_unique", CityNameFault("DustVille", words, taken));
    EXPECT_EQ("not_valid_name", CityNameFault("New_Hope", words, taken));
    EXPECT_EQ("not_valid_name", CityNameFault("a|b", words, taken));
    EXPECT_EQ("not_valid_name", CityNameFault("", words, taken));
    EXPECT_EQ("not_valid_name", CityNameFault(std::string(41, 'a'), words, taken));
}

TEST(CityRulesTests, SpecializationsOfTheMasters)
{
    const CityBook book = testBook();
    City city = testCity(10);
    EXPECT_FALSE(HasCitySpecialization(&city, book, "doctor"));
    EXPECT_FALSE(HasCitySpecialization(nullptr, book, "doctor"));
    city.specialization = "master_healing";
    EXPECT_TRUE(HasCitySpecialization(&city, book, "doctor"));
    EXPECT_FALSE(HasCitySpecialization(&city, book, "doc"));
    EXPECT_FALSE(HasCitySpecialization(&city, book, "industry"));
}

TEST(CityRulesTests, TheMostVotesWinAndATieIsTheMayors)
{
    City city = testCity(10);
    city.citizens[103].candidate = city.citizens[104].candidate = true;
    EXPECT_EQ(100u, CityElectionWinner(city, anybody));     // nobody has voted

    city.citizens[105].vote = 104;
    EXPECT_EQ(104u, CityElectionWinner(city, anybody));     // the mayor doesn't run
    city.citizens[106].vote = 103;
    EXPECT_EQ(103u, CityElectionWinner(city, anybody));     // longer a citizen

    city.citizens[100].candidate = true;
    city.citizens[107].vote = 100;
    EXPECT_EQ(100u, CityElectionWinner(city, anybody));
    city.citizens[108].vote = 104;
    EXPECT_EQ(104u, CityElectionWinner(city, anybody));
    EXPECT_EQ(100u, CityElectionWinner(city, [] (uint64_t who) { return who != 104; }));

    // votes for somebody who has left or doesn't run any more count for nobody
    city.citizens[104].candidate = false;
    EXPECT_EQ(100u, CityElectionWinner(city, anybody));

    // no mayor at all
    City orphan = testCity(3);
    orphan.mayor = 0;
    EXPECT_EQ(0u, CityElectionWinner(orphan, anybody));
}

TEST(CityRulesTests, MilitiaRightsAndBans)
{
    City city = testCity(2);
    EXPECT_TRUE(city.isMilitia(100));
    EXPECT_FALSE(city.isMilitia(101));
    city.citizens[101].militia = true;
    EXPECT_TRUE(city.isMilitia(101));
    city.mayor = 0;
    EXPECT_FALSE(city.isMilitia(0));
    city.rights[7] = 50;
    EXPECT_TRUE(city.hasRights(7, 49));
    EXPECT_FALSE(city.hasRights(7, 50));
}

TEST(CityRulesTests, TimeLeft)
{
    EXPECT_EQ("1 day, 3 hours, 20 minutes", CityTimeLeft(kCityDay + 3 * kCityHour + 1200));
    EXPECT_EQ("0 minutes", CityTimeLeft(-5));
    EXPECT_EQ("2 hours", CityTimeLeft(2 * kCityHour));
}
