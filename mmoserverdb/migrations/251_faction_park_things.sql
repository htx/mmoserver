-- What the theme parks of the two sides give (docs/FACTION_PARKS.md), written by tools/reference/faction_parks_sql.py: edit
-- that, not this. Names and texts are the client's; the values are those that players examined in 2004, others are Reconstructed
-- (the list is in the docs). Migration 243 has the schematics.
--
-- Needs migrations 242 and 243. Safe to run twice.
USE swganh;

INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) VALUES
  (6001, 'object/tangible/component/weapon/shared_blaster_power_handler_quest.iff', 'blaster_power_handler_quest', 'craft_weapon_ingredients_n', 'blaster_power_handler_quest', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (6002, 'object/tangible/component/weapon/shared_projectile_rifle_barrel_advanced_quest.iff', 'projectile_rifle_barrel_advanced_quest', 'craft_weapon_ingredients_n', 'projectile_rifle_barrel_advanced_quest', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (6003, 'object/tangible/component/weapon/shared_scope_weapon_advanced_quest.iff', 'scope_weapon_advanced_quest', 'craft_weapon_ingredients_n', 'scope_weapon_advanced_quest', 'craft_weapon_ingredients_d', 262153, '0', 0, 'No', 0, 0),
  (6004, 'object/tangible/component/weapon/shared_sword_core_quest.iff', 'sword_core_quest', 'craft_weapon_ingredients_n', 'sword_core_quest', 'craft_weapon_ingredients_d', 262152, '0', 0, 'No', 0, 0),
  (6005, 'object/tangible/component/chemistry/shared_dispersal_mechanism_quest.iff', 'dispersal_mechanism_quest', 'craft_chemical_ingredients_n', 'dispersal_mechanism_quest', 'craft_chemical_ingredients_d', 262146, '0', 0, 'No', 0, 0),
  (6006, 'object/tangible/component/chemistry/shared_liquid_delivery_suspension_quest.iff', 'liquid_suspension_quest', 'craft_chemical_ingredients_n', 'liquid_suspension_quest', 'craft_chemical_ingredients_d', 262146, '0', 0, 'No', 0, 0);

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.family, v.type, a.id, v.value, '', 40, 0 FROM (
    SELECT 13 AS family, 6001 AS type, 'volume' AS name, '1' AS value
    UNION ALL SELECT 13, 6001, 'original_name', '@craft_weapon_ingredients_n:blaster_power_handler_quest'
    UNION ALL SELECT 13, 6001, 'mindamage', '25'
    UNION ALL SELECT 13, 6001, 'maxdamage', '30'
    UNION ALL SELECT 13, 6001, 'attackspeed', '-3'
    UNION ALL SELECT 13, 6002, 'volume', '1'
    UNION ALL SELECT 13, 6002, 'original_name', '@craft_weapon_ingredients_n:projectile_rifle_barrel_advanced_quest'
    UNION ALL SELECT 13, 6002, 'mindamage', '20'
    UNION ALL SELECT 13, 6002, 'maxdamage', '25'
    UNION ALL SELECT 13, 6002, 'attackspeed', '-7'
    UNION ALL SELECT 13, 6002, 'woundchance', '15'
    UNION ALL SELECT 13, 6002, 'midrangemod', '20'
    UNION ALL SELECT 13, 6003, 'volume', '1'
    UNION ALL SELECT 13, 6003, 'original_name', '@craft_weapon_ingredients_n:scope_weapon_advanced_quest'
    UNION ALL SELECT 13, 6003, 'woundchance', '20'
    UNION ALL SELECT 13, 6003, 'midrangemod', '25'
    UNION ALL SELECT 13, 6003, 'attackhealthcost', '25'
    UNION ALL SELECT 13, 6003, 'attackactioncost', '25'
    UNION ALL SELECT 13, 6003, 'attackmindcost', '20'
    UNION ALL SELECT 13, 6004, 'volume', '1'
    UNION ALL SELECT 13, 6004, 'original_name', '@craft_weapon_ingredients_n:sword_core_quest'
    UNION ALL SELECT 13, 6004, 'mindamage', '25'
    UNION ALL SELECT 13, 6004, 'maxdamage', '30'
    UNION ALL SELECT 13, 6004, 'attackspeed', '-5'
    UNION ALL SELECT 13, 6004, 'woundchance', '10'
    UNION ALL SELECT 13, 6005, 'volume', '1'
    UNION ALL SELECT 13, 6005, 'original_name', '@craft_chemical_ingredients_n:dispersal_mechanism_quest'
    UNION ALL SELECT 13, 6005, 'area', '15'
    UNION ALL SELECT 13, 6005, 'charges', '20'
    UNION ALL SELECT 13, 6005, 'range', '20'
    UNION ALL SELECT 13, 6006, 'volume', '1'
    UNION ALL SELECT 13, 6006, 'original_name', '@craft_chemical_ingredients_n:liquid_suspension_quest'
    UNION ALL SELECT 13, 6006, 'power', '250'
    UNION ALL SELECT 9, 307, 'volume', '1'
    UNION ALL SELECT 9, 2791, 'volume', '1'
  ) v INNER JOIN attributes a ON (a.name = v.name);

-- The Tantel armor of the quest is padding, no armor: only its two skills
DELETE d FROM item_family_attribute_defaults d INNER JOIN attributes a ON (a.id = d.attribute_id)
 WHERE d.family_id = 7 AND d.item_type_id IN (544, 673, 801) AND a.name LIKE '%armor\_%';

INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT v.family, v.type, a.id, v.value, '', 40, 0 FROM (
    SELECT 7 AS family, 1305 AS type, 'condition' AS name, '1000/1000' AS value
    UNION ALL SELECT 7, 1305, 'cat_skill_mod_bonus.@stat_n:camouflage', '3'
    UNION ALL SELECT 7, 1299, 'condition', '1000/1000'
    UNION ALL SELECT 7, 1299, 'cat_skill_mod_bonus.@stat_n:intimidate', '3'
    UNION ALL SELECT 7, 827, 'condition', '20000/20000'
    UNION ALL SELECT 7, 827, 'cat_skill_mod_bonus.@stat_n:resistance_fire', '5'
    UNION ALL SELECT 7, 827, 'cat_skill_mod_bonus.@stat_n:blind_defense', '5'
    UNION ALL SELECT 7, 827, 'cat_armor_encumbrance.armor_health_encumbrance', '9'
    UNION ALL SELECT 7, 827, 'cat_armor_encumbrance.armor_action_encumbrance', '11'
    UNION ALL SELECT 7, 827, 'cat_armor_encumbrance.armor_mind_encumbrance', '180'
    UNION ALL SELECT 7, 1143, 'condition', '20000/20000'
    UNION ALL SELECT 7, 1143, 'cat_skill_mod_bonus.@stat_n:resistance_fire', '5'
    UNION ALL SELECT 7, 1143, 'cat_skill_mod_bonus.@stat_n:stun_defense', '5'
    UNION ALL SELECT 7, 1143, 'cat_armor_encumbrance.armor_health_encumbrance', '106'
    UNION ALL SELECT 7, 1143, 'cat_armor_encumbrance.armor_action_encumbrance', '56'
    UNION ALL SELECT 7, 1143, 'cat_armor_encumbrance.armor_mind_encumbrance', '45'
    UNION ALL SELECT 7, 675, 'condition', '20000/20000'
    UNION ALL SELECT 7, 675, 'cat_skill_mod_bonus.@stat_n:resistance_fire', '5'
    UNION ALL SELECT 7, 675, 'cat_skill_mod_bonus.@stat_n:dizzy_defense', '5'
    UNION ALL SELECT 7, 675, 'cat_armor_encumbrance.armor_health_encumbrance', '56'
    UNION ALL SELECT 7, 675, 'cat_armor_encumbrance.armor_action_encumbrance', '106'
    UNION ALL SELECT 7, 675, 'cat_armor_encumbrance.armor_mind_encumbrance', '45'
    UNION ALL SELECT 7, 544, 'condition', '1000/1000'
    UNION ALL SELECT 7, 544, 'cat_skill_mod_bonus.@stat_n:melee_defense', '3'
    UNION ALL SELECT 7, 544, 'cat_skill_mod_bonus.@stat_n:resistance_poison', '3'
    UNION ALL SELECT 7, 673, 'condition', '1000/1000'
    UNION ALL SELECT 7, 673, 'cat_skill_mod_bonus.@stat_n:melee_defense', '3'
    UNION ALL SELECT 7, 673, 'cat_skill_mod_bonus.@stat_n:resistance_poison', '3'
    UNION ALL SELECT 7, 801, 'condition', '1000/1000'
    UNION ALL SELECT 7, 801, 'cat_skill_mod_bonus.@stat_n:melee_defense', '3'
    UNION ALL SELECT 7, 801, 'cat_skill_mod_bonus.@stat_n:resistance_poison', '3'
    UNION ALL SELECT 7, 1062, 'condition', '45000/45000'
    UNION ALL SELECT 7, 1062, 'cat_skill_mod_bonus.@stat_n:melee_defense', '3'
    UNION ALL SELECT 7, 1062, 'cat_skill_mod_bonus.@stat_n:dizzy_defense', '5'
    UNION ALL SELECT 7, 1062, 'cat_armor_encumbrance.armor_health_encumbrance', '45'
    UNION ALL SELECT 7, 1062, 'cat_armor_encumbrance.armor_action_encumbrance', '130'
    UNION ALL SELECT 7, 1062, 'cat_armor_encumbrance.armor_mind_encumbrance', '19'
    UNION ALL SELECT 7, 691, 'condition', '45000/45000'
    UNION ALL SELECT 7, 691, 'cat_skill_mod_bonus.@stat_n:melee_defense', '3'
    UNION ALL SELECT 7, 691, 'cat_skill_mod_bonus.@stat_n:stun_defense', '5'
    UNION ALL SELECT 7, 691, 'cat_armor_encumbrance.armor_health_encumbrance', '130'
    UNION ALL SELECT 7, 691, 'cat_armor_encumbrance.armor_action_encumbrance', '45'
    UNION ALL SELECT 7, 691, 'cat_armor_encumbrance.armor_mind_encumbrance', '19'
    UNION ALL SELECT 7, 632, 'condition', '45000/45000'
    UNION ALL SELECT 7, 632, 'cat_skill_mod_bonus.@stat_n:melee_defense', '3'
    UNION ALL SELECT 7, 632, 'cat_skill_mod_bonus.@stat_n:blind_defense', '5'
    UNION ALL SELECT 7, 632, 'cat_armor_encumbrance.armor_health_encumbrance', '19'
    UNION ALL SELECT 7, 632, 'cat_armor_encumbrance.armor_action_encumbrance', '45'
    UNION ALL SELECT 7, 632, 'cat_armor_encumbrance.armor_mind_encumbrance', '130'
    UNION ALL SELECT 7, 988, 'condition', '1000/1000'
    UNION ALL SELECT 7, 988, 'cat_skill_mod_bonus.@stat_n:rifle_hit_while_moving', '5'
    UNION ALL SELECT 7, 988, 'cat_skill_mod_bonus.@stat_n:slope_move', '5'
    UNION ALL SELECT 7, 1032, 'condition', '1000/1000'
    UNION ALL SELECT 7, 1032, 'cat_skill_mod_bonus.@stat_n:rifle_hit_while_moving', '5'
    UNION ALL SELECT 7, 1032, 'cat_skill_mod_bonus.@stat_n:slope_move', '5'
    UNION ALL SELECT 7, 1046, 'condition', '1000/1000'
    UNION ALL SELECT 7, 1046, 'cat_skill_mod_bonus.@stat_n:rifle_hit_while_moving', '5'
    UNION ALL SELECT 7, 1046, 'cat_skill_mod_bonus.@stat_n:slope_move', '5'
    UNION ALL SELECT 7, 1284, 'condition', '1000/1000'
    UNION ALL SELECT 7, 611, 'condition', '1000/1000'
    UNION ALL SELECT 10, 2560, 'condition', '1000/1000'
    UNION ALL SELECT 10, 2560, 'cat_skill_mod_bonus.@stat_n:intimidate', '5'
    UNION ALL SELECT 10, 2560, 'wpn_armor_pierce_rating', 'Medium'
    UNION ALL SELECT 10, 2560, 'wpn_attack_speed', '3.5'
    UNION ALL SELECT 10, 2560, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'
    UNION ALL SELECT 10, 2560, 'cat_wpn_damage.wpn_damage_min', '17'
    UNION ALL SELECT 10, 2560, 'cat_wpn_damage.wpn_damage_max', '184'
    UNION ALL SELECT 10, 2560, 'cat_wpn_damage.wpn_wound_chance', '24'
    UNION ALL SELECT 10, 2560, 'cat_wpn_rangemods.wpn_range_zero', '3'
    UNION ALL SELECT 10, 2560, 'cat_wpn_rangemods.wpn_range_mid', '3'
    UNION ALL SELECT 10, 2560, 'cat_wpn_rangemods.wpn_range_max', '3'
    UNION ALL SELECT 10, 2560, 'cat_wpn_attack_cost.wpn_attack_cost_health', '18'
    UNION ALL SELECT 10, 2560, 'cat_wpn_attack_cost.wpn_attack_cost_action', '43'
    UNION ALL SELECT 10, 2560, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '22'
    UNION ALL SELECT 10, 2560, 'cat_wpn_dot_00.wpn_dot_type', 'Bleeding'
    UNION ALL SELECT 10, 2560, 'cat_wpn_dot_00.wpn_dot_attrib', 'Health'
    UNION ALL SELECT 10, 2560, 'cat_wpn_dot_00.wpn_dot_strength', '125'
    UNION ALL SELECT 10, 2560, 'cat_wpn_dot_00.wpn_dot_duration', '60s'
    UNION ALL SELECT 10, 2560, 'cat_wpn_dot_00.wpn_dot_potency', '50%'
    UNION ALL SELECT 10, 2560, 'cat_wpn_dot_00.wpn_dot_uses', '9999'
    UNION ALL SELECT 10, 2632, 'condition', '1000/1000'
    UNION ALL SELECT 10, 2632, 'cat_skill_mod_bonus.@stat_n:berserk', '5'
    UNION ALL SELECT 10, 2632, 'wpn_armor_pierce_rating', 'Light'
    UNION ALL SELECT 10, 2632, 'wpn_attack_speed', '3.2'
    UNION ALL SELECT 10, 2632, 'cat_wpn_damage.wpn_damage_type', 'Kinetic'
    UNION ALL SELECT 10, 2632, 'cat_wpn_damage.wpn_damage_min', '15'
    UNION ALL SELECT 10, 2632, 'cat_wpn_damage.wpn_damage_max', '90'
    UNION ALL SELECT 10, 2632, 'cat_wpn_damage.wpn_wound_chance', '8'
    UNION ALL SELECT 10, 2632, 'cat_wpn_rangemods.wpn_range_zero', '5'
    UNION ALL SELECT 10, 2632, 'cat_wpn_rangemods.wpn_range_mid', '5'
    UNION ALL SELECT 10, 2632, 'cat_wpn_rangemods.wpn_range_max', '5'
    UNION ALL SELECT 10, 2632, 'cat_wpn_attack_cost.wpn_attack_cost_health', '5'
    UNION ALL SELECT 10, 2632, 'cat_wpn_attack_cost.wpn_attack_cost_action', '15'
    UNION ALL SELECT 10, 2632, 'cat_wpn_attack_cost.wpn_attack_cost_mind', '5'
    UNION ALL SELECT 10, 2632, 'cat_wpn_dot_00.wpn_dot_type', 'Bleeding'
    UNION ALL SELECT 10, 2632, 'cat_wpn_dot_00.wpn_dot_attrib', 'Health'
    UNION ALL SELECT 10, 2632, 'cat_wpn_dot_00.wpn_dot_strength', '75'
    UNION ALL SELECT 10, 2632, 'cat_wpn_dot_00.wpn_dot_duration', '80s'
    UNION ALL SELECT 10, 2632, 'cat_wpn_dot_00.wpn_dot_potency', '60%'
    UNION ALL SELECT 10, 2632, 'cat_wpn_dot_00.wpn_dot_uses', '9999'
  ) v INNER JOIN attributes a ON (a.name = v.name)
  ON DUPLICATE KEY UPDATE attribute_value = VALUES(attribute_value), attribute_value_max = '';

INSERT IGNORE INTO weapon_certificates (item_type, skill_id)
  SELECT 2560, skill_id FROM skills WHERE skill_name = 'combat_brawler_2handmelee_02'
  UNION ALL SELECT 2632, skill_id FROM skills WHERE skill_name = 'combat_brawler_1handmelee_02';

-- the jobs of the two sides on their planets
INSERT INTO config_zone_scripts (planet_id, file, priority)
  SELECT p.id, 'script/quests/jobs.cs', 0 FROM (SELECT 0 AS id UNION ALL SELECT 1 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 9) p
   WHERE NOT EXISTS (SELECT 1 FROM config_zone_scripts c WHERE c.planet_id = p.id AND c.file = 'script/quests/jobs.cs');
