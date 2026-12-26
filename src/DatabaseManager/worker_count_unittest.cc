// How many connections to the database a server keeps: more while queries wait, fewer when it is quiet.

#include <gtest/gtest.h>

#include "DatabaseManager/WorkerCount.h"

namespace {
const WorkerCount::Time kStart = WorkerCount::Time() + std::chrono::hours(1);

WorkerCount::Time at(int milliseconds) { return kStart + std::chrono::milliseconds(milliseconds); }

// a step every ms with the same load; how many are open then
uint32_t run(WorkerCount& workers, int from, int to, size_t waiting, bool idle) {
    for (int ms = from; ms < to; ++ms) workers.next(at(ms), waiting, idle ? workers.count() : 0);
    return workers.count();
}
}

TEST(WorkerCountTest, StartsWithTheLeast) {
    EXPECT_EQ(4u, WorkerCount(4, 8).count());
    EXPECT_EQ(1u, WorkerCount(0, 8).count());
    EXPECT_EQ(8u, WorkerCount(8, 4).count());
}

TEST(WorkerCountTest, AShortWaitOpensNone) {
    WorkerCount workers(4, 8);
    EXPECT_EQ(4u, run(workers, 0, 40, 100, false));
    run(workers, 40, 45, 0, false);
    EXPECT_EQ(4u, run(workers, 45, 90, 100, false));
}

TEST(WorkerCountTest, OpensOneAfterTheOtherUpToTheMost) {
    WorkerCount workers(4, 8);
    EXPECT_EQ(5u, run(workers, 0, 60, 100, false));
    EXPECT_EQ(6u, run(workers, 60, 110, 100, false));
    EXPECT_EQ(8u, run(workers, 110, 5000, 100, false));
}

TEST(WorkerCountTest, ClosesThemWhenNothingGoesOn) {
    WorkerCount workers(4, 8);
    run(workers, 0, 1000, 100, false);
    EXPECT_EQ(8u, run(workers, 1000, 10900, 0, true));
    EXPECT_EQ(7u, run(workers, 10900, 11100, 0, true));
    EXPECT_EQ(4u, run(workers, 11100, 60000, 0, true));
}

TEST(WorkerCountTest, KeepsThemWhileOneIsBusy) {
    WorkerCount workers(4, 8);
    run(workers, 0, 1000, 100, false);
    EXPECT_EQ(8u, run(workers, 1000, 60000, 0, false));
}

TEST(WorkerCountTest, NoMoreForAMinuteWhenTheDatabaseIsFull) {
    WorkerCount workers(4, 8);
    EXPECT_EQ(5u, run(workers, 0, 60, 100, false));
    workers.failed(at(60));
    EXPECT_EQ(4u, workers.count());
    EXPECT_EQ(4u, run(workers, 60, 60000, 100, false));
    EXPECT_LT(4u, run(workers, 60000, 60200, 100, false));
}
