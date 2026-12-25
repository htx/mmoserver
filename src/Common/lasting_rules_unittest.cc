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
#include "Common/LastingRules.h"

using common::AddLasting;
using common::Lasting;
using common::LastingKind;
using common::LastingList;
using common::LastingMeeting;
using common::LastingTick;
using common::Suffers;
using common::TakeTick;
using common::WeakenLasting;

namespace {

const uint8_t kHealth = 0, kStrength = 1, kAction = 3, kMind = 6;
const uint64_t kMira = 1, kTavo = 2;

Lasting Of(LastingKind kind, uint8_t bar, int32_t damage, uint64_t attacker = kMira, const std::string& source = "")
{
    Lasting one;
    one.kind = kind;
    one.bar = bar;
    one.damage = damage;
    one.interval = 10000;
    one.next = 10000;
    one.ticks = 6;
    one.attacker = attacker;
    one.source = source;
    return one;
}

// The wounds after so many ticks, each taking its damage first, as the zone does (LastingManager::_tick).
int32_t WoundsAfter(Lasting lasting, int32_t maximum, int32_t own, int32_t current, int ticks)
{
    common::PoolValues pool = { maximum, 0, 0, current };
    pool.own = own;
    for (int i = 0; i < ticks; ++i)
    {
        const LastingTick tick = TakeTick(lasting, pool.current, 0);
        pool.current -= tick.damage;
        pool = common::AddWounds(pool, common::WoundsWithRoom(tick.wounds, own, pool.wounds));
        EXPECT_GE(pool.current, 1);
    }
    EXPECT_LE(pool.current, pool.Usable());
    return pool.wounds;
}

} // namespace

TEST(LastingRulesTest, OneBleedingOfEachPoolAndOneFireFromEachAttacker)
{
    LastingList list;
    EXPECT_EQ(LastingMeeting::Started, AddLasting(list, Of(LastingKind::Bleeding, kHealth, 50)));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Bleeding, kHealth, 30, kTavo)));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Bleeding, kMind, 10)));
    EXPECT_EQ(3u, list.size());
    // Mira's own once more
    EXPECT_EQ(LastingMeeting::TooWeak, AddLasting(list, Of(LastingKind::Bleeding, kHealth, 49)));
    EXPECT_EQ(50, list[0].damage);
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Bleeding, kHealth, 60)));
    EXPECT_EQ(60, list[0].damage);
    EXPECT_EQ(3u, list.size());

    // the first fire, whatever bleeds; and no second one from her on another pool
    EXPECT_EQ(LastingMeeting::Started, AddLasting(list, Of(LastingKind::Fire, kHealth, 20)));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Fire, kMind, 40)));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Fire, kMind, 10, kTavo)));
    EXPECT_EQ(5u, list.size());
}

TEST(LastingRulesTest, PoisonsOfDifferentSourcesAddUp)
{
    LastingList list;
    EXPECT_EQ(LastingMeeting::Started, AddLasting(list, Of(LastingKind::Poison, kHealth, 100, kMira, "poison_a")));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Poison, kHealth, 50, kMira, "poison_b")));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Poison, kAction, 50, kMira, "poison_a")));
    // the same pack, thrown by somebody else
    EXPECT_EQ(LastingMeeting::TooWeak, AddLasting(list, Of(LastingKind::Poison, kHealth, 90, kTavo, "poison_a")));
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Poison, kHealth, 200, kTavo, "poison_a")));
    EXPECT_EQ(3u, list.size());
    EXPECT_EQ(200, list[0].damage);
}

TEST(LastingRulesTest, OneDiseaseForEachOfTheNine)
{
    LastingList list;
    for (uint8_t bar = 0; bar < 9; ++bar)
    {
        AddLasting(list, Of(LastingKind::Disease, bar, 10, kMira, "a"));
        AddLasting(list, Of(LastingKind::Disease, bar, 20, kTavo, "b"));
    }
    ASSERT_EQ(9u, list.size());
    EXPECT_EQ(20, list[8].damage);
}

TEST(LastingRulesTest, WhatCreaturesDoAddsUp)
{
    const auto bite = [] (uint64_t creature, uint64_t now, LastingKind kind = LastingKind::Poison, int32_t damage = 150, const std::string& source = "mildpoison")
    {
        Lasting one = Of(kind, kHealth, damage, creature, source);
        one.addsUp = true;
        one.next = now + one.interval;
        return one;
    };
    LastingList list;
    EXPECT_EQ(LastingMeeting::Started, AddLasting(list, bite(71, 0)));
    // "if a 150 damage dot was originally applied and a 2nd 150 dot from the same special is applied
    // also, the next tick will be 300 damage"
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, bite(72, 3000)));
    ASSERT_EQ(2u, list.size());
    EXPECT_EQ(10000u, list[1].next);
    TakeTick(list[0], 5000, 0);
    TakeTick(list[1], 5000, 0);
    // the first bites again: its own lasts anew
    for (int i = 0; i < 40; ++i)
    {
        EXPECT_EQ(LastingMeeting::Renewed, AddLasting(list, bite(71, 12000)));
    }
    ASSERT_EQ(2u, list.size());
    EXPECT_EQ(20000u, list[0].next);
    EXPECT_EQ(6, list[0].ticks);
    EXPECT_EQ(5, list[1].ticks);
    // another attack
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, bite(71, 13000, LastingKind::Poison, 90, "mediumpoison")));
    EXPECT_EQ(3u, list.size());
    // a cure takes from the strongest first, and from all
    EXPECT_EQ(390, WeakenLasting(list, LastingKind::Poison, 100000));
    EXPECT_TRUE(list.empty());

    // Of diseases there is only one for a pool: a stronger one against all of the others together.
    AddLasting(list, bite(71, 0, LastingKind::Disease, 1, "milddisease"));
    AddLasting(list, bite(72, 0, LastingKind::Disease, 1, "milddisease"));
    AddLasting(list, bite(73, 0, LastingKind::Disease, 1, "milddisease"));
    ASSERT_EQ(3u, list.size());
    EXPECT_EQ(LastingMeeting::TooWeak, AddLasting(list, bite(74, 0, LastingKind::Disease, 2, "mediumdisease")));
    EXPECT_EQ(LastingMeeting::TooWeak, AddLasting(list, Of(LastingKind::Disease, kHealth, 2, kMira, "pack")));
    EXPECT_EQ(3u, list.size());
    EXPECT_EQ(LastingMeeting::More, AddLasting(list, Of(LastingKind::Disease, kHealth, 40, kMira, "pack")));
    ASSERT_EQ(1u, list.size());
    EXPECT_EQ(LastingMeeting::TooWeak, AddLasting(list, bite(71, 0, LastingKind::Disease, 1, "milddisease")));
}

TEST(LastingRulesTest, WhatIsAsStrongEachTimeStillTicks)
{
    // A weapon with a poison of its own hits every 3 s: the poison comes every 10 s all the same.
    LastingList list;
    Lasting poison = Of(LastingKind::Poison, kHealth, 100, kMira, "blaster");
    poison.next = 10000;
    AddLasting(list, poison);
    poison.next = 13000;
    EXPECT_EQ(LastingMeeting::Renewed, AddLasting(list, poison));
    EXPECT_EQ(10000u, list[0].next);
    TakeTick(list[0], 1000, 0);
    EXPECT_EQ(5, list[0].ticks);
    poison.next = 23000;
    AddLasting(list, poison);
    EXPECT_EQ(20000u, list[0].next);
    EXPECT_EQ(6, list[0].ticks);

    // A move's begins anew, as strong or stronger.
    list.assign(1, Of(LastingKind::Bleeding, kHealth, 100));
    Lasting bleeding = list[0];
    bleeding.next = 13000;
    EXPECT_EQ(LastingMeeting::Renewed, AddLasting(list, bleeding));
    EXPECT_EQ(13000u, list[0].next);
}

TEST(LastingRulesTest, ATickLeavesAPoint)
{
    Lasting poison = Of(LastingKind::Poison, kHealth, 100);
    EXPECT_EQ(100, TakeTick(poison, 500, 1000).damage);
    EXPECT_EQ(5, poison.ticks);
    EXPECT_EQ(20000u, poison.next);
    EXPECT_EQ(99, TakeTick(poison, 100, 0).damage);
    EXPECT_EQ(0, TakeTick(poison, 1, 0).damage);
    // of somebody lying there incapacitated
    EXPECT_EQ(0, TakeTick(poison, 0, 0).damage);
}

TEST(LastingRulesTest, FireWoundsMoreWithBattleFatigue)
{
    // 60% of a hit for 1000, and 2% of it in wounds
    Lasting fire = Of(LastingKind::Fire, kHealth, 600);
    fire.wound = 20;
    fire.woundsGrow = 1;
    LastingTick tick = TakeTick(fire, 5000, 0);
    EXPECT_EQ(600, tick.damage);
    EXPECT_EQ(20, tick.wounds);
    tick = TakeTick(fire, 5000, 150);
    EXPECT_EQ(600, tick.damage);
    EXPECT_EQ(50, tick.wounds);
}

TEST(LastingRulesTest, DiseaseGrowsAltogether)
{
    Lasting disease = Of(LastingKind::Disease, kHealth, 40);
    disease.wound = 40;
    disease.damageGrows = disease.woundsGrow = 1;
    LastingTick tick = TakeTick(disease, 1000, 50);
    EXPECT_EQ(60, tick.damage);
    EXPECT_EQ(60, tick.wounds);
    // strength only has wounds
    disease.bar = kStrength;
    tick = TakeTick(disease, 1000, 50);
    EXPECT_EQ(0, tick.damage);
    EXPECT_EQ(60, tick.wounds);
}

TEST(LastingRulesTest, APartIsAbsorbed)
{
    Lasting disease = Of(LastingKind::Disease, kHealth, 100);
    disease.wound = 100;
    // "a poison that did 100 damage per tick, they would now only be taking 75"
    LastingTick tick = TakeTick(disease, 1000, 0, 25);
    EXPECT_EQ(75, tick.damage);
    EXPECT_EQ(75, tick.wounds);
    EXPECT_EQ(100, disease.damage);
    tick = TakeTick(disease, 1000, 0, 100);
    EXPECT_EQ(0, tick.damage + tick.wounds);
    // of 1000 with 25% absorbed 750 are left to cure
    EXPECT_EQ(1000, common::CureBehindAbsorption(750, 25));
    EXPECT_EQ(750, common::CureBehindAbsorption(750, 0));
    LastingList list = { Of(LastingKind::Poison, kHealth, 1000) };
    WeakenLasting(list, LastingKind::Poison, common::CureBehindAbsorption(1, 100));
    EXPECT_TRUE(list.empty());
}

TEST(LastingRulesTest, PartsOfAWoundAddUp)
{
    Lasting bleeding = Of(LastingKind::Bleeding, kHealth, 10);
    bleeding.wound = 0.4f;
    int32_t wounds = 0;
    for (int i = 0; i < 5; ++i)
    {
        wounds += TakeTick(bleeding, 1000, 0).wounds;
    }
    EXPECT_EQ(2, wounds);
}

TEST(LastingRulesTest, WhatABuffGivesIsntWounded)
{
    // 1000 of his own, and 500 from a buff
    EXPECT_EQ(100, common::WoundsWithRoom(100, 1000, 0));
    EXPECT_EQ(49, common::WoundsWithRoom(100, 1000, 950));
    EXPECT_EQ(0, common::WoundsWithRoom(100, 1000, 999));
    EXPECT_EQ(0, common::WoundsWithRoom(100, 1000, 1200));
}

// The strongest has emptied the pool before it wounds: it must not wound less than a weak one for it.
TEST(LastingRulesTest, AnEmptiedPoolIsStillWounded)
{
    Lasting fire = Of(LastingKind::Fire, kMind, 1474);
    fire.wound = 29.48f;
    EXPECT_EQ(29, WoundsAfter(fire, 1000, 1000, 1000, 1));
    EXPECT_NEAR(884, WoundsAfter(fire, 1000, 1000, 1000, 30), 1);
    fire.damage = 100;
    fire.wound = 2;
    EXPECT_EQ(60, WoundsAfter(fire, 1000, 1000, 1000, 30));

    int32_t before = 0;
    for (int32_t strength : { 60, 499, 500, 900, 1000, 1474 })
    {
        Lasting disease = Of(LastingKind::Disease, kHealth, strength);
        disease.wound = static_cast<float>(strength);
        const int32_t wounds = WoundsAfter(disease, 1000, 1000, 1000, 1);
        EXPECT_EQ(std::min(strength, 999), wounds);
        EXPECT_GE(wounds, before);
        before = wounds;
        // also with hardly anything left when it comes
        EXPECT_EQ(wounds, WoundsAfter(disease, 1000, 1000, 60, 1));
    }
    // "501/1500 with 999 wounds"
    Lasting disease = Of(LastingKind::Disease, kHealth, 100);
    disease.wound = 100;
    EXPECT_EQ(999, WoundsAfter(disease, 1500, 1000, 1500, 12));
}

TEST(LastingRulesTest, TreatedTheStrongestFirst)
{
    LastingList list = { Of(LastingKind::Bleeding, kHealth, 50), Of(LastingKind::Bleeding, kMind, 200, kTavo), Of(LastingKind::Fire, kHealth, 300) };
    list[1].wound = 8;
    list[1].fatigue = 4;
    EXPECT_EQ(100, WeakenLasting(list, LastingKind::Bleeding, 100));
    ASSERT_EQ(3u, list.size());
    EXPECT_EQ(100, list[1].damage);
    EXPECT_FLOAT_EQ(4, list[1].wound);
    EXPECT_FLOAT_EQ(2, list[1].fatigue);

    // what is left over goes to the next, and what it can't use isn't counted
    EXPECT_EQ(150, WeakenLasting(list, LastingKind::Bleeding, 1000));
    EXPECT_FALSE(Suffers(list, LastingKind::Bleeding));
    ASSERT_EQ(1u, list.size());
    EXPECT_EQ(300, list[0].damage);
    EXPECT_EQ(0, WeakenLasting(list, LastingKind::Poison, 1000));
}

TEST(LastingRulesTest, DustcrepeTakesOffTheTimeThatIsLeft)
{
    LastingList list;
    EXPECT_FALSE(common::ShortenLasting(list, 0, 18));
    list.push_back(Of(LastingKind::Fire, kHealth, 50));     // the last of six ticks in 60 s
    list.push_back(Of(LastingKind::Disease, kHealth, 50));
    list[1].interval = 40000;
    list[1].next = 40000;
    list[1].ticks = 90;                                     // an hour
    EXPECT_TRUE(common::ShortenLasting(list, 0, 18));
    EXPECT_EQ(4, list[0].ticks);
    EXPECT_EQ(73, list[1].ticks);
}

TEST(LastingRulesTest, IsTheSameAfterALogin)
{
    LastingList list = { Of(LastingKind::Disease, kStrength, 734, 8589934593ull, "medpack_disease_strength_a"), Of(LastingKind::Bleeding, kMind, 10) };
    list[0].next = 27000;
    list[0].interval = 40000;
    list[0].wound = 734;
    list[0].fatigue = 55.05f;
    list[0].damageGrows = list[0].woundsGrow = 1;
    list[1].wound = 0.25f;
    list[1].woundCarry = 0.75f;
    list[1].next = 3000;                                    // is due
    list[0].addsUp = true;
    const LastingList back = common::ReadLasting(common::WriteLasting(list, 5000), 1000000);
    ASSERT_EQ(2u, back.size());
    EXPECT_EQ(LastingKind::Disease, back[0].kind);
    EXPECT_EQ(kStrength, back[0].bar);
    EXPECT_EQ(734, back[0].damage);
    EXPECT_EQ(40000u, back[0].interval);
    EXPECT_EQ(1022000u, back[0].next);
    EXPECT_EQ(6, back[0].ticks);
    EXPECT_EQ(8589934593ull, back[0].attacker);
    EXPECT_FLOAT_EQ(734, back[0].wound);
    EXPECT_FLOAT_EQ(55.05f, back[0].fatigue);
    EXPECT_FLOAT_EQ(1, back[0].damageGrows);
    EXPECT_EQ("medpack_disease_strength_a", back[0].source);
    EXPECT_EQ(1000000u, back[1].next);
    EXPECT_FLOAT_EQ(0.75f, back[1].woundCarry);
    EXPECT_EQ("", back[1].source);
    EXPECT_TRUE(back[0].addsUp);
    EXPECT_FALSE(back[1].addsUp);

    EXPECT_EQ("", common::WriteLasting({}, 0));
    EXPECT_TRUE(common::ReadLasting("", 0).empty());
    // a kind there isn't, a pool there isn't, bleeding strength, nothing left, half of one
    EXPECT_TRUE(common::ReadLasting("9;0;5;10000;0;3;1;0;0;0;0;0;|1;9;5;10000;0;3;1;0;0;0;0;0;|0;1;5;10000;0;3;1;0;0;0;0;0;|1;0;5;10000;0;0;1;0;0;0;0;0;|1;0;5", 0).empty());
}
