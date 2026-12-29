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

#include "Common/DroidPrograms.h"
#include "Common/PilotCommands.h"

#include <set>

#include <gtest/gtest.h>

using namespace common;

namespace {

ShipPart Part(float hits, float energy)
{
    ShipPart p;
    p.hits = p.maxHits = hits;
    p.energy = energy;
    return p;
}

ShipBody Fighter()
{
    ShipBody s;
    s.hull = s.maxHull = 1000;
    s.shield[0] = s.maxShield[0] = s.shield[1] = s.maxShield[1] = 100;
    s.shieldRecharge = 10;
    s.capacitor = s.maxCapacitor = 300;
    s.capacitorRecharge = 20;
    s.reactor = 1000;
    s.parts[ShipSlot_Reactor] = Part(50, 0);
    s.parts[ShipSlot_Engine] = Part(50, 300);
    s.parts[ShipSlot_Shield] = Part(50, 200);
    s.parts[ShipSlot_Capacitor] = Part(50, 100);
    s.parts[ShipSlot_Weapon0] = Part(50, 150);
    s.parts[ShipSlot_Weapon0].maxDamage = 100;
    s.parts[ShipSlot_Weapon0].shotEnergy = 10;
    s.parts[ShipSlot_DroidInterface] = Part(50, 100);
    s.power();
    return s;
}

std::string Execute(ShipBody* s, const char* name)
{
    const DroidProgram* p = droidProgram(std::string("droidcommand_") + name);
    return p ? runDroidProgram(s, *p).refused : "no such program";
}

}  // namespace

TEST(DroidPrograms, AreAllDifferentAndFitIntoTheSmallestMemoryButTheEmergencies)
{
    std::set<std::string> names;
    for (const DroidProgram& p : droidPrograms())
    {
        EXPECT_TRUE(names.insert(p.name).second) << p.name;
        EXPECT_EQ(p.units > droidMemory(1), p.units == 25 || p.units == 35) << p.name;
        EXPECT_LE(p.units, droidMemory(2));
    }
    EXPECT_EQ(52u, names.size());
    EXPECT_EQ(nullptr, droidProgram("droidcommand_"));
}

TEST(DroidPrograms, MemoryGoesByTheLevel)
{
    EXPECT_EQ(20, droidMemory(1));
    EXPECT_EQ(150, droidMemory(6));
    EXPECT_EQ(0, droidMemoryLevel(0));
    EXPECT_EQ(1, droidMemoryLevel(1));
    EXPECT_EQ(3, droidMemoryLevel(6));
    EXPECT_EQ(6, droidMemoryLevel(12));
}

TEST(DroidPrograms, AstromechsGoIntoFourKindsOfShips)
{
    EXPECT_TRUE(shipTakesAstromech("player_xwing"));
    EXPECT_TRUE(shipTakesAstromech("player_ywing_longprobe"));
    EXPECT_TRUE(shipTakesAstromech("player_prototype_z95"));
    EXPECT_FALSE(shipTakesAstromech("player_awing"));
    EXPECT_FALSE(shipTakesAstromech("player_tiefighter"));
}

TEST(DroidPrograms, OverloadedReactorMakesMore)
{
    ShipBody s = Fighter();
    EXPECT_EQ("", Execute(&s, "reactoroverloadfour"));
    EXPECT_FLOAT_EQ(1900, s.reactorOutput());
    EXPECT_EQ("component_already_modified", Execute(&s, "reactoroverloadone"));
    EXPECT_EQ("", Execute(&s, "reactornormalize"));
    EXPECT_FLOAT_EQ(1000, s.reactorOutput());
}

TEST(DroidPrograms, OverloadedWeaponsNeedMoreThanThereIsWithoutTheReactor)
{
    ShipBody s = Fighter();
    EXPECT_EQ("", Execute(&s, "weaponoverloadfour"));
    EXPECT_FLOAT_EQ(750, s.parts[ShipSlot_Weapon0].needs());
    EXPECT_FLOAT_EQ(50, s.parts[ShipSlot_Weapon0].shotNeeds());
    EXPECT_FALSE(s.works(ShipSlot_Weapon0));
    EXPECT_EQ("", Execute(&s, "reactoroverloadfour"));
    EXPECT_TRUE(s.works(ShipSlot_Weapon0));
    EXPECT_EQ("", Execute(&s, "reactornormalize"));
    EXPECT_FALSE(s.works(ShipSlot_Weapon0));
    // and they come back although they have no energy
    EXPECT_EQ("", Execute(&s, "weaponnormalize"));
    EXPECT_TRUE(s.works(ShipSlot_Weapon0));
}

TEST(DroidPrograms, TunedEngineNeedsLess)
{
    ShipBody s = Fighter();
    EXPECT_EQ("", Execute(&s, "engineefficiencytwo"));
    EXPECT_FLOAT_EQ(240, s.parts[ShipSlot_Engine].needs());
    EXPECT_FLOAT_EQ(0.9f, s.parts[ShipSlot_Engine].general);
}

TEST(DroidPrograms, CapacitorHoldsMoreAndFillsFaster)
{
    ShipBody s = Fighter();
    EXPECT_EQ("", Execute(&s, "weapcappoweruptwo"));
    EXPECT_FLOAT_EQ(450, s.mostCapacitor());
    EXPECT_TRUE(rechargeShip(&s, 1));
    EXPECT_FLOAT_EQ(330, s.capacitor);
    EXPECT_FLOAT_EQ(100 / 1.5f, s.parts[ShipSlot_Capacitor].needs());
    EXPECT_EQ("", Execute(&s, "weapcapequalize"));
    EXPECT_FLOAT_EQ(300, s.capacitor);
}

TEST(DroidPrograms, ShieldsShift)
{
    ShipBody s = Fighter();
    EXPECT_EQ("", Execute(&s, "shieldadjustfrontfour"));
    EXPECT_FLOAT_EQ(150, s.maxShield[0]);
    EXPECT_FLOAT_EQ(50, s.maxShield[1]);
    EXPECT_FLOAT_EQ(100, s.shield[0]);
    EXPECT_FLOAT_EQ(50, s.shield[1]);
    EXPECT_EQ("component_already_modified", Execute(&s, "shieldadjustrearone"));
    EXPECT_EQ("", Execute(&s, "shieldnormalize"));
    EXPECT_FLOAT_EQ(100, s.maxShield[1]);
}

TEST(DroidPrograms, EnergyMovesAndWhatDoesNotFitIsLost)
{
    ShipBody s = Fighter();
    s.shield[0] = 30;
    EXPECT_EQ("", Execute(&s, "shieldbacktofrontfifty"));
    EXPECT_FLOAT_EQ(80, s.shield[0]);
    EXPECT_FLOAT_EQ(50, s.shield[1]);
    EXPECT_EQ("", Execute(&s, "shieldbacktofronthundred"));
    EXPECT_FLOAT_EQ(100, s.shield[0]);
    EXPECT_FLOAT_EQ(0, s.shield[1]);
    EXPECT_EQ("no_back_shield_energy", Execute(&s, "shieldbacktofronttwenty"));

    s.shield[0] = 90;
    EXPECT_EQ("", Execute(&s, "weapcaptoshieldone"));
    EXPECT_FLOAT_EQ(225, s.capacitor);
    EXPECT_NEAR(96.8f, s.shield[0], 0.1f);
    EXPECT_NEAR(68.2f, s.shield[1], 0.1f);

    s.shield[0] = 0;
    s.shield[1] = 40;
    s.capacitor = 40;
    EXPECT_EQ("", Execute(&s, "shieldemergencyfront"));
    EXPECT_FLOAT_EQ(60, s.shield[0]);
    EXPECT_FLOAT_EQ(10, s.shield[1]);
    EXPECT_FLOAT_EQ(10, s.capacitor);
}

TEST(DroidPrograms, SayWhatIsMissingOrBroken)
{
    ShipBody s = Fighter();
    s.parts[ShipSlot_Weapon0].hits = 0;
    EXPECT_EQ("droid_command_weapons_too_damaged", Execute(&s, "weaponoverloadone"));
    s.parts.erase(ShipSlot_Weapon0);
    EXPECT_EQ("droid_component_not_installed", Execute(&s, "weaponoverloadone"));
    s.parts[ShipSlot_Shield].hits = 0;
    EXPECT_EQ("droid_component_too_damaged", Execute(&s, "shieldnormalize"));
}

TEST(DroidPrograms, NothingIsLeftAfterAReset)
{
    ShipBody s = Fighter();
    for (const char* p : {"reactoroverloadfour", "engineoverloadone", "weaponoverloadtwo", "weapcappowerupfour", "shieldadjustrearthree"}) EXPECT_EQ("", Execute(&s, p));
    s.strain = pilotStrain(PilotCommand::Thrust);
    resetShip(&s);
    EXPECT_FLOAT_EQ(1000, s.reactorOutput());
    EXPECT_FLOAT_EQ(300, s.mostCapacitor());
    EXPECT_FLOAT_EQ(s.maxShield[0], s.maxShield[1]);
    EXPECT_TRUE(s.works(ShipSlot_Weapon0));
}

TEST(PilotCommands, AMasterMissesTheFirstNever)
{
    EXPECT_GE(tryPilotCommand(100, 1, 0.999f), 0);
    EXPECT_LT(tryPilotCommand(20, 1, 0.61f), 0);
    EXPECT_GT(tryPilotCommand(20, 1, 0.61f), kBadMiss);
    EXPECT_LE(tryPilotCommand(20, 1, 0.95f), kBadMiss);
    EXPECT_LT(tryPilotCommand(100, 3, 0.85f), 0);
    EXPECT_NEAR(1, tryPilotCommand(20, 1, 0), 0.001f);
}

TEST(PilotCommands, StrainsTheShip)
{
    ShipBody s = Fighter();
    s.shield[0] = s.shield[1] = 50;
    s.capacitor = 100;
    s.strain = pilotStrain(PilotCommand::Shields);
    EXPECT_TRUE(rechargeShip(&s, 1));
    EXPECT_FLOAT_EQ(75, s.shield[0]);
    EXPECT_FLOAT_EQ(100, s.capacitor);

    s.strain = pilotStrain(PilotCommand::Thrust);
    s.power();
    EXPECT_FALSE(s.works(ShipSlot_Weapon0));
    EXPECT_TRUE(s.works(ShipSlot_Engine));
    rechargeShip(&s, 1);
    EXPECT_FLOAT_EQ(75, s.shield[0]);     // they keep what they have

    s.strain = ShipBody::Strain();
    s.strain.down = true;
    s.power();
    EXPECT_TRUE(s.disabled());
    EXPECT_FALSE(s.works(ShipSlot_Shield));
    s.strain.down = false;
    s.power();
    EXPECT_FALSE(s.disabled());
    EXPECT_TRUE(s.works(ShipSlot_Weapon0));
}

TEST(PilotCommands, ShareTheDamage)
{
    ShipBody s = Fighter();
    s.parts[ShipSlot_Engine].hits = 0;
    EXPECT_TRUE(shareDamage(&s, &s, 0.1f));
    EXPECT_FLOAT_EQ(25, s.parts[ShipSlot_Engine].hits);
    float lost = 0;
    for (const auto& p : s.parts) lost += brokenPoints(p.second);
    EXPECT_NEAR(50, lost, 0.01f);       // 25 it still lacks, 25 the others gave
    EXPECT_FALSE(s.disabled());

    ShipBody whole = Fighter();
    EXPECT_FALSE(shareDamage(&whole, &whole, 1));

    ShipBody mate = Fighter();
    mate.parts[ShipSlot_Reactor].hits = 10;
    EXPECT_TRUE(shareDamage(&mate, &whole, -0.5f));
    EXPECT_FLOAT_EQ(30, mate.parts[ShipSlot_Reactor].hits);
    lost = 0;
    for (const auto& p : whole.parts) lost += brokenPoints(p.second);
    EXPECT_NEAR(40, lost, 0.01f);
}

TEST(PilotCommands, JumpStartFillsAFriendsShields)
{
    ShipBody s = Fighter(), mate = Fighter();
    mate.shield[0] = mate.shield[1] = 0;
    s.capacitor = 150;
    jumpStart(&s, &mate, 1);
    EXPECT_FLOAT_EQ(75, mate.shield[0]);
    EXPECT_FLOAT_EQ(0, s.capacitor);
    EXPECT_FLOAT_EQ(100, s.shield[0]);
    mate.shield[0] = mate.shield[1] = 0;
    jumpStart(&s, &mate, 3);
    EXPECT_FLOAT_EQ(90, mate.shield[1]);
    EXPECT_NEAR(10, s.shield[0], 0.01f);
}

TEST(PilotCommands, PulseTakesTheCapacitorAndTheLastOneTheShields)
{
    ShipBody s = Fighter();
    const PilotPulse one = makePulse(&s, 1);
    EXPECT_FLOAT_EQ(300, one.damage);
    EXPECT_FALSE(one.hitsFriends);
    EXPECT_FLOAT_EQ(100, s.shield[0]);
    s.capacitor = 100;
    const PilotPulse three = makePulse(&s, 3);
    EXPECT_FLOAT_EQ(600, three.damage);
    EXPECT_TRUE(three.hitsFriends);
    EXPECT_FLOAT_EQ(0, s.shield[1]);
}
