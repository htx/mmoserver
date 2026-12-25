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

#ifndef SRC_COMMON_LASTING_RULES_H_
#define SRC_COMMON_LASTING_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <sstream>
#include <string>
#include <vector>

#include "Common/FoodRules.h"

namespace common {

// Damage over time (docs/MEDICINE.md): what becomes of it when more comes, at a tick, when it is
// treated and when its bearer goes away. How often a kind ticks and what it wounds is in the scripts.

// In the order of LastingKind in src/Scripting/Combat.cs.
enum class LastingKind : uint8_t { Bleeding, Fire, Poison, Disease };
const int kLastingKinds = 4;

struct Lasting
{
    LastingKind kind = LastingKind::Bleeding;
    uint8_t     bar = 0;            // of the nine: health, strength, constitution, action...
    int32_t     damage = 0;         // of a tick
    uint64_t    interval = 0;       // ms between two
    uint64_t    next = 0;           // ms, the caller's clock
    int32_t     ticks = 0;          // still to come
    uint64_t    attacker = 0;
    // What has a strength of its own, the same each time: "blaster", "poison_health_a"; one word. Empty:
    // a hit's.
    std::string source;
    bool        addsUp = false;     // the same of another attacker isn't in its way
    float       wound = 0;          // of a tick, fractions add up
    float       fatigue = 0;        // battle fatigue, likewise
    float       damageGrows = 0;    // % more for each point of battle fatigue the target has
    float       woundsGrow = 0;
    float       woundCarry = 0;     // what isn't a whole wound yet

    // Not saved: whose experience and loot it is (0: no player's), and which kind of experience.
    uint64_t    player = 0;
    uint32_t    xpType = 0;
};

// Everything one creature suffers from.
typedef std::vector<Lasting> LastingList;

// Health, action and mind, each followed by the two stats that go with it.
inline bool IsMainBar(uint8_t bar) { return bar % 3 == 0; }

inline bool Suffers(const LastingList& list, LastingKind kind)
{
    return std::any_of(list.begin(), list.end(), [kind] (const Lasting& one) { return one.kind == kind; });
}

// More of it. ----------------------------------------------------------------------------

// The same attack of two creatures: "NPC and creature poisons may be stacked on a player or pet's same HAM pool
// even while using the same special ... if a 150 damage dot was originally applied and a 2nd 150 dot
// from the same special is applied also, the next tick will be 300 damage" (wiki, Poison). One from each creature:
// our own choice, as is how often they poison at all.
inline bool AddUp(const Lasting& a, const Lasting& b)
{
    return a.addsUp && b.addsUp && a.kind == b.kind && a.bar == b.bar && a.source == b.source && a.attacker != b.attacker;
}

// Whether the two can't be on the same target:
//   bleeding, fire  "each player attacking a target can only have one fire dot, one health bleed,
//                   one action bleed and one mind bleed" (notes, 17 March 2004)
//   poison          one of each source for a pool, whoever it is from ("Poisons can be stacked on the same
//                   ham pool of a target provided that the poison sources are different": swganh wiki, Poison)
//   disease         "Only one type of disease can be placed on a HAM pool or secondary stat,
//                   regardless of the source" (wiki, Diseases)
inline bool InTheWay(const Lasting& a, const Lasting& b)
{
    if (a.kind != b.kind || AddUp(a, b))
    {
        return false;
    }
    switch (a.kind)
    {
    case LastingKind::Bleeding: return a.attacker == b.attacker && a.bar == b.bar;
    case LastingKind::Fire:     return a.attacker == b.attacker;
    case LastingKind::Poison:   return a.source == b.source && a.bar == b.bar;
    default:                    return a.bar == b.bar;
    }
}

enum class LastingMeeting
{
    Started,    // nothing of the kind was there
    More,       // beside others, or in the place of a weaker one
    Renewed,    // as strong as the one before: it lasts anew
    TooWeak     // nothing happens
};

// "If the fire dot damages are the same or higher then the fire dot tick cycle is reset. The higher
// damage dot will begin a new tick cycle using the higher damage" (wiki, Fire Dots; the others alike). But
// what is as strong each time doesn't put off the next tick, or a fast weapon's would never come: our
// own choice.
inline LastingMeeting AddLasting(LastingList& list, Lasting fresh)
{
    const bool more = Suffers(list, fresh.kind);
    // the same attack of another creature: both come at once
    const auto beside = std::find_if(list.begin(), list.end(), [&fresh] (const Lasting& one) { return AddUp(one, fresh); });
    if (beside != list.end() && beside->interval == fresh.interval)
    {
        fresh.next = beside->next;
    }

    const auto isInTheWay = [&fresh] (const Lasting& one) { return InTheWay(one, fresh); };
    const auto own = std::find_if(list.begin(), list.end(), isInTheWay);
    if (own == list.end())
    {
        list.push_back(fresh);
        return more ? LastingMeeting::More : LastingMeeting::Started;
    }
    // Several, if they added up.
    int32_t strength = 0;
    std::for_each(own, list.end(), [&] (const Lasting& one) { strength += isInTheWay(one) ? one.damage : 0; });
    if (fresh.damage < strength)
    {
        return LastingMeeting::TooWeak;
    }
    const Lasting before = *own;
    *own = fresh;
    if (fresh.damage == strength && !fresh.source.empty())
    {
        own->next = std::min(before.next, fresh.next);
        own->ticks = std::max(before.ticks, fresh.ticks);
        own->woundCarry = before.woundCarry;
    }
    list.erase(std::remove_if(own + 1, list.end(), isInTheWay), list.end());
    return fresh.damage > strength ? LastingMeeting::More : LastingMeeting::Renewed;
}

// A tick. --------------------------------------------------------------------------------

struct LastingTick
{
    int32_t damage;
    int32_t wounds;
};

// "Dots no longer incapacitate the target. If a given dot pulse would reduce the target to less than
// one, the pool is instead taken down to 1" (notes, 13 November 2003).
//   current         what is in the pool
//   battle_fatigue  the target's
//   absorbed        percent of it that doesn't get through: "Certain items and abilities work to reduce the
//                   amount of damage that a dot can inflict on a target at every tick" (wiki, Dot Damage Absorption)
// The six other stats don't fill up by themselves, so they are only wounded: our own choice.
inline LastingTick TakeTick(Lasting& lasting, int32_t current, int32_t battle_fatigue, double absorbed = 0)
{
    const float through = static_cast<float>(1 - std::min(std::max(absorbed, 0.0), 100.0) / 100);
    const auto grown = [=] (float value, float grows) { return value * through * (100 + grows * battle_fatigue) / 100; };

    LastingTick tick = { 0, 0 };
    if (IsMainBar(lasting.bar))
    {
        const int32_t damage = static_cast<int32_t>(std::lround(grown(static_cast<float>(lasting.damage), lasting.damageGrows)));
        tick.damage = std::max(std::min(damage, current - 1), 0);
    }
    lasting.woundCarry += grown(lasting.wound, lasting.woundsGrow);
    tick.wounds = static_cast<int32_t>(lasting.woundCarry);
    lasting.woundCarry -= static_cast<float>(tick.wounds);
    lasting.next += lasting.interval;
    --lasting.ticks;
    return tick;
}

// "Fire Dots can only take the target's ham bar down to its base value. For instance if a player's original
// mind bar stat is 1000 and has a 500 stat mind buff while on fire, then this will result in a ham pool
// that is 501/1500 with 999 wounds" (wiki, Fire Dots, and the same for diseases).
//   own     the maximum without any buff
inline int32_t WoundsWithRoom(int32_t wounds, int32_t own, int32_t wounded)
{
    return std::max(std::min(wounds, own - 1 - wounded), 0);
}

// Less of it. ----------------------------------------------------------------------------

// First Aid and cures: so much off the ticks of a kind, the strongest first. What has nothing left is
// over. Returns what was taken off them all.
inline int32_t WeakenLasting(LastingList& list, LastingKind kind, int32_t amount)
{
    std::vector<Lasting*> strongest;
    for (Lasting& one : list)
    {
        if (one.kind == kind)
        {
            strongest.push_back(&one);
        }
    }
    std::stable_sort(strongest.begin(), strongest.end(), [] (const Lasting* a, const Lasting* b) { return a->damage > b->damage; });

    const int32_t before = amount;
    for (Lasting* one : strongest)
    {
        const int32_t taken = std::min(amount, one->damage);
        const float left = 1 - static_cast<float>(taken) / static_cast<float>(one->damage);
        one->wound *= left;
        one->fatigue *= left;
        one->damage -= taken;
        amount -= taken;
    }
    list.erase(std::remove_if(list.begin(), list.end(), [] (const Lasting& one) { return one.damage <= 0; }), list.end());
    return before - amount;
}

// What a cure takes off a tick of which a part is absorbed: "Dot cure effectiveness checks are made after dot
// absorption value checks", a dot of 1000 with an absorption of 25% needs a cure of 750 (wiki, Cure Poison
// Effectiveness).
inline int32_t CureBehindAbsorption(int32_t cure, double absorbed)
{
    return absorbed >= 100 ? std::numeric_limits<int32_t>::max()
        : static_cast<int32_t>(std::min<double>(std::lround(cure * 100 / (100 - std::max(absorbed, 0.0))), std::numeric_limits<int32_t>::max()));
}

// Dustcrepe: everything lasts so many percent less long than it still would. False if there is nothing.
// What has no tick left stays in the list, for the caller to end.
inline bool ShortenLasting(LastingList& list, uint64_t now, int percent)
{
    for (Lasting& one : list)
    {
        const int64_t next = one.next > now ? static_cast<int64_t>(one.next - now) : 0;
        one.ticks = TicksInLessTime(one.ticks, next, static_cast<int64_t>(one.interval), percent);
    }
    return !list.empty();
}

// While its bearer is away. --------------------------------------------------------------

// kind;bar;damage;ms between two ticks;ms to the next;ticks;attacker;wound;fatigue;damage grows;wounds
// grow;wound carry;source|kind;... and a 1 after the source of what adds up.
inline std::string WriteLasting(const LastingList& list, uint64_t now)
{
    std::ostringstream text;
    const char* between = "";
    for (const Lasting& one : list)
    {
        text << between << static_cast<int>(one.kind) << ';' << static_cast<int>(one.bar) << ';' << one.damage << ';' << one.interval
             << ';' << (one.next > now ? one.next - now : 0) << ';' << one.ticks << ';' << one.attacker << ';' << one.wound << ';'
             << one.fatigue << ';' << one.damageGrows << ';' << one.woundsGrow << ';' << one.woundCarry << ';' << one.source << (one.addsUp ? ";1" : "");
        between = "|";
    }
    return text.str();
}

// What can't be read, or could never have been written, is left out.
inline LastingList ReadLasting(const std::string& text, uint64_t now)
{
    LastingList list;
    std::istringstream all(text);
    for (std::string part; std::getline(all, part, '|'); )
    {
        std::replace(part.begin(), part.end(), ';', ' ');
        std::istringstream fields(part);
        Lasting one;
        int kind = 0;
        int bar = 0;
        uint64_t left = 0;
        fields >> kind >> bar >> one.damage >> one.interval >> left >> one.ticks >> one.attacker >> one.wound >> one.fatigue
               >> one.damageGrows >> one.woundsGrow >> one.woundCarry;
        const bool pool = bar >= 0 && bar <= 8 && (kind == static_cast<int>(LastingKind::Disease) || IsMainBar(static_cast<uint8_t>(bar)));
        if (!fields || kind < 0 || kind >= kLastingKinds || !pool || one.damage <= 0 || one.ticks <= 0 || one.interval < 1000)
        {
            continue;
        }
        int addsUp = 0;
        fields >> one.source >> addsUp;
        one.addsUp = addsUp != 0;
        one.kind = static_cast<LastingKind>(kind);
        one.bar = static_cast<uint8_t>(bar);
        one.next = now + std::min(left, one.interval);
        list.push_back(one);
    }
    return list;
}

}  // namespace common

#endif  // SRC_COMMON_LASTING_RULES_H_
