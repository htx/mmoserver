-- The leaders of the Hidden Daggers in Sergeant Rhea's destroy duty (docs/SPACE.md, "Duties"), whom migration 338 names and doesn't bring. Written by
-- tools/reference/pilot_duties_sql.py: edit that, not this.
--
-- Needs migration 338. Safe to run twice; changes nothing where they are already.
USE swganh;

REPLACE INTO ship_kits (kit, chassis, model, device_model, device_name, name_file, name_key, hull, radius, certificate, starter) VALUES
  ('hidden_daggers_enforcer_tier1', 'blacksun_light_tier1', 'object/ship/shared_blacksun_light_s03.iff', '', '', 'space/ship_names', 'hidden_daggers_enforcer_tier1', 750, 8, '', 0);

DELETE FROM ship_kit_parts WHERE kit IN ('hidden_daggers_enforcer_tier1');
INSERT INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds, front, back, store, recharge, output, speed, acceleration, braking, yaw, pitch, roll, yaw_acceleration, pitch_acceleration, roll_acceleration) VALUES
  ('hidden_daggers_enforcer_tier1', 0, 'rct_generic', 75, 120, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_enforcer_tier1', 1, 'eng_incom_fusialthrust', 75, 120, 1800, 3500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 36, 11, 15, 0.75, 0.75, 0.675, 1.2, 1.2, 0.75),
  ('hidden_daggers_enforcer_tier1', 2, 'shd_generic', 75, 120, 1500, 2000, 0, 0, 0, 0, 0, 0, 315, 315, 0, 8.25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_enforcer_tier1', 4, 'arm_generic', 225, 112.5, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_enforcer_tier1', 5, 'arm_generic', 225, 112.5, 0, 1500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_enforcer_tier1', 6, 'cap_generic', 75, 120, 1200, 1200, 0, 0, 0, 0, 0, 0, 0, 0, 200, 15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  ('hidden_daggers_enforcer_tier1', 12, 'wpn_light_blaster', 75, 120, 900, 1500, 55, 90, 0.5, 0.5, 12, 0.85, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

REPLACE INTO space_npcs (kit, type, side, enemy, sight, experience, min_credits, max_credits, part_level, part_percent, attackers, spread, pause_seconds) VALUES
  ('hidden_daggers_enforcer_tier1', 'blacksun_light_s03_tier1', 'pirate', 'all', 1100, 60, 15, 45, 1, 15, 1, 0.035, 20);
