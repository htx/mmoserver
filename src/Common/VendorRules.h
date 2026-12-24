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

#ifndef SRC_COMMON_VENDOR_RULES_H_
#define SRC_COMMON_VENDOR_RULES_H_

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <iterator>
#include <set>
#include <string>
#include <vector>

#include "Common/PlayerNames.h"

namespace common {

// The rules of players' vendors that need nothing but numbers and texts (KNOWN_ISSUES
// #102, #103). The texts returned are the client's keys (string/en/player_structure.stf).

// Our own choice: no source tells how long a name could be. 128 letters hold it together
// with planet, region and place, as the client gets it when goods lie at a vendor.
const size_t kLongestVendorName = 40;

enum VendorKind
{
    VendorKind_Terminal = 0,
    VendorKind_Droid = 1,
    VendorKind_Npc = 2
};

struct VendorDesign
{
    unsigned int	id;
    int				kind;
    std::string		text;	// the client's key for its name
    int				hiring;	// the skill mod it takes
};
typedef std::vector<VendorDesign> VendorDesigns;

// What somebody with that much hiring can choose from, the easiest first.
inline VendorDesigns DesignsFor(const VendorDesigns& all, int kind, int hiring)
{
    VendorDesigns offered;
    std::copy_if(all.begin(), all.end(), std::back_inserter(offered), [=] (const VendorDesign& design) {
        return design.kind == kind && design.hiring <= hiring;
    });
    std::stable_sort(offered.begin(), offered.end(), [] (const VendorDesign& a, const VendorDesign& b) {
        return a.hiring < b.hiring;
    });
    return offered;
}

// Terminals, droids and NPCs, in the order the client's texts name them; only the kinds
// of which there is something to choose.
inline std::vector<int> KindsFor(const VendorDesigns& all, int hiring)
{
    std::vector<int> kinds;
    for (int kind : {VendorKind_Terminal, VendorKind_Droid, VendorKind_Npc})
    {
        if (!DesignsFor(all, kind, hiring).empty())
        {
            kinds.push_back(kind);
        }
    }
    return kinds;
}

// What the player typed (UTF-8), as the vendor's name; empty if it can't be one. Colours
// ("\#ff0000") and references into the client's texts ("@...") are left out. Letters
// beyond ASCII are refused: things' names go to the clients as single bytes.
inline std::string VendorName(const std::string& typed)
{
    std::string name;
    for (size_t i = 0; i < typed.size(); ++i)
    {
        if (static_cast<unsigned char>(typed[i]) >= 0x80)
        {
            return "";
        }
        if (typed[i] != '\\')
        {
            name += typed[i];
        }
        else if (i + 1 < typed.size() && typed[i + 1] == '#')
        {
            ++i;
            for (int digits = 0; digits < 6 && i + 1 < typed.size() && isxdigit(static_cast<unsigned char>(typed[i + 1])); ++digits)
            {
                ++i;
            }
            if (typed[i] == '#' && i + 1 < typed.size() && typed[i + 1] == '.')
            {
                ++i;
            }
        }
    }
    name = CleanName(name, std::string::npos);
    const bool readable = std::any_of(name.begin(), name.end(), [] (char letter) { return isalnum(static_cast<unsigned char>(letter)); });
    return readable && name.size() <= kLongestVendorName ? name : "";
}

// Whether one of its words is among the refused ones, which are in small letters.
inline bool IsObscene(const std::string& name, const std::set<std::string>& refused)
{
    std::string word;
    for (char letter : name + " ")
    {
        if (isalpha(static_cast<unsigned char>(letter)))
        {
            word += static_cast<char>(tolower(static_cast<unsigned char>(letter)));
        }
        else
        {
            if (refused.count(word))
            {
                return true;
            }
            word.clear();
        }
    }
    return false;
}

// Why no vendor can stand where the player is, or NULL if one can. has_rights: he is the
// house's owner or on its admin or vendor list.
inline const char* WhyNoVendorHere(bool in_building, bool players_house, bool is_public, bool has_rights)
{
    if (!in_building)
    {
        return "drop_npc_vendor_building";
    }
    if (!players_house || !has_rights)
    {
        return "drop_npc_vendor_perm";
    }
    return is_public ? NULL : "vendor_public_only";
}

// What a vendor's upkeep stands at: credits in the pool, points of its condition, credits
// an hour, points when it is whole, credits for each point of repair.
struct VendorUpkeep
{
    int64_t	pool;
    int64_t	condition;
    int64_t	rate;
    int64_t	whole;
    int64_t	repair_price;
};

// The lines about it for the window Status.
inline std::vector<std::string> UpkeepLines(const VendorUpkeep& upkeep)
{
    std::vector<std::string> lines;
    lines.push_back("Maintenance Rate: " + std::to_string(upkeep.rate) + "/hr");

    std::string pool = "Maintenance Pool: " + std::to_string(upkeep.pool);
    if (upkeep.rate > 0)
    {
        const int64_t hours = upkeep.pool / upkeep.rate;
        pool += " (" + std::to_string(hours / 24) + " days, " + std::to_string(hours % 24) + " hours)";
    }
    lines.push_back(pool);

    const int64_t whole = std::max<int64_t>(upkeep.whole, 1);
    const int64_t left = std::min(std::max<int64_t>(upkeep.condition, 0), whole);
    // not 100% before it is, and not 0% while it works
    const int64_t percent = left == 0 ? 0 : std::max<int64_t>(left * 100 / whole, 1);
    std::string condition = "Condition: " + std::to_string(percent) + "%";
    if (left < whole)
    {
        condition += " (repair: " + std::to_string((whole - left) * upkeep.repair_price) + " credits)";
    }
    lines.push_back(condition);
    if (left == 0)
    {
        lines.push_back("Deactivated: nothing new can be put up for sale until maintenance is paid");
    }
    return lines;
}

// The credits somebody typed: 1 to 100,000 (the client's text vendor_maint_invalid), 0 if
// it is anything else.
inline int32_t UpkeepAmount(const std::string& typed)
{
    int32_t amount = 0;
    if (typed.empty() || typed.size() > 6)
    {
        return 0;
    }
    for (char digit : typed)
    {
        if (digit < '0' || digit > '9')
        {
            return 0;
        }
        amount = amount * 10 + (digit - '0');
    }
    return amount <= 100000 ? amount : 0;
}

}  // namespace common

#endif  // SRC_COMMON_VENDOR_RULES_H_
