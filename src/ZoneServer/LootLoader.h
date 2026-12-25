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
#include <set>
#include <string>
#include <vector>

#include "Common/LootRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/EachRow.h"

//=============================================================================
//
// Reads the loot tables (docs/LOOT.md), for ZoneServer at its start and for loot_odds. Rows with a mistake are left out,
// with a line about each in `problems`. Without migration 195: the rules of migrations 110 and 127, and no bands. Without 197:
// everything as its kind. Without 198: no skill mods; without 199: no attachments.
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
        if (_there("loot_mods", "weight") && _there("loot_mod_values", "highest"))
        {
            _mods(tables, problems);
        }
        if (_there("loot_quality", "enabled") && _there("loot_quality_values", "low"))
        {
            _qualities(tables, problems);
            _standards(tables, problems);
        }
        if (_there("loot_group_pools", "share"))
        {
            _groupPools(tables, problems);
        }
        if (_there("loot_attachments", "factor") && _there("attachment_fits", "attachment_type"))
        {
            _attachments(tables);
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
                    name == "players_share" ? &share : name == "sharing_range" ? &range :
                    name == "armor_most" ? &tables.qualities.armorMost : name == "weapon_condition" ? &tables.qualities.weaponWhole :
                    name == "armor_condition" ? &tables.qualities.otherWhole : name == "lasting_mind_share" ? &tables.qualities.mindShare :
                    name == "lasting_mind_strength" ? &tables.qualities.mindStrength : name == "mods_most" ? &tables.mods.most :
                    name == "mods_lucky_share" ? &tables.mods.lucky : name == "mods_lucky_times" ? &tables.mods.luckyTimes :
                    name == "attachment_two_share" ? &tables.mods.two : name == "attachment_three_share" ? &tables.mods.three : nullptr)
                {
                    if (value >= 0)
                    {
                        static const std::set<std::string> percents{"lasting_mind_share", "lasting_mind_strength", "mods_lucky_share", "attachment_two_share",
                            "attachment_three_share"};
                        *setting = percents.count(name) ? value / 100 : value;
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
        const bool quality = _there("loot_rules", "exceptional");
        eachRow(mDatabase, "SELECT id, pool, npc_match, chance_first, chance_more, max_items"
            + std::string(groups ? ", social_group, level_from, level_to" : ", '', 0, 65535")
            + (quality ? ", IFNULL(exceptional, -1), IFNULL(legendary, -1)" : ", -1, -1") + (_there("loot_rules", "mods") ? ", mods" : ", 0")
            + " FROM " + mDb + "loot_rules ORDER BY id",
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
                rule.exceptional = row.getDouble(10) / 100;
                rule.legendary = row.getDouble(11) / 100;
                rule.mods = row.getInt(12);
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
        const bool quality = _there("loot_bands", "exceptional");
        eachRow(mDatabase, "SELECT level_from, chance, second_item, junk, kit_parts, arms, finery, armor"
            + std::string(quality ? ", IFNULL(better, 0), IFNULL(exceptional, 0), IFNULL(legendary, 0)" : ", 0, 0, 0")
            + (_there("loot_bands", "attachment") ? ", IFNULL(attachment, 0)" : ", 0") + " FROM " + mDb + "loot_bands ORDER BY level_from",
            [&] (sql::ResultSet& row) {
                common::LootBand band;
                band.levelFrom = row.getInt(1);
                band.chance = row.getDouble(2) / 100;
                band.second = row.getDouble(3) / 100;
                band.quality.better = row.getDouble(9) / 100;
                band.quality.exceptional = row.getDouble(10) / 100;
                band.quality.legendary = row.getDouble(11) / 100;
                band.attachment = row.getDouble(12) / 100;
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
                if (std::find(_generalPools().begin(), _generalPools().end(), own.instead) == _generalPools().end()
                    && std::none_of(tables.rules.begin(), tables.rules.end(), [&own] (const common::LootRule& rule) { return rule.pool == own.instead; }))
                {
                    problems.push_back(where + " is for the pool " + own.instead + ", which is neither one of loot_bands nor of loot_rules");
                    return;
                }
                tables.groupPools.push_back(own);
            });
    }

    void _qualities(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        const auto place = [] (const std::string& quality) { return common::PlaceOf(common::LootQualityNames(), quality); };
        eachRow(mDatabase, "SELECT quality, enabled, suffix, color, lasting FROM " + mDb + "loot_quality", [&] (sql::ResultSet& row) {
            const int which = place(row.getString(1).c_str());
            if (which < 0)
            {
                problems.push_back("loot_quality: there is no quality " + std::string(row.getString(1).c_str()));
                return;
            }
            common::LootQualityRow& quality = tables.qualities.rows[which];
            quality.there = true;
            quality.enabled = row.getInt(2) != 0;
            quality.suffix = row.getString(3).c_str();
            quality.color = row.getString(4).c_str();
            quality.lasting = row.getDouble(5) / 100;
            if (!quality.color.empty() && (quality.color.size() != 6 || quality.color.find_first_not_of("0123456789abcdefABCDEF") != std::string::npos))
            {
                problems.push_back("loot_quality: " + quality.color + " is no color");
                quality.color.clear();
            }
        });
        for (int i = 0; i < common::kLootQualities; ++i)
        {
            if (!tables.qualities.rows[i].there)
            {
                problems.push_back("loot_quality: " + common::LootQualityNames()[i] + " isn't there");
            }
        }
        eachRow(mDatabase, "SELECT quality, what, value, low, high FROM " + mDb + "loot_quality_values", [&] (sql::ResultSet& row) {
            const std::string quality = row.getString(1).c_str(), what = std::string(row.getString(2).c_str()) + "." + row.getString(3).c_str();
            const common::LootRange range{static_cast<double>(row.getDouble(4)), static_cast<double>(row.getDouble(5))};
            const int which = place(quality);
            if (which < 0 || std::find(_values().begin(), _values().end(), what) == _values().end())
            {
                problems.push_back("loot_quality_values: nobody knows " + quality + " " + what);
            }
            else if (!(range.low >= 0 && range.high >= range.low && range.high <= 1000000))
            {
                problems.push_back("loot_quality_values: " + quality + " " + what + " goes from " + std::to_string(range.low) + " to " + std::to_string(range.high));
            }
            else
            {
                tables.qualities.rows[which].values[what] = range;
            }
        });
    }

    static const std::vector<std::string>& _values()
    {
        static const std::vector<std::string> values = [] {
            std::vector<std::string> all{"weapon.damage", "weapon.power", "weapon.seconds", "armor.share", "armor.protection", "armor.encumbrance", "all.condition",
                "all.mods", "all.mod_chance"};
            for (const char* kind : {"poison", "disease", "fire"})
            {
                for (const char* value : {"weight", "strength", "seconds", "total", "potency", "uses"})
                {
                    all.push_back(std::string(kind) + "." + value);
                }
            }
            return all;
        }();
        return values;
    }

    void _mods(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        // Its line in the examine window is an attribute, and what it does goes by the skill mod's number.
        eachRow(mDatabase, "SELECT m.skillmod_name, m.weight, a.id IS NOT NULL AND s.skillmod_id IS NOT NULL FROM " + mDb + "loot_mods m"
            " LEFT JOIN " + mDb + "attributes a ON (a.name = CONCAT('" + common::kModLine + "', m.skillmod_name) AND a.internal = 0)"
            " LEFT JOIN " + mDb + "skillmods s ON (s.skillmod_name = m.skillmod_name) ORDER BY m.skillmod_name", [&] (sql::ResultSet& row) {
                const std::string mod = row.getString(1).c_str();
                if (row.getInt(3))
                {
                    tables.mods.mods.emplace_back(mod, row.getUInt(2));
                }
                else
                {
                    problems.push_back("loot_mods: there is no skill mod " + mod + ", or no attribute " + common::kModLine + mod);
                }
            });
        eachRow(mDatabase, "SELECT level, highest FROM " + mDb + "loot_mod_values", [&] (sql::ResultSet& row) {
            tables.mods.highest[row.getInt(1)] = static_cast<double>(row.getDouble(2));
        });
    }

    void _attachments(common::LootTables& tables) const
    {
        eachRow(mDatabase, "SELECT npc_match, social_group, factor FROM " + mDb + "loot_attachments ORDER BY id", [&] (sql::ResultSet& row) {
            tables.attachments.push_back(common::LootAttachments{row.getString(1).c_str(), row.getString(2).c_str(), static_cast<double>(row.getDouble(3))});
        });
        eachRow(mDatabase, "SELECT DISTINCT attachment_type FROM " + mDb + "attachment_fits", [&] (sql::ResultSet& row) {
            tables.attachmentTypes.insert(row.getUInt(1));
        });
    }

    // What the weapons, the armor and the clothes of the pools are before anything is rolled on them.
    void _standards(common::LootTables& tables, std::vector<std::string>& problems) const
    {
        std::string types;
        for (const auto& pool : tables.pools)
        {
            for (const common::LootItem& item : pool.second)
            {
                // the families of clothes, armor among them, and of weapons
                if ((item.family == 7 || item.family == 10) && tables.standards.emplace(item.type, common::LootStandard()).second)
                {
                    tables.standards[item.type].weapon = item.family == 10;
                    types += (types.empty() ? "" : ",") + std::to_string(item.type);
                }
            }
        }
        if (types.empty())
        {
            return;
        }
        eachRow(mDatabase, "SELECT d.item_type_id, a.name, d.attribute_value FROM " + mDb + "item_family_attribute_defaults d"
            " INNER JOIN " + mDb + "attributes a ON (a.id = d.attribute_id AND a.internal = 0)"
            " WHERE d.item_type_id IN (" + types + ") ORDER BY d.item_type_id, d.attribute_order", [&] (sql::ResultSet& row) {
                tables.standards[row.getUInt(1)].values.emplace_back(row.getString(2).c_str(), row.getString(3).c_str());
            });
        eachRow(mDatabase, "SELECT id FROM " + mDb + "item_types WHERE container > 0 AND id IN (" + types + ")", [&] (sql::ResultSet& row) {
            tables.standards[row.getUInt(1)].bag = true;
        });
        // The client's names in plain English, which only the dealers' list has.
        if (_there("junk_items", "name"))
        {
            eachRow(mDatabase, "SELECT item_type_id, name FROM " + mDb + "junk_items WHERE item_type_id IN (" + types + ")", [&] (sql::ResultSet& row) {
                tables.standards[row.getUInt(1)].name = row.getString(2).c_str();
            });
        }
        for (const auto& standard : tables.standards)
        {
            if (standard.second.name.empty() && (common::LootQualities::hasQuality(standard.second) || tables.canHaveMods(standard.first)))
            {
                problems.push_back("junk_items: no name for item type " + std::to_string(standard.first) + ", which an exceptional one needs");
            }
        }
        // The crafted pieces' encumbrance, from their schematics.
        eachRow(mDatabase, "SELECT s.item_type, a.name, MIN(l.attribute_min), MAX(l.attribute_max) FROM " + mDb + "draft_schematic_item_link s"
            " INNER JOIN " + mDb + "schem_crc c ON (c.crc = s.schematic_id)"
            " INNER JOIN " + mDb + "draft_schematics d ON (d.object_string = c.object_string)"
            " INNER JOIN " + mDb + "draft_craft_batches b ON (b.id = d.weightsbatch_id)"
            " INNER JOIN " + mDb + "draft_craft_item_attribute_link l ON (l.list_id = b.list_id)"
            " INNER JOIN " + mDb + "attributes a ON (a.id = l.item_attribute AND a.name IN ('armor_health_encumbrance', 'armor_action_encumbrance', 'armor_mind_encumbrance'))"
            " WHERE s.item_type IN (" + types + ") GROUP BY s.item_type, a.name", [&] (sql::ResultSet& row) {
                const common::LootRange range{static_cast<double>(row.getDouble(3)), static_cast<double>(row.getDouble(4))};
                if (range.high > 0 && range.low <= range.high)
                {
                    tables.standards[row.getUInt(1)].encumbrance["cat_armor_encumbrance." + std::string(row.getString(2).c_str())] = range;
                }
            });
        if (!_there("loot_weapon_lasting", "kind"))
        {
            return;
        }
        eachRow(mDatabase, "SELECT item_type_id, kind, bar, strength, seconds, potency_low, potency_high, uses_low, uses_high FROM " + mDb
            + "loot_weapon_lasting ORDER BY item_type_id, kind", [&] (sql::ResultSet& row) {
                const int kind = common::PlaceOf(common::LastingKindNames(), row.getString(2).c_str());
                const int bar = common::PlaceOf(common::BarNames(), row.getString(3).c_str());
                common::LootWeaponLasting lasting;
                lasting.strength = row.getInt(4);
                lasting.seconds = row.getInt(5);
                lasting.potency = common::LootRange{static_cast<double>(row.getDouble(6)), static_cast<double>(row.getDouble(7))};
                lasting.uses = common::LootRange{static_cast<double>(row.getDouble(8)), static_cast<double>(row.getDouble(9))};
                const auto standard = tables.standards.find(row.getUInt(1));
                if (standard == tables.standards.end())
                {
                    return;		// it drops nowhere
                }
                if (!standard->second.weapon || kind < 1 || bar < 0 || lasting.strength < 1 || lasting.seconds < 1 || lasting.uses.low < 1
                    || lasting.uses.high < lasting.uses.low || lasting.potency.high < lasting.potency.low)
                {
                    problems.push_back("loot_weapon_lasting: item type " + std::to_string(row.getUInt(1)) + " can't cause this " + std::string(row.getString(2).c_str()));
                    return;
                }
                lasting.kind = static_cast<common::LastingKind>(kind);
                lasting.bar = static_cast<uint8_t>(bar);
                standard->second.lastings.push_back(lasting);
            });
    }

    Database*	mDatabase;
    std::string	mDb;
};

//=============================================================================

#endif
