#!/usr/bin/env python3
"""Writes migration 368, what the Village lets people craft (docs/VILLAGE.md): python3 tools/reference/village_schematics_sql.py > mmoserverdb/migrations/368_village_schematics.sql

Slots and lines are the client's (object/draft_schematic/item/quest_item, community_crafting/component); how much of what, the weights and the uses are the players' guides' of December 2004."""
import re

from loot_schematics_sql import DATA, MODS, crc, insert, quote, shared

FIRST_DRAFT, FIRST_LIST, FIRST_SLOT, GROUP = 1801, 20501, 30501, 275
ITEMS, CHEMICALS, COMMUNITY, LOOT = "craft_item_ingredients_n", "craft_chemical_ingredients_n", "community_crafting_n", "item_n"
FS, STRUCTURE = "item/quest/force_sensitive/", "component/structure/"
ORE = {"endrine": "loot/quest/endrine", "rudic": "loot/quest/rudic", "ardanium": "loot/quest/ardanium_ii", "ostrine": "loot/quest/ostrine", "wind": "loot/quest/wind_crystal"}


def ores(file, name, what, amount):
    return (file, name, 5, ORE[what], amount, 0)


def again(what):
    return (COMMUNITY, "refactor", 5, STRUCTURE + what, 1, 1)


def of(*what):
    """Resources: text file, name, resource, amount."""
    return [(file, name, 4, resource, amount, 0) for file, name, resource, amount in what]


# draft: (makes, family, complexity, skill or "", uses, mods, slots, lines: name, weights)
DRAFTS = {
    "item/quest_item/fs_craft_puzzle_config_processor": (FS + "fs_craft_puzzle_config_processor", 9, 10, "", 1, "general", of(
        (ITEMS, "diode_cluster", "fiberplast_rori", 50), (ITEMS, "jumper_circuitry", "copper", 30), (ITEMS, "component_housing", "aluminum", 40), (ITEMS, "socket_connection", "copper", 15)), []),
    "item/quest_item/fs_craft_puzzle_gyro_receiver": (FS + "fs_craft_puzzle_gyro_receiver", 9, 10, "", 1, "general", of(
        (ITEMS, "gyro_power_core", "energy_renewable_unlimited_wind_yavin4", 50), (ITEMS, "bearing_lubrication", "petrochem_inert_lubricating_oil", 20), (ITEMS, "receiver_unit", "steel", 45),
        (ITEMS, "socket_connection", "copper", 20)), []),
    "item/quest_item/fs_craft_puzzle_signal_amp": (FS + "fs_craft_puzzle_signal_amp", 9, 10, "", 1, "general", of(
        (ITEMS, "transformer", "copper", 70), (ITEMS, "checksum_hardware", "ore_carbonate", 20), (ITEMS, "component_housing", "fiberplast_talus", 25), (ITEMS, "socket_connection", "aluminum", 20)), []),
    "item/quest_item/fs_craft_puzzle_solid_state_array": (FS + "fs_craft_puzzle_solid_state_array", 9, 10, "", 1, "general", of(
        (ITEMS, "solid_state_units", "ore_extrusive", 100), (ITEMS, "cooling_network", "water_vapor_naboo", 10), (ITEMS, "array_housing", "petrochem_inert_polymer", 20), (ITEMS, "socket_connection", "copper", 10)), []),
    "item/quest_item/fs_medic_puzzle_heal_pack": (FS + "fs_medic_puzzle_heal_pack", 9, 10, "science_medic_master", 0, "medicine", of(
        (CHEMICALS, "organic_element", "flora_resources", 5), (CHEMICALS, "inorganic_element", "metal", 10)),
        [("curesymptomone", "fs_exp_cure_one", "OQ2+PE1"), ("curesymptomtwo", "fs_exp_cure_two", "OQ2+PE1"), ("givesymptomone", "fs_exp_side_effect_one", "OQ2+UT1")]),
}
PARTS = {
    "refined_endrine": ([ores(COMMUNITY, "raw_materials", "endrine", 20)], [("res_malleability", "MA1"), ("res_quality", "OQ1"), ("res_toughness", "UT1")]),
    "refined_rudic": ([ores(COMMUNITY, "raw_materials", "rudic", 20)], [("res_conductivity", "CD1"), ("res_decay_resist", "DR1"), ("res_quality", "OQ1"), ("res_shock_resistance", "SR1")]),
    "refined_ardanium_ii": ([ores(COMMUNITY, "raw_materials", "ardanium", 20)], [("res_potential_energy", "PE1"), ("res_quality", "OQ1")]),
    "reinforced_wall_module": ([ores(COMMUNITY, "foundation", "endrine", 10), ores(COMMUNITY, "support", "rudic", 10), again("reinforced_wall_module")], [("kineticeffectiveness", "MA1")]),
    "lightweight_turret_hardware": ([ores(LOOT, "endrine", "endrine", 5)], [("accuracy", "MA1+UT1")]),
    "lightweight_turret_electronics": ([ores(LOOT, "rudic", "rudic", 5), ores(LOOT, "ardanium_ii", "ardanium", 10), again("lightweight_turret_electronics")], [("accuracy", "CD1"), ("speed", "OQ1")]),
    "lightweight_turret": ([(COMMUNITY, "lightweight_turret_hardware", 5, STRUCTURE + "lightweight_turret_hardware", 1, 0),
                            (COMMUNITY, "lightweight_turret_electronics", 5, STRUCTURE + "lightweight_turret_electronics", 1, 0)], [("accuracy", "MA1"), ("speed", "OQ1")]),
    "endrost": ([ores(LOOT, "endrine", "endrine", 8), ores(LOOT, "ostrine", "ostrine", 1), ores(COMMUNITY, "catalyst", "wind", 1)], [("res_quality", "OQ1+PE1"), ("res_toughness", "MA1+UT2")]),
    "shield_housing": ([ores(COMMUNITY, "shell", "endrine", 6), ores(COMMUNITY, "reinforcement", "rudic", 4)], [("system_redundancy", "DR1+UT1")]),
    "power_supply": ([ores(COMMUNITY, "electronics", "ostrine", 2), ores(COMMUNITY, "housing", "endrine", 3), ores(COMMUNITY, "energy", "wind", 5), again("power_supply")], [("energy_resistance", "MA1+OQ1+PE1")]),
    "unit_computer": ([ores(COMMUNITY, "raw_materials", "rudic", 4), ores(COMMUNITY, "energy", "ardanium", 6), again("unit_computer")], [("armor_effectiveness", "CD1+PE1")]),
    "regulator": ([ores(COMMUNITY, "electronics", "ostrine", 5), ores(COMMUNITY, "sensors", "rudic", 5), again("regulator")], [("power_efficiency", "CD1+OQ1")]),
    "connections": ([ores(COMMUNITY, "raw_materials", "ostrine", 10)], [("grid_stability", "MA1+OQ1")]),
    "primary_computer": ([ores(COMMUNITY, "raw_materials", "rudic", 4), ores(COMMUNITY, "energy", "ardanium", 3), ores(COMMUNITY, "energy_backup", "wind", 3), again("primary_computer")], [("system_response", "CD1+OQ1+PE1")]),
}
for name, (slots, lines) in PARTS.items():
    DRAFTS["community_crafting/component/" + name] = (("component/chemistry/" if name == "endrost" else STRUCTURE) + name, 13, 10, "crafting_artisan_novice", 0, "general", slots, [(n, n, w) for n, w in lines])


def main():
    print("""-- What the Village lets people craft (docs/VILLAGE.md): the four components of its sensor array, the counteragents for its sick, the parts of its defenses and shields.
--
-- Written by tools/reference/village_schematics_sql.py: change that, not this. Needs migrations 243 and 367. Safe to run twice; without it nobody learns these drafts.
USE swganh;""")
    drafts = []
    for n, (path, (makes, family, complexity, skill, uses, mods, slots, lines)) in enumerate(DRAFTS.items()):
        drafts.append(dict(id=FIRST_DRAFT + n, path=path, string="object/draft_schematic/%s.iff" % path, crc=crc("object/draft_schematic/" + re.sub(r"([^/]+)$", r"shared_\1.iff", path)),
                           makes=shared("tangible/" + makes), family=family, complexity=complexity, skill=skill, uses=uses, mods=mods, slots=slots, lines=lines))
    # the last with this template: 367's, not one of an older list
    made = lambda template: "(SELECT MAX(id) FROM item_types WHERE object_string = %s)" % quote(template)       # noqa: E731
    print("\nINSERT INTO draft_experiment_groups (id, name)\n  SELECT (SELECT MAX(id) FROM draft_experiment_groups) + ROW_NUMBER() OVER (ORDER BY n.place), n.name FROM (%s) n\n   WHERE NOT EXISTS (SELECT 1 FROM draft_experiment_groups g WHERE g.name = CONVERT(n.name USING utf8) COLLATE utf8_general_ci);"
          % " UNION ALL ".join("SELECT %d AS place, %s AS name" % (i, quote(line)) for i, line in enumerate(sorted({line for d in drafts for _, line, _ in d["lines"]}), 1)))
    insert("draft_schematics", "object_string group_id weightsbatch_id complexity datasize done experience status subCategory craftEnabled",
           [(d["string"], GROUP, d["id"], d["complexity"], 1, 1, 0, 0, 512 if d["family"] == 9 else 262144, 1) for d in drafts], "The drafts.")
    insert("schem_crc", "crc object_string name", [(d["crc"], d["string"], d["path"].split("/")[-1]) for d in drafts])
    print("\nINSERT IGNORE INTO draft_schematic_item_link (schematic_id, item_family, item_type) VALUES")
    print(",\n".join("  (%d, %d, %s)" % (d["crc"], d["family"], made(d["makes"])) for d in drafts) + ";")
    slots, links, place = [], [], FIRST_SLOT
    for d in drafts:
        for file, name, kind, what, amount, optional in d["slots"]:
            slots.append((place, file, name, what if kind == 4 else shared("tangible/" + what), amount, optional, kind))
            links.append((d["crc"], place))
            place += 1
    insert("draft_slots", "id component_file component_name resource_name amount optional type", slots)
    print("\n-- The base data has slots of these drafts that want nothing of no resource: with them nobody could fill one.")
    print("DELETE FROM draft_schematics_slots WHERE schematic_id IN (%s)\n  AND draft_slot_id NOT BETWEEN %d AND %d;" % (", ".join(str(d["crc"]) for d in drafts), FIRST_SLOT, FIRST_SLOT + len(slots) - 1))
    insert("draft_schematics_slots", "schematic_id draft_slot_id", links)
    batches, weights, crafts, craft_weights, ranges, place = [], [], [], [], [], FIRST_LIST
    for d in drafts:
        lines = [("complexity", "", "", d["complexity"], d["complexity"]), ("hitpoints", "", "", 1000, 1000)] + [(n, e, w, 0, 1000) for n, e, w in d["lines"]]
        for name, line, resources, least, most in lines:
            batches.append((d["id"], place))
            if line and resources:
                parts = [(DATA[p[:2]], int(p[2:])) for p in resources.split("+")]
                weights += [(place, t, n) for t, n in parts]
                crafts.append((d["id"], place, line))
                craft_weights += [(place, t, float(n)) for t, n in parts]
                ranges.append((place, name, least, most))
            else:
                weights.append((place, 0, 0))
            place += 1
    insert("draft_experiment_lists", "id datatype distribution", weights, "What they can be, and by which properties of the ores.")
    insert("draft_assembly_lists", "id datatype distribution", weights)
    insert("draft_experiment_batches", "id list_id", batches)
    insert("draft_assembly_batches", "id list_id", batches)
    print("\nINSERT IGNORE INTO draft_craft_batches (id, list_id, expGroup, internal_schem_tool) VALUES")
    print(",\n".join("  (%d, %d, (SELECT MIN(id) FROM draft_experiment_groups WHERE name = %s), 0)" % (a, b, quote(g)) for a, b, g in crafts) + ";")
    insert("draft_craft_attribute_weights", "id type distribution", craft_weights)
    print("\nINSERT IGNORE INTO draft_craft_item_attribute_link (list_id, item_attribute, attribute_min, attribute_max, attribute_type, id) VALUES")
    print(",\n".join("  (%d, (SELECT id FROM attributes WHERE name = %s), %d, %d, 0, 0)" % (l, quote(n), a, b) for l, n, a, b in ranges) + ";")
    # A part made with an older one of its kind gets what that has besides, as the parts of weapons do; the turret what its two parts have.
    hands = [(d["id"], name) for d in drafts for name, _, _ in d["lines"] if d["path"].endswith("/lightweight_turret") or any(slot[5] for slot in d["slots"])]
    print("\n-- What is handed on: the lines of an older part to the one that is made with it, and those of the turret's two parts to the turret.")
    print("INSERT INTO draft_schematic_attribute_manipulation (Draft_Schematic, Attribute, AffectedAttribute, Manipulation, list_id)\n  SELECT n.draft, a.id, a.id, 1, 0 FROM (%s) n\n"
          "    INNER JOIN attributes a ON (a.name = CONVERT(n.name USING utf8) COLLATE utf8_general_ci)\n   WHERE NOT EXISTS (SELECT 1 FROM draft_schematic_attribute_manipulation m WHERE m.Draft_Schematic = n.draft AND m.Attribute = a.id);"
          % " UNION ALL ".join("SELECT %d AS draft, %s AS name" % (draft, quote(name)) for draft, name in hands))
    print("\n-- For that they have the lines before they are made, with nothing in them.")
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n  SELECT 13, i.item_type, m.Attribute, '0', '', 5, 0"
          " FROM draft_schematic_attribute_manipulation m\n    INNER JOIN draft_schematics d ON (d.weightsbatch_id = m.Draft_Schematic) INNER JOIN schem_crc c ON (c.object_string = d.object_string)\n"
          "    INNER JOIN draft_schematic_item_link i ON (i.schematic_id = c.crc)\n   WHERE m.Draft_Schematic BETWEEN %d AND %d;" % (FIRST_DRAFT, FIRST_DRAFT + len(drafts) - 1))
    insert("draft_weights", "id assembly_batch_id experiment_batch_id craft_batch_id", [(d["id"],) * 4 for d in drafts])
    print("\n-- Who may learn them. A broken component's draft is good for one, and no skill is needed; those of the projects last as long as somebody has them.")
    print("INSERT IGNORE INTO learnable_schematics (schematic, skill_id, uses, factory, assembly_mod, experiment_mod) VALUES")
    mods = {**MODS, "medicine": ("medicine_assembly", "medicine_experimentation")}
    mod = lambda m: str(m) if isinstance(m, int) else "(SELECT skillmod_id FROM skillmods WHERE skillmod_name = %s)" % quote(m)         # noqa: E731
    print(",\n".join("  (%d, %s, %d, %d, %s, %s)" % (d["crc"], "(SELECT skill_id FROM skills WHERE skill_name = %s)" % quote(d["skill"]) if d["skill"] else "0", d["uses"], 0,
                                                     *(mod(m) for m in mods[d["mods"]])) for d in drafts) + ";")


if __name__ == "__main__":
    main()
