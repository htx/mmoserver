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

#ifndef ANH_ZONESERVER_IMAGE_DESIGN_H
#define ANH_ZONESERVER_IMAGE_DESIGN_H

#include <list>
#include <string>
#include <utility>

#include "Utils/bstring.h"
#include "Utils/typedefs.h"

//======================================================================================================================

typedef std::list<std::pair<BString,float> >	AttributesList;
typedef std::list<std::pair<BString,uint16> >	ColorList;

//======================================================================================================================
// What a client says of an image design (opImageDesignChangeMessage): nothing of it is
// checked yet.

struct ImageDesignChange
{
    uint64		designer = 0;
    uint64		customer = 0;
    bool		hairSet = false;
    std::string	hair;				// a server template, empty: bald
    uint32		type = 0;			// for the clients' timers only
    uint32		startTime = 0;		// the same
    int32		fee = 0;
    int32		offer = 0;
    bool		accepted = false;	// the designer commits, the customer accepts
    bool		migrateStats = false;
    std::string	holoEmote;
    std::list<std::pair<std::string,float> >	attributes;
    std::list<std::pair<std::string,int32> >	colors;
};

//======================================================================================================================
// An open image design, kept by the EntertainerManager. The offer is the customer's, the
// rest the designer's, and only what they may name gets here.

struct ImageDesign
{
    uint64			designer = 0;
    uint64			customer = 0;			// the designer too
    uint64			terminal = 0;			// the salon the customer was in at the start, 0: none
    uint64			started = 0;			// ms, local time
    uint64			timeOutTask = 0;		// runs from the commit on

    bool			hairSet = false;
    BString			hair;
    uint32			type = 0;
    uint32			startTime = 0;
    int32			fee = 0;
    int32			offer = 0;
    bool			committed = false;
    bool			committedBefore = false;	// at any time in this session
    uint64			acceptFrom = 0;			// ms, local time: no accept before it
    bool			migrateStats = false;
    BString			holoEmote;
    AttributesList	attributes;
    ColorList		colors;
};

#endif
