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

#ifndef SRC_DATABASEMANAGER_GUILD_STORE_H_
#define SRC_DATABASEMANAGER_GUILD_STORE_H_

#include "Common/GuildRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include <cppconn/resultset.h>

#include <functional>
#include <memory>
#include <string>

// Reads guilds from the database (migration 348): all of them at a server's start, one when it has changed. For the ChatServer, which is the only one to
// write them, and the zones.

namespace guildstore {

const int kQueries = 5;

inline std::string query(const std::string& schema, int step, uint32_t guild)
{
    const std::string db = schema + ".";
    const std::string only = guild ? " = " + std::to_string(guild) : " > 0";
    switch (step)
    {
    case 0:
        return "SELECT id, version, name, abbreviation, leader, former_leader, elections_end, new_name, new_abbreviation, new_name_by, new_name_at, next_check"
            " FROM " + db + "guilds WHERE id" + only;
    case 1:
        return "SELECT m.guild_id, m.character_id, TRIM(CONCAT(c.firstname, ' ', IFNULL(c.lastname, ''))), m.title, m.permissions, m.candidate, m.vote, m.last_seen, m.joined"
            " FROM " + db + "guild_members m INNER JOIN " + db + "characters c ON (c.id = m.character_id) WHERE m.guild_id" + only;
    case 2:
        return "SELECT s.guild_id, s.character_id, TRIM(CONCAT(c.firstname, ' ', IFNULL(c.lastname, ''))), s.sponsor"
            " FROM " + db + "guild_sponsored s INNER JOIN " + db + "characters c ON (c.id = s.character_id) WHERE s.guild_id" + only;
    case 3:
        return "SELECT guild_id, enemy_id FROM " + db + "guild_enemies WHERE guild_id" + only;
    default:
        return "SELECT guild_id, structure_id FROM " + db + "guild_halls WHERE guild_id" + only;
    }
}

inline void read(int step, sql::ResultSet& row, common::Guilds& guilds)
{
    while (row.next())
    {
        const uint32_t id = row.getUInt(1);
        if (step > 0 && !guilds.count(id))
        {
            continue;
        }
        common::Guild& guild = guilds[id];
        if (step == 0)
        {
            guild.id = id;
            guild.version = row.getUInt(2);
            guild.name = row.getString(3).c_str();
            guild.abbreviation = row.getString(4).c_str();
            guild.leader = row.getUInt64(5);
            guild.formerLeader = row.getUInt64(6);
            guild.electionsEnd = row.getInt64(7);
            guild.newName = row.getString(8).c_str();
            guild.newAbbreviation = row.getString(9).c_str();
            guild.newNameBy = row.getString(10).c_str();
            guild.newNameAt = row.getInt64(11);
            guild.nextCheck = row.getInt64(12);
        }
        else if (step == 1)
        {
            common::GuildMember& member = guild.members[row.getUInt64(2)];
            member.id = row.getUInt64(2);
            member.name = row.getString(3).c_str();
            member.title = row.getString(4).c_str();
            member.permissions = row.getUInt(5);
            member.candidate = row.getInt(6) != 0;
            member.vote = row.getUInt64(7);
            member.lastSeen = row.getInt64(8);
            member.joined = row.getInt64(9);
        }
        else if (step == 2)
        {
            common::GuildSponsored& one = guild.sponsored[row.getUInt64(2)];
            one.id = row.getUInt64(2);
            one.name = row.getString(3).c_str();
            one.sponsor = row.getUInt64(4);
        }
        else if (step == 3)
        {
            guild.enemies.insert(row.getUInt(2));
        }
        else
        {
            guild.halls.insert(row.getUInt64(2));
        }
    }
}

// guild 0: all. False if the database didn't answer.
inline bool load(Database* database, uint32_t guild, common::Guilds& guilds)
{
    for (int step = 0; step < kQueries; ++step)
    {
        DatabaseResult* result = database->executePrepared(query(database->galaxy(), step, guild), DatabaseParams());
        if (!result)
        {
            return false;
        }
        if (result->getResultSet())
        {
            read(step, *result->getResultSet(), guilds);
        }
        database->destroyResult(result);
    }
    return true;
}

// Without waiting. done gets true and what was found: nothing if there is no such guild any more.
inline void loadAsync(Database* database, uint32_t guild, std::function<void (bool, common::Guilds&)> done, int step = 0,
    std::shared_ptr<common::Guilds> guilds = std::make_shared<common::Guilds>())
{
    database->executePreparedAsync(query(database->galaxy(), step, guild), DatabaseParams(), [=] (DatabaseResult* result)
    {
        if (result && result->getResultSet())
        {
            read(step, *result->getResultSet(), *guilds);
        }
        if (result && step + 1 < kQueries)
        {
            loadAsync(database, guild, done, step + 1, guilds);
            return;
        }
        done(result != nullptr, *guilds);
    });
}

}  // namespace guildstore

#endif  // SRC_DATABASEMANAGER_GUILD_STORE_H_
