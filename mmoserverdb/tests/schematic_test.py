#!/usr/bin/env python3
"""Tests what the database does when a schematic is learned from a thing and used up (sf_SchematicLearn, sf_SchematicUse, sf_SchematicMade,
sf_SchematicsRestore; migration 243), with many connections at once: every refusal; the same thing taught twice, two things for one schematic,
things that change hands meanwhile; connections killed in between. A thing is gone if, and only if, its schematic was learned from it, and
every use makes at most one thing.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    schematic_test.py --port 3310 [--seed 1] [--rounds 100]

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

CONNECTIONS = 16      # as many as a server has
BELT, DRESS, APRON = 3513, 3512, 3511


def thing(db, who, kind, parent=None):
    return db.one("SELECT sf_DefaultItemCreate(9, %s, %s, 0, 99, 0, 0, 0, '')", kind, parent or who + INVENTORY)


def there(db, item):
    return db.one("SELECT COUNT(*) FROM items WHERE id = %s", item) == 1


def book(db, who):
    """schematic: uses, session"""
    return {row[0]: row[1:] for row in db.rows("SELECT schematic, uses, crafting FROM character_schematics WHERE character_id = %s", who)}


def learn(who, item, what, again=0):
    return "SELECT sf_SchematicLearn(%s, %s, %s, %s)", (who, item, what, again)


def one_by_one(db, of):
    who, other = character(0), character(1)
    belt, dress = of[BELT][0], of[DRESS][0]

    def ask(what, wanted, item, schematic, again=0, by=who):
        before = book(db, by), there(db, item)
        sql, call = learn(by, item, schematic, again)
        expect(what, db.one(sql, *call), wanted)
        if wanted < 0:
            expect(what + ": nothing changed", (book(db, by), there(db, item)), before)

    first = thing(db, who, BELT)
    ask("another thing's schematic", -3, first, dress)
    ask("one that nobody can learn", -3, first, 5)
    ask("somebody else's", -12, first, belt, by=other)
    ask("learned", 1, first, belt)
    expect("used up, three uses", (there(db, first), book(db, who)), (False, {belt: (3, 0)}))
    ask("asked again after a lost answer", 1, first, belt, 1)
    ask("the same thing once more", -1, first, belt)
    ask("known already", -4, thing(db, who, BELT), belt)
    bag = db.one("SELECT sf_DefaultItemCreate(7, 788, %s, 0, 99, 0, 0, 0, '')", who)
    ask("in the bag on his back", 1, thing(db, who, DRESS, bag), dress)
    for what, at in (("in the bank", other + 4), ("worn", other), ("on the bazaar", 3)):
        ask("one " + what, -12, thing(db, other, DRESS, at), dress, by=other)

    def use(session):
        return db.one("SELECT sf_SchematicUse(%s, %s, %s)", who, belt, session)

    expect("a use", (use(70), use(70), book(db, who)[belt]), (2, 2, (2, 70)))
    expect("made", (db.one("SELECT sf_SchematicMade(%s, 70, 1)", who), book(db, who)[belt]), (1, (2, 0)))
    expect("given up", (use(71), db.one("SELECT sf_SchematicMade(%s, 71, 0)", who), book(db, who)[belt]), (1, 1, (1, 0)))
    expect("the last", (use(72), book(db, who)[belt], use(73)), (0, (0, 72), -1))
    expect("given back after a crash", (db.one("SELECT sf_SchematicsRestore(%s)", who), book(db, who)[belt], db.one("SELECT sf_SchematicsRestore(%s)", who)), (1, (1, 0), 0))
    # the transaction that makes the thing, late
    item = thing(db, who, BELT)

    def make(session):
        return f"UPDATE items SET parent_id = 7 WHERE id = {item}$$SET @made = sf_SchematicMade({who},{session},1)$$"

    expect("what was given back makes nothing", (db.one("CALL sp_MultiTransaction(%s)", make(72)), db.one("SELECT parent_id FROM items WHERE id = %s", item)), (2, who + INVENTORY))
    use(74)
    expect("what wasn't does", (db.one("CALL sp_MultiTransaction(%s)", make(74)), db.one("SELECT parent_id FROM items WHERE id = %s", item)), (0, 7))
    expect("and is gone with the last use", belt in book(db, who), False)
    expect("then it can be learned again", db.one(*[x for part in learn(who, thing(db, who, BELT), belt) for x in (part if isinstance(part, tuple) else (part,))]), 1)
    expect("without a thing", db.one("SELECT sf_SchematicLearn(%s, 0, %s, 0)", other, belt), 1)


def contests(db, dbs, of, rounds):
    """The same moment: one thing eight times, two things for one schematic, one thing for four, two sessions for the last use."""
    errors = collections.Counter()
    who = character(2)

    def race(calls):
        answers, wrong = vendor_test.spread(dbs[:len(calls)], [((n,), *call) for n, call in enumerate(calls)], again=True)
        errors.update(wrong)
        return sorted(answers.values())

    for _ in range(rounds):
        db.rows("DELETE FROM character_schematics WHERE character_id = %s", who)
        one = thing(db, who, BELT)
        expect("eight times the same", race([learn(who, one, of[BELT][0])] * 8), [-1] * 7 + [1])
        db.rows("DELETE FROM character_schematics WHERE character_id = %s", who)
        two = [thing(db, who, BELT) for _ in range(2)]
        expect("two for one schematic", (race([learn(who, x, of[BELT][0]) for x in two]), sum(there(db, x) for x in two)), ([-4, 1], 1))
        apron = thing(db, who, APRON)
        expect("one for four kinds", (race([learn(who, apron, x) for x in of[APRON]]), len([x for x in book(db, who) if x in of[APRON]])), ([-1, -1, -1, 1], 1))
        db.rows("UPDATE character_schematics SET uses = 1 WHERE character_id = %s", who)
        expect("the last use, four sessions", race([("SELECT sf_SchematicUse(%s, %s, %s)", (who, of[BELT][0], 100 + n)) for n in range(4)]), [-1, -1, -1, 0])
    expect("errors", dict(errors), {})


def crowd(db, dbs, of, rnd, jobs_each=3000):
    """Learned while the things are given away and back."""
    people, kinds = [character(n) for n in range(4, 8)], [BELT, DRESS, APRON]
    things = {thing(db, rnd.choice(people), kind): kind for kind in kinds for _ in range(12)}
    jobs = []
    for n in range(jobs_each):
        item = rnd.choice(list(things))
        jobs.append((("learn", n), *learn(rnd.choice(people), item, rnd.choice(of[things[item]]))))
        jobs.append((("moved", n), "UPDATE items SET parent_id = %s WHERE id = %s", (rnd.choice(people) + INVENTORY, rnd.choice(list(things)))))
    answers, errors = collections.Counter(), collections.Counter()

    def run(connection, mine):
        for key, sql, call in mine:
            try:
                try:
                    rows = connection.rows(sql, *call)
                except pymysql.err.OperationalError as e:
                    if e.args[0] != 1213:
                        raise
                    rows = connection.rows(sql, *call)      # a deadlock undoes it all; the zone asks once more, too
                if key[0] == "learn":
                    answers[rows[0][0]] += 1
            except pymysql.err.Error as e:
                errors[str(e.args)] += 1
    threads = [threading.Thread(target=run, args=(d, jobs[i::len(dbs)])) for i, d in enumerate(dbs)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    print("  answers", dict(answers))
    expect("errors", dict(errors), {})
    for kind in kinds:
        gone = sum(not there(db, item) for item, of_kind in things.items() if of_kind == kind)
        expect("as many learned as things are gone", sum(x in of[kind] for who in people for x in book(db, who)), gone)
    expect("as many as were told", sum(len(book(db, who)) for who in people), answers[1])


def killed(db, of, rnd, rounds=60):
    """Connections killed at any moment: learned and gone, or neither; made and used, or neither."""
    who, done, made = character(9), 0, 0
    for n in range(rounds):
        db.rows("DELETE FROM character_schematics WHERE character_id = %s", who)
        victim = Db()
        items = [(thing(db, who, kind), schematic) for kind in (BELT, DRESS) for schematic in of[kind]] + [(thing(db, who, APRON), schematic) for schematic in of[APRON]]
        bottles = [thing(db, who, BELT, 7) for _ in range(3)]

        def run():
            try:
                for item, schematic in items:
                    sql, call = learn(who, item, schematic)
                    victim.one(sql, *call)
                for i, bottle in enumerate(bottles):
                    if victim.one("SELECT sf_SchematicUse(%s, %s, %s)", who, items[0][1], 1000 + i) >= 0:
                        victim.one("CALL sp_MultiTransaction(%s)", f"UPDATE items SET parent_id = {who + INVENTORY} WHERE id = {bottle}$$SET @made = sf_SchematicMade({who},{1000 + i},1)$$")
            except pymysql.err.MySQLError:
                pass
        thread = threading.Thread(target=run)
        thread.start()
        time.sleep(rnd.random() * .016)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        time.sleep(.02)
        db.one("SELECT sf_SchematicsRestore(%s)", who)
        has = book(db, who)
        for item, schematic in items[1:]:
            gone = not there(db, item)
            done += gone
            expect("learned and gone, or neither", schematic in has, gone)
        out = sum(db.one("SELECT parent_id FROM items WHERE id = %s", bottle) != 7 for bottle in bottles)
        made += out
        if not there(db, items[0][0]):
            expect("a use for each thing that was made", has.get(items[0][1], (0,))[0], 3 - out)
    expect("some were learned, some not", 0 < done < rounds * 5, True)
    print(f"  {done} of {rounds * 5} learned, {made} of {rounds * 3} made")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    parser.add_argument("--rounds", type=int, default=100)
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    loot_test.setup(db)
    of = collections.defaultdict(list)
    for kind, schematic in db.rows("SELECT item_type_id, schematic FROM schematic_items ORDER BY 1, 2"):
        of[kind].append(schematic)
    dbs = [Db() for _ in range(CONNECTIONS)]
    for name, part in (("one by one", lambda: one_by_one(db, of)), ("contests", lambda: contests(db, dbs, of, args.rounds)), ("crowd", lambda: crowd(db, dbs, of, rnd)),
                       ("killed", lambda: killed(db, of, rnd))):
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
