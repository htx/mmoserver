#!/usr/bin/env python3
"""Writes migration 369, the trials of a padawan (docs/JEDI.md), and the numbers that their script knows people and talks by:

    python3 tools/reference/trials_sql.py > mmoserverdb/migrations/369_padawan_trials.sql
    python3 tools/reference/trials_sql.py --names > data/script/jedi/trial_names.cs

What people say is the client's (keys only, trial_talks.py); so are the people's names, which its texts for the trials have.
"""
import sys

import trial_talks
from village_sql import CARBINE, ITEM, PISTOL, SWORD, camel, insert, names, people, person, q, shadow, talks

FIRST_NPC, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, QUEST = 25101, 2861, 305001, 305001, 12831

HEAD = """-- The trials of a padawan (docs/JEDI.md), written by tools/reference/trials_sql.py: edit that, not this. The people of the trials and what they
-- say (keys of the client's texts), whom they send him after, the quest that keeps how far he is, and the baz nitches of Dathomir, which weren't
-- anywhere. data/script/jedi/trials.cs does the rest.
--
-- Needs migrations 230, 360 and 367. Safe to run twice; without it nobody can begin the trials.
USE swganh;
"""


def fighter(model, level, ham, damage, hit, weapon, xp, name="commoner", **more):
    """One who fights if he has to. As strong as our creatures of that level: our own choice."""
    who = shadow(model, name, level, ham, damage, hit, weapon, 0, xp, aggressive=0, **more)
    who["more"].update({"creature_social_group": "", "killer": 0})
    return who


def beast(model, name, level, ham, damage, hit, xp):
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_is_aggressive": 1, "killer": 1}
    return dict(model=f"object/mobile/shared_{model}.iff", name=name, talk="", level=level, ham=ham, more=values)


PEOPLE = {
    # who gives the trials
    "Architect": person("commoner_naboo_human_male_03", "commoner", "ARCHITECT"),
    "Artist": person("bestine_artist02", "commoner", "ARTIST"),
    "Actor": person("commoner_naboo_human_female_05", "commoner", "ACTOR"),
    "Chef": person("chef_trainer_human_male_01", "commoner", "CHEF"),
    "BazNitches": person("commoner_naboo_zabrak_female_02", "commoner", "BAZ_NITCHES"),
    "Falumpasets": person("commoner_naboo_moncal_male_01", "commoner", "FALUMPASETS"),
    "SludgePanthers": person("commoner_naboo_twilek_female_02", "commoner", "SLUDGE_PANTHERS"),
    "Musician": person("commoner_old_human_male_01", "commoner", "MUSICIAN"),
    "Pannaqa": person("fs_village_farmer", "commoner", "PANNAQA"),
    "Soldier": person("commoner_old_human_male_02", "commoner", "SOLDIER"),
    "Politician": person("commoner_naboo_bothan_male_02", "commoner", "POLITICIAN"),
    "Sister": person("commoner_naboo_human_female_07", "commoner", "SISTER"),
    "Mother": person("commoner_old_human_female_01", "commoner", "MOTHER"),
    "Surveyor": person("commoner_artisan_sullustan_male_01", "commoner", "SURVEYOR"),
    "Racer": person("commoner_tatooine_nikto_male_01", "commoner", "RACER"),
    # whom they send him to
    "Agent": person("commoner_fat_twilek_male_01", "commoner", "AGENT"),
    "Friend": person("commoner_artisan_bith_male_01", "commoner", "FRIEND"),
    "Trader": person("commoner_naboo_bothan_female_02", "commoner", "TRADER"),
    "Shendo": person("commoner_fat_human_male_02", "commoner", "SHENDO"),
    "Dealer": person("commoner_tatooine_rodian_male_01", "commoner", "DEALER"),
    "Assistant": person("commoner_naboo_twilek_male_01", "commoner", "ASSISTANT"),
    # who can be fought
    "Gungan": dict(fighter("x", 20, (3500, 4300), (200, 210), 32, SWORD, 1600), model="object/mobile/shared_gungan_male.iff", talk="GUNGAN"),
    "PieThief": dict(fighter("commoner_fat_zabrak_male_01", 20, (3500, 4300), (200, 210), 32, PISTOL, 1600), talk="PIE_THIEF"),
    "Chump": dict(fighter("criminal_thug_human_male_01", 30, (7700, 9400), (325, 360), 38, PISTOL, 2900), talk="CHUMP"),
    "Thug1": fighter("criminal_thug_human_male_02", 25, (5400, 6600), (240, 260), 35, CARBINE, 2200, "thug", creature_is_aggressive=1),
    "Thug2": fighter("criminal_thug_rodian_male_01", 25, (5400, 6600), (240, 260), 35, PISTOL, 2200, "thug", creature_is_aggressive=1),
    "Thug3": fighter("criminal_thug_zabrak_male_01", 25, (5400, 6600), (240, 260), 35, CARBINE, 2200, "thug", creature_is_aggressive=1),
    "Cat": beast("corellian_sand_panther", "sand_panther", 29, (7600, 9200), (300, 330), 38, 2800),
    "Bull": beast("sharnaff_bull", "sharnaff_bull", 32, (8000, 9800), (330, 365), 39, 3100),
    "Mite": beast("bloodseeker_mite", "bloodseeker_mite", 31, (7700, 9400), (325, 360), 39, 3000),
}
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(trial_talks.TALKS)}

BAZ_NITCH = """-- Dathomir's baz nitches: the client has them, the wiki says where they live, nobody says how strong they are. As a purbole youth of the same
-- planet, whose place, number and lair they take too: our own choice.
CREATE TEMPORARY TABLE baz_kinds (id INT UNSIGNED NOT NULL, name VARCHAR(40) NOT NULL, model VARCHAR(80) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO baz_kinds VALUES
  ({first}, 'baz_nitch', 'object/mobile/shared_baz_nitch.iff'),
  ({second}, 'mutant_baz_nitch', 'object/mobile/shared_mutant_baz_nitch.iff');
SET @like_npc := (SELECT MIN(n.id) FROM non_persistent_npcs n WHERE n.stf_variable_id = 'purbole_youth');
SET @like_lair := (SELECT MIN(l.id) FROM lairs l INNER JOIN creature_groups g ON (g.creature_group_id = l.creature_group) WHERE g.creature_id = @like_npc);
INSERT IGNORE INTO non_persistent_npcs (id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale)
  SELECT b.id, n.family, n.species_id, n.loot_group_id, b.model, b.name, n.stf_file_id, n.level, n.faction, n.posture, n.moodID, n.state, n.scale
    FROM baz_kinds b INNER JOIN non_persistent_npcs n ON (n.id = @like_npc);
INSERT IGNORE INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT b.id, v.attribute_id, CASE a.name WHEN 'creature_social_group' THEN 'Baz Nitch' WHEN 'res_bone' THEN 'Animal Bones' WHEN 'res_hide' THEN 'Leathery Hide' WHEN 'res_meat' THEN 'Wild Meat' ELSE v.value END, v.`order`
    FROM baz_kinds b INNER JOIN non_persistent_npc_attributes v ON (v.npc_id = @like_npc) INNER JOIN attributes a ON (a.id = v.attribute_id);
INSERT IGNORE INTO lair_templates (id, lair_object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, wild_name)
  SELECT b.id + {lair}, t.lair_object_string, 'baz_nitch', t.stf_file, t.stf_detail_name, t.stf_detail_file, t.wild_name FROM baz_kinds b INNER JOIN lairs l ON (l.id = @like_lair) INNER JOIN lair_templates t ON (t.id = l.lair_template);
-- creature_groups points at a table that isn't there (docs/SPAWNS.md)
SET FOREIGN_KEY_CHECKS = 0;
INSERT IGNORE INTO creature_groups (id, creature_group_id, creature_id) SELECT b.id + {lair}, b.id + {lair}, b.id FROM baz_kinds b;
SET FOREIGN_KEY_CHECKS = 1;
INSERT IGNORE INTO lairs (id, creature_spawn_region, family, faction, lair_template, creature_group, count, spawn_x, spawn_y, spawn_z, spawn_dir_Y, spawn_dir_W)
  SELECT b.id + {lair}, l.creature_spawn_region, l.family, l.faction, b.id + {lair}, b.id + {lair}, l.count, l.spawn_x, l.spawn_y, l.spawn_z, l.spawn_dir_Y, l.spawn_dir_W FROM baz_kinds b INNER JOIN lairs l ON (l.id = @like_lair);
INSERT IGNORE INTO lair_attributes (id, lair_id, attribute_id, value, `order`) SELECT v.id, b.id + {lair}, v.attribute_id, v.value, v.`order` FROM baz_kinds b INNER JOIN lair_attributes v ON (v.lair_id = @like_lair);
DROP TEMPORARY TABLE baz_kinds;
"""


TUNING = """-- A crystal says whose it is: the client's "Owner", and "UNTUNED" as long as it is nobody's. Those that are out there already as well.
INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('crystal_owner', 0, 'A crystal for a lightsaber: the one it is tuned to'),
  ('crystal_owner_id', 1, 'A crystal for a lightsaber: the character it is tuned to');
CREATE TEMPORARY TABLE crystal_kinds (type INT UNSIGNED NOT NULL PRIMARY KEY) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO crystal_kinds SELECT id FROM item_types WHERE id BETWEEN {first} AND {last};
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, k.type, a.id, IF(a.name = 'crystal_owner', '@jedi_spam:crystal_untuned', '0'), '', 6, 0 FROM crystal_kinds k INNER JOIN attributes a ON (a.name IN ('crystal_owner', 'crystal_owner_id'))
   WHERE NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults h WHERE h.item_type_id = k.type AND h.attribute_id = a.id);
INSERT IGNORE INTO item_attributes (item_id, attribute_id, value, `order`)
  SELECT i.id, a.id, IF(a.name = 'crystal_owner', '@jedi_spam:crystal_untuned', '0'), 6 FROM crystal_kinds k INNER JOIN items i ON (i.item_type = k.type) INNER JOIN attributes a ON (a.name IN ('crystal_owner', 'crystal_owner_id'))
   WHERE NOT EXISTS (SELECT 1 FROM item_attributes h WHERE h.item_id = i.id AND h.attribute_id = a.id);
DROP TEMPORARY TABLE crystal_kinds;
"""


def lairs():
    first = NPC["Mite"] + 10
    print(BAZ_NITCH.format(first=first, second=first + 1, lair=30101 - first))


def main():
    if "--names" in sys.argv:
        names("trials_sql.py", (("TrialPeople", "Who takes part in the trials (non_persistent_npcs).", NPC), ("TrialTalks", "Their talks (conversations).", camel(TALK))))
        return
    print(HEAD)
    people(PEOPLE, NPC, TALK)
    talks(trial_talks.TALKS, TALK, (FIRST_BATCH, FIRST_OPTION), "the trials")
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST, "'padawan_trials'", 1, 0)], "how far he is; and the robe at the end")
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen", [(QUEST, 9000, 0, "'item'", "''", 7,
           "(SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/wearables/robe/shared_robe_jedi_padawan.iff')", 1, 0, 0)])
    lairs()
    print(TUNING.format(first=ITEM["ColorCrystal12"], last=ITEM["ColorCrystal30"]))


if __name__ == "__main__":
    main()
