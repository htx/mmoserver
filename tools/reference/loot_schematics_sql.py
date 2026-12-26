#!/usr/bin/env python3
"""Writes migration 243, what schematics that are looted or given teach (docs/SCHEMATICS.md):
python3 tools/reference/loot_schematics_sql.py > mmoserverdb/migrations/243_loot_schematics.sql

loot_schematics.csv has a line for each draft schematic: slots, attributes with their range, complexity and experience are the client's
(object/draft_schematic), what goes into the slots, the weights, skills and uses the swganh wiki's. slots:
text file:name:kind (2 identical, 4 resource, 5 similar):what:how many:optional; attributes: name:experiment line:least:most:weights."""
import collections
import csv
import math
import os
import re

FIRST_DRAFT, FIRST_LIST, FIRST_SLOT, FIRST_ITEM, FIRST_COLOR, FIRST_RULE = 1700, 20000, 30000, 3520, 2000, 1001
GROUP = 275                                                                                     # schem_tool_loot, which no skill brings
MODS = {"general": (25, 26), "weapon": (113, 114), "clothing": (117, 118)}                      # assembly, experimentation
DATA = {"CD": 2, "DR": 3, "MA": 6, "PE": 7, "OQ": 8, "SR": 9, "UT": 10}
STAT = "cat_skill_mod_bonus.@stat_n:"

# What the client's quest clothes add: tailors' and players' lists (docs/SCHEMATICS.md).
BONUS = {
    "clothing/clothing_apron_field_01_quest_01": {"food_assembly": 5, "food_experimentation": 5},
    "clothing/clothing_apron_field_01_quest_02": {"clothing_assembly": 5, "clothing_experimentation": 5},
    "clothing/clothing_apron_field_01_quest_03": {"structure_assembly": 5, "structure_experimentation": 5},
    "clothing/clothing_apron_field_01_quest_04": {"medicine_assembly": 5, "medicine_experimentation": 5},
    "clothing/clothing_dress_formal_08_quest": {"healing_dance_mind": 5, "healing_dance_wound": 5, "healing_dance_shock": 5},
    "clothing/clothing_belt_field_05_quest": {"thrown_accuracy": 5, "grenade_assembly": 5, "grenade_experimentation": 3},
    "clothing/clothing_backpack_field_06_quest": {"camouflage": 5, "foraging": 5, "melee_defense": 3, "ranged_defense": 3},
    "clothing/clothing_bandolier_field_02_quest": {"droid_assembly": 5, "droid_experimentation": 3, "droid_customization": 5},
    "clothing/clothing_bandolier_field_04_quest": {"weapon_assembly": 5, "weapon_experimentation": 3, "weapon_repair": 5},
}
NEW_LINES = ["clothing_experimentation", "grenade_assembly", "grenade_experimentation", "camouflage", "droid_customization", "weapon_repair"]

# Colours (tools/client/crafting_colors_sql.py): index_color 1 or 2, number of the palette's last colour, the one it has by itself.
COLORS = {
    "clothing/clothing_dress_formal_08_quest": [(1, 95, 31)], "clothing/clothing_belt_field_05_quest": [(1, 95, 0), (2, 143, 0)],
    "clothing/clothing_bandolier_field_02_quest": [(2, 95, 0)], "clothing/clothing_bandolier_field_04_quest": [(2, 95, 0)],
    **{"clothing/clothing_apron_field_01_quest_0%d" % i: [(1, 47, 0)] for i in range(1, 5)},
}

# Things the server doesn't know yet: family, template, name, its text file, bazaar category.
WEAPON_N, CLOTHES_N, ITEM_N, ITEM_N2 = "craft_weapon_ingredients_n", "craft_clothing_ingredients_n", "craft_item_ingredients_n", "item_n"
NEW_ITEMS = [
    (13, "tangible/component/clothing/leather_heavy_duty", "leather_heavy_duty", CLOTHES_N, 262147),
    (13, "tangible/component/clothing/clasp_heavy_duty", "clasp_heavy_duty", CLOTHES_N, 262147),
    (13, "tangible/component/clothing/clothing_treatment_crystalline", "clothing_treatment_crystalline", CLOTHES_N, 262147),
    (13, "tangible/component/weapon/corvette_rifle_barrel", "corvette_rifle_barrel", WEAPON_N, 262153),
    (13, "tangible/component/weapon/geonosian_power_cube", "geonosian_power_cube", WEAPON_N, 262144),
    (13, "tangible/component/weapon/geonosian_power_cube_green", "geonosian_power_cube_green", WEAPON_N, 262144),
    (13, "tangible/component/weapon/geonosian_power_cube_red", "geonosian_power_cube_red", WEAPON_N, 262144),
    (13, "tangible/component/weapon/geonosian_power_cube_yellow", "geonosian_power_cube_yellow", WEAPON_N, 262144),
    (13, "tangible/component/weapon/geonosian_solidifying_agent", "geonosian_solidifying_agent", WEAPON_N, 262152),
    (13, "tangible/component/weapon/geonosian_sword_core", "geonosian_sword_core", WEAPON_N, 262152),
    (13, "tangible/component/weapon/geonosian_reinforcement_core", "geonosian_reinforcement_core", WEAPON_N, 262152),
    (13, "tangible/component/weapon/vibro_unit_nightsister", "blade_vibro_unit_nightsister", WEAPON_N, 262152),
    (13, "tangible/loot/dungeon/death_watch_bunker/pistol_de10_barrel", "de10_barrel", ITEM_N2, 262153),
    (5, "tangible/poi/object/droid_body", "poi_droid_body", ITEM_N2, 8203),
    (5, "tangible/poi/object/droid_head", "poi_droid_head", ITEM_N2, 8203),
    (5, "tangible/gambling/table/table_base", "gambling_table", ITEM_N2, 8203),
]

# What a component adds to a weapon: speed in tenths of a second. Weaponsmiths' lists of 2004; the vibro unit of the Nightsisters: swganh wiki.
STATS = ("mindamage", "maxdamage", "attackspeed", "woundchance", "midrangemod", "attackhealthcost", "attackactioncost", "attackmindcost", "hitpoints")
PARTS = {
    "projectile_pistol_barrel_quest": (20, 25, -7, 15, 20), "rancor_tooth_quest": (15, 65, 3, 25, None, 30, 25, 25),
    "stock_advanced_quest": (25, 30, -5, 10, 15), "blaster_pistol_barrel_quest": (20, 25, -7, 25, 12),
    "vibro_unit_quest": (25, 30, -5, 8, 18, 20, 10, 20), "vibro_unit_nightsister": (25, 30, -4, 10, 15, 10, None, 10),
    "geonosian_power_cube_yellow": (10, 10), "geonosian_power_cube_green": (None, None, None, None, None, None, None, None, 250),
    "geonosian_solidifying_agent": (None, 10, None, None, None, None, None, None, 550),
}

# Weapons that had no values: damage, armor piercing, whose range they have (docs/SCHEMATICS.md); the rest is the middle of what the schematic can be.
WEAPONS = {
    "weapon/pistol_flechette_fwg5_quest": ("Heat", "None"), "weapon/rifle_berserker": ("Heat", "None"), "weapon/executioners_hack": ("Kinetic", "Medium"),
    "weapon/lance_nightsister": ("Energy", "Light"), "weapon/pistol_geo_sonic_blaster": ("Stun", "None"),
    "weapon/rifle_tenloss_disrupter": ("Acid", "Medium"), "weapon/pistol_republic_blaster_quest": ("Energy", "None"),
}
CERTIFICATES = {"pistol_fwg5_quest": None, "pistol_republic_blaster_quest": "combat_marksman_pistol_03", "carbine_e11_quest": "combat_marksman_carbine_02"}
LINES = {
    "minDamage": "cat_wpn_damage.wpn_damage_min", "maxDamage": "cat_wpn_damage.wpn_damage_max", "woundChance": "cat_wpn_damage.wpn_wound_chance",
    "attackSpeed": "wpn_attack_speed", "zeroRangeMod": "cat_wpn_rangemods.wpn_range_zero", "midRangeMod": "cat_wpn_rangemods.wpn_range_mid",
    "maxRangeMod": "cat_wpn_rangemods.wpn_range_max", "attackHealthCost": "cat_wpn_attack_cost.wpn_attack_cost_health",
    "attackActionCost": "cat_wpn_attack_cost.wpn_attack_cost_action", "attackMindCost": "cat_wpn_attack_cost.wpn_attack_cost_mind",
}

# Who has what (schematics by their file name): pool, on whom (name key, social group), percent, percent for one more, most, things, source.
WIKI = "who: swganh wiki, Looted Schematic Listing; the chance: our own choice"
SETS = "swganh wiki, their pages (up to 11 alike); the chance: our own choice"
DROPS = [
    ("schem_tusken", [("humanoid", "Tusken Raider")], 1, 0, 1, "couch_blue table_coffee_modern spear_rack tanning_hide_s01 tanning_hide_s02 tatooine_tapestry technical_console_s02 throwpillow", WIKI),
    ("schem_imperial", [("humanoid", "Imperial")], 1, 0, 1, "couch_blue technical_console_s01 technical_console_s02", WIKI),
    ("schem_rebel", [("humanoid", "Rebel")], 1, 0, 1, "radar_screen technical_console_s01 technical_console_s02", WIKI),
    ("schem_nym", [("humanoid", "Nym")], 1, 0, 1, "bubble_tank", WIKI),
    ("schem_jabba", [("humanoid", "Jabba")], 1, 0, 1, "cantina_chair gambling_table slave_brazier", WIKI),
    ("schem_borvo", [("humanoid", "Borvo")], 1, 0, 1, "bowl_carved bowl_plain bottle_fat bottle_pear bottle_tall basket_closed throwpillow", WIKI),
    ("schem_moisture", [("%moisture_thief%", "")], 1, 0, 1, "basket_closed", WIKI),
    ("schem_swoop", [("humanoid", "Swoop")], 1, 0, 1, "stuffed_fish pitcher_full gambling_table", "who: swganh wiki, their named leaders; that all have it: reconstructed; the chance: our own choice"),
    ("schem_meatlump", [("humanoid", "Meatlump")], 1, 0, 1, "droid_body radio streetlamp", WIKI),
    ("schem_cabinet", [("humanoid", "Weequay"), ("humanoid", "Lost Aqualish Regiment")], 1, 0, 1, "elegant_cabinet", WIKI),
    ("schem_gambling", [("humanoid", "Desert Demon"), ("humanoid", "Dune Stalker")], 1, 0, 1, "gambling_table", WIKI),
    ("schem_spears", [("humanoid", "Janta tribe"), ("humanoid", "Kunga tribe")], 1, 0, 1, "spear_rack", WIKI),
    ("schem_utensils", [("humanoid", "Plasma Thief"), ("humanoid", "Plasma Theif")], 1, 0, 1, "utensils", WIKI),
    ("schem_stove", [("humanoid", "mauler")], 1, 0, 1, "stove", WIKI),
    ("schem_blender", [("humanoid", "Kobola")], 1, 0, 1, "tumble_blender", WIKI),
    ("schem_motor", [("humanoid", "Mercenary"), ("humanoid", "canyon corsairs")], 1, 0, 1, "agitator_motor", WIKI),
    ("heavy_leather", [("humanoid", "Nightsister"), ("humanoid", "Janta tribe"), ("humanoid", "Tusken Raider"), ("%jawa_warlord%", "")], 2, 70, 11, "=leather_heavy_duty", SETS),
    ("heavy_clasps", [("humanoid", "Nightsister"), ("humanoid", "Singing Mountain clan"), ("humanoid", "mauler")], 2, 70, 11, "=clasp_heavy_duty", SETS),
    ("clothing_treatment", [("humanoid", "Tusken Raider"), ("%jawa_thief%", "")], 1, 0, 1, "=clothing_treatment_crystalline", SETS),
]


def crc(text):
    """The client's checksum of a path."""
    value = 0xFFFFFFFF
    for byte in text.lower().encode("latin-1"):
        value ^= byte << 24
        for _ in range(8):
            value = (value << 1 ^ (0x04C11DB7 if value & 0x80000000 else 0)) & 0xFFFFFFFF
    return value ^ 0xFFFFFFFF


def shared(path):
    return "object/" + re.sub(r"([^/]+)$", r"shared_\1", path) + ("" if path.endswith(".iff") else ".iff")


def quote(value):
    return "'" + value.replace("'", "''") + "'" if isinstance(value, str) else str(value)


def insert(table, columns, rows, note=""):
    print()
    if note:
        print("-- " + note)
    print("INSERT IGNORE INTO %s (%s) VALUES" % (table, ", ".join("`type`" if c == "type" else c for c in columns.split())))
    print(",\n".join("  (" + ", ".join(quote(v) for v in row) + ")" for row in rows) + ";")


def item(template):
    return "(SELECT MIN(id) FROM item_types WHERE object_string = %s)" % quote(template)


def number(value):
    return "%g" % round(value, 2)


def defaults(note, rows):
    """rows: family, template, attribute, value: what things of a kind have by themselves; an empty or unknown value is filled."""
    print("\n-- " + note)
    print("CREATE TEMPORARY TABLE new_defaults (family INT, template CHAR(255), attribute CHAR(255), value CHAR(255), place INT) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;")
    print("INSERT INTO new_defaults VALUES")
    lines, places = [], collections.Counter()
    for family, template, attribute, value in rows:
        places[template] += 1
        lines.append("  (%d, %s, %s, %s, %d)" % (family, quote(template), quote(attribute), quote(value), places[template] + 2))
    print(",\n".join(lines) + ";")
    print("""INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT n.family, i.id, a.id, n.value, '', n.place, 0 FROM new_defaults n INNER JOIN item_types i ON (i.object_string = n.template) INNER JOIN attributes a ON (a.name = n.attribute)
  ON DUPLICATE KEY UPDATE attribute_value = IF(item_family_attribute_defaults.attribute_value IN ('', '-', '###/###'), VALUES(attribute_value), item_family_attribute_defaults.attribute_value);
DROP TEMPORARY TABLE new_defaults;""")


def main():
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "loot_schematics.csv"), encoding="utf-8") as lines:
        drafts = list(csv.DictReader(lines))
    for i, d in enumerate(drafts):
        d["id"], d["string"] = FIRST_DRAFT + i, "object/draft_schematic/%s.iff" % d["draft"]
        d["crc"] = crc("object/draft_schematic/" + re.sub(r"([^/]+)$", r"shared_\1.iff", d["draft"]))
        d["slots"] = [s.split(":") for s in d["slots"].split(";")]
        d["attributes"] = [a.split(":") for a in d["attributes"].split(";")]

    print("""-- Schematics that are looted or given, and what they teach (KNOWN_ISSUES #169, #214; docs/SCHEMATICS.md): the draft schematics, what they
-- need and make, the skill and the uses, who has which, and what looted parts add to a weapon.
--
-- Written by tools/reference/loot_schematics_sql.py; change it and loot_schematics.csv, not this file.
--
-- Needs the functions sf_SchematicLearn, sf_SchematicUse, sf_SchematicMade and sf_SchematicsRestore; without them or this migration the ZoneServer
-- teaches nothing, as before. An older ZoneServer doesn't look at the new tables; no skill brings the new draft schematics. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS learnable_schematics (
  schematic INT(10) UNSIGNED NOT NULL COMMENT 'schem_crc.crc',
  skill_id INT(11) UNSIGNED NOT NULL COMMENT 'needed to learn it, and to use it',
  uses SMALLINT(5) UNSIGNED NOT NULL COMMENT 'how many times it can be assembled; 0: as often as he likes',
  factory TINYINT(1) UNSIGNED NOT NULL COMMENT '1: a schematic for factories can be made with it',
  assembly_mod INT(11) UNSIGNED NOT NULL,
  experiment_mod INT(11) UNSIGNED NOT NULL,
  PRIMARY KEY (schematic)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS schematic_items (
  item_type_id INT(11) UNSIGNED NOT NULL COMMENT 'the thing that teaches it; of several schematics chance picks one',
  schematic INT(10) UNSIGNED NOT NULL,
  PRIMARY KEY (item_type_id, schematic)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS schematic_bonuses (
  schematic INT(10) UNSIGNED NOT NULL,
  attribute VARCHAR(255) NOT NULL COMMENT 'a line that what is made with it has besides',
  value VARCHAR(64) NOT NULL,
  PRIMARY KEY (schematic, attribute)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS character_schematics (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  schematic INT(10) UNSIGNED NOT NULL,
  uses SMALLINT(5) UNSIGNED NOT NULL COMMENT 'left; without a meaning where it has no limit',
  crafting BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the crafting session that has taken a use and hasn''t made its thing yet',
  learned TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (character_id, schematic)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;""")

    # Things
    items = []
    for d in drafts:
        file = d["learned_from"].split("/")[-1]
        key = {"agitator_motor_schematic": "agitator_motor", "bowl_carved_schematic": "carved_bowl", "bowl_plain_schematic": "carved_plain", "table_coffee_modern_schematic": "coffee_table_modern",
               "technical_console_s01_schematic": "tech_console_s01", "technical_console_s02_schematic": "tech_console_s02", "throwpillow_schematic": "throw_pillow",
               "corellian_corvette_rifle_berserker_schematic": "rifle_berserker_schematic", "death_watch_executioners_hack_schematic": "executioners_hack_schematic",
               "death_watch_pistol_de10_schematic": "pistol_de_10_schematic", "2h_sword_scythe_schematic": "sword_scythe_schematic"}.get(file)
        if key is None:
            key = file[:-10] if "loot_schematic/" in d["learned_from"] and not file.startswith("geonosian") else file
        text = CLOTHES_N if "clothing" in d["draft"] else ITEM_N
        if d["draft"].startswith("weapon") and ("quest/" in d["learned_from"] or file.startswith("geonosian")):
            text = WEAPON_N
        row = (9, "tangible/" + d["learned_from"], key, text, 8205)
        if row not in items:
            items.append(row)
    new = items + NEW_ITEMS
    old = {"tangible/loot/quest/schematic_%s_quest" % n for n in ("apron_s01", "dress_s08", "belt_s05", "pistol_fwg5")}
    insert("item_types", "id object_string stf_name stf_file stf_detail_name stf_detail_file bazaar_category equipSlots equipRestrictions complete b_isSitable container",
           [(FIRST_ITEM + i, shared(t), n, f, n, f[:-1] + "d", c, "0", 0, "No", 0, 0) for i, (_, t, n, f, c) in enumerate(n for n in new if n[1] not in old)],
           "Schematics, looted parts and what is made of them: names and categories are the client's.")
    print("\nINSERT INTO attributes (name, internal, attribute_internal_description, item_tool_internal, item_tool_internal_2)")
    print("  SELECT n.name, 0, 'a skill mod while it is worn or held', 0, 0 FROM (%s) n" % " UNION ALL ".join("SELECT %s AS name" % quote(STAT + n) for n in NEW_LINES))
    print("  WHERE NOT EXISTS (SELECT 1 FROM attributes a WHERE a.name = CONVERT(n.name USING utf8) COLLATE utf8_general_ci);")
    rows = []
    for family, template, name, text, _ in new:
        rows.append((family, shared(template), "volume", "1"))
        if family != 9:
            rows.append((family, shared(template), "original_name", "@%s:%s" % (text, name)))
    seen = set()
    for d in drafts:
        if d["learned_from"] not in seen:
            seen.add(d["learned_from"])
            rows += [(9, shared("tangible/" + d["learned_from"]), "skill_required", "@skl_n:" + d["skill"]),
                     (9, shared("tangible/" + d["learned_from"]), "counter_uses_remaining", d["uses"])]
    for part, values in PARTS.items():
        rows += [(13, shared("tangible/component/weapon/" + part), s, number(v)) for s, v in zip(STATS, values) if v is not None]
    rows += [(7, shared(t), "condition", "100/100") for t in dict.fromkeys(d["makes"] for d in drafts if d["family"] == "7")]
    defaults("What they are: the skill and the uses can be read on each.", rows)
    print("""
-- those that people have already
INSERT INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, d.attribute_id, d.attribute_value, d.attribute_order FROM items i
    INNER JOIN item_family_attribute_defaults d ON (d.family_id = i.item_family AND d.item_type_id = i.item_type)
    WHERE i.item_type BETWEEN 3501 AND 3514 AND i.item_type NOT BETWEEN 3506 AND 3510
      AND NOT EXISTS (SELECT 1 FROM item_attributes v WHERE v.item_id = i.id AND v.attribute_id = d.attribute_id);""")

    # Draft schematics
    insert("draft_schematics", "object_string group_id weightsbatch_id complexity datasize done experience status subCategory craftEnabled",
           [(d["string"], GROUP, d["id"], int(d["complexity"]), int(d["size"]), 1, int(d["xp"]), 0, int(d["category"]), 1) for d in drafts], "The draft schematics.")
    insert("schem_crc", "crc object_string name", [(d["crc"], d["string"], d["draft"].split("/")[-1]) for d in drafts])
    print("\nINSERT IGNORE INTO draft_schematic_item_link (schematic_id, item_family, item_type) VALUES")
    print(",\n".join("  (%d, %s, %s)" % (d["crc"], d["family"], item(shared(d["makes"]))) for d in drafts) + ";")
    insert("draft_schematic_manufacture_defaults", "schematic_id attribute_id attribute_value attribute_order",
           [(d["crc"], a, v, 0) for d in drafts for a, v in ((20, d["xp"]), (21, d["xp_type"]))], "experience, and its kind")
    slots, links, place = [], [], FIRST_SLOT
    for d in drafts:
        for file, name, kind, what, amount, optional in d["slots"]:
            if kind != "4":
                what = shared(what if what.startswith("weapon/") else "tangible/" + what)
            slots.append((place, file, name, what, int(amount), int(optional), int(kind)))
            links.append((d["crc"], place))
            place += 1
    insert("draft_slots", "id component_file component_name resource_name amount optional type", slots)
    insert("draft_schematics_slots", "schematic_id draft_slot_id", links)
    print("-- empty ones of an old import")
    print("DELETE k FROM draft_schematics_slots k INNER JOIN draft_slots s ON (s.id = k.draft_slot_id)")
    print("  WHERE s.resource_name IS NULL AND s.amount = 0 AND k.schematic_id IN (%s);" % ", ".join(str(d["crc"]) for d in drafts))
    batches, weights, crafts, craft_weights, ranges, place = [], [], [], [], [], FIRST_LIST
    for d in drafts:
        for name, line, least, most, resources in d["attributes"]:
            batches.append((d["id"], place))
            if line:
                parts = [r.split("+") if "+" in r else [r] for r in [resources]][0]
                parts = [(DATA[p[:2]], int(p[2:])) for p in parts]
                weights += [(place, t, n) for t, n in parts]
                crafts.append((d["id"], place, line))
                craft_weights += [(place, t, float(n)) for t, n in parts]
                ranges.append((place, name.lower(), int(least), int(most)))
            else:
                weights.append((place, 0, 0))
            place += 1
    insert("draft_experiment_lists", "id datatype distribution", weights, "What they can be, and by which properties of the resources.")
    insert("draft_assembly_lists", "id datatype distribution", weights)
    insert("draft_experiment_batches", "id list_id", batches)
    insert("draft_assembly_batches", "id list_id", batches)
    print("\nINSERT IGNORE INTO draft_craft_batches (id, list_id, expGroup, internal_schem_tool) VALUES")
    print(",\n".join("  (%d, %d, (SELECT MIN(id) FROM draft_experiment_groups WHERE name = %s), 0)" % (a, b, quote(g)) for a, b, g in crafts) + ";")
    insert("draft_craft_attribute_weights", "id type distribution", craft_weights)
    print("\nINSERT IGNORE INTO draft_craft_item_attribute_link (list_id, item_attribute, attribute_min, attribute_max, attribute_type, id) VALUES")
    print(",\n".join("  (%d, (SELECT id FROM attributes WHERE name = %s), %d, %d, 0, 0)" % (l, quote(n), a, b) for l, n, a, b in ranges) + ";")
    insert("draft_weights", "id assembly_batch_id experiment_batch_id craft_batch_id", [(d["id"],) * 4 for d in drafts])
    colors = [(d["id"], c) for d in drafts for c in COLORS.get(d["draft"], [])]
    insert("draft_schematic_customization", "id attribute cust_attribute palette_size default_value batchId",
           [(FIRST_COLOR + i, "private/index_color_%d" % c, 3 - c, size, own, b) for i, (b, (c, size, own)) in enumerate(colors)], "Which of them can be coloured (tools/client/crafting_colors_sql.py).")

    # Learning
    print("\n-- What they take. Those with one use make a single thing, and no schematic for factories (swganh wiki).")
    print("INSERT IGNORE INTO learnable_schematics (schematic, skill_id, uses, factory, assembly_mod, experiment_mod) VALUES")
    print(",\n".join("  (%d, (SELECT skill_id FROM skills WHERE skill_name = %s), %s, %s, %d, %d)" % ((d["crc"], quote(d["skill"]), d["uses"], d["factory"]) + MODS[d["mods"]]) for d in drafts) + ";")
    print("\nINSERT IGNORE INTO schematic_items (item_type_id, schematic) VALUES")
    print(",\n".join("  (%s, %d)" % (item(shared("tangible/" + d["learned_from"])), d["crc"]) for d in drafts) + ";")
    insert("schematic_bonuses", "schematic attribute value", [(d["crc"], STAT + m, str(v)) for d in drafts for m, v in BONUS.get(d["draft"], {}).items()])

    # Weapons
    rows = []
    for d in drafts:
        if d["draft"] in WEAPONS:
            kind, piercing = WEAPONS[d["draft"]]
            rows += [(10, shared(d["makes"]), "cat_wpn_damage.wpn_damage_type", kind), (10, shared(d["makes"]), "wpn_armor_pierce_rating", piercing), (10, shared(d["makes"]), "condition", "1000/1000")]
        elif d["family"] != "10":
            continue
        reach = {name: most for name, _, _, most, _ in d["attributes"] if name in ("midRange", "maxRange")}
        if "midRange" in reach:
            rows += [(10, shared(d["makes"]), "combat_range_mid", reach["midRange"]), (10, shared(d["makes"]), "combat_range_max", reach.get("maxRange", "64"))]
        for name, _, least, most, _ in d["attributes"]:
            if name in LINES:
                middle = (int(least) + int(most)) / 2
                rows.append((10, shared(d["makes"]), LINES[name], number(middle / 10) if name == "attackSpeed" else number(middle) if name == "woundChance" else str(math.floor(middle + 0.5))))
    defaults("Weapons that had no values: the middle of what their schematics can be.", rows)
    print("-- 38 tenths of a second, not 38 seconds")
    print("UPDATE item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id) SET d.attribute_value = '3.8'\n  WHERE d.item_type_id = %s AND a.name = 'wpn_attack_speed' AND d.attribute_value = '38';" % item(shared("weapon/ranged/pistol/pistol_de_10")))
    print("-- who can use them: the client's texts; the FWG5 as the ordinary one")
    print("INSERT IGNORE INTO weapon_certificates (item_type, skill_id)")
    selects = []
    for weapon, skill in CERTIFICATES.items():
        kind = shared("weapon/ranged/%s/%s" % (weapon.split("_")[0], weapon))
        if skill:
            selects.append("SELECT i.id, s.skill_id FROM item_types i INNER JOIN skills s ON (s.skill_name = %s) WHERE i.object_string = %s" % (quote(skill), quote(kind)))
        else:
            selects.append("SELECT i.id, c.skill_id FROM item_types i INNER JOIN item_types o ON (o.object_string = %s) INNER JOIN weapon_certificates c ON (c.item_type = o.id) WHERE i.object_string = %s"
                           % (quote(kind.replace("_quest", "")), quote(kind)))
    print("  " + "\n  UNION ALL ".join(selects) + ";")

    # Loot
    print("\n-- Who has some. The schematics of the Corvette, the Geonosians, Death Watch, Axkva Min and of quests that aren't there yet have nobody.")
    print("INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES")
    print(",\n".join("  (%s, %s, %d, 1)" % (quote(pool), item(shared("tangible/component/clothing/" + t[1:] if t[0] == "=" else "tangible/loot/loot_schematic/%s_schematic" % t)), 13 if t[0] == "=" else 9)
                     for pool, _, _, _, _, things, _ in DROPS for t in things.split()) + ";")
    rules = [(pool, npc, chance / 100, more / 100, most, 0, group, 0, 65535, source) for pool, who, chance, more, most, _, source in DROPS for npc, group in who]
    insert("loot_rules", "id pool npc_match chance_first chance_more max_items mods social_group level_from level_to source", [(FIRST_RULE + i,) + r for i, r in enumerate(rules)])


if __name__ == "__main__":
    main()
