#!/usr/bin/env python3
"""Writes migration 393, the Corellian Corvette (docs/CORVETTE.md), and the numbers that its scripts know people, things and talks by:

    python3 tools/reference/corvette_sql.py > mmoserverdb/migrations/393_corellian_corvette.sql
    python3 tools/reference/corvette_sql.py --names > data/script/quests/corvette/names.cs

What people say is the client's (keys only, corvette_talks.py), as are all names, the papers and who looks how where its templates say so. Who stands where aboard:
corvette_places.csv, by rank. Level, health, damage, experience and resistances are the swganh wiki's (the pages of CorSec's special forces, the novatroopers and the
Rebels' officers, "A Super Battle Droid (Corvette)").
"""
import csv
import os
import sys

import corvette_talks
from bunker_sql import BLASTER, one
from loot_schematics_sql import crc
from rooms_sql import item_types, zone_script
from village_sql import CARBINE, RIFLE, SCRIPTED, attributes, camel, insert, names, people, person, q, talks

FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_QUEST, FIRST_SLOT, WEIGHTS = 25601, 9901, 2991, 312001, 312001, 12871, 30601, 1850
E11, E11_RIFLE = "object/weapon/ranged/carbine/shared_carbine_e11.iff", "object/weapon/ranged/rifle/shared_rifle_e11.iff"

HEAD = """-- The Corellian Corvette (docs/CORVETTE.md), written by tools/reference/corvette_sql.py: edit that, not this. What those say who send one there and fly one there and
-- who are prisoners there (keys of the client's texts), the papers to look for, who is aboard the three kinds of ship and where, the landspeeder AV-21, whose schematic is
-- the reward. data/script/quests/corvette does the rest, in the copies of migration 392.
--
-- Needs migrations 240, 243, 367, 381 and 392. Safe to run twice; without it the givers have nothing to say and nobody gets there.
USE swganh;
"""

# =========================
# who is aboard
# =========================

# level, health, damage, experience, armor, resistances
CORSEC = {
    "Trainee": (71, (12000, 15000), (495, 700), 6839, "Light", "25 +30 +80 +30 +35 25 +35 - +35"),
    "Soldier": (86, (13000, 16000), (570, 850), 8223, "Light", "40 +30 +80 +30 +45 40 +45 - +35"),
    "Sergeant": (96, (20000, 25000), (620, 950), 9150, "Medium", "45 +30 +80 +30 +45 45 +45 - +35"),
    "Agent": (105, (29000, 36000), (670, 1050), 9987, "Medium", "5 +30 +80 +30 +45 5 +45 - +35"),
    "Specialist": (120, (44000, 54000), (745, 1200), 11390, "Medium", "15 +30 +80 +30 +50 15 +50 - +35"),
    "MasterSergeant": (140, (68000, 83000), (845, 1400), 13273, "Medium", "25 +30 +80 +30 +50 25 +50 - +35"),
    "Lieutenant": (160, (95000, 116000), (945, 1600), 15170, "Medium", "35 +30 +80 +30 +55 35 +55 - +35"),
    "Captain": (171, (110000, 134000), (995, 1700), 16220, "Medium", "35 +30 +80 +30 +65 35 +65 - +35"),
    "Major": (181, (126000, 154000), (1045, 1800), 17178, "Medium", "40 +30 +80 +30 +65 40 +65 - +35"),
    "Chief": (200, (160000, 195000), (1145, 2000), 19008, "Heavy", "45 +30 +80 +30 +75 45 +75 - +35"),
    "Commissioner": (226, (208000, 254000), (1270, 2250), 21533, "Heavy", "10 +30 +80 +30 +85 10 +85 - +35"),
}
NOVA = {
    "Cadet": (72, (12000, 15000), (495, 700), 6931, "Light", "+30 +80 30 30 +35 +30 +40 - +45"),
    "Trooper": (97, (20000, 25000), (620, 950), 9243, "Medium", "+30 +80 5 5 +35 +30 +40 - +45"),
    "Medic": (107, (29000, 36000), (670, 1050), 10174, "Medium", "+30 +80 10 10 +35 +30 +40 - +45"),
    "Captain": (142, (68000, 83000), (845, 1400), 13462, "Medium", "+30 +80 25 25 +50 +30 +60 - +45"),
    "Elite": (162, (95000, 116000), (945, 1600), 15360, "Medium", "+30 +80 35 35 +65 +30 +65 - +45"),
    "EliteCommander": (201, (160000, 195000), (1145, 2000), 19104, "Heavy", "+30 +80 5 5 +75 +30 +60 - +45"),
    "Dark": (228, (208000, 254000), (1270, 2250), 21728, "Heavy", "+90 +80 10 10 +85 +30 +95 - +45"),
}
REBELS = {
    "Ensign": (72, (12000, 15000), (495, 700), 6931, "Light", "+80 25 +30 +30 +35 25 +45 - +65"),
    # the client has their names and no source their strength: the other ships' of the same rank
    "Sailor": (86, (13000, 16000), (570, 850), 8223, "Light", "+80 25 +30 +30 +35 25 +45 - +65"),
    "Engineer": (96, (20000, 25000), (620, 950), 9150, "Medium", "+80 25 +30 +30 +35 25 +45 - +65"),
    "Commando": (107, (29000, 36000), (670, 1050), 10174, "Medium", "+80 25 +30 +30 +45 25 +45 - +65"),
    "Mate": (120, (44000, 54000), (745, 1200), 11390, "Medium", "+80 25 +30 +30 +50 25 +50 - +65"),
    "Commandant": (151, (81000, 99000), (895, 1500), 14314, "Medium", "+80 30 +30 +30 +65 30 +50 - +65"),
    "Commodore": (181, (126000, 154000), (1045, 1800), 17178, "Medium", "+80 40 +30 +30 +75 40 +65 - +65"),
    "RearAdmiral": (200, (160000, 195000), (1145, 2000), 19008, "Heavy", "+80 45 +30 +30 +75 45 +70 - +65"),
    "Admiral": (226, (208000, 254000), (1270, 2250), 21533, "Heavy", "+80 45 +30 +30 +90 45 +80 - +65"),
}
SUPER_BATTLE_DROID = (199, (134000, 164000), (1245, 2200), 18911, "Medium", "+40 +100 +100 +25 +95 +60 +85 - +85")
# the bunker's battle droids: none of the sources has the corvette's own
BATTLE_DROID = (134, (56000, 68000), (795, 1300), 12612, "Medium", "+40 +100 +100 +25 +75 +60 +75 - +85")


def aboard(model, name, figures, group, weapon, faction=1, reach=12):
    level, ham, damage, xp, rating, resists = figures
    who = one(model, name, level, ham, damage, 70 if level < 90 else 78 if level < 115 else 82 if level < 150 else 86 if level < 185 else 90, xp, rating, resists, weapon, group, reach)
    who["faction"] = faction
    return who


def droid(name, figures, model, group, faction):
    who = aboard(model, name, figures, group, BLASTER, faction, 10)
    who["more"].pop("creature_humanoid", None)
    return who


C, S, R = "corsec_", "stormtrooper_novatrooper", "corvette_rebel_"
PEOPLE = {
    # who sends and flies people there, and isn't there yet
    "Velso": person("object/mobile/shared_dressed_corvette_imperial_velso.iff", "", "VELSO"), "Darkstone": person("object/mobile/shared_dressed_corvette_imperial_darkstone.iff", "", "DARKSTONE"),
    "RebelPilot": person("object/mobile/shared_dressed_lieutenant_lance.iff", "", "REBEL_PILOT"), "ImperialPilot": person("object/mobile/shared_dressed_imperial_officer_m.iff", "pilot", "IMPERIAL_PILOT"),
    "NeutralPilot": person("object/mobile/shared_klaatu.iff", "klaatu", "NEUTRAL_PILOT"),
    # the prisoners: whom it is about, and two more
    "Ian": person("object/mobile/shared_dressed_rebel_pilot_human_male_01.iff", "prisoner", "IAN"), "RebelPrisoner": person("object/mobile/shared_dressed_rebel_crewman_human_male_01.iff", "prisoner", "REBEL_PRISONER"),
    "RebelPrisoner2": person("object/mobile/shared_dressed_rebel_crewman_human_female_01.iff", "prisoner", "REBEL_PRISONER2"),
    "Bledsoe": person("object/mobile/shared_warren_scientist_s01.iff", "prisoner", "BLEDSOE"), "ImperialPrisoner": person("object/mobile/shared_dressed_imperial_soldier_m.iff", "prisoner", "IMPERIAL_PRISONER"),
    "ImperialPrisoner2": person("object/mobile/shared_dressed_imperial_officer_m_2.iff", "prisoner", "IMPERIAL_PRISONER2"),
    "Vledmo": person("object/mobile/shared_dressed_criminal_assassin_human_male_01.iff", "prisoner", "VLEDMO"), "NeutralPrisoner": person("object/mobile/shared_dressed_criminal_smuggler_human_male_01.iff", "prisoner", "NEUTRAL_PRISONER"),
    "NeutralPrisoner2": person("object/mobile/shared_dressed_criminal_thug_rodian_male_01.iff", "prisoner", "NEUTRAL_PRISONER2"),
    # the two droids in the engine room
    "RepairDroid": person("object/mobile/shared_r4.iff", "r4"), "ProtocolDroid": person("object/mobile/shared_3po_protocol_droid.iff", "protocol_droid_3po"),
    # CorSec's ship
    **{"CorSec" + key: aboard("dressed_corsec_" + model, C + name + "_aggro", CORSEC[key], "CorSec", weapon) for key, model, name, weapon in (
        ("Trainee", "pilot_human_male_01", "cadet", CARBINE), ("Soldier", "officer_human_male_01", "trooper", CARBINE), ("Sergeant", "officer_human_female_01", "sergeant", CARBINE),
        ("Agent", "detective_human_female_01", "agent", CARBINE), ("Specialist", "detective_human_male_01", "detective", RIFLE), ("MasterSergeant", "officer_human_male_01", "master_sergeant", RIFLE),
        ("Lieutenant", "captain_human_female_01", "lieutenant", RIFLE), ("Captain", "captain_human_male_01", "captain", RIFLE), ("Major", "captain_human_male_01", "major", RIFLE),
        ("Chief", "captain_human_male_01", "chief", RIFLE), ("Commissioner", "captain_human_male_01", "commissioner", RIFLE))},
    "CorSecDroid": droid("corsec_battle_droid", BATTLE_DROID, "battle_droid", "CorSec", 1), "CorSecSuperDroid": droid("corsec_super_battle_droid", SUPER_BATTLE_DROID, "super_battle_droid", "CorSec", 1),
    # the ship that the Empire has taken
    **{"Nova" + key: aboard("dressed_stormtrooper_" + model, S + name, NOVA[key], "Imperial", weapon, 3) for key, model, name, weapon in (
        ("Cadet", "black_grey", "_cadet", E11), ("Trooper", "black_gold", "", E11), ("Medic", "black_white", "_medic", E11), ("Captain", "captain_black_gold", "_captain", E11_RIFLE),
        ("Elite", "squad_leader_black_gold", "_elite", E11_RIFLE), ("EliteCommander", "commander_black_gold", "_elite_commander", E11_RIFLE))},
    "NovaDark": aboard("dressed_stormtrooper_commander_black_black", "stormtrooper_dark_trooper_novatrooper", NOVA["Dark"], "Imperial", E11_RIFLE, 3),
    "ImperialDroid": droid("battle_droid", BATTLE_DROID, "battle_droid", "Imperial", 3), "ImperialSuperDroid": droid("imperial_super_battle_droid", SUPER_BATTLE_DROID, "super_battle_droid", "Imperial", 3),
    # the Rebels' own
    **{"Rebel" + key: aboard("dressed_rebel_" + model, R + name, REBELS[key], "Rebel", weapon, 2) for key, model, name, weapon in (
        ("Ensign", "crewman_human_male_02", "ensign", CARBINE), ("Sailor", "crewman_human_female_02", "sailor", CARBINE), ("Engineer", "crewman_human_male_03", "engineer", CARBINE),
        ("Commando", "corvette_commando_human_male_01", "commando", CARBINE), ("Mate", "corvette_commando_human_female_01", "mate", CARBINE), ("Commandant", "lieutenant_colonel_human_male_01", "commandant", RIFLE),
        ("Commodore", "brigadier_general_moncal_female", "commodore", RIFLE), ("RearAdmiral", "general_moncal_male_01", "rear_admiral", RIFLE), ("Admiral", "high_general_moncal_male_01", "admiral", RIFLE))},
    "RebelCommando2": aboard("dressed_rebel_corvette_commando_rodian_male_01", R + "commando", REBELS["Commando"], "Rebel", CARBINE, 2),
    "RebelDroid": droid("battle_droid", BATTLE_DROID, "battle_droid", "Rebel", 2), "RebelSuperDroid": droid("rebel_super_battle_droid", SUPER_BATTLE_DROID, "super_battle_droid", "Rebel", 2),
}
for key in ("Velso", "Darkstone", "RebelPilot"):                                    # the scripts say who they are
    PEOPLE[key].update(name="human_base_male", file="npc_name")
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(corvette_talks.TALKS)}

# What corvette_places.csv calls them, from the lowest rank to the highest: who that is on each ship, in turn.
RANKS = {
    "corvette_neutral": {"r1": "CorSecTrainee CorSecSoldier", "r2": "CorSecSoldier CorSecSergeant", "r3": "CorSecAgent CorSecSpecialist", "r4": "CorSecMasterSergeant CorSecLieutenant",
                         "r5": "CorSecCaptain CorSecMajor", "r6": "CorSecCommissioner", "officer": "CorSecChief", "bd": "CorSecDroid", "sbd": "CorSecSuperDroid"},
    "corvette_rebel": {"r1": "NovaCadet", "r2": "NovaTrooper", "r3": "NovaMedic NovaTrooper", "r4": "NovaCaptain", "r5": "NovaElite", "r6": "NovaDark", "officer": "NovaEliteCommander",
                       "bd": "ImperialDroid", "sbd": "ImperialSuperDroid"},
    "corvette_imperial": {"r1": "RebelEnsign RebelSailor", "r2": "RebelSailor RebelEngineer", "r3": "RebelCommando RebelMate RebelCommando2", "r4": "RebelCommandant", "r5": "RebelCommodore",
                          "r6": "RebelAdmiral", "officer": "RebelRearAdmiral", "bd": "RebelDroid", "sbd": "RebelSuperDroid"},
}


def places():
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "corvette_places.csv"), newline="") as f:
        rows = list(csv.DictReader(f))
    for ship, ranks in RANKS.items():
        turn, n = {}, 0
        for row in rows:
            for rank, spot in zip(row["who"].split(), row["spots"].split(";"), strict=True):
                who = ranks[rank].split()
                turn[rank] = turn.get(rank, -1) + 1
                n += 1
                yield (q(ship), n, int(row["room"]), NPC[who[turn[rank] % len(who)]], q("officer" if rank == "officer" else ""), *spot.split())


# =========================
# things
# =========================

KEPT = {"no_trade": 1}
SIDES, KINDS = ("rebel", "imperial", "neutral"), ("rescue", "destroy", "assassin")
PAPERS = {f"{side.capitalize()}{kind.capitalize()}{what}": (f"tangible/loot/dungeon/corellian_corvette/shared_{side}_{kind}_{file}", f"{side}_{kind}_{file}", "item_n", f"{side}_{kind}_{file}", KEPT)
          for side in SIDES for kind in KINDS for what, file in (("Intel", "intel"), ("Filler1", "filler01"), ("Filler2", "filler02"))}
ITEMS = {
    **PAPERS,
    "Authorization": ("tangible/travel/travel_ticket/shared_dungeon_ticket", "dungeon_ticket", "dungeon/space_dungeon", "dungeon_ticket_d", KEPT),
    "OperationsDisk": ("tangible/loot/dungeon/corellian_corvette/shared_bootdisk", "corvette_bootdisk_4", "item_n", "corvette_bootdisk_4", KEPT),
    "DroidModule": ("tangible/dungeon/shared_droid_maint_module", "corvette_droid_maint_module", "obj_n", "corvette_droid_maint_module", KEPT),
    "LandspeederSchematic": ("tangible/loot/loot_schematic/shared_corellian_corvette_landspeeder_av21_schematic", "landspeeder_av21_schematic", "craft_item_ingredients_n", "landspeeder_av21_schematic",
                             {"skill_required": "@skl_n:crafting_artisan_master", "counter_uses_remaining": 1}),
}
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(ITEMS)}
ITEM["PowerPlant"], ITEM["LandspeederDeed"] = PLANT, DEED = FIRST_ITEM + len(ITEMS), FIRST_ITEM + len(ITEMS) + 1


def typed(template):
    return f"(SELECT MIN(id) FROM item_types WHERE object_string = {q('object/' + template + '.iff')})"


def special_items():
    print("-- the speeder's power plant and its deed: each as one that is there")
    for new, like, template, name, file in ((PLANT, "tangible/component/weapon/shared_corvette_rifle_barrel", "tangible/component/vehicle/shared_veh_power_plant_av21", "power_plant_av21", "craft_item_ingredients_n"),
                                            (DEED, "tangible/deed/vehicle_deed/shared_landspeeder_x34_deed", "tangible/deed/vehicle_deed/shared_landspeeder_av21_deed", "landspeeder_av21", "pet_deed")):
        details = file[:-2] + "_d" if file.endswith("_n") else file
        print(f"""INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT {new}, {q('object/' + template + '.iff')}, {q(name)}, {q(file)}, {q(name)}, {q(details)}, t.bazaar_category, t.equipSlots, t.equipRestrictions, t.complete, t.b_isSitable, t.container FROM item_types t
   WHERE t.object_string = {q('object/' + like + '.iff')} AND t.id < {FIRST_ITEM} ORDER BY t.id LIMIT 1;
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT d.family_id, {new}, d.attribute_id, IF(a.name = 'original_name', {q('@' + file + ':' + name)}, d.attribute_value), d.attribute_value_max, d.attribute_order, d.attribute_type
    FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
   WHERE d.item_type_id = (SELECT MIN(id) FROM item_types WHERE object_string = {q('object/' + like + '.iff')});
""")


def landspeeder():
    """Its schematic (swganh wiki, "AV-21 Landspeeder (Schematic)"): the X-34's metals and the power plant."""
    x34, av21 = (crc(f"object/draft_schematic/vehicle/civilian/shared_landspeeder_{name}.iff") for name in ("x34", "av21"))
    assert x34 == 3178368929
    path = q("object/draft_schematic/vehicle/civilian/landspeeder_av21.iff")
    print("-- how the AV-21 is made: as the X-34, and the power plant that only the corvette has. Who has learned it can make one: reconstructed.\n"
          "-- What is reckoned with it is the X-34's, under a number of its own: by that the zone knows a schematic")
    print(f"""INSERT IGNORE INTO draft_weights (id, assembly_batch_id, experiment_batch_id, craft_batch_id)
  SELECT {WEIGHTS}, w.assembly_batch_id, w.experiment_batch_id, w.craft_batch_id FROM draft_schematics d INNER JOIN draft_weights w ON (w.id = d.weightsbatch_id)
   WHERE d.object_string = 'object/draft_schematic/vehicle/civilian/landspeeder_x34.iff';
INSERT IGNORE INTO draft_schematics (object_string, group_id, weightsbatch_id, complexity, datasize, done, experience, status, subCategory, craftEnabled)
  SELECT {path}, 275, {WEIGHTS}, d.complexity, d.datasize, d.done, 1890, d.status, d.subCategory, d.craftEnabled FROM draft_schematics d
   WHERE d.object_string = 'object/draft_schematic/vehicle/civilian/landspeeder_x34.iff';
INSERT IGNORE INTO schem_crc (crc, object_string, name) VALUES ({av21}, {path}, 'landspeeder_av21');
INSERT IGNORE INTO draft_schematic_item_link (schematic_id, item_family, item_type) VALUES ({av21}, 15, {DEED});
INSERT IGNORE INTO draft_schematic_manufacture_defaults (schematic_id, attribute_id, attribute_value, attribute_order)
  SELECT {av21}, m.attribute_id, IF(m.attribute_id = 20, '1890', m.attribute_value), m.attribute_order FROM draft_schematic_manufacture_defaults m
   WHERE m.schematic_id = {x34} AND NOT EXISTS (SELECT 1 FROM draft_schematic_manufacture_defaults h WHERE h.schematic_id = {av21} AND h.attribute_id = m.attribute_id);
INSERT IGNORE INTO draft_slots (id, component_file, component_name, resource_name, amount, optional, `type`) VALUES
  ({FIRST_SLOT}, 'craft_item_ingredients_n', 'power_plant_av21', 'object/tangible/component/vehicle/shared_veh_power_plant_av21.iff', 1, 0, 5);
-- until now it had three slots that took nothing
DELETE s FROM draft_schematics_slots s INNER JOIN draft_slots d ON (d.id = s.draft_slot_id) WHERE s.schematic_id = {av21} AND d.resource_name IS NULL AND d.amount = 0;
INSERT INTO draft_schematics_slots (schematic_id, draft_slot_id)
  SELECT v.schematic, v.slot FROM (SELECT {av21} AS schematic, draft_slot_id AS slot FROM draft_schematics_slots WHERE schematic_id = {x34} UNION ALL SELECT {av21}, {FIRST_SLOT}) v
   WHERE NOT EXISTS (SELECT 1 FROM draft_schematics_slots h WHERE h.schematic_id = v.schematic AND h.draft_slot_id = v.slot) ORDER BY v.slot;
INSERT IGNORE INTO learnable_schematics (schematic, skill_id, uses, factory, assembly_mod, experiment_mod)
  SELECT {av21}, s.skill_id, 1, 0, 25, 26 FROM skills s WHERE s.skill_name = 'crafting_artisan_master';
INSERT IGNORE INTO schematic_items (item_type_id, schematic) VALUES ({ITEM['LandspeederSchematic']}, {av21});
""")


# =========================
# the jobs
# =========================

QUESTS = {f"corvette_{side}_{kind}": FIRST_QUEST + 3 * s + k for s, side in enumerate(SIDES) for k, kind in enumerate(KINDS)}
PAPERS_PAID = {f"corvette_papers_{side}": FIRST_QUEST + 9 + s for s, side in enumerate(SIDES)}
# Who stands there already and has had nothing to say.
STANDING = {47513085191: "TALLON", 47513084561: "CROWLEY", 47513084269: "PASHNA", 47513075763: "SABOL", 47513078767: "BRONELL", 47513078783: "MC_BRAIN", 47513077043: "YONDALLA"}


def main():
    if "--names" in sys.argv:
        names("corvette_sql.py", (("People", "Who takes part (non_persistent_npcs).", NPC), ("Things", "Papers and parts (item_types).", ITEM), ("Talks", "Their talks (conversations).", camel(TALK))),
              "Scripts.Quests.Corvette")
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    item_types(ITEMS, FIRST_ITEM, described="dungeon/space_dungeon")
    special_items()
    landspeeder()
    talks(corvette_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the Corvette", share=False)
    print("-- those who stand there already have something to say now")
    print(f"UPDATE persistent_npcs SET family = {SCRIPTED} WHERE id IN ({', '.join(map(str, STANDING))});\n")
    attributes("persistent_npc_attributes", "npc_id", [(i, "base_conversation", TALK[talk]) for i, talk in STANDING.items()], "value, `order`", "v.value, 0")
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(n, q(name), 1, 0) for name, n in {**QUESTS, **PAPERS_PAID}.items()],
           "three jobs for each side, as often as one likes: 1 the papers, 2 the ship, 3 the reward; and what a wrong paper brings")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen",
           [*[(n, 3, 0, "'item'", "''", 9, ITEM["LandspeederSchematic"], 1, 0, 0) for n in QUESTS.values()],
            *[(n, 1, 0, "'credits'" if name.endswith("neutral") else "'faction'", "''" if name.endswith("neutral") else q(name.split("_")[-1]), 0, 0, 1000 if name.endswith("neutral") else 100, 0, 0)
              for name, n in PAPERS_PAID.items()]], "the landspeeder's schematic; the badge is given when one leaves the ship. How much for a wrong paper: our own choice")
    print("CREATE TABLE IF NOT EXISTS dungeon_people (\n  dungeon VARCHAR(40) NOT NULL,\n  place SMALLINT UNSIGNED NOT NULL,\n  room SMALLINT UNSIGNED NOT NULL,\n  npc_id BIGINT UNSIGNED NOT NULL COMMENT 'non_persistent_npcs.id',\n"
          "  part VARCHAR(20) NOT NULL DEFAULT '' COMMENT 'what the script knows him by',\n  x FLOAT NOT NULL,\n  y FLOAT NOT NULL,\n  z FLOAT NOT NULL,\n  PRIMARY KEY (dungeon, place)\n"
          ") ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='who is in a dungeon when a group comes in, by the room''s own measure';\n")
    insert("dungeon_people", "dungeon, place, room, npc_id, part, x, y, z", list(places()), "who stands where: reconstructed")
    zone_script("quests/corvette/corvette.cs", 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 31)


if __name__ == "__main__":
    main()
