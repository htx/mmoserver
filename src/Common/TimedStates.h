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

#ifndef SRC_COMMON_TIMED_STATES_H_
#define SRC_COMMON_TIMED_STATES_H_

#include <algorithm>
#include <cstdint>
#include <vector>

namespace common {

// The states creatures are in for a time (stunned, blinded, at peace...) and
// when each ends. By id, as a creature can be gone before its states end.
class TimedStates
{
public:
    struct Entry
    {
        uint64_t creatureId;
        uint64_t state;
        uint64_t expires;	// ms, the caller's clock
    };

    // A state given again while it runs lasts until the later of the two
    // ends: a short one doesn't cut a long one short. Reconstructed.
    void Set(uint64_t creatureId, uint64_t state, uint64_t expires)
    {
        for (Entry& entry : mEntries)
        {
            if (entry.creatureId == creatureId && entry.state == state)
            {
                entry.expires = std::max(entry.expires, expires);
                return;
            }
        }
        mEntries.push_back(Entry{creatureId, state, expires});
    }

    // When the state ends; 0 if the creature isn't in it.
    uint64_t Ends(uint64_t creatureId, uint64_t state) const
    {
        for (const Entry& entry : mEntries)
        {
            if (entry.creatureId == creatureId && entry.state == state)
            {
                return entry.expires;
            }
        }
        return 0;
    }

    // Ends one state before its time.
    void End(uint64_t creatureId, uint64_t state)
    {
        mEntries.erase(std::remove_if(mEntries.begin(), mEntries.end(),
            [creatureId, state] (const Entry& entry) { return entry.creatureId == creatureId && entry.state == state; }), mEntries.end());
    }

    // Forgets a creature's states: they ended before their time.
    void Drop(uint64_t creatureId)
    {
        mEntries.erase(std::remove_if(mEntries.begin(), mEntries.end(),
            [creatureId] (const Entry& entry) { return entry.creatureId == creatureId; }), mEntries.end());
    }

    // Those whose time is up, no longer kept here.
    std::vector<Entry> TakeExpired(uint64_t now)
    {
        std::vector<Entry>::iterator over = std::stable_partition(mEntries.begin(), mEntries.end(),
            [now] (const Entry& entry) { return entry.expires > now; });
        std::vector<Entry> expired(over, mEntries.end());
        mEntries.erase(over, mEntries.end());
        return expired;
    }

private:
    std::vector<Entry> mEntries;
};

}  // namespace common

#endif  // SRC_COMMON_TIMED_STATES_H_
