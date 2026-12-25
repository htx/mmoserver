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

#include "DatabaseManager/TradeCall.h"

#include <cppconn/resultset.h>

#include "DatabaseManager/DatabaseResult.h"
#include "Utils/logger.h"

namespace
{

struct TradeCall
{
    Database*						database;
    std::string						sql;
    DatabaseParams					params;
    std::string						action;
    uint64_t						listing;
    uint64_t						who;
    uint64_t						request;
    std::function<void(int64_t)>	done;
};
typedef std::shared_ptr<TradeCall> TradeCallPtr;

// The function gave an error, and the second time an error or a refusal. The first
// call may have gone through all the same, with only the answer lost: then the
// listing's last line in the log is this player's.
void lookItUp(TradeCallPtr call, int64_t refusal)
{
    const std::string log = std::string(call->database->galaxy()) + ".trade_log";
    const std::string which = call->request ? " AND request = " + std::to_string(call->request) : "";

    call->database->executePreparedAsync("SELECT id, action = ? AND ? IN (payer_id, owner_id) FROM " + log
        + " WHERE listing_id = ?" + which + " ORDER BY id DESC LIMIT 1",
        {call->action, std::to_string(call->who), std::to_string(call->listing)}, [call, refusal] (DatabaseResult* result)
    {
        if (!result || !result->getResultSet())
        {
            LOG(ERR) << "Trade: what became of " << call->action << " " << call->listing << " for " << call->who << " is not known";
            call->done(kTradeUnknown);
            return;
        }

        std::unique_ptr<sql::ResultSet>& line = result->getResultSet();
        const int64_t outcome = line->next() && line->getInt(2) ? line->getInt64(1) : refusal;
        LOG(WARNING) << "Trade: " << call->action << " " << call->listing << " for " << call->who << " failed at first, then " << outcome;
        call->done(outcome);
    });
}

void ask(TradeCallPtr call, bool again)
{
    call->database->executePreparedAsync(call->sql, call->params, [call, again] (DatabaseResult* result)
    {
        const bool		answered	= result && result->getResultSet() && result->getResultSet()->next();
        const int64_t	outcome		= answered ? result->getResultSet()->getInt64(1) : kTradeFailed;

        if (outcome > 0 || (answered && !again))
        {
            call->done(outcome);
        }
        else if (!again)
        {
            ask(call, true);
        }
        else
        {
            lookItUp(call, outcome);
        }
    });
}

}

void callTrade(Database* database, const std::string& function, const std::string& action, uint64_t listing, uint64_t who,
               const DatabaseParams& params, std::function<void(int64_t)> done, uint64_t request)
{
    std::string places;
    for (size_t i = 0; i < params.size(); ++i)
    {
        places += i ? ", ?" : "?";
    }

    TradeCallPtr call(new TradeCall());
    call->database	= database;
    call->sql		= std::string("SELECT ") + database->galaxy() + "." + function + "(" + places + ")";
    call->params	= params;
    call->action	= action;
    call->listing	= listing;
    call->who		= who;
    call->request	= request;
    call->done		= done;

    ask(call, false);
}
