-- Junk dealers and loot kits (docs/JUNK_DEALERS.md). Written by
-- tools/reference/junk_dealers_sql.py; edit that, not this. The dealers' lines
-- are the client's (string/en/conversation/junk_*, keys only); where they
-- stand, what they buy and the kits' parts are the swganh wiki's. The prices
-- and the drops are RECONSTRUCTED: a server tunes them here.

SET FOREIGN_KEY_CHECKS = 0;

-- The client's loot items that had no type yet, with the volume every item needs.
INSERT IGNORE INTO swganh.item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container) SELECT * FROM (
  SELECT 3201 AS id, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_adhesive.iff' AS object_string, 'blue_rug_adhesive' AS a, 'collectible_loot_items_n' AS b, 'blue_rug_adhesive' AS c, 'collectible_loot_items_d' AS d, 8203 AS e, '0' AS f, 0 AS g, 'No' AS h, 0 AS i, 0 AS j
  UNION ALL SELECT 3202, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_dye.iff', 'blue_rug_dye', 'collectible_loot_items_n', 'blue_rug_dye', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3203, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_patches.iff', 'blue_rug_patches', 'collectible_loot_items_n', 'blue_rug_patches', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3204, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_01.iff', 'blue_rug_thread_01', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3205, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_02.iff', 'blue_rug_thread_02', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3206, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_03.iff', 'blue_rug_thread_03', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3207, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_04.iff', 'blue_rug_thread_04', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3208, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_05.iff', 'blue_rug_thread_05', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3209, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_06.iff', 'blue_rug_thread_06', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3210, 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_07.iff', 'blue_rug_thread_07', 'collectible_loot_items_n', 'blue_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3211, 'object/tangible/loot/collectible/collectible_parts/shared_gong_adhesive.iff', 'gong_adhesive', 'collectible_loot_items_n', 'gong_adhesive', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3212, 'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_back.iff', 'gong_skin_back', 'collectible_loot_items_n', 'gong_skin_back', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3213, 'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_front.iff', 'gong_skin_front', 'collectible_loot_items_n', 'gong_skin_front', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3214, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_01.iff', 'gong_structure_01', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3215, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_02.iff', 'gong_structure_02', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3216, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_03.iff', 'gong_structure_03', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3217, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_04.iff', 'gong_structure_04', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3218, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_05.iff', 'gong_structure_05', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3219, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_06.iff', 'gong_structure_06', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3220, 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_07.iff', 'gong_structure_07', 'collectible_loot_items_n', 'gong_structure', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3221, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_adhesive.iff', 'light_table_adhesive', 'collectible_loot_items_n', 'light_table_adhesive', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3222, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_01.iff', 'light_table_glasstop_01', 'collectible_loot_items_n', 'light_table_glasstop_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3223, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_02.iff', 'light_table_glasstop_02', 'collectible_loot_items_n', 'light_table_glasstop_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3224, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_01.iff', 'light_table_structure_01', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3225, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_02.iff', 'light_table_structure_02', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3226, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_03.iff', 'light_table_structure_03', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3227, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_04.iff', 'light_table_structure_04', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3228, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_05.iff', 'light_table_structure_05', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3229, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_06.iff', 'light_table_structure_06', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3230, 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_07.iff', 'light_table_structure_07', 'collectible_loot_items_n', 'light_table_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3231, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_adhesive.iff', 'orange_rug_adhesive', 'collectible_loot_items_n', 'orange_rug_adhesive', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3232, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_dye.iff', 'orange_rug_dye', 'collectible_loot_items_n', 'orange_rug_dye', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3233, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_patches.iff', 'orange_rug_patches', 'collectible_loot_items_n', 'orange_rug_patches', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3234, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_01.iff', 'orange_rug_thread_01', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3235, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_02.iff', 'orange_rug_thread_02', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3236, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_03.iff', 'orange_rug_thread_03', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3237, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_04.iff', 'orange_rug_thread_04', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3238, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_05.iff', 'orange_rug_thread_05', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3239, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_06.iff', 'orange_rug_thread_06', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3240, 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_07.iff', 'orange_rug_thread_07', 'collectible_loot_items_n', 'orange_rug_thread', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3241, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_adhesive.iff', 'sculpture_adhesive', 'collectible_loot_items_n', 'sculpture_adhesive', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3242, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_01.iff', 'sculpture_goldinlay_01', 'collectible_loot_items_n', 'sculpture_goldinlay_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3243, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_02.iff', 'sculpture_goldinlay_02', 'collectible_loot_items_n', 'sculpture_goldinlay_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3244, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_01.iff', 'sculpture_structure_01', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3245, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_02.iff', 'sculpture_structure_02', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3246, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_03.iff', 'sculpture_structure_03', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3247, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_04.iff', 'sculpture_structure_04', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3248, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_05.iff', 'sculpture_structure_05', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3249, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_06.iff', 'sculpture_structure_06', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3250, 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_07.iff', 'sculpture_structure_07', 'collectible_loot_items_n', 'sculpture_structure_01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3251, 'object/tangible/loot/collectible/collectible_rewards/shared_blue_rug.iff', 'blue_rug', 'collectible_loot_items_n', 'blue_rug', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3252, 'object/tangible/loot/collectible/collectible_rewards/shared_collectible_sculpture_s01.iff', 'collectible_sculpture_s01', 'collectible_loot_items_n', 'collectible_sculpture_s01', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3253, 'object/tangible/loot/collectible/collectible_rewards/shared_collectible_table.iff', 'collectible_table', 'collectible_loot_items_n', 'collectible_table', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3254, 'object/tangible/loot/collectible/collectible_rewards/shared_gong.iff', 'gong', 'collectible_loot_items_n', 'gong', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3255, 'object/tangible/loot/collectible/collectible_rewards/shared_orange_rug.iff', 'orange_rug', 'collectible_loot_items_n', 'orange_rug', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3256, 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff', 'blue_rug_kit', 'collectible_loot_items_n', 'blue_rug_kit', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3257, 'object/tangible/loot/collectible/kits/shared_gong_kit.iff', 'gong_kit', 'collectible_loot_items_n', 'gong_kit', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3258, 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff', 'light_table_kit', 'collectible_loot_items_n', 'light_table_kit', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3259, 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff', 'orange_rug_kit', 'collectible_loot_items_n', 'orange_rug_kit', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3260, 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff', 'sculpture_kit', 'collectible_loot_items_n', 'sculpture_kit', 'collectible_loot_items_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3261, 'object/tangible/loot/misc/shared_artifact_rare_s01.iff', 'artifact_rare_s01', 'item_n', 'artifact_rare_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3262, 'object/tangible/loot/misc/shared_bowl_s01.iff', 'bowl_s01', 'item_n', 'bowl_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3263, 'object/tangible/loot/misc/shared_briefcase_s01.iff', 'briefcase_s01', 'item_n', 'briefcase_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3264, 'object/tangible/loot/misc/shared_cage_s01.iff', 'cage_s01', 'item_n', 'cage_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3265, 'object/tangible/loot/misc/shared_camera_s01.iff', 'camera_s01', 'item_n', 'camera_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3266, 'object/tangible/loot/misc/shared_corsec_id_badge.iff', 'corsec_id_badge', 'item_n', 'corsec_id_badge', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3267, 'object/tangible/loot/misc/shared_damaged_datapad.iff', 'damaged_datapad', 'item_n', 'damaged_datapad', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3268, 'object/tangible/loot/misc/shared_datadisk_corrupt.iff', 'datadisk_corrupt', 'item_n', 'datadisk_corrupt', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3269, 'object/tangible/loot/misc/shared_decryptor_broken_s01.iff', 'decryptor_broken_s01', 'item_n', 'decryptor_broken_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3270, 'object/tangible/loot/misc/shared_dermal_analyxer.iff', 'dermal_analyzer', 'item_n', 'dermal_analyzer', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3271, 'object/tangible/loot/misc/shared_firework_dud_s1.iff', 'firework_dud', 'item_n', 'firework_dud', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3272, 'object/tangible/loot/misc/shared_firework_dud_s2.iff', 'firework_dud', 'item_n', 'firework_dud', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3273, 'object/tangible/loot/misc/shared_glass_heirloom_s01.iff', 'glass_heirloom_s01', 'item_n', 'glass_heirloom_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3274, 'object/tangible/loot/misc/shared_gungan_lance.iff', 'gungan_lance', 'item_n', 'gungan_lance', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3275, 'object/tangible/loot/misc/shared_gungan_signet.iff', 'gungan_signet', 'item_n', 'gungan_signet', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3276, 'object/tangible/loot/misc/shared_holocron_splinters_sith_s01.iff', 'holocron_splinters_sith_s01', 'item_n', 'holocron_splinters_sith_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3277, 'object/tangible/loot/misc/shared_hyperdrive_part_s01.iff', 'hyperdrive_part_s01', 'item_n', 'hyperdrive_part_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3278, 'object/tangible/loot/misc/shared_inkpen_engraved_s01.iff', 'inkpen_engraved_s01', 'item_n', 'inkpen_engraved_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3279, 'object/tangible/loot/misc/shared_insects_rare_s01.iff', 'insects_rare_s01', 'item_n', 'insects_rare_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3280, 'object/tangible/loot/misc/shared_jawa_beads.iff', 'jawa_beads', 'item_n', 'jawa_beads', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3281, 'object/tangible/loot/misc/shared_keepsakes.iff', 'keepsakes', 'item_n', 'keepsakes', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3282, 'object/tangible/loot/misc/shared_key_electronic_s01.iff', 'key_electronic_s01', 'item_n', 'key_electronic_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3283, 'object/tangible/loot/misc/shared_ledger_s01.iff', 'ledger_s01', 'item_n', 'ledger_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3284, 'object/tangible/loot/misc/shared_loot_krayt_arm1.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3285, 'object/tangible/loot/misc/shared_loot_krayt_arm2.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3286, 'object/tangible/loot/misc/shared_loot_krayt_foot.iff', 'claw_bones', 'item_n', 'claw_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3287, 'object/tangible/loot/misc/shared_loot_krayt_leg1.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3288, 'object/tangible/loot/misc/shared_loot_krayt_leg2.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3289, 'object/tangible/loot/misc/shared_loot_krayt_spine1.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3290, 'object/tangible/loot/misc/shared_loot_krayt_spine2.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3291, 'object/tangible/loot/misc/shared_loot_krayt_spine3.iff', 'large_bones', 'item_n', 'large_bones', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3292, 'object/tangible/loot/misc/shared_loot_skull_bith.iff', 'bith_skull', 'item_n', 'bith_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3293, 'object/tangible/loot/misc/shared_loot_skull_bol.iff', 'bol_skull', 'item_n', 'bol_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3294, 'object/tangible/loot/misc/shared_loot_skull_human.iff', 'human_skull', 'item_n', 'human_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3295, 'object/tangible/loot/misc/shared_loot_skull_ithorian.iff', 'ithorian_skull', 'item_n', 'ithorian_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3296, 'object/tangible/loot/misc/shared_loot_skull_krayt1.iff', 'krayt_skull', 'item_n', 'krayt_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3297, 'object/tangible/loot/misc/shared_loot_skull_krayt2.iff', 'krayt_skull', 'item_n', 'krayt_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3298, 'object/tangible/loot/misc/shared_loot_skull_thune.iff', 'thune_skull', 'item_n', 'thune_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3299, 'object/tangible/loot/misc/shared_loot_skull_voritor.iff', 'voritor_skull', 'item_n', 'voritor_skull', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3300, 'object/tangible/loot/misc/shared_medallion_black_sun_s01.iff', 'medallion_black_sun_s01', 'item_n', 'medallion_black_sun_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3301, 'object/tangible/loot/misc/shared_medallion_dark_jedi_s01.iff', 'medallion_dark_jedi_s01', 'item_n', 'medallion_dark_jedi_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3302, 'object/tangible/loot/misc/shared_ornamental_sconce.iff', 'ornamental_sconce', 'item_n', 'ornamental_sconce', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3303, 'object/tangible/loot/misc/shared_personal_effects.iff', 'personal_effects', 'item_n', 'personal_effects', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3304, 'object/tangible/loot/misc/shared_picture_handheld_s01.iff', 'picture_handheld_s01', 'item_n', 'picture_handheld_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3305, 'object/tangible/loot/misc/shared_picture_handheld_s02.iff', 'picture_handheld_s02', 'item_n', 'picture_handheld_s02', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3306, 'object/tangible/loot/misc/shared_proclamation_s01.iff', 'proclamation_s01', 'item_n', 'proclamation_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3307, 'object/tangible/loot/misc/shared_recording_rod_s01.iff', 'recording_rod_s01', 'item_n', 'recording_rod_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3308, 'object/tangible/loot/misc/shared_shisa_decorative_s01.iff', 'shisa_decorative_s01', 'item_n', 'shisa_decorative_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3309, 'object/tangible/loot/misc/shared_slave_collar.iff', 'slave_collar', 'item_n', 'slave_collar', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3310, 'object/tangible/loot/misc/shared_speaker_s01.iff', 'speaker_s01', 'item_n', 'speaker_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3311, 'object/tangible/loot/misc/shared_spectrum_recorder.iff', 'spectrum_recorder', 'item_n', 'spectrum_recorder', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3312, 'object/tangible/loot/misc/shared_sports_award_s01.iff', 'sports_award_s01', 'item_n', 'sports_award_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3313, 'object/tangible/loot/misc/shared_ticket_collectors_item_s01.iff', 'ticket_collectors_item_s01', 'item_n', 'ticket_collectors_item_s01', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3314, 'object/tangible/loot/misc/shared_ticket_expired.iff', 'ticket_expired', 'item_n', 'ticket_expired', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3315, 'object/tangible/loot/misc/shared_toxic_rations.iff', 'toxic_rations', 'item_n', 'toxic_rations', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3316, 'object/tangible/loot/misc/shared_worklight.iff', 'work_light', 'item_n', 'work_light', 'item_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3317, 'object/tangible/loot/simple_kit/shared_battery_cheap_copper.iff', 'battery_cheap_copper', 'loot_n', 'battery_cheap_copper', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3318, 'object/tangible/loot/simple_kit/shared_datadisk.iff', 'datadisk', 'loot_n', 'datadisk', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3319, 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff', 'datadisk_repair_kit', 'loot_n', 'datadisk_repair_kit', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3320, 'object/tangible/loot/simple_kit/shared_datapad_backlight.iff', 'datapad_backlight', 'loot_n', 'datapad_backlight', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3321, 'object/tangible/loot/simple_kit/shared_datapad_battery.iff', 'datapad_battery', 'loot_n', 'datapad_battery', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3322, 'object/tangible/loot/simple_kit/shared_datapad_casing.iff', 'datapad_casing', 'loot_n', 'datapad_casing', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3323, 'object/tangible/loot/simple_kit/shared_datapad_connectors.iff', 'datapad_connectors', 'loot_n', 'datapad_connectors', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3324, 'object/tangible/loot/simple_kit/shared_empty_datapad.iff', 'empty_datapad', 'loot_n', 'empty_datapad', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3325, 'object/tangible/loot/simple_kit/shared_feed_tubes.iff', 'feed_tubes', 'loot_n', 'feed_tubes', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3326, 'object/tangible/loot/simple_kit/shared_firework_casing.iff', 'firework_casing', 'loot_n', 'firework_casing', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3327, 'object/tangible/loot/simple_kit/shared_firework_fixer.iff', 'firework_packager', 'loot_n', 'firework_packager', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3328, 'object/tangible/loot/simple_kit/shared_flat_canvas.iff', 'blank_canvas', 'loot_n', 'blank_canvas', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3329, 'object/tangible/loot/simple_kit/shared_heating_element.iff', 'heating_element', 'loot_n', 'heating_element', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3330, 'object/tangible/loot/simple_kit/shared_magnetic_burner.iff', 'magnetic_burner', 'loot_n', 'magnetic_burner', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3331, 'object/tangible/loot/simple_kit/shared_magnetic_reader.iff', 'magnetic_reader', 'loot_n', 'magnetic_reader', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3332, 'object/tangible/loot/simple_kit/shared_motor_small_blue.iff', 'motor_small_blue', 'loot_n', 'motor_small_blue', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3333, 'object/tangible/loot/simple_kit/shared_motor_small_red.iff', 'motor_small_red', 'loot_n', 'motor_small_red', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3334, 'object/tangible/loot/simple_kit/shared_paint_cartridge.iff', 'paint_cartridge', 'loot_n', 'paint_cartridge', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3335, 'object/tangible/loot/simple_kit/shared_paint_disperser.iff', 'paint_disperser', 'loot_n', 'paint_disperser', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3336, 'object/tangible/loot/simple_kit/shared_picture_printer.iff', 'picture_printer', 'loot_n', 'picture_printer', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3337, 'object/tangible/loot/simple_kit/shared_powder_pack.iff', 'powder_pack', 'loot_n', 'powder_pack', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3338, 'object/tangible/loot/simple_kit/shared_processor_attachments.iff', 'processor_attachments', 'loot_n', 'processor_attachments', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3339, 'object/tangible/loot/simple_kit/shared_pulverizer.iff', 'pulverizer', 'loot_n', 'pulverizer', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3340, 'object/tangible/loot/simple_kit/shared_recovery_software.iff', 'recovery_software', 'loot_n', 'recovery_software', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3341, 'object/tangible/loot/simple_kit/shared_spinning_blade.iff', 'spinning_blade', 'loot_n', 'spinning_blade', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3342, 'object/tangible/loot/simple_kit/shared_tumble_blender.iff', 'tumble_blender', 'loot_n', 'tumble_blender', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3343, 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff', 'viewscreen_printer', 'loot_n', 'viewscreen_printer', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3344, 'object/tangible/loot/simple_kit/shared_viewscreen_reader.iff', 'viewscreen_reader', 'loot_n', 'viewscreen_reader', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3345, 'object/tangible/loot/simple_kit/shared_wiring.iff', 'wiring', 'loot_n', 'wiring', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3346, 'object/tangible/loot/simple_kit/shared_wiring_blue.iff', 'wiring_blue', 'loot_n', 'wiring_blue', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3347, 'object/tangible/loot/simple_kit/shared_wiring_red.iff', 'wiring_red', 'loot_n', 'wiring_red', 'loot_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3348, 'object/tangible/loot/tool/shared_binoculars_broken_s1.iff', 'binoculars_broken', 'item_n', 'binoculars_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3349, 'object/tangible/loot/tool/shared_binoculars_broken_s2.iff', 'binoculars_broken', 'item_n', 'binoculars_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3350, 'object/tangible/loot/tool/shared_calibrator_broken.iff', 'calibrator_broken', 'item_n', 'calibrator_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3351, 'object/tangible/loot/tool/shared_comlink_naboo_broken.iff', 'comlink_naboo_broken', 'item_n', 'comlink_naboo_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3352, 'object/tangible/loot/tool/shared_datapad_broken.iff', 'datapad_broken', 'item_n', 'datapad_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3353, 'object/tangible/loot/tool/shared_impulse_detector_broken_s1.iff', 'impulse_detector_broken', 'item_n', 'impulse_detector_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3354, 'object/tangible/loot/tool/shared_impulse_detector_broken_s2.iff', 'impulse_detector_broken', 'item_n', 'impulse_detector_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3355, 'object/tangible/loot/tool/shared_impulse_detector_broken_s3.iff', 'impulse_detector_broken', 'item_n', 'impulse_detector_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3356, 'object/tangible/loot/tool/shared_recording_rod_broken.iff', 'recording_rod_broken', 'item_n', 'recording_rod_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3357, 'object/tangible/loot/tool/shared_sandstat_broken.iff', 'sandstat_broken', 'item_n', 'sandstat_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3358, 'object/tangible/loot/tool/shared_taloscope_broken.iff', 'taloscope_broken', 'item_n', 'taloscope_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3359, 'object/tangible/loot/tool/shared_usable_datapad.iff', 'readable_datapad', 'item_n', 'readable_datapad', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3360, 'object/tangible/loot/tool/shared_viewscreen_broken_s1.iff', 'viewscreen_broken', 'item_n', 'viewscreen_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3361, 'object/tangible/loot/tool/shared_viewscreen_broken_s2.iff', 'viewscreen_broken', 'item_n', 'viewscreen_broken', 'item_n', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3362, 'object/tangible/painting/shared_painting_bioengineer_orange.iff', 'bio_orange', 'frn_n', 'bio_orange', 'frn_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3363, 'object/tangible/painting/shared_painting_double_helix.iff', 'double_helix', 'frn_n', 'double_helix', 'frn_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3364, 'object/tangible/painting/shared_painting_droid_bright.iff', 'droid_bright', 'frn_n', 'droid_bright', 'frn_d', 8203, '0', 0, 'No', 0, 0
  UNION ALL SELECT 3365, 'object/tangible/painting/shared_painting_skyscraper.iff', 'skyscraper', 'frn_n', 'skyscraper', 'frn_d', 8203, '0', 0, 'No', 0, 0
) v WHERE NOT EXISTS (SELECT 1 FROM swganh.item_types t WHERE t.object_string = v.object_string);

INSERT IGNORE INTO swganh.item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT IF(object_string LIKE 'object/tangible/painting/%', 5, 9), id, 1, '1', '', 3, 0 FROM swganh.item_types WHERE id BETWEEN 3201 AND 3365;

-- What the dealers buy: the kind of buyer, the price, the name in the sale
-- window; only_looted: weapons and clothes that were looted, not made or
-- issued (the item's 'looted' attribute).
CREATE TABLE IF NOT EXISTS swganh.junk_items (
  item_type_id int(11) unsigned NOT NULL,
  buyer varchar(16) NOT NULL,
  price int(10) unsigned NOT NULL,
  only_looted tinyint(1) unsigned NOT NULL DEFAULT 0,
  name varchar(96) NOT NULL,
  PRIMARY KEY (item_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO swganh.junk_items (item_type_id, buyer, price, only_looted, name)
  SELECT t.id, v.buyer, v.price, v.looted, v.name FROM (
    SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_adhesive.iff' AS template, 'misc' AS buyer, 40 AS price, 0 AS looted, 'Blue Rug Adhesive' AS name
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_dye.iff', 'misc', 40, 0, 'Blue Rug Dye'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_patches.iff', 'misc', 40, 0, 'Blue Rug Cloth Patches'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_01.iff', 'misc', 40, 0, 'Blue Rug Thread - First Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_02.iff', 'misc', 40, 0, 'Blue Rug Thread - Second Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_03.iff', 'misc', 40, 0, 'Blue Rug Thread - Third Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_04.iff', 'misc', 40, 0, 'Blue Rug Thread - Fourth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_05.iff', 'misc', 40, 0, 'Blue Rug Thread - Fifth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_06.iff', 'misc', 40, 0, 'Blue Rug Thread - Sixth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_07.iff', 'misc', 40, 0, 'Blue Rug Thread - Seventh Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_adhesive.iff', 'misc', 40, 0, 'Gong Adhesive'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_back.iff', 'misc', 40, 0, 'Gong Skin - Back Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_front.iff', 'misc', 40, 0, 'Gong Skin - Front Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_01.iff', 'misc', 40, 0, 'Gong Structure - First Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_02.iff', 'misc', 40, 0, 'Gong Structure - Second Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_03.iff', 'misc', 40, 0, 'Gong Structure - Third Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_04.iff', 'misc', 40, 0, 'Gong Structure - Fourth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_05.iff', 'misc', 40, 0, 'Gong Structure - Fifth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_06.iff', 'misc', 40, 0, 'Gong Structure - Sixth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_07.iff', 'misc', 40, 0, 'Gong Structure - Seventh Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_adhesive.iff', 'misc', 40, 0, 'Glass Top Table Adhesive'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_01.iff', 'misc', 40, 0, 'Glass Top Table - Large Glass Top'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_02.iff', 'misc', 40, 0, 'Glass Top Table - Small Glass Top'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_01.iff', 'misc', 40, 0, 'Glass Top Table Base - First Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_02.iff', 'misc', 40, 0, 'Glass Top Table Base - Second Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_03.iff', 'misc', 40, 0, 'Glass Top Table Base - Third Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_04.iff', 'misc', 40, 0, 'Glass Top Table Base - Fourth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_05.iff', 'misc', 40, 0, 'Glass Top Table Base - Fifth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_06.iff', 'misc', 40, 0, 'Glass Top Table Base - Sixth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_07.iff', 'misc', 40, 0, 'Glass Top Table Base - Seventh Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_adhesive.iff', 'misc', 40, 0, 'Orange Rug Adhesive'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_dye.iff', 'misc', 40, 0, 'Orange Rug Dye'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_patches.iff', 'misc', 40, 0, 'Orange Rug Cloth Patches'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_01.iff', 'misc', 40, 0, 'Orange Rug Thread - First Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_02.iff', 'misc', 40, 0, 'Orange Rug Thread - Second Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_03.iff', 'misc', 40, 0, 'Orange Rug Thread - Third Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_04.iff', 'misc', 40, 0, 'Orange Rug Thread - Fourth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_05.iff', 'misc', 40, 0, 'Orange Rug Thread - Fifth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_06.iff', 'misc', 40, 0, 'Orange Rug Thread - Sixth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_07.iff', 'misc', 40, 0, 'Orange Rug Thread - Seventh Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_adhesive.iff', 'misc', 40, 0, 'Nabooian Sculpture Adhesive'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_01.iff', 'misc', 40, 0, 'Nabooian Sculpture Gold Plating - First Coating'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_02.iff', 'misc', 40, 0, 'Nabooian Sculpture Gold Plating - Second Coating'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_01.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - First Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_02.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - Second Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_03.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - Third Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_04.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - Fourth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_05.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - Fifth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_06.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - Sixth Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_07.iff', 'misc', 40, 0, 'Nabooian Sculpture Base - Seventh Section'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_rewards/shared_blue_rug.iff', 'misc', 500, 0, 'Auto-Loomed Blue Rug'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_rewards/shared_collectible_sculpture_s01.iff', 'misc', 500, 0, 'Nabooian Style Sculpture'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_rewards/shared_collectible_table.iff', 'misc', 500, 0, 'Glass Top Table'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_rewards/shared_gong.iff', 'misc', 500, 0, 'Giant Model Gong'
    UNION ALL SELECT 'object/tangible/loot/collectible/collectible_rewards/shared_orange_rug.iff', 'misc', 500, 0, 'Auto-Loomed Orange Rug'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_artifact_rare_s01.iff', 'jedi', 200, 0, 'A Rare Artifact'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_bowl_s01.iff', 'misc', 30, 0, 'A Decorative Bowl'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_briefcase_s01.iff', 'misc', 45, 0, 'A Locked Briefcase'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_cage_s01.iff', 'misc', 30, 0, 'An Empty Cage'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_camera_s01.iff', 'misc', 30, 0, 'A Camera'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_corsec_id_badge.iff', 'corsec', 75, 0, 'Corsec ID Badge'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_damaged_datapad.iff', 'misc', 30, 0, 'Damaged Datapad'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_datadisk_corrupt.iff', 'misc', 30, 0, 'Corrupt Datadisk'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_decryptor_broken_s01.iff', 'misc', 30, 0, 'A Broken Decryptor'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_dermal_analyxer.iff', 'misc', 30, 0, 'Dermal Analyzer'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_firework_dud_s1.iff', 'misc', 30, 0, 'Dud Firework'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_firework_dud_s2.iff', 'misc', 30, 0, 'Dud Firework'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_glass_heirloom_s01.iff', 'misc', 45, 0, 'An Heirloom Drinking Glass'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_gungan_lance.iff', 'gungan', 75, 0, 'Broken Gungan Lance'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_gungan_signet.iff', 'gungan', 60, 0, 'Gungan Signet Earring'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_holocron_splinters_sith_s01.iff', 'jedi', 250, 0, 'Holocron Splinters'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_hyperdrive_part_s01.iff', 'misc', 30, 0, 'Hyperdrive Part'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_inkpen_engraved_s01.iff', 'misc', 45, 0, 'Engraved Ink Pens'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_insects_rare_s01.iff', 'misc', 45, 0, 'Preserved Rare Insects'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_jawa_beads.iff', 'jawa', 50, 0, 'Jawa Beads'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_keepsakes.iff', 'misc', 20, 0, 'Precious Keep-sakes'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_key_electronic_s01.iff', 'misc', 30, 0, 'An Electronic Key'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_ledger_s01.iff', 'misc', 30, 0, 'A Ledger'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_arm1.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_arm2.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_foot.iff', 'misc', 150, 0, 'Claw Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_leg1.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_leg2.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_spine1.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_spine2.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_krayt_spine3.iff', 'misc', 150, 0, 'Large Animal Bones'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_bith.iff', 'misc', 120, 0, 'A Bith Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_bol.iff', 'misc', 120, 0, 'A Bol Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_human.iff', 'misc', 120, 0, 'A Human Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_ithorian.iff', 'misc', 120, 0, 'An Ithorian Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_krayt1.iff', 'misc', 400, 0, 'A Krayt Dragon Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_krayt2.iff', 'misc', 400, 0, 'A Krayt Dragon Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_thune.iff', 'misc', 120, 0, 'A Thune Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_loot_skull_voritor.iff', 'misc', 120, 0, 'A Voritor Lizard Skull'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_medallion_black_sun_s01.iff', 'misc', 90, 0, 'A Black Sun Medallion'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_medallion_dark_jedi_s01.iff', 'jedi', 225, 0, 'A Dark Jedi Medallion'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_ornamental_sconce.iff', 'misc', 45, 0, 'An Ornamental Sconce'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_personal_effects.iff', 'misc', 20, 0, 'Personal Effects'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_picture_handheld_s01.iff', 'misc', 30, 0, 'A Recorded Image'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_picture_handheld_s02.iff', 'misc', 30, 0, 'A Photographic Image'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_proclamation_s01.iff', 'misc', 30, 0, 'An Official Proclamation'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_recording_rod_s01.iff', 'misc', 30, 0, 'A Recording Rod'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_shisa_decorative_s01.iff', 'misc', 30, 0, 'A Decorative Shisha'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_slave_collar.iff', 'misc', 30, 0, 'Slave Collar'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_speaker_s01.iff', 'misc', 30, 0, 'A Loudspeaker'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_spectrum_recorder.iff', 'misc', 30, 0, 'Spectrum Recorder'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_sports_award_s01.iff', 'misc', 45, 0, 'An Award for Sporting Excellence'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_ticket_collectors_item_s01.iff', 'misc', 30, 0, 'A used ticket'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_ticket_expired.iff', 'misc', 20, 0, 'Expired Travel Ticket'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_toxic_rations.iff', 'misc', 20, 0, 'Toxic Rations'
    UNION ALL SELECT 'object/tangible/loot/misc/shared_worklight.iff', 'misc', 30, 0, 'Work light'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_battery_cheap_copper.iff', 'misc', 20, 0, 'Cheap Copper Battery'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_datadisk.iff', 'misc', 35, 0, 'Datadisk'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff', 'misc', 35, 0, 'Datadisk Repair Kit'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_datapad_backlight.iff', 'misc', 20, 0, 'Datapad Backlight'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_datapad_battery.iff', 'misc', 20, 0, 'Datapad Battery'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_datapad_casing.iff', 'misc', 35, 0, 'Datapad Housing'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_datapad_connectors.iff', 'misc', 20, 0, 'Datapad Connectors'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_empty_datapad.iff', 'misc', 35, 0, 'Datapad (Empty)'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_feed_tubes.iff', 'misc', 20, 0, 'Feed Tube'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_firework_casing.iff', 'misc', 20, 0, 'Firework Casing'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_firework_fixer.iff', 'misc', 35, 0, 'Fireworks Packager'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_flat_canvas.iff', 'misc', 20, 0, 'Blank Canvas'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_heating_element.iff', 'misc', 20, 0, 'Heating Element'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_magnetic_burner.iff', 'misc', 20, 0, 'Magnetic Burner'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_magnetic_reader.iff', 'misc', 20, 0, 'Magnetic Reader'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_motor_small_blue.iff', 'misc', 20, 0, 'Small Power Motor'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_motor_small_red.iff', 'misc', 20, 0, 'Agitator Motor'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_paint_cartridge.iff', 'misc', 20, 0, 'Paint Cartridge'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_paint_disperser.iff', 'misc', 20, 0, 'Paint Dispersal Unit'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_picture_printer.iff', 'misc', 35, 0, 'Picture Printer'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_powder_pack.iff', 'misc', 20, 0, 'Packaged Flash Powder'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_processor_attachments.iff', 'misc', 20, 0, 'Processor Attachments'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_pulverizer.iff', 'misc', 20, 0, 'Pulverizer'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_recovery_software.iff', 'misc', 20, 0, 'Recovery Software'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_spinning_blade.iff', 'misc', 20, 0, 'Spinner Blade'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_tumble_blender.iff', 'misc', 20, 0, 'Tumble Blender'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff', 'misc', 35, 0, 'Viewscreen Printer'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_viewscreen_reader.iff', 'misc', 20, 0, 'Viewscreen Techincal Reader'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_wiring.iff', 'misc', 20, 0, 'Wiring'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_wiring_blue.iff', 'misc', 20, 0, 'Blue Wiring'
    UNION ALL SELECT 'object/tangible/loot/simple_kit/shared_wiring_red.iff', 'misc', 20, 0, 'Red Wiring'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_binoculars_broken_s1.iff', 'misc', 25, 0, 'Broken Electrobinoculars'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_binoculars_broken_s2.iff', 'misc', 25, 0, 'Broken Electrobinoculars'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_calibrator_broken.iff', 'misc', 25, 0, 'Broken Instrument Calibrator'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_comlink_naboo_broken.iff', 'misc', 25, 0, 'Broken Civilian Comlink'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_datapad_broken.iff', 'misc', 25, 0, 'Broken Datapad'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_impulse_detector_broken_s1.iff', 'misc', 25, 0, 'Broken Impulse Detector'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_impulse_detector_broken_s2.iff', 'misc', 25, 0, 'Broken Impulse Detector'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_impulse_detector_broken_s3.iff', 'misc', 25, 0, 'Broken Impulse Detector'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_recording_rod_broken.iff', 'misc', 25, 0, 'Broken Recording Rod'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_sandstat_broken.iff', 'misc', 25, 0, 'Broken Sandstat'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_taloscope_broken.iff', 'misc', 25, 0, 'Broken Meson Taloscope'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_usable_datapad.iff', 'misc', 60, 0, 'Datapad Device'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_viewscreen_broken_s1.iff', 'misc', 25, 0, 'Broken Hand-Held Viewscreen'
    UNION ALL SELECT 'object/tangible/loot/tool/shared_viewscreen_broken_s2.iff', 'misc', 25, 0, 'Broken Hand-Held Viewscreen'
    UNION ALL SELECT 'object/weapon/melee/knife/shared_knife_survival.iff', 'arms', 50, 1, 'Survival Knife'
    UNION ALL SELECT 'object/weapon/melee/knife/shared_knife_dagger.iff', 'arms', 50, 1, 'Dagger'
    UNION ALL SELECT 'object/weapon/melee/knife/shared_knife_stone.iff', 'arms', 45, 1, 'Stone Knife'
    UNION ALL SELECT 'object/weapon/melee/knife/shared_knife_vibroblade.iff', 'arms', 100, 1, 'Vibroblade'
    UNION ALL SELECT 'object/weapon/melee/sword/shared_sword_01.iff', 'arms', 90, 1, 'Sword'
    UNION ALL SELECT 'object/weapon/melee/sword/shared_sword_02.iff', 'arms', 90, 1, 'Curved Sword'
    UNION ALL SELECT 'object/weapon/melee/sword/shared_sword_blade_ryyk.iff', 'arms', 130, 1, 'Ryyk Blade'
    UNION ALL SELECT 'object/weapon/melee/axe/shared_axe_heavy_duty.iff', 'arms', 90, 1, 'Heavy Axe'
    UNION ALL SELECT 'object/weapon/melee/axe/shared_axe_vibroaxe.iff', 'arms', 130, 1, 'Vibro Axe'
    UNION ALL SELECT 'object/weapon/melee/baton/shared_baton_gaderiffi.iff', 'arms', 90, 1, 'Gaderiffi Baton'
    UNION ALL SELECT 'object/weapon/melee/baton/shared_baton_stun.iff', 'arms', 110, 1, 'Stun Baton'
    UNION ALL SELECT 'object/weapon/melee/2h_sword/shared_2h_sword_cleaver.iff', 'arms', 120, 1, 'Two-handed Cleaver'
    UNION ALL SELECT 'object/weapon/melee/2h_sword/shared_2h_sword_battleaxe.iff', 'arms', 120, 1, 'Two-handed Axe'
    UNION ALL SELECT 'object/weapon/melee/2h_sword/shared_2h_sword_maul.iff', 'arms', 130, 1, 'Power Hammer'
    UNION ALL SELECT 'object/weapon/melee/2h_sword/shared_2h_sword_katana.iff', 'arms', 150, 1, 'Two-handed Curved Sword'
    UNION ALL SELECT 'object/weapon/melee/polearm/shared_lance_staff_wood_s1.iff', 'arms', 50, 1, 'Wood Staff'
    UNION ALL SELECT 'object/weapon/melee/polearm/shared_lance_staff_wood_s2.iff', 'arms', 50, 1, 'Reinforced Combat Staff'
    UNION ALL SELECT 'object/weapon/melee/polearm/shared_lance_staff_metal.iff', 'arms', 80, 1, 'Metal Staff'
    UNION ALL SELECT 'object/weapon/melee/polearm/shared_lance_vibrolance.iff', 'arms', 150, 1, 'Vibro Lance'
    UNION ALL SELECT 'object/weapon/melee/polearm/shared_polearm_vibro_axe.iff', 'arms', 150, 1, 'Long Vibro Axe'
    UNION ALL SELECT 'object/weapon/melee/special/shared_vibroknuckler.iff', 'arms', 100, 1, 'Vibro Knuckler'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_cdef.iff', 'arms', 45, 1, 'CDEF Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_cdef_corsec.iff', 'corsec', 45, 1, 'Corsec CDEF Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_d18.iff', 'arms', 70, 1, 'D18 Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_dl44.iff', 'arms', 100, 1, 'DL44 Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_dh17.iff', 'arms', 90, 1, 'DH17 Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_scout_blaster.iff', 'arms', 110, 1, 'Scout Blaster'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_scout_blaster_corsec.iff', 'corsec', 110, 1, 'Corsec Scout Blaster'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_dx2.iff', 'arms', 120, 1, 'DX2 Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_fwg5.iff', 'arms', 130, 1, 'FWG5 Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_power5.iff', 'arms', 140, 1, 'Power5 Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_scatter.iff', 'arms', 140, 1, 'Scatter Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_srcombat.iff', 'arms', 140, 1, 'SR Combat Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_striker.iff', 'arms', 90, 1, 'Striker Pistol'
    UNION ALL SELECT 'object/weapon/ranged/pistol/shared_pistol_tangle.iff', 'arms', 100, 1, 'Tangle Pistol'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_cdef.iff', 'arms', 45, 1, 'CDEF Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_cdef_corsec.iff', 'corsec', 45, 1, 'Corsec CDEF Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_dh17.iff', 'arms', 90, 1, 'DH17 Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_dh17_snubnose.iff', 'arms', 95, 1, 'DH17 Short Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_e11.iff', 'arms', 120, 1, 'E11 Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_ee3.iff', 'arms', 150, 1, 'EE3 Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_laser.iff', 'arms', 140, 1, 'Laser Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_dxr6.iff', 'arms', 150, 1, 'DXR6 Carbine'
    UNION ALL SELECT 'object/weapon/ranged/carbine/shared_carbine_elite.iff', 'arms', 175, 1, 'Elite Carbine'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_cdef.iff', 'arms', 50, 1, 'CDEF Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_dlt20.iff', 'arms', 90, 1, 'DLT20 Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_dlt20a.iff', 'arms', 100, 1, 'DLT20a Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_e11.iff', 'arms', 130, 1, 'E11 Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_laser.iff', 'arms', 140, 1, 'Laser Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_t21.iff', 'arms', 175, 1, 'T21 Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_sg82.iff', 'arms', 120, 1, 'SG82 Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_tusken.iff', 'arms', 90, 1, 'Tusken Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_spraystick.iff', 'arms', 110, 1, 'Spraystick'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_bowcaster.iff', 'arms', 140, 1, 'Bowcaster'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_jawa_ion.iff', 'jawa', 80, 1, 'Jawa Ion Rifle'
    UNION ALL SELECT 'object/weapon/ranged/rifle/shared_rifle_ewok_crossbow.iff', 'arms', 60, 1, 'An Ewok Crossbow'
    UNION ALL SELECT 'object/tangible/wearables/apron/shared_apron_chef_s01.iff', 'finery', 35, 1, 'Chef''s Apron'
    UNION ALL SELECT 'object/tangible/wearables/apron/shared_apron_porcellus.iff', 'finery', 35, 1, 'Apron'
    UNION ALL SELECT 'object/tangible/wearables/apron/shared_apron_s01.iff', 'finery', 35, 1, 'Apron'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bicep_l.iff', 'finery', 90, 1, 'Bone Armor Left Bicep'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bicep_r.iff', 'finery', 90, 1, 'Bone Armor Right Bicep'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_boots.iff', 'finery', 90, 1, 'Bone Armor Boots'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bracer_l.iff', 'finery', 90, 1, 'Bone Armor Left Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bracer_r.iff', 'finery', 90, 1, 'Bone Armor Right Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_chest_plate.iff', 'finery', 90, 1, 'Bone Armor Chest Plate'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_gloves.iff', 'finery', 90, 1, 'Bone Armor Gloves'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_helmet.iff', 'finery', 90, 1, 'Bone Armor Helmet'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_bone_s01_leggings.iff', 'finery', 90, 1, 'Bone Armor Leggings'
    UNION ALL SELECT 'object/tangible/wearables/armor/bone/shared_armor_smc_s01_bicep_l.iff', 'finery', 90, 1, 'Singing Mountain Clan Right Bicep Armor'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_bicep_l.iff', 'finery', 120, 1, 'Chitin Armor Left Bicep'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_bicep_r.iff', 'finery', 120, 1, 'Chitin Armor Right Bicep'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_boots.iff', 'finery', 120, 1, 'Chitin Armor Boots'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_bracer_l.iff', 'finery', 120, 1, 'Chitin Armor Left Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_bracer_r.iff', 'finery', 120, 1, 'Chitin Armor Right Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_chest_plate.iff', 'finery', 120, 1, 'Chitin Armor Chest Plate'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_gloves.iff', 'finery', 120, 1, 'Chitin Armor Gloves'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_helmet.iff', 'finery', 120, 1, 'Chitin Armor Helmet'
    UNION ALL SELECT 'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_leggings.iff', 'finery', 120, 1, 'Chitin Armor Leggings'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_belt.iff', 'finery', 110, 1, 'Padded Armor Belt'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bicep_l.iff', 'finery', 110, 1, 'Padded Armor Left Bicep'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bicep_r.iff', 'finery', 110, 1, 'Padded Armor Right Bicep'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_boots.iff', 'finery', 110, 1, 'Padded Armor Boots'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bracer_l.iff', 'finery', 110, 1, 'Padded Armor Left Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bracer_r.iff', 'finery', 110, 1, 'Padded Armor Right Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_chest_plate.iff', 'finery', 110, 1, 'Padded Armor Chest Plate'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_gloves.iff', 'finery', 110, 1, 'Padded Armor Gloves'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_helmet.iff', 'finery', 110, 1, 'Padded Armor Helmet'
    UNION ALL SELECT 'object/tangible/wearables/armor/padded/shared_armor_padded_s01_leggings.iff', 'finery', 110, 1, 'Padded Armor Leggings'
    UNION ALL SELECT 'object/tangible/wearables/armor/tantel/shared_armor_tantel_skreej_boots.iff', 'finery', 100, 1, 'Tantel Armor Boots'
    UNION ALL SELECT 'object/tangible/wearables/armor/tantel/shared_armor_tantel_skreej_chest_plate.iff', 'finery', 100, 1, 'Tantel Armor Chest Plate'
    UNION ALL SELECT 'object/tangible/wearables/armor/tantel/shared_armor_tantel_skreej_helmet.iff', 'finery', 100, 1, 'Tantel Armor Helmet'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_bandolier.iff', 'finery', 110, 1, 'Ubese Armor Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_boots.iff', 'finery', 110, 1, 'Ubese Armor Boots'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_bracer_l.iff', 'finery', 110, 1, 'Ubese Armor Left Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_bracer_r.iff', 'finery', 110, 1, 'Ubese Armor Right Bracer'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_gloves.iff', 'finery', 110, 1, 'Ubese Armor Gloves'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_helmet.iff', 'finery', 110, 1, 'Ubese Armor Helmet'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_jacket.iff', 'finery', 110, 1, 'Ubese Armor Jacket'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_pants.iff', 'finery', 110, 1, 'Ubese Armor Pants'
    UNION ALL SELECT 'object/tangible/wearables/armor/ubese/shared_armor_ubese_shirt.iff', 'finery', 110, 1, 'Ubese Armor Shirt'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s01.iff', 'finery', 35, 1, 'Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s02.iff', 'finery', 35, 1, 'Mercenary Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s03.iff', 'finery', 35, 1, 'Two-Strap Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s04.iff', 'finery', 35, 1, 'Multipocket Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s05.iff', 'finery', 35, 1, 'Ammo Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s06.iff', 'finery', 35, 1, 'Rank Sash'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s07.iff', 'finery', 35, 1, 'Shoulder Strap'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s08.iff', 'finery', 35, 1, 'Dark Sash'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_bandolier_s09.iff', 'finery', 35, 1, 'Rugged Strap'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_double_bandolier.iff', 'finery', 35, 1, 'Two-strap Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_mercenary_bandolier.iff', 'finery', 35, 1, 'Mercenary Bandolier'
    UNION ALL SELECT 'object/tangible/wearables/bandolier/shared_multipocket_bandolier.iff', 'finery', 35, 1, 'Multi-pocket Bandoloer'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s01.iff', 'finery', 35, 1, 'Small Pocket Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s02.iff', 'finery', 35, 1, 'Decorated Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s03.iff', 'finery', 35, 1, 'Cartridge Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s04.iff', 'finery', 35, 1, 'Workman''s Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s05.iff', 'finery', 35, 1, 'Grenadier''s Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s07.iff', 'finery', 35, 1, 'Multipocket Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s09.iff', 'finery', 35, 1, 'Utility Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s11.iff', 'finery', 35, 1, 'Two Pocket Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s12.iff', 'finery', 35, 1, 'Suit Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s13.iff', 'finery', 35, 1, 'Dignified Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s14.iff', 'finery', 35, 1, 'Black Leather Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s15.iff', 'finery', 35, 1, 'Strap Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s16.iff', 'finery', 35, 1, 'Leather Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s17.iff', 'finery', 35, 1, 'Fancy Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s18.iff', 'finery', 35, 1, 'Bristle Hide Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s19.iff', 'finery', 35, 1, 'Widebuckle Belt'
    UNION ALL SELECT 'object/tangible/wearables/belt/shared_belt_s20.iff', 'finery', 35, 1, 'Simplified Belt'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_atat.iff', 'finery', 35, 1, 'AT-AT Pilot Bodysuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_bwing.iff', 'finery', 35, 1, 'B-Wing Pilot Bodysuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s01.iff', 'finery', 35, 1, 'Heavy Flightsuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s06.iff', 'finery', 35, 1, 'Revealing Fleshwrap'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s07.iff', 'finery', 35, 1, 'Bodysuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s08.iff', 'finery', 35, 1, 'Transport Flightsuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s12.iff', 'finery', 35, 1, 'Trader''s Flightsuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s13.iff', 'finery', 35, 1, 'Reinforced Jumpsuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s14.iff', 'finery', 35, 1, 'Fighter Flightsuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s15.iff', 'finery', 35, 1, 'Tactical Skinsuit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_s16.iff', 'finery', 35, 1, 'Infiltration Suit'
    UNION ALL SELECT 'object/tangible/wearables/bodysuit/shared_bodysuit_sarlacc_coverall.iff', 'finery', 35, 1, 'Treated Protective Coverall'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_corsec.iff', 'corsec', 50, 1, 'Corsec Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s03.iff', 'finery', 35, 1, 'Wrapped Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s04.iff', 'finery', 35, 1, 'Hide Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s05.iff', 'finery', 35, 1, 'Sturdy Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s12.iff', 'finery', 35, 1, 'High Quality Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s14.iff', 'finery', 35, 1, 'Uniform Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s15.iff', 'finery', 35, 1, 'Standard Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s19.iff', 'finery', 35, 1, 'Thermal Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s21.iff', 'finery', 35, 1, 'Paneled Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s22.iff', 'finery', 35, 1, 'Boots'
    UNION ALL SELECT 'object/tangible/wearables/boots/shared_boots_s34.iff', 'finery', 35, 1, 'Snow Boots'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_l.iff', 'finery', 60, 1, 'Metal Band'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_r.iff', 'finery', 60, 1, 'Metal Band'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s02_l.iff', 'finery', 60, 1, 'Metal Band'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s02_r.iff', 'finery', 60, 1, 'Metal Band'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s03_l.iff', 'finery', 60, 1, 'Golden Bracelet'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s03_r.iff', 'finery', 60, 1, 'Golden Bracelet'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s04_l.iff', 'finery', 60, 1, 'Golden Symbol'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s04_r.iff', 'finery', 60, 1, 'Golden Symbol'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s05_l.iff', 'finery', 60, 1, 'Bangles'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s05_r.iff', 'finery', 60, 1, 'Bangles'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s06_l.iff', 'finery', 60, 1, 'Metal Bracelet'
    UNION ALL SELECT 'object/tangible/wearables/bracelet/shared_bracelet_s06_r.iff', 'finery', 60, 1, 'Metal Bracelet'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s05.iff', 'finery', 50, 1, 'Decorative Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s06.iff', 'finery', 50, 1, 'Maiden''s Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s07.iff', 'finery', 50, 1, 'Pleated Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s08.iff', 'finery', 50, 1, 'Exotic Leotard'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s09.iff', 'finery', 50, 1, 'Loose Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s10.iff', 'finery', 50, 1, 'Plain Robe'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s11.iff', 'finery', 50, 1, 'Robe'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s12.iff', 'finery', 50, 1, 'Plain Short Robe'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s13.iff', 'finery', 50, 1, 'Smock'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s14.iff', 'finery', 50, 1, 'Exquisite Gown'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s15.iff', 'finery', 50, 1, 'Grand Healer''s Robe'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s16.iff', 'finery', 50, 1, 'Cloaked Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s18.iff', 'finery', 50, 1, 'Administrator''s Robe'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s19.iff', 'finery', 50, 1, 'Doctor''s Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s23.iff', 'finery', 50, 1, 'Councilman''s Robe'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s26.iff', 'finery', 50, 1, 'Frock'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s27.iff', 'finery', 50, 1, 'Formal Gown'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s29.iff', 'finery', 50, 1, 'Sleeveless Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s30.iff', 'finery', 50, 1, 'Elegant Gown'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s31.iff', 'finery', 50, 1, 'Longsleeve Gown'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s32.iff', 'finery', 50, 1, 'Intricate Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s33.iff', 'finery', 50, 1, 'Patterned Slip Dress'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s34.iff', 'finery', 50, 1, 'Luxurious Gown'
    UNION ALL SELECT 'object/tangible/wearables/dress/shared_dress_s35.iff', 'finery', 50, 1, 'Grand Ball Gown'
    UNION ALL SELECT 'object/tangible/wearables/earring/shared_earring_s01.iff', 'finery', 50, 1, 'Earrings'
    UNION ALL SELECT 'object/tangible/wearables/earring/shared_earring_s02.iff', 'finery', 50, 1, 'Earrings'
    UNION ALL SELECT 'object/tangible/wearables/earring/shared_earring_s03.iff', 'finery', 50, 1, 'Earrings'
    UNION ALL SELECT 'object/tangible/wearables/earring/shared_earring_s04.iff', 'finery', 50, 1, 'Earrings'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_corsec.iff', 'corsec', 50, 1, 'Corsec Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s02.iff', 'finery', 35, 1, 'Leather Work Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s03.iff', 'finery', 35, 1, 'Cold Weather Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s06.iff', 'finery', 35, 1, 'Tipless Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s07.iff', 'finery', 35, 1, 'Long Leather Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s10.iff', 'finery', 35, 1, 'Heavy Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s11.iff', 'finery', 35, 1, 'Workman''s Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s12.iff', 'finery', 35, 1, 'Leather Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s13.iff', 'finery', 35, 1, 'Long Uniform Gloves'
    UNION ALL SELECT 'object/tangible/wearables/gloves/shared_gloves_s14.iff', 'finery', 35, 1, 'Link-Steel Reinforced Gloves'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_goggles_s01.iff', 'finery', 35, 1, 'Special Edition Goggles'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_goggles_s02.iff', 'finery', 35, 1, 'Special Edition Goggles'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_goggles_s03.iff', 'finery', 35, 1, 'Special Edition Goggles'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_goggles_s04.iff', 'finery', 35, 1, 'Special Edition Goggles'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_goggles_s05.iff', 'finery', 35, 1, 'Special Edition Goggles'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_goggles_s06.iff', 'finery', 35, 1, 'Special Edition Goggles'
    UNION ALL SELECT 'object/tangible/wearables/goggles/shared_rebreather.iff', 'finery', 35, 1, 'Rebreather'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_chef_s01.iff', 'finery', 35, 1, 'Kitchen Master''s Hat'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_chef_s02.iff', 'finery', 35, 1, 'Bake Master''s Cap'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_imp_s01.iff', 'finery', 35, 1, 'Imperial Command Hat'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_s02.iff', 'finery', 35, 1, 'Warm Hat'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_s04.iff', 'finery', 35, 1, 'Swoop Helm'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_s10.iff', 'finery', 35, 1, 'Sunguard'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_s12.iff', 'finery', 35, 1, 'Large Headwrap'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_s13.iff', 'finery', 35, 1, 'Decorative Headdress'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_s14.iff', 'finery', 35, 1, 'Headwrap'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_twilek_s01.iff', 'finery', 35, 1, 'Twi''lek Bone Crest'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_twilek_s02.iff', 'finery', 35, 1, 'Twi''lek Lekku Wrap'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_twilek_s03.iff', 'finery', 35, 1, 'Twi''lek Noble''s Crest'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_twilek_s04.iff', 'finery', 35, 1, 'Lekku Ys''rak'
    UNION ALL SELECT 'object/tangible/wearables/hat/shared_hat_twilek_s05.iff', 'finery', 35, 1, 'Grand Twi''lek Headpiece'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_ace_imperial.iff', 'finery', 35, 1, 'Imperial Ace Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_ace_privateer.iff', 'finery', 35, 1, 'Privateer Ace Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_ace_rebel.iff', 'finery', 35, 1, 'Rebel Ace Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s02.iff', 'finery', 35, 1, 'Shortsleeve Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s03.iff', 'finery', 35, 1, 'Long Formal Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s05.iff', 'finery', 35, 1, 'Padded Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s06.iff', 'finery', 35, 1, 'Vested Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s07.iff', 'finery', 35, 1, 'Scout Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s08.iff', 'finery', 35, 1, 'Rugged Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s10.iff', 'finery', 35, 1, 'Heavy Reinforced Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s11.iff', 'finery', 35, 1, 'Suit Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s12.iff', 'finery', 35, 1, 'Casual Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s13.iff', 'finery', 35, 1, 'Reinforced Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s14.iff', 'finery', 35, 1, 'Wooly Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s15.iff', 'finery', 35, 1, 'Labour Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s16.iff', 'finery', 35, 1, 'Cold Weather Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s17.iff', 'finery', 35, 1, 'Belted Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s18.iff', 'finery', 35, 1, 'Reinforced Pullover'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s19.iff', 'finery', 35, 1, 'Tight Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s21.iff', 'finery', 35, 1, 'Spec-Ops Duster'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s22.iff', 'finery', 35, 1, 'Dress Robe'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s24.iff', 'finery', 35, 1, 'Sleeveless Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s25.iff', 'finery', 35, 1, 'Dress Uniform Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s26.iff', 'finery', 35, 1, 'Flared Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s35.iff', 'finery', 35, 1, 'Desert Command Jacket'
    UNION ALL SELECT 'object/tangible/wearables/jacket/shared_jacket_s36.iff', 'finery', 35, 1, 'Pilot''s Jacket'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_adorned_beads.iff', 'finery', 70, 1, 'Adorned Beads'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_blue_gadget.iff', 'finery', 70, 1, 'Blue Gadget'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_brass_charm.iff', 'finery', 70, 1, 'Brass Charm'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_bright_bauble.iff', 'finery', 70, 1, 'Bright Bauble'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_complex_pattern.iff', 'finery', 70, 1, 'Complex Pattern'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_convoluted_adornment.iff', 'finery', 70, 1, 'Convoluted Adornment'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_crushed_brooch.iff', 'finery', 70, 1, 'Crushed Brooch'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_elaborate_necklet.iff', 'finery', 70, 1, 'Elaborate Necklet'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_flashy_choker.iff', 'finery', 70, 1, 'Flashy Choker'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_hologram_locket.iff', 'finery', 70, 1, 'Hologram Locket'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_ice_pendant.iff', 'finery', 70, 1, 'Ice Pendant'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_iron_brooch.iff', 'finery', 70, 1, 'Iron Brooch'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_iron_choker.iff', 'finery', 70, 1, 'Iron Choker'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_jeweled_pendant.iff', 'finery', 70, 1, 'Jeweled Pendant'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_knickknack.iff', 'finery', 70, 1, 'Knickknack'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_living_chains.iff', 'finery', 70, 1, 'Living Chains'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_magnificent_lavaliere.iff', 'finery', 70, 1, 'Magnificent Lavaliere'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_nyax.iff', 'finery', 70, 1, 'Nyax Necklace'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_opulent_cameo.iff', 'finery', 70, 1, 'Opulent Cameo'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_ornamental_ratchet.iff', 'finery', 70, 1, 'Ornamental Ratchet'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_pawl_chain.iff', 'finery', 70, 1, 'Pawl Chain'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_platinum_pin.iff', 'finery', 70, 1, 'Platinum Pin'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_reebo_charm.iff', 'finery', 70, 1, 'Reebo Charm'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_rosy_pearl.iff', 'finery', 70, 1, 'Rosy Pearl'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_rusty_beads.iff', 'finery', 70, 1, 'Rusty Beads'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s01.iff', 'finery', 70, 1, 'Plated Necklace'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s02.iff', 'finery', 70, 1, 'Stately Necklace'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s03.iff', 'finery', 70, 1, 'Crested Neckpiece'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s04.iff', 'finery', 70, 1, 'Gemstone Crest'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s05.iff', 'finery', 70, 1, 'Immense Gemstone Necklace'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s06.iff', 'finery', 70, 1, 'Metal Necklace'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s07.iff', 'finery', 70, 1, 'Emerald Pendant'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s08.iff', 'finery', 70, 1, 'Large Pendant'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s09.iff', 'finery', 70, 1, 'Silver Pendant'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s10.iff', 'finery', 70, 1, 'Heavy Crystal Symbol'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s11.iff', 'finery', 70, 1, 'Striped Pendant'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_s12.iff', 'finery', 70, 1, 'Elegant Gemstone Necklace'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_sparkling_bijou.iff', 'finery', 70, 1, 'Sparkling Bijou'
    UNION ALL SELECT 'object/tangible/wearables/necklace/shared_necklace_wampum.iff', 'finery', 70, 1, 'Wampum'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s01.iff', 'finery', 35, 1, 'Striped Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s02.iff', 'finery', 35, 1, 'Winged Hawtpants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s04.iff', 'finery', 35, 1, 'Pocketed Work Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s05.iff', 'finery', 35, 1, 'Thin Striped Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s06.iff', 'finery', 35, 1, 'Ribbed Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s07.iff', 'finery', 35, 1, 'Basic Camos'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s08.iff', 'finery', 35, 1, 'Striped Slacks'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s09.iff', 'finery', 35, 1, 'Quilted Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s10.iff', 'finery', 35, 1, 'Wrinkled Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s11.iff', 'finery', 35, 1, 'Desert Crawlers'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s12.iff', 'finery', 35, 1, 'Work Slacks'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s13.iff', 'finery', 35, 1, 'Comfortable Slacks'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s14.iff', 'finery', 35, 1, 'Large Pocket Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s15.iff', 'finery', 35, 1, 'Dress Slacks'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s17.iff', 'finery', 35, 1, 'Shorts'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s18.iff', 'finery', 35, 1, 'Short Skirt'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s21.iff', 'finery', 35, 1, 'Paramilitary Camos'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s22.iff', 'finery', 35, 1, 'Infiltrator Leggings'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s24.iff', 'finery', 35, 1, 'Pantaloons'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s25.iff', 'finery', 35, 1, 'Casual Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s26.iff', 'finery', 35, 1, 'Hot Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s27.iff', 'finery', 35, 1, 'Pocketed Shorts'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s28.iff', 'finery', 35, 1, 'Reinforced Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s29.iff', 'finery', 35, 1, 'Crafter''s Pants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s30.iff', 'finery', 35, 1, 'Padded Workpants'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s31.iff', 'finery', 35, 1, 'Slacks'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s32.iff', 'finery', 35, 1, 'Short Wrap'
    UNION ALL SELECT 'object/tangible/wearables/pants/shared_pants_s33.iff', 'finery', 35, 1, 'Lined Shorts'
    UNION ALL SELECT 'object/tangible/wearables/ring/shared_ring_s01.iff', 'finery', 60, 1, 'Band'
    UNION ALL SELECT 'object/tangible/wearables/ring/shared_ring_s02.iff', 'finery', 60, 1, 'Signet'
    UNION ALL SELECT 'object/tangible/wearables/ring/shared_ring_s03.iff', 'finery', 60, 1, 'Ring'
    UNION ALL SELECT 'object/tangible/wearables/ring/shared_ring_s04.iff', 'finery', 60, 1, 'Fingerband'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_inquisitor.iff', 'finery', 55, 1, 'Inquisitor Robe'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_prefect_talmont.iff', 'finery', 55, 1, 'Prefect Talmont''s Robe'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s01.iff', 'finery', 55, 1, 'Robe of Honor'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s04.iff', 'finery', 55, 1, 'Double Robe'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s05.iff', 'finery', 55, 1, 'Cloak'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s05_h1.iff', 'finery', 55, 1, 'Cloak (Hood Up)'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s12.iff', 'finery', 55, 1, 'Grand Mayoral Robe'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s18.iff', 'finery', 55, 1, 'Wookiee Smock'
    UNION ALL SELECT 'object/tangible/wearables/robe/shared_robe_s27.iff', 'finery', 55, 1, 'Gunman''s Duster'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_dera.iff', 'finery', 35, 1, 'Muscle Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s03.iff', 'finery', 35, 1, 'Plain Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s03_rebel.iff', 'finery', 35, 1, 'Rebel Alliance Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s04.iff', 'finery', 35, 1, 'Simple Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s05.iff', 'finery', 35, 1, 'Dress Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s07.iff', 'finery', 35, 1, 'Casual Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s08.iff', 'finery', 35, 1, 'Sidebuttoned Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s09.iff', 'finery', 35, 1, 'Ribbed Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s10.iff', 'finery', 35, 1, 'Reinforced Work Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s11.iff', 'finery', 35, 1, 'Wooly Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s12.iff', 'finery', 35, 1, 'Flared Cuff Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s13.iff', 'finery', 35, 1, 'Formal Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s14.iff', 'finery', 35, 1, 'Formfitting Undershirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s15.iff', 'finery', 35, 1, 'Trim Lined Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s16.iff', 'finery', 35, 1, 'Longsleeve Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s24.iff', 'finery', 35, 1, 'Sports Wrap'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s26.iff', 'finery', 35, 1, 'Lined Workshirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s27.iff', 'finery', 35, 1, 'Shortsleeve Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s28.iff', 'finery', 35, 1, 'Dress Blouse'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s30.iff', 'finery', 35, 1, 'Leather Trim Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s32.iff', 'finery', 35, 1, 'Suit Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s34.iff', 'finery', 35, 1, 'Soft Undershirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s38.iff', 'finery', 35, 1, 'Flex-form Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shirt/shared_shirt_s42.iff', 'finery', 35, 1, 'Muscle Shirt'
    UNION ALL SELECT 'object/tangible/wearables/shoes/shared_shoes_s01.iff', 'finery', 35, 1, 'Dress Shoes'
    UNION ALL SELECT 'object/tangible/wearables/shoes/shared_shoes_s02.iff', 'finery', 35, 1, 'Casual Shoes'
    UNION ALL SELECT 'object/tangible/wearables/shoes/shared_shoes_s03.iff', 'finery', 35, 1, 'Sneakers'
    UNION ALL SELECT 'object/tangible/wearables/shoes/shared_shoes_s07.iff', 'finery', 35, 1, 'Sandals'
    UNION ALL SELECT 'object/tangible/wearables/shoes/shared_shoes_s08.iff', 'finery', 35, 1, 'Women''s Shoes'
    UNION ALL SELECT 'object/tangible/wearables/shoes/shared_shoes_s09.iff', 'finery', 35, 1, 'Dress Slippers'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s03.iff', 'finery', 35, 1, 'Extremely Revealing Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s04.iff', 'finery', 35, 1, 'Pleated Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s05.iff', 'finery', 35, 1, 'Modest Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s06.iff', 'finery', 35, 1, 'Belted Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s07.iff', 'finery', 35, 1, 'Fashionably Pleated Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s08.iff', 'finery', 35, 1, 'Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s09.iff', 'finery', 35, 1, 'Decorative Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s10.iff', 'finery', 35, 1, 'Wrapped Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s11.iff', 'finery', 35, 1, 'Noble Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s12.iff', 'finery', 35, 1, 'Refined Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s13.iff', 'finery', 35, 1, 'Thin Pleated Skirt'
    UNION ALL SELECT 'object/tangible/wearables/skirt/shared_skirt_s14.iff', 'finery', 35, 1, 'Two-Tone Formal Skirt'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_hutt_gang_s01.iff', 'finery', 35, 1, 'Hutt Gang Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_hutt_gang_s02.iff', 'finery', 35, 1, 'Hutt Gang Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_hutt_gang_s03.iff', 'finery', 35, 1, 'Hutt Gang Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s01.iff', 'finery', 35, 1, 'Belted Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s02.iff', 'finery', 35, 1, 'Crested Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s03.iff', 'finery', 35, 1, 'Short Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s04.iff', 'finery', 35, 1, 'Simple Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s05.iff', 'finery', 35, 1, 'Pullover'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s06.iff', 'finery', 35, 1, 'Padded Pullover'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s09.iff', 'finery', 35, 1, 'Cargo Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s10.iff', 'finery', 35, 1, 'Mangy Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s11.iff', 'finery', 35, 1, 'Long Vest'
    UNION ALL SELECT 'object/tangible/wearables/vest/shared_vest_s15.iff', 'finery', 35, 1, 'Decorative Vest'
    UNION ALL SELECT 'object/tangible/painting/shared_painting_bioengineer_orange.iff', 'misc', 60, 0, 'Bio-Engineer Poster'
    UNION ALL SELECT 'object/tangible/painting/shared_painting_double_helix.iff', 'misc', 60, 0, 'Double Helix'
    UNION ALL SELECT 'object/tangible/painting/shared_painting_droid_bright.iff', 'misc', 60, 0, 'Droid in Contrast'
    UNION ALL SELECT 'object/tangible/painting/shared_painting_skyscraper.iff', 'misc', 60, 0, 'Coronet Skyscraper Blueprint'
  ) v INNER JOIN swganh.item_types t ON (t.object_string = v.template);

INSERT IGNORE INTO swganh.attributes (name, internal, attribute_internal_description) VALUES
  ('looted', 1, 'Came from a corpse: the junk dealers buy it'),
  ('contents', 0, 'A loot kit: how many of its parts are in'),
  ('kit_slot_1', 1, 'A looted kit: this part is in'),
  ('kit_slot_2', 1, 'A looted kit: this part is in'),
  ('kit_slot_3', 1, 'A looted kit: this part is in'),
  ('kit_slot_4', 1, 'A looted kit: this part is in'),
  ('kit_slot_5', 1, 'A looted kit: this part is in'),
  ('orange_rug_adhesive', 0, 'A loot kit: this part is in'),
  ('orange_rug_dye', 0, 'A loot kit: this part is in'),
  ('orange_rug_cloth_patches', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_01', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_02', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_03', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_04', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_05', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_06', 0, 'A loot kit: this part is in'),
  ('orange_rug_thread_07', 0, 'A loot kit: this part is in'),
  ('blue_rug_adhesive', 0, 'A loot kit: this part is in'),
  ('blue_rug_dye', 0, 'A loot kit: this part is in'),
  ('blue_rug_cloth_patches', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_01', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_02', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_03', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_04', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_05', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_06', 0, 'A loot kit: this part is in'),
  ('blue_rug_thread_07', 0, 'A loot kit: this part is in'),
  ('sculpture_adhesive', 0, 'A loot kit: this part is in'),
  ('sculpture_goldinlay_01', 0, 'A loot kit: this part is in'),
  ('sculpture_goldinlay_02', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_01', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_02', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_03', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_04', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_05', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_06', 0, 'A loot kit: this part is in'),
  ('sculpture_structure_07', 0, 'A loot kit: this part is in'),
  ('light_table_adhesive', 0, 'A loot kit: this part is in'),
  ('light_table_glasstop_01', 0, 'A loot kit: this part is in'),
  ('light_table_glasstop_02', 0, 'A loot kit: this part is in'),
  ('light_table_structure_01', 0, 'A loot kit: this part is in'),
  ('light_table_structure_02', 0, 'A loot kit: this part is in'),
  ('light_table_structure_03', 0, 'A loot kit: this part is in'),
  ('light_table_structure_04', 0, 'A loot kit: this part is in'),
  ('light_table_structure_05', 0, 'A loot kit: this part is in'),
  ('light_table_structure_06', 0, 'A loot kit: this part is in'),
  ('light_table_structure_07', 0, 'A loot kit: this part is in'),
  ('gong_adhesive', 0, 'A loot kit: this part is in'),
  ('gong_skin_back', 0, 'A loot kit: this part is in'),
  ('gong_skin_front', 0, 'A loot kit: this part is in'),
  ('gong_structure_01', 0, 'A loot kit: this part is in'),
  ('gong_structure_02', 0, 'A loot kit: this part is in'),
  ('gong_structure_03', 0, 'A loot kit: this part is in'),
  ('gong_structure_04', 0, 'A loot kit: this part is in'),
  ('gong_structure_05', 0, 'A loot kit: this part is in'),
  ('gong_structure_06', 0, 'A loot kit: this part is in'),
  ('gong_structure_07', 0, 'A loot kit: this part is in');

-- The loot kits: which part fills which slot (an attribute of the kit), and
-- what a full kit makes (one of its results).
CREATE TABLE IF NOT EXISTS swganh.loot_kit_parts (
  kit_type int(11) unsigned NOT NULL,
  slot varchar(64) NOT NULL,
  part_type int(11) unsigned NOT NULL,
  PRIMARY KEY (kit_type, slot, part_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE IF NOT EXISTS swganh.loot_kit_results (
  kit_type int(11) unsigned NOT NULL,
  result_type int(11) unsigned NOT NULL,
  PRIMARY KEY (kit_type, result_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_adhesive', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_adhesive.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_dye', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_dye.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_cloth_patches', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_patches.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_03', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_03.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_04', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_04.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_05', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_05.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_06', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_06.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), 'orange_rug_thread_07', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_07.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_orange_rug_kit.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_rewards/shared_orange_rug.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_adhesive', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_adhesive.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_dye', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_dye.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_cloth_patches', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_patches.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_03', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_03.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_04', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_04.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_05', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_05.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_06', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_06.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), 'blue_rug_thread_07', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_07.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_blue_rug_kit.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_rewards/shared_blue_rug.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_adhesive', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_adhesive.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_goldinlay_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_goldinlay_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_03', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_03.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_04', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_04.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_05', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_05.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_06', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_06.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), 'sculpture_structure_07', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_07.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_sculpture_kit.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_rewards/shared_collectible_sculpture_s01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_adhesive', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_adhesive.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_glasstop_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_glasstop_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_03', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_03.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_04', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_04.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_05', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_05.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_06', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_06.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), 'light_table_structure_07', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_07.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_light_table_kit.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_rewards/shared_collectible_table.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_adhesive', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_adhesive.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_skin_back', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_back.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_skin_front', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_front.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_01', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_01.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_02', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_02.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_03', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_03.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_04', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_04.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_05', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_05.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_06', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_06.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), 'gong_structure_07', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_07.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/kits/shared_gong_kit.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/collectible/collectible_rewards/shared_gong.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_casing.iff'), 'kit_slot_1', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_backlight.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_casing.iff'), 'kit_slot_2', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_battery.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_casing.iff'), 'kit_slot_3', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_connectors.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_casing.iff'), 'kit_slot_4', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/tool/shared_datapad_broken.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datapad_casing.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_empty_datapad.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_empty_datapad.iff'), 'kit_slot_1', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_empty_datapad.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/tool/shared_usable_datapad.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff'), 'kit_slot_1', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/misc/shared_datadisk_corrupt.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff'), 'kit_slot_2', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_magnetic_burner.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff'), 'kit_slot_3', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_magnetic_reader.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff'), 'kit_slot_4', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_recovery_software.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff'), 'kit_slot_5', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_wiring.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk_repair_kit.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_datadisk.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), 'kit_slot_1', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_paint_cartridge.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), 'kit_slot_2', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_paint_disperser.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), 'kit_slot_3', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_flat_canvas.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), 'kit_slot_4', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/tool/shared_viewscreen_broken_s1.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), 'kit_slot_5', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_reader.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_droid_bright.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_bioengineer_orange.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_double_helix.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_viewscreen_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_skyscraper.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), 'kit_slot_1', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_paint_cartridge.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), 'kit_slot_2', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_paint_disperser.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), 'kit_slot_3', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_flat_canvas.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), 'kit_slot_4', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/tool/shared_viewscreen_broken_s2.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_droid_bright.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_bioengineer_orange.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_double_helix.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_picture_printer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/painting/shared_painting_skyscraper.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_firework_fixer.iff'), 'kit_slot_1', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_firework_casing.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_firework_fixer.iff'), 'kit_slot_2', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_powder_pack.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_firework_fixer.iff'), 'kit_slot_3', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/misc/shared_firework_dud_s1.iff');
INSERT IGNORE INTO swganh.loot_kit_parts SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_firework_fixer.iff'), 'kit_slot_3', (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/misc/shared_firework_dud_s2.iff');
INSERT IGNORE INTO swganh.loot_kit_results SELECT (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/loot/simple_kit/shared_firework_fixer.iff'), (SELECT MIN(id) FROM swganh.item_types WHERE object_string = 'object/tangible/firework/shared_firework_one.iff');

-- An empty kit: every slot, and the count.
INSERT IGNORE INTO swganh.item_family_attribute_defaults
  (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, p.kit_type, a.id, IF(a.internal, '0', 'No'), '', 10, 0
    FROM (SELECT DISTINCT kit_type, slot FROM swganh.loot_kit_parts) p INNER JOIN swganh.attributes a ON (a.name = p.slot);
INSERT IGNORE INTO swganh.item_family_attribute_defaults
  (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 9, p.kit_type, a.id, CONCAT('0/', COUNT(DISTINCT p.slot)), '', 9, 0
    FROM swganh.loot_kit_parts p INNER JOIN swganh.attributes a ON (a.name = 'contents') GROUP BY p.kit_type, a.id;

-- What NPCs drop for them, beside migration 110's junk.
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'kit_parts', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_adhesive.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_dye.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_patches.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_03.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_04.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_05.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_06.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_blue_rug_thread_07.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_adhesive.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_back.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_skin_front.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_03.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_04.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_05.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_06.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_gong_structure_07.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_adhesive.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_glasstop_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_03.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_04.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_05.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_06.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_light_table_structure_07.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_adhesive.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_dye.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_patches.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_03.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_04.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_05.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_06.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_orange_rug_thread_07.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_adhesive.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_goldinlay_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_01.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_02.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_03.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_04.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_05.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_06.iff',
    'object/tangible/loot/collectible/collectible_parts/shared_sculpture_structure_07.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'arms', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/weapon/melee/knife/shared_knife_survival.iff',
    'object/weapon/melee/knife/shared_knife_dagger.iff',
    'object/weapon/melee/knife/shared_knife_vibroblade.iff',
    'object/weapon/melee/sword/shared_sword_01.iff',
    'object/weapon/melee/sword/shared_sword_02.iff',
    'object/weapon/melee/axe/shared_axe_heavy_duty.iff',
    'object/weapon/melee/polearm/shared_lance_staff_wood_s1.iff',
    'object/weapon/melee/polearm/shared_lance_staff_metal.iff',
    'object/weapon/melee/special/shared_vibroknuckler.iff',
    'object/weapon/ranged/pistol/shared_pistol_cdef.iff',
    'object/weapon/ranged/pistol/shared_pistol_d18.iff',
    'object/weapon/ranged/pistol/shared_pistol_dl44.iff',
    'object/weapon/ranged/pistol/shared_pistol_dh17.iff',
    'object/weapon/ranged/carbine/shared_carbine_cdef.iff',
    'object/weapon/ranged/carbine/shared_carbine_dh17.iff',
    'object/weapon/ranged/carbine/shared_carbine_e11.iff',
    'object/weapon/ranged/rifle/shared_rifle_cdef.iff',
    'object/weapon/ranged/rifle/shared_rifle_dlt20.iff',
    'object/weapon/ranged/rifle/shared_rifle_e11.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'finery', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/tangible/wearables/apron/shared_apron_chef_s01.iff',
    'object/tangible/wearables/apron/shared_apron_porcellus.iff',
    'object/tangible/wearables/apron/shared_apron_s01.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s01.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s02.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s03.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s04.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s05.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s06.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s07.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s08.iff',
    'object/tangible/wearables/bandolier/shared_bandolier_s09.iff',
    'object/tangible/wearables/bandolier/shared_double_bandolier.iff',
    'object/tangible/wearables/bandolier/shared_mercenary_bandolier.iff',
    'object/tangible/wearables/bandolier/shared_multipocket_bandolier.iff',
    'object/tangible/wearables/belt/shared_belt_s01.iff',
    'object/tangible/wearables/belt/shared_belt_s02.iff',
    'object/tangible/wearables/belt/shared_belt_s03.iff',
    'object/tangible/wearables/belt/shared_belt_s04.iff',
    'object/tangible/wearables/belt/shared_belt_s05.iff',
    'object/tangible/wearables/belt/shared_belt_s07.iff',
    'object/tangible/wearables/belt/shared_belt_s09.iff',
    'object/tangible/wearables/belt/shared_belt_s11.iff',
    'object/tangible/wearables/belt/shared_belt_s12.iff',
    'object/tangible/wearables/belt/shared_belt_s13.iff',
    'object/tangible/wearables/belt/shared_belt_s14.iff',
    'object/tangible/wearables/belt/shared_belt_s15.iff',
    'object/tangible/wearables/belt/shared_belt_s16.iff',
    'object/tangible/wearables/belt/shared_belt_s17.iff',
    'object/tangible/wearables/belt/shared_belt_s18.iff',
    'object/tangible/wearables/belt/shared_belt_s19.iff',
    'object/tangible/wearables/belt/shared_belt_s20.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_atat.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_bwing.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s01.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s06.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s07.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s08.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s12.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s13.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s14.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s15.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_s16.iff',
    'object/tangible/wearables/bodysuit/shared_bodysuit_sarlacc_coverall.iff',
    'object/tangible/wearables/boots/shared_boots_s03.iff',
    'object/tangible/wearables/boots/shared_boots_s04.iff',
    'object/tangible/wearables/boots/shared_boots_s05.iff',
    'object/tangible/wearables/boots/shared_boots_s12.iff',
    'object/tangible/wearables/boots/shared_boots_s14.iff',
    'object/tangible/wearables/boots/shared_boots_s15.iff',
    'object/tangible/wearables/boots/shared_boots_s19.iff',
    'object/tangible/wearables/boots/shared_boots_s21.iff',
    'object/tangible/wearables/boots/shared_boots_s22.iff',
    'object/tangible/wearables/boots/shared_boots_s34.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_l.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_r.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s02_l.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s02_r.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s03_l.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s03_r.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s04_l.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s04_r.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s05_l.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s05_r.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s06_l.iff',
    'object/tangible/wearables/bracelet/shared_bracelet_s06_r.iff',
    'object/tangible/wearables/dress/shared_dress_s05.iff',
    'object/tangible/wearables/dress/shared_dress_s06.iff',
    'object/tangible/wearables/dress/shared_dress_s07.iff',
    'object/tangible/wearables/dress/shared_dress_s08.iff',
    'object/tangible/wearables/dress/shared_dress_s09.iff',
    'object/tangible/wearables/dress/shared_dress_s10.iff',
    'object/tangible/wearables/dress/shared_dress_s11.iff',
    'object/tangible/wearables/dress/shared_dress_s12.iff',
    'object/tangible/wearables/dress/shared_dress_s13.iff',
    'object/tangible/wearables/dress/shared_dress_s14.iff',
    'object/tangible/wearables/dress/shared_dress_s15.iff',
    'object/tangible/wearables/dress/shared_dress_s16.iff',
    'object/tangible/wearables/dress/shared_dress_s18.iff',
    'object/tangible/wearables/dress/shared_dress_s19.iff',
    'object/tangible/wearables/dress/shared_dress_s23.iff',
    'object/tangible/wearables/dress/shared_dress_s26.iff',
    'object/tangible/wearables/dress/shared_dress_s27.iff',
    'object/tangible/wearables/dress/shared_dress_s29.iff',
    'object/tangible/wearables/dress/shared_dress_s30.iff',
    'object/tangible/wearables/dress/shared_dress_s31.iff',
    'object/tangible/wearables/dress/shared_dress_s32.iff',
    'object/tangible/wearables/dress/shared_dress_s33.iff',
    'object/tangible/wearables/dress/shared_dress_s34.iff',
    'object/tangible/wearables/dress/shared_dress_s35.iff',
    'object/tangible/wearables/earring/shared_earring_s01.iff',
    'object/tangible/wearables/earring/shared_earring_s02.iff',
    'object/tangible/wearables/earring/shared_earring_s03.iff',
    'object/tangible/wearables/earring/shared_earring_s04.iff',
    'object/tangible/wearables/gloves/shared_gloves_s02.iff',
    'object/tangible/wearables/gloves/shared_gloves_s03.iff',
    'object/tangible/wearables/gloves/shared_gloves_s06.iff',
    'object/tangible/wearables/gloves/shared_gloves_s07.iff',
    'object/tangible/wearables/gloves/shared_gloves_s10.iff',
    'object/tangible/wearables/gloves/shared_gloves_s11.iff',
    'object/tangible/wearables/gloves/shared_gloves_s12.iff',
    'object/tangible/wearables/gloves/shared_gloves_s13.iff',
    'object/tangible/wearables/gloves/shared_gloves_s14.iff',
    'object/tangible/wearables/goggles/shared_goggles_s01.iff',
    'object/tangible/wearables/goggles/shared_goggles_s02.iff',
    'object/tangible/wearables/goggles/shared_goggles_s03.iff',
    'object/tangible/wearables/goggles/shared_goggles_s04.iff',
    'object/tangible/wearables/goggles/shared_goggles_s05.iff',
    'object/tangible/wearables/goggles/shared_goggles_s06.iff',
    'object/tangible/wearables/goggles/shared_rebreather.iff',
    'object/tangible/wearables/hat/shared_hat_chef_s01.iff',
    'object/tangible/wearables/hat/shared_hat_chef_s02.iff',
    'object/tangible/wearables/hat/shared_hat_imp_s01.iff',
    'object/tangible/wearables/hat/shared_hat_s02.iff',
    'object/tangible/wearables/hat/shared_hat_s04.iff',
    'object/tangible/wearables/hat/shared_hat_s10.iff',
    'object/tangible/wearables/hat/shared_hat_s12.iff',
    'object/tangible/wearables/hat/shared_hat_s13.iff',
    'object/tangible/wearables/hat/shared_hat_s14.iff',
    'object/tangible/wearables/hat/shared_hat_twilek_s01.iff',
    'object/tangible/wearables/hat/shared_hat_twilek_s02.iff',
    'object/tangible/wearables/hat/shared_hat_twilek_s03.iff',
    'object/tangible/wearables/hat/shared_hat_twilek_s04.iff',
    'object/tangible/wearables/hat/shared_hat_twilek_s05.iff',
    'object/tangible/wearables/jacket/shared_jacket_ace_imperial.iff',
    'object/tangible/wearables/jacket/shared_jacket_ace_privateer.iff',
    'object/tangible/wearables/jacket/shared_jacket_ace_rebel.iff',
    'object/tangible/wearables/jacket/shared_jacket_s02.iff',
    'object/tangible/wearables/jacket/shared_jacket_s03.iff',
    'object/tangible/wearables/jacket/shared_jacket_s05.iff',
    'object/tangible/wearables/jacket/shared_jacket_s06.iff',
    'object/tangible/wearables/jacket/shared_jacket_s07.iff',
    'object/tangible/wearables/jacket/shared_jacket_s08.iff',
    'object/tangible/wearables/jacket/shared_jacket_s10.iff',
    'object/tangible/wearables/jacket/shared_jacket_s11.iff',
    'object/tangible/wearables/jacket/shared_jacket_s12.iff',
    'object/tangible/wearables/jacket/shared_jacket_s13.iff',
    'object/tangible/wearables/jacket/shared_jacket_s14.iff',
    'object/tangible/wearables/jacket/shared_jacket_s15.iff',
    'object/tangible/wearables/jacket/shared_jacket_s16.iff',
    'object/tangible/wearables/jacket/shared_jacket_s17.iff',
    'object/tangible/wearables/jacket/shared_jacket_s18.iff',
    'object/tangible/wearables/jacket/shared_jacket_s19.iff',
    'object/tangible/wearables/jacket/shared_jacket_s21.iff',
    'object/tangible/wearables/jacket/shared_jacket_s22.iff',
    'object/tangible/wearables/jacket/shared_jacket_s24.iff',
    'object/tangible/wearables/jacket/shared_jacket_s25.iff',
    'object/tangible/wearables/jacket/shared_jacket_s26.iff',
    'object/tangible/wearables/jacket/shared_jacket_s35.iff',
    'object/tangible/wearables/jacket/shared_jacket_s36.iff',
    'object/tangible/wearables/necklace/shared_necklace_adorned_beads.iff',
    'object/tangible/wearables/necklace/shared_necklace_blue_gadget.iff',
    'object/tangible/wearables/necklace/shared_necklace_brass_charm.iff',
    'object/tangible/wearables/necklace/shared_necklace_bright_bauble.iff',
    'object/tangible/wearables/necklace/shared_necklace_complex_pattern.iff',
    'object/tangible/wearables/necklace/shared_necklace_convoluted_adornment.iff',
    'object/tangible/wearables/necklace/shared_necklace_crushed_brooch.iff',
    'object/tangible/wearables/necklace/shared_necklace_elaborate_necklet.iff',
    'object/tangible/wearables/necklace/shared_necklace_flashy_choker.iff',
    'object/tangible/wearables/necklace/shared_necklace_hologram_locket.iff',
    'object/tangible/wearables/necklace/shared_necklace_ice_pendant.iff',
    'object/tangible/wearables/necklace/shared_necklace_iron_brooch.iff',
    'object/tangible/wearables/necklace/shared_necklace_iron_choker.iff',
    'object/tangible/wearables/necklace/shared_necklace_jeweled_pendant.iff',
    'object/tangible/wearables/necklace/shared_necklace_knickknack.iff',
    'object/tangible/wearables/necklace/shared_necklace_living_chains.iff',
    'object/tangible/wearables/necklace/shared_necklace_magnificent_lavaliere.iff',
    'object/tangible/wearables/necklace/shared_necklace_nyax.iff',
    'object/tangible/wearables/necklace/shared_necklace_opulent_cameo.iff',
    'object/tangible/wearables/necklace/shared_necklace_ornamental_ratchet.iff',
    'object/tangible/wearables/necklace/shared_necklace_pawl_chain.iff',
    'object/tangible/wearables/necklace/shared_necklace_platinum_pin.iff',
    'object/tangible/wearables/necklace/shared_necklace_reebo_charm.iff',
    'object/tangible/wearables/necklace/shared_necklace_rosy_pearl.iff',
    'object/tangible/wearables/necklace/shared_necklace_rusty_beads.iff',
    'object/tangible/wearables/necklace/shared_necklace_s01.iff',
    'object/tangible/wearables/necklace/shared_necklace_s02.iff',
    'object/tangible/wearables/necklace/shared_necklace_s03.iff',
    'object/tangible/wearables/necklace/shared_necklace_s04.iff',
    'object/tangible/wearables/necklace/shared_necklace_s05.iff',
    'object/tangible/wearables/necklace/shared_necklace_s06.iff',
    'object/tangible/wearables/necklace/shared_necklace_s07.iff',
    'object/tangible/wearables/necklace/shared_necklace_s08.iff',
    'object/tangible/wearables/necklace/shared_necklace_s09.iff',
    'object/tangible/wearables/necklace/shared_necklace_s10.iff',
    'object/tangible/wearables/necklace/shared_necklace_s11.iff',
    'object/tangible/wearables/necklace/shared_necklace_s12.iff',
    'object/tangible/wearables/necklace/shared_necklace_sparkling_bijou.iff',
    'object/tangible/wearables/necklace/shared_necklace_wampum.iff',
    'object/tangible/wearables/pants/shared_pants_s01.iff',
    'object/tangible/wearables/pants/shared_pants_s02.iff',
    'object/tangible/wearables/pants/shared_pants_s04.iff',
    'object/tangible/wearables/pants/shared_pants_s05.iff',
    'object/tangible/wearables/pants/shared_pants_s06.iff',
    'object/tangible/wearables/pants/shared_pants_s07.iff',
    'object/tangible/wearables/pants/shared_pants_s08.iff',
    'object/tangible/wearables/pants/shared_pants_s09.iff',
    'object/tangible/wearables/pants/shared_pants_s10.iff',
    'object/tangible/wearables/pants/shared_pants_s11.iff',
    'object/tangible/wearables/pants/shared_pants_s12.iff',
    'object/tangible/wearables/pants/shared_pants_s13.iff',
    'object/tangible/wearables/pants/shared_pants_s14.iff',
    'object/tangible/wearables/pants/shared_pants_s15.iff',
    'object/tangible/wearables/pants/shared_pants_s17.iff',
    'object/tangible/wearables/pants/shared_pants_s18.iff',
    'object/tangible/wearables/pants/shared_pants_s21.iff',
    'object/tangible/wearables/pants/shared_pants_s22.iff',
    'object/tangible/wearables/pants/shared_pants_s24.iff',
    'object/tangible/wearables/pants/shared_pants_s25.iff',
    'object/tangible/wearables/pants/shared_pants_s26.iff',
    'object/tangible/wearables/pants/shared_pants_s27.iff',
    'object/tangible/wearables/pants/shared_pants_s28.iff',
    'object/tangible/wearables/pants/shared_pants_s29.iff',
    'object/tangible/wearables/pants/shared_pants_s30.iff',
    'object/tangible/wearables/pants/shared_pants_s31.iff',
    'object/tangible/wearables/pants/shared_pants_s32.iff',
    'object/tangible/wearables/pants/shared_pants_s33.iff',
    'object/tangible/wearables/ring/shared_ring_s01.iff',
    'object/tangible/wearables/ring/shared_ring_s02.iff',
    'object/tangible/wearables/ring/shared_ring_s03.iff',
    'object/tangible/wearables/ring/shared_ring_s04.iff',
    'object/tangible/wearables/robe/shared_robe_inquisitor.iff',
    'object/tangible/wearables/robe/shared_robe_prefect_talmont.iff',
    'object/tangible/wearables/robe/shared_robe_s01.iff',
    'object/tangible/wearables/robe/shared_robe_s04.iff',
    'object/tangible/wearables/robe/shared_robe_s05.iff',
    'object/tangible/wearables/robe/shared_robe_s05_h1.iff',
    'object/tangible/wearables/robe/shared_robe_s12.iff',
    'object/tangible/wearables/robe/shared_robe_s18.iff',
    'object/tangible/wearables/robe/shared_robe_s27.iff',
    'object/tangible/wearables/shirt/shared_shirt_dera.iff',
    'object/tangible/wearables/shirt/shared_shirt_s03.iff',
    'object/tangible/wearables/shirt/shared_shirt_s03_rebel.iff',
    'object/tangible/wearables/shirt/shared_shirt_s04.iff',
    'object/tangible/wearables/shirt/shared_shirt_s05.iff',
    'object/tangible/wearables/shirt/shared_shirt_s07.iff',
    'object/tangible/wearables/shirt/shared_shirt_s08.iff',
    'object/tangible/wearables/shirt/shared_shirt_s09.iff',
    'object/tangible/wearables/shirt/shared_shirt_s10.iff',
    'object/tangible/wearables/shirt/shared_shirt_s11.iff',
    'object/tangible/wearables/shirt/shared_shirt_s12.iff',
    'object/tangible/wearables/shirt/shared_shirt_s13.iff',
    'object/tangible/wearables/shirt/shared_shirt_s14.iff',
    'object/tangible/wearables/shirt/shared_shirt_s15.iff',
    'object/tangible/wearables/shirt/shared_shirt_s16.iff',
    'object/tangible/wearables/shirt/shared_shirt_s24.iff',
    'object/tangible/wearables/shirt/shared_shirt_s26.iff',
    'object/tangible/wearables/shirt/shared_shirt_s27.iff',
    'object/tangible/wearables/shirt/shared_shirt_s28.iff',
    'object/tangible/wearables/shirt/shared_shirt_s30.iff',
    'object/tangible/wearables/shirt/shared_shirt_s32.iff',
    'object/tangible/wearables/shirt/shared_shirt_s34.iff',
    'object/tangible/wearables/shirt/shared_shirt_s38.iff',
    'object/tangible/wearables/shirt/shared_shirt_s42.iff',
    'object/tangible/wearables/shoes/shared_shoes_s01.iff',
    'object/tangible/wearables/shoes/shared_shoes_s02.iff',
    'object/tangible/wearables/shoes/shared_shoes_s03.iff',
    'object/tangible/wearables/shoes/shared_shoes_s07.iff',
    'object/tangible/wearables/shoes/shared_shoes_s08.iff',
    'object/tangible/wearables/shoes/shared_shoes_s09.iff',
    'object/tangible/wearables/skirt/shared_skirt_s03.iff',
    'object/tangible/wearables/skirt/shared_skirt_s04.iff',
    'object/tangible/wearables/skirt/shared_skirt_s05.iff',
    'object/tangible/wearables/skirt/shared_skirt_s06.iff',
    'object/tangible/wearables/skirt/shared_skirt_s07.iff',
    'object/tangible/wearables/skirt/shared_skirt_s08.iff',
    'object/tangible/wearables/skirt/shared_skirt_s09.iff',
    'object/tangible/wearables/skirt/shared_skirt_s10.iff',
    'object/tangible/wearables/skirt/shared_skirt_s11.iff',
    'object/tangible/wearables/skirt/shared_skirt_s12.iff',
    'object/tangible/wearables/skirt/shared_skirt_s13.iff',
    'object/tangible/wearables/skirt/shared_skirt_s14.iff',
    'object/tangible/wearables/vest/shared_vest_hutt_gang_s01.iff',
    'object/tangible/wearables/vest/shared_vest_hutt_gang_s02.iff',
    'object/tangible/wearables/vest/shared_vest_hutt_gang_s03.iff',
    'object/tangible/wearables/vest/shared_vest_s01.iff',
    'object/tangible/wearables/vest/shared_vest_s02.iff',
    'object/tangible/wearables/vest/shared_vest_s03.iff',
    'object/tangible/wearables/vest/shared_vest_s04.iff',
    'object/tangible/wearables/vest/shared_vest_s05.iff',
    'object/tangible/wearables/vest/shared_vest_s06.iff',
    'object/tangible/wearables/vest/shared_vest_s09.iff',
    'object/tangible/wearables/vest/shared_vest_s10.iff',
    'object/tangible/wearables/vest/shared_vest_s11.iff',
    'object/tangible/wearables/vest/shared_vest_s15.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'armor', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bicep_l.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bicep_r.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_boots.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bracer_l.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_bracer_r.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_chest_plate.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_gloves.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_helmet.iff',
    'object/tangible/wearables/armor/bone/shared_armor_bone_s01_leggings.iff',
    'object/tangible/wearables/armor/bone/shared_armor_smc_s01_bicep_l.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_belt.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bicep_l.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bicep_r.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_boots.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bracer_l.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_bracer_r.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_chest_plate.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_gloves.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_helmet.iff',
    'object/tangible/wearables/armor/padded/shared_armor_padded_s01_leggings.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'corsec', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/tangible/loot/misc/shared_corsec_id_badge.iff',
    'object/weapon/ranged/pistol/shared_pistol_cdef_corsec.iff',
    'object/weapon/ranged/pistol/shared_pistol_scout_blaster_corsec.iff',
    'object/weapon/ranged/carbine/shared_carbine_cdef_corsec.iff',
    'object/tangible/wearables/boots/shared_boots_corsec.iff',
    'object/tangible/wearables/gloves/shared_gloves_corsec.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'jedi', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/tangible/loot/misc/shared_artifact_rare_s01.iff',
    'object/tangible/loot/misc/shared_holocron_splinters_sith_s01.iff',
    'object/tangible/loot/misc/shared_medallion_dark_jedi_s01.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
INSERT IGNORE INTO swganh.loot_pool_items (pool, item_type_id, item_family, weight)
  SELECT 'jawa', t.id, (SELECT d.family_id FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id LIMIT 1), 1
    FROM swganh.item_types t WHERE t.object_string IN (
    'object/weapon/ranged/rifle/shared_rifle_jawa_ion.iff')
    AND EXISTS (SELECT 1 FROM swganh.item_family_attribute_defaults d WHERE d.item_type_id = t.id);
DELETE FROM swganh.loot_rules WHERE pool IN ('kit_parts', 'arms', 'finery', 'armor', 'corsec', 'jedi');
INSERT INTO swganh.loot_rules (pool, npc_match, chance_first, chance_more, max_items) VALUES
  ('kit_parts', 'humanoid', 0.05, 0, 1),
  ('arms', 'humanoid', 0.05, 0, 1),
  ('finery', 'humanoid', 0.05, 0, 1),
  ('armor', 'humanoid', 0.02, 0, 1),
  ('corsec', 'corsec%', 0.20, 0, 1),
  ('jedi', 'force_%', 0.15, 0, 1),
  ('jedi', 'dark_side%', 0.20, 0, 1),
  ('jedi', 'dantari%', 0.05, 0, 1);

INSERT IGNORE INTO swganh.conversation_event_types (id, description) VALUES
  (30, 'junk dealer: sell'),
  (31, 'junk dealer: the orange rug kit'),
  (32, 'junk dealer: the blue rug kit'),
  (33, 'junk dealer: the sculpture kit'),
  (34, 'junk dealer: the light table kit'),
  (35, 'junk dealer: the gong kit');

INSERT IGNORE INTO swganh.conversations (id, description) VALUES
  (110, 'junk dealer: generic'),
  (111, 'junk dealer: arms'),
  (112, 'junk dealer: finery'),
  (113, 'junk dealer: nado'),
  (114, 'junk dealer: sneg'),
  (115, 'junk dealer: ollobo'),
  (116, 'junk dealer: nathan'),
  (117, 'junk dealer: quich'),
  (118, 'junk dealer: reggi'),
  (119, 'junk dealer: sheani'),
  (120, 'junk dealer: lila'),
  (121, 'junk dealer: malik'),
  (122, 'junk dealer: dender_theed'),
  (123, 'junk dealer: dender_rori');

INSERT IGNORE INTO swganh.conversation_options (id, customText, stf_file, stf_variable, event, pageLink) VALUES
  (3001, NULL, 'conversation/junk_dealer_generic', 's_54fab04f', 30, 2),
  (3002, NULL, 'conversation/junk_dealer_generic', 's_3aa18b2d', 0, 4),
  (3003, NULL, 'conversation/junk_dealer_generic', 's_cd7a3f41', 0, 3),
  (3004, NULL, 'conversation/junk_dealer_generic', 's_6d53d062', 0, 5),
  (3005, NULL, 'conversation/junk_dealer_generic', 's_e1a103e5', 0, 7),
  (3006, NULL, 'conversation/junk_dealer_generic', 's_b60b73f8', 0, 12),
  (3007, NULL, 'conversation/junk_dealer_generic', 's_324b9b0f', 0, 6),
  (3008, NULL, 'conversation/junk_dealer_generic', 's_e1a103e5', 0, 7),
  (3009, NULL, 'conversation/junk_dealer_generic', 's_b60b73f8', 0, 12),
  (3010, NULL, 'conversation/junk_dealer_generic', 's_e1a103e5', 0, 7),
  (3011, NULL, 'conversation/junk_dealer_generic', 's_b60b73f8', 0, 12),
  (3012, NULL, 'conversation/junk_dealer_generic', 's_d347bee3', 0, 8),
  (3013, NULL, 'conversation/junk_dealer_generic', 's_b60b73f8', 0, 12),
  (3014, NULL, 'conversation/junk_dealer_generic', 's_ee977dee', 31, 9),
  (3015, NULL, 'conversation/junk_dealer_generic', 's_8f39769', 32, 9),
  (3016, NULL, 'conversation/junk_dealer_generic', 's_87c5851b', 33, 9),
  (3017, NULL, 'conversation/junk_dealer_generic', 's_9ede4b84', 34, 9),
  (3018, NULL, 'conversation/junk_dealer_generic', 's_fe657cdd', 35, 9),
  (3019, NULL, 'conversation/junk_dealer_generic', 's_b60b73f8', 0, 12),
  (3020, NULL, 'conversation/junk_dealer_arms', 's_c86eba88', 30, 2),
  (3021, NULL, 'conversation/junk_dealer_arms', 's_370a03c', 0, 3),
  (3022, NULL, 'conversation/junk_dealer_finery', 's_c86eba88', 30, 2),
  (3023, NULL, 'conversation/junk_dealer_finery', 's_370a03c', 0, 3),
  (3024, NULL, 'conversation/junk_nado_wattos', 's_a5d02a3c', 30, 2),
  (3025, NULL, 'conversation/junk_nado_wattos', 's_d94d5d64', 0, 3),
  (3026, NULL, 'conversation/junk_nado_wattos', 's_50c8b3e1', 0, 4),
  (3027, NULL, 'conversation/junk_nado_wattos', 's_a5d02a3c', 30, 2),
  (3028, NULL, 'conversation/junk_nado_wattos', 's_90b63763', 0, 5),
  (3029, NULL, 'conversation/junk_sneg_valarian', 's_f0f3bea2', 0, 2),
  (3030, NULL, 'conversation/junk_sneg_valarian', 's_50c8b3e1', 0, 6),
  (3031, NULL, 'conversation/junk_sneg_valarian', 's_94fa366f', 30, 5),
  (3032, NULL, 'conversation/junk_sneg_valarian', 's_14b517b1', 0, 3),
  (3033, NULL, 'conversation/junk_sneg_valarian', 's_b4cc3fb7', 0, 7),
  (3034, NULL, 'conversation/junk_sneg_valarian', 's_94fa366f', 30, 5),
  (3035, NULL, 'conversation/junk_sneg_valarian', 's_50b9f32f', 0, 4),
  (3036, NULL, 'conversation/junk_sneg_valarian', 's_b4cc3fb7', 0, 7),
  (3037, NULL, 'conversation/junk_sneg_valarian', 's_94fa366f', 30, 5),
  (3038, NULL, 'conversation/junk_sneg_valarian', 's_b4cc3fb7', 0, 7),
  (3039, NULL, 'conversation/junk_ollobo_jabbas', 's_6ee477c3', 0, 2),
  (3040, NULL, 'conversation/junk_ollobo_jabbas', 's_aadc214b', 0, 4),
  (3041, NULL, 'conversation/junk_ollobo_jabbas', 's_e2ee167d', 30, 3),
  (3042, NULL, 'conversation/junk_ollobo_jabbas', 's_b85badf5', 0, 5),
  (3043, NULL, 'conversation/junk_nathan_taike', 's_c20cb2b0', 0, 2),
  (3044, NULL, 'conversation/junk_nathan_taike', 's_5b767310', 0, 6),
  (3045, NULL, 'conversation/junk_nathan_taike', 's_e022ccee', 0, 3),
  (3046, NULL, 'conversation/junk_nathan_taike', 's_b47d6575', 0, 7),
  (3047, NULL, 'conversation/junk_nathan_taike', 's_34475b33', 0, 4),
  (3048, NULL, 'conversation/junk_nathan_taike', 's_e613f19', 0, 8),
  (3049, NULL, 'conversation/junk_nathan_taike', 's_ecf19442', 30, 5),
  (3050, NULL, 'conversation/junk_nathan_taike', 's_69567be7', 0, 9),
  (3051, NULL, 'conversation/junk_quich_dantooine', 's_2313ac9e', 0, 2),
  (3052, NULL, 'conversation/junk_quich_dantooine', 's_953d967f', 0, 5),
  (3053, NULL, 'conversation/junk_quich_dantooine', 's_f2e88b32', 0, 3),
  (3054, NULL, 'conversation/junk_quich_dantooine', 's_fbe44b83', 0, 6),
  (3055, NULL, 'conversation/junk_quich_dantooine', 's_463bc6c4', 30, 4),
  (3056, NULL, 'conversation/junk_quich_dantooine', 's_6e11f342', 0, 7),
  (3057, NULL, 'conversation/junk_reggi_nym', 's_ef8c7236', 0, 2),
  (3058, NULL, 'conversation/junk_reggi_nym', 's_53d778d8', 0, 4),
  (3059, NULL, 'conversation/junk_reggi_nym', 's_b8e27f3c', 30, 3),
  (3060, NULL, 'conversation/junk_reggi_nym', 's_2e005077', 0, 5),
  (3061, NULL, 'conversation/junk_sheani_lake', 's_45632ab8', 0, 2),
  (3062, NULL, 'conversation/junk_sheani_lake', 's_f6c161d', 0, 4),
  (3063, NULL, 'conversation/junk_sheani_lake', 's_370197a6', 30, 3),
  (3064, NULL, 'conversation/junk_sheani_lake', 's_d264cf44', 0, 5),
  (3065, NULL, 'conversation/junk_lila_borvo', 's_a16cfd3b', 0, 2),
  (3066, NULL, 'conversation/junk_lila_borvo', 's_210d33b4', 0, 4),
  (3067, NULL, 'conversation/junk_lila_borvo', 's_1875d09c', 30, 3),
  (3068, NULL, 'conversation/junk_lila_borvo', 's_e8b03c7c', 0, 5),
  (3069, NULL, 'conversation/junk_malik_vistal', 's_f836463', 0, 2),
  (3070, NULL, 'conversation/junk_malik_vistal', 's_f66e6241', 0, 5),
  (3071, NULL, 'conversation/junk_malik_vistal', 's_b44309e2', 0, 3),
  (3072, NULL, 'conversation/junk_malik_vistal', 's_91196436', 0, 6),
  (3073, NULL, 'conversation/junk_malik_vistal', 's_fc51be40', 30, 4),
  (3074, NULL, 'conversation/junk_malik_vistal', 's_d36db42d', 0, 7),
  (3075, NULL, 'conversation/junk_dender_theed', 's_12400728', 0, 2),
  (3076, NULL, 'conversation/junk_dender_theed', 's_13d756ae', 0, 6),
  (3077, NULL, 'conversation/junk_dender_theed', 's_c9aa99a2', 0, 3),
  (3078, NULL, 'conversation/junk_dender_theed', 's_19e6693b', 0, 7),
  (3079, NULL, 'conversation/junk_dender_theed', 's_6925372f', 0, 4),
  (3080, NULL, 'conversation/junk_dender_theed', 's_e2f6a3b8', 0, 8),
  (3081, NULL, 'conversation/junk_dender_theed', 's_673b632f', 30, 5),
  (3082, NULL, 'conversation/junk_dender_theed', 's_a753e4d6', 0, 9),
  (3083, NULL, 'conversation/junk_dender_rori', 's_12400728', 0, 2),
  (3084, NULL, 'conversation/junk_dender_rori', 's_13d756ae', 0, 6),
  (3085, NULL, 'conversation/junk_dender_rori', 's_c9aa99a2', 0, 3),
  (3086, NULL, 'conversation/junk_dender_rori', 's_19e6693b', 0, 7),
  (3087, NULL, 'conversation/junk_dender_rori', 's_6925372f', 0, 4),
  (3088, NULL, 'conversation/junk_dender_rori', 's_e2f6a3b8', 0, 8),
  (3089, NULL, 'conversation/junk_dender_rori', 's_673b632f', 30, 5),
  (3090, NULL, 'conversation/junk_dender_rori', 's_a753e4d6', 0, 9);

INSERT IGNORE INTO swganh.conversation_option_batches (id, option_id) VALUES
  (3001, 3001),
  (3001, 3002),
  (3001, 3003),
  (3002, 3004),
  (3002, 3005),
  (3002, 3006),
  (3003, 3007),
  (3003, 3008),
  (3003, 3009),
  (3004, 3010),
  (3004, 3011),
  (3005, 3012),
  (3005, 3013),
  (3006, 3014),
  (3006, 3015),
  (3006, 3016),
  (3006, 3017),
  (3006, 3018),
  (3006, 3019),
  (3007, 3020),
  (3007, 3021),
  (3008, 3022),
  (3008, 3023),
  (3009, 3024),
  (3009, 3025),
  (3009, 3026),
  (3010, 3027),
  (3010, 3028),
  (3011, 3029),
  (3011, 3030),
  (3012, 3031),
  (3012, 3032),
  (3012, 3033),
  (3013, 3034),
  (3013, 3035),
  (3013, 3036),
  (3014, 3037),
  (3014, 3038),
  (3015, 3039),
  (3015, 3040),
  (3016, 3041),
  (3016, 3042),
  (3017, 3043),
  (3017, 3044),
  (3018, 3045),
  (3018, 3046),
  (3019, 3047),
  (3019, 3048),
  (3020, 3049),
  (3020, 3050),
  (3021, 3051),
  (3021, 3052),
  (3022, 3053),
  (3022, 3054),
  (3023, 3055),
  (3023, 3056),
  (3024, 3057),
  (3024, 3058),
  (3025, 3059),
  (3025, 3060),
  (3026, 3061),
  (3026, 3062),
  (3027, 3063),
  (3027, 3064),
  (3028, 3065),
  (3028, 3066),
  (3029, 3067),
  (3029, 3068),
  (3030, 3069),
  (3030, 3070),
  (3031, 3071),
  (3031, 3072),
  (3032, 3073),
  (3032, 3074),
  (3033, 3075),
  (3033, 3076),
  (3034, 3077),
  (3034, 3078),
  (3035, 3079),
  (3035, 3080),
  (3036, 3081),
  (3036, 3082),
  (3037, 3083),
  (3037, 3084),
  (3038, 3085),
  (3038, 3086),
  (3039, 3087),
  (3039, 3088),
  (3040, 3089),
  (3040, 3090);

INSERT IGNORE INTO swganh.conversation_pages (conversation_id, page, customText, stfFile, stfVariable, option_batch, animation) VALUES
  (110, 1, '', 'conversation/junk_dealer_generic', 's_bef51e38', 3001, 0),
  (110, 2, '', 'conversation/junk_dealer_generic', 's_84a67771', 0, 0),
  (110, 3, '', 'conversation/junk_dealer_generic', 's_4bd9d15e', 0, 0),
  (110, 4, '', 'conversation/junk_dealer_generic', 's_d9e6b751', 3002, 0),
  (110, 5, '', 'conversation/junk_dealer_generic', 's_e29f48dc', 3003, 0),
  (110, 6, '', 'conversation/junk_dealer_generic', 's_12fe83a6', 3004, 0),
  (110, 7, '', 'conversation/junk_dealer_generic', 's_4d65752', 3005, 0),
  (110, 8, '', 'conversation/junk_dealer_generic', 's_3fc7eb45', 3006, 0),
  (110, 9, '', 'conversation/junk_dealer_generic', 's_14efaaa2', 0, 0),
  (110, 10, '', 'conversation/junk_dealer_generic', 's_5b10c0b9', 0, 0),
  (110, 11, '', 'conversation/junk_dealer_generic', 's_3df21ea0', 0, 0),
  (110, 12, '', 'conversation/junk_dealer_generic', 's_3633b5a5', 0, 0),
  (111, 1, '', 'conversation/junk_dealer_arms', 's_3c06418f', 3007, 0),
  (111, 2, '', 'conversation/junk_dealer_arms', 's_24f30320', 0, 0),
  (111, 3, '', 'conversation/junk_dealer_arms', 's_df5bd64e', 0, 0),
  (112, 1, '', 'conversation/junk_dealer_finery', 's_9666d79a', 3008, 0),
  (112, 2, '', 'conversation/junk_dealer_finery', 's_e8ceb290', 0, 0),
  (112, 3, '', 'conversation/junk_dealer_finery', 's_1eb9feb7', 0, 0),
  (113, 1, '', 'conversation/junk_nado_wattos', 's_fa615166', 3009, 0),
  (113, 2, '', 'conversation/junk_nado_wattos', 's_8441c2ce', 0, 0),
  (113, 3, '', 'conversation/junk_nado_wattos', 's_17e67aee', 3010, 0),
  (113, 4, '', 'conversation/junk_nado_wattos', 's_294d7f51', 0, 0),
  (113, 5, '', 'conversation/junk_nado_wattos', 's_6afe640d', 0, 0),
  (114, 1, '', 'conversation/junk_sneg_valarian', 's_6dbdfc7', 3011, 0),
  (114, 2, '', 'conversation/junk_sneg_valarian', 's_4717ab1e', 3012, 0),
  (114, 3, '', 'conversation/junk_sneg_valarian', 's_7debe28e', 3013, 0),
  (114, 4, '', 'conversation/junk_sneg_valarian', 's_e27c50ad', 3014, 0),
  (114, 5, '', 'conversation/junk_sneg_valarian', 's_63a817cf', 0, 0),
  (114, 6, '', 'conversation/junk_sneg_valarian', 's_f7c66216', 0, 0),
  (114, 7, '', 'conversation/junk_sneg_valarian', 's_a3ad61f1', 0, 0),
  (115, 1, '', 'conversation/junk_ollobo_jabbas', 's_6d35d0e1', 3015, 0),
  (115, 2, '', 'conversation/junk_ollobo_jabbas', 's_472f3294', 3016, 0),
  (115, 3, '', 'conversation/junk_ollobo_jabbas', 's_73b59dd6', 0, 0),
  (115, 4, '', 'conversation/junk_ollobo_jabbas', 's_935bfcd0', 0, 0),
  (115, 5, '', 'conversation/junk_ollobo_jabbas', 's_b950c3eb', 0, 0),
  (116, 1, '', 'conversation/junk_nathan_taike', 's_5ceff11f', 3017, 0),
  (116, 2, '', 'conversation/junk_nathan_taike', 's_47a68e94', 3018, 0),
  (116, 3, '', 'conversation/junk_nathan_taike', 's_aaac386c', 3019, 0),
  (116, 4, '', 'conversation/junk_nathan_taike', 's_3b924e4a', 3020, 0),
  (116, 5, '', 'conversation/junk_nathan_taike', 's_33db8b80', 0, 0),
  (116, 6, '', 'conversation/junk_nathan_taike', 's_808503a8', 0, 0),
  (116, 7, '', 'conversation/junk_nathan_taike', 's_735e3c59', 0, 0),
  (116, 8, '', 'conversation/junk_nathan_taike', 's_eadc8d6e', 0, 0),
  (116, 9, '', 'conversation/junk_nathan_taike', 's_2d363db3', 0, 0),
  (117, 1, '', 'conversation/junk_quich_dantooine', 's_87c4b1c3', 3021, 0),
  (117, 2, '', 'conversation/junk_quich_dantooine', 's_86df00aa', 3022, 0),
  (117, 3, '', 'conversation/junk_quich_dantooine', 's_5bc0c939', 3023, 0),
  (117, 4, '', 'conversation/junk_quich_dantooine', 's_ba5cc7c', 0, 0),
  (117, 5, '', 'conversation/junk_quich_dantooine', 's_35b56f0a', 0, 0),
  (117, 6, '', 'conversation/junk_quich_dantooine', 's_f5349262', 0, 0),
  (117, 7, '', 'conversation/junk_quich_dantooine', 's_413bfd08', 0, 0),
  (118, 1, '', 'conversation/junk_reggi_nym', 's_60d2f507', 3024, 0),
  (118, 2, '', 'conversation/junk_reggi_nym', 's_14e5bdc0', 3025, 0),
  (118, 3, '', 'conversation/junk_reggi_nym', 's_5c453a2f', 0, 0),
  (118, 4, '', 'conversation/junk_reggi_nym', 's_f25d9c2', 0, 0),
  (118, 5, '', 'conversation/junk_reggi_nym', 's_233f3214', 0, 0),
  (119, 1, '', 'conversation/junk_sheani_lake', 's_d3c4bb84', 3026, 0),
  (119, 2, '', 'conversation/junk_sheani_lake', 's_38c64dea', 3027, 0),
  (119, 3, '', 'conversation/junk_sheani_lake', 's_82f469f5', 0, 0),
  (119, 4, '', 'conversation/junk_sheani_lake', 's_57feadd0', 0, 0),
  (119, 5, '', 'conversation/junk_sheani_lake', 's_d4565283', 0, 0),
  (120, 1, '', 'conversation/junk_lila_borvo', 's_ea90afa0', 3028, 0),
  (120, 2, '', 'conversation/junk_lila_borvo', 's_113dbce8', 3029, 0),
  (120, 3, '', 'conversation/junk_lila_borvo', 's_7edb783c', 0, 0),
  (120, 4, '', 'conversation/junk_lila_borvo', 's_98d18f02', 0, 0),
  (120, 5, '', 'conversation/junk_lila_borvo', 's_a83a2e6b', 0, 0),
  (121, 1, '', 'conversation/junk_malik_vistal', 's_769000a5', 3030, 0),
  (121, 2, '', 'conversation/junk_malik_vistal', 's_9251cdb4', 3031, 0),
  (121, 3, '', 'conversation/junk_malik_vistal', 's_18123132', 3032, 0),
  (121, 4, '', 'conversation/junk_malik_vistal', 's_9334c0a0', 0, 0),
  (121, 5, '', 'conversation/junk_malik_vistal', 's_420b90b8', 0, 0),
  (121, 6, '', 'conversation/junk_malik_vistal', 's_af6451b5', 0, 0),
  (121, 7, '', 'conversation/junk_malik_vistal', 's_9c1435e4', 0, 0),
  (122, 1, '', 'conversation/junk_dender_theed', 's_4df1acdf', 3033, 0),
  (122, 2, '', 'conversation/junk_dender_theed', 's_86e582ac', 3034, 0),
  (122, 3, '', 'conversation/junk_dender_theed', 's_7c981db', 3035, 0),
  (122, 4, '', 'conversation/junk_dender_theed', 's_874980ff', 3036, 0),
  (122, 5, '', 'conversation/junk_dender_theed', 's_1e6ae8ff', 0, 0),
  (122, 6, '', 'conversation/junk_dender_theed', 's_ea02ab47', 0, 0),
  (122, 7, '', 'conversation/junk_dender_theed', 's_feb97f59', 0, 0),
  (122, 8, '', 'conversation/junk_dender_theed', 's_159f2a9b', 0, 0),
  (122, 9, '', 'conversation/junk_dender_theed', 's_5e3116dd', 0, 0),
  (123, 1, '', 'conversation/junk_dender_rori', 's_e88820', 3037, 0),
  (123, 2, '', 'conversation/junk_dender_rori', 's_fd11d689', 3038, 0),
  (123, 3, '', 'conversation/junk_dender_rori', 's_42c6dbd2', 3039, 0),
  (123, 4, '', 'conversation/junk_dender_rori', 's_7d842aa5', 3040, 0),
  (123, 5, '', 'conversation/junk_dender_rori', 's_9aa94773', 0, 0),
  (123, 6, '', 'conversation/junk_dender_rori', 's_1ea1fb0f', 0, 0),
  (123, 7, '', 'conversation/junk_dender_rori', 's_cfe66406', 0, 0),
  (123, 8, '', 'conversation/junk_dender_rori', 's_ef66cf46', 0, 0),
  (123, 9, '', 'conversation/junk_dender_rori', 's_b0d63c3a', 0, 0);

-- The dealers, and what each buys (junk_items.buyer).
CREATE TABLE IF NOT EXISTS swganh.junk_dealers (
  npc_id bigint(20) unsigned NOT NULL,
  buys varchar(64) NOT NULL,
  PRIMARY KEY (npc_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO swganh.persistent_npcs (id, parentId, family, type, firstName, lastName, posture, moodId, state, cl, faction, oX, oY, oZ, oW, x, y, z, planet_id, stf_variable_id, stf_file_id, scale) VALUES
  (47513086001, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8292, 0, 0.5590, 3367.86, 308.60, 5466.07, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086003, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.5658, 0, 0.8246, 3209.58, 300.17, 5403.34, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086005, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.4143, 0, 0.9101, 3209.58, 300.17, 5369.96, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086007, 3075358, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7861, 0, 0.6181, -14.56, 1.13, 2.85, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086009, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.9733, 0, 0.2295, 3402.88, 308.00, 5679.10, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086011, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8464, 0, 0.5326, -4970.31, 21.00, -2353.26, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086013, 0, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8957, 0, 0.4446, -5106.51, 21.30, -2367.27, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086015, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8661, 0, 0.4999, -5106.51, 21.30, -2400.65, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086017, 2625364, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.6131, 0, 0.7900, -30.31, -0.89, 18.35, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086019, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.9844, 0, 0.1760, -5208.51, 21.00, -2284.94, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086021, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, 0.5755, 0, 0.8178, -5565.97, 21.60, -2605.79, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086023, 1935442, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7861, 0, 0.6181, -14.56, 1.13, 2.85, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086025, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.4227, 0, 0.9063, -5638.39, 21.00, -2798.75, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086027, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.2861, 0, 0.9582, -3130.41, 31.00, 2973.96, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086029, 2955424, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7867, 0, 0.6173, -14.56, 1.13, 2.85, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086031, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7850, 0, 0.6195, -5664.12, 14.60, -6171.81, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086033, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6195, 0, 0.7850, -5439.78, 23.91, -6225.42, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086037, 2365767, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7864, 0, 0.6177, -14.56, 1.13, 2.85, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086039, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.4378, 0, 0.8991, 6756.79, 315.00, -5779.10, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086041, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.9918, 0, 0.1274, 6840.98, 315.00, -5630.49, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086043, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, -0.9659, 0, 0.2590, -36.29, 28.00, -4371.96, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086045, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.9843, 0, 0.1767, -189.62, 28.00, -4371.06, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086047, 8105505, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7413, 0, 0.6712, -28.90, -0.89, 20.81, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086049, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.4041, 0, 0.9147, -43.84, 28.52, -4611.19, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086051, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.4136, 0, 0.9104, -67.33, 28.52, -4587.48, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086053, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.0220, 0, 0.9998, -118.06, 28.00, -4791.91, 0, 'junk_dealer', 'mob/creature_names', 1),
  (47513086059, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6825, 0, 0.7309, 433.71, 12.53, 5062.13, 4, 'junk_dealer', 'mob/creature_names', 1),
  (47513086061, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.1864, 0, 0.9825, 410.11, 12.53, 5038.53, 4, 'junk_dealer', 'mob/creature_names', 1),
  (47513086063, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.9515, 0, 0.3077, 345.73, 11.87, 5139.45, 4, 'junk_dealer', 'mob/creature_names', 1),
  (47513086065, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, 0.9928, 0, 0.1198, 366.05, 12.02, 5202.72, 4, 'junk_dealer', 'mob/creature_names', 1),
  (47513086067, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6550, 0, 0.7557, -4999.46, 6.00, 4120.26, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086069, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6809, 0, 0.7324, -5147.84, 6.52, 4158.55, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086071, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6876, 0, 0.7261, -5114.57, 6.52, 4161.22, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086073, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6666, 0, 0.7454, -5086.83, 6.00, 4142.32, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086075, 96, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.3995, 0, 0.9167, -5.59, -0.89, -20.42, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086077, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.7882, 0, 0.6154, -5222.78, 6.00, 4217.68, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086079, 1692072, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7858, 0, 0.6185, -14.56, 1.13, 2.85, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086081, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.6888, 0, 0.7249, -5717.50, 6.52, 4159.36, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086083, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7150, 0, 0.6992, -5693.90, 6.52, 4182.96, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086085, 5475486, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.4600, 0, 0.8879, 29.84, 0.60, 53.50, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086087, 0, 12, 'object/mobile/shared_junk_dender.iff', 'Dender', '', 0, 0, 0, 4, 1, 0, 0.7338, 0, 0.6794, -5884.30, 6.00, 4214.30, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086091, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.9996, 0, 0.0271, 4810.44, 4.17, -4663.38, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086093, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.0043, 0, 1.0000, 4802.38, 4.27, -4849.94, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086095, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.0220, 0, 0.9998, 4806.22, 4.27, -4883.10, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086097, 1717532, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7861, 0, 0.6181, -14.56, 1.13, 2.85, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086099, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.7619, 0, 0.6478, 5149.79, -192.00, 6745.73, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086101, 0, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.7976, 0, 0.6032, 5136.80, -192.00, 6746.75, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086103, 1741459, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7867, 0, 0.6173, -14.56, 1.13, 2.85, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086105, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.5678, 0, 0.8231, 5077.32, -191.74, 6726.69, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086107, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.3082, 0, 0.9513, 5077.32, -191.74, 6693.31, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086111, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7684, 0, 0.6400, 1372.26, 13.00, 2705.58, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086113, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7025, 0, 0.7116, 1286.34, 13.00, 2676.88, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086115, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7717, 0, 0.6360, 1242.11, 13.00, 2732.43, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086117, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.8398, 0, 0.5429, 1274.18, 13.00, 2787.07, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086119, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6319, 0, 0.7750, 1775.20, 12.52, 2625.80, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086121, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6076, 0, 0.7942, 1798.80, 12.52, 2602.20, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086123, 1650532, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7864, 0, 0.6177, -14.56, 1.13, 2.85, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086125, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.0000, 0, 1.0000, 5135.46, 346.50, -1514.92, 5, 'junk_dealer', 'mob/creature_names', 1),
  (47513086127, 0, 12, 'object/mobile/shared_junk_dender.iff', 'Dender', '', 0, 0, 0, 4, 1, 0, 0.9198, 0, 0.3924, -5258.01, 80.17, -2213.58, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086129, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.9678, 0, 0.2517, -5187.95, 80.00, -2224.44, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086131, 4615372, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7864, 0, 0.6177, -14.56, 1.13, 2.85, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086133, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.0924, 0, 0.9957, -5098.45, 80.24, -2462.86, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086135, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.0058, 0, 1.0000, -5122.05, 80.24, -2486.46, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086137, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.7707, 0, 0.6372, -4981.81, 80.00, -2318.97, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086139, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8356, 0, 0.5493, -4980.14, 79.96, -2284.88, 6, 'junk_dealer', 'mob/creature_names', 1),
  (47513086141, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.8228, 0, 0.5684, 146.55, 6.00, -2852.00, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086143, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.5474, 0, 0.8369, 183.22, 6.00, -3064.82, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086145, 0, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.5494, 0, 0.8356, 528.20, 6.52, -3001.80, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086147, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6486, 0, 0.7611, 551.80, 6.52, -2978.20, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086149, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.7252, 0, 0.6886, 598.26, 6.00, -2949.30, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086151, 3175374, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7864, 0, 0.6177, -14.56, 1.13, 2.85, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086153, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, -0.6973, 0, 0.7168, 4541.58, 2.00, 5278.09, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086155, 4265404, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7864, 0, 0.6177, -14.56, 1.13, 2.85, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086157, 0, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7643, 0, 0.6448, 4142.20, 2.00, 5313.48, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086159, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.1729, 0, 0.9849, 4262.49, 2.00, 5146.93, 7, 'junk_dealer', 'mob/creature_names', 1),
  (47513086161, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8730, 0, 0.4878, 1464.43, 7.00, 3127.70, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086163, 1153563, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7864, 0, 0.6177, -14.56, 1.13, 2.85, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086165, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.3170, 0, 0.9484, 1282.93, 7.71, 2951.09, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086167, 0, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.3290, 0, 0.9443, 1259.33, 7.71, 2927.49, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086169, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.9833, 0, 0.1820, 1471.19, 7.60, 3325.80, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086171, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.1266, 0, 0.9920, -2978.85, 5.53, 2328.19, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086173, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.3560, 0, 0.9345, -3007.39, 5.53, 2345.50, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086175, 1255991, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7861, 0, 0.6181, -14.56, 1.13, 2.85, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086177, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, -0.9095, 0, 0.4156, -2904.51, 5.00, 2446.50, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086179, 1255997, 12, 'object/mobile/shared_junk_nado.iff', 'Nado', '', 0, 0, 0, 4, 1, 0, -0.9980, 0, 0.0638, 1.72, -0.48, 6.04, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086185, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.7857, 0, 0.6186, 3902.19, 33.00, 2362.52, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086189, 1189636, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7861, 0, 0.6181, -14.56, 1.13, 2.85, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086191, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, 0.5198, 0, 0.8543, 3355.75, 5.00, -4823.58, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086193, 1082887, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.3728, 0, 0.9279, -30.91, -0.52, 6.86, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086195, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.2771, 0, 0.9608, 3497.31, 5.53, -4927.70, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086197, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_aqualish_male_04.iff', '', '', 0, 0, 0, 4, 1, 0, -0.2398, 0, 0.9708, 3500.97, 5.53, -4960.88, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086199, 0, 12, 'object/mobile/shared_dressed_commoner_old_zabrak_female_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.6990, 0, 0.7151, 3271.49, 5.00, -4797.09, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086201, 1028550, 12, 'object/mobile/shared_dressed_commoner_fat_human_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.7861, 0, 0.6181, -14.56, 1.13, 2.85, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086203, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_bothan_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.6541, 0, 0.7564, -1287.79, 12.53, -3655.57, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086205, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.5514, 0, 0.8342, -1259.61, 12.53, -3673.46, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086207, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_human_female_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.4522, 0, 0.8919, -1117.39, 12.00, -3686.64, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086209, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_devaronian_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.3891, 0, 0.9212, -1136.25, 12.00, -3683.56, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086211, 0, 12, 'object/mobile/shared_dressed_commoner_old_human_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, -0.8553, 0, 0.5181, -1026.22, 10.00, -3559.10, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086213, 0, 12, 'object/mobile/shared_dressed_commoner_tatooine_sullustan_male_03.iff', '', '', 0, 0, 0, 4, 1, 0, -0.4266, 0, 0.9044, -5132.78, 75.00, -6585.28, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086215, 0, 12, 'object/mobile/shared_dressed_commoner_naboo_zabrak_male_02.iff', '', '', 0, 0, 0, 4, 1, 0, 0.9044, 0, 0.4266, -5242.27, 75.00, -6495.05, 8, 'junk_dealer', 'mob/creature_names', 1),
  (47513086217, 0, 12, 'object/mobile/shared_dressed_commoner_old_twilek_female_01.iff', '', '', 0, 0, 0, 4, 1, 0, 0.0000, 0, 1.0000, 110.87, 52.00, -5428.79, 8, 'junk_dealer', 'mob/creature_names', 1);

-- The ones the base data has as bystanders.
UPDATE swganh.persistent_npcs SET family = 12 WHERE id IN (47513076479, 47513078573, 47513078781, 47513079323, 47513081407, 47513082029, 47513083191, 47513084397);

INSERT IGNORE INTO swganh.junk_dealers (npc_id, buys) VALUES
  (47513086001, 'misc'),
  (47513086003, 'arms'),
  (47513086005, 'finery'),
  (47513086007, 'misc'),
  (47513086009, 'arms'),
  (47513086011, 'misc'),
  (47513086013, 'arms'),
  (47513086015, 'finery'),
  (47513086017, 'misc'),
  (47513086019, 'arms'),
  (47513086021, 'finery'),
  (47513086023, 'misc'),
  (47513086025, 'arms'),
  (47513086027, 'misc'),
  (47513086029, 'arms'),
  (47513086031, 'misc'),
  (47513086033, 'arms'),
  (47513084397, 'corsec'),
  (47513086037, 'misc'),
  (47513086039, 'arms'),
  (47513086041, 'finery'),
  (47513086043, 'misc'),
  (47513086045, 'arms'),
  (47513086047, 'finery'),
  (47513086049, 'misc'),
  (47513086051, 'arms'),
  (47513086053, 'finery'),
  (47513079323, 'jedi'),
  (47513083191, 'arms'),
  (47513086059, 'misc'),
  (47513086061, 'arms'),
  (47513086063, 'finery'),
  (47513086065, 'misc'),
  (47513086067, 'misc'),
  (47513086069, 'arms'),
  (47513086071, 'finery'),
  (47513086073, 'misc'),
  (47513086075, 'arms'),
  (47513086077, 'finery'),
  (47513086079, 'misc'),
  (47513086081, 'arms'),
  (47513086083, 'finery'),
  (47513086085, 'misc'),
  (47513086087, 'gungan'),
  (47513082029, 'arms'),
  (47513086091, 'misc'),
  (47513086093, 'arms'),
  (47513086095, 'finery'),
  (47513086097, 'misc'),
  (47513086099, 'misc'),
  (47513086101, 'arms'),
  (47513086103, 'finery'),
  (47513086105, 'misc'),
  (47513086107, 'arms'),
  (47513081407, 'finery'),
  (47513086111, 'misc'),
  (47513086113, 'arms'),
  (47513086115, 'finery'),
  (47513086117, 'misc'),
  (47513086119, 'arms'),
  (47513086121, 'finery'),
  (47513086123, 'misc'),
  (47513086125, 'misc'),
  (47513086127, 'gungan'),
  (47513086129, 'misc'),
  (47513086131, 'arms'),
  (47513086133, 'finery'),
  (47513086135, 'misc'),
  (47513086137, 'arms'),
  (47513086139, 'finery'),
  (47513086141, 'misc'),
  (47513086143, 'arms'),
  (47513086145, 'finery'),
  (47513086147, 'misc'),
  (47513086149, 'arms'),
  (47513086151, 'finery'),
  (47513086153, 'misc'),
  (47513086155, 'arms'),
  (47513086157, 'finery'),
  (47513086159, 'misc'),
  (47513086161, 'misc'),
  (47513086163, 'arms'),
  (47513086165, 'finery'),
  (47513086167, 'misc'),
  (47513086169, 'arms'),
  (47513086171, 'misc'),
  (47513086173, 'arms'),
  (47513086175, 'finery'),
  (47513086177, 'misc'),
  (47513086179, 'misc'),
  (47513078781, 'arms,finery'),
  (47513078573, 'jawa'),
  (47513086185, 'misc'),
  (47513076479, 'arms,misc'),
  (47513086189, 'misc'),
  (47513086191, 'arms'),
  (47513086193, 'finery'),
  (47513086195, 'misc'),
  (47513086197, 'arms'),
  (47513086199, 'finery'),
  (47513086201, 'misc'),
  (47513086203, 'arms'),
  (47513086205, 'finery'),
  (47513086207, 'misc'),
  (47513086209, 'arms'),
  (47513086211, 'finery'),
  (47513086213, 'misc'),
  (47513086215, 'arms'),
  (47513086217, 'misc');

INSERT INTO swganh.persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT v.npc_id, a.id, v.talk, 0 FROM (
    SELECT 47513086001 AS npc_id, '110' AS talk
    UNION ALL SELECT 47513086003, '111'
    UNION ALL SELECT 47513086005, '112'
    UNION ALL SELECT 47513086007, '110'
    UNION ALL SELECT 47513086009, '111'
    UNION ALL SELECT 47513086011, '110'
    UNION ALL SELECT 47513086013, '111'
    UNION ALL SELECT 47513086015, '112'
    UNION ALL SELECT 47513086017, '110'
    UNION ALL SELECT 47513086019, '111'
    UNION ALL SELECT 47513086021, '112'
    UNION ALL SELECT 47513086023, '110'
    UNION ALL SELECT 47513086025, '111'
    UNION ALL SELECT 47513086027, '110'
    UNION ALL SELECT 47513086029, '111'
    UNION ALL SELECT 47513086031, '110'
    UNION ALL SELECT 47513086033, '111'
    UNION ALL SELECT 47513084397, '121'
    UNION ALL SELECT 47513086037, '110'
    UNION ALL SELECT 47513086039, '111'
    UNION ALL SELECT 47513086041, '112'
    UNION ALL SELECT 47513086043, '110'
    UNION ALL SELECT 47513086045, '111'
    UNION ALL SELECT 47513086047, '112'
    UNION ALL SELECT 47513086049, '110'
    UNION ALL SELECT 47513086051, '111'
    UNION ALL SELECT 47513086053, '112'
    UNION ALL SELECT 47513079323, '117'
    UNION ALL SELECT 47513083191, '118'
    UNION ALL SELECT 47513086059, '110'
    UNION ALL SELECT 47513086061, '111'
    UNION ALL SELECT 47513086063, '112'
    UNION ALL SELECT 47513086065, '110'
    UNION ALL SELECT 47513086067, '110'
    UNION ALL SELECT 47513086069, '111'
    UNION ALL SELECT 47513086071, '112'
    UNION ALL SELECT 47513086073, '110'
    UNION ALL SELECT 47513086075, '111'
    UNION ALL SELECT 47513086077, '112'
    UNION ALL SELECT 47513086079, '110'
    UNION ALL SELECT 47513086081, '111'
    UNION ALL SELECT 47513086083, '112'
    UNION ALL SELECT 47513086085, '110'
    UNION ALL SELECT 47513086087, '122'
    UNION ALL SELECT 47513082029, '120'
    UNION ALL SELECT 47513086091, '110'
    UNION ALL SELECT 47513086093, '111'
    UNION ALL SELECT 47513086095, '112'
    UNION ALL SELECT 47513086097, '110'
    UNION ALL SELECT 47513086099, '110'
    UNION ALL SELECT 47513086101, '111'
    UNION ALL SELECT 47513086103, '112'
    UNION ALL SELECT 47513086105, '110'
    UNION ALL SELECT 47513086107, '111'
    UNION ALL SELECT 47513081407, '119'
    UNION ALL SELECT 47513086111, '110'
    UNION ALL SELECT 47513086113, '111'
    UNION ALL SELECT 47513086115, '112'
    UNION ALL SELECT 47513086117, '110'
    UNION ALL SELECT 47513086119, '111'
    UNION ALL SELECT 47513086121, '112'
    UNION ALL SELECT 47513086123, '110'
    UNION ALL SELECT 47513086125, '110'
    UNION ALL SELECT 47513086127, '123'
    UNION ALL SELECT 47513086129, '110'
    UNION ALL SELECT 47513086131, '111'
    UNION ALL SELECT 47513086133, '112'
    UNION ALL SELECT 47513086135, '110'
    UNION ALL SELECT 47513086137, '111'
    UNION ALL SELECT 47513086139, '112'
    UNION ALL SELECT 47513086141, '110'
    UNION ALL SELECT 47513086143, '111'
    UNION ALL SELECT 47513086145, '112'
    UNION ALL SELECT 47513086147, '110'
    UNION ALL SELECT 47513086149, '111'
    UNION ALL SELECT 47513086151, '112'
    UNION ALL SELECT 47513086153, '110'
    UNION ALL SELECT 47513086155, '111'
    UNION ALL SELECT 47513086157, '112'
    UNION ALL SELECT 47513086159, '110'
    UNION ALL SELECT 47513086161, '110'
    UNION ALL SELECT 47513086163, '111'
    UNION ALL SELECT 47513086165, '112'
    UNION ALL SELECT 47513086167, '110'
    UNION ALL SELECT 47513086169, '111'
    UNION ALL SELECT 47513086171, '110'
    UNION ALL SELECT 47513086173, '111'
    UNION ALL SELECT 47513086175, '112'
    UNION ALL SELECT 47513086177, '110'
    UNION ALL SELECT 47513086179, '113'
    UNION ALL SELECT 47513078781, '115'
    UNION ALL SELECT 47513078573, '116'
    UNION ALL SELECT 47513086185, '110'
    UNION ALL SELECT 47513076479, '114'
    UNION ALL SELECT 47513086189, '110'
    UNION ALL SELECT 47513086191, '111'
    UNION ALL SELECT 47513086193, '112'
    UNION ALL SELECT 47513086195, '110'
    UNION ALL SELECT 47513086197, '111'
    UNION ALL SELECT 47513086199, '112'
    UNION ALL SELECT 47513086201, '110'
    UNION ALL SELECT 47513086203, '111'
    UNION ALL SELECT 47513086205, '112'
    UNION ALL SELECT 47513086207, '110'
    UNION ALL SELECT 47513086209, '111'
    UNION ALL SELECT 47513086211, '112'
    UNION ALL SELECT 47513086213, '110'
    UNION ALL SELECT 47513086215, '111'
    UNION ALL SELECT 47513086217, '110'
  ) v INNER JOIN swganh.attributes a ON (a.name = 'base_conversation')
  ON DUPLICATE KEY UPDATE value = VALUES(value);

-- The planet map lists all but the named ones (the wiki); the base data's list
-- had some of them twice or misplaced.
DELETE FROM swganh.planetmap WHERE category_id = 45;
INSERT INTO swganh.planetmap (category_id, planet_id, x, y, z, icon, name) VALUES
  (45, 0, 3367.86, 0, 5466.07, 0, 'Junk Dealer'),
  (45, 0, 3209.58, 0, 5403.34, 0, 'Junk Dealer'),
  (45, 0, 3209.58, 0, 5369.96, 0, 'Junk Dealer'),
  (45, 0, 3202.10, 0, 5230.93, 0, 'Junk Dealer'),
  (45, 0, 3402.88, 0, 5679.10, 0, 'Junk Dealer'),
  (45, 0, -4970.31, 0, -2353.26, 0, 'Junk Dealer'),
  (45, 0, -5106.51, 0, -2367.27, 0, 'Junk Dealer'),
  (45, 0, -5106.51, 0, -2400.65, 0, 'Junk Dealer'),
  (45, 0, -5250.44, 0, -2505.89, 0, 'Junk Dealer'),
  (45, 0, -5208.51, 0, -2284.94, 0, 'Junk Dealer'),
  (45, 0, -5565.97, 0, -2605.79, 0, 'Junk Dealer'),
  (45, 0, -5477.76, 0, -2739.27, 0, 'Junk Dealer'),
  (45, 0, -5638.39, 0, -2798.75, 0, 'Junk Dealer'),
  (45, 0, -3130.41, 0, 2973.96, 0, 'Junk Dealer'),
  (45, 0, -3396.74, 0, 3380.16, 0, 'Junk Dealer'),
  (45, 0, -5664.12, 0, -6171.81, 0, 'Junk Dealer'),
  (45, 0, -5439.78, 0, -6225.42, 0, 'Junk Dealer'),
  (45, 0, 6868.81, 0, -5798.24, 0, 'Junk Dealer'),
  (45, 0, 6756.79, 0, -5779.10, 0, 'Junk Dealer'),
  (45, 0, 6840.98, 0, -5630.49, 0, 'Junk Dealer'),
  (45, 0, -36.29, 0, -4371.96, 0, 'Junk Dealer'),
  (45, 0, -189.62, 0, -4371.06, 0, 'Junk Dealer'),
  (45, 0, -321.72, 0, -4465.60, 0, 'Junk Dealer'),
  (45, 0, -43.84, 0, -4611.19, 0, 'Junk Dealer'),
  (45, 0, -67.33, 0, -4587.48, 0, 'Junk Dealer'),
  (45, 0, -118.06, 0, -4791.91, 0, 'Junk Dealer'),
  (45, 4, 433.71, 0, 5062.13, 0, 'Junk Dealer'),
  (45, 4, 410.11, 0, 5038.53, 0, 'Junk Dealer'),
  (45, 4, 345.73, 0, 5139.45, 0, 'Junk Dealer'),
  (45, 4, 366.05, 0, 5202.72, 0, 'Junk Dealer'),
  (45, 5, -4999.46, 0, 4120.26, 0, 'Junk Dealer'),
  (45, 5, -5147.84, 0, 4158.55, 0, 'Junk Dealer'),
  (45, 5, -5114.57, 0, 4161.22, 0, 'Junk Dealer'),
  (45, 5, -5086.83, 0, 4142.32, 0, 'Junk Dealer'),
  (45, 5, -5177.46, 0, 4240.93, 0, 'Junk Dealer'),
  (45, 5, -5222.78, 0, 4217.68, 0, 'Junk Dealer'),
  (45, 5, -5471.31, 0, 4105.43, 0, 'Junk Dealer'),
  (45, 5, -5717.50, 0, 4159.36, 0, 'Junk Dealer'),
  (45, 5, -5693.90, 0, 4182.96, 0, 'Junk Dealer'),
  (45, 5, -5762.59, 0, 4234.66, 0, 'Junk Dealer'),
  (45, 5, 4810.44, 0, -4663.38, 0, 'Junk Dealer'),
  (45, 5, 4802.38, 0, -4849.94, 0, 'Junk Dealer'),
  (45, 5, 4806.22, 0, -4883.10, 0, 'Junk Dealer'),
  (45, 5, 4707.37, 0, -4981.64, 0, 'Junk Dealer'),
  (45, 5, 5149.79, 0, 6745.73, 0, 'Junk Dealer'),
  (45, 5, 5136.80, 0, 6746.75, 0, 'Junk Dealer'),
  (45, 5, 5112.02, 0, 6784.28, 0, 'Junk Dealer'),
  (45, 5, 5077.32, 0, 6726.69, 0, 'Junk Dealer'),
  (45, 5, 5077.32, 0, 6693.31, 0, 'Junk Dealer'),
  (45, 5, 1372.26, 0, 2705.58, 0, 'Junk Dealer'),
  (45, 5, 1286.34, 0, 2676.88, 0, 'Junk Dealer'),
  (45, 5, 1242.11, 0, 2732.43, 0, 'Junk Dealer'),
  (45, 5, 1274.18, 0, 2787.07, 0, 'Junk Dealer'),
  (45, 5, 1775.20, 0, 2625.80, 0, 'Junk Dealer'),
  (45, 5, 1798.80, 0, 2602.20, 0, 'Junk Dealer'),
  (45, 5, 1838.85, 0, 2628.56, 0, 'Junk Dealer'),
  (45, 5, 5135.46, 0, -1514.92, 0, 'Junk Dealer'),
  (45, 6, -5187.95, 0, -2224.44, 0, 'Junk Dealer'),
  (45, 6, -5214.56, 0, -2427.15, 0, 'Junk Dealer'),
  (45, 6, -5098.45, 0, -2462.86, 0, 'Junk Dealer'),
  (45, 6, -5122.05, 0, -2486.46, 0, 'Junk Dealer'),
  (45, 6, -4981.81, 0, -2318.97, 0, 'Junk Dealer'),
  (45, 6, -4980.14, 0, -2284.88, 0, 'Junk Dealer'),
  (45, 7, 146.55, 0, -2852.00, 0, 'Junk Dealer'),
  (45, 7, 183.22, 0, -3064.82, 0, 'Junk Dealer'),
  (45, 7, 528.20, 0, -3001.80, 0, 'Junk Dealer'),
  (45, 7, 551.80, 0, -2978.20, 0, 'Junk Dealer'),
  (45, 7, 598.26, 0, -2949.30, 0, 'Junk Dealer'),
  (45, 7, 554.56, 0, -2902.85, 0, 'Junk Dealer'),
  (45, 7, 4541.58, 0, 5278.09, 0, 'Junk Dealer'),
  (45, 7, 4302.89, 0, 5399.23, 0, 'Junk Dealer'),
  (45, 7, 4142.20, 0, 5313.48, 0, 'Junk Dealer'),
  (45, 7, 4262.49, 0, 5146.93, 0, 'Junk Dealer'),
  (45, 8, 1464.43, 0, 3127.70, 0, 'Junk Dealer'),
  (45, 8, 1391.78, 0, 3027.95, 0, 'Junk Dealer'),
  (45, 8, 1282.93, 0, 2951.09, 0, 'Junk Dealer'),
  (45, 8, 1259.33, 0, 2927.49, 0, 'Junk Dealer'),
  (45, 8, 1471.19, 0, 3325.80, 0, 'Junk Dealer'),
  (45, 8, -2978.85, 0, 2328.19, 0, 'Junk Dealer'),
  (45, 8, -3007.39, 0, 2345.50, 0, 'Junk Dealer'),
  (45, 8, -3015.16, 0, 2437.90, 0, 'Junk Dealer'),
  (45, 8, -2904.51, 0, 2446.50, 0, 'Junk Dealer'),
  (45, 8, 3902.19, 0, 2362.52, 0, 'Junk Dealer'),
  (45, 8, 3476.34, 0, -4664.77, 0, 'Junk Dealer'),
  (45, 8, 3355.75, 0, -4823.58, 0, 'Junk Dealer'),
  (45, 8, 3412.25, 0, -4793.66, 0, 'Junk Dealer'),
  (45, 8, 3497.31, 0, -4927.70, 0, 'Junk Dealer'),
  (45, 8, 3500.97, 0, -4960.88, 0, 'Junk Dealer'),
  (45, 8, 3271.49, 0, -4797.09, 0, 'Junk Dealer'),
  (45, 8, -1259.02, 0, -3581.66, 0, 'Junk Dealer'),
  (45, 8, -1287.79, 0, -3655.57, 0, 'Junk Dealer'),
  (45, 8, -1259.61, 0, -3673.46, 0, 'Junk Dealer'),
  (45, 8, -1117.39, 0, -3686.64, 0, 'Junk Dealer'),
  (45, 8, -1136.25, 0, -3683.56, 0, 'Junk Dealer'),
  (45, 8, -1026.22, 0, -3559.10, 0, 'Junk Dealer'),
  (45, 8, -5132.78, 0, -6585.28, 0, 'Junk Dealer'),
  (45, 8, -5242.27, 0, -6495.05, 0, 'Junk Dealer'),
  (45, 8, 110.87, 0, -5428.79, 0, 'Junk Dealer');

SET FOREIGN_KEY_CHECKS = 1;
