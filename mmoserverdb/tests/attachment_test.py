#!/usr/bin/env python3
"""Tests what the database does when an attachment is put on a piece of clothes or armor (sf_AttachmentInsert, migration 199),
with many connections at once: every refusal; one attachment onto two pieces, two onto the last socket; pieces and attachments that
change hands meanwhile; connections killed in between. An attachment is gone if, and only if, its mod is on a piece and
a socket is filled.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    attachment_test.py --port 3310 [--seed 1] [--rounds 100]

Needs PyMySQL (as the portal does). How often attachments drop and what is on them: loot_rates_test.py.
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
ARMOR, CLOTHING = 3470, 3471
JACKET, HELMET, SKIRT, RING, BACKPACK = 549, 512, 578, 726, 788
MOST = 6
MODS = ("aim", "block", "dodge", "warcry", "surveying", "rifle_speed", "pistol_speed", "melee_defense")


def line(mod):
    return f"cat_skill_mod_bonus.@stat_n:{mod}"


def make(db, who, kind, sockets=None, mods=(), parent=None):
    """A thing in his inventory, or where `parent` says; as the zone makes them."""
    thing = db.one("SELECT sf_DefaultItemCreate(%s, %s, %s, 0, 99, 0, 0, 0, '')", 9 if kind in (ARMOR, CLOTHING) else 7, kind, parent or who + INVENTORY)
    lines = ([("sockets", sockets)] if sockets is not None else []) + [(line(mod), value) for mod, value in mods]
    for place, (name, value) in enumerate(lines):
        db.rows("DELETE v FROM item_attributes v JOIN attributes a ON a.id = v.attribute_id WHERE v.item_id = %s AND a.name = %s", thing, name)
        db.rows("INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT %s, id, %s, %s FROM attributes WHERE name = %s", thing, value, 20 + place, name)
    return thing


def insert(who, attachment, piece, mod, value, again=0):
    return "SELECT sf_AttachmentInsert(%s, %s, %s, %s, %s, %s, %s)", (who, attachment, piece, line(mod), value, MOST, again)


def there(db, thing):
    return db.one("SELECT COUNT(*) FROM items WHERE id = %s", thing) == 1


def state(db, piece):
    """Its free sockets and its mods."""
    values = loot_test.values(db, piece)
    return values.get("sockets"), {name.split(":")[1]: int(value) for name, value in values.items() if name.startswith("cat_skill")}


def one_by_one(db):
    who, other = character(0), character(1)
    jacket = make(db, who, JACKET, 4)
    usual = len(loot_test.values(db, jacket))

    def put(what, wanted, attachment, piece, mod, value, again=0, by=who):
        sql, call = insert(by, attachment, piece, mod, value, again)
        before = state(db, piece), there(db, attachment)
        expect(what, db.one(sql, *call), wanted)
        if wanted < 0:
            expect(what + ": nothing changed", (state(db, piece), there(db, attachment)), before)
        else:
            expect(what + ": the attachment is gone", there(db, attachment), False)

    tape = make(db, who, CLOTHING, mods=[("aim", 12), ("block", 4)])
    put("another value than it has", -1, tape, jacket, "aim", 25)
    put("a mod it hasn't got", -1, tape, jacket, "dodge", 12)
    put("no mod at all", -1, tape, jacket, "nope", 12)
    put("somebody else's hand", -12, tape, jacket, "aim", 12, by=other)
    put("a socket is free", 1, tape, jacket, "aim", 12)
    expect("one mod and one socket less", state(db, jacket), ("3", {"aim": 12}))
    expect("one line more", len(loot_test.values(db, jacket)), usual + 1)
    expect("the attachment's lines are gone", db.one("SELECT COUNT(*) FROM item_attributes WHERE item_id = %s", tape), 0)
    put("the same again, as something new", -1, tape, jacket, "aim", 12)
    sql, call = insert(who, tape, jacket, "aim", 12, 1)
    expect("the same again, because the answer was lost", (db.one(sql, *call), state(db, jacket)), (1, ("3", {"aim": 12})))
    sql, call = insert(who, tape, jacket, "block", 4, 1)
    expect("the answer to something else", db.one(sql, *call), -1)

    for value in (11, 12):
        put(f"{value} where there are 12", -5, make(db, who, CLOTHING, mods=[("aim", value)]), jacket, "aim", value)
    put("15 where there are 12", 1, make(db, who, CLOTHING, mods=[("aim", 15)]), jacket, "aim", 15)
    expect("the higher one, not both", state(db, jacket), ("2", {"aim": 15}))
    put("a negative one", -5, make(db, who, CLOTHING, mods=[("dodge", -3)]), jacket, "dodge", -3)
    put("an armor attachment on a jacket", -3, make(db, who, ARMOR, mods=[("dodge", 3)]), jacket, "dodge", 3)
    helmet = make(db, who, HELMET, 1)
    put("a clothing attachment on a helmet", -3, make(db, who, CLOTHING, mods=[("dodge", 3)]), helmet, "dodge", 3)
    put("an armor attachment on a helmet", 1, make(db, who, ARMOR, mods=[("dodge", 3)]), helmet, "dodge", 3)
    put("its last socket is filled", -4, make(db, who, ARMOR, mods=[("aim", 3)]), helmet, "aim", 3)
    for what, kind in (("a skirt", SKIRT), ("a ring", RING), ("a backpack", BACKPACK)):
        put(what, -3, make(db, who, CLOTHING, mods=[("aim", 3)]), make(db, who, kind, 4), "aim", 3)
    put("armor that wasn't crafted here has a dash", -4, make(db, who, ARMOR, mods=[("aim", 3)]), make(db, who, HELMET, "-"), "aim", 3)
    put("a jacket without sockets", -4, make(db, who, CLOTHING, mods=[("aim", 3)]), make(db, who, JACKET), "aim", 3)
    put("a piece that isn't there", -2, make(db, who, CLOTHING, mods=[("aim", 3)]), 5, "aim", 3)
    put("a jacket as an attachment", -1, make(db, who, JACKET, 1), jacket, "aim", 3)

    full = make(db, who, JACKET, 4, [(mod, 1) for mod in MODS[:6]])
    put("a seventh mod", -5, make(db, who, CLOTHING, mods=[(MODS[6], 25)]), full, MODS[6], 25)
    put("one of the six, higher", 1, make(db, who, CLOTHING, mods=[(MODS[2], 9)]), full, MODS[2], 9)
    expect("still six", (len(state(db, full)[1]), state(db, full)[0]), (6, "3"))

    # a server's connection doesn't choose a collation, and newer databases have another one by themselves
    server = pymysql.connect(host=base.args.host, port=base.args.port, user=base.args.user, password=base.args.password, database="swganh", autocommit=True)
    sql, call = insert(who, make(db, who, CLOTHING, mods=[("aim", 3)]), make(db, who, JACKET, 1), "aim", 3)
    with server.cursor() as cursor:
        cursor.execute(sql, call)
        expect("from a server", cursor.fetchone()[0], 1)
    server.close()

    # where they may be
    bag = make(db, who, BACKPACK, parent=who)
    for what, wanted, at in (("worn", 1, who), ("in the bag on his back", 1, bag), ("in his bank", -12, who + 4), ("with somebody else", -12, other + INVENTORY),
                             ("worn by somebody else", -12, other), ("on the bazaar", -12, 3)):
        put("a piece " + what, wanted, make(db, who, CLOTHING, mods=[("aim", 3)]), make(db, who, JACKET, 1, parent=at), "aim", 3)
        if at != who:
            put("an attachment " + what, wanted, make(db, who, CLOTHING, mods=[("aim", 3)], parent=at), make(db, who, JACKET, 1), "aim", 3)
    crate = db.one("SELECT sf_DefaultItemCreate(30, 2779, %s, 0, 99, 0, 0, 0, '')", who + INVENTORY)
    put("the pattern in a factory crate", -12, make(db, who, CLOTHING, mods=[("aim", 3)]), make(db, who, JACKET, 1, parent=crate), "aim", 3)

    copy = db.one("SELECT sf_DefaultItemCreatebyTangibleTemplate(%s, %s)", who + INVENTORY, full)
    expect("a factory's copy has the sockets and mods of its pattern", state(db, copy), state(db, full))


def contests(db, dbs, rnd, rounds):
    """The same moment: one attachment onto two pieces; two onto the last socket; the same twice."""
    who = character(0)
    errors = collections.Counter()

    def race(calls):
        answers, wrong = vendor_test.spread(dbs[:len(calls)], [((n,), *call) for n, call in enumerate(calls)], again=True)
        errors.update(wrong)
        return sorted(answers.values())

    for n in range(rounds):
        tape, a, b = make(db, who, CLOTHING, mods=[("aim", 9)]), make(db, who, JACKET, 2), make(db, who, JACKET, 2)
        expect("one attachment onto two: one wins", race([insert(who, tape, a, "aim", 9), insert(who, tape, b, "aim", 9)]), [-1, 1])
        expect("and only one has it", sorted([state(db, a), state(db, b)], key=str), [("1", {"aim": 9}), ("2", {})])

        one, two, piece = make(db, who, CLOTHING, mods=[("aim", 9)]), make(db, who, CLOTHING, mods=[("dodge", 8)]), make(db, who, JACKET, 1)
        expect("two onto the last socket: one wins", race([insert(who, one, piece, "aim", 9), insert(who, two, piece, "dodge", 8)]), [-4, 1])
        expect("and one is left", (there(db, one) + there(db, two), state(db, piece)[0], len(state(db, piece)[1])), (1, "0", 1))

        tape, piece = make(db, who, CLOTHING, mods=[("aim", 9)]), make(db, who, JACKET, 4)
        expect("eight times the same", race([insert(who, tape, piece, "aim", 9)] * 8), [-1] * 7 + [1])
        expect("one socket", state(db, piece), ("3", {"aim": 9}))
        # both ways round, so that nobody waits for the other
        tapes, pieces = [make(db, who, CLOTHING, mods=[("aim", 9)]) for _ in range(4)], [make(db, who, JACKET, 1) for _ in range(4)]
        answers = race([insert(who, t, p, "aim", 9) for t in tapes for p in rnd.sample(pieces, 4)])
        expect("four onto four, everyone onto each: four go in", answers.count(1), 4)
        expect("all gone, all full", (sum(there(db, t) for t in tapes), [state(db, p) for p in pieces]), (0, [("0", {"aim": 9})] * 4))
    expect("errors", dict(errors), {})


def crowd(db, dbs, rnd, jobs_each=4000):
    """Everything at once, and meanwhile the things are moved to others and back."""
    people = [character(n) for n in range(4)]
    pieces = [make(db, rnd.choice(people), JACKET, 4) for _ in range(40)]
    tapes = {}
    for _ in range(400):
        mods = [(mod, rnd.randint(1, 25)) for mod in rnd.sample(MODS, rnd.randint(1, 3))]
        tapes[make(db, rnd.choice(people), CLOTHING, mods=mods)] = mods
    jobs = []
    for n in range(jobs_each):
        tape, piece = rnd.choice(list(tapes)), rnd.choice(pieces)
        jobs.append((("put", n, tape, piece), *insert(rnd.choice(people), tape, piece, *rnd.choice(tapes[tape]))))
        if n % 5 == 0:
            thing, to = rnd.choice((tape, piece)), rnd.choice(people)
            # a trade: the row goes to the partner
            jobs.append((("moved", n), "UPDATE items SET parent_id = %s WHERE id = %s", (to + rnd.choice((INVENTORY, 0)), thing)))
    answers, errors = collections.Counter(), collections.Counter()
    won = {}

    def run(connection, mine):
        for key, sql, call in mine:
            try:
                rows = connection.rows(sql, *call)
                if key[0] == "put":
                    answers[rows[0][0]] += 1
                    if rows[0][0] == 1:
                        expect("each attachment once", won.setdefault(key[2], key[3]), key[3])
            except pymysql.err.Error as e:
                errors[str(e.args)] += 1
    threads = [threading.Thread(target=run, args=(d, jobs[i::len(dbs)])) for i, d in enumerate(dbs)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    print("  answers", dict(answers))
    expect("errors", dict(errors), {})
    gone = [tape for tape in tapes if not there(db, tape)]
    expect("gone are those that went in", sorted(gone), sorted(won))
    into = collections.Counter(won.values())
    for piece in pieces:
        sockets, mods = state(db, piece)
        expect("its sockets", int(sockets), 4 - into[piece])
        expect("no more mods than were put in", len(mods) <= into[piece], True)
        for mod, value in mods.items():
            expect("the highest of each", value in [v for tape, at in won.items() if at == piece for m, v in tapes[tape] if m == mod], True)


def killed(db, rnd, rounds=60):
    """Connections killed at any moment: in or not in, never half."""
    who, done = character(2), 0
    for _ in range(rounds):
        victim = Db()
        pairs = [(make(db, who, CLOTHING, mods=[("aim", 7)]), make(db, who, JACKET, 1)) for _ in range(12)]

        def run():
            try:
                for tape, piece in pairs:
                    sql, call = insert(who, tape, piece, "aim", 7)
                    victim.one(sql, *call)
            except pymysql.err.MySQLError:
                pass
        thread = threading.Thread(target=run)
        thread.start()
        time.sleep(rnd.random() * .012)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        time.sleep(.02)
        for tape, piece in pairs:
            gone = not there(db, tape)
            done += gone
            expect("all of it or nothing", state(db, piece), ("0", {"aim": 7}) if gone else ("1", {}))
            if gone:
                sql, call = insert(who, tape, piece, "aim", 7, 1)
                expect("asked again after a lost answer", db.one(sql, *call), 1)
    expect("some went in, some didn't", 0 < done < rounds * 12, True)
    print(f"  {done} of {rounds * 12} went in")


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
    dbs = [Db() for _ in range(CONNECTIONS)]
    for name, part in (("one by one", lambda: one_by_one(db)), ("contests", lambda: contests(db, dbs, rnd, args.rounds)), ("crowd", lambda: crowd(db, dbs, rnd)),
                       ("killed", lambda: killed(db, rnd))):
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
