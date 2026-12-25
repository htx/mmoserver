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

#ifndef SRC_COMMON_WEAPON_LASTING_H_
#define SRC_COMMON_WEAPON_LASTING_H_

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdlib>
#include <string>
#include <utility>
#include <vector>

#include "Common/LastingRules.h"

namespace common {

// Poison, disease or fire that a weapon causes a number of times (docs/LOOT.md, "Damage over time on weapons").
// It stands among the weapon's attributes, under the client's names (obj_attr_n): "cat_wpn_dot_00.wpn_dot_type" and
// five more, under the heading "Damage Over Time". The client has three such headings.
const int kWeaponLastings = 3;

struct WeaponLasting
{
    LastingKind kind = LastingKind::Poison;
    uint8_t     bar = 0;        // of the nine; only a disease goes at another one than health, action and mind
    int32_t     strength = 0;   // of a tick
    int32_t     seconds = 0;
    int32_t     potency = 0;
    int32_t     uses = 0;
};

inline const std::vector<std::string>& WeaponLastingParts()
{
    static const std::vector<std::string> parts{"type", "attrib", "strength", "duration", "potency", "uses"};
    return parts;
}

// place: which of the three.
inline std::string WeaponLastingKey(int place, const std::string& part)
{
    return "cat_wpn_dot_0" + std::to_string(place) + ".wpn_dot_" + part;
}

// As the client shows them (its dot_type_..., the bars' names).
inline const std::vector<std::string>& LastingKindNames()
{
    static const std::vector<std::string> names{"Bleeding", "Fire", "Poison", "Disease"};
    return names;
}

inline const std::vector<std::string>& BarNames()
{
    static const std::vector<std::string> names{"Health", "Strength", "Constitution", "Action", "Quickness", "Stamina", "Mind", "Focus", "Willpower"};
    return names;
}

// Where a word stands in a list, in any case; -1: nowhere.
inline int PlaceOf(const std::vector<std::string>& list, const std::string& word)
{
    const auto found = std::find_if(list.begin(), list.end(), [&word] (const std::string& one) {
        return one.size() == word.size() && std::equal(one.begin(), one.end(), word.begin(), [] (char a, char b) {
            return std::tolower(static_cast<unsigned char>(a)) == std::tolower(static_cast<unsigned char>(b)); });
    });
    return found == list.end() ? -1 : static_cast<int>(found - list.begin());
}

typedef std::vector<std::pair<std::string, std::string>> AttributeList;

// For the functions of the database that write an item's attributes. The names and values are the server's own: nothing in
// them has to be escaped.
inline std::string AsJson(const AttributeList& attributes)
{
    std::string json = "[";
    for (const auto& attribute : attributes)
    {
        json += (json.size() > 1 ? ", " : "") + std::string("{\"name\": \"") + attribute.first + "\", \"value\": \"" + attribute.second + "\"}";
    }
    return json + "]";
}

inline void WriteWeaponLasting(int place, const WeaponLasting& lasting, AttributeList& attributes)
{
    const std::string values[] = {LastingKindNames()[static_cast<size_t>(lasting.kind)], BarNames()[lasting.bar], std::to_string(lasting.strength),
        std::to_string(lasting.seconds) + "s", std::to_string(lasting.potency) + "%", std::to_string(lasting.uses)};
    for (size_t i = 0; i < WeaponLastingParts().size(); ++i)
    {
        attributes.emplace_back(WeaponLastingKey(place, WeaponLastingParts()[i]), values[i]);
    }
}

// read: the attribute of a name, empty if there is none. False if there is nothing, or nothing that could do anything.
template<typename Read>
bool ReadWeaponLasting(int place, Read read, WeaponLasting& lasting)
{
    const auto number = [&] (const char* part) { return std::atoi(read(WeaponLastingKey(place, part)).c_str()); };
    lasting.uses = number("uses");
    if (lasting.uses <= 0)
    {
        return false;
    }
    const int kind = PlaceOf(LastingKindNames(), read(WeaponLastingKey(place, "type")));
    const int bar = PlaceOf(BarNames(), read(WeaponLastingKey(place, "attrib")));
    lasting.strength = number("strength");
    lasting.seconds = number("duration");
    lasting.potency = number("potency");
    if (kind < 0 || bar < 0 || lasting.strength <= 0 || lasting.seconds <= 0 || lasting.potency < 0)
    {
        return false;
    }
    lasting.kind = static_cast<LastingKind>(kind);
    lasting.bar = static_cast<uint8_t>(bar);
    return true;
}

}  // namespace common

#endif  // SRC_COMMON_WEAPON_LASTING_H_
