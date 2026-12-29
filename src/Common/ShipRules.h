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

#ifndef SRC_COMMON_SHIP_RULES_H_
#define SRC_COMMON_SHIP_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <string>
#include <vector>

namespace common {

// The places for parts in a ship, as the client numbers them (table ship_slots).
enum ShipSlot
{
    ShipSlot_Reactor        = 0,
    ShipSlot_Engine         = 1,
    ShipSlot_Shield         = 2,
    ShipSlot_Shield2        = 3,
    ShipSlot_ArmorFront     = 4,
    ShipSlot_ArmorBack      = 5,
    ShipSlot_Capacitor      = 6,
    ShipSlot_Booster        = 7,
    ShipSlot_DroidInterface = 8,
    ShipSlot_Bridge         = 9,    // only what is too big for a pilot alone has one
    ShipSlot_Weapon0        = 12,
    ShipSlot_Weapon7        = 19,
    ShipSlot_Hull           = 111,  // the ship itself, for what is hit
    ShipSlot_None           = 112   // not aimed at a part
};

struct ShipPart
{
    std::string name;           // ship_components.name
    uint32_t    crc = 0;        // of the name
    float armor = 0, maxArmor = 0;
    float hits = 0, maxHits = 0;
    float energy = 0;           // what it needs of the reactor, as it was made
    float general = 1;          // how well it does what it does while a droid's program has changed it (Common/DroidPrograms.h)
    float economy = 1;          // and how far it gets with its energy
    float mass = 0;
    int   weight = 10;          // how often it is hit, against the others
    bool  targetable = false;

    // weapons
    float minDamage = 0, maxDamage = 0, onShields = 0, onArmor = 0, shotEnergy = 0, shotSeconds = 0;
    int   projectile = 0;
    float reach = 0, boltSpeed = 0;

    // launchers: what is loaded, whose values the ones above are then. For countermeasures the damage is how good they are.
    enum Ordnance { NoOrdnance = 0, Missiles = 1, Countermeasures = 2 };
    int   ordnance = NoOrdnance;
    int   ammo = 0, maxAmmo = 0, ammoKind = 0;

    bool  powered = true;       // ShipBody::power

    bool works() const { return hits > 0 && powered; }
    float needs() const { return energy / std::max(0.1f, economy); }
    float shotNeeds() const { return shotEnergy / std::max(0.1f, economy); }
    bool isGun() const { return ordnance == NoOrdnance && maxDamage > 0; }
    // How well it does what it is for: half as well just before it breaks as when it is whole.
    float performance() const { return !works() ? 0 : maxHits > 0 ? 0.5f + 0.5f * std::min(1.0f, hits / maxHits) : 1; }
};

// How a ship is and what is left of it.
struct ShipBody
{
    float hull = 0, maxHull = 0;
    float shield[2] = {0, 0}, maxShield[2] = {0, 0};    // front, back
    float shieldRecharge = 0;                           // a second, both together
    float capacitor = 0, maxCapacitor = 0, capacitorRecharge = 0;
    float reactor = 0;                                  // the energy it makes
    float booster = 0, maxBooster = 0, boosterRecharge = 0, boosterUse = 0; // its energy, what comes back and what it takes a second
    float boosterSpeed = 0, boosterGain = 0;            // what it adds: m/s, m/s2
    bool  boosts = false;                               // it burns
    float commandSpeed = 0;                             // the droid interface's
    float maxMass = 0;                                  // what the parts may weigh together
    bool  capital = false;                              // too big to break as a whole: only when every part that can be aimed at is destroyed
    std::map<int, ShipPart> parts;                      // by slot

    // What a pilot's command does to it for a while (Common/PilotCommands.h).
    struct Strain
    {
        float reactor = 1, speed = 1, shields = 1, capacitor = 1;   // how much more of it there is, how much faster it comes back
        float thrift = 1;                               // how far the engine gets with its energy
        bool  noWeapons = false, noShields = false;     // they have no energy
        bool  down = false;                             // nothing works
    } strain;

    // a part's share, with what a pilot's command does to it, as the client is told it
    float generalOf(int slot, const ShipPart& p) const { return p.general * (slot == ShipSlot_Engine ? strain.speed : slot == ShipSlot_Reactor ? strain.reactor : 1); }
    float economyOf(int slot, const ShipPart& p) const { return p.economy * (slot == ShipSlot_Engine ? strain.thrift : 1); }

    float mostCapacitor() const { const ShipPart* p = part(ShipSlot_Capacitor); return maxCapacitor * (p ? p->general : 1); }
    float reactorOutput() const { const ShipPart* p = part(ShipSlot_Reactor); return reactor * (p ? p->general : 1) * strain.reactor; }

    ShipPart* part(int slot)
    {
        auto it = parts.find(slot);
        return it == parts.end() ? nullptr : &it->second;
    }
    const ShipPart* part(int slot) const { return const_cast<ShipBody*>(this)->part(slot); }

    // Whether there is something left of it, also if it has no energy.
    bool holds(int slot) const
    {
        const ShipPart* p = part(slot);
        return p && p->hits > 0;
    }

    bool works(int slot) const
    {
        const ShipPart* p = part(slot);
        return p && p->works();
    }

    // The reactor's energy goes to the engine first, then to shields, capacitor, weapons, the droid interface and the booster. A part that
    // needs more than is left has none and doesn't work.
    void power()
    {
        static const int order[] = {ShipSlot_Engine, ShipSlot_Shield, ShipSlot_Shield2, ShipSlot_Capacitor, ShipSlot_Weapon0, ShipSlot_Weapon0 + 1, ShipSlot_Weapon0 + 2,
                                    ShipSlot_Weapon0 + 3, ShipSlot_Weapon0 + 4, ShipSlot_Weapon0 + 5, ShipSlot_Weapon0 + 6, ShipSlot_Weapon7, ShipSlot_DroidInterface, ShipSlot_Booster};
        float left = strain.down ? -1 : reactorOutput();
        if (ShipPart* p = part(ShipSlot_Reactor)) p->powered = !strain.down;
        for (int slot : order)
        {
            if (ShipPart* p = part(slot))
            {
                const float needs = p->needs() / (slot == ShipSlot_Engine ? strain.thrift : 1);
                p->powered = needs <= left && !(strain.noWeapons && slot >= ShipSlot_Weapon0 && slot <= ShipSlot_Weapon7) &&
                             !(strain.noShields && (slot == ShipSlot_Shield || slot == ShipSlot_Shield2));
                left -= p->powered ? needs : 0;
            }
        }
    }

    // Without either it can't move, shoot or be flown away.
    bool disabled() const { return !works(ShipSlot_Reactor) || !works(ShipSlot_Engine); }
    bool destroyed() const { return hull <= 0; }

    float mass() const
    {
        float sum = 0;
        for (const auto& p : parts) sum += p.second.mass;
        return sum;
    }
};

// Whether a part goes where a chassis has room for 'place' ("wpn_0"): it names all the places it goes into, with commas.
inline bool shipPartFits(const std::string& place, const std::string& part)
{
    if (place.empty())
    {
        return false;
    }
    auto isWordAt = [&part] (size_t from, size_t to) {
        return (from == 0 || part[from - 1] == ',' || part[from - 1] == ' ') && (to == part.size() || part[to] == ',' || part[to] == ' ');
    };
    for (size_t at = part.find(place); at != std::string::npos; at = part.find(place, at + 1))
    {
        if (isWordAt(at, at + place.size()))
        {
            return true;
        }
    }
    return false;
}

// What a hit has done to one thing: the client shows it.
struct ShipHitEffect
{
    enum What { Shield = 0, Armor = 1, Part = 2, Hull = 3 };
    What  what;
    int   slot;         // which part; for shields 0 front, 1 back
    float now, before;  // shares of the most
};

// A hit, step by step as players of the time have written it down (docs/SPACE.md): the shield of the
// side that is hit takes the damage times what the weapon does to shields; what is left over goes on
// to that side's armour, times what it does to armour; what is still left to the part aimed at, or
// to any part or the hull. A part has armour of its own.
// 'chance' is 0..1: which part it is.
inline std::vector<ShipHitEffect> hitShip(ShipBody* ship, const ShipPart& weapon, float damage, bool back, int aimedAt, float chance)
{
    std::vector<ShipHitEffect> effects;
    const int side = back ? 1 : 0;

    // Takes what it can of the damage, which is worth 'share' to it; the rest is left.
    auto take = [&effects, &damage] (float* points, float most, float share, ShipHitEffect::What what, int slot) {
        if (*points <= 0 || most <= 0 || share <= 0 || damage <= 0)
        {
            return;
        }
        const float before = *points;
        const float worth = damage * share;
        *points = std::max(0.0f, before - worth);
        damage = worth <= before ? 0 : (worth - before) / share;
        effects.push_back(ShipHitEffect{what, slot, *points / most, before / most});
    };

    if (ship->works(ShipSlot_Shield) || ship->works(ShipSlot_Shield2))
    {
        take(&ship->shield[side], ship->maxShield[side], weapon.onShields, ShipHitEffect::Shield, side);
    }
    if (ShipPart* plate = ship->part(ShipSlot_ArmorFront + side))
    {
        take(&plate->armor, plate->maxArmor, weapon.onArmor, ShipHitEffect::Armor, ShipSlot_ArmorFront + side);
        take(&plate->hits, plate->maxHits, weapon.onArmor, ShipHitEffect::Armor, ShipSlot_ArmorFront + side);
    }
    if (damage <= 0)
    {
        return effects;
    }

    // which part: the one aimed at while there is something left of it
    int slot = ShipSlot_Hull;
    if (aimedAt != ShipSlot_None && ship->holds(aimedAt))
    {
        slot = aimedAt;
    }
    else
    {
        // The hull is hit as often as all parts together.
        int all = 0;
        for (const auto& p : ship->parts)
        {
            if (p.second.hits > 0) all += p.second.weight;
        }
        float at = chance * 2 * all;
        for (const auto& p : ship->parts)
        {
            if (p.second.hits <= 0) continue;
            if ((at -= p.second.weight) < 0)
            {
                slot = p.first;
                break;
            }
        }
    }
    if (ShipPart* part = ship->part(slot))
    {
        take(&part->armor, part->maxArmor, 1, ShipHitEffect::Part, slot);
        take(&part->hits, part->maxHits, 1, ShipHitEffect::Part, slot);
    }
    if (ship->capital)
    {
        // its hull shows what is left of the parts
        float left = 0, all = 0;
        for (const auto& p : ship->parts)
        {
            if (!p.second.targetable) continue;
            left += p.second.hits;
            all += p.second.maxHits;
        }
        const float before = ship->hull;
        ship->hull = std::min(before, all > 0 ? ship->maxHull * left / all : 0);
        if (ship->hull < before) effects.push_back(ShipHitEffect{ShipHitEffect::Hull, ShipSlot_Hull, ship->hull / ship->maxHull, before / ship->maxHull});
        return effects;
    }
    // More than the part could take goes through it.
    take(&ship->hull, ship->maxHull, 1, ShipHitEffect::Hull, ShipSlot_Hull);
    return effects;
}

// What comes back by itself: shields while the generator works, the weapons' energy.
// Says whether something has changed.
inline bool rechargeShip(ShipBody* ship, float seconds)
{
    bool changed = false;
    const ShipPart* generator = ship->part(ShipSlot_Shield);
    const bool powered = ship->works(ShipSlot_Reactor);
    if (powered && generator && generator->works())
    {
        float energy = ship->shieldRecharge * ship->strain.shields * generator->performance() * seconds;
        for (int side = 0; side < 2; ++side)
        {
            const float room = ship->maxShield[side] - ship->shield[side];
            // the side with less gets it, when only one needs it all of it
            const float other = ship->maxShield[1 - side] - ship->shield[1 - side];
            const float part = std::min(room, room + other > 0 ? energy * room / (room + other) : 0);
            if (part > 0)
            {
                ship->shield[side] += part;
                energy -= part;
                changed = true;
            }
        }
    }
    const ShipPart* capacitor = ship->part(ShipSlot_Capacitor);
    if (powered && capacitor && capacitor->works() && ship->capacitor < ship->mostCapacitor() && ship->strain.capacitor > 0)
    {
        ship->capacitor = std::min(ship->mostCapacitor(), ship->capacitor + ship->capacitorRecharge * capacitor->general * ship->strain.capacitor * capacitor->performance() * seconds);
        changed = true;
    }
    if (powered && ship->works(ShipSlot_Booster) && !ship->boosts && ship->booster < ship->maxBooster)
    {
        ship->booster = std::min(ship->maxBooster, ship->booster + ship->boosterRecharge * ship->part(ShipSlot_Booster)->performance() * seconds);
        changed = true;
    }
    return changed;
}

// Whether there is a second's energy for the booster: less isn't worth lighting it.
inline bool canBoost(const ShipBody& ship) { return ship.works(ShipSlot_Booster) && !ship.disabled() && ship.maxBooster > 0 && ship.booster >= std::min(ship.boosterUse, ship.maxBooster); }

// While it burns. False: it has gone out, for want of energy or because something it needs doesn't work any more.
inline bool burnBooster(ShipBody* ship, float seconds)
{
    if (!ship->boosts)
    {
        return true;
    }
    ship->booster = std::max(0.0f, ship->booster - ship->boosterUse * seconds);
    ship->boosts = ship->booster > 0 && ship->works(ShipSlot_Booster) && !ship->disabled();
    return ship->boosts;
}

// How much of the ship's damage there is (0..1), and mending a share of it: stations do that for credits.
inline float shipDamage(const ShipBody& ship)
{
    float lost = ship.maxHull - ship.hull, all = ship.maxHull;
    for (const auto& p : ship.parts)
    {
        lost += p.second.maxHits - p.second.hits + p.second.maxArmor - p.second.armor;
        all += p.second.maxHits + p.second.maxArmor;
    }
    return all > 0 ? lost / all : 0;
}

inline float shipDamagePoints(const ShipBody& ship)
{
    float lost = ship.maxHull - ship.hull;
    for (const auto& p : ship.parts)
    {
        lost += p.second.maxHits - p.second.hits + p.second.maxArmor - p.second.armor;
    }
    return lost;
}

inline void mendShip(ShipBody* ship, float share)
{
    auto mend = [share] (float* now, float most) { *now = share >= 1 ? most : *now + (most - *now) * share; };
    mend(&ship->hull, ship->maxHull);
    for (auto& p : ship->parts)
    {
        mend(&p.second.hits, p.second.maxHits);
        mend(&p.second.armor, p.second.maxArmor);
    }
    // it stands at the station meanwhile
    ship->capacitor = ship->mostCapacitor();
    ship->shield[0] = ship->maxShield[0];
    ship->shield[1] = ship->maxShield[1];
    ship->booster = ship->maxBooster;
}

// Towed to the station after it was destroyed: so much of it is patched up that it can fly there and defend itself on the way.
inline void rescueShip(ShipBody* ship)
{
    ship->hull = std::max(ship->hull, ship->maxHull * 0.25f);
    for (auto& p : ship->parts)
    {
        p.second.hits = std::max(p.second.hits, p.second.maxHits * 0.5f);
    }
    ship->shield[0] = ship->shield[1] = 0;
    ship->capacitor = ship->mostCapacitor();
    ship->booster = ship->maxBooster;
    ship->boosts = false;
}

}  // namespace common

#endif  // SRC_COMMON_SHIP_RULES_H_
