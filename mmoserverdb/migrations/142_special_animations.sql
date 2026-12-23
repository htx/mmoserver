-- Every special plays its move (docs/COMBAT.md, "Specials").
--
-- animationcrc is the checksum of an action's name in the client's combat
-- manager (combat/combat_manager.iff, Publish 14), which picks what is played.
-- With 0, or a name that isn't in there, the attack hits and nobody moves.
-- 'attack' keeps its 0: its swings and shots are chosen in the code.
-- fireHeavyWeapon is an empty row and stays as it is.
--
-- Run it together with the new ZoneServer: the action for Dive, Roll and Kip Up
-- Shot goes by the posture the attacker ends in, which the old one doesn't send.
-- The zones read the table when they start. Safe to run twice.

START TRANSACTION;

-- ---------------------------------------------------------------- Animations

-- fire_acrobatic: a dive when the attacker ends prone, a roll when kneeling,
-- else a kip-up. tumble: the same three moves without a shot. The tumbles had
-- names like the animations' (tumble_to_kneeling), which are no actions.
UPDATE command_table SET animationcrc = 2868049675  -- fire_acrobatic
  WHERE LOWER(commandname) IN ('diveshot', 'rollshot', 'kipupshot');
UPDATE command_table SET animationcrc = 1909009309  -- tumble
  WHERE LOWER(commandname) IN ('tumbletoprone', 'tumbletokneeling', 'tumbletostanding');

-- It had the right name's checksum with its bytes turned round.
UPDATE command_table SET animationcrc = 790785774   -- rescue
  WHERE LOWER(commandname) = 'rescue';

UPDATE command_table SET animationcrc = 2317498175  -- force_mind_blast_1_particle_level_1_light
  WHERE LOWER(commandname) = 'mindblast1';
UPDATE command_table SET animationcrc = 2175623167  -- force_mind_blast_1_particle_level_1_medium
  WHERE LOWER(commandname) = 'mindblast2';

-- The acid cones had fire_acid_rifle_cone_1_light and _2_light, which the client
-- hasn't got: it has cones for the flamethrower only. Reconstructed: the acid
-- rifle's stream, the short and the long one.
UPDATE command_table SET animationcrc = 2969877028  -- fire_acid_rifle_single_1_light
  WHERE LOWER(commandname) = 'fireacidcone1';
UPDATE command_table SET animationcrc = 1627193879  -- fire_acid_rifle_single_2_light
  WHERE LOWER(commandname) = 'fireacidcone2';

-- Reconstructed: the single strong shot of Sniper Shot and Conceal Shot.
UPDATE command_table SET animationcrc = 2566241028  -- fire_1_special_single_medium
  WHERE LOWER(commandname) = 'surpriseshot';

UPDATE command_table SET animationcrc = 383661879   -- saberthrow_light
  WHERE LOWER(commandname) = 'saberthrow1';
UPDATE command_table SET animationcrc = 1841100549  -- saberthrow_medium
  WHERE LOWER(commandname) IN ('saberthrow2', 'saberthrow3');

-- Which lightsaber move had which combo is not known. Reconstructed: the first
-- of a line hits lightly, the others harder. Combos 3 and 4 are for one-handed
-- lightsabers only (the client's animation table, appearance/ash/all_b.ash);
-- Saber Slash is for all three kinds.
UPDATE command_table SET animationcrc = 2445368123  -- combo_jedi_1_light
  WHERE LOWER(commandname) IN ('saber1hcombohit1', 'saber2hbodyhit1', 'saber2hsweep1', 'saberpolearmhit1', 'saberslash1');
UPDATE command_table SET animationcrc = 94063598    -- combo_jedi_1_medium
  WHERE LOWER(commandname) IN ('saber2hbodyhit2', 'saber2hhit3', 'saber2hsweep3', 'saber2hfrenzy',
    'saberpolearmhit2', 'saberpolearmleghit3', 'saberpolearmspinattack3', 'saberpolearmdervish');
UPDATE command_table SET animationcrc = 1077469960  -- combo_jedi_2_light
  WHERE LOWER(commandname) IN ('saber1hheadhit1', 'saber2hhit1', 'saberpolearmleghit1', 'saberpolearmspinattack1');
UPDATE command_table SET animationcrc = 3917033136  -- combo_jedi_2_medium
  WHERE LOWER(commandname) IN ('saber1hcombohit2', 'saber2hbodyhit3', 'saber2hhit2', 'saber2hsweep2', 'saber2hphantom',
    'saberpolearmhit3', 'saberpolearmleghit2', 'saberpolearmspinattack2', 'saberpolearmdervish2', 'saberslash2');
UPDATE command_table SET animationcrc = 3000562298  -- combo_jedi_3_medium
  WHERE LOWER(commandname) IN ('saber1hcombohit3', 'saber1hheadhit2', 'saber1hflurry');
UPDATE command_table SET animationcrc = 880605627   -- combo_jedi_4_medium
  WHERE LOWER(commandname) IN ('saber1hheadhit3', 'saber1hflurry2');

-- ---------------------------------------------------------------- Combat log

-- The client's text for each lightsaber move is under the command's own name
-- (string/en/cbt_spam.stf: saber1hhit1_hit...). They had none, or 'melee'.
UPDATE command_table SET cbt_spam = LOWER(commandname)
  WHERE commandname LIKE 'saber%' AND commandgroup IN (1, 2);
UPDATE command_table SET cbt_spam = 'kneesmasher'
  WHERE LOWER(commandname) = 'polearmlunge2';

-- ---------------------------------------------------------------- Markers

-- Sent as the marker shown over the attacker, one of 14
-- (combat/special_move_visuals.iff); 0 is none. trail1, which hands, feet and
-- weapon leave a trail, stays.
UPDATE command_table SET trail2 = 0 WHERE trail2 = 255;

-- ---------------------------------------------------------------- Cones

-- "In a cone in front of the player, damaging multiple opponents at once"
-- (string/en/cmd_d.stf). The size is reconstructed: that of the guide's ten
-- cones (An Empire Divided pp. 76-83). A cone ends at the weapon's range, 20 m
-- for a flamethrower.
UPDATE command_table SET area_shape = 'cone', area_length = 64, area_width = 15
  WHERE LOWER(commandname) IN ('flamecone1', 'flamecone2', 'fireacidcone1', 'fireacidcone2',
    'firelightningcone1', 'firelightningcone2');

-- ---------------------------------------------------------------- Flamethrower

-- The flame specials ask for a flamethrower (weapon group 128), but the Flame
-- Thrower (item type 2348) was in the rifles' group (16), so nothing could use
-- them. It takes the general marksman specials, not the rifle's (swganh wiki,
-- "Weapon Certifications"). For new ones and those already made.
UPDATE item_family_attribute_defaults d
  JOIN attributes a ON a.id = d.attribute_id AND a.name = 'weapon_group'
  SET d.attribute_value = '128'
  WHERE d.item_type_id = 2348;
UPDATE item_attributes ia
  JOIN items i ON i.id = ia.item_id AND i.item_type = 2348
  JOIN attributes a ON a.id = ia.attribute_id AND a.name = 'weapon_group'
  SET ia.value = '128';

-- ---------------------------------------------------------------- Durations

-- Eye Shot, Confusion Shot, Knockdown Fire, Spray Shot and Unarmed Dizzy had a
-- chance without a duration. 30 seconds: the guide's usual one, and what the
-- combat rules took for them.
UPDATE command_table SET stun_duration = 30 WHERE stun_chance > 0 AND stun_duration = 0;
UPDATE command_table SET dizzy_duration = 30 WHERE dizzy_chance > 0 AND dizzy_duration = 0;
UPDATE command_table SET blind_duration = 30 WHERE blind_chance > 0 AND blind_duration = 0;

COMMIT;
