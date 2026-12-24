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

#include <cstdint>
#include <map>
#include <string>

namespace common {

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
