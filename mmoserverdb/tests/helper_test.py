#!/usr/bin/env python3
"""Tests what the newcomer's helper droid (migration 396, docs/HELPER_DROID.md) needs of the database: the rewards that go to the bank and the resources (sf_QuestStep), once and wholly or
not at all, also with many connections at once; the paper that becomes a vehicle (sf_RentalCreate); and that its tasks and gifts are all there.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    helper_test.py --port 3310

Makes characters and two resources of its own; what it made is gone at the end. Needs PyMySQL (as the portal does).
"""
import argparse
import json
import os
import sys
import threading

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import helper_droid_sql as helper  # noqa: E402

PEOPLE = [987654322000 + 10 * n for n in range(16)]   # no characters have these numbers
WHO = PEOPLE[0]
ORGANIC, INORGANIC, HERE = 987654322900, 987654322901, 5
TASKS, GIFTS = helper.FIRST_QUEST, helper.FIRST_GIFT
VEHICLE = helper.FIRST_ITEM + 2

QUESTIONS = {
    "six professions, as many steps as the client has texts": "SELECT COUNT(DISTINCT quest_id) = 6 FROM quest_rewards WHERE quest_id BETWEEN %d AND %d" % (TASKS, TASKS + 5),
    "the gifts": "SELECT COUNT(DISTINCT quest_id) = %d FROM quest_rewards WHERE quest_id BETWEEN %d AND %d" % (len(helper.GIFTS), GIFTS, GIFTS + len(helper.GIFTS) - 1),
    "each once in a life": "SELECT COUNT(*) = %d FROM quest_definitions WHERE quest_id BETWEEN %d AND %d AND repeatable = 0" % (6 + len(helper.GIFTS), TASKS, GIFTS + len(helper.GIFTS) - 1),
    "the last task brings 100 or 1,500": "SELECT COUNT(*) = 6 FROM (SELECT quest_id, step, GROUP_CONCAT(amount ORDER BY amount) a FROM quest_rewards WHERE quest_id BETWEEN %d AND %d AND kind = 'bank'"
                                         " GROUP BY quest_id, step) r WHERE a = '100,1500'" % (TASKS, TASKS + 5),
    "everything given exists": "SELECT COUNT(*) = 0 FROM quest_rewards r WHERE r.quest_id BETWEEN %d AND %d AND ((r.kind = 'item' AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults i WHERE"
                               " i.family_id = r.item_family AND i.item_type_id = r.item_type)) OR (r.kind = 'experience' AND NOT EXISTS (SELECT 1 FROM xp_types x WHERE x.xp_type = r.what)) OR (r.kind = 'resource'"
                               " AND NOT EXISTS (SELECT 1 FROM resource_categories c WHERE c.typename = r.what)))" % (TASKS, GIFTS + len(helper.GIFTS) - 1),
    "nobody can give the papers away": "SELECT COUNT(*) = 3 FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'no_trade') WHERE d.family_id = 9 AND d.item_type_id"
                                       " BETWEEN %d AND %d" % (helper.FIRST_ITEM, helper.FIRST_ITEM + 2),
    "its numbers": "SELECT COUNT(*) = %d FROM helper_settings WHERE value > 0" % len(helper.SETTINGS),
    "it is on every planet, not in the tutorial": "SELECT COUNT(*) >= 10 AND SUM(planet_id = 41) = 0 FROM config_zone_scripts WHERE file = 'script/quests/helper/helper.cs'",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()

    def connect():
        return pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh", autocommit=True)

    connection = connect()
    failed = [0, 0]

    def ask(sql, *values, by=connection):
        with by.cursor() as cursor:
            cursor.execute(sql, values)
            row = cursor.fetchone()
            return row[0] if row else None

    def check(what, right):
        failed[0] += 1
        failed[1] += not right
        print(("ok    " if right else "WRONG ") + what)

    def at_once(calls):
        """Each from a connection of its own; what they answer, None for one that failed."""
        got = []
        ready = threading.Barrier(len(calls))

        def one(sql, values):
            mine = connect()
            ready.wait()
            try:
                got.append(ask(sql, *values, by=mine))
            except pymysql.MySQLError:
                got.append(None)
            mine.close()

        threads = [threading.Thread(target=one, args=call) for call in calls]
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
        return got

    people = ", ".join(map(str, PEOPLE))
    inventories = ", ".join(str(p + 1) for p in PEOPLE)
    datapads = ", ".join(str(p + 3) for p in PEOPLE)

    def clean():
        ask(f"DELETE FROM character_quest_counts WHERE character_id IN ({people})")
        ask(f"DELETE FROM character_quests WHERE character_id IN ({people})")
        ask(f"DELETE FROM character_xp WHERE character_id IN ({people})")
        ask(f"DELETE a FROM item_attributes a INNER JOIN items i ON (i.id = a.item_id) WHERE i.parent_id IN ({inventories})")
        ask(f"DELETE FROM items WHERE parent_id IN ({inventories})")
        ask(f"DELETE a FROM object_attributes a INNER JOIN resource_containers c ON (c.id = a.object_id) WHERE c.parent_id IN ({inventories})")
        ask(f"DELETE FROM resource_containers WHERE parent_id IN ({inventories})")
        ask(f"DELETE a FROM vehicle_attributes a INNER JOIN vehicles v ON (v.id = a.vehicles_id) WHERE v.parent IN ({datapads})")
        ask(f"DELETE FROM vehicles WHERE parent IN ({datapads})")
        ask(f"DELETE FROM inventories WHERE id IN ({inventories})")
        ask(f"DELETE FROM banks WHERE id IN ({', '.join(str(p + 4) for p in PEOPLE)})")
        ask(f"DELETE FROM characters WHERE id IN ({people})")
        ask("DELETE FROM resources_spawn_config WHERE resource_id IN (%s, %s)", ORGANIC, INORGANIC)
        ask("DELETE FROM resources WHERE id IN (%s, %s)", ORGANIC, INORGANIC)

    def bank(who=WHO):
        return ask("SELECT credits FROM banks WHERE id = %s + 4", who)

    def step(who, quest, at, to, rewards, state="active"):
        return "SELECT sf_QuestStep(%s, %s, 1, %s, %s, %s, 0, %s)", (who, quest, at, state, to, json.dumps(rewards))

    for what, sql in QUESTIONS.items():
        check(what, bool(ask(sql)))
    clean()
    others = ask("SELECT GROUP_CONCAT(id) FROM resources WHERE active = 1")
    try:
        ask("SET foreign_key_checks = 0")
        for who in PEOPLE:
            ask("INSERT INTO characters (id, planet_id, parent_id, x, y, z) VALUES (%s, 5, 0, 1, 2, 3)", who)
            ask("INSERT INTO inventories (id, credits) VALUES (%s + 1, 50)", who)
            ask("INSERT INTO banks (id, credits, planet_id) VALUES (%s + 4, 1000, -1)", who)
        categories = {name: ask("SELECT id FROM resource_categories WHERE typename = %s", name) for name in ("organic", "inorganic")}
        for resource, name, kind in ((ORGANIC, "Testorga", "hide"), (INORGANIC, "Testinor", "ore")):
            ask("INSERT INTO resources (id, name, type_id, active) SELECT %s, %s, t.id, 1 FROM resource_template t WHERE t.category_id IN (WITH RECURSIVE u (id) AS (SELECT id FROM resource_categories"
                " WHERE typename = %s UNION SELECT c.id FROM resource_categories c INNER JOIN u ON (c.parent_id = u.id)) SELECT id FROM u) LIMIT 1", resource, name, kind)
            ask("INSERT INTO resources_spawn_config (resource_id, planet_id) VALUES (%s, %s)", resource, HERE)
        # only these two are there now
        ask("UPDATE resources SET active = 0 WHERE id NOT IN (%s, %s)", ORGANIC, INORGANIC)

        ask("SELECT sf_QuestStart(%s, %s, 2)", WHO, TASKS)
        task = [{"kind": "bank", "amount": 100}, {"kind": "experience", "id": ask("SELECT id FROM xp_types WHERE xp_type = 'medical'"), "amount": 60}]
        got = at_once([step(WHO, TASKS, 2, 3, task)] * 16)
        check("the same task done sixteen times at once is paid once", sorted(map(str, got)) == ["-2"] * 15 + ["1"] and bank() == 1100)
        check("with its experience", ask("SELECT SUM(value) FROM character_xp WHERE character_id = %s", WHO) == 60)
        check("the cash stays as it was", ask("SELECT credits FROM inventories WHERE id = %s + 1", WHO) == 50)
        ask("UPDATE banks SET credits = 2147483600 WHERE id = %s + 4", WHO)
        ask(*(lambda c: (c[0], *c[1]))(step(WHO, TASKS, 3, 4, task)))
        check("a full bank takes what fits", bank() == 2147483647)

        gift = [{"kind": "resource", "id": categories["organic"], "family": HERE, "amount": 8}, {"kind": "resource", "id": categories["inorganic"], "family": HERE, "amount": 8}]
        calls = []
        for who in PEOPLE:
            ask("SELECT sf_QuestStart(%s, %s, 1)", who, GIFTS + 10)
            calls += [step(who, GIFTS + 10, 1, 1, gift, "done")] * 3
        got = at_once(calls)
        check("resources for sixteen, asked for three times each", sum(a is not None and a.startswith("1 r") for a in got) == 16)
        check("two of each, eight units", ask(f"SELECT COUNT(*) = 32 AND MIN(amount) = 8 AND MAX(amount) = 8 AND SUM(resource_id = %s) = 16 FROM resource_containers WHERE parent_id IN ({inventories})", ORGANIC) == 1)
        answer = next(a for a in got if a and a.startswith("1 r"))
        check("it says which they are", ask("SELECT COUNT(*) FROM resource_containers WHERE id IN (%s, %s)", *[part[1:] for part in answer.split()[1:]]) == 2)

        # nothing of this kind anywhere
        ask("UPDATE resources SET active = 0 WHERE id = %s", INORGANIC)
        ask("UPDATE character_quests SET state = 'active', times_done = 0, paid_step = 0 WHERE character_id = %s AND quest_id = %s", PEOPLE[1], GIFTS + 10)
        before = bank(PEOPLE[1])
        try:
            call = step(PEOPLE[1], GIFTS + 10, 1, 1, [{"kind": "bank", "amount": 5}] + gift, "done")
            ask(call[0], *call[1])
            check("there is none: refused", False)
        except pymysql.MySQLError:
            check("there is none: refused", True)
        check("and nothing else of it has happened", bank(PEOPLE[1]) == before and ask("SELECT state FROM character_quests WHERE character_id = %s AND quest_id = %s", PEOPLE[1], GIFTS + 10) == "active"
              and ask("SELECT COUNT(*) FROM resource_containers WHERE parent_id = %s + 1", PEOPLE[1]) == 2)

        papers = {who: ask("SELECT sf_DefaultItemCreate(9, %s, %s, 0, 99, 0, 0, 0, '')", VEHICLE, who + 1) for who in PEOPLE}
        got = at_once([("SELECT sf_RentalCreate(%s, %s, 5)", (paper, who)) for who, paper in papers.items() for _ in range(3)])
        check("sixteen papers, each used three times at once: sixteen vehicles", sum(1 for a in got if a) == 16 and ask(f"SELECT COUNT(*) = 16 AND COUNT(DISTINCT parent) = 16 FROM vehicles WHERE parent IN ({datapads})") == 1)
        check("the papers are gone", ask(f"SELECT COUNT(*) FROM items WHERE id IN ({', '.join(map(str, papers.values()))})") == 0)
        check("five calls each", ask("SELECT COUNT(*) = 16 FROM vehicle_attributes x INNER JOIN vehicles v ON (v.id = x.vehicles_id) INNER JOIN attributes a ON (a.id = x.attribute_id)"
                                     f" WHERE v.parent IN ({datapads}) AND a.name = 'new_player_vehicle_uses_left' AND x.attribute_value = '5'") == 1)
        check("another thing is no paper", ask("SELECT sf_RentalCreate(sf_DefaultItemCreate(9, %s, %s, 0, 99, 0, 0, 0, ''), %s, 5)", VEHICLE - 1, WHO + 1, WHO) == 0)
    finally:
        if others:
            ask(f"UPDATE resources SET active = 1 WHERE id IN ({others})")
        clean()
    print(f"{failed[0]} questions, {failed[1]} wrong")
    return failed[1] > 0


if __name__ == "__main__":
    sys.exit(main())
