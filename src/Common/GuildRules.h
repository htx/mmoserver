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

#ifndef SRC_COMMON_GUILD_RULES_H_
#define SRC_COMMON_GUILD_RULES_H_

#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>

// What a guild is and what its members may do (docs/GUILDS.md). The ChatServer decides with these and writes to the database; the zones keep a copy of it
// and use the same rules for what they offer in their windows.

namespace common {

// Bits of guild_members.permissions, in the order of the window. The keys are those of string/en/guild.stf (permission_<key>_yes and _no).
enum GuildPermission : uint32_t {
    GuildPermission_Mail        = 1,
    GuildPermission_Sponsor     = 2,
    GuildPermission_Title       = 4,
    GuildPermission_Accept      = 8,
    GuildPermission_Kick        = 16,
    GuildPermission_War         = 32,
    GuildPermission_NameChange  = 64,
    GuildPermission_Disband     = 128
};
const int kGuildPermissions = 8;
const char* const kGuildPermissionKeys[kGuildPermissions] = {"mail", "sponsor", "title", "accept", "kick", "war", "namechange", "disband"};

// The client's texts: names 1-25, abbreviations 1-5, titles at most 25 characters.
const size_t kLongestGuildName          = 25;
const size_t kLongestGuildAbbreviation  = 5;
const size_t kLongestGuildTitle         = 25;

// "The guild is already full" doesn't say when: reconstructed.
const size_t kMostGuildMembers = 500;

const int64_t kGuildDay = 24 * 3600;
// "Name changes take approximately 7 days to take effect"
const int64_t kGuildNameChangeTime = 7 * kGuildDay;
// "exactly two weeks"
const int64_t kGuildElectionTime = 14 * kGuildDay;
// "has not logged in for 28 days": the hall's owner. The leader's "one month" (update notes of 24 March 2005) is taken as the same.
const int64_t kGuildAbsentTime = 28 * kGuildDay;
// "the regular weekly PA maintenance"
const int64_t kGuildCheckTime = 7 * kGuildDay;

// What a zone asks the ChatServer for (opIsmGuildRequest); the player it comes from is the one who acts.
enum GuildRequest : uint8_t {
    GuildRequest_Create         = 1,    // who: the hall, first and second: name and abbreviation
    GuildRequest_Disband        = 2,
    GuildRequest_Sponsored      = 3,    // he agrees to be sponsored by who
    GuildRequest_Accept         = 4,    // who
    GuildRequest_Decline        = 5,    // who
    GuildRequest_Kick           = 6,    // who
    GuildRequest_Leave          = 7,
    GuildRequest_Title          = 8,    // who, first: the title
    GuildRequest_Permission     = 9,    // who, number: the permission, second: "+" or "-"
    GuildRequest_War            = 10,   // number: the other guild, second: "+" or "-"
    GuildRequest_NameChange     = 11,   // first and second: name and abbreviation
    GuildRequest_NewLeader      = 12,   // who: the member who has agreed to it; the hall has been handed over
    GuildRequest_Elections      = 13,   // number: 0 closes them, 1 opens them, 2 begins them anew
    GuildRequest_Candidate      = 14,   // number: 1 registers, 0 unregisters
    GuildRequest_Vote           = 15,   // who, 0 to abstain
    GuildRequest_Halls          = 16,   // a hall has a new owner
    GuildRequest_WarByName      = 17    // first: name or abbreviation of a guild to declare war on
};

struct GuildMember
{
    uint64_t    id = 0;
    std::string name;
    std::string title;
    uint32_t    permissions = 0;
    bool        candidate = false;
    uint64_t    vote = 0;           // the candidate's id, 0: none
    int64_t     lastSeen = 0;       // seconds since 1970
    int64_t     joined = 0;
};

struct GuildSponsored
{
    uint64_t    id = 0;
    std::string name;
    uint64_t    sponsor = 0;
};

struct Guild
{
    uint32_t    id = 0;
    uint32_t    version = 0;        // counts the changes
    std::string name;
    std::string abbreviation;
    uint64_t    leader = 0;         // 0: he has left, and an election is on
    uint64_t    formerLeader = 0;   // voted out: his hall is the new leader's to take
    int64_t     electionsEnd = 0;   // 0: none
    std::string newName;
    std::string newAbbreviation;
    std::string newNameBy;
    int64_t     newNameAt = 0;      // 0: no change waits
    int64_t     nextCheck = 0;      // the weekly one
    std::map<uint64_t, GuildMember>     members;
    std::map<uint64_t, GuildSponsored>  sponsored;
    std::set<uint32_t>                  enemies;    // it has declared war on
    std::set<uint64_t>                  halls;

    const GuildMember* member(uint64_t character) const
    {
        auto found = members.find(character);
        return found == members.end() ? nullptr : &found->second;
    }

    // the leader may do everything
    bool may(uint64_t character, uint32_t permission) const
    {
        const GuildMember* one = member(character);
        return one && (character == leader || (one->permissions & permission));
    }

    // "Don't allow people to kick the leader out of a guild" (publish 5). Oneself: that is leaving.
    bool mayKick(uint64_t character, uint64_t other) const
    {
        return may(character, GuildPermission_Kick) && member(other) && other != leader && other != character;
    }

    // as the guild object has it for the names over the heads
    std::string tag() const { return std::to_string(id) + ":" + abbreviation; }
};

typedef std::map<uint32_t, Guild> Guilds;

// '=' both have declared war, '>' only this one, '<' only the other, 0 neither
inline char GuildWarSign(const Guild& guild, const Guild& other)
{
    const bool his = guild.enemies.count(other.id) != 0;
    const bool theirs = other.enemies.count(guild.id) != 0;
    return his && theirs ? '=' : his ? '>' : theirs ? '<' : 0;
}

inline bool AreGuildsAtWar(const Guild* guild, const Guild* other)
{
    return guild && other && guild != other && GuildWarSign(*guild, *other) == '=';
}

// For comparing: names and abbreviations that differ only in upper and lower case count as the same.
inline std::string GuildLowered(std::string text)
{
    for (char& letter : text)
    {
        letter = letter >= 'A' && letter <= 'Z' ? static_cast<char>(letter - 'A' + 'a') : letter;
    }
    return text;
}

// Letters, digits, spaces between them and what guilds of the time had in their names. Not ':', which separates id and abbreviation in the guild object, nor
// what the client reads as something else than text ('@', '\\', '%').
inline bool IsGuildLetter(char letter)
{
    return (letter >= 'a' && letter <= 'z') || (letter >= 'A' && letter <= 'Z') || (letter >= '0' && letter <= '9')
        || std::string(" '-.,!?&+*=/()[]{}~^_|").find(letter) != std::string::npos;
}

// Without the spaces around it.
inline std::string GuildText(const std::string& typed)
{
    const size_t first = typed.find_first_not_of(' ');
    return first == std::string::npos ? std::string() : typed.substr(first, typed.find_last_not_of(' ') - first + 1);
}

// What is wrong with a name, an abbreviation or a title: the end of the client's text for it ("bad_length", "not_allowed"), or empty. words: none of these
// may be in it; reserved: it may not be just one of them, without its spaces and signs. Both in lower case.
inline std::string GuildTextFault(const std::string& text, size_t least, size_t longest, const std::set<std::string>& words, const std::set<std::string>& reserved)
{
    if (text.size() < least || text.size() > longest)
    {
        return "bad_length";
    }
    std::string word, whole;
    for (size_t i = 0; i <= text.size(); ++i)
    {
        const char letter = i < text.size() ? GuildLowered(text.substr(i, 1))[0] : ' ';
        if (i < text.size() && !IsGuildLetter(text[i]))
        {
            return "not_allowed";
        }
        if ((letter >= 'a' && letter <= 'z') || (letter >= '0' && letter <= '9'))
        {
            word += letter;
            continue;
        }
        if (!word.empty() && words.count(word))
        {
            return "not_allowed";
        }
        whole += word;
        word.clear();
    }
    return (whole.empty() && least > 0) || words.count(whole) || reserved.count(whole) ? "not_allowed" : "";
}

// Who has the most votes; the leader stays if nobody has more than he, and the one who has been a member longest wins among others (reconstructed). 0: nobody
// runs and there is no leader. Votes for somebody who doesn't run any more don't count.
inline std::map<uint64_t, int> GuildVotes(const Guild& guild)
{
    std::map<uint64_t, int> votes;
    for (const auto& one : guild.members)
    {
        if (one.second.candidate)
        {
            votes[one.first];
        }
    }
    for (const auto& one : guild.members)
    {
        auto candidate = votes.find(one.second.vote);
        if (candidate != votes.end())
        {
            ++candidate->second;
        }
    }
    return votes;
}

inline uint64_t GuildElectionWinner(const Guild& guild)
{
    const std::map<uint64_t, int> votes = GuildVotes(guild);
    uint64_t best = guild.member(guild.leader) ? guild.leader : 0;
    auto his = votes.find(best);
    int most = his == votes.end() ? 0 : his->second;
    for (const auto& one : votes)
    {
        const bool longer = best && best != guild.leader && one.second == most && guild.member(one.first)->joined < guild.member(best)->joined;
        if (!best || one.second > most || longer)
        {
            best = one.first;
            most = one.second;
        }
    }
    return best;
}

}  // namespace common

#endif  // SRC_COMMON_GUILD_RULES_H_
