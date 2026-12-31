#!/usr/bin/env python3
"""Tests what the database has and does for Jedi that are hunted, for the trials of a knight and for the councils (migrations 374 to 376): whom the trials are about and
where they are, the robes, and the places, votes and dues of the councils, also from many connections at once.

For a database of its own only, as trade_test.py. It refuses port 3306.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    council_test.py --port 3310 [--rounds 20]

Needs PyMySQL (as the portal does).
"""
import argparse
import sys

import trade_test as base
from trade_test import Db, character, expect, together

CONNECTIONS = 16
LIGHT, DARK = 1, 2
# as data/script/jedi/knight_rules.cs has them
FOES = ("tusken_raider ancient_bull_rancor stintaril_prowler blurrg_raptor enraged_kimogila peko_peko_albatross graul_marauder storm_commando rebel_commando imperial_general"
        " imperial_high_general imperial_surface_marshal rebel_general rebel_high_general rebel_surface_marshal geonosian_acklay_bunker_boss nightsister_elder"
        " gaping_spider_recluse_giant_kiin_dray giant_canyon_krayt_dragon").split()
# where a lair of each has to be: planets of the trials' texts
WILD = {"stintaril_prowler": 9, "blurrg_raptor": 3, "peko_peko_albatross": 5, "graul_marauder": 1, "ancient_bull_rancor": 2, "enraged_kimogila": 4, "giant_canyon_krayt_dragon": 8}


def hunted(db):
    expect("a setting for all that makes visible", db.one("SELECT COUNT(*) FROM jedi_settings WHERE name LIKE 'visibility\\_%%' AND value > 0 AND source <> ''"), 7)
    expect("and for the hunters", db.one("SELECT COUNT(*) FROM bounty_settings WHERE name LIKE 'jedi\\_%%' AND value > 0 AND source <> ''"), 4)
    who = character(1)
    db.rows("INSERT INTO character_bounties (character_id, tier, model, npc_id, planet_id, target_player, taken_at) VALUES (%s, 3, '', 0, 8, %s, 5)", who, character(2))
    expect("a mission on a Jedi", db.one("SELECT CONCAT(target_player, ' ', taken_at) FROM character_bounties WHERE character_id = %s", who), f"{character(2)} 5")
    db.rows("DELETE FROM character_bounties WHERE character_id = %s", who)


def knights(db):
    expect("the trials are a quest that can be begun again", db.one("SELECT CONCAT(repeatable, wait_seconds) FROM quest_definitions WHERE name = 'knight_trials'"), "10")
    for foe in FOES:
        expect(f"{foe} is somebody", db.one("SELECT COUNT(*) > 0 FROM non_persistent_npcs WHERE stf_variable_id = %s", foe), 1)
        met = db.one("SELECT (SELECT COUNT(*) FROM knight_foes f JOIN non_persistent_npcs n ON n.id = f.npc_id WHERE n.stf_variable_id = %s)"
                     " + (SELECT COUNT(*) FROM lairs l JOIN creature_groups g ON g.creature_group_id = l.creature_group JOIN non_persistent_npcs n ON n.id = g.creature_id WHERE n.stf_variable_id = %s)", foe, foe)
        if foe != "tusken_raider":      # they stand in their fort and their camps, as their own migrations have them
            expect(f"{foe} can be met", met > 0, True)
    for foe, planet in WILD.items():
        expect(f"{foe} lives where the client says", db.one("SELECT GROUP_CONCAT(DISTINCT s.spawn_planet) FROM lairs l JOIN spawns s ON s.id = l.creature_spawn_region JOIN creature_groups g"
               " ON g.creature_group_id = l.creature_group JOIN non_persistent_npcs n ON n.id = g.creature_id WHERE n.stf_variable_id = %s", foe), str(planet))
    expect("their lairs have what lairs have", db.one("SELECT COUNT(DISTINCT c.n) FROM (SELECT COUNT(*) n FROM lair_attributes WHERE lair_id BETWEEN 30112 AND 30115 GROUP BY lair_id) c"), 1)
    expect("everybody new is complete", db.one("SELECT COUNT(*) FROM non_persistent_npcs n WHERE n.id BETWEEN 25151 AND 25164 AND 6 = (SELECT COUNT(*) FROM non_persistent_npc_attributes v JOIN attributes a"
           " ON a.id = v.attribute_id WHERE v.npc_id = n.id AND a.name IN ('creature_ham_min', 'creature_ham_max', 'creature_damage_min', 'creature_damage_max', 'creature_xp', 'creature_health') AND v.value > 0)"), 14)
    expect("the sides of the officers", db.one("SELECT GROUP_CONCAT(faction ORDER BY id SEPARATOR '') FROM non_persistent_npcs WHERE id BETWEEN 25158 AND 25164"), "3332222")
    expect("those in caves have a room there", db.one("SELECT COUNT(*) FROM knight_foes f WHERE f.building_id > 0 AND NOT EXISTS (SELECT 1 FROM cells c WHERE c.id = f.building_id + f.room"
           " AND c.parent_id = f.building_id)"), 0)
    expect("a source for each place", db.one("SELECT COUNT(*) FROM knight_foes WHERE source = '' OR npc_id = 0"), 0)


def robes(db):
    for side in ("light", "dark"):
        expect(f"five robes of the {side} council and their ranks", db.one("SELECT GROUP_CONCAT(f.attribute_value ORDER BY t.object_string SEPARATOR ' ') FROM item_family_attribute_defaults f"
               " JOIN attributes a ON a.id = f.attribute_id JOIN item_types t ON t.id = f.item_type_id WHERE a.name = 'skill_required' AND t.object_string LIKE %s", f"%robe\\_jedi\\_{side}%"),
               " ".join(f"@skl_n:force_rank_{side}_{rank}" for rank in ("novice", "rank_01", "rank_05", "rank_08", "rank_10")))
    expect("all of them skills", db.one("SELECT COUNT(*) FROM item_family_attribute_defaults f JOIN attributes a ON a.id = f.attribute_id JOIN item_types t ON t.id = f.item_type_id"
           " JOIN skills s ON s.skill_name = SUBSTRING(f.attribute_value, 8) WHERE a.name = 'skill_required' AND t.object_string LIKE '%%robe\\_jedi\\_%%'"), 11)
    expect("the command has its script", db.one("SELECT scripthook FROM command_table WHERE commandname = 'showCouncilRank'"), "script/jedi/path.cs")
    expect("the sentinels' sides", db.one("SELECT GROUP_CONCAT(faction ORDER BY id SEPARATOR '') FROM non_persistent_npcs WHERE id IN (25173, 25174)"), "23")
    expect("both houses are there", db.one("SELECT COUNT(*) FROM buildings WHERE id IN (3435626, 8525417) AND planet_id = 9"), 2)


def member(db, who, side, rank, won=None):
    db.rows("REPLACE INTO council_members (character_id, side, `rank`) VALUES (%s, %s, %s)", who, side, rank)
    if won is not None:
        db.rows("REPLACE INTO council_petitions (character_id, side, `rank`, won) VALUES (%s, %s, %s, %s)", who, side, rank + 1, won)


def rank_of(db, who):
    return db.one("SELECT `rank` FROM council_members WHERE character_id = %s", who)


def councils(db, dbs, rounds):
    one, two = character(1), character(2)
    take = lambda d, who, rank, places: d.one("SELECT sf_CouncilTake(%s, %s, %s)", who, rank, places)
    expect("who is no member takes nothing", take(db, one, 1, 10), 0)
    member(db, one, LIGHT, 1, won=0)
    expect("nor who hasn't won", (take(db, one, 2, 10), rank_of(db, one)), (0, 1))
    member(db, one, LIGHT, 1, won=1)
    expect("nor another rank", (take(db, one, 3, 10), rank_of(db, one)), (0, 1))
    expect("nor without a place", (take(db, one, 2, 0), rank_of(db, one)), (0, 1))
    member(db, two, DARK, 2)
    expect("the other council's don't count", (take(db, one, 2, 1), rank_of(db, one)), (1, 2))
    expect("and the petition is over", (db.one("SELECT COUNT(*) FROM council_petitions"), take(db, one, 3, 10)), (0, 0))
    expect("a fall", (db.one("SELECT sf_CouncilFall(%s, 2, 1)", one), rank_of(db, one)), (1, 1))
    expect("not twice", (db.one("SELECT sf_CouncilFall(%s, 2, 1)", one), rank_of(db, one)), (0, 1))
    expect("one vote", [db.one("SELECT sf_CouncilVote(102, %s)", one) for _ in range(2)] + [db.one("SELECT sf_CouncilVote(103, %s)", one)], [1, 0, 1])

    many = [character(10 + n) for n in range(len(dbs))]
    for _ in range(rounds):
        db.rows("DELETE FROM council_members")
        for who in many:
            member(db, who, LIGHT, 1, won=1)
        answers = together(dbs, [lambda d, who=who: take(d, who, 2, 3) for who in many])
        taken = db.one("SELECT COUNT(*) FROM council_members WHERE `rank` = 2")
        if taken > 3 or taken != sum(1 for answer in answers if answer == 1):
            expect("three places for sixteen at once", (taken, answers), "three at most, and each said so")
            return
    expect("three places for sixteen at once, however often", True, True)
    for _ in range(rounds):
        db.rows("INSERT INTO council_dues (character_id, experience) VALUES (%s, -100)", one)
        due = db.one("SELECT MAX(id) FROM council_dues")
        given = sum(answer for answer in together(dbs, [lambda d: d.one("SELECT sf_CouncilDue(%s)", due) for _ in dbs]))
        votes = sum(answer for answer in together(dbs, [lambda d: d.one("SELECT sf_CouncilVote(%s, 77)", 5000 + due) for _ in dbs]))
        if (given, votes) != (1, 1):
            expect("what is due is given once, a vote counts once", (given, votes), (1, 1))
            return
    expect("what is due is given once, a vote counts once, however often", True, True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    parser.add_argument("--rounds", type=int, default=20)
    base.args = args = parser.parse_args()
    if args.port == 3306:
        sys.exit("not on port 3306: this test needs a database of its own")
    db = Db()
    if db.one("SELECT COUNT(*) FROM characters"):
        sys.exit("this database has characters: the test wants one of its own")
    hunted(db)
    knights(db)
    robes(db)
    councils(db, [Db() for _ in range(CONNECTIONS)], args.rounds)
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    return 1 if base.failures else 0


if __name__ == "__main__":
    sys.exit(main())
