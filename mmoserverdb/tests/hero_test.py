#!/usr/bin/env python3
"""Tests that everything of migration 246, "Hero of Tatooine", is in the database: INSERT IGNORE leaves out
a row whose number is taken, or that names something that isn't there, without a word. Reads only.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    hero_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import contextlib
import io
import os
import sys

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import hero_sql  # noqa: E402


# What a later migration has changed: the beetles' disease has been the strong one since 360.
CHANGED = {(13020, "spec_atk_1")}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()

    with contextlib.redirect_stdout(io.StringIO()):
        hero_sql.main()
    db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh").cursor()
    missing, rows = [], 0

    def there(sql):
        db.execute(sql)
        return db.fetchone()[0] > 0

    for table, columns, written in hero_sql.WRITTEN:
        names = [c.strip() for c in columns.split(",")]
        for row in written:
            rows += 1
            # a decimal isn't kept to the last digit
            same = " AND ".join(f"`{name}` <=> {value}" for name, value in zip(names, row) if not isinstance(value, float))
            if not there(f"SELECT COUNT(*) FROM {table} WHERE {same}"):
                missing.append(f"{table}: {row}")
    for table, key, written in hero_sql.ATTRIBUTES:
        for owner, name, value in written:
            rows += 1
            if (owner, name) in CHANGED:
                continue
            column = "attribute_value" if table == "item_family_attribute_defaults" else "value"
            if not there(f"SELECT COUNT(*) FROM {table} v INNER JOIN attributes a ON (a.id = v.attribute_id)"
                         f" WHERE v.{key} = {owner} AND a.name = {hero_sql.q(name)} AND v.{column} = {hero_sql.q(value)}"):
                missing.append(f"{table}: {owner} {name} {value}")
    for what in ("the cave's beetles", "SELECT COUNT(*) > 20 FROM non_persistent_npc_attributes WHERE npc_id = %d" % (hero_sql.FIRST_NPC + list(hero_sql.NPCS).index("beetle"))), \
                ("the hermit's talk and sign", "SELECT COUNT(*) = 2 FROM persistent_npc_attributes WHERE npc_id = %d" % hero_sql.HERMIT), \
                ("the signs of migration 245", "SELECT COUNT(*) >= 16 FROM persistent_npc_attributes p INNER JOIN attributes a ON (a.id = p.attribute_id) WHERE a.name = 'quest_sign'"), \
                ("rewards that exist", "SELECT COUNT(*) = 10 FROM quest_rewards r LEFT JOIN badges b ON (b.name = r.what) LEFT JOIN item_types t ON (t.id = r.item_type)"
                                       " WHERE r.quest_id BETWEEN 201 AND 205 AND IF(r.kind = 'badge', b.id, t.id) IS NOT NULL"):
        rows += 1
        if not there(what[1]):
            missing.append(what[0])

    for line in missing[:20]:
        print("missing:", line)
    print(f"{rows} rows, {len(missing)} missing")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
