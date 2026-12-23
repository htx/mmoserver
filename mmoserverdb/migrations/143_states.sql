-- States and delays that do something (docs/COMBAT.md, "States").
--
-- Run it together with the new ZoneServer, which reads the new columns: without
-- them it has no commands and no creatures. The zones read the tables when they
-- start. Safe to run twice.

-- ---------------------------------------------------------------- Delays

-- Panic Shot delays everyone in its cone, Strafe Shot drives its target out of
-- cover and delays it (An Empire Divided, pp. 78-79 and 82-83):
--   delay_chance    percent; Strafe Shot's 100 is the swganh wiki's (Delayed,
--                   oldid 51597), Panic Shot's is reconstructed: no source has it
--   delay_duration  seconds: 10 for both (the same page)
--   delay_in_cover  1: only a target in cover
ALTER TABLE command_table
  ADD COLUMN IF NOT EXISTS delay_chance FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS delay_duration FLOAT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS delay_in_cover TINYINT UNSIGNED NOT NULL DEFAULT 0;

-- Which models are machines, from the species in the client's templates
-- (object/mobile/shared_*.iff, Publish 14): 1 a droid, 2 a vehicle or a walker.
-- None of the states of the living touches them, nor do posture changes the
-- second kind ("Status Effect Changes", the notes of 17 March 2004). Players'
-- vehicles are not in here, and turrets are no creatures.
ALTER TABLE creature_bodies
  ADD COLUMN IF NOT EXISTS machine TINYINT UNSIGNED NOT NULL DEFAULT 0;

START TRANSACTION;

UPDATE command_table SET delay_chance = 100, delay_duration = 10, delay_in_cover = 0
  WHERE commandname = 'panicShot';
UPDATE command_table SET delay_chance = 100, delay_duration = 10, delay_in_cover = 1
  WHERE commandname IN ('strafeShot1', 'strafeShot2');

-- Unarmed Stun 1 stuns 30% of those it gets to (the swganh wiki, State Defenses,
-- oldid 51629); the guide has 100.
UPDATE command_table SET stun_chance = 30 WHERE commandname = 'unarmedStun1';

-- ---------------------------------------------------------------- Machines

INSERT INTO creature_bodies (model, scale_min, scale_max, radius, length, machine) VALUES
  ('object/mobile/shared_21b_surgical_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_3po_protocol.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_3po_protocol_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_3po_protocol_droid_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_3po_protocol_droid_red.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_3po_protocol_droid_silver.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_4lom.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_astromech_waiter.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_atat.iff', 1, 1, 0.5, 1.5, 2),
  ('object/mobile/shared_atst.iff', 1, 1, 0.5, 1.5, 2),
  ('object/mobile/shared_battle_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_blastromech.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_bomarr_monk_spider_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_bomarr_spider_monk_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_c_3po.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_cll8_binary_load_lifter.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_darth_maul_probe_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_death_watch_battle_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_death_watch_battle_droid_02.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_death_watch_battle_droid_03.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_death_watch_s_battle_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_death_watch_s_battle_droid_02.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_death_watch_s_battle_droid_03.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_dressed_disable_sidequest_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_dressed_imperial_medic2_21b_01.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_dressed_rebel_medic2_21b_01.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_droideka.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_dz70_fugitive_tracker_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_eg6_power_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_eg6_power_droid_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_ev_9d9.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_ig_88.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_ig_assassin_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_ito_interrogator.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_le_repair_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_lin_demolitionmech.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_mouse_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_mouse_droid_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_nhelper_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_probot.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r2.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r2_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r2_crafted_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r2_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r2d2.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r3.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r3_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r3_crafted_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r3_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r4.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r4_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r4_crafted_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r4_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r5.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r5_crafted.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r5_crafted_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_r5_space.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_ra7_bug_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_robo_bartender.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_space_rebel_tier1_naboo_v3fx.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_super_battle_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_tip_solicitor_droid.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_training_remote.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_tt8l.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_tt8l_y7.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_warren_agro_droid_boss.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_warren_agro_droid_s01.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_warren_agro_droid_s02.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_warren_agro_droid_s03.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_warren_agro_droid_s04.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_warren_droideka_loyalist.iff', 1, 1, 0.5, 1.5, 1),
  ('object/mobile/shared_wed_treadwell.iff', 1, 1, 0.5, 1.5, 1)
ON DUPLICATE KEY UPDATE machine = VALUES(machine);

-- ---------------------------------------------------------------- Denied states

-- The states a command is refused in were only looked at when the character was
-- in all of them at once. Now any one is enough, so these have to be right: as
-- in the client's own command table (datatables/command/command_table.iff), which
-- has cover where many of these had peace. Reconstructed: what ends a
-- conversation or a crafting session is not refused in a fight, and a new
-- session can take the place of one that is still open.
UPDATE command_table SET deny_in_states = 2097152
  WHERE commandname IN ('cancelCraftingSession', 'stopCraftingSession');
UPDATE command_table SET deny_in_states = 4132864
  WHERE commandname IN ('wookieeRoar');
UPDATE command_table SET deny_in_states = 137564160
  WHERE commandname IN ('npcConversationStop');
UPDATE command_table SET deny_in_states = 137564162
  WHERE commandname IN ('npcConversationSelect', 'npcConversationStart');
UPDATE command_table SET deny_in_states = 137887739
  WHERE commandname IN ('getPrototype');
UPDATE command_table SET deny_in_states = 203948011
  WHERE commandname IN ('requestCraftingSession', 'restartCraftingSession');
UPDATE command_table SET deny_in_states = 3760193536
  WHERE commandname IN ('setName');
UPDATE command_table SET deny_in_states = 3762229248
  WHERE commandname IN ('equilibrium', 'innate', 'regeneration', 'vitalize');
UPDATE command_table SET deny_in_states = 3895717968
  WHERE commandname IN ('tame');
UPDATE command_table SET deny_in_states = 3895948362
  WHERE commandname IN ('resSampleLoop');
UPDATE command_table SET deny_in_states = 3896181793
  WHERE commandname IN ('mount');
UPDATE command_table SET deny_in_states = 3896508415
  WHERE commandname IN ('activateClone');
UPDATE command_table SET deny_in_states = 3963092091
  WHERE commandname IN ('diagnose');
UPDATE command_table SET deny_in_states = 3963092971
  WHERE commandname IN ('craft');
UPDATE command_table SET deny_in_states = 3963615211
  WHERE commandname IN ('meditate', 'powerBoost');
UPDATE command_table SET deny_in_states = 3963615225
  WHERE commandname IN ('useSkillBuff');
UPDATE command_table SET deny_in_states = 3963615227
  WHERE commandname IN ('fish', 'launchFirework');

COMMIT;
