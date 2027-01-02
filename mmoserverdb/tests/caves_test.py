#!/usr/bin/env python3
"""Tests that everything of Nym's theme park, the Warren, the Geonosian laboratory and the Death Watch bunker (migrations 377, 378, 380, 381), and the people of the planets' caves (401, 402), is in the database: INSERT IGNORE leaves out a row whose number is
taken, or that names something that isn't there, without a word. Reads only.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    caves_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import os
import sys

import pymysql

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tools", "reference"))
import bunker_sql as bunker  # noqa: E402
import caves_sql as caves  # noqa: E402
import laboratory_sql as lab  # noqa: E402
import nightsister_cave_sql as sisters  # noqa: E402
import nym_sql as nym  # noqa: E402
import warren_sql as warren  # noqa: E402

NYM_KINDS = {**nym.NPC, **{key: nym.FIRST_LIKE + n for n, key in enumerate(nym.LIKE)}}


def questions(name, npcs, kinds, items, talks, places, first_lair, building):
    """What has to come out as 1."""
    who, things, conversations = (f"BETWEEN {min(v.values())} AND {max(v.values())}" for v in (npcs, items, talks))
    lairs = f"BETWEEN {first_lair} AND {first_lair + len(places) - 1}"
    members = sum(len({m for w in key for m in kinds[w].split()}) for key in {tuple(sorted(row["who"].split())) for row in places})
    return {
        f"{name}: who takes part": f"SELECT COUNT(*) = {len(npcs)} FROM non_persistent_npcs WHERE id {who}",
        f"{name}: their health": f"SELECT COUNT(*) = 0 FROM non_persistent_npcs n WHERE n.id {who} AND (SELECT COUNT(*) FROM non_persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)"
                                 " WHERE v.npc_id = n.id AND a.name IN ('creature_health', 'creature_strength', 'creature_constitution')) < 3",
        f"{name}: who fights knows how": f"SELECT COUNT(*) = 0 FROM non_persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'creature_is_aggressive') WHERE v.npc_id {who}"
                                         " AND v.value = '1' AND (SELECT COUNT(*) FROM non_persistent_npc_attributes w INNER JOIN attributes b ON (b.id = w.attribute_id) WHERE w.npc_id = v.npc_id"
                                         " AND b.name IN ('creature_damage_min', 'creature_damage_max', 'creature_tohit', 'creature_xp', 'creature_attack_range')) < 5",
        f"{name}: things": f"SELECT COUNT(*) = {len(items)} FROM item_types t WHERE t.id {things} AND (SELECT COUNT(*) FROM item_family_attribute_defaults d WHERE d.item_type_id = t.id AND d.family_id = 9) >= 2",
        f"{name}: talks": f"SELECT COUNT(*) = {len(talks)} FROM conversations WHERE id {conversations}",
        f"{name}: answers that lead somewhere": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
                                                f" WHERE p.conversation_id {conversations} AND p.option_batch > 0 AND o.pageLink > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)",
        f"{name}: who stands where": f"SELECT COUNT(*) = {len(places)} FROM lairs l INNER JOIN lair_templates t ON (t.id = l.lair_template) WHERE l.id {lairs}",
        f"{name}: their kinds": f"SELECT COUNT(DISTINCT g.id) = {members} FROM lairs l INNER JOIN creature_groups g ON (g.creature_group_id = l.creature_group)"
                                f" INNER JOIN non_persistent_npcs n ON (n.id = g.creature_id) WHERE l.id {lairs}",
        f"{name}: in rooms that exist": "SELECT COUNT(*) = 0 FROM lair_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'lair_cell') LEFT JOIN cells c ON (c.id = v.value)"
                                        f" WHERE v.lair_id {lairs} AND (c.id IS NULL OR c.parent_id NOT IN ({building}))",
        f"{name}: a spot for each": "SELECT COUNT(*) = 0 FROM lair_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'lair_slot_positions') INNER JOIN lair_attributes w ON (w.lair_id = v.lair_id)"
                                    " INNER JOIN attributes b ON (b.id = w.attribute_id AND b.name = 'lair_wave_size')"
                                    f" WHERE v.lair_id {lairs} AND LENGTH(v.value) - LENGTH(REPLACE(v.value, ';', '')) + 1 != w.value",
    }


def people(name, module, first_lair, places, kinds):
    """Of a generator with nothing but lairs."""
    lairs, new = f"BETWEEN {first_lair} AND {first_lair + len(places) - 1}", f"BETWEEN {module.FIRST_LIKE} AND {module.FIRST_LIKE + len(module.LIKE) - 1}"
    members = sum(len({module.NPC[m] for w in key[1:] for m in kinds[w].split()}) for key in {(row["planet"], *sorted(row["who"].split())) for row in places})
    everything = questions(name, {k: v for k, v in module.NPC.items() if k in module.LIKE}, kinds, {"": 0}, {"": 0}, places, first_lair, "SELECT id FROM buildings")
    # how near one has to come is said of the lair (lair_sight)
    return {**{what: sql.replace(", 'creature_attack_range')) < 5", ")) < 4") for what, sql in everything.items() if what.split(": ")[1] in ("who takes part", "their health", "who fights knows how", "who stands where", "in rooms that exist", "a spot for each")},
            f"{name}: their kinds": f"SELECT COUNT(DISTINCT g.id) = {members} FROM lairs l INNER JOIN creature_groups g ON (g.creature_group_id = l.creature_group) INNER JOIN non_persistent_npcs n ON (n.id = g.creature_id) WHERE l.id {lairs}",
            f"{name}: none twice": f"SELECT COUNT(*) = COUNT(DISTINCT id) FROM lairs WHERE id {lairs}",
            f"{name}: each of the rooms is on its planet": "SELECT COUNT(*) = 0 FROM lairs l INNER JOIN spawns s ON (s.id = l.creature_spawn_region) INNER JOIN lair_attributes v ON (v.lair_id = l.id) INNER JOIN attributes a"
                                                             " ON (a.id = v.attribute_id AND a.name = 'lair_cell') INNER JOIN cells c ON (c.id = v.value) INNER JOIN buildings b ON (b.id = c.parent_id)"
                                                             f" WHERE l.id {lairs} AND b.planet_id != s.spawn_planet",
            f"{name}: names the client knows": f"SELECT COUNT(*) = {len(module.LIKE)} FROM non_persistent_npcs WHERE id {new} AND stf_file_id IN ('mob/creature_names', 'monster_name')"}


QUESTIONS = {
    **people("the caves", caves, caves.FIRST_LAIR, caves.spots("cave_places.csv"), caves.KINDS),
    **people("Axkva Min's cave", sisters, sisters.FIRST_LAIR, sisters.spots("nightsister_cave_places.csv"), sisters.KINDS),
    "Axkva Min: what she carries": "SELECT COUNT(*) = 2 FROM loot_rules r INNER JOIN loot_pool_items p ON (p.pool = r.pool) INNER JOIN item_types t ON (t.id = p.item_type_id) WHERE r.npc_match = 'axkva_min'"
                                   " AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = t.id AND d.family_id = p.item_family)",
    "Axkva Min: her script": "SELECT COUNT(*) = 1 FROM config_zone_scripts WHERE planet_id = 2 AND file = 'script/quests/nightsisters/cave.cs'",
    **questions("Nym", NYM_KINDS, nym.KINDS, nym.ITEM, nym.TALK, nym.spots("nym_places.csv"), nym.FIRST_LAIR, "5126308, 5645584, 5126270"),
    **questions("the Warren", warren.NPC, warren.KINDS, warren.ITEM, warren.TALK, warren.places(), warren.FIRST_LAIR, "8575671"),
**questions("the laboratory", lab.NPC, lab.KINDS, lab.ITEM, lab.TALK, lab.places(), lab.FIRST_LAIR, "1627780"),
    "the laboratory: parts": f"SELECT COUNT(*) = {len(lab.PARTS)} FROM item_types t WHERE t.id BETWEEN {min(lab.PART_ID.values())} AND {max(lab.PART_ID.values())}"
                             " AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = t.id AND d.family_id = 13)",
    "the laboratory: what the parts add": "SELECT COUNT(*) = 1 FROM item_types t INNER JOIN item_family_attribute_defaults d ON (d.item_type_id = t.id AND d.family_id = 13) INNER JOIN attributes a ON (a.id = d.attribute_id)"
                                          " WHERE t.stf_name = 'geonosian_sword_core' AND a.name = 'attackspeed' AND d.attribute_value = '-4'",
    "the laboratory: loot": f"SELECT COUNT(*) = {len(lab.RULES)} FROM loot_rules r WHERE r.id BETWEEN {lab.FIRST_RULE} AND {lab.FIRST_RULE + len(lab.RULES) - 1} AND EXISTS (SELECT 1 FROM loot_pool_items p WHERE p.pool = r.pool)"
                            " AND EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.stf_variable_id LIKE r.npc_match)",
    "the laboratory: every loot has its kind": f"SELECT COUNT(*) = {sum(map(len, lab.POOLS.values()))} FROM loot_pool_items p INNER JOIN item_types t ON (t.id = p.item_type_id) WHERE p.pool LIKE 'lab\\_%'"
                                               " AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = t.id AND d.family_id = p.item_family)",
    "the laboratory: the plans": "SELECT COUNT(*) = 1 FROM quest_rewards r INNER JOIN quest_definitions d ON (d.quest_id = r.quest_id AND d.name = 'laboratory_plans' AND d.repeatable = 0)"
                                 " INNER JOIN item_types t ON (t.id = r.item_type AND t.stf_name = 'geonosian_tenloss_dxr6_schematic') INNER JOIN schematic_items s ON (s.item_type_id = t.id)",
    "the laboratory: what the miner buys": "SELECT COUNT(*) = 7 FROM junk_items j INNER JOIN item_types t ON (t.id = j.item_type_id AND t.stf_name LIKE 'relic\\_gbb%') WHERE j.buyer = 'geonosian'",
    "the laboratory: its script": "SELECT GROUP_CONCAT(planet_id ORDER BY planet_id) = '0,5,9' FROM config_zone_scripts WHERE file = 'script/quests/laboratory/laboratory.cs'",
**questions("the bunker", bunker.NPC, bunker.KINDS, bunker.ITEM, bunker.TALK, bunker.spots("bunker_places.csv"), bunker.FIRST_LAIR, "5996314"),
    # two of them are clothes and a deed
    "the bunker: things": f"SELECT COUNT(DISTINCT d.item_type_id) = {len(bunker.ITEM)} FROM item_types t INNER JOIN item_family_attribute_defaults d ON (d.item_type_id = t.id AND d.family_id ="
                          f" CASE t.id WHEN {bunker.REBREATHER} THEN 7 WHEN {bunker.DEED} THEN 15 ELSE 9 END) WHERE t.id BETWEEN {min(bunker.ITEM.values())} AND {max(bunker.ITEM.values())}",
    "the bunker: the jetpack's deed": f"SELECT COUNT(*) = 1 FROM item_types t INNER JOIN vehicle_types v ON (v.vehicle_object_string LIKE CONCAT('%', t.stf_name, '.iff') AND v.vehicle_itno_object_string IS NOT NULL) WHERE t.id = {bunker.DEED}",
    "the bunker: a rebreather is worn like the other": f"SELECT COUNT(DISTINCT equipSlots, object_string) = 1 FROM item_types WHERE id IN (628, {bunker.REBREATHER})",
    "the bunker: loot": f"SELECT COUNT(*) = {len(bunker.RULES)} FROM loot_rules r WHERE r.id BETWEEN {bunker.FIRST_RULE} AND {bunker.FIRST_RULE + len(bunker.RULES) - 1} AND EXISTS (SELECT 1 FROM loot_pool_items p WHERE p.pool = r.pool)"
                        " AND (r.npc_match = 'humanoid' OR EXISTS (SELECT 1 FROM non_persistent_npcs n WHERE n.stf_variable_id LIKE r.npc_match))",
    "the bunker: every loot has its kind": f"SELECT COUNT(*) = {sum(map(len, bunker.POOLS.values()))} FROM loot_pool_items p WHERE p.pool IN ({', '.join(map(repr, bunker.POOLS))})"
                                          " AND EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = p.item_type_id AND d.family_id = p.item_family)",
    "the bunker: what the rewards are": "SELECT COUNT(*) = 5 FROM quest_rewards r INNER JOIN quest_definitions d ON (d.quest_id = r.quest_id) WHERE d.name LIKE 'watch\\_%' AND (r.kind = 'faction' OR EXISTS"
                                       " (SELECT 1 FROM item_family_attribute_defaults v WHERE v.item_type_id = r.item_type AND v.family_id = r.item_family))",
    "the bunker: who stands there already": f"SELECT COUNT(*) = {len(bunker.STANDING)} FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation')"
                                            f" WHERE n.family = 13 AND n.id IN ({', '.join(map(str, bunker.STANDING))})",
    "the bunker: the Black Sun of the open": f"SELECT COUNT(*) = 10 FROM lairs l INNER JOIN spawns s ON (s.id = l.creature_spawn_region) WHERE l.id BETWEEN {bunker.FIRST_LAIR + 200} AND {bunker.FIRST_LAIR + 260} AND s.spawn_planet IN (2, 3, 9)",
    "the bunker: its script": "SELECT GROUP_CONCAT(planet_id ORDER BY planet_id) = '3,8' FROM config_zone_scripts WHERE file = 'script/quests/bunker/bunker.cs'",
    "Nym's people have their talk": f"SELECT COUNT(*) = 5 FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id) INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation')"
                                    f" WHERE n.family = 13 AND n.id IN ({', '.join(map(str, nym.STANDING))}) AND v.value BETWEEN 2901 AND 2907",
    "the carbine": "SELECT COUNT(*) = 1 FROM quest_rewards r INNER JOIN item_types t ON (t.id = r.item_type AND t.stf_name = 'carbine_nym_slugthrower') INNER JOIN quest_definitions d ON (d.quest_id = r.quest_id AND d.name = 'nym_theme_park')"
                   " WHERE r.kind = 'item' AND r.step = 8 AND EXISTS (SELECT 1 FROM item_family_attribute_defaults v WHERE v.family_id = r.item_family AND v.item_type_id = r.item_type)",
    "three badges": "SELECT COUNT(*) = 3 FROM quest_rewards r INNER JOIN badges b ON (b.name = r.what) INNER JOIN quest_definitions d ON (d.quest_id = r.quest_id)"
                    " WHERE r.kind = 'badge' AND d.name IN ('nym_theme_park', 'warren_compassion', 'warren_hero') AND d.repeatable = 0",
    "the scripts on their planets": "SELECT GROUP_CONCAT(CONCAT(planet_id, file) ORDER BY planet_id) = '1script/quests/warren/warren.cs,4script/quests/nym/park.cs,5script/quests/warren/warren.cs' FROM config_zone_scripts"
                                    " WHERE file IN ('script/quests/warren/warren.cs', 'script/quests/nym/park.cs')",
    "nothing in the scripts' way": f"SELECT (SELECT COUNT(*) FROM items WHERE id IN ({', '.join(map(str, warren.FIXTURES))})) + (SELECT COUNT(*) FROM containers WHERE id IN ({', '.join(map(str, warren.CONTAINERS))})) = 0",
}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()
    db = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh").cursor()
    failed = 0
    for what, sql in QUESTIONS.items():
        db.execute(sql)
        right = bool(db.fetchone()[0])
        failed += not right
        print(("ok    " if right else "WRONG ") + what)
    print(f"{len(QUESTIONS)} questions, {failed} wrong")
    return failed > 0


if __name__ == "__main__":
    sys.exit(main())
