#!/usr/bin/env python3
"""Tests what the database does for looted things (sf_LootedItemCreate, sf_WeaponLastingUsed, migration 197) with many
connections at once: 10,000 things with values of their own, none half made; connections killed in between; and the uses of
poisoned weapons, taken off by many at the same time.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    loot_test.py --port 3310 [--seed 1] [--things 10000]

Needs PyMySQL (as the portal does). How often what drops: loot_rates_test.py.
"""
import argparse
import collections
import json
import random
import sys
import threading
import time

import pymysql

import trade_test as base
import vendor_test
from trade_test import Db, INVENTORY, character, expect

CONNECTIONS = 16      # as many as a server has
LOOTERS = 40
AXE, LANCE, HELMET, ROBE, PART = 2293, 2633, 512, 736, 3450
FAMILY = {AXE: 10, LANCE: 10, HELMET: 7, ROBE: 7, PART: 9}
MIN, MAX, SPEED, CONDITION = "cat_wpn_damage.wpn_damage_min", "cat_wpn_damage.wpn_damage_max", "wpn_attack_speed", "condition"
KINETIC, MIND = "cat_armor_effectiveness.armor_eff_kinetic", "cat_armor_encumbrance.armor_mind_encumbrance"
PARTS = ("type", "attrib", "strength", "duration", "potency", "uses")


def lasting(place, *values):
    return {f"cat_wpn_dot_0{place}.wpn_dot_{part}": str(value) for part, value in zip(PARTS, values)}


def create(who, kind, changes, name="", whole=0, worn=0, quality="", family=None):
    return "SELECT sf_LootedItemCreate(%s, %s, %s, %s, %s, %s, %s, %s)", (
        FAMILY[kind] if family is None else family, kind, who + INVENTORY, name, whole, worn, quality, json.dumps([{"name": n, "value": v} for n, v in changes.items()]))


def setup(db):
    if db.one("SELECT COUNT(*) FROM characters"):
        sys.exit("this database has characters: the test wants one of its own")
    db.rows("SET foreign_key_checks = 0")
    for n in range(LOOTERS):
        who = character(n)
        db.rows("INSERT INTO characters (id, account_id, galaxy_id, firstname, lastname, race_id, planet_id) VALUES (%s, 1, 2, %s, 'Test', 0, 8)", who, f"Looter{n}")
        db.rows("INSERT INTO inventories VALUES (%s, 1, 0)", who + INVENTORY)
    db.rows("SET foreign_key_checks = 1")


def values(db, thing):
    """Its attributes in their order; a name twice would keep the client's window empty."""
    rows = db.rows("SELECT a.name, v.value FROM item_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.item_id = %s ORDER BY v.`order`, v.id", thing)
    expect(f"thing {thing} has every attribute once", [n for n, c in collections.Counter(n for n, _ in rows).items() if c > 1], [])
    return dict(rows)


def standard(db, kind):
    return dict(db.rows("SELECT a.name, d.attribute_value FROM item_family_attribute_defaults d JOIN attributes a ON a.id = d.attribute_id WHERE d.item_type_id = %s", kind))


def random_thing(rnd, n):
    """What a zone could have rolled, with a value that nothing else has."""
    kind = rnd.choice(list(FAMILY))
    if FAMILY[kind] == 10:
        changes = {SPEED: f"{rnd.randint(100, 700) / 100}", MIN: str(rnd.randint(1, 99)), MAX: str(100000 + n)}
        for place in range(rnd.randint(0, 3)):
            changes.update(lasting(place, rnd.choice(("Poison", "Fire", "Disease")), rnd.choice(("Health", "Action", "Mind")), rnd.randint(1, 240),
                                   f"{rnd.randint(1, 60) * 10}s", f"{rnd.randint(27, 447)}%", rnd.randint(1, 8000)))
    elif kind == HELMET:
        changes = {KINETIC: f"{rnd.randint(105, 600) / 10}%", MIND: str(100000 + n)}
    else:
        changes = {}
    whole = 750 if FAMILY[kind] == 10 else 100 if kind != PART else 0
    worn = rnd.randint(0, whole)
    if whole:
        changes[CONDITION] = f"{whole - worn}/{whole}"
    quality = rnd.choice(("", "", "better", "exceptional", "legendary")) if kind in (AXE, LANCE, HELMET) else ""
    name = "" if not quality else "\\#FFFF00Long Vibro Axe" + {"better": "", "exceptional": " (Exceptional)", "legendary": " (Legendary)"}[quality]
    return kind, changes, name, whole, worn, quality


def compare(db, thing, who, usual, wanted):
    kind, changes, name, whole, worn, quality = wanted
    expect("the thing", db.rows("SELECT parent_id, item_family, item_type, planet_id, customName, maxCondition, damage FROM items WHERE id = %s", thing),
           ((who + INVENTORY, FAMILY[kind], kind, 99, name, whole or 100, worn),))
    expect("its values", values(db, thing), {**usual[kind], **changes, "looted": "1", **({"loot_quality": quality} if quality else {})})


def one_thing(db, usual):
    who = character(0)
    changes = {MIN: "7", CONDITION: "600/750", **lasting(0, "Poison", "Health", 60, "50s", "70%", 3)}
    call = create(who, AXE, changes, "\\#FFFF00Long Vibro Axe (Exceptional)", 750, 150, "exceptional")
    thing = db.one(call[0], *call[1])
    compare(db, thing, who, usual, (AXE, changes, "\\#FFFF00Long Vibro Axe (Exceptional)", 750, 150, "exceptional"))
    shown = [n for n, in db.rows("SELECT a.name FROM item_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.item_id = %s AND a.internal = 0 ORDER BY v.`order`", thing)]
    expect("new lines come last, in their order", shown[-6:], list(lasting(0, *range(6))))

    before = db.one("SELECT COUNT(*) FROM items"), db.one("SELECT COUNT(*) FROM item_attributes")
    for what, wanted, (sql, call) in (
            ("another family", -1, create(who, AXE, {}, family=9)),
            ("no such type", -1, create(who, 99999, {}, family=10)),
            ("an attribute nobody knows", -7, create(who, AXE, {MIN: "7", "nope": "1"})),
            ("one that no client may see", -7, create(who, AXE, {"looted": "2"})),
            ("one twice", -7, ("SELECT sf_LootedItemCreate(10, %s, 1, '', 0, 0, '', %s)", (AXE, json.dumps([{"name": MIN, "value": "1"}, {"name": MIN, "value": "2"}]))))):
        expect(what, db.one(sql, *call), wanted)
    expect("nothing was made", (db.one("SELECT COUNT(*) FROM items"), db.one("SELECT COUNT(*) FROM item_attributes")), before)


def many(db, dbs, rnd, usual, things):
    wanted = [random_thing(rnd, n) for n in range(things)]
    jobs = [((n,), *create(character(n % LOOTERS), kind, changes, name, whole, worn, quality)) for n, (kind, changes, name, whole, worn, quality) in enumerate(wanted)]
    before = db.one("SELECT COUNT(*) FROM items")
    start = time.monotonic()
    answers, errors = vendor_test.spread(dbs, jobs, again=True)
    print(f"  {things} things in {time.monotonic() - start:.1f} s")
    expect("errors", dict(errors), {})
    expect("an id for each", (len(set(answers.values())), min(answers.values()) > 0), (things, True))
    expect("and nothing else", db.one("SELECT COUNT(*) FROM items") - before, things)
    for (n,), thing in answers.items():
        compare(db, thing, character(n % LOOTERS), usual, wanted[n])


def killed(db, rnd, usual, rounds=40):
    """Connections killed at any moment: a thing is there with all its values or not at all."""
    who = character(1)
    whole = 0
    for n in range(rounds):
        victim = Db()
        wanted = random_thing(rnd, n)
        kind, changes, name, worn_of, worn, quality = wanted
        sql, call = create(who, kind, changes, name, worn_of, worn, quality)
        last = db.one("SELECT MAX(id) FROM items")

        def run():
            try:
                for _ in range(20):
                    victim.one(sql, *call)
            except pymysql.err.MySQLError:
                pass
        thread = threading.Thread(target=run)
        thread.start()
        time.sleep(rnd.random() * .03)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        time.sleep(.02)
        for thing, in db.rows("SELECT id FROM items WHERE id > %s", last):
            whole += 1
            compare(db, thing, who, usual, wanted)
    expect("some were made before", whole > 0, True)


def uses(db, dbs, rnd):
    who = character(2)

    def weapon(*counts):
        changes = {}
        for place, count in enumerate(counts):
            changes.update(lasting(place, "Poison", "Health", 60, "50s", "70%", count))
        sql, call = create(who, LANCE, changes)
        return db.one(sql, *call)

    def left(thing, place):
        return values(db, thing).get(f"cat_wpn_dot_0{place}.wpn_dot_uses", "gone")

    def used(thing, place, count):
        return "SELECT sf_WeaponLastingUsed(%s, %s, %s)", (thing, place, count)

    thing = weapon(10, 5)
    usual = len(values(db, thing))
    for place, count, wanted in ((0, 3, 7), (1, 1, 4), (0, 0, 7), (0, 7, 0), (0, 7, 0), (2, 1, 0), (7, 1, 0)):
        sql, call = used(thing, place, count)
        expect(f"{count} of the {place}th", db.one(sql, *call), wanted)
    expect("the first is gone, all six lines, the second isn't", (left(thing, 0), left(thing, 1), len(values(db, thing))), ("gone", "4", usual - 6))
    sql, call = used(thing, 1, 4000000000)
    expect("more than there were", (db.one(sql, *call), left(thing, 1)), (0, "gone"))
    sql, call = used(5, 0, 1)
    expect("a weapon that isn't there", db.one(sql, *call), 0)

    # 20 weapons, 4,000 times something off one of them, by all connections at once; and sold on meanwhile
    things = [weapon(100000, 300) for _ in range(20)]
    jobs, sums = [], collections.Counter()
    for n in range(4000):
        thing, count = rnd.choice(things), rnd.randint(1, 40)
        sums[thing] += count
        jobs.append((("used", n), *used(thing, 0, count)))
        if n % 10 == 0:
            jobs.append((("used up", n), *used(thing, 1, 30)))
        if n % 20 == 0:
            jobs.append((("moved", n), "SELECT sf_DefaultItemCreate(10, 2293, %s, 0, 99, 0, 0, 0, '')", (character(3) + INVENTORY,)))
    rnd.shuffle(jobs)
    answers, errors = vendor_test.spread(dbs, jobs, again=True)
    expect("errors", dict(errors), {})
    expect("never below none", min(answers.values()), 0)
    for thing in things:
        expect("every use counts once", left(thing, 0), str(100000 - sums[thing]))
    taken = collections.Counter(call[0] for (what, _), _, call in jobs if what == "used up")
    for thing in things:
        expect("the second one", left(thing, 1), "gone" if taken[thing] >= 10 else str(300 - 30 * taken[thing]))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    parser.add_argument("--things", type=int, default=10000)
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    setup(db)
    dbs = [Db() for _ in range(CONNECTIONS)]
    usual = {kind: standard(db, kind) for kind in FAMILY}
    for name, part in (("one thing", lambda: one_thing(db, usual)), ("many", lambda: many(db, dbs, rnd, usual, args.things)), ("killed", lambda: killed(db, rnd, usual)),
                       ("uses", lambda: uses(db, dbs, rnd))):
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
