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

#include <gtest/gtest.h>

#include "Common/ShipRooms.h"

using namespace common;

// Who sits where has what the client reads from his state.
TEST(ShipRoomsTest, EverySeatHasItsState)
{
    EXPECT_EQ(0x20000000ull, shipSeatState(ShipSeat_Fighter));
    EXPECT_EQ(0x40000000ull, shipSeatState(ShipSeat_Operations));
    EXPECT_EQ(0x80000000ull, shipSeatState(ShipSeat_UpperTurret));
    EXPECT_EQ(0x80000000ull, shipSeatState(ShipSeat_LowerTurret));
    EXPECT_EQ(0x100000000ull, shipSeatState(ShipSeat_None));
    EXPECT_EQ(0x200000000ull, shipSeatState(ShipSeat_Pilot));
}

TEST(ShipRoomsTest, APilotFiresEverythingButTurrets)
{
    for(uint32_t seat : {ShipSeat_Fighter, ShipSeat_Pilot})
    {
        EXPECT_TRUE(mayFire(seat, 12, false));
        EXPECT_TRUE(mayFire(seat, 14, false));
        EXPECT_FALSE(mayFire(seat, 12, true));
        EXPECT_FALSE(mayFire(seat, 13, true));
    }
}

TEST(ShipRoomsTest, AGunnerFiresTheWeaponOfHisTurret)
{
    EXPECT_EQ(12, shipTurretWeapon(ShipSeat_UpperTurret));
    EXPECT_EQ(13, shipTurretWeapon(ShipSeat_LowerTurret));
    EXPECT_EQ(-1, shipTurretWeapon(ShipSeat_Pilot));
    // the gunner of a fighter: its second gun, which its pilot can't fire
    EXPECT_EQ(13, shipTurretWeapon(ShipSeat_FighterGunner));
    EXPECT_TRUE(mayFire(ShipSeat_FighterGunner, 13, true));
    EXPECT_FALSE(mayFire(ShipSeat_FighterGunner, 12, false));
    EXPECT_FALSE(mayFire(ShipSeat_Fighter, 13, true));
    EXPECT_EQ(1ull << 31, shipSeatState(ShipSeat_FighterGunner));
    EXPECT_TRUE(mayFire(ShipSeat_UpperTurret, 12, true));
    EXPECT_FALSE(mayFire(ShipSeat_UpperTurret, 13, true));
    EXPECT_FALSE(mayFire(ShipSeat_LowerTurret, 12, true));
    EXPECT_FALSE(mayFire(ShipSeat_LowerTurret, 14, false));
}

TEST(ShipRoomsTest, WhoStandsAboutFiresNothing)
{
    EXPECT_FALSE(mayFire(ShipSeat_None, 12, true));
    EXPECT_FALSE(mayFire(ShipSeat_Operations, 14, false));
}

TEST(ShipRoomsTest, AKitMendsWhatItIsForAndOneOfThemEverything)
{
    EXPECT_TRUE(isKitFor("engine", 1));
    EXPECT_FALSE(isKitFor("engine", 0));
    EXPECT_TRUE(isKitFor("weapon", ShipSlot_Weapon0));
    EXPECT_TRUE(isKitFor("weapon", ShipSlot_Weapon7));
    EXPECT_FALSE(isKitFor("weapon", 6));
    EXPECT_TRUE(isKitFor("weapon_capacitor", 6));
    EXPECT_TRUE(isKitFor("armor", 5));
    EXPECT_TRUE(isKitFor("chassis", ShipSlot_Hull));
    for(int slot : {0, 1, 2, 3, 4, 5, 6, 7, 8, 12, 19, static_cast<int>(ShipSlot_Hull)})
    {
        EXPECT_TRUE(isKitFor("ship", slot));
        EXPECT_FALSE(isKitFor("plasma_conduit", slot));
    }
    EXPECT_FALSE(isKitFor("ship", 9));      // the bridge: nothing breaks there
}

TEST(ShipRoomsTest, AChargeMendsAPoint)
{
    float hits = 20;
    EXPECT_FLOAT_EQ(30, mendWith(30, &hits, 100));
    EXPECT_FLOAT_EQ(50, hits);
    EXPECT_FLOAT_EQ(50, mendWith(500, &hits, 100));
    EXPECT_FLOAT_EQ(100, hits);
    EXPECT_FLOAT_EQ(0, mendWith(10, &hits, 100));
}

TEST(ShipRoomsTest, WhatFightsDoInside)
{
    using namespace common;
    EXPECT_FLOAT_EQ(1, burstChance(0));
    EXPECT_GT(0.2f, burstChance(0.01f));
    EXPECT_FLOAT_EQ(0, breachChance(0));        // it is gone
    EXPECT_NEAR(0.02f, breachChance(1), 0.001f);
    EXPECT_GT(breachChance(0.2f), breachChance(0.6f));
    EXPECT_EQ(50, insideDamage(1000, 1000, 0.05f));
    EXPECT_EQ(20, insideDamage(120, 1000, 0.05f));  // down to a tenth
    EXPECT_EQ(0, insideDamage(100, 1000, 0.05f));
    EXPECT_EQ(0, insideDamage(30, 1000, 0.05f));    // he had less before
}
