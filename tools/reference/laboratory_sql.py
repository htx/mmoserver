#!/usr/bin/env python3
"""Writes migration 380, the Geonosian laboratory on Yavin IV (docs/GEONOSIAN_LAB.md), and the numbers that its scripts know people, things and talks by:

    python3 tools/reference/laboratory_sql.py > mmoserverdb/migrations/380_geonosian_laboratory.sql
    python3 tools/reference/laboratory_sql.py --names > data/script/quests/laboratory/names.cs

What people say is the client's (keys only, laboratory_talks.py). Who stands where: laboratory_places.csv.
Level, health, damage and resistances are the swganh wiki's (the pages of the species, "A Mercenary Sentry" and so on); what isn't from there says so.
"""
import sys

import laboratory_talks
from knights_sql import armor
from rooms_sql import item_types, lairs, spots, zone_script
from village_sql import CARBINE, PISTOL, attributes, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, QUEST, FIRST_RULE = 25351, 9731, 2921, 308001, 308001, 30501, 210001, 12851, 3801
YAVIN, SECONDS, SPIDERS = 810, 600, 3600
SONIC = "object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff"
DROID_GUN = "object/weapon/ranged/droid/shared_droid_droideka_ranged.iff"

HEAD = """-- The Geonosian laboratory on Yavin IV (docs/GEONOSIAN_LAB.md), written by tools/reference/laboratory_sql.py: edit that, not this. What its people say
-- (keys of the client's texts), its keys and relics, who is in its rooms and what they carry. data/script/quests/laboratory does the rest.
--
-- Needs migrations 230, 240, 243, 367 and 375. Safe to run twice; without it the laboratory is empty but for the acklay, and stands open.
USE swganh;
"""

G = "geonosian_"


def one(model, name, level, ham, damage, hit, xp, resists, weapon="", attacks=(), aggressive=1, group="Geonosian Laboratory", rating="Light", **more):
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_social_group": group, "creature_group_assist": 1, "Pack": 1,
              "creature_is_aggressive": aggressive, "killer": aggressive, "creature_attack_range": 16, "armor_rating": rating, **armor(resists)}
    if weapon:
        values.update({"creature_weapon": weapon, "creature_damage_max_range": {CARBINE: 50, SONIC: 50, PISTOL: 50, DROID_GUN: 50}[weapon]})
        if weapon != DROID_GUN:
            values["creature_humanoid"] = 1
    values.update({f"spec_atk_{n}": attack for n, attack in enumerate(attacks, 1)})
    return dict(model=f"object/mobile/shared_{model}.iff", name=G + name, talk="", level=level, ham=ham, more={**values, **more})


def animal(model, name, level, ham, damage, xp, resists, attacks, **harvest):
    return one(model, name, level, ham, damage, 55, xp, resists, attacks=attacks, group="Enhanced " + model[:-4].replace("_", " "), rating="Medium", stalking=0, tamable=0, Herd=0, creature_attack_range=5, **harvest)


# The experience of the animals is evenly between that of ours of other levels, that of the others the wiki's.
SENTRY = 66, (12000, 14000), (470, 650), 65, 6380, "20 20 20 20 +40 20 +40 - -", CARBINE
GEONOSIAN = 48, (10000, 12200), (385, 480), 49, 4643, "- - 0 +30 +15 +65 +15 - 0", SONIC
PEOPLE = {
    # who has something to say
    "Madman": person("x", G + "scientist_human_female", "MADMAN"),
    "Security": person("x", G + "tech_assistant", "SECURITY"),
    "Digger": person("x", G + "worker", "DIGGER"),
    "Engineer": person("x", G + "tech_assistant", "ENGINEER"),
    "Assistant": person("x", G + "tech_assistant", "ASSISTANT"),
    "Scientist": person("x", G + "scientist_human_female", "SCIENTIST"),
    "LabOne": person("x", G + "scientist_human_female", "LAB_ONE"),
    "LabTwo": person("x", G + "scientist_human_female", "LAB_TWO"),
    "Guilty": person("x", G + "scientist_human_female", "GUILTY"),
    "Dying": person("x", G + "scientist", "DYING"),
    "Survivor1": person("x", G + "worker"),
    "Survivor2": person("x", G + "scientist_human_female"),
    # who tells of the laboratory, elsewhere
    "ImperialHerald": person("x", "commoner", "IMPERIAL_HERALD"),
    "RebelHerald": person("x", "commoner", "REBEL_HERALD"),
    "Miner": person("x", "miner", "MINER"),
    # what lies in the way: shot at, it is gone. How much it takes is our own choice.
    "Debris": dict(model="object/tangible/newbie_tutorial/shared_debris.iff", name="newbie_tutorial_debris", file="container_name", talk="", level=1, family=7, ham=(3000, 3000),
                   more={"creature_xp": 0, "armor_rating": "None", "creature_constitution": 0, "creature_strength": 0}),
    "Boulder": dict(model="object/tangible/newbie_tutorial/shared_debris.iff", name="newbie_tutorial_debris", file="container_name", talk="", level=1, family=7, ham=(6000, 6000),
                    more={"creature_xp": 0, "armor_rating": "None", "creature_constitution": 0, "creature_strength": 0}),
    # those of whom there are many
    **{f"Guard{n}": one(f"dressed_geonosian_warrior_0{n}", "crazed_guard", 60, (11000, 13400), (440, 580), 58, 5700, "20 20 20 20 +30 20 +30 - -", SONIC) for n in (1, 2, 3)},     # reconstructed
    **{f"Sentry{n}": one("dressed_mercenary_" + model, "human_security_force", *SENTRY) for n, model in enumerate(("strong_hum_m", "strong_hum_f", "strong_tran_m"), 1)},
    **{f"Scientist{n}": one(f"dressed_geonosian_scientist_0{n}", "scientist", *GEONOSIAN) for n in (1, 2)},
    **{f"Techie{n}": one(f"dressed_geonosian_commoner_0{n}", "tech_assistant", *GEONOSIAN) for n in (1, 2)},
    "Observer": one("dressed_imperial_officer_m", "imperial_observer", 53, (11000, 13000), (415, 540), 54, 5190, "0 0 0 0 0 0 0 0 0", PISTOL),
    "Droideka": one("droideka", "droideka_crazed", 86, (14000, 17000), (595, 900), 81, 8223, "40 +10 +25 - +55 +25 +40 - 40", DROID_GUN, rating="Medium"),
    "Probot": one("probot", "security_probot", 60, (9000, 11000), (400, 520), 58, 5700, "20 20 20 - +30 20 +30 - -", DROID_GUN),                                                                       # reconstructed
    "Kwi": animal("kwi_hue", "enhanced_kwi", 106, (27000, 33000), (690, 1090), 37300, "5 5 5 5 +40 +40 +40 5 5", ("Stunning Strike", "Intimidation Attack"),
                  res_bone="Animal Bone", creature_bone_qty=441, res_hide="Leathery Hide", creature_hide_qty=441, res_meat="Herbivore Meat", creature_meat_qty=441),
    "Spider": animal("gaping_spider_hue", "gaping_spider_fire", 108, (32000, 39000), (715, 1140), 38500, "10 - - 10 10 +95 +50 10 10", ("Strong Poison", "Stunning Strike"),
                     res_meat="Insect Meat", creature_meat_qty=453),
    "Kliknik": animal("kliknik_hue", "kliknik_force_weak", 94, (22000, 27000), (610, 930), 30100, "0 0 - 0 +35 +95 +35 0 0", ("Stunning Strike", "Area Attack"),
                      res_hide="Scaley Hide", creature_hide_qty=368, res_meat="Carnivore Meat", creature_meat_qty=368),
    "ForceKliknik": animal("kliknik_hue", "kliknik_force_strong", 109, (34000, 42000), (675, 1060), 39100, "10 10 - 10 +40 +95 +40 10 10", ("Stunning Strike", "Area Attack"),
                           res_hide="Scaley Hide", creature_hide_qty=459, res_meat="Carnivore Meat", creature_meat_qty=459),
}
# The bodies are our choice; the names are the client's.
for key, model in (("Madman", "warren_insane_comp_sci"), ("Security", "dressed_geonosian_commoner_02"), ("Digger", "dressed_geonosian_commoner_01"), ("Engineer", "dressed_geonosian_scientist_02"),
                   ("Assistant", "dressed_geonosian_commoner_01"), ("Scientist", "dressed_doctor_trainer_human_female_01"), ("LabOne", "warren_scientist_s01"), ("LabTwo", "warren_research_scientist"),
                   ("Guilty", "warren_scientist_s02"), ("Dying", "dressed_geonosian_scientist_01"), ("Survivor1", "dressed_geonosian_commoner_02"), ("Survivor2", "warren_scientist_s01"),
                   ("ImperialHerald", "dressed_imperial_officer_m"), ("RebelHerald", "dressed_commoner_naboo_human_female_01"), ("Miner", "dressed_commoner_old_human_male_01")):
    PEOPLE[key]["model"] = f"object/mobile/shared_{model}.iff"
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(laboratory_talks.TALKS)}
KINDS = {"guard": "Guard1 Guard2 Guard3", "sentry": "Sentry1 Sentry2 Sentry3", "scientist": "Scientist1 Scientist2", "techie": "Techie1 Techie2", "observer": "Observer", "droideka": "Droideka",
         "probot": "Probot", "kwi": "Kwi", "spider": "Spider", "kliknik": "Kliknik", "forceklik": "ForceKliknik"}

THING = "tangible/loot/dungeon/geonosian_mad_bunker/shared_"
ITEMS = {
    "Passkey": (THING + "passkey", "biogenic_passkey", "item_n", "biogenic_passkey"),
    "Datapad": (THING + "engineering_datapad", "biogenic_engineering_datapad", "item_n", "biogenic_engineering_datapad"),
    "EngineersKey": (THING + "engineering_key", "biogenic_engineering_key", "item_n", "biogenic_engineering_key"),
    **{key: (THING + "relic_gbb_" + name, "relic_gbb_" + name, "item_n", "relic_gbb_" + name) for key, name in (
        ("Ampule", "chemical_tab"), ("DataDevice", "data_tab"), ("Carafe", "honey_carafe"), ("Rations", "ration_kit"), ("Ball", "small_ball"), ("SpiceContainer", "spice_container"), ("TechKit", "tech_kit"))},
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}
# Parts for crafters: key: (template, name, its text file, category, {line: value}). Weaponsmiths' and armorsmiths' lists of 2004 (swganh wiki); speed in tenths of a second.
WEAPON_N, CLOTHES_N, ARMOR_N, CHEMICAL_N, MUNITION_N = ("craft_%s_ingredients_n" % k for k in ("weapon", "clothing", "armor", "chemical", "munition"))
PART = "tangible/component/"
PARTS = {
    "AcklayBones": (PART + "weapon/shared_acklay_bone_reinforcement_core", "acklay_bone_reinforcement_core", WEAPON_N, 262152, {"mindamage": 65, "maxdamage": 65}),
    "AcklayHide": (PART + "armor/shared_armor_segment_padded_acklay", "armor_segment_padded_acklay", CLOTHES_N, 262145, {
        "armor_effectiveness": 11, "armor_integrity": 15000, "cat_armor_special_protection.armor_eff_energy": "10%", "cat_armor_special_protection.armor_eff_elemental_heat": "10%"}),
    "AcklayVenom": (PART + "munition/shared_acklay_venom", "acklay_venom", MUNITION_N, 262150, {}),
    "KliknikChitin": (PART + "armor/shared_armor_segment_chitin_kliknick", "armor_segment_chitin_kliknick", CLOTHES_N, 262145, {
        "armor_effectiveness": 3, "armor_integrity": 500, "armor_health_encumbrance": -7, "armor_action_encumbrance": -7, "armor_mind_encumbrance": -7}),
    "KliknikShell": (PART + "armor/shared_armor_segment_chitin_kliknick_adv", "armor_segment_chitin_kliknick_adv", ARMOR_N, 262145, {
        "armor_effectiveness": 16, "armor_integrity": 6550, "armor_health_encumbrance": -18, "armor_action_encumbrance": -8, "armor_mind_encumbrance": -10}),
    "KliknikGland": (PART + "munition/shared_kliknick_gland", "kliknick_gland", MUNITION_N, 262150, {"mindamage": 20, "maxdamage": 50, "woundchance": 10}),
    "SpiderFang": (PART + "weapon/shared_spider_spine", "spider_fang", WEAPON_N, 262153, {"maxdamage": 15, "attackspeed": -1, "attackhealthcost": -4}),
    "SpiderVenom": (PART + "chemistry/shared_spider_venom", "spider_venom", CHEMICAL_N, 262146, {"power": 90}),
}
PART_ID = {key: FIRST_ITEM + len(ITEMS) + n for n, key in enumerate(PARTS)}


def typed(template):
    return f"(SELECT MIN(id) FROM item_types WHERE object_string = {q('object/' + template + '.iff')})"


CORE = {"mindamage": 25, "maxdamage": 25, "attackspeed": -4, "woundchance": 10, "midrangemod": 20, "attackhealthcost": 10, "attackactioncost": 10, "attackmindcost": 10}
# Things of migration 243 that had no numbers yet.
FILLED = {"geonosian_sword_core": CORE, "geonosian_reinforcement_core": CORE, "geonosian_power_cube_red": {"attackhealthcost": -4, "attackactioncost": -4, "attackmindcost": -4}}

W, S = PART + "weapon/shared_geonosian_", "tangible/loot/loot_schematic/shared_geonosian_"
POOLS = {
    "lab_cubes": [(typed(W + cube), 13, 1) for cube in ("power_cube", "power_cube_green", "power_cube_red", "power_cube_yellow")],
    "lab_cores": [(typed(W + part), 13, 1) for part in ("sword_core", "reinforcement_core", "solidifying_agent")],
    "lab_schematics": [(typed(S + what), 9, 1) for what in ("sonic_blaster_schematic", "sword_core_schematic", "reinforcement_core_schematic")],
    "lab_guard_schematics": [(typed(S + what), 9, 1) for what in ("sword_core_schematic", "reinforcement_core_schematic")],
    "lab_arms": [(typed("weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot"), 10, 1)],
    "lab_relics": [(ITEM[key], 9, 1) for key in ("Ampule", "DataDevice", "Carafe", "Rations", "Ball", "SpiceContainer", "TechKit")],
    "lab_kwi": [(typed("tangible/food/spice/shared_spice_kwi_boost"), 6, 1)],
    "lab_kliknik": [(typed("tangible/food/spice/shared_spice_kliknik_boost"), 6, 2), (PART_ID["KliknikChitin"], 13, 2), (PART_ID["KliknikShell"], 13, 1), (PART_ID["KliknikGland"], 13, 2)],
    "lab_spider": [(PART_ID["SpiderFang"], 13, 1), (PART_ID["SpiderVenom"], 13, 1)],
    "lab_acklay": [(PART_ID[key], 13, 1) for key in ("AcklayBones", "AcklayHide", "AcklayVenom")],
}
SETS = "who, and 2 to 9 at a time: swganh wiki, Looted Melee Weapon Component Listing; the chance: our own choice"
WIKI = "who: swganh wiki, their looted parts and schematics; the chance: our own choice"
RULES = [
    ("lab_cubes", "geonosian_droideka_crazed", 0.4, 0.6, 9, SETS), ("lab_cubes", "geonosian_crazed_guard", 0.25, 0.6, 9, SETS), ("lab_cubes", "geonosian_human_security_force", 0.25, 0.6, 9, SETS),
    ("lab_cores", "geonosian_crazed_guard", 0.08, 0, 1, WIKI), ("lab_cores", "geonosian_human_security_force", 0.08, 0, 1, WIKI),
    ("lab_schematics", "geonosian_human_security_force", 0.03, 0, 1, WIKI), ("lab_guard_schematics", "geonosian_crazed_guard", 0.03, 0, 1, WIKI),
    ("lab_arms", "geonosian_crazed_guard", 0.04, 0, 1, WIKI), ("lab_arms", "geonosian_human_security_force", 0.04, 0, 1, WIKI),
    ("lab_relics", "geonosian_crazed_guard", 0.2, 0, 1, "our own choice"), ("lab_relics", "geonosian_scientist", 0.3, 0, 1, "our own choice"), ("lab_relics", "geonosian_tech_assistant", 0.3, 0, 1, "our own choice"),
    ("lab_kwi", "geonosian_enhanced_kwi", 0.15, 0, 1, "what: the client''s descriptions; the chance: our own choice"),
    ("lab_kliknik", "geonosian_kliknik_force%", 0.15, 0, 1, "what: the client''s descriptions, swganh wiki; the chance: our own choice"),
    ("lab_spider", "geonosian_gaping_spider_fire", 0.15, 0, 1, WIKI), ("lab_acklay", "geonosian_acklay_bunker_boss", 1, 0.3, 3, WIKI),
]


def places():
    rows = spots("laboratory_places.csv")
    for row in rows:
        row["seconds"] = SPIDERS if "spider" in row["who"].split() else SECONDS          # "Fire spiders now respawn after one hour" (publish of 26 February 2004)
    return rows


def parts():
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(PART_ID[k], q(f"object/{path}.iff"), q(name), q(file), q("armor_segement_chitin_kliknick" if k == "KliknikChitin" else name), q(file[:-1] + "d"), category, "'0'", 0, "'No'", 0, 0)
            for k, (path, name, file, category, _) in PARTS.items()], "parts for crafters, out of the animals")
    attributes("item_family_attribute_defaults", "item_type_id", [(PART_ID[k], a, v) for k, (_, name, file, _, lines) in PARTS.items() for a, v in (("volume", 1), ("original_name", f"@{file}:{name}"), *lines.items())],
               "family_id, attribute_value, attribute_value_max, attribute_order, attribute_type", "13, v.value, '', IF(a.name = 'volume', 3, 5), 0")
    print("-- Things that are there since migration 243, and what they add (weaponsmiths' lists of 2004, swganh wiki).")
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)\n  SELECT 13, i.id, a.id, v.value, '', 5, 0 FROM (")
    print("    " + "\n    UNION ALL ".join(f"SELECT {q('object/' + W + key[10:] + '.iff')}{' AS template' if first else ''}, {q(a)}{' AS name' if first else ''}, {q(v)}{' AS value' if first else ''}"
                                          for first, (key, a, v) in ((n == 0, row) for n, row in enumerate((key, a, v) for key, lines in FILLED.items() for a, v in lines.items()))))
    print("  ) v INNER JOIN item_types i ON (i.object_string = v.template) INNER JOIN attributes a ON (a.name = v.name);\n")


def main():
    if "--names" in sys.argv:
        names("laboratory_sql.py", (("People", "Who takes part (non_persistent_npcs).", NPC), ("Things", "Keys and relics (item_types).", ITEM), ("Talks", "Their talks (conversations).", camel(TALK))),
              "Scripts.Quests.Laboratory")
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    item_types(ITEMS, FIRST_ITEM)
    parts()
    talks(laboratory_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the Geonosian laboratory", share=False)
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST, "'laboratory_plans'", 0, 0), (QUEST + 1, "'laboratory_cave'", 0, 0)], "the plans of the DXR-6, once for each; and who has heard of the cave")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen", [(QUEST, 1, 0, "'item'", "''", 9, typed(S + "tenloss_dxr6_schematic"), 1, 0, 0)])
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [(q(pool), kind, family, weight) for pool, items in POOLS.items() for kind, family, weight in items], "what they carry")
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source",
           [(FIRST_RULE + n, q(pool), q(who), first, more, most, "NULL", "NULL", 0, "''", 0, 65535, f"'{source}'") for n, (pool, who, first, more, most, source) in enumerate(RULES)])
    insert("junk_items", "item_type_id, buyer, price, only_looted, name", [(ITEM[key], "'geonosian'", 250, 0, q(name)) for key, name in (
        ("Ampule", "Chemical Ampule"), ("DataDevice", "Data Device"), ("Carafe", "Royal Honey Carafe"), ("Rations", "Geonosian Rations"), ("Ball", "Small Ball"), ("SpiceContainer", "Spice Container"),
        ("TechKit", "Geonosian Technical Kit"))], "what the miner at the outpost buys; the price is our own choice")
    print("-- He would notice whoever stands before his door and come out through it: our own choice.")
    attributes("non_persistent_npc_attributes", "npc_id", [(25155, "creature_attack_range", 40)], "value, `order`", "v.value, 0")
    lairs(places(), NPC, KINDS, YAVIN, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, SECONDS)
    zone_script("quests/laboratory/laboratory.cs", 9, 5, 0)


if __name__ == "__main__":
    main()
