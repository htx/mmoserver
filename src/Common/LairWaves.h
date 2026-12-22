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

#ifndef SRC_COMMON_LAIRWAVES_H_
#define SRC_COMMON_LAIRWAVES_H_

#include <algorithm>
#include <cstdint>

namespace common {

// The creatures an attacked lair sends out (docs/SPAWNS.md, "Attacked
// lairs"): a wave as large as the one around it at the first hit, however
// weak, and another at half its health. They come out one by one, the first
// 5-10 s after the call, the others 5-15 s apart, and each takes health of
// the lair with it: a tenth of all of it, a twentieth from a wave of 4 or
// more. Until the first of these waves is out the lair takes a third of the
// damage. At a fifth of its health, one from waves of 3 or more may send out its
// boss. Some of its creatures mend it. Times are in ms; `random` is any number, the caller's dice.
class LairWaves {
public:
    static constexpr int32_t kWaves = 2;

    // 0: a lair without them.
    void start(int32_t wave_size) {
        *this = LairWaves();
        size_ = std::max<int32_t>(wave_size, 0);
    }

    // Nothing more comes (it is destroyed).
    void stop() { to_come_ = 0; next_at_ = 0; }

    // What it takes of a hit.
    int32_t takes(int32_t damage) const {
        return size_ > 0 && came_ < size_ && damage > 0 ? std::max<int32_t>(damage / 3, 1) : damage;
    }

    // After a hit: whether it called a wave.
    bool hit(int32_t health, int32_t max_health, uint64_t now, uint32_t random) {
        if (size_ == 0 || health <= 0) return false;
        const bool first = called_ == 0;
        const bool half = called_ == 1 && static_cast<int64_t>(health) * 2 <= max_health;
        if (!first && !half) return false;
        ++called_;
        to_come_ += size_;
        if (next_at_ == 0) next_at_ = now + 5000 + random % 5001;
        return true;
    }

    // After a hit: whether its boss comes, once, with a chance in percent.
    bool boss(int32_t health, int32_t max_health, int32_t chance, uint32_t random) {
        if (size_ < 3 || boss_asked_ || health <= 0 || static_cast<int64_t>(health) * 5 > max_health) return false;
        boss_asked_ = true;
        return static_cast<int32_t>(random % 100) < chance;
    }

    // Whether one more creature goes to mend it, with so many on their way:
    // below nine tenths of its health, and while more is missing than those
    // will mend.
    static bool wantsMending(int32_t health, int32_t max_health, int32_t on_their_way) {
        const int64_t missing = static_cast<int64_t>(max_health) - health;
        return health > 0 && missing * 10 > max_health && missing > static_cast<int64_t>(max_health / 5) * on_their_way;
    }

    // What one creature mends: a fifth of its full health.
    static int32_t mended(int32_t health, int32_t max_health) {
        return std::clamp<int32_t>(max_health / 5, 0, std::max<int32_t>(max_health - health, 0));
    }

    // Whether one comes out now.
    bool due(uint64_t now, uint32_t random) {
        if (to_come_ == 0 || now < next_at_) return false;
        --to_come_;
        ++came_;
        // from when it was due: looked at only every few seconds, the delays
        // would add up
        next_at_ = to_come_ ? std::max(next_at_, now > 5000 ? now - 5000 : 0) + 5000 + random % 10001 : 0;
        return true;
    }

    // The health each takes with it; never the last of it.
    int32_t cost(int32_t health, int32_t max_health) const {
        return std::clamp<int32_t>(max_health / (size_ <= 3 ? 10 : 20), 0, std::max<int32_t>(health - 1, 0));
    }

    int32_t called() const { return called_; }
    int32_t toCome() const { return to_come_; }

private:
    int32_t size_ = 0;
    int32_t called_ = 0;
    int32_t came_ = 0;
    int32_t to_come_ = 0;
    uint64_t next_at_ = 0;
    bool boss_asked_ = false;
};

}  // namespace common

#endif  // SRC_COMMON_LAIRWAVES_H_
