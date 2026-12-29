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

#ifndef ANH_ZONESERVER_PILOT_DROIDS_H
#define ANH_ZONESERVER_PILOT_DROIDS_H

#include <map>
#include <string>
#include <vector>

#include "Common/DroidPrograms.h"

#include "IntangibleObject.h"
#include "Item.h"
#include "UICallback.h"

class Database;
class DatabaseResult;
class Message;

#define gPilotDroids PilotDroids::Instance()

//=============================================================================
//
// A thing that becomes a flight computer in the datapad (docs/SPACE_DROIDS.md).
//
class FlightComputerCore : public Item
{
public:
    static const uint32	kFirstType = 1747;	// item_types.id, of level 1 to 6
    static bool		is(uint32 type) { return type >= kFirstType && type < kFirstType + 6; }
    int				level() const { return static_cast<int>(mItemType - kFirstType) + 1; }

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);
};

// A memory chip: empty, or with one program.
class CommandChip : public Item
{
public:
    static const uint32	kType = 1746;

    const ::common::DroidProgram*	program();
    // Its name goes by what is in it.
    void			nameIt();

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);
};

// A flight computer in the datapad.
class FlightComputer : public IntangibleObject
{
public:
    FlightComputer(uint64 nr, int level, uint64 datapad);

    int				level() const { return mLevel; }

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	sendAttributes(PlayerObject* player);

private:
    int				mLevel;
};

//=============================================================================
//
// What flight computers and astromechs have in their memory. The client has an object for each program; here it is a line.
//
class PilotDroids : public UICallback
{
public:
    static PilotDroids*	Instance();
    void			setDatabase(Database* database) { mDatabase = database; }

    struct Memory
    {
        int			level = 0;
        bool		astromech = false;
        std::map<uint64, const ::common::DroidProgram*>	programs;	// by the number of the object
        int			used() const;
        bool		has(const std::string& program) const;
    };

    // After his droids: his flight computer, and the programs of all of them.
    void			load(PlayerObject* player);
    // His client has the device: its memory and what is in it.
    void			show(PlayerObject* player, uint64 device);
    // The device is gone, or somebody else's; 'forGood': its programs, too.
    void			forget(PlayerObject* player, uint64 device, bool forGood);
    void			leave(uint64 player) { mMemories.erase(player); mBurning.erase(player); }
    // Null: that is none of his that can hold programs.
    const Memory*	memoryOf(const PlayerObject* player, uint64 device) const;

    void			initialize(PlayerObject* player, FlightComputerCore* core);
    void			destroy(PlayerObject* player, FlightComputer* computer);
    // The client's window for it.
    void			handleProgramming(PlayerObject* player, Message* message);
    void			burn(PlayerObject* player, CommandChip* chip);
    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

    // Of one of the programs in a memory. False: that is none of his.
    bool			sendProgramAttributes(PlayerObject* player, uint64 id) const;
    // What a device's attributes have besides.
    void			addAttributes(PlayerObject* player, uint64 device, std::vector<std::pair<std::string, std::string>>* rows) const;

    // The programs that he knows by his skills.
    static std::vector<const ::common::DroidProgram*>	known(PlayerObject* player);

private:
    void			_showProgram(PlayerObject* player, uint64 device, uint64 id, const ::common::DroidProgram& program);
    uint64			_ask(const std::string& call) const;
    CommandChip*	_chip(PlayerObject* player, uint64 id) const;

    Database*		mDatabase = nullptr;
    std::map<uint64, std::map<uint64, Memory>>	mMemories;	// by player and device
    std::map<uint64, uint64>	mBurning;					// player, chip: he is asked for a program
};

#endif
