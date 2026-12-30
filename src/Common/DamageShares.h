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

#ifndef SRC_COMMON_DAMAGESHARES_H_
#define SRC_COMMON_DAMAGESHARES_H_

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <map>
#include <utility>
#include <vector>

namespace common {

// Who did how much of the damage a creature has taken, by player and kind of
// experience (docs/COMBAT.md, "Experience"). Each gets that share of what it
// is worth; the shares of all together are never more than the whole.
class DamageShares {
public:
    // Damage that earns nobody anything: by creatures and NPCs. It still
    // counts, so what is left is worth less.
    static constexpr uint64_t kNobody = 0;
    // Damage by players' droids and pets: it earns nobody weapon experience, but
    // what is left is theirs to loot.
    static constexpr uint64_t kCompanions = 1;

    // `missing`: the hit points it lacked just before this damage. If that is
    // less than all the damage so far it has healed, and everybody's damage
    // shrinks alike; at full health all is forgotten.
    void add(uint64_t player, uint32_t kind, int32_t damage, int64_t missing) {
        if (damage <= 0) return;
        if (missing <= 0) {
            clear();
        } else if (total_ > static_cast<double>(missing)) {
            const double left = static_cast<double>(missing) / total_;
            total_ = 0;
            for (auto& share : shares_) {
                share.second *= left;
                total_ += share.second;
            }
        }
        shares_[std::make_pair(player, kind)] += damage;
        total_ += damage;
    }

    void clear() { shares_.clear(); total_ = 0; }

    // The players with a share, each once.
    std::vector<uint64_t> players() const {
        std::vector<uint64_t> ids;
        for (const auto& share : shares_) {
            const uint64_t player = share.first.first;
            if (player > kCompanions && (ids.empty() || ids.back() != player)) ids.push_back(player);
        }
        return ids;
    }

    // What a player gets of `whole`, by kind, at `percent` of it (100: no
    // bonus). Rounded down.
    std::vector<std::pair<uint32_t, int32_t>> experience(uint64_t player, int32_t whole, int32_t percent) const {
        std::vector<std::pair<uint32_t, int32_t>> earned;
        if (whole <= 0 || total_ <= 0) return earned;
        for (const auto& share : shares_) {
            if (share.first.first != player) continue;
            // The bit more is for 59.9999999, which is 60.
            const double points = share.second / total_ * whole * percent / 100.0 + 1e-6;
            if (points >= 1) earned.emplace_back(share.first.second, static_cast<int32_t>(points));
        }
        return earned;
    }

    // Nobody has done any that is still there.
    bool empty() const { return shares_.empty(); }

    // How much of the damage players did, and what they have with them, 0 to 1; 0 if there was none.
    double playersPart() const {
        double theirs = 0;
        for (const auto& share : shares_) {
            if (share.first.first != kNobody) theirs += share.second;
        }
        return total_ > 0 ? theirs / total_ : 0;
    }

    // A group's experience in percent: 20% more, and 1% more for each member
    // from the tenth, up to 30%.
    static int32_t groupPercent(size_t members) {
        if (members < 2) return 100;
        const int32_t many = static_cast<int32_t>(std::min<size_t>(members, 20)) - 9;
        return std::min<int32_t>(120 + std::max<int32_t>(many, 0), 130);
    }

private:
    std::map<std::pair<uint64_t, uint32_t>, double> shares_;
    double total_ = 0;
};

} // namespace common

#endif // SRC_COMMON_DAMAGESHARES_H_
