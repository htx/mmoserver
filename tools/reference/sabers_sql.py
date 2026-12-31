#!/usr/bin/env python3
"""Writes migration 371, lightsabers and their crystals (docs/JEDI.md), and the numbers that the scripts know the crystals by:

    python3 tools/reference/sabers_sql.py > mmoserverdb/migrations/371_lightsabers.sql
    python3 tools/reference/sabers_sql.py --names > data/script/jedi/crystal_names.cs

The drafts, their parts and the values they make are the base data's: a players' guide of February 2005 has the same ones. The special moves are those of
the FAQ of January 2005.
"""
import sys

from village_sql import ITEM, attributes, insert, names, q

FIRST_CRYSTAL = 9601
QUALITIES = ["Poor", "Fair", "Good", "Quality", "Select", "Premium", "Flawless"]
COLORS = ["Red", "DarkRed", "LightGreen", "DarkGreen", "Blue", "DarkBlue", "Yellow", "DarkYellow", "LightPurple", "DarkPurple", "Orange", "Brown"]
CRYSTAL, PEARL = "lightsaber_module_force_crystal", "lightsaber_module_krayt_dragon_pearl"

HEAD = """-- Lightsabers (docs/JEDI.md), written by tools/reference/sabers_sql.py: edit that, not this. Room for crystals in them, the crystals and who has
-- them, what a saber lacked among its attributes, and the special moves. src/ZoneServer/Lightsaber.cpp and data/script/jedi/sabers.cs do the rest.
--
-- Needs migrations 367 and 369. Safe to run twice; without it lightsabers have no crystals and nobody can use them.
USE swganh;
"""

SABERS = """-- How many crystals: one in the training saber, two in the first generation and one more in each after it (the client's
-- object/tangible/inventory/lightsaber_inventory_*).
UPDATE item_types SET container = 1 WHERE object_string LIKE 'object/weapon/melee/%/crafted\\_saber/shared\\_sword\\_lightsaber\\_training.iff';
UPDATE item_types SET container = 1 + CAST(SUBSTRING(object_string, LOCATE('gen', object_string, 40) + 3, 1) AS UNSIGNED)
 WHERE object_string LIKE 'object/weapon/melee/%/crafted\\_saber/%gen_.iff' AND object_string NOT LIKE '%gen5.iff';

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('saber_owner_id', 1, 'A lightsaber: the character who has made it'),
  ('saber_crystals', 1, 'A lightsaber: how much of its values comes from the crystals in it'),
  ('blade_color', 1, 'A lightsaber: which of the client''s colours its blade has'),
  ('skill_required', 1, 'To wear it: the name of a skill');

-- What all of them say. The training saber had next to nothing.
CREATE TEMPORARY TABLE saber_kinds (type INT UNSIGNED NOT NULL PRIMARY KEY, name VARCHAR(60) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO saber_kinds SELECT id, CONCAT('@', stf_file, ':', stf_name) FROM item_types WHERE object_string LIKE 'object/weapon/melee/%/crafted\\_saber/%' AND container > 0;
CREATE TEMPORARY TABLE saber_lines (attribute VARCHAR(60) NOT NULL, value VARCHAR(60) NOT NULL, place INT UNSIGNED NOT NULL, kind INT UNSIGNED NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO saber_lines VALUES
  ('weapon_cert_status', '', 2, 0), ('condition', '###/###', 3, 0), ('crafter', '', 5, 1), ('serial_number', '', 6, 1), ('wpn_armor_pierce_rating', '-', 7, 0), ('wpn_attack_speed', '', 8, 0),
  ('cat_wpn_damage.wpn_damage_type', 'Lightsaber', 9, 0), ('cat_wpn_damage.wpn_damage_min', '', 10, 0), ('cat_wpn_damage.wpn_damage_max', '', 11, 0), ('cat_wpn_damage.wpn_wound_chance', '', 12, 0),
  ('cat_wpn_rangemods.wpn_range_zero', '5', 13, 0), ('cat_wpn_rangemods.wpn_range_mid', '5', 14, 0), ('cat_wpn_rangemods.wpn_range_max', '5', 15, 0),
  ('cat_wpn_attack_cost.wpn_attack_cost_health', '', 16, 0), ('cat_wpn_attack_cost.wpn_attack_cost_action', '', 17, 0), ('cat_wpn_attack_cost.wpn_attack_cost_mind', '', 18, 0),
  ('forcecost', '', 19, 0), ('combat_range_mid', '3', 0, 0), ('combat_range_max', '5', 0, 0);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 10, k.type, a.id, l.value, '', l.place, l.kind FROM saber_kinds k INNER JOIN saber_lines l INNER JOIN attributes a ON (a.name = l.attribute) WHERE k.type > 0
  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value), attribute_order = VALUES(attribute_order), attribute_type = VALUES(attribute_type);
UPDATE item_family_attribute_defaults f INNER JOIN saber_kinds k ON (k.type = f.item_type_id) INNER JOIN attributes a ON (a.id = f.attribute_id AND a.name = 'original_name') SET f.attribute_value = k.name;
DROP TEMPORARY TABLE saber_kinds, saber_lines;

-- The toolkit can be made; those of the Village's best crafters are real ones now.
UPDATE draft_schematics SET craftEnabled = 1 WHERE object_string IN ('object/draft_schematic/item/item_jedi_tool.iff', 'object/draft_schematic/weapon/lightsaber/lightsaber_training.iff');
"""

ROBE = """-- The robe of a padawan: "+10 regen bonus from Jedi Robes" (players' guide, January 2005), and only for a padawan. It doesn't decay (guide of
-- December 2004).
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN 'force_title_jedi_rank_02' WHEN 'no_wear' THEN '1' ELSE '10' END, '', 7, 0 FROM item_types t INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear'))
   WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_padawan.iff';
"""


def saber_tool():
    print("""CREATE TEMPORARY TABLE old_tools (id BIGINT UNSIGNED NOT NULL PRIMARY KEY);
INSERT INTO old_tools SELECT id FROM items WHERE item_type = {old};
UPDATE items i INNER JOIN old_tools o ON (o.id = i.id) SET i.item_family = 3, i.item_type = 16;
INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT o.id, f.attribute_id, f.attribute_value, f.attribute_order FROM old_tools o INNER JOIN item_family_attribute_defaults f ON (f.item_type_id = 16)
   WHERE NOT EXISTS (SELECT 1 FROM item_attributes h WHERE h.item_id = o.id AND h.attribute_id = f.attribute_id);
DROP TEMPORARY TABLE old_tools;
""".format(old=ITEM["SaberTool"]))


CRYSTALS = {f"Color{c}": (CRYSTAL, "force_crystal", "color", f"@jedi_spam:saber_color_{n}") for n, c in enumerate(COLORS)}
CRYSTALS.update({f"Crystal{c}": (CRYSTAL, "force_crystal", "crystal_quality", f"@jedi_spam:crystal_quality_{n}") for n, c in enumerate(QUALITIES)})
CRYSTALS.update({f"Pearl{c}": (PEARL, "krayt_dragon_pearl", "crystal_quality", f"@jedi_spam:crystal_quality_{n}") for n, c in enumerate(QUALITIES)})
CRYSTALS_ID = {key: FIRST_CRYSTAL + n for n, key in enumerate(CRYSTALS)}


def crystals():
    insert("item_types", "id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container",
           [(CRYSTALS_ID[k], q(f"object/tangible/component/weapon/lightsaber/shared_{model}.iff"), q(name), "'craft_weapon_ingredients_n'", q(name), "'craft_weapon_ingredients_d'", 8205, "'0'", 0, "'No'", 0, 0)
            for k, (model, name, _, _) in CRYSTALS.items()], "the crystals: twelve colours, seven qualities, and the same of the krayt dragons'")
    lines = []
    for key, (_, name, line, value) in CRYSTALS.items():
        lines += [(CRYSTALS_ID[key], a, v) for a, v in (("volume", 1), ("original_name", f"@craft_weapon_ingredients_n:{name}"), ("condition", "1000/1000"), (line, value),
                                                        ("crystal_owner", "@jedi_spam:crystal_untuned"), ("crystal_owner_id", 0))]
    attributes("item_family_attribute_defaults", "item_type_id", lines, "family_id, attribute_value, attribute_value_max, attribute_order, attribute_type",
               "9, v.value, '', CASE a.name WHEN 'original_name' THEN 1 WHEN 'condition' THEN 2 WHEN 'volume' THEN 3 ELSE 6 END, IF(a.name = 'original_name', 2, 0)")


# How often which: ours. The guide only says that everybody on its lists has both kinds.
WEIGHTS = [30, 22, 14, 8, 4, 2, 1]
# Who has them: the FAQ's list of January 2005; those who live here.
TRIBES = ["%tusken%", "nightsister%", "%singing_mountain%", "%korga%", "janta%", "kunga%", "%ewok%", "force_sensitive%", "%force_mystic", "force_trained%", "%force_drifter", "%force_crystal_hunter", "%dark_jedi%", "mokk%", "%marauder%", "%jinda%"]
RARE = ["hutt_expedition_force_%", "lost_aqualish_%", "%lord_nyax%", "marooned_pirate_%", "%weequay%captain%", "alkhara_champion", "binayre_swindler", "binayre_chief", "narmle_commander", "nym_surveyor%", "brigand_leader"]


def loot():
    insert("loot_pool_items", "pool, item_type_id, item_family, weight",
           [("'force_crystal'", CRYSTALS_ID[f"Color{c}"], 9, 6) for c in COLORS] + [("'force_crystal'", CRYSTALS_ID[f"Crystal{c}"], 9, w) for c, w in zip(QUALITIES, WEIGHTS)]
           + [("'krayt_pearl'", CRYSTALS_ID[f"Pearl{c}"], 9, w) for c, w in zip(QUALITIES, WEIGHTS)], "")
    insert("loot_rules", "id, pool, npc_match, chance_first, chance_more, max_items, exceptional, legendary, mods, social_group, level_from, level_to, source",
           [(3701 + n, "'force_crystal'", q(who), 0.03 if who in TRIBES else 0.15, 0, 1, "NULL", "NULL", 0, "''", 0, 65535, "'who: players'' guide, January 2005; how often: our own choice'")
            for n, who in enumerate(TRIBES + RARE)]
           + [(3730, "'krayt_pearl'", "'%krayt%'", 0.15, 0, 1, "NULL", "NULL", 0, "'krayt dragon'", 0, 65535, "'client, craft_weapon_ingredients_d: a stone out of the dragon''s gizzard; how often: our own choice'")])


FUNCTION = """DROP FUNCTION IF EXISTS `sf_CrystalTune`;

DELIMITER $$

CREATE FUNCTION `sf_CrystalTune`(crystal BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, who_name VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci, vals TEXT CHARSET utf8 COLLATE utf8_general_ci) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Tunes a crystal in somebody's inventory to him, with what it turns out to be: vals is "name value name value ...". 1: it is his now, 0: it
-- isn't there or is somebody's already, and nothing has changed.
--

  DECLARE rest TEXT CHARSET utf8 COLLATE utf8_general_ci DEFAULT TRIM(vals);
  DECLARE line VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci;
  DECLARE worth VARCHAR(64) CHARSET utf8 COLLATE utf8_general_ci;

  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crystal_owner_id') INNER JOIN items i ON (i.id = v.item_id AND i.parent_id = who + 1)
     SET v.value = who WHERE v.item_id = crystal AND v.value IN ('', '0');
  IF ROW_COUNT() < 1 THEN
    RETURN 0;
  END IF;
  UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'crystal_owner') SET v.value = who_name WHERE v.item_id = crystal;
  WHILE rest <> '' DO
    SET line = SUBSTRING_INDEX(rest, ' ', 1);
    SET worth = SUBSTRING_INDEX(SUBSTRING_INDEX(rest, ' ', 2), ' ', -1);
    SET rest = TRIM(SUBSTRING(rest, CHAR_LENGTH(line) + CHAR_LENGTH(worth) + 3));
    DELETE v FROM item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = line) WHERE v.item_id = crystal;
    INSERT INTO item_attributes (item_id, attribute_id, value, `order`) SELECT crystal, a.id, worth, 8 FROM attributes a WHERE a.name = line;
  END WHILE;

  RETURN 1;

END $$

DELIMITER ;
"""

# The moves (FAQ, January 2005): damage, how often the saber's Force cost, pool, how many of the body's parts, states and where. Those whose cost
# the FAQ hasn't got have the base data's; what a state's chance is, and how long it lasts, is ours. Times are the base data's.
STATES = dict(stun=("stun_chance", "stun_duration"), blind=("blind_chance", "blind_duration"), dizzy=("dizzy_chance", "dizzy_duration"), down=("posture_down_chance", None), fall=("knockdown_chance", None))
ONE, TWO, POLE = "saber1h", "saber2h", "saberPolearm"
MOVES = {
    "saberSlash1": (1, 1, "", 1, "down bleed", ""), "saberSlash2": (2.5, 2, "", 1, "down bleed", ""),
    "saberThrow1": (1.5, 1.5, "", 1, "", "far"), "saberThrow2": (2, 2.5, "", 1, "fall", "far"), "saberThrow3": (2, 3, "", 1, "fall", "far cone"),
    ONE + "Hit1": (1.5, 1, "", 1, "", ""), ONE + "Hit2": (2, 2, "", 1, "blind", ""), ONE + "Hit3": (2.5, 3, "", 1, "blind", ""),
    ONE + "ComboHit1": (1.5, 1.5, "", 3, "", ""), ONE + "ComboHit2": (2.5, 2.5, "", 3, "down", ""), ONE + "ComboHit3": (3, 3.5, "", 3, "down", ""),
    ONE + "HeadHit1": (1.25, 1.5, "M", 1, "", ""), ONE + "HeadHit2": (1.75, 2, "M", 1, "blind", ""), ONE + "HeadHit3": (2.25, 2.5, "M", 1, "blind", ""),
    ONE + "Flurry": (3.5, 3, "", 1, "stun blind dizzy", "area"), ONE + "Flurry2": (4.5, 3, "", 1, "stun blind dizzy", "area"),
    TWO + "Hit1": (1.5, 1, "", 1, "", ""), TWO + "Hit2": (2, 2, "", 1, "", ""), TWO + "Hit3": (2.5, 3, "", 1, "", ""),
    TWO + "Sweep1": (1.25, 1.5, "", 1, "down", ""), TWO + "Sweep2": (2.5, 2.5, "", 1, "down", ""), TWO + "Sweep3": (3, 3.5, "", 1, "down", ""),
    TWO + "BodyHit1": (1.25, 1.5, "H", 1, "", ""), TWO + "BodyHit2": (1.75, 2, "H", 1, "", ""), TWO + "BodyHit3": (2.25, 2.5, "H", 1, "", ""),
    TWO + "Frenzy": (3.5, 3, "", 1, "stun blind dizzy", "area"), TWO + "Phantom": (4.5, 3, "", 1, "stun blind dizzy", "cone"),
    POLE + "Hit1": (1.5, 1, "", 1, "", ""), POLE + "Hit2": (2, 2, "", 1, "stun", ""), POLE + "Hit3": (2.5, 3, "", 1, "stun", ""),
    POLE + "SpinAttack1": (1.5, 1.5, "", 1, "", "area"), POLE + "SpinAttack2": (2.5, 2.5, "", 1, "down", "area"), POLE + "SpinAttack3": (3, 3.5, "", 1, "down", "area"),
    POLE + "LegHit1": (1.25, 1.5, "A", 1, "", ""), POLE + "LegHit2": (1.75, 2, "A", 1, "", ""), POLE + "LegHit3": (2.25, 2.5, "A", 1, "", ""),
    POLE + "Dervish": (3.5, 3, "", 1, "stun blind dizzy", "area"), POLE + "Dervish2": (4.5, 3, "", 1, "stun blind dizzy", "cone"),
}


def moves():
    print("-- The special moves of the lightsabers.")
    print("ALTER TABLE command_table MODIFY forcecost_multiplier FLOAT NOT NULL DEFAULT 0;")
    for name, (damage, force, pool, parts, states, where) in MOVES.items():
        sets = {"damage_multiplier": damage, "forcecost_multiplier": force, "hit_parts": parts, "requiredWeaponGroup": 256, "commandgroup": 1}
        sets.update({f"{long}_hit_chance": 100 if pool == long[0].upper() else 0 for long in ("health", "action", "mind")})
        for state in states.split():
            if state == "bleed":
                sets.update(bleed_percent=20, bleed_duration=60, bleed_parts=1)
            else:
                chance, lasts = STATES[state]
                sets[chance] = 60
                if lasts:
                    sets[lasts] = 30
        sets["area_shape"] = "'cone'" if "cone" in where else "'area'" if "area" in where else "'single'"
        sets["area_length"] = 32 if "far" in where else 10 if where else 0
        sets["area_width"] = (32 if "far" in where else 10) if "cone" in where else 0
        sets["maxrangetotarget"] = 32 if "far" in where else 0
        print(f"UPDATE command_table SET {', '.join(f'{k} = {v}' for k, v in sets.items())} WHERE commandname = '{name}';")


def main():
    if "--names" in sys.argv:
        names("sabers_sql.py", (("Crystals", "The crystals of the lightsabers (item_types); those with names are in Things.", CRYSTALS_ID),))
        return
    print(HEAD)
    print(SABERS)
    saber_tool()
    print(ROBE)
    crystals()
    loot()
    print(FUNCTION)
    moves()


if __name__ == "__main__":
    main()
