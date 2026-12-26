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

#ifndef ANH_ZONESERVER_CAMPREGION_H
#define ANH_ZONESERVER_CAMPREGION_H

#include <map>
#include <set>
#include <string>

#include "RegionObject.h"
#include "Utils/typedefs.h"

namespace common {
class ScoutSettings;
}

class PlayerObject;

//=============================================================================
//
// The ground of a scout's camp (docs/SCOUT.md). While it is his, everybody in it recovers
// faster and slowly loses his wounds, and it gathers experience for him. It is abandoned
// when he is away too long, fights, takes it down or its time is up; he gets the experience,
// and a while later it is gone.

class CampRegion : public RegionObject
{
public:

    // maxExperience: the most it can bring him; rating: how well it heals, 1 as a hospital.
    CampRegion(const common::ScoutSettings& rules, PlayerObject* owner, uint64 campId, uint64 terminalId, double maxExperience, double rating);
    virtual ~CampRegion();

    // Every other second.
    virtual void	update();
    virtual void	onObjectEnter(Object* object);
    virtual void	onObjectLeave(Object* object);

    uint64			getOwner() const { return mOwnerId; }
    uint64			getCamp() const { return mCampId; }
    const std::string&	getOwnerName() const { return mOwnerName; }
    double			getRating() const { return mRating; }
    double			getMaxExperience() const { return mMaxExperience; }

    bool			isAbandoned() const { return mAbandonedAt != 0; }
    // It has been taken away.
    bool			isGone() const { return mGone; }

    uint64			getUpTime() const;		// seconds
    size_t			getVisitors() const { return mVisitors.size(); }
    size_t			getCurrentVisitors() const { return mVisitingPlayers.size(); }

    // Somebody healed damage or wounds of a player who is here.
    void			healed(int32 points);
    // The owner takes it down.
    void			disband();
    // Somebody else takes over an abandoned one.
    void			assume(PlayerObject* player);

private:
    void			_abandon(const char* text);
    void			_remove();
    void			_heal(PlayerObject* visitor);
    void			_setOwner(PlayerObject* player);
    // "Fester-rip's Camp"
    std::wstring	_name() const;

    const common::ScoutSettings&	mRules;
    uint64				mOwnerId;
    std::string			mOwnerName;			// first and last
    std::string			mOwnerFirstName;
    uint64				mCampId;
    uint64				mTerminalId;
    double				mMaxExperience;
    double				mRating;

    uint64				mSetUpAt;
    uint64				mAwaySince = 0;		// the owner; 0: he is here
    uint64				mAbandonedAt = 0;
    bool				mGone = false;
    double				mExperience = 0;
    std::set<uint64>	mVisitors;			// everybody who was here
    std::map<uint64, uint64>	mInsideSince;	// of those here now; again after each healing of wounds
};

#endif
