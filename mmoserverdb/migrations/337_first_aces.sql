-- The fourth missions of the first trainers were too easy: a scripted pilot of modest skill in the first ship won every one of them. Their aces are stronger, and have two
-- guards (docs/SPACE.md, "Missions"). 310 and 311 have the same for new databases. Written by tools/reference/pilot_missions_sql.py: edit that, not this.
--
-- Needs migration 311. Safe to run twice.
USE swganh;

REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, starter) VALUES
  ('imp_tie_fighter_veteran_tier2', 'tiefighter_tier2', 'object/ship/shared_tiefighter.iff', '', '', 'space/ship_names', 'imp_tie_fighter_veteran_tier2', 2000, 7, '', 0),
  ('bestine_pirate_leader_tier2', 'z95_tier2', 'object/ship/shared_z95.iff', '', '', 'space/ship_names', 'bestine_pirate_leader_tier2', 2200, 9, '', 0),
  ('reb_xwing_leader_tier2', 'xwing_tier2', 'object/ship/shared_xwing.iff', '', '', 'space/ship_names', 'reb_xwing_leader_tier2', 2200, 9, '', 0),
  ('reb_bwing_prototype_tier2', 'bwing_tier2', 'object/ship/shared_bwing.iff', '', '', 'space/ship_names', 'reb_bwing_prototype_tier2', 2600, 10, '', 0),
  ('blacksun_ace_s04_tier2', 'blacksun_light_tier2', 'object/ship/shared_blacksun_light_s04.iff', '', '', 'space/ship_names', 'blacksun_ace_s04_tier2', 2000, 8, '', 0),
  ('hidden_daggers_eliminator_tier2', 'blacksun_light_tier2', 'object/ship/shared_blacksun_light_s03.iff', '', '', 'space/ship_names', 'hidden_daggers_eliminator_tier2', 2000, 8, '', 0);

DELETE FROM ship_kit_parts WHERE kit IN ('imp_tie_fighter_veteran_tier2', 'bestine_pirate_leader_tier2', 'reb_xwing_leader_tier2', 'reb_bwing_prototype_tier2', 'blacksun_ace_s04_tier2', 'hidden_daggers_eliminator_tier2');
INSERT INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration) VALUES
  ('imp_tie_fighter_veteran_tier2', 0, 'rct_generic', 200, 320, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_veteran_tier2', 1, 'eng_incom_fusialthrust', 200, 320, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 40, 12, 16, 0.8, 0.8, 0.72, 1.28, 1.28, 0.8),
  ('imp_tie_fighter_veteran_tier2', 2, 'shd_generic', 200, 320, 1500, 2000, 0, 0, 0, 0, 0, 0, 840, 840, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_veteran_tier2', 4, 'arm_generic', 600, 300, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_veteran_tier2', 5, 'arm_generic', 600, 300, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_veteran_tier2', 6, 'cap_generic', 200, 320, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('imp_tie_fighter_veteran_tier2', 12, 'wpn_light_blaster_green', 200, 320, 900, 1500, 110, 170, 0.5, 0.5, 12, 0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('bestine_pirate_leader_tier2', 0, 'rct_generic', 220, 352, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('bestine_pirate_leader_tier2', 1, 'eng_incom_fusialthrust', 220, 352, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 39.0582, 12, 16, 0.770075, 0.770075, 0.693067, 1.23212, 1.23212, 0.770075),
  ('bestine_pirate_leader_tier2', 2, 'shd_generic', 220, 352, 1500, 2000, 0, 0, 0, 0, 0, 0, 924, 924, 0, 24.2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('bestine_pirate_leader_tier2', 4, 'arm_generic', 660, 330, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('bestine_pirate_leader_tier2', 5, 'arm_generic', 660, 330, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('bestine_pirate_leader_tier2', 6, 'cap_generic', 220, 352, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('bestine_pirate_leader_tier2', 12, 'wpn_light_blaster', 220, 352, 900, 1500, 115.369, 178.298, 0.5, 0.5, 12, 0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_xwing_leader_tier2', 0, 'rct_generic', 220, 352, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_xwing_leader_tier2', 1, 'eng_incom_fusialthrust', 220, 352, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 39.0582, 12, 16, 0.770075, 0.770075, 0.693067, 1.23212, 1.23212, 0.770075),
  ('reb_xwing_leader_tier2', 2, 'shd_generic', 220, 352, 1500, 2000, 0, 0, 0, 0, 0, 0, 924, 924, 0, 24.2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_xwing_leader_tier2', 4, 'arm_generic', 660, 330, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_xwing_leader_tier2', 5, 'arm_generic', 660, 330, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_xwing_leader_tier2', 6, 'cap_generic', 220, 352, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_xwing_leader_tier2', 12, 'wpn_incom_blaster', 220, 352, 900, 1500, 115.369, 178.298, 0.5, 0.5, 12, 0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_bwing_prototype_tier2', 0, 'rct_generic', 260, 416, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_bwing_prototype_tier2', 1, 'eng_incom_fusialthrust', 260, 416, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 37.4606, 12, 16, 0.720299, 0.720299, 0.648269, 1.15248, 1.15248, 0.720299),
  ('reb_bwing_prototype_tier2', 2, 'shd_generic', 260, 416, 1500, 2000, 0, 0, 0, 0, 0, 0, 1092, 1092, 0, 28.6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_bwing_prototype_tier2', 4, 'arm_generic', 780, 390, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_bwing_prototype_tier2', 5, 'arm_generic', 780, 390, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_bwing_prototype_tier2', 6, 'cap_generic', 260, 416, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('reb_bwing_prototype_tier2', 12, 'wpn_light_blaster', 260, 416, 900, 1500, 125.419, 193.83, 0.5, 0.5, 12, 0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_ace_s04_tier2', 0, 'rct_generic', 200, 320, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_ace_s04_tier2', 1, 'eng_incom_fusialthrust', 200, 320, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 40, 12, 16, 0.8, 0.8, 0.72, 1.28, 1.28, 0.8),
  ('blacksun_ace_s04_tier2', 2, 'shd_generic', 200, 320, 1500, 2000, 0, 0, 0, 0, 0, 0, 840, 840, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_ace_s04_tier2', 4, 'arm_generic', 600, 300, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_ace_s04_tier2', 5, 'arm_generic', 600, 300, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_ace_s04_tier2', 6, 'cap_generic', 200, 320, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('blacksun_ace_s04_tier2', 12, 'wpn_light_blaster', 200, 320, 900, 1500, 110, 170, 0.5, 0.5, 12, 0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_eliminator_tier2', 0, 'rct_generic', 200, 320, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_eliminator_tier2', 1, 'eng_incom_fusialthrust', 200, 320, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 40, 12, 16, 0.8, 0.8, 0.72, 1.28, 1.28, 0.8),
  ('hidden_daggers_eliminator_tier2', 2, 'shd_generic', 200, 320, 1500, 2000, 0, 0, 0, 0, 0, 0, 840, 840, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_eliminator_tier2', 4, 'arm_generic', 600, 300, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_eliminator_tier2', 5, 'arm_generic', 600, 300, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_eliminator_tier2', 6, 'cap_generic', 200, 320, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_eliminator_tier2', 12, 'wpn_light_blaster', 200, 320, 900, 1500, 110, 170, 0.5, 0.5, 12, 0.8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits, part_level, part_percent, attackers, spread, pause_seconds) VALUES
  ('imp_tie_fighter_veteran_tier2', 'tiefighter_tier2', 'imperial', 'all', 1100, 250, 60, 150, 2, 15, 0, 0.03, 0),
  ('bestine_pirate_leader_tier2', 'z95_tier2', 'pirate', 'all', 1100, 275, 66, 165, 2, 15, 0, 0.03, 0),
  ('reb_xwing_leader_tier2', 'xwing_tier2', 'rebel', 'all', 1100, 275, 66, 165, 2, 15, 0, 0.03, 0),
  ('reb_bwing_prototype_tier2', 'bwing_tier2', 'rebel', 'all', 1100, 325, 78, 195, 2, 15, 0, 0.03, 0),
  ('blacksun_ace_s04_tier2', 'blacksun_light_s04_tier2', 'blacksun', 'all', 1100, 250, 60, 150, 2, 15, 0, 0.03, 0),
  ('hidden_daggers_eliminator_tier2', 'blacksun_light_s03_tier2', 'pirate', 'all', 1100, 250, 60, 150, 2, 15, 0, 0.03, 0);
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/tatooine_rebel_4' AND role = 'guard' AND kit = 'cadet_tie_fighter_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/naboo_rebel_4' AND role = 'guard' AND kit = 'cadet_tie_fighter_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/corellia_rebel_4' AND role = 'guard' AND kit = 'cadet_tie_fighter_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/tatooine_imperial_4' AND role = 'guard' AND kit = 'cadet_raider_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/naboo_imperial_4' AND role = 'guard' AND kit = 'cadet_xwing_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/corellia_imperial_4' AND role = 'guard' AND kit = 'cadet_xwing_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/tatooine_privateer_tier1_4a' AND role = 'guard' AND kit = 'cadet_blacksun_fighter_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/naboo_privateer_tier1_4a' AND role = 'guard' AND kit = 'cadet_blacksun_fighter_tier1';
UPDATE space_mission_ships SET ships = 2 WHERE mission = 'spacequest/assassinate/corellia_privateer_tier1_4a' AND role = 'guard' AND kit = 'cadet_hidden_dagger_tier1';
