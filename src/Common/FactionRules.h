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

#ifndef SRC_COMMON_FACTION_RULES_H_
#define SRC_COMMON_FACTION_RULES_H_

#include <cstdint>
#include <string>

namespace common {

// The Galactic Civil War's sides (docs/FACTIONS.md). A player who joined
// the Empire or the Rebellion is on leave (left alone by both sides),
// covert (a combatant: the other side's NPCs attack them) or overt
// (special forces: the other side's overt players may attack them too).
// NPCs of a side are always combatants.
enum FactionStatus : uint8_t {
    kFactionOnLeave = 0,
    kFactionCovert = 1,
    kFactionOvert = 2,
};

struct FactionSide {
    std::string faction;  // "imperial", "rebel", or anything else (neutral)
    uint8_t status;       // FactionStatus; players only
    bool player;
};

inline bool IsFactionMember(const std::string& faction) {
    return faction == "imperial" || faction == "rebel";
}

// Whether a and b fight each other on sight.
inline bool AreFactionEnemies(const FactionSide& a, const FactionSide& b) {
    if (!IsFactionMember(a.faction) || !IsFactionMember(b.faction) || a.faction == b.faction) {
        return false;
    }
    if ((a.player && a.status == kFactionOnLeave) || (b.player && b.status == kFactionOnLeave)) {
        return false;
    }
    // Two players: only when both are overt.
    if (a.player && b.player) {
        return a.status == kFactionOvert && b.status == kFactionOvert;
    }
    return true;
}

// What the people of a faction that isn't one of the civil war's think of a
// player, by the standing with it (the wiki, "NPC Factions": like from 3000,
// hate from -3000).
enum Regard { kHate, kDislike, kLike };

inline Regard RegardOf(int32_t standing) {
    return standing >= 3000 ? kLike : standing <= -3000 ? kHate : kDislike;
}

// Those who attack everybody spare whom they like; the peaceful ones attack
// only whom they hate.
inline bool AttacksOnSight(bool aggressive, Regard regard) {
    return aggressive ? regard != kLike : regard == kHate;
}

// What a kill costs with the faction of the one killed (the wiki: ten times the
// level), and what each of its enemies gives for it: half of that. Its allies
// take as much as the enemies give (ours: the wiki has no number).
// share: of the damage, 0 to 1.
inline int32_t KillLoss(uint32_t level, float share) {
    return static_cast<int32_t>(10.0f * static_cast<float>(level) * share + 0.5f);
}

inline int32_t KillSpread(uint32_t level, float share) {
    return static_cast<int32_t>(5.0f * static_cast<float>(level) * share + 0.5f);
}

// Who may put on a kind of thing (table wear_rules, docs/FACTIONS.md, "What only members may wear").
struct WearRule {
    std::string side;
    uint8_t     least;      // FactionStatus: covert, or only overt
    bool        stays;      // it stays on when that is over, but can't be put on again
};

inline bool MayWear(const WearRule& rule, const FactionSide& wearer) {
    return wearer.faction == rule.side && wearer.status >= rule.least;
}

}  // namespace common

#endif  // SRC_COMMON_FACTION_RULES_H_
