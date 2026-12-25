-- What each group drops (KNOWN_ISSUES #163, docs/LOOT.md): rules and lists of their own, junk by group, eleven types that
-- were missing and values for six weapons.
--
-- Written by tools/reference/loot_groups_sql.py from loot_groups.csv; its notes say how. Who dropped what is from players'
-- lists and the swganh wiki, how often is our own choice; every row's `source` says it. A server tunes both here.
--
-- Needs migration 195. The lists instead of the general junk need this ZoneServer; an older one goes on with the general
-- junk. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS loot_group_pools (
  id INT(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  npc_match VARCHAR(64) NOT NULL COMMENT 'as in loot_rules',
  social_group VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'as in loot_rules',
  instead_of VARCHAR(32) NOT NULL COMMENT 'when the general roll (loot_bands) gives something of this pool',
  pool VARCHAR(32) NOT NULL COMMENT 'it comes from this one',
  share DOUBLE NOT NULL COMMENT 'so often, in percent; the last row that fits counts',
  source VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY one_row (npc_match, social_group, instead_of)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

-- The client's posters, found by their names in its frn_n, and the palm frond (item_n).
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (3450, 'object/tangible/loot/misc/shared_palm_frond.iff', 'palm_frond', 'item_n', 'palm_frond', 'item_d', 8203, '0', 0, 'No', 0, 0),
  (3451, 'object/tangible/painting/shared_painting_bw_stormtrooper.iff', 'bw_stormtrooper', 'frn_n', 'bw_stormtrooper', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3452, 'object/tangible/painting/shared_painting_dance_party.iff', 'dance_party', 'frn_n', 'dance_party', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3453, 'object/tangible/painting/shared_painting_teras_kasi.iff', 'teras_kasi', 'frn_n', 'teras_kasi', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3454, 'object/tangible/painting/shared_painting_teras_kasi_2.iff', 'teras_kasi_2', 'frn_n', 'teras_kasi_2', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3455, 'object/tangible/painting/shared_painting_valley_view.iff', 'valley_view', 'frn_n', 'valley_view', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3456, 'object/tangible/painting/shared_painting_freedom.iff', 'freedom', 'frn_n', 'freedom', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3457, 'object/tangible/painting/shared_painting_vader_victory.iff', 'vader_victory', 'frn_n', 'vader_victory', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3458, 'object/tangible/painting/shared_painting_trandoshan_wanted.iff', 'trandoshan_wanted', 'frn_n', 'trandoshan_wanted', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3459, 'object/tangible/painting/shared_painting_cargoport.iff', 'cargoport', 'frn_n', 'cargoport', 'frn_d', 8203, '0', 0, 'No', 0, 0),
  (3460, 'object/tangible/painting/shared_painting_armor_blueprint.iff', 'armor', 'frn_n', 'armor', 'frn_d', 8203, '0', 0, 'No', 0, 0);
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type) VALUES
  (9, 3450, 1, '1', '', 3, 0),
  (5, 3451, 1, '1', '', 3, 0),
  (5, 3452, 1, '1', '', 3, 0),
  (5, 3453, 1, '1', '', 3, 0),
  (5, 3454, 1, '1', '', 3, 0),
  (5, 3455, 1, '1', '', 3, 0),
  (5, 3456, 1, '1', '', 3, 0),
  (5, 3457, 1, '1', '', 3, 0),
  (5, 3458, 1, '1', '', 3, 0),
  (5, 3459, 1, '1', '', 3, 0),
  (5, 3460, 1, '1', '', 3, 0);

-- Clothes in the pools without a name: a string id that the client's texts haven't got. These are its own templates'.
CREATE TEMPORARY TABLE tmp_loot_names (item_type INT NOT NULL PRIMARY KEY, file CHAR(32) NOT NULL, name CHAR(64) NOT NULL) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_loot_names (item_type, file, name) VALUES
  (749, 'wearables', 'bracelet_s02'), (579, 'wearables', 'bracelet_s02'), (1239, 'wearables', 'bracelet_s02'), (981, 'wearables', 'bracelet_s02'),
  (1011, 'wearables', 'bracelet_s03'), (1180, 'wearables', 'bracelet_s03'), (720, 'wearables', 'bracelet_s04'), (663, 'wearables', 'bracelet_s04'),
  (619, 'wearables', 'bracelet_s05'), (832, 'wearables', 'bracelet_s05'), (1172, 'wearables', 'bracelet_s06'), (1004, 'wearables', 'bracelet_s06'),
  (734, 'wearables', 'goggles_s01'), (535, 'wearables', 'goggles_s01'), (1106, 'wearables', 'goggles_s01'), (879, 'wearables', 'necklace_rosy_pearl'),
  (950, 'wearables', 'shirt_s42'), (724, 'item', 'double_bandolier'), (1057, 'item', 'mercenary_bandolier'), (803, 'item', 'multipocket_bandolier');
UPDATE item_types t INNER JOIN tmp_loot_names n ON (n.item_type = t.id)
  SET t.stf_name = n.name, t.stf_detail_name = n.name,
    t.stf_file = IF(n.file = 'item', 'item_n', 'wearables_name'), t.stf_detail_file = IF(n.file = 'item', 'item_d', 'wearables_detail');
UPDATE item_family_attribute_defaults d
  INNER JOIN attributes a ON (a.id = d.attribute_id AND a.name = 'original_name')
  INNER JOIN item_types t ON (t.id = d.item_type_id)
  INNER JOIN tmp_loot_names n ON (n.item_type = t.id)
  SET d.attribute_value = CONCAT('@', t.stf_file, ':', t.stf_name);
DROP TEMPORARY TABLE tmp_loot_names;

-- Weapons that had no values, so that they could hurt nobody. Whatever a server has given them stays.
CREATE TEMPORARY TABLE tmp_loot_weapons (item_type INT NOT NULL, name CHAR(64) NOT NULL, value CHAR(16) NOT NULL, PRIMARY KEY (item_type, name)) DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO tmp_loot_weapons (item_type, name, value) VALUES
  -- lance_controllerfp_nightsister: two players' posts, 4 December 2003 and 24 May 2004; kind, metres and condition: pictures on the wiki
  (2633, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'), (2633, 'wpn_attack_speed', '6.2'), (2633, 'cat_wpn_damage.wpn_damage_min', '7'),
  (2633, 'cat_wpn_damage.wpn_damage_max', '133'), (2633, 'cat_wpn_damage.wpn_wound_chance', '9'), (2633, 'cat_wpn_rangemods.wpn_range_zero', '7'),
  (2633, 'cat_wpn_rangemods.wpn_range_mid', '7'), (2633, 'cat_wpn_rangemods.wpn_range_max', '7'), (2633, 'combat_range_mid', '3'),
  (2633, 'combat_range_max', '5'), (2633, 'cat_wpn_attack_cost.wpn_attack_cost_health', '26'), (2633, 'cat_wpn_attack_cost.wpn_attack_cost_action', '58'),
  (2633, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '28'), (2633, 'wpn_armor_pierce_rating', 'None'), (2633, 'condition', '750/750'),
  -- sword_nyax: two pictures on the wiki, alike
  (2667, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'), (2667, 'wpn_attack_speed', '4.5'), (2667, 'cat_wpn_damage.wpn_damage_min', '25'),
  (2667, 'cat_wpn_damage.wpn_damage_max', '70'), (2667, 'cat_wpn_damage.wpn_wound_chance', '9'), (2667, 'cat_wpn_rangemods.wpn_range_zero', '7'),
  (2667, 'cat_wpn_rangemods.wpn_range_mid', '7'), (2667, 'cat_wpn_rangemods.wpn_range_max', '7'), (2667, 'combat_range_mid', '3'),
  (2667, 'combat_range_max', '4'), (2667, 'cat_wpn_attack_cost.wpn_attack_cost_health', '28'), (2667, 'cat_wpn_attack_cost.wpn_attack_cost_action', '28'),
  (2667, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '28'), (2667, 'wpn_armor_pierce_rating', 'None'), (2667, 'condition', '750/750'),
  -- sword_curved_nyax: a picture on the wiki
  (2652, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'), (2652, 'wpn_attack_speed', '4.0'), (2652, 'cat_wpn_damage.wpn_damage_min', '17'),
  (2652, 'cat_wpn_damage.wpn_damage_max', '78'), (2652, 'cat_wpn_damage.wpn_wound_chance', '12'), (2652, 'cat_wpn_rangemods.wpn_range_zero', '3'),
  (2652, 'cat_wpn_rangemods.wpn_range_mid', '3'), (2652, 'cat_wpn_rangemods.wpn_range_max', '3'), (2652, 'combat_range_mid', '3'),
  (2652, 'combat_range_max', '4'), (2652, 'cat_wpn_attack_cost.wpn_attack_cost_health', '23'), (2652, 'cat_wpn_attack_cost.wpn_attack_cost_action', '52'),
  (2652, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '32'), (2652, 'wpn_armor_pierce_rating', 'None'), (2652, 'condition', '750/750'),
  -- knife_janta: a picture on the wiki
  (2629, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'), (2629, 'wpn_attack_speed', '4.0'), (2629, 'cat_wpn_damage.wpn_damage_min', '18'),
  (2629, 'cat_wpn_damage.wpn_damage_max', '40'), (2629, 'cat_wpn_damage.wpn_wound_chance', '4'), (2629, 'cat_wpn_rangemods.wpn_range_zero', '3'),
  (2629, 'cat_wpn_rangemods.wpn_range_mid', '3'), (2629, 'cat_wpn_rangemods.wpn_range_max', '3'), (2629, 'combat_range_mid', '3'),
  (2629, 'combat_range_max', '4'), (2629, 'cat_wpn_attack_cost.wpn_attack_cost_health', '6'), (2629, 'cat_wpn_attack_cost.wpn_attack_cost_action', '15'),
  (2629, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '6'), (2629, 'wpn_armor_pierce_rating', 'None'), (2629, 'condition', '750/750'),
  -- lance_staff_janta: a picture on the wiki, perhaps of a better one than most
  (2638, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'), (2638, 'wpn_attack_speed', '3.9'), (2638, 'cat_wpn_damage.wpn_damage_min', '31'),
  (2638, 'cat_wpn_damage.wpn_damage_max', '79'), (2638, 'cat_wpn_damage.wpn_wound_chance', '4.4'), (2638, 'cat_wpn_rangemods.wpn_range_zero', '6'),
  (2638, 'cat_wpn_rangemods.wpn_range_mid', '6'), (2638, 'cat_wpn_rangemods.wpn_range_max', '6'), (2638, 'combat_range_mid', '3'),
  (2638, 'combat_range_max', '5'), (2638, 'cat_wpn_attack_cost.wpn_attack_cost_health', '16'), (2638, 'cat_wpn_attack_cost.wpn_attack_cost_action', '46'),
  (2638, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '15'), (2638, 'wpn_armor_pierce_rating', 'None'), (2638, 'condition', '750/750'),
  -- pistol_scout_blaster_corsec: reconstructed: those of the scout blaster
  (2761, 'cat_wpn_damage.wpn_damage_type', 'Energy'), (2761, 'wpn_attack_speed', '3.1'), (2761, 'cat_wpn_damage.wpn_damage_min', '35'),
  (2761, 'cat_wpn_damage.wpn_damage_max', '80'), (2761, 'cat_wpn_damage.wpn_wound_chance', '7'), (2761, 'cat_wpn_rangemods.wpn_range_zero', '20'),
  (2761, 'cat_wpn_rangemods.wpn_range_mid', '0'), (2761, 'cat_wpn_rangemods.wpn_range_max', '-90'), (2761, 'combat_range_mid', '19'),
  (2761, 'combat_range_max', '64'), (2761, 'cat_wpn_attack_cost.wpn_attack_cost_health', '10'), (2761, 'cat_wpn_attack_cost.wpn_attack_cost_action', '20'),
  (2761, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '10'), (2761, 'wpn_armor_pierce_rating', 'None'), (2761, 'condition', '1000/1000');
UPDATE item_family_attribute_defaults d
  INNER JOIN attributes a ON (a.id = d.attribute_id)
  INNER JOIN tmp_loot_weapons w ON (w.item_type = d.item_type_id AND w.name = a.name)
  SET d.attribute_value = w.value
  WHERE d.family_id = 10 AND (d.attribute_value IN ('', '-') OR (a.name = 'condition' AND d.attribute_value IN ('###/###', '1000/1000')));
INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 10, w.item_type, a.id, w.value, '', 0, 0 FROM tmp_loot_weapons w INNER JOIN attributes a ON (a.name = w.name)
    WHERE w.name IN ('combat_range_mid', 'combat_range_max');
-- Those that people have already: the CorSec scout blaster dropped before.
UPDATE item_attributes v
  INNER JOIN items i ON (i.id = v.item_id)
  INNER JOIN attributes a ON (a.id = v.attribute_id)
  INNER JOIN tmp_loot_weapons w ON (w.item_type = i.item_type AND w.name = a.name)
  SET v.value = w.value
  WHERE v.value IN ('', '-');
DROP TEMPORARY TABLE tmp_loot_weapons;

-- Pictures on the wiki say that the lance, the swords and the knives need a certificate, not which one. Reconstructed: that of the
-- weapon they are most like.
INSERT IGNORE INTO weapon_certificates (item_type, skill_id)
  SELECT 2633, skill_id FROM weapon_certificates WHERE item_type = 2288
  UNION ALL SELECT 2667, skill_id FROM weapon_certificates WHERE item_type = 2301
  UNION ALL SELECT 2652, skill_id FROM weapon_certificates WHERE item_type = 2302
  UNION ALL SELECT 2629, skill_id FROM weapon_certificates WHERE item_type = 2280
  UNION ALL SELECT 2628, skill_id FROM weapon_certificates WHERE item_type = 2280
  UNION ALL SELECT 2761, skill_id FROM weapon_certificates WHERE item_type = 2337;

-- The lists.
INSERT IGNORE INTO loot_pool_items (pool, item_type_id, item_family, weight) VALUES
  -- nightsister_arms: lance_controllerfp_nightsister lance_vibrolance polearm_vibro_axe
  ('nightsister_arms', 2633, 10, 1), ('nightsister_arms', 2292, 10, 1), ('nightsister_arms', 2293, 10, 1),
  -- clan_arms: lance_vibrolance polearm_vibro_axe
  ('clan_arms', 2292, 10, 1), ('clan_arms', 2293, 10, 1),
  -- tusken_arms: rifle_tusken baton_gaderiffi
  ('tusken_arms', 2355, 10, 1), ('tusken_arms', 2278, 10, 1),
  -- tusken_clothes: robe_tusken_raider_s01 robe_tusken_raider_s02 helmet_tusken_raider_s01 helmet_tusken_raider_s02 gloves_tusken_raider boots_tusken_raider bandolier_tusken_raider_s01 bandolier_tusken_raider_s02 bandolier_tusken_raider_s03 utility_belt_tusken_raider
  ('tusken_clothes', 736, 7, 1), ('tusken_clothes', 922, 7, 1), ('tusken_clothes', 1292, 7, 1), ('tusken_clothes', 605, 7, 1), ('tusken_clothes', 800, 7, 1), ('tusken_clothes', 586, 7, 1), ('tusken_clothes', 924, 7, 1), ('tusken_clothes', 747, 7, 1), ('tusken_clothes', 548, 7, 1), ('tusken_clothes', 557, 7, 1),
  -- rogue_corsec: carbine_cdef_corsec pistol_cdef_corsec pistol_scout_blaster_corsec gloves_corsec boots_corsec corsec_id_badge
  ('rogue_corsec', 2745, 10, 1), ('rogue_corsec', 2754, 10, 1), ('rogue_corsec', 2761, 10, 1), ('rogue_corsec', 937, 7, 1), ('rogue_corsec', 616, 7, 1), ('rogue_corsec', 3266, 9, 1),
  -- imperial_arms: pistol_scout_blaster carbine_dh17
  ('imperial_arms', 2337, 10, 1), ('imperial_arms', 2308, 10, 1),
  -- rebel_arms: carbine_dh17 carbine_laser
  ('rebel_arms', 2308, 10, 1), ('rebel_arms', 2314, 10, 1),
  -- aakuan: aakuan_ring aakuan_belt aakuan_shirt aakuan_robe
  ('aakuan', 640, 7, 1), ('aakuan', 789, 7, 1), ('aakuan', 812, 7, 1), ('aakuan', 550, 7, 1),
  -- nyax: sword_nyax sword_curved_nyax
  ('nyax', 2667, 10, 1), ('nyax', 2652, 10, 1),
  -- nym_arms: carbine_dh17 carbine_e11 pistol_dh17 pistol_dl44 lance_staff_metal lance_vibrolance
  ('nym_arms', 2308, 10, 1), ('nym_arms', 2311, 10, 1), ('nym_arms', 2328, 10, 1), ('nym_arms', 2329, 10, 1), ('nym_arms', 2289, 10, 1), ('nym_arms', 2292, 10, 1),
  -- marauder_arms: polearm_vibro_axe
  ('marauder_arms', 2293, 10, 1),
  -- janta_arms: knife_stone lance_staff_wood_s1 lance_staff_wood_s2 knife_janta lance_staff_janta
  ('janta_arms', 2630, 10, 1), ('janta_arms', 2290, 10, 1), ('janta_arms', 2291, 10, 1), ('janta_arms', 2629, 10, 1), ('janta_arms', 2638, 10, 1),
  -- donkuwah_arms: knife_donkuwah knife_stone
  ('donkuwah_arms', 2628, 10, 1), ('donkuwah_arms', 2630, 10, 1),
  -- rancor_arms: vibroknuckler sword_01 sword_02 carbine_dh17 carbine_e11 pistol_dh17 pistol_dl44
  ('rancor_arms', 2294, 10, 4), ('rancor_arms', 2301, 10, 2), ('rancor_arms', 2302, 10, 2), ('rancor_arms', 2308, 10, 1), ('rancor_arms', 2311, 10, 1), ('rancor_arms', 2328, 10, 1), ('rancor_arms', 2329, 10, 1),
  -- junk_meatlump: viewscreen_broken_s1 viewscreen_broken_s2 datadisk_corrupt firework_dud_s1 firework_dud_s2 battery_cheap_copper
  ('junk_meatlump', 3012, 9, 2), ('junk_meatlump', 3013, 9, 2), ('junk_meatlump', 3019, 9, 2), ('junk_meatlump', 3022, 9, 1), ('junk_meatlump', 3023, 9, 1), ('junk_meatlump', 3046, 9, 2),
  -- junk_swoop: flat_canvas paint_cartridge paint_disperser viewscreen_broken_s2 viewscreen_reader viewscreen_printer picture_printer painting_bioengineer_orange painting_cargoport painting_dance_party
  ('junk_swoop', 3057, 9, 1), ('junk_swoop', 3063, 9, 1), ('junk_swoop', 3064, 9, 1), ('junk_swoop', 3013, 9, 1), ('junk_swoop', 3073, 9, 1), ('junk_swoop', 3072, 9, 1), ('junk_swoop', 3065, 9, 1), ('junk_swoop', 3362, 5, 1), ('junk_swoop', 3459, 5, 1), ('junk_swoop', 3452, 5, 1),
  -- junk_desert_demon: viewscreen_printer viewscreen_broken_s1 painting_bioengineer_orange painting_valley_view
  ('junk_desert_demon', 3072, 9, 1), ('junk_desert_demon', 3012, 9, 1), ('junk_desert_demon', 3362, 5, 1), ('junk_desert_demon', 3455, 5, 1),
  -- junk_dune_stalker: paint_cartridge viewscreen_reader painting_bioengineer_orange
  ('junk_dune_stalker', 3063, 9, 1), ('junk_dune_stalker', 3073, 9, 1), ('junk_dune_stalker', 3362, 5, 1),
  -- junk_jabba: viewscreen_broken_s2 magnetic_burner magnetic_reader picture_printer painting_dance_party painting_teras_kasi painting_valley_view painting_armor_blueprint painting_cargoport painting_bioengineer_orange
  ('junk_jabba', 3013, 9, 1), ('junk_jabba', 3059, 9, 1), ('junk_jabba', 3060, 9, 1), ('junk_jabba', 3065, 9, 1), ('junk_jabba', 3452, 5, 1), ('junk_jabba', 3453, 5, 1), ('junk_jabba', 3455, 5, 1), ('junk_jabba', 3460, 5, 1), ('junk_jabba', 3459, 5, 1), ('junk_jabba', 3362, 5, 1),
  -- junk_valarian: viewscreen_broken_s2 flat_canvas viewscreen_reader viewscreen_printer picture_printer painting_bioengineer_orange painting_freedom painting_dance_party painting_skyscraper painting_cargoport painting_valley_view
  ('junk_valarian', 3013, 9, 1), ('junk_valarian', 3057, 9, 1), ('junk_valarian', 3073, 9, 1), ('junk_valarian', 3072, 9, 1), ('junk_valarian', 3065, 9, 1), ('junk_valarian', 3362, 5, 1), ('junk_valarian', 3456, 5, 1), ('junk_valarian', 3452, 5, 1), ('junk_valarian', 3365, 5, 1), ('junk_valarian', 3459, 5, 1), ('junk_valarian', 3455, 5, 1),
  -- junk_hutt_expedition: painting_teras_kasi_2 painting_freedom painting_dance_party painting_teras_kasi painting_valley_view painting_armor_blueprint painting_bioengineer_orange
  ('junk_hutt_expedition', 3454, 5, 1), ('junk_hutt_expedition', 3456, 5, 1), ('junk_hutt_expedition', 3452, 5, 1), ('junk_hutt_expedition', 3453, 5, 1), ('junk_hutt_expedition', 3455, 5, 1), ('junk_hutt_expedition', 3460, 5, 1), ('junk_hutt_expedition', 3362, 5, 1),
  -- junk_hidden_daggers: spinning_blade recovery_software magnetic_burner wiring painting_freedom painting_dance_party
  ('junk_hidden_daggers', 3070, 9, 1), ('junk_hidden_daggers', 3069, 9, 1), ('junk_hidden_daggers', 3059, 9, 1), ('junk_hidden_daggers', 3074, 9, 1), ('junk_hidden_daggers', 3456, 5, 1), ('junk_hidden_daggers', 3452, 5, 1),
  -- junk_skaak_tipper: recovery_software magnetic_burner magnetic_reader paint_cartridge viewscreen_reader viewscreen_printer
  ('junk_skaak_tipper', 3069, 9, 1), ('junk_skaak_tipper', 3059, 9, 1), ('junk_skaak_tipper', 3060, 9, 1), ('junk_skaak_tipper', 3063, 9, 1), ('junk_skaak_tipper', 3073, 9, 1), ('junk_skaak_tipper', 3072, 9, 1),
  -- junk_beldonna: datapad_casing datapad_backlight datapad_connectors datadisk_corrupt painting_vader_victory painting_bw_stormtrooper painting_trandoshan_wanted
  ('junk_beldonna', 3051, 9, 1), ('junk_beldonna', 3049, 9, 1), ('junk_beldonna', 3052, 9, 1), ('junk_beldonna', 3019, 9, 1), ('junk_beldonna', 3457, 5, 1), ('junk_beldonna', 3451, 5, 1), ('junk_beldonna', 3458, 5, 1),
  -- junk_aakuan: datapad_casing datapad_backlight datapad_battery datapad_connectors wiring
  ('junk_aakuan', 3051, 9, 1), ('junk_aakuan', 3049, 9, 1), ('junk_aakuan', 3050, 9, 1), ('junk_aakuan', 3052, 9, 1), ('junk_aakuan', 3074, 9, 1),
  -- junk_cobral: datadisk_repair_kit datapad_backlight viewscreen_broken_s1
  ('junk_cobral', 3048, 9, 1), ('junk_cobral', 3049, 9, 1), ('junk_cobral', 3012, 9, 1),
  -- junk_flail: datadisk_repair_kit magnetic_burner
  ('junk_flail', 3048, 9, 1), ('junk_flail', 3059, 9, 1),
  -- junk_binayre: wiring_red wiring_blue wiring heating_element viewscreen_broken_s2 picture_printer
  ('junk_binayre', 3076, 9, 1), ('junk_binayre', 3075, 9, 1), ('junk_binayre', 3074, 9, 1), ('junk_binayre', 3058, 9, 1), ('junk_binayre', 3013, 9, 1), ('junk_binayre', 3065, 9, 1),
  -- junk_chunker: pulverizer processor_attachments wiring_red firework_dud_s1 firework_dud_s2
  ('junk_chunker', 3068, 9, 2), ('junk_chunker', 3067, 9, 2), ('junk_chunker', 3076, 9, 2), ('junk_chunker', 3022, 9, 1), ('junk_chunker', 3023, 9, 1),
  -- junk_sleemo: flat_canvas paint_cartridge paint_disperser viewscreen_broken_s2 viewscreen_printer picture_printer
  ('junk_sleemo', 3057, 9, 1), ('junk_sleemo', 3063, 9, 1), ('junk_sleemo', 3064, 9, 1), ('junk_sleemo', 3013, 9, 1), ('junk_sleemo', 3072, 9, 1), ('junk_sleemo', 3065, 9, 1),
  -- junk_kobola: firework_casing powder_pack firework_fixer
  ('junk_kobola', 3055, 9, 1), ('junk_kobola', 3066, 9, 1), ('junk_kobola', 3056, 9, 1),
  -- junk_mummer: viewscreen_broken_s1 datadisk_corrupt picture_printer painting_dance_party painting_valley_view
  ('junk_mummer', 3012, 9, 1), ('junk_mummer', 3019, 9, 1), ('junk_mummer', 3065, 9, 1), ('junk_mummer', 3452, 5, 1), ('junk_mummer', 3455, 5, 1),
  -- junk_corsair: motor_small_red motor_small_blue wiring datapad_battery firework_dud_s1 firework_dud_s2
  ('junk_corsair', 3062, 9, 2), ('junk_corsair', 3061, 9, 2), ('junk_corsair', 3074, 9, 2), ('junk_corsair', 3050, 9, 2), ('junk_corsair', 3022, 9, 1), ('junk_corsair', 3023, 9, 1),
  -- junk_small_motor: motor_small_blue
  ('junk_small_motor', 3061, 9, 1),
  -- junk_lost_aqualish: wiring
  ('junk_lost_aqualish', 3074, 9, 1),
  -- junk_jawa: viewscreen_broken_s2
  ('junk_jawa', 3013, 9, 1),
  -- junk_dim_u: palm_frond painting_teras_kasi painting_armor_blueprint
  ('junk_dim_u', 3450, 9, 1), ('junk_dim_u', 3453, 5, 1), ('junk_dim_u', 3460, 5, 1),
  -- junk_tusken: feed_tubes
  ('junk_tusken', 3054, 9, 1),
  -- junk_weequay: viewscreen_reader
  ('junk_weequay', 3073, 9, 1),
  -- junk_thug: datadisk_corrupt magnetic_burner magnetic_reader recovery_software
  ('junk_thug', 3019, 9, 1), ('junk_thug', 3059, 9, 1), ('junk_thug', 3060, 9, 1), ('junk_thug', 3069, 9, 1),
  -- junk_soldier: datapad_broken painting_bw_stormtrooper
  ('junk_soldier', 3005, 9, 1), ('junk_soldier', 3451, 5, 1);

-- Two that everybody could have but shouldn't: the Singing Mountain clan's bicep and the necklace that Lord Nyax himself wore.
-- And the badges are the rogues' (swganh wiki).
DELETE FROM loot_pool_items WHERE pool = 'armor' AND item_type_id = 1102;
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id = 1151;
DELETE FROM loot_pool_items WHERE pool = 'corsec' AND item_type_id = 3266;
-- A bodysuit without a model and a datapad without a name in the client.
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id = 783;
DELETE FROM loot_pool_items WHERE pool = 'junk' AND item_type_id = 3018;

-- Jawas and CorSec by their group, as everybody else.
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'Jawa', source = 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
  WHERE pool = 'jawa' AND npc_match = 'jawa%';
UPDATE loot_rules SET npc_match = 'humanoid', social_group = 'CorSec', source = 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
  WHERE pool = 'corsec' AND npc_match = 'corsec%';

-- Clothes that were rewards or came from one place only, by the swganh wiki's "Wearables List (Game Mechanics)". Who has some keeps them,
-- and the dealers still take them.
-- The ace pilots' jackets, the pilot trainers' bandoliers, a B-wing pilot's suit, a coverall and a pendant: quest rewards
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id IN (724, 803, 934, 1041, 1057, 1105, 1203, 1248, 1258);
-- Special Edition Goggles: they came with the collectors' edition
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id IN (535, 650, 734, 1034, 1106, 1213);
-- The Imperial Command Hat: from the Imperial recruiter
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id IN (786);
-- A rebreather and a shirt: only from the Geonosian lab and the Corellian Corvette
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id IN (628, 1112);
-- A prefect's and an inquisitor's robe and an AT-AT pilot's suit: the wiki knows nobody who had them from anywhere; leaving them out is our own choice
DELETE FROM loot_pool_items WHERE pool = 'finery' AND item_type_id IN (708, 970, 1094);

-- Their own things, besides what everybody may have.
INSERT INTO loot_rules (pool, npc_match, chance_first, chance_more, max_items, social_group, source)
  SELECT n.pool, n.npc_match, n.chance, 0, 1, n.social_group, n.source FROM (
    SELECT 1 AS place, 'finery' AS pool, 'humanoid' AS npc_match, 0.04 AS chance, 'Nightsister' AS social_group, 'clothes: two players (Nightsister Hunting, January 2005; swganh wiki), ordinary ones; the chance: our own choice' AS source
    UNION ALL SELECT 2, 'nightsister_arms', 'humanoid', 0.04, 'Nightsister', 'what: Nightsister Hunting, January 2005, and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 3, 'finery', 'humanoid', 0.04, 'Singing Mountain clan', 'as the Nightsisters'
    UNION ALL SELECT 4, 'clan_arms', 'humanoid', 0.03, 'Singing Mountain clan', 'as the Nightsisters, but no lances of theirs: swganh wiki; the chance: our own choice'
    UNION ALL SELECT 5, 'tusken_arms', 'humanoid', 0.06, 'Tusken Raider', 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 6, 'tusken_clothes', 'humanoid', 0.05, 'Tusken Raider', 'as their weapons; robe and helmet since Publish 8 (patch notes)'
    UNION ALL SELECT 7, 'corsec', 'humanoid', 0.2, 'CorSec', 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 8, 'rogue_corsec', 'humanoid', 0.2, 'rogue CorSec', 'as CorSec; only they have the badges (swganh wiki)'
    UNION ALL SELECT 9, 'imperial_arms', 'humanoid', 0.05, 'Imperial', 'what: swganh wiki, which says DH-17: the carbine is our reading; the chance: our own choice'
    UNION ALL SELECT 10, 'rebel_arms', 'humanoid', 0.05, 'Rebel', 'laser carbine: swganh wiki; the DH17, which they carry, and the chance: our own choice'
    UNION ALL SELECT 11, 'aakuan', 'humanoid', 0.04, 'Aakuans', 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 12, 'nyax', 'humanoid', 0.03, 'followers of Lord Nyax', 'what: Loot List, February 2004, and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 13, 'nym_arms', 'humanoid', 0.05, 'Nym', 'carbines, pistols and polearms: Loot List, February 2004; which ones and the chance: our own choice'
    UNION ALL SELECT 14, 'marauder_arms', 'humanoid', 0.05, 'marauder', 'our own choice: the axe they hold'
    UNION ALL SELECT 15, 'janta_arms', 'humanoid', 0.06, 'Janta tribe', 'what: a loot guide of March 2005 and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 16, 'janta_arms', 'humanoid', 0.06, 'Kunga tribe', 'as the Janta'
    UNION ALL SELECT 17, 'janta_arms', 'humanoid', 0.06, 'Mokk tribe', 'as the Janta'
    UNION ALL SELECT 18, 'donkuwah_arms', 'humanoid', 0.06, 'Donkuwah tribe', 'what: a loot guide of March 2005 and swganh wiki; the chance: our own choice'
    UNION ALL SELECT 19, 'donkuwah_arms', 'humanoid', 0.06, 'Pubam', 'as the Donkuwah'
    UNION ALL SELECT 20, 'arms', '%krayt%', 0.025, 'krayt dragon', 'weapons and armor, seldom: a loot guide of March 2005; the chance: our own choice'
    UNION ALL SELECT 21, 'armor', '%krayt%', 0.025, 'krayt dragon', 'as the weapons'
    UNION ALL SELECT 22, 'rancor_arms', '%rancor%', 0.015, 'rancor', 'vibroknucklers, swords, carbines, pistols: Loot List, February 2004; which ones and the chance: our own choice'
    UNION ALL SELECT 23, 'armor', '%rancor%', 0.005, 'rancor', 'Loot List, February 2004; the chance: our own choice') n
  WHERE NOT EXISTS (SELECT 1 FROM loot_rules r WHERE r.pool = n.pool AND r.npc_match = n.npc_match AND r.social_group = n.social_group)
  ORDER BY n.place;

-- Their own junk. Everybody else has the general one.
INSERT IGNORE INTO loot_group_pools (npc_match, social_group, instead_of, pool, share, source) VALUES
  ('humanoid', 'Meatlump', 'junk', 'junk_meatlump', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Swoop', 'junk', 'junk_swoop', 70, 'Patch 12 Loot Table, early 2005 (their leader; that all have it: reconstructed)'),
  ('humanoid', 'Desert Demon', 'junk', 'junk_desert_demon', 70, 'Patch 12 Loot Table, early 2005; the viewscreen: swganh wiki'),
  ('humanoid', 'Dune Stalker', 'junk', 'junk_dune_stalker', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Jabba', 'junk', 'junk_jabba', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Valarian', 'junk', 'junk_valarian', 70, 'Patch 12 Loot Table, early 2005'),
  ('hutt_expedition%', 'Hutt', 'junk', 'junk_hutt_expedition', 70, 'Patch 12 Loot Table, early 2005 (the Hutt expeditionary force on Yavin 4)'),
  ('humanoid', 'Hidden Daggers', 'junk', 'junk_hidden_daggers', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Skaak Tipper Gang', 'junk', 'junk_skaak_tipper', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Beldonnas league', 'junk', 'junk_beldonna', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Aakuans', 'junk', 'junk_aakuan', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Cobral', 'junk', 'junk_cobral', 70, 'Patch 12 Loot Table, early 2005; the viewscreen: swganh wiki'),
  ('humanoid', 'flail', 'junk', 'junk_flail', 30, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Binayre', 'junk', 'junk_binayre', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Chunker Gang', 'junk', 'junk_chunker', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Sleemo Gang', 'junk', 'junk_sleemo', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Kobola', 'junk', 'junk_kobola', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Mummer Gang', 'junk', 'junk_mummer', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'canyon corsairs', 'junk', 'junk_corsair', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Blood Razor pirates', 'junk', 'junk_small_motor', 30, 'swganh wiki, one player'),
  ('humanoid', 'mercenary', 'junk', 'junk_small_motor', 30, 'swganh wiki, one player'),
  ('humanoid', 'Lost Aqualish Regiment', 'junk', 'junk_lost_aqualish', 30, 'Patch 12 Loot Table, early 2005 (their droid batteries wait until droids need them)'),
  ('humanoid', 'Jawa', 'junk', 'junk_jawa', 30, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Dim-U', 'junk', 'junk_dim_u', 70, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Tusken Raider', 'junk', 'junk_tusken', 30, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Weequay', 'junk', 'junk_weequay', 30, 'Patch 12 Loot Table, early 2005'),
  ('humanoid', 'Thug', 'junk', 'junk_thug', 70, 'Patch 12 Loot Table, early 2005 (its "Thugs"; that this group is meant: reconstructed)'),
  ('crackdown_%', 'Imperial', 'junk', 'junk_soldier', 30, 'Patch 12 Loot Table, early 2005 (its "Stormtroopers")');

-- What the dealers pay for what is new; reconstructed, as much as for things of its kind.
INSERT IGNORE INTO junk_items (item_type_id, buyer, price, only_looted, name) VALUES
  (3450, 'misc', 30, 0, 'Palm Frond'),
  (3451, 'misc', 60, 0, 'No Division'),
  (3452, 'misc', 60, 0, 'Party Poster'),
  (3453, 'misc', 60, 0, 'Spitting Rawl'),
  (3454, 'misc', 60, 0, 'Defensive Stance'),
  (3455, 'misc', 60, 0, 'Valley View'),
  (3456, 'misc', 60, 0, 'Freedom'),
  (3457, 'misc', 60, 0, 'VICTORY'),
  (3458, 'misc', 60, 0, 'Wanted Poster: Trandoshan'),
  (3459, 'misc', 60, 0, 'Cargo Port Blueprint'),
  (3460, 'misc', 60, 0, 'RIS One-Sheet'),
  (2633, 'arms', 130, 1, 'Nightsister Lance'),
  (2667, 'arms', 90, 1, 'Nyax Sword'),
  (2652, 'arms', 90, 1, 'Curved Nyax Sword'),
  (2629, 'arms', 50, 1, 'Janta Knife'),
  (2638, 'arms', 50, 1, 'Janta Staff'),
  (2628, 'arms', 50, 1, 'Donkuwah Knife'),
  (736, 'finery', 55, 1, 'Tusken Raider Robe'),
  (922, 'finery', 55, 1, 'Tusken Raider Robe'),
  (1292, 'finery', 35, 1, 'Tusken Raider Helmet'),
  (605, 'finery', 35, 1, 'Tusken Raider Helmet'),
  (800, 'finery', 35, 1, 'Tusken Raider Gloves'),
  (586, 'finery', 35, 1, 'Tusken Raider Boots'),
  (924, 'finery', 35, 1, 'Tusken Raider Bandolier'),
  (747, 'finery', 35, 1, 'Tusken Raider Bandolier'),
  (548, 'finery', 35, 1, 'Tusken Raider Bandolier'),
  (557, 'finery', 35, 1, 'Tusken Raider Belt'),
  (640, 'finery', 60, 1, 'Aa''kuan Ring'),
  (789, 'finery', 35, 1, 'Aa''kuan Belt'),
  (812, 'finery', 35, 1, 'Aa''kuan Shirt'),
  (550, 'finery', 55, 1, 'Aa''kuan Robe');
-- "Completed loot kit items" sell for 1,000 (patch notes of Publish 9, June 2004). We had guessed 500.
UPDATE junk_items SET price = 1000 WHERE item_type_id IN (3251, 3252, 3253, 3254, 3255) AND price = 500;
