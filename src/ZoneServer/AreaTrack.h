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

#ifndef ANH_ZONESERVER_AREATRACK_H
#define ANH_ZONESERVER_AREATRACK_H

#include <map>
#include <string>
#include <vector>

#include <glm/glm.hpp>

#include "UICallback.h"

class PlayerObject;

namespace common {
class ScoutSettings;
}

// A ranger's /areatrack (docs/SCOUT.md): a window asks what for, he looks at the ground for a
// few seconds without moving, and a second window lists what is around him.
class AreaTrack : public UICallback
{
public:
    explicit AreaTrack(const common::ScoutSettings& rules) : mRules(rules) {}

    // /areatrack
    void			start(PlayerObject* player);
    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = NULL);
    // Once a second: tells those who have looked long enough.
    void			process();

private:
    enum Kind { Animals, People, Players };
    struct Search
    {
        Kind		kind = Animals;
        glm::vec3	where;
        uint64		ends = 0;
    };

    // What he has learned to track, as the first window lists it.
    static std::vector<Kind>	_kinds(PlayerObject* player);
    void						_tell(PlayerObject* player, Kind kind);

    const common::ScoutSettings&	mRules;
    std::map<uint64, Search>		mSearches;	// by the player's id
};

#endif
