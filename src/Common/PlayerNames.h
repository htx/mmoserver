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

#ifndef SRC_COMMON_PLAYER_NAMES_H_
#define SRC_COMMON_PLAYER_NAMES_H_

#include <string>

namespace common {

// The longest name for a crafted thing: what a listing at the bazaar holds.
const size_t kLongestItemName = 127;

// The reference a client shows as the name in its own texts.
inline std::string NameReference(const char* file, const char* name)
{
    return std::string("@") + (file ? file : "") + ":" + (name ? name : "");
}

// The other way round: whether a text is such a reference, and then its two parts. A
// client only looks it up if it gets them in fields of their own; as a text of the
// player's it is shown as it is.
inline bool SplitReference(const std::string& text, std::string* file, std::string* name)
{
    const size_t colon = text.find(':');
    if (text.empty() || text[0] != '@' || colon == std::string::npos || colon < 2 || colon + 1 == text.size())
    {
        return false;
    }
    *file = text.substr(1, colon - 1);
    *name = text.substr(colon + 1);
    return true;
}

// For where only plain text will do: "@tatooine_region_names:mos_eisley" as "Mos Eisley".
// Anything else stays as it is.
inline std::string ReadableReference(const std::string& text)
{
    std::string file, name;
    if (!SplitReference(text, &file, &name))
    {
        return text;
    }
    for (size_t i = 0; i < name.size(); ++i)
    {
        if (name[i] == '_')
        {
            name[i] = ' ';
        }
        else if ((i == 0 || name[i - 1] == ' ') && name[i] >= 'a' && name[i] <= 'z')
        {
            name[i] = static_cast<char>(name[i] - 'a' + 'A');
        }
    }
    return name;
}

// What a player types as the name of something others get to see. A text that
// begins with '@' is a reference into the client's own texts: named
// "@weapon_name:sword_01" a piece of junk would be shown, and offered for
// sale, as that sword. A name needs no '@' at all, nor line breaks and the
// like, so they are left out; so are the spaces around it.
inline std::string CleanName(const std::string& typed, size_t longest)
{
    std::string name;
    for (char letter : typed)
    {
        const unsigned char code = static_cast<unsigned char>(letter);
        if (code >= 0x20 && code != 0x7f && letter != '@' && (letter != ' ' || !name.empty()))
        {
            name += letter;
        }
    }
    name.resize(name.size() < longest ? name.size() : longest);
    name.erase(name.find_last_not_of(' ') + 1);
    return name;
}

}  // namespace common

#endif  // SRC_COMMON_PLAYER_NAMES_H_
