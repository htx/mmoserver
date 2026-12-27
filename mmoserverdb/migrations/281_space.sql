-- Ships of players and NPCs, and space (docs/SPACE.md): what the starter ships and the pirates' ships are worth, the stations, and
-- where one comes out after the launch. The client has none of these numbers but the stations' places: they are reconstructed.
--
-- Needs migration 280. Safe to run twice: players' ships stay as they are.
USE swganh;

-- a ready-made ship: a starter ship, an NPC's
CREATE TABLE IF NOT EXISTS ship_kits (
  kit VARCHAR(40) NOT NULL,
  chassis VARCHAR(40) NOT NULL COMMENT 'ship_chassis_slots.chassis',
  model VARCHAR(128) NOT NULL,
  device_model VARCHAR(128) NOT NULL DEFAULT '' COMMENT 'what is in the datapad for it; empty: not for players',
  device_name VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'space_item_n',
  name_file VARCHAR(40) NOT NULL DEFAULT 'space_ship',
  name_key VARCHAR(40) NOT NULL,
  hull FLOAT NOT NULL,
  radius FLOAT NOT NULL DEFAULT 8 COMMENT 'metres: what a bolt has to come near',
  certificate VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'what its pilot has to have learned (skillcommands)',
  hyperdrive TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (kit)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- What a part is worth. The columns of ship_kit_parts and ship_parts are the same; which ones count depends on the slot:
--   all parts: armor and hits (points), energy (of the reactor's output), mass
--   weapons: damage, its worth against shields and armour, energy of the capacitor for a shot, seconds between shots
--   shields: front, back (points), recharge (a second, both together); capacitor and booster: store, recharge (a second)
--   engine and booster: speed (m/s), acceleration; engine: braking, turns (rad/s, at half speed a full one: the client's
--   flight), reactor: output
CREATE TABLE IF NOT EXISTS ship_kit_parts (
  kit VARCHAR(40) NOT NULL,
  slot TINYINT UNSIGNED NOT NULL,
  component VARCHAR(64) NOT NULL,
  armor FLOAT NOT NULL DEFAULT 0,
  hits FLOAT NOT NULL DEFAULT 0,
  energy FLOAT NOT NULL DEFAULT 0,
  mass FLOAT NOT NULL DEFAULT 0,
  min_damage FLOAT NOT NULL DEFAULT 0,
  max_damage FLOAT NOT NULL DEFAULT 0,
  on_shields FLOAT NOT NULL DEFAULT 0,
  on_armor FLOAT NOT NULL DEFAULT 0,
  shot_energy FLOAT NOT NULL DEFAULT 0,
  shot_seconds FLOAT NOT NULL DEFAULT 0,
  front FLOAT NOT NULL DEFAULT 0,
  back FLOAT NOT NULL DEFAULT 0,
  store FLOAT NOT NULL DEFAULT 0,
  recharge FLOAT NOT NULL DEFAULT 0,
  output FLOAT NOT NULL DEFAULT 0,
  speed FLOAT NOT NULL DEFAULT 0,
  acceleration FLOAT NOT NULL DEFAULT 0,
  braking FLOAT NOT NULL DEFAULT 0,
  yaw FLOAT NOT NULL DEFAULT 0,
  pitch FLOAT NOT NULL DEFAULT 0,
  roll FLOAT NOT NULL DEFAULT 0,
  yaw_acceleration FLOAT NOT NULL DEFAULT 0,
  pitch_acceleration FLOAT NOT NULL DEFAULT 0,
  roll_acceleration FLOAT NOT NULL DEFAULT 0,
  PRIMARY KEY (kit, slot)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Players' ships. The object is the ship; its control device in the datapad has the next number.
CREATE TABLE IF NOT EXISTS ships (
  id BIGINT(20) UNSIGNED NOT NULL,
  owner BIGINT(20) UNSIGNED NOT NULL COMMENT 'the character',
  kit VARCHAR(40) NOT NULL,
  name VARCHAR(64) NOT NULL DEFAULT '',
  hull FLOAT NOT NULL,
  planet INT NOT NULL COMMENT 'where it stands, or came from',
  port VARCHAR(64) NOT NULL COMMENT 'the starport: terminals.dataStr',
  flies INT NULL COMMENT 'the space zone it is out in',
  made TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY owner (owner)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS ship_parts LIKE ship_kit_parts;
ALTER TABLE ship_parts DROP PRIMARY KEY, DROP COLUMN IF EXISTS kit,
  ADD COLUMN IF NOT EXISTS ship_id BIGINT(20) UNSIGNED NOT NULL FIRST,
  ADD COLUMN IF NOT EXISTS armor_now FLOAT NOT NULL AFTER armor,
  ADD COLUMN IF NOT EXISTS hits_now FLOAT NOT NULL AFTER hits,
  ADD PRIMARY KEY (ship_id, slot);

CREATE TABLE IF NOT EXISTS space_stations (
  id INT UNSIGNED NOT NULL,
  zone INT NOT NULL COMMENT 'the space it is in: planet.planet_id',
  lands_on INT NOT NULL COMMENT 'the planet',
  name_key VARCHAR(40) NOT NULL COMMENT 'space/space_mobile_type',
  model VARCHAR(128) NOT NULL,
  x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL,
  arrive_x FLOAT NOT NULL COMMENT 'who comes up from the planet comes out here, his nose to the station', arrive_y FLOAT NOT NULL, arrive_z FLOAT NOT NULL,
  radius FLOAT NOT NULL DEFAULT 150,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The three ships a pilot starts with, one for each side (the client: space_ship "(Basic)", certificates of the first pilot skills),
-- slow and weak, without a hyperdrive. Then the pirates', of the first of five strengths ("tier1").
REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, hyperdrive) VALUES
  ('basic_z95', 'player_basic_z95', 'object/ship/player/shared_player_basic_z95.iff', 'object/intangible/ship/shared_basic_z95_pcd.iff', 'z95_pcd', 'space_ship', 'player_basic_z95', 250, 9, 'cert_starships_z95headhunter', 0),
  ('basic_tiefighter', 'player_basic_tiefighter', 'object/ship/player/shared_player_basic_tiefighter.iff', 'object/intangible/ship/shared_basic_tiefighter_pcd.iff', 'tiefighter_pcd', 'space_ship', 'player_basic_tiefighter', 220, 7, 'cert_starships_tiefighterlight', 0),
  ('basic_hutt_light', 'player_basic_hutt_light', 'object/ship/player/shared_player_basic_hutt_light.iff', 'object/intangible/ship/shared_basic_hutt_light_pcd.iff', 'hutt_light_pcd', 'space_ship', 'player_basic_hutt_light', 230, 7, 'cert_starships_lighthuttfighter', 0),
  ('blacksun_fighter_s01_tier1', 'blacksun_light_tier1', 'object/ship/shared_blacksun_light_s01.iff', '', '', 'space/ship_names', 'blacksun_fighter_s01_tier1', 90, 8, '', 0),
  ('blacksun_bomber_s01_tier1', 'blacksun_medium_tier1', 'object/ship/shared_blacksun_medium_s01.iff', '', '', 'space/ship_names', 'blacksun_bomber_s01_tier1', 140, 13, '', 0),
  ('hutt_fighter_s01_tier1', 'hutt_light_tier1', 'object/ship/shared_hutt_light_s01.iff', '', '', 'space/ship_names', 'hutt_fighter_s01_tier1', 80, 7, '', 0),
  ('hutt_pirate_s01_tier1', 'hutt_medium_tier1', 'object/ship/shared_hutt_medium_s01.iff', '', '', 'space/ship_names', 'hutt_pirate_s01_tier1', 130, 12, '', 0),
  ('reb_z95_tier1', 'z95_tier1', 'object/ship/shared_z95.iff', '', '', 'space/ship_names', 'reb_z95_tier1', 100, 9, '', 0),
  ('imp_tie_fighter_tier1', 'tiefighter_tier1', 'object/ship/shared_tiefighter.iff', '', '', 'space/ship_names', 'imp_tie_fighter_tier1', 80, 7, '', 0);
REPLACE INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration) VALUES
  ('basic_z95', 0, 'rct_z95_basic', 30, 40, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 1, 'eng_z95_basic', 30, 40, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 48, 14, 22, 1.05, 1.05, 0.945, 1.68, 1.68, 1.05),
  ('basic_z95', 2, 'shd_z95_basic', 30, 40, 1500, 2000, 0, 0, 0, 0, 0, 0, 120, 120, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 4, 'armor_z95_basic', 90, 45, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 5, 'armor_z95_basic', 90, 45, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 6, 'cap_z95_basic', 30, 40, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 340, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 7, 'bst_z95_basic', 30, 40, 700, 900, 0, 0, 0, 0, 0, 0, 0, 0, 120, 6, 0, 19.2, 12, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 8, 'ddi_z95_basic', 30, 40, 400, 400, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_z95', 12, 'wpn_z95_basic', 30, 40, 900, 1500, 28, 46, 0.55, 0.6, 14, 0.42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 0, 'rct_tiefighter_basic', 25, 35, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 1, 'eng_tiefighter_basic', 25, 35, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 54, 17, 24, 1.2, 1.2, 1.08, 1.92, 1.92, 1.2),
  ('basic_tiefighter', 2, 'shd_tiefighter_basic', 25, 35, 1500, 2000, 0, 0, 0, 0, 0, 0, 90, 90, 0, 2.5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 4, 'armor_tiefighter_basic', 75, 37.5, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 5, 'armor_tiefighter_basic', 75, 37.5, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 6, 'cap_tiefighter_basic', 25, 35, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 340, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 7, 'bst_tiefighter_basic', 25, 35, 700, 900, 0, 0, 0, 0, 0, 0, 0, 0, 120, 6, 0, 21.6, 12, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 8, 'ddi_tiefighter_basic', 25, 35, 400, 400, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_tiefighter', 12, 'wpn_tiefighter_basic', 25, 35, 900, 1500, 30, 48, 0.5, 0.65, 14, 0.4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 0, 'rct_tiefighter_basic', 28, 38, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 1, 'eng_tiefighter_basic', 28, 38, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 51, 16, 23, 1.12, 1.12, 1.008, 1.792, 1.792, 1.12),
  ('basic_hutt_light', 2, 'shd_tiefighter_basic', 28, 38, 1500, 2000, 0, 0, 0, 0, 0, 0, 105, 105, 0, 2.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 4, 'armor_tiefighter_basic', 80, 40, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 5, 'armor_tiefighter_basic', 80, 40, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 6, 'cap_tiefighter_basic', 28, 38, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 340, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 7, 'bst_tiefighter_basic', 28, 38, 700, 900, 0, 0, 0, 0, 0, 0, 0, 0, 120, 6, 0, 20.4, 12, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 8, 'ddi_tiefighter_basic', 28, 38, 400, 400, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('basic_hutt_light', 12, 'wpn_tiefighter_basic', 28, 38, 900, 1500, 29, 47, 0.55, 0.6, 14, 0.42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_fighter_s01_tier1', 0, 'rct_generic', 8, 14, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_fighter_s01_tier1', 1, 'eng_generic', 8, 14, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 37, 10, 14, 0.75, 0.75, 0.675, 1.2, 1.2, 0.75),
  ('blacksun_fighter_s01_tier1', 2, 'shd_generic', 8, 14, 1500, 2000, 0, 0, 0, 0, 0, 0, 38, 38, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_fighter_s01_tier1', 4, 'arm_generic', 28, 14, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_fighter_s01_tier1', 5, 'arm_generic', 28, 14, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_fighter_s01_tier1', 6, 'cap_generic', 8, 14, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_fighter_s01_tier1', 12, 'wpn_generic', 8, 14, 900, 1500, 9, 16, 0.5, 0.5, 12, 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_bomber_s01_tier1', 0, 'rct_generic', 12.4444, 21.7778, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_bomber_s01_tier1', 1, 'eng_generic', 12.4444, 21.7778, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 34, 10, 14, 0.6, 0.6, 0.54, 0.96, 0.96, 0.6),
  ('blacksun_bomber_s01_tier1', 2, 'shd_generic', 12.4444, 21.7778, 1500, 2000, 0, 0, 0, 0, 0, 0, 59.1111, 59.1111, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_bomber_s01_tier1', 4, 'arm_generic', 43.5556, 21.7778, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_bomber_s01_tier1', 5, 'arm_generic', 43.5556, 21.7778, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_bomber_s01_tier1', 6, 'cap_generic', 12.4444, 21.7778, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_bomber_s01_tier1', 12, 'wpn_generic', 12.4444, 21.7778, 900, 1500, 14, 24.8889, 0.5, 0.5, 12, 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_fighter_s01_tier1', 0, 'rct_generic', 7.11111, 12.4444, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_fighter_s01_tier1', 1, 'eng_generic', 7.11111, 12.4444, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 37, 10, 14, 0.75, 0.75, 0.675, 1.2, 1.2, 0.75),
  ('hutt_fighter_s01_tier1', 2, 'shd_generic', 7.11111, 12.4444, 1500, 2000, 0, 0, 0, 0, 0, 0, 33.7778, 33.7778, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_fighter_s01_tier1', 4, 'arm_generic', 24.8889, 12.4444, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_fighter_s01_tier1', 5, 'arm_generic', 24.8889, 12.4444, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_fighter_s01_tier1', 6, 'cap_generic', 7.11111, 12.4444, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_fighter_s01_tier1', 12, 'wpn_generic', 7.11111, 12.4444, 900, 1500, 8, 14.2222, 0.5, 0.5, 12, 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_pirate_s01_tier1', 0, 'rct_generic', 11.5556, 20.2222, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_pirate_s01_tier1', 1, 'eng_generic', 11.5556, 20.2222, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 34, 10, 14, 0.6, 0.6, 0.54, 0.96, 0.96, 0.6),
  ('hutt_pirate_s01_tier1', 2, 'shd_generic', 11.5556, 20.2222, 1500, 2000, 0, 0, 0, 0, 0, 0, 54.8889, 54.8889, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_pirate_s01_tier1', 4, 'arm_generic', 40.4444, 20.2222, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_pirate_s01_tier1', 5, 'arm_generic', 40.4444, 20.2222, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_pirate_s01_tier1', 6, 'cap_generic', 11.5556, 20.2222, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hutt_pirate_s01_tier1', 12, 'wpn_generic', 11.5556, 20.2222, 900, 1500, 13, 23.1111, 0.5, 0.5, 12, 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_z95_tier1', 0, 'rct_generic', 8.88889, 15.5556, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_z95_tier1', 1, 'eng_generic', 8.88889, 15.5556, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 34, 10, 14, 0.6, 0.6, 0.54, 0.96, 0.96, 0.6),
  ('reb_z95_tier1', 2, 'shd_generic', 8.88889, 15.5556, 1500, 2000, 0, 0, 0, 0, 0, 0, 42.2222, 42.2222, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_z95_tier1', 4, 'arm_generic', 31.1111, 15.5556, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_z95_tier1', 5, 'arm_generic', 31.1111, 15.5556, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_z95_tier1', 6, 'cap_generic', 8.88889, 15.5556, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_z95_tier1', 12, 'wpn_generic', 8.88889, 15.5556, 900, 1500, 10, 17.7778, 0.5, 0.5, 12, 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_tier1', 0, 'rct_generic', 7.11111, 12.4444, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_tier1', 1, 'eng_generic', 7.11111, 12.4444, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 37, 10, 14, 0.75, 0.75, 0.675, 1.2, 1.2, 0.75),
  ('imp_tie_fighter_tier1', 2, 'shd_generic', 7.11111, 12.4444, 1500, 2000, 0, 0, 0, 0, 0, 0, 33.7778, 33.7778, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_tier1', 4, 'arm_generic', 24.8889, 12.4444, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_tier1', 5, 'arm_generic', 24.8889, 12.4444, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_tier1', 6, 'cap_generic', 7.11111, 12.4444, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_tier1', 12, 'wpn_generic', 7.11111, 12.4444, 900, 1500, 8, 14.2222, 0.5, 0.5, 12, 0.9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- The stations stand where the client's datatables/space/spacestation says.
REPLACE INTO space_stations (id, zone, lands_on, name_key, model, x, y, z, arrive_x, arrive_y, arrive_z, radius) VALUES
  (1, 10, 0, 'station_corellia', 'object/ship/shared_spacestation_neutral.iff', 6519, -5373, -2600, 5781, -4765, -2305, 600),
  (2, 10, 7, 'station_talus', 'object/ship/shared_spacestation_neutral.iff', -6348, -5274, -3956, -5654, -4697, -3523, 600),
  (3, 12, 1, 'station_dantooine', 'object/ship/shared_spacestation_neutral.iff', 1359, -742, -5902, 1136, -620, -4934, 600),
  (4, 13, 2, 'station_dathomir', 'object/ship/shared_spacestation_neutral.iff', -6880, 2742, -3956, -6060, 2415, -3484, 600),
  (5, 14, 3, 'station_endor', 'object/ship/shared_spacestation_neutral.iff', -5268, -1500, 5209, -4571, -1301, 4519, 600),
  (6, 19, 4, 'station_lok', 'object/ship/shared_spacestation_neutral.iff', -6235, -5341, 113, -5475, -4690, 99, 600),
  (7, 20, 5, 'station_naboo', 'object/ship/shared_spacestation_neutral.iff', -2491, 905, -6460, -2134, 775, -5534, 600),
  (8, 20, 6, 'station_rori', 'object/ship/shared_spacestation_neutral.iff', 6226, -4450, 484, 5414, -3869, 420, 600),
  (9, 22, 8, 'station_tatooine', 'object/ship/shared_spacestation_neutral.iff', 2311, -5872, 1865, 1959, -4979, 1581, 600),
  (10, 24, 9, 'station_yavin4', 'object/ship/shared_spacestation_neutral.iff', -5570, -5167, -5234, -4966, -4606, -4666, 600);

-- A ship for a character, as good as new: the number of the ship, 0 when there is no such kit. Its control device gets the next one.
DROP FUNCTION IF EXISTS sf_ShipCreate;
DELIMITER $$
CREATE FUNCTION sf_ShipCreate(owner_id BIGINT(20) UNSIGNED, kit_name VARCHAR(40), at_planet INT, at_port VARCHAR(64)) RETURNS BIGINT(20) UNSIGNED SQL SECURITY INVOKER
BEGIN
  DECLARE new_id BIGINT(20) UNSIGNED DEFAULT 0;
  IF NOT EXISTS (SELECT 1 FROM ship_kits WHERE kit = kit_name AND device_model <> '') THEN
    RETURN 0;
  END IF;
  SELECT GREATEST(38654705664, IFNULL(MAX(id), 0) + 2) FROM ships INTO new_id;
  INSERT INTO ships (id, owner, kit, hull, planet, port) SELECT new_id, owner_id, kit, hull, at_planet, at_port FROM ship_kits WHERE kit = kit_name;
  INSERT INTO ship_parts (ship_id, slot, component, armor, armor_now, hits, hits_now, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds,
      front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration)
    SELECT new_id, slot, component, armor, armor, hits, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds,
      front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration
      FROM ship_kit_parts WHERE kit = kit_name;
  RETURN new_id;
END $$
DELIMITER ;

-- Who leaves space without landing (he has logged out, or nobody runs that space any more): his place is the starport he came from.
DROP FUNCTION IF EXISTS sf_ShipComeHome;
DELIMITER $$
CREATE FUNCTION sf_ShipComeHome(character_id BIGINT(20) UNSIGNED) RETURNS INT SQL SECURITY INVOKER
BEGIN
  DECLARE home INT DEFAULT NULL;
  SELECT planet FROM ships WHERE owner = character_id AND flies IS NOT NULL ORDER BY id LIMIT 1 INTO home;
  UPDATE characters SET parent_id = 0, planet_id = IFNULL(home, 8) WHERE id = character_id;
  UPDATE ships SET flies = NULL WHERE owner = character_id;
  RETURN IFNULL(home, 8);
END $$
DELIMITER ;
