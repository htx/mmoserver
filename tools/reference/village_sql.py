#!/usr/bin/env python3
"""Writes migration 367, the Village and the way to it (docs/VILLAGE.md), and the numbers that its scripts know people, things and talks by:

    python3 tools/reference/village_sql.py > mmoserverdb/migrations/367_village.sql
    python3 tools/reference/village_sql.py --names > data/script/jedi/names.cs

What people say is the client's (keys only, village_talks.py); so are the journal, the things and the experience a skill costs.
"""
import re
import sys

import village_talks

# Ranges of their own, far from what the database gives by itself.
FIRST_QUEST, FIRST_NPC, FIRST_ITEM, FIRST_CONVERSATION, FIRST_OPTION, FIRST_BATCH, FIRST_EVENT = 12801, 25001, 9301, 2811, 304001, 304001, 300
SCRIPTED = 13

HEAD = """-- The Village and the way to it (docs/VILLAGE.md), written by tools/reference/village_sql.py: edit that, not this. Who is asked by the old
-- man, the people and the enemies, what they say (keys of the client's texts), the things, the quests of the four phases with the client's
-- journal, and the clock of the phases. data/script/jedi does the rest.
--
-- Needs migrations 230 and 240. Safe to run twice; without it nobody hears of the Force.
USE swganh;
"""


def q(text):
    return "'" + str(text).replace("\\", "\\\\").replace("'", "''") + "'"


def insert(table, columns, rows, note=""):
    if note:
        print("-- " + note)
    print(f"INSERT IGNORE INTO {table} ({columns}) VALUES")
    print(",\n".join("  (" + ", ".join(str(v) for v in row) + ")" for row in rows) + ";\n")


def attributes(table, key, rows, more="", values=""):
    """rows: (id, attribute's name, value); by the attributes' names, whose numbers are the database's."""
    print(f"INSERT IGNORE INTO {table} ({key}, attribute_id, {more})\n  SELECT v.id, a.id, {values} FROM (")
    print("\n    UNION ALL ".join(("    " if n == 0 else "") + (f"SELECT {i} AS id, {q(a)} AS name, {q(v)} AS value" if n == 0 else f"SELECT {i}, {q(a)}, {q(v)}")
                                for n, (i, a, v) in enumerate(rows)))
    print("  ) v INNER JOIN attributes a ON (a.name = v.name);\n")


# =========================
# settings
# =========================

SETTINGS = [
    ("hologrind", 0, "1: nobody needs badges; each character has a secret list of professions, and mastering all of them makes the old man come"),
    ("professions", 5, "how many are on that list; holocrons name all but the last"),
    ("badges_master", 1, "players'' guides, August to December 2004"),
    ("badges_content", 2, "The guides say 5, of the theme parks of Jabba, Nym and both sides, the two of the Warren and nine of the Corvette. As long as a character can only earn two of them here (Jabba''s and his side''s), 2: our own choice"),
    ("badges_exploration_jedi", 3, "players'' guides, August to December 2004"),
    ("badges_exploration_dangerous", 2, "players'' guides, August to December 2004"),
    ("badges_exploration_easy", 5, "players'' guides, August to December 2004"),
    ("visit_least_seconds", 3600, "Reconstructed: how long until the old man, or the ones who are after the crystal, come"),
    ("visit_most_seconds", 259200, "within three days: players'' guides, September to December 2004"),
    ("visit_stays_seconds", 180, "Reconstructed: how long the old man waits to be spoken to"),
    ("phase_seconds", 1814400, "three weeks: players'' guides, September to December 2004"),
    ("raid_seconds", 3600, "the last phase: the Shadows come for an hour (players'' guide, 2 December 2004)"),
    ("raid_pause_seconds", 1800, "and then there is half an hour of peace (players'' guide, 2 December 2004; another says every two hours)"),
    ("camps_a_day", 3, "how many camps Dageerin knows before one has to come back the next day (players'' guides)"),
    ("day_seconds", 86400, "24 hours: players'' guides"),
    ("crafters", 100, "Reconstructed: how many can work on the defenses, or the shields, in one phase; that there was a limit is in the guides"),
    ("commander_seconds", 3600, "less than an hour until the poison has done its work: client, fs_quest_village.stf"),
    ("shield_seconds", 3600, "Reconstructed: how long a shield stays down"),
    ("exit_branches", 6, "client, jedi_spam.stf (revoke_force_sensitive)"),
]

# Experience that Paemos takes for one of the Force: players' guide, 2 December 2004. Not: Jedi, shipwrights, pilots.
RATIOS = {
    "fs_combat fs_reflex": {"bountyhunter": 1, "combat_general": 3, "squadleader": 90, **{f"combat_{k}": 30 for k in (
        "meleespecialize_onehand", "meleespecialize_polearm", "meleespecialize_twohand", "meleespecialize_unarmed",
        "rangedspecialize_carbine", "rangedspecialize_pistol", "rangedspecialize_rifle", "rangedspecialize_heavy")}},
    "fs_senses": {"bio_engineer_dna_harvesting": 3, "political": 3, "slicing": 3, "merchant": 4, "camp": 5, "imagedesigner": 7, "scout": 8,
                  "creaturehandler": 9, "dance": 10, "music": 10, "entertainer_healing": 10, "resource_harvesting_inorganic": 10, "medical": 10, "trapping": 25},
    "fs_crafting": {"crafting_bio_engineer_creature": 4, "crafting_general": 8, "crafting_structure_general": 35, **{f"crafting_{k}": 5 for k in (
        "clothing_armor", "clothing_general", "droid_general", "food_general", "medicine_general", "spice", "weapons_general")}},
}

TABLES = """CREATE TABLE IF NOT EXISTS jedi_settings (
  name VARCHAR(40) NOT NULL PRIMARY KEY,
  value BIGINT NOT NULL,
  source VARCHAR(400) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='read every minute';

CREATE TABLE IF NOT EXISTS village_phase (
  id TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  number INT UNSIGNED NOT NULL COMMENT 'counts on for ever: 0 is the first of the four, 4 the first again',
  begun_at BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='one row; sf_VillagePhase lets it go on';
INSERT IGNORE INTO village_phase (id, number, begun_at) VALUES (1, 0, UNIX_TIMESTAMP());

CREATE TABLE IF NOT EXISTS character_force_path (
  character_id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY,
  eligible_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'since then the old man looks for him; 0: not yet',
  visit_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the next visit, by whomever, comes after that',
  CONSTRAINT fk_force_path_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS character_force_professions (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  place TINYINT UNSIGNED NOT NULL,
  badge_id INT(11) UNSIGNED NOT NULL COMMENT 'of the master',
  PRIMARY KEY (character_id, place),
  UNIQUE KEY uk_force_professions (character_id, badge_id),
  CONSTRAINT fk_force_professions_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='jedi_settings.hologrind: secret';

CREATE TABLE IF NOT EXISTS force_experience (
  force_type VARCHAR(32) NOT NULL,
  xp_type VARCHAR(64) NOT NULL,
  ratio INT UNSIGNED NOT NULL COMMENT 'so many for one',
  PRIMARY KEY (force_type, xp_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='what Paemos turns into what';

-- Each contribution to what the crafters of the second and third phase build together.
CREATE TABLE IF NOT EXISTS village_contributions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  phase INT UNSIGNED NOT NULL COMMENT 'village_phase.number',
  character_id BIGINT(20) UNSIGNED NOT NULL,
  part VARCHAR(40) NOT NULL,
  item_id BIGINT(20) UNSIGNED NOT NULL,
  quality FLOAT NOT NULL COMMENT '0 to 1',
  UNIQUE KEY uk_contributions_item (item_id),
  KEY ix_contributions_phase (phase, character_id),
  CONSTRAINT fk_contributions_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS village_prizes (
  phase INT UNSIGNED NOT NULL,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  uses INT UNSIGNED NOT NULL,
  given TINYINT(1) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (phase, character_id),
  CONSTRAINT fk_prizes_character FOREIGN KEY (character_id) REFERENCES characters (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='the best crafters of a phase; given out when they are met';

-- Rows of the client's journal (datatables/player/quests) that a quest shows: at a step, or with 0 as long as he is on it. Those of the
-- steps behind him are completed, and all when it is done.
CREATE TABLE IF NOT EXISTS quest_journal_rows (
  quest_id INT(10) UNSIGNED NOT NULL,
  step INT NOT NULL,
  journal_row SMALLINT(5) UNSIGNED NOT NULL,
  PRIMARY KEY (quest_id, step, journal_row)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
"""

FUNCTIONS = """DROP FUNCTION IF EXISTS `sf_VillagePhase`;
DROP FUNCTION IF EXISTS `sf_ForceConvert`;
DROP FUNCTION IF EXISTS `sf_VillageContribute`;

DELIMITER $$

CREATE FUNCTION `sf_VillagePhase`() RETURNS varchar(64) CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- The Village's clock (docs/VILLAGE.md): lets the phases that are over go by, and gives "number begun_at length". Every zone asks for it;
-- whoever asks first after the end of a phase begins the next, so it goes on whichever zones run, and after a time without any.
--

  DECLARE length BIGINT DEFAULT 1814400;
  DECLARE now BIGINT DEFAULT UNIX_TIMESTAMP();
  DECLARE answer VARCHAR(64) CHARSET utf8 DEFAULT '';

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT GREATEST(s.value, 10) INTO length FROM jedi_settings s WHERE s.name = 'phase_seconds';
  UPDATE village_phase p SET p.number = p.number + FLOOR((now - p.begun_at) / length), p.begun_at = p.begun_at + FLOOR((now - p.begun_at) / length) * length
   WHERE p.id = 1 AND p.begun_at + length <= now;
  SELECT CONCAT(p.number, ' ', p.begun_at, ' ', length) INTO answer FROM village_phase p WHERE p.id = 1 FOR UPDATE;     -- as it is now: another zone may just have changed it

  RETURN answer;

END $$

CREATE FUNCTION `sf_ForceConvert`(who BIGINT(20) UNSIGNED, from_type VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci, amount INT, into_type VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci) RETURNS varchar(64) CHARSET utf8 SQL SECURITY INVOKER
BEGIN

--
-- Turns experience of a profession into experience of the Force (force_experience): both or neither. Only as much as makes whole ones, and as
-- fits under the limit. Gives "taken given", or "0 0" with nothing changed.
--

  DECLARE each_one INT DEFAULT 0;
  DECLARE from_id INT DEFAULT NULL;
  DECLARE into_id INT DEFAULT NULL;
  DECLARE most BIGINT DEFAULT 0;
  DECLARE has BIGINT DEFAULT 0;
  DECLARE had BIGINT DEFAULT 0;
  DECLARE gives BIGINT DEFAULT 0;

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT f.ratio INTO each_one FROM force_experience f WHERE f.force_type = into_type AND f.xp_type = from_type;
  SELECT x.id INTO from_id FROM xp_types x WHERE x.xp_type = from_type;
  SELECT x.id, x.def_cap INTO into_id, most FROM xp_types x WHERE x.xp_type = into_type;
  IF each_one < 1 OR from_id IS NULL OR into_id IS NULL THEN
    RETURN '0 0';
  END IF;

  INSERT INTO character_xp (character_id, xp_id, value) VALUES (who, into_id, 0) ON DUPLICATE KEY UPDATE value = value;
  SELECT c.value INTO has FROM character_xp c WHERE c.character_id = who AND c.xp_id = from_id FOR UPDATE;
  SELECT c.value INTO had FROM character_xp c WHERE c.character_id = who AND c.xp_id = into_id FOR UPDATE;
  SET gives = LEAST(FLOOR(LEAST(amount, has) / each_one), most - had);
  IF gives < 1 THEN
    RETURN '0 0';
  END IF;
  UPDATE character_xp c SET c.value = c.value + IF(c.xp_id = into_id, gives, -gives * each_one) WHERE c.character_id = who AND c.xp_id IN (from_id, into_id);

  RETURN CONCAT(gives * each_one, ' ', gives);

END $$

CREATE FUNCTION `sf_VillageContribute`(who BIGINT(20) UNSIGNED, phase_now INT UNSIGNED, part_name VARCHAR(40) CHARSET utf8 COLLATE utf8_general_ci, item BIGINT(20) UNSIGNED, how_good FLOAT) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- A crafter gives one of his things to the Village's project: it is gone and counted, both or neither. Gives how many he has given in this
-- phase by now, or -1: it isn't in his inventory (any more).
--

  DECLARE given INT DEFAULT 0;

  DELETE FROM items WHERE id = item AND parent_id = who + 1;
  IF ROW_COUNT() < 1 THEN
    RETURN -1;
  END IF;
  INSERT INTO village_contributions (phase, character_id, part, item_id, quality) VALUES (phase_now, who, part_name, item, how_good);
  SELECT COUNT(*) INTO given FROM village_contributions c WHERE c.phase = phase_now AND c.character_id = who;

  RETURN given;

END $$

DELIMITER ;
"""

# =========================
# the people and the enemies
# =========================

POOLS = ("creature_health", "creature_action", "creature_mind", "creature_constitution", "creature_focus", "creature_quickness",
         "creature_stamina", "creature_strength", "creature_willpower")
CARBINE, PISTOL, RIFLE, SWORD, SABER = (
    "object/weapon/ranged/carbine/shared_carbine_dh17.iff", "object/weapon/ranged/pistol/shared_pistol_dl44.iff",
    "object/weapon/ranged/rifle/shared_rifle_t21.iff", "object/weapon/melee/sword/shared_sword_02.iff",
    "object/weapon/melee/sword/shared_sword_lightsaber_vader.iff")
KINDS = ("elemental_acid", "blast", "elemental_cold", "elemental_electrical", "energy", "elemental_heat", "kinetic", "stun")


def person(model, name, talk="", **more):
    """Somebody who doesn't fight: health for a stray shot."""
    return dict(model=model, name=name, talk=talk, level=1, ham=(3000, 3000), more=more)


def shadow(model, name, level, ham, damage, hit, weapon, armor, xp, aggressive=1, **more):
    values = {"creature_damage_min": damage[0], "creature_damage_max": damage[1], "creature_tohit": hit, "creature_xp": xp, "creature_social_group": "Sith Shadows",
              "creature_group_assist": 1, "Pack": 1, "creature_is_aggressive": aggressive, "creature_weapon": weapon, "creature_humanoid": 1, "killer": 1,
              "creature_damage_max_range": {CARBINE: 50, PISTOL: 50, RIFLE: 64}.get(weapon, 5)}
    if armor:
        values.update({f"cat_armor_effectiveness.armor_eff_{kind}": armor for kind in KINDS})
    return dict(model="dressed_" + model, name=name, talk="", level=level, ham=ham, more={**values, **more})


def several(key, models, *what, **more):
    """The same strength, other bodies."""
    return {f"{key}{n}": shadow("sith_shadow_" + model, *what, **more) for n, model in enumerate(models, 1)}


# How strong: players' guides of October to December 2004 (13,000, 15,000, 50,000 and 13,000 points, resistances of 70 to 80, a thug's shot up to 3,000 with
# a special); the levels: the game's wiki. The first ones, of levels 5 and 15: "very easily defeated". Damage and experience are reconstructed: our creatures' of that level.
PEOPLE = {
    "OldMan": person("fs_village_oldman", "fs_intro_oldman", "OLD_MAN"),
    "Woman": person("fs_village_intro_woman", "fs_intro_female", "WOMAN"),
    "Elder": person("fs_village_elder", "fs_villager_elder", "ELDER"),
    "Elder1": person("fs_village_elder", "fs_villager_elder", "ELDER_1"),
    "Elder2": person("fs_village_elder", "fs_villager_elder", "ELDER_2"),
    "Elder3": person("fs_village_elder", "fs_villager_elder", "ELDER_3"),
    "Elder4": person("fs_village_elder", "fs_villager_elder", "ELDER_4"),
    "Paemos": person("fs_converter", "fs_villager_convert", "PAEMOS"),
    "Noldan": person("fs_trainer", "trainer_fs", "NOLDAN"),
    "Captain1": person("fs_village_captain", "fs_villager_captain", "PATROL"),
    "Captain2": person("fs_village_captain", "fs_villager_captain", "SARGUILLO_2"),
    "Captain3": person("fs_village_captain", "fs_villager_captain", "COMMANDERS"),
    "Captain4": person("fs_village_captain", "fs_villager_captain", "ASSAULT"),
    "Whip": person("fs_village_whip", "whip", "WHIP"),
    "Medic1": person("fs_village_medic", "fs_villager_medic", "SIVARRA"),
    "Medic4": person("fs_village_medic", "fs_villager_medic", "SUPPORT"),
    "Droid": dict(model="21b_surgical_droid", name="fs_surgical_droid_21b", talk="DROID", level=1, ham=(3000, 3000), more={}),
    "Quharek1": person("fs_village_quharek", "quharek", "QUHAREK"),
    "Quharek2": person("fs_village_quharek", "quharek", "FOREMAN_2"),
    "Quharek3": person("fs_village_quharek", "quharek", "FOREMAN_3"),
    "Quharek4": person("fs_village_quharek", "quharek", "QUHAREK_4"),
    "Lifter2": dict(model="cll8_binary_load_lifter", name="qtqc", file="npc_name", talk="LIFTER_2", level=1, ham=(3000, 3000), more={}),
    "Lifter3": dict(model="cll8_binary_load_lifter", name="qtqc", file="npc_name", talk="LIFTER_3", level=1, ham=(3000, 3000), more={}),
    "Dageerin2": person("fs_village_sad", "fs_villager_sad1", "DAGEERIN"),
    "Dageerin3": person("fs_village_sad", "fs_villager_sad2", "DAGEERIN_2"),
    "Eozlin": person("fs_village_surveyor", "fs_villager_surveyor", "EOZLIN"),
    "Engineer": person("commoner_fat_human_male_01", "fs_villager_engineer", "ENGINEER"),
    "GadgetMan": person("commoner_old_human_male_02", "quest_gadget_specialist", "GADGETS"),
    "Farmer": person("fs_village_farmer", "fs_villager_farmer", "FARMER"),
    "Villager1": person("commoner_old_human_male_01", "fs_villager_male", "FATHER"),
    "Villager2": person("commoner_naboo_human_female_01", "fs_villager_female", "PLANTER"),
    "Villager3": person("commoner_naboo_twilek_female_01", "fs_villager_female", "CHILD"),
    "Villager4": person("commoner_naboo_moncal_male_01", "fs_villager_male", "TRADER"),
    "Villager5": person("commoner_naboo_zabrak_male_01", "fs_villager_male"),
    "Villager6": person("commoner_naboo_bothan_female_01", "fs_villager_female"),
    "Wounded1": person("commoner_naboo_human_male_01", "fs_villager_wounded"),
    "Wounded2": person("commoner_naboo_moncal_male_02", "fs_villager_wounded"),
    "Prisoner1": person("commoner_naboo_human_male_01", "fs_villager_male", "PRISONER"),
    "Prisoner2": person("commoner_naboo_human_female_01", "fs_villager_female", "PRISONER"),
    "MouseDroid": dict(model="mouse_droid", name="fs_villager_generic", talk="", level=1, ham=(3000, 3000), more={}),
    # the ones who are after the crystal, and their camp
    **several("Punk", ["hum_m_01", "rodian_m_01", "zab_m_01", "aqualish_m_01"], "shadow_punk", 10, (900, 1100), (60, 80), 26, CARBINE, 0, 356),
    # the first phase, and the camps of the second and third
    **several("Outlaw", ["hum_m_02", "rodian_f_01", "nikto_m_01", "trn_m_01"], "shadow_outlaw", 15, (2200, 2800), (130, 150), 30, CARBINE, 0, 1210),
    **several("Pirate", ["hum_m_03", "zab_m_02", "aqualish_m_02", "trn_m_02"], "shadow_pirate", 30, (7400, 9000), (280, 290), 38, CARBINE, 10, 4169),
    **several("Taskmaster", ["hum_m_nco", "nikto_m_nco", "zab_f_nco"], "shadow_nco", 80, (12000, 14000), (560, 780), 62, CARBINE, 70, 13500),
    # the strong ones: patrols, bases and raids
    **several("StrongOutlaw", ["hum_f_01", "rodian_m_02", "nikto_m_02", "zab_f_01"], "shadow_outlaw_nonaggro", 60, (12000, 14000), (450, 600), 55, CARBINE, 60, 11500),
    **several("StrongPirate", ["hum_f_02", "zab_m_03", "aqualish_f_01", "trn_m_03"], "shadow_pirate_nonaggro", 85, (14000, 16000), (580, 800), 64, CARBINE, 60, 14300),
    **several("StrongThug", ["hum_f_03", "nikto_m_03", "aqualish_f_02", "zab_f_02"], "shadow_thug_nonaggro", 100, (47000, 53000), (750, 1150), 75, RIFLE, 80, 24000),
    **several("Mercenary", ["trn_f_01", "rodian_f_02"], "shadow_mercenary", 77, (13000, 15000), (550, 760), 62, CARBINE, 60, 13000),
    "Commander": shadow("sith_shadow_hum_m_nco", "shadow_mercenary_nofaction", 60, (12000, 14000), (450, 600), 55, PISTOL, 0, 0, aggressive=0),
    "Mellichae": shadow("fs_village_enemy_mellichae", "mellichae", 85, (52000, 58000), (700, 1000), 75, SABER, 80, 26000),
    "Daktar": shadow("fs_village_enemy_daktar", "daktar_bloodmoon", 80, (24000, 26000), (600, 850), 68, RIFLE, 80, 16000),
    # what doesn't move but can be shot at
    "Crystal": dict(model="object/tangible/jedi/shared_power_shrine.iff", name="power_shrine_n", file="quest/force_sensitive/utils", talk="", level=1, family=7,
                    ham=(40000, 40000), more={"creature_xp": 0}),
    "CrystalRed": dict(model="object/tangible/jedi/shared_power_shrine_red.iff", name="power_shrine_n", file="quest/force_sensitive/utils", talk="", level=1, family=7,
                       ham=(40000, 40000), more={"creature_xp": 0}),
}
NPC = {key: FIRST_NPC + n for n, key in enumerate(PEOPLE)}
TALK = {name: FIRST_CONVERSATION + n for n, name in enumerate(village_talks.TALKS)}


def people(PEOPLE=PEOPLE, NPC=NPC, TALK=TALK):
    rows, values = [], []
    for key, who in PEOPLE.items():
        model = who["model"] if who["model"].startswith("object/") else "object/mobile/shared_" + ("dressed_" if not who["model"].startswith(("dressed_", "21b", "cll8", "mouse")) else "") + who["model"] + ".iff"
        rows.append((NPC[key], who.get("family", 8), 1, 1, q(model), q(who["name"]), q(who.get("file", "mob/creature_names")), who["level"], who.get("faction", 1), 0, 0, 0, 1))
        low, high = who["ham"]
        mine = {pool: (low + high) // 2 for pool in POOLS}
        mine.update({"creature_ham_min": low, "creature_ham_max": high, "creature_is_roaming": 0, "creature_is_aggressive": 0, **who["more"]})
        if who["talk"]:
            mine["base_conversation"] = TALK[who["talk"]]
        values += [(NPC[key], name, value) for name, value in mine.items()]
    insert("non_persistent_npcs", "id, family, species_id, loot_group_id, type, stf_variable_id, stf_file_id, level, faction, posture, moodID, state, scale", rows, "who is there")
    attributes("non_persistent_npc_attributes", "npc_id", values, "value, `order`", "v.value, 0")


# =========================
# things
# =========================

FS, LOOT, COL = "item/quest/force_sensitive/shared_", "loot/quest/force_sensitive/", "loot/collectible/"
UTIL, INTRO, CAMP = "quest/force_sensitive/utils", "quest/force_sensitive/intro", "fs_quest_village"


# The satellite tracking device: what goes into the kit (the client's obj_attr_n). Six are looted, as those of the other kits; four come from artisans.
LOOTED_PARTS = [f"assembly_bracket_0{n}" for n in (1, 2, 3)] + [f"case_0{n}" for n in (1, 2, 3)]
CRAFTED_PARTS = {"control_unit": "electronic_control_unit", "energy_distributor": "electronic_energy_distributor", "memory_module": "electronics_memory_module", "sensor_suite": "micro_sensor_suite"}
KIT_SLOTS = ["fs_tracking_device_" + part for part in [*LOOTED_PARTS, *CRAFTED_PARTS]]


def named(path, name, file="item", detail=None, trade=True, category=8205, family=9, **more):
    """file: the names' text file without _n, or (names, details)."""
    files = file if isinstance(file, tuple) else (file + "_n", file + "_d")
    return dict(path=path, name=name, detail=detail or name, files=files, trade=trade, category=category, family=family, more=more)


THINGS = {
    "Crystal": named(LOOT + "sharred_force_crystal", "crystal_name", (INTRO, INTRO), "crystal_detail", trade=False),
    "WaypointDisk": named(LOOT + "sharred_waypoint_datapad", "waypoint_datapad_name", (INTRO, INTRO), "datapad_detail", trade=False),
    "CampDisk": named(LOOT + "shared_theater_datapad", "datapad_name", (INTRO, INTRO), "datapad_detail", trade=False),
    "Holocron": named("jedi/shared_jedi_holocron_light", "holocron_light"),
    "SithHolocron": named("jedi/shared_jedi_holocron_dark", "holocron_dark"),
    # rewards
    "Banner": named(FS + "fs_village_bannerpole_s01", "fs_village_bannerpole_s01_n", ("quest/force_sensitive/fs_patrol",) * 2, "fs_village_bannerpole_s01_d"),
    "Sculpture1": named(FS + "fs_sculpture_1", "fs_sculpture_1"),
    "Sculpture2": named(FS + "fs_sculpture_2", "fs_sculpture_2"),
    "Sculpture3": named(FS + "fs_sculpture_3", "fs_sculpture_3"),
    "Sculpture4": named(FS + "fs_sculpture_4", "fs_sculpture_4"),
    "Pendant": named("wearables/necklace/shared_necklace_ice_pendant", "necklace_ice_pendant", ("wearables_name", "wearables_detail"), category=16777228, family=7,
                     **{"cat_skill_mod_bonus.@stat_n:combat_medicine_experimentation": 5}),
    "HealthCrystal": named(FS + "fs_buff_item", "fs_buff_item", ready_at=0),
    "MindCrystal": named(FS + "fs_buff_item", "fs_buff_item", ready_at=0),
    "SurveyTool": named("survey_tool/shared_survey_tool_inorganic", "survey_tool_inorganic", family=1),
    "Stimulant": named("skill_buff/shared_skill_buff_ranged_defense", "ranged_defense", "skill_buff", counter_uses_remaining=5),
    "BactaTank": named(FS + "bacta_tank", "bacta_tank_n", ("quest/force_sensitive/fs_medic",) * 2, "bacta_tank_d"),
    "CyborgArm": named(FS + "fs_mellichae_cyborg_arm", "fs_mellichae_cyborg_arm"),
    "PlantSmall": named("loot/plant_grow/shared_plant_stage_1", "plant_stage_1", ("plant_grow",) * 2, "plant_stage_1_d", plant_data="", plant_size=0),
    "PlantMedium": named("loot/plant_grow/shared_plant_stage_2", "plant_stage_2", ("plant_grow",) * 2, "plant_stage_2_d", plant_data="", plant_size=0),
    "PlantLarge": named("loot/plant_grow/shared_plant_stage_3", "plant_stage_3", ("plant_grow",) * 2, "plant_stage_3_d", plant_data="", plant_size=0),
    "PlantDead": named("loot/plant_grow/shared_plant_stage_dead", "plant_stage_dead", ("plant_grow",) * 2, "plant_stage_dead_d"),
    "Melon": named("item/plant/shared_force_melon", "force_melon", ("food_name", "food_detail")),
    "Lathe": named("powerup/weapon/fs_quest_sad/shared_melee_speed_quest", "weapon_melee_speed_quest", ("powerup_n", "powerup_d"), counter_uses_remaining=500),
    # what the Shadows carry for the crafters
    "Endrine": named("loot/quest/shared_endrine", "endrine", res_malleability=640, res_quality=700, res_toughness=720),
    "Rudic": named("loot/quest/shared_rudic", "rudic", res_conductivity=710, res_decay_resist=650, res_quality=700, res_shock_resistance=680),
    "Ardanium": named("loot/quest/shared_ardanium_ii", "ardanium_ii", res_potential_energy=760, res_quality=700),
    "Ostrine": named("loot/quest/shared_ostrine", "ostrine", res_malleability=600, res_quality=690, res_conductivity=640),
    "WindCrystal": named("loot/quest/shared_wind_crystal", "wind_crystal", res_potential_energy=800, res_quality=720, res_malleability=500),
    # the quests'
    "SupplyCrate": named(FS + "fs_reflex_supply_crate", "fs_reflex_supply_crate", "quest_item", trade=False),
    "FrequencyDisk": named(LOOT + "shared_camp_frequency_datapad", "frequency_datapad_name", (CAMP, CAMP), "frequency_datapad_detail", trade=False, camp_letter=0),
    "BaseDisk": named(LOOT + "shared_camp_waypoint_datapad", "waypoint_datapad_name", (CAMP, CAMP), "waypoint_datapad_detail", trade=False, camp_letter=0),
    "Remote": named(LOOT + "shared_camp_remote", "remote_name", (CAMP, CAMP), "remote_detail", trade=False, camp_letter=0),
    "BrokenProcessor": named(FS + "fs_craft_puzzle_config_processor", "fs_craft_puzzle_config_processor", "quest_item", trade=False),
    "BrokenGyro": named(FS + "fs_craft_puzzle_gyro_receiver", "fs_craft_puzzle_gyro_receiver", "quest_item", trade=False),
    "BrokenAmplifier": named(FS + "fs_craft_puzzle_signal_amp", "fs_craft_puzzle_signal_amp", "quest_item", trade=False),
    "BrokenArray": named(FS + "fs_craft_puzzle_solid_state_array", "fs_craft_puzzle_solid_state_array", "quest_item", trade=False),
    "TrackingKit": named(COL + "kits/shared_fs_tracking_device_kit", "fs_tracking_device_kit", "collectible_loot_items", contents="0/10", **{slot: "No" for slot in KIT_SLOTS}),
    "TrackingDevice": named(COL + "collectible_rewards/shared_fs_tracking_device", "fs_tracking_device", "collectible_loot_items", trade=False),
    "ComputerCore": named(FS + "fs_crafting4_computer_core", "fs_crafting4_computer_core", "quest_item", trade=False, core_wires="", core_answer="", core_tested=""),
    "RadiationSensor": named("mission/shared_mission_datadisk", "data_geiger_counter", trade=False),
    # what crafters make: the drafts are in village_schematics_sql.py
    "Processor": named(FS + "fs_craft_puzzle_config_processor", "fs_craft_puzzle_config_processor", "quest_item"),
    "Gyro": named(FS + "fs_craft_puzzle_gyro_receiver", "fs_craft_puzzle_gyro_receiver", "quest_item"),
    "Amplifier": named(FS + "fs_craft_puzzle_signal_amp", "fs_craft_puzzle_signal_amp", "quest_item"),
    "Array": named(FS + "fs_craft_puzzle_solid_state_array", "fs_craft_puzzle_solid_state_array", "quest_item"),
    "HealPack": named(FS + "fs_medic_puzzle_heal_pack", "fs_medic_puzzle_heal_pack", ("medicine_name", "medicine_detail")),
    **{key: named(f"component/{folder}/shared_{name}", name, ("community_crafting_n", "community_crafting_d"), family=13) for key, folder, name in (
        ("RefinedEndrine", "structure", "refined_endrine"), ("RefinedRudic", "structure", "refined_rudic"), ("RefinedArdanium", "structure", "refined_ardanium_ii"),
        ("WallModule", "structure", "reinforced_wall_module"), ("Turret", "structure", "lightweight_turret"), ("TurretHardware", "structure", "lightweight_turret_hardware"),
        ("TurretElectronics", "structure", "lightweight_turret_electronics"), ("Endrost", "chemistry", "endrost"), ("ShieldHousing", "structure", "shield_housing"),
        ("PowerSupply", "structure", "power_supply"), ("UnitComputer", "structure", "unit_computer"), ("Regulator", "structure", "regulator"), ("Connections", "structure", "connections"),
        ("PrimaryComputer", "structure", "primary_computer"))},
    "SaberTool": named("crafting/station/shared_jedi_tool", "jedi_tool_name", ("crafting", "crafting_detail"), counter_uses_remaining=5),
    # the colours with names, one for each time the third phase comes
    **{f"ColorCrystal{n}": named("component/weapon/lightsaber/shared_lightsaber_module_force_crystal", "force_crystal", "craft_weapon_ingredients", color=f"@jedi_spam:saber_color_{n}") for n in range(12, 31)},
}
THINGS.update({f"TrackingPart{n}": named(COL + "collectible_parts/shared_fs_tracking_device_" + part, "fs_tracking_device_" + part, "collectible_loot_items", category=8203)
               for n, part in enumerate(LOOTED_PARTS, 1)})
ITEM = {key: FIRST_ITEM + n for n, key in enumerate(THINGS)}
# This one is there already, and works.
ITEM["SurveyTool"] = 9
OWN_ATTRIBUTES = [("ready_at", "A focused crystal: before this time (seconds since 1970) it does nothing"), ("camp_letter", "Which of the Shadows'' camps it belongs to"),
                  ("plant_data", "An Aurilian plant: what it has and what it likes"), ("plant_size", "An Aurilian plant: how far it has grown"),
                  ("core_wires", "A computer core: how it is wired"), ("core_answer", "A computer core: how it should be"), ("core_tested", "A computer core: how often it was tested")]


def things():
    insert("attributes", "name, internal, attribute_internal_description", [(q(name), 1, "'" + what + "'") for name, what in OWN_ATTRIBUTES] + [(q(slot), 0, "'A loot kit: this part is in'") for slot in KIT_SLOTS] + [("'color'", 0, "'The colour of a lightsaber crystal'")])
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(ITEM[k], q("object/tangible/" + t["path"] + ".iff"), q(t["name"]), q(t["files"][0]), q(t["detail"]), q(t["files"][1]), t["category"], "'0'", 0, "'No'", 0, 0)
            for k, t in THINGS.items() if ITEM[k] >= FIRST_ITEM], "things")
    values = []
    for key, t in THINGS.items():
        if ITEM[key] < FIRST_ITEM:
            continue
        values += [(ITEM[key], "volume", 1), (ITEM[key], "original_name", f"@{t['files'][0]}:{t['name']}")]
        values += [(ITEM[key], "no_trade", 1)] if not t["trade"] else []
        values += [(ITEM[key], a, v) for a, v in t["more"].items()]
        if key == "Pendant":
            values += [(ITEM[key], "equipped", 0), (ITEM[key], "condition", "1000/1000"), (ITEM[key], "insured", 0)]
    attributes("item_family_attribute_defaults", "item_type_id", values, "family_id, attribute_value, attribute_value_max, attribute_order, attribute_type",
               f"CASE WHEN v.id = {ITEM['Pendant']} THEN 7 WHEN v.id IN ({', '.join(str(ITEM[k]) for k, t in THINGS.items() if t['family'] == 13)}) THEN 13 ELSE 9 END, v.value, '', IF(a.name = 'volume', 3, 5), 0")


# =========================
# talks
# =========================

def talks(TALKS=village_talks.TALKS, TALK=TALK, first=(FIRST_BATCH, FIRST_OPTION), what="the Village", share=True):
    """`share`: the same answer of a talk is one row; without it each page has its answers in the order in which they are given."""
    if TALKS is village_talks.TALKS:
        insert("conversation_event_types", "id, description", [(FIRST_EVENT + n, q(f"the Village: {n}, what it is says the talk''s script".replace("''", "'"))) for n in range(1, 41)],
               "what people say: 300 + n is event n of village_talks.py")
    conversations, pages, options, batches = [], [], [], []
    batch, option = first
    known = {}
    for name, (file, texts) in TALKS.items():
        conversations.append((TALK[name], q(what + ": " + name.lower().replace("_", " "))))
        for number, (text, answers) in texts.items():
            mine = 0
            if answers:
                mine = batch
                batch += 1
            for key, event, to in answers:
                answer = (file, key, event, to)
                if answer not in known or not share:
                    known[answer] = option
                    options.append((option, "''", q(file), q(key), FIRST_EVENT + event if event else 0, to))
                    option += 1
                batches.append((mine, known[answer]))
            pages.append((TALK[name], number, "''", q(file), q(text), mine, 0))
    insert("conversations", "id, description", conversations)
    insert("conversation_options", "id, customText, stf_file, stf_variable, event, pageLink", options)
    insert("conversation_option_batches", "id, option_id", batches)
    insert("conversation_pages", "conversation_id, page, customText, stfFile, stfVariable, option_batch, animation", pages)


# =========================
# quests
# =========================

THIS = 1000                                                         # a step that is only ever behind him: its rows show when all is done


def alone(step, *rows):
    return [(step, row) for row in rows]


def in_order(first, last, start=1):
    return [(start + n, row) for n, row in enumerate(range(first, last + 1))]


def five(find, meet, bring):
    """Five times the same three steps, 1 to 15."""
    return [(3 * n + k, row) for n in range(5) for k, rows in enumerate((find, meet, bring), 1) for row in (rows if isinstance(rows, tuple) else (rows,))]


# name: the client's journal rows (step, row), and what each step pays (step: (kind, what, amount))
QUESTS = {
    "fs_intro": (alone(1, 74) + alone(2, 126) + alone(3, 169) + alone(4, 75) + alone(5, 175) + alone(6, 77, 78), {}),
    "fs_exit": (alone(1, 117) + alone(2, 116), {2: [("CyborgArm", 0)]}),
    # the first phase
    "fs_patrol": ([(0, 164)] + in_order(81, 90) + alone(THIS, 178), {}),
    "fs_patrol_more": ([(0, 164)] + in_order(91, 100) + alone(THIS, 178), {10: [("Banner", 1)]}),
    "fs_rescue": ([(0, 56)] + five(57, 58, (59, 60)) + alone(THIS, 61), {15: [("Sculpture3", 1)]}),
    "fs_medicine": (alone(1, 51), {}),
    "fs_medicine_2": (alone(1, 51) + alone(2, 52), {2: [("Pendant", 1)]}),
    "fs_medicine_3": (alone(1, 51) + alone(2, 53) + alone(THIS, 179), {2: [("PlantSmall", 1)]}),
    "fs_array": ([(0, 70)] + alone(1, 71) + alone(2, 72) + alone(3, 73) + alone(THIS, 186), {3: [("Sculpture4", 1)]}),
    # the second
    "fs_raid": ([(0, 15)] + [(n, 15 + n) for n in range(1, 17)] + alone(THIS, 181), {16: [("Lathe", 1)]}),
    "fs_supplies": ([(0, 63)] + five(64, 65, 66) + alone(THIS, 67), {15: [("HealthCrystal", 1)]}),
    "fs_survey": ([(0, 129)] + in_order(130, 137), {n: [(item, 1)] for n, item in enumerate(
        ["Endrine", "Rudic", "Ardanium", "Ostrine", "Endrine", "Rudic", "Ostrine", "SurveyTool"], 1)}),
    "fs_defenses": ([(0, 173)] + alone(1, 171) + alone(2, 54), {}),
    # the third
    "fs_commander": ([(0, 109)] + alone(2, 110) + alone(3, 111) + alone(4, 113) + alone(THIS, 115), {4: [(f"ColorCrystal{n}", 1) for n in range(12, 31)]}),
    "fs_commander_team": ([], {1: [("MindCrystal", 1)]}),
    "fs_raid_2": ([(0, 33)] + [(n, 33 + n) for n in range(1, 17)] + alone(THIS, 182), {16: [("Stimulant", 1)]}),
    "fs_survey_2": ([(0, 138)] + in_order(139, 146), {n: [(item, 1)] for n, item in enumerate(
        ["Endrine", "WindCrystal", "Ardanium", "Ostrine", "Rudic", "Rudic", "Endrine", "SurveyTool"], 1)}),
    "fs_shields": ([(0, 174)] + alone(1, 172) + alone(2, 55), {}),
    # the fourth
    "fs_assault": ([(0, 103)] + alone(1, 104, 105) + alone(THIS, 127), {1: [("Sculpture1", 1)]}),
    "fs_assault_2": ([(0, 168)] + alone(1, 107, 108) + alone(THIS, 128), {}),
    "fs_support": (alone(1, 101), {}),
    "fs_support_2": (alone(1, 101) + alone(2, 102) + alone(THIS, 180), {2: [("BactaTank", 1)]}),
    "fs_core": ([(0, 118)] + in_order(119, 125) + alone(THIS, 185), {7: [("Sculpture2", 1)]}),
}
QUEST = {name: FIRST_QUEST + n for n, name in enumerate(QUESTS)}


def quests():
    insert("quest_definitions", "quest_id, name, repeatable, wait_seconds", [(QUEST[name], q(name), 0, 0) for name in QUESTS],
           "the quests, their rows in the client's journal, and what they bring")
    insert("quest_journal_rows", "quest_id, step, journal_row", [(QUEST[name], step, row) for name, (rows, _) in QUESTS.items() for step, row in rows])
    insert("quest_rewards", "quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen",
           [(QUEST[name], step, place, "'item'", "''", THINGS[item]["family"], ITEM[item], amount, *((1, 1) if item.startswith("ColorCrystal") else (0, 0))) for name, (_, pays) in QUESTS.items()
            for step, all_ in pays.items() for place, (item, amount) in enumerate(all_) if amount])


def camel(talks):
    return {"".join(w.capitalize() for w in re.split("_", k)): v for k, v in talks.items()}


def names(by="village_sql.py", classes=(("People", "Who takes part (non_persistent_npcs).", NPC), ("Things", "Their things (item_types).", ITEM),
                                        ("Talks", "Their talks (conversations).", camel(TALK))), space="Scripts.Jedi"):
    """What the scripts call them."""
    print(f"namespace {space};\n\n// Written by tools/reference/{by} --names: edit that, not this.\n")
    for title, what, ids in classes:
        print(f"/// <summary>{what}</summary>\ninternal static class {title}\n{{")
        print("    public const int " + ", ".join(f"{k} = {v}" for k, v in ids.items()).replace(", ", ",\n        ") + ";\n}\n")


def main():
    if "--names" in sys.argv:
        names()
        return
    print(HEAD)
    print(TABLES)
    insert("jedi_settings", "name, value, source", [(q(n), v, "'" + s + "'") for n, v, s in SETTINGS])
    insert("force_experience", "force_type, xp_type, ratio", [(q(force), q(kind), ratio) for types, kinds in RATIOS.items() for force in types.split() for kind, ratio in kinds.items()],
           "players' guide, 2 December 2004")
    people()
    things()
    talks()
    quests()
    pool = [("Endrine", 3), ("Rudic", 3), ("Ardanium", 3), ("Ostrine", 2), ("WindCrystal", 2)]
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [("'aurilian'", ITEM[k], 9, w) for k, w in pool] + [("'holocron'", ITEM["Holocron"], 9, 1), ("'holocron'", ITEM["SithHolocron"], 9, 1)],
           "what all Shadows can have; and holocrons, which the Force's own have now and then (wiki: who had them; how often is our own choice)")
    insert("loot_pool_items", "pool, item_type_id, item_family, weight", [("'kit_parts'", ITEM[f"TrackingPart{n}"], 9, 1) for n in range(1, 7)],
           "the looted parts of the satellite tracking device: from any NPC that has those of the other kits")
    insert("loot_kit_parts", "kit_type, slot, part_type", [(ITEM["TrackingKit"], q("fs_tracking_device_" + part), ITEM[f"TrackingPart{n}"]) for n, part in enumerate(LOOTED_PARTS, 1)]
           + [(ITEM["TrackingKit"], q("fs_tracking_device_" + slot), f"(SELECT MIN(id) FROM item_types WHERE object_string = 'object/tangible/component/item/shared_{part}.iff')")
              for slot, part in CRAFTED_PARTS.items()], "the kit makes the tracking device when all of them are in")
    insert("loot_kit_results", "kit_type, result_type", [(ITEM["TrackingKit"], ITEM["TrackingDevice"])])
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source", [
        (3671, "'aurilian'", "'humanoid'", 0.7, 0.35, 3, "NULL", "NULL", 0, "'Sith Shadows'", 0, 65535, "'what: players'' guides, December 2004; how often: our own choice'"),
        (3672, "'holocron'", "'%force_sensitive%'", 0.05, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, "'who: swganh wiki, Holocron; how often: our own choice'"),
        (3673, "'holocron'", "'%force_crystal_hunter%'", 0.05, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, "'who: swganh wiki, Holocron; how often: our own choice'"),
        (3674, "'holocron'", "'%dark_jedi%'", 0.1, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, "'our own choice'"),
        (3675, "'holocron'", "'%force_drifter%'", 0.05, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, "'who: swganh wiki, Holocron; how often: our own choice'")])
    print("-- /checkForceStatus: it tells the script, which is in every zone because of it. The base data has the command, without a script.")
    print("UPDATE command_table SET scripthook = 'script/jedi/path.cs' WHERE commandname = 'checkForceStatus';")
    print("INSERT INTO command_table (id, commandname, characterability, deny_in_states, scripthook, failscripthook, commandgroup, maxrangetotarget, addtocombatqueue, healthcost, actioncost,\n"
          "    mindcost, accuracy_bonus, forcecost, forcecost_multiplier, cbt_spam, deny_in_locomotion, attacker_end_posture)\n"
          "  SELECT MAX(id) + 1, 'checkForceStatus', '', 0, 'script/jedi/path.cs', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, '', 0, '' FROM command_table"
          "\n  HAVING NOT EXISTS (SELECT 1 FROM command_table WHERE commandname = 'checkForceStatus');\n")
    print("INSERT INTO config_zone_scripts (planet_id, file, priority)\n  SELECT 2, 'script/jedi/village.cs', 0 FROM DUAL"
          "\n   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts WHERE file = 'script/jedi/village.cs');\n")
    print(FUNCTIONS)


if __name__ == "__main__":
    main()
