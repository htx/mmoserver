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


#ifndef SRC_COMMON_VEHICLE_COLORS_H_
#define SRC_COMMON_VEHICLE_COLORS_H_

#include <cstdint>
#include <string>

namespace common {

// What a vehicle looks like as it comes: the numbers in its palettes of the frame (/private/index_color_1) and the trim (index_color_2).
const int kFrameOfVehicles = 17, kTrimOfVehicles = 4;

// How long paint lasts: "it will remain customized for up to 200 calls of the vehicle from the datapad", "notified ... once the customization lifespan
// reaches 5 calls remaining" (swganh wiki, Using Vehicle Customization tools).
const int kPaintLasts = 200, kPaintFadesFrom = 5;

// How high a vehicle hovers, in tenths of a metre. Whoever wears a jetpack hangs below it, so with the height of the others he would be in the ground to
// his waist (the height is ours: his feet are just clear of it).
const int kHoverHeight = 5, kJetpackHoverHeight = 16;

// The client's variables of a vehicle: how it hovers and drives, nearly the same for all, and its two colours. In the client's way to write them (version 2,
// how many, then each with its value; 0 is FF 01, 255 is FF 02, the end FF 03), and that as UTF-8.
inline std::string VehicleCustomization(int frame, int trim, int hover = kHoverHeight)
{
    struct Variable
    {
        uint8_t	id;
        int		value;
        bool	wide;		// two bytes
    };
    const Variable variables[] = {
        {0xDD, 0x28, true}, {0xDE, 0xCD, true}, {0xE2, 0x1E, true}, {0xDB, 0x1D, true}, {0xD8, 0x2D, true}, {0xDA, 0x63, true}, {0xD9, hover, true}, {0xE1, 0x19, true},
        {0xE0, 0x14, true}, {0xDF, 0x05, true}, {0xDC, 0x46, true}, {0xD5, 0x19, true}, {0x01, trim < 0 ? kTrimOfVehicles : trim & 0xFF, false}, {0xD6, 0x67, true}, {0x22, 0x11, false},
        {0xD7, 0xDB, true}, {0x02, frame < 0 ? kFrameOfVehicles : frame & 0xFF, false}};

    std::string bytes;
    const auto put = [&bytes] (int value) {
        if (value == 0 || value == 255)
        {
            bytes += '\xFF';
            value = value ? 2 : 1;
        }
        bytes += static_cast<char>(value);
    };
    for (const Variable& v : variables)
    {
        bytes += static_cast<char>(v.id);
        put(v.value);
        if (v.wide) put(0);
    }
    bytes = std::string("\x02") + static_cast<char>(sizeof(variables) / sizeof(variables[0])) + bytes + "\xFF\x03";

    std::string text;
    for (const char byte : bytes)
    {
        const uint8_t b = static_cast<uint8_t>(byte);
        if (b < 0x80)
        {
            text += byte;
            continue;
        }
        text += static_cast<char>(0xC0 | b >> 6);
        text += static_cast<char>(0x80 | (b & 0x3F));
    }
    return text;
}

}  // namespace common

#endif  // SRC_COMMON_VEHICLE_COLORS_H_
