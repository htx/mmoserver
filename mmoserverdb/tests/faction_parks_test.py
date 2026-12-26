#!/usr/bin/env python3
"""Tests that everything of the two sides' theme parks (migrations 251 to 255) is in the database: INSERT IGNORE leaves out
a row whose number is taken, or that names something that isn't there, without a word. Reads only.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    faction_parks_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import contextlib
import io
import os
import sys

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import faction_parks_sql as parks  # noqa: E402

JOBS = "quest_jobs j INNER JOIN quest_givers g ON (g.giver_id = j.giver_id) INNER JOIN quest_series s ON (s.series = g.series AND s.series IN ('rebel_hideout', 'emperors_retreat'))"
PAY = "quest_rewards r WHERE r.quest_id BETWEEN 301 AND 388"
# What has to come out as 1. Pay: a series of 50 credits a job for the Rebels, of 75 for the Imperials, but for the givers' last ones.
QUESTIONS = {
    "48 and 38 jobs": f"SELECT GROUP_CONCAT(n ORDER BY n) = '38,48' FROM (SELECT COUNT(*) AS n FROM {JOBS} GROUP BY s.series) v",
    "people of the jobs who have a kind": f"SELECT COUNT(*) = 0 FROM {JOBS} WHERE NOT EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.id = j.target)"
                                          " OR (j.helpers > 0 AND NOT EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.id = j.helper)) OR (j.others > 0 AND NOT EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.id = j.other))",
    "their health": "SELECT COUNT(*) = 0 FROM non_persistent_npcs n WHERE n.id BETWEEN 14001 AND 14200 AND (SELECT COUNT(*) FROM non_persistent_npc_attributes a WHERE a.npc_id = n.id) < 15",
    "givers with their talk and sign": f"SELECT COUNT(DISTINCT g.giver_id) = 17 FROM {JOBS} INNER JOIN persistent_npc_attributes c ON (c.value = g.conversation_id) INNER JOIN attributes ca ON (ca.id = c.attribute_id AND ca.name = 'base_conversation')"
                                       " INNER JOIN persistent_npc_attributes q ON (q.npc_id = c.npc_id) INNER JOIN attributes qa ON (qa.id = q.attribute_id AND qa.name = 'quest_sign')"
                                       " INNER JOIN persistent_npcs n ON (n.id = c.npc_id AND n.family = 13)",
    "rewards that exist": f"SELECT COUNT(*) = 0 FROM {PAY} AND CASE r.kind WHEN 'item' THEN NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = r.item_family AND d.item_type_id = r.item_type)"
                          " WHEN 'badge' THEN NOT EXISTS (SELECT 1 FROM badges b WHERE b.name = r.what) WHEN 'faction' THEN NOT EXISTS (SELECT 1 FROM faction f WHERE f.name = r.what) ELSE 0 END",
    "things of the jobs": f"SELECT COUNT(*) = 0 FROM {JOBS} WHERE (j.brings_type AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = j.brings_family AND d.item_type_id = j.brings_type))"
                          " OR (j.carries_type AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = j.carries_family AND d.item_type_id = j.carries_type))",
    "the Rebels' credits": f"SELECT SUM(r.amount) = 39150 AND COUNT(*) = 40 FROM {PAY} AND r.quest_id < 350 AND r.kind = 'credits'",
    "the Imperials' credits": f"SELECT SUM(r.amount) = 39600 AND COUNT(*) = 32 FROM {PAY} AND r.quest_id > 350 AND r.kind = 'credits'",
    "standing": f"SELECT SUM(IF(r.what = 'rebel', r.amount, 0)) = 1700 AND SUM(IF(r.what = 'imperial', r.amount, 0)) = 1625 FROM {PAY} AND r.kind = 'faction'",
    "a badge each": f"SELECT COUNT(*) = 2 FROM {PAY} AND r.kind = 'badge' AND r.quest_id IN (348, 388)",
    "helmet and suit as one": f"SELECT COUNT(*) = 4 AND COUNT(DISTINCT r.bundle) = 2 AND COUNT(DISTINCT r.one_of) = 1 FROM {PAY} AND r.quest_id = 370 AND r.kind = 'item'",
    "pages without a gap": "SELECT COUNT(*) = 0 FROM (SELECT conversation_id, MAX(page) AS last, COUNT(*) AS n FROM conversation_pages WHERE conversation_id BETWEEN 301 AND 328 GROUP BY 1) v WHERE last != n",
    "answers that lead somewhere": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
                                   " WHERE p.conversation_id BETWEEN 301 AND 328 AND p.option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)",
    "doors of rooms that exist": "SELECT COUNT(*) = 0 FROM quest_series_rooms r WHERE NOT EXISTS (SELECT 1 FROM cells c WHERE c.id = r.cell_id)",
    "things that only members may wear": "SELECT COUNT(*) = 25 AND SUM(w.status = 'special_forces') = 7 AND SUM(w.stays_on) = 1 FROM wear_rules w INNER JOIN item_types t ON (t.id = w.item_type)"
                                         " WHERE t.stf_name REGEXP 'armor_(stormtrooper|marine)|_quest$|hat_imp_s01'",
    "pilots' doors": "SELECT COUNT(*) = 4 FROM quest_series_rooms r INNER JOIN skills s ON (s.skill_name = r.skill) WHERE r.series = 'emperors_retreat'",
    "the ruins' doors": "SELECT COUNT(*) = 2 FROM quest_series_rooms r INNER JOIN cells c ON (c.id = r.cell_id) WHERE c.parent_id = 6555558 AND r.members_only = 1 AND r.outside = 1",
    "guards": "SELECT COUNT(*) = 12 FROM lairs l INNER JOIN creature_groups g ON (g.creature_group_id = l.creature_group) INNER JOIN non_persistent_npcs n ON (n.id = g.creature_id) WHERE l.id BETWEEN 9001 AND 9200",
    "the script on their planets": "SELECT COUNT(*) = 6 FROM config_zone_scripts WHERE file = 'script/quests/jobs.cs' AND planet_id IN (0, 1, 4, 5, 8, 9)",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()

    with contextlib.redirect_stdout(io.StringIO()):
        parks.things()
        parks.write(parks.REBELS)
        parks.write(parks.IMPERIALS)
        parks.wear()
        parks.doors()
    db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh").cursor()
    missing, rows = [], 0

    def there(sql):
        db.execute(sql)
        return bool(db.fetchone()[0])

    for table, columns, written in parks.WRITTEN:
        names = [c.strip() for c in columns.split(",")]
        for row in written:
            rows += 1
            # a decimal isn't kept to the last digit
            same = " AND ".join(f"`{name}` <=> {value}" for name, value in zip(names, row) if not isinstance(value, float))
            if not there(f"SELECT COUNT(*) FROM {table} WHERE {same}"):
                missing.append(f"{table}: {row}")
    for table, key, written in parks.ATTRIBUTES:
        for owner, name, value in written:
            rows += 1
            column = "attribute_value" if table == "item_family_attribute_defaults" else "value"
            if not there(f"SELECT COUNT(*) FROM {table} v INNER JOIN attributes a ON (a.id = v.attribute_id)"
                         f" WHERE v.{key} = {owner} AND a.name = {parks.q(name)} AND v.{column} = {parks.q(value)}"):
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
