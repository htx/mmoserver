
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

#pragma once

#include <cstdint>

#include "SkillEnums.h"

// The spoken languages. A language's number is its row in the client's datatables/game_language/game_language.iff, counted from 1.
// What is said always goes out as it was typed, with the speaker's language: the client of someone who doesn't understand it
// garbles the text.
namespace languages {

struct Language {
    const char* name;           // the entry in the client's game_language texts
    uint32_t speak;             // the skill mod of those who speak it
};

const uint32_t kBasic = 1, kLast = 11;

// null: there is no such language
inline const Language* find(uint32_t id) {
    static const Language kLanguages[] = {
        {"basic", SMod_language_basic_speak},
        {"rodese", SMod_language_rodian_speak},
        {"dosh", SMod_language_trandoshan_speak},
        {"moncalamarian", SMod_language_moncalamari_speak},
        {"shyriiwook", SMod_language_wookiee_speak},
        {"bothese", SMod_language_bothan_speak},
        {"ryl", SMod_language_twilek_speak},
        {"zabrak", SMod_language_zabrak_speak},
        {"lekku", SMod_language_lekku_speak},
        {"ithorian", SMod_language_ithorian_speak},
        {"sullustan", SMod_language_sullustan_speak},
    };
    return id >= kBasic && id <= kLast ? &kLanguages[id - 1] : nullptr;
}

template <typename Creature>
bool speaks(Creature* creature, uint32_t id) {
    const Language* language = find(id);
    return language != nullptr && creature->getSkillModValue(language->speak) > 0;
}

// the one the creature uses if it may, else the first it speaks (a Wookiee: Shyriiwook)
template <typename Creature>
uint32_t allowed(Creature* creature, uint32_t id) {
    if (speaks(creature, id)) {
        return id;
    }
    for (uint32_t other = kBasic; other <= kLast; ++other) {
        if (speaks(creature, other)) {
            return other;
        }
    }
    return kBasic;
}

}  // namespace languages
