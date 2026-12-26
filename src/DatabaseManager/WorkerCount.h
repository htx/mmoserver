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

#ifndef ANH_DATABASEMANAGER_WORKERCOUNT_H
#define ANH_DATABASEMANAGER_WORKERCOUNT_H

#include <algorithm>
#include <chrono>
#include <cstdint>

/*! \brief How many connections to the database a server keeps open: the least it is
* told to, one more at a time while queries wait for one, and one less at a time when
* nothing has been going on for a while. A galaxy has more than a dozen servers, and
* the database only so many connections for all of them.
*/
class WorkerCount {
public:
    typedef std::chrono::steady_clock::time_point Time;
    enum Step { Step_Stay, Step_Open, Step_Close };

    WorkerCount(uint32_t least, uint32_t most)
        : least_(std::max<uint32_t>(least, 1))
        , most_(std::max(most, least_))
        , count_(least_)
        , waiting_(false)
        , quiet_(false) {}

    uint32_t count() const { return count_; }
    uint32_t least() const { return least_; }

    /*! What to do now, with so many queries waiting and so many connections idle. A
    * connection that is to be opened counts from here on.
    */
    Step next(Time now, size_t waiting, size_t idle) {
        if (waiting > idle) {
            quiet_ = false;
            if (!waiting_) {
                waiting_ = true;
                waiting_since_ = std::max(now, not_before_);
            }
            if (count_ >= most_ || now - waiting_since_ < std::chrono::milliseconds(50)) return Step_Stay;
            waiting_since_ = now;
            ++count_;
            return Step_Open;
        }
        waiting_ = false;
        if (waiting > 0 || idle < count_ || count_ <= least_) {
            quiet_ = false;
            return Step_Stay;
        }
        if (!quiet_) {
            quiet_ = true;
            quiet_since_ = now;
        }
        if (now - quiet_since_ < std::chrono::seconds(10)) return Step_Stay;
        quiet_since_ = now - std::chrono::seconds(9);       // the next one in a second
        --count_;
        return Step_Close;
    }

    /*! One that was to be opened couldn't be: no more for a minute. */
    void failed(Time now) {
        --count_;
        waiting_ = false;
        not_before_ = now + std::chrono::minutes(1);
    }

private:
    uint32_t least_, most_, count_;
    bool waiting_, quiet_;
    Time waiting_since_, quiet_since_, not_before_;
};

#endif // ANH_DATABASEMANAGER_WORKERCOUNT_H
