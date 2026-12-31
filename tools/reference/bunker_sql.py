#!/usr/bin/env python3
"""Writes migration 381, the Death Watch bunker on Endor (docs/DEATH_WATCH.md), and the numbers that its scripts know people, things and talks by:

    python3 tools/reference/bunker_sql.py > mmoserverdb/migrations/381_death_watch.sql
    python3 tools/reference/bunker_sql.py --names > data/script/quests/bunker/names.cs

What people say is the client's (keys only, bunker_talks.py). Who stands where: bunker_places.csv; the Black Sun of the open: black_sun_places.csv.
Level, health, damage, experience and resistances are the swganh wiki's ("Death Watch Wraith NPC", "Battle Droid (DWB)" and so on), the mine rat's are its page "Quenker".
"""
import sys

import bunker_talks
from knights_sql import armor
from rooms_sql import item_types, lairs, spots, zone_script
from village_sql import CARBINE, PISTOL, RIFLE, SCRIPTED, attributes, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, QUEST, FIRST_RULE = 25501, 9801, 2961, 310001, 310001, 30901, 215001, 12861, 3851
ENDOR, YAVIN, DATHOMIR = 805, 810, 804
SECONDS = 240                                                       # "everything inside the bunker has 4 minutes respawn time" (players' guide, December 2004)
BLASTER = "object/weapon/ranged/droid/shared_droid_droideka_ranged.iff"

HEAD = """-- The Death Watch bunker on Endor (docs/DEATH_WATCH.md), written by tools/reference/bunker_sql.py: edit that, not this. What its people say (keys of the
-- client's texts), its keys, parts and jetpack, who is in its rooms and what they carry, the Black Sun in the open. data/script/quests/bunker does the rest.
--
-- Needs migrations 230, 240, 243, 367 and 380. Safe to run twice; without it the bunker is empty and stands open, and Boba Fett has nothing to say.
USE swganh;
"""
B = "mand_bunker_"


def one(model, name, level, ham, damage, hit, xp, rating, resists, weapon="", group="Death Watch", reach=12, **more):
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_social_group": group, "creature_group_assist": 1, "Pack": 1,
              "creature_is_aggressive": 1, "killer": 1, "creature_attack_range": reach, "armor_rating": rating, **armor(resists)}
    if weapon:
        values.update({"creature_weapon": weapon, "creature_damage_max_range": 64 if weapon == RIFLE else 50})
        if weapon != BLASTER:
            values["creature_humanoid"] = 1
    return dict(model=f"object/mobile/shared_{model}.iff", name=name, talk="", level=level, ham=ham, more={**values, **more})


# How near somebody may come: "make sure your group walks" past the droids (guide). Reconstructed.
BLOODGUARD = 121, (44000, 54000), (745, 1200), 80, 11390, "Medium", "+100 +70 +30 +30 +55 +60 +55 - +40", CARBINE
GHOST = 152, (81000, 99000), (895, 1500), 85, 14314, "Medium", "+100 +70 +35 +35 +65 +60 +65 - +50", RIFLE
WRAITH = 178, (118000, 144000), (1020, 1750), 85, 16794, "Medium", "+100 +90 +45 +45 +75 +80 +75 - +70", RIFLE
OVERLORD = 221, (198000, 242000), (1245, 2200), 90, 20948, "Heavy", "+100 +90 +45 +45 +80 +80 +80 - +70", RIFLE
BATTLE_DROID = 134, (56000, 68000), (795, 1300), 80, 12612, "Medium", "+40 +100 +100 +25 +75 +60 +75 - +85", CARBINE
SUPER_BATTLE_DROID = 228, (208000, 254000), (1270, 2250), 90, 21630, "Heavy", "+40 +100 +100 +25 +95 +60 +85 - +85", BLASTER
THUG = 86, (13000, 16000), (570, 850), 70, 8130, "Light", "+35 +60 +55 +70 +40 +35 +40 - +40", PISTOL
HENCHMAN = 76, (12000, 15000), (520, 750), 65, 7207, "Light", "+25 +50 +45 +60 +35 +25 +35 - +30", CARBINE
GUARD = 96, (20000, 25000), (620, 950), 75, 9057, "Medium", "+35 +60 +55 +70 +40 +35 +40 - +40", CARBINE
ASSASSIN = 107, (29000, 36000), (670, 1050), 80, 10081, "Medium", "+55 +70 +75 +80 +55 +45 +55 - +45", RIFLE
SUN = {"Thug": ("thug", THUG), "Henchman": ("henchman", HENCHMAN), "Guard": ("guard", GUARD), "Assassin": ("assassin", ASSASSIN)}


def droid(model, name, figures):
    who = one(model, B + name, *figures, reach=10)
    who["more"].pop("creature_humanoid", None)
    return who


PEOPLE = {
    # who has something to say
    "Foreman": person("x", "death_watch_miner", "FOREMAN"),
    "Haldo": one("dressed_crazed_miner", "death_watch_miner", 60, (9000, 11000), (300, 420), 55, 0, "None", "- 0 0 0 0 0 0 - 0", group="Alum Miners", creature_is_aggressive=0),
    "MedicalDroid": person("x", "surgical_droid_21b", "MEDICAL_DROID"),
    "Treadwell": person("x", "wed_treadwell", "TREADWELL"),
    "Technician": person("x", "death_watch_technician", "TECHNICIAN"),
    "Scientist": person("x", "death_watch_scientist", "SCIENTIST"),
    "RebelHerald": person("x", "commoner", "REBEL_HERALD"),
    "Prisoner": person("x", "death_watch_scientist", "PRISONER"),
    "Miner": person("x", "death_watch_miner"),
    "TameDroid": person("x", "r2"),
    # what drives through the bunker: a droid that listens, and one that repairs the ventilation
    "MouseDroid": person("x", "mouse_droid"),
    "RepairDroid": dict(model="object/mobile/shared_wed_treadwell.iff", name="wed_treadwell", talk="", level=60, ham=(40000, 40000), more={"creature_social_group": "Alum Miners", "creature_xp": 0, "armor_rating": "Light"}),
    # those who make the armor out of what they are given
    "ArmorDroid": person("x", "wed_treadwell"),
    "JetpackDroid": person("x", "wed_treadwell"),
    # who has the keys: they look and fight like a wraith (guides); how strong: the same
    "RageonVart": one("dressed_death_watch_silver", B + "dthwatch_silver", 178, (158000, 192000), *WRAITH[2:]),
    "KlinNif": one("dressed_death_watch_silver", B + "dthwatch_silver", 178, (180000, 220000), *WRAITH[2:]),
    "FenriDalso": one("dressed_death_watch_silver", B + "dthwatch_silver", 178, (180000, 220000), *WRAITH[2:]),
    # whom the scripts call
    "Bloodguard": one("dressed_death_watch_red", B + "dthwatch_red", *BLOODGUARD),
    "Ghost": one("dressed_death_watch_grey", B + "dthwatch_grey", *GHOST),
    "Wraith": one("dressed_death_watch_silver", B + "dthwatch_silver", *WRAITH),
    "SuperBattleDroid": droid("death_watch_s_battle_droid", "super_battle_droid", SUPER_BATTLE_DROID),
    "BattleDroid1": droid("death_watch_battle_droid", "battle_droid", BATTLE_DROID),
    "BattleDroid2": droid("death_watch_battle_droid_02", "battle_droid", BATTLE_DROID),
    "BattleDroid3": droid("death_watch_battle_droid_03", "battle_droid", BATTLE_DROID),
    "SuperBattleDroid2": droid("death_watch_s_battle_droid_02", "super_battle_droid", SUPER_BATTLE_DROID),
    "Overlord": one("dressed_death_watch_gold", B + "dthwatch_gold", *OVERLORD, reach=16),
    **{f"Inner{key}": one("dressed_black_sun_" + name, f"{B}blksun_{name}_int", *figures) for key, (name, figures) in SUN.items()},
    "MineRat": one("quenker_hue", "death_watch_quenker", 102, (24000, 30000), (645, 1000), 55, 34900, "Medium", "+100 +80 +35 +35 +55 +35 +55 5 +35", group="Mine Rats", reach=8, spec_atk_1="Intimidation Attack",
                   spec_atk_2="Knockdown Attack"),
    # in the open: only they have the armor and the base of the jetpack
    **{key: one("dressed_black_sun_" + name, f"{B}blksun_{name}", *figures, group="Black Sun", reach=24) for key, (name, figures) in SUN.items()},
}
# The bodies are our choice, where the names don't say it.
for key, model in (("Foreman", "dressed_kobola_miner_human_male_01"), ("Haldo", "dressed_spice_collective_miner_human_male_01"), ("MedicalDroid", "21b_surgical_droid"), ("Treadwell", "wed_treadwell"),
                   ("Technician", "dressed_commoner_artisan_sullustan_male_01"), ("Scientist", "warren_scientist_s01"), ("RebelHerald", "dressed_commoner_tatooine_devaronian_male_03"), ("Prisoner", "warren_research_scientist"),
                   ("Miner", "dressed_kobola_miner_human_male_01"), ("TameDroid", "r2"), ("MouseDroid", "mouse_droid"), ("ArmorDroid", "wed_treadwell"), ("JetpackDroid", "wed_treadwell")):
    PEOPLE[key]["model"] = f"object/mobile/shared_{model}.iff"
PEOPLE["Haldo"]["talk"] = "HALDO"
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(bunker_talks.TALKS)}
KINDS = {"bd": "BattleDroid1 BattleDroid2 BattleDroid3", "sbd": "SuperBattleDroid SuperBattleDroid2", "red": "Bloodguard", "grey": "Ghost", "silver": "Wraith", "overlord": "Overlord", "thug": "InnerThug",
         "henchman": "InnerHenchman", "guard": "InnerGuard", "assassin": "InnerAssassin", "rat": "MineRat",
         "sun": "Thug Henchman Guard Assassin"}

THING, LOOT, TEXTS = "tangible/dungeon/death_watch_bunker/shared_", "tangible/loot/dungeon/death_watch_bunker/shared_", "dungeon/death_watch"
KEPT = {"no_trade": 1}
ITEMS = {
    **{key: (THING + name, name, TEXTS, name + "_d") for key, name in (("KeyA", "passkey_hall"), ("KeyB", "passkey_storage"), ("KeyMine", "passkey_mine"))},
    "Medicine": (THING + "crazed_miner_medicine", "crazed_miner_medicine", TEXTS, "crazed_miner_medicine_d"),
    "Battery": (THING + "drill_battery", "drill_battery", TEXTS, "drill_battery_d"),
    "CleanBattery": (THING + "drill_battery_clean", "drill_battery", TEXTS, "drill_battery_clean_d"),
    "Filter": (THING + "filter", "filter", TEXTS, "filter_d"),
    "GelPacket": (THING + "gel_packet", "gel_packet", TEXTS, "gel_packet_d"),
    "EnhancedFilter": (THING + "enhanced_filter", "enhanced_filter", TEXTS, "enhanced_filter_d"),
    "Alum": (LOOT + "mining_drill_reward", "alum_reward", "item_n", "alum_reward"),
    "BinaryLiquid": (LOOT + "binary_liquid", "binary_liquid", "item_n", "binary_liquid"),
    "Coating": (LOOT + "emulsion_protection", "emulsion_protector", "item_n", "emulsion_protector"),
    "BloodVial": (LOOT + "blood_vial", "blood_vial", "item_n", "blood_vial", KEPT),
    "DuctedFan": (LOOT + "ducted_fan", "jetpack_ducted_fan", "item_n", "jetpack_ducted_fan"),
    "DispersionUnit": (LOOT + "fuel_dispersion_unit", "jetpack_fuel_dispersion_unit", "item_n", "jetpack_fuel_dispersion_unit"),
    "InjectorTank": (LOOT + "fuel_injector_tank", "jetpack_injector_tank", "item_n", "jetpack_injector_tank"),
    "JetpackBase": (LOOT + "jetpack_base", "jetpack_base", "item_n", "jetpack_base"),
    "Stabilizer": (LOOT + "jetpack_stabilizer", "jetpack_stabilizer", "item_n", "jetpack_stabilizer"),
    "ArtCrate": (LOOT + "art_crate", "art_crate", "item_n", "art_crate"),
    "Viewscreen1": (LOOT + "viewscreen_s1", "viewscreen_s1", "item_n", "viewscreen_s1"),
    "Viewscreen2": (LOOT + "viewscreen_s2", "viewscreen_s2", "item_n", "viewscreen_s2"),
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}
# Those that are something else than odds and ends, each like one that is there.
ITEM["MineRebreather"], ITEM["JetpackDeed"] = REBREATHER, DEED = FIRST_ITEM + len(ITEMS), FIRST_ITEM + len(ITEMS) + 1


def typed(template):
    return f"(SELECT MIN(id) FROM item_types WHERE object_string = {q('object/tangible/' + template + '.iff')})"


PIECES = ("helmet", "bracer_l", "bracer_r", "chest_plate", "bicep_l", "bicep_r", "boots", "leggings", "gloves", "belt")
WEAR = "wearables/armor/{0}/shared_armor_{0}_"
SCHEMATIC = "loot/loot_schematic/shared_death_watch_"
POOLS = {
    "watch_stabilizer": [(ITEM["Stabilizer"], 9, 1)], "watch_blood": [(ITEM["BloodVial"], 9, 1)],
    "watch_liquids": [(ITEM["BinaryLiquid"], 9, 1), (ITEM["Coating"], 9, 1)],
    "watch_gel": [(ITEM["GelPacket"], 9, 1)],
    "watch_jetpack": [(ITEM[key], 9, 1) for key in ("DuctedFan", "DispersionUnit", "InjectorTank")],
    "watch_odds": [(ITEM[key], 9, 1) for key in ("ArtCrate", "Viewscreen1", "Viewscreen2")],
    "watch_schematics": [(typed(SCHEMATIC + "pistol_de10_schematic"), 9, 1), (typed(SCHEMATIC + "executioners_hack_schematic"), 9, 1), (typed("loot/dungeon/death_watch_bunker/shared_pistol_de10_barrel"), 13, 2)],
    "watch_rebreather": [(typed("wearables/goggles/shared_rebreather"), 7, 1)],
    "bounty_hunter": [(typed(WEAR.format("bounty_hunter") + piece), 7, 1) for piece in PIECES],
    "jetpack_base": [(ITEM["JetpackBase"], 9, 1)],
}
GUIDE = "players'' guides, December 2004"
OURS = "who: swganh wiki, players'' guides; the chance: our own choice"
RULES = [
    ("watch_stabilizer", B + "dthwatch_gold", 1, 0.2, 2, "Publish 10; players'' guides, December 2004: always, two seen"), ("watch_blood", B + "dthwatch_gold", 1, 0, 1, GUIDE),
    *[("watch_liquids", B + "dthwatch_" + who, 0.01, 0, 1, GUIDE + ": 1 percent") for who in ("gold", "silver", "grey")], ("watch_liquids", B + "dthwatch_red", 0.005, 0, 1, OURS),
    *[("watch_gel", B + "dthwatch_" + who, 0.05, 0, 1, OURS) for who in ("silver", "grey", "red")],
    *[("watch_jetpack", B + "dthwatch_" + who, 0.02, 0, 1, OURS) for who in ("silver", "grey", "red")], ("watch_jetpack", B + "blksun_%_int", 0.01, 0, 1, OURS),
    ("watch_odds", B + "dthwatch_%", 0.05, 0, 1, OURS), ("watch_odds", B + "blksun_%_int", 0.05, 0, 1, OURS),
    ("watch_schematics", B + "blksun_%", 0.01, 0, 1, OURS), ("watch_schematics", B + "dthwatch_silver", 0.01, 0, 1, OURS), ("watch_rebreather", B + "super_battle_droid", 0.02, 0, 1, OURS),
    # "only outside the bunker": theirs is a social group of their own
    ("bounty_hunter", "humanoid", 0.05, 0, 1, OURS, "Black Sun"), ("jetpack_base", "humanoid", 0.002, 0, 1, "game wiki: 1 in 500", "Black Sun"),
]

# Who stands there already, and has had nothing to say. The general in Bestine stands where the guides have the commander.
STANDING = {47513078675: ("BOBA_FETT", ""), 47513075873: ("IMPERIAL_HERALD", "Commander D''krn")}
QUESTS = {"watch_leave": 0, "watch_foreman": 0, "watch_alum": 259200, "watch_blood": 0, "watch_rescue": 0}


def special_items():
    print("-- a rebreather with the new filter in it, and the deed of the jetpack: each as one that is there")
    for new, like, template, name, file, detail, details in ((REBREATHER, "wearables/goggles/shared_rebreather", "", "rebreather", "wearables_name", "enhanced_filter_d", TEXTS),
                                                             (DEED, "deed/vehicle_deed/shared_speederbike_deed", "deed/vehicle_deed/shared_jetpack_deed", "jetpack", "monster_name", "jetpack", "monster_detail")):
        text = q("object/tangible/" + (template or like) + ".iff")
        print(f"""INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT {new}, {text}, {q(name)}, {q(file)}, {q(detail)}, {q(details)}, t.bazaar_category, t.equipSlots, t.equipRestrictions, t.complete, t.b_isSitable, t.container FROM item_types t
   WHERE t.object_string = {q('object/tangible/' + like + '.iff')} AND t.id < {FIRST_ITEM} ORDER BY t.id LIMIT 1;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, {new}, d.attribute_id, IF(a.name = 'original_name', {q('@' + file + ':' + name)}, d.attribute_value), d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = (SELECT MIN(id) FROM item_types WHERE object_string = {q('object/tangible/' + like + '.iff')});
""")


def main():
    if "--names" in sys.argv:
        names("bunker_sql.py", (("People", "Who takes part (non_persistent_npcs).", NPC), ("Things", "Keys, parts and tools (item_types).", ITEM), ("Talks", "Their talks (conversations).", camel(TALK))),
              "Scripts.Quests.Bunker")
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    insert("attributes", "name, internal, attribute_internal_description", [("'watch_battery'", 1, "'The Death Watch bunker: 1, the battery was taken off its dead finder'")])
    item_types(ITEMS, FIRST_ITEM, described=TEXTS)
    attributes("item_family_attribute_defaults", "item_type_id", [(ITEM["Battery"], "watch_battery", 0)], "family_id, attribute_value, attribute_value_max, attribute_order, attribute_type", "9, v.value, '', 6, 0")
    special_items()
    print("-- two lines of the jetpack had no value, and no vehicle could be made of its deed for that alone")
    print("UPDATE vehicle_type_attributes SET attribute_value = '' WHERE attribute_value IS NULL;\n")
    talks(bunker_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the Death Watch bunker", share=False)
    print("-- those who stand there already have something to say now")
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, STANDING))});")
    for i, (_, name) in STANDING.items():
        if name:
            first, last = name.split(" ")
            print(f"UPDATE persistent_npcs SET firstName = '{first}', lastName = '{last}' WHERE id = {i};")
    print()
    attributes("persistent_npc_attributes", "npc_id", [(i, "base_conversation", TALK[talk]) for i, (talk, _) in STANDING.items()], "value, `order`", "v.value, 0")
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST + n, q(name), int(wait > 0), wait) for n, (name, wait) in enumerate(QUESTS.items())],
           "Boba Fett''s word, the foreman''s battery and pumps, his mineral every three days, the blood, the scientist".replace("''", "'"))
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen", [
        (QUEST + 1, 5, 0, "'item'", "''", 9, ITEM["Alum"], 1, 0, 0), (QUEST + 2, 1, 0, "'item'", "''", 9, ITEM["Alum"], 1, 0, 0), (QUEST + 3, 1, 0, "'faction'", "'imperial'", 0, 0, 500, 0, 0),
        (QUEST + 4, 1, 0, "'item'", "''", 9, ITEM["Viewscreen1"], 1, 0, 0), (QUEST + 4, 2, 0, "'faction'", "'rebel'", 0, 0, 500, 0, 0)])
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [(q(pool), kind, family, weight) for pool, items in POOLS.items() for kind, family, weight in items], "what they carry")
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source",
           [(FIRST_RULE + n, q(pool), q(who), first, more, most, "NULL", "NULL", 0, q(group[0] if group else ""), 0, 65535, f"'{source}'") for n, (pool, who, first, more, most, source, *group) in enumerate(RULES)])
    print("-- their plain names: an exceptional piece has one of its own made of it; dealers in arms buy them. The price is our own choice")
    print("INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES")
    named = [(typed(WEAR.format("bounty_hunter") + piece), "Bounty Hunter " + text) for piece, text in zip(PIECES, ("Helmet", "Left Bracer", "Right Bracer", "Chest Plate", "Left Bicep", "Right Bicep", "Boots", "Leggings", "Gloves", "Belt"))]
    named.append(("(SELECT MIN(id) FROM item_types WHERE object_string = 'object/weapon/ranged/pistol/shared_pistol_geonosian_sonic_blaster_loot.iff')", "Geonosian Sonic Blaster"))
    print(",\n".join(f"  ({kind}, 'arms', 175, 1, {q(text)})" for kind, text in named) + ";\n")
    lairs(spots("bunker_places.csv"), NPC, KINDS, ENDOR, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, SECONDS)
    for n, (planet, region) in enumerate((("endor", ENDOR), ("yavin4", YAVIN), ("dathomir", DATHOMIR))):
        lairs([r for r in spots("black_sun_places.csv") if r["place"] == planet], NPC, KINDS, region, FIRST_LAIR + 200 + 20 * n, FIRST_LAIR_ATTRIBUTE + 3000 + 400 * n, 600, each=120)
    zone_script("quests/bunker/bunker.cs", 3, 8)


if __name__ == "__main__":
    main()
