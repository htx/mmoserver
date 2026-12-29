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

#ifndef SRC_COMMON_PILOT_COMMANDS_H_
#define SRC_COMMON_PILOT_COMMANDS_H_

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

#include "ShipRules.h"

// The commands of the three pilot professions (docs/SPACE_DROIDS.md).
namespace common {

struct PilotCommand
{
    enum What { Scramble, Shields, Weapons, Thrust, Reactor, Repair, RepairOther, JumpStart, Pulse, Bombers, Pirates, NebulaBlast, CallRepair, CallReload, CallBoth };
    const char* name;
    What        what;
    int         rank;       // of its kind: the higher ones are harder and take more rest
};

inline const std::vector<PilotCommand>& pilotCommands()
{
    using P = PilotCommand;
    static const std::vector<PilotCommand> all = {
        {"iffscramble", P::Scramble, 1}, {"eshields", P::Shields, 1}, {"eweapons", P::Weapons, 1}, {"ethrust", P::Thrust, 1}, {"pumpreactor", P::Reactor, 1},
        {"vrepair", P::Repair, 1}, {"vrepairother", P::RepairOther, 1}, {"jstart1", P::JumpStart, 1}, {"jstart2", P::JumpStart, 2}, {"jstart3", P::JumpStart, 3},
        {"epulse1", P::Pulse, 1}, {"epulse2", P::Pulse, 2}, {"epulse3", P::Pulse, 3}, {"bstrike1", P::Bombers, 1}, {"bstrike2", P::Bombers, 2}, {"bstrike3", P::Bombers, 3},
        {"ptrap1", P::Pirates, 1}, {"ptrap2", P::Pirates, 2}, {"nblast", P::NebulaBlast, 1}, {"inspacerepair", P::CallRepair, 1}, {"inspacereload", P::CallReload, 1}, {"inspacerr", P::CallBoth, 1}};
    return all;
}

inline const PilotCommand* pilotCommand(const std::string& name)
{
    for (const PilotCommand& c : pilotCommands())
    {
        if (name == c.name) return &c;
    }
    return nullptr;
}

// How it goes: 'tactics' is the skill mod special_tactics (0 to 100), 'chance' 0 to 1. The number is by how much it went well (0 to 1), or below 0
// how far it was missed; from kBadMiss on it is a bad one.
constexpr float kBadMiss = -0.3f;
inline float tryPilotCommand(int tactics, int rank, float chance)
{
    const float needs = 0.5f + std::max(0, std::min(100, tactics)) / 200.0f - 0.1f * (rank - 1);
    return chance < needs ? (needs - chance) / needs : needs - chance;
}

// How long the pilot rests, in ms.
inline uint64_t pilotRest() { return 250000; }

// What a command does to his own ship while it lasts.
inline ShipBody::Strain pilotStrain(PilotCommand::What what)
{
    ShipBody::Strain s;
    switch (what)
    {
    case PilotCommand::Shields: s.shields = 5; s.capacitor = 0; break;
    case PilotCommand::Weapons: s.capacitor = 5; s.shields = 0; break;
    case PilotCommand::Thrust:  s.speed = s.thrift = 1.3f; s.noWeapons = s.noShields = true; break;
    case PilotCommand::Reactor: s.reactor = 1.5f; s.speed = 1.25f; break;
    default: break;
    }
    return s;
}
// how long, in ms, by how well it went
inline uint64_t pilotStrainLasts(float well) { return static_cast<uint64_t>(20000 + 20000 * std::max(0.0f, std::min(1.0f, well))); }

inline float brokenPoints(const ShipPart& p) { return p.maxHits - p.hits; }

// The most damaged part (by share) gets half of what it lacks from those that are less damaged, by what they have. 'well' as tryPilotCommand has it.
// 'giver' is the ship the points are taken from: the same one, or a friend's. False: there is nothing worth it.
inline bool shareDamage(ShipBody* ship, ShipBody* giver, float well)
{
    ShipPart* worst = nullptr;
    for (auto& p : ship->parts)
    {
        if (p.second.maxHits > 0 && p.second.hits < p.second.maxHits && (!worst || p.second.hits / p.second.maxHits < worst->hits / worst->maxHits)) worst = &p.second;
    }
    if (!worst) return false;
    const float share = worst->hits / worst->maxHits;
    float have = 0;
    for (const auto& p : giver->parts)
    {
        if (&p.second != worst && p.second.maxHits > 0 && p.second.hits / p.second.maxHits > share + 0.1f) have += p.second.hits;
    }
    if (have <= 0 || share > 0.9f) return false;
    const float gets = std::min(brokenPoints(*worst) / 2, have / 2);
    const float price = well >= 0.66f ? 0.5f : well >= 0.33f ? 0.75f : well >= 0 ? 1.0f : well > kBadMiss ? 1.5f : 2.0f;
    for (auto& p : giver->parts)
    {
        if (&p.second != worst && p.second.maxHits > 0 && p.second.hits / p.second.maxHits > share + 0.1f)
        {
            p.second.hits = std::max(1.0f, p.second.hits - gets * price * p.second.hits / have);
        }
    }
    worst->hits += gets;
    ship->power();
    giver->power();
    return true;
}
inline const char* sharedDamageText(float well)
{
    return well >= 0.66f ? "vampiric_great_success" : well >= 0.33f ? "vampiric_good_success" : well >= 0 ? "vampiric_success" : well > kBadMiss ? "vampiric_slight_fail" : "vampiric_big_fail";
}

// All of a capacitor, and with the higher ones a share of the shields' most, into a friend's shields. The energy that didn't fit is lost.
inline float jumpStart(ShipBody* from, ShipBody* to, int rank)
{
    float energy = from->capacitor;
    from->capacitor = 0;
    const float share = rank >= 3 ? 0.9f : rank == 2 ? 0.5f : 0;
    for (int side = 0; side < 2; ++side)
    {
        const float part = std::min(from->shield[side], from->maxShield[side] * share);
        from->shield[side] -= part;
        energy += part;
    }
    const float lacks[] = {to->maxShield[0] - to->shield[0], to->maxShield[1] - to->shield[1]};
    const float both = lacks[0] + lacks[1];
    for (int side = 0; side < 2 && both > 0; ++side) to->shield[side] += std::min(lacks[side], energy * lacks[side] / both);
    return energy;
}

// A pulse: what it takes out of the ship, and what it does to each one near.
struct PilotPulse { float damage, reach; bool hitsFriends, hitsParts; };
inline PilotPulse makePulse(ShipBody* ship, int rank)
{
    float energy = ship->capacitor;
    ship->capacitor = 0;
    if (rank >= 3)
    {
        energy += ship->shield[0] + ship->shield[1];
        ship->shield[0] = ship->shield[1] = 0;
    }
    return PilotPulse{energy * (1 + 0.5f * (rank - 1)), 200.0f + 100 * rank, rank >= 3, rank >= 2};
}

// An explosion in a nebula: what it does to each one near, and to the ship itself; 'well' as tryPilotCommand has it. All in the capacitor goes for it.
struct NebulaBlast { float damage, reach, own; };
inline NebulaBlast makeNebulaBlast(ShipBody* ship, float well)
{
    const float energy = ship->capacitor * 3;
    ship->capacitor = 0;
    return well < 0 ? NebulaBlast{0, 0, energy / 2} : NebulaBlast{energy, 600, energy / 2 * (1 - std::min(1.0f, well))};
}

}  // namespace common

#endif  // SRC_COMMON_PILOT_COMMANDS_H_
