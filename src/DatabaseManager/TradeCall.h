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

#ifndef ANH_DATABASEMANAGER_TRADECALL_H
#define ANH_DATABASEMANAGER_TRADECALL_H

#include <cstdint>
#include <functional>
#include <string>

#include "DatabaseManager/Database.h"

// Nothing was done: the database didn't carry it out, twice.
const int64_t kTradeFailed = -100;
// It can't be asked what became of it either. Whatever was to change hands may
// have done so: don't give anything back.
const int64_t kTradeUnknown = -101;

// Nothing has changed: what was taken for it can be given back.
inline bool isTradeRefused(int64_t outcome) { return outcome < 0 && outcome != kTradeUnknown; }

/*! Calls one of the sf_Trade functions (KNOWN_ISSUES #86), once more if it failed with
* an error, and finds out what became of it if that doesn't tell either.
*
* \param function Its name, sf_TradeBuy.
* \param action What it calls that in trade_log, buy.
* \param listing The listing's id.
* \param who Whose request it is.
* \param params The function's parameters, in order.
* \param done Gets the id of the line in trade_log, or a number below 0: the function's
* own (nothing has changed then) or one of the above. The player may be gone by then.
* \param request Its number in trade_log, for what one player can do several times with the
* same listing.
*/
void callTrade(Database* database, const std::string& function, const std::string& action, uint64_t listing, uint64_t who,
               const DatabaseParams& params, std::function<void(int64_t)> done, uint64_t request = 0);

#endif
