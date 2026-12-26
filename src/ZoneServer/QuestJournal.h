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

#ifndef ANH_ZONESERVER_QUEST_JOURNAL_H
#define ANH_ZONESERVER_QUEST_JOURNAL_H

#include "Utils/typedefs.h"

#include <vector>

// What the client's quest journal shows (player object, package 8). The scripts
// tell it (Quests.cs); docs/QUESTS.md has the format.
struct QuestJournal
{
    // One of the client's quest lists (datatables/questlist), by the crc of its name.
    struct Quest
    {
        uint32	crc;
        uint16	active;			// a bit for each of its tasks
        uint16	completed;
        bool	done;
        uint32	number;			// a player's first quest, second...

        bool operator==(const Quest& other) const
        {
            return crc == other.crc && active == other.active && completed == other.completed && done == other.done && number == other.number;
        }
    };

    // A bit for each row of the client's datatables/player/quests, the lowest of a byte first.
    std::vector<uint8>	active;
    std::vector<uint8>	completed;
    std::vector<Quest>	quests;
    uint32				updates = 0;

    static void setRow(std::vector<uint8>& bits, uint32 row)
    {
        if(bits.size() <= row / 8)
        {
            bits.resize(row / 8 + 1);
        }
        bits[row / 8] |= 1 << (row % 8);
    }
};

#endif
