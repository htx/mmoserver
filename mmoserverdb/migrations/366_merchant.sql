-- What was left of the merchants' profession (docs/MERCHANT.md, KNOWN_ISSUES #302): vendors that are people, what they call out, the planetary map, offers, experience, access
-- fees, shop signs, the merchant tent and the lower upkeep of structures. Rules: "DocSavag's Guide to the Merchant Profession", official forums, 16 September 2004 (the guide below);
-- the swganh wiki's pages "Ad Barking (Game Mechanics)" and "Access Fees (Ability)"; the client's texts (string/en/player_structure.stf).
-- Safe to run twice. The new ZoneServer and ChatServer need it; the older ones run with it.

-- offer: somebody has offered it to a vendor; rejected: its owner doesn't want it
ALTER TABLE trade_log MODIFY action ENUM('list','buy','withdraw','fetch','ended','expired','purged','closed','missing','moved','destroyed','vendor_removed','vendor_evicted','vendor_deleted',
  'vendor_warning','vendor_back','vendor_pay','vendor_take','bid','outbid','won','refund','offer','rejected') NOT NULL
  COMMENT 'ended: not sold in time; expired: not fetched in time; purged: deleted; closed: only the listing deleted; missing: the thing was not at its place; moved: to a bazaar; destroyed: with its vendor; vendor_: about the vendor listing_id; bid: he leads, from_cash and from_bank are held; outbid: payee_id led before, fee went back to him; won: payer_id had the price held for him and got fee back; refund: the listing was gone; offer: to a vendor; rejected: by its owner';

INSERT IGNORE INTO trade_settings (name, value, source) VALUES
  ('vendor_fee_map_percent', 80, 'percent with Advertising IV: guide'),
  ('vendor_map_again_seconds', 86400, 'guide: "you can re-register once per day"'),
  ('vendor_bark_metres', 8, 'swganh wiki, Ad Barking'),
  ('vendor_bark_seconds', 75, 'swganh wiki, Ad Barking'),
  ('vendor_buy_far', 1, 'Reconstructed: 1 what is for sale at a searchable vendor can be bought at every bazaar terminal and waits at the vendor; 0 it is only listed'),
  ('access_xp', 50, 'guide; swganh wiki, Access Fees'),
  ('access_fee_most', 50000, 'client, player_structure.stf access_fee'),
  ('access_minutes_least', 15, 'client, player_structure.stf access_time'),
  ('access_minutes_most', 2880, 'client, player_structure.stf access_time'),
  ('structure_fee_percent_efficiency', 80, 'client, skl_d.stf: Efficiency IV; guide');

-- Vendors that are people. By the skill mod hiring: 30 for a novice, who gets whoever comes, 50 with Hiring I, 60 with Hiring II (guide). sex: 1 male, 2 female.
INSERT IGNORE INTO vendor_designs (id, kind, template, text_key, sex, hiring) VALUES
  (100, 2, '', 'race_random', 0, 30),
  (101, 2, 'object/mobile/vendor/shared_human_male.iff', 'race_human', 1, 50),
  (102, 2, 'object/mobile/vendor/shared_human_female.iff', 'race_human', 2, 50),
  (103, 2, 'object/mobile/vendor/shared_bothan_male.iff', 'race_bothan', 1, 50),
  (104, 2, 'object/mobile/vendor/shared_bothan_female.iff', 'race_bothan', 2, 50),
  (105, 2, 'object/mobile/vendor/shared_moncal_male.iff', 'race_moncal', 1, 50),
  (106, 2, 'object/mobile/vendor/shared_moncal_female.iff', 'race_moncal', 2, 50),
  (107, 2, 'object/mobile/vendor/shared_rodian_male.iff', 'race_rodian', 1, 50),
  (108, 2, 'object/mobile/vendor/shared_rodian_female.iff', 'race_rodian', 2, 50),
  (109, 2, 'object/mobile/vendor/shared_trandoshan_male.iff', 'race_trandoshan', 1, 50),
  (110, 2, 'object/mobile/vendor/shared_trandoshan_female.iff', 'race_trandoshan', 2, 50),
  (111, 2, 'object/mobile/vendor/shared_twilek_male.iff', 'race_twilek', 1, 50),
  (112, 2, 'object/mobile/vendor/shared_twilek_female.iff', 'race_twilek', 2, 50),
  (113, 2, 'object/mobile/vendor/shared_wookiee_male.iff', 'race_wookiee', 1, 50),
  (114, 2, 'object/mobile/vendor/shared_wookiee_female.iff', 'race_wookiee', 2, 50),
  (115, 2, 'object/mobile/vendor/shared_zabrak_male.iff', 'race_zabrak', 1, 50),
  (116, 2, 'object/mobile/vendor/shared_zabrak_female.iff', 'race_zabrak', 2, 50),
  (117, 2, 'object/mobile/vendor/shared_aqualish_male.iff', 'race_aqualish', 1, 60),
  (118, 2, 'object/mobile/vendor/shared_aqualish_female.iff', 'race_aqualish', 2, 60),
  (119, 2, 'object/mobile/vendor/shared_bith_male.iff', 'race_bith', 1, 60),
  (120, 2, 'object/mobile/vendor/shared_bith_female.iff', 'race_bith', 2, 60),
  (121, 2, 'object/mobile/vendor/shared_devaronian_male.iff', 'race_devaronian', 1, 60),
  (122, 2, 'object/mobile/vendor/shared_gran_male.iff', 'race_gran', 1, 60),
  (123, 2, 'object/mobile/vendor/shared_ishi_tib_male.iff', 'race_ishi_tib', 1, 60),
  (124, 2, 'object/mobile/vendor/shared_ithorian_male.iff', 'race_ithorian', 1, 60),
  (125, 2, 'object/mobile/vendor/shared_ithorian_female.iff', 'race_ithorian', 2, 60),
  (126, 2, 'object/mobile/vendor/shared_nikto_male.iff', 'race_nikto', 1, 60),
  (127, 2, 'object/mobile/vendor/shared_quarren_male.iff', 'race_quarren', 1, 60),
  (128, 2, 'object/mobile/vendor/shared_sullustan_male.iff', 'race_sullustan', 1, 60),
  (129, 2, 'object/mobile/vendor/shared_sullustan_female.iff', 'race_sullustan', 2, 60),
  (130, 2, 'object/mobile/vendor/shared_weequay_male.iff', 'race_weequay', 1, 60);
INSERT INTO item_types (object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT d.template, 'vendor_terminal', 'terminal_name', 'vendor_terminal', 'terminal_detail', 0, 0, 0, 'yes', 0, 0
    FROM vendor_designs d WHERE d.kind = 2 AND d.template <> '' AND NOT EXISTS (SELECT 1 FROM item_types t WHERE t.object_string = d.template) ORDER BY d.id;
UPDATE vendor_designs d INNER JOIN item_types t ON (t.object_string = d.template) SET d.item_type = t.id WHERE d.kind = 2;
-- whoever comes: which one is chosen when he is hired
UPDATE vendor_designs d SET d.item_type = (SELECT MIN(t.id) FROM item_types t WHERE t.object_string = 'object/mobile/vendor/shared_human_male.iff') WHERE d.id = 100;

-- What a vendor of flesh and blood can do and say when somebody comes near. There were 11 animations, 18 moods and 13 phrases (swganh wiki); the phrases are the client's
-- (player_structure.stf, areabark_<name>), which animations and moods is our own choice.
CREATE TABLE IF NOT EXISTS vendor_barks (
  kind TINYINT UNSIGNED NOT NULL COMMENT '1 animation, 2 mood, 3 phrase',
  place TINYINT UNSIGNED NOT NULL COMMENT 'in the list',
  name VARCHAR(32) NOT NULL COMMENT 'the client''s: an animation, a mood (moods.name), a phrase',
  shown VARCHAR(32) NOT NULL,
  PRIMARY KEY (kind, place)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO vendor_barks (kind, place, name, shown) VALUES
  (1, 1, 'greet', 'Greet'),
  (1, 2, 'beckon', 'Beckon'),
  (1, 3, 'wave1', 'Wave'),
  (1, 4, 'bow2', 'Bow'),
  (1, 5, 'explain', 'Explain'),
  (1, 6, 'point_forward', 'Point'),
  (1, 7, 'nod_head_once', 'Nod'),
  (1, 8, 'applause_excited', 'Applaud'),
  (1, 9, 'gesticulate_wildly', 'Gesticulate'),
  (1, 10, 'laugh', 'Laugh'),
  (1, 11, 'pose_proudly', 'Pose'),
  (2, 1, 'cheerful', 'Cheerful'),
  (2, 2, 'calm', 'Calm'),
  (2, 3, 'confident', 'Confident'),
  (2, 4, 'courtly', 'Courtly'),
  (2, 5, 'enthusiastic', 'Enthusiastic'),
  (2, 6, 'friendly', 'Friendly'),
  (2, 7, 'grumpy', 'Grumpy'),
  (2, 8, 'happy', 'Happy'),
  (2, 9, 'honest', 'Honest'),
  (2, 10, 'hopeful', 'Hopeful'),
  (2, 11, 'mischievous', 'Mischievous'),
  (2, 12, 'nervous', 'Nervous'),
  (2, 13, 'polite', 'Polite'),
  (2, 14, 'proud', 'Proud'),
  (2, 15, 'sarcastic', 'Sarcastic'),
  (2, 16, 'serious', 'Serious'),
  (2, 17, 'sly', 'Sly'),
  (2, 18, 'warm', 'Warm'),
  (3, 1, 'armor', 'Armor'),
  (3, 2, 'clothing', 'Clothing'),
  (3, 3, 'components', 'Components'),
  (3, 4, 'droids', 'Droids'),
  (3, 5, 'equipment', 'Equipment'),
  (3, 6, 'food', 'Food'),
  (3, 7, 'housing', 'Housing'),
  (3, 8, 'medical', 'Medical'),
  (3, 9, 'pets', 'Pets'),
  (3, 10, 'resources', 'Resources'),
  (3, 11, 'ships', 'Ships'),
  (3, 12, 'tools', 'Tools'),
  (3, 13, 'weapons', 'Weapons');

-- Where a vendor can be listed on the planetary map (client, datatables/player/planet_map_cat.iff), below "Vendor" (29).
CREATE TABLE IF NOT EXISTS vendor_map_categories (
  category INT UNSIGNED NOT NULL PRIMARY KEY COMMENT 'the client''s number',
  name VARCHAR(16) NOT NULL COMMENT 'client, find_display.stf: vendor_<name>'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
INSERT IGNORE INTO vendor_map_categories (category, name) VALUES (30, 'armor'), (31, 'clothing'), (32, 'components'), (33, 'droids'), (34, 'equipment'), (35, 'food'), (36, 'housing'), (37, 'resources'), (38, 'tools'), (39, 'weapons'), (53, 'medical'), (52, 'pets');

-- "An individual cannot generate Merchant XP for you more often than once every 10 minutes" (guide): when somebody last did.
CREATE TABLE IF NOT EXISTS merchant_visits (
  owner_id BIGINT UNSIGNED NOT NULL,
  visitor_id BIGINT UNSIGNED NOT NULL,
  last_time BIGINT UNSIGNED NOT NULL COMMENT 'seconds since 1970',
  PRIMARY KEY (owner_id, visitor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- Access fees of public houses, and who has paid until when.
CREATE TABLE IF NOT EXISTS structure_fees (
  structure_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  fee INT UNSIGNED NOT NULL COMMENT 'credits; 0: taken away again',
  minutes INT UNSIGNED NOT NULL COMMENT 'how long one may stay for it',
  set_at BIGINT UNSIGNED NOT NULL COMMENT 'seconds since 1970'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
CREATE TABLE IF NOT EXISTS structure_access (
  structure_id BIGINT UNSIGNED NOT NULL,
  character_id BIGINT UNSIGNED NOT NULL,
  until BIGINT UNSIGNED NOT NULL COMMENT 'seconds since 1970',
  PRIMARY KEY (structure_id, character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- The shop sign somebody has chosen for his house: 1 to 4 (object/tangible/sign/player/shared_shop_sign_s0<n>.iff).
CREATE TABLE IF NOT EXISTS structure_signs (
  structure_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  sign TINYINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- "If you pay maintenance into a structure (any amount) the structure will discount the entire remaining balance by 20% until someone who does not have Efficiency IV pays
-- maintenance into the structure" (guide): those whose last payer has it.
CREATE TABLE IF NOT EXISTS structure_rebates (
  structure_id BIGINT UNSIGNED NOT NULL PRIMARY KEY
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

DROP FUNCTION IF EXISTS sf_VendorFee;
DROP FUNCTION IF EXISTS sf_MerchantVisit;
DROP FUNCTION IF EXISTS sf_VendorOffer;
DROP FUNCTION IF EXISTS sf_VendorMap;
DROP FUNCTION IF EXISTS sf_VendorWear;
DROP FUNCTION IF EXISTS sf_AccessPay;
DROP FUNCTION IF EXISTS sf_StructureRebate;

DELIMITER $$

-- What a vendor costs in an hour: as every other one of its owner's, and more while it is on the planetary map.
CREATE FUNCTION sf_VendorFee(vendor BIGINT(20) UNSIGNED) RETURNS INT(11) READS SQL DATA SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE category INT DEFAULT 0;
  DECLARE more INT DEFAULT 0;
  DECLARE percent INT DEFAULT 100;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT v.owner_id, v.map_category INTO keeper, category FROM vendors v WHERE v.id = vendor;
  IF category > 0 THEN
    SELECT s.value INTO more FROM trade_settings s WHERE s.name = 'vendor_fee_map_hour';
    SELECT s.value INTO percent FROM trade_settings s WHERE s.name = 'vendor_fee_map_percent' AND EXISTS (SELECT 1 FROM character_skills c INNER JOIN skills k ON (k.skill_id = c.skill_id)
      WHERE c.character_id = keeper AND k.skill_name = 'crafting_merchant_advertising_04');
  END IF;
  RETURN IFNULL(sf_VendorRate(keeper), 0) + more * percent DIV 100;
END $$

-- Somebody has looked at a merchant's goods or paid his access fee: experience for it, if that one hasn't brought any for ten minutes. 1: he has it.
CREATE FUNCTION sf_MerchantVisit(keeper BIGINT(20) UNSIGNED, visitor BIGINT(20) UNSIGNED, clock BIGINT(20), what VARCHAR(16)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE amount INT DEFAULT 0;
  DECLARE pause INT DEFAULT 10;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  IF keeper = visitor OR NOT EXISTS (SELECT 1 FROM characters c WHERE c.id = keeper AND c.archived = 0) THEN
    RETURN 0;
  END IF;
  SELECT s.value INTO amount FROM trade_settings s WHERE s.name = what;
  SELECT s.value INTO pause FROM trade_settings s WHERE s.name = 'vendor_xp_view_pause_minutes';
  INSERT INTO merchant_visits (owner_id, visitor_id, last_time) VALUES (keeper, visitor, clock) ON DUPLICATE KEY UPDATE last_time = IF(last_time + pause * 60 <= clock, clock, last_time);
  IF ROW_COUNT() = 0 OR amount < 1 THEN
    RETURN 0;
  END IF;
  INSERT INTO character_experience_due (character_id, xp_id, amount) VALUES (keeper, 33, amount);
  RETURN 1;
END $$

-- Somebody offers a thing to a vendor's owner, for a price. As sf_VendorSell; the thing waits at the vendor for offer_days (trade_settings).
-- Returns the line in trade_log, or, with nothing changed, -1 no such thing, -4 no such vendor, -5 the price, -10 something is in it, -12 it isn't in his inventory,
-- -13 it is his own vendor, -16 it is deactivated, -9 too many listings.
CREATE FUNCTION sf_VendorOffer(thing BIGINT(20) UNSIGNED, thing_group INT(11), seller BIGINT(20) UNSIGNED, vendor BIGINT(20) UNSIGNED, asked BIGINT(20), thing_category INT(11) UNSIGNED,
  thing_name TEXT CHARSET utf8, thing_text TEXT CHARSET utf8, thing_model TEXT CHARSET utf8) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE is_new INT DEFAULT 0;
  DECLARE refusal INT DEFAULT 0;
  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;
  DECLARE left_condition INT DEFAULT NULL;
  DECLARE region INT DEFAULT 0;
  DECLARE planet INT DEFAULT 0;
  DECLARE pockets BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE above BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE family INT DEFAULT 0;
  DECLARE depth INT DEFAULT 0;
  DECLARE in_crate INT DEFAULT 0;
  DECLARE counts_as INT DEFAULT 1;
  DECLARE listings INT DEFAULT 0;
  DECLARE places INT DEFAULT 25;
  DECLARE highest BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- in the order in which all the others lock: listing, vendor, inventory, thing
  INSERT INTO commerce_auction (auction_id, owner_id, bazaar_id, type, start, premium, category, itemtype, price, name, description, region_id, bidder_name, planet_id, object_string, place_kind)
    VALUES (thing, seller, vendor, 9, 0, 0, 0, thing_group, 0, '', '', 0, '', 0, '', 1) ON DUPLICATE KEY UPDATE auction_id = thing;
  SELECT a.type = 9 INTO is_new FROM commerce_auction a WHERE a.auction_id = thing FOR UPDATE;
  SELECT v.owner_id, v.state, v.vendor_condition, v.region_id, v.planet_id INTO keeper, now_state, left_condition, region, planet FROM vendors v WHERE v.id = vendor FOR UPDATE;
  SELECT i.id INTO pockets FROM inventories i WHERE i.id = seller + 1 FOR UPDATE;

  checks: BEGIN
    IF now_state IS NULL OR now_state <> 2 THEN
      SET refusal = -4;
      LEAVE checks;
    ELSEIF keeper = seller THEN
      SET refusal = -13;
      LEAVE checks;
    ELSEIF left_condition = 0 THEN
      SET refusal = -16;
      LEAVE checks;
    END IF;
    IF thing_group = 7 THEN
      SELECT i.parent_id, i.item_type, i.item_family INTO holder, thing_type, family FROM items i WHERE i.id = thing FOR UPDATE;
    ELSEIF thing_group = 8 THEN
      SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = thing FOR UPDATE;
    END IF;
    IF holder IS NULL OR family = 32 OR pockets IS NULL THEN
      SET refusal = -1;
      LEAVE checks;
    END IF;
    climb: WHILE holder <> seller + 1 DO
      SET depth = depth + 1, above = NULL;
      SELECT i.parent_id, i.item_family = 30 INTO above, in_crate FROM items i WHERE i.id = holder FOR UPDATE;
      IF above IS NULL OR in_crate = 1 OR depth > 5 THEN
        SET refusal = -12;
        LEAVE checks;
      END IF;
      IF above = seller THEN
        LEAVE climb;
      END IF;
      SET holder = above;
    END WHILE;
    SELECT s.value INTO highest FROM trade_settings s WHERE s.name = 'vendor_price_max';
    IF asked IS NULL OR asked < 1 OR asked > highest THEN
      SET refusal = -5;
      LEAVE checks;
    END IF;
    IF family <> 30 THEN
      SET counts_as = GREATEST(1, sf_ContentsOf(thing));
    END IF;
    SELECT CAST(c.value AS SIGNED) INTO places FROM config_server c INNER JOIN config_server_attributes ca ON (ca.id = c.config_attributes_id)
      WHERE ca.attribute = 'Server_Bazaar_MaxListing' AND c.server_name = 'all' LIMIT 1;
    SELECT COUNT(*) INTO listings FROM commerce_auction a WHERE a.owner_id = seller AND a.auction_id <> thing AND (a.type = 4 OR (a.type IN (0, 1, 2) AND a.place_kind = 0));
    IF listings >= places THEN
      SET refusal = -9;
    END IF;
  END checks;

  IF refusal < 0 THEN
    IF is_new = 1 THEN
      DELETE FROM commerce_auction WHERE auction_id = thing;
    END IF;
    RETURN refusal;
  END IF;

  IF is_new = 0 THEN
    SELECT sf_TradeLog('missing', thing, 0, 0, 0, 0, 0) INTO line;
    DO sf_TradeRelease(thing);
  END IF;
  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'offer_days';
  IF thing_group = 7 THEN
    UPDATE items i SET i.parent_id = vendor WHERE i.id = thing;
    IF thing_category = 0 THEN
      SELECT t.bazaar_category INTO thing_category FROM item_types t WHERE t.id = thing_type;
    END IF;
  ELSE
    UPDATE resource_containers r SET r.parent_id = vendor WHERE r.id = thing;
  END IF;
  UPDATE commerce_auction a
     SET a.owner_id = seller, a.bazaar_id = vendor, a.place_kind = 1, a.type = 4, a.listed_at = clock, a.start = clock + days * 86400, a.purge_at = NULL, a.premium = 0,
         a.category = thing_category, a.itemtype = thing_group, a.price = asked, a.name = LEFT(thing_name, 128), a.description = LEFT(thing_text, 1024), a.object_string = thing_model,
         a.region_id = region, a.planet_id = planet, a.bidder_name = '', a.goods = counts_as
   WHERE a.auction_id = thing;
  RETURN sf_TradeLog('offer', thing, 0, 0, 0, 0, 0);
END $$

-- On the planetary map in one of its categories, or off it (0). 1: done; -1 no such vendor, -2 not his, -3 not yet again (once a day), -4 no such category or not learned.
CREATE FUNCTION sf_VendorMap(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, which INT(11), clock BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE last_time BIGINT DEFAULT NULL;
  DECLARE now INT DEFAULT 0;
  DECLARE hours BIGINT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  -- the hours until now are paid at the old rate
  CALL sp_VendorLock(vendor);
  SELECT v.owner_id, v.registered_at, v.map_category INTO keeper, last_time, now FROM vendors v WHERE v.id = vendor AND v.state = 2;
  IF keeper IS NULL THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  ELSEIF which > 0 AND (NOT EXISTS (SELECT 1 FROM vendor_map_categories m WHERE m.category = which) OR NOT EXISTS (SELECT 1 FROM character_skills c INNER JOIN skills k ON (k.skill_id = c.skill_id)
      WHERE c.character_id = who AND k.skill_name = 'crafting_merchant_advertising_03')) THEN
    RETURN -4;
  ELSEIF which > 0 AND last_time + (SELECT s.value FROM trade_settings s WHERE s.name = 'vendor_map_again_seconds') > clock THEN
    RETURN -3;
  END IF;
  SELECT g.global_Tick_Count DIV 1000 INTO hours FROM galaxy g WHERE g.galaxy_id = 2;
  CALL sp_VendorSettle(vendor, hours);
  UPDATE vendors v SET v.map_category = which, v.registered_at = IF(which > 0, clock, v.registered_at) WHERE v.id = vendor;
  RETURN 1;
END $$

-- A vendor puts something on that its owner has given it: the thing is gone, how the vendor looks is written. 1: done, 0: not his, or not in his inventory.
CREATE FUNCTION sf_VendorWear(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, thing BIGINT(20) UNSIGNED, new_looks TEXT CHARSET utf8) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE holder BIGINT UNSIGNED DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT v.owner_id INTO keeper FROM vendors v WHERE v.id = vendor AND v.kind = 2 AND v.state < 3 FOR UPDATE;
  SELECT i.parent_id INTO holder FROM items i WHERE i.id = thing FOR UPDATE;
  IF NOT (keeper <=> who) OR NOT (holder <=> who + 1) OR EXISTS (SELECT 1 FROM items i WHERE i.parent_id = thing) THEN
    RETURN 0;
  END IF;
  DELETE FROM items WHERE id = thing;
  UPDATE vendors v SET v.looks = new_looks WHERE v.id = vendor;
  RETURN 1;
END $$

-- Somebody pays the access fee of a house, from his cash and his bank; its owner has it in his bank at once. Until when he may stay (seconds since 1970); 0 there is no fee (any
-- more) or another one than he has seen, -1 not enough credits.
CREATE FUNCTION sf_AccessPay(structure BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, seen INT(11), from_cash INT(11), clock BIGINT(20)) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  DECLARE keeper BIGINT UNSIGNED DEFAULT NULL;
  DECLARE price INT DEFAULT NULL;
  DECLARE span INT DEFAULT 0;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;
  SELECT i.credits INTO cash FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT b.credits INTO bank FROM banks b WHERE b.id = who + 4 FOR UPDATE;
  SELECT s.owner, f.fee, f.minutes INTO keeper, price, span FROM structure_fees f INNER JOIN structures s ON (s.ID = f.structure_id) WHERE f.structure_id = structure;
  IF price IS NULL OR price < 1 OR price <> seen THEN
    RETURN 0;
  ELSEIF cash IS NULL OR bank IS NULL OR from_cash < 0 OR from_cash > price OR cash < from_cash OR bank < price - from_cash THEN
    RETURN -1;
  END IF;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = who + 1;
  UPDATE banks b SET b.credits = b.credits - (price - from_cash) WHERE b.id = who + 4;
  SELECT sf_TradePay(keeper, price) INTO paid;
  INSERT INTO structure_access (structure_id, character_id, until) VALUES (structure, who, clock + span * 60) ON DUPLICATE KEY UPDATE until = VALUES(until);
  SELECT sf_MerchantVisit(keeper, who, clock, 'access_xp') INTO paid;
  RETURN clock + span * 60;
END $$

-- Somebody has paid upkeep into a structure: it costs less from now on if he is a merchant with Efficiency IV, else as much as before. 1: less.
CREATE FUNCTION sf_StructureRebate(structure BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED) RETURNS BIGINT(20) SQL SECURITY INVOKER
BEGIN
  IF EXISTS (SELECT 1 FROM character_skills c INNER JOIN skills k ON (k.skill_id = c.skill_id) WHERE c.character_id = who AND k.skill_name = 'crafting_merchant_sales_04') THEN
    INSERT IGNORE INTO structure_rebates (structure_id) VALUES (structure);
    RETURN 1;
  END IF;
  DELETE FROM structure_rebates WHERE structure_id = structure;
  RETURN 0;
END $$

DELIMITER ;

-- ===== functions that were there before =====

DROP FUNCTION IF EXISTS sf_VendorCreate;
DROP PROCEDURE IF EXISTS sp_VendorSettle;
DROP FUNCTION IF EXISTS sf_VendorRename;
DROP FUNCTION IF EXISTS sf_TradeBuy;
DROP FUNCTION IF EXISTS sf_TradeWithdraw;
DROP FUNCTION IF EXISTS sf_DefaultHouseCreate;
DROP FUNCTION IF EXISTS sf_TradeLog;
DROP FUNCTION IF EXISTS sf_HarvesterUseMaintenance;
DROP PROCEDURE IF EXISTS sp_PlanetaryMapLocations;

DELIMITER $$

CREATE FUNCTION `sf_VendorCreate`(who BIGINT(20) UNSIGNED, which INT(11) UNSIGNED, vendor_name TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Makes a vendor of a design (vendor_designs) and puts it into the player's inventory.
-- Whether there is room is for the zone to know, before it asks.
--
-- Returns the vendor's id, or, with nothing changed,
--  -1 no such player or design    -2 he can't hire that one
--  -3 he has as many as he may    -4 he has one that isn't initialized yet
--
-- His inventory is locked first, so two requests at once wait for each other. Tables are
-- read without a lock only after that: what was read before would be old. Call it as a
-- statement of its own, like all sf_Vendor functions: each is one transaction. They lock
-- the vendor before the thing (sf_TradeList has the whole order).
--

  DECLARE pockets BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE design_kind INT DEFAULT NULL;
  DECLARE thing_type INT DEFAULT NULL;
  DECLARE needed INT DEFAULT NULL;
  DECLARE places INT DEFAULT 0;
  DECLARE hired INT DEFAULT 0;
  DECLARE owned INT DEFAULT 0;
  DECLARE waiting INT DEFAULT 0;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE vendor BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT i.id INTO pockets FROM inventories i WHERE i.id = who + 1 FOR UPDATE;
  SELECT d.kind, d.item_type, d.hiring INTO design_kind, thing_type, needed FROM vendor_designs d WHERE d.id = which AND d.item_type > 0;
  IF pockets IS NULL OR design_kind IS NULL THEN
    RETURN -1;
  END IF;

  -- skill mods: 29 manage_vendor, 30 hiring
  SELECT IFNULL(SUM(IF(m.skillmod_id = 29, m.value, 0)), 0), IFNULL(SUM(IF(m.skillmod_id = 30, m.value, 0)), 0) INTO places, hired
    FROM character_skills c INNER JOIN skills_skillmods m ON (m.skill_id = c.skill_id)
    WHERE c.character_id = who AND m.skillmod_id IN (29, 30);
  IF hired < needed THEN
    RETURN -2;
  END IF;

  SELECT COUNT(*), IFNULL(SUM(v.state < 2), 0) INTO owned, waiting FROM vendors v WHERE v.owner_id = who AND v.state < 3;
  IF waiting > 0 THEN
    RETURN -4;
  ELSEIF owned >= places THEN
    RETURN -3;
  END IF;

  -- whoever comes: one of the players' races, man or woman
  IF which = 100 THEN
    SELECT d.id, d.item_type INTO which, thing_type FROM vendor_designs d WHERE d.kind = 2 AND d.hiring = 50 AND d.item_type > 0 ORDER BY RAND() LIMIT 1;
  END IF;

  SELECT sf_DefaultItemCreate(32, thing_type, who + 1, 0, 99, 0, 0, 0, vendor_name) INTO vendor;
  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  INSERT INTO vendors (id, owner_id, kind, design, name, created_at) VALUES (vendor, who, design_kind, which, vendor_name, clock);

  RETURN vendor;

END $$

CREATE PROCEDURE `sp_VendorSettle`(IN vendor BIGINT(20) UNSIGNED, IN clock BIGINT) SQL SECURITY INVOKER
BEGIN

--
-- Charges a vendor for the whole hours that have gone by since it was charged last. Only
-- called by the other sf_Vendor functions, which have locked it and the account.
--
-- What the pool has pays hour by hour; each hour it can't takes vendor_condition_loss_hour
-- off the condition, down to 0. What is left in the pool for less than an hour stays.
-- Charged credits go to the galaxy's account 22.
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE until_when BIGINT DEFAULT NULL;
  DECLARE credits_left BIGINT DEFAULT 0;
  DECLARE rate INT DEFAULT 0;
  DECLARE hours BIGINT DEFAULT 0;
  DECLARE paid BIGINT DEFAULT 0;
  DECLARE loss BIGINT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.charged_until, v.pool INTO keeper, until_when, credits_left FROM vendors v WHERE v.id = vendor AND v.state = 2;
  SET hours = IF(until_when IS NULL, 0, GREATEST(0, (clock - until_when) DIV 3600));

  IF hours > 0 THEN
    SET rate = sf_VendorFee(vendor);
    SET paid = IF(rate > 0, LEAST(hours, credits_left DIV rate), hours);
    SELECT s.value INTO loss FROM trade_settings s WHERE s.name = 'vendor_condition_loss_hour';
    UPDATE vendors v SET v.charged_until = until_when + hours * 3600, v.pool = credits_left - paid * rate,
        v.vendor_condition = GREATEST(0, CAST(v.vendor_condition AS SIGNED) - (hours - paid) * loss)
      WHERE v.id = vendor;
    -- "150 xp per hour that you get for just having a vendor" (guide), whether he is there or not
    INSERT INTO character_experience_due (character_id, xp_id, amount) SELECT keeper, 33, hours * x.value FROM trade_settings x WHERE x.name = 'vendor_xp_hour' AND x.value > 0;
    IF paid * rate > 0 THEN
      UPDATE galaxy_account g SET g.account_credits = g.account_credits + paid * rate WHERE g.galaxy_id = 2 AND g.account_type = 22;
    END IF;
  END IF;

END $$

CREATE FUNCTION `sf_VendorRename`(vendor BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED, vendor_name TEXT CHARSET utf8) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Gives a vendor another name. Whether it is a name is for the zone to know, before it asks.
--
-- Returns 1, or, with nothing changed,
--  -1 no such vendor    -2 somebody else's
--

  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE now_state INT DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT v.owner_id, v.state INTO keeper, now_state FROM vendors v WHERE v.id = vendor FOR UPDATE;
  IF keeper IS NULL OR now_state = 3 THEN
    RETURN -1;
  ELSEIF keeper <> who THEN
    RETURN -2;
  END IF;

  UPDATE vendors v SET v.name = vendor_name WHERE v.id = vendor;
  UPDATE items i SET i.customName = vendor_name WHERE i.id = vendor;

  -- "Your vendor has been renamed. You will need to reregister your vendor." At once: it isn't his fault.
  IF EXISTS (SELECT 1 FROM vendors v WHERE v.id = vendor AND v.map_category > 0) THEN
    UPDATE vendors v SET v.map_category = 0, v.registered_at = NULL WHERE v.id = vendor;
    RETURN 2;
  END IF;

  RETURN 1;

END $$

CREATE FUNCTION `sf_TradeBuy`(listing BIGINT(20) UNSIGNED, buyer BIGINT(20) UNSIGNED, place BIGINT(20) UNSIGNED, price_seen BIGINT(20), from_cash INT(11), from_bank INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Buys what is for sale: the credits go to the seller's bank, the thing stays
-- at its place and waits there for the buyer (type 2, sf_TradeFetch).
--
-- place: where the buyer stands. At a vendor it has to be that vendor; what is
-- at a bazaar terminal can be bought from any terminal.
-- price_seen: what the buyer was shown. from_cash, from_bank: how he pays it.
--
-- Returns the id of the line in trade_log, or, with no credits moved,
--  -1 no such listing          -2 not for sale (any more)
--  -3 the buyer's own          -4 can't be bought from here
--  -5 another price            -6 not enough credits
--  -7 the seller's bank is full
--  -8 the thing isn't at the place: the listing is taken off (type 3)
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE seller BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE lies_at BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE kind INT DEFAULT NULL;
  DECLARE asked BIGINT DEFAULT NULL;
  DECLARE tax BIGINT DEFAULT 0;
  DECLARE ends BIGINT DEFAULT NULL;
  DECLARE thing_group INT DEFAULT NULL;
  DECLARE cash BIGINT DEFAULT NULL;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE seller_bank BIGINT DEFAULT NULL;
  DECLARE holder BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE offered INT DEFAULT 0;
  DECLARE far INT DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bazaar_id, a.place_kind, a.price, a.start, a.itemtype
    INTO sale_type, seller, lies_at, kind, asked, ends, thing_group
    FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  -- what somebody has offered to a vendor only its owner can buy; it goes into the stockroom, and there is no tax on it
  SET offered = IFNULL(sale_type = 4, 0) AND EXISTS (SELECT 1 FROM vendors v WHERE v.id = lies_at AND v.owner_id = buyer AND v.state = 2);
  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF sale_type <> 1 AND NOT offered THEN
    RETURN -2;
  ELSEIF seller = buyer THEN
    RETURN -3;
  END IF;
  -- at a vendor in a city the buyer sees and pays the price with the sales tax, which goes to the treasury
  SET tax = IF(kind = 1 AND NOT offered, IFNULL(sf_CitySalesTax(lies_at, asked), 0), 0);
  IF NOT (price_seen <=> asked + tax) OR NOT (from_cash >= 0 AND from_bank >= 0) OR NOT (from_cash + from_bank <=> asked + tax) THEN
    RETURN -5;
  END IF;

  IF buyer < seller THEN
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = buyer + 1 FOR UPDATE;
    SELECT b.credits INTO bank FROM banks b WHERE b.id = buyer + 4 FOR UPDATE;
    SELECT b.credits INTO seller_bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;
  ELSE
    SELECT b.credits INTO seller_bank FROM banks b WHERE b.id = seller + 4 FOR UPDATE;
    SELECT i.credits INTO cash FROM inventories i WHERE i.id = buyer + 1 FOR UPDATE;
    SELECT b.credits INTO bank FROM banks b WHERE b.id = buyer + 4 FOR UPDATE;
  END IF;

  IF thing_group = 8 THEN
    SELECT r.parent_id INTO holder FROM resource_containers r WHERE r.id = listing FOR UPDATE;
  ELSE
    SELECT i.parent_id INTO holder FROM items i WHERE i.id = listing FOR UPDATE;
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  IF ends <= clock THEN
    RETURN -2;
  END IF;

  IF kind = 0 THEN
    IF NOT EXISTS (SELECT 1 FROM commerce_bazaar b WHERE b.bazaar_id = place) THEN
      RETURN -4;
    END IF;
  ELSEIF NOT (place <=> lies_at) THEN
    -- at a bazaar terminal, if the vendor can be searched: the thing waits at the vendor
    SELECT COUNT(*) INTO far FROM commerce_bazaar z INNER JOIN vendors v ON (v.id = lies_at AND v.state = 2 AND v.searchable = 1) INNER JOIN trade_settings s ON (s.name = 'vendor_buy_far' AND s.value = '1')
      WHERE z.bazaar_id = place AND NOT offered;
    IF far = 0 THEN
      RETURN -4;
    END IF;
  END IF;

  IF NOT (holder <=> lies_at) THEN
    SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'purge_days';
    SELECT sf_TradeLog('missing', listing, 0, 0, 0, 0, 0) INTO line;
    UPDATE commerce_auction a SET a.type = 3, a.purge_at = clock + days * 86400 WHERE a.auction_id = listing;
    RETURN -8;
  END IF;

  IF cash IS NULL OR bank IS NULL OR cash < from_cash OR bank < from_bank THEN
    RETURN -6;
  ELSEIF seller_bank IS NULL OR seller_bank + asked > 2147483647 THEN
    RETURN -7;
  END IF;

  -- The rows are locked: what was checked still holds.
  SELECT sf_TradeLog('buy', listing, buyer, seller, from_cash, from_bank, 0) INTO line;
  UPDATE inventories i SET i.credits = i.credits - from_cash WHERE i.id = buyer + 1;
  UPDATE banks b SET b.credits = b.credits - from_bank WHERE b.id = buyer + 4;
  UPDATE banks b SET b.credits = b.credits + asked WHERE b.id = seller + 4;
  IF tax > 0 THEN
    INSERT INTO city_ledger (city_id, kind, credits, character_id)
      SELECT s.city_id, 'sales', tax, buyer FROM vendors v INNER JOIN city_structures s ON (s.structure_id = v.structure_id) WHERE v.id = lies_at;
  END IF;

  SELECT s.value INTO days FROM trade_settings s WHERE s.name = 'held_days';
  UPDATE commerce_auction a SET a.owner_id = buyer, a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;

  RETURN line;

END $$

CREATE FUNCTION `sf_TradeWithdraw`(listing BIGINT(20) UNSIGNED, who BIGINT(20) UNSIGNED) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Takes a listing or an offer back: the thing stays at its place and waits
-- there for its owner (type 2, sf_TradeFetch). Bids on it are gone; the highest
-- bidder is in the line of the trade log (bidder_id) and gets back what was held for him.
--
-- Returns the id of that line, or, with nothing changed,
--  -1 no such listing    -2 it has ended, or was sold or taken back already
--  -3 somebody else's
--
-- Order of the locks: see sf_TradeList.
--

  DECLARE sale_type INT DEFAULT NULL;
  DECLARE owner BIGINT(20) UNSIGNED DEFAULT NULL;
  DECLARE bidder BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE bank BIGINT DEFAULT NULL;
  DECLARE clock BIGINT DEFAULT NULL;
  DECLARE days INT DEFAULT NULL;
  DECLARE line BIGINT DEFAULT NULL;
  DECLARE keeper BIGINT(20) UNSIGNED DEFAULT NULL;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.type, a.owner_id, a.bidder_id INTO sale_type, owner, bidder FROM commerce_auction a WHERE a.auction_id = listing FOR UPDATE;

  -- an offer can be taken back, and the vendor's owner can reject it
  IF sale_type = 4 THEN
    SELECT v.owner_id INTO keeper FROM commerce_auction a INNER JOIN vendors v ON (v.id = a.bazaar_id) WHERE a.auction_id = listing;
  END IF;
  IF sale_type IS NULL THEN
    RETURN -1;
  ELSEIF NOT (owner <=> who) AND NOT (keeper <=> who) THEN
    RETURN -3;
  ELSEIF sale_type NOT IN (0, 1, 4) THEN
    RETURN -2;
  END IF;

  IF bidder > 0 THEN
    SELECT b.credits INTO bank FROM banks b WHERE b.id = bidder + 4 FOR UPDATE;
  END IF;
  SELECT sf_TradeLog(IF(owner = who, 'withdraw', 'rejected'), listing, 0, 0, 0, 0, 0) INTO line;
  IF sale_type = 0 THEN
    DO sf_TradeRelease(listing);
  END IF;

  SELECT g.global_Tick_Count DIV 1000 INTO clock FROM galaxy g WHERE g.galaxy_id = 2;
  SELECT s.value INTO days FROM trade_settings s WHERE s.name = IF(sale_type = 4, 'offer_held_days', 'held_days');
  UPDATE commerce_auction a SET a.type = 2, a.start = clock + days * 86400, a.bidder_name = '' WHERE a.auction_id = listing;
  RETURN line;

END $$

CREATE FUNCTION `sf_DefaultHouseCreate`(type_id INT(11), parent_id BIGINT(20), privateowner_id BIGINT(20), inPlanet INT, oX FLOAT, oY FLOAT, oZ FLOAT, oW FLOAT, inX FLOAT, inY FLOAT, inZ FLOAT, custom_name CHAR(255), deed_id BIGINT(20)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

  
  DECLARE tmpCells INT;
  DECLARE structureID BIGINT(20);
  DECLARE attr_id INT;
  DECLARE attr_order INT;
  DECLARE attr_value CHAR(255);
  DECLARE loopEnd INT DEFAULT 0;
  DECLARE startingCellID BIGINT DEFAULT 0;
  DECLARE TerminalOffset INT DEFAULT 0;
  DECLARE TerminalCell BIGINT DEFAULT 0;
  DECLARE t_value INT DEFAULT 0;

  
  

  DECLARE terminal_count INT;        
  DECLARE final_terminal_id INT;
  DECLARE final_terminal_type INT;
  DECLARE final_structure_type INT;
  DECLARE final_cell_id INT;
  DECLARE final_x FLOAT;
  DECLARE final_y FLOAT;
  DECLARE final_z FLOAT;
  DECLARE final_qx FLOAT;
  DECLARE final_qy FLOAT;
  DECLARE final_qz FLOAT;
  DECLARE final_qw FLOAT;
  DECLARE final_planet INT DEFAULT 99;

  
  

  DECLARE cur_1 CURSOR FOR SELECT attribute_id,attribute_value,attribute_order FROM swganh.structure_attribute_defaults WHERE structure_attribute_defaults.structure_type=type_id;
  DECLARE CTerminal CURSOR FOR SELECT * FROM swganh.structure_terminal_link WHERE structure_type = type_id;
  DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET loopEnd = 1;


  SELECT cellcount FROM structure_type_data WHERE structure_type_data.type = type_id LIMIT 1 INTO tmpCells;

  -- The table gives the ids, which never come back. The highest id + 1 was given
  -- again when the newest house had been destroyed, and what still lay in one of
  -- its cells was in the next house then.
  INSERT INTO structures VALUES (NULL, type_id, oX, oY, oZ, oW, inX, inY, inZ, custom_name, privateowner_id, 0, 0, inPlanet, 0);

  SET structureID = LAST_INSERT_ID();

  -- 1 is public: what belongs to a city always is, and a merchant tent
  INSERT INTO houses VALUES (structureID, IF(EXISTS (SELECT 1 FROM structure_type_data t WHERE t.type = type_id AND t.object_string LIKE '%\_merchant\_tent\_%'), 1,
    IFNULL((SELECT k.civic FROM city_structure_kinds k WHERE k.structure_type = type_id), 0)));

  -- One statement: the ids follow each other, also when somebody else builds.
  -- A cell's number in the building is counted from the first one.
  INSERT INTO structure_cells (parent_id)
    WITH RECURSIVE cell (nr) AS (SELECT 1 UNION ALL SELECT nr + 1 FROM cell WHERE nr < tmpCells)
    SELECT structureID FROM cell WHERE nr <= tmpCells;

  IF tmpCells > 0 AND (SELECT MAX(id) - MIN(id) + 1 FROM structure_cells WHERE structure_cells.parent_id = structureID) <> tmpCells THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'The cells of the new house have no consecutive ids';
  END IF;

  SELECT id FROM structure_cells WHERE structure_cells.parent_id = structureID ORDER BY id LIMIT 1 INTO startingCellID;

  SET loopend = 0;

  
  

  SELECT COUNT(*) from structure_terminal_link WHERE id = type_id INTO terminal_count;

  

    OPEN CTerminal;
      REPEAT
      FETCH CTerminal INTO
       final_terminal_id,
       final_terminal_type,
       final_structure_type,
       final_cell_id,
       final_x,
       final_y,
       final_z,
       final_qx,
       final_qy,
       final_qz,
       final_qw;

  
  

  SET TerminalCell = startingCellID + final_cell_id;

      IF NOT loopEnd THEN

        INSERT INTO terminals VALUES (NULL, TerminalCell, final_terminal_type, final_qx, final_qy, final_qz, final_qw, final_x, final_y, final_z, final_planet, NULL, 0, 0, 0, NULL);

      END IF;

    UNTIL loopEnd END REPEAT;

    CLOSE CTerminal;

  

  INSERT INTO structure_admin_data VALUES (NULL, structureID, privateowner_id, 'ADMIN');

 SET loopend = 0;
  OPEN cur_1;
    REPEAT
      FETCH cur_1 INTO attr_id, attr_value, attr_order;
        IF NOT loopEnd THEN
          INSERT INTO structure_attributes VALUES (structureID, attr_id, attr_value, attr_order, NULL);

          SELECT ia.value FROM item_attributes ia WHERE ia.item_id = deed_id AND ia.attribute_id = attr_id INTO t_value;

          IF t_value IS NOT NULL THEN

            UPDATE structure_attributes sa SET sa.value = t_value WHERE sa.structure_id = structureID AND sa.attribute_id = attr_id;

          END IF;
        END IF;
    UNTIL loopEnd END REPEAT;

    CLOSE cur_1;

  
  

  RETURN(structureID);

  END $$

CREATE FUNCTION `sf_TradeLog`(what CHAR(16) CHARSET utf8, listing BIGINT(20) UNSIGNED, payer BIGINT(20) UNSIGNED, payee BIGINT(20) UNSIGNED, paid_cash INT(11), paid_bank INT(11), paid_fee INT(11)) RETURNS bigint(20) SQL SECURITY INVOKER
BEGIN

--
-- Writes a line of the trade log about a listing, as the listing is now. Only
-- called by the other sf_Trade functions, which have locked it, and in the same
-- transaction as what it tells of. Who has to be told of it is noted in trade_mails:
-- the owner, the buyer and the highest bidder. The ChatServer writes the mails
-- (sf_TradeMail).
--
-- When the bidding ends without a winner, the line also has what the highest bidder gets
-- back (payee_id, fee); sf_TradeRelease gives it to him.
--
-- Returns the line's id.
--

  DECLARE bidder_id BIGINT(20) UNSIGNED DEFAULT 0;
  DECLARE line BIGINT(20) UNSIGNED;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT a.bidder_id INTO bidder_id FROM commerce_auction a WHERE a.auction_id = listing;
  IF bidder_id > 0 AND what IN ('withdraw', 'ended', 'missing') THEN
    SELECT h.bidder_id, h.held INTO payee, paid_fee FROM commerce_bidhistory h WHERE h.auction_id = listing AND h.held > 0;
  END IF;

  INSERT INTO trade_log (action, listing_id, item_group, name, place_id, place_kind, owner_id, bidder_id, price, payer_id, payee_id, from_cash, from_bank, fee)
    SELECT what, a.auction_id, a.itemtype, a.name, a.bazaar_id, a.place_kind, a.owner_id, bidder_id, a.price, payer, payee, paid_cash, paid_bank, paid_fee
      FROM commerce_auction a WHERE a.auction_id = listing;

  SET line = LAST_INSERT_ID();
  -- What is taken back or not sold at a vendor only goes to its owner's stockroom.
  -- An offer that nobody wants goes to nobody's stockroom: who made it is told.
  IF what IN ('buy', 'won', 'expired', 'rejected') OR (what = 'ended' AND EXISTS (SELECT 1 FROM commerce_auction a WHERE a.auction_id = listing AND a.type = 4)) OR (what IN ('withdraw', 'ended') AND (SELECT l.place_kind FROM trade_log l WHERE l.id = line) = 0) THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) SELECT l.id, l.owner_id FROM trade_log l WHERE l.id = line;
    IF payer > 0 THEN
      INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, payer);
    END IF;
  END IF;
  IF bidder_id > 0 AND what IN ('withdraw', 'ended', 'missing') THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, bidder_id);
  ELSEIF what = 'outbid' THEN
    INSERT IGNORE INTO trade_mails (log_id, receiver_id) VALUES (line, payee);
  END IF;

  RETURN line;

END $$

CREATE FUNCTION `sf_HarvesterUseMaintenance`(hID BIGINT(20)) RETURNS int(11) SQL SECURITY INVOKER
BEGIN

--
-- One hour's maintenance for a structure of any kind: the chat server runs
-- it hourly for every structure (houses, harvesters, factories...).
-- structure_type_data.maint_cost_wk is per week; the hour's charge is a
-- 168th of it (the status window shows the same rate). It took a 336th,
-- half the hour's charge, which rounded to nothing, and compared the pool
-- with the weekly rate (#39).
--
-- Returns 0 paid from the pool, 1 the pool ran out and the owner's bank
-- paid the rest, 2 nothing left to pay with: the structure loses
-- condition, and a harvester or factory stops, 3 its condition reached 0,
-- 5 not a structure with maintenance.
--
-- In a city the property tax comes on top and goes to its treasury,
-- once the whole hour is paid. The city's own structures are paid by the
-- treasury once a week (docs/CITIES.md), not here.
--

  DECLARE owner BIGINT(20) DEFAULT NULL;
  DECLARE kind INTEGER DEFAULT NULL;
  DECLARE weekly INTEGER DEFAULT NULL;
  DECLARE decayRate INTEGER DEFAULT 0;
  DECLARE maxCondition INTEGER DEFAULT 0;
  DECLARE hourly INTEGER;
  DECLARE poolChar VARCHAR(128) DEFAULT NULL;
  DECLARE pool INTEGER DEFAULT 0;
  DECLARE bank INTEGER DEFAULT 0;
  DECLARE shortfall INTEGER;
  DECLARE struct_condition INTEGER;
  DECLARE city INTEGER UNSIGNED DEFAULT NULL;
  DECLARE is_civic INTEGER DEFAULT 0;
  DECLARE percent INTEGER DEFAULT 0;
  DECLARE tax INTEGER DEFAULT 0;

  -- a missing row leaves the variable as it was
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  -- Locked before anything is read: an owner's structures are charged side by
  -- side, and with what one had read the database refused the other's change
  -- of his bank ("Record has changed since last read"): an hour for free.
  SELECT s.owner, s.type FROM structures s WHERE s.ID = hID INTO owner, kind FOR UPDATE;
  SELECT b.credits FROM banks b WHERE b.id = owner + 4 INTO bank FOR UPDATE;

  SELECT st.maint_cost_wk, st.decay_rate, st.max_condition
    FROM structure_type_data st WHERE st.type = kind INTO weekly, decayRate, maxCondition;
  IF weekly IS NULL OR weekly <= 0 THEN
    RETURN 5;
  END IF;
  SET hourly = CEIL(weekly / 168);
  -- a merchant with Efficiency IV has paid last
  IF EXISTS (SELECT 1 FROM structure_rebates r WHERE r.structure_id = hID) THEN
    SET hourly = CEIL(hourly * IFNULL((SELECT s.value FROM trade_settings s WHERE s.name = 'structure_fee_percent_efficiency'), 100) / 100);
  END IF;

  SELECT k.civic INTO is_civic FROM city_structure_kinds k WHERE k.structure_type = kind;
  IF is_civic THEN
    RETURN 5;
  END IF;
  SELECT c.id, c.property_tax INTO city, percent FROM city_structures cs INNER JOIN player_cities c ON (c.id = cs.city_id) WHERE cs.structure_id = hID;
  IF percent > 0 THEN
    SET tax = GREATEST(1, hourly * percent DIV 100);
    SET hourly = hourly + tax;
  END IF;

  SELECT sa.value FROM structure_attributes sa
    WHERE sa.structure_id = hID AND sa.attribute_id = 382 INTO poolChar;
  SET pool = COALESCE(CAST(poolChar AS SIGNED), 0);

  IF pool >= hourly THEN
    UPDATE structure_attributes sa SET sa.value = CAST(pool - hourly AS CHAR(128))
      WHERE sa.structure_id = hID AND sa.attribute_id = 382;
    IF tax > 0 THEN
      INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'property', tax, owner);
    END IF;
    RETURN 0;
  END IF;

  -- the pool runs out: the bank pays the rest if it can
  SET shortfall = hourly - GREATEST(pool, 0);
  UPDATE structure_attributes sa SET sa.value = '0'
    WHERE sa.structure_id = hID AND sa.attribute_id = 382;

  IF bank >= shortfall THEN
    UPDATE banks SET credits = credits - shortfall WHERE id = owner + 4;
    IF tax > 0 THEN
      INSERT INTO city_ledger (city_id, kind, credits, character_id) VALUES (city, 'property', tax, owner);
    END IF;
    RETURN 1;
  END IF;
  IF bank > 0 THEN
    UPDATE banks SET credits = 0 WHERE id = owner + 4;
    SET shortfall = shortfall - bank;
  END IF;

  -- nothing left to pay with: harvesters and factories stop, and the
  -- structure loses condition (health, down to 0): decay_rate percent of
  -- its maximum per unpaid hour (a factory, 6, lasts about 17 hours; a
  -- small house, 3, about 33). Reconstructed, not from a source: the old
  -- formula took 60% of a factory's condition in an unpaid hour.
  UPDATE harvesters h SET h.active = 0 WHERE h.ID = hID;
  UPDATE factories f SET f.active = 0 WHERE f.ID = hID;
  UPDATE structures s
    SET s.condition = GREATEST(0, CAST(s.condition AS SIGNED) - CEIL(maxCondition * decayRate / 100 * shortfall / hourly))
    WHERE s.ID = hID;

  SELECT s.condition FROM structures s WHERE s.ID = hID INTO struct_condition;
  IF struct_condition <= 0 THEN
    RETURN 3;
  END IF;
  RETURN 2;
END $$

CREATE PROCEDURE `sp_PlanetaryMapLocations`(IN planetname CHAR(32)) SQL SECURITY INVOKER
BEGIN

  ##
  ## Stored Procedure
  ##
  ## Use: CALL sp_PlanetaryMapLocations(planetname);
  ##
  ## Returns: (planet map point list)
  
  DECLARE here INT DEFAULT NULL;
  SELECT planet.planet_id INTO here FROM planet WHERE planet.name = planetname LIMIT 1;

  SELECT
    planetmap.id,
    planetmap.name,
    planetmap.x,
    planetmap.z,
    planetmapcategory.main,
    planetmapcategory.sub,
    IF(EXISTS (SELECT 1 FROM map_manned m WHERE m.place_id = planetmap.id), 1, planetmap.icon)
  FROM planetmap
  INNER JOIN planetmapcategory on
    (planetmap.category_id = planetmapcategory.id)
  WHERE planetmap.planet_id = here

  -- registered cities, with what in them has a place on the map (client, datatables/player/planet_map_cat.iff)
  UNION ALL
  SELECT 343597383680 + c.id, c.name, c.x, c.z, 17, 0, 0 FROM player_cities c WHERE c.planet_id = here AND c.registered = 1
  UNION ALL
  SELECT s.ID, IF(s.name <> '', s.name, CONCAT(c.name, ' ', t.name)), s.x, s.z,
    CASE k.kind WHEN 'bank' THEN 2 WHEN 'cantina' THEN 3 WHEN 'cloning' THEN 5 WHEN 'garage' THEN 6 WHEN 'hospital' THEN 13 WHEN 'shuttleport' THEN 14 ELSE 51 END, 0,
    EXISTS (SELECT 1 FROM map_manned m WHERE m.place_id = s.ID)
  FROM player_cities c INNER JOIN city_structures cs ON (cs.city_id = c.id) INNER JOIN structures s ON (s.ID = cs.structure_id)
  INNER JOIN structure_type_data t ON (t.type = s.Type) INNER JOIN city_structure_kinds k ON (k.structure_type = s.Type)
  WHERE c.planet_id = here AND c.registered = 1 AND k.kind IN ('bank', 'cantina', 'cloning', 'garage', 'hospital', 'shuttleport', 'theater')

  -- "select the mission terminal tab ... ones sitting in the middle of nowhere are towns": registered or not (guide to player cities, 26 Feb 2005)
  UNION ALL
  SELECT 347892350976 + o.id, c.name, o.x, o.z, 41, CASE g.text_key WHEN 'mt_artisan' THEN 21 WHEN 'mt_scout' THEN 22 WHEN 'mt_entertainer' THEN 24
    WHEN 'mt_rebel' THEN 45 WHEN 'mt_imperial' THEN 46 ELSE 44 END, 0
  FROM player_cities c INNER JOIN city_objects o ON (o.city_id = c.id) INNER JOIN city_things g ON (g.id = o.thing)
  WHERE c.planet_id = here AND g.kind = 1 AND o.cell_id = 0 AND g.text_key <> 'mt_bounty_droid'
  UNION ALL
  SELECT 347892350976 + o.id, c.name, o.x, o.z, 19, CASE g.text_key WHEN 'st_brawler' THEN 20 WHEN 'st_artisan' THEN 21 WHEN 'st_scout' THEN 22 WHEN 'st_marksman' THEN 23
    WHEN 'st_entertainer' THEN 24 WHEN 'st_medic' THEN 25 ELSE 0 END, 0
  FROM player_cities c INNER JOIN city_objects o ON (o.city_id = c.id) INNER JOIN city_things g ON (g.id = o.thing)
  WHERE c.planet_id = here AND c.registered = 1 AND g.kind = 2 AND o.cell_id = 0

  -- vendors whose owners pay for it, as long as something is for sale there ("If this vendor is listed on the planetary ad campaign, it will be removed": client, auction.stf)
  UNION ALL
  SELECT v.id, v.name, v.x, v.z, 29, v.map_category, 0 FROM vendors v INNER JOIN vendor_map_categories m ON (m.category = v.map_category)
  WHERE v.planet_id = here AND v.state = 2 AND v.vendor_condition > 0 AND EXISTS (SELECT 1 FROM commerce_auction a WHERE a.bazaar_id = v.id AND a.type = 1);
  
END $$

DELIMITER ;
