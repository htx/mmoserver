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

#ifndef SRC_COMMON_SHIP_ROOMS_H_
#define SRC_COMMON_SHIP_ROOMS_H_

#include <algorithm>
#include <cstdint>
#include <string>

#include "Common/ShipRules.h"

namespace common {

// What stands in a ship's rooms (table ship_fixtures).
enum ShipFixtureKind
{
    ShipFixture_Pilot       = 1,
    ShipFixture_Operations  = 2,
    ShipFixture_Turrets     = 3,    // the ladder up and down to them
    ShipFixture_Terminal    = 4,
    ShipFixture_EscapePod   = 5,
    ShipFixture_Entrance    = 6,    // nothing: guests begin there
    ShipFixture_Chair       = 7,
    ShipFixture_Part        = 9,    // one of the ship's
    ShipFixture_LiftUp      = 10,   // the controls of a lift: who takes it stands where the table says
    ShipFixture_LiftDown    = 11,
    ShipFixture_LootBox     = 12,   // a thing of the ship's own (sf_ShipLootBox): what is found goes into it
    ShipFixture_Conduit     = 13    // of one of the ship's parts
};

// The place somebody has in what he is in, as the containment message says it: 4 and the number of the client's
// arrangement of a player (abstract/slot/arrangement/player.iff).
enum ShipSeat : uint32_t
{
    ShipSeat_None           = 4,    // about in a room
    ShipSeat_Fighter        = 5,    // the pilot's in a ship without rooms
    ShipSeat_FighterGunner  = 8,    // beside or behind him, in the three that have a turret
    ShipSeat_Pilot          = 15,
    ShipSeat_Operations     = 16,
    ShipSeat_UpperTurret    = 17,
    ShipSeat_LowerTurret    = 18
};

// The state of a creature that sits there, as the bits of the client.
inline uint64_t shipSeatState(uint32_t seat)
{
    switch(seat)
    {
    case ShipSeat_Fighter:      return 1ull << 29;
    case ShipSeat_Operations:   return 1ull << 30;
    case ShipSeat_FighterGunner:
    case ShipSeat_UpperTurret:
    case ShipSeat_LowerTurret:  return 1ull << 31;
    case ShipSeat_Pilot:        return 1ull << 33;
    default:                    return 1ull << 32;
    }
}

// The turret of a fighter is always its second place for a weapon.
const int kFighterTurret = ShipSlot_Weapon0 + 1;

// The weapon of a turret one can sit in: the first two places for weapons of a ship with rooms. -1: that is none.
inline int shipTurretWeapon(uint32_t seat)
{
    return seat == ShipSeat_UpperTurret ? ShipSlot_Weapon0 : seat == ShipSeat_LowerTurret ? ShipSlot_Weapon0 + 1 : seat == ShipSeat_FighterGunner ? kFighterTurret : -1;
}

// Who fires what: a pilot what is not in a turret (table ship_turrets), in a fighter, too; who is in one that.
inline bool mayFire(uint32_t seat, int slot, bool isTurret)
{
    return isTurret ? shipTurretWeapon(seat) == slot : seat == ShipSeat_Fighter || seat == ShipSeat_Pilot;
}

// Whether a kit for 'kit' ("engine", "armor", "chassis", "ship" for all of them) mends what is in a slot; ShipSlot_Hull is the ship itself.
inline bool isKitFor(const std::string& kit, int slot)
{
    const char* const for_slot = slot == ShipSlot_Hull ? "chassis" : slot == 0 ? "reactor" : slot == 1 ? "engine" : slot == 2 || slot == 3 ? "shield_generator" : slot == 4 || slot == 5 ? "armor"
        : slot == 6 ? "weapon_capacitor" : slot == 7 ? "booster" : slot == 8 ? "droid_interface" : slot >= ShipSlot_Weapon0 && slot <= ShipSlot_Weapon7 ? "weapon" : "";
    return *for_slot && (kit == "ship" || kit == for_slot);
}

// Takes so much of the damage off as there are charges, a point for each: first what makes it work, then its armour. How many that took.
inline float mendWith(float charges, float* now, float most)
{
    const float points = std::max(0.0f, std::min(charges, most - *now));
    *now += points;
    return points;
}

// Damage inside. The chance that a hit on a part bursts one of its conduits; 'left' is the share of the part's points: when nothing is left one bursts for sure.
inline float burstChance(float left) { return left <= 0 ? 1.0f : 0.1f; }

// The chance that a hit on the hull breaches it, more the less is left of it.
inline float breachChance(float left) { return left <= 0 ? 0.0f : 0.02f + 0.18f * (1 - std::min(1.0f, left)); }

// What a leak or the lack of air takes from somebody with so many points of health, 'share' of the most: never so much that he falls.
inline int insideDamage(int now, int most, float share)
{
    return std::max(0, std::min(static_cast<int>(most * share), now - most / 10));
}

}  // namespace common

#endif  // SRC_COMMON_SHIP_ROOMS_H_
