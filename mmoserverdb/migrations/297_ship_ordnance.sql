-- Missiles, countermeasures and wings that open, as the client knows them (docs/SPACE.md, "Missiles"). Written by tools/client/ship_ordnance_sql.py
-- from the Publish 14 client's tables: edit that, not this.
--
-- Needs migration 280. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS ship_missiles (
  id TINYINT UNSIGNED NOT NULL PRIMARY KEY COMMENT 'missile_type_id of the client''s datatables/space/missiles.iff',
  name VARCHAR(40) NOT NULL,
  min_seconds FLOAT NOT NULL COMMENT 'it flies so long at least',
  max_seconds FLOAT NOT NULL,
  speed FLOAT NOT NULL COMMENT 'm/s',
  counter_factor FLOAT NOT NULL COMMENT 'how well countermeasures work on it',
  lock_seconds FLOAT NOT NULL COMMENT 'so long the target has to be before the nose',
  lock_angle FLOAT NOT NULL COMMENT 'degrees off it',
  difficulty FLOAT NOT NULL COMMENT 'what a countermeasure has to be better than'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_missiles (id, name, min_seconds, max_seconds, speed, counter_factor, lock_seconds, lock_angle, difficulty) VALUES
  (0, 'player_concussion_mk1', 1, 5, 100, 1, 2, 15, 50),
  (1, 'player_concussion_mk2', 1, 6, 100, 1, 2, 15, 60),
  (2, 'player_concussion_mk3', 1, 7, 100, 1, 2, 15, 70),
  (3, 'player_imagerec_mk1', 1, 6, 100, 0.9, 1, 20, 70),
  (4, 'player_imagerec_mk2', 1, 7, 100, 0.9, 1, 20, 80),
  (5, 'player_proton_mk1', 1, 5, 100, 1, 2, 15, 50),
  (6, 'player_proton_mk2', 1, 6, 100, 1, 2, 15, 60),
  (7, 'player_proton_mk3', 1, 7, 100, 1, 2, 15, 70),
  (8, 'player_proton_mk4', 1, 7, 100, 1, 2, 15, 80),
  (9, 'player_seismic_mk1', 1, 5, 100, 1, 2, 15, 50),
  (10, 'player_seismic_mk2', 1, 6, 100, 1, 2, 15, 60),
  (11, 'player_seismic_mk3', 1, 7, 100, 1, 2, 15, 70),
  (12, 'player_spacebomb_mk1', 1, 12, 50, 1, 2, 15, 20),
  (13, 'player_spacebomb_mk2', 1, 12, 50, 1, 2, 15, 30),
  (16, 'ai_proton_tier1', 1, 5, 100, 1, 2, 15, 50),
  (17, 'ai_proton_tier2', 1, 6, 100, 1, 2, 15, 60),
  (18, 'ai_proton_tier3', 1, 7, 100, 1, 2, 15, 70),
  (19, 'ai_proton_tier4', 1, 7, 100, 1, 2, 15, 80),
  (20, 'ai_proton_tier5', 1, 7, 100, 1, 2, 15, 90);

CREATE TABLE IF NOT EXISTS ship_ammunition (
  model VARCHAR(128) NOT NULL PRIMARY KEY COMMENT 'of a pack: item_types.object_string',
  launcher VARCHAR(64) NOT NULL COMMENT 'ship_components.name: what it is loaded into',
  kind TINYINT UNSIGNED NOT NULL COMMENT 'ship_missiles.id, or countermeasure_type_id of the client''s countermeasures.iff',
  on_shields FLOAT NOT NULL,
  on_armor FLOAT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
REPLACE INTO ship_ammunition (model, launcher, kind, on_shields, on_armor) VALUES
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_concussion_missile_mk1.iff', 'wpn_launcher_concussion_mk1', 0, 0.9, 0.1),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_concussion_missile_mk2.iff', 'wpn_launcher_concussion_mk2', 1, 0.9, 0.1),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_concussion_missile_mk3.iff', 'wpn_launcher_concussion_mk3', 2, 0.9, 0.1),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_imagerec_missile_mk1.iff', 'wpn_launcher_imagerec_mk1', 3, 0.5, 0.5),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_imagerec_missile_mk2.iff', 'wpn_launcher_imagerec_mk2', 4, 0.5, 0.5),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_proton_missile_mk1.iff', 'wpn_launcher_proton_mk1', 5, 0.5, 0.5),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_proton_missile_mk2.iff', 'wpn_launcher_proton_mk2', 6, 0.5, 0.5),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_proton_missile_mk3.iff', 'wpn_launcher_proton_mk3', 7, 0.5, 0.5),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_proton_missile_mk4.iff', 'wpn_launcher_proton_mk4', 8, 0.5, 0.5),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_seismic_missile_mk1.iff', 'wpn_launcher_seismic_mk1', 9, 0.1, 0.9),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_seismic_missile_mk2.iff', 'wpn_launcher_seismic_mk2', 10, 0.1, 0.9),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_seismic_missile_mk3.iff', 'wpn_launcher_seismic_mk3', 11, 0.1, 0.9),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_spacebomb_missile_mk1.iff', 'wpn_launcher_spacebomb_mk1', 12, 0.75, 0.75),
  ('object/tangible/ship/crafted/weapon/missile/shared_wpn_spacebomb_missile_mk2.iff', 'wpn_launcher_spacebomb_mk2', 13, 0.75, 0.75),
  ('object/tangible/ship/crafted/weapon/missile/shared_countermeasure_chaff_pack.iff', 'countermeasure_chaff_launcher', 0, 0, 0),
  ('object/tangible/ship/crafted/weapon/missile/shared_countermeasure_decoy_pack.iff', 'countermeasure_decoy_launcher', 1, 0, 0),
  ('object/tangible/ship/crafted/weapon/missile/shared_countermeasure_microchaff_pack.iff', 'countermeasure_microchaff_launcher', 2, 0, 0),
  ('object/tangible/ship/crafted/weapon/missile/shared_countermeasure_confuser_pack.iff', 'countermeasure_confuser_launcher', 3, 0, 0),
  ('object/tangible/ship/crafted/weapon/missile/shared_countermeasure_em_pack.iff', 'countermeasure_em_launcher', 4, 0, 0);

ALTER TABLE ship_components
  ADD COLUMN IF NOT EXISTS ordnance TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1: launches missiles, 2: throws countermeasures';
UPDATE ship_components SET ordnance = 1 WHERE name IN (
  'wpn_xwing_missile_s01', 'wpn_seinar_concussion_missile_s01', 'wpn_sienar_heatseeker_missile_s01', 'wpn_slayn_imagerec_missile_s01', 'wpn_incom_proton_missile_s01',
  'wpn_incom_seismic_missile_s01', 'wpn_crafted_basic_launcher', 'wpn_launcher_concussion_mk1', 'wpn_launcher_concussion_mk2', 'wpn_launcher_concussion_mk3',
  'wpn_launcher_proton_mk1', 'wpn_launcher_proton_mk2', 'wpn_launcher_proton_mk3', 'wpn_launcher_proton_mk4', 'wpn_launcher_imagerec_mk1', 'wpn_launcher_imagerec_mk2',
  'wpn_launcher_seismic_mk1', 'wpn_launcher_seismic_mk2', 'wpn_launcher_seismic_mk3', 'wpn_launcher_spacebomb_mk1', 'wpn_launcher_spacebomb_mk2');
UPDATE ship_components SET ordnance = 2 WHERE name IN (
  'wpn_crafted_chaff_launcher', 'countermeasure_chaff_launcher', 'countermeasure_decoy_launcher', 'countermeasure_microchaff_launcher', 'countermeasure_confuser_launcher',
  'countermeasure_em_launcher', 'wpn_std_countermeasure');

-- Wings that open: these ships of the client have them. Open they make the ship a little slower.
ALTER TABLE ship_kits
  ADD COLUMN IF NOT EXISTS wing_speed FLOAT NULL COMMENT 'its share of its speed with open wings; NULL: it has none that open';
UPDATE ship_kits SET wing_speed = 0.95 WHERE chassis IN (
  'bwing', 'bwing_tier1', 'bwing_tier2', 'bwing_tier3', 'bwing_tier4', 'bwing_tier5', 'player_bwing', 'player_xwing', 'xwing', 'xwing_tier1', 'xwing_tier2', 'xwing_tier3',
  'xwing_tier4', 'xwing_tier5');
