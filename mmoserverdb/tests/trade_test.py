#!/usr/bin/env python3
"""Tests the trading functions (sf_Trade*, sp_TradeExpire; migrations 152, 201) with
many connections at once: contests for one thing, connections killed in the
middle, random actions, and after each part a balance of all credits and things.

For a database of its own only: it makes characters and things and moves the
galaxy's clock. It refuses port 3306 and a database with characters.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    trade_test.py --port 3310 [--actions 10000] [--seed 1] [--only PARTS]
    trade_test.py --port 3310 --check     (only the balance, e.g. after a crash)

Needs PyMySQL (as the portal does).
"""
import argparse
import collections
import random
import sys
import threading
import time

import pymysql

THREADS = 50
PLAYERS = 40
FIRST = 8589934593            # ids of new characters, 1000 apart (sp_CharacterCreate)
CASH, BANK = 60000, 300000    # what everybody starts with
FULL = 2147483000             # the last player's bank: next to nothing goes in
DAY = 86400
INVENTORY, BANK_ID = 1, 4     # added to the character's id
# two terminals of one city, one of another, one on another planet
PLACES = [8605394, 8605395, 1365910, 5625467]
NAME = "Mira's \"best\" 100% %s \\ $$ äöü; DROP TABLE items; --"
DROID = 1000                  # added to a terminal's id: a place that isn't one

NO_LISTING, WRONG_STATE, NOT_YOURS, WRONG_PLACE, PRICE, CREDITS, BANK_FULL, NOT_THERE, \
    TOO_MANY, NOT_EMPTY, DURATION, NOT_HELD = range(-1, -13, -1)
OUTBID, CHANGED = -17, -18

UNTOLD = ("purged", "closed", "missing", "outbid", "refund")

args = None
failures = []
counts = collections.Counter()


def expect(what, got, wanted):
    counts["checks"] += 1
    if got != wanted:
        failures.append(what)
        if isinstance(got, dict) and isinstance(wanted, dict):  # only what differs
            got, wanted = ({k: v for k, v in a.items() if b.get(k) != v} for a, b in ((got, wanted), (wanted, got)))
        print(f"  FAILED {what}: got {got!r}, wanted {wanted!r}")


class Db:
    """One connection. A deadlock is tried once more, as the servers should."""

    def __init__(self):
        self.lock = threading.Lock()
        self.may_be_killed = False
        self.connect()

    def connect(self):
        self.con = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password,
                                   database="swganh", autocommit=True, charset="utf8mb4")
        self.cur = self.con.cursor()
        try:
            self.cur.execute("SET SESSION character_set_collations='utf8mb3=utf8mb3_general_ci,utf8mb4=utf8mb4_general_ci'")
        except pymysql.err.OperationalError as e:
            if e.args[0] != 1193:       # MariaDB 10.11 has no such setting, and needs none
                raise
        self.id = self.con.thread_id()
        self.killed = False

    def rows(self, sql, *values):
        for attempt in (1, 2):
            try:
                self.cur.execute(sql, values or None)
                return self.cur.fetchall()
            except pymysql.err.OperationalError as e:
                # deadlock, lock wait timeout, changed since it was read
                if e.args[0] not in (1213, 1205, 1020):
                    raise
                counts[f"error {e.args[0]}, {'twice' if attempt == 2 else 'tried again'}: {sql.split('(')[0]}"] += 1
                if attempt == 2:
                    raise

    def one(self, sql, *values):
        rows = self.rows(sql, *values)
        return rows[0][0] if rows else None

    def list(self, thing, seller, place, price=100, kind=1, group=7, duration=DAY, cash=20, bank=0, category=0):
        return self.one("SELECT sf_TradeList(%s,%s,%s,%s,%s,%s,%s,0,%s,%s,%s,%s,%s,%s)", thing, group, seller, place, kind, price,
                        duration, category, NAME, NAME, "object/tangible/test.iff", cash, bank)

    def buy(self, listing, buyer, place, price=100, cash=None, bank=0):
        return self.one("SELECT sf_TradeBuy(%s,%s,%s,%s,%s,%s)", listing, buyer, place, price, price if cash is None else cash, bank)

    def bid(self, listing, bidder, place, bid=0, most=0, cash=None, bank=0, request=None):
        """Pays the whole of `most` in cash, or what cash and bank say; a new request each time."""
        self.requests = getattr(self, "requests", 0) + 1
        return self.one("SELECT sf_TradeBid(%s,%s,%s,%s,%s,%s,%s,%s)", listing, bidder, place, bid, most, max(bid, most) - bank if cash is None else cash, bank,
                        request or self.id * 1000000 + self.requests)

    def withdraw(self, listing, who):
        return self.one("SELECT sf_TradeWithdraw(%s,%s)", listing, who)

    def fetch(self, listing, who, place):
        return self.one("SELECT sf_TradeFetch(%s,%s,%s)", listing, who, place)

    def expire(self):
        return self.rows("CALL sp_TradeExpire()")

    def mail(self, line, receiver):
        """Its subject is the line, for the balance."""
        return self.one("SELECT sf_TradeMail(%s, %s, 'auctioner', %s, '', '', 0, 0)", line, receiver, line)

    def clock(self, add=0):
        if add:
            self.rows("UPDATE galaxy SET global_Tick_Count = global_Tick_Count + %s WHERE galaxy_id = 2", add * 1000)
        return int(self.one("SELECT global_Tick_Count DIV 1000 FROM galaxy WHERE galaxy_id = 2"))


# ---------------------------------------------------------------- The world

def character(n):
    return FIRST + n * 1000


def setup(db):
    """Players and what each has: ten things, a bag with two more, a crate, resources."""
    if db.one("SELECT COUNT(*) FROM characters"):
        sys.exit("this database has characters: the test wants one of its own")
    db.rows("UPDATE galaxy SET global_Tick_Count = 5000000000000 WHERE galaxy_id = 2")  # beyond 32 bits of milliseconds
    db.rows("CREATE TABLE trade_test_things (id BIGINT UNSIGNED, item_group INT, inside BIGINT UNSIGNED, PRIMARY KEY (id, item_group))")
    # moves of credits and things that aren't trading, for the balance
    db.rows("CREATE TABLE trade_test_moves (who BIGINT UNSIGNED, cash BIGINT, bank BIGINT)")
    db.rows("CREATE TABLE trade_test_late (listing BIGINT UNSIGNED)")
    db.rows("SET foreign_key_checks = 0")
    for n in range(PLAYERS):
        who = character(n)
        db.rows("INSERT INTO characters (id, account_id, galaxy_id, firstname, lastname, race_id, planet_id) VALUES (%s, 1, 2, %s, 'Test', 0, 8)", who, f"Trader{n}")
        db.rows("INSERT INTO inventories VALUES (%s, 1, %s)", who + INVENTORY, CASH)
        db.rows("INSERT INTO banks VALUES (%s, %s, 8)", who + BANK_ID, start_bank(n))
        for _ in range(10):
            make(db, who + INVENTORY)
        bag = make(db, who + INVENTORY, type_=788, family=7)
        make(db, bag, inside=bag)
        make(db, bag, inside=bag)
        crate = make(db, who + INVENTORY, type_=2775, family=30)
        make(db, crate, inside=crate)
        make(db, who + INVENTORY, group=8)
        make(db, who + INVENTORY, group=8)
    db.rows("SET foreign_key_checks = 1")


def start_bank(n):
    return FULL if n == PLAYERS - 1 else BANK


def make(db, parent, type_=201, family=5, group=7, inside=0):
    if group == 8:
        db.rows("INSERT INTO resource_containers (parent_id, resource_id, amount) VALUES (%s, 1, 100)", parent)
    else:
        db.rows("INSERT INTO items (parent_id, item_family, item_type) VALUES (%s, %s, %s)", parent, family, type_)
    thing = db.cur.lastrowid
    db.rows("INSERT INTO trade_test_things VALUES (%s, %s, %s)", thing, group, inside)
    return thing


def credits(db, who):
    return (db.one("SELECT credits FROM inventories WHERE id = %s", who + INVENTORY),
            db.one("SELECT credits FROM banks WHERE id = %s", who + BANK_ID))


# ---------------------------------------------------------------- The balance

def balance(db, reported=None, unknown=0, quiet=False):
    """Every credit and every thing accounted for by the log, at one moment: it is
    right while others are trading, too."""
    before = len(failures)
    db.rows("START TRANSACTION WITH CONSISTENT SNAPSHOT")
    log = db.rows("SELECT id, action, listing_id, item_group, place_id, owner_id, price, payer_id, payee_id, from_cash, from_bank, fee FROM trade_log ORDER BY id")

    # each player's cash and bank
    cash = {character(n): CASH for n in range(PLAYERS)}
    bank = {character(n): start_bank(n) for n in range(PLAYERS)}
    for who, c, b in db.rows("SELECT who, SUM(cash), SUM(bank) FROM trade_test_moves GROUP BY who"):
        cash[who] += int(c)
        bank[who] += int(b)
    fees, held = 0, collections.Counter()
    for id_, action, listing, group, place, owner, price, payer, payee, c, b, fee in log:
        if payer:
            cash[payer] -= c
            bank[payer] -= b
        if payee:
            bank[payee] += c + b
        if action == "buy" and (c + b != price or payee != owner or payer == owner or fee):
            expect(f"log line {id_}: a purchase in order", False, True)
        if action == "list" and (c + b != fee or payer != owner or payee):
            expect(f"log line {id_}: a fee in order", False, True)
        if action == "bid":
            held[listing, payer] += c + b
        elif action == "won":
            held[listing, payer] -= price + fee
            bank[payer] += fee
            bank[payee] += price
        elif action in ("outbid", "withdraw", "ended", "missing", "refund"):
            held[listing, payee] -= fee
            if payee:
                bank[payee] += fee
            if payer or c or b or (fee and not payee):
                expect(f"log line {id_}: {action} only gives back", False, True)
        elif action == "list":
            fees += fee
        elif action != "buy" and (payer or payee or c or b or fee):
            expect(f"log line {id_}: {action} costs nothing", False, True)
    real_cash = {i - INVENTORY: c for i, c in db.rows("SELECT id, credits FROM inventories")}
    real_bank = {i - BANK_ID: c for i, c in db.rows("SELECT id, credits FROM banks")}
    expect("everybody's cash", real_cash, cash)
    owed = dict(db.rows("SELECT character_id, credits FROM trade_owed"))
    expect("everybody's bank, with what is owed to him", {who: c + int(owed.get(who, 0)) for who, c in real_bank.items()}, bank)
    real_held = {(listing, who): c for listing, who, c in db.rows("SELECT auction_id, bidder_id, held FROM commerce_bidhistory WHERE held > 0")}
    expect("what is held for bids", real_held, {k: v for k, v in held.items() if v})
    leaders = {(listing, who): (price <= most, bid) for listing, who, price, most, bid in db.rows("SELECT a.auction_id, a.bidder_id, a.price, h.held, CAST(h.max_bid AS SIGNED) - a.price "
               "FROM commerce_auction a LEFT JOIN commerce_bidhistory h ON h.auction_id = a.auction_id AND h.bidder_id = a.bidder_id WHERE a.bidder_id > 0")}
    expect("it is held for those who lead, and enough", leaders, {k: (True, 0) for k in real_held})
    start = sum(CASH + start_bank(n) for n in range(PLAYERS)) + int(db.one("SELECT IFNULL(SUM(cash + bank), 0) FROM trade_test_moves"))
    total = sum(real_cash.values()) + sum(real_bank.values()) + int(sum(owed.values())) + sum(real_held.values())
    expect("all credits and fees", total + fees, start)

    # the listings, by the log
    state, purged = {}, set()
    leads_to = {"withdraw": 2, "ended": 2, "buy": 2, "won": 2, "bid": 0, "outbid": 0, "expired": 3, "missing": 3}
    comes_from = {"withdraw": (0, 1), "ended": (0, 1), "buy": (0, 1), "won": (0,), "bid": (0,), "outbid": (0,), "fetch": (2,), "expired": (2,), "purged": (3,), "closed": (3,)}
    for id_, action, listing, group, place, owner, price, payer, payee, c, b, fee in log:
        now = state.get(listing)
        if action == "refund":
            continue
        if action == "list":
            if now and now[0] != 3:
                expect(f"log line {id_}: listed twice", now, None)
            state[listing] = (0, owner, place, group)
            continue
        if now is None or now[1] != owner or now[0] not in comes_from.get(action, (0, 1, 2, 3)):
            expect(f"log line {id_}: {action} of {listing} in order", (now, owner), "a listing of this owner that allows it")
            continue
        if action in ("fetch", "purged", "closed"):
            del state[listing]
            if action == "purged":
                purged.add((listing, group))
        else:
            state[listing] = (leads_to[action], payer if action in ("buy", "won") else owner, place, group)
    listings = {l: (min(t, 1) and t, o, p, g) for l, t, o, p, g in db.rows("SELECT auction_id, type, owner_id, bazaar_id, itemtype FROM commerce_auction")}
    listings = {l: (0 if v[0] == 1 else v[0],) + v[1:] for l, v in listings.items()}
    expect("the listings as the log has them", listings, state)

    # the things: none missing, none at a place without a listing and the other way round
    things = {(i, 7): p for i, p in db.rows("SELECT i.id, i.parent_id FROM items i JOIN trade_test_things t ON t.id = i.id AND t.item_group = 7")}
    things.update({(i, 8): p for i, p in db.rows("SELECT r.id, r.parent_id FROM resource_containers r JOIN trade_test_things t ON t.id = r.id AND t.item_group = 8")})
    late = {l for l, in db.rows("SELECT listing FROM trade_test_late")}
    made = {(i, g): inside for i, g, inside in db.rows("SELECT id, item_group, inside FROM trade_test_things")}
    gone = {t for t in made if t not in things}
    may_be_gone = {t for t, inside in made.items() if t in purged or (inside, 7) in purged}
    expect("things that vanished", gone - may_be_gone, set())
    expect("deleted things that are still there", {t for t in purged if t in things}, set())
    held = {character(n) + INVENTORY for n in range(PLAYERS)} | {i for i, g in made}
    for (thing, group), parent in things.items():
        listing = listings.get(thing)
        if parent in PLACES:
            if not listing or listing[2] != parent or listing[3] != group:
                expect(f"thing {thing} at {parent} has its listing", listing, parent)
        elif parent not in held:
            expect(f"thing {thing} is somewhere", parent, "an inventory, a bag or a place")
        elif listing and thing not in late:
            expect(f"thing {thing} of a listing lies at its place", parent, listing[2])
    for listing, (type_, owner, place, group) in listings.items():
        if (listing, group) not in things:
            expect(f"listing {listing} has its thing", None, listing)

    # every mail is due or written, none twice
    due = set()
    for id_, action, listing, group, place, owner, price, payer, payee, c, b, fee in log:
        if action in ("buy", "won", "withdraw", "ended", "expired"):
            due |= {(id_, who) for who in (owner, payer) if who}
        elif action == "outbid":
            due.add((id_, payee))
    due |= set(db.rows("SELECT id, bidder_id FROM trade_log WHERE action IN ('withdraw', 'ended', 'missing') AND bidder_id > 0"))
    mails = db.rows("SELECT log_id, receiver_id FROM trade_mails") + tuple((int(s), to) for s, to in db.rows("SELECT subject, `To` FROM chat_mail"))
    expect("the mails, due or written", sorted(mails), sorted(due))

    db.rows("COMMIT")

    # what the callers were told: every line of the log to exactly one of them
    if reported is not None:
        ids = {row[0] for row in log if row[1] not in UNTOLD}
        twice = [i for i, n in collections.Counter(reported).items() if n > 1]
        expect("log lines told to two callers", twice, [])
        expect("log lines told but not there", set(reported) - ids, set())
        silent = len(ids - set(reported))
        counts["done, but its connection was killed before the answer"] += silent
        expect("untold log lines, at most as many as killed calls", silent <= unknown, True)
    ok = len(failures) == before
    if quiet and ok:
        return
    print(f"  balance: {total} credits + {fees} fees = {start}; {len(things)} of {len(made)} things there, {len(gone)} purged; "
          f"{len(listings)} listings, {len(log)} log lines: {'right' if ok else 'WRONG'}")


# ---------------------------------------------------------------- One at a time

def single(db):
    """Every answer once, and what it changes."""
    mira, tavo, rich = character(0), character(1), character(PLAYERS - 1)
    here, same_city, other_city, _ = PLACES
    a, b, c, d, e = [i for i, in db.rows("SELECT id FROM items WHERE parent_id = %s AND item_type = 201 ORDER BY id LIMIT 5", mira + 1)]
    bag, crate = [db.one("SELECT id FROM items WHERE parent_id = %s AND item_type = %s", mira + 1, t) for t in (788, 2775)]
    in_bag = db.one("SELECT id FROM items WHERE parent_id = %s LIMIT 1", bag)
    in_crate = db.one("SELECT id FROM items WHERE parent_id = %s LIMIT 1", crate)
    ore = db.one("SELECT id FROM resource_containers WHERE parent_id = %s LIMIT 1", mira + 1)
    parent = lambda i: db.one("SELECT parent_id FROM items WHERE id = %s", i)
    before = [credits(db, p) for p in (mira, tavo)]

    refused = [
        ("list what isn't there", lambda: db.list(1, mira, here), -1),
        ("list a thing of an unknown kind", lambda: db.list(a, mira, here, group=5), -1),
        ("list somebody else's", lambda: db.list(a, tavo, here), NOT_HELD),
        ("list what is in a crate", lambda: db.list(in_crate, mira, here), NOT_HELD),
        ("list a full bag", lambda: db.list(bag, mira, here), NOT_EMPTY),
        ("list at no terminal", lambda: db.list(a, mira, here + DROID), WRONG_PLACE),
        ("list for 20,001", lambda: db.list(a, mira, here, price=20001), PRICE),
        ("list for -1", lambda: db.list(a, mira, here, price=-1), PRICE),
        ("list for 59 minutes", lambda: db.list(a, mira, here, duration=3540), DURATION),
        ("auction for more than 7 days, 24 hours and 60 minutes", lambda: db.list(a, mira, here, kind=0, duration=8 * DAY + 3601), DURATION),
        ("sell for 31 days", lambda: db.list(a, mira, here, duration=31 * DAY), DURATION),
        ("list as an offer", lambda: db.list(a, mira, here, kind=4), DURATION),
        ("list with a fee over the cash", lambda: db.list(a, mira, here, cash=CASH + 1), CREDITS),
        ("list with a negative fee", lambda: db.list(a, mira, here, cash=-20, bank=40), CREDITS),
        ("buy what isn't listed", lambda: db.buy(a, tavo, here), NO_LISTING),
        ("withdraw what isn't listed", lambda: db.withdraw(a, mira), NO_LISTING),
        ("fetch what isn't listed", lambda: db.fetch(a, mira, here), NO_LISTING),
    ]
    for what, call, wanted in refused:
        expect(what, call(), wanted)
    expect("nothing listed by refusals", db.one("SELECT COUNT(*) FROM commerce_auction"), 0)
    expect("no log by refusals", db.one("SELECT COUNT(*) FROM trade_log"), 0)
    expect("no credits moved by refusals", [credits(db, p) for p in (mira, tavo)], before)

    lines = []

    def done(what, line):
        expect(what, line is not None and line > 0, True)
        lines.append(line)

    # sell, buy, fetch
    done("list", db.list(a, mira, here, price=15000, cash=12, bank=8))
    expect("the listed thing lies at the terminal", parent(a), here)
    row = db.rows("SELECT owner_id, type, start, price, name, category, region_id, planet_id, place_kind, listed_at FROM commerce_auction WHERE auction_id = %s", a)[0]
    region, planet = db.rows("SELECT region_id, planet_id FROM commerce_bazaar WHERE bazaar_id = %s", here)[0]
    category = db.one("SELECT bazaar_category FROM item_types WHERE id = 201")
    expect("the listing", row, (mira, 1, db.clock() + DAY, 15000, NAME, category, region, planet, 0, db.clock()))
    expect("list twice", db.list(a, mira, here), NOT_HELD)
    expect("buy one's own", db.buy(a, mira, here, 15000), NOT_YOURS)
    expect("buy for another price", db.buy(a, tavo, here, 14999), PRICE)
    expect("buy with less than the price", db.buy(a, tavo, here, 15000, cash=14999), PRICE)
    expect("buy with a negative share", db.buy(a, tavo, here, 15000, cash=-1, bank=15001), PRICE)
    expect("buy from nowhere", db.buy(a, tavo, here + DROID, 15000), WRONG_PLACE)
    db.rows("UPDATE inventories SET credits = 9999 WHERE id = %s", tavo + 1)
    expect("buy with cash that isn't there", db.buy(a, tavo, here, 15000, cash=10000, bank=5000), CREDITS)
    db.rows("UPDATE inventories SET credits = %s WHERE id = %s", CASH, tavo + 1)
    expect("fetch before it is sold", db.fetch(a, mira, here), WRONG_STATE)
    expect("withdraw somebody else's", db.withdraw(a, tavo), NOT_YOURS)
    done("buy from another city", db.buy(a, tavo, other_city, 15000, cash=10000, bank=5000))
    expect("the seller's credits", credits(db, mira), (CASH - 12, BANK - 8 + 15000))
    expect("the buyer's credits", credits(db, tavo), (CASH - 10000, BANK - 5000))
    expect("buy again", db.buy(a, character(2), here, 15000), WRONG_STATE)
    expect("withdraw what is sold", db.withdraw(a, mira), NOT_YOURS)
    expect("the seller fetches what is sold", db.fetch(a, mira, here), NOT_YOURS)
    expect("fetch in another city", db.fetch(a, tavo, other_city), WRONG_PLACE)
    expect("fetch at no terminal", db.fetch(a, tavo, here + DROID), WRONG_PLACE)
    done("fetch at the city's other terminal", db.fetch(a, tavo, same_city))
    expect("the bought thing is in the inventory", parent(a), tavo + 1)
    expect("fetch again", db.fetch(a, tavo, here), NO_LISTING)

    # withdraw once, and only once more time to fetch
    done("list from a bag", db.list(in_bag, mira, here))
    done("withdraw", db.withdraw(in_bag, mira))
    start = db.one("SELECT start FROM commerce_auction WHERE auction_id = %s", in_bag)
    expect("30 days to fetch it", start, db.clock() + 30 * DAY)
    expect("withdraw again", db.withdraw(in_bag, mira), WRONG_STATE)
    expect("still 30 days", db.one("SELECT start FROM commerce_auction WHERE auction_id = %s", in_bag), start)
    done("fetch what was withdrawn", db.fetch(in_bag, mira, here))

    # resources, a crate with its thing
    done("list resources", db.list(ore, mira, here, group=8, category=1025, bank=20, cash=0))
    done("buy resources", db.buy(ore, tavo, here))
    done("fetch resources", db.fetch(ore, tavo, here))
    expect("the resources moved", db.one("SELECT parent_id FROM resource_containers WHERE id = %s", ore), tavo + 1)
    done("list a crate", db.list(crate, mira, here))
    expect("the crate keeps its thing", parent(in_crate), crate)

    # a bank that is full
    gift = db.one("SELECT id FROM items WHERE parent_id = %s LIMIT 1", rich + 1)
    done("the rich one lists", db.list(gift, rich, here, price=1000))
    expect("the seller's bank is full", db.buy(gift, tavo, here, 1000), BANK_FULL)
    done("the rich one withdraws", db.withdraw(gift, rich))

    # an auction nobody bids at, time runs out (with bids: auction_test.py)
    done("auction", db.list(b, mira, here, kind=0, price=50))
    expect("buy an auction", db.buy(b, tavo, here, 50), WRONG_STATE)
    expect("nothing has run out", db.expire(), ())
    db.clock(DAY - 1)
    expect("a second before the end", db.expire(), ())
    db.clock(1)
    expect("buy at the end", db.buy(crate, tavo, here), WRONG_STATE)
    ended = {r[2]: r for r in db.expire()}
    lines.extend(r[0] for r in ended.values())
    expect("what has ended", {l: (r[1], r[4], r[5]) for l, r in ended.items()}, {b: ("ended", mira, 0), crate: ("ended", mira, 0)})
    expect("told once", db.expire(), ())
    done("fetch what wasn't sold", db.fetch(b, mira, here))

    # never fetched: gone, then deleted with what is in it
    db.clock(30 * DAY)
    rows = db.expire()
    lost = {r[2]: r[1] for r in rows}
    lines.extend(r[0] for r in rows)
    expect("not fetched in time", lost, {crate: "expired", gift: "expired"})
    expect("fetch too late", db.fetch(crate, mira, here), WRONG_STATE)
    db.clock(30 * DAY)
    expect("deleting tells nobody", db.expire(), ())
    expect("crate, its thing and the gift are deleted", db.one("SELECT COUNT(*) FROM items WHERE id IN (%s, %s, %s)", crate, in_crate, gift), 0)
    expect("no listing left", db.one("SELECT COUNT(*) FROM commerce_auction"), 0)

    # a write that came too late put the thing back into the inventory
    done("list one that comes back", db.list(c, mira, here))
    late(db, c, mira)
    money = credits(db, tavo)
    expect("buy what isn't there", db.buy(c, tavo, here), NOT_THERE)
    expect("nothing paid for it", credits(db, tavo), money)
    expect("its listing is taken off", db.one("SELECT type FROM commerce_auction WHERE auction_id = %s", c), 3)
    done("list it again", db.list(c, mira, here))
    done("and withdraw it", db.withdraw(c, mira))
    late(db, c, mira)
    expect("fetch what isn't there", db.fetch(c, mira, here), NOT_THERE)
    db.clock(31 * DAY)
    db.expire()
    expect("the listing is deleted, the thing stays", (db.one("SELECT COUNT(*) FROM commerce_auction"), parent(c)), (0, mira + 1))

    # at a vendor the vendor itself counts
    droid = here
    done("list for a vendor", db.list(d, mira, droid))
    db.rows("UPDATE commerce_auction SET place_kind = 1 WHERE auction_id = %s", d)
    expect("buy from the vendor at a terminal", db.buy(d, tavo, same_city), WRONG_PLACE)
    done("buy at the vendor", db.buy(d, tavo, droid))
    expect("fetch from the vendor at a terminal", db.fetch(d, tavo, same_city), WRONG_PLACE)
    done("fetch at the vendor", db.fetch(d, tavo, droid))

    # one stays for sale, for the balance
    done("list e", db.list(e, mira, here))
    balance(db, lines)


def late(db, thing, who):
    db.rows("INSERT INTO trade_test_late VALUES (%s)", thing)
    db.rows("UPDATE items SET parent_id = %s WHERE id = %s", who + 1, thing)


# ---------------------------------------------------------------- Contests

def together(dbs, calls):
    """Runs one call on each connection at the same moment; the answers."""
    answers = [None] * len(calls)
    gate = threading.Barrier(len(calls))

    def run(i):
        gate.wait()
        try:
            answers[i] = calls[i](dbs[i])
        except Exception as e:  # shown by the check of the answers
            answers[i] = e

    threads = [threading.Thread(target=run, args=(i,)) for i in range(len(calls))]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return answers


def tally(answers):
    return collections.Counter(a if isinstance(a, int) and a < 0 else "done" if isinstance(a, int) else repr(a) for a in answers)


def contests(db, dbs, rounds=20):
    mira = character(0)
    here, _, _, _ = PLACES
    lines = [i for i, in db.rows("SELECT id FROM trade_log WHERE action NOT IN ('purged', 'closed', 'missing', 'outbid', 'refund')")]
    note = lambda answers: lines.extend(a for a in answers if isinstance(a, int) and a > 0)
    seen = collections.defaultdict(collections.Counter)

    for n in range(rounds):
        thing = make(db, mira + 1)

        answers = together(dbs, [lambda c: c.list(thing, mira, here)] * THREADS)
        note(answers)
        seen["50 list one thing"] += tally(answers)

        answers = together(dbs, [lambda c, i=i: c.buy(thing, character(1 + i % (PLAYERS - 2)), here, cash=60, bank=40) for i in range(THREADS)])
        note(answers)
        seen["50 buy one listing"] += tally(answers)

        owner = db.one("SELECT owner_id FROM commerce_auction WHERE auction_id = %s", thing)
        answers = together(dbs, [lambda c: c.fetch(thing, owner, here)] * THREADS)
        note(answers)
        seen["50 fetch one thing"] += tally(answers)

        # buy against withdraw
        note([db.list(thing, owner, here)])
        answers = together(dbs, [(lambda c: c.withdraw(thing, owner)) if i % 2 else (lambda c, i=i: c.buy(thing, mira, here)) for i in range(THREADS)])
        note(answers)
        seen["25 buy, 25 withdraw"] += tally(answers)
        now = db.rows("SELECT owner_id, type FROM commerce_auction WHERE auction_id = %s", thing)[0]
        note([db.fetch(thing, now[0], here)])

        # buy against expiry: the clock is a second before the end
        note([db.list(thing, now[0], here)])
        db.clock(DAY - 1)
        buyer = character(2) if now[0] != character(2) else character(3)

        def ends(c):
            c.clock(1)
            rows = c.expire()
            note([r[0] for r in rows])
            return [r[0] for r in rows if r[2] == thing]
        answers = together(dbs, [ends if i % 10 == 0 else (lambda c: c.buy(thing, buyer, here)) for i in range(THREADS)])
        flat = [x for a in answers for x in (a if isinstance(a, list) else [a])]
        note(a for a in answers if isinstance(a, int))
        seen["45 buy, 5 expire"] += tally(flat)

        # the mail about it, taken as due by all of them
        line, receiver = db.rows("SELECT log_id, receiver_id FROM trade_mails ORDER BY log_id DESC, receiver_id LIMIT 1")[0]
        written = together(dbs, [lambda c: c.mail(line, receiver)] * THREADS)
        seen["50 write one mail"]["done"] += sum(1 for a in written if a)

        # expiry against fetch: withdrawn, a second before its 30 days are over
        now = db.rows("SELECT owner_id FROM commerce_auction WHERE auction_id = %s", thing)[0]
        db.clock(30 * DAY - 10)
        answers = together(dbs, [ends if i % 10 == 0 else (lambda c: c.fetch(thing, now[0], here)) for i in range(THREADS)])
        flat = [x for a in answers for x in (a if isinstance(a, list) else [a])]
        note(a for a in answers if isinstance(a, int))
        seen["45 fetch, 5 expire"] += tally(flat)

    for what, result in seen.items():
        print(f"  {what}, {rounds} times: {dict(result)}")
    for what in ("50 list one thing", "50 buy one listing", "50 fetch one thing"):
        expect(what + ": one of them each time", seen[what]["done"], rounds)
    expect("buy or withdraw: one of them each time", seen["25 buy, 25 withdraw"]["done"], rounds)
    expect("one mail each time", seen["50 write one mail"]["done"], rounds)
    expect("buy or end: one of them each time", seen["45 buy, 5 expire"]["done"], rounds)
    expect("fetch or gone: one of them each time", seen["45 fetch, 5 expire"]["done"], rounds)

    # 25 places: fifty at once from one player, eight more there already or not
    seller = character(4)
    have = db.one("SELECT COUNT(*) FROM commerce_auction WHERE owner_id = %s AND type IN (0, 1, 2)", seller)
    things = [make(db, seller + 1) for _ in range(THREADS)]
    answers = together(dbs, [lambda c, i=i: c.list(things[i], seller, PLACES[i % 4]) for i in range(THREADS)])
    note(answers)
    print(f"  50 things of one player at once: {dict(tally(answers))}")
    expect("25 places", (tally(answers)["done"] + have, tally(answers)[TOO_MANY]), (25, THREADS - 25 + have))

    # everybody buys from everybody, crosswise: the order of the credits' locks
    for n in range(rounds):
        things = []
        for i in range(PLAYERS - 1):
            thing = make(db, character(i) + 1)
            things.append(thing)
            if i == 4:
                note([db.withdraw(a, character(4)) for a, in db.rows("SELECT auction_id FROM commerce_auction WHERE owner_id = %s AND type = 1 LIMIT 1", character(4))])
                note([db.fetch(a, character(4), b) for a, b in db.rows("SELECT auction_id, bazaar_id FROM commerce_auction WHERE owner_id = %s AND type = 2 LIMIT 1", character(4))])
            note([db.list(thing, character(i), here)])
        answers = together(dbs, [lambda c, i=i: c.buy(things[i], character((i + 1) if i % 2 == 0 else (i - 1)), here) for i in range(PLAYERS - 2)])
        note(answers)
        seen["crosswise"] += tally(answers)
        for a, o in db.rows("SELECT auction_id, owner_id FROM commerce_auction WHERE auction_id IN %s", things):
            if db.one("SELECT type FROM commerce_auction WHERE auction_id = %s", a) == 1:
                note([db.withdraw(a, o)])
            note([db.fetch(a, o, here)])
    print(f"  {PLAYERS - 2} buy from each other crosswise, {rounds} times: {dict(seen['crosswise'])}")
    expect("all of them bought", dict(seen["crosswise"]), {"done": rounds * (PLAYERS - 2)})
    balance(db, lines)


# ---------------------------------------------------------------- Killed connections

def killed(db, rounds=10):
    """The connection is killed while the call stands still between its changes:
    another one holds a row that the call needs late. Nothing of it may stay."""
    mira, tavo = character(5), character(6)
    here = PLACES[0]
    blocker, victim = Db(), Db()

    def money_and_things():
        return (credits(db, mira), credits(db, tavo), db.rows("SELECT * FROM commerce_auction ORDER BY auction_id"),
                db.rows("SELECT id, parent_id FROM items WHERE parent_id IN (%s, %s, %s) ORDER BY id", here, mira + 1, tavo + 1),
                db.one("SELECT COUNT(*) FROM trade_log"))

    def kill_in(what, call, block, *values, stays=False):
        before = money_and_things()
        blocker.rows("START TRANSACTION")
        blocker.rows(block, *values)
        result = []

        def run():
            try:
                result.append(call(victim))
            except pymysql.err.MySQLError as e:
                result.append(e)
        thread = threading.Thread(target=run)
        thread.start()
        waiting = changed = 0
        # innodb_trx is only made anew when nobody has read it for 0.1 s
        for _ in range(100):
            time.sleep(.12)
            waiting = db.rows("SELECT trx_state = 'LOCK WAIT', trx_rows_modified FROM information_schema.innodb_trx WHERE trx_mysql_thread_id = %s", victim.id)
            if waiting and waiting[0][0]:
                changed = waiting[0][1]
                break
        if not stays:
            expect(f"{what}: stands still after some changes", changed > 0, True)
        db.rows(f"KILL CONNECTION {victim.id}")
        thread.join()
        blocker.rows("ROLLBACK")
        expect(f"{what}: the caller gets an error", isinstance(result[0], pymysql.err.MySQLError), True)
        for _ in range(100):
            time.sleep(.12)
            if not db.rows("SELECT 1 FROM information_schema.innodb_trx WHERE trx_mysql_thread_id = %s", victim.id):
                break
        if not stays:
            expect(f"{what}: nothing of it stays", money_and_things(), before)
        counts[f"killed in the middle of {what} ({changed} rows changed)"] += 1
        victim.connect()

    for n in range(rounds):
        thing = make(db, mira + 1)
        # the fee is paid, the thing on its way to the terminal
        kill_in("list", lambda c: c.list(thing, mira, here), "SELECT id FROM items WHERE parent_id = %s FOR UPDATE", here)
        expect("list after it", db.list(thing, mira, here) > 0, True)
        # all credits have moved, the listing gets its new owner
        kill_in("buy", lambda c: c.buy(thing, tavo, here, cash=50, bank=50), "SELECT id FROM characters WHERE id = %s FOR UPDATE", tavo)
        expect("buy after it", db.buy(thing, tavo, here, cash=50, bank=50) > 0, True)
        # logged, the thing on its way to the inventory
        kill_in("fetch", lambda c: c.fetch(thing, tavo, here), "SELECT id FROM items WHERE parent_id = %s FOR UPDATE", tavo + 1)
        expect("fetch after it", db.fetch(thing, tavo, here) > 0, True)
        # the first of two has ended, which stays, and the second is held
        other = make(db, mira + 1)
        expect("two listings", (db.list(thing, tavo, here) > 0, db.list(other, mira, here) > 0), (True, True))
        db.clock(DAY)
        kill_in("expiry", lambda c: c.expire(), "SELECT auction_id FROM commerce_auction WHERE auction_id = %s FOR UPDATE", max(thing, other), stays=True)
        types = lambda: [t for t, in db.rows("SELECT type FROM commerce_auction WHERE auction_id IN (%s, %s) ORDER BY auction_id", thing, other)]
        expect("one has ended", types(), [2, 1])
        db.expire()
        expect("expiry after it ends the other", types(), [2, 2])
        db.fetch(thing, tavo, here)
        db.fetch(other, mira, here)
    balance(db)


# ---------------------------------------------------------------- Random actions

class Player(threading.Thread):
    """One connection that does anything for anybody."""

    def __init__(self, n, todo, others):
        super().__init__()
        self.db, self.todo, self.others = Db(), todo, others
        self.random = random.Random(f"{args.seed}/{n}")
        self.lines, self.unknown, self.error, self.results = [], 0, None, collections.Counter()

    def run(self):
        try:
            while True:
                try:
                    self.todo.pop()
                except IndexError:
                    return
                self.act()
        except Exception as e:
            self.error = repr(e)

    def trade(self, what, call):
        """A trading call, which another thread may kill."""
        with self.db.lock:
            self.db.may_be_killed = True
        try:
            answer = call()
        except pymysql.err.MySQLError as e:
            answer = e
        with self.db.lock:
            self.db.may_be_killed = False
            was_killed = self.db.killed
        if was_killed:
            self.db.con.close()
            self.db.connect()
        if isinstance(answer, Exception):
            if was_killed:
                self.unknown += 1
                self.results[what, "killed"] += 1
            elif answer.args[0] == 1213:
                self.results[what, "refused after a second deadlock"] += 1
            else:
                raise answer
            return
        if what == "expire":
            for row in answer:
                self.lines.append(row[0])
                self.results[what, row[1]] += 1
        else:
            if answer > 0:
                self.lines.append(answer)
            self.results[what, "done" if answer > 0 else answer] += 1

    def act(self):
        r, db = self.random, self.db
        who = character(r.randrange(PLAYERS))
        place = r.choice(PLACES)
        action = r.choices(("list", "buy", "withdraw", "fetch", "expire", "bid", "late", "tip", "swap", "kill"),
                           (24, 24, 8, 24, 3, 12, 2, 5, 4, 3))[0]
        if action == "list":
            group = r.choices((7, 8), (5, 1))[0]
            table = "items" if group == 7 else "resource_containers"
            # from his inventory or his bag; now and then somebody else's
            holders = [who + 1] + [i for i, in db.rows("SELECT id FROM items WHERE parent_id = %s AND item_type = 788", who + 1)]
            things = db.rows(f"SELECT x.id FROM {table} x JOIN trade_test_things t ON t.id = x.id AND t.item_group = %s WHERE x.parent_id = %s", group, r.choice(holders))
            if things:
                thing = r.choice(things)[0]
                seller = who if r.random() < .95 else character(r.randrange(PLAYERS))
                price, kind, cash = r.choice((0, 1, 77, 500, 20000, 20001)), r.choice((0, 1, 1, 1, 1)), r.randrange(21)
                self.trade("list", lambda: db.list(thing, seller, place, price, kind, group, r.choice((3600, DAY, 7 * DAY)), cash, 20 - cash))
        elif action in ("buy", "withdraw", "fetch"):
            wanted = {"buy": "type = 1", "withdraw": f"type IN (0, 1) AND owner_id = {who}", "fetch": "type = 2"}[action]
            if r.random() < .1:
                wanted = "1"
            # few to choose from, so that several want the same
            rows = db.rows(f"SELECT auction_id, owner_id, bazaar_id, price FROM commerce_auction WHERE {wanted} ORDER BY auction_id LIMIT 12")
            if rows:
                listing, owner, lies_at, price = r.choice(rows)
                if action == "buy":
                    price += r.choice((0,) * 19 + (-1,))
                    cash = r.randint(0, max(price, 0))
                    self.trade("buy", lambda: db.buy(listing, who, place, price, cash, price - cash))
                elif action == "withdraw":
                    self.trade("withdraw", lambda: db.withdraw(listing, who))
                else:
                    fetcher, where = (owner, lies_at) if r.random() < .9 else (who, place)
                    self.trade("fetch", lambda: db.fetch(listing, fetcher, where))
        elif action == "expire":
            db.clock(r.choice((0, 600, 3600, DAY, 20 * DAY)))
            self.trade("expire", db.expire)
        elif action == "bid":
            rows = db.rows("SELECT auction_id, price FROM commerce_auction WHERE type = 0 LIMIT 5")
            if rows:
                listing, price = r.choice(rows)
                bid = price + r.choice((-1, 0, 1, 5, 200))
                most, bank = bid + r.choice((0, 0, 10, 500)), r.choice((0, 1))
                held = db.one("SELECT held FROM commerce_bidhistory WHERE auction_id = %s AND bidder_id = %s", listing, who) or 0
                self.trade("bid", lambda: db.bid(listing, who, place, bid, most, max(most - held - bank, 0), bank))
        elif action == "late":
            # a zone's old write arrives after the listing: the thing is back
            rows = db.rows("SELECT auction_id, owner_id, bazaar_id FROM commerce_auction WHERE type IN (0, 1, 2) AND itemtype = 7 LIMIT 40")
            if rows:
                listing, owner, lies_at = r.choice(rows)
                db.rows("INSERT INTO trade_test_late VALUES (%s)", listing)
                db.rows("UPDATE items SET parent_id = %s WHERE id = %s AND parent_id = %s", owner + 1, listing, lies_at)
                self.results["late write", "done" if db.cur.rowcount else "nothing"] += 1
        elif action == "tip":
            # other credits on the move at the same time, as sp_MultiTransaction does it
            other = character(r.randrange(PLAYERS - 1))
            amount = r.randint(1, 5000)
            if other != who:
                db.rows("START TRANSACTION")
                try:
                    db.cur.execute("INSERT INTO trade_test_moves VALUES (%s, 0, %s), (%s, %s, 0)", (who, -amount, other, amount))
                    db.cur.execute("UPDATE banks SET credits = credits - %s WHERE id = %s", (amount, who + BANK_ID))
                    db.cur.execute("UPDATE inventories SET credits = credits + %s WHERE id = %s", (amount, other + INVENTORY))
                    db.cur.execute("COMMIT")
                    self.results["tip", "done"] += 1
                except pymysql.err.MySQLError as e:
                    db.cur.execute("ROLLBACK")
                    self.results["tip", f"error {e.args[0]}"] += 1
        elif action == "swap":
            # a thing goes from one inventory to another, as in the trade window
            other = character(r.randrange(PLAYERS))
            thing = db.one("SELECT id FROM items WHERE parent_id = %s AND item_type = 201 LIMIT 1", who + 1) or 0
            db.rows("UPDATE items SET parent_id = %s WHERE id = %s AND parent_id = %s", other + 1, thing, who + 1)
            self.results["swap", "done" if db.cur.rowcount else "nothing"] += 1
        else:
            victim = r.choice([p for p in self.others if p.db.may_be_killed] or [self])
            with victim.db.lock:
                if victim.db.may_be_killed and not victim.db.killed:
                    victim.db.killed = True
                    db.rows(f"KILL CONNECTION {victim.db.id}")


def random_actions(db, dbs):
    lines = [i for i, in db.rows("SELECT id FROM trade_log WHERE action NOT IN ('purged', 'closed', 'missing', 'outbid', 'refund')")]
    first = max(lines, default=0)
    todo = [None] * args.actions
    players = []
    for n in range(THREADS):
        players.append(Player(n, todo, players))
    began = time.time()
    for p in players:
        p.start()
    while any(p.is_alive() for p in players):
        time.sleep(.5)
        balance(db, quiet=True)
        counts["balance while the actions ran"] += 1
    took = time.time() - began
    results = collections.Counter()
    for p in players:
        results += p.results
        lines += p.lines
        expect("a thread ran to its end", p.error, None)
    print(f"  {args.actions} actions of {THREADS} connections in {took:.0f} s")
    for what in dict.fromkeys(w for w, _ in results):
        print(f"    {what}: " + ", ".join(f"{n} {a}" for (w, a), n in sorted(results.items(), key=lambda x: -x[1]) if w == what))
    kinds = db.rows("SELECT action, COUNT(*) FROM trade_log WHERE id > %s GROUP BY action", first)
    print("    log: " + ", ".join(f"{n} {a}" for a, n in kinds))
    balance(db, lines, sum(p.unknown for p in players))


# ----------------------------------------------------------------

def main():
    global args
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--actions", type=int, default=10000)
    parser.add_argument("--seed", default="1")
    parser.add_argument("--only", default="single,contests,killed,random")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db = Db()
    if args.check:
        balance(db)
    else:
        deadlocks = lambda: int(db.rows("SHOW GLOBAL STATUS LIKE 'Innodb_deadlocks'")[0][1])
        before = deadlocks()
        setup(db)
        dbs = [Db() for _ in range(THREADS)]
        for name, part in (("single", lambda: single(db)), ("contests", lambda: contests(db, dbs)),
                           ("killed", lambda: killed(db)), ("random", lambda: random_actions(db, dbs))):
            if name in args.only.split(","):
                print(name)
                part()
        print(f"deadlocks the database resolved: {deadlocks() - before}")
    for what, n in sorted(counts.items()):
        print(f"{what}: {n}")
    print(f"{len(failures)} FAILED" if failures else "all right")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
