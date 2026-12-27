-- What is seen of a ship besides its hull: the client has a model for a part only on the hulls that it knows it on
-- (datatables/space/ship_chassis_<hull>.iff). The first ship of the freelance pilots had the names of a TIE fighter's parts and flew
-- without engine, booster and gun; NPCs' ships had names for "any" part, which most hulls don't know either. Written by
-- tools/reference/space_pirates_sql.py: edit that, not this. Which part of those that are known is our own choice.
--
-- Needs migration 283. Safe to run twice; players' ships are mended too. What parts are worth stays as it is.
USE swganh;

UPDATE ship_kit_parts SET component = REPLACE(component, '_tiefighter_basic', '_z95_basic') WHERE kit = 'basic_hutt_light';
UPDATE ship_parts p INNER JOIN ships s ON (s.id = p.ship_id) SET p.component = REPLACE(p.component, '_tiefighter_basic', '_z95_basic') WHERE s.kit = 'basic_hutt_light';

DROP TEMPORARY TABLE IF EXISTS seen;
CREATE TEMPORARY TABLE seen (kit VARCHAR(40) NOT NULL, slot TINYINT UNSIGNED NOT NULL, component VARCHAR(64) NOT NULL, PRIMARY KEY (kit, slot)) DEFAULT CHARSET=utf8;
INSERT INTO seen (kit, slot, component) VALUES
  ('blacksun_bomber_s01_tier1', 1, 'eng_incom_fusialthrust'),
  ('blacksun_bomber_s01_tier1', 12, 'wpn_light_blaster'),
  ('blacksun_bomber_s01_tier4', 1, 'eng_novaldex_eventhorizon'),
  ('blacksun_bomber_s01_tier4', 12, 'wpn_advanced_blaster'),
  ('blacksun_fighter_s01_tier1', 1, 'eng_incom_fusialthrust'),
  ('blacksun_fighter_s01_tier1', 12, 'wpn_light_blaster'),
  ('blacksun_fighter_s01_tier2', 1, 'eng_incom_fusialthrust'),
  ('blacksun_fighter_s01_tier2', 12, 'wpn_medium_blaster'),
  ('blacksun_fighter_s01_tier4', 1, 'eng_novaldex_eventhorizon'),
  ('blacksun_fighter_s01_tier4', 12, 'wpn_advanced_blaster'),
  ('borvo_bomber_tier1', 1, 'eng_incom_fusialthrust'),
  ('borvo_bomber_tier1', 12, 'wpn_light_blaster'),
  ('borvo_fighter_tier1', 1, 'eng_incom_fusialthrust'),
  ('borvo_fighter_tier1', 12, 'wpn_light_blaster'),
  ('dantooine_scavenger_bomber_tier2', 1, 'eng_incom_fusialthrust'),
  ('dantooine_scavenger_bomber_tier2', 12, 'wpn_medium_blaster'),
  ('dantooine_scavenger_fighter_tier2', 1, 'eng_incom_fusialthrust'),
  ('dantooine_scavenger_fighter_tier2', 12, 'wpn_medium_blaster'),
  ('dath_witchblood_clan_punisher_tier4', 1, 'eng_novaldex_eventhorizon'),
  ('dath_witchblood_clan_punisher_tier4', 12, 'wpn_advanced_blaster'),
  ('dath_witchblood_clan_soldier_tier4', 1, 'eng_novaldex_eventhorizon'),
  ('dath_witchblood_clan_soldier_tier4', 12, 'wpn_advanced_blaster'),
  ('endor_contraband_fighter_tier3', 1, 'eng_novaldex_eventhorizon'),
  ('endor_contraband_fighter_tier3', 12, 'wpn_heavy_blaster'),
  ('hidden_daggers_killer_tier1', 1, 'eng_incom_fusialthrust'),
  ('hidden_daggers_killer_tier1', 12, 'wpn_light_blaster'),
  ('hidden_daggers_slayer_tier1', 1, 'eng_incom_fusialthrust'),
  ('hidden_daggers_slayer_tier1', 12, 'wpn_light_blaster'),
  ('hutt_fighter_s01_tier1', 1, 'eng_incom_fusialthrust'),
  ('hutt_fighter_s01_tier1', 12, 'wpn_light_blaster'),
  ('hutt_pirate_s01_tier1', 1, 'eng_incom_fusialthrust'),
  ('hutt_pirate_s01_tier1', 12, 'wpn_light_blaster'),
  ('imp_tie_bomber_tier2', 1, 'eng_incom_fusialthrust'),
  ('imp_tie_bomber_tier2', 12, 'wpn_medium_blaster_green'),
  ('imp_tie_bomber_tier3', 1, 'eng_novaldex_eventhorizon'),
  ('imp_tie_bomber_tier3', 12, 'wpn_heavy_blaster_green'),
  ('imp_tie_fighter_tier1', 1, 'eng_incom_fusialthrust'),
  ('imp_tie_fighter_tier1', 12, 'wpn_light_blaster_green'),
  ('imp_tie_fighter_tier2', 1, 'eng_incom_fusialthrust'),
  ('imp_tie_fighter_tier2', 12, 'wpn_medium_blaster_green'),
  ('imp_tie_fighter_tier3', 1, 'eng_novaldex_eventhorizon'),
  ('imp_tie_fighter_tier3', 12, 'wpn_heavy_blaster_green'),
  ('imp_tie_fighter_tier4', 1, 'eng_novaldex_eventhorizon'),
  ('imp_tie_fighter_tier4', 12, 'wpn_advanced_blaster_green'),
  ('nym_bomber_tier2', 1, 'eng_incom_fusialthrust'),
  ('nym_bomber_tier2', 12, 'wpn_medium_blaster'),
  ('nym_fighter_tier2', 1, 'eng_incom_fusialthrust'),
  ('nym_fighter_tier2', 12, 'wpn_medium_blaster'),
  ('reb_xwing_tier2', 1, 'eng_incom_fusialthrust'),
  ('reb_xwing_tier2', 12, 'wpn_incom_blaster'),
  ('reb_xwing_tier4', 1, 'eng_novaldex_eventhorizon'),
  ('reb_xwing_tier4', 12, 'wpn_incom_quad_blaster'),
  ('reb_z95_tier1', 1, 'eng_incom_fusialthrust'),
  ('reb_z95_tier1', 12, 'wpn_light_blaster');
UPDATE ship_kit_parts p INNER JOIN seen n ON (n.kit = p.kit AND n.slot = p.slot) SET p.component = n.component;
DROP TEMPORARY TABLE seen;

-- Boosters, and second guns or launchers where the hull has a place for them: as strong as the engine and the first gun. NPCs shoot with the second gun
-- when the first doesn't work any more; they use neither boosters nor launchers.
DROP TEMPORARY TABLE IF EXISTS more;
CREATE TEMPORARY TABLE more (kit VARCHAR(40) NOT NULL, slot TINYINT UNSIGNED NOT NULL, component VARCHAR(64) NOT NULL, as_slot TINYINT UNSIGNED NOT NULL, PRIMARY KEY (kit, slot)) DEFAULT CHARSET=utf8;
INSERT INTO more (kit, slot, component, as_slot) VALUES
  ('blacksun_bomber_s01_tier1', 7, 'bst_mk1', 1),
  ('blacksun_bomber_s01_tier1', 13, 'wpn_incom_disruptor', 12),
  ('blacksun_bomber_s01_tier4', 7, 'bst_mk3', 1),
  ('blacksun_bomber_s01_tier4', 13, 'wpn_incom_disruptor', 12),
  ('blacksun_fighter_s01_tier1', 7, 'bst_mk1', 1),
  ('blacksun_fighter_s01_tier2', 7, 'bst_mk1', 1),
  ('blacksun_fighter_s01_tier4', 7, 'bst_mk3', 1),
  ('borvo_bomber_tier1', 7, 'bst_mk1', 1),
  ('borvo_bomber_tier1', 13, 'wpn_light_blaster', 12),
  ('borvo_fighter_tier1', 7, 'bst_mk1', 1),
  ('dantooine_scavenger_bomber_tier2', 7, 'bst_mk1', 1),
  ('dantooine_scavenger_bomber_tier2', 13, 'wpn_medium_blaster', 12),
  ('dantooine_scavenger_fighter_tier2', 7, 'bst_mk1', 1),
  ('dantooine_scavenger_fighter_tier2', 13, 'wpn_xwing_missile_s01', 1),
  ('dath_witchblood_clan_punisher_tier4', 7, 'bst_mk3', 1),
  ('dath_witchblood_clan_punisher_tier4', 13, 'wpn_incom_disruptor', 12),
  ('dath_witchblood_clan_soldier_tier4', 7, 'bst_mk3', 1),
  ('endor_contraband_fighter_tier3', 7, 'bst_mk3', 1),
  ('hidden_daggers_killer_tier1', 7, 'bst_mk1', 1),
  ('hidden_daggers_slayer_tier1', 7, 'bst_mk1', 1),
  ('hidden_daggers_slayer_tier1', 13, 'wpn_incom_disruptor', 12),
  ('hutt_fighter_s01_tier1', 7, 'bst_mk1', 1),
  ('hutt_pirate_s01_tier1', 7, 'bst_mk1', 1),
  ('hutt_pirate_s01_tier1', 13, 'wpn_light_blaster', 12),
  ('nym_bomber_tier2', 7, 'bst_mk1', 1),
  ('nym_bomber_tier2', 13, 'wpn_medium_blaster', 12),
  ('nym_fighter_tier2', 7, 'bst_mk1', 1),
  ('nym_fighter_tier2', 13, 'wpn_xwing_missile_s01', 1),
  ('reb_xwing_tier2', 7, 'bst_mk1', 1),
  ('reb_xwing_tier2', 13, 'wpn_incom_blaster', 12),
  ('reb_xwing_tier4', 7, 'bst_mk3', 1),
  ('reb_xwing_tier4', 13, 'wpn_incom_quad_blaster', 12),
  ('reb_z95_tier1', 7, 'bst_mk1', 1),
  ('reb_z95_tier1', 13, 'wpn_xwing_missile_s01', 1);
REPLACE INTO ship_kit_parts (kit, slot, component, armor, hits, energy, mass, min_damage, max_damage, on_shields, on_armor, shot_energy, shot_seconds)
  SELECT m.kit, m.slot, m.component, p.armor, p.hits, 0, 900, p.min_damage, p.max_damage, p.on_shields, p.on_armor, p.shot_energy, p.shot_seconds
    FROM more m INNER JOIN ship_kit_parts p ON (p.kit = m.kit AND p.slot = m.as_slot);
DROP TEMPORARY TABLE more;
