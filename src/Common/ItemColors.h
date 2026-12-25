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


#ifndef SRC_COMMON_ITEM_COLORS_H_
#define SRC_COMMON_ITEM_COLORS_H_

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>

namespace common {

// The colours of a thing: a value for each variable of the client's customization_id_manager.iff,
// and the text in which the client gets them.

// index_color_1 to 4 of clothes and armor, as they are numbered there; the columns of item_customization
const uint32_t kColorVariables[] = {2, 1, 29, 49};
const uint32_t kColorVariablesEnd = 50;

// As it is kept: 0 means that the thing looks as it comes, so the colour 0 has another number, and
// 255 too. Their two bytes are the client's way to write them.
inline uint16_t StoredColor(uint32_t color)
{
    return static_cast<uint16_t>(color == 0 ? 511 : color == 255 ? 767 : color);
}

// The last colour of a palette somebody can choose: his skill's points above the first one, as
// far as the palette goes.
inline uint32_t HighestColor(uint32_t last_of_palette, int32_t skill)
{
    return std::min(last_of_palette, static_cast<uint32_t>(std::max(skill, 0)));
}

// values[variable] for the variables from 1 on; empty if all are 0.
inline std::string CustomizationText(const uint16_t* values, size_t end)
{
    std::string text;
    uint8_t count = 0;
    for (size_t i = 1; i < end; ++i)
    {
        if (!values[i])
            continue;

        const uint16_t stored = values[i] == 255 ? StoredColor(255) : values[i];
        text += static_cast<char>(i);
        text += static_cast<char>(stored & 0xFF);
        if (stored > 255)
            text += static_cast<char>(stored >> 8);
        ++count;
    }
    return count ? std::string("\x01") + static_cast<char>(count) + text + "\xFF\x03" : text;
}

}  // namespace common

#endif  // SRC_COMMON_ITEM_COLORS_H_
