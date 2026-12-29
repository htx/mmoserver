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

#include "Common/ShipRules.h"

#include <gtest/gtest.h>

using namespace common;

namespace {

ShipPart Part(float armor, float hits, int weight = 10)
{
    ShipPart p;
    p.armor = p.maxArmor = armor;
    p.hits = p.maxHits = hits;
    p.weight = weight;
    return p;
}

ShipBody Fighter()
{
    ShipBody s;
    s.hull = s.maxHull = 200;
    s.shield[0] = s.maxShield[0] = s.shield[1] = s.maxShield[1] = 100;
    s.shieldRecharge = 10;
    s.capacitor = s.maxCapacitor = 300;
    s.capacitorRecharge = 20;
    s.parts[ShipSlot_Reactor] = Part(0, 50);
    s.parts[ShipSlot_Engine] = Part(20, 50);
    s.parts[ShipSlot_Shield] = Part(0, 50);
    s.parts[ShipSlot_ArmorFront] = Part(80, 0);
    s.parts[ShipSlot_ArmorBack] = Part(80, 0);
    s.parts[ShipSlot_Capacitor] = Part(0, 50);
    return s;
}

ShipPart Blaster(float shields = 0.5f, float armor = 0.5f)
{
    ShipPart w;
    w.onShields = shields;
    w.onArmor = armor;
    return w;
}

}  // namespace

TEST(ShipRulesTest, TheShieldOfTheSideThatIsHitTakesItFirst)
{
    ShipBody s = Fighter();
    auto effects = hitShip(&s, Blaster(), 60, false, ShipSlot_None, 0.5f);
    ASSERT_EQ(1u, effects.size());
    EXPECT_EQ(ShipHitEffect::Shield, effects[0].what);
    EXPECT_FLOAT_EQ(70, s.shield[0]);
    EXPECT_FLOAT_EQ(100, s.shield[1]);
    EXPECT_FLOAT_EQ(0.7f, effects[0].now);
    EXPECT_FLOAT_EQ(1.0f, effects[0].before);
}

// 240 against 100 points of shield at one half: 200 are used up, 40 go on to the armour, worth 20.
TEST(ShipRulesTest, WhatIsLeftGoesOnToTheArmour)
{
    ShipBody s = Fighter();
    auto effects = hitShip(&s, Blaster(), 240, true, ShipSlot_None, 0.5f);
    ASSERT_EQ(2u, effects.size());
    EXPECT_FLOAT_EQ(0, s.shield[1]);
    EXPECT_FLOAT_EQ(60, s.part(ShipSlot_ArmorBack)->armor);
    EXPECT_FLOAT_EQ(80, s.part(ShipSlot_ArmorFront)->armor);
    EXPECT_FLOAT_EQ(200, s.hull);
}

TEST(ShipRulesTest, ThePartAimedAtIsHitWhenShieldAndArmourAreGone)
{
    ShipBody s = Fighter();
    s.shield[0] = 0;
    s.part(ShipSlot_ArmorFront)->armor = 0;
    hitShip(&s, Blaster(), 45, false, ShipSlot_Engine, 0.99f);
    EXPECT_FLOAT_EQ(0, s.part(ShipSlot_Engine)->armor);
    EXPECT_FLOAT_EQ(25, s.part(ShipSlot_Engine)->hits);
    EXPECT_FALSE(s.disabled());
    // the rest goes through it
    hitShip(&s, Blaster(), 45, false, ShipSlot_Engine, 0.99f);
    EXPECT_TRUE(s.disabled());
    EXPECT_FLOAT_EQ(180, s.hull);
}

TEST(ShipRulesTest, HalfOfTheRestHitsTheHull)
{
    int hull = 0;
    for (int i = 0; i < 100; ++i)
    {
        ShipBody s = Fighter();
        s.shield[0] = 0;
        s.part(ShipSlot_ArmorFront)->armor = 0;
        hitShip(&s, Blaster(), 10, false, ShipSlot_None, (i + 0.5f) / 100);
        hull += s.hull < 200;
    }
    EXPECT_NEAR(50, hull, 1);
}

// Without energy a part does nothing, but it is still there to be hit.
TEST(ShipRulesTest, APartWithoutEnergyCanBeAimedAt)
{
    ShipBody s = Fighter();
    s.shield[0] = 0;
    s.part(ShipSlot_ArmorFront)->armor = 0;
    s.part(ShipSlot_Engine)->powered = false;
    hitShip(&s, Blaster(), 45, false, ShipSlot_Engine, 0.99f);
    EXPECT_FLOAT_EQ(25, s.part(ShipSlot_Engine)->hits);
}

// A corvette is hit where one aims, and only gone with the last part that can be aimed at.
TEST(ShipRulesTest, ACapitalShipBreaksPartByPart)
{
    ShipBody s;
    s.capital = true;
    s.hull = s.maxHull = 1000;
    for (int slot : {int(ShipSlot_Reactor), int(ShipSlot_Bridge), ShipSlot_Weapon0 + 1})
    {
        ShipPart p;
        p.hits = p.maxHits = 100;
        p.targetable = true;
        s.parts[slot] = p;
    }
    s.parts[ShipSlot_Shield2].hits = s.parts[ShipSlot_Shield2].maxHits = 100;    // can't be aimed at: it doesn't count

    auto effects = hitShip(&s, Blaster(), 5000, false, ShipSlot_Reactor, 0.5f);
    EXPECT_FLOAT_EQ(0, s.part(ShipSlot_Reactor)->hits);
    EXPECT_NEAR(667, s.hull, 1);
    EXPECT_EQ(ShipHitEffect::Hull, effects.back().what);
    EXPECT_TRUE(s.disabled());

    hitShip(&s, Blaster(), 5000, false, ShipSlot_Weapon0 + 1, 0.5f);
    hitShip(&s, Blaster(), 60, false, ShipSlot_Bridge, 0.5f);
    EXPECT_FALSE(s.destroyed());
    hitShip(&s, Blaster(), 60, false, ShipSlot_Bridge, 0.5f);
    EXPECT_TRUE(s.destroyed());
}

TEST(ShipRulesTest, ItIsDestroyedWithoutHull)
{
    ShipBody s = Fighter();
    hitShip(&s, Blaster(), 5000, false, ShipSlot_None, 0.99f);
    EXPECT_TRUE(s.destroyed());
    // nothing more happens to it
    EXPECT_TRUE(hitShip(&s, Blaster(), 0, false, ShipSlot_None, 0.99f).empty());
}

TEST(ShipRulesTest, ShieldsComeBackWhileTheGeneratorWorks)
{
    ShipBody s = Fighter();
    s.shield[0] = 50;
    s.capacitor = 100;
    EXPECT_TRUE(rechargeShip(&s, 2));
    EXPECT_FLOAT_EQ(70, s.shield[0]);
    EXPECT_FLOAT_EQ(140, s.capacitor);
    s.part(ShipSlot_Shield)->hits = 0;
    s.part(ShipSlot_Capacitor)->hits = 0;
    EXPECT_FALSE(rechargeShip(&s, 2));
    EXPECT_FLOAT_EQ(70, s.shield[0]);
    s = Fighter();
    EXPECT_FALSE(rechargeShip(&s, 2));
}

TEST(ShipRulesTest, ABrokenPartWorksHalfAsWellAsAWholeOne)
{
    ShipBody s = Fighter();
    s.capacitor = 100;
    s.shield[0] = 50;
    const float whole = s.capacitorRecharge;
    ShipPart* capacitor = s.part(ShipSlot_Capacitor);
    capacitor->hits = capacitor->maxHits * 0.2f;
    EXPECT_NEAR(0.6f, capacitor->performance(), 0.001f);
    rechargeShip(&s, 1);
    EXPECT_NEAR(100 + whole * 0.6f, s.capacitor, 0.001f);
    s.part(ShipSlot_Shield)->hits = 0.01f;
    EXPECT_NEAR(0.5f, s.part(ShipSlot_Shield)->performance(), 0.001f);
    capacitor->hits = 0;
    EXPECT_FLOAT_EQ(0, capacitor->performance());
}

TEST(ShipRulesTest, ARescuedShipCanDefendItself)
{
    ShipBody s = Fighter();
    s.hull = 0;
    s.capacitor = 0;
    s.part(ShipSlot_Capacitor)->hits = 0;
    rescueShip(&s);
    EXPECT_FLOAT_EQ(s.maxHull / 4, s.hull);
    EXPECT_FLOAT_EQ(s.maxCapacitor, s.capacitor);
    EXPECT_FLOAT_EQ(s.part(ShipSlot_Capacitor)->maxHits / 2, s.part(ShipSlot_Capacitor)->hits);
    EXPECT_FALSE(s.disabled());
}

TEST(ShipRulesTest, AStationMendsAShareOfTheDamage)
{
    ShipBody s = Fighter();
    s.hull = 100;
    s.part(ShipSlot_Engine)->hits = 10;
    EXPECT_FLOAT_EQ(140, shipDamagePoints(s));
    mendShip(&s, 0.5f);
    EXPECT_FLOAT_EQ(150, s.hull);
    EXPECT_FLOAT_EQ(30, s.part(ShipSlot_Engine)->hits);
    mendShip(&s, 1);
    EXPECT_FLOAT_EQ(0, shipDamagePoints(s));
}

TEST(ShipRulesTest, APartGoesWhereTheChassisHasRoomForIt)
{
    EXPECT_TRUE(shipPartFits("wpn_0", "wpn_0"));
    EXPECT_TRUE(shipPartFits("eng_0", "eng_1, eng_0"));
    EXPECT_FALSE(shipPartFits("wpn_1", "wpn_0"));
    EXPECT_FALSE(shipPartFits("wpn_0", "wpn_01"));
    EXPECT_FALSE(shipPartFits("", "wpn_0"));
}

TEST(ShipRulesTest, TheReactorsEnergyGoesToTheEngineFirst)
{
    ShipBody s = Fighter();
    for (auto& p : s.parts) p.second.energy = 0;
    s.reactor = 1000;
    s.part(ShipSlot_Engine)->energy = 600;
    s.part(ShipSlot_Shield)->energy = 500;
    s.part(ShipSlot_Capacitor)->energy = 400;
    s.power();
    EXPECT_TRUE(s.works(ShipSlot_Engine));
    EXPECT_FALSE(s.works(ShipSlot_Shield));
    EXPECT_TRUE(s.works(ShipSlot_Capacitor));
    s.reactor = 1500;
    s.power();
    EXPECT_TRUE(s.works(ShipSlot_Shield));
}

TEST(ShipRulesTest, ABoosterBurnsItsEnergyAndGetsItBack)
{
    ShipBody s = Fighter();
    EXPECT_FALSE(canBoost(s));      // it has none
    ShipPart booster;
    booster.hits = booster.maxHits = 100;
    s.parts[ShipSlot_Booster] = booster;
    s.booster = s.maxBooster = 800;
    s.boosterUse = 80;
    s.boosterRecharge = 20;
    EXPECT_TRUE(canBoost(s));

    s.boosts = true;
    EXPECT_TRUE(burnBooster(&s, 9));
    EXPECT_FLOAT_EQ(80, s.booster);
    rechargeShip(&s, 1);            // nothing comes back while it burns
    EXPECT_FLOAT_EQ(80, s.booster);
    EXPECT_FALSE(burnBooster(&s, 1));
    EXPECT_FALSE(s.boosts);
    EXPECT_FLOAT_EQ(0, s.booster);
    EXPECT_FALSE(canBoost(s));
    rechargeShip(&s, 3);
    EXPECT_FALSE(canBoost(s));      // less than a second's
    rechargeShip(&s, 1);
    EXPECT_FLOAT_EQ(80, s.booster);
    EXPECT_TRUE(canBoost(s));

    s.boosts = true;
    s.part(ShipSlot_Booster)->hits = 0;
    EXPECT_FALSE(burnBooster(&s, 0.1f));
}

TEST(ShipRulesTest, ALauncherIsNoGun)
{
    ShipPart p;
    p.maxDamage = 1000;
    EXPECT_TRUE(p.isGun());
    p.ordnance = ShipPart::Missiles;
    EXPECT_FALSE(p.isGun());
}
