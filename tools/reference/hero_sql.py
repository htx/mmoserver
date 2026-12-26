#!/usr/bin/env python3
"""Writes migration 246, the quest "Hero of Tatooine" (docs/HERO_OF_TATOOINE.md):

    python3 tools/reference/hero_sql.py > mmoserverdb/migrations/246_hero_of_tatooine.sql

What people say is the client's (keys only). The caves' rooms and spots are in hero_caves.csv.
"""

import csv
import math
import os

# Ranges of their own, far from what the database gives by itself.
FIRST_QUEST, FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_EVENT = 201, 13001, 5001, 201, 6001, 101
FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, FIRST_GROUP_ROW = 8001, 120001, 5001
HERMIT = 47513091101
SCRIPTED, SPAWN_REGION, RING = 13, 801, 1135

STF = "conversation/quest_hero_of_tatooine_"
LIAR = "quest/hero_of_tatooine/intellect_liar"

HEAD = """-- The quest "Hero of Tatooine" (docs/HERO_OF_TATOOINE.md), written by tools/reference/hero_sql.py: edit
-- that, not this. The hermit in the Squill Cave, the people, things and places of the four marks, what
-- they say (keys of the client's texts), who lives in the two caves, and the rewards.
-- data/script/quests/hero_of_tatooine.cs does the rest.
--
-- Needs migrations 230, 240 and 245. Safe to run twice; without it there is no such quest.
USE swganh;
"""


def q(text):
    return "'" + str(text).replace("\\", "\\\\").replace("'", "''") + "'"


# What was written, for mmoserverdb/tests/hero_test.py: (table, columns, rows), and (table, its id's column, (id, attribute, value)...).
WRITTEN, ATTRIBUTES = [], []


def insert(table, columns, rows):
    WRITTEN.append((table, columns, rows))
    print(f"INSERT IGNORE INTO {table} ({columns}) VALUES")
    print(",\n".join("  (" + ", ".join(str(v) for v in row) + ")" for row in rows) + ";\n")


# =========================
# the people and the animals
# =========================

POOLS = ("creature_health", "creature_action", "creature_mind", "creature_constitution", "creature_focus", "creature_quickness",
         "creature_stamina", "creature_strength", "creature_willpower")
# experience by level, as the server's other creatures bring
XP = {10: 356, 16: 1355, 18: 1659, 20: 1997, 22: 2370, 24: 2779, 26: 3223, 30: 4169, 34: 5183, 40: 6839, 50: 9955}
CARBINE, PISTOL, RIFLE = ("object/weapon/ranged/carbine/shared_carbine_dh17.iff", "object/weapon/ranged/pistol/shared_pistol_dl44.iff",
                          "object/weapon/ranged/rifle/shared_rifle_t21.iff")
KINDS = {"acid": "elemental_acid", "blast": "blast", "cold": "elemental_cold", "electricity": "elemental_electrical", "energy": "energy",
         "heat": "elemental_heat", "kinetic": "kinetic", "stun": "stun"}


def armor(plain="", special=""):
    out = {}
    for category, text in (("effectiveness", plain), ("special_protection", special)):
        for pair in filter(None, text.split(", ")):
            kind, value = pair.split()
            out[f"cat_armor_{category}.armor_eff_{KINDS[kind]}"] = value
    return out


def person(model, name, conversation=0, **more):
    """Somebody who doesn't fight: health for a stray shot."""
    return (model, "quest_hero_of_tatooine_" + name, 1, (3000, 3000), {**({"base_conversation": conversation} if conversation else {}), **more})


def fighter(model, name, level, ham, damage, hit, group, weapon="", xp=0, **more):
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp or XP[level],
              "creature_social_group": group, "creature_group_assist": 1, "Pack": 1, "creature_is_aggressive": 1}
    if weapon:
        values.update({"creature_weapon": weapon, "creature_damage_max_range": 64 if "/rifle/" in weapon else 50, "creature_humanoid": 1})
    values.update(more)
    return (model, name, level, ham, values)


# In a cave one notices only who comes near, not somebody behind the rock.
CAVE = {"creature_attack_range": 16}


def squill(name, level, ham, damage, hit, special, plain="", protects="", **more):
    qty = {10: 14, 22: 43, 34: 81, 40: 103, 50: 143}[level]
    attacks = {f"spec_atk_{i + 1}": s for i, s in enumerate(special)}
    return fighter("mountain_squill", name, level, ham, damage, hit, "Mountain Squill", **CAVE, **attacks, **armor(plain, protects),
                   res_meat="Carnivore Meat", creature_meat_qty=qty, res_hide="Leathery Hide", creature_hide_qty=qty,
                   res_bone="Animal Bone", creature_bone_qty=qty, **more)


def sennex(name, model, level, ham, damage, weapon):
    return fighter(f"dressed_sennex_pirate_{model:02}", "sennex_" + name, level, ham, damage, 40, "Sennex", weapon, **CAVE, killer=1)


HERMIT_TALK, FARMER_TALK, MOTHER_TALK, HUNTER_TALK, SMUGGLER_TALK, LEADER_TALK, WIFE_TALK, BOX_TALK = range(FIRST_CONVERSATION, FIRST_CONVERSATION + 8)
NPCS = {
    "farmer": person("dressed_quest_farmer", "farmer", FARMER_TALK),
    "mother": person("dressed_quest_farmer_wife", "farmer_wife", MOTHER_TALK),
    "child": person("dressed_quest_farmer_child", "farmer_daughter"),
    "hunter": person("dressed_quest_liar_bh", "liar_bounty_hunter", HUNTER_TALK),
    "smuggler_1": person("dressed_quest_liar_01", "liar_bounty_hunter", SMUGGLER_TALK),
    "smuggler_2": person("dressed_quest_liar_02", "liar_bounty_hunter", SMUGGLER_TALK),
    "captain": person("dressed_criminal_smuggler_human_male_01", "liar_bounty_hunter", SMUGGLER_TALK),
    # 9,100 (a player, 18 September 2004) to 10,000 (a guide); it attacks nobody by itself
    "boar": fighter("zucca_boar", "quest_hero_of_tatooine_ferocious_beast", 40, (9100, 10000), (325, 360), 42, "boar", creature_is_aggressive=0,
                    creature_group_assist=0, Pack=0, creature_is_roaming=1, creature_roaming_delay=30000, creature_roaming_speed="1.0",
                    creature_roaming_max_distance="20.0", res_meat="Herbivore Meat", creature_meat_qty=60, res_hide="Leathery Hide", creature_hide_qty=45,
                    res_bone="Animal Bone", creature_bone_qty=40),
    "leader": fighter("dressed_pirate_leader_of_tatooine", "quest_hero_of_tatooine_pirate_leader", 43, (9600, 11800), (365, 440), 46, "Pirate", RIFLE,
                      xp=4279, killer=1, base_conversation=LEADER_TALK, **armor("acid 30, blast 30", "electricity 40, energy 15, heat 40, kinetic 10")),
    "pirate": fighter("dressed_criminal_pirate_human_male_01", "quest_hero_of_tatooine_pirate", 22, (4500, 5500), (210, 220), 35, "Pirate", CARBINE),
    "wife": person("dressed_farmer_wife_of_tatooine", "wife", WIFE_TALK),
    "husband": person("dressed_farmer_husband_of_tatooine", "husband"),
    "trooper": ("dressed_stormtrooper_m", "stormtrooper", 1, (3000, 3000), {}),
    "prisoner": person("dressed_criminal_pirate_human_male_01", "pirate"),
    # the caves
    "young": squill("young_mountain_squill", 10, (810, 990), (90, 110), 28, [], "blast 10, energy 10, heat 10, kinetic 10"),
    "squill_hunter": squill("mountain_squill_hunter", 22, (5900, 7200), (210, 220), 35, ["Intimidation Attack"], "blast 10, heat 10", "energy 35, kinetic 35", stalking=1),
    "female": squill("female_mountain_squill", 34, (8600, 10500), (305, 320), 40, ["Blind Attack", "Stun Attack"],
                     "acid 20, blast 20, cold 20, electricity 20", "energy 45, kinetic 30"),
    "mountain": squill("mountain_squill", 34, (8700, 10700), (315, 340), 41, ["Blind Attack", "Intimidation Attack"],
                       "acid 30, blast 30, cold 30, electricity 30, energy 30, kinetic 30", stalking=1, Pack=0, creature_group_assist=0),
    "guardian": squill("mountain_squill_guardian", 40, (8900, 10900), (325, 360), 42, ["Intimidation Attack", "Knockdown Attack"],
                       "acid 25, blast 25, cold 25, electricity 25", "energy 60, kinetic 60"),
    "malignant": squill("malignant_squill", 50, (9300, 11300), (420, 550), 50, ["Mild Disease Attack", "Stun Attack"],
                        "acid 5, electricity 5, energy 5, heat 5, kinetic 5, stun 5", "blast 10, cold 100", killer=1, stalking=1),
    "lookout": sennex("lookout", 5, 16, (2700, 3300), (150, 160), PISTOL),
    "warder": sennex("warder", 6, 18, (3600, 4400), (170, 180), CARBINE),
    "slaver": sennex("slaver", 7, 20, (4500, 5500), (190, 200), CARBINE),
    "sennex_hunter": sennex("hunter", 10, 22, (5400, 6600), (210, 220), RIFLE),
    "guard": sennex("guard", 11, 26, (6500, 7900), (240, 250), CARBINE),
    "slavemaster": sennex("slavemaster", 12, 30, (7400, 9000), (280, 290), PISTOL),
    "beetle": ("rock_beetle", "rock_beetle", 13, None, CAVE),
}


def npcs():
    ids = {}
    people, values = [], []
    for i, (key, (model, name, level, ham, more)) in enumerate(NPCS.items()):
        ids[key] = npc = FIRST_NPC + i
        people.append((npc, 8, 1, 1, q(f"object/mobile/shared_{model}.iff"), q(name), q("mob/creature_names"), level, 1, 0, 0, 0, 1))
        if ham:
            mine = {pool: (ham[0] + ham[1]) // 2 for pool in POOLS}
            mine.update({"creature_ham_min": ham[0], "creature_ham_max": ham[1], "creature_is_roaming": 0, "creature_is_aggressive": 0, **more})
            values += [(npc, name_, value) for name_, value in mine.items()]
    print("-- who is there")
    insert("non_persistent_npcs", "id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale", people)
    ATTRIBUTES.append(("non_persistent_npc_attributes", "npc_id", values))
    print("INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n  SELECT v.npc, a.id, v.value, 0 FROM (")
    print("\n    UNION ALL ".join(("    " if n == 0 else "") + (f"SELECT {i} AS npc, {q(a)} AS name, {q(v)} AS value" if n == 0 else f"SELECT {i}, {q(a)}, {q(v)}")
                                for n, (i, a, v) in enumerate(values)))
    print("  ) v INNER JOIN attributes a ON (a.name = v.name);\n")
    beetle = ids["beetle"]
    print("-- the cave's beetles are rock beetles that see no further than its walls")
    print(f"INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n"
          f"  SELECT {beetle}, v.attribute_id, IF(a.name = 'creature_is_aggressive', '1', v.value), v.`order` FROM non_persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id)\n"
          f"   WHERE v.npc_id = 5022\n  UNION ALL SELECT {beetle}, a.id, '{CAVE['creature_attack_range']}', 0 FROM attributes a WHERE a.name = 'creature_attack_range';\n")
    return ids


# =========================
# things
# =========================

ITEMS = {
    "skull": ("object/tangible/loot/quest/hero_of_tatooine/shared_squill_skull.iff", "squill_skull", "item"),
    "explosives": ("object/tangible/item/quest/hero_of_tatooine/shared_explosives.iff", "hero_of_tatooine_explosives", "quest_item"),
    "altruism": ("object/tangible/loot/quest/hero_of_tatooine/shared_mark_altruism.iff", "hero_of_tatooine_mark_altruism", "quest_item"),
    "courage": ("object/tangible/loot/quest/hero_of_tatooine/shared_mark_courage.iff", "hero_of_tatooine_mark_courage", "quest_item"),
    "honor": ("object/tangible/loot/quest/hero_of_tatooine/shared_mark_honor.iff", "hero_of_tatooine_mark_honor", "quest_item"),
    "intellect": ("object/tangible/loot/quest/hero_of_tatooine/shared_mark_intellect.iff", "hero_of_tatooine_mark_intellect", "quest_item"),
}


def items():
    ids = {key: FIRST_ITEM + i for i, key in enumerate(ITEMS)}
    print("-- things: none of them can be given away")
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(ids[k], q(o), q(n), q(f + "_n"), q(n), q(f + "_d"), 8205, "'0'", 0, "'No'", 0, 0) for k, (o, n, f) in ITEMS.items()])
    defaults = [(9, i, "volume", 1, 3) for i in ids.values()]
    defaults += [(family, i, "no_trade", 1, 0) for family, i in [(9, i) for i in ids.values()] + [(7, RING)]]
    defaults += [(7, RING, "counter_uses_remaining", 50, 10), (7, RING, "restore_ready", 0, 0), (7, RING, "no_wear", 1, 0)]
    ATTRIBUTES.append(("item_family_attribute_defaults", "item_type_id", [(i, a, v) for _, i, a, v, _ in defaults]))
    print("INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)")
    print("  SELECT v.family, v.type, a.id, v.value, '', v.place, 0 FROM (\n    " + "\n    UNION ALL ".join(
        f"SELECT {f} AS family, {t} AS type, {q(a)} AS name, {q(v)} AS value, {o} AS place" if n == 0 else f"SELECT {f}, {t}, {q(a)}, {q(v)}, {o}"
        for n, (f, t, a, v, o) in enumerate(defaults)) + "\n  ) v INNER JOIN attributes a ON (a.name = v.name);\n")
    return ids


# =========================
# the talk
# =========================

# What answers do: hero_of_tatooine.cs, Choice.
EVENTS = ["Task", "Skull", "Hero", "Owed", "Pay", "TooPoor", "Rescue", "CaveAgain", "GiveUp", "Follow", "Wait", "Help", "NoHelp", "KnowsIt", "Equipment", "Others",
          "Bye", "Pirates", "Fight", "Watch", "Tell", "Distract", "PrisonersYes", "PrisonersNo"]
E = {name: FIRST_EVENT + i for i, name in enumerate(EVENTS)}


def ask(*pairs):
    return [(key, 0, page) for key, page in pairs]


# conversation: its string file, and pages: key: (text, answers (key, event, page)). The script begins with the pages it knows by number.
def hermit():
    marks = [("s_669b88aa", 0, 17), ("s_50c6e23d", 0, 18), ("s_920f731c", 0, 19), ("s_cb535214", 0, 20), ("s_cbb8634f", 0, 21), ("s_d86dc24", 0, 22)]
    more = ask(("s_503d468c", 23), ("s_d86dc24", 22))
    return {
        1: ("s_48a263f0", ask(("s_1bb7b1eb", 2))),
        2: ("s_b2929fdf", ask(("s_e9bd97f9", 3), ("s_2d0b6a", 4))),
        3: ("s_2a85c56b", ask(("s_2d0b6a", 4))),
        4: ("s_d2a7ff43", ask(("s_f297414", 5))),
        5: ("s_d38cc2cb", ask(("s_8bfb7334", 6), ("s_55937d94", 7))),
        6: ("s_66fbfd08", ask(("s_7abf0913", 8), ("s_8ecd39ce", 9))),
        7: ("s_d22f1e74", []),
        8: ("s_342ec337", ask(("s_66270434", 10), ("s_8ecd39ce", 9))),
        9: ("s_6cd88f7f", ask(("s_7abf0913", 8), ("s_9b634554", 10))),
        10: ("s_96a66dea", ask(("s_9b634554", 11), ("s_da196589", 13))),
        11: ("s_4fcf6919", [("s_d111fbf4", E["Task"], 12), ("s_da196589", 0, 13)]),
        12: ("s_599bebab", []),
        13: ("s_6441a2a6", []),
        14: ("s_2a82993c", [("s_af540d0", E["Skull"], 16), ("s_cc62685c", 0, 15), ("s_da196589", 0, 13)]),
        15: ("s_c6825098", ask(("s_d111fbf4", 12))),
        16: ("s_bbb8e096", marks),
        17: ("s_5e7d1e16", more),
        18: ("s_856de06c", more),
        19: ("s_f9a4e3e3", more),
        20: ("s_96fd32c3", more),
        21: ("s_1f8abb5f", ask(("s_503d468c", 23), ("s_cf3b7067", 22))),
        22: ("s_a5bd2f51", []),
        23: ("s_194db552", marks),
        24: ("s_f013aca1", ask(("s_1bb3475f", 23), ("s_da196589", 13))),
        25: ("s_59283967", [("s_48bfa35f", E["Hero"], 26), ("s_da196589", 0, 13)]),
        26: ("s_579bac17", []),
        27: ("s_ab4620a6", []),
        28: ("s_63076377", [("s_b9b27823", E["Owed"], 29)]),
        29: ("s_db6d4167", []),
        30: ("s_5ff9d2ec", []),
        31: ("s_7adceec5", ask(("s_cfb883ed", 32), ("s_cd2c070a", 32))),
        32: ("s_e0ab34b6", []),
    }


def farmer():
    who, much, where, what, ransom, no = ("s_c6144200", 0, 13), ("s_9930ca3d", 0, 12), ("s_f4a9d6e8", 0, 14), ("s_cf9c96f0", 0, 15), ("s_c1d778b6", 0, 18), ("s_b658a801", 0, 5)
    return {
        1: ("s_7f1f06ba", []),
        2: ("s_ab3e1351", [("s_17089ea4", 0, 3), ("s_7c31a6a3", E["CaveAgain"], 4), ("s_2fdb8fbd", E["GiveUp"], 5)]),
        3: ("s_8c9c92a", []),
        4: ("s_916b0cc0", []),
        5: ("s_cadf41fb", ask(("s_fb52d10a", 6))),
        6: ("s_29e0b99d", []),
        7: ("s_22e3a3", []),
        8: ("s_da11deae", []),
        9: ("s_4de6ecbe", ask(("s_9e0bb613", 10), ("s_ba7f35a5", 10), ("s_cdbae137", 5))),
        10: ("s_91139d19", [("s_28fe80fc", 0, 11), much, ("s_b7068b53", 0, 13), ("s_c4fbf8c5", 0, 14), ("s_ca776e30", 0, 16), ("s_46d3276e", 0, 5)]),
        11: ("s_f26c1a9", [("s_53fb3746", 0, 17), much, who, where, what]),
        12: ("s_bed5a497", [ransom, who, where, what, no]),
        13: ("s_31e2a586", [("s_f7d18c26", 0, 14), ("s_a6faa65a", 0, 12), what, no]),
        14: ("s_b394e1eb", [("s_12d39d30", 0, 13), ("s_a6faa65a", 0, 12), what, no]),
        15: ("s_5a04437", [ransom, ("s_2f051629", 0, 20), ("s_4b28f5f9", 0, 5)]),
        16: ("s_7d7b9050", [much, who, where, what]),
        17: ("s_8e117483", [much, who, where, what]),
        18: ("s_545b2c24", [("s_5cdaed70", E["Pay"], 19), ("s_2e1d6626", E["TooPoor"], 21), ("s_d5adc7c6", 0, 20)]),
        19: ("s_27d7b600", []),
        20: ("s_498b2572", [("s_53686a92", E["Rescue"], 22), ("s_c5196416", 0, 5)]),
        21: ("s_9ead1175", ask(("s_2f051629", 20), ("s_fb52d10a", 6))),
        22: ("s_3abf0d9c", []),
        23: ("s_f4d0be1e", []),
    }


def mother():
    return {
        1: ("s_76752ac6", ask(("s_d28e075c", 2), ("s_9fe4df0a", 3))),
        2: ("s_8892a744", [("s_8beec89f", E["Follow"], 5), ("s_7d25e81f", E["Wait"], 6)]),
        3: ("s_ecd319b", ask(("s_8de4e85c", 2), ("s_9fe4df0a", 4))),
        4: ("s_e72f8b74", ask(("s_8de4e85c", 2))),
        5: ("s_877ce91a", []),
        6: ("s_cd1765f7", []),
        7: ("s_d0294ce0", [("s_5e328776", E["Follow"], 5), ("s_7d25e81f", E["Wait"], 6), ("s_da196589", 0, 9)]),
        8: ("s_76752ac6", []),
        9: ("s_6441a2a6", []),
    }


def hunter():
    trouble, bye = ("s_d3412303", 0, 13), ("s_239b0909", 0, 12)
    return {
        1: ("s_b932a57a", []),
        2: ("s_29ecd548", []),
        3: ("s_faaf7075", [("s_1b0651f8", E["KnowsIt"], 5), ("s_69cdbab1", 0, 4), ("s_5e244342", E["NoHelp"], 6)]),
        4: ("s_cd33dbbc", []),
        5: ("s_fc5b59e0", []),
        6: ("s_86c02324", []),
        7: ("s_df879e", []),
        8: ("s_bd2c41cb", ask(("s_775eed34", 9), ("s_b8f4813d", 10), ("s_12afde00", 11), ("s_3769e5f8", 21))),
        9: ("s_60d63ec8", [trouble, ("s_a49ad86c", 0, 12)]),
        10: ("s_dec94c0f", [trouble, ("s_5fdaa4bb", 0, 12)]),
        11: ("s_7eb6abbe", [trouble, ("s_a49ad86c", 0, 12)]),
        12: ("s_624a9b6f", []),
        13: ("s_250df636", ask(("s_eaa5c299", 14), ("s_df981c5e", 15), ("s_922dd166", 16)) + [bye]),
        14: ("s_b8bf2aa9", ask(("s_df981c5e", 15), ("s_922dd166", 16), ("s_3ece0ca2", 17), ("s_dd6f7e", 12))),
        15: ("s_ffdc10ae", ask(("s_1fa16fd3", 18), ("s_dce437b6", 19)) + [bye]),
        16: ("s_d9ec1dc4", ask(("s_df981c5e", 15), ("s_dce437b6", 19), ("s_402e3e9a", 12))),
        17: ("s_659bb141", ask(("s_dce437b6", 19), ("s_7cf16bce", 20))),
        18: ("s_bebac1d7", ask(("s_dce437b6", 19), ("s_dd6f7e", 12))),
        19: ("s_806d4263", ask(("s_47482ee2", 22), ("s_7cf16bce", 20))),
        20: ("s_54e633f8", []),
        21: ("s_1892fb83", []),
        22: ("s_254a92c6", [("s_369a8bff", E["Help"], 23), ("s_402e3e9a", 0, 12)]),
        23: ("s_44f4df", []),
    }


def leader():
    return {
        1: ("s_7557e310", [("s_446af42e", 0, 2), ("s_48566ef9", 0, 3), ("s_a6c6f57b", E["Fight"], 6)]),
        2: ("s_256d8f99", [("s_d57d668a", E["Pirates"], 4), ("s_abc7e09d", E["Fight"], 7)]),
        3: ("s_4575b29e", [("s_446af42e", 0, 2), ("s_34bde7db", E["Pirates"], 5), ("s_da25a2d9", E["Fight"], 8)]),
        4: ("s_543c2619", []),
        5: ("s_e30e7484", []),
        6: ("s_5a3d905f", []),
        7: ("s_cacfa6a2", []),
        8: ("s_d9706ae2", []),
    }


def wife():
    watch, other = [("s_210b4c5b", E["Watch"], 7), ("s_c5a33502", E["Watch"], 7)], ask(("s_1ecfff90", 8), ("s_e45adc31", 8))
    return {
        1: ("s_b8584429", []),
        2: ("s_c74cdffb", []),
        3: ("s_82bd1b20", ask(("s_84ee73da", 4), ("s_e83ad536", 5), ("s_f6c25472", 6))),
        4: ("s_aebcaa68", watch + other),
        5: ("s_6422820b", []),
        6: ("s_f26b5d58", []),
        7: ("s_83da2e04", []),
        8: ("s_18dbba11", []),
        9: ("s_43f5726a", ask(("s_37c0824f", 10), ("s_e83ad536", 5))),
        10: ("s_50587782", watch + other),
        11: ("s_7ee07d1c", []),
        12: ("s_3220d628", [("s_ea1b59c", E["Tell"], 13), ("s_f74cb815", E["Distract"], 14)]),
        13: ("s_63f6701b", []),
        14: ("s_8ad6289", [("s_abec95a3", E["Distract"], 15)]),
        15: ("s_2622df9f", []),
    }


def box():
    return {
        1: ("s_cf46030c", ask(("s_46ea9e29", 2), ("s_46d11795", 3))),
        2: ("s_83c7eb4e", [("s_d22d9b89", E["PrisonersYes"], 4), ("s_19cc687c", E["PrisonersNo"], 5)]),
        3: ("s_31845b51", []),
        4: ("s_68f8b129", []),
        5: ("s_e601f570", []),
        6: ("s_e606ff8b", ask(("s_46ea9e29", 2), ("s_46d11795", 7))),
        7: ("s_8ce1bb85", []),
    }


def smuggler():
    """Twelve greetings, twelve answers about the equipment, three for each of six about the others, twelve farewells."""
    asks = [("response_0", E["Equipment"], 13), ("response_1", E["Others"], 25), ("response_2", E["Bye"], 43)]
    keys = [f"greeting_{i}" for i in range(12)] + [f"equipment_{i}" for i in range(12)] + [f"others_{i}_{k}" for i in range(6) for k in range(3)]
    pages = {n: (key, asks) for n, key in enumerate(keys, 1)}
    pages.update({43 + i: (f"bye_{i}", []) for i in range(12)})
    return pages


TALKS = [(HERMIT_TALK, "the hermit", STF + "hermit", hermit()), (FARMER_TALK, "the moisture farmer", STF + "farmer", farmer()),
         (MOTHER_TALK, "the farmer's wife", STF + "mother", mother()), (HUNTER_TALK, "the bounty hunter", STF + "bounty_hunter", hunter()),
         (SMUGGLER_TALK, "the smugglers", LIAR, smuggler()), (LEADER_TALK, "the pirate leader", STF + "pirate_leader", leader()),
         (WIFE_TALK, "the rancher's wife", STF + "wife", wife()), (BOX_TALK, "the intercom", STF + "box", box())]


def talk():
    print("-- the talks. Their pages are found by their place: no number may be missing")
    options, batches, rows, known = [], [], [], {}
    for conversation, _, file, pages in TALKS:
        assert sorted(pages) == list(range(1, len(pages) + 1)), conversation
        for number in sorted(pages):
            text, answers = pages[number]
            key = (file, tuple(answers))
            if answers and key not in known:
                known[key] = FIRST_OPTION + len(options)
                for answer, event, page in answers:
                    assert page in pages, (conversation, number, page)
                    options.append((FIRST_OPTION + len(options), "NULL", q(file), q(answer), event, page))
                    batches.append((known[key], options[-1][0]))
            rows.append((conversation, number, "''", q(file), q(text), known[key] if answers else 0, 0))
    insert("conversation_event_types", "id, description", [(number, q("hero of Tatooine: " + name)) for name, number in E.items()])
    insert("conversations", "id, description", [(c, q("Hero of Tatooine: " + who)) for c, who, _, _ in TALKS])
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", options)
    insert("conversation_option_batches", "id, option_id", batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", rows)


def stand():
    print("-- the hermit at the bottom of the Squill Cave (10, -218)")
    facing = math.radians(-30)
    insert("persistent_npcs", "id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale",
           [(HERMIT, 7125586, SCRIPTED, q("object/mobile/shared_dressed_hermit_of_tatooine.iff"), "''", "''", 0, 0, 0, 1, 1, 0, round(math.sin(facing / 2), 4), 0,
             round(math.cos(facing / 2), 4), 36.4, -69.07, -102.1, 8, q("quest_hero_of_tatooine_hermit"), q("mob/creature_names"), 1)])
    print(f"INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)\n  SELECT {HERMIT}, a.id, IF(a.name = 'quest_sign', '1', '{HERMIT_TALK}'), 0"
          " FROM attributes a WHERE a.name IN ('base_conversation', 'quest_sign');\n")


# =========================
# who lives in the caves
# =========================

def caves(ids):
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "hero_caves.csv"), newline="") as f:
        spots = list(csv.DictReader(f))
    print("-- the caves: who stands where is reconstructed")
    groups, templates, lairs, values = {}, [], [], []
    for n, spot in enumerate(spots):
        lair, kinds = FIRST_LAIR + n, spot["who"].split()
        group = groups.setdefault(spot["who"], FIRST_LAIR + len(groups))
        x, y, z = (float(spot[k]) for k in "xyz")
        # beside each other, and each of them one of the kinds
        places = [f"{x + (i - (len(kinds) - 1) / 2) * 1.8:.1f},{y:.1f},{z:.1f}" for i in range(int(spot["size"]))]
        templates.append((lair, q("object/tangible/lair/base/shared_objective_banner_generic_1.iff"), q("global_outlaw_neutral_none"), q("lair_n"), "''", "''"))
        lairs.append((lair, SPAWN_REGION, 9, 1, lair, group, 1, x, y, z, 1, 0))
        seconds = int(spot["seconds"])
        for name, value in (("lair_cell", spot["cell"]), ("lair_fix_position", 1), ("lair_invisible", 1), ("lair_wave_size", spot["size"]), ("lair_passive_waves", 3),
                            ("lair_respawn_delay", seconds * 1000), ("lair_creatures_max_spawn_distance", 0), ("lair_creatures_respawn_delay", seconds * 1000),
                            ("lair_slot_positions", ";".join(places)), ("creature_xp", 0), ("creature_health", 1000), ("creature_strength", 1000), ("creature_constitution", 1000),
                            *([("lair_replaces_at_once", 1)] if spot["cave"] == "sennex" else [])):
            values.append((FIRST_LAIR_ATTRIBUTE + len(values), lair, name, value))
    rows = [(group, ids[kind]) for who, group in groups.items() for kind in dict.fromkeys(who.split())]
    print("-- the old keys of these tables point to tables that nothing fills any more")
    print("SET @hero_checks = @@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS = 0;\n")
    insert("creature_groups", "id, creature_group_id, creature_id", [(FIRST_GROUP_ROW + i, *row) for i, row in enumerate(rows)])
    insert("lair_templates", "id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file", templates)
    insert("lairs", "id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W", lairs)
    ATTRIBUTES.append(("lair_attributes", "lair_id", [(l, a, v) for _, l, a, v in values]))
    print("INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`)\n  SELECT v.id, v.lair, a.id, v.value, 0 FROM (")
    print("    " + "\n    UNION ALL ".join(f"SELECT {i} AS id, {l} AS lair, {q(a)} AS name, {q(v)} AS value" if n == 0 else f"SELECT {i}, {l}, {q(a)}, {q(v)}"
                                          for n, (i, l, a, v) in enumerate(values)))
    print("  ) v INNER JOIN attributes a ON (a.name = v.name);\n")
    print("SET FOREIGN_KEY_CHECKS = @hero_checks;\n")


# =========================
# the quests, and who wanders about
# =========================

QUESTS = {"hermit": "poi_heromark", "altruism": "poi_factoryliberation", "intellect": "poi_twoliars", "courage": "poi_rabidbeast", "honor": "poi_prisonbreak"}
# The step at which the thing is still owed (the badge is paid with the step before).
OWED = {"hermit": 3, "altruism": 2, "intellect": 2, "courage": 2, "honor": 3}

# Where players of 2004 and 2005 met them (docs/HERO_OF_TATOOINE.md, "Sources").
PLACES = {
    "farmer": "-483 2355, -495 4540, -1080 -2803, 729 -1695, 820 1925, 997 1830, 1003 1240, 1244 1406, 1525 1210, 1839 966, 2123 1291, 2141 691, 2168 1293, 2371 1072, 2437 1421, "
              "2439 1294, 2470 1394, 2478 687, 2488 1676, 2494 1714, 2511 1357, 2545 1741, 2555 1174, 2560 1324, 2570 1164, 2778 1507, 2847 1290, 3196 1272, 3303 1107, 3640 -44, "
              "4352 -3642, 4549 -275, 5100 800, 5377 -524, 5838 -1199, 5878 -853",
    "smugglers": "58 -5373, -1364 -3641, 3483 -4644, 1544 3123, -2892 2200, 3795 2388, -5120 -6580",
    "boar": "-860 5090, -140 4734, -159 5040, -500 4600, -581 4982, -695 4506, -730 5160, -861 4557, -883 5341, -1059 4984, -1264 5379, 16 4068, 197 5428, -880 5488, -994 5400, -536 4844, "
            "-958 4664, -886 5359, -1023 5214, -318 4477, -443 4970, -1183 4647, -575 4985, -1618 5272, -97 5025, -471 4715, -991 5887, -998 5240, -533 4314, -1131 6185",
    "pirates": "1082 -6247, 2587 -5134, 2749 -5156, 4091 -4310, 4531 -3910, 4650 -3860, 4835 -4845, 5513 -5362, 5680 -4131, 5727 -5483, 5800 -4792, 5946 -5233, 5966 -5224, 6192 -4235, "
               "6390 -5220, 6453 -4346, 6355 -5110, 5064 -4558, 6540 -5372, 4467 -5192, 5267 -4349, 6377 -4623, 5912 -5135, 4704 -4399, 4612 -3969, 4614 -4978, 6337 -5325, 4373 -3956, "
               "5930 -5933, 6144 -4800",
}


def quests(things):
    print("-- the hermit's quest and the four marks: each can be done before or after his, in any order")
    insert("quest_definitions", "quest_id, name", [(FIRST_QUEST + i, q("hero_" + name)) for i, name in enumerate(QUESTS)])
    rewards = []
    for i, (name, badge) in enumerate(QUESTS.items()):
        rewards.append((FIRST_QUEST + i, OWED[name] - 1, 0, "'badge'", q(badge), 0, 0, 1))
        rewards.append((FIRST_QUEST + i, OWED[name], 0, "'item'", "''", *((7, RING) if name == "hermit" else (9, things[name])), 1))
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount", rewards)

    print("""-- Who is met somewhere on the planet, at one place at a time: how long they stay, and how long it takes until they
-- are somewhere else. Players of 2004 looked for days; the times are our own choice, a server sets them here.
CREATE TABLE IF NOT EXISTS quest_wanderers (
  name VARCHAR(32) NOT NULL PRIMARY KEY,
  planet_id INT(10) UNSIGNED NOT NULL,
  stays_seconds INT(10) UNSIGNED NOT NULL COMMENT 'longer if somebody is busy with them',
  next_from_seconds INT(10) UNSIGNED NOT NULL COMMENT 'after they have gone: at least so long',
  next_to_seconds INT(10) UNSIGNED NOT NULL COMMENT '... and at most'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS quest_wanderer_places (
  name VARCHAR(32) NOT NULL COMMENT 'quest_wanderers',
  x FLOAT NOT NULL,
  z FLOAT NOT NULL,
  PRIMARY KEY (name, x, z)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
""")
    insert("quest_wanderers", "name, planet_id, stays_seconds, next_from_seconds, next_to_seconds", [(q("hero_" + name), 8, 2700, 600, 1200) for name in PLACES])
    insert("quest_wanderer_places", "name, x, z", [(q("hero_" + name), *place.split()) for name, places in PLACES.items() for place in places.split(", ")])
    print("INSERT INTO config_zone_scripts (planet_id, file, priority)\n  SELECT 8, 'script/quests/hero_of_tatooine.cs', 0 FROM DUAL"
          " WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE planet_id = 8 AND file = 'script/quests/hero_of_tatooine.cs');")


def main():
    print(HEAD)
    print("""INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('no_trade', 1, 'It can''t be given away: not traded or sold, and nobody else takes it out of a bag or house'),
  ('no_trade_owner', 1, 'Whose it is (character id), for what can''t be given away: set when he moves it first'),
  ('no_wear', 1, 'Clothes and jewelry that last for ever: no wear from dying, nothing to insure'),
  ('lair_replaces_at_once', 1, 'A lair''s creature is replaced as soon as it dies, not when its corpse has gone'),
  ('restore_ready', 1, 'The Mark of the Hero: before this time (seconds since 1970) it restores nobody');
""")
    ids = npcs()
    things = items()
    talk()
    stand()
    caves(ids)
    quests(things)


if __name__ == "__main__":
    main()
