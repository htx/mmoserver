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

#include "CombatRules.h"
#include "DotNetScripts.h"

#include <vector>

namespace {

// The figures as the rules take them: points into the originals.
DotNetWeapon weaponData(const CombatWeapon& weapon)
{
    DotNetWeapon data = {};
    data.group = weapon.group.c_str();
    data.skill = weapon.skill.c_str();
    data.damageType = weapon.damageType.c_str();
    data.minDamage = weapon.minDamage;
    data.maxDamage = weapon.maxDamage;
    data.speed = weapon.speed;
    data.zeroMod = weapon.zeroMod;
    data.midMod = weapon.midMod;
    data.maxMod = weapon.maxMod;
    data.midRange = weapon.midRange;
    data.maxRange = weapon.maxRange;
    data.healthCost = weapon.healthCost;
    data.actionCost = weapon.actionCost;
    data.mindCost = weapon.mindCost;
    data.woundChance = weapon.woundChance;
    data.armorPiercing = weapon.armorPiercing;
    data.certified = weapon.certified ? 1 : 0;
    return data;
}

struct SideData
{
    explicit SideData(const CombatSide& side)
        : mods(pairs(side.skillMods)), armor(pairs(side.armor)), buffs(pairs(side.buffs)), data()
    {
        for (const std::string& state : side.states)
        {
            states.push_back({state.c_str(), 1, 0});
        }
        for (const auto& piece : side.armorPieces)
        {
            effectiveness.push_back(pairs(piece.second.effectiveness));
            pieces.push_back({piece.first.c_str(), effectiveness.back().data(),
                              static_cast<int32_t>(effectiveness.back().size()), piece.second.rating});
        }
        data.kind = side.kind.c_str();
        data.posture = side.posture.c_str();
        data.weapon = side.weapon.c_str();
        data.weaponSkill = side.weaponSkill.c_str();
        data.toHit = side.toHit;
        data.speed = side.speed;
        data.strength = side.strength;
        data.quickness = side.quickness;
        data.focus = side.focus;
        data.armorRating = side.armorRating;
        data.humanoid = side.humanoid ? 1 : 0;
        data.level = side.level;
        data.meleeMitigation = side.meleeMitigation;
        data.rangedMitigation = side.rangedMitigation;
        data.skillMods = mods.data();
        data.skillModCount = static_cast<int32_t>(mods.size());
        data.armor = armor.data();
        data.armorCount = static_cast<int32_t>(armor.size());
        data.buffs = buffs.data();
        data.buffCount = static_cast<int32_t>(buffs.size());
        data.states = states.data();
        data.stateCount = static_cast<int32_t>(states.size());
        data.armorPieces = pieces.data();
        data.armorPieceCount = static_cast<int32_t>(pieces.size());
    }

    template<typename Map>
    static std::vector<DotNetPair> pairs(const Map& map)
    {
        std::vector<DotNetPair> all;
        all.reserve(map.size());
        for (const auto& entry : map)
        {
            all.push_back({entry.first.c_str(), static_cast<double>(entry.second), 0});
        }
        return all;
    }

    std::vector<DotNetPair> mods, armor, buffs, states;
    std::vector<std::vector<DotNetPair> > effectiveness;    // of each piece
    std::vector<DotNetArmorPiece> pieces;
    DotNetSide data;
};

struct AttackData
{
    explicit AttackData(const CombatAttack& attack) : attacker(attack.attacker), defender(attack.defender), data()
    {
        for (const auto& effect : attack.effects)
        {
            effects.push_back({effect.first.c_str(), effect.second.chance, effect.second.duration});
        }
        for (const std::string& pool : attack.pools)
        {
            pools.push_back({pool.c_str(), 1, 0});
        }
        data.attacker = attacker.data;
        data.defender = defender.data;
        data.weapon = weaponData(attack.weapon);
        data.distance = attack.distance;
        data.damageMultiplier = attack.damageMultiplier;
        data.delayMultiplier = attack.delayMultiplier;
        data.accuracyBonus = attack.accuracyBonus;
        data.healthCostMultiplier = attack.healthCostMultiplier;
        data.actionCostMultiplier = attack.actionCostMultiplier;
        data.mindCostMultiplier = attack.mindCostMultiplier;
        data.healthCost = attack.healthCost;
        data.actionCost = attack.actionCost;
        data.mindCost = attack.mindCost;
        data.pools = pools.data();
        data.poolCount = static_cast<int32_t>(pools.size());
        data.effects = effects.data();
        data.effectCount = static_cast<int32_t>(effects.size());
        data.special = attack.special ? 1 : 0;
        data.parts = attack.parts;
        data.bleedPercent = attack.bleedPercent;
        data.bleedDuration = attack.bleedDuration;
        data.bleedParts = attack.bleedParts;
        data.firePercent = attack.firePercent;
        data.fireDuration = attack.fireDuration;
    }

    AttackData(const AttackData&) = delete;
    AttackData& operator=(const AttackData&) = delete;

    SideData                attacker, defender;
    std::vector<DotNetPair> effects, pools;
    DotNetAttack            data;
};

// By the numbers of the rules' enums (src/Scripting/Combat.cs).
const char* const kPools[] = {"health", "action", "mind"};
const char* const kEffects[] = {"knockdown", "posture_down", "posture_up", "stun", "dizzy", "blind", "intimidate", "delay", "strafe"};
const char* const kMoveKinds[] = {"intimidate", "taunt", "delay"};
const char* const kDefenses[] = {"", "block", "dodge", "counterattack"};
const char* const kBodyParts[] = {"head", "chest", "left_bicep", "right_bicep", "left_bracer", "right_bracer", "hands", "legs", "feet"};

template<size_t N>
std::string named(const char* const (&names)[N], int32_t number)
{
    return number >= 0 && number < static_cast<int32_t>(N) ? names[number] : names[0];
}

const DotNetCombatApi* api(const DotNetScripts* scripts)
{
    return scripts ? scripts->combat() : nullptr;
}

} // namespace

CombatOutcome CombatRules::attack(const CombatAttack& attack)
{
    CombatOutcome outcome;

    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const AttackData data(attack);
        DotNetOutcome result = {};
        if (combat->attack(&data.data, &result) > 0)
        {
            outcome.ok = true;
            outcome.hit = result.hit != 0;
            outcome.chance = static_cast<float>(result.chance);
            outcome.damage = result.damage;
            outcome.pool = named(kPools, result.pool);
            outcome.delay = static_cast<float>(result.delay);
            outcome.fatigue = static_cast<float>(result.fatigue);
            for (int32_t i = 0; i < result.woundCount; ++i)
            {
                const int32_t* fields = result.wounds + i * DotNetOutcome::kWoundFields;
                outcome.wounds.push_back(std::make_pair(named(kPools, fields[0]), fields[1]));
            }
            outcome.lastingResisted = result.lastingResisted != 0;
            for (int32_t i = 0; i < result.lastingCount; ++i)
            {
                const DotNetLasting& lasting = result.lasting[i];
                outcome.lasting.push_back({lasting.kind == 1, named(kPools, lasting.pool), lasting.damage, static_cast<float>(lasting.interval),
                                           lasting.ticks, static_cast<float>(lasting.wound), static_cast<float>(lasting.fatigue),
                                           static_cast<float>(lasting.woundsGrow)});
            }
            for (int32_t i = 0; i < result.effectCount; ++i)
            {
                outcome.effects.push_back(std::make_pair(named(kEffects, result.effects[i]), static_cast<float>(result.effectDurations[i])));
            }
            for (int32_t i = 0; i < result.resistedCount; ++i)
            {
                outcome.resisted.push_back(named(kEffects, result.resisted[i]));
            }
            outcome.defense = named(kDefenses, result.defense);
            outcome.averted = result.averted;
            outcome.mitigated = result.mitigated;
            for (int32_t i = 0; i < result.bodyHitCount; ++i)
            {
                const int32_t* fields = result.bodyHits + i * DotNetOutcome::kBodyHitFields;
                outcome.bodyHits.push_back({named(kBodyParts, fields[0]), fields[1], fields[2], fields[3], fields[4]});
            }
            return outcome;
        }
    }
    return outcome;
}

bool CombatRules::costs(const CombatAttack& attack, int& health, int& action, int& mind)
{
    health = action = mind = 0;
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const AttackData data(attack);
        int32_t costs[3] = {};
        if (combat->costs(&data.data, costs) > 0)
        {
            health = costs[0];
            action = costs[1];
            mind = costs[2];
            return true;
        }
    }
    return false;
}

bool CombatRules::incap(int count, double recovery, bool& dies, int& seconds)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        int32_t kills = 0, lasts = 0;
        if (combat->incap(count, recovery, &kills, &lasts) > 0)
        {
            dies = kills != 0;
            seconds = lasts;
            return true;
        }
    }
    return false;
}

bool CombatRules::clone(DeathCause cause, bool stored, bool free, CloneCost& cost)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        int32_t whole[3] = {};
        double wear[2] = {};
        if (combat->clone(static_cast<int32_t>(cause), stored ? 1 : 0, free ? 1 : 0, whole, wear) > 0)
        {
            cost.wounds = whole[0];
            cost.battleFatigue = whole[1];
            cost.staysInsured = whole[2] != 0;
            cost.wear = wear[0];
            cost.insuredWear = wear[1];
            return true;
        }
    }
    return false;
}

bool CombatRules::moveReach(const std::string& name, std::string& kind, float& range, float& radius)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        int32_t which = 0;
        double reach[2] = {};
        const int32_t result = combat->moveReach(name.c_str(), &which, reach);
        if (result > 0)
        {
            kind = named(kMoveKinds, which);
            range = static_cast<float>(reach[0]);
            radius = static_cast<float>(reach[1]);
        }
        if (result >= 0)
        {
            return result > 0;
        }
    }
    return false;
}

bool CombatRules::move(const std::string& name, const CombatAttack& attack, float baseChance,
                       bool& landed, float& chance, float& duration)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const AttackData data(attack);
        int32_t lands = 0;
        double result[2] = {};
        if (combat->move(name.c_str(), &data.data, baseChance, &lands, result) > 0)
        {
            landed = lands != 0;
            chance = static_cast<float>(result[0]);
            duration = static_cast<float>(result[1]);
            return true;
        }
    }
    return false;
}

bool CombatRules::selfBuff(const std::string& name, const CombatAttack& attack, std::string& buff,
                           float& strength, float& duration, std::string& reason, float* delay)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const AttackData data(attack);
        char text[32] = {};
        double result[3] = {};
        const int32_t done = combat->selfBuff(name.c_str(), &data.data, text, result);
        if (done > 0)
        {
            buff = text;
            strength = static_cast<float>(result[0]);
            duration = static_cast<float>(result[1]);
            if (delay)
            {
                *delay = static_cast<float>(result[2]);
            }
            return true;
        }
        if (done == 0)
        {
            reason = text;
            return false;
        }
    }
    reason = "unknown";
    return false;
}

bool CombatRules::harvest(int quantity, int skill, int& amount, int& xp)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        int32_t result[2] = {};
        if (combat->harvest(quantity, skill, result) > 0)
        {
            amount = result[0];
            xp = result[1];
            return true;
        }
    }
    return false;
}

bool CombatRules::creatureSpecial(const std::vector<std::string>& names, const std::vector<std::string>& futile,
                                  CreatureSpecial& special, bool ordered)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        std::vector<DotNetPair> own, useless;
        for (const std::string& one : names)
        {
            own.push_back({one.c_str(), 1, ordered ? 1.0 : 0.0});
        }
        for (const std::string& one : futile)
        {
            useless.push_back({one.c_str(), 1, 0});
        }
        int32_t chosen[5] = {};
        double numbers[4] = {};
        if (combat->creatureSpecial(own.data(), static_cast<int32_t>(own.size()), useless.data(), static_cast<int32_t>(useless.size()),
                                    chosen, numbers) > 0)
        {
            special = CreatureSpecial();
            special.which = chosen[0];
            if (chosen[1] >= 0)
            {
                special.name = named(kEffects, chosen[1]);
                special.effect = CombatEffect(static_cast<float>(numbers[0]), static_cast<float>(numbers[1]));
                return true;
            }
            special.kind = static_cast<common::LastingKind>(chosen[2]);
            special.pool = chosen[3] >= 0 ? named(kPools, chosen[3]) : "";
            special.addsUp = chosen[4] != 0;
            special.strength = static_cast<int32_t>(numbers[0]);
            special.seconds = static_cast<float>(numbers[1]);
            special.interval = static_cast<float>(numbers[2]);
            special.potency = static_cast<int32_t>(numbers[3]);
            return true;
        }
    }
    return false;
}

bool CombatRules::incapWindow(int& seconds)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        int32_t window = 0;
        if (combat->incapWindow(&window) > 0)
        {
            seconds = window;
            return true;
        }
    }
    return false;
}

bool CombatRules::dizzyFall(bool& falls, float& seconds)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        int32_t down = 0;
        double wait = 0;
        if (combat->dizzyFall(&down, &wait) > 0)
        {
            falls = down != 0;
            seconds = static_cast<float>(wait);
            return true;
        }
    }
    return false;
}

bool CombatRules::effectRest(float& seconds)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        double rest = 0;
        if (combat->effectRest(&rest) > 0)
        {
            seconds = static_cast<float>(rest);
            return true;
        }
    }
    return false;
}

bool CombatRules::maxRange(const CombatWeapon& weapon, float& range)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const DotNetWeapon data = weaponData(weapon);
        double ranges[2] = {};
        if (combat->ranges(&data, ranges) > 0)
        {
            range = static_cast<float>(ranges[1]);
            return true;
        }
    }
    return false;
}

bool CombatRules::tooClose(const CombatAttack& attack)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const AttackData data(attack);
        int32_t close = 0;
        return combat->tooClose(&data.data, &close) > 0 && close != 0;
    }
    return false;
}

bool CombatRules::inRange(const CombatWeapon& weapon, float distance)
{
    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const DotNetWeapon data = weaponData(weapon);
        int32_t reaches = 0;
        if (combat->inRange(&data, distance, &reaches) > 0)
        {
            return reaches != 0;
        }
    }
    // No rules: the weapon's own range, else the old fixed reach.
    float reach = weapon.maxRange;
    if (reach <= 0)
    {
        reach = 6.0f;
        if (weapon.group == "pistol") reach = 35.0f;
        else if (weapon.group == "carbine") reach = 50.0f;
        else if (weapon.group == "rifle") reach = 64.0f;
    }
    return distance <= reach;
}

bool CombatRules::clientRanges(const CombatWeapon& weapon, std::string& layout, std::vector<double>& values)
{
    static const int kMaxFields = 8;

    layout.clear();
    values.clear();

    if (const DotNetCombatApi* combat = api(mScripts))
    {
        const DotNetWeapon data = weaponData(weapon);
        char fields[32] = {};
        double figures[kMaxFields] = {};
        const int32_t result = combat->clientRanges(&data, fields, figures);
        if (result > 0)
        {
            layout = fields;
            values.assign(figures, figures + layout.size());
        }
        if (result >= 0)
        {
            return result > 0;
        }
    }
    return false;
}
