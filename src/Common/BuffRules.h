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

#ifndef SRC_COMMON_BUFF_RULES_H_
#define SRC_COMMON_BUFF_RULES_H_

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <sstream>
#include <string>
#include <vector>

namespace common {

// What becomes of a buff when one of the same family is running already.
enum class SameBuff
{
    Stacks,         // both run, their amounts add up
    StrongerWins,   // stronger, or as strong and longer, takes its place; else refused
    Refused
};

enum class BuffMeeting { Beside, Replaces, Refused };

// "Equal or stronger buffs replace the old one" (notes, 17 March 2004). But an equal one
// that would end sooner doesn't: nobody's buff gets shorter by being given again.
inline BuffMeeting MeetBuff(SameBuff rule, int running, int fresh, bool ends_later)
{
    switch (rule)
    {
    case SameBuff::Stacks:          return BuffMeeting::Beside;
    case SameBuff::StrongerWins:    return fresh > running || (fresh == running && ends_later) ? BuffMeeting::Replaces : BuffMeeting::Refused;
    default:                        return BuffMeeting::Refused;
    }
}

// One of health, strength, constitution... of a creature.
struct PoolValues
{
    int32_t maximum;        // in use, 1 at least; wounds and encumbrance are not off it
    int32_t encumbrance;
    int32_t wounds;
    int32_t current;
    int32_t own = 0;        // the creature's own maximum, without any buff
    int32_t lacking = 0;    // how far all debuffs together are below the maximum in use
    int32_t taken = 0;      // what is taken from the maximum at the moment, 0 or below
    int32_t owed = 0;       // how much of that the pool couldn't pay

    // A point is always left of a pool that has any.
    int32_t Usable() const { return std::max(maximum - encumbrance - wounds, std::min(maximum, 1)); }
    // A client never hears of more wounds than its maximum has room for.
    int32_t ShownWounds() const { return std::min(wounds, std::max(maximum - encumbrance - 1, 0)); }
};

// What becomes of a maximum when a buff goes from one amount to another: a part of it is what
// is given, the other what is taken from the creature's own.
struct MaximumChange
{
    int32_t given = 0;
    int32_t taken = 0;

    void Add(int32_t before, int32_t after)
    {
        const int32_t below = std::min(after, 0) - std::min(before, 0);
        taken += below;
        given += after - before - below;
    }
};

// The maximum always takes all of `amount`, so that nothing of a buff is left when it is
// over; but the one in use never falls below 1, and what is below that waits in `lacking`.
// What is in the pool goes along, but at least 1 point stays: "buffs and debuff effects
// ... are not supposed to incapacitate players" (swganh wiki, Incapacitation).
inline PoolValues MoveMaximum(PoolValues pool, int32_t amount, bool taken)
{
    const int32_t before = pool.maximum;
    const int32_t sum = pool.maximum - pool.lacking + amount;
    pool.maximum = amount ? std::max(sum, 1) : pool.maximum;
    pool.lacking = amount ? pool.maximum - sum : pool.lacking;

    int32_t change = pool.maximum - before;
    if (taken)
    {
        // The last point that stays is no present: what the pool couldn't give is kept back
        // first when the maximum returns.
        if (change < 0)
        {
            pool.owed += pool.current > 0 ? std::max(1 - pool.current - change, 0) : -change;
        }
        else
        {
            const int32_t back = std::min(pool.owed, change);
            pool.owed -= back;
            change -= back;
        }
        pool.taken = std::min(pool.taken + amount, 0);
        pool.owed = pool.taken < 0 ? pool.owed : 0;
    }

    // Wounds that only a buff had room for go with it, and leave a point. But nothing that is
    // taken from the creature's own maximum heals it.
    // Armour doesn't either: it hides them only (ShownWounds).
    pool.wounds = std::max(std::min(pool.wounds, std::max(pool.maximum, pool.own) - 1), 0);
    // Who is incapacitated stays so.
    pool.current = pool.current > 0 ? std::max(std::min(pool.current + change, pool.Usable()), 1) : pool.current;
    return pool;
}

// Of a buff that turns from giving to taking, or back, each part in its turn.
inline PoolValues ChangeMaximum(PoolValues pool, const MaximumChange& change)
{
    if (change.taken > 0)
    {
        pool = MoveMaximum(pool, change.taken, true);
    }
    pool = MoveMaximum(pool, change.given, false);
    if (change.taken < 0)
    {
        pool = MoveMaximum(pool, change.taken, true);
    }
    return pool;
}

// Wounds taken or, below 0, healed. They only go into what is in the pool, and leave a point.
inline PoolValues ChangeWounds(PoolValues pool, int32_t wounds)
{
    if (wounds >= pool.current - 1)
    {
        wounds = wounds > 0 ? std::max(pool.current - 1, 0) : pool.current - 1;
    }
    pool.wounds = std::max(pool.wounds + wounds, 0);
    pool.current = std::min(pool.current, pool.Usable());
    return pool;
}

// Wounds that go in however little is left in the pool: those of damage over time, which has just emptied it,
// and what a healer pays. A point of the maximum stays. What is in the pool only goes down to what
// it can have then, and who has nothing left has nothing afterwards.
inline PoolValues AddWounds(PoolValues pool, int32_t wounds)
{
    const int32_t room = std::max(std::max(pool.maximum, pool.own) - 1 - pool.wounds, 0);
    pool.wounds += std::min(std::max(wounds, 0), room);
    pool.current = std::min(pool.current, pool.Usable());
    return pool;
}

// What armour takes from a secondary stat, which always is as high as it can be: whatever
// came first, armour, buff or wound, it ends up the same. Health, action and mind never have
// an encumbrance.
inline PoolValues ChangeEncumbrance(PoolValues pool, int32_t encumbrance)
{
    pool.encumbrance = std::max(encumbrance, 0);
    pool.current = pool.Usable();
    return pool;
}

// What a pool gets back in a second. Below a whole point, as under heavy armour, it adds up in
// `rest` until there is one: else such a pool would never fill up again.
inline int32_t RegeneratedPoints(float rate, float& rest)
{
    if (rate >= 1.0f)
    {
        return static_cast<int32_t>(rate);
    }
    rest += std::max(rate, 0.0f);
    if (rest < 1.0f)
    {
        return 0;
    }
    rest -= 1.0f;
    return 1;
}

// What a scouts' camp gives a pool at a time: the regeneration and twice the camp's part of it.
// Below a whole point a second it is as much less than at one, and adds up too.
inline int32_t CampPoints(float rate, float modifier, float& rest)
{
    const int32_t whole = std::max(static_cast<int32_t>(rate), 1);
    const int32_t points = whole + static_cast<int32_t>(whole * modifier) * 2;
    if (rate >= 1.0f)
    {
        return points;
    }
    rest += points * std::max(rate, 0.0f);
    const int32_t full = static_cast<int32_t>(rest);
    rest -= full;
    return full;
}

// The last part of a spice: what it gave falls to its opposite and comes back ("After the
// stat hits the floor, it begins raising again incrementally": swganh wiki, Using Spice).
struct Downer
{
    std::string                     name;               // "muon_gold", for its texts
    int64_t                         lasts = 0;          // ms, of the buff's time; 0: there is none
    int64_t                         falls = 0;          // ms of that until it is at its lowest
    uint32_t                        icon = 0;           // instead of the buff's own
    std::map<std::string, int32_t>  best;               // what the buff gives before it
    std::map<std::string, int32_t>  owed;               // PoolValues::owed; only in a saved buff

    bool HasBegun(int64_t left) const { return lasts > 0 && left <= lasts; }
};

// What is left of `best` with `left` ms to go. All of it is gone at the end.
inline int32_t AmountInDowner(int32_t best, int64_t left, const Downer& downer)
{
    if (!downer.HasBegun(left))
    {
        return best;
    }
    const int64_t passed = downer.lasts - std::max<int64_t>(left, 0);
    if (passed < downer.falls)
    {
        return static_cast<int32_t>(std::lround(best - 2.0 * best * passed / downer.falls));
    }
    const int64_t rises = std::max<int64_t>(downer.lasts - downer.falls, 1);
    return static_cast<int32_t>(std::lround(-1.0 * best * std::max<int64_t>(left, 0) / rises));
}

// How long until the next change, a step at a time, but exactly at the beginning, at the
// lowest and at the end.
inline int64_t NextInDowner(int64_t left, const Downer& downer, int64_t step)
{
    if (downer.lasts <= 0)
    {
        return left;
    }
    if (left > downer.lasts)
    {
        return left - downer.lasts;
    }
    const int64_t to_lowest = left - (downer.lasts - downer.falls);
    return std::min(std::min(step, left), to_lowest > 0 ? to_lowest : left);
}

// A buff as it is saved with a character.
struct SavedBuff
{
    std::string                     family;
    uint32_t                        icon = 0;
    int32_t                         strength = 0;
    uint32_t                        uses = 0;           // 0: it ends by time only
    int64_t                         left = 0;           // ms
    bool                            outlivesDeath = false;
    std::map<std::string, int32_t>  amounts;            // "attr_health", "knockdown_defense"...
    Downer                          downer;
};

inline std::string WriteAmounts(const std::map<std::string, int32_t>& amounts)
{
    std::ostringstream text;
    const char* between = "";
    for (const auto& amount : amounts)
    {
        text << between << amount.first << '=' << amount.second;
        between = ",";
    }
    return text.str();
}

inline std::map<std::string, int32_t> ReadAmounts(const std::string& text)
{
    std::map<std::string, int32_t> amounts;
    std::istringstream all(text);
    for (std::string amount; std::getline(all, amount, ','); )
    {
        const size_t equals = amount.find('=');
        int32_t value = 0;
        if (equals != std::string::npos && std::istringstream(amount.substr(equals + 1)) >> value)
        {
            amounts[amount.substr(0, equals)] = value;
        }
    }
    return amounts;
}

// family;icon;strength;uses;ms left;0 or 1;attr_health=150,attr_strength=150|family;...
// and with a downer, or what a pool still owes, after the amounts: ;name;its ms;ms to its lowest;its icon;attr_health=...;owed
inline std::string WriteBuffs(const std::vector<SavedBuff>& buffs)
{
    std::ostringstream text;
    for (size_t i = 0; i < buffs.size(); ++i)
    {
        const SavedBuff& buff = buffs[i];
        text << (i ? "|" : "") << buff.family << ';' << buff.icon << ';' << buff.strength << ';' << buff.uses << ';'
             << buff.left << ';' << (buff.outlivesDeath ? 1 : 0) << ';' << WriteAmounts(buff.amounts);
        if (buff.downer.lasts > 0 || !buff.downer.owed.empty())
        {
            text << ';' << buff.downer.name << ';' << buff.downer.lasts << ';' << buff.downer.falls << ';' << buff.downer.icon << ';'
                 << WriteAmounts(buff.downer.best) << ';' << WriteAmounts(buff.downer.owed);
        }
    }
    return text.str();
}

// What can't be read is left out.
inline std::vector<SavedBuff> ReadBuffs(const std::string& text)
{
    std::vector<SavedBuff> buffs;
    std::istringstream all(text);
    for (std::string one; std::getline(all, one, '|'); )
    {
        SavedBuff buff;
        std::istringstream fields(one);
        std::string amounts;
        std::getline(fields, buff.family, ';');
        int outlives = 0;
        char separator[5] = {};
        fields >> buff.icon >> separator[0] >> buff.strength >> separator[1] >> buff.uses >> separator[2]
               >> buff.left >> separator[3] >> outlives >> separator[4];
        if (!fields || buff.family.empty() || std::string(separator, 5) != ";;;;;")
        {
            continue;
        }
        buff.outlivesDeath = outlives != 0;
        std::getline(fields, amounts, ';');
        buff.amounts = ReadAmounts(amounts);
        Downer downer;
        if (std::getline(fields, downer.name, ';')
            && fields >> downer.lasts >> separator[0] >> downer.falls >> separator[1] >> downer.icon >> separator[2]
            && std::getline(fields, amounts, ';'))
        {
            downer.best = ReadAmounts(amounts);
            downer.owed = std::getline(fields, amounts, ';') ? ReadAmounts(amounts) : downer.owed;
            buff.downer = downer;
        }
        buffs.push_back(buff);
    }
    return buffs;
}

}  // namespace common

#endif  // SRC_COMMON_BUFF_RULES_H_
