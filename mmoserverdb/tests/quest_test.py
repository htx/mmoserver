#!/usr/bin/env python3
"""Tests what the database does when quests are taken, brought on and paid (sf_QuestStart, sf_QuestStep, migration 230),
with many connections at once: every refusal; the same step from many connections; rewards beside other changes of the same
credits, experience and standing; connections killed in between. A step's reward is there if, and only if, the step is over.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    quest_test.py --port 3310 [--seed 1] [--rounds 100]

Needs PyMySQL (as the portal does).
"""
import argparse
import collections
import json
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
ONCE, AGAIN, SLOW, NONE = 9001, 9002, 9003, 9009
XP, FACTION, BADGE, SCROLL = 5, 37, 40, 3401
MOST = 2147483647


def pay(credits=100, xp=30, standing=5, badge=True, things=2):
    return ([{"kind": "credits", "amount": credits}] + ([{"kind": "badge", "id": BADGE}] if badge else [])
            + [{"kind": "experience", "id": XP, "amount": xp}, {"kind": "faction", "id": FACTION, "amount": standing},
               {"kind": "command", "id": 0, "name": "startdance+theatrical"}, {"kind": "item", "family": 9, "id": SCROLL, "amount": things}])


def start(who, quest, step=1):
    return "SELECT sf_QuestStart(%s, %s, %s)", (who, quest, step)


def step(who, quest, taken, at, to, reward=(), state="active", wait=0):
    return "SELECT sf_QuestStep(%s, %s, %s, %s, %s, %s, %s, %s)", (who, quest, taken, at, state, to, wait, json.dumps(list(reward)))


def purse(db, who):
    """Credits, experience, standing, badges, commands and things."""
    return tuple(int(db.one(sql, who)) for sql in (
        f"SELECT credits FROM inventories WHERE id = %s + {INVENTORY}",
        f"SELECT IFNULL(SUM(value), 0) FROM character_xp WHERE character_id = %s AND xp_id = {XP}",
        f"SELECT IFNULL(SUM(value), 0) FROM character_faction WHERE character_id = %s AND faction_id = {FACTION}",
        "SELECT COUNT(*) FROM character_badges WHERE character_id = %s", "SELECT COUNT(*) FROM character_learned_commands WHERE character_id = %s",
        f"SELECT COUNT(*) FROM items WHERE parent_id = %s + {INVENTORY}"))


def at(db, who, quest):
    rows = db.rows("SELECT state, step, times_taken, times_done, paid_step FROM character_quests WHERE character_id = %s AND quest_id = %s", who, quest)
    return rows[0] if rows else None


def counted(db, who, quest):
    return db.one("SELECT COUNT(*) FROM character_quest_counts WHERE character_id = %s AND quest_id = %s", who, quest)


def setup(db):
    loot_test.setup(db)
    db.rows("DELETE FROM character_quests")
    db.rows("REPLACE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES (%s, 'test_once', 0, 0), (%s, 'test_again', 1, 0), (%s, 'test_slow', 1, 600)", ONCE, AGAIN, SLOW)


def one_by_one(db):
    who = character(0)

    def do(what, call, wanted, now=None, got=None):
        before = purse(db, who)
        answer = db.one(call[0], *call[1])
        expect(what, int(str(answer).split()[0]), wanted)
        if now:
            expect(what + ": where he is", at(db, who, call[1][1]), now)
        expect(what + ": what he got", tuple(b - a for a, b in zip(before, purse(db, who))), got or (0,) * 6)
        return answer

    do("no such quest", start(who, NONE), -1)
    expect("and nothing is left of it", at(db, who, NONE), None)
    do("a step of what he hasn't taken", step(who, ONCE, 1, 1, 2, pay()), -2)
    do("take it", start(who, ONCE), 1, ("active", 1, 1, 0, 0))
    do("take it again", start(who, ONCE), -2, ("active", 1, 1, 0, 0))
    db.rows("INSERT INTO character_quest_counts VALUES (%s, %s, 7, 3)", who, ONCE)
    for what, call in (("from another step", step(who, ONCE, 1, 2, 3, pay())), ("of another time", step(who, ONCE, 2, 1, 2, pay()))):
        do(what, call, -2, ("active", 1, 1, 0, 0))
    db.rows("UPDATE inventories SET credits = %s WHERE id = %s", MOST - 99, who + INVENTORY)
    do("more credits than can be carried", step(who, ONCE, 1, 1, 2, pay()), -4, ("active", 1, 1, 0, 0))
    expect("what he counted is still there", counted(db, who, ONCE), 1)
    db.rows("UPDATE inventories SET credits = 0 WHERE id = %s", who + INVENTORY)
    answer = do("the first step", step(who, ONCE, 1, 1, 2, pay()), 1, ("active", 2, 1, 0, 1), (100, 30, 5, 1, 1, 2))
    things = [int(n) for n in answer.split()[1:]]
    expect("its things", [db.one("SELECT parent_id FROM items WHERE id = %s", n) for n in things], [who + INVENTORY] * 2)
    expect("nothing counted for the next", counted(db, who, ONCE), 0)
    do("the first step again", step(who, ONCE, 1, 1, 2, pay()), -2, ("active", 2, 1, 0, 1))
    do("back pays nothing", step(who, ONCE, 1, 2, 1, pay()), 2, ("active", 1, 1, 0, 1))
    do("and on again neither", step(who, ONCE, 1, 1, 2, pay()), 2, ("active", 2, 1, 0, 1))
    do("give up", step(who, ONCE, 1, 2, 2, (), "abandoned"), 1, ("abandoned", 2, 1, 0, 1))
    do("take it anew", start(who, ONCE), 2, ("active", 1, 2, 0, 1))
    do("the first step isn't paid twice", step(who, ONCE, 2, 1, 2, pay()), 2, ("active", 2, 2, 0, 1))
    do("fail, and wait", step(who, ONCE, 2, 2, 2, (), "failed", int(time.time()) + 600), 1, ("failed", 2, 2, 0, 1))
    do("too early", start(who, ONCE), -4, ("failed", 2, 2, 0, 1))
    db.rows("UPDATE character_quests SET wait_until = 1 WHERE character_id = %s", who)
    do("later", start(who, ONCE, 2), 3, ("active", 2, 3, 0, 1))
    do("the end", step(who, ONCE, 3, 2, 2, pay(badge=False, things=0), "done"), 1, ("done", 2, 3, 1, 0), (100, 30, 5, 0, 0, 0))
    do("done for good", start(who, ONCE), -3, ("done", 2, 3, 1, 0))
    for n in (1, 2):
        do("one to repeat", start(who, AGAIN), n, ("active", 1, n, n - 1, 0))
        do("pays each time", step(who, AGAIN, n, 1, 1, pay(things=0), "done"), 1, ("done", 1, n, n, 0), (100, 30, 5, 0, 0, 0))
    do("one to repeat later", start(who, SLOW), 1)
    do("is done", step(who, SLOW, 1, 1, 1, (), "done"), 1, ("done", 1, 1, 1, 0))
    do("and has to wait", start(who, SLOW), -4)
    # what the database refuses in the middle takes back the rest
    do("take one", start(who, AGAIN), 3)
    before = purse(db, who)
    call = step(who, AGAIN, 3, 1, 2, pay() + [{"kind": "experience", "id": 9999, "amount": 1}])
    try:
        db.one(call[0], *call[1])
        expect("experience that doesn't exist is an error", True, False)
    except pymysql.err.MySQLError:
        pass
    expect("and nothing else is paid", (purse(db, who), at(db, who, AGAIN)[1]), (before, 1))


def contests(db, dbs, rnd, rounds):
    """The same call from all connections: one goes through."""
    errors = collections.Counter()

    def race(calls):
        answers, wrong = vendor_test.spread(dbs, [((n,), *call) for n, call in enumerate(calls)], again=True)
        errors.update(wrong)
        return collections.Counter(int(str(a).split()[0]) for a in answers.values())

    for n in range(rounds):
        who, taken = character(1 + n % 8), 1 + n // 8
        expect("taken by one", race([start(who, AGAIN)] * CONNECTIONS), {taken: 1, -2: CONNECTIONS - 1})
        before = purse(db, who)
        expect("one step onward", race([step(who, AGAIN, taken, 1, 2, pay(badge=False))] * CONNECTIONS), {1: 1, -2: CONNECTIONS - 1})
        expect("paid once", tuple(b - a for a, b in zip(before, purse(db, who)))[:3], (100, 30, 5))
        # to the end, given up and failed at once: one of them happens
        ends = race([step(who, AGAIN, taken, 2, 2, pay(badge=False), "done")] * 5 + [step(who, AGAIN, taken, 2, 2, (), "abandoned")] * 5 + [step(who, AGAIN, taken, 2, 2, (), "failed")] * 5)
        expect("one end", ends, {1: 1, -2: 14})
        done = at(db, who, AGAIN)[0] == "done"
        expect("paid if it is done", purse(db, who)[0] - before[0], 200 if done else 100)
    expect("errors", dict(errors), {})


def crowd(db, dbs, rnd, each=400):
    """Everybody plays, and meanwhile fights, sells and loses standing: every credit and every point is accounted for."""
    people = [character(n) for n in range(10, 10 + CONNECTIONS)]
    for who in people:
        db.rows("INSERT IGNORE INTO character_xp VALUES (%s, %s, 0)", who, XP)
    before = {who: purse(db, who) for who in people}
    due, errors, lock = {who: [0] * 6 for who in people}, collections.Counter(), threading.Lock()

    def owe(who, *amounts):
        with lock:
            due[who] = [a + b for a, b in zip(due[who], amounts)]

    reward = [r for r in pay(7, 3, 2, False, 1) if r["kind"] != "command"]

    def play(connection, who, own):
        for _ in range(each):
            try:
                taken = connection.one(*start(who, AGAIN)[:1], *start(who, AGAIN)[1])
                here = 1
                for there in range(2, 2 + own.randint(1, 3)):
                    connection.rows("INSERT INTO character_quest_counts VALUES (%s, %s, %s, 1) ON DUPLICATE KEY UPDATE count = count + 1", who, AGAIN, there)
                    if at(connection, who, AGAIN)[4] < here:
                        owe(who, 7, 3, 2, 0, 0, 1)
                    call = step(who, AGAIN, taken, here, there, reward)
                    connection.one(call[0], *call[1])
                    here = there
                state = own.choice(("done", "failed", "abandoned"))
                if state == "done" and at(connection, who, AGAIN)[4] < here:
                    owe(who, 11, 0, 0, 0, 0, 0)
                call = step(who, AGAIN, taken, here, here, [{"kind": "credits", "amount": 11}], state)
                connection.one(call[0], *call[1])
            except pymysql.err.MySQLError as e:
                errors[str(e.args)] += 1

    def disturb(connection, own):
        for _ in range(each * 4):
            who, n = own.choice(people), own.randint(1, 9)
            try:
                which = own.randrange(3)
                if which == 0:
                    connection.rows("UPDATE inventories SET credits = credits + %s WHERE id = %s", n, who + INVENTORY)
                elif which == 1:
                    connection.rows("UPDATE character_xp SET value = value + %s WHERE character_id = %s AND xp_id = %s", n, who, XP)
                else:
                    connection.rows("INSERT INTO character_faction (character_id, faction_id, value) VALUES (%s, %s, %s) ON DUPLICATE KEY UPDATE value = value + VALUES(value)", who, FACTION, n)
                owe(who, *[n if i == which else 0 for i in range(6)])
            except pymysql.err.MySQLError as e:
                errors[str(e.args)] += 1

    more = [Db() for _ in range(4)]
    threads = [threading.Thread(target=play, args=(d, who, random.Random(who))) for d, who in zip(dbs, people)] + [threading.Thread(target=disturb, args=(d, random.Random(i))) for i, d in enumerate(more)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    expect("errors", dict(errors), {})
    for who in people:
        expect("all accounted for", tuple(b - a for a, b in zip(before[who], purse(db, who))), tuple(due[who]))
    print(f"  {sum(d[0] for d in due.values())} credits, {sum(d[5] for d in due.values())} things")


def killed(db, rnd, rounds=80):
    """Connections killed at any moment: the step is over and paid, or neither."""
    who = character(9)
    went = 0
    for _ in range(rounds):
        victim = Db()
        db.rows("DELETE FROM character_quests WHERE character_id = %s", who)
        db.rows("DELETE FROM character_learned_commands WHERE character_id = %s", who)
        db.rows("DELETE FROM character_badges WHERE character_id = %s", who)
        db.rows("DELETE FROM items WHERE parent_id = %s", who + INVENTORY)
        db.one(start(who, ONCE)[0], *start(who, ONCE)[1])
        before = purse(db, who)

        def run():
            try:
                for n in range(1, 40):
                    call = step(who, ONCE, 1, n, n + 1, pay(badge=n % 2 == 0))
                    victim.cur.execute(*call)
                    victim.cur.fetchall()
            except pymysql.err.Error:
                pass
        thread = threading.Thread(target=run)
        thread.start()
        time.sleep(rnd.random() * .04)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        time.sleep(.03)
        over = at(db, who, ONCE)[1] - 1
        went += over
        now = purse(db, who)
        expect("each step that is over is paid, no other", tuple(b - a for a, b in zip(before, now)),
               (100 * over, 30 * over, 5 * over, int(over > 1), int(over > 0), 2 * over))
        # the script asks again when the answer was lost
        call = step(who, ONCE, 1, over + 1, over + 2, pay())
        expect("on from there", db.one(call[0], *call[1]).split()[0], "1")
        expect("the same again", db.one(call[0], *call[1]), "-2")
    expect("some went through, some didn't", 0 < went < rounds * 39, True)
    print(f"  {went} of {rounds * 39} steps before the end")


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
    setup(db)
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
