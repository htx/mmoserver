-- Colours for crafted armor (KNOWN_ISSUES #171), and up to four of them on a thing.
--
-- The parts of a piece that can be coloured, how many colours the palette of each has and which one it has by itself are
-- the client's: the pieces' templates, customization/asset_customization_manager.iff and customization_id_manager.iff,
-- read by tools/client/crafting_colors_sql.py. How many a crafter can choose from is his skill mod armor_customization,
-- one more for each point (patch notes, Publish 4, 13 November 2003; swganh wiki, Armor Customization).
--
-- Run it together with the ZoneServer that goes with it: the one before can't keep the colours of what it crafts with
-- it. Things that are there keep theirs. Safe to run twice.
USE swganh;

-- the variables index_color_3 and index_color_4, as 1 and 2 are index_color_2 and index_color_1
ALTER TABLE item_customization
  ADD COLUMN IF NOT EXISTS `29` INT(10) UNSIGNED NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `49` INT(10) UNSIGNED NOT NULL DEFAULT 0;

ALTER TABLE draft_schematic_customization
  MODIFY COLUMN `palette_size` INT(10) UNSIGNED NOT NULL DEFAULT 255 COMMENT 'the number of the palette''s last colour';

-- Seven clothes had a third or fourth colour under the number of something else (blend_skinny, blend_muscle), so it was lost.
UPDATE draft_schematic_customization SET cust_attribute = 29 WHERE attribute = 'private/index_color_3' AND cust_attribute = 3;
UPDATE draft_schematic_customization SET cust_attribute = 49 WHERE attribute = 'private/index_color_4' AND cust_attribute = 4;

START TRANSACTION;

DELETE FROM draft_schematic_customization WHERE batchId BETWEEN 318 AND 411;
INSERT INTO draft_schematic_customization (attribute, cust_attribute, palette_size, default_value, batchId) VALUES
  ('private/index_color_1', 2, 95, 7, 318),  -- bone_bicep_l, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 319),  -- bone_bicep_r, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 320),  -- bone_boots, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 321),  -- bone_bracer_l, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 322),  -- bone_bracer_r, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 323),  -- bone_chest, wr_leather.pal
  ('private/index_color_2', 1, 143, 0, 323),  -- bone_chest, wr_metal.pal
  ('private/index_color_1', 2, 95, 7, 324),  -- bone_gloves, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 325),  -- bone_helmet, wr_leather.pal
  ('private/index_color_1', 2, 95, 7, 326),  -- bone_leggings, wr_leather.pal
  ('private/index_color_2', 1, 143, 0, 326),  -- bone_leggings, wr_metal.pal
  ('private/index_color_1', 2, 9, 6, 327),  -- chitin_bicep_l, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 328),  -- chitin_bicep_r, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 329),  -- chitin_boots, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 330),  -- chitin_bracer_l, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 331),  -- chitin_bracer_r, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 332),  -- chitin_chest, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 333),  -- chitin_gloves, wr_chitin_armor.pal
  ('private/index_color_1', 2, 9, 6, 334),  -- chitin_helmet, wr_chitin_armor.pal
  ('private/index_color_2', 1, 4, 3, 334),  -- chitin_helmet, wr_chitin_visor.pal
  ('private/index_color_1', 2, 9, 6, 335),  -- chitin_leggings, wr_chitin_armor.pal
  ('private/index_color_1', 2, 143, 0, 336),  -- composite_bicep_l, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 337),  -- composite_bicep_r, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 338),  -- composite_boots, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 339),  -- composite_bracer_l, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 340),  -- composite_bracer_r, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 341),  -- composite_chest, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 342),  -- composite_gloves, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 343),  -- composite_helmet, wr_metal.pal
  ('private/index_color_1', 2, 143, 0, 344),  -- composite_leggings, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 345),  -- ithorian_defender_bicep_l, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 346),  -- ithorian_defender_bicep_r, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 347),  -- ithorian_defender_boots, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 348),  -- ithorian_defender_bracer_l, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 349),  -- ithorian_defender_bracer_r, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 350),  -- ithorian_defender_chest, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 351),  -- ithorian_defender_gloves, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 352),  -- ithorian_defender_helmet, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 353),  -- ithorian_defender_leggings, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 354),  -- ithorian_guardian_bicep_l, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 355),  -- ithorian_guardian_bicep_r, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 356),  -- ithorian_guardian_boots, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 357),  -- ithorian_guardian_bracer_l, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 358),  -- ithorian_guardian_bracer_r, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 359),  -- ithorian_guardian_chest, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 360),  -- ithorian_guardian_gloves, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 361),  -- ithorian_guardian_helmet, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 362),  -- ithorian_guardian_leggings, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 363),  -- ithorian_sentinel_bicep_l, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 363),  -- ithorian_sentinel_bicep_l, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 364),  -- ithorian_sentinel_bicep_r, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 364),  -- ithorian_sentinel_bicep_r, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 365),  -- ithorian_sentinel_boots, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 365),  -- ithorian_sentinel_boots, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 366),  -- ithorian_sentinel_bracer_l, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 366),  -- ithorian_sentinel_bracer_l, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 367),  -- ithorian_sentinel_bracer_r, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 367),  -- ithorian_sentinel_bracer_r, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 368),  -- ithorian_sentinel_chest, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 368),  -- ithorian_sentinel_chest, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 369),  -- ithorian_sentinel_gloves, wr_ris_armor.pal
  ('private/index_color_1', 2, 12, 0, 370),  -- ithorian_sentinel_helmet, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 370),  -- ithorian_sentinel_helmet, wr_metal.pal
  ('private/index_color_1', 2, 12, 0, 371),  -- ithorian_sentinel_leggings, wr_ris_armor.pal
  ('private/index_color_2', 1, 143, 0, 371),  -- ithorian_sentinel_leggings, wr_metal.pal
  ('private/index_color_1', 2, 95, 0, 372),  -- kashyyykian_black_mtn_bracer_l, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 373),  -- kashyyykian_black_mtn_bracer_r, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 374),  -- kashyyykian_black_mtn_chest, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 375),  -- kashyyykian_black_mtn_leggings, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 376),  -- kashyyykian_ceremonial_bracer_l, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 377),  -- kashyyykian_ceremonial_bracer_r, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 378),  -- kashyyykian_ceremonial_chest, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 379),  -- kashyyykian_ceremonial_leggings, wr_leather.pal
  ('private/index_color_1', 2, 255, 76, 380),  -- kashyyykian_hunting_bracer_l, wr_cloth_general.pal
  ('private/index_color_2', 1, 95, 7, 380),  -- kashyyykian_hunting_bracer_l, wr_leather.pal
  ('private/index_color_3', 29, 31, 4, 380),  -- kashyyykian_hunting_bracer_l, wr_kashyyykian_feather.pal
  ('private/index_color_4', 49, 31, 2, 380),  -- kashyyykian_hunting_bracer_l, wr_kashyyykian_feather.pal
  ('private/index_color_1', 2, 255, 76, 381),  -- kashyyykian_hunting_bracer_r, wr_cloth_general.pal
  ('private/index_color_2', 1, 95, 7, 381),  -- kashyyykian_hunting_bracer_r, wr_leather.pal
  ('private/index_color_3', 29, 31, 4, 381),  -- kashyyykian_hunting_bracer_r, wr_kashyyykian_feather.pal
  ('private/index_color_4', 49, 31, 2, 381),  -- kashyyykian_hunting_bracer_r, wr_kashyyykian_feather.pal
  ('private/index_color_1', 2, 255, 76, 382),  -- kashyyykian_hunting_chest, wr_cloth_general.pal
  ('private/index_color_2', 1, 95, 7, 382),  -- kashyyykian_hunting_chest, wr_leather.pal
  ('private/index_color_3', 29, 31, 4, 382),  -- kashyyykian_hunting_chest, wr_kashyyykian_feather.pal
  ('private/index_color_4', 49, 31, 2, 382),  -- kashyyykian_hunting_chest, wr_kashyyykian_feather.pal
  ('private/index_color_1', 2, 255, 76, 383),  -- kashyyykian_hunting_leggings, wr_cloth_general.pal
  ('private/index_color_2', 1, 95, 7, 383),  -- kashyyykian_hunting_leggings, wr_leather.pal
  ('private/index_color_3', 29, 31, 4, 383),  -- kashyyykian_hunting_leggings, wr_kashyyykian_feather.pal
  ('private/index_color_4', 49, 31, 2, 383),  -- kashyyykian_hunting_leggings, wr_kashyyykian_feather.pal
  ('private/index_color_1', 2, 255, 117, 385),  -- padded_bicep_l, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 385),  -- padded_bicep_l, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 386),  -- padded_bicep_r, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 386),  -- padded_bicep_r, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 387),  -- padded_boots, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 387),  -- padded_boots, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 388),  -- padded_bracer_l, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 388),  -- padded_bracer_l, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 389),  -- padded_bracer_r, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 389),  -- padded_bracer_r, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 390),  -- padded_chest, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 390),  -- padded_chest, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 391),  -- padded_gloves, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 391),  -- padded_gloves, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 392),  -- padded_helmet, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 392),  -- padded_helmet, wr_cloth_general.pal
  ('private/index_color_1', 2, 255, 117, 393),  -- padded_leggings, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 159, 393),  -- padded_leggings, wr_cloth_general.pal
  ('private/index_color_1', 2, 95, 7, 394),  -- tantel_boots, wr_leather.pal
  ('private/index_color_1', 2, 255, 22, 395),  -- tantel_chest, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 29, 395),  -- tantel_chest, wr_cloth_general.pal
  ('private/index_color_3', 29, 143, 14, 395),  -- tantel_chest, wr_metal.pal
  ('private/index_color_1', 2, 255, 7, 396),  -- tantel_helmet, wr_cloth_general.pal
  ('private/index_color_1', 2, 47, 0, 398),  -- ubese_boots, wr_earthtones.pal
  ('private/index_color_1', 2, 95, 0, 399),  -- ubese_bracer_l, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 400),  -- ubese_bracer_r, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 402),  -- ubese_helmet, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 403),  -- ubese_jacket, wr_leather.pal
  ('private/index_color_1', 2, 95, 0, 404),  -- ubese_pants, wr_leather.pal
  ('private/index_color_1', 2, 255, 0, 405),  -- ubese_shirt, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 82, 406),  -- zam_belt, wr_cloth_general.pal
  ('private/index_color_1', 2, 143, 20, 407),  -- zam_boots, wr_metal.pal
  ('private/index_color_2', 1, 95, 29, 407),  -- zam_boots, wr_leather.pal
  ('private/index_color_1', 2, 255, 108, 408),  -- zam_chest, wr_cloth_general.pal
  ('private/index_color_2', 1, 255, 82, 408),  -- zam_chest, wr_cloth_general.pal
  ('private/index_color_3', 29, 143, 20, 408),  -- zam_chest, wr_metal.pal
  ('private/index_color_1', 2, 255, 80, 409),  -- zam_gloves, wr_cloth_general.pal
  ('private/index_color_2', 1, 143, 20, 409),  -- zam_gloves, wr_metal.pal
  ('private/index_color_1', 2, 143, 40, 410),  -- zam_helmet, wr_metal.pal
  ('private/index_color_2', 1, 95, 43, 410),  -- zam_helmet, wr_leather.pal
  ('private/index_color_1', 2, 95, 68, 411),  -- zam_pants, wr_leather.pal
  ('private/index_color_2', 1, 255, 82, 411);  -- zam_pants, wr_cloth_general.pal
-- No colours in the client's files: padded_belt, ubese_bandolier, ubese_gloves.

COMMIT;

-- What was crafted had the crafting tool as its private owner. Things with one are shown to him alone, so to nobody.
UPDATE items i LEFT JOIN characters c ON (c.id = i.privateowner_id) SET i.privateowner_id = 0 WHERE i.privateowner_id > 0 AND c.id IS NULL;

SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';

DROP FUNCTION IF EXISTS `sf_DefaultItemCreateBySchematic`;

DELIMITER $$

CREATE FUNCTION `sf_DefaultItemCreateBySchematic`(schemCrc INT(11) UNSIGNED,parent_id BIGINT(20),inPlanet INT,inX FLOAT,inY FLOAT,inZ FLOAT,custom_name CHAR(255)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN
        DECLARE mFamily_id INT DEFAULT 9;
        DECLARE mType_id INT DEFAULT 1;
        DECLARE tmpId BIGINT(20);
        DECLARE att_id,att_order INT;
        DECLARE att_value CHAR(255);
        DECLARE loopEnd INT DEFAULT 0;
        DECLARE cur_1 CURSOR FOR SELECT attribute_id,attribute_value,attribute_order FROM item_family_attribute_defaults WHERE item_family_attribute_defaults.family_id=mFamily_id AND item_family_attribute_defaults.item_type_id=mType_id;
        DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET loopEnd = 1;
        SELECT item_family,item_type INTO mFamily_id,mType_id FROM draft_schematic_item_link WHERE schematic_id = schemCrc;
        
        INSERT INTO items VALUES (NULL,parent_id,mFamily_id,mType_id,0,0,0,0,1,inX,inY,inZ,inPlanet,custom_name,100,0,schemCrc);
        SET tmpId = LAST_INSERT_ID();
        
        IF mFamily_id = 7 THEN
                INSERT INTO item_attributes VALUES(tmpId,11,'0',0,0);
        END IF;
        OPEN cur_1;
        REPEAT
                FETCH cur_1 INTO att_id,att_value,att_order;
                IF NOT loopEnd THEN
                        INSERT INTO item_attributes VALUES(tmpId,att_id,att_value,att_order,NULL);
                END IF;
        UNTIL loopEnd END REPEAT;
        CLOSE cur_1;
        RETURN(tmpId);
END $$

DELIMITER ;

-- What a factory makes, and what comes out of a crate, has the colours of its pattern.
DROP FUNCTION IF EXISTS `sf_DefaultItemCreatebyTangibleTemplate`;

DELIMITER $$

CREATE FUNCTION `sf_DefaultItemCreatebyTangibleTemplate`(parent_id BIGINT(20),template_id BIGINT(20)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN
        DECLARE tmpId BIGINT(20);
        DECLARE att_id,att_order INT;
        DECLARE att_value CHAR(255);
        DECLARE loopEnd INT DEFAULT 0;

        DECLARE cur_1 CURSOR FOR SELECT ia.attribute_id,ia.value,ia.order FROM item_attributes ia WHERE ia.item_id = template_id;

        DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET loopEnd = 1;

        INSERT INTO items VALUES (NULL,parent_id,21,1166,0,0,0,0,1,0,0,0,99,"",100,0,0);

        SET tmpId = LAST_INSERT_ID();

        UPDATE items i JOIN items ii ON (ii.id = template_id) SET i.item_family = ii.item_family, i.item_type = ii.item_type, i.customName = ii.customName WHERE i.id = tmpId;

        -- its colours
        INSERT INTO item_customization (id, `1`, `2`, `29`, `49`) SELECT tmpId, c.`1`, c.`2`, c.`29`, c.`49` FROM item_customization c WHERE c.id = template_id;

        OPEN cur_1;
        REPEAT
                FETCH cur_1 INTO att_id,att_value,att_order;
                IF NOT loopEnd THEN
                        INSERT INTO item_attributes VALUES(tmpId,att_id,att_value,att_order,NULL);
                END IF;
        UNTIL loopEnd END REPEAT;

        CLOSE cur_1;
        RETURN(tmpId);
END $$

DELIMITER ;

SET SQL_MODE=@OLD_SQL_MODE;
