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

#ifndef SRC_COMMON_SLICING_RULES_H_
#define SRC_COMMON_SLICING_RULES_H_

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdlib>
#include <iterator>
#include <map>
#include <string>
#include <utility>
#include <vector>

namespace common {

// The rules of slicing that need nothing but numbers and texts (KNOWN_ISSUES #123). The
// texts returned are the client's keys (string/en/slicing/slicing.stf).

// What can be sliced. All go the same way: one window, a cut, a second window, a cut.
enum SliceKind
{
    SliceKind_Weapon = 0,
    SliceKind_Armor,
    SliceKind_Container,
    SliceKind_Terminal
};

struct SliceKindTexts
{
    const char* name;		// the first part of its windows' texts
    const char* ability;	// what a smuggler needs (the client's skills.iff)
    const char* noKit;		// the kit is missing; empty: it needs none
    const char* failed;
    const char* altered;	// the attribute that tells everybody of it (obj_attr_n.stf); empty: none
};

inline const SliceKindTexts& SliceTexts(SliceKind kind)
{
    static const SliceKindTexts kTexts[] = {
        {"weapon", "slice_weaponsbasic", "no_weapon_kit", "fail_weapon", "hacked1"},
        {"armor", "slice_armor", "no_armor_kit", "fail_armor", "hacked"},
        {"container", "slice_containers", "", "container_fail", ""},
        {"terminal", "slice_terminals", "", "terminal_fail", ""},
    };
    return kTexts[kind];
}

// Also the row a wire has in both windows.
enum SliceWire
{
    SliceWire_Blue = 0,
    SliceWire_Red = 1
};

inline SliceWire OtherWire(SliceWire wire)
{
    return wire == SliceWire_Blue ? SliceWire_Red : SliceWire_Blue;
}

// The windows. -------------------------------------------------------------------------

inline std::vector<std::string> SliceFirstRows()
{
    return {"blue_cable", "red_cable", "use_clamp", "use_analyzer"};
}

inline std::vector<std::string> SliceSecondRows(SliceWire cut)
{
    return {cut == SliceWire_Blue ? "blue_cable_cut" : "blue_cable", cut == SliceWire_Red ? "red_cable_cut" : "red_cable"};
}

enum SliceStep
{
    SliceStep_None = 0,		// no such row
    SliceStep_CutRight,		// the second window follows
    SliceStep_CutWrong,		// it has failed
    SliceStep_Clamp,
    SliceStep_Analyzer,
    SliceStep_Look,			// at the wire that is cut already: costs nothing
    SliceStep_CutLast		// can't fail, there is only one wire left
};

inline SliceStep SliceFirstStep(int row, SliceWire right)
{
    switch (row)
    {
    case SliceWire_Blue:
    case SliceWire_Red:
        return row == right ? SliceStep_CutRight : SliceStep_CutWrong;
    case 2:
        return SliceStep_Clamp;
    case 3:
        return SliceStep_Analyzer;
    default:
        return SliceStep_None;
    }
}

inline SliceStep SliceSecondStep(int row, SliceWire cut)
{
    return row != SliceWire_Blue && row != SliceWire_Red ? SliceStep_None : row == cut ? SliceStep_Look : SliceStep_CutLast;
}

// Which wire a Flow Analyzer Node names: the right one in `chance` of 100 cases, every node
// for itself. roll: 1 to 100.
inline SliceWire SliceNodeSays(SliceWire right, int roll, int chance)
{
    return roll <= chance ? right : OtherWire(right);
}

// The first window's text after a node or a clamp has named a wire.
inline std::string SliceToolText(SliceKind kind, bool clamp, SliceWire named)
{
    return std::string(SliceTexts(kind).name) + (clamp ? "_clamp_" : "_analyze_") + (named == SliceWire_Blue ? "0" : "1");
}

// What comes out of it. ------------------------------------------------------------------

// A slice's percentage is `lowest` and two rolls, 0 to `first` and 0 to `second`: a quarter
// of the range and the rest. The players' diagram of some 700 to 1000 slices of each
// kind rises over the lowest quarter, is flat in the middle, falls over the highest
// quarter, and its ends are rare (swganh wiki, "Way'ev-Da Slicing Graphs"; reconstructed).
struct SliceRolls
{
    int first;
    int second;
};

inline SliceRolls SliceRollsFor(int lowest, int highest)
{
    const int range = std::max(highest - lowest, 0);
    return SliceRolls{range / 4, range - range / 4};
}

// Which percentages a skill brings (the table slicing_results).
struct SliceRange
{
    int lowest;
    int highest;
};

// The best of those a smuggler has.
inline SliceRange BestSliceRange(const std::vector<SliceRange>& his)
{
    SliceRange best = {0, 0};
    for (const SliceRange& range : his)
    {
        if (range.highest > best.highest || (range.highest == best.highest && range.lowest > best.lowest))
        {
            best = range;
        }
    }
    return best;
}

// Values. --------------------------------------------------------------------------------
// Things have theirs as texts, and some have none: empty, "-" or "NULL". What is no number
// is returned as it is.

// Hundredths, or -1. `percentSign`: whether it ends with one.
inline int64_t SliceNumber(const std::string& value, bool* percentSign = nullptr)
{
    std::string number = value;
    const bool sign = !number.empty() && number.back() == '%';
    if (sign)
    {
        number.pop_back();
    }
    int points = 0;
    for (char letter : number)
    {
        points += letter == '.';
        if (letter != '.' && !isdigit(static_cast<unsigned char>(letter)))
        {
            return -1;
        }
    }
    if (number.empty() || number.size() > 12 || points > 1 || !isdigit(static_cast<unsigned char>(number[0])))
    {
        return -1;
    }
    if (percentSign)
    {
        *percentSign = sign;
    }
    return static_cast<int64_t>(strtod(number.c_str(), nullptr) * 100 + 0.5);
}

// With at most two decimals, and none that is a 0 at the end.
inline std::string SliceDecimals(int64_t hundredths)
{
    std::string text = std::to_string(hundredths / 100);
    if (const int64_t rest = hundredths % 100)
    {
        text += '.';
        text += static_cast<char>('0' + rest / 10);
        if (rest % 10)
        {
            text += static_cast<char>('0' + rest % 10);
        }
    }
    return text;
}

// Its decimals are dropped.
inline std::string SlicedDamage(const std::string& value, int percent)
{
    const int64_t number = SliceNumber(value);
    return number < 0 ? value : std::to_string(number * (100 + percent) / 10000);
}

// Seconds between two attacks: less is faster.
inline std::string SlicedSpeed(const std::string& value, int percent)
{
    const int64_t number = SliceNumber(value);
    return number < 0 ? value : SliceDecimals((number * (100 - percent) + 50) / 100);
}

// Up to `limit` percent; what is above it already stays there.
inline std::string SlicedEffectiveness(const std::string& value, int percent, int limit)
{
    bool sign = false;
    const int64_t number = SliceNumber(value, &sign);
    if (number < 0 || number >= limit * 100)
    {
        return value;
    }
    const int64_t tenths = std::min<int64_t>((number * (100 + percent) + 500) / 1000, limit * 10);
    return std::to_string(tenths / 10) + "." + std::to_string(tenths % 10) + (sign ? "%" : "");
}

inline std::string SlicedEncumbrance(const std::string& value, int percent)
{
    const int64_t number = SliceNumber(value);
    return number < 0 ? value : std::to_string((number * (100 - percent) + 5000) / 10000);
}

// Mission terminals and containers. --------------------------------------------------------

// What a mission pays, in credits or faction points, when it is on a sliced terminal's list.
inline int64_t RaisedPay(int64_t pay, int percent)
{
    return pay + (pay * percent + 50) / 100;
}

// For the client's "in %DI seconds": never 0 while it isn't over.
inline int SecondsLeft(uint64_t ends, uint64_t now)
{
    return ends > now ? static_cast<int>((ends - now + 999) / 1000) : 0;
}

// Who begins at a mission terminal keeps others from it, but not for longer than `lasts`, however
// often he begins anew. Then it is his again only after a pause as long. Times in ms.
class TerminalHolds
{
public:
    // until when it is his; in the past: it isn't
    uint64_t until(uint64_t who, uint64_t terminal, uint64_t now, uint64_t lasts)
    {
        for (auto hold = holds_.begin(); hold != holds_.end();)
        {
            hold = hold->second + 2 * lasts <= now ? holds_.erase(hold) : std::next(hold);
        }
        return holds_.insert(std::make_pair(std::make_pair(who, terminal), now)).first->second + lasts;
    }
    void forget(uint64_t who)
    {
        holds_.erase(holds_.lower_bound(std::make_pair(who, uint64_t(0))), holds_.upper_bound(std::make_pair(who, ~uint64_t(0))));
    }
    size_t size() const
    {
        return holds_.size();
    }

private:
    std::map<std::pair<uint64_t, uint64_t>, uint64_t> holds_;	// player and terminal: since when
};

// Which one of several, each as likely as its weight says. roll: 0 to below the weights' sum.
// -1: there is none.
inline int PickByWeight(const std::vector<uint32_t>& weights, uint32_t roll)
{
    for (size_t i = 0; i < weights.size(); ++i)
    {
        if (roll < weights[i])
        {
            return static_cast<int>(i);
        }
        roll -= weights[i];
    }
    return -1;
}

// How many things are in a locked container. first: 1 to 100, in `empty` of them it is empty;
// second: 1 to the most.
inline int ThingsInCrate(int first, int empty, int second)
{
    return first <= empty ? 0 : second;
}

// Many weapons have no damage or speed in the data: nothing to slice.
inline bool CanSliceWeapon(const std::string& least, const std::string& most, const std::string& speed)
{
    return SliceNumber(least) >= 0 && SliceNumber(most) > 0 && SliceNumber(speed) > 0;
}

}  // namespace common

#endif  // SRC_COMMON_SLICING_RULES_H_
