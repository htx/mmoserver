#!/usr/bin/env python3
"""Writes migration 413, the five recyclers and what they make of resources (docs/RECYCLERS.md):

    python3 tools/reference/recyclers_sql.py > mmoserverdb/migrations/413_recyclers.sql

The recycled resources, their numbers, containers and values, and the machines' names and slots are the client's (datatables/resource/resource_tree, draft_schematic/item/item_recycler_*). What goes in and comes out, what goes into the
slots, the skill, and who has the schematics: the swganh wiki ("Using Recycler (Game Mechanics)", the pages of the five schematics, "Looted Schematic Listing (Game Mechanics)").
"""
import os

from bestine_sql import GROUP
from loot_schematics_sql import MODS, crc, defaults, shared
from rooms_sql import zone_script
from village_sql import insert, q

FIRST_ITEM, FIRST_DRAFT, FIRST_SLOT, FIRST_LIST, FIRST_RULE = 10181, 1921, 30601, 20901, 3901
FIRST_RESOURCE, NOWHERE = 900000, 99
# A planet has to be named where a resource is; while it isn't active that means nothing.
ANYWHERE = 0
SKILL, XP, COMPLEXITY, CATEGORY, INGREDIENTS = "crafting_artisan_engineering_01", 28, 12, 4096, "craft_item_ingredients_n"
KIT = "tangible/loot/simple_kit/"
OURS = "; the chance: our own choice"

HEAD = """-- The five recyclers of Publish 12 (docs/RECYCLERS.md), written by tools/reference/recyclers_sql.py: edit that, not this. The schematics and who has them, the
-- machines, the recycled resources, and which resource becomes which. data/script/games/recyclers.cs does the rest.
--
-- Needs migrations 196 and 243. Safe to run twice; without it there are none.
USE swganh;

CREATE TABLE IF NOT EXISTS recycler_kinds (
  machine INT(10) UNSIGNED NOT NULL COMMENT 'item_types.id',
  place TINYINT(3) UNSIGNED NOT NULL COMMENT 'of the setting in its menu, from 0',
  setting VARCHAR(32) NOT NULL COMMENT 'as in the client''s recycler_messages',
  refusal VARCHAR(48) NOT NULL COMMENT 'what it says to anything else',
  category_id INT(10) UNSIGNED NOT NULL COMMENT 'resource_categories.id: these, and all below them that have no row of their own',
  into_resource BIGINT(20) UNSIGNED NOT NULL,
  PRIMARY KEY (machine, category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='recyclers: what becomes what';

CREATE TABLE IF NOT EXISTS recycler_settings (
  item_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  setting VARCHAR(32) NOT NULL,
  CONSTRAINT fk_recycler_settings_item FOREIGN KEY (item_id) REFERENCES items (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what each recycler is set to';
"""

# machine: (its slots: (name, kind, what, how many); who has the schematic: (group, source)). Kinds: 2 identical things, 4 a resource, 5 similar ones.
MACHINES = {
    "chemical": ([("tumble_blender", 5, KIT + "tumble_blender", 1), ("feed_tubes", 5, KIT + "feed_tubes", 1), ("chemical_tubing", 4, "fiberplast", 50), ("reaction_housing", 4, "gemstone", 30)], "Aakuans"),
    "creature": ([("agitator_motor", 5, KIT + "motor_small_red", 1), ("feed_tubes", 5, KIT + "feed_tubes", 1), ("chemical_tubing", 4, "fiberplast", 50), ("metal_slides", 4, "steel", 30), ("pulverizer", 5, KIT + "pulverizer", 4),
                  ("spinning_blades", 5, KIT + "spinning_blade", 4)], "Alkhara"),
    "flora": ([("agitator_motor", 5, KIT + "motor_small_red", 1), ("feed_tubes", 5, KIT + "feed_tubes", 1), ("chemical_tubing", 4, "fiberplast", 50), ("processor_attachments", 5, KIT + "processor_attachments", 1),
               ("spinning_blades", 5, KIT + "spinning_blade", 4), ("end_result_bowl", 4, "metal", 50)], "Blood Razor pirates"),
    "metal": ([("power_motor", 5, KIT + "motor_small_blue", 1), ("heating_element", 5, KIT + "heating_element", 4), ("chemical_tubing", 4, "fiberplast", 50), ("liquid_metal_housing", 4, "steel", 40), ("casing", 4, "iron", 25)],
              "canyon corsairs"),
    "ore": ([("tumble_blender", 5, KIT + "tumble_blender", 1), ("pulverizer", 5, KIT + "pulverizer", 8), ("chemical_tubing", 4, "fiberplast", 50), ("smashing_plates", 4, "steel", 50), ("sifting_plates", 4, "iron", 15)], "Kobola"),
}

# What has which values, all of them 200.
FOOD, BODY, METAL, ORE, PLAIN, FUEL = "dr oq fl pe", "dr oq ma ut sr", "dr oq cr hr ma ut sr cd", "dr oq cr hr ma ut sr", "dr oq", "dr oq pe"
MINERALS = "inorganic_minerals"
# machine, setting, refusal: [(categories that go in, the client's number for what comes out, its name there, its name, the category it belongs to, container, name class, bazaar category, values)]
KINDS = {
    ("creature", "milk", "only_milk"): [([5], 905, "milk_homogenized", "Homogenized Milk", 5, "organic_food", "plain_resource", 4194313, FOOD)],
    ("creature", "meat", "only_meat"): [([28], 906, "processed_meat", "Processed Meat", 28, "organic_food", "plain_resource", 4194313, FOOD)],
    ("creature", "seafood", "only_seafood"): [([117], 907, "processed_seafood", "Processed Seafood", 117, "organic_food", "plain_resource", 4194313, FOOD)],
    ("creature", "bone", "only_bone"): [([150], 908, "ground_bones", "Ground Bones", 150, "organic_structure", "plain_resource", 4194315, BODY)],
    ("creature", "horn", "only_horn"): [([161], 913, "bone_horn_ground", "Ground Horn", 161, "organic_structure", "plain_resource", 4194315, BODY)],
    ("creature", "hide", "only_hide"): [([183], 909, "synthesized_hides", "Synthesized Hides", 183, "organic_hide", "plain_resource", 4194314, BODY)],
    ("ore", "igneous", "only_ore_igneous"): [([528], 923, "ore_extrusive_low_grade", "Low Grade Ore (igneous)", 530, MINERALS, "mineral_resource", 4194311, ORE)],
    ("ore", "sedimentary", "only_ore_sedimentary"): [([551], 924, "ore_carbonate_low_grade", "Low Grade Ore (sedimentary)", 553, MINERALS, "mineral_resource", 4194311, ORE),
                                                     ([562], 925, "ore_siliclastic_low_grade", "Low Grade Ore (siliclastic)", 562, MINERALS, "mineral_resource", 4194311, ORE)],
    ("ore", "gemstone", "only_gemstone"): [([569], 926, "gemstone_mixed_low_quality", "Low Quality Gemstones", 569, MINERALS, "mineral_resource", 4194311, ORE + " er")],
    ("metal", "ferrous", "only_metal_ferrous"): [([486], 911, "smelted_metal_ferrous_unknown", "Smelted Ferrous Metal", 487, MINERALS, "mineral_resource", 4194311, METAL),
                                                 ([488], 919, "steel_smelted", "Smelted Steel", 488, MINERALS, "mineral_resource", 4194311, METAL), ([499], 920, "iron_smelted", "Smelted Iron", 499, MINERALS, "mineral_resource", 4194311, METAL)],
    ("metal", "nonferrous", "only_metal_nonferrous"): [([508], 912, "smelted_metal_nonferrous_unknown", "Smelted Non-Ferrous Metal", 509, MINERALS, "mineral_resource", 4194311, METAL),
                                                       ([510], 921, "aluminum_smelted", "Smelted Aluminum", 510, MINERALS, "mineral_resource", 4194311, METAL),
                                                       ([517], 922, "copper_smelted", "Smelted Copper", 517, MINERALS, "mineral_resource", 4194311, METAL)],
    ("flora", "cereal", "only_cereal"): [([230], 950, "processed_cereal", "Processed Cereal", 230, "organic_food", "plain_resource", 4194313, FOOD)],
    ("flora", "fruit", "only_fruit"): [([369], 915, "mixed_fruits", "Mixed Fruits", 369, "organic_food", "plain_resource", 4194313, FOOD)],
    ("flora", "vegetable", "only_vegetable"): [([324], 914, "mixed_vegetables", "Mixed Vegetables", 324, "organic_food", "plain_resource", 4194313, FOOD)],
    ("flora", "wood", "only_wood"): [([404], 934, "processed_wood", "Blended Wood", 404, "organic_structure", "plain_resource", 4194315, BODY)],
    ("chemical", "water", "only_water"): [([453], 935, "water_solution", "Water Solution", 453, "inorganic_water", "plain_resource", 4194312, PLAIN)],
    ("chemical", "chemical", "only_chemical"): [([439], 916, "chemical_compound", "Chemical Compound", 439, "energy_liquid", "energy_resource", 4194305, PLAIN)],
    ("chemical", "fuel_petrochem_solid", "only_fuel_petrochem_solid"): [([465], 917, "degraded_fuel_petrochem_solid", "Degraded Solid Petrochem Fuel", 465, "energy_solid", "energy_resource", 4194308, FUEL)],
    ("chemical", "radioactive", "only_radioactive"): [([475], 918, "combined_radioactive_isotpopes", "Combined Radioactive Isotopes", 475, "energy_radioactive", "mineral_resource", 4194307, FUEL)],
}
# What a box of it is called: one of the client's kb_resources_n, as for every other resource.
BOX = {905: "milk", 906: "meat", 907: "seafood", 908: "bone", 913: "horn", 909: "hide", 923: "igneous", 924: "sedimentary", 925: "siliclastic", 926: "gemstone", 911: "ferrous", 919: "steel", 920: "iron", 912: "nonferrous",
       921: "aluminum", 922: "copper", 950: "cereal", 915: "fruit", 914: "vegetable", 934: "florastructural", 935: "water", 916: "chemical", 917: "solidpetrochem", 918: "radioactives"}
VALUES = ("er", "cr", "cd", "dr", "fl", "hr", "ma", "oq", "sr", "ut", "pe")


def main():
    print(HEAD)
    names = list(MACHINES)
    machine, taught = {m: FIRST_ITEM + n for n, m in enumerate(names)}, {m: FIRST_ITEM + 5 + n for n, m in enumerate(names)}
    made, learned = {m: shared(f"tangible/recycler/{m}_recycler") for m in names}, {m: shared(f"tangible/loot/loot_schematic/{m}_recycler_schematic") for m in names}
    number = {m: crc(f"object/draft_schematic/item/shared_item_recycler_{m}.iff") for m in names}
    draft = {m: FIRST_DRAFT + n for n, m in enumerate(names)}
    things = [(machine[m], made[m], f"{m}_recycler", "item_n", 8203) for m in names] + [(taught[m], learned[m], f"{m}_recycler", INGREDIENTS, 8205) for m in names]
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(i, q(t), q(n), q(f), q(n), q(f[:-1] + "d"), c, "'0'", 0, "'No'", 0, 0) for i, t, n, f, c in things], "the machines and their schematics")
    defaults("What they are: the skill and the uses can be read on each schematic.", [
        row for m in names for row in ((9, made[m], "volume", "1"), (9, made[m], "original_name", f"@item_n:{m}_recycler"), (9, learned[m], "volume", "1"), (9, learned[m], "original_name", f"@{INGREDIENTS}:{m}_recycler"),
                                       (9, learned[m], "skill_required", "@skl_n:" + SKILL), (9, learned[m], "counter_uses_remaining", "1"))])

    print("\n-- The draft schematics. There is nothing to experiment on.")
    path = {m: f"object/draft_schematic/item/item_recycler_{m}.iff" for m in names}
    insert("draft_schematics", "object_string, group_id, weightsbatch_id, complexity, datasize, done, experience, status, subCategory, craftEnabled",
           [(q(path[m]), GROUP, draft[m], COMPLEXITY, 1, 1, XP, 0, CATEGORY, 1) for m in names])
    insert("schem_crc", "crc, object_string, name", [(number[m], q(path[m]), q(f"item_recycler_{m}")) for m in names])
    insert("draft_schematic_item_link", "schematic_id, item_family, item_type", [(number[m], 9, machine[m]) for m in names])
    insert("draft_schematic_manufacture_defaults", "schematic_id, attribute_id, attribute_value, attribute_order", [(number[m], a, v, 0) for m in names for a, v in ((20, XP), (21, 22))], "experience, and its kind")
    slots = [(m, *slot) for m in names for slot in MACHINES[m][0]]
    insert("draft_slots", "id, component_file, component_name, resource_name, amount, optional, type",
           [(FIRST_SLOT + n, q(INGREDIENTS), q(name), q(what if kind == 4 else shared(what)), amount, 0, kind) for n, (_, name, kind, what, amount) in enumerate(slots)])
    print("-- the base data has slots of these that want nothing of no resource")
    print("DELETE FROM draft_schematics_slots WHERE schematic_id IN (%s)\n  AND draft_slot_id NOT BETWEEN %d AND %d;\n" % (", ".join(map(str, number.values())), FIRST_SLOT, FIRST_SLOT + len(slots) - 1))
    insert("draft_schematics_slots", "schematic_id, draft_slot_id", [(number[m], FIRST_SLOT + n) for n, (m, *_) in enumerate(slots)])
    lists = [(draft[m], FIRST_LIST + 2 * n + k) for n, m in enumerate(names) for k in (0, 1)]
    for kind in ("experiment", "assembly"):
        insert(f"draft_{kind}_lists", "id, datatype, distribution", [(place, 0, 0) for _, place in lists])
        insert(f"draft_{kind}_batches", "id, list_id", lists)
    insert("draft_weights", "id, assembly_batch_id, experiment_batch_id, craft_batch_id", [(draft[m],) * 4 for m in names])
    insert("learnable_schematics", "schematic, skill_id, uses, factory, assembly_mod, experiment_mod", [(number[m], f"(SELECT skill_id FROM skills WHERE skill_name = {q(SKILL)})", 1, 0, *MODS["general"]) for m in names],
           "one use, and no schematic for factories (swganh wiki)")
    insert("schematic_items", "item_type_id, schematic", [(taught[m], number[m]) for m in names])

    print("-- who has the schematics")
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [(q(f"recycler_{m}"), taught[m], 9, 1) for m in names])
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, social_group, source",
           [(FIRST_RULE + n, q(f"recycler_{m}"), "'humanoid'", .01, 0, 1, q(MACHINES[m][1]), q("swganh wiki, Looted Schematic Listing" + OURS)) for n, m in enumerate(names)])

    print("-- The recycled resources: one of each, for ever, and nowhere to be found in the ground.")
    kinds = [(m, setting, refusal, row) for (m, setting, refusal), rows in KINDS.items() for row in rows]
    columns = ", ".join(f"{v}_min, {v}_max" for v in VALUES)
    print("-- the table has no key; six of them were there, and could have been found in the ground\n"
          f"DELETE FROM resource_template WHERE id IN ({', '.join(str(row[1]) for *_, row in kinds)});\n")
    insert("resource_template", f"id, category_id, namefile_name, type_name, type_swg, {columns}, tang, type, spawn_min, spawn_max, time_min, time_max, weight, planet_id, bazaar_catID", [
        (i, category, q(BOX[i]), q(name), q(enum), *(n for v in VALUES for n in ((200, 200) if v in values.split() else (0, 0))), q(f"object/resource_container/{box}.iff"), q(kind), 0, 0, 0, 0, 0, NOWHERE, bazaar)
        for _, _, _, (_, i, enum, name, category, box, kind, bazaar, values) in kinds])
    insert("resources", f"id, name, type_id, {', '.join(VALUES)}, spawn_end, active", [
        (FIRST_RESOURCE + i, q(name), i, *(200 if v in values.split() else 0 for v in VALUES), "NULL", 0) for *_, (_, i, enum, name, category, box, kind, bazaar, values) in kinds])
    insert("resources_spawn_config", "resource_id, planet_id, unitsTotal, unitsLeft", [(FIRST_RESOURCE + row[1], ANYWHERE, 0, 0) for *_, row in kinds])
    places = {}
    for m, setting, *_ in kinds:
        places.setdefault(m, [])
        if setting not in places[m]:
            places[m].append(setting)
    insert("recycler_kinds", "machine, place, setting, refusal, category_id, into_resource",
           [(machine[m], places[m].index(setting), q(setting), q(refusal), category, FIRST_RESOURCE + row[1]) for m, setting, refusal, row in kinds for category in row[0]])
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "../../mmoserverdb/swganh/functions/sf_Recycle.sql"), encoding="utf-8") as file:
        text = file.read()
    print(text[text.index("DROP FUNCTION"):text.index("DELIMITER ;")] + "DELIMITER ;\n")
    zone_script("games/recyclers.cs", *range(10))


if __name__ == "__main__":
    main()
