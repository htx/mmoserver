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

#ifndef ANH_ZONESERVER_LOOT_LOADER_H
#define ANH_ZONESERVER_LOOT_LOADER_H

#include <algorithm>
#include <string>
#include <vector>

#include "Common/LootRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/EachRow.h"

//=============================================================================
//
// Reads the loot tables (docs/LOOT.md), for ZoneServer at its start and for loot_odds. Rows with a mistake are left out,
// with a line about each in `problems`. Without migration 195: the rules of migrations 110 and 127, and no bands.
//

class LootLoader
{
public:
    explicit LootLoader(Database* database) : mDatabase(database), mDb(std::string(database->galaxy()) + ".") {}

    // `share`: percent of the damage that players must have done. `range`: how near a member of the group must be for a
    // share of the credits.
    common::LootTables load(double& share, double& range, std::vector<std::string>& problems) const
    {
        common::LootTables tables;
        _items(tables, problems);
        _rules(tables, problems);
        if (_there("loot_bands", "level_from"))
        {
            _bands(tables, problems);
        }
        if (_there("loot_group_pools", "share"))
        {
            _groupPools(tables, problems);
        }
        if (_there("loot_settings", "value"))
        {
            eachRow(mDatabase, "SELECT name, value FROM " + mDb + "loot_settings", [&] (sql::ResultSet& row) {
                const std::string name = row.getString(1).c_str();
                const double value = row.getDouble(2);
                if (double* setting =
                    name == "credits_factor" ? &tables.creditsFactor : name == "items_factor" ? &tables.itemsFactor :
                    name == "credits_low_level" ? &tables.scale.lowLevel : name == "credits_low" ? &tables.scale.low :
                    name == "credits_high_level" ? &tables.scale.highLevel : name == "credits_high" ? &tables.scale.high :
                    name == "credits_least" ? &tables.scale.least : name == "credits_most" ? &tables.scale.most :
                    name == "players_share" ? &share : name == "sharing_range" ? &range : nullptr)
                {
                    if (value >= 0)
                    {
                        *setting = value;
                        return;
                    }
                    problems.push_back("loot_settings: " + name + " can't be below 0");
                }
            });
        }
        if (_there("loot_credits", "factor"))
        {
            tables.creditsByLevel = true;
            eachRow(mDatabase, "SELECT npc_match, social_group, factor FROM " + mDb + "loot_credits ORDER BY id", [&] (sql::ResultSet& row) {
                tables.credits.push_back(common::LootCredits{row.getString(1).c_str(), row.getString(2).c_str(), static_cast<double>(row.getDouble(3))});
            });
        }
        return tables;
    }

private:
    bool _there(const std::string& table, const std::string& column) const
    {
        bool found = false;
        eachRow(mDatabase, "SELECT 1 FROM information_schema.columns WHERE table_schema = '" + std::string(mDatabase->galaxy())
            + "' AND table_name = '" + table + "' AND column_name = '" + column + "'", [&found] (sql::ResultSet&) { found = true; });
        return found;
    }

    void _items(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        // Attribute 1 is on every kind of item. A weapon without values ("-") can't hurt anybody.
        eachRow(mDatabase, "SELECT p.pool, p.item_type_id, p.item_family, p.weight, t.id IS NOT NULL AND d.item_type_id IS NOT NULL,"
            " p.item_family <> 10 OR EXISTS (SELECT 1 FROM " + mDb + "item_family_attribute_defaults w"
            " INNER JOIN " + mDb + "attributes a ON (a.id = w.attribute_id AND a.name = 'cat_wpn_damage.wpn_damage_max')"
            " WHERE w.item_type_id = p.item_type_id AND w.attribute_value REGEXP '^[0-9.]*[1-9]')"
            " FROM " + mDb + "loot_pool_items p"
            " LEFT JOIN " + mDb + "item_types t ON (t.id = p.item_type_id)"
            " LEFT JOIN " + mDb + "item_family_attribute_defaults d ON (d.item_type_id = p.item_type_id AND d.family_id = p.item_family AND d.attribute_id = 1)"
            " ORDER BY p.pool, p.item_type_id", [&] (sql::ResultSet& row) {
                const std::string pool = row.getString(1).c_str();
                common::LootItem item;
                item.type = row.getUInt(2);
                item.family = row.getUInt(3);
                item.weight = row.getUInt(4);
                if (!row.getInt(5) || !row.getInt(6))
                {
                    problems.push_back("loot_pool_items: " + pool + " has item type " + std::to_string(item.type)
                        + (row.getInt(5) ? ", a weapon without damage" : ", which the server doesn't know in family " + std::to_string(item.family)));
                    return;
                }
                tables.pools[pool].push_back(item);
            });
    }

    void _rules(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        const bool groups = _there("loot_rules", "social_group");
        eachRow(mDatabase, "SELECT id, pool, npc_match, chance_first, chance_more, max_items"
            + std::string(groups ? ", social_group, level_from, level_to" : ", '', 0, 65535") + " FROM " + mDb + "loot_rules ORDER BY id",
            [&] (sql::ResultSet& row) {
                common::LootRule rule;
                rule.pool = row.getString(2).c_str();
                rule.match = row.getString(3).c_str();
                rule.chanceFirst = row.getDouble(4);
                rule.chanceMore = row.getDouble(5);
                rule.most = row.getUInt(6);
                rule.group = row.getString(7).c_str();
                rule.levelFrom = row.getInt(8);
                rule.levelTo = row.getInt(9);
                if (!tables.pools.count(rule.pool))
                {
                    problems.push_back("loot_rules: rule " + std::to_string(row.getInt(1)) + " drops from the pool " + rule.pool + ", which is empty");
                    return;
                }
                tables.rules.push_back(rule);
            });
    }

    // Those of the general roll: loot_bands has a column for each.
    static const std::vector<std::string>& _generalPools()
    {
        static const std::vector<std::string> pools{"junk", "kit_parts", "arms", "finery", "armor"};
        return pools;
    }

    void _bands(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        eachRow(mDatabase, "SELECT level_from, chance, second_item, junk, kit_parts, arms, finery, armor FROM " + mDb + "loot_bands ORDER BY level_from",
            [&] (sql::ResultSet& row) {
                common::LootBand band;
                band.levelFrom = row.getInt(1);
                band.chance = row.getDouble(2) / 100;
                band.second = row.getDouble(3) / 100;
                for (uint32_t i = 0; i < 5; ++i)
                {
                    if (tables.pools.count(_generalPools()[i]))
                    {
                        band.shares.emplace_back(_generalPools()[i], row.getUInt(4 + i));
                    }
                    else if (tables.bands.empty())
                    {
                        problems.push_back("loot_bands: the pool " + _generalPools()[i] + " is empty");
                    }
                }
                tables.bands.push_back(band);
            });
    }

    void _groupPools(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        eachRow(mDatabase, "SELECT id, npc_match, social_group, instead_of, pool, share FROM " + mDb + "loot_group_pools ORDER BY id",
            [&] (sql::ResultSet& row) {
                common::LootGroupPool own;
                own.match = row.getString(2).c_str();
                own.group = row.getString(3).c_str();
                own.instead = row.getString(4).c_str();
                own.pool = row.getString(5).c_str();
                own.share = row.getDouble(6) / 100;
                const std::string where = "loot_group_pools: row " + std::to_string(row.getInt(1));
                if (!tables.pools.count(own.pool))
                {
                    problems.push_back(where + " names the pool " + own.pool + ", which is empty");
                    return;
                }
                if (std::find(_generalPools().begin(), _generalPools().end(), own.instead) == _generalPools().end())
                {
                    problems.push_back(where + " is for the pool " + own.instead + ", which isn't one of loot_bands");
                    return;
                }
                tables.groupPools.push_back(own);
            });
    }

    Database*	mDatabase;
    std::string	mDb;
};

//=============================================================================

#endif
