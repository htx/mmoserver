#!/usr/bin/env python3
"""Writes migration 378, the Warren on Dantooine (docs/WARREN.md), and the numbers that its scripts know people, things and talks by:

    python3 tools/reference/warren_sql.py > mmoserverdb/migrations/378_warren.sql
    python3 tools/reference/warren_sql.py --names > data/script/quests/warren/names.cs

What people say is the client's (keys only, warren_talks.py). Who stands where: warren_places.csv.
"""
import sys

import warren_talks
from rooms_sql import item_types, lairs, spots, zone_script
from village_sql import CARBINE, PISTOL, RIFLE, SWORD, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, QUEST = 25251, 9711, 2911, 307001, 307001, 30301, 206501, 12842
DANTOOINE, SECONDS = 803, 600
DROID_GUN = "object/weapon/ranged/droid/shared_droid_droideka_ranged.iff"
E11 = "object/weapon/ranged/carbine/shared_carbine_e11.iff"

HEAD = """-- The Warren on Dantooine (docs/WARREN.md), written by tools/reference/warren_sql.py: edit that, not this. What its people say (keys of the
-- client's texts), its keys, disks and rods, who has brought the letter and the evidence, and who is in its rooms.
-- data/script/quests/warren does the rest.
--
-- Needs migrations 230, 240 and 367. Safe to run twice; without it the Warren is empty and stands open.
USE swganh;
"""

# By level what the server's other people and animals of the 2004 guide have: points, damage, how often it hits, experience.
LEVELS = {9: ((680, 830), (80, 90), 27, 292), 10: ((810, 990), (90, 110), 28, 292), 12: ((1200, 1450), (130, 140), 30, 430), 14: ((1900, 2300), (140, 150), 31, 750),
          16: ((2700, 3300), (150, 160), 32, 1102), 18: ((3600, 4400), (170, 180), 33, 1400), 20: ((4500, 5500), (190, 200), 35, 1700), 22: ((5400, 6600), (210, 220), 35, 2006),
          24: ((5900, 7200), (225, 235), 36, 2400), 26: ((6500, 7900), (240, 250), 37, 2730), 30: ((7400, 9000), (280, 290), 39, 3400), 45: ((9200, 11200), (380, 460), 47, 6500),
          50: ((18000, 22000), (420, 550), 50, 9955)}


def one(model, name, level, group, weapon="", aggressive=1, armor=0, **more):
    ham, damage, hit, xp = LEVELS[level]
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_social_group": "Warren " + group,
              "creature_group_assist": 1, "Pack": 1, "creature_is_aggressive": aggressive, "killer": aggressive, "creature_attack_range": 16}
    if armor:
        values.update({f"cat_armor_effectiveness.armor_eff_{kind}": armor for kind in ("blast", "energy", "kinetic", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical")})
    if weapon:
        values.update({"creature_weapon": weapon, "creature_humanoid": 1, "creature_damage_max_range": {CARBINE: 50, E11: 50, PISTOL: 50, RIFLE: 64, DROID_GUN: 50}.get(weapon, 5)})
    return dict(model=f"object/mobile/shared_{model}.iff", name=name, talk="", level=level, ham=ham, more={**values, **more})


W = "warren_"
PEOPLE = {
    "Escapee": person("x", W + "escapee", "ESCAPEE"),
    "Worker": person("x", W + "imperial_worker", "WORKER"),
    "Loyalist": person("x", W + "teraud_loyalist", "LOYALIST"),
    "Researcher": person("x", W + "scientist", "RESEARCHER"),
    "Mirla": person("x", W + "imperial_worker", "MIRLA"),
    "Heff": person("x", W + "imperial_officer", "HEFF"),
    "Talker1": person("x", W + "imperial_worker"),
    "Talker2": person("x", W + "imperial_worker"),
    # whom the scripts put there
    "Jerrd": one(W + "jerrd_sonclim", W + "teraud_loyalist", 26, "Teraud Loyalist", CARBINE, aggressive=0),
    "Knag": one(W + "knag_garhun", W + "scientist", 30, "Teraud Loyalist", PISTOL, armor=20),
    "Sentry": one(W + "stormtrooper", W + "stormtrooper", 24, "Imperial", E11, armor=15),
    "Teraud": one(W + "bors_teraud", W + "bors_teraud", 50, "Teraud Loyalist", RIFLE, armor=30),
    "Debris": dict(model="object/tangible/newbie_tutorial/shared_debris.iff", name="newbie_tutorial_debris", file="container_name", talk="", level=1, family=7, ham=(2000, 2000),
                   more={"creature_xp": 0, "armor_rating": "None", "creature_constitution": 0, "creature_strength": 0}),
    # those of whom there are many
    "Huurton1": one("huurton_hue", W + "huurton_hostile", 12, "Escaped Animals"),
    "Huurton2": one("huurton_hue", W + "huurton_fierce", 14, "Escaped Animals"),
    "Huurton3": one("huurton_hue", W + "huurton_savage", 16, "Escaped Animals"),
    "Crazed1": one(W + "imperial_worker_s03", W + "imperial_worker", 10, "Imperial Workers", SWORD),
    "Crazed2": one(W + "imperial_worker_s02", W + "imperial_worker", 10, "Imperial Workers", SWORD),
    "Crazed3": one(W + "imperial_worker_s05", W + "imperial_worker", 10, "Imperial Workers", PISTOL),
    "Irradiated1": one(W + "irradiated_worker_s01", W + "irradiated_worker", 10, "Imperial Workers", SWORD),
    "Irradiated2": one(W + "irradiated_worker_s02", W + "irradiated_worker", 10, "Imperial Workers", SWORD),
    "Irradiated3": one(W + "irradiated_worker_s03", W + "irradiated_worker", 10, "Imperial Workers", PISTOL),
    "Scientist1": one(W + "scientist_s01", W + "scientist", 10, "Scientists", aggressive=0),
    "Scientist2": one(W + "scientist_s02", W + "scientist", 10, "Scientists", aggressive=0),
    "Scientist3": one(W + "insane_comp_sci", W + "insane_comp_sci", 10, "Scientists", aggressive=0),
    "SliceHound": one("corellian_slice_hound_hue", W + "slicehound", 9, "Escaped Animals"),
    "TuskCat": one("tusk_cat", W + "tuskcat", 16, "Escaped Animals"),
    "DuneLizard": one("dune_lizard", W + "dunelizard", 16, "Escaped Animals"),
    "SludgePanther": one("minor_sludge_panther", W + "sludgepanther", 18, "Escaped Animals"),
    "Thune": one("thune", W + "thune", 14, "Escaped Animals"),
    "Bol": one("bol", W + "bol", 18, "Escaped Animals"),
    "CyborgHuurton": one(W + "cyborg_huurton", W + "cyborg_huurton", 20, "Cyborgs", armor=10),
    "CyborgHound": one(W + "cyborg_slicehound", W + "cyborg_slicehound", 18, "Cyborgs", armor=10),
    "CyborgCat": one(W + "cyborg_tuskcat", W + "cyborg_tuskcat", 22, "Cyborgs", armor=10),
    "CyborgLizard": one(W + "cyborg_dunelizard", W + "cyborg_dunelizard", 22, "Cyborgs", armor=10),
    "CyborgBol": one(W + "cyborg_bol", W + "cyborg_bol", 26, "Cyborgs", armor=10),
    "Loyalist1": one(W + "teraud_loyalist_s01", W + "teraud_loyalist", 20, "Teraud Loyalist", CARBINE),
    "Loyalist2": one(W + "teraud_loyalist_s02", W + "teraud_loyalist", 20, "Teraud Loyalist", RIFLE),
    "Loyalist3": one(W + "teraud_loyalist_s03", W + "teraud_loyalist", 20, "Teraud Loyalist", PISTOL),
    "Cyborg1": one(W + "teraud_loyalist_cyborg_s01", W + "teraud_loyalist_cyborg", 24, "Teraud Loyalist", CARBINE, armor=15),
    "Cyborg2": one(W + "teraud_loyalist_cyborg_s02", W + "teraud_loyalist_cyborg", 24, "Teraud Loyalist", SWORD, armor=15),
    "Cyborg3": one(W + "teraud_loyalist_cyborg_s03", W + "teraud_loyalist_cyborg", 24, "Teraud Loyalist", RIFLE, armor=15),
    "Commander": one(W + "loyalist_commander", W + "teraud_loyalist_commander", 30, "Teraud Loyalist", RIFLE, armor=20),
    "Droideka": one(W + "droideka_loyalist", W + "droideka_loyalist", 30, "Teraud Loyalist", DROID_GUN, armor=25),
    "Spider": one(W + "dim_u_loyalist", W + "bomarr_loyalist", 30, "Teraud Loyalist", DROID_GUN, armor=20),
    "Trooper": one(W + "stormtrooper", W + "stormtrooper", 22, "Imperial", E11, armor=15),
    "Officer1": one(W + "imperial_officer_s01", W + "imperial_officer", 20, "Imperial", PISTOL),
    "Officer2": one(W + "imperial_officer_s02", W + "imperial_officer", 20, "Imperial", PISTOL),
    "Rogue1": one(W + "agro_droid_s01", W + "agro_droid_s01", 18, "Droids", DROID_GUN, armor=10),
    "Rogue2": one(W + "agro_droid_s02", W + "agro_droid_s02", 18, "Droids", DROID_GUN, armor=10),
    "Rogue3": one(W + "agro_droid_s03", W + "agro_droid_s03", 18, "Droids", DROID_GUN, armor=10),
    "Rogue4": one(W + "agro_droid_s04", W + "agro_droid_s04", 18, "Droids", DROID_GUN, armor=10),
    "RogueBoss": one(W + "agro_droid_boss", W + "agro_droid_boss", 30, "Droids", DROID_GUN, armor=20),
    "Walker": one("atst", W + "agro_droid_atst", 45, "Droids", RIFLE, armor=40),
}
for key, model in (("Escapee", "escapee"), ("Worker", "phy_hudgen"), ("Loyalist", "dying_loyalist"), ("Researcher", "research_scientist"), ("Mirla", "mirla"), ("Heff", "imperial_officer_s03"),
                   ("Talker1", "imperial_worker_s01"), ("Talker2", "imperial_worker_s04")):
    PEOPLE[key]["model"] = f"object/mobile/shared_warren_{model}.iff"
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(warren_talks.TALKS)}
KINDS = {"huurton": "Huurton1 Huurton2 Huurton3", "worker": "Crazed1 Crazed2 Crazed3", "crazed": "Irradiated1 Irradiated2 Irradiated3", "scientist": "Scientist1 Scientist2 Scientist3",
         "hound": "SliceHound", "cat": "TuskCat", "lizard": "DuneLizard", "panther": "SludgePanther", "thune": "Thune", "bol": "Bol", "cyhuurton": "CyborgHuurton", "cyhound": "CyborgHound",
         "cycat": "CyborgCat", "cylizard": "CyborgLizard", "cybol": "CyborgBol", "loyalist": "Loyalist1 Loyalist2 Loyalist3", "cyborg": "Cyborg1 Cyborg2 Cyborg3", "commander": "Commander",
         "droideka": "Droideka", "spider": "Spider", "trooper": "Trooper", "officer": "Officer1 Officer2", "droid": "Rogue1 Rogue2 Rogue3 Rogue4", "boss": "RogueBoss", "walker": "Walker"}
# Who fights whom in there: the Inquisitor's troopers, Teraud's loyalists and cyborgs, what has broken out, the droids (publish notes of 13 November 2003: they go for the scientists).
IMPERIAL, LOYAL, CYBORG, ANIMAL, WORKER, SCIENTIST = ("Warren " + g for g in ("Imperial", "Teraud Loyalist", "Cyborgs", "Escaped Animals", "Imperial Workers", "Scientists"))
ENEMIES = {"trooper": (LOYAL, CYBORG, ANIMAL), "officer": (LOYAL, CYBORG, ANIMAL), "loyalist": (IMPERIAL,), "cyborg": (IMPERIAL,), "commander": (IMPERIAL,), "droideka": (IMPERIAL,), "spider": (IMPERIAL,),
           "cyhuurton": (IMPERIAL, SCIENTIST), "cyhound": (IMPERIAL, SCIENTIST), "cycat": (IMPERIAL, SCIENTIST), "cylizard": (IMPERIAL, SCIENTIST), "cybol": (IMPERIAL, SCIENTIST),
           "droid": (SCIENTIST,), "boss": (SCIENTIST,), "hound": (IMPERIAL,), "cat": (IMPERIAL,), "lizard": (IMPERIAL,), "panther": (IMPERIAL,), "bol": (IMPERIAL,)}

THING, TEXTS = "tangible/mission/quest_item/shared_warren_", "theme_park/warren/warren_system_messages"
ITEMS = {
    # template, name, its file, whether it can be given away, more. Those named in the messages have the description of warren_item_d.
    "Passkey": (THING + "passkey_s01", "passkey_name", TEXTS, "passkey_s01"),
    **{f"LiftKey{n}": (THING + "passkey_s02", f"passkey{n}_name", TEXTS, "passkey_s02") for n in range(1, 5)},
    "TurretDisk": (THING + "turret_sequence", "turret_sequence", "warren_item_n", "turret_sequence", {"warren_code": ""}),
    "Letter": (THING + "farewell_letter", "farewell_letter", "warren_item_n", "farewell_letter"),
    "InquisitorsDisk": (THING + "inquisitor_letter", "inq_letter_name", TEXTS, "inquisitor_letter"),
    "Rod1": (THING + "core_control_rod_s01", "core_control_rod_s01", "warren_item_n", "core_control_rod_s01"),
    "Rod2": (THING + "core_control_rod_s02", "core_control_rod_s02", "warren_item_n", "core_control_rod_s02"),
    **{f"Evidence{n}": (THING + f"evidence_s0{n}", f"warren_evidence_0{n}", "warren_item_n", f"warren_evidence_0{n}") for n in range(1, 5)},
    "EncryptionKey": (THING + "device_encryption_key", "warren_encryption_key", "warren_item_n", "warren_encryption_key"),
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}

# What the client's world has there, and the scripts now have in their hands: they were furniture without a use, and empty containers.
FIXTURES = (8575768, 8575769, 8575770, 8575773, 2036114, 8465559, 8465560, 8465561, 8465562, 8465570, 8465581, 8465582, 8465583, 8465578, 8465579, 8465584, 8465585, 8465586, 8465590, 8465596, 8465591)

CONTAINERS = (8465549, 8465550, 8465551, 8465580, 8465597, 8465598, 8555708, 8555709, 8555710, 6525464, 6525465, 6525466, 6525467, 6525468, 8465571, 8465572, 8465587)


def places():
    rows = spots("warren_places.csv")
    for row in rows:
        who = dict.fromkeys(row["who"].split())
        row["enemies"] = "+".join(dict.fromkeys(e for one_ in who for e in ENEMIES.get(one_, ())))
    return rows


def main():
    if "--names" in sys.argv:
        names("warren_sql.py", (("People", "Who takes part (non_persistent_npcs).", NPC), ("Things", "Keys, disks and rods (item_types).", ITEM), ("Talks", "Their talks (conversations).", camel(TALK))),
              "Scripts.Quests.Warren")
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    insert("attributes", "name, internal, attribute_internal_description", [("'warren_code'", 1, "'The Warren: the sequence on a turret disk'")])
    item_types(ITEMS, FIRST_ITEM)
    talks(warren_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the Warren", share=False)
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST, "'warren_compassion'", 0, 0), (QUEST + 1, "'warren_hero'", 0, 0)], "the letter, and the evidence")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen", [
        (QUEST, 1, 0, "'badge'", "'warren_compassion'", 0, 0, 1, 0, 0), (QUEST + 1, 1, 0, "'badge'", "'warren_hero'", 0, 0, 1, 0, 0),
        (QUEST + 1, 1, 1, "'faction'", "'imperial'", 0, 0, 200, 0, 0)])
    print("-- what stands there in the client's world is the script's now")
    print(f"DELETE v FROM item_attributes v INNER JOIN items i ON (i.id = v.item_id) WHERE i.id IN ({', '.join(map(str, FIXTURES))}) AND i.parent_id BETWEEN 8575672 AND 8575758;")
    print(f"DELETE FROM items WHERE id IN ({', '.join(map(str, FIXTURES))}) AND parent_id BETWEEN 8575672 AND 8575758;")
    print(f"DELETE FROM containers WHERE id IN ({', '.join(map(str, CONTAINERS))}) AND parent_id BETWEEN 8575672 AND 8575758;\n")
    lairs(places(), NPC, KINDS, DANTOOINE, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, SECONDS)
    zone_script("quests/warren/warren.cs", 1, 5)


if __name__ == "__main__":
    main()
