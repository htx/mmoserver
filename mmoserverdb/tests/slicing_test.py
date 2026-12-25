#!/usr/bin/env python3
"""Tests what the database does for slicing (sf_SliceCheck, sf_SliceUse, sf_SliceEnd, sf_SliceCrate, migrations 181 and 182)
with many connections at once: the same thing sliced again and again, one kit for two
things, tools sold meanwhile, answers that got lost and connections killed in between.

For a database of its own only, as trade_test.py: it makes characters and things. It
refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    slicing_test.py --port 3310 [--seed 1]

Needs PyMySQL (as the portal does).
"""
import argparse
import collections
import json
import queue
import random
import sys
import threading
import time

import pymysql

import trade_test as base
import vendor_test
from trade_test import Db, INVENTORY, character, expect

CONNECTIONS = 16      # as many as a server has
SMUGGLERS = 40
KNIFE, NODE, CLAMP, KIT, ARMOR_KIT, PISTOL, BAG, CRATE, PLATE = 2267, 2266, 2268, 2269, 2265, 2326, 788, 2775, 864
LOCKED, OPENED = 3413, 3414
FAMILY = {KNIFE: 27, NODE: 27, CLAMP: 27, KIT: 27, ARMOR_KIT: 27, PISTOL: 10, BAG: 7, PLATE: 7, CRATE: 30, LOCKED: 9, OPENED: 9}
MIN, MAX, SPEED, WARNING = "cat_wpn_damage.wpn_damage_min", "cat_wpn_damage.wpn_damage_max", "wpn_attack_speed", "hacked1"
DAMAGE = {MIN: "20", MAX: "42", WARNING: ""}
LOCK = "lock_mechanism"
# a composite chest plate: what it protects from better, what it weighs, the client's warning
BETTER = {**{f"cat_armor_effectiveness.armor_eff_{d}": "24.0%" for d in ("kinetic", "energy", "blast", "elemental_heat", "elemental_cold", "elemental_acid")}, "hacked": ""}
LIGHTER = {**{f"cat_armor_encumbrance.armor_{p}_encumbrance": "80" for p in ("health", "action", "mind")}, "hacked": ""}
NONE, TWICE, NO_KNIFE, NO_KIT, UNKNOWN, ELSEWHERE = -1, -2, -5, -6, -7, -12


def setup(db):
    if db.one("SELECT COUNT(*) FROM characters"):
        sys.exit("this database has characters: the test wants one of its own")
    db.rows("SET foreign_key_checks = 0")
    for n in range(SMUGGLERS):
        who = character(n)
        db.rows("INSERT INTO characters (id, account_id, galaxy_id, firstname, lastname, race_id, planet_id) VALUES (%s, 1, 2, %s, 'Test', 0, 8)", who, f"Smuggler{n}")
        db.rows("INSERT INTO inventories VALUES (%s, 1, 0)", who + INVENTORY)
    db.rows("SET foreign_key_checks = 1")


def make(db, who, kind, parent=None):
    return db.one("SELECT sf_DefaultItemCreate(%s, %s, %s, 0, 99, 0, 0, 0, '')", FAMILY[kind], kind, who + INVENTORY if parent is None else parent)


def use(db, who, tool, uses):
    return db.one("SELECT sf_SliceUse(%s, %s, %s)", who, tool, uses)


def end(who, thing, knife, uses, kit, outcome="damage", percent=20, changes=None, kind="weapon"):
    changes = json.dumps([{"name": n, "value": v} for n, v in (DAMAGE if changes is None else changes).items()])
    return "SELECT sf_SliceEnd(%s, %s, %s, %s, %s, %s, %s, %s, %s)", (who, thing, knife, uses, kit, kind, outcome, percent, changes)


def check(who, thing, knife, kit, kind="weapon"):
    return "SELECT sf_SliceCheck(%s, %s, %s, %s, %s)", (who, thing, knife, kit, kind)


def values(db, thing):
    """Its attributes; a name twice would keep the client's window empty."""
    rows = db.rows("SELECT a.name, v.value FROM item_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.item_id = %s ORDER BY v.`order`", thing)
    expect(f"thing {thing} has every attribute once", [n for n, c in collections.Counter(n for n, _ in rows).items() if c > 1], [])
    return dict(rows)


def there(db, thing):
    return db.one("SELECT COUNT(*) FROM items WHERE id = %s", thing) == 1


def charges(db, knife):
    return int(values(db, knife).get("counter_uses_remaining", 0))


def tools(db):
    who = character(0)
    knife, node, clamp, kit = (make(db, who, k) for k in (KNIFE, NODE, CLAMP, KIT))
    expect("a new knife", charges(db, knife), 10)
    expect("a charge", use(db, who, knife, 10), 9)
    expect("the same again: the answer was lost", use(db, who, knife, 10), 9)
    expect("charges", charges(db, knife), 9)
    expect("another number", use(db, who, knife, 5), -2)
    for left in range(8, 0, -1):
        expect("the next charge", use(db, who, knife, left + 1), left)
    expect("the last charge", use(db, who, knife, 1), 0)
    expect("the knife is gone", there(db, knife), False)
    expect("the last charge again", use(db, who, knife, 1), 0)
    expect("more than a gone one has", use(db, who, knife, 4), -1)
    for tool in (node, clamp):
        expect("a node or clamp", use(db, who, tool, 1), 0)
        expect("it is gone", there(db, tool), False)
    expect("a kit isn't used alone", use(db, who, kit, 1), -1)

    other, bag, crate = character(1), make(db, who, BAG), make(db, who, CRATE)
    for parent, wanted in ((bag, 9), (crate, ELSEWHERE), (who, ELSEWHERE), (other + INVENTORY, ELSEWHERE), (77, ELSEWHERE)):
        expect(f"a knife in {parent}", use(db, who, make(db, who, KNIFE, parent), 10), wanted)
    # the bag on his back, and somebody else's
    db.rows("UPDATE items SET parent_id = %s WHERE id = %s", who, bag)
    expect("a knife in the bag he wears", use(db, who, make(db, who, KNIFE, bag), 10), 9)
    db.rows("UPDATE items SET parent_id = %s WHERE id = %s", other, bag)
    expect("a knife in the bag somebody else wears", use(db, who, make(db, who, KNIFE, bag), 10), ELSEWHERE)


def refusals(db):
    who, other = character(2), character(3)
    pistol, knife, kit = (make(db, who, k) for k in (PISTOL, KNIFE, KIT))
    crate, armor_kit = make(db, who, CRATE), make(db, who, ARMOR_KIT)
    before = values(db, pistol)
    for what, wanted, call in (
            ("no such thing", NONE, end(who, 5, knife, 10, kit)),
            ("somebody else's", ELSEWHERE, end(who, make(db, other, PISTOL), knife, 10, kit)),
            ("in his hands", ELSEWHERE, end(who, make(db, who, PISTOL, who), knife, 10, kit)),
            ("in a crate", ELSEWHERE, end(who, make(db, who, PISTOL, crate), knife, 10, kit)),
            ("no knife", NO_KNIFE, end(who, pistol, 5, 10, kit)),
            ("a kit as a knife", NO_KNIFE, end(who, pistol, kit, 1, kit)),
            ("other charges", NO_KNIFE, end(who, pistol, knife, 9, kit)),
            ("somebody else's knife", NO_KNIFE, end(who, pistol, make(db, other, KNIFE), 10, kit)),
            ("no kit", NO_KIT, end(who, pistol, knife, 10, 0)),
            ("the armor's kit", NO_KIT, end(who, pistol, knife, 10, armor_kit)),
            ("somebody else's kit", NO_KIT, end(who, pistol, knife, 10, make(db, other, KIT))),
            ("an unknown attribute", UNKNOWN, end(who, pistol, knife, 10, kit, changes={MIN: "20", "no such": "1"}))):
        expect(what, db.one(call[0], *call[1]), wanted)
    expect("nothing has changed", values(db, pistol), before)
    expect("the knife neither", charges(db, knife), 10)
    expect("nor the kit", there(db, kit), True)
    expect("no line in the log", db.one("SELECT COUNT(*) FROM slice_log"), 0)


def both_wires(db):
    """The right first cut takes a charge, the wrong one ends it all: what refuses one of them has
    to refuse the other, so sf_SliceCheck is asked before either. Bags in each other up to nine
    deep are with him, as for the zone."""
    who, other = character(11), character(12)

    def ask(what, thing, knife, kit, kind, wanted, charges=10):
        sql, call = check(who, thing, knife, kit, kind)
        expect(f"{what}: before the cut", db.one(sql, *call), charges if wanted == 1 else wanted)
        failed = {"weapon": {WARNING: ""}, "armor": {"hacked": ""}, "container": {LOCK: "@obj_attr_n:broken"}}[kind]
        sql, call = end(who, thing, knife, charges, kit, "failed", 0, failed, kind)
        expect(f"{what}: the wrong wire", db.one(sql, *call), wanted)

    for depth in range(0, 12):
        inner = None
        for _ in range(depth):
            inner = make(db, who, OPENED, inner)
        wanted = depth <= 9
        for kind, right, thing in (("weapon", KIT, PISTOL), ("armor", ARMOR_KIT, PLATE)):
            ask(f"a kit {depth} deep", make(db, who, thing), make(db, who, KNIFE), make(db, who, right, inner), kind, 1 if wanted else NO_KIT)
        ask(f"a thing {depth} deep", make(db, who, PISTOL, inner), make(db, who, KNIFE), make(db, who, KIT), "weapon", 1 if wanted else ELSEWHERE)
        ask(f"a container {depth} deep", make(db, who, LOCKED, inner), make(db, who, KNIFE), 0, "container", 1 if wanted else ELSEWHERE)
        knife = make(db, who, KNIFE, inner)
        ask(f"a knife {depth} deep", make(db, who, PISTOL), knife, make(db, who, KIT), "weapon", 1 if wanted else NO_KNIFE)
        expect(f"a knife {depth} deep: a charge", use(db, who, knife, 9 if wanted else 10), 8 if wanted else ELSEWHERE)

    pistol, knife, kit, armor_kit = (make(db, who, k) for k in (PISTOL, KNIFE, KIT, ARMOR_KIT))
    ask("no such thing", 5, knife, kit, "weapon", NONE)
    ask("no container", pistol, knife, 0, "container", NONE)
    ask("somebody else's", make(db, other, PISTOL), knife, kit, "weapon", ELSEWHERE)
    ask("no knife", pistol, 5, kit, "weapon", NO_KNIFE)
    ask("the armor's kit", pistol, knife, armor_kit, "weapon", NO_KIT)
    ask("somebody else's kit", pistol, knife, make(db, other, KIT), "weapon", NO_KIT)
    # the zone takes over the number of charges, whichever wire it is
    expect("a charge it hasn't heard of", use(db, who, knife, 10), 9)
    sql, call = check(who, pistol, knife, kit)
    expect("it is told", db.one(sql, *call), 9)
    before = values(db, pistol)
    expect("asking changes nothing", (values(db, pistol), charges(db, knife), there(db, kit)), (before, 9, True))
    ask("then either", pistol, knife, kit, "weapon", 1, 9)
    expect("and never again", db.one(sql, *call), TWICE)
    db.rows("DELETE FROM slice_log WHERE thing_id = %s", pistol)
    expect("the mark is enough", db.one(sql, *call), TWICE)
    db.rows("DELETE FROM items WHERE item_type = %s", OPENED)


def results(db):
    who = character(4)
    for kind, outcome, percent, changes in (("weapon", "damage", 20, DAMAGE), ("weapon", "speed", 20, {SPEED: "2.56", WARNING: ""}), ("weapon", "failed", 0, {WARNING: ""}),
                                            ("armor", "effectiveness", 20, BETTER), ("armor", "encumbrance", 45, LIGHTER), ("armor", "failed", 0, {"hacked": ""})):
        right, wrong = (KIT, ARMOR_KIT) if kind == "weapon" else (ARMOR_KIT, KIT)
        pistol, knife, kit = (make(db, who, k) for k in (PISTOL if kind == "weapon" else PLATE, KNIFE, right))
        sql, call = end(who, pistol, knife, 10, make(db, who, wrong), outcome, percent, changes, kind)
        expect(f"{kind}: the other kit", db.one(sql, *call), NO_KIT)
        db.rows("UPDATE item_attributes v JOIN attributes a ON a.id = v.attribute_id SET v.value = '1' WHERE v.item_id = %s AND a.name = 'insured'", pistol)
        before = values(db, pistol)
        sql, call = end(who, pistol, knife, 10, kit, outcome, percent, changes, kind)
        for turn in ("first", "the answer was lost"):
            expect(f"{outcome}, {turn}", db.one(sql, *call), 1)
            wanted = dict(before, **changes, slice="failed" if outcome == "failed" else f"{outcome} {percent}", insured="1" if outcome == "failed" else "0")
            expect(f"{outcome}, {turn}: its values", values(db, pistol), wanted)
            expect(f"{outcome}, {turn}: the knife", charges(db, knife), 9)
            expect(f"{outcome}, {turn}: the kit", there(db, kit), False)
        expect("the line is the last one", list(values(db, pistol))[-1], WARNING if kind == "weapon" else "hacked")
        expect("with another percentage", db.one(sql, *end(who, pistol, knife, 9, make(db, who, right), outcome, percent + 1, changes, kind)[1]), TWICE)
        # sold: the buyer's smuggler
        other = character(5)
        db.rows("UPDATE items SET parent_id = %s WHERE id = %s", other + INVENTORY, pistol)
        call = end(other, pistol, make(db, other, KNIFE), 10, make(db, other, right), outcome, percent, changes, kind)[1]
        expect("by somebody else", db.one(sql, *call), TWICE)
        db.rows("DELETE FROM slice_log WHERE thing_id = %s", pistol)
        expect("the mark is enough", db.one(sql, *call), TWICE)
    # the last charge
    pistol, knife, kit = (make(db, who, k) for k in (PISTOL, KNIFE, KIT))
    expect("down to one", use(db, who, knife, 10), 9)
    db.rows("UPDATE item_attributes SET value = '1' WHERE item_id = %s AND attribute_id = 23", knife)
    sql, call = end(who, pistol, knife, 1, kit)
    for turn in range(2):
        expect("with the last charge", db.one(sql, *call), 1)
        expect("the knife is gone", there(db, knife), False)


def contests(db, dbs, rnd):
    """What can't be done twice, tried 100 times at once."""
    for turn in range(5):
        who, other = character(6), character(7)
        pistol, knife, kit = (make(db, who, k) for k in (PISTOL, KNIFE, KIT))
        jobs = [((n,), *end(who, pistol, knife, 10, kit, "damage", 10 + n % 20)) for n in range(100)]
        answers, errors = vendor_test.spread(dbs, jobs, again=True)
        won = {10 + n % 20 for (n,), a in answers.items() if a == 1}
        expect("one thing, 100 slices: errors", dict(errors), {})
        expect("only one percentage", len(won), 1)
        expect("the others are too late", {a for a in answers.values()}, {1, TWICE})
        expect("one charge", charges(db, knife), 9)
        expect("the log agrees", db.one("SELECT percentage FROM slice_log WHERE thing_id = %s", pistol), min(won))
        expect("the mark too", values(db, pistol)["slice"], f"damage {min(won)}")

        # one kit, two things
        knife, kit = make(db, who, KNIFE), make(db, who, KIT)
        pistols = [make(db, who, PISTOL) for _ in range(2)]
        jobs = [((n,), *end(who, pistols[n % 2], knife, 10, kit, "damage", 20)) for n in range(100)]
        answers, errors = vendor_test.spread(dbs, jobs, again=True)
        expect("one kit for two things: errors", dict(errors), {})
        expect("one of them is sliced", sorted("slice" in values(db, p) for p in pistols), [False, True])
        expect("one charge", charges(db, knife), 9)
        expect("the kit is gone", there(db, kit), False)

        # the same use of a knife, 100 times
        knife = make(db, who, KNIFE)
        answers, errors = vendor_test.spread(dbs, [((n,), "SELECT sf_SliceUse(%s, %s, 10)", (who, knife)) for n in range(100)], again=True)
        expect("one use asked 100 times", (set(answers.values()), dict(errors), charges(db, knife)), ({9}, {}, 9))

        # the thing or the kit goes away in the same moment
        pistol, knife, kit = (make(db, who, k) for k in (PISTOL, KNIFE, KIT))
        gone = rnd.choice((pistol, kit))
        jobs = [(("slice", n), *end(who, pistol, knife, 10, kit)) for n in range(50)]
        jobs.insert(rnd.randrange(10), (("moved", 0), "UPDATE items SET parent_id = %s WHERE id = %s", (other + INVENTORY, gone)))
        answers = race(dbs, jobs)
        sliced = "slice" in values(db, pistol)
        expect("sliced or not, as a whole", (charges(db, knife), there(db, kit)), (9, False) if sliced else (10, True))
        expect("as it was told", 1 in answers, sliced)


def killed(db, rounds=10):
    """The connection is killed in the middle of a slice: another one holds the line with the
    knife's charges, which is changed late. Nothing of it may stay."""
    who = character(8)
    blocker, victim = Db(), Db()
    for _ in range(rounds):
        pistol, knife, kit = (make(db, who, k) for k in (PISTOL, KNIFE, KIT))
        before = values(db, pistol)
        sql, call = end(who, pistol, knife, 10, kit)
        blocker.rows("START TRANSACTION")
        blocker.rows("SELECT id FROM item_attributes WHERE id = %s FOR UPDATE",
                     db.one("SELECT id FROM item_attributes WHERE item_id = %s AND attribute_id = 23", knife))
        result = []

        def run():
            try:
                result.append(victim.one(sql, *call))
            except pymysql.err.MySQLError as e:
                result.append(e)
        thread = threading.Thread(target=run)
        thread.start()
        changed = 0
        # innodb_trx is only made anew when nobody has read it for 0.1 s
        for _ in range(100):
            time.sleep(.12)
            waiting = db.rows("SELECT trx_state = 'LOCK WAIT', trx_rows_modified FROM information_schema.innodb_trx WHERE trx_mysql_thread_id = %s", victim.id)
            if waiting and waiting[0][0]:
                changed = waiting[0][1]
                break
        expect("stands still after some changes", changed > 3, True)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        blocker.rows("ROLLBACK")
        expect("the caller gets an error", isinstance(result[0], pymysql.err.MySQLError), True)
        for _ in range(100):
            time.sleep(.12)
            if not db.rows("SELECT 1 FROM information_schema.innodb_trx WHERE trx_mysql_thread_id = %s", victim.id):
                break
        expect("nothing of it stays", (values(db, pistol), charges(db, knife), there(db, kit)), (before, 10, True))
        expect("asked again it is done", (db.one(sql, *call), values(db, pistol)["slice"], charges(db, knife), there(db, kit)), (1, "damage 20", 9, False))
        victim.connect()


def race(dbs, jobs):
    """As vendor_test.spread, also for statements without an answer."""
    waiting, answers = queue.Queue(), []
    for job in jobs:
        waiting.put(job)

    def run(db):
        while True:
            try:
                _, sql, given = waiting.get_nowait()
            except queue.Empty:
                return
            rows = db.rows(sql, *given)
            if rows:
                answers.append(rows[0][0])

    threads = [threading.Thread(target=run, args=(db,)) for db in dbs]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return answers


def opening(who, crate, knife, uses, contents=(LOCKED, PISTOL)):
    return "SELECT sf_SliceCrate(%s, %s, %s, %s, %s)", (who, crate, knife, uses, json.dumps([{"family": FAMILY[t], "type": t} for t in contents]))


def inside(db, crate):
    return [t for t, in db.rows("SELECT item_type FROM items WHERE parent_id = %s ORDER BY id", crate)]


def whole(db):
    """Every open container has a line in the log, and none of the locked ones is there any more."""
    expect("open containers without a line", db.one("SELECT COUNT(*) FROM items i LEFT JOIN slice_log l ON l.made = i.id WHERE i.item_type = %s AND l.thing_id IS NULL", OPENED), 0)
    expect("lines whose container is still locked", db.one("SELECT COUNT(*) FROM slice_log l JOIN items i ON i.id = l.thing_id WHERE l.made IS NOT NULL"), 0)


def containers(db, dbs, rnd):
    who, other = character(9), character(10)
    crate, knife, bag = (make(db, who, k) for k in (LOCKED, KNIFE, BAG))
    expect("a new one", values(db, crate)[LOCK], "@obj_attr_n:slicable")
    for what, wanted, call in (
            ("no such container", NONE, opening(who, 5, knife, 10)),
            ("a pistol", NONE, opening(who, make(db, who, PISTOL), knife, 10)),
            ("an open one", NONE, opening(who, make(db, who, OPENED, 77), knife, 10)),
            ("somebody else's", ELSEWHERE, opening(who, make(db, other, LOCKED), knife, 10)),
            ("in a factory crate", ELSEWHERE, opening(who, make(db, who, LOCKED, make(db, who, CRATE)), knife, 10)),
            ("no knife", NO_KNIFE, opening(who, crate, 5, 10)),
            ("other charges", NO_KNIFE, opening(who, crate, knife, 9)),
            ("a thing that isn't known", UNKNOWN, ("SELECT sf_SliceCrate(%s, %s, %s, 10, %s)", (who, crate, knife, '[{"family": 10, "type": 2326}, {"family": 10, "type": 99999}]')))):
        expect(what, db.one(call[0], *call[1]), wanted)
    expect("nothing has changed", (there(db, crate), charges(db, knife)), (True, 10))
    db.rows("DELETE FROM items WHERE item_type = %s", OPENED)

    for left, contents, parent in ((9, (), None), (8, (PISTOL,), None), (7, (LOCKED, PISTOL, BAG), bag)):
        crate = make(db, who, LOCKED, parent)
        sql, call = opening(who, crate, knife, left + 1, contents)
        opened = db.one(sql, *call)
        for turn in ("opened", "the answer was lost"):
            expect(f"{turn}: {len(contents)} things", inside(db, opened), list(contents))
            expect(f"{turn}: where it is", db.rows("SELECT parent_id, item_family, item_type, planet_id FROM items WHERE id = %s", opened)[0], (who + INVENTORY, 9, OPENED, 99))
            expect(f"{turn}: the locked one is gone", (there(db, crate), charges(db, knife)), (False, left))
            expect(f"{turn}: looted", {values(db, i).get("looted") for i, in db.rows("SELECT id FROM items WHERE parent_id = %s", opened)}, {"1"} if contents else set())
            expect("the same again", db.one(sql, *call), opened)
        sql, call = opening(other, crate, make(db, other, KNIFE), 10)
        expect("by somebody else", db.one(sql, *call), TWICE)

    # spoilt: that goes the way of weapons, without a kit
    crate = make(db, who, LOCKED)
    sql, call = end(who, crate, knife, 7, 0, "failed", 0, {LOCK: "@obj_attr_n:broken"}, "container")
    for turn in range(2):
        expect("spoilt", (db.one(sql, *call), values(db, crate)[LOCK], values(db, crate)["slice"], charges(db, knife)), (1, "@obj_attr_n:broken", "failed", 6))
    sql, call = opening(who, crate, knife, 6)
    expect("opened after that", db.one(sql, *call), TWICE)
    db.rows("DELETE FROM slice_log WHERE thing_id = %s", crate)
    expect("the mark is enough", db.one(sql, *call), TWICE)
    whole(db)

    for turn in range(5):
        # one container, opened and spoilt 100 times at once, with other contents each time
        crate, knife = make(db, who, LOCKED), make(db, who, KNIFE)
        jobs = [((n,), *(opening(who, crate, knife, 10, (PISTOL,) * (1 + n % 3)) if n % 4 else
                         end(who, crate, knife, 10, 0, "failed", 0, {LOCK: "@obj_attr_n:broken"}, "container"))) for n in range(100)]
        rnd.shuffle(jobs)
        answers, errors = vendor_test.spread(dbs, jobs, again=True)
        opened = db.one("SELECT made FROM slice_log WHERE thing_id = %s", crate)
        expect("one container, 100 times: errors", dict(errors), {})
        expect("one answer for all", set(answers.values()), {opened, TWICE} if opened else {1, TWICE})
        expect("one charge, one container", (charges(db, knife), there(db, crate)), (9, not opened))
        whole(db)

        # taken out of his inventory in the same moment
        crate, knife = make(db, who, LOCKED), make(db, who, KNIFE)
        jobs = [(("open", n), *opening(who, crate, knife, 10)) for n in range(50)]
        jobs.insert(rnd.randrange(10), (("moved", 0), "UPDATE items SET parent_id = %s WHERE id = %s", (other + INVENTORY, crate)))
        answers = race(dbs, jobs)
        expect("opened or handed over", (charges(db, knife), there(db, crate)), (9, False) if max(answers) > 0 else (10, True))
        whole(db)

    # everybody at once, each asked twice
    work = [(character(n), make(db, character(n), LOCKED), make(db, character(n), KNIFE)) for n in range(SMUGGLERS) for _ in range(5)]
    jobs = [((i, turn), *opening(who, crate, knife, 10, (PISTOL, LOCKED, BAG))) for turn in range(2) for i, (who, crate, knife) in enumerate(work)]
    rnd.shuffle(jobs)
    answers, errors = vendor_test.spread(dbs, jobs, again=True)
    expect("200 containers, each asked twice", (len(answers), len(set(answers.values())), min(answers.values()) > 0, dict(errors)), (400, 200, True, {}))
    for i, (who, crate, knife) in enumerate(work):
        expect("opened once", (answers[i, 0] == answers[i, 1], inside(db, answers[i, 0]), charges(db, knife), there(db, crate)), (True, [PISTOL, LOCKED, BAG], 9, False))
    whole(db)


def everybody(db, dbs, rnd):
    """All smugglers at once: a cut each, then the last one, some of the answers lost."""
    work = []
    for n in range(SMUGGLERS):
        who = character(n)
        for _ in range(10):
            work.append((who, make(db, who, PISTOL), make(db, who, KNIFE), make(db, who, KIT)))
    jobs = [((i, turn), "SELECT sf_SliceUse(%s, %s, 10)", (who, knife)) for turn in range(2) for i, (who, _, knife, _) in enumerate(work)]
    rnd.shuffle(jobs)
    answers, errors = vendor_test.spread(dbs, jobs, again=True)
    expect("400 first cuts, each asked twice", (set(answers.values()), dict(errors)), ({9}, {}))
    jobs = [((i, turn), *end(who, pistol, knife, 9, kit, "damage", 20)) for turn in range(2) for i, (who, pistol, knife, kit) in enumerate(work)]
    rnd.shuffle(jobs)
    answers, errors = vendor_test.spread(dbs, jobs, again=True)
    expect("400 last cuts, each asked twice", (set(answers.values()), dict(errors)), ({1}, {}))
    for who, pistol, knife, kit in work:
        got = values(db, pistol)
        expect("sliced once", (got[MIN], got[MAX], got["slice"], charges(db, knife), there(db, kit)), ("20", "42", "damage 20", 8, False))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    setup(db)
    dbs = [Db() for _ in range(CONNECTIONS)]
    for name, part in (("tools", lambda: tools(db)), ("refusals", lambda: refusals(db)), ("both wires", lambda: both_wires(db)), ("results", lambda: results(db)),
                       ("contests", lambda: contests(db, dbs, rnd)), ("killed", lambda: killed(db)), ("everybody", lambda: everybody(db, dbs, rnd)), ("containers", lambda: containers(db, dbs, rnd))):
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
