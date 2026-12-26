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

#ifndef SRC_COMMON_FOLLOW_TRAIL_H_
#define SRC_COMMON_FOLLOW_TRAIL_H_

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <deque>

namespace common {

// Where somebody was: a place in the world, and the room it is in (0: outdoors).
struct TrailPoint
{
    float x, y, z;
    uint64_t room;
    // He didn't walk here from the point before: an elevator, a shuttle.
    bool jump;

    float to(const TrailPoint& other) const
    {
        const float dx = other.x - x, dy = other.y - y, dz = other.z - z;
        return std::sqrt(dx * dx + dy * dy + dz * dz);
    }
};

// The way somebody has walked, for who follows him: the points still ahead of the
// follower, up to where the leader is now, and the last ones behind him. What
// the leader got through, over or round, the follower gets as well.
class FollowTrail
{
public:
    // A point at every door and every bend, and at least every so many metres.
    static constexpr float kApart = 3.0f;
    static constexpr float kBend = 0.15f;
    // What a jump counts for in the length: enough to go up to it.
    static constexpr float kJump = 5.0f;
    static constexpr size_t kBehind = 20;

    bool empty() const { return !mKnown; }
    void clear()
    {
        mAhead.clear();
        mBehind.clear();
        mKnown = false;
    }

    // Where the leader is now.
    const TrailPoint& leader() const { return mLeader; }

    // The leader is there now.
    void add(const TrailPoint& point)
    {
        if (!mKnown || point.jump || point.room != mLeader.room)
        {
            // Both sides of a door.
            if (mKnown && !same(mLeader, mAhead.empty() ? point : mAhead.back()))
            {
                mAhead.push_back(mLeader);
            }
            mAhead.push_back(point);
        }
        else if (mAhead.empty() || mAhead.back().to(point) >= kApart || isBend(mAhead.back(), mLeader, point))
        {
            mAhead.push_back(mLeader);
        }
        mLeader = point;
        mLeader.jump = false;
        mKnown = true;
    }

    // How far it is from `from` to the leader this way.
    float length(const TrailPoint& from) const
    {
        float metres = 0.0f;
        TrailPoint at = from;
        for (const TrailPoint& point : mAhead)
        {
            metres += point.jump ? kJump : at.to(point);
            at = point;
        }
        return mKnown ? metres + at.to(mLeader) : 0.0f;
    }

    // The next points, 0 first, and the leader's own last.
    size_t points() const { return mKnown ? mAhead.size() + 1 : 0; }
    const TrailPoint& at(size_t i) const { return i < mAhead.size() ? mAhead[i] : mLeader; }

    // Straight on to that point, without those before it.
    void skipTo(size_t i)
    {
        mAhead.erase(mAhead.begin(), mAhead.begin() + static_cast<std::ptrdiff_t>(std::min(i, mAhead.size())));
    }

    // Takes `at` so many metres along; false before a jump, which nobody can walk.
    bool walk(TrailPoint* at, float metres)
    {
        while (mKnown && metres > 0.0f)
        {
            const TrailPoint next = mAhead.empty() ? mLeader : mAhead.front();
            if (next.jump)
            {
                return false;
            }
            const float distance = at->to(next);
            if (distance > metres)
            {
                step(at, next, metres / distance);
                return true;
            }
            passed(*at);
            *at = next;
            metres -= distance;
            if (mAhead.empty())
            {
                return true;
            }
            mAhead.pop_front();
        }
        return true;
    }

    // Back along the way it came; false when nothing is left of it.
    bool back(TrailPoint* at, float metres)
    {
        while (metres > 0.0f)
        {
            if (mBehind.empty())
            {
                return false;
            }
            const TrailPoint last = mBehind.back();
            const float distance = at->to(last);
            if (mAhead.empty() || !same(mAhead.front(), *at))
            {
                mAhead.push_front(*at);
            }
            if (distance > metres)
            {
                step(at, last, metres / distance);
                return true;
            }
            *at = last;
            mBehind.pop_back();
            metres -= distance;
        }
        return true;
    }

    // The point at least so many metres before the leader; points() if there is none.
    size_t before(float metres) const
    {
        float walked = 0.0f;
        TrailPoint after = mLeader;
        for (size_t i = mAhead.size(); i > 0; --i)
        {
            const TrailPoint& point = mAhead[i - 1];
            walked += point.to(after);
            if (walked >= metres)
            {
                return i - 1;
            }
            if (point.jump)
            {
                break;
            }
            after = point;
        }
        return points();
    }

    // Put there: what is behind it is another way now.
    void put(TrailPoint* at, size_t i)
    {
        *at = this->at(i);
        at->jump = false;
        skipTo(i + 1);
        mBehind.clear();
    }

private:
    // Whether going from a to c past b is more than going straight.
    static bool isBend(const TrailPoint& a, const TrailPoint& b, const TrailPoint& c)
    {
        const float x = c.x - a.x, y = c.y - a.y, z = c.z - a.z;
        const float length = x * x + y * y + z * z;
        const float part = length > 0.0001f ? std::min(1.0f, std::max(0.0f, ((b.x - a.x) * x + (b.y - a.y) * y + (b.z - a.z) * z) / length)) : 0.0f;
        return b.to(TrailPoint{a.x + x * part, a.y + y * part, a.z + z * part, a.room, false}) > kBend;
    }

    static bool same(const TrailPoint& a, const TrailPoint& b) { return a.room == b.room && a.to(b) < 0.01f; }

    static void step(TrailPoint* at, const TrailPoint& to, float part)
    {
        at->x += (to.x - at->x) * part;
        at->y += (to.y - at->y) * part;
        at->z += (to.z - at->z) * part;
    }

    void passed(const TrailPoint& point)
    {
        if (mBehind.empty() || mBehind.back().to(point) >= 0.5f || mBehind.back().room != point.room)
        {
            mBehind.push_back(point);
        }
        while (mBehind.size() > kBehind)
        {
            mBehind.pop_front();
        }
    }

    std::deque<TrailPoint> mAhead;
    std::deque<TrailPoint> mBehind;
    TrailPoint mLeader = {0, 0, 0, 0, false};
    bool mKnown = false;
};

}  // namespace common

#endif  // SRC_COMMON_FOLLOW_TRAIL_H_
