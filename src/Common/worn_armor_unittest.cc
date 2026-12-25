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

#include <vector>

#include "Common/WornArmor.h"

namespace {

// As item_types has them since migration 151, from the client's slot arrangements.
struct Piece {
    uint64_t slots;
    bool protects;
};
const Piece kShirt = {512, false};                  // chest1
const Piece kPlate = {1024, true};                  // chest2
const Piece kJacket = {1048, true};                 // chest2, both biceps
const Piece kWookieePlate = {34610712, true};       // chest1 to 3, hat, mouth, both biceps
const Piece kLeftBicep = {8, true};
const Piece kLeftBracer = {160, true};              // bracer_lower_l, bracer_upper_l
const Piece kChitinLeftBracer = {128, true};        // bracer_upper_l
const Piece kGloves = {262144, true};
const Piece kLongGloves = {262240, true};           // gloves, both bracer_lower
const Piece kHelmet = {34734080, true};             // hat, eyes, mouth
const Piece kLeggings = {402653184, true};          // pants1, pants2
const Piece kIthorianLeggings = {134217728, true};  // pants1
const Piece kBoots = {2147483648, true};
const Piece kBelt = {4294967296, false};

typedef std::map<std::string, const Piece*> Worn;

Worn wear(const std::vector<const Piece*>& pieces) {
    return common::ArmorByPart<const Piece>([&pieces](uint64_t slot) -> const Piece* {
        for (const Piece* piece : pieces) {
            if (piece->slots & slot) return piece->protects ? piece : nullptr;
        }
        return nullptr;
    });
}

} // namespace

TEST(WornArmorTest, APlateProtectsTheChestOverAShirt) {
    EXPECT_EQ(Worn({{"chest", &kPlate}}), wear({&kPlate}));
    EXPECT_EQ(0u, kPlate.slots & kShirt.slots);
    EXPECT_EQ(Worn({{"chest", &kPlate}}), wear({&kShirt, &kPlate}));
    EXPECT_TRUE(wear({&kShirt, &kBelt}).empty());
}

TEST(WornArmorTest, ASuitCoversEveryPart) {
    const Piece rightBicep = {16, true}, rightBracer = {320, true};
    const Worn worn = wear({&kHelmet, &kPlate, &kLeftBicep, &rightBicep, &kLeftBracer, &rightBracer, &kGloves,
                            &kLeggings, &kBoots, &kBelt, &kShirt});
    EXPECT_EQ(Worn({{"head", &kHelmet}, {"chest", &kPlate}, {"left_bicep", &kLeftBicep}, {"right_bicep", &rightBicep},
                    {"left_bracer", &kLeftBracer}, {"right_bracer", &rightBracer}, {"hands", &kGloves},
                    {"legs", &kLeggings}, {"feet", &kBoots}}), worn);
    EXPECT_EQ(Worn({{"legs", &kIthorianLeggings}}), wear({&kIthorianLeggings}));
}

TEST(WornArmorTest, SomePiecesCoverMore) {
    EXPECT_EQ(Worn({{"chest", &kJacket}, {"left_bicep", &kJacket}, {"right_bicep", &kJacket}}), wear({&kJacket}));
    EXPECT_EQ(Worn({{"head", &kWookieePlate}, {"chest", &kWookieePlate}, {"left_bicep", &kWookieePlate},
                    {"right_bicep", &kWookieePlate}}), wear({&kWookieePlate}));
    EXPECT_EQ(Worn({{"hands", &kLongGloves}, {"left_bracer", &kLongGloves}, {"right_bracer", &kLongGloves}}),
              wear({&kLongGloves}));
}

// Chitin and R.I.S. have a bracer and long gloves: both are worn, and the bracer counts.
TEST(WornArmorTest, ABracerCountsBeforeLongGloves) {
    EXPECT_EQ(0u, kLongGloves.slots & kChitinLeftBracer.slots);
    EXPECT_EQ(Worn({{"hands", &kLongGloves}, {"left_bracer", &kChitinLeftBracer}, {"right_bracer", &kLongGloves}}),
              wear({&kLongGloves, &kChitinLeftBracer}));
}

TEST(WornArmorTest, Ratings) {
    EXPECT_EQ(0, common::ArmorLevel("None"));
    EXPECT_EQ(0, common::ArmorLevel(""));
    EXPECT_EQ(1, common::ArmorLevel("Light"));
    EXPECT_EQ(2, common::ArmorLevel("medium"));
    EXPECT_EQ(3, common::ArmorLevel("Heavy"));
    EXPECT_EQ(2, common::ArmorLevel("2"));
}

TEST(WornArmorTest, WhatAPieceWeighs) {
    EXPECT_EQ(0, common::EncumbranceOf("-"));
    EXPECT_EQ(0, common::EncumbranceOf(""));
    EXPECT_EQ(0, common::EncumbranceOf("NULL"));
    EXPECT_EQ(0, common::EncumbranceOf("-5"));
    EXPECT_EQ(0, common::EncumbranceOf("99999999999"));
    EXPECT_EQ(150, common::EncumbranceOf("150"));
    EXPECT_EQ(40, common::EncumbranceOf("39.5"));
}

// The suit of the guide: three layers of composite, 952/899/987 in all.
TEST(WornArmorTest, ASuitWeighsWhatItsPiecesDo) {
    const common::Encumbrance pieces[] = {{83, 99, 85}, {265, 114, 84}, {83, 80, 85}, {83, 83, 325}, {82, 83, 85},
                                          {83, 83, 85}, {125, 213, 85}, {82, 79, 84}, {66, 65, 69}};
    common::Encumbrance all;
    for (const common::Encumbrance& piece : pieces) all.Add(piece);
    EXPECT_TRUE(all == (common::Encumbrance{952, 899, 987}));
}

TEST(WornArmorTest, NoStatBelowOne) {
    EXPECT_TRUE(common::CanBear(83, 299, 300));
    EXPECT_FALSE(common::CanBear(83, 300, 300));
    EXPECT_FALSE(common::CanBear(1, 1, -50));
    // what doesn't weigh on a stat can't bring it down, however low it is
    EXPECT_TRUE(common::CanBear(0, 700, 300));
}
