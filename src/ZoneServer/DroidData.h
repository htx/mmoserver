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

#ifndef ANH_ZONESERVER_DROIDDATA_H
#define ANH_ZONESERVER_DROIDDATA_H

#include "Common/DroidRules.h"
#include "Utils/typedefs.h"

#include <glm/glm.hpp>

#include <string>
#include <utility>
#include <vector>

// A model (droid_types).
struct DroidType
{
    uint32				deed;
    std::string			device;		// the client's templates
    std::string			body;
    std::string			name;		// droid_name.stf
    common::DroidCombat	combat;
    int					leastPool;
    int					mostPool;
    bool				advanced;
    bool				talks;
    bool				ranged;
    bool				recharges;
    int					bombBonus;
    int					frame;		// its own colours, -1: none
    int					trim;
};

// What is on, or has been done (droids.switches).
enum DroidSwitch
{
    DroidSwitch_AutoRepair	= 1,
    DroidSwitch_Bark		= 2,
    DroidSwitch_AutoHarvest	= 4,
    DroidSwitch_BombReady	= 8,
    DroidSwitch_Ranged		= 16
};

enum DroidHarvestKind
{
    DroidHarvest_Any	= 0,
    DroidHarvest_Meat	= 1,
    DroidHarvest_Hide	= 2,
    DroidHarvest_Bone	= 3
};

struct DroidWaypoint
{
    int			planet = -1;	// -1: none
    float		x = 0, y = 0, z = 0;
    std::string	name;
};

const size_t kDroidEffectSlots = 10;

// One droid: its line in the table droids. `nr` is never 0.
struct DroidData
{
    uint64				nr = 0;
    uint64				parent = 0;
    uint32				type = 0;
    common::DroidParts	parts;
    std::string			name;
    common::DroidWords	words;
    std::vector<std::string>	taught;
    int					pools[3] = {-1, -1, -1};		// health, action, mind; -1: all of it
    int					wounds[3] = {0, 0, 0};
    int					vitality = 100;
    int					mostVitality = 100;
    double				power = 100.0;
    int					frame = -1, trim = -1;			// -1: the model's own
    int					colorCalls = 0;
    uint32				switches = 0;
    int					harvest = DroidHarvest_Any;
    std::vector<std::pair<int, int> >	stimpacks;		// power, uses; the strongest first
    uint32				trapType = 0;
    int					traps = 0;
    std::string			barks;
    DroidWaypoint		waypoint;
    std::vector<std::pair<int, int> >	effects;		// of each slot: number (0: empty), seconds
    std::vector<std::pair<uint32, uint32> >	tracks;		// performance, instrument; 0: empty
    std::vector<uint64>	structures;
    uint64				awayUntil = 0;

    int		part(const char* name) const { return common::DroidPart(parts, name); }
    double	rating(const char* name) const { const auto found = parts.find(name); return found != parts.end() ? found->second : 0.0; }
    bool	has(DroidSwitch what) const { return (switches & what) != 0; }
    void	set(DroidSwitch what, bool on) { switches = on ? switches | what : switches & ~static_cast<uint32>(what); }
    int		stimpackUses() const { int uses = 0; for (const auto& pack : stimpacks) uses += pack.second; return uses; }
};

// Its numbers in the world: the device's, what is called has the next one. No other ids are there.
const uint64 kFirstDroidDevice = 4398046511104ULL;
inline uint64 droidDeviceId(uint64 nr) { return kFirstDroidDevice + 8 * nr; }

#endif
