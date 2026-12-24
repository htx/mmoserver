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

#include "Common/VendorRules.h"

namespace {

const common::VendorDesigns kDesigns = {
    {1, common::VendorKind_Terminal, "bulky", 10},
    {2, common::VendorKind_Droid, "bartender", 20},
    {8, common::VendorKind_Terminal, "slim", 90},
    {3, common::VendorKind_Terminal, "standard", 30},
};

std::string Texts(const common::VendorDesigns& designs)
{
    std::string texts;
    for (const common::VendorDesign& design : designs)
    {
        texts += design.text + " ";
    }
    return texts;
}

TEST(VendorRulesTest, MoreHiringMoreDesigns) {
    EXPECT_EQ("", Texts(common::DesignsFor(kDesigns, common::VendorKind_Terminal, 9)));
    EXPECT_EQ("bulky ", Texts(common::DesignsFor(kDesigns, common::VendorKind_Terminal, 10)));
    EXPECT_EQ("bulky standard slim ", Texts(common::DesignsFor(kDesigns, common::VendorKind_Terminal, 100)));
    EXPECT_EQ("bartender ", Texts(common::DesignsFor(kDesigns, common::VendorKind_Droid, 100)));
}

TEST(VendorRulesTest, OnlyKindsWithSomethingToChoose) {
    EXPECT_TRUE(common::KindsFor(kDesigns, 0).empty());
    EXPECT_EQ(std::vector<int>({common::VendorKind_Terminal}), common::KindsFor(kDesigns, 10));
    EXPECT_EQ(std::vector<int>({common::VendorKind_Terminal, common::VendorKind_Droid}), common::KindsFor(kDesigns, 100));
}

TEST(VendorRulesTest, NamesWithoutColoursAndReferences) {
    EXPECT_EQ("Mira's Shop No. 1", common::VendorName("  Mira's Shop No. 1 "));
    EXPECT_EQ("Red Shop", common::VendorName("\\#ff0000Red\\#. Shop"));
    EXPECT_EQ("Shop", common::VendorName("\\#Shop"));
    EXPECT_EQ("terminal_name:terminal_bank", common::VendorName("@terminal_name:terminal_bank"));
    EXPECT_EQ(std::string::npos, common::VendorName("\\\\#\\#ff0000a\\\\##.b").find('\\'));
}

TEST(VendorRulesTest, WhatIsNoName) {
    EXPECT_EQ("", common::VendorName(""));
    EXPECT_EQ("", common::VendorName("   "));
    EXPECT_EQ("", common::VendorName("@@ \n ..."));
    EXPECT_EQ("", common::VendorName("B\xc3\xa4" "cker"));
    EXPECT_EQ(std::string(40, 'x'), common::VendorName(std::string(40, 'x')));
    EXPECT_EQ("", common::VendorName(std::string(41, 'x')));
}

TEST(VendorRulesTest, RefusedWordsOnlyAsWholeWords) {
    const std::set<std::string> refused = {"ass", "damn"};
    EXPECT_TRUE(common::IsObscene("Damn", refused));
    EXPECT_TRUE(common::IsObscene("The DAMN'd shop", refused));
    EXPECT_TRUE(common::IsObscene("shop4ass", refused));
    EXPECT_FALSE(common::IsObscene("Glass and Brass", refused));
    EXPECT_FALSE(common::IsObscene("", refused));
}

TEST(VendorRulesTest, WhereAVendorCanStand) {
    EXPECT_STREQ("drop_npc_vendor_building", common::WhyNoVendorHere(false, false, false, false));
    EXPECT_STREQ("drop_npc_vendor_perm", common::WhyNoVendorHere(true, false, true, true));
    EXPECT_STREQ("drop_npc_vendor_perm", common::WhyNoVendorHere(true, true, false, false));
    EXPECT_STREQ("vendor_public_only", common::WhyNoVendorHere(true, true, false, true));
    EXPECT_EQ(NULL, common::WhyNoVendorHere(true, true, true, true));
}

std::string Lines(const common::VendorUpkeep& upkeep)
{
    std::string text;
    for (const std::string& line : common::UpkeepLines(upkeep))
    {
        text += line + "; ";
    }
    return text;
}

TEST(VendorRulesTest, WhatTheStatusSaysOfTheUpkeep) {
    EXPECT_EQ("Maintenance Rate: 15/hr; Maintenance Pool: 1000 (2 days, 18 hours); Condition: 100%; ", Lines({1000, 15000, 15, 15000, 1}));
    EXPECT_EQ("Maintenance Rate: 9/hr; Maintenance Pool: 8 (0 days, 0 hours); Condition: 99% (repair: 150 credits); ", Lines({8, 14850, 9, 15000, 1}));
    EXPECT_NE(std::string::npos, Lines({0, 1, 15, 15000, 1}).find("Condition: 1% (repair: 14999 credits)"));
    EXPECT_NE(std::string::npos, Lines({0, 0, 15, 15000, 1}).find("Condition: 0% (repair: 15000 credits); Deactivated"));
    EXPECT_EQ("Maintenance Rate: 0/hr; Maintenance Pool: 5; Condition: 100%; ", Lines({5, 15000, 0, 15000, 1}));
}

TEST(VendorRulesTest, AmountsFrom1To100000) {
    EXPECT_EQ(1, common::UpkeepAmount("1"));
    EXPECT_EQ(100000, common::UpkeepAmount("100000"));
    for (const char* typed : {"", "0", "100001", "999999", "-5", "+5", "5 ", " 5", "1e3", "1.5", "1000000", "4294967297"}) {
        EXPECT_EQ(0, common::UpkeepAmount(typed)) << typed;
    }
}

}  // namespace
