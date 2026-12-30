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

#ifndef ANH_ZONESERVER_ACCESS_FEES_H
#define ANH_ZONESERVER_ACCESS_FEES_H

#include "UICallback.h"
#include "Utils/typedefs.h"

#include <glm/glm.hpp>

#include <map>
#include <memory>
#include <string>

class BuildingObject;
class Database;
class HouseObject;
class PlayerObject;
class RadialMenu;
class UIWindow;

#define gAccessFees AccessFees::Instance()

//=============================================================================
//
// What somebody asks of those who want to enter his public house (docs/MERCHANT.md): "Every time someone who is not listed on the Entry Permission of the structure tries to enter,
// an SUI prompt displays requiring them to pay ... If they pay the fee, they are granted access for the time period designated ... Once their access time is up, they are then booted
// out" (swganh wiki, Access Fees). The fees are in the table structure_fees, who has paid in structure_access.

class AccessFees : public UICallback
{
public:
    static AccessFees* Instance() { return mSingleton; }
    static void Init(Database* database);

    // at the house's terminal: the next free place in the menu
    uint8			addToMenu(RadialMenu* menu, uint8 item, uint8 parent, PlayerObject* player, HouseObject* house) const;
    void			menuChosen(PlayerObject* player, HouseObject* house);

    // he has come in from outdoors, where he was before
    void			entered(PlayerObject* player, BuildingObject* building, const glm::vec3& before);
    void			leaves(uint64 player);
    // it was closed to the public, handed over or destroyed
    void			forget(uint64 house);

    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);

private:
    explicit AccessFees(Database* database);

    struct Fee
    {
        int32	credits;
        int32	minutes;
        int64	setAt;
    };
    struct Guest
    {
        uint64		house = 0;
        int64		until = 0;		// 0: not known, or he needn't pay
        glm::vec3	outside;
        int32		seen = 0;		// the fee he is asked for
        int32		newFee = 0;		// what its owner has typed
    };

    const Fee*		_feeOf(uint64 house) const;
    bool			_mustPay(PlayerObject* player, HouseObject* house) const;
    void			_putOut(PlayerObject* player, HouseObject* house);
    void			_ask(PlayerObject* player, HouseObject* house);
    void			_pay(PlayerObject* player, HouseObject* house);
    void			_set(PlayerObject* player, HouseObject* house, int32 fee, int32 minutes);
    bool			_watch(uint64 callTime, void* ref);

    static AccessFees*			mSingleton;
    Database*					mDatabase;
    std::map<uint64, Fee>		mFees;		// by house
    std::map<uint64, Guest>		mGuests;	// by player
};

#endif
