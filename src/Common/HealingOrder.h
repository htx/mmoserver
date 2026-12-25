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

#ifndef SRC_COMMON_HEALING_ORDER_H_
#define SRC_COMMON_HEALING_ORDER_H_

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <sstream>
#include <string>

namespace common {

// What a healer types after a command: "/healWound self health", "/healDamage Mira",
// "/tendWound strength". Both may be missing, the order doesn't matter.
struct HealingOrder
{
    std::string patient;    // "self" or a name, in small letters; empty: the target
    std::string stat;       // one of the nine, or "poison", "disease" (/healEnhance); empty: none named
    uint64_t    target = 0;         // whom the command came for; 0: whoever is targeted when it runs
    bool        notSelf = false;    // "Use on Other" of a medicine: only whoever is targeted will do
};

inline bool IsStatName(const std::string& word)
{
    static const char* const stats[] = { "health", "strength", "constitution", "action", "quickness", "stamina", "mind", "focus", "willpower" };
    return std::find(std::begin(stats), std::end(stats), word) != std::end(stats);
}

inline std::string SmallLetters(std::string text)
{
    std::transform(text.begin(), text.end(), text.begin(), [] (unsigned char letter) { return static_cast<char>(std::tolower(letter)); });
    return text;
}

inline HealingOrder ParseHealingOrder(const std::string& typed, uint64_t target = 0)
{
    HealingOrder order;
    order.target = target;
    std::istringstream words(SmallLetters(typed));
    std::string word;
    while (words >> word)
    {
        std::string& place = IsStatName(word) || word == "poison" || word == "disease" ? order.stat : order.patient;
        // the first of each counts: of "Mira Sunfall" the first name
        if (place.empty())
        {
            place = word;
        }
    }
    return order;
}

}  // namespace common

#endif  // SRC_COMMON_HEALING_ORDER_H_
