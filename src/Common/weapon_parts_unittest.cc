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

#include "Common/WeaponParts.h"

#include <gtest/gtest.h>

TEST(WeaponPartsTest, ByTheirTemplate)
{
    EXPECT_TRUE(common::IsWeaponPart("object/tangible/component/weapon/shared_projectile_pistol_barrel_quest.iff"));
    EXPECT_FALSE(common::IsWeaponPart("object/tangible/component/weapon/lightsaber/shared_lightsaber_refined_crystal_pack.iff"));
    EXPECT_FALSE(common::IsWeaponPart("object/tangible/component/armor/shared_armor_layer_blast.iff"));
    EXPECT_FALSE(common::IsWeaponPart("object/weapon/melee/knife/shared_knife_dagger.iff"));
}
