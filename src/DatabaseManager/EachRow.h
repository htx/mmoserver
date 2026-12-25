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

#ifndef DATABASE_MANAGER_EACH_ROW_H_
#define DATABASE_MANAGER_EACH_ROW_H_

#include <string>

#include <cppconn/resultset.h>

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

// Asks the database, waits, and calls row(sql::ResultSet&) for every row of the answer: for tables that are read
// once at a server's start.
template<typename Row>
void eachRow(Database* database, const std::string& sql, Row row)
{
    if (DatabaseResult* result = database->executePrepared(sql, {}))
    {
        if (result->getResultSet())
        {
            while (result->getResultSet()->next())
            {
                row(*result->getResultSet());
            }
        }
        database->destroyResult(result);
    }
}

#endif  // DATABASE_MANAGER_EACH_ROW_H_
