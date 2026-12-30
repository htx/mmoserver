#!/usr/bin/env python3
"""Tests what the database has for bio-engineers (migrations 352 and 353): all creatures' DNA is possible, each deed makes a creature that is there,
what schematics ask for can be made or found; a deed gives one pet and no sample after that, however many ask at once.

For a database of its own only, as trade_test.py: it makes things for characters that aren't there. It refuses port 3306 without --data.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    dna_test.py --port 3310
    dna_test.py --port 3306 --data        (only looks whether all of it is there; any database)

Needs PyMySQL (as the portal does).
"""
import argparse
import sys
import threading

import trade_test as base
from trade_test import Db, expect

INVENTORY, DATAPAD = 1, 3
MIRA, TAVO = 990000000001, 990000000011
LINES = '[{"name":"challenge_level","value":"9"},{"name":"dna_profile","value":"3 0"}]'
STATS = "hardiness fortitude dexterity endurance intellect cleverness dependability courage fierceness power".split()
RESISTS = "kinetic energy blast stun elemental_heat elemental_cold elemental_acid elemental_electrical".split()
ATTACKS = ("", "Stunning Strike", "Dizzy Strike", "Blinding Strike", "Intimidation", "Knockdown", "Crippling Strike", "Mild Poison", "Medium Poison", "Strong Poison",
           "Mild Disease", "Medium Disease", "Strong Disease")


def data(db):
    expect("a source for each setting", db.one("SELECT COUNT(*) FROM dna_settings WHERE source = ''"), 0)
    expect("628 creatures", db.one("SELECT COUNT(*) FROM dna_creatures"), 628)
    expect("which are there", db.one("SELECT COUNT(*) FROM dna_creatures c LEFT JOIN non_persistent_npcs n ON n.id = c.kind WHERE n.id IS NULL"), 0)
    expect("figures from 1 to 1000", db.one("SELECT COUNT(*) FROM dna_creatures WHERE " + " OR ".join("%s NOT BETWEEN 1 AND 1000" % s for s in STATS)), 0)
    expect("resistances up to 100", db.one("SELECT COUNT(*) FROM dna_creatures WHERE " + " OR ".join("(%s <> -99 AND %s NOT BETWEEN 0 AND 100)" % (r, r) for r in RESISTS)), 0)
    expect("attacks that there are", db.one("SELECT COUNT(*) FROM dna_creatures WHERE attack_1 NOT IN %s OR attack_2 NOT IN %s", ATTACKS, ATTACKS), 0)
    expect("no clones among them", db.one("SELECT COUNT(*) FROM dna_creatures WHERE kind BETWEEN 23001 AND 23069"), 0)
    expect("69 deeds", db.one("SELECT COUNT(*) FROM dna_skins"), 69)
    expect("each a thing", db.one("SELECT COUNT(*) FROM dna_skins s LEFT JOIN item_types t ON t.id = s.deed AND t.object_string LIKE '%%/pet_deed/%%' WHERE t.id IS NULL"), 0)
    expect("each a kind of pet", db.one("SELECT COUNT(*) FROM dna_skins s LEFT JOIN pet_kinds k ON k.kind = s.kind LEFT JOIN non_persistent_npcs n ON n.id = s.kind WHERE k.kind IS NULL OR n.id IS NULL"), 0)
    expect("levels go up", db.one("SELECT COUNT(*) FROM dna_levels a JOIN dna_levels b ON b.level > a.level AND (b.pool < a.pool OR b.hit < a.hit)"), 0)
    expect("kinds that give milk", db.one("SELECT COUNT(*) FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id AND a.name = 'creature_milk'") > 60, True)


def thing(db, owner, kind, lines=LINES):
    return db.one("SELECT sf_ThingWithLines(15, %s, %s, %s)", kind, owner + INVENTORY, lines)


def attributes(db, item):
    return dict(db.rows("SELECT a.name, i.value FROM item_attributes i JOIN attributes a ON a.id = i.attribute_id WHERE i.item_id = %s", item))


def at_once(count, ask):
    """What `count` connections get that all ask at the same time."""
    got = []
    threads = [threading.Thread(target=lambda n=n: got.append(ask(Db(), n))) for n in range(count)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    return got


def things(db, deed_type):
    deed = thing(db, MIRA, deed_type)
    expect("a deed with its lines", {k: v for k, v in attributes(db, deed).items() if k in ("challenge_level", "dna_profile")}, {"challenge_level": "9", "dna_profile": "3 0"})
    before = db.one("SELECT COUNT(*) FROM items")
    expect("no unknown lines", thing(db, MIRA, deed_type, '[{"name":"no_such_line","value":"1"}]'), -7)
    expect("nor a thing without them", db.one("SELECT COUNT(*) FROM items"), before)
    odd = '\\" \' ; -- 100%%'
    expect("text stays text", attributes(db, thing(db, MIRA, deed_type, '[{"name":"dna_profile","value":"%s"}]' % odd))["dna_profile"], '" \' ; -- 100%%')


def deeds(db, deed_type, kind):
    db.rows("DELETE FROM pets WHERE parent IN (%s, %s)", MIRA + DATAPAD, TAVO + DATAPAD)
    tame = lambda own, deed, who=MIRA: own.one("SELECT sf_PetOfDeed(%s, %s, %s, 'level=9', 1000000, 40)", deed, who, kind)
    deed = thing(db, MIRA, deed_type)
    expect("not by somebody else", tame(db, deed, TAVO), -1)
    expect("nor as another kind", db.one("SELECT sf_PetOfDeed(%s, %s, %s, '', 1000000, 40)", deed, MIRA, kind + 1), -1)
    got = at_once(8, lambda own, n: tame(own, deed) if n % 2 else own.one("SELECT sf_DnaOfDeed(%s, %s, 9201, %s, 1)", deed, MIRA, LINES))
    expect("one of them got it", len([made for made in got if made and made > 0]), 1)
    expect("and it is gone", db.one("SELECT COUNT(*) FROM items WHERE id = %s", deed) + db.one("SELECT COUNT(*) FROM item_attributes WHERE item_id = %s", deed), 0)
    deed = thing(db, MIRA, deed_type)
    db.rows("INSERT INTO item_customization (id, `1`, `2`) VALUES (%s, 511, 7)", deed)
    made = tame(db, deed)
    expect("its colours", db.one("SELECT own FROM pets WHERE nr = %s", made), "level=9;color1=7;color2=0")
    deed = thing(db, MIRA, deed_type)
    db.rows("DELETE FROM pets WHERE parent = %s", MIRA + DATAPAD)
    full = [db.one("SELECT sf_PetOfDeed(%s, %s, %s, '', 1000000, 1)", thing(db, MIRA, deed_type), MIRA, kind) > 0, db.one("SELECT sf_PetOfDeed(%s, %s, %s, '', 1000000, 1)", deed, MIRA, kind)]
    expect("with a full datapad the deed stays", full + [db.one("SELECT COUNT(*) FROM items WHERE id = %s", deed)], [True, -2, 1])


def samples(db, deed_type):
    deed = thing(db, MIRA, deed_type)
    first = db.one("SELECT sf_DnaOfDeed(%s, %s, 9203, %s, 0)", deed, MIRA, LINES)
    expect("a sample", db.rows("SELECT item_type, parent_id FROM items WHERE id = %s", first), ((9203, MIRA + INVENTORY),))
    expect("the deed is still there", db.one("SELECT COUNT(*) FROM items WHERE id = %s", deed), 1)
    expect("he got none, and it died", db.one("SELECT sf_DnaOfDeed(%s, %s, 0, '[]', 1)", deed, MIRA), 0)
    expect("no more of it", db.one("SELECT sf_DnaOfDeed(%s, %s, 9203, %s, 0)", deed, MIRA, LINES), -1)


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
    db = Db()
    data(db)
    if not args.data:
        deed_type, kind = db.rows("SELECT deed, kind FROM dna_skins ORDER BY deed LIMIT 1")[0]
        things(db, deed_type)
        deeds(db, deed_type, kind)
        samples(db, deed_type)
        db.rows("DELETE FROM pets WHERE parent IN (%s, %s)", MIRA + DATAPAD, TAVO + DATAPAD)
        db.rows("DELETE a FROM item_attributes a JOIN items i ON i.id = a.item_id WHERE i.parent_id IN (%s, %s)", MIRA + INVENTORY, TAVO + INVENTORY)
        db.rows("DELETE c FROM item_customization c JOIN items i ON i.id = c.id WHERE i.parent_id IN (%s, %s)", MIRA + INVENTORY, TAVO + INVENTORY)
        db.rows("DELETE FROM items WHERE parent_id IN (%s, %s)", MIRA + INVENTORY, TAVO + INVENTORY)
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    sys.exit(1 if base.failures else 0)


if __name__ == "__main__":
    main()
