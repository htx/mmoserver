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

#ifndef SRC_COMMON_SCHEMATIC_RULES_H_
#define SRC_COMMON_SCHEMATIC_RULES_H_

#include <cstdint>
#include <map>
#include <vector>

// Draft schematics that are no skill's but learned from things (docs/SCHEMATICS.md), by their numbers in schem_crc. Knows no server.

namespace common {

// What a character has learned.
class SchematicBook
{
public:
    static constexpr int32_t kNoLimit = -1;

    // uses: how many are left, or kNoLimit
    void learn(uint32_t schematic, int32_t uses)
    {
        if (uses)
        {
            learned_[schematic] = uses;
        }
    }
    bool knows(uint32_t schematic) const { return learned_.count(schematic) != 0; }
    // 0 if he hasn't got it
    int32_t usesOf(uint32_t schematic) const
    {
        const auto found = learned_.find(schematic);
        return found != learned_.end() ? found->second : 0;
    }
    // After a use: with the last one it is gone.
    void used(uint32_t schematic, int32_t left)
    {
        const auto found = learned_.find(schematic);
        if (found == learned_.end() || found->second == kNoLimit)
        {
            return;
        }
        if (left > 0)
        {
            found->second = left;
        }
        else
        {
            learned_.erase(found);
        }
    }
    // Those he can make something with now: learned ones stay when he gives up the skill, and wait for it.
    template<typename HasSkillFor>
    std::vector<uint32_t> usable(HasSkillFor hasSkillFor) const
    {
        std::vector<uint32_t> all;
        for (const auto& each : learned_)
        {
            if (hasSkillFor(each.first))
            {
                all.push_back(each.first);
            }
        }
        return all;
    }

private:
    std::map<uint32_t, int32_t> learned_;
};

// A thing that teaches one of several: chance picks among those he hasn't got. 0 if he has them all.
template<typename Knows, typename Dice>
uint32_t PickSchematic(const std::vector<uint32_t>& taught, Knows knows, Dice& dice)
{
    std::vector<uint32_t> fresh;
    for (uint32_t schematic : taught)
    {
        if (!knows(schematic))
        {
            fresh.push_back(schematic);
        }
    }
    return fresh.empty() ? 0 : fresh[dice.below(static_cast<uint32_t>(fresh.size()))];
}

}  // namespace common

#endif  // SRC_COMMON_SCHEMATIC_RULES_H_
