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

#include "Common/BuffRules.h"

using common::BuffMeeting;
using common::PoolValues;
using common::SameBuff;
using common::SavedBuff;

namespace {

// A buff that goes from one amount to another, 0 before it begins and after its end.
PoolValues Buffed(const PoolValues& pool, int32_t before, int32_t after)
{
    common::MaximumChange change;
    change.Add(before, after);
    return common::ChangeMaximum(pool, change);
}

// The same for one of the six stats that don't fill up by themselves: as in the zone,
// nothing is kept back of them (HamProperty::changeMaximum).
PoolValues BuffedStat(const PoolValues& pool, int32_t before, int32_t after)
{
    PoolValues stat = Buffed(pool, before, after);
    stat.owed = 0;
    return stat;
}

// A spice of 600 s from its first words to its last, step by step as in the zone.
PoolValues WholeSpice(PoolValues pool, int32_t best)
{
    common::Downer downer;
    downer.lasts = 200000;
    downer.falls = 50000;
    int32_t amount = 0;
    for (int64_t left = 800000; ; left -= common::NextInDowner(left, downer, 5000))
    {
        const int32_t now = left > 0 ? common::AmountInDowner(best, left, downer) : 0;
        pool = Buffed(pool, amount, now);
        amount = now;
        EXPECT_GE(pool.maximum, 1);
        EXPECT_GE(pool.Usable(), 1);
        EXPECT_GE(pool.current, 1);
        EXPECT_LT(pool.ShownWounds(), pool.maximum);
        if (left <= 0)
        {
            return pool;
        }
    }
}

}  // namespace

TEST(BuffRulesTest, WhoMeetsOneOfHisFamily)
{
    EXPECT_EQ(BuffMeeting::Beside, common::MeetBuff(SameBuff::Stacks, 100, 100, false));
    EXPECT_EQ(BuffMeeting::Refused, common::MeetBuff(SameBuff::Refused, 10, 100, true));
    EXPECT_EQ(BuffMeeting::Refused, common::MeetBuff(SameBuff::StrongerWins, 100, 99, true));
    EXPECT_EQ(BuffMeeting::Replaces, common::MeetBuff(SameBuff::StrongerWins, 100, 100, true));
    // nobody's buff gets shorter by the same one
    EXPECT_EQ(BuffMeeting::Refused, common::MeetBuff(SameBuff::StrongerWins, 100, 100, false));
    EXPECT_EQ(BuffMeeting::Replaces, common::MeetBuff(SameBuff::StrongerWins, 100, 101, false));
}

TEST(BuffRulesTest, FillsThePoolAsItGrows)
{
    // "a current ham pool of 300/400 health eats a food that offers 1000 ... 1300/1400"
    // (swganh wiki, Food and Skill Buff Effects).
    PoolValues pool = Buffed({400, 0, 0, 300, 400}, 0, 1000);
    EXPECT_EQ(1400, pool.maximum);
    EXPECT_EQ(1300, pool.current);
    pool = Buffed(pool, 1000, 0);
    EXPECT_EQ(400, pool.maximum);
    EXPECT_EQ(300, pool.current);
}

TEST(BuffRulesTest, LeavesNothingBehindInALowPool)
{
    PoolValues pool = Buffed({1500, 0, 0, 200, 1000}, 500, 0);
    EXPECT_EQ(1000, pool.maximum);
    EXPECT_EQ(1, pool.current);
    // and nothing of the next one is kept back for it
    EXPECT_EQ(0, pool.owed);
    EXPECT_EQ(501, Buffed(pool, 0, 500).current);
}

TEST(BuffRulesTest, WoundsLeaveAPoint)
{
    PoolValues pool = Buffed({1500, 0, 1200, 300, 1000}, 500, 0);
    EXPECT_EQ(1000, pool.maximum);
    EXPECT_EQ(999, pool.wounds);
    EXPECT_EQ(1, pool.current);

    pool = Buffed({1500, 100, 200, 1200, 1000}, 500, 0);
    EXPECT_EQ(200, pool.wounds);
    EXPECT_EQ(700, pool.current);
}

TEST(BuffRulesTest, WakesNobody)
{
    EXPECT_EQ(0, Buffed({1500, 0, 0, 0, 1000}, 500, 0).current);
    EXPECT_EQ(0, Buffed({1000, 0, 0, 0, 1000}, 0, 500).current);
}

TEST(BuffRulesTest, ADebuffAndItsEnd)
{
    PoolValues pool = Buffed({1000, 0, 0, 1000, 1000}, 0, -200);
    EXPECT_EQ(800, pool.maximum);
    EXPECT_EQ(800, pool.current);
    pool = Buffed(pool, -200, 0);
    EXPECT_EQ(1000, pool.maximum);
    EXPECT_EQ(1000, pool.current);
}

TEST(BuffRulesTest, DebuffsBelowTheWholeMaximum)
{
    PoolValues pool = {800, 0, 0, 800, 800};
    for (int32_t maximum : {500, 200, 1, 1})
    {
        pool = Buffed(pool, 0, -300);
        EXPECT_EQ(maximum, pool.maximum);
        EXPECT_EQ(maximum, pool.current);
        EXPECT_EQ(maximum, pool.Usable());
    }
    EXPECT_EQ(401, pool.lacking);
    // a hit empties it, and he stays down
    pool.current = 0;
    for (int32_t maximum : {1, 200, 500, 800})
    {
        pool = Buffed(pool, -300, 0);
        EXPECT_EQ(maximum, pool.maximum);
        EXPECT_EQ(0, pool.current);
    }
    EXPECT_EQ(0, pool.lacking);
}

TEST(BuffRulesTest, AHitAndWoundsUnderDebuffs)
{
    // 800, a radioactive sample, a hit, wounds, three samples more, and all of them end
    PoolValues pool = Buffed({800, 0, 0, 800, 800}, 0, -300);
    pool.current -= 200;
    pool = common::ChangeWounds(pool, 100);
    EXPECT_EQ(100, pool.wounds);
    EXPECT_EQ(300, pool.current);
    for (int i = 0; i < 3; ++i)
    {
        pool = Buffed(pool, 0, -300);
        EXPECT_GE(pool.maximum, 1);
        EXPECT_GE(pool.Usable(), 1);
        EXPECT_GE(pool.current, 1);
        // nothing left that could be wounded
        const PoolValues wounded = common::ChangeWounds(pool, 50);
        EXPECT_GE(wounded.Usable(), 1);
        EXPECT_GE(wounded.current, 1);
    }
    EXPECT_EQ(1, pool.maximum);
    // the wounds are all there, more than a client is told, and healed only by who heals them
    EXPECT_EQ(100, pool.wounds);
    EXPECT_EQ(0, pool.ShownWounds());
    EXPECT_EQ(100, common::ChangeWounds(pool, 50).wounds);
    EXPECT_EQ(60, common::ChangeWounds(pool, -40).wounds);
    EXPECT_EQ(1, common::ChangeWounds(pool, -40).current);
    for (int i = 0; i < 4; ++i)
    {
        pool = Buffed(pool, -300, 0);
    }
    EXPECT_EQ(800, pool.maximum);
    EXPECT_EQ(0, pool.lacking);
    EXPECT_EQ(100, pool.wounds);
    EXPECT_EQ(600, pool.current);
}

TEST(BuffRulesTest, WoundsAndTheirHealing)
{
    PoolValues pool = common::ChangeWounds({1000, 0, 0, 1000}, 300);
    EXPECT_EQ(300, pool.wounds);
    EXPECT_EQ(700, pool.current);
    pool = common::ChangeWounds(pool, 5000);
    EXPECT_EQ(999, pool.wounds);
    EXPECT_EQ(1, pool.current);
    pool = common::ChangeWounds(pool, -5000);
    EXPECT_EQ(0, pool.wounds);
    EXPECT_EQ(1, pool.current);
}

TEST(BuffRulesTest, WoundsWithNothingLeftToTake)
{
    // the 40 wounds of who has just paid 430 of his 431 mind; a hit's would find no room
    PoolValues pool = {1000, 0, 0, 1};
    pool.own = 1000;
    EXPECT_EQ(0, common::ChangeWounds(pool, 40).wounds);
    pool = common::AddWounds(pool, 40);
    EXPECT_EQ(40, pool.wounds);
    EXPECT_EQ(1, pool.current);
    // a whole one goes down with them, a half full one doesn't
    EXPECT_EQ(960, common::AddWounds({1000, 0, 0, 1000}, 40).current);
    EXPECT_EQ(500, common::AddWounds({1000, 0, 0, 500}, 40).current);
    // a point stays, whatever comes
    pool = common::AddWounds(common::AddWounds(pool, 5000), 5000);
    EXPECT_EQ(999, pool.wounds);
    EXPECT_EQ(1, pool.current);
    EXPECT_EQ(1, pool.Usable());
    // who lies there stays so
    EXPECT_EQ(0, common::AddWounds({1000, 0, 0, 0}, 40).current);
    EXPECT_EQ(-30, common::AddWounds({1000, 0, 0, -30}, 40).current);
    // during a debuff as many as his own maximum has room for, and none are taken away
    pool = Buffed({800, 0, 100, 700, 800}, 0, -1000);
    pool = common::AddWounds(pool, 50);
    EXPECT_EQ(150, pool.wounds);
    EXPECT_EQ(1, pool.current);
    EXPECT_EQ(900, common::AddWounds({100, 0, 900, 1}, 50).wounds);
}

TEST(BuffRulesTest, AnotherBuffAboveADebuffThatTookEverything)
{
    PoolValues pool = Buffed({800, 0, 100, 700, 800}, 0, -1000);
    EXPECT_EQ(1, pool.maximum);
    EXPECT_EQ(100, pool.wounds);
    EXPECT_EQ(1, pool.current);
    pool = Buffed(pool, 0, 500);
    EXPECT_EQ(300, pool.maximum);
    EXPECT_EQ(200, pool.current);
    pool = Buffed(Buffed(pool, -1000, 0), 500, 0);
    EXPECT_EQ(800, pool.maximum);
    EXPECT_EQ(100, pool.wounds);
    EXPECT_LE(pool.current, 700);
}

TEST(BuffRulesTest, ASpiceHealsNoWounds)
{
    // Muon Gold for a focus of 400 with 300 wounds, Neutron Pixie for a health of 1000 with 600
    PoolValues pool = WholeSpice({400, 0, 300, 100, 400}, 500);
    EXPECT_EQ(400, pool.maximum);
    EXPECT_EQ(300, pool.wounds);
    EXPECT_EQ(100, pool.current);
    pool = WholeSpice({1000, 0, 600, 400, 1000}, 1000);
    EXPECT_EQ(1000, pool.maximum);
    EXPECT_EQ(600, pool.wounds);
    EXPECT_EQ(400, pool.current);
    // one that takes while it is up, Gunjack from a quickness of 150
    pool = WholeSpice({150, 0, 140, 10, 150}, -200);
    EXPECT_EQ(150, pool.maximum);
    EXPECT_EQ(140, pool.wounds);
    EXPECT_EQ(10, pool.current);
    // a doctor's buff beside it: the wounds that fit into the own maximum stay
    pool = WholeSpice({1500, 0, 900, 600, 1000}, 1000);
    EXPECT_EQ(1500, pool.maximum);
    EXPECT_EQ(900, pool.wounds);
    EXPECT_EQ(600, pool.current);
}

TEST(BuffRulesTest, ASpiceFillsNoPool)
{
    // nearly dead, and nothing regenerates here
    PoolValues pool = WholeSpice({1100, 0, 0, 60, 1100}, 1000);
    EXPECT_EQ(1100, pool.maximum);
    EXPECT_EQ(60, pool.current);
    EXPECT_EQ(0, pool.owed);
    EXPECT_EQ(0, pool.taken);
    EXPECT_EQ(1100, WholeSpice({1100, 0, 0, 1100, 1100}, 1000).current);
    // with a doctor's buff of 2400
    EXPECT_EQ(60, WholeSpice({3500, 0, 0, 60, 1100}, 1000).current);

    // What was lost on it is still forgiven as at the end of any other buff, down to a point.
    pool = Buffed({1100, 0, 0, 60, 1100}, 0, 1000);
    pool.current -= 700;
    pool = Buffed(pool, 1000, -1000);
    EXPECT_EQ(1, pool.current);
    EXPECT_EQ(1000, pool.owed);
    // who fills up meanwhile keeps that
    pool.current = 100;
    EXPECT_EQ(100, Buffed(pool, -1000, 0).current);

    // knocked out in the downer, and up again in it
    pool = Buffed({1100, 0, 0, 600, 1100}, 0, -500);
    pool.current = 0;
    pool = Buffed(pool, -500, -1000);
    EXPECT_EQ(500, pool.owed);
    pool.current = 1;
    pool = Buffed(pool, -1000, 0);
    EXPECT_EQ(501, pool.current);
}

TEST(BuffRulesTest, GivesAndTakesInOneChange)
{
    common::MaximumChange change;
    change.Add(300, -200);
    EXPECT_EQ(-300, change.given);
    EXPECT_EQ(-200, change.taken);
    change.Add(-200, 300);
    EXPECT_EQ(0, change.given);
    EXPECT_EQ(0, change.taken);
    change.Add(500, 600);
    EXPECT_EQ(100, change.given);
    EXPECT_EQ(0, change.taken);
}

TEST(BuffRulesTest, OnlyTheDifferenceForAStrongerOne)
{
    // 1000 and a buff of 500, with 1200 wounds; 600 instead of the 500 in one change
    const PoolValues before = {1500, 0, 1200, 300, 1000};
    const PoolValues after = Buffed(before, 500, 600);
    EXPECT_EQ(1600, after.maximum);
    EXPECT_EQ(1200, after.wounds);
    EXPECT_EQ(400, after.current);
    // the other way about the wounds were gone, and the pool fuller
    EXPECT_EQ(999, Buffed(Buffed(before, 500, 0), 0, 600).wounds);
}

TEST(BuffRulesTest, SavedAndReadAgain)
{
    SavedBuff food;
    food.family = "food.stats";
    food.icon = 4168788241u;
    food.strength = 370;
    food.left = 359000;
    food.amounts = {{"attr_strength", 370}, {"attr_focus", -370}};
    SavedBuff clone;
    clone.family = "food.reduce_clone_wounds";
    clone.uses = 1;
    clone.left = -5000;
    clone.outlivesDeath = true;

    const std::string text = common::WriteBuffs({food, clone});
    const std::vector<SavedBuff> read = common::ReadBuffs(text);
    ASSERT_EQ(2u, read.size());
    EXPECT_EQ("food.stats", read[0].family);
    EXPECT_EQ(4168788241u, read[0].icon);
    EXPECT_EQ(370, read[0].strength);
    EXPECT_EQ(0u, read[0].uses);
    EXPECT_EQ(359000, read[0].left);
    EXPECT_FALSE(read[0].outlivesDeath);
    EXPECT_EQ(food.amounts, read[0].amounts);
    EXPECT_EQ(1u, read[1].uses);
    EXPECT_EQ(-5000, read[1].left);
    EXPECT_TRUE(read[1].outlivesDeath);
    EXPECT_TRUE(read[1].amounts.empty());
}

TEST(BuffRulesTest, ADownerFallsAndComesBack)
{
    // Muon Gold: 200 s, of which 50 until "You puke"
    common::Downer downer;
    downer.lasts = 200000;
    downer.falls = 50000;
    EXPECT_EQ(500, common::AmountInDowner(500, 300000, downer));
    EXPECT_EQ(500, common::AmountInDowner(500, 200000, downer));
    EXPECT_EQ(400, common::AmountInDowner(500, 195000, downer));
    EXPECT_EQ(0, common::AmountInDowner(500, 175000, downer));
    EXPECT_EQ(-500, common::AmountInDowner(500, 150000, downer));
    EXPECT_EQ(-250, common::AmountInDowner(500, 75000, downer));
    EXPECT_EQ(0, common::AmountInDowner(500, 0, downer));
    EXPECT_EQ(0, common::AmountInDowner(500, -1000, downer));
    // what a spice takes comes instead
    EXPECT_EQ(100, common::AmountInDowner(-100, 150000, downer));
    // without a downer nothing changes
    EXPECT_EQ(500, common::AmountInDowner(500, 1, common::Downer()));
}

TEST(BuffRulesTest, TheStepsOfADowner)
{
    common::Downer downer;
    EXPECT_EQ(60000, common::NextInDowner(60000, downer, 5000));
    downer.lasts = 133333;
    downer.falls = 44444;
    EXPECT_EQ(400000, common::NextInDowner(533333, downer, 5000));
    // every step: down to the lowest point exactly, then up and to the end
    int64_t left = downer.lasts;
    int32_t before = 600, lowest = 600;
    bool reached = false;
    for (int steps = 0; left > 0; ++steps)
    {
        ASSERT_LT(steps, 40);
        const int64_t next = common::NextInDowner(left, downer, 5000);
        ASSERT_GT(next, 0);
        ASSERT_LE(next, 5000);
        left -= next;
        const int32_t amount = common::AmountInDowner(600, left, downer);
        reached = reached || amount == -600;
        EXPECT_TRUE(reached ? amount >= before || amount == -600 : amount < before) << left;
        lowest = std::min(lowest, amount);
        before = amount;
    }
    EXPECT_TRUE(reached);
    EXPECT_EQ(-600, lowest);
    EXPECT_EQ(0, before);
}

TEST(BuffRulesTest, ASpiceIsSavedWithItsDowner)
{
    SavedBuff spice;
    spice.family = "spice";
    spice.icon = 7;
    spice.left = 170000;
    spice.amounts = {{"attr_mind", -20}};
    spice.downer.name = "muon_gold";
    spice.downer.lasts = 200000;
    spice.downer.falls = 50000;
    spice.downer.icon = 4168788241u;
    spice.downer.best = {{"attr_mind", 500}, {"attr_focus", -500}};
    spice.downer.owed = {{"attr_mind", 940}};
    SavedBuff food;
    food.family = "food.stats";
    food.left = 1000;
    food.amounts = {{"attr_health", 5}};

    const std::vector<SavedBuff> read = common::ReadBuffs(common::WriteBuffs({spice, food}));
    ASSERT_EQ(2u, read.size());
    EXPECT_EQ(spice.amounts, read[0].amounts);
    EXPECT_EQ("muon_gold", read[0].downer.name);
    EXPECT_EQ(200000, read[0].downer.lasts);
    EXPECT_EQ(50000, read[0].downer.falls);
    EXPECT_EQ(4168788241u, read[0].downer.icon);
    EXPECT_EQ(spice.downer.best, read[0].downer.best);
    EXPECT_EQ(spice.downer.owed, read[0].downer.owed);
    EXPECT_EQ(food.amounts, read[1].amounts);
    EXPECT_EQ(0, read[1].downer.lasts);
}

TEST(BuffRulesTest, WhatAPoolOwesIsSavedWithoutADownerToo)
{
    SavedBuff sample;
    sample.family = "radioactive_sample";
    sample.left = 300000;
    sample.amounts = {{"attr_health", -250}};
    sample.downer.owed = {{"attr_health", 241}};

    const std::vector<SavedBuff> read = common::ReadBuffs(common::WriteBuffs({sample, sample}));
    ASSERT_EQ(2u, read.size());
    EXPECT_EQ(sample.amounts, read[1].amounts);
    EXPECT_EQ(0, read[1].downer.lasts);
    EXPECT_EQ("", read[1].downer.name);
    EXPECT_EQ(sample.downer.owed, read[1].downer.owed);
}

TEST(BuffRulesTest, WhatCannotBeReadIsLeftOut)
{
    EXPECT_TRUE(common::ReadBuffs("").empty());
    EXPECT_TRUE(common::ReadBuffs("food.stats").empty());
    EXPECT_TRUE(common::ReadBuffs("food.stats;x;1;0;1000;0;").empty());
    EXPECT_EQ(1u, common::ReadBuffs("nonsense|food.stats;1;1;0;1000;0;attr_health=5,attr_mind,=").size());
}

// Armour takes from a secondary stat, and gives it all back.
TEST(BuffRulesTest, ArmourOnAndOff)
{
    PoolValues pool = {300, 0, 0, 300};
    pool.own = 300;
    pool = common::ChangeEncumbrance(pool, 120);
    EXPECT_EQ(300, pool.maximum);
    EXPECT_EQ(180, pool.Usable());
    EXPECT_EQ(180, pool.current);
    EXPECT_EQ(180, common::ChangeEncumbrance(pool, 120).current);
    pool = common::ChangeEncumbrance(pool, 70);
    EXPECT_EQ(230, pool.current);
    pool = common::ChangeEncumbrance(pool, 0);
    EXPECT_EQ(300, pool.current);
    EXPECT_EQ(300, pool.Usable());
}

// The buff that made the armour wearable ends: a point stays, the armour stays on, and
// all is there again when it comes off.
TEST(BuffRulesTest, ArmourThatOnlyABuffCouldBear)
{
    PoolValues pool = {300, 0, 40, 260};
    pool.own = 300;
    pool = BuffedStat(pool, 0, 500);
    pool = common::ChangeEncumbrance(pool, 600);
    EXPECT_EQ(160, pool.current);
    pool = BuffedStat(pool, 500, 0);
    EXPECT_EQ(300, pool.maximum);
    EXPECT_EQ(1, pool.current);
    EXPECT_EQ(1, pool.Usable());
    EXPECT_EQ(40, pool.wounds);
    EXPECT_EQ(0, pool.ShownWounds());
    pool = BuffedStat(pool, 0, 500);
    EXPECT_EQ(160, pool.current);
    pool = common::ChangeEncumbrance(BuffedStat(pool, 500, 0), 0);
    EXPECT_EQ(260, pool.current);
    EXPECT_EQ(40, pool.ShownWounds());
}

// Wounds under armour go into what is left, and healing them brings it back.
TEST(BuffRulesTest, WoundsUnderArmour)
{
    PoolValues pool = {300, 0, 0, 300};
    pool.own = 300;
    pool = common::ChangeEncumbrance(pool, 200);
    pool = common::ChangeWounds(pool, 30);
    EXPECT_EQ(30, pool.wounds);
    EXPECT_EQ(70, pool.current);
    pool = common::ChangeWounds(pool, 5000);
    EXPECT_EQ(99, pool.wounds);
    EXPECT_EQ(1, pool.current);
    pool = common::ChangeEncumbrance(pool, 0);
    EXPECT_EQ(201, pool.current);
}

// Buffs, debuffs, armour and wounds in any order: what is left depends only on what there is
// at the end, not on how it came about.
TEST(BuffRulesTest, ArmourBuffsAndWoundsInAnyOrder)
{
    uint32_t random = 12345;
    const auto roll = [&random] (int32_t below) {
        random = random * 1103515245u + 12345u;
        return static_cast<int32_t>((random >> 8) % below);
    };
    for (int run = 0; run < 2000; ++run)
    {
        const int32_t own = 100 + roll(900);
        PoolValues pool = {own, 0, 0, own};
        pool.own = own;
        int32_t buffs[3] = {0, 0, 0};
        for (int step = 0; step < 30; ++step)
        {
            switch (roll(4))
            {
            case 0:
            case 1:
            {
                int32_t& buff = buffs[roll(3)];
                const int32_t to = roll(2) ? 0 : roll(2500) - 700;
                pool = BuffedStat(pool, buff, to);
                buff = to;
                break;
            }
            case 2:
                pool = common::ChangeEncumbrance(pool, roll(3) ? roll(1500) : 0);
                break;
            default:
                pool = common::ChangeWounds(pool, roll(400) - 200);
                pool.current = pool.Usable();   // as Ham fills it up when wounds are healed
                break;
            }
            const int32_t sum = own + buffs[0] + buffs[1] + buffs[2];
            ASSERT_EQ(std::max(sum, 1), pool.maximum);
            ASSERT_EQ(std::max(pool.maximum - pool.encumbrance - pool.wounds, 1), pool.current);
            ASSERT_GE(pool.wounds, 0);
            ASSERT_LT(pool.ShownWounds(), pool.maximum);
        }
        for (int32_t& buff : buffs)
        {
            pool = BuffedStat(pool, buff, 0);
        }
        pool = common::ChangeEncumbrance(pool, 0);
        ASSERT_EQ(own, pool.maximum);
        ASSERT_EQ(own - pool.wounds, pool.current);
    }
}

// Wounds that were there before the armour are there after it, whatever ends in between.
TEST(BuffRulesTest, ArmourHealsNothing)
{
    PoolValues pool = {300, 0, 100, 200};
    pool.own = 300;
    pool = common::ChangeEncumbrance(BuffedStat(pool, 0, 500), 650);
    pool = BuffedStat(pool, 500, 0);
    EXPECT_EQ(100, pool.wounds);
    pool = common::ChangeEncumbrance(pool, 0);
    EXPECT_EQ(100, pool.wounds);
    EXPECT_EQ(200, pool.current);
}

// A stat of 100 gives a point a second; one that armour leaves 1 of still gives one in 100 s.
TEST(BuffRulesTest, SlowRegeneration)
{
    const auto in = [] (int seconds, float rate) {
        float rest = 0;
        int points = 0;
        for (int i = 0; i < seconds; ++i)
        {
            points += common::RegeneratedPoints(rate, rest);
        }
        return points;
    };
    EXPECT_EQ(70, in(10, 7.9f));
    EXPECT_EQ(10, in(10, 1.0f));
    EXPECT_EQ(50, in(100, 0.5f));
    EXPECT_NEAR(10, in(1000, 0.01f), 1);
    EXPECT_EQ(0, in(1000, 0.0f));
}

// A camp heals a pool under heavy armour too, and less than one that gets a point a second.
TEST(BuffRulesTest, CampsHealSlowPools)
{
    const auto in = [] (int times, float rate, float modifier) {
        float rest = 0;
        int points = 0;
        for (int i = 0; i < times; ++i)
        {
            points += common::CampPoints(rate, modifier, rest);
        }
        return points;
    };
    // whole points as before
    EXPECT_EQ(3 + 3 * 2, in(1, 3.9f, 1.0f));
    EXPECT_EQ(3 + 4 * 2, in(1, 3.9f, 1.5f));
    EXPECT_EQ(1, in(1, 1.0f, 0.5f));
    EXPECT_EQ(300, in(100, 1.0f, 1.0f));
    EXPECT_NEAR(270, in(100, 0.9f, 1.0f), 1);
    EXPECT_NEAR(90, in(100, 0.9f, 0.5f), 1);
    EXPECT_NEAR(30, in(1000, 0.01f, 1.0f), 1);
    EXPECT_EQ(0, in(1000, 0.0f, 2.0f));
}
