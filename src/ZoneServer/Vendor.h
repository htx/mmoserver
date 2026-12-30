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

#ifndef ANH_ZONESERVER_VENDOR_H
#define ANH_ZONESERVER_VENDOR_H

#include "Item.h"

#include "Common/VendorRules.h"

#include <memory>
#include <set>

class NPCObject;

//=============================================================================
//
// A player's vendor: a terminal, a droid, or somebody he has hired (KNOWN_ISSUES #102, #302). The thing is an
// item; who it belongs to and what became of it is in the table `vendors`. What
// can be done with it is up to the VendorManager, nothing else moves or deletes
// it. What lies at it isn't in it: that stays in the database.

enum VendorState
{
    VendorState_Carried		= 0,	// in its owner's inventory
    VendorState_Placed		= 1,	// in a house, can still be moved
    VendorState_Initialized	= 2,
    VendorState_Removed		= 3		// also one without a line in `vendors`: nothing can be done with it
};

class Vendor : public Item
{
public:

    Vendor();
    virtual ~Vendor();

    // getOwner is the vendor's owner, who isn't always the house's
    VendorState		getState() const {
        return mState;
    }
    void			setState(VendorState state);

    std::string		getOwnersName() const {
        return mOwnersName;
    }
    void			setOwnersName(const std::string& name) {
        mOwnersName = name;
    }

    // For the clients a vendor of flesh and blood is a creature; here it is a thing like the others, and this is what they are shown. NULL: a terminal or droid.
    // It is in no list of the zone's and has the vendor's own id.
    virtual CreatureObject*	shownAs();
    bool			isPerson() const;
    const common::VendorLooks&	getLooks() const {
        return mLooks;
    }
    void			setLooks(const common::VendorLooks& looks);

    // what it calls out to who comes near; an empty phrase: nothing. With "custom" it is the text.
    struct Bark
    {
        std::string	animation, mood, phrase, text;
    };
    Bark			bark;
    uint64			barkedAt = 0;		// milliseconds
    std::set<uint64>	near;			// who was there the last time

    int32			mapCategory = 0;		// 0: not on the planetary map
    bool			searchable = true;		// at the bazaar terminals

    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    // the VendorManager's menu is for in there too
    virtual void	prepareCustomRadialMenuInCell(CreatureObject* creatureObject, uint8 itemCount) {}
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* srcObject);
    virtual void	updateWorldPosition();

private:

    VendorState		mState;
    std::string		mOwnersName;
    common::VendorLooks			mLooks;
    std::unique_ptr<NPCObject>	mBody;
};

#endif
