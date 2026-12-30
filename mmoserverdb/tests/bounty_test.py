#!/usr/bin/env python3
"""Tests what the database has for bounty hunters (migrations 358 and 359): settings with their sources, who is offered what, the marks, the places,
the informants, the moves.

It only looks, so any database will do:

    bounty_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import sys

import trade_test as base
from trade_test import Db, expect


def tables(db):
    expect("a source for every setting", db.one("SELECT COUNT(*) FROM bounty_settings WHERE source = ''"), 0)
    expect("a row for each number of boxes", db.one("SELECT COUNT(*) FROM bounty_levels WHERE boxes BETWEEN 0 AND 5"), 6)
    expect("least is less than most", db.one("SELECT COUNT(*) FROM bounty_levels WHERE level_least > level_most OR pay_least > pay_most OR tier NOT BETWEEN 1 AND 3"), 0)
    expect("the tiers are those of the skill", db.one("SELECT GROUP_CONCAT(tier ORDER BY boxes) FROM bounty_levels"), "1,2,2,3,3,3")
    expect("the client's texts for them", db.one("SELECT COUNT(*) FROM mission_types WHERE type IN ('mission_bounty_neutral_easy', 'mission_bounty_neutral_medium',"
           " 'mission_bounty_neutral_hard') AND content > 0"), 3)


def marks(db):
    expect("a mark for each level that is offered, two levels away at most", db.one("SELECT COUNT(*) FROM bounty_levels l WHERE NOT EXISTS (SELECT 1 FROM bounty_marks m"
           " JOIN non_persistent_npcs n ON n.id = m.npc_id WHERE ABS(n.level - l.level_least) <= 2) OR NOT EXISTS (SELECT 1 FROM bounty_marks m"
           " JOIN non_persistent_npcs n ON n.id = m.npc_id WHERE ABS(n.level - l.level_most) <= 2)"), 0)
    attribute = ("SELECT COUNT(*) FROM bounty_marks m LEFT JOIN (SELECT v.npc_id FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id"
                 " WHERE a.name = '%s') h ON h.npc_id = m.npc_id WHERE h.npc_id IS NULL")
    for name in ("creature_ham_min", "creature_ham_max", "creature_damage_min", "creature_damage_max", "creature_weapon", "creature_xp", "creature_respawn_delay"):
        expect(f"each has {name}", db.one(attribute % name), 0)
    expect("none comes back by itself", db.one("SELECT COUNT(*) FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id"
           " WHERE a.name = 'creature_respawn_delay' AND v.npc_id BETWEEN 24001 AND 24999 AND v.value <> '0'"), 0)
    expect("those of hard bounties are there", db.one("SELECT COUNT(*) FROM bounty_levels l JOIN bounty_settings s ON s.name = 'mark_harder' WHERE l.tier > 1 AND NOT EXISTS"
           " (SELECT 1 FROM bounty_marks m JOIN non_persistent_npcs n ON n.id = m.npc_id WHERE ABS(n.level - l.level_most - s.value) <= 2)"), 0)
    expect("the higher the level, the stronger", db.one("SELECT COUNT(*) FROM (SELECT n.level, MAX(IF(a.name = 'creature_ham_min', v.value + 0, 0)) least, MAX(IF(a.name = 'creature_damage_min', v.value + 0, 0)) hit"
           " FROM bounty_marks m JOIN non_persistent_npcs n ON n.id = m.npc_id JOIN non_persistent_npc_attributes v ON v.npc_id = n.id JOIN attributes a ON a.id = v.attribute_id"
           " WHERE a.name IN ('creature_ham_min', 'creature_damage_min') GROUP BY n.level) x JOIN (SELECT n.level, MAX(IF(a.name = 'creature_ham_min', v.value + 0, 0)) least,"
           " MAX(IF(a.name = 'creature_damage_min', v.value + 0, 0)) hit FROM bounty_marks m JOIN non_persistent_npcs n ON n.id = m.npc_id JOIN non_persistent_npc_attributes v ON v.npc_id = n.id"
           " JOIN attributes a ON a.id = v.attribute_id WHERE a.name IN ('creature_ham_min', 'creature_damage_min') GROUP BY n.level) y ON y.level > x.level AND (y.least < x.least OR y.hit < x.hit)"), 0)
    expect("looks for every tier", db.one("SELECT COUNT(DISTINCT tier) FROM bounty_bodies WHERE tier BETWEEN 1 AND 3"), 3)
    expect("the two droids", db.one("SELECT COUNT(*) FROM non_persistent_npcs WHERE id IN (24900, 24901)"), 2)


def places(db):
    expect("ten planets have places and towns", db.one("SELECT COUNT(*) FROM (SELECT planet_id FROM bounty_places GROUP BY planet_id HAVING SUM(town = 0) >= 10 AND SUM(town = 1) >= 3) p"), 10)
    expect("none outside of the map", db.one("SELECT COUNT(*) FROM bounty_places WHERE ABS(x) > 7500 OR ABS(z) > 7500"), 0)


def informants(db):
    of_tier = ("SELECT COUNT(*) FROM persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id JOIN persistent_npcs n ON n.id = v.npc_id"
               " WHERE a.name = 'informant' AND v.value = '%d'")
    for tier, count in ((1, 115), (2, 36), (3, 17)):
        expect(f"informants of tier {tier}", db.one(of_tier % tier), count)
    expect("whoever is in a room is in one", db.one("SELECT COUNT(*) FROM persistent_npcs n LEFT JOIN cells c ON c.id = n.parentId WHERE n.stf_variable_id = 'spynet_operative'"
           " AND n.parentId > 0 AND c.id IS NULL"), 0)


def moves(db):
    expect("the light lightning cannon is a heavy weapon", db.one("SELECT d.attribute_value FROM item_family_attribute_defaults d JOIN attributes a ON a.id = d.attribute_id"
           " WHERE d.item_type_id = 2351 AND a.name = 'weapon_group'"), "512")
    expect("its moves reach 16 m", db.one("SELECT COUNT(*) FROM command_table WHERE commandname LIKE 'fireLightning%%' AND maxrangetotarget = 16 AND requiredWeaponGroup = 512"), 4)
    expect("their cones as well", db.one("SELECT COUNT(*) FROM command_table WHERE commandname LIKE 'fireLightningCone%%' AND area_length = 16"), 2)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default="")
    base.args = parser.parse_args()
    db = Db()
    for part in (tables, marks, places, informants, moves):
        part(db)
    print(f"{base.counts['checks']} checks, {len(base.failures)} failed")
    return 1 if base.failures else 0


if __name__ == "__main__":
    sys.exit(main())
