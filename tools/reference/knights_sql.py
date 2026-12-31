#!/usr/bin/env python3
"""Writes migration 375, whom the trials of a knight are about and where they are (docs/JEDI.md):

    python3 tools/reference/knights_sql.py > mmoserverdb/migrations/375_knight_trials.sql

Names, looks and rooms are the client's. Level, health, damage and resistances are the swganh wiki's (the pages of the species, "A Rebel General NPC", "A Nightsister elder NPC"
and so on), experience of the animals is evenly between that of ours of other levels. Whom to look for where: a players' guide of January 2005; what of it is ours says the
table's last column.
"""
from village_sql import insert, q

FIRST, QUEST = 25151, 12832
KINDS = ("acid", "blast", "cold", "electrical", "energy", "heat", "kinetic", "lightsaber", "stun")
NAMES = {"acid": "elemental_acid", "cold": "elemental_cold", "electrical": "elemental_electrical", "heat": "elemental_heat", "lightsaber": "restraint"}
POOLS = ("health", "action", "mind")


def armor(text):
    """As the wiki has it, in its order: "+45" a special protection, "20" a plain one, "-" vulnerable."""
    lines = {}
    for kind, cell in zip(KINDS, text.split()):
        table = "cat_armor_special_protection" if cell[0] == "+" else "cat_armor_vulnerability" if cell == "-" else "cat_armor_effectiveness"
        lines[f"{table}.armor_eff_{NAMES.get(kind, kind)}"] = cell.lstrip("+")
    return lines


def beast(like, model, name, level, ham, damage, xp, rating, resists, attacks, planet=None, **more):
    return dict(like=like, model=model, name=name, level=level, planet=planet, lines={
        "creature_ham_min": ham[0], "creature_ham_max": ham[1], "creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": 55, "creature_xp": xp,
        "armor_rating": rating, "spec_atk_1": attacks[0], "spec_atk_2": attacks[1], "creature_is_aggressive": 1, "killer": 1, **{f"creature_{p}": sum(ham) // 2 for p in POOLS},
        **armor(resists), **more})


def officer(like, model, name, level, ham, damage, xp, resists):
    return dict(like=like, model="dressed_" + model, name=name, level=level, planet=None, lines={
        "creature_ham_min": ham[0], "creature_ham_max": ham[1], "creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": 37, "creature_xp": xp,
        "armor_rating": "None", **{f"creature_{p}": sum(ham) // 2 for p in POOLS}, **armor(resists)})


WHO = {
    # like whom of ours, in all that isn't said here
    "Prowler": beast("stintaril_scavenger", "stintaril_hue", "stintaril_prowler", 83, (12000, 15000), (595, 900), 23500, "Light", "40 40 40 40 40 40 40 40 -", ("Stunning Strike", ""), 9),
    "Raptor": beast("blurrg", "blurrg_hue", "blurrg_raptor", 141, (62000, 75000), (945, 1600), 64500, "Medium", "20 20 20 20 20 20 20 20 20", ("Stunning Strike", "Blinding Strike"), 3),
    "Albatross": beast("peko_peko", "peko_peko_hue", "peko_peko_albatross", 155, (81000, 99000), (1540, 1550), 77300, "Medium", "25 +30 +80 +90 +80 +80 +100 25 25", ("Area Combo", "Force Strike"), 5),
    "Marauder": beast("graul", "graul_hue", "graul_marauder", 173, (102000, 125000), (1095, 1900), 95000, "Medium", "+55 +90 +90 +55 +55 +90 +75 - +55", ("Open Wounds", "Stunning Strike"), 1),
    "Acklay": beast("enraged_kimogila", "acklay_hue", "geonosian_acklay_bunker_boss", 157, (108000, 132000), (935, 1580), 79400, "Medium", "30 +55 +45 30 +45 +55 +30 30 30",
                    ("Crippling Strike", "Area Combo"), creature_social_group="", creature_is_roaming=0),
    "KiinDray": beast("gaping_spider_queen", "gaping_spider_recluse_giant_kiin_dray", "gaping_spider_recluse_giant_kiin_dray", 126, (41000, 50000), (830, 1370), 49300, "Medium",
                      "15 +35 +30 +30 +55 +30 +55 15 +30", ("Poison Spray", "Strong Poison"), creature_social_group="", creature_is_roaming=0),
    "Elder": beast("nightsister_spell_weaver", "dressed_dathomir_nightsister_elder", "nightsister_elder", 278, (321000, 392000), (1520, 2750), 26654, "Heavy", "+100 25 +100 +100 25 +100 +100 - +100",
                   ("Crippling Strike", "Force Strike"), creature_is_roaming=0),
    "ImperialGeneral": officer("storm_commando", "imperial_general_m", "imperial_general", 28, (8200, 10000), (270, 280), 2914, "+30 20 +30 - 20 - 20 - -"),
    "ImperialHighGeneral": officer("storm_commando", "imperial_general_m", "imperial_high_general", 29, (8300, 10100), (280, 290), 3005, "+35 20 +35 - 20 - 20 - -"),
    "ImperialMarshal": officer("storm_commando", "imperial_general_m", "imperial_surface_marshal", 30, (8400, 10200), (290, 300), 3097, "+40 20 +40 - 20 - 20 - -"),
    "RebelGeneral": officer("rebel_commando", "rebel_general_moncal_male_01", "rebel_general", 28, (8200, 10000), (270, 280), 2914, "- 15 - +35 15 +35 15 - -"),
    "RebelHighGeneral": officer("rebel_commando", "rebel_high_general_human_male_01", "rebel_high_general", 29, (8300, 10100), (280, 290), 3005, "- 20 - +35 20 +35 20 - -"),
    "RebelMarshal": officer("rebel_commando", "rebel_surface_marshal_human_male_01", "rebel_surface_marshal", 30, (8400, 10200), (290, 300), 3097, "- 20 - +40 20 +40 20 - -"),
    "RebelCommando": officer("rebel_commando", "rebel_commando_human_male_01", "rebel_commando", 29, (8100, 9900), (280, 290), 3005, "- 20 - +30 20 +30 20 - -"),
}
NPC = {key: FIRST + n for n, key in enumerate(WHO)}

CORELLIA, DANTOOINE, DATHOMIR, NABOO, TATOOINE, YAVIN = 0, 1, 2, 5, 8, 9
LABORATORY, SPIDER_CAVE = 1627780, 3695701
MINUTE, HOUR = 60, 3600
# planet, who, how many, building and room, place, metres around it, seconds until the next one, why
FOES = [
    (TATOOINE, "storm_commando", 6, 0, 0, (-1134, 0, -3890), 45, 5 * MINUTE, "Bestine, the Imperial hilltop bunker: guide; how many, how often: ours"),
    (NABOO, "storm_commando", 6, 0, 0, (2174, 0, -3700), 60, 5 * MINUTE, "Emperor's Retreat, the hills: guide; the rest ours"),
    (NABOO, "storm_commando", 6, 0, 0, (2369, 0, -4110), 60, 5 * MINUTE, "the same"),
    (DANTOOINE, "RebelCommando", 6, 0, 0, (-6850, 0, 5500), 60, 5 * MINUTE, "the abandoned Rebel base, round the main building: guide; the rest ours"),
    (DANTOOINE, "RebelCommando", 5, 0, 0, (-6985, 0, 5388), 60, 5 * MINUTE, "the same"),
    (YAVIN, "RebelCommando", 6, 0, 0, (-290, 0, 4800), 60, 5 * MINUTE, "the mining outpost: guide; the rest ours"),
    (CORELLIA, "ImperialMarshal", 5, 0, 0, (4660, 0, -5784), 60, 15 * MINUTE, "the base near Bela Vistal: guide, with an hour; it belongs to one side here: ours"),
    (CORELLIA, "ImperialHighGeneral", 1, 0, 0, (4660, 0, -5784), 60, 15 * MINUTE, "the same"),
    (CORELLIA, "ImperialGeneral", 2, 0, 0, (4660, 0, -5784), 60, 15 * MINUTE, "the same"),
    (NABOO, "ImperialMarshal", 1, 0, 0, (-5490, 0, 90), 80, 15 * MINUTE, "the base near the Lake Retreat: guide"),
    (CORELLIA, "RebelMarshal", 5, 0, 0, (-6480, 0, 5940), 70, 15 * MINUTE, "the Rebel hideout in the west: ours, since the base near Bela Vistal is the Empire's here"),
    (CORELLIA, "RebelHighGeneral", 1, 0, 0, (-6480, 0, 5940), 70, 15 * MINUTE, "the same"),
    (CORELLIA, "RebelGeneral", 2, 0, 0, (-6480, 0, 5940), 70, 15 * MINUTE, "the same"),
    (YAVIN, "Acklay", 1, LABORATORY, 43, (90, -34.5, -325), 0, 2 * HOUR, "the Geonosian laboratory's last cave: guide"),
    (DATHOMIR, "KiinDray", 1, SPIDER_CAVE, 11, (-90, -101, -105), 0, 2 * HOUR, "the Nightspider cave: guide, after the queen is dead; here it waits for nobody"),
    (DATHOMIR, "Elder", 1, 0, 0, (-4040, 0, -110), 40, HOUR, "the Nightsister stronghold: guide; how often: ours"),
]

HEAD = """-- The trials of a knight (docs/JEDI.md), written by tools/reference/knights_sql.py: edit that, not this. The animals and officers that weren't here yet, where those stand
-- whom one can't meet by chance, and the quest that keeps how far somebody is. data/script/jedi/knights.cs does the rest.
--
-- Needs migrations 253, 256, 265, 360 and 367. Safe to run twice; without it nobody can begin these trials.
USE swganh;

CREATE TEMPORARY TABLE knight_kinds (id INT UNSIGNED NOT NULL PRIMARY KEY, kin VARCHAR(60) NOT NULL, like_id BIGINT UNSIGNED NOT NULL DEFAULT 0, model VARCHAR(120) NOT NULL, name VARCHAR(60) NOT NULL,
  level INT NOT NULL, planet INT NULL COMMENT 'wild ones: where') DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
CREATE TEMPORARY TABLE knight_lines (npc_id INT UNSIGNED NOT NULL, name VARCHAR(64) NOT NULL, value VARCHAR(64) NOT NULL, PRIMARY KEY (npc_id, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
"""

CLONE = """UPDATE knight_kinds k SET k.like_id = IFNULL((SELECT MIN(n.id) FROM non_persistent_npcs n WHERE n.stf_variable_id = k.kin), 0);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT k.id, n.family, n.species_id, n.loot_group_id, k.model, k.name, 'mob/creature_names', k.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM knight_kinds k INNER JOIN non_persistent_npcs n ON (n.id = k.like_id);
-- all that isn't said here is as with their kin
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT l.npc_id, a.id, l.value, 0 FROM knight_lines l INNER JOIN attributes a ON (a.name = l.name) INNER JOIN non_persistent_npcs n ON (n.id = l.npc_id);
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT k.id, v.attribute_id, v.value, v.`order` FROM knight_kinds k INNER JOIN non_persistent_npc_attributes v ON (v.npc_id = k.like_id) INNER JOIN attributes a ON (a.id = v.attribute_id)
   WHERE a.name NOT LIKE 'cat\\_armor\\_%' AND a.name NOT LIKE 'spec\\_atk\\_%';

-- Those of the wild come out of lairs like their kin's, one kind of lair more in the planet's area ("wild spawns": guide; how many: ours).
CREATE TEMPORARY TABLE knight_lairs (id INT UNSIGNED NOT NULL PRIMARY KEY, npc_id INT UNSIGNED NOT NULL, like_lair BIGINT UNSIGNED NOT NULL, planet INT NOT NULL, area BIGINT UNSIGNED NOT NULL DEFAULT 0) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO knight_lairs (id, npc_id, like_lair, planet) SELECT k.id + 4961, k.id, MIN(l.id), k.planet FROM knight_kinds k INNER JOIN creature_groups g ON (g.creature_id = k.like_id) INNER JOIN lairs l ON (l.creature_group = g.creature_group_id)
  WHERE k.planet IS NOT NULL GROUP BY k.id, k.planet;
UPDATE knight_lairs b SET b.area = (SELECT l.creature_spawn_region FROM lairs l INNER JOIN spawns s ON (s.id = l.creature_spawn_region) WHERE s.spawn_planet = b.planet GROUP BY l.creature_spawn_region
   ORDER BY COUNT(*) DESC, l.creature_spawn_region LIMIT 1);
INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, wild_name)
  SELECT b.id, t.lair_object_string, t.stf_name, t.stf_file, t.stf_detail_name, t.stf_detail_file, t.wild_name FROM knight_lairs b INNER JOIN lairs l ON (l.id = b.like_lair) INNER JOIN lair_templates t ON (t.id = l.lair_template);
-- creature_groups points at a table that isn't there (docs/SPAWNS.md)
SET FOREIGN_KEY_CHECKS = 0;
INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) SELECT b.id, b.id, b.npc_id FROM knight_lairs b;
SET FOREIGN_KEY_CHECKS = 1;
INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W)
  SELECT b.id, b.area, l.family, l.faction, b.id, b.id, GREATEST(l.count, 2), l.spawn_x, l.spawn_y, l.spawn_z, l.spawn_dir_Y, l.spawn_dir_W FROM knight_lairs b INNER JOIN lairs l ON (l.id = b.like_lair);
INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`) SELECT v.id, b.id, v.attribute_id, v.value, v.`order` FROM knight_lairs b INNER JOIN lair_attributes v ON (v.lair_id = b.like_lair);

CREATE TABLE IF NOT EXISTS knight_foes (
  id INT UNSIGNED NOT NULL,
  planet_id INT UNSIGNED NOT NULL,
  npc_id BIGINT UNSIGNED NOT NULL COMMENT 'non_persistent_npcs',
  number INT UNSIGNED NOT NULL DEFAULT 1,
  building_id BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0: in the open, on the ground',
  room INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the number of its room',
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  spread FLOAT NOT NULL DEFAULT 0 COMMENT 'metres around it in which they stand',
  seconds INT UNSIGNED NOT NULL COMMENT 'after its death until there is another one',
  source VARCHAR(200) NOT NULL DEFAULT '',
  PRIMARY KEY (id), KEY planet (planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Who stands around for the trials of a knight';
"""


def main():
    print(HEAD)
    print("INSERT INTO knight_kinds (id, kin, model, name, level, planet) VALUES")
    print(",\n".join(f"  ({NPC[k]}, {q(w['like'])}, {q('object/mobile/shared_' + w['model'] + '.iff')}, {q(w['name'])}, {w['level']}, {'NULL' if w['planet'] is None else w['planet']})" for k, w in WHO.items()) + ";")
    lines = [f"({NPC[k]}, {q(name)}, {q(str(value))})" for k, w in WHO.items() for name, value in w["lines"].items() if value != ""]
    print("INSERT INTO knight_lines VALUES")
    print(",\n".join("  " + ", ".join(lines[i:i + 5]) for i in range(0, len(lines), 5)) + ";\n")
    print(CLONE)
    foes = [(n + 1, planet, NPC.get(who) or f"(SELECT MIN(id) FROM non_persistent_npcs WHERE stf_variable_id = {q(who)})", number, building, room, *at, spread, seconds, q(why))
            for n, (planet, who, number, building, room, at, spread, seconds, why) in enumerate(FOES)]
    insert("knight_foes", "id, planet_id, npc_id, number, building_id, room, x, y, z, spread, seconds, source", foes)
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST, "'knight_trials'", 1, 0)], "how far he is")
    insert("jedi_settings", "name, value, source", [
        ("'knight_points'", 230, q("skill points in the disciplines and the Force''s branches before the trials of a knight: players'' guide, January 2005").replace("''''", "''")),
        ("'knight_branches'", 2, q("complete branches of the disciplines, the same").replace("''''", "''"))])
    print("DROP TEMPORARY TABLE knight_kinds, knight_lines, knight_lairs;")


if __name__ == "__main__":
    main()
