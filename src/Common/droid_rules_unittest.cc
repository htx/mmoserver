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

#include "Common/DroidRules.h"

#include <gtest/gtest.h>

using namespace common;

namespace {

std::string Component(const std::string& name)
{
	return "object/tangible/component/droid/shared_" + name + ".iff";
}

DroidParts Part(const std::string& name, const std::map<std::string, double>& crafted = {})
{
	return DroidPartOf(Component(name), crafted);
}

}

TEST(DroidRulesTest, WhatThePartsGive) {
	EXPECT_EQ(DroidParts({{"combat_rating", 95.5}}), Part("combat_module", {{"combat_module_rating", 95.5}, {"mechanism_quality", 3}}));
	EXPECT_EQ(DroidParts({{"storage_module_rating", 7.2}}), Part("item_storage_module_4", {{"storage_module_rating", 7.2}}));
	EXPECT_EQ(DroidParts({{"struct_module_rating", 6}}), Part("struct_maint_module_2", {{"storage_module_rating", 6}}));
	EXPECT_EQ(DroidParts({{"droid_effect_foam", 1}}), Part("performer_effects_a"));
	EXPECT_EQ(DroidParts({{"droid_effect_doves", 1}}), Part("performer_effects_aa"));
	EXPECT_EQ(DroidParts({{"ai_diction", 5}}), Part("personality_module_stupid"));
	EXPECT_EQ(DroidParts({{"stimpack_capacity", 80}, {"stimpack_speed", 9.5}}), Part("stimpack_dispensor", {{"stimpack_capacity", 80}, {"stimpack_speed", 9.5}}));
	EXPECT_TRUE(Part("droid_brain", {{"mechanism_quality", 3}}).empty());
	EXPECT_TRUE(DroidPartOf("object/tangible/food/shared_combat_module.iff", {}).empty());
}

TEST(DroidRulesTest, PartsOfAKindAddUpWithTheirDecimals) {
	DroidParts parts;
	AddDroidParts(parts, Part("harvest_module", {{"harvest_power", 17.5}}));
	AddDroidParts(parts, Part("harvest_module", {{"harvest_power", 17.5}}));
	EXPECT_EQ(35, DroidPart(parts, "harvest_power"));
	for (int i = 0; i < 6; ++i)
	{
		AddDroidParts(parts, Part("combat_module", {{"combat_module_rating", 110}}));
	}
	EXPECT_EQ(600, DroidPart(parts, "combat_rating"));
	// a cluster brings what is in it, and nothing of its own
	AddDroidParts(parts, Part("combat_socket_bank", {{"harvest_power", 20}, {"decayrate", 9}, {"hitpoints", 120}}));
	EXPECT_EQ(55, DroidPart(parts, "harvest_power"));
	EXPECT_EQ(0u, parts.count("decayrate"));
	// the maintenance modules don't
	AddDroidParts(parts, Part("struct_maint_module_1", {{"structure_maintenance_mod", 5}}));
	AddDroidParts(parts, Part("struct_maint_module_1", {{"structure_maintenance_mod", 4}}));
	EXPECT_EQ(5, DroidPart(parts, "struct_module_rating"));
	EXPECT_EQ(0, DroidPart(parts, "medpower"));
}

TEST(DroidRulesTest, WhatFitsWhere) {
	const std::string service = Component("droid_service_module_base"), combat = Component("droid_combat_service_module_base");
	EXPECT_TRUE(DroidPartFits(service, Component("medic_module_3")));
	EXPECT_FALSE(DroidPartFits(service, Component("combat_module")));
	EXPECT_TRUE(DroidPartFits(combat, Component("combat_module")));
	EXPECT_FALSE(DroidPartFits(combat, Component("armor_module_2")));
	EXPECT_FALSE(DroidPartFits(combat, Component("combat_socket_bank")));
	EXPECT_FALSE(DroidPartFits(combat, Component("droid_brain")));
	EXPECT_FALSE(DroidPartFits(combat, "object/tangible/item/shared_melon.iff"));
	EXPECT_TRUE(DroidPartFits(Component("defensive_module_base"), Component("armor_module_2")));
	EXPECT_FALSE(DroidPartFits(Component("personality_module_base"), Component("armor_module_2")));
	EXPECT_TRUE(DroidPartFits(Component("combat_socket_bank"), Component("combat_socket_bank")));
	EXPECT_FALSE(DroidPartFits(Component("socket_bank"), Component("combat_socket_bank")));
	EXPECT_TRUE(DroidPartFits(Component("droid_brain"), Component("droid_brain")));
	EXPECT_FALSE(DroidPartFits(Component("droid_brain"), Component("combat_socket_bank")));
	const std::string repair = "object/tangible/component/droid/repair/shared_";
	EXPECT_TRUE(DroidPartFits(repair + "diagnostic_circuit.iff", repair + "diagnostic_circuit_advanced.iff"));
	EXPECT_FALSE(DroidPartFits(repair + "diagnostic_circuit.iff", repair + "repair_unit_casing.iff"));
	EXPECT_TRUE(DroidPartFits(repair + "capacitor_low_discharge.iff", repair + "capacitor_high_discharge.iff"));
	EXPECT_TRUE(DroidPartFits("steel", "whatever the client allows"));
}

TEST(DroidRulesTest, Levels) {
	const int levels[] = {0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 6};
	for (int i = 0; i < 14; ++i)
	{
		EXPECT_EQ(levels[i], DroidLevel(i)) << i;
	}
	EXPECT_EQ(1, DroidLevel(2.99));
	EXPECT_EQ(10, DroidStorage(13));
	EXPECT_EQ(20, DroidData(1.5));
	EXPECT_EQ(20, DroidArmor(26));
	EXPECT_EQ(4, DroidArmor(1));
	EXPECT_DOUBLE_EQ(0.55, DroidMedical(1));
}

// "Droid Combat Module Usage" and "Droid Models" on the swganh wiki.
TEST(DroidRulesTest, HowTheyFight) {
	const DroidFight r3 = DroidFighting(DroidCombat_Astromech, 4500, 4500, 600);
	EXPECT_EQ(160, r3.minDamage);
	EXPECT_EQ(170, r3.maxDamage);
	EXPECT_NEAR(1.5, r3.seconds, 0.001);
	EXPECT_NEAR(0.41, r3.toHit, 0.001);
	const DroidFight weak = DroidFighting(DroidCombat_Astromech, 3375, 4500, 0);
	EXPECT_EQ(1, weak.maxDamage);
	EXPECT_NEAR(2.0, weak.seconds, 0.001);
	EXPECT_NEAR(0.33, weak.toHit, 0.001);
	const DroidFight dz70 = DroidFighting(DroidCombat_Fighter, 3200, 3200, 110);
	EXPECT_EQ(112, dz70.minDamage);
	EXPECT_EQ(118, dz70.maxDamage);
	EXPECT_NEAR(0.75, dz70.seconds, 0.001);
	const DroidFight le = DroidFighting(DroidCombat_Repair, 6000, 6000, 330);
	EXPECT_EQ(69, le.minDamage);
	EXPECT_EQ(85, le.maxDamage);
	EXPECT_EQ(0, DroidFighting(DroidCombat_None, 50, 55, 300).maxDamage);
	EXPECT_EQ(1125, DroidPool(1125, 4500, 0));
	EXPECT_EQ(4500, DroidPool(1125, 4500, 100));
}

// Out of "Vitality Pack Testing": lost, strength, the most afterwards out of 100.
TEST(DroidRulesTest, VitalityPacks) {
	const int tests[][3] = {{8, 80, 99}, {80, 80, 95}, {80, 37, 84}, {26, 80, 99}, {26, 37, 95}, {26, 61, 98}, {10, 37, 98}, {18, 92, 99},
		{26, 49, 95}, {20, 38, 96}, {42, 92, 98}, {56, 92, 97}, {34, 60, 97}, {10, 50, 99}, {18, 49, 97}, {30, 65, 97}, {30, 20, 94}, {26, 77, 99}};
	for (const auto& test : tests)
	{
		EXPECT_EQ(test[2], VitalityAfterPack(100 - test[0], 100, test[1])) << test[0] << " lost, pack " << test[1];
	}
	EXPECT_EQ(88, VitalityAfterPack(88, 88, 90));
	EXPECT_EQ(1, VitalityAfterPack(0, 1, 5));
	EXPECT_DOUBLE_EQ(0.75, VitalityFactor(74));
	EXPECT_DOUBLE_EQ(0.25, VitalityFactor(0));
}

TEST(DroidRulesTest, Modules) {
	EXPECT_EQ(3, StimpackWait(19));
	EXPECT_EQ(60, StimpackWait(0));
	EXPECT_EQ(1, StimpackWait(60));
	EXPECT_EQ(10, DroidTraps(20));
	EXPECT_EQ(60, DroidTraps(120));
	EXPECT_NEAR(0.25, DroidHarvestBonus(100, 10), 0.01);
	EXPECT_NEAR(0.20, DroidHarvestBonus(100, 40), 0.01);
	EXPECT_EQ(2, DroidStructures(5));
	EXPECT_EQ(10, DroidStructures(15));
	EXPECT_FALSE(DroidLeavesPlanet(10));
	EXPECT_EQ(900, MaintenanceSeconds(false, 0));
	EXPECT_EQ(900 + 144, MaintenanceSeconds(false, 432));
	EXPECT_EQ(2900, MaintenanceSeconds(false, 433));
	EXPECT_EQ(6033, MaintenanceSeconds(true, 0));
}

TEST(DroidRulesTest, Commands) {
	DroidWords words = DefaultDroidWords(true, false);
	EXPECT_EQ(DroidCommand_Follow, DroidCommandFor(words, "", "follow"));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(words, "", "Follow"));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(words, "", "follow me"));
	EXPECT_EQ(DroidCommand_Attack, DroidCommandFor(words, "Benny", "Benny attack"));
	EXPECT_EQ(DroidCommand_Attack, DroidCommandFor(words, "Benny", "(Benny) attack"));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(words, "Benny", "(Bob) attack"));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(words, "", "(Bob) attack"));
	words[DroidCommand_Follow] = "Benny heel";
	EXPECT_EQ(DroidCommand_Follow, DroidCommandFor(words, "Benny", "Benny heel"));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(words, "Benny", "heel"));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(words, "Benny", ""));
	EXPECT_EQ(DroidCommand_None, DroidCommandFor(DefaultDroidWords(false, false), "", "attack"));
}

TEST(DroidRulesTest, ItsNameIsLearned) {
	EXPECT_EQ("", DroidNameFrom({"Benny stay", "Benny follow", "Benny attack"}));
	EXPECT_EQ("Benny", DroidNameFrom({"stay", "Benny stay", "Benny follow", "Benny attack", "Benny guard"}));
	EXPECT_EQ("", DroidNameFrom({"Benny stay", "Benny follow", "benny attack", "Benny guard"}));
	EXPECT_EQ("", DroidNameFrom({"R2 stay", "R2 follow", "R2 attack", "R2 guard"}));
	EXPECT_EQ("", DroidNameFrom({"stay", "follow", "attack", "guard"}));
}
