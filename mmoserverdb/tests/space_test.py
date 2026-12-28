#!/usr/bin/env python3
"""Tests that everything of space (migrations 280 to 322, docs/SPACE.md) is in the database and fits together, and what sf_ShipCreate and
sf_ShipComeHome do. Leaves nothing behind.

    mmoserverdb/setup.sh install          (DB_HOST, DB_PORT, DB_ADMIN_USER)
    space_test.py --port 3310

Needs PyMySQL (as the portal does).
"""
import argparse
import json
import os
import sys

import pymysql

TALKS = "conversation_id BETWEEN 2700 AND 2799"
# What has to come out as 1.
QUESTIONS = {
    "20 places for parts, weapons from 12": "SELECT COUNT(*) = 20 AND MIN(IF(name LIKE 'weapon%', slot, 99)) = 12 FROM ship_slots",
    "kits of a chassis that exists": "SELECT COUNT(*) = 0 FROM ship_kits k WHERE NOT EXISTS (SELECT 1 FROM ship_chassis_slots c WHERE c.chassis = k.chassis)",
    "parts that exist, where the chassis has room": "SELECT COUNT(*) = 0 FROM ship_kit_parts p INNER JOIN ship_kits k ON (k.kit = p.kit) LEFT JOIN ship_components c ON (c.name = p.component)"
                                                     " LEFT JOIN ship_chassis_slots s ON (s.chassis = k.chassis AND s.slot = p.slot) WHERE c.name IS NULL OR s.slot IS NULL",
    "no parts without a ship": "SELECT COUNT(*) = 0 FROM ship_kit_parts p WHERE NOT EXISTS (SELECT 1 FROM ship_kits k WHERE k.kit = p.kit)",
    "ships that can fly and shoot, unless they come empty, are freighters or a yacht, or a mission is about them": "SELECT COUNT(*) = 0 FROM ship_kits k WHERE k.kit NOT LIKE '%freighter%' AND k.kit NOT LIKE '%yacht' AND NOT EXISTS (SELECT 1 FROM space_mission_ships m WHERE m.kit = k.kit AND m.role IN ('ward', 'target')) AND EXISTS (SELECT 1 FROM ship_kit_parts p WHERE p.kit = k.kit) AND (SELECT COUNT(*) FROM ship_kit_parts p WHERE p.kit = k.kit AND ((p.slot = 0 AND p.output > 0)"
                                    " OR (p.slot = 1 AND p.speed > 0 AND p.yaw > 0) OR (p.slot = 12 AND p.max_damage >= p.min_damage AND p.min_damage > 0))) <> 3",
    "reactors that are enough": "SELECT COUNT(*) = 0 FROM (SELECT SUM(energy) > SUM(output) AS bad FROM ship_kit_parts GROUP BY kit) v WHERE bad",
    "engines and guns that the client has a model for": "SELECT COUNT(*) = 0 FROM ship_kit_parts WHERE (slot IN (1, 12) AND component LIKE '%\\_generic') OR (kit = 'basic_hutt_light' AND component NOT LIKE '%z95\\_basic')",
    "a new pilot's ship is a prototype, whose parts can be changed": "SELECT COUNT(*) = 20 FROM pilot_trainers t INNER JOIN ship_kits k ON (k.kit = t.kit) WHERE k.kit LIKE 'prototype\\_%' AND k.starter = 0 AND k.hyperdrive = 1",
    "nobody has one of the old first ships": "SELECT COUNT(*) = 0 FROM ships WHERE kit LIKE 'basic\\_%'",
    "ships no heavier than they may be": "SELECT COUNT(*) = 0 FROM (SELECT SUM(p.mass) > k.max_mass AS bad FROM ship_kits k INNER JOIN ship_kit_parts p ON (p.kit = k.kit) GROUP BY k.kit) v WHERE bad",
    "parts that can be carried, with a name": "SELECT COUNT(*) = 0 FROM ship_components c LEFT JOIN item_types t ON (t.object_string = c.model) WHERE c.model <> '' AND c.type <> 'weapon' AND t.id IS NULL",
    "one kind of thing for each": "SELECT COUNT(*) = 0 FROM (SELECT object_string FROM item_types WHERE object_string LIKE 'object/tangible/ship/%' GROUP BY 1 HAVING COUNT(*) > 1) v",
    "lines of parts that exist": "SELECT COUNT(*) = 0 FROM ship_part_lines l WHERE NOT EXISTS (SELECT 1 FROM attributes a WHERE a.name = l.attribute AND a.internal = 0)",
    "schematics that write no lines nobody knows": "SELECT COUNT(*) = 0 FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id) INNER JOIN draft_craft_batches b ON (b.id = w.craft_batch_id)"
                                                   " INNER JOIN draft_craft_item_attribute_link l ON (l.list_id = b.list_id) INNER JOIN attributes a ON (a.id = l.item_attribute) WHERE d.object_string LIKE 'object/draft_schematic/space/%'"
                                                   " AND a.name IN ('exp_mass', 'exp_armor_hp', 'absorption')",
    "certificates that a skill brings": "SELECT COUNT(*) = 0 FROM ship_kits k WHERE k.certificate <> '' AND NOT EXISTS (SELECT 1 FROM skillcommands c INNER JOIN skills_skillcommands s ON (s.skillcommand_id = c.id) WHERE c.name = k.certificate)",
    "ten stations in space, each above another planet": "SELECT COUNT(*) = 10 AND COUNT(DISTINCT lands_on) = 10 AND SUM(p.name LIKE 'space\\_%') = 10 AND SUM(q.planet_id < 10) = 10 FROM space_stations s"
                                                        " INNER JOIN planet p ON (p.planet_id = s.zone) INNER JOIN planet q ON (q.planet_id = s.lands_on)",
    "starports of theirs that exist": "SELECT COUNT(*) = 0 FROM space_station_ports t INNER JOIN space_stations s ON (s.id = t.station) WHERE NOT EXISTS"
                                      " (SELECT 1 FROM terminals d WHERE d.terminal_type = 16 AND d.dataInt1 = 1 AND d.planet_id = s.lands_on AND d.dataStr = t.port)",
    "every station lands somewhere": "SELECT COUNT(DISTINCT station) = 10 FROM space_station_ports",
    "nine trainers and eleven after them, who stand somewhere and speak": "SELECT COUNT(*) = 20 AND SUM(t.tier = 1) = 9 FROM pilot_trainers t INNER JOIN persistent_npcs n ON (n.id = t.npc AND n.family = 13) INNER JOIN persistent_npc_attributes v ON (v.npc_id = t.npc AND v.value = t.conversation)"
                                                    " INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'base_conversation') INNER JOIN skills s ON (s.skill_name = t.skill) INNER JOIN ship_kits k ON (k.kit = t.kit AND k.device_model <> '')",
    "a ship its new pilot may fly": "SELECT COUNT(*) = 20 FROM pilot_trainers t INNER JOIN ship_kits k ON (k.kit = t.kit) INNER JOIN skills s ON (s.skill_name = t.skill) INNER JOIN skills_skillcommands l ON (l.skill_id = s.skill_id)"
                                    " INNER JOIN skillcommands c ON (c.id = l.skillcommand_id AND c.name = k.certificate)",
    "33 talks, pages without a gap": f"SELECT COUNT(*) = 33 AND SUM(last <> n) = 0 FROM (SELECT conversation_id, MAX(page) AS last, COUNT(*) AS n FROM conversation_pages WHERE {TALKS} GROUP BY 1) v",
    "answers that lead somewhere": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id)"
                                   f" WHERE p.{TALKS} AND p.option_batch > 0 AND o.pageLink > 0 AND NOT EXISTS (SELECT 1 FROM conversation_pages t WHERE t.conversation_id = p.conversation_id AND t.page = o.pageLink)",
    "pages that have the answers they name": f"SELECT COUNT(*) = 0 FROM conversation_pages p WHERE p.{TALKS} AND p.option_batch > 0 AND NOT EXISTS (SELECT 1 FROM conversation_option_batches b WHERE b.id = p.option_batch)",
    "NPCs' ships in all eight spaces": "SELECT COUNT(DISTINCT zone) = 8 AND SUM(NOT EXISTS (SELECT 1 FROM space_npcs n INNER JOIN ship_kits k ON (k.kit = n.kit) WHERE n.kit = s.kit)) = 0 FROM space_spawns s",
    "none of them beside a station": "SELECT COUNT(*) = 0 FROM space_spawns s INNER JOIN space_stations t ON (t.zone = s.zone) WHERE POW(s.x - t.x, 2) + POW(s.y - t.y, 2) + POW(s.z - t.z, 2) < POW(1800, 2)",
    "the scripts": "SELECT SUM(file = 'script/space/trainers.cs') = 10 AND SUM(file = 'script/space/stations.cs') = 8 FROM config_zone_scripts",
    "the commands": "SELECT COUNT(*) = 2 FROM command_table WHERE commandname IN ('launchIntoSpace', 'escapePod')",
    "ships from blueprints": "SELECT COUNT(*) = 36 AND SUM(k.starter = 0 AND k.max_mass > 11000 AND k.gain > 0 AND k.turn_share BETWEEN 1 AND 1.61) = 36 FROM ship_blueprints b INNER JOIN ship_kits k ON (k.kit = b.kit) INNER JOIN item_types t ON (t.object_string = b.model)",
    "blueprints as shipwrights make them": "SELECT COUNT(*) = 0 FROM ship_blueprints b INNER JOIN item_types t ON (t.object_string = b.model) WHERE NOT EXISTS (SELECT 1 FROM draft_schematic_item_link l INNER JOIN item_family_attribute_defaults d"
                                           " ON (d.family_id = l.item_family AND d.item_type_id = l.item_type) WHERE l.item_type = t.id AND l.item_family = 26)",
    "parts to be found on all ten levels, of every type": "SELECT COUNT(*) = 80 FROM (SELECT f.level, c.type FROM ship_found_parts f INNER JOIN ship_components c ON (c.name = f.component) GROUP BY 1, 2) v",
    "values for each of them": "SELECT COUNT(*) = 0 FROM ship_found_parts f WHERE (SELECT COUNT(*) FROM ship_found_values v WHERE v.kind = f.kind AND v.level = f.level AND v.most > v.least AND v.least > 0) < 3",
    "chassis dealers who speak": "SELECT COUNT(*) = 15 FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id AND v.value = '2740') WHERE n.family = 13 AND n.type LIKE '%chassis_broker%'",
    "seven shipwrights' trainers and the one in the tutorial": "SELECT COUNT(*) = 8 FROM persistent_npcs n INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id AND v.value = '2750') WHERE n.family = 1 AND n.stf_variable_id = 'shipwright_trainer'",
    "who teach all their skills": "SELECT COUNT(*) = 36 FROM conversation_option_batches b INNER JOIN conversation_options o ON (o.id = b.option_id) INNER JOIN skills s ON (s.skill_name = o.stf_variable) WHERE b.id IN (301000, 301100)",
    "32 points of the galaxy map in the eight spaces": "SELECT COUNT(*) = 32 AND COUNT(DISTINCT p.planet_id) = 8 AND SUM(p.planet_id IN (SELECT zone FROM space_stations)) = 32 FROM hyperspace_points h INNER JOIN planet p ON (p.name = h.scene)",
    "the commands for hyperspace": "SELECT COUNT(*) = 2 FROM command_table WHERE commandname IN ('hyperspace', 'aborthyperspace')",
    "light hulls turn better than heavy ones": "SELECT MIN(turn_share) = 1 AND ROUND(MAX(turn_share), 2) = 1.6 AND SUM(kit LIKE 'prototype%' AND turn_share BETWEEN 1.59 AND 1.61) = 3 FROM ship_kits WHERE gain > 0",
    "the weakest come one at a time, the others as they like": "SELECT SUM(attackers <> (kit LIKE '%tier1')) = 0 AND SUM(kit LIKE '%tier1' AND spread > 0.03 AND pause_seconds > 0) = SUM(kit LIKE '%tier1') FROM space_npcs WHERE kit NOT IN (SELECT kit FROM space_mission_ships WHERE role = 'target')",
    "19 packs, each with its launcher and its schematic": "SELECT COUNT(*) = 19 AND SUM(c.ordnance = IF(a.on_shields > 0, 1, 2)) = 19 AND SUM(t.id IS NOT NULL) = 19 FROM ship_ammunition a INNER JOIN ship_components c ON (c.name = a.launcher) LEFT JOIN item_types t ON (t.object_string = a.model)",
    "every missile's kind is there": "SELECT (SELECT COUNT(*) FROM ship_ammunition a LEFT JOIN ship_missiles m ON (m.id = a.kind) WHERE a.on_shields > 0 AND m.id IS NULL) + (SELECT COUNT(*) FROM ship_kit_parts p INNER JOIN ship_components c ON (c.name = p.component AND c.ordnance = 1) LEFT JOIN ship_missiles m ON (m.id = p.ammo_kind) WHERE p.ammo > 0 AND m.id IS NULL) = 0",
    "the weakest launch nothing, others do": "SELECT SUM(p.kit LIKE '%tier1' AND p.ammo > 0) = 0 AND SUM(p.ammo > 0 AND c.ordnance = 1) >= 10 AND SUM(p.ammo > 0 AND c.ordnance = 2) >= 4 AND SUM(p.ammo > 0 AND (p.max_damage <= 0 OR p.shot_seconds <= 0)) = 0 FROM ship_kit_parts p INNER JOIN ship_components c ON (c.name = p.component AND c.ordnance > 0)",
    "launchers' schematics have values": "SELECT COUNT(*) = 0 FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id) LEFT JOIN draft_craft_batches b ON (b.id = w.craft_batch_id) WHERE d.object_string LIKE '%/space/weapon/missile/%' AND b.id IS NULL",
    "X-wing and B-wing have wings that open": "SELECT SUM(wing_speed IS NOT NULL) >= 4 AND SUM(wing_speed IS NOT NULL AND chassis NOT REGEXP 'xwing|bwing') = 0 FROM ship_kits",
    "boosters burn, droid interfaces have a speed": "SELECT SUM(slot = 7 AND store > 0 AND consumption <= 0) + SUM(slot = 8 AND command_speed <= 0) = 0 FROM ship_kit_parts WHERE kit NOT LIKE '%yacht'",
    "the commands for parts": "SELECT COUNT(*) = 2 FROM command_table WHERE commandname IN ('installShipComponent', 'uninstallShipComponent')",
    "36 assignments, four of each first trainer, with a quest and somewhere to begin": "SELECT COUNT(*) = 36 AND SUM(number) = 90 FROM pilot_missions p INNER JOIN pilot_trainers t ON (t.npc = p.trainer AND t.tier = 1)"
                                                                                       " INNER JOIN quest_definitions q ON (q.name = p.quest AND q.journal_list IS NULL) INNER JOIN space_missions m ON (m.mission = p.first)",
    "missions that are quests of the journal and lead to others": "SELECT COUNT(*) = 103 AND SUM(q.quest_id < 12100) = 53 FROM space_missions m INNER JOIN quest_definitions q ON (q.name = m.mission AND q.journal_list = q.name AND q.repeatable = 1)"
                                                                 " INNER JOIN space_missions a ON (a.mission = m.again) INNER JOIN planet p ON (p.name = m.zone) WHERE m.next = '' OR EXISTS (SELECT 1 FROM space_missions n WHERE n.mission = m.next)",
    "missions in every ship but the yacht": "SELECT SUM(missions = 0) = 1 AND SUM(missions = 0 AND kit = 'sorosuub_space_yacht') = 1 FROM ship_kits",
    "no mission that nobody gives": "SELECT COUNT(*) = 0 FROM space_missions m WHERE NOT EXISTS (SELECT 1 FROM pilot_missions p WHERE p.first = m.mission) AND NOT EXISTS (SELECT 1 FROM space_missions b WHERE b.next = m.mission)",
    "points for all but the ambushes, inside of the space": "SELECT SUM(CASE m.kind WHEN 'ambush' THEN IFNULL(n, 0) <> 0 WHEN 'survival' THEN IFNULL(n, 0) <> 1 WHEN 'destroy' THEN IFNULL(n, 0) < 2 ELSE IFNULL(n, 0) < 3 END) = 0 AND MAX(IFNULL(far, 0)) < 7700 FROM space_missions m LEFT JOIN"
                                                            " (SELECT mission, COUNT(*) AS n, MAX(GREATEST(ABS(x), ABS(y), ABS(z))) AS far FROM space_mission_points GROUP BY 1) p ON (p.mission = m.mission)",
    "ships of the missions that exist": "SELECT COUNT(*) = 0 FROM space_mission_ships s LEFT JOIN space_npcs n ON (n.kit = s.kit) LEFT JOIN ship_kits k ON (k.kit = s.kit) LEFT JOIN space_missions m ON (m.mission = s.mission)"
                                        " WHERE n.kit IS NULL OR k.kit IS NULL OR m.mission IS NULL",
    "one to bring along, one to destroy, and who is hunted is met": "SELECT SUM(CASE m.kind WHEN 'escort' THEN wards <> 1 WHEN 'assassinate' THEN targets <> 1 WHEN 'recovery' THEN targets <> 1 OR m.seconds < 5 WHEN 'inspect' THEN targets <> 1 OR m.cargo = '' WHEN 'survival' THEN m.seconds < 60"
                                                                   " WHEN 'destroy' THEN NOT FIND_IN_SET(kit, REPLACE(m.prey, ' ', ',')) OR m.goal < 2 ELSE 0 END) = 0"
                                                                   " FROM space_missions m INNER JOIN (SELECT mission, SUM(role = 'ward') AS wards, SUM(role = 'target') AS targets, MIN(kit) AS kit FROM space_mission_ships GROUP BY 1) s ON (s.mission = m.mission)",
    "credits, experience and faction for every assignment": "SELECT COUNT(*) = 36 AND SUM(faction) = 24 FROM (SELECT p.quest, SUM(r.kind = 'credits' AND r.amount > 0) AS credits, SUM(r.kind = 'experience') AS experience, SUM(r.kind = 'faction') AS faction"
                                                            " FROM pilot_missions p INNER JOIN quest_definitions q ON (q.name = p.quest AND q.quest_id < 12100) INNER JOIN quest_rewards r ON (r.quest_id = q.quest_id AND r.step = 2) GROUP BY 1) v WHERE credits = 1 AND experience = 1",
    "41 assignments of the second trainers, one after the other, none for more skills than the one before by two": "SELECT COUNT(*) = 41 AND SUM(p.skills > 4) = 0 AND SUM(IF(p.number = 1, 0, b.skills IS NULL OR p.skills < b.skills OR p.skills > b.skills + 1)) = 0"
        " FROM pilot_missions p INNER JOIN pilot_trainers t ON (t.npc = p.trainer AND t.tier = 2) INNER JOIN quest_definitions q ON (q.name = p.quest AND q.quest_id >= 12100) INNER JOIN space_missions m ON (m.mission = p.first)"
        " LEFT JOIN pilot_missions b ON (b.trainer = p.trainer AND b.number = p.number - 1)",
    "somebody of his side after each of the first trainers, nobody after two": "SELECT COUNT(*) = 11 AND COUNT(DISTINCT t.after) = 11 AND SUM(a.side <> t.side OR a.skill <> t.skill OR a.tier > t.tier) = 0 AND SUM(a.tier = 1) = 9"
        " FROM pilot_trainers t INNER JOIN pilot_trainers a ON (a.npc = t.after)",
    "experience for all of them, a part for those that bring one": "SELECT COUNT(*) = 41 AND SUM(experience = 1) = 41 AND SUM(items = 1) = 36 AND SUM(credits) = 39 FROM (SELECT p.quest, SUM(r.kind = 'credits' AND r.amount = 5000) AS credits, SUM(r.kind = 'experience') AS experience,"
        " SUM(r.kind = 'item' AND r.item_family = 26) AS items FROM pilot_missions p INNER JOIN quest_definitions q ON (q.name = p.quest AND q.quest_id >= 12100) INNER JOIN quest_rewards r ON (r.quest_id = q.quest_id AND r.step = IF(p.quest IN (SELECT quest FROM pilot_errands), 4, 2)) GROUP BY 1) v",
    "errands to somebody who speaks": "SELECT COUNT(*) = 2 FROM pilot_errands e INNER JOIN pilot_missions p ON (p.quest = e.quest) INNER JOIN persistent_npcs n ON (n.id = e.npc AND n.family = 13) INNER JOIN persistent_npc_attributes v ON (v.npc_id = n.id AND v.value = e.conversation)"
        " INNER JOIN conversation_pages c ON (c.conversation_id = e.conversation AND c.page = e.page) INNER JOIN planet l ON (l.name = e.planet) INNER JOIN config_zone_scripts z ON (z.planet_id = l.planet_id AND z.file = 'script/space/errands.cs')",
    "inspecting and docking": "SELECT (SELECT COUNT(*) FROM command_table WHERE id BETWEEN 2161 AND 2163 AND commandname IN ('inspect', 'dock', 'undock')) = 3 AND (SELECT COUNT(DISTINCT planet_id) FROM config_zone_scripts WHERE file = 'script/space/cargo.cs') = 8",
    "a shuttle's gun looks astern": "SELECT COUNT(*) > 0 AND SUM(looks_back <> (chassis LIKE 'lambdashuttle%')) = 0 FROM ship_turrets",
    "things that can be given": "SELECT COUNT(*) = 0 FROM quest_rewards r WHERE r.kind = 'item' AND r.quest_id BETWEEN 12000 AND 12199 AND NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.family_id = r.item_family AND d.item_type_id = r.item_type)",
    "the two ship parts among them are worth something": "SELECT COUNT(DISTINCT d.item_type_id) = 2 FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id) WHERE d.item_type_id IN (9063, 9095) AND a.name = 'hitpointsmax' AND d.attribute_value > 100",
    "nobody talks about nothing": "SELECT COUNT(*) = 0 FROM conversation_pages p INNER JOIN conversation_option_batches b ON (b.id = p.option_batch) INNER JOIN conversation_options o ON (o.id = b.option_id) INNER JOIN conversation_pages t"
                                  f" ON (t.conversation_id = p.conversation_id AND t.page = o.pageLink) WHERE p.{TALKS} AND p.conversation_id >= 2720 AND p.customText <> '-' AND t.customText = '-'",
}
NOBODY = 987654321012  # no character has this number


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--user", default="root")
    parser.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    args = parser.parse_args()
    connection = pymysql.connect(host=args.host, port=args.port, user=args.user, password=args.password, database="swganh", autocommit=False)
    failed = 0

    def ask(sql, *values):
        with connection.cursor() as cursor:
            cursor.execute(sql, values or None)
            row = cursor.fetchone()
            return row[0] if row else None

    def check(what, right):
        nonlocal failed
        failed += not right
        print("%s  %s" % ("ok    " if right else "WRONG ", what))

    for what, sql in QUESTIONS.items():
        check(what, ask(sql) == 1)

    # in one transaction that is taken back
    check("no ship of a kind that isn't for players", ask("SELECT sf_ShipCreate(%s, 'blacksun_fighter_s01_tier1', 8, 'x')", NOBODY) == 0)
    first, second = (ask("SELECT sf_ShipCreate(%s, 'prototype_z95', 5, 'Keren Starport')", NOBODY) for _ in range(2))
    check("two ships, room for their control devices", first >= 38654705664 and second == first + 2)
    check("with all their parts, whole", ask("SELECT COUNT(*) = 9 AND SUM(armor_now = armor AND hits_now = hits) = 9 FROM ship_parts WHERE ship_id = %s", first) == 1)
    # a part out, broken as it is, and in again
    with connection.cursor() as cursor:
        cursor.execute("UPDATE ship_parts SET hits_now = hits / 4 WHERE ship_id = %s AND slot = 12", (first,))
    before = ask("SELECT CONCAT_WS(' ', component, ROUND(armor), ROUND(hits), ROUND(hits_now), energy, mass, min_damage, max_damage, ROUND(on_shields, 3), shot_energy, ROUND(shot_seconds, 3)) FROM ship_parts WHERE ship_id = %s AND slot = 12", first)
    gun = ask("SELECT sf_ShipPartUninstall(%s, 12, %s)", first, NOBODY)
    check("a part taken out is a thing", gun > 0 and ask("SELECT parent_id FROM items WHERE id = %s", gun) == NOBODY and ask("SELECT COUNT(*) FROM ship_parts WHERE ship_id = %s", first) == 8)
    check("not where something is", ask("SELECT sf_ShipPartInstall(%s, 1, %s, %s)", first, gun, NOBODY) == 0)
    check("not somebody else's", ask("SELECT sf_ShipPartInstall(%s, 12, %s, %s)", first, gun, NOBODY + 1) == 0)
    check("in again as it was", ask("SELECT sf_ShipPartInstall(%s, 12, %s, %s)", first, gun, NOBODY) == 1 and before == ask(
        "SELECT CONCAT_WS(' ', component, ROUND(armor), ROUND(hits), ROUND(hits_now), energy, mass, min_damage, max_damage, ROUND(on_shields, 3), shot_energy, ROUND(shot_seconds, 3)) FROM ship_parts WHERE ship_id = %s AND slot = 12", first))
    check("and the same thing when it is taken out once more", ask("SELECT sf_ShipPartUninstall(%s, 12, %s)", first, NOBODY) == gun)
    # a launcher, its pack, and out and in again with what is in it
    def make(name, **lines):
        return ask("SELECT sf_LootedItemCreate(26, (SELECT id FROM item_types WHERE object_string = %s), %s, '', 0, 0, '', %s)", "object/tangible/ship/crafted/weapon/missile/shared_%s.iff" % name, NOBODY,
                   json.dumps([{"name": key, "value": str(value)} for key, value in lines.items()]))
    tube = make("wpn_launcher_proton_mk1", hitpointsmax=150, armorhpmax=75, mass=900)
    pack = make("wpn_proton_missile_mk1", fltmindamage=600, fltmaxdamage=1100, fltmaxammo=9.6, fltrefirerate=5000)
    other = make("wpn_seismic_missile_mk1", fltmaxdamage=1100, fltmaxammo=9)
    loaded = "SELECT CONCAT_WS(' ', ammo, ammo_most, ammo_kind, min_damage, max_damage, on_shields, on_armor, shot_seconds) FROM ship_parts WHERE ship_id = %s AND slot = 13"
    check("a launcher, empty", ask("SELECT sf_ShipPartInstall(%s, 13, %s, %s)", first, tube, NOBODY) == 1 and ask(loaded, first) == "0 0 0 0 0 0 0 0")
    check("not another's pack", ask("SELECT sf_ShipAmmoLoad(%s, 13, %s, %s)", first, other, NOBODY) == 0)
    check("its pack, which is gone then", ask("SELECT sf_ShipAmmoLoad(%s, 13, %s, %s)", first, pack, NOBODY) == 10 and ask(loaded, first) == "10 10 5 600 1100 0.5 0.5 5"
          and ask("SELECT COUNT(*) FROM items WHERE id = %s", pack) == 0)
    with connection.cursor() as cursor:
        cursor.execute("UPDATE ship_parts SET ammo = 3 WHERE ship_id = %s AND slot = 13", (first,))
    check("out and in again with what is left", ask("SELECT sf_ShipPartUninstall(%s, 13, %s)", first, NOBODY) == tube and ask("SELECT sf_ShipPartInstall(%s, 13, %s, %s)", first, tube, NOBODY) == 1
          and ask(loaded, first) == "3 10 5 600 1100 0.5 0.5 5")
    ask("SELECT 1 FROM ships WHERE id = %s FOR UPDATE", first)
    with connection.cursor() as cursor:
        cursor.execute("UPDATE ships SET flies = 20 WHERE id = %s", (first,))
    check("back to the planet he came from", ask("SELECT sf_ShipComeHome(%s)", NOBODY) == 5)
    # where somebody begins who logs in: there, at home, and the state of before
    space = ask("SELECT planet_id FROM planet WHERE name = 'space_tatooine'")
    with connection.cursor() as cursor:
        cursor.execute("SET foreign_key_checks = 0")
        cursor.execute("INSERT INTO characters (id, planet_id, x, z) VALUES (%s, %s, 1, 2)", (NOBODY, space))
        cursor.execute("SET foreign_key_checks = 1")
        cursor.execute("UPDATE ships SET flies = %s, exit_x = 5, hull = 0 WHERE id = %s", (space, first))
    check("back in space", ask("SELECT sf_ShipLogin(%s, 1)", NOBODY) == space and ask("SELECT flies FROM ships WHERE id = %s", first) == space)
    check("home if nobody runs it", ask("SELECT sf_ShipLogin(%s, 0)", NOBODY) == 5 and ask("SELECT planet_id = 5 AND x = 1 AND z = 2 FROM characters WHERE id = %s", NOBODY) == 1
          and ask("SELECT flies IS NULL AND exit_x IS NULL AND hull > 100 FROM ships WHERE id = %s", first) == 1)
    with connection.cursor() as cursor:
        cursor.execute("UPDATE ships SET flies = %s WHERE id = %s", (space, first))
    check("on the ground no ship flies", ask("SELECT sf_ShipLogin(%s, 1)", NOBODY) == 5 and ask("SELECT COUNT(*) FROM ships WHERE owner = %s AND flies IS NOT NULL", NOBODY) == 0)
    with connection.cursor() as cursor:
        cursor.execute("UPDATE characters SET planet_id = %s WHERE id = %s", (space, NOBODY))
    check("home without a ship out there", ask("SELECT sf_ShipLogin(%s, 1)", NOBODY) == 8 and ask("SELECT x FROM characters WHERE id = %s", NOBODY) == 3528)
    check("nothing of his is out any more", ask("SELECT COUNT(*) FROM ships WHERE owner = %s AND flies IS NOT NULL", NOBODY) == 0)
    # what is found in wrecks, and a ship from blueprints
    for level in (1, 5, 10):
        part = ask("SELECT sf_ShipPartFound(%s, %s)", NOBODY, level)
        check("a found part of level %d" % level, part > 0 and ask("SELECT c.level FROM items i INNER JOIN item_types t ON (t.id = i.item_type) INNER JOIN ship_components c ON (c.model = t.object_string) WHERE i.id = %s", part) == level
              and ask("SELECT COUNT(*) FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name IN ('mass', 'hitpointsmax', 'armorhpmax')) WHERE v.item_id = %s", part) == 3)
    # ships with rooms
    check("four ships have rooms", ask("SELECT GROUP_CONCAT(CONCAT(chassis, ' ', n) ORDER BY chassis SEPARATOR ', ') FROM (SELECT chassis, COUNT(*) AS n FROM ship_rooms GROUP BY chassis) r")
          == "player_decimator 4, player_sorosuub_space_yacht 11, player_ykl37r 10, player_yt1300 7")
    check("their kits, blueprints and certificates", ask("""SELECT COUNT(*) FROM ship_kits k INNER JOIN ship_blueprints b ON (b.kit = k.kit) INNER JOIN item_types t ON (t.object_string = b.model)
        INNER JOIN skillcommands c ON (c.name = k.certificate) WHERE k.chassis IN (SELECT chassis FROM ship_rooms)""") == 3)
    check("each with a chair, a terminal, a hatch and an entrance, all but the yacht with a ladder", ask("SELECT 100 * SUM(kind = 3) + SUM(kind <> 3) FROM ship_fixtures WHERE kind IN (1, 3, 4, 5, 6)") == 316)
    check("everything stands in one of its rooms", ask("SELECT COUNT(*) FROM ship_fixtures f LEFT JOIN ship_rooms r ON (r.chassis = f.chassis AND r.number = f.room) WHERE r.number IS NULL") == 0)
    check("and is turned, not bent", ask("SELECT COUNT(*) FROM ship_fixtures WHERE ABS(qx * qx + qy * qy + qz * qz + qw * qw - 1) > 0.02") == 0)
    check("a panel for each part one can mend", ask("SELECT COUNT(DISTINCT chassis, slot) FROM ship_fixtures WHERE kind = 9 AND slot IN (0, 1, 2, 6, 7, 8, 12, 13, 14, 111)") == 30)
    check("the YKL-37R's blueprints weigh what they should", ask("""SELECT MIN(l.attribute_min) FROM draft_craft_item_attribute_link l INNER JOIN draft_craft_batches b ON (b.list_id = l.list_id)
        INNER JOIN draft_weights w ON (w.craft_batch_id = b.id) INNER JOIN draft_schematics d ON (d.weightsbatch_id = w.id AND d.object_string = 'object/draft_schematic/space/chassis/ykl37r.iff')
        INNER JOIN attributes a ON (a.id = l.item_attribute AND a.name = 'massmax')""") > 4000000)
    check("commands for the chairs", ask("SELECT COUNT(*) FROM command_table WHERE commandname IN ('pilotship', 'unpilotship', 'leavestation')") == 3)
    check("the pilot of a ship with rooms can't what a fighter's can't", ask("SELECT COUNT(*) FROM command_table WHERE deny_in_states & 0x20000000 <> 0 AND deny_in_states & CAST(0x200000000 AS UNSIGNED) = 0") == 0)
    check("nobody attacks aboard, but one sits and speaks", ask("SELECT SUM(deny_in_states & CAST(0x100000000 AS UNSIGNED) <> 0) FROM command_table WHERE commandname IN ('attack', 'sitServer', 'spatialChatInternal')") == 1)
    prints = ask("SELECT sf_DefaultItemCreate(26, (SELECT id FROM item_types WHERE object_string LIKE '%%shared_xwing_chassis_token.iff'), %s, 0, 99, 0, 0, 0, '')", NOBODY)
    with connection.cursor() as cursor:
        cursor.execute("INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT %s, id, IF(name = 'hp', '2100', '101000'), 3 FROM attributes WHERE name IN ('hp', 'massmax')", (prints,))
    ship = ask("SELECT sf_ShipFromBlueprint(%s, %s, %s, 8, 'Mos Eisley Starport')", NOBODY, prints, NOBODY)
    check("a ship as the blueprints say, which are gone", ship > 0 and ask("SELECT CONCAT(kit, ' ', hull, ' ', max_hull, ' ', max_mass) FROM ships WHERE id = %s", ship) == "xwing 2100 2100 101000"
          and ask("SELECT COUNT(*) FROM items WHERE id = %s", prints) == 0)
    check("only once", ask("SELECT sf_ShipFromBlueprint(%s, %s, %s, 8, 'x')", NOBODY, prints, NOBODY) == 0)
    connection.rollback()
    check("nothing is left of it", ask("SELECT COUNT(*) FROM ships WHERE owner = %s", NOBODY) == 0)

    print("all right" if not failed else "%d wrong" % failed)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
