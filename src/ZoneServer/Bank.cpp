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

#include "ZoneServer/Bank.h"

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include "MessageLib/MessageLib.h"

#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/TreasuryManager.h"
#include "ZoneServer/WorldConfig.h"
#include "ZoneServer/WorldManager.h"

Bank::Bank(PlayerObject* owner)
    : TangibleObject()
    , owner_(owner)
    , credits_(0)
    , planet_(-1)
{
    mId = owner->getId() + BANK_OFFSET;
    mTanGroup = TanGroup_PlayerInternal;
    mTanType = TanType_Bank;
    // The safe deposit box's item limit (KNOWN_ISSUES #27). Reconstructed,
    // not from the client: set Player_Bank_Capacity to change it.
    mCapacity = gWorldConfig->getConfiguration<uint16>("Player_Bank_Capacity", (uint16)100);
}


Bank::~Bank() {}


int Bank::credits() const {
    return credits_;
}


bool Bank::updateCredits(int32_t amount) {
    return gTreasuryManager->changeCredits(owner_, 0, amount);
}


void Bank::refresh() {
    Database* database = gWorldManager->getDatabase();
    DatabaseResult* result = database->executeSynchSql("SELECT credits FROM %s.banks WHERE id=%" PRIu64, database->galaxy(), mId);
    if (!result) {
        return;
    }

    if (result->getResultSet() && result->getResultSet()->next()) {
        credits_ = result->getResultSet()->getInt(1);
    }
    database->destroyResult(result);

    gMessageLib->sendBankCreditsUpdate(owner_);
}


void Bank::owner(PlayerObject* owner) {
    owner_ = owner;
}


int8_t Bank::planet() const {
    return planet_;
}


void Bank::planet(int8_t planet) {
    planet_ = planet;
}
