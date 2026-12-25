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

#ifndef SRC_COMMON_WORNARMOR_H_
#define SRC_COMMON_WORNARMOR_H_

#include <cctype>
#include <cstdint>
#include <cstdlib>
#include <map>
#include <string>

namespace common {

// An armor_rating as 0 to 3. "None" protects from nothing: belts, bandoliers.
inline int ArmorLevel(std::string rating) {
    for (char& letter : rating) letter = static_cast<char>(tolower(static_cast<unsigned char>(letter)));
    return rating == "light" ? 1 : rating == "medium" ? 2 : rating == "heavy" ? 3 : atoi(rating.c_str());
}

// What armour takes from the secondary stats of who wears it: health from strength and
// constitution, action from quickness and stamina, mind from focus and willpower; never
// from health, action and mind themselves ("The Complete Guide to Armor and Armorcrafting",
// JaatoWaals, 6 April 2004).
struct Encumbrance {
    int32_t health = 0;
    int32_t action = 0;
    int32_t mind = 0;

    void Add(const Encumbrance& other) {
        health += other.health;
        action += other.action;
        mind += other.mind;
    }
    bool operator==(const Encumbrance& other) const {
        return health == other.health && action == other.action && mind == other.mind;
    }
};

// One line of a piece's encumbrance. "-", as ready-made armour has, weighs nothing.
inline int32_t EncumbranceOf(const std::string& value) {
    const double number = strtod(value.c_str(), nullptr);
    return number > 0 && number < 1000000 ? static_cast<int32_t>(number + 0.5) : 0;
}

// "You are not allowed to wear any armor that would reduce ANY secondary stat to 0 or lower"
// (the same guide). `own` is what the piece takes from the stat, `all` what it takes together
// with everything else worn then, `least` how high the stat is without any armour.
inline bool CanBear(int32_t own, int32_t all, int32_t least) {
    return own <= 0 || least - all >= 1;
}

// The slots of item_types.equipSlots (CreatureEquipSlot in the zone) that say which
// part of the body a piece of armour covers. Where a part has more than one, the
// later counts: what is worn on the chest over something else, and a bracer before
// long gloves, which reach the forearm.
struct ArmorSlot {
    const char* part;
    uint64_t slot;
};

constexpr ArmorSlot kArmorSlots[] = {
    {"head", 0x100000},                                     // hat
    {"chest", 0x200}, {"chest", 0x400},                     // chest1, chest2
    {"left_bicep", 0x8}, {"right_bicep", 0x10},
    {"left_bracer", 0x20}, {"left_bracer", 0x80},           // bracer_lower_l, bracer_upper_l
    {"right_bracer", 0x40}, {"right_bracer", 0x100},
    {"hands", 0x40000}, {"legs", 0x8000000}, {"feet", 0x80000000}
};

// The armour by the part of the body it covers. `at` gives the piece in a slot, or
// null where there is none or one that protects from nothing. The slots are those of
// the client's object templates, so an Ubese jacket covers the upper arms too, a
// Wookiee's chest plate also the head, chitin, R.I.S. and Mabari gloves the forearms.
template <class Item, class At>
std::map<std::string, Item*> ArmorByPart(At at) {
    std::map<std::string, Item*> worn;
    for (const ArmorSlot& part : kArmorSlots) {
        if (Item* const item = at(part.slot)) worn[part.part] = item;
    }
    return worn;
}

} // namespace common

#endif // SRC_COMMON_WORNARMOR_H_
