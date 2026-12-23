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

#include "NpcTemplates.h"

#include "Object.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include "Utils/logger.h"

#include <cppconn/resultset.h>

//=============================================================================

namespace {
// Calls row for every row of the answer.
template<typename Row>
void read(Database* database, const std::string& sql, Row row)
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

BString text(const sql::ResultSet& row, uint32 column)
{
    return BString(row.getString(column).c_str());
}

float number(const sql::ResultSet& row, uint32 column)
{
    return static_cast<float>(row.getDouble(column));
}
}

//=============================================================================

NpcTemplates::NpcTemplates(Database* database, uint32 zoneId)
{
    const std::string db = std::string(database->galaxy()) + ".";
    const std::string zone = std::to_string(zoneId);

    read(database, "SELECT id, name, internal FROM " + db + "attributes", [this] (const sql::ResultSet& row) {
        mKeys.emplace(row.getUInt(1), AttributeKey{text(row, 2), row.getUInt(3) != 0});
    });

    // An attribute of something that isn't loaded, or without a name, is left out.
    size_t attributeCount = 0;
    const auto addTo = [&] (Attributes& attributes, const sql::ResultSet& row) {
        const auto key = mKeys.find(row.getUInt(2));
        if (key != mKeys.end())
        {
            attributes.push_back(Attribute{&key->second, row.getString(3).c_str()});
            ++attributeCount;
        }
    };

    read(database,
        "SELECT n.id, n.species_id, n.loot_group_id, n.posture, n.state, n.level, n.type, n.stf_variable_id, n.stf_file_id,"
        " f.name, n.moodID, n.scale, n.family,"
        " COALESCE(b.scale_min, 1), COALESCE(b.scale_max, 1), COALESCE(b.radius, 0.5), COALESCE(b.length, 1.5), COALESCE(b.machine, 0)"
        " FROM " + db + "non_persistent_npcs n"
        " INNER JOIN " + db + "faction f ON (n.faction = f.id)"
        " LEFT JOIN " + db + "creature_bodies b ON (b.model = n.type)",
        [this] (const sql::ResultSet& row) {
            Npc npc;
            npc.speciesId		= row.getUInt64(2);
            npc.lootGroupId		= row.getUInt64(3);
            npc.posture			= static_cast<uint8>(row.getUInt(4));
            npc.state			= row.getUInt64(5);
            npc.level			= static_cast<uint16>(row.getUInt(6));
            npc.model			= text(row, 7);
            npc.species			= text(row, 8);
            npc.speciesGroup	= text(row, 9);
            npc.faction			= text(row, 10);
            npc.moodId			= static_cast<uint8>(row.getUInt(11));
            npc.scale			= number(row, 12);
            npc.family			= row.getUInt(13);
            npc.scaleMin		= number(row, 14);
            npc.scaleMax		= number(row, 15);
            npc.bodyRadius		= number(row, 16);
            npc.bodyLength		= number(row, 17);
            npc.machine			= static_cast<uint8>(row.getUInt(18));
            mNpcs.emplace(row.getUInt64(1), npc);
        });

    read(database,
        "SELECT npc_id, attribute_id, value FROM " + db + "non_persistent_npc_attributes ORDER BY npc_id, `order`, attribute_id",
        [&] (const sql::ResultSet& row) {
            const auto npc = mNpcs.find(row.getUInt64(1));
            if (npc != mNpcs.end())
            {
                addTo(npc->second.attributes, row);
            }
        });

    std::unordered_map<uint64, std::vector<uint64>> groups;
    read(database, "SELECT creature_group_id, creature_id FROM " + db + "creature_groups ORDER BY id",
        [&groups] (const sql::ResultSet& row) {
            groups[row.getUInt64(1)].push_back(row.getUInt64(2));
        });

    read(database,
        "SELECT l.id, l.creature_spawn_region, l.creature_group, l.spawn_x, l.spawn_y, l.spawn_z, l.spawn_dir_Y, l.spawn_dir_W,"
        " t.lair_object_string, t.stf_name, t.stf_file, f.name"
        " FROM " + db + "lairs l"
        " INNER JOIN " + db + "spawns s ON (l.creature_spawn_region = s.id)"
        " INNER JOIN " + db + "lair_templates t ON (l.lair_template = t.id)"
        " INNER JOIN " + db + "faction f ON (l.faction = f.id)"
        " WHERE s.spawn_planet = " + zone,
        [&] (const sql::ResultSet& row) {
            Lair lair;
            lair.spawnRegion	= row.getUInt64(2);
            lair.creatures		= groups[row.getUInt64(3)];
            lair.x				= number(row, 4);
            lair.y				= number(row, 5);
            lair.z				= number(row, 6);
            lair.directionY		= number(row, 7);
            lair.directionW		= number(row, 8);
            lair.model			= text(row, 9);
            lair.name			= text(row, 10);
            lair.nameFile		= text(row, 11);
            lair.faction		= text(row, 12);
            mLairs.emplace(row.getUInt64(1), lair);
        });

    read(database,
        "SELECT lair_id, attribute_id, value FROM " + db + "lair_attributes ORDER BY lair_id, `order`, id",
        [&] (const sql::ResultSet& row) {
            const auto lair = mLairs.find(row.getUInt64(1));
            if (lair != mLairs.end())
            {
                addTo(lair->second.attributes, row);
            }
        });

    LOG(INFO) << "Loaded " << mNpcs.size() << " npc templates and " << mLairs.size() << " lairs, with "
              << attributeCount << " attributes";
    if (mNpcs.empty())
    {
        LOG(ERR) << "No npc templates: no creatures will appear";
    }
}

//=============================================================================

const NpcTemplates::Npc* NpcTemplates::npc(uint64 id) const
{
    const auto it = mNpcs.find(id);
    return it != mNpcs.end() ? &it->second : NULL;
}

const NpcTemplates::Lair* NpcTemplates::lair(uint64 id) const
{
    const auto it = mLairs.find(id);
    return it != mLairs.end() ? &it->second : NULL;
}

void NpcTemplates::addAttributes(Object* object, const Attributes& attributes)
{
    for (const Attribute& attribute : attributes)
    {
        if (attribute.key->internal)
        {
            object->addInternalAttribute(attribute.key->name, attribute.value);
        }
        else
        {
            object->addAttribute(attribute.key->name, attribute.value);
        }
    }
    object->setLoadState(LoadState_Loaded);
}
