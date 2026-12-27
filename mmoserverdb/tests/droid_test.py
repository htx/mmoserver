#!/usr/bin/env python3
"""Tests what the database has for droids (migrations 266 to 268, sf_DroidCreate, sf_DroidFill): the slots of the schematics ask for parts that
can be made, every model and conversation is there; a deed becomes a droid or stays a deed, with many connections at once and with connections
killed in between; nobody gets more than he can have; stimpacks and traps are in the thing or in the droid.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    droid_test.py --port 3310 [--seed 1] [--rounds 60]
    droid_test.py --port 3306 --data      (only looks whether all of it is there; any database)

Needs PyMySQL (as the portal does).
"""
import argparse
import collections
import random
import sys
import threading
import time

import pymysql

import loot_test
import trade_test as base
import vendor_test
from trade_test import Db, INVENTORY, character, expect

CONNECTIONS, MOST, DATAPAD, FIRST = 8, 5, 3, 4398046511104
R3, STIMPACK, BATTERY = 1649, 1768, 1753


def data(db):
    expect("26 models", db.one("SELECT COUNT(*) FROM droid_types t JOIN item_types i ON i.id = t.deed"), 26)
    expect("no model without its deed's schematic", db.rows("SELECT t.name FROM droid_types t LEFT JOIN draft_schematic_item_link l ON l.item_type = t.deed WHERE l.item_type IS NULL"), ())
    expect("no slot for a finished droid", db.one("SELECT COUNT(*) FROM draft_slots WHERE resource_name LIKE '%%deed%%droid%%'"), 0)
    # The bases of the client's templates stand for a kind of part. Everything else must be something one can have.
    bases = ("droid_service_module_base", "droid_combat_service_module_base", "defensive_module_base", "personality_module_base")
    missing = [row for row in db.rows("SELECT DISTINCT s.resource_name FROM draft_schematics d JOIN schem_crc c USING (object_string) JOIN draft_schematics_slots l ON l.schematic_id = c.crc"
                                      " JOIN draft_slots s ON s.id = l.draft_slot_id LEFT JOIN item_types i ON i.object_string = s.resource_name"
                                      " WHERE d.object_string LIKE 'object/draft_schematic/droid/%%' AND s.resource_name LIKE '%%.iff' AND i.id IS NULL") if not any(b in row[0] for b in bases)]
    expect("no slot for something that isn't there", missing, [])
    expect("six conversations of four pages", db.rows("SELECT COUNT(DISTINCT conversation_id), COUNT(*) FROM conversation_pages WHERE conversation_id BETWEEN 2601 AND 2606"), ((6, 24),))
    expect("no page with an answer that isn't there", db.one("SELECT COUNT(*) FROM conversation_pages p LEFT JOIN conversation_option_batches b ON b.id = p.option_batch LEFT JOIN conversation_options o ON o.id = b.option_id"
                                                             " WHERE p.conversation_id BETWEEN 2601 AND 2606 AND p.option_batch <> 0 AND o.id IS NULL"), 0)
    expect("a storage and a memory for each level", db.rows("SELECT GROUP_CONCAT(container ORDER BY id) FROM item_types WHERE id BETWEEN 7301 AND 7316"), (("1,2,4,6,8,10,20,40,70,110,125,150",),))


def deed(db, who, kind=R3, **lines):
    item = db.one("SELECT sf_DefaultItemCreate(15, %s, %s, 0, 99, 0, 0, 0, '')", kind, who + INVENTORY)
    for n, (name, value) in enumerate(lines.items()):
        db.rows("INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT %s, id, %s, %s FROM attributes WHERE name = %s", item, value, 20 + n, name)
    return item


def there(db, item):
    return db.one("SELECT COUNT(*) FROM items WHERE id = %s", item) == 1


def droids(db, who):
    return db.one("SELECT COUNT(*) FROM droids WHERE parent = %s", who + DATAPAD)


def create(item, who):
    return "SELECT sf_DroidCreate(%s, %s, %s)", (item, who, MOST)


def one_by_one(db):
    who, other = character(0), character(1)
    item = deed(db, who, creature_health=2000, storage_module_rating="6.4", data_module_rating="1.2", combat_rating="0.5")
    db.rows("REPLACE INTO item_customization (id, `1`, `2`) VALUES (%s, 22, 511)", item)
    expect("somebody else's deed", (db.one(*flat(create(item, other))), there(db, item)), (-1, True))
    battery = db.one("SELECT sf_DefaultItemCreate(18, %s, %s, 0, 99, 0, 0, 0, '')", BATTERY, who + INVENTORY)
    expect("no deed", (db.one(*flat(create(battery, who))), there(db, battery)), (-1, True))
    nr = db.one(*flat(create(item, who)))
    expect("made", (nr > 0, there(db, item), droids(db, who)), (True, False, 1))
    row = db.rows("SELECT type, frame, trim_color, power, vitality, parts, words FROM droids WHERE nr = %s", nr)[0]
    expect("its colours, 511 is the first one", row[:5], (R3, 0, 22, 100, 100))
    parts = dict(part.split("=") for part in row[5].split(";"))
    expect("what is built in", (parts.get("creature_health"), parts.get("storage_module_rating"), "original_name" in parts), ("2000", "6.4", False))
    expect("its storage and its memory", [r[0] for r in db.rows("SELECT item_type FROM items WHERE parent_id = %s ORDER BY 1", FIRST + 8 * nr)], [7303, 7311])
    expect("the same deed once more", db.one(*flat(create(item, who))), -1)
    for _ in range(MOST - 1):
        expect("another", db.one(*flat(create(deed(db, who), who))) > 0, True)
    last = deed(db, who)
    expect("one too many", (db.one(*flat(create(last, who))), there(db, last), droids(db, who)), (-2, True, MOST))

    # stimpacks and traps
    pack = db.one("SELECT sf_DefaultItemCreate(22, %s, %s, 0, 99, 0, 0, 0, '')", STIMPACK, who + INVENTORY)
    uses = "SELECT value FROM item_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE item_id = %s AND a.name = 'counter_uses_remaining'"

    def fill(left, packs, pad=who + DATAPAD, thing=pack):
        return db.one("SELECT sf_DroidFill(%s, %s, %s, 'counter_uses_remaining', %s, %s, 0, 0)", nr, pad, thing, left, packs)

    expect("into somebody else's droid", (fill(3, "50:7", other + DATAPAD), db.one(uses, pack)), (-1, "10"))
    expect("a part of it", (fill(3, "50:7"), db.one(uses, pack), db.one("SELECT stimpacks FROM droids WHERE nr = %s", nr)), (1, "3", "50:7"))
    expect("the rest", (fill(0, "50:10"), there(db, pack), db.one("SELECT stimpacks FROM droids WHERE nr = %s", nr)), (1, False, "50:10"))
    expect("something that is gone", (fill(0, "50:20"), db.one("SELECT stimpacks FROM droids WHERE nr = %s", nr)), (-1, "50:10"))


def flat(statement):
    return (statement[0], *statement[1])


def contests(db, dbs, rounds):
    """The same moment: one deed eight times, eight deeds for the last two places."""
    errors = collections.Counter()
    who = character(2)

    def race(calls):
        answers, wrong = vendor_test.spread(dbs[:len(calls)], [((n,), *call) for n, call in enumerate(calls)], again=True)
        errors.update(wrong)
        return sorted(answers.values())

    for _ in range(rounds):
        db.rows("DELETE FROM droids WHERE parent = %s", who + DATAPAD)
        item = deed(db, who, storage_module_rating=2)
        got = race([create(item, who)] * 8)
        expect("eight times the same deed", (got[:7], got[7] > 0, droids(db, who), there(db, item)), ([-1] * 7, True, 1, False))
        db.one(*flat(create(deed(db, who), who)))
        db.one(*flat(create(deed(db, who), who)))
        items = [deed(db, who) for _ in range(8)]
        got = race([create(x, who) for x in items])
        expect("eight deeds, two places", (got[:6], droids(db, who), sum(there(db, x) for x in items)), ([-2] * 6, MOST, 6))
        db.rows("DELETE FROM items WHERE parent_id = %s", who + INVENTORY)
    expect("errors", dict(errors), {})


def killed(db, rnd, rounds):
    """Connections killed at any moment: a deed or a droid with its storage, never both, never neither."""
    who, made, all_of_them = character(4), 0, 0
    for _ in range(rounds):
        db.rows("DELETE FROM droids WHERE parent = %s", who + DATAPAD)
        victim = Db()
        items = [deed(db, who, storage_module_rating=2) for _ in range(MOST)]
        before = db.one("SELECT COUNT(*) FROM items WHERE item_type = 7301")

        def run():
            try:
                for item in items:
                    victim.one(*flat(create(item, who)))
            except pymysql.err.MySQLError:
                pass
        thread = threading.Thread(target=run)
        thread.start()
        time.sleep(rnd.random() * .008)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        time.sleep(.02)
        left, now = sum(there(db, x) for x in items), droids(db, who)
        expect("a deed or a droid", left + now, MOST)
        expect("each with its storage", db.one("SELECT COUNT(*) FROM items WHERE item_type = 7301") - before, now)
        made += now
        all_of_them += MOST
        db.rows("DELETE FROM items WHERE parent_id = %s", who + INVENTORY)
    expect("some were made, some not", 0 < made < all_of_them, True)
    print(f"  {made} of {all_of_them} made")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    parser.add_argument("--rounds", type=int, default=60)
    parser.add_argument("--data", action="store_true")
    base.args = args = parser.parse_args()
    if args.port == 3306 and not args.data:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    parts = [("data", lambda: data(db))]
    if not args.data:
        loot_test.setup(db)
        dbs = [Db() for _ in range(CONNECTIONS)]
        parts += [("one by one", lambda: one_by_one(db)), ("contests", lambda: contests(db, dbs, args.rounds)), ("killed", lambda: killed(db, rnd, args.rounds))]
    for name, part in parts:
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
