#include <gtest/gtest.h>

#include "Common/FightingSpot.h"

using common::Body;
using common::MakeRoom;

namespace {
const Body kPlayer = {0, 0, 0.75f, 0.5f};
Body Bantha(float x, float z) { return {x, z, 2.15f, 1.7f}; }
float Between(const Body& a, const Body& b) { return std::hypot(a.x - b.x, a.z - b.z); }
}  // namespace

TEST(FightingSpotTest, WithRoomItStays) {
    float x, z;
    EXPECT_FALSE(MakeRoom(Bantha(3.5f, 0), kPlayer, {Bantha(-3.5f, 0)}, 5, 0.5f, 1, &x, &z));
}

TEST(FightingSpotTest, OnTopOfThePlayerItStepsBack) {
    Body me = Bantha(0, 0);     // the very same spot
    float x, z;
    int steps = 0;
    while (steps < 50 && MakeRoom(me, kPlayer, {}, 5, 0.5f, 77, &x, &z)) {
        EXPECT_LE(std::hypot(x - me.x, z - me.z), 0.501f);
        me.x = x;
        me.z = z;
        ++steps;
    }
    EXPECT_LE(steps, 7);
    EXPECT_GT(Between(me, kPlayer), 2.6f);
    EXPECT_LE(Between(me, kPlayer), 5.0f);
}

TEST(FightingSpotTest, APackSpreadsAroundThePlayer) {
    std::vector<Body> pack;
    for (int i = 0; i < 5; ++i) pack.push_back(Bantha(3.4f, 0.1f * i));     // all came the same way; 3.4 m apart they are clear of each other
    for (int round = 0; round < 80; ++round) {
        for (size_t i = 0; i < pack.size(); ++i) {
            std::vector<Body> others = pack;
            others.erase(others.begin() + i);
            float x, z;
            if (MakeRoom(pack[i], kPlayer, others, 5, 0.5f, unsigned(i) * 100, &x, &z)) {
                pack[i].x = x;
                pack[i].z = z;
            }
        }
    }
    for (size_t i = 0; i < pack.size(); ++i) {
        EXPECT_GT(Between(pack[i], kPlayer), 2.6f);
        EXPECT_LE(Between(pack[i], kPlayer), 5.01f);
        for (size_t j = 0; j < i; ++j) EXPECT_GT(Between(pack[i], pack[j]), 2.7f) << i << " " << j;
    }
}
