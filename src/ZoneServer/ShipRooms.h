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

#ifndef ANH_ZONESERVER_SHIP_ROOMS_H
#define ANH_ZONESERVER_SHIP_ROOMS_H

#include "TangibleObject.h"

//=============================================================================
//
// What stands in the rooms of a ship (docs/SPACE.md, "Ships with rooms"): the chairs and ladders of its stations, its
// terminal, the hatch of the escape pod. What can be done with it says the SpaceManager.
//
class ShipFixture : public TangibleObject
{
public:
    // 'kind' is a common::ShipFixtureKind, 'slot' the ship's, for one of its parts.
    ShipFixture(uint64 ship, int kind, int slot);

    uint64			ship() const { return mShip; }
    int				kind() const { return mKind; }
    int				slot() const { return mSlot; }

    // A conduit: whether it has burst. The client shows it by the lowest bit of the thing's state.
    bool			isBurst() const { return (getTypeOptions() & 1) != 0; }
    void			setBurst(bool burst) { setTypeOptions(burst ? getTypeOptions() | 1 : getTypeOptions() & ~1u); }

    // Where a lift takes somebody, in the same room.
    const glm::vec3&	leadsTo() const { return mLeadsTo; }
    void			setLeadsTo(const glm::vec3& place) { mLeadsTo = place; }

    // It is another one for everybody.
    virtual void	ResetRadialMenu() { mRadialMenu.reset(); }
    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);
    void			setMenu(RadialMenuPtr menu) { mRadialMenu = menu; }

private:
    uint64			mShip;
    int				mKind, mSlot;
    glm::vec3		mLeadsTo = glm::vec3(0);
};

#endif
