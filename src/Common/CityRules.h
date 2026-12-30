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

#ifndef SRC_COMMON_CITY_RULES_H_
#define SRC_COMMON_CITY_RULES_H_

#include "Common/GuildRules.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>

// What a player city is and what its rules say (docs/CITIES.md). The ChatServer decides with these and writes to the database; the zones keep a copy of it
// and use the same rules for what they offer and refuse. All times are seconds since 1970. The numbers come from the database (CityBook).

namespace common {

const int kCityRanks = 5;

enum CityState : uint8_t {
    CityState_New       = 0,    // its zoning permits wait for the first citizens
    CityState_Valid     = 1,
    CityState_Warned    = 2     // fallen below the least number of citizens
};

// What a zone asks the ChatServer for (opIsmCityRequest); the player it comes from is the one who acts.
enum CityRequest : uint8_t {
    CityRequest_Look            = 1,    // structures or residences have come, gone or changed hands
    CityRequest_Residence       = 2,    // who: the structure he declares his residence
    CityRequest_Revoke          = 3,    // his citizenship
    CityRequest_Name            = 4,    // first
    CityRequest_Register        = 5,    // number: 1 or 0
    CityRequest_Zoning          = 6,    // number: 1 or 0
    CityRequest_Militia         = 7,    // who, number: 1 added, 0 removed
    CityRequest_Tax             = 8,    // first: which, number
    CityRequest_Withdraw        = 9,    // number, first: the reason
    CityRequest_Specialization  = 10,   // first: which, empty for none
    CityRequest_Ban             = 11,   // who, number: 1 banned, 0 pardoned
    CityRequest_Rights          = 12,   // who: granted, or taken back if he has them
    CityRequest_Place           = 13,   // number: city_things.id, who: the item of a decoration, second: "x y z oy ow cell"
    CityRequest_Remove          = 14,   // who: the city_objects.id
    CityRequest_Turn            = 15,   // who: the city_objects.id, number: a quarter
    CityRequest_Candidate       = 16,   // number: 1 or 0
    CityRequest_Vote            = 17,   // who, 0 to abstain
    CityRequest_Destroy         = 18,   // who: the structure; the hall: the whole city
    CityRequest_Force           = 19    // staff. number: 1 the weekly update, 2 the election, 3 a rank up, 4 a rank down
};

struct CityCitizen
{
    uint64_t    id = 0;
    std::string name;
    int64_t     joined = 0;
    int64_t     lastSeen = 0;
    bool        militia = false;
    bool        candidate = false;
    int64_t     candidateChanged = 0;
    uint64_t    vote = 0;           // the candidate's id, 0: none
};

// a structure that belongs to the city itself
struct CityStructure
{
    uint64_t    id = 0;
    uint32_t    type = 0;           // structure_type_data
    std::string name;               // its own, if it has one
    uint32_t    damage = 0;
    int64_t     invalidSince = 0;   // the rank doesn't support it since then; 0: it does
    float       x = 0, y = 0, z = 0;
};

enum CityThingKind : uint8_t {
    CityThing_Terminal      = 1,
    CityThing_Trainer       = 2,
    CityThing_Decoration    = 3
};

// a mission terminal, trainer or decoration
struct CityObject
{
    uint64_t    id = 0;
    uint32_t    thing = 0;          // city_things.id
    uint64_t    object = 0;         // the terminal, npc or item it is
    uint64_t    cell = 0;
    float       x = 0, y = 0, z = 0, oy = 0, ow = 1;
};

struct City
{
    uint32_t    id = 0;
    uint32_t    version = 0;        // counts the changes
    std::string name;
    uint32_t    planet = 0;
    uint64_t    hall = 0;
    float       x = 0, z = 0;
    uint64_t    mayor = 0;
    std::string mayorName;
    std::string founder;
    int64_t     founded = 0;
    int         rank = 1;
    CityState   state = CityState_New;
    int64_t     due = 0;            // when a new or warned one is looked at again
    int64_t     nextUpdate = 0;
    int64_t     electionStart = 0;
    int64_t     electionEnd = 0;
    int         incomeTax = 0;
    int         propertyTax = 0;
    int         salesTax = 0;
    int         travelFee = 0;
    int         garageFee = 0;
    std::string specialization;
    int64_t     specializationSet = 0;
    bool        registered = false;
    bool        zoned = false;
    int64_t     withdrawn = 0;
    std::map<uint64_t, CityCitizen>     citizens;
    std::set<uint64_t>                  banned;
    std::map<uint64_t, int64_t>         rights;     // who may build, and until when
    std::map<uint64_t, CityStructure>   structures;
    std::map<uint64_t, CityObject>      objects;

    const CityCitizen* citizen(uint64_t character) const
    {
        auto found = citizens.find(character);
        return found == citizens.end() ? nullptr : &found->second;
    }
    // "The Mayor is automatically a member of the militia"
    bool isMilitia(uint64_t character) const
    {
        const CityCitizen* one = citizen(character);
        return character && (character == mayor || (one && one->militia));
    }
    bool isBanned(uint64_t character) const { return banned.count(character) != 0; }
    bool hasRights(uint64_t character, int64_t now) const
    {
        auto found = rights.find(character);
        return found != rights.end() && found->second > now;
    }
};

typedef std::map<uint32_t, City> Cities;

struct CityRank
{
    int citizens = 0;
    int radius = 0;
    int upkeep = 0;
};

struct CityPlanet
{
    int most = 0;           // cities
    int mostRank3 = 0;      // of these, at rank 3 or above
    int mostRank4 = 0;
};

struct CitySpecialization
{
    std::string name;       // of the client's text and of the ability, without "city_spec_"
    int         upkeep = 0;
    int         order = 0;
    std::string master;     // the other ones whose bonuses it has, separated by ' '
};

// what can only be placed in a city
struct CityStructureKind
{
    uint32_t    type = 0;
    std::string kind;       // cityhall, bank, garage, ..., small_garden
    bool        civic = false;
    int         rank = 1;
    uint32_t    mod = 0;    // skillmods.skillmod_id
    std::string refusal;    // the client's text (player_structure) for who hasn't learned it
    int         upkeep = 0; // a week
    bool        single = false;
    std::string file, text; // its name
};

struct CityThing
{
    uint32_t    id = 0;
    CityThingKind   kind = CityThing_Terminal;
    std::string text;       // the client's, of string/en/city/city.stf; a decoration's own otherwise
    std::string ability;    // what the mayor has to have learned, besides the command itself
    uint32_t    what = 0;   // terminal_types.id or item_types.id
    std::string model, name, file;  // of a trainer
    uint32_t    conversation = 0;
    int         order = 0;
};

// The rules' numbers: city_settings, city_ranks, city_planets, city_specializations, city_structure_kinds, city_things.
struct CityBook
{
    std::map<std::string, int64_t>              settings;
    std::map<int, CityRank>                     ranks;
    std::map<uint32_t, CityPlanet>              planets;
    std::map<std::string, CitySpecialization>   specializations;
    std::map<uint32_t, CityStructureKind>       structures;
    std::map<uint32_t, CityThing>               things;

    bool isLoaded() const { return !settings.empty() && ranks.size() == kCityRanks; }

    int64_t setting(const std::string& name, int64_t otherwise) const
    {
        auto found = settings.find(name);
        return found == settings.end() ? otherwise : found->second;
    }
    const CityRank& rank(int number) const
    {
        static const CityRank none;
        auto found = ranks.find(std::min(std::max(number, 1), kCityRanks));
        return found == ranks.end() ? none : found->second;
    }
    const CityStructureKind* structure(uint32_t type) const
    {
        auto found = structures.find(type);
        return found == structures.end() ? nullptr : &found->second;
    }
    const CityThing* thing(uint32_t id) const
    {
        auto found = things.find(id);
        return found == things.end() ? nullptr : &found->second;
    }
};

const int64_t kCityHour = 3600;
const int64_t kCityDay = 24 * kCityHour;

// lengths of time, in seconds; all of them settings, so that a test needn't wait for weeks
inline int64_t CityUpdateTime(const CityBook& book)     { return std::max<int64_t>(book.setting("update_seconds", 7 * kCityDay), 60); }
inline int64_t CityElectionTime(const CityBook& book)   { return std::max<int64_t>(book.setting("election_seconds", 21 * kCityDay), 60); }
inline int64_t CityBallotTime(const CityBook& book)     { return std::max<int64_t>(book.setting("election_register_seconds", 14 * kCityDay), 30); }

//----------------------------------------------------------------------------------------------------------------------
// Where

inline float CityDistance(float x, float z, float otherX, float otherZ)
{
    return std::hypot(x - otherX, z - otherZ);
}

inline float CityRadius(const City& city, const CityBook& book)
{
    return static_cast<float>(book.rank(city.rank).radius);
}

inline bool IsInCity(const City& city, const CityBook& book, uint32_t planet, float x, float z)
{
    return city.planet == planet && CityDistance(x, z, city.x, city.z) <= CityRadius(city, book);
}

// the city a place lies in, or NULL; they never overlap
inline const City* CityAt(const Cities& cities, const CityBook& book, uint32_t planet, float x, float z)
{
    for (const auto& one : cities)
    {
        if (IsInCity(one.second, book, planet, x, z))
        {
            return &one.second;
        }
    }
    return nullptr;
}

// "Structures must fit within the municipal radius however and may not cross this" (swganh wiki): the corners of a structure that is so long and wide,
// turned by quarters.
inline bool FitsIntoCity(const City& city, const CityBook& book, float x, float z, float alongX, float alongZ, int quarters)
{
    if (quarters & 1)
    {
        std::swap(alongX, alongZ);
    }
    for (int corner = 0; corner < 4; ++corner)
    {
        const float cornerX = x + (corner & 1 ? 0.5f : -0.5f) * alongX;
        const float cornerZ = z + (corner & 2 ? 0.5f : -0.5f) * alongZ;
        if (CityDistance(cornerX, cornerZ, city.x, city.z) > CityRadius(city, book))
        {
            return false;
        }
    }
    return true;
}

//----------------------------------------------------------------------------------------------------------------------
// Names

const size_t kLongestCityName = 40;     // reconstructed: no source tells; tickets, mails and the planet map have to hold it

// "Your city must be uniquely named for this planet." Nor called as one of the planet's towns: the travel terminals tell places apart by their names.
// The client's text for what is wrong with it (player_structure), or empty. taken: in lower case.
inline std::string CityNameFault(const std::string& name, const std::set<std::string>& words, const std::set<std::string>& taken)
{
    // '_' stands for a space in what the client sends for a ticket, and '|' separates
    if (name.find_first_of("_|/=^~*[]{}()<>") != std::string::npos)
    {
        return "not_valid_name";
    }
    const std::string fault = GuildTextFault(name, 2, kLongestCityName, words, std::set<std::string>());
    if (!fault.empty())
    {
        return fault == "not_allowed" ? "obscene" : "not_valid_name";
    }
    return taken.count(GuildLowered(name)) ? "cityname_not_unique" : "";
}

//----------------------------------------------------------------------------------------------------------------------
// Ranks

// The rank after the weekly check: one up or down at a time; below the least number of citizens it falls to the first at once.
// more: how many other cities of the planet are at rank 3 or above, and at 4 or above. capped: it would have risen, but the planet has enough of them.
struct CityRanking
{
    int     rank = 1;
    bool    capped = false;
    bool    invalid = false;
};

inline CityRanking NextCityRank(const CityBook& book, int rank, int citizens, uint32_t planet, int others3, int others4)
{
    CityRanking next;
    next.rank = rank;
    if (citizens < book.rank(1).citizens)
    {
        next.rank = 1;
        next.invalid = true;
        return next;
    }
    if (rank < kCityRanks && citizens >= book.rank(rank + 1).citizens)
    {
        auto limits = book.planets.find(planet);
        const int wanted = rank + 1;
        const bool full = limits != book.planets.end()
            && ((wanted == 3 && others3 >= limits->second.mostRank3) || (wanted == 4 && others4 >= limits->second.mostRank4));
        next.capped = full;
        next.rank = full ? rank : wanted;
    }
    else if (rank > 1 && citizens < book.rank(rank).citizens)
    {
        next.rank = rank - 1;
    }
    return next;
}

// "There is a civic structure cap of 1+(6*city rank)" (publish 5)
inline int MostCivicStructures(const CityBook& book, int rank)
{
    return 1 + static_cast<int>(book.setting("civic_per_rank", 6)) * rank;
}

inline int MostCityThings(const CityBook& book, CityThingKind kind, int rank)
{
    return rank * static_cast<int>(kind == CityThing_Decoration ? book.setting("decorations_per_rank", 10)
        : kind == CityThing_Trainer ? book.setting("trainers_per_rank", 3) : book.setting("terminals_per_rank", 5));
}

inline int CountCityThings(const City& city, const CityBook& book, CityThingKind kind)
{
    int count = 0;
    for (const auto& one : city.objects)
    {
        const CityThing* thing = book.thing(one.second.thing);
        count += thing && thing->kind == kind ? 1 : 0;
    }
    return count;
}

// what the city itself owns, the hall too
inline int CountCivicStructures(const City& city)
{
    return static_cast<int>(city.structures.size());
}

//----------------------------------------------------------------------------------------------------------------------
// Upkeep

struct CityUpkeep
{
    int64_t hall = 0;           // by rank
    int64_t specialization = 0;
    int64_t registration = 0;
    int64_t penalty = 0;        // for structures over the cap
    int     over = 0;
    int64_t structures = 0;
    int64_t decorations = 0;
    int64_t others = 0;         // terminals and trainers

    // what is taken for the hall
    int64_t first() const { return hall + specialization + registration + penalty; }
    int64_t all() const { return first() + structures + decorations + others; }
};

inline CityUpkeep UpkeepOf(const City& city, const CityBook& book)
{
    CityUpkeep upkeep;
    upkeep.hall = book.rank(city.rank).upkeep;
    auto special = book.specializations.find(city.specialization);
    upkeep.specialization = special == book.specializations.end() ? 0 : special->second.upkeep;
    upkeep.registration = city.registered ? book.setting("registration_upkeep", 5000) : 0;
    upkeep.over = std::max(CountCivicStructures(city) - MostCivicStructures(book, city.rank), 0);
    upkeep.penalty = upkeep.over * book.setting("civic_penalty", 75000);
    for (const auto& one : city.structures)
    {
        const CityStructureKind* kind = book.structure(one.second.type);
        upkeep.structures += kind && one.first != city.hall ? kind->upkeep : 0;
    }
    const int64_t each = book.setting("thing_upkeep", 1500);
    upkeep.decorations = each * CountCityThings(city, book, CityThing_Decoration);
    upkeep.others = each * (CountCityThings(city, book, CityThing_Terminal) + CountCityThings(city, book, CityThing_Trainer));
    return upkeep;
}

// "A city should take four weeks to decay if no maintenance is paid": a quarter of the condition; when a part could be paid, the rest's share of it
// (swganh wiki, General Structure Mechanics: 10,000 of 30,000 credits leave a loss of 167 of 250).
inline uint32_t CityDecay(int64_t upkeep, int64_t paid, uint32_t condition, int64_t weeks)
{
    if (upkeep <= 0 || paid >= upkeep)
    {
        return 0;
    }
    const double most = static_cast<double>(condition) / static_cast<double>(std::max<int64_t>(weeks, 1));
    return static_cast<uint32_t>(std::ceil(most * static_cast<double>(upkeep - std::max<int64_t>(paid, 0)) / static_cast<double>(upkeep) - 1e-9));
}

//----------------------------------------------------------------------------------------------------------------------
// Taxes

struct CityTaxKind
{
    const char* name;       // of string/en/city/city.stf: set_tax_t_<name>, set_tax_d_<name>
    int         least;
    int         most;       // the client's texts; the settings tax_most_<name> can have it otherwise
};

inline const std::vector<CityTaxKind>& CityTaxKinds()
{
    static const std::vector<CityTaxKind> kinds = {{"income", 0, 2000}, {"property", 0, 50}, {"sales", 0, 20}, {"travel", 0, 500}, {"garage", 0, 30}};
    return kinds;
}

inline int CityTax(const City& city, const std::string& name)
{
    return name == "income" ? city.incomeTax : name == "property" ? city.propertyTax : name == "sales" ? city.salesTax : name == "travel" ? city.travelFee
        : name == "garage" ? city.garageFee : 0;
}

inline bool IsCityTax(const CityBook& book, const std::string& name, int64_t value)
{
    for (const CityTaxKind& kind : CityTaxKinds())
    {
        if (name == kind.name)
        {
            return value >= kind.least && value <= book.setting("tax_most_" + name, kind.most);
        }
    }
    return false;
}

// a share of a price, in whole credits; never less than one if there is any
inline int64_t CityShare(int64_t price, int percent)
{
    return price <= 0 || percent <= 0 ? 0 : std::max<int64_t>(price * percent / 100, 1);
}

//----------------------------------------------------------------------------------------------------------------------
// Specializations

inline bool HasCitySpecialization(const City* city, const CityBook& book, const std::string& name)
{
    if (!city || city->specialization.empty())
    {
        return false;
    }
    if (city->specialization == name)
    {
        return true;
    }
    auto own = book.specializations.find(city->specialization);
    return own != book.specializations.end() && (" " + own->second.master + " ").find(" " + name + " ") != std::string::npos;
}

//----------------------------------------------------------------------------------------------------------------------
// Elections

inline bool IsCityBallotOpen(const City& city, const CityBook& book, int64_t now)
{
    return now < city.electionStart + CityBallotTime(book) && now < city.electionEnd;
}

inline std::map<uint64_t, int> CityVotes(const City& city)
{
    std::map<uint64_t, int> votes;
    for (const auto& one : city.citizens)
    {
        if (one.second.candidate)
        {
            votes[one.first];
        }
    }
    for (const auto& one : city.citizens)
    {
        auto candidate = votes.find(one.second.vote);
        if (candidate != votes.end())
        {
            ++candidate->second;
        }
    }
    return votes;
}

// "The citizen with the most votes wins the election." The mayor stays if nobody has more than he, or if nobody has a vote; among others with the same
// number the one who has been a citizen longest wins (reconstructed). 0: no mayor and nobody with a vote. fit: who can't be mayor (any more) is left out.
template <typename Fit>
inline uint64_t CityElectionWinner(const City& city, Fit fit)
{
    const std::map<uint64_t, int> votes = CityVotes(city);
    auto his = votes.find(city.mayor);
    uint64_t best = city.mayor;
    int most = his == votes.end() ? 0 : his->second;
    for (const auto& one : votes)
    {
        if (one.second < 1 || one.first == city.mayor || !fit(one.first))
        {
            continue;
        }
        const bool longer = best && best != city.mayor && one.second == most && city.citizen(one.first)->joined < city.citizen(best)->joined;
        if (one.second > most || longer)
        {
            best = one.first;
            most = one.second;
        }
    }
    return best;
}

// "1 day, 3 hours, 20 minutes"
inline std::string CityTimeLeft(int64_t seconds)
{
    seconds = std::max<int64_t>(seconds, 0);
    const int64_t parts[] = {seconds / kCityDay, seconds % kCityDay / kCityHour, seconds % kCityHour / 60};
    const char* const names[] = {"day", "hour", "minute"};
    std::string text;
    for (int i = 0; i < 3; ++i)
    {
        if (parts[i] || (i == 2 && text.empty()))
        {
            text += (text.empty() ? "" : ", ") + std::to_string(parts[i]) + " " + names[i] + (parts[i] == 1 ? "" : "s");
        }
    }
    return text;
}

}  // namespace common

#endif  // SRC_COMMON_CITY_RULES_H_
