#!/usr/bin/env python3
"""Writes migration 403, the twelve quests on the ground that the client's own journal has (docs/JOURNAL_QUESTS.md), and the numbers that their scripts know people, things and talks by:

    python3 tools/reference/journal_sql.py > mmoserverdb/migrations/403_journal_quests.sql
    python3 tools/reference/journal_sql.py --names > data/script/quests/journal/names.cs

From the client (datatables/questlist and questtask, patch 14): every task, whom and how many to kill, where to go, the credits, standing, experience and things. What people say: journal_talks.py. Where the
givers and the camps are: the game's wiki, and those who stood there already in the base data. What isn't in any of them is marked below.
"""
import sys

import caves_sql
import journal_talks
from rooms_sql import item_types, lairs, zone_script
from village_sql import CARBINE, PISTOL, attributes, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, FIRST_QUEST = 25771, 10101, 3101, 461001, 315001, 32001, 231001, 13001
SCRIPTED = 13

HEAD = """-- Twelve quests on the ground that the client's journal has (docs/JOURNAL_QUESTS.md), written by tools/reference/journal_sql.py: edit that, not this.
-- Who gives them and who else speaks, what they say (keys of the client's texts), the camps, what is paid, and their three missions in space.
-- data/script/quests/journal does the rest.
--
-- Needs migrations 338, 360 and 401. Safe to run twice; without it their people have nothing to say.
USE swganh;
"""


def mercenary(side):
    """Those who are after a defector: what they are worth is our own choice, as other mercenaries."""
    return dict(model="mercenary_weak_hum_m", name="mercenary_hireling", talk="", level=12, ham=(1200, 1400), more={
        "creature_damage_min": 130, "creature_damage_max": 140, "creature_tohit": 30, "creature_xp": 747, "creature_social_group": f"hirelings {side}", "creature_group_assist": 1, "Pack": 1,
        "creature_is_aggressive": 1, "creature_weapon": CARBINE if side == "imperial" else PISTOL, "creature_humanoid": 1, "creature_damage_max_range": 50, "killer": 0})


PEOPLE = {
    "Veega": person("rebel_first_lieutenant_bothan_male_01", "rebel_first_lieutenant", "VEEGA"),
    "Jevan": person("imperial_officer_m_4", "imperial_army_captain", "JEVAN"),
    "Vang": person("medic_trainer_02", "commoner", "VANG"),
    "Kaila": person("commoner_naboo_human_female_04", "commoner", "KAILA"),
    "Tovar": person("warren_scientist_s01", "scientist", "TOVAR"),
    "Jaek": person("imperial_officer_m_2", "imperial_army_captain", "JAEK"),
    "Allard": person("imperial_officer_m_5", "imperial_army_captain", "ALLARD"),
    "Teslo": person("rebel_brigadier_general_bith_male", "rebel_colonel", "TESLO"),
    "ImperialDefector": person("stranded_imperial_officer", "commoner", "IMPERIAL_DEFECTOR"),
    "RebelDefector": person("rebel_lieutenant_colonel_human_male_01", "commoner", "REBEL_DEFECTOR"),
    "Risha": person("commoner_naboo_human_female_05", "scientist", "RISHA"),
    "Valance": person("noble_fat_human_male_01", "commoner", "VALANCE"),
    "HirelingOfTheEmpire": mercenary("imperial"),
    "HirelingOfTheRebels": mercenary("rebel"),
}
PEOPLE["Tovar"]["model"] = "object/mobile/shared_warren_scientist_s01.iff"
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(journal_talks.TALKS)}

# They are in the world already (persistent_npcs) and have had nothing to say.
STANDING = {47513075773: "GERAK", 47513079875: "CETH", 47513080795: "TYLA", 47513081889: "DROID", 47513082057: "SELAN", 47513084845: "AMARENT", 47513085079: "ACUN", 47513085203: "JOM"}
WITH_SIGN = ("GERAK", "CETH", "TYLA", "DROID", "ACUN", "JOM")

SYREN = "tangible/mission/quest_item/shared_syren"
ITEMS = {
    "LockedDatapad": (SYREN + "1_locked_data", "syren1_locked_datapad", "item_n", "syren1_locked_datapad"), "SpiceSample": (SYREN + "1_spice", "syren1_spice_sample", "item_n", "syren1_spice_sample"),
    "Warning": (SYREN + "1_warning", "syren1_warning", "item_n", "syren1_warning"), "BlackSunDatapad": (SYREN + "2_blacksun_base", "syren2_datapad", "item_n", "syren2_datapad"),
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}


def thing(path):
    return f"(SELECT MIN(id) FROM item_types WHERE object_string = 'object/{path}.iff')"


def bank(amount):
    return ("'bank'", "''", 0, 0, amount)


def faction(name, amount):
    return ("'faction'", q(name), 0, 0, amount)


SCHEMATIC = "tangible/loot/loot_schematic/shared_{}_schematic"
# What is given where the client has only "take this": our own choice. A schematic that nobody else has; stimpacks; a camp for the road.
SCREEN, STIMPACK, CAMP = ("'item'", "''", 9, thing(SCHEMATIC.format("diagnostic_screen")), 1), ("'item'", "''", 22, 1770, 3), ("'item'", "''", 25, 1972, 1)
SHISA = ("'item'", "''", 9, thing(SCHEMATIC.format("shisa")), 1)

# name: (the client's journal entry, again after so many seconds or None, {step: what leaving it pays}). Only what a hunt pays by itself has a quest of its own, which the journal doesn't show.
DEFECTOR, ENOUGH, HUNTS = 0, 3600, {}
SAFETY = {1: [bank(250)]}
QUESTS = {
    "lf_safety1": (1, None, {1: [bank(250)]}), "lf_safety2": (1, None, {1: [bank(250)]}), "lf_safety3": (1, None, {1: [bank(500)]}), "lf_safety4": (1, None, {1: [bank(500)]}),
    "lf_safety5": (1, None, {1: [bank(2000)], 2: [CAMP]}),
    "lf_deadmite": (1, None, {3: [(*SCREEN, 1, 1), (*STIMPACK, 1, 1)]}),
    "lf_deadmite_queen": (0, None, {1: [bank(2000)]}), "lf_deadmite_soldier": (0, None, {1: [bank(2000)]}), "lf_deadmite_giant": (0, None, {1: [bank(1500)]}),
    "lf_deadmite_worker": (0, None, {1: [bank(1200)]}), "lf_deadmite_hatchling": (0, None, {1: [bank(1000)]}),
    "c_darndroid1": (1, None, {5: [("'experience'", "'combat_general'", 0, 0, 1000), faction("townsperson", 50), bank(3000), ("'item'", "''", 9, thing("tangible/loot/collectible/collectible_parts/shared_blue_rug_adhesive"), 1)]}),
    "c_darndroid2": (1, None, {5: [("'experience'", "'combat_general'", 0, 0, 1000), faction("townsperson", 50), bank(1000), ("'item'", "''", 9, thing(SCHEMATIC.format("droid_head")), 1)]}),
    "c_darndroid2_minion": (0, None, {1: [bank(2000)]}), "c_darndroid2_smugglers": (0, None, {1: [bank(1500)]}), "c_darndroid2_initiates": (0, None, {1: [bank(1000)]}),
    "c_impdefector": (1, DEFECTOR, {3: [bank(5000), faction("rebel", 100), faction("imperial", -100)]}),
    "c_rebdefector": (1, DEFECTOR, {3: [bank(5000), faction("imperial", 100), faction("rebel", -100)]}),
    "c_sink_imp": (1, ENOUGH, {2: [bank(1000), faction("imperial", 25)], 4: [bank(5000), faction("imperial", 100)]}),
    "c_sink_reb": (1, ENOUGH, {2: [bank(1000), faction("rebel", 25)], 4: [bank(5000), faction("rebel", 100)]}),
    **{f"c_story1_1_{side}": (1, None, {}) for side in ("neu", "imp", "reb")},
    "c_story1_2_neu": (1, None, {4: [bank(5000), SHISA]}), "c_story1_2_imp": (1, None, {4: [faction("imperial", 100), bank(5000), SHISA]}),
    "c_story1_2_reb": (1, None, {4: [faction("rebel", 100), bank(5000), SHISA]}),
}
QUEST = {name: FIRST_QUEST + n for n, name in enumerate(QUESTS)}

# In space, each the client's: who flies there and how many, as far as the texts and the game's wiki say; where is our own choice, like the points of the pilots' missions.
WORDS = "quest_update failed_escape* arrival_phase_1* arrival_phase_2* assassinate_success* escort_remaining escort_wiped_out"
SPACE = {
    "c_darndroidspace": [("target", "l_blacksun_transport_tier3", 1), ("guard", "blacksun_fighter_s01_tier1", 3), ("guard", "blacksun_bomber_s01_tier1", 2)],
    "c_sink_imp_space": [("target", "binayre_black_jack_tier2", 1), ("guard", "binayre_raider_tier1", 4)],
    "c_sink_reb_space": [("target", "l_hidden_daggers_killer_tier2", 1), ("guard", "hidden_daggers_enforcer_tier1", 3)],
}
POINTS = [(2960, -2360, -3120), (2500, -1970, -670), (4100, -2020, 1380), (5900, -3830, 2170), (5200, -2580, 3960)]
# The Binayre's ships: as others of the same type, with names of their own (string/en/space/ship_names).
SHIPS = {"binayre_black_jack_tier2": ("l_hidden_daggers_killer_tier2", "binyare_black_jack"), "binayre_raider_tier1": ("bestine_pirate_tier1", "binyare_raider_rookie")}

# The camps that the quests send one to: region, place, and who is there, one or more groups. The places are the client's or the wiki's, except the brigands' second and third: our own choice.
TATOOINE, CORELLIA, TALUS = 801, 802, 809
KINDS = {"brigand": "19511", "leader": "19513", "initiate": "19504", "smuggler": "19505", "minion": "SunMinion", "scalawag": "7803", "hooligan": "7802", "ruffian": "11608", "cutthroat": "10231", "killer": "10232",
         "slayer": "10233"}
CAMPS = [
    (TATOOINE, (1145, -3920), ["brigand brigand brigand brigand"]),
    (TATOOINE, (1620, -4240), ["brigand brigand brigand brigand", "brigand brigand brigand brigand"]),
    (TATOOINE, (2090, -3650), ["leader", "brigand brigand"]),
    (TALUS, (-2375, 2050), ["initiate initiate initiate", "smuggler smuggler", "minion"]),
    (TALUS, (5385, 5655), ["initiate initiate initiate initiate", "initiate initiate initiate initiate", "smuggler smuggler smuggler", "smuggler smuggler", "minion"]),
    (TALUS, (-1622, 618), ["scalawag scalawag scalawag hooligan", "scalawag hooligan hooligan", "ruffian ruffian scalawag"]),
    (CORELLIA, (-4737, -1519), ["cutthroat cutthroat cutthroat cutthroat", "killer killer cutthroat", "slayer killer killer"]),
]


def camps():
    """Each group a lair of its own round the place, twelve metres apart."""
    npc = {**caves_sql.NPC, **{number: int(number) for number in KINDS.values() if number.isdigit()}}
    lair, line = FIRST_LAIR, FIRST_LAIR_ATTRIBUTE
    around = [(0, 0), (12, 6), (-10, 9), (4, -13), (-12, -7)]
    for region in dict.fromkeys(region for region, _, _ in CAMPS):
        rows = []
        for _, (x, z), groups in [c for c in CAMPS if c[0] == region]:
            for (dx, dz), who in zip(around, groups):
                rows.append({"cell": "0", "who": who, "spots": ";".join([f"{x + dx} 0 {z + dz}"] * len(who.split()))})
        line = lairs(rows, npc, KINDS, region, lair, line, 180, 60)
        lair += len(rows)
    return lair - FIRST_LAIR


def quests():
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds, journal_list", [(QUEST[name], q(name), int(again is not None), again or 0, q(f"quest/{name}") if shown else "NULL")
                                                                                         for name, (shown, again, _) in QUESTS.items()], "the quests and what they pay")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen",
           [(QUEST[name], step, place, *(pay if len(pay) == 7 else (*pay, 0, 0))) for name, (_, _, pays) in QUESTS.items() for step, all_ in pays.items() for place, pay in enumerate(all_)])
    first = max(QUEST.values()) + 1
    kind = "spacequest/assassinate/"
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds, journal_list", [(first + n, q(kind + name), 1, 0, q(kind + name)) for n, name in enumerate(SPACE)], "in space")
    insert("space_missions", "mission, kind, zone, next, again, goal, attackers, pause_seconds, prey, words, cargo, seconds, to_zone, pay, waves",
           [(q(kind + name), "'assassinate'", "'space_corellia'", "''", "''", 1, 2, 30, "''", q(WORDS), "''", 0, "''", 0, 0) for name in SPACE])
    insert("space_mission_points", "mission, number, x, y, z", [(q(kind + name), n, x + 300 * k, y, z - 400 * k) for k, name in enumerate(SPACE) for n, (x, y, z) in enumerate(POINTS, 1)])
    insert("space_mission_ships", "mission, wave, role, kit, ships", [(q(kind + name), 1, q(role), q(kit), count) for name, ships in SPACE.items() for role, kit, count in ships])


def ships():
    print("-- the Binayre's ships, as others of their type")
    for kit, (like, name) in SHIPS.items():
        for table in ("ship_kits", "ship_kit_parts", "space_npcs"):
            print(f"CREATE TEMPORARY TABLE as_others SELECT * FROM {table} WHERE kit = {q(like)};\nUPDATE as_others SET kit = {q(kit)};")
            if table == "ship_kits":
                print(f"UPDATE as_others SET name_key = {q(name)};")
            print(f"INSERT IGNORE INTO {table} SELECT * FROM as_others;\nDROP TEMPORARY TABLE as_others;")
    print()


def main():
    if "--names" in sys.argv:
        names("journal_sql.py", (("People", "Who takes part (non_persistent_npcs).", {**NPC, "BlackSunMinion": caves_sql.NPC["SunMinion"]}), ("Things", "What one finds (item_types).", ITEM), ("Talks", "Their talks (conversations).", camel(TALK)),
                                 ("Say", "What the answers do (tools/reference/journal_talks.py).", {name: 300 + n for name, n in journal_talks.NUMBER.items()})), "Scripts.Quests.Journal")
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    item_types(ITEMS, FIRST_ITEM)
    talks(journal_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the journal", share=False)
    print("-- those who stand there already have something to say now")
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, STANDING))});\n")
    print(f"DELETE v FROM persistent_npc_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'no_chat') WHERE v.npc_id IN ({', '.join(map(str, STANDING))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(i, a, v) for i, talk in STANDING.items() for a, v in (("base_conversation", TALK[talk]), *([("quest_sign", 1)] if talk in WITH_SIGN else []))],
               "value, `order`", "v.value, 0")
    ships()
    quests()
    camps()
    zone_script("quests/journal/journal.cs", *range(10))


if __name__ == "__main__":
    main()
