#!/usr/bin/env python3
"""Writes migration 377, Nym's theme park (docs/NYM.md), and the numbers that its scripts know people, things and talks by:

    python3 tools/reference/nym_sql.py > mmoserverdb/migrations/377_nym.sql
    python3 tools/reference/nym_sql.py --names > data/script/quests/nym/names.cs

What people say is the client's (keys only, nym_talks.py). Who stands where in the three places: nym_places.csv.
"""
import sys

import nym_talks
from rooms_sql import item_types, lairs, like, spots, zone_script
from village_sql import PISTOL, CARBINE, RIFLE, SWORD, attributes, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_LIKE, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE, QUEST = 25201, 25231, 9701, 2901, 306001, 306001, 30201, 205001, 12841
SCRIPTED, LOK = 13, 806
DROID_GUN = "object/weapon/ranged/droid/shared_droid_droideka_ranged.iff"

HEAD = """-- Nym's theme park on Lok (docs/NYM.md), written by tools/reference/nym_sql.py: edit that, not this. What his people say (keys of the client's
-- texts), what he wants, the quest that keeps how far one is, and who is in the pirates' cave, the mine and the laboratory.
-- data/script/quests/nym does the rest.
--
-- Needs migrations 230, 240 and 367. Safe to run twice; without it Nym, Jinkins and Kole have nothing to say.
USE swganh;
"""

# In a cave one notices only who comes near, not somebody behind the rock.
CAVE = {"creature_attack_range": 16, "creature_is_roaming": 0}


def fighter(model, name, level, ham, damage, hit, weapon, xp, group, armor=0, heat=0, killer=1, aggressive=1, **more):
    kinds = {"elemental_acid": armor, "blast": armor, "elemental_cold": armor, "elemental_electrical": armor, "energy": armor, "elemental_heat": heat or armor, "kinetic": armor, "stun": armor}
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_social_group": group, "creature_group_assist": 1,
              "Pack": 1, "creature_is_aggressive": aggressive, "killer": killer, **CAVE, **{f"cat_armor_effectiveness.armor_eff_{k}": v for k, v in kinds.items() if v}}
    if weapon:
        values.update({"creature_weapon": weapon, "creature_humanoid": 1, "creature_damage_max_range": {CARBINE: 50, PISTOL: 50, RIFLE: 64, DROID_GUN: 50}.get(weapon, 5)})
    return dict(model=f"object/mobile/shared_{model}.iff", name=name, talk="", level=level, ham=ham, more={**values, **more})


# The pirates: 1,200 points, good resistances and best against heat (players' guide, December 2003); the miners 700 and 5 of a hundred, the droid behind the laboratory's door 10,000
# (the same). Levels, damage and experience: those of the 2004 guide's people with as many points; the veermok's level: the game's wiki.
PIRATE = ("Pirate", 25, 60)
MINER = ("Miner", 5)
PEOPLE = {
    "Foxx": person("commoner_tatooine_devaronian_male_03", "gambler", "FOXX"),
    "Faulk": person("criminal_slicer_human_male_01", "slicer", "FAULK"),
    "Prisoner": person("commoner_artisan_sullustan_male_01", "miner"),
    "Pirate1": fighter("dressed_criminal_pirate_human_male_01", "slp_pirate", 11, (990, 1200), (120, 130), 29, CARBINE, 356, *PIRATE),
    "Pirate2": fighter("dressed_criminal_pirate_human_female_01", "slp_pirate", 11, (990, 1200), (120, 130), 29, PISTOL, 356, *PIRATE),
    "Armsman": fighter("dressed_criminal_pirate_human_male_01", "slp_armsman", 12, (1100, 1300), (130, 140), 30, RIFLE, 430, *PIRATE),
    "Cutthroat": fighter("dressed_criminal_pirate_human_female_01", "slp_cutthroat", 11, (990, 1200), (120, 130), 29, SWORD, 356, *PIRATE),
    "Lieutenant": fighter("dressed_criminal_pirate_human_male_01", "slp_privateer", 14, (1800, 2200), (140, 150), 31, CARBINE, 750, *PIRATE),
    "Veermok": fighter("giant_veermok", "veermok_guard_cave", 21, (4000, 5000), (190, 200), 34, "", 2100, "Pirate", spec_atk_1="Stun Attack"),
    "Miner1": fighter("dressed_kobola_miner_human_male_01", "enraged_miner", 9, (680, 830), (80, 90), 27, PISTOL, 356, *MINER),
    "Miner2": fighter("dressed_spice_collective_miner_human_female_01", "enraged_miner", 9, (680, 830), (80, 90), 27, SWORD, 356, *MINER),
    "Miner3": fighter("dressed_spice_collective_miner_human_male_01", "enraged_miner", 9, (680, 830), (80, 90), 27, CARBINE, 356, *MINER),
    "Droideka": fighter("droideka", "droideka_weak", 20, (3500, 4300), (200, 210), 32, DROID_GUN, 1600, "Droideka", 20),
    "Destroyer": fighter("droideka", "droideka_strong", 40, (9500, 10500), (325, 360), 42, DROID_GUN, 6839, "Droideka", 25),
    "Scientist1": fighter("warren_scientist_s01", "scientist", 4, (110, 140), (40, 45), 24, "", 62, "Scientist", killer=0, aggressive=0),
    "Scientist2": fighter("warren_scientist_s02", "scientist", 4, (110, 140), (40, 45), 24, "", 62, "Scientist", killer=0, aggressive=0),
    # who watches the crate: "a one hit kill" (players' guide, January 2004)
    "Watchman": fighter("dressed_mercenary_messanger_hum_m", "mercenary", 5, (140, 170), (45, 50), 25, PISTOL, 85, "mercenary", killer=0, aggressive=0),
}
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(nym_talks.TALKS)}

# Lok's own mercenaries and animals, who see no further in there than its walls.
INDOORS = {"creature_attack_range": 16, "creature_is_roaming": 0, "creature_group_assist": 1, "Pack": 1}
LIKE = {
    "Mercenary1": ("mercenary_weak", 34, "object/mobile/shared_dressed_mercenary_weak_hum_m.iff", "mercenary_weak", 34, INDOORS),
    "Mercenary2": ("mercenary_weak", 34, "object/mobile/shared_dressed_mercenary_weak_rod_m.iff", "mercenary_weak", 34, INDOORS),
    "Mercenary3": ("mercenary_strong", 36, "object/mobile/shared_dressed_mercenary_strong_hum_f.iff", "mercenary_strong", 36, INDOORS),
    "Guard1": ("mercenary_elite", 38, "object/mobile/shared_dressed_mercenary_elite_nikto_m.iff", "mercenary_elite", 38, INDOORS),
    "Guard2": ("mercenary_destroyer", 38, "object/mobile/shared_dressed_mercenary_destroyer_wee_m.iff", "mercenary_destroyer", 38, INDOORS),
    "Commander": ("mercenary_commander", 40, "object/mobile/shared_dressed_mercenary_commander_zab_m.iff", "mercenary_commander", 40, INDOORS),
    "Warlord": ("mercenary_warlord", 45, "object/mobile/shared_dressed_mercenary_warlord_hum_m.iff", "mercenary_warlord", 45, INDOORS),
    "Gurk": ("crazed_gurk_destroyer", 43, "object/mobile/shared_gurk.iff", "crazed_gurk_destroyer", 43, {**INDOORS, "creature_is_aggressive": 1}),
    "Kusak": ("kusak_mauler", 22, "object/mobile/shared_kusak.iff", "kusak_mauler", 22, {**INDOORS, "creature_is_aggressive": 1}),
}
KINDS = {"pirate": "Pirate1 Pirate2", "armsman": "Armsman", "cutthroat": "Cutthroat", "lieutenant": "Lieutenant", "veermok": "Veermok", "miner": "Miner1 Miner2 Miner3", "probe": "Droideka",
         "destroyer": "Destroyer", "scientist": "Scientist1 Scientist2", "mercenary": "Mercenary1 Mercenary2 Mercenary3", "guard": "Guard1 Guard2", "commander": "Commander", "warlord": "Warlord",
         "gurk": "Gurk", "kusak": "Kusak"}

QUESTS = "tangible/loot/quest/shared_nym_"
ITEMS = {"MemoryChip": (QUESTS + "droid_memory_chip", "nym_memory_chip", "item_n", "nym_memory_chip"), "FilteredGas": (QUESTS + "filtered_gas", "nym_filtered_gas", "item_n", "nym_filtered_gas"),
         "HardDrive": (QUESTS + "hard_drive", "nym_hard_drive", "item_n", "nym_hard_drive"), "GrenadeCasing": (QUESTS + "imggc", "nym_imggc", "item_n", "nym_imggc")}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}

# They are in the world already (persistent_npcs) and have had nothing to say.
STANDING = {47513083209: ("NYM", 1), 47513083211: ("KOLE", 1), 47513083213: ("JINKINS", 1), 47513083279: ("CHOSTER", 0), 47513083251: ("MOORE", 0)}


def main():
    if "--names" in sys.argv:
        names("nym_sql.py", (("People", "Who takes part (non_persistent_npcs).", NPC), ("Things", "What he wants (item_types).", ITEM), ("Talks", "Their talks (conversations).", camel(TALK))), "Scripts.Quests.Nym")
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    like(FIRST_LIKE, LIKE)
    item_types(ITEMS, FIRST_ITEM)
    talks(nym_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "Nym's theme park", share=False)
    print("-- those who stand there already have something to say now; the hermit is a Twi'lek (picture in the game's wiki)")
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, STANDING))});")
    print("UPDATE persistent_npcs SET type = 'object/mobile/shared_dressed_commoner_old_twilek_male_01.iff' WHERE id = 47513083279;\n")
    attributes("persistent_npc_attributes", "npc_id", [(i, a, v) for i, (talk, sign) in STANDING.items() for a, v in (("base_conversation", TALK[talk]), *([("quest_sign", 1)] if sign else []))],
               "value, `order`", "v.value, 0")
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST, "'nym_theme_park'", 0, 0)], "how far one is, and what Nym pays")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen", [
        (QUEST, 8, 0, "'item'", "''", 10, "(SELECT MIN(id) FROM item_types WHERE object_string = 'object/weapon/ranged/carbine/shared_carbine_nym_slugthrower.iff')", 1, 0, 0),
        (QUEST, 8, 1, "'badge'", "'bdg_thm_park_nym_badge'", 0, 0, 1, 0, 0)])
    lairs(spots("nym_places.csv"), {**NPC, **{key: FIRST_LIKE + n for n, key in enumerate(LIKE)}}, KINDS, LOK, FIRST_LAIR, FIRST_LAIR_ATTRIBUTE)
    zone_script("quests/nym/park.cs", 4)


if __name__ == "__main__":
    main()
