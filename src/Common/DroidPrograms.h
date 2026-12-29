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

#ifndef SRC_COMMON_DROID_PROGRAMS_H_
#define SRC_COMMON_DROID_PROGRAMS_H_

#include <algorithm>
#include <cmath>
#include <string>

#include "ShipRules.h"

// What a pilot's flight computer or astromech can do with his ship (docs/SPACE_DROIDS.md).
namespace common {

struct DroidProgram
{
    enum What
    {
        Mute, Reactor, Engine, Weapons, Capacitor,      // 'step': 1 to 4 overloads, -1 to -4 tunes down, 0 as it was made
        ShieldShares,                                   // 1 to 4 more in front, -1 to -4 more behind, 0 even
        BackToFront, FrontToBack, CapacitorToShields,   // 1 to 4: how much
        EmergencyFront, EmergencyBack
    };
    const char* name;       // "droidcommand_...", as the client's tables and texts have it
    int         units;      // what it takes of a memory
    const char* text;       // space/droid_commands
    What        what;
    int         step;
    float       busy;       // times the droid interface's command speed: so many seconds the next one waits
};

inline const std::vector<DroidProgram>& droidPrograms()
{
    using P = DroidProgram;
    static const std::vector<DroidProgram> all = {
        {"droidcommand_mutedroid", 1, "", P::Mute, 0, 0},
        {"droidcommand_reactoroverloadone", 5, "reactor_overload_one", P::Reactor, 1, 2},
        {"droidcommand_reactoroverloadtwo", 10, "reactor_overload_two", P::Reactor, 2, 3},
        {"droidcommand_reactoroverloadthree", 20, "reactor_overload_three", P::Reactor, 3, 4},
        {"droidcommand_reactoroverloadfour", 25, "reactor_overload_four", P::Reactor, 4, 5},
        {"droidcommand_reactornormalize", 1, "reactor_normalize", P::Reactor, 0, 1},
        {"droidcommand_engineoverloadone", 5, "engine_overload_one", P::Engine, 1, 1},
        {"droidcommand_engineoverloadtwo", 10, "engine_overload_two", P::Engine, 2, 2},
        {"droidcommand_engineoverloadthree", 20, "engine_overload_three", P::Engine, 3, 3},
        {"droidcommand_engineoverloadfour", 25, "engine_overload_four", P::Engine, 4, 4},
        {"droidcommand_engineefficiencyone", 5, "engine_efficiency_one", P::Engine, -1, 1},
        {"droidcommand_engineefficiencytwo", 10, "engine_efficiency_two", P::Engine, -2, 2},
        {"droidcommand_engineefficiencythree", 20, "engine_efficiency_three", P::Engine, -3, 3},
        {"droidcommand_engineefficiencyfour", 25, "engine_efficiency_four", P::Engine, -4, 4},
        {"droidcommand_enginenormalize", 1, "engine_normalize", P::Engine, 0, 1},
        {"droidcommand_weaponoverloadone", 5, "weapons_overload_one", P::Weapons, 1, 2},
        {"droidcommand_weaponoverloadtwo", 10, "weapons_overload_two", P::Weapons, 2, 3},
        {"droidcommand_weaponoverloadthree", 20, "weapons_overload_three", P::Weapons, 3, 4},
        {"droidcommand_weaponoverloadfour", 25, "weapons_overload_four", P::Weapons, 4, 5},
        {"droidcommand_weaponeffeciencyone", 5, "weapons_efficiency_one", P::Weapons, -1, 1},
        {"droidcommand_weaponeffeciencytwo", 10, "weapons_efficiency_two", P::Weapons, -2, 2},
        {"droidcommand_weaponeffeciencythree", 20, "weapons_efficiency_three", P::Weapons, -3, 3},
        {"droidcommand_weaponeffeciencyfour", 25, "weapons_efficiency_four", P::Weapons, -4, 4},
        {"droidcommand_weaponnormalize", 1, "weapons_normalize", P::Weapons, 0, 1},
        {"droidcommand_weapcappowerupone", 5, "weapcap_powerup_one", P::Capacitor, 1, 0.75f},
        {"droidcommand_weapcappoweruptwo", 10, "weapcap_powerup_two", P::Capacitor, 2, 1.5f},
        {"droidcommand_weapcappowerupthree", 20, "weapcap_powerup_three", P::Capacitor, 3, 2.25f},
        {"droidcommand_weapcappowerupfour", 25, "weapcap_powerup_four", P::Capacitor, 4, 3},
        {"droidcommand_weapcapequalize", 1, "weapcap_equalize", P::Capacitor, 0, 1},
        {"droidcommand_weapcaptoshieldone", 5, "weapcap_to_shield_one", P::CapacitorToShields, 1, 1},
        {"droidcommand_weapcaptoshieldtwo", 10, "weapcap_to_shield_two", P::CapacitorToShields, 2, 1},
        {"droidcommand_weapcaptoshieldthree", 20, "weapcap_to_shield_three", P::CapacitorToShields, 3, 1},
        {"droidcommand_weapcaptoshieldfour", 25, "weapcap_to_shield_four", P::CapacitorToShields, 4, 1},
        {"droidcommand_shieldadjustfrontone", 5, "shield_adjust_front_one", P::ShieldShares, 1, 1},
        {"droidcommand_shieldadjustfronttwo", 10, "shield_adjust_front_two", P::ShieldShares, 2, 2},
        {"droidcommand_shieldadjustfrontthree", 20, "shield_adjust_front_three", P::ShieldShares, 3, 3},
        {"droidcommand_shieldadjustfrontfour", 25, "shield_adjust_front_four", P::ShieldShares, 4, 4},
        {"droidcommand_shieldadjustrearone", 5, "shield_adjust_rear_one", P::ShieldShares, -1, 1},
        {"droidcommand_shieldadjustreartwo", 10, "shield_adjust_rear_two", P::ShieldShares, -2, 2},
        {"droidcommand_shieldadjustrearthree", 20, "shield_adjust_rear_three", P::ShieldShares, -3, 3},
        {"droidcommand_shieldadjustrearfour", 25, "shield_adjust_rear_four", P::ShieldShares, -4, 4},
        {"droidcommand_shieldnormalize", 1, "shields_normalize", P::ShieldShares, 0, 1},
        {"droidcommand_shieldbacktofronttwenty", 5, "shields_backtofront_twenty", P::BackToFront, 1, 1},
        {"droidcommand_shieldbacktofrontfifty", 10, "shields_backtofront_fifty", P::BackToFront, 2, 1},
        {"droidcommand_shieldbacktofronteighty", 20, "shields_backtofront_eighty", P::BackToFront, 3, 1},
        {"droidcommand_shieldbacktofronthundred", 25, "shields_backtofront_hundred", P::BackToFront, 4, 1},
        {"droidcommand_shieldfronttobacktwenty", 5, "shields_fronttoback_twenty", P::FrontToBack, 1, 1},
        {"droidcommand_shieldfronttobackfifty", 10, "shields_fronttoback_fifty", P::FrontToBack, 2, 1},
        {"droidcommand_shieldfronttobackeighty", 20, "shields_fronttoback_eighty", P::FrontToBack, 3, 1},
        {"droidcommand_shieldfronttobackhundred", 25, "shields_fronttoback_hundred", P::FrontToBack, 4, 1},
        {"droidcommand_shieldemergencyfront", 35, "shield_emergency_front", P::EmergencyFront, 0, 4},
        {"droidcommand_shieldemergencyrear", 35, "shield_emergency_rear", P::EmergencyBack, 0, 4},
    };
    return all;
}

// Null: there is no such program.
inline const DroidProgram* droidProgram(const std::string& name)
{
    for (const DroidProgram& p : droidPrograms())
    {
        if (name == p.name) return &p;
    }
    return nullptr;
}

// What a memory of a level (1 to 6) has room for, and the level of an astromech whose data storage modules have a rating.
inline int droidMemory(int level)
{
    static const int units[] = {0, 20, 40, 70, 110, 125, 150};
    return units[std::max(0, std::min(6, level))];
}
inline int droidMemoryLevel(int rating) { return rating <= 0 ? 0 : std::min(6, (rating + 1) / 2); }

// X-wings, Y-wings and Z-95s are flown with an astromech, all others with a flight computer.
inline bool shipTakesAstromech(const std::string& chassis)
{
    return chassis.find("xwing") != std::string::npos || chassis.find("ywing") != std::string::npos || chassis.find("z95") != std::string::npos;
}

// The text (space/space_interaction) that says why not; "" if it has run. 'part': the text for the part it is about.
struct DroidAnswer
{
    std::string refused, part;
};

namespace droid_programs {
constexpr float kReactor[]  = {1, 1.1f, 1.3f, 1.6f, 1.9f};
constexpr float kCapacitor[] = {1, 1.25f, 1.5f, 1.75f, 2.0f};
constexpr float kSpeed[]    = {1, 1.1f, 1.2f, 1.3f, 1.5f};
constexpr float kDamage[]   = {1, 1.2f, 1.4f, 1.6f, 2.0f};
constexpr float kTuned[]    = {1, 0.95f, 0.9f, 0.85f, 0.8f};
constexpr float kWastes[]   = {1, 0.75f, 0.5f, 0.35f, 0.2f};
constexpr float kSaves[]    = {1, 1.1f, 1.25f, 1.4f, 1.7f};
constexpr float kTilt[]     = {0, 0.2f, 0.3f, 0.4f, 0.5f};
constexpr float kMoves[]    = {0, 0.2f, 0.5f, 0.8f, 1.0f};
constexpr float kShunts[]   = {0, 0.25f, 0.5f, 0.75f, 1.0f};
constexpr float kEmergency  = 0.75f;

inline float shieldTilt(const ShipBody& ship)
{
    const float both = ship.maxShield[0] + ship.maxShield[1];
    return both > 0 ? (ship.maxShield[0] - ship.maxShield[1]) / both : 0;
}

inline void tiltShields(ShipBody* ship, float tilt)
{
    const float half = (ship->maxShield[0] + ship->maxShield[1]) / 2;
    ship->maxShield[0] = half * (1 + tilt);
    ship->maxShield[1] = half * (1 - tilt);
    for (int side = 0; side < 2; ++side) ship->shield[side] = std::min(ship->shield[side], ship->maxShield[side]);
}
}  // namespace droid_programs

// A part a program has changed has to be brought back to normal before another one can.
inline DroidAnswer runDroidProgram(ShipBody* ship, const DroidProgram& program)
{
    using namespace droid_programs;
    using P = DroidProgram;
    const int step = std::max(-4, std::min(4, program.step)), size = std::abs(step);

    auto tune = [&] (int slot, const char* name, const float* better) -> DroidAnswer {
        ShipPart* p = ship->part(slot);
        if (!p) return {"droid_component_not_installed", name};
        // without energy it can still be brought back: that may be why it has none
        if (p->hits <= 0 || (step && !p->works())) return {"droid_component_too_damaged", name};
        if (step && (p->general != 1 || p->economy != 1)) return {"component_already_modified", name};
        p->general = step < 0 ? kTuned[size] : better[size];
        return {};
    };
    auto move = [ship] (int from, float share) {
        const int to = 1 - from;
        const float energy = ship->shield[from] * share;
        ship->shield[from] -= energy;
        ship->shield[to] = std::min(ship->maxShield[to], ship->shield[to] + energy);
    };

    switch (program.what)
    {
    case P::Mute:
        return {};

    case P::Reactor:
    {
        const DroidAnswer answer = tune(ShipSlot_Reactor, "reactor", kReactor);
        ship->power();
        return answer;
    }
    case P::Engine:
    {
        const DroidAnswer answer = tune(ShipSlot_Engine, "engine", kSpeed);
        if (answer.refused.empty()) ship->part(ShipSlot_Engine)->economy = step < 0 ? kSaves[size] : kWastes[size];
        ship->power();
        return answer;
    }
    case P::Capacitor:
    {
        const DroidAnswer answer = tune(ShipSlot_Capacitor, "capacitor", kCapacitor);
        if (answer.refused.empty()) ship->part(ShipSlot_Capacitor)->economy = kCapacitor[size];
        ship->power();
        ship->capacitor = std::min(ship->capacitor, ship->mostCapacitor());
        return answer;
    }
    case P::Weapons:
    {
        bool any = false, whole = false, changed = false;
        for (auto& p : ship->parts)
        {
            if (p.first < ShipSlot_Weapon0 || p.first > ShipSlot_Weapon7 || !p.second.isGun()) continue;
            any = true;
            whole = whole || p.second.hits > 0;
            changed = changed || p.second.general != 1 || p.second.economy != 1;
        }
        if (!any) return {"droid_component_not_installed", "weapon"};
        if (!whole) return {"droid_command_weapons_too_damaged", "weapon"};
        if (step && changed) return {"component_already_modified", "weapon"};
        for (auto& p : ship->parts)
        {
            if (p.first < ShipSlot_Weapon0 || p.first > ShipSlot_Weapon7 || !p.second.isGun()) continue;
            p.second.general = step < 0 ? kTuned[size] : kDamage[size];
            p.second.economy = step < 0 ? kSaves[size] : kWastes[size];
        }
        ship->power();
        return {};
    }
    default:
        break;
    }

    // the rest is about the shields
    const ShipPart* generator = ship->part(ShipSlot_Shield);
    if (!generator) return {"droid_component_not_installed", "shield"};
    if (!generator->works()) return {"droid_component_too_damaged", "shield"};
    switch (program.what)
    {
    case P::ShieldShares:
        if (step && std::abs(shieldTilt(*ship)) > 0.01f) return {"component_already_modified", "shield"};
        tiltShields(ship, step < 0 ? -kTilt[size] : kTilt[size]);
        return {};

    case P::BackToFront:
        if (ship->shield[1] < 1) return {"no_back_shield_energy", "shield"};
        move(1, kMoves[size]);
        return {};

    case P::FrontToBack:
        if (ship->shield[0] < 1) return {"no_front_shield_energy", "shield"};
        move(0, kMoves[size]);
        return {};

    case P::CapacitorToShields:
    {
        if (ship->capacitor < 1) return {"no_capacitor_energy", "shield"};
        const float energy = ship->capacitor * kShunts[size];
        const float lacks[] = {ship->maxShield[0] - ship->shield[0], ship->maxShield[1] - ship->shield[1]};
        const float both = lacks[0] + lacks[1];
        ship->capacitor -= energy;
        for (int side = 0; side < 2 && both > 0; ++side) ship->shield[side] += std::min(lacks[side], energy * lacks[side] / both);
        return {};
    }
    default:
    {
        const int to = program.what == P::EmergencyBack ? 1 : 0;
        if (ship->shield[1 - to] < 1 && ship->capacitor < 1) return {"no_shield_energy", "shield"};
        const float energy = ship->capacitor * kEmergency;
        ship->capacitor -= energy;
        move(1 - to, kEmergency);
        ship->shield[to] = std::min(ship->maxShield[to], ship->shield[to] + energy);
        return {};
    }
    }
}

// As it was made: nothing of it outlives a landing.
inline void resetShip(ShipBody* ship)
{
    for (auto& p : ship->parts) p.second.general = p.second.economy = 1;
    ship->strain = ShipBody::Strain();
    droid_programs::tiltShields(ship, 0);
    ship->capacitor = std::min(ship->capacitor, ship->mostCapacitor());
    ship->power();
}

}  // namespace common

#endif  // SRC_COMMON_DROID_PROGRAMS_H_
