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

#ifndef ANH_ZONESERVER_PETDATA_H
#define ANH_ZONESERVER_PETDATA_H

#include "Common/PetRules.h"
#include "Utils/typedefs.h"

#include <map>
#include <string>
#include <vector>

typedef std::map<std::string, std::string>	PetLines;

// What can be tamed (pet_kinds), and what is known of the creature itself (non_persistent_npcs).
struct PetKind
{
    uint64			id = 0;
    std::string		name;			// as the client has it: "a hermit spider"
    std::string		device;			// the client's templates, also that of the body with a saddle
    double			babies = 0;		// percent
    float			speed = 0;		// metres a second
    float			size = 1;
    std::string		model;
    std::string		species;		// mob/creature_names
    int				level = 1;
    bool			machine = false;
    float			bodyRadius = 0.5f;
    float			bodyLength = 1.5f;
    PetLines		lines;			// its attributes
};

// A kind that can carry somebody (pet_mounts), by the body.
struct PetMount
{
    float	leastSize;
    float	mostSize;
    float	run;			// metres a second
    float	gallop;
};

const uint32 kPetNamePaid = 0x80000000u;

// One pet: its line in the table pets. `nr` is never 0.
struct PetData
{
    uint64				nr = 0;
    uint64				parent = 0;
    uint64				kind = 0;
    std::string			name;
    PetLines			own;			// what differs from its kind
    common::DroidWords	words;
    std::vector<std::string>	taught;
    uint32				paid = 0;		// commands that have brought experience, a bit each; kPetNamePaid
    int					pools[3] = {-1, -1, -1};		// health, action, mind; -1: all of it
    int					wounds[3] = {0, 0, 0};
    int					vitality = 100;
    int					mostVitality = 100;
    int64				vitalityAt = 0;
    int64				tamedAt = 0;
    common::PetCycles	cycles;
    int					sizeSteps = -1;	// its size has stopped there; -1: hasn't
    bool				mount = false;
    bool				asked = false;	// whether it should stop growing
    bool				ranged = false;
};

// Its numbers in the world: the device's, what is called has the next one. No other ids are there.
const uint64 kFirstPetDevice = 6597069766656ULL;
inline uint64 petDeviceId(uint64 nr) { return kFirstPetDevice + 8 * nr; }

#endif
