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

#ifndef ANH_ZONESERVER_CARRIER_H
#define ANH_ZONESERVER_CARRIER_H

class CreatureObject;
class PlayerObject;

// A device in the datapad whose body carries its rider: a vehicle's, or a pet's that is trained for it (docs/PETS.md,
// "Riding"). The body has the device's number and one more. PlayerObject::getMount is the body he has out to ride, or
// sits on.
class Carrier
{
public:
    virtual ~Carrier() {}

    // Who may and where is looked at before (ObjectController::_handleMount).
    virtual void	takeOn(PlayerObject* rider) = 0;
    virtual void	letOff(PlayerObject* rider) = 0;
    // He has got off by himself.
    virtual void	hasGotOff(PlayerObject* rider) {}
    // Into the datapad, whoever sits on it.
    virtual void	putAway() = 0;

    // The same for all of them: who sits where, and the states of both, told to everybody around.
    static void		seat(PlayerObject* rider, CreatureObject* body);
    static void		unseat(PlayerObject* rider, CreatureObject* body);
};

#endif
