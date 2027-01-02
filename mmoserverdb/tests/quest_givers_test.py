#!/usr/bin/env python3
"""Tests that everything of the people who hand out jobs (migrations 256 to 265, docs/GIVERS.md) is in the database: INSERT
IGNORE leaves out a row whose number is taken, or that names something that isn't there, without a word. Reads only.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    quest_givers_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import contextlib
import io
import os
import sys

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import quest_givers_sql as givers  # noqa: E402

# The longer stories (from 1900 on) are journal_test.py's.
JOBS = "quest_jobs j INNER JOIN quest_givers g ON (g.giver_id = j.giver_id) INNER JOIN quest_series s ON (s.series = g.series AND s.single = 1 AND g.giver_id < 1900)"
NPC = "(SELECT v.npc_id FROM persistent_npc_attributes v INNER JOIN attributes t ON (t.id = v.attribute_id AND t.name = 'base_conversation') WHERE v.value = g.conversation_id)"
THING = "EXISTS (SELECT 1 FROM item_family_attribute_defaults d INNER JOIN item_types i ON (i.id = d.item_type_id) WHERE d.family_id = {0} AND d.item_type_id = {1})"
OWN = "conversation_id BETWEEN 1000 AND 1999"
BUILT, OF_JOBS = len(givers.BUILT), len(givers.JOBS)
# Jobs for which nobody says that they pay anything: Kirkin Liawoon's two, Singular Nak's, Charal's, Baritha's last and Luthik Uwyr's first two.
UNPAID = sum(1 for j in givers.JOBS if not (j["credits"] or j["standing"] or j["things"]))
# What has to come out as 1.
QUESTIONS = {
    "all givers, one series each": f"SELECT COUNT(*) = {BUILT} AND COUNT(DISTINCT g.series) = {BUILT} FROM quest_givers g INNER JOIN quest_series s ON (s.series = g.series AND s.single = 1 AND g.giver_id < 1900)",
    "all jobs": f"SELECT COUNT(*) = {OF_JOBS} FROM {JOBS}",
    "no gap in the numbers of anybody's jobs": f"SELECT COUNT(*) = 0 FROM (SELECT MAX(j.number) AS last, COUNT(*) AS n FROM {JOBS} GROUP BY g.giver_id) v WHERE last != n",
    "givers who stand on their planet, with their talk and sign": f"SELECT COUNT(*) = {BUILT} FROM quest_givers g INNER JOIN quest_series s ON (s.series = g.series AND s.single = 1 AND g.giver_id < 1900) INNER JOIN persistent_npcs n ON (n.id = {NPC} AND n.family = 13 AND n.planet_id = s.planet_id)"
                                                                  " WHERE EXISTS (SELECT 1 FROM persistent_npc_attributes q INNER JOIN attributes a ON (a.id = q.attribute_id AND a.name = 'quest_sign') WHERE q.npc_id = n.id)",
    "givers in the open who stand where their jobs begin": f"SELECT COUNT(*) = 0 FROM quest_givers g INNER JOIN quest_series s ON (s.series = g.series AND s.single = 1 AND g.giver_id < 1900) INNER JOIN persistent_npcs n ON (n.id = {NPC})"
                                                           " WHERE n.parentId = 0 AND s.building_id = n.id AND ABS(n.x - s.x) + ABS(n.z - s.z) > 1",
    "Lorne Prestar in his own town, and the herald where he stood": "SELECT COUNT(*) = 2 FROM persistent_npcs WHERE (id = 47513076395 AND ABS(x - 3827) + ABS(z - 2368) < 1) OR (id = 47513140001 AND family = 13)",
    "what a herald needs": "SELECT COUNT(*) = 1 FROM heralds h INNER JOIN quest_definitions q ON (q.name = h.quest AND q.repeatable) INNER JOIN conversation_pages p ON (p.conversation_id = h.conversation AND p.page = 7)",
    "nobody twice": "SELECT COUNT(*) = 0 FROM persistent_npcs n INNER JOIN persistent_npcs m ON (m.id > n.id AND m.planet_id = n.planet_id AND m.firstName = n.firstName AND m.lastName <=> n.lastName) WHERE n.firstName != '' AND m.id BETWEEN 47513100001 AND 47513199999",
    "one record keeper on a planet": "SELECT SUM(firstName LIKE '%Ogo%' OR lastName LIKE '%Ogo%') = 1 AND SUM(firstName LIKE '%Nilsson%' OR lastName LIKE '%Nilsson%') = 1 FROM persistent_npcs",
    "rooms of theirs that exist": "SELECT COUNT(*) = 0 FROM persistent_npcs n WHERE n.id BETWEEN 47513100001 AND 47513199999 AND n.parentId AND NOT EXISTS (SELECT 1 FROM cells c INNER JOIN buildings b ON (b.id = c.parent_id AND b.planet_id = n.planet_id) WHERE c.id = n.parentId)",
    "where whoever comes along has arrived": f"SELECT COUNT(*) = 0 FROM {JOBS} WHERE NOT EXISTS (SELECT 1 FROM buildings b WHERE b.id = s.building_id AND b.planet_id = s.planet_id) AND NOT EXISTS (SELECT 1 FROM persistent_npcs n WHERE n.id = s.building_id AND n.planet_id = s.planet_id AND n.parentId = 0)",
    "people of the jobs who have a kind": f"SELECT COUNT(*) = 0 FROM {JOBS} WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.id = j.target)"
                                          " OR (j.helpers > 0 AND NOT EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.id = j.helper)) OR (j.others > 0 AND NOT EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.id = j.other))",
    "their health": "SELECT COUNT(*) = 0 FROM non_persistent_npcs n WHERE n.id BETWEEN 19501 AND 22999 AND (SELECT COUNT(*) FROM non_persistent_npc_attributes a WHERE a.npc_id = n.id) < 15",
    "things of the jobs": f"SELECT COUNT(*) = 0 FROM {JOBS} WHERE (j.brings_type AND NOT {THING.format('j.brings_family', 'j.brings_type')}) OR (j.carries_type AND NOT {THING.format('j.carries_family', 'j.carries_type')})",
    "rewards that exist": f"SELECT COUNT(*) = 0 FROM quest_rewards r WHERE r.quest_id BETWEEN 10001 AND 11899 AND CASE r.kind WHEN 'item' THEN NOT {THING.format('r.item_family', 'r.item_type')}"
                          " WHEN 'faction' THEN NOT EXISTS (SELECT 1 FROM faction f WHERE f.name = r.what) WHEN 'credits' THEN r.amount < 1 ELSE 1 END",
    "pay for all but those of whom none is known": f"SELECT COUNT(*) = {UNPAID} FROM {JOBS} WHERE NOT EXISTS (SELECT 1 FROM quest_rewards r WHERE r.quest_id = j.quest_id)",
    "series before others that exist": "SELECT COUNT(*) = 0 FROM quest_series s WHERE s.needs != '' AND NOT EXISTS (SELECT 1 FROM quest_series b WHERE b.series = s.needs)",
    "pages without a gap": f"SELECT COUNT(*) = 0 FROM (SELECT conversation_id, MAX(page) AS last, COUNT(*) AS n FROM conversation_pages WHERE {OWN} GROUP BY 1) v WHERE last != n",
    "answers that lead somewhere": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
                                   " WHERE p.conversation_id BETWEEN 1000 AND 1999 AND p.option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)",
    "pages that have the answers they name": f"SELECT COUNT(*) = 0 FROM conversation_pages p WHERE p.{OWN} AND p.option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_option_batches b WHERE b.id = p.option_batch)",
    "the theme parks work for others too": "SELECT COUNT(*) = 3 FROM quest_series WHERE series IN ('jabba', 'rebel_hideout', 'emperors_retreat') AND single = 0 AND needs = '' AND nearest = 850 AND furthest = 1250",
    "the script on the ten planets": "SELECT COUNT(*) = 10 FROM config_zone_scripts WHERE file = 'script/quests/jobs.cs' AND planet_id < 10",
    "the two record keepers": "SELECT COUNT(DISTINCT s.keeper_quest) = 2 FROM quest_series s INNER JOIN quest_definitions q ON (q.name = s.keeper_quest) WHERE EXISTS (SELECT 1 FROM conversation_pages p WHERE p.conversation_id = s.keeper_conversation AND p.page = s.keeper_over)",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()

    with contextlib.redirect_stdout(io.StringIO()):
        givers.general()
        for planet in givers.PLANETS:
            givers.write(planet)
    db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh").cursor()
    missing, rows = [], 0

    def there(sql):
        db.execute(sql)
        return bool(db.fetchone()[0])

    for table, columns, written in givers.WRITTEN:
        names = [c.strip() for c in columns.split(",")]
        for row in written:
            rows += 1
            # a decimal isn't kept to the last digit
            same = " AND ".join(f"`{name}` <=> {value}" for name, value in zip(names, row) if not isinstance(value, float))
            if not there(f"SELECT COUNT(*) FROM {table} WHERE {same}"):
                missing.append(f"{table}: {row}")
    for table, key, written in givers.ATTRIBUTES:
        for owner, name, value in written:
            rows += 1
            column = "attribute_value" if table == "item_family_attribute_defaults" else "value"
            if not there(f"SELECT COUNT(*) FROM {table} v INNER JOIN attributes a ON (a.id = v.attribute_id)"
                         f" WHERE v.{key} = {owner} AND a.name = {givers.q(name)} AND v.{column} = {givers.q(value)}"):
                missing.append(f"{table}: {owner} {name} {value}")
    for what, question in QUESTIONS.items():
        rows += 1
        if not there(question):
            missing.append(what)

    for line in missing[:20]:
        print("missing:", line)
    print(f"{rows} rows, {len(missing)} missing")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
