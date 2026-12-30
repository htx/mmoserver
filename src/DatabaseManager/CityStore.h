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

#ifndef SRC_DATABASEMANAGER_CITY_STORE_H_
#define SRC_DATABASEMANAGER_CITY_STORE_H_

#include "Common/CityRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include <cppconn/resultset.h>

#include <functional>
#include <memory>
#include <string>

// Reads the player cities and the numbers of their rules from the database (migration 365): all of them at a server's start, one when it has changed. For the
// ChatServer, which is the only one to write them, and the zones.

namespace citystore {

const int kQueries = 6;

inline std::string query(const std::string& schema, int step, uint32_t city)
{
    const std::string db = schema + ".";
    const std::string only = city ? " = " + std::to_string(city) : " > 0";
    switch (step)
    {
    case 0:
        return "SELECT p.id, p.version, p.name, p.planet_id, p.hall, p.x, p.z, p.mayor, IFNULL(TRIM(CONCAT(c.firstname, ' ', IFNULL(c.lastname, ''))), ''), p.founder, p.founded,"
            " p.city_rank, p.state, p.due, p.next_update, p.election_start, p.election_end, p.income_tax, p.property_tax, p.sales_tax, p.travel_fee, p.garage_fee, p.specialization,"
            " p.specialization_set, p.registered, p.zoned, p.withdrawn FROM " + db + "player_cities p LEFT JOIN " + db + "characters c ON (c.id = p.mayor) WHERE p.id" + only;
    case 1:
        return "SELECT m.city_id, m.character_id, TRIM(CONCAT(c.firstname, ' ', IFNULL(c.lastname, ''))), m.joined, m.last_seen, m.militia, m.candidate, m.candidate_changed, m.vote"
            " FROM " + db + "city_citizens m INNER JOIN " + db + "characters c ON (c.id = m.character_id) WHERE m.city_id" + only;
    case 2:
        return "SELECT city_id, character_id FROM " + db + "city_bans WHERE city_id" + only;
    case 3:
        return "SELECT city_id, character_id, until FROM " + db + "city_rights WHERE city_id" + only;
    case 4:
        return "SELECT m.city_id, s.ID, s.Type, s.name, s.condition, m.invalid_since, s.x, s.y, s.z FROM " + db + "city_structures m INNER JOIN " + db + "structures s"
            " ON (s.ID = m.structure_id) WHERE m.civic = 1 AND m.city_id" + only;
    default:
        return "SELECT city_id, id, thing, object_id, cell_id, x, y, z, oy, ow FROM " + db + "city_objects WHERE city_id" + only;
    }
}

inline void read(int step, sql::ResultSet& row, common::Cities& cities)
{
    while (row.next())
    {
        const uint32_t id = row.getUInt(1);
        if (step > 0 && !cities.count(id))
        {
            continue;
        }
        common::City& city = cities[id];
        if (step == 0)
        {
            city.id = id;
            city.version = row.getUInt(2);
            city.name = row.getString(3).c_str();
            city.planet = row.getUInt(4);
            city.hall = row.getUInt64(5);
            city.x = static_cast<float>(row.getDouble(6));
            city.z = static_cast<float>(row.getDouble(7));
            city.mayor = row.getUInt64(8);
            city.mayorName = row.getString(9).c_str();
            city.founder = row.getString(10).c_str();
            city.founded = row.getInt64(11);
            city.rank = row.getInt(12);
            city.state = static_cast<common::CityState>(row.getUInt(13));
            city.due = row.getInt64(14);
            city.nextUpdate = row.getInt64(15);
            city.electionStart = row.getInt64(16);
            city.electionEnd = row.getInt64(17);
            city.incomeTax = row.getInt(18);
            city.propertyTax = row.getInt(19);
            city.salesTax = row.getInt(20);
            city.travelFee = row.getInt(21);
            city.garageFee = row.getInt(22);
            city.specialization = row.getString(23).c_str();
            city.specializationSet = row.getInt64(24);
            city.registered = row.getInt(25) != 0;
            city.zoned = row.getInt(26) != 0;
            city.withdrawn = row.getInt64(27);
        }
        else if (step == 1)
        {
            common::CityCitizen& citizen = city.citizens[row.getUInt64(2)];
            citizen.id = row.getUInt64(2);
            citizen.name = row.getString(3).c_str();
            citizen.joined = row.getInt64(4);
            citizen.lastSeen = row.getInt64(5);
            citizen.militia = row.getInt(6) != 0;
            citizen.candidate = row.getInt(7) != 0;
            citizen.candidateChanged = row.getInt64(8);
            citizen.vote = row.getUInt64(9);
        }
        else if (step == 2)
        {
            city.banned.insert(row.getUInt64(2));
        }
        else if (step == 3)
        {
            city.rights[row.getUInt64(2)] = row.getInt64(3);
        }
        else if (step == 4)
        {
            common::CityStructure& structure = city.structures[row.getUInt64(2)];
            structure.id = row.getUInt64(2);
            structure.type = row.getUInt(3);
            structure.name = row.getString(4).c_str();
            structure.damage = row.getUInt(5);
            structure.invalidSince = row.getInt64(6);
            structure.x = static_cast<float>(row.getDouble(7));
            structure.y = static_cast<float>(row.getDouble(8));
            structure.z = static_cast<float>(row.getDouble(9));
        }
        else
        {
            common::CityObject& object = city.objects[row.getUInt64(2)];
            object.id = row.getUInt64(2);
            object.thing = row.getUInt(3);
            object.object = row.getUInt64(4);
            object.cell = row.getUInt64(5);
            object.x = static_cast<float>(row.getDouble(6));
            object.y = static_cast<float>(row.getDouble(7));
            object.z = static_cast<float>(row.getDouble(8));
            object.oy = static_cast<float>(row.getDouble(9));
            object.ow = static_cast<float>(row.getDouble(10));
        }
    }
}

// city 0: all. False if the database didn't answer.
inline bool load(Database* database, uint32_t city, common::Cities& cities)
{
    for (int step = 0; step < kQueries; ++step)
    {
        DatabaseResult* result = database->executePrepared(query(database->galaxy(), step, city), DatabaseParams());
        if (!result)
        {
            return false;
        }
        if (result->getResultSet())
        {
            read(step, *result->getResultSet(), cities);
        }
        database->destroyResult(result);
    }
    return true;
}

// Without waiting. done gets true and what was found: nothing if there is no such city any more.
inline void loadAsync(Database* database, uint32_t city, std::function<void (bool, common::Cities&)> done, int step = 0,
    std::shared_ptr<common::Cities> cities = std::make_shared<common::Cities>())
{
    database->executePreparedAsync(query(database->galaxy(), step, city), DatabaseParams(), [=] (DatabaseResult* result)
    {
        if (result && result->getResultSet())
        {
            read(step, *result->getResultSet(), *cities);
        }
        if (result && step + 1 < kQueries)
        {
            loadAsync(database, city, done, step + 1, cities);
            return;
        }
        done(result != nullptr, *cities);
    });
}

// The numbers of the rules, once at a server's start.
inline bool loadBook(Database* database, common::CityBook& book)
{
    const std::string db = std::string(database->galaxy()) + ".";
    auto each = [database] (const std::string& sql, std::function<void (sql::ResultSet&)> row)
    {
        DatabaseResult* result = database->executePrepared(sql, DatabaseParams());
        while (result && result->getResultSet() && result->getResultSet()->next())
        {
            row(*result->getResultSet());
        }
        if (result)
        {
            database->destroyResult(result);
        }
        return result != nullptr;
    };
    return each("SELECT name, value FROM " + db + "city_settings", [&book] (sql::ResultSet& row) { book.settings[row.getString(1).c_str()] = row.getInt64(2); })
        && each("SELECT city_rank, citizens, radius, upkeep FROM " + db + "city_ranks", [&book] (sql::ResultSet& row)
        {
            common::CityRank& rank = book.ranks[row.getInt(1)];
            rank.citizens = row.getInt(2);
            rank.radius = row.getInt(3);
            rank.upkeep = row.getInt(4);
        })
        && each("SELECT planet_id, most, most_rank3, most_rank4 FROM " + db + "city_planets", [&book] (sql::ResultSet& row)
        {
            common::CityPlanet& planet = book.planets[row.getUInt(1)];
            planet.most = row.getInt(2);
            planet.mostRank3 = row.getInt(3);
            planet.mostRank4 = row.getInt(4);
        })
        && each("SELECT name, upkeep, place, joins FROM " + db + "city_specializations", [&book] (sql::ResultSet& row)
        {
            common::CitySpecialization& one = book.specializations[row.getString(1).c_str()];
            one.name = row.getString(1).c_str();
            one.upkeep = row.getInt(2);
            one.order = row.getInt(3);
            one.master = row.getString(4).c_str();
        })
        && each("SELECT k.structure_type, k.kind, k.civic, k.city_rank, IFNULL(m.skillmod_id, 0), k.refusal, k.upkeep, k.single, t.stf_file, t.stf_name FROM " + db + "city_structure_kinds k"
            " INNER JOIN " + db + "structure_type_data t ON (t.type = k.structure_type) LEFT JOIN " + db + "skillmods m ON (m.skillmod_name = k.mod_name)", [&book] (sql::ResultSet& row)
        {
            common::CityStructureKind& kind = book.structures[row.getUInt(1)];
            kind.type = row.getUInt(1);
            kind.kind = row.getString(2).c_str();
            kind.civic = row.getInt(3) != 0;
            kind.rank = row.getInt(4);
            kind.mod = row.getUInt(5);
            kind.refusal = row.getString(6).c_str();
            kind.upkeep = row.getInt(7);
            kind.single = row.getInt(8) != 0;
            kind.file = row.getString(9).c_str();
            kind.text = row.getString(10).c_str();
        })
        && each("SELECT t.id, t.kind, t.text_key, t.ability, t.what, IF(t.kind = 3, IFNULL(i.object_string, ''), t.model), IF(t.kind = 3, IFNULL(i.stf_name, ''), t.name),"
            " IF(t.kind = 3, IFNULL(i.stf_file, ''), 'mob/creature_names'), t.conversation, t.place FROM " + db + "city_things t LEFT JOIN " + db + "item_types i"
            " ON (t.kind = 3 AND i.id = t.what)", [&book] (sql::ResultSet& row)
        {
            common::CityThing& thing = book.things[row.getUInt(1)];
            thing.id = row.getUInt(1);
            thing.kind = static_cast<common::CityThingKind>(row.getUInt(2));
            thing.text = row.getString(3).c_str();
            thing.ability = row.getString(4).c_str();
            thing.what = row.getUInt(5);
            thing.model = row.getString(6).c_str();
            thing.name = row.getString(7).c_str();
            thing.file = row.getString(8).c_str();
            thing.conversation = row.getUInt(9);
            thing.order = row.getInt(10);
        })
        && book.isLoaded();
}

}  // namespace citystore

#endif  // SRC_DATABASEMANAGER_CITY_STORE_H_
