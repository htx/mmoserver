#!/usr/bin/env python3
"""Tests bidding at the bazaar (sf_TradeBid, sf_TradeAward, sp_TradeExpire; migration 201) with many connections at once: every
refusal; who leads at what price; fifty bids at the same moment; bids against the end, against taking the auction back and against each
other crosswise; connections killed in between; banks that are full; bidders and sellers who are deleted. After each part a balance of all
credits and things: whoever wins has paid, everybody else has everything back.

For a database of its own only, as trade_test.py: it makes characters and things. It refuses port 3306 and a
database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    auction_test.py --port 3310 [--seed 1] [--rounds 30]

Needs PyMySQL (as the portal does). trade_test.py bids too, among its random actions.
"""
import argparse
import collections
import random
import sys
import threading

import pymysql

import trade_test as base
from trade_test import (BANK, BANK_ID, CASH, CHANGED, CREDITS, DAY, DROID, INVENTORY, NOT_THERE, NOT_YOURS, NO_LISTING, OUTBID, PLACES, PLAYERS, PRICE,
                        THREADS, WRONG_PLACE, WRONG_STATE, Db, balance, character, credits, expect, late, make, tally, together)

HERE = PLACES[0]
FULLEST = 2147483647


def state(db, listing):
    """Price, who leads."""
    return db.rows("SELECT price, bidder_id FROM commerce_auction WHERE auction_id = %s", listing)[0]


def bids(db, listing):
    """Of each bidder: what he bids, what he would pay, what is held."""
    return {who: (bid, most, held) for who, bid, most, held in db.rows("SELECT bidder_id, max_bid, proxy_bid, held FROM commerce_bidhistory WHERE auction_id = %s", listing)}


def auction(db, seller, price=100, duration=DAY, group=7):
    thing = make(db, seller + INVENTORY, group=group)
    line = db.list(thing, seller, HERE, price, 0, group, duration)
    if line < 0:
        raise AssertionError(f"auction of {seller}: {line}")
    return thing


def one_by_one(db):
    mira, tavo, clea, rich = character(0), character(1), character(2), character(PLAYERS - 1)
    a = auction(db, mira)
    gone = make(db, mira + INVENTORY)
    sale = make(db, mira + INVENTORY)
    db.list(sale, mira, HERE)
    refused = [
        ("bid at nothing", lambda: db.bid(gone, tavo, HERE, 100), NO_LISTING),
        ("bid for what is for sale", lambda: db.bid(sale, tavo, HERE, 100), WRONG_STATE),
        ("bid at one's own", lambda: db.bid(a, mira, HERE, 100), NOT_YOURS),
        ("bid from nowhere", lambda: db.bid(a, tavo, HERE + DROID, 100), WRONG_PLACE),
        ("bid less than asked", lambda: db.bid(a, tavo, HERE, 99), PRICE),
        ("bid nothing", lambda: db.bid(a, tavo, HERE, 0), PRICE),
        ("bid -5", lambda: db.bid(a, tavo, HERE, -5, cash=0), PRICE),
        ("bid 20,001", lambda: db.bid(a, tavo, HERE, 100, 20001), PRICE),
        ("pay less than the limit", lambda: db.bid(a, tavo, HERE, 100, 500, cash=100), CHANGED),
        ("pay with a negative share", lambda: db.bid(a, tavo, HERE, 100, 500, cash=-1, bank=501), CHANGED),
        ("more cash than he has", lambda: with_cash(db, tavo, 499, lambda: db.bid(a, tavo, HERE, 100, 500)), CREDITS),
        ("buy it", lambda: db.buy(a, tavo, HERE, 100), WRONG_STATE),
    ]
    before = [credits(db, p) for p in (mira, tavo)]
    for what, call, wanted in refused:
        expect(what, call(), wanted)
    expect("nothing changed by refusals", ([credits(db, p) for p in (mira, tavo)], state(db, a), bids(db, a)), (before, (100, 0), {}))

    def bid(what, who, offered, most, wanted, now, cash=None, bank=0):
        answer = db.bid(a, who, HERE, offered, most, cash, bank)
        expect(what, 1 if answer > 0 else answer, wanted)
        expect(what + ": price and leader", state(db, a), now)

    def spent(who):
        """What he has less than everybody began with."""
        return tuple(x - y for x, y in zip((CASH, BANK), credits(db, who)))

    bid("Tavo: 100, up to 500", tavo, 100, 500, 1, (100, tavo), cash=300, bank=200)
    expect("500 are held, cash and bank as he paid", (bids(db, a)[tavo], spent(tavo)), ((100, 500, 500), (300, 200)))
    bid("a second bid of 100", clea, 100, 100, OUTBID, (100, tavo))
    bid("Clea: up to 300", clea, 101, 300, OUTBID, (301, tavo))
    expect("nothing is held for her, but her bid is known", (bids(db, a), spent(clea)), ({tavo: (301, 500, 500), clea: (300, 300, 0)}, (0, 0)))
    bid("as much as Tavo: the earlier one leads", clea, 302, 500, OUTBID, (500, tavo))
    bid("Tavo raises his limit: only the difference, the price stays", tavo, 501, 800, 1, (500, tavo), cash=300)
    expect("800 are held", (bids(db, a)[tavo], spent(tavo)), ((500, 800, 800), (600, 200)))
    bid("Tavo again, not higher", tavo, 501, 800, PRICE, (500, tavo), cash=0)
    bid("Tavo wants to pay all of it anew", tavo, 501, 900, CHANGED, (500, tavo), cash=900)
    bid("Clea: up to 1000", clea, 501, 1000, 1, (801, clea))
    expect("Tavo has it back, in his bank", (bids(db, a), spent(tavo)), ({tavo: (800, 800, 0), clea: (801, 1000, 1000)}, (600, -600)))
    bid("Tavo, up to 1001 now: one more than she would pay", tavo, 900, 1001, 1, (1001, tavo))
    bid("Clea offers 5000 right away", clea, 5000, 6000, 1, (5000, clea))
    expect("she pays what she offers", bids(db, a)[clea], (5000, 6000, 6000))

    # an answer that was lost
    line = db.bid(a, tavo, HERE, 0, 7000, request=77)
    money = credits(db, tavo)
    expect("the same request again", (db.bid(a, tavo, HERE, 0, 7000, request=77), credits(db, tavo)), (line, money))
    clea_leads = db.bid(a, clea, HERE, 0, 8000)
    expect("and after somebody else has bid", (clea_leads > 0, db.bid(a, tavo, HERE, 0, 7000, request=77), state(db, a)), (True, line, (7001, clea)))

    # the end
    before = credits(db, mira), credits(db, clea)
    db.clock(DAY - 1)
    expect("a second before the end", (db.expire(), bids(db, a)[clea]), ((), (7001, 8000, 8000)))
    db.clock(1)
    expect("a bid when the time is over", db.bid(a, tavo, HERE, 0, 9000), WRONG_STATE)
    ended = {r[2]: (r[1], r[4], r[5], r[6]) for r in db.expire()}
    expect("one is won, the other one wasn't sold", ended, {a: ("won", mira, clea, 7001), sale: ("ended", mira, 0, 100)})
    expect("the seller is paid", credits(db, mira), (before[0][0], before[0][1] + 7001))
    expect("the winner has the rest back", credits(db, clea), (before[1][0], before[1][1] + 999))
    expect("only once", db.expire(), ())
    expect("the bids are gone", bids(db, a), {})
    expect("it waits for her for 30 days", db.rows("SELECT owner_id, type, start, bidder_name FROM commerce_auction WHERE auction_id = %s", a)[0], (clea, 2, db.clock() + 30 * DAY, ""))
    expect("the seller can't fetch it", db.fetch(a, mira, HERE), NOT_YOURS)
    expect("she can", db.fetch(a, clea, HERE) > 0, True)
    expect("it is hers", db.one("SELECT parent_id FROM items WHERE id = %s", a), clea + INVENTORY)

    # taken back
    b, ore = auction(db, mira, 0), auction(db, mira, 5, group=8)
    before = credits(db, tavo), credits(db, clea)
    expect("bid", (db.bid(b, tavo, HERE, 1, 50) > 0, db.bid(b, clea, HERE, 1, 60) > 0, db.bid(ore, tavo, HERE, 5) > 0), (True, True, True))
    expect("somebody else can't take it back", db.withdraw(b, tavo), NOT_YOURS)
    expect("taken back", (db.withdraw(b, mira) > 0, db.withdraw(ore, mira) > 0), (True, True))
    expect("both have what they had", [sum(credits(db, who)) for who in (tavo, clea)], [sum(x) for x in before])
    expect("a bid at it now", db.bid(b, tavo, HERE, 100), WRONG_STATE)
    expect("no bids, nobody leads", (bids(db, b), state(db, b)[1]), ({}, 0))

    # the thing isn't at its place
    for what, call in (("a bid", lambda t: db.bid(t, clea, HERE, 0, 900)), ("the owner puts it up again", lambda t: db.list(t, mira, HERE)), ("time runs out", lambda t: db.clock(DAY) and None)):
        thing = auction(db, mira)
        before = sum(credits(db, tavo))
        db.bid(thing, tavo, HERE, 100, 700)
        late(db, thing, mira)
        answer = call(thing)
        db.expire()
        expect(f"it isn't there, {what}", (answer == NOT_THERE if what == "a bid" else True, sum(credits(db, tavo)), bids(db, thing)), (True, before, {}))

    # banks that are full: 647 go in
    thing, other = auction(db, rich), auction(db, mira)
    db.bid(thing, tavo, HERE, 5000)
    db.bid(other, rich, HERE, 9000)
    db.rows("INSERT INTO trade_test_moves VALUES (%s, 0, 5000)", rich)
    db.rows("UPDATE banks SET credits = credits + 5000 WHERE id = %s", rich + BANK_ID) if credits(db, rich)[1] < FULLEST - 5000 else db.rows("DELETE FROM trade_test_moves WHERE who = %s", rich)
    room = FULLEST - credits(db, rich)[1]
    db.bid(other, tavo, HERE, 9001)
    expect("what doesn't fit is owed", (credits(db, rich)[1], db.one("SELECT credits FROM trade_owed WHERE character_id = %s", rich)), (FULLEST, 9000 - room))
    db.clock(DAY)
    db.expire()
    expect("the price too", db.one("SELECT credits FROM trade_owed WHERE character_id = %s", rich), 14000 - room)
    for spends, left in ((4000, 10000 - room), (20000, None)):
        db.rows("INSERT INTO trade_test_moves VALUES (%s, 0, %s)", rich, -spends)
        db.rows("UPDATE banks SET credits = credits - %s WHERE id = %s", spends, rich + BANK_ID)
        db.expire()
        expect("he gets it when there is room", db.one("SELECT credits FROM trade_owed WHERE character_id = %s", rich), left)
    balance(db)


def with_cash(db, who, amount, call):
    db.rows("UPDATE inventories SET credits = %s WHERE id = %s", amount, who + INVENTORY)
    try:
        return call()
    finally:
        db.rows("UPDATE inventories SET credits = %s WHERE id = %s", CASH, who + INVENTORY)


def expected(price, offers, step=1):
    """The same rules once more, in a few lines: who leads and at what price after these bids (who, offered, most), in this order."""
    leader, top = 0, 0
    for who, offered, most in offers:
        most = max(offered, most)
        if most < (price + step if leader else price) and leader != who or most < 1:
            continue
        if leader == who:
            top = max(top, most)
        elif most <= top and leader:
            price = min(most + step, top)
        else:
            price = min(most, max(1, offered, top + step if leader else price))
            leader, top = who, most
    return price, leader


def orders(db, rnd, rounds):
    """Many bids one after the other, against the rules written down once more."""
    for n in range(rounds * 10):
        start = rnd.choice((0, 1, 50, 100))
        step = rnd.choice((1, 1, 1, 10))
        db.rows("UPDATE trade_settings SET value = %s WHERE name = 'bid_step'", step)
        thing, offers = auction(db, character(0), start), []
        for _ in range(rnd.randint(1, 12)):
            who = character(rnd.randint(1, 4))
            offered = rnd.randint(0, 200)
            offers.append((who, offered, rnd.choice((0, offered, rnd.randint(0, 250)))))
            most = max(offers[-1][1:])
            held = bids(db, thing).get(who, (0, 0, 0))[2]
            db.bid(thing, who, HERE, *offers[-1][1:], cash=0, bank=max(most - held, 0))
            expect(f"bids {offers} from {start}, step {step}", state(db, thing), expected(start, offers, step))
        db.withdraw(thing, character(0))
        db.fetch(thing, character(0), HERE)
    db.rows("UPDATE trade_settings SET value = 1 WHERE name = 'bid_step'")
    balance(db)


def bid(c, listing, who, most, request=None):
    """From the bank, where what was held comes back to."""
    return c.bid(listing, who, HERE, 100, most, cash=0, bank=most, request=request)


def contests(db, dbs, rnd, rounds):
    seen = collections.defaultdict(collections.Counter)
    bidders = [character(1 + i) for i in range(PLAYERS - 2)]
    for n in range(rounds):
        # 38 different ones at once: the highest leads, at one more than the second or less if that one came last
        thing = auction(db, character(0))
        offers = rnd.sample(range(100, 5000), len(bidders))
        answers = together(dbs, [lambda c, i=i: bid(c, thing, bidders[i], offers[i]) for i in range(len(bidders))])
        seen["38 bid at once"] += tally(answers)
        first, second = sorted(offers)[-1], sorted(offers)[-2]
        expect("the highest leads, just above the second", state(db, thing), (second + 1, bidders[offers.index(first)]))

        # everybody the same: one leads, at that price
        thing = auction(db, character(0))
        answers = together(dbs, [lambda c, i=i: bid(c, thing, bidders[i], 900) for i in range(len(bidders))])
        seen["38 bid the same"] += tally(answers)
        expect("one leads", tally(answers), {"done": 1, OUTBID: len(bidders) - 1})
        expect("at the full price", state(db, thing)[0], 900)

        # one player on fifty connections: one of them counts
        thing, who = auction(db, character(0)), bidders[n % 30]
        answers = together(dbs, [lambda c: bid(c, thing, who, 700)] * THREADS)
        seen["50 times the same bidder"] += tally(answers)
        expect("one goes through", tally(answers), {"done": 1, PRICE: THREADS - 1})
        # and the same request
        thing = auction(db, character(0))
        answers = together(dbs, [lambda c: bid(c, thing, who, 700, request=1000 + n)] * THREADS)
        expect("the same request fifty times: one line", (len(set(answers)), bids(db, thing)[who]), (1, (100, 700, 700)))

        # against taking it back
        thing = auction(db, character(0))
        answers = together(dbs, [(lambda c: c.withdraw(thing, character(0))) if i == n % THREADS else
                                 (lambda c, i=i: bid(c, thing, bidders[i % len(bidders)], 100 + i)) for i in range(THREADS)])
        seen["49 bid, one takes it back"] += tally(answers)
        expect("no bid is left", (bids(db, thing), state(db, thing)[1]), ({}, 0))

        # against the end
        thing = auction(db, character(0))
        db.bid(thing, bidders[0], HERE, 100)
        db.clock(DAY - 1)

        def ends(c):
            threading.Event().wait(.002 + n % 5 * .002)
            c.clock(1)
            return sum(1 for r in c.expire() if r[2] == thing) or None
        answers = together(dbs, [ends if i % 10 == 0 else (lambda c, i=i: bid(c, thing, bidders[i % len(bidders)], 101 + i)) for i in range(THREADS)])
        db.expire()
        won = db.rows("SELECT payer_id, price FROM trade_log WHERE action = 'won' AND listing_id = %s", thing)
        last = db.rows("SELECT payer_id FROM trade_log WHERE action = 'bid' AND listing_id = %s ORDER BY id DESC LIMIT 1", thing)[0]
        expect("it ends once, and the last one who led has it", (len(won), won[0][0], state(db, thing)), (1, last[0], (won[0][1], 0)))
        seen["45 bid, 5 end it"] += tally([a for a in answers if a is not None])

        for old, owner in db.rows("SELECT auction_id, owner_id FROM commerce_auction WHERE type = 2"):
            db.fetch(old, owner, HERE)

        # crosswise: the order of the credits' locks; then all of them are over at once, and five end them
        things = [auction(db, who) for who in bidders]
        answers = together(dbs, [lambda c, i=i: bid(c, things[i], bidders[i ^ 1], 500) for i in range(len(bidders))])
        answers += together(dbs, [lambda c, i=i: bid(c, things[i], bidders[(i + 2) % len(bidders)], 600) for i in range(len(bidders))])
        seen["bid crosswise"] += tally(answers)
        db.clock(DAY)
        together(dbs, [lambda c: c.expire()] * 5)
        db.expire()
        expect("all are won", db.one("SELECT COUNT(*) FROM trade_log WHERE action = 'won' AND listing_id IN %s", things), len(things))
        for old, owner in db.rows("SELECT auction_id, owner_id FROM commerce_auction WHERE type = 2"):
            db.fetch(old, owner, HERE)
        while db.rows("SELECT 1 FROM commerce_auction WHERE type = 0 AND start <= %s", db.clock()):
            db.expire()
    for what, result in seen.items():
        print(f"  {what}, {rounds} times: {dict(result)}")
    expect("no errors", [k for r in seen.values() for k in r if not isinstance(k, int) and k != "done"], [])
    balance(db)


def killed(db, dbs, rnd, rounds):
    """Connections are killed at any moment, and the bid is asked for once more with its number, as the zone does."""
    killer = Db()
    lost = 0
    for n in range(rounds * 10):
        who = character(rnd.randint(1, 3))
        thing = auction(db, character(0), duration=3600)
        victim, most = Db(), rnd.randint(100, 900)
        result = []

        def run():
            try:
                result.append(victim.bid(thing, who, HERE, 100, most, request=5000000 + n))
            except pymysql.err.MySQLError:
                pass
        thread = threading.Thread(target=run)
        thread.start()
        threading.Event().wait(rnd.random() * .002)
        try:
            killer.rows(f"KILL CONNECTION {victim.id}")
        except pymysql.err.MySQLError:
            pass
        thread.join()
        lost += not result
        expect("asked again it has happened, once", (bid(db, thing, who, most, request=5000000 + n) > 0, bids(db, thing)[who]), (True, (100, most, most)))
        db.withdraw(thing, character(0))
        db.fetch(thing, character(0), HERE)
    print(f"  {lost} of {rounds * 10} answers lost")
    balance(db)


def deleted(db):
    """A character that is taken out of the database, not only marked. Its money can't be accounted for, so this comes last."""
    seller, winner, other = character(10), character(11), character(12)
    a, b, c = auction(db, seller), auction(db, character(13)), auction(db, character(13))
    before = credits(db, other)[1]
    expect("bids", (db.bid(a, other, HERE, 0, 400, cash=0, bank=400) > 0, db.bid(b, winner, HERE, 0, 300) > 0, db.bid(c, other, HERE, 0, 200) > 0), (True, True, True))
    db.rows("DELETE FROM characters WHERE id IN (%s, %s)", seller, winner)
    db.expire()
    expect("the auction went with its seller: the bidder has everything back", (credits(db, other)[1], bids(db, a)), (before, {}))
    db.clock(DAY)
    ended = {r[2]: r[1] for r in db.expire()}
    expect("the winner is gone: not sold; the next one isn't held up", (ended.get(b), ended.get(c)), ("ended", "won"))
    expect("what was held for him is known, though he has no bank any more", db.one("SELECT credits FROM trade_owed WHERE character_id = %s", winner), 300)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--seed", default="1")
    parser.add_argument("--rounds", type=int, default=30)
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db, rnd = Db(), random.Random(args.seed)
    base.setup(db)
    db.rows("UPDATE config_server c JOIN config_server_attributes a ON a.id = c.config_attributes_id SET c.value = 2000 WHERE a.attribute = 'Server_Bazaar_MaxListing'")
    dbs = [Db() for _ in range(THREADS)]
    for name, part in (("one by one", lambda: one_by_one(db)), ("in any order", lambda: orders(db, rnd, args.rounds)), ("at the same moment", lambda: contests(db, dbs, rnd, args.rounds)),
                       ("killed", lambda: killed(db, dbs, rnd, args.rounds)), ("deleted", lambda: deleted(db))):
        print(name)
        part()
    for what, n in sorted(base.counts.items()):
        print(f"{what}: {n}")
    print(f"{len(base.failures)} FAILED" if base.failures else "all right")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
