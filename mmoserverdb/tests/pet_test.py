#!/usr/bin/env python3
"""Tests what the database has for creature pets (migration 351, sf_PetCreate): every kind is a creature that can be tamed, with a device; nobody gets
more than he can have, with many connections at once; a cycle of growing counts once, however many zones say that somebody is logged in.

For a database of its own only, as trade_test.py: it makes pets for characters that aren't there. It refuses port 3306 without --data.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    pet_test.py --port 3310
    pet_test.py --port 3306 --data        (only looks whether all of it is there; any database)

Needs PyMySQL (as the portal does).
"""
import argparse
import sys
import threading

import trade_test as base
from trade_test import Db, expect

DATAPAD = 3
MIRA = 990000000001

# What a zone says when somebody comes in (PetManager::load), with a cycle of 12 hours.
ATTEND = ("UPDATE pets SET attended = attended + 1, last_attended = GREATEST(0, %s - tamed_at) DIV 43200"
          " WHERE parent = %s AND last_attended < GREATEST(0, %s - tamed_at) DIV 43200")


def data(db):
    expect("423 kinds that live in the wild", db.one("SELECT COUNT(*) FROM pet_kinds WHERE kind NOT BETWEEN 23001 AND 23069"), 423)
    expect("each a creature", db.one("SELECT COUNT(*) FROM pet_kinds k LEFT JOIN non_persistent_npcs n ON n.id = k.kind WHERE n.id IS NULL"), 0)
    expect("that can be tamed", db.one("SELECT COUNT(*) FROM pet_kinds k LEFT JOIN non_persistent_npc_attributes a ON a.npc_id = k.kind AND a.attribute_id = 771 AND a.value + 0 > 0 WHERE a.npc_id IS NULL AND k.kind NOT BETWEEN 23001 AND 23069"), 0)
    expect("and each that can be is there", db.one("SELECT COUNT(*) FROM non_persistent_npc_attributes a LEFT JOIN pet_kinds k ON k.kind = a.npc_id WHERE a.attribute_id = 771 AND a.value + 0 > 0 AND k.kind IS NULL"), 0)
    expect("none impossible", db.one("SELECT COUNT(*) FROM pet_kinds WHERE (babies < 0.5 AND kind NOT BETWEEN 23001 AND 23069) OR device = '' OR name = '' OR speed <= 0 OR size <= 0"), 0)
    expect("eight bodies with a saddle", db.one("SELECT COUNT(*) FROM pet_mounts m WHERE EXISTS (SELECT 1 FROM pet_kinds k WHERE k.device = m.body)"), 8)
    expect("everybody finds a small mount", db.one("SELECT COUNT(*) FROM pet_kinds k JOIN non_persistent_npcs n ON n.id = k.kind JOIN pet_mounts m ON m.body = k.device WHERE n.level <= 10") >= 8, True)
    expect("a source for each setting", db.one("SELECT COUNT(*) FROM pet_settings WHERE source = ''"), 0)
    expect("babies need twelve hours for a step", db.one("SELECT value FROM pet_settings WHERE name = 'grow_hours'"), 12.0)


def making():
    db = Db()
    db.rows("DELETE FROM pets WHERE parent = %s", MIRA + DATAPAD)
    made = []

    def one():
        own = Db()
        made.append(own.one("SELECT sf_PetCreate(%s, 3612, '', 1000000, 4)", MIRA))

    threads = [threading.Thread(target=one) for _ in range(12)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    there = db.one("SELECT COUNT(*) FROM pets WHERE parent = %s", MIRA + DATAPAD)
    expect("each that was made is there", there, len([nr for nr in made if nr > 0]))
    expect("no more than he can have", there, 4)
    expect("one more is refused", db.one("SELECT sf_PetCreate(%s, 3612, '', 1000000, 4)", MIRA), -2)


def growing():
    db = Db()
    pad = MIRA + DATAPAD
    line = "SELECT attended, last_attended FROM pets WHERE parent = %s LIMIT 1"
    start = 1000000
    expect("tamed", db.rows(line, pad), ((1, 0),))
    db.rows(ATTEND, start + 3600, pad, start + 3600)
    expect("the same cycle once", db.rows(line, pad), ((1, 0),))
    # five zones at once, in cycle 14
    now = start + 14 * 43200 + 5

    def zone():
        Db().rows(ATTEND, now, pad, now)

    threads = [threading.Thread(target=zone) for _ in range(5)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    expect("a week away: one cycle for coming back", db.rows(line, pad), ((2, 14),))
    db.rows(ATTEND, start, pad, start)
    expect("a clock that is behind takes nothing away", db.rows(line, pad), ((2, 14),))
    db.rows("DELETE FROM pets WHERE parent = %s", pad)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--data", action="store_true")
    base.args = args = parser.parse_args()
    if args.port == 3306 and not args.data:
        sys.exit("not on port 3306")
    data(Db())
    if not args.data:
        making()
        growing()
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
