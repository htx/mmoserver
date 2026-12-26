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

/*
What the loot tables give (docs/LOOT.md): kills creatures with the rules and the tables of the zone, many times, and counts.

    loot_odds                                  a humanoid without a group in each level band
    loot_odds meatlump_buffoon                 a template, by its name key; '%rancor%' for several
    loot_odds --Check=1 '%'                    also compares with what the tables say; ends with 1 if something is off

Reads the database's address from config/general.cfg, as the servers do, so it is started where they are.
*/

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <exception>
#include <iostream>
#include <map>
#include <string>
#include <vector>

#include "Common/LootRules.h"
#include "Common/Server.h"
#include "DatabaseManager/DatabaseManager.h"
#include "DatabaseManager/EachRow.h"
#include "ZoneServer/LootLoader.h"

namespace po = boost::program_options;

class LootOdds : public common::BaseServer
{
public:
    LootOdds(int argc, char* argv[])
        : mFailures(0)
    {
        configuration_options_description_.add_options()
        ("Npc", po::value<std::string>()->default_value(""), "Name key of a template, or a LIKE pattern on it; empty: one of each level band.")
        ("Kills", po::value<uint32_t>()->default_value(100000), "How often each one is killed.")
        ("Seed", po::value<uint64_t>()->default_value(1), "The dice; the same seed gives the same numbers.")
        ("Check", po::value<bool>()->default_value(false), "Compare with what the tables say.");

        // The template may stand alone.
        std::vector<std::string> words(argv, argv + argc);
        for (size_t i = 1; i < words.size(); ++i)
        {
            if (words[i][0] != '-' && (words[i - 1][0] != '-' || words[i - 1].find('=') != std::string::npos))
            {
                words[i] = "--Npc=" + words[i];
            }
        }
        std::vector<char*> arguments;
        for (std::string& word : words)
        {
            arguments.push_back(&word[0]);
        }
        LoadOptions_(static_cast<uint32_t>(arguments.size()), arguments.data(), {"config/general.cfg"});
    }

    void Process()
    {
        const auto text = [this] (const char* name) { return configuration_variables_map_[name].as<std::string>(); };
        DatabaseManager manager(DatabaseConfig(1, 1, text("DBGlobalSchema"), text("DBGalaxySchema"), text("DBConfigSchema")));
        Database* database = manager.connect(DBTYPE_MYSQL, text("DBServer"), configuration_variables_map_["DBPort"].as<uint16_t>(),
            text("DBUser"), text("DBPass"), text("DBName"));

        double share = 50, range = 200;
        std::vector<std::string> problems;
        const common::LootTables tables = LootLoader(database).load(share, range, problems);
        for (const std::string& problem : problems)
        {
            std::cout << "left out: " << problem << std::endl;
        }
        const std::string db = std::string(database->galaxy()) + ".";
        std::map<uint32_t, double> prices;
        eachRow(database, "SELECT item_type_id, price FROM " + db + "junk_items", [&prices] (sql::ResultSet& row) {
            prices[row.getUInt(1)] = static_cast<double>(row.getDouble(2));
        });

        const std::vector<common::LootCreature> creatures = text("Npc").empty() ? _bands(tables) : _templates(database, db, text("Npc"));
        if (creatures.empty())
        {
            std::cout << "There is no such template." << std::endl;
            ++mFailures;
        }
        for (const common::LootCreature& creature : creatures)
        {
            // Each has dice of its own, by its name and level: another template more doesn't change what the others roll.
            uint64_t seed = configuration_variables_map_["Seed"].as<uint64_t>() ^ 14695981039346656037u;
            for (const char letter : creature.name + "/" + std::to_string(creature.level))
            {
                seed = (seed ^ static_cast<unsigned char>(letter)) * 1099511628211u;
            }
            common::LootDice dice(seed);
            _kill(tables, creature, prices, dice);
        }
    }

    int failures() const
    {
        return mFailures;
    }

private:
    // One in the middle of each band.
    static std::vector<common::LootCreature> _bands(const common::LootTables& tables)
    {
        std::vector<common::LootCreature> creatures;
        for (size_t i = 0; i < tables.bands.size(); ++i)
        {
            const int32_t from = tables.bands[i].levelFrom;
            const int32_t next = i + 1 < tables.bands.size() ? tables.bands[i + 1].levelFrom : from + 60;
            common::LootCreature creature;
            creature.name = "level " + std::to_string((from + next) / 2);
            creature.humanoid = true;
            common::SetLootLevels(creature, (from + next) / 2, -1, -1);
            creatures.push_back(creature);
        }
        return creatures;
    }

    static std::vector<common::LootCreature> _templates(Database* database, const std::string& db, const std::string& pattern)
    {
        const auto attribute = [] (const std::string& name) { return ", MAX(IF(a.name = '" + name + "', v.value, NULL))"; };
        std::vector<common::LootCreature> creatures;
        eachRow(database, "SELECT n.stf_variable_id, n.level" + attribute("creature_social_group") + attribute("creature_humanoid")
            + attribute("creature_loot_level") + attribute("creature_credits_level") + " FROM " + db + "non_persistent_npcs n"
            " LEFT JOIN " + db + "non_persistent_npc_attributes v ON (v.npc_id = n.id)"
            " LEFT JOIN " + db + "attributes a ON (a.id = v.attribute_id AND a.name IN ('creature_social_group', 'creature_humanoid', 'creature_loot_level', 'creature_credits_level'))"
            " WHERE n.family = 8 GROUP BY n.id ORDER BY n.stf_variable_id, n.id", [&] (sql::ResultSet& row) {
                common::LootCreature creature;
                creature.name = row.getString(1).c_str();
                creature.group = row.getString(3).c_str();
                creature.humanoid = !row.isNull(4) && row.getString(4) != "0";
                common::SetLootLevels(creature, row.getInt(2), row.isNull(5) ? -1 : std::stoi(row.getString(5).c_str()),
                    row.isNull(6) ? -1 : std::stoi(row.getString(6).c_str()));
                if (common::LikeLootName(pattern.c_str(), creature.name.c_str()))
                {
                    creatures.push_back(creature);
                }
            });
        return creatures;
    }

    typedef std::array<double, common::kLootQualities> Qualities;

    // How many things of each pool the tables promise for a kill, how many weapons and pieces of armor of each quality, and how
    // many things with skill mods, attachments left out.
    static std::map<std::string, double> _promised(const common::LootTables& tables, const common::LootCreature& creature, Qualities& qualities, double& modded)
    {
        std::map<std::string, double> promised;
        const auto add = [&] (const std::string& pool, double rate, const common::LootRule* rule) {
            promised[pool] += rate;
            const auto items = tables.pools.find(pool);
            double all = 0, good = 0, mods = 0;
            for (size_t i = 0; items != tables.pools.end() && i < items->second.size(); ++i)
            {
                const common::LootItem& item = items->second[i];
                all += item.weight;
                good += tables.hasQuality(item.type) ? item.weight : 0;
                mods += tables.canHaveMods(item.type) ? item.weight : 0;
            }
            if (good + mods <= 0)
            {
                return;
            }
            const common::LootQualityChances chances = tables.qualityChances(creature, rule);
            const double each[] = {0, chances.better, chances.exceptional, chances.legendary};
            const bool always = rule && rule->mods && mods > 0;
            double left = 1, with = 0;
            for (size_t i = 1; i < qualities.size(); ++i)
            {
                const common::LootQualityRow& row = tables.qualities.rows[i];
                const double chance = row.enabled ? each[i] : 0;
                qualities[i] += rate * good / all * chance;
                left -= chance;
                with += row.enabled && row.range("all.mods") && row.range("all.mod_chance") ? chance * row.range("all.mod_chance")->high / 100 : 0;
            }
            // each of its things has a skill mod, and none is ordinary then
            qualities[always && tables.qualities.rows[1].enabled ? 1 : 0] += rate * good / all * left;
            modded += rate * mods / all * (always ? 1 : with);
        };
        if (!creature.level)
        {
            return promised;
        }
        const common::LootBand* band = creature.humanoid ? tables.band(creature.level) : nullptr;
        double all = 0;
        for (size_t i = 0; band && i < band->shares.size(); ++i)
        {
            all += band->shares[i].second;
        }
        // its own list stands in for the pool
        const auto addOwn = [&] (const std::string& pool, double rate, const common::LootRule* rule) {
            const common::LootGroupPool* own = tables.groupPool(pool, creature);
            const double share = own ? std::min(own->share, 1.0) : 0;
            add(pool, rate * (1 - share), rule);
            if (own)
            {
                add(own->pool, rate * share, rule);
            }
        };
        for (size_t i = 0; all > 0 && i < band->shares.size(); ++i)
        {
            addOwn(band->shares[i].first, std::min(band->chance * tables.itemsFactor, 1.0) * (1 + band->second) * band->shares[i].second / all, nullptr);
        }
        if (const double attachment = tables.attachmentChance(creature))
        {
            add(common::LootTables::kAttachments, attachment, nullptr);
        }
        for (const common::LootRule& rule : tables.rules)
        {
            if (creature.level >= rule.levelFrom && creature.level <= rule.levelTo && common::MatchesLoot(rule.match, rule.group, creature))
            {
                double chance = std::min(rule.chanceFirst * tables.itemsFactor, 1.0);
                for (uint32_t n = 0; n < rule.most; ++n)
                {
                    addOwn(rule.pool, chance, &rule);
                    chance *= rule.chanceMore;
                }
            }
        }
        return promised;
    }

    void _kill(const common::LootTables& tables, const common::LootCreature& creature, const std::map<uint32_t, double>& prices, common::LootDice& dice)
    {
        const uint32_t kills = std::max(configuration_variables_map_["Kills"].as<uint32_t>(), 1u);
        double credits = 0, goods = 0;
        int32_t least = 2147483647, most = 0;
        uint32_t some = 0;
        std::map<std::string, uint32_t> pools;
        std::map<std::string, double> squares;          // of how many a kill had from each pool, for their spread
        std::array<uint32_t, common::kLootQualities> qualities{}, lasting{};
        uint32_t modded = 0;
        int32_t highest = 0;
        std::map<int32_t, uint32_t> attachments;		// by their highest value
        for (uint32_t i = 0; i < kills; ++i)
        {
            const common::Loot loot = tables.roll(creature, dice);
            credits += loot.credits;
            least = std::min(least, loot.credits);
            most = std::max(most, loot.credits);
            some += !loot.items.empty();
            std::map<std::string, uint32_t> ofThis;
            for (const common::LootDrop& drop : loot.items)
            {
                ++pools[drop.pool];
                ++ofThis[drop.pool];
                const common::AttributeList values = tables.rollQuality(drop, dice).values;
                int32_t best = 0;
                for (const auto& one : values)
                {
                    best = std::max(best, common::ModOfLine(one.first).empty() ? 0 : std::atoi(one.second.c_str()));
                }
                highest = std::max(highest, best);
                if (tables.attachmentTypes.count(drop.item.type))
                {
                    ++attachments[best];
                }
                else
                {
                    modded += best > 0;
                }
                if (tables.hasQuality(drop.item.type))
                {
                    const size_t quality = static_cast<size_t>(drop.quality);
                    ++qualities[quality];
                    lasting[quality] += std::any_of(values.begin(), values.end(), [] (const auto& one) { return one.first == common::WeaponLastingKey(0, "uses"); });
                }
                const auto price = prices.find(drop.item.type);
                goods += price != prices.end() ? price->second : 0;
            }
            for (const auto& one : ofThis)
            {
                squares[one.first] += static_cast<double>(one.second) * one.second;
            }
        }
        Qualities rates{};
        double promisedMods = 0;
        const std::map<std::string, double> promised = _promised(tables, creature, rates, promisedMods);
        for (const auto& pool : promised)
        {
            pools.emplace(pool.first, 0);
        }

        const double mean = tables.creditsByLevel ? common::MeanCredits(tables.scale, creature.creditLevel) * tables.creditFactor(creature) : 22;
        std::printf("%s (%s%s), loot level %d, credits by %d\n", creature.name.c_str(), creature.group.empty() ? "no group" : creature.group.c_str(),
            creature.humanoid ? ", humanoid" : "", creature.level, creature.creditLevel);
        std::printf("  credits %.1f a kill, %d to %d; by the tables %.1f%s\n", credits / kills, least, most, mean,
            _off(mean, credits, kills, mean * mean * .2) ? "  OFF" : "");
        std::printf("  something on %.1f of 1000; goods for %.1f credits a kill at the dealers'\n", 1000.0 * some / kills, goods / kills);
        for (const auto& pool : pools)
        {
            const auto by = promised.find(pool.first);
            const double rate = by != promised.end() ? by->second : 0;
            std::printf("  %-20s %8.2f of 1000; by the tables %.2f%s\n", pool.first.c_str(), 1000.0 * pool.second / kills, 1000 * rate,
                _off(rate, pool.second, kills, std::max(rate * 1.5, squares[pool.first] / kills)) ? "  OFF" : "");
        }
        for (size_t i = 0; tables.qualities.there() && i < qualities.size(); ++i)
        {
            if (qualities[i] || rates[i] > 0)
            {
                std::printf("  %-20s %8.2f of 1000; by the tables %.4f%s; %.2f with damage over time\n", (common::LootQualityNames()[i] + " arms").c_str(),
                    1000.0 * qualities[i] / kills, 1000 * rates[i], _off(rates[i], qualities[i], kills, rates[i] * 1.5) ? "  OFF" : "",
                    1000.0 * lasting[i] / kills);
            }
        }
        if (modded || promisedMods > 0)
        {
            std::printf("  %-20s %8.2f of 1000; by the tables %.4f%s\n", "with skill mods", 1000.0 * modded / kills, 1000 * promisedMods,
                _off(promisedMods, modded, kills, promisedMods * 1.5) ? "  OFF" : "");
        }
        if (!attachments.empty())
        {
            std::string values;
            uint32_t all = 0;
            for (const auto& one : attachments)
            {
                all += one.second;
            }
            for (const auto& one : attachments)
            {
                char text[32];
                std::snprintf(text, sizeof(text), " +%d %.0f%%", one.first, 100.0 * one.second / all);
                values += text;
            }
            std::printf("  the attachments' highest skill mod:%s\n", values.c_str());
        }
        if (highest)
        {
            std::printf("  highest skill mod +%d; usually at most +%.1f at this level\n", highest, tables.mods.usual(creature.level));
        }
    }

    // More than 5 standard deviations from the mean, and 3 for what hardly ever drops. `variance`: at most, of one kill.
    bool _off(double mean, double sum, uint32_t kills, double variance)
    {
        const bool off = configuration_variables_map_["Check"].as<bool>()
            && std::fabs(sum - mean * kills) > 5 * std::sqrt(kills * variance) + 3;
        mFailures += off;
        return off;
    }

    int mFailures;
};

int main(int argc, char* argv[])
{
    try
    {
        LootOdds odds(argc, argv);
        odds.Process();
        if (odds.failures())
        {
            std::cout << odds.failures() << " not as they should be." << std::endl;
        }
        return odds.failures() ? 1 : 0;
    }
    catch (const std::exception& e)
    {
        std::cerr << e.what() << std::endl;
        return 1;
    }
}
