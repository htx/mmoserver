-- Where armour is worn, and what kind some weapons are, as the client's data has it
-- (docs/KNOWN_ISSUES.md #83 and #84).
--
-- Run it with the new ZoneServer, which finds the armour of each part of the body by
-- these slots; the zones read them when a player logs in. Safe to run twice.
USE swganh;

START TRANSACTION;

-- ---------------------------------------------------------------- Slots

-- The bits of item_types.equipSlots (CreatureEquipSlot).
SET @bicep_l = 8, @bicep_r = 16, @bracer_lower = 32 + 64, @bracer_upper_l = 128, @bracer_upper_r = 256,
    @chest1 = 512, @chest2 = 1024, @chest3 = 2048 + 4096, @eyes = 131072, @gloves = 262144, @hat = 1048576,
    @mouth = 33554432, @pants1 = 134217728, @pants2 = 268435456;

-- From the slot arrangements the client's object templates name
-- (arrangementDescriptorFilename, abstract/slot/arrangement/wearables/). Of the armour
-- these 39 pieces were different.
DROP TEMPORARY TABLE IF EXISTS right_slots;
CREATE TEMPORARY TABLE right_slots (
  item_type INT UNSIGNED NOT NULL PRIMARY KEY,
  slots BIGINT UNSIGNED NOT NULL
) AS
SELECT id AS item_type,
       CASE
         -- They had the shirts' slot, so no shirt could be worn under them. A Wookiee's
         -- goes over the head and the upper arms.
         WHEN object_string LIKE '%/armor/kashyyykian\_%\_chest\_plate.iff'
           THEN @chest1 + @chest2 + @chest3 + @hat + @mouth + @bicep_l + @bicep_r
         WHEN object_string LIKE '%/armor/%chest\_plate%' THEN @chest2
         WHEN object_string LIKE '%/shared\_armor\_ubese\_jacket%' THEN @chest2 + @bicep_l + @bicep_r
         -- Their gloves reach over the forearm, the bracers lie above them.
         WHEN object_string LIKE '%\_bracer\_l.iff' THEN @bracer_upper_l
         WHEN object_string LIKE '%\_bracer\_r.iff' THEN @bracer_upper_r
         WHEN object_string LIKE '%\_gloves.iff' THEN @gloves + @bracer_lower
         WHEN object_string LIKE '%\_helmet.iff' THEN @hat + @eyes + @mouth
         WHEN object_string LIKE '%\_leggings.iff' THEN @pants1
         -- Clothes that go under the armour: shirt and trousers in one, and bustiers.
         -- They had the slot the chest plates have now.
         WHEN object_string LIKE '%bodysuit\_%'
           THEN @chest1 + @bicep_l + @bicep_r + @bracer_upper_l + @bracer_upper_r + @pants1 + @pants2
         ELSE @chest1
       END AS slots
  FROM item_types
 WHERE object_string LIKE 'object/tangible/wearables/armor/%chest\_plate%'
    OR object_string LIKE 'object/tangible/wearables/armor/ubese/shared\_armor\_ubese\_jacket%'
    OR object_string REGEXP '^object/tangible/wearables/armor/(chitin|ris)/.*_(bracer_[lr]|gloves)\\.iff$'
    OR object_string IN ('object/tangible/wearables/armor/zam/shared_armor_zam_wesell_gloves.iff',
                         'object/tangible/wearables/armor/chitin/shared_armor_chitin_s01_helmet.iff',
                         'object/tangible/wearables/armor/bone/shared_armor_bone_s01_helmet.iff')
    OR object_string LIKE 'object/tangible/wearables/armor/ithorian\_%\_leggings.iff'
    OR object_string LIKE 'object/tangible/wearables/%bodysuit\_%'
    OR object_string LIKE 'object/tangible/wearables/bustier/%';

UPDATE item_types t
  JOIN right_slots r ON r.item_type = t.id
   SET t.equipSlots = r.slots;

-- What a player wears that no longer goes with one of these pieces (a vest on the
-- chest plate, a bicep plate on the Ubese jacket) goes into his inventory, as when he
-- puts the piece on. Of two of these pieces the older one stays. A Wookiee's
-- chest plate and a hat can't both be worn, and so on: the zone would forget one of them.
DROP TEMPORARY TABLE IF EXISTS worn_pieces;
CREATE TEMPORARY TABLE worn_pieces (
  item_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
  wearer BIGINT UNSIGNED NOT NULL,
  slots BIGINT UNSIGNED NOT NULL,
  KEY (wearer)
) AS
SELECT i.id AS item_id, i.parent_id AS wearer, r.slots
  FROM items i
  JOIN characters c ON c.id = i.parent_id
  JOIN right_slots r ON r.item_type = i.item_type;

DROP TEMPORARY TABLE IF EXISTS put_away;
CREATE TEMPORARY TABLE put_away (item_id BIGINT UNSIGNED NOT NULL PRIMARY KEY, inventory BIGINT UNSIGNED NOT NULL) AS
SELECT DISTINCT i.id AS item_id, i.parent_id + 1 AS inventory
  FROM worn_pieces w
  JOIN items i ON i.parent_id = w.wearer AND i.id <> w.item_id
  JOIN item_types t ON t.id = i.item_type
  LEFT JOIN right_slots r ON r.item_type = i.item_type
 WHERE (CAST(t.equipSlots AS UNSIGNED) & w.slots) <> 0
   AND (r.item_type IS NULL OR w.item_id < i.id);

UPDATE items i
  JOIN put_away p ON p.item_id = i.id
  JOIN inventories v ON v.id = p.inventory
   SET i.parent_id = p.inventory;

-- ---------------------------------------------------------------- Weapons

-- The weapon_group (weapon_groups) decides the skill, the specials, and whether the
-- holder blocks, dodges or counters. These had none or that of another kind. The kind
-- is that of the client's object template, its folder, base and model.
DROP TEMPORARY TABLE IF EXISTS right_groups;
CREATE TEMPORARY TABLE right_groups (
  object_string CHAR(255) NOT NULL PRIMARY KEY,
  weapon_group INT UNSIGNED NOT NULL
);
INSERT INTO right_groups VALUES
  -- None: like the Gaderiffi Baton it has the model of, which One-Handed Weapons I
  -- teaches (datatables/skill/skills.iff, cert_baton_gaderiffi).
  ('object/weapon/melee/baton/shared_victor_baton_gaderiffi.iff', 2),
  -- None: thrown, like the other grenades.
  ('object/weapon/ranged/grenade/shared_grenade_poison.iff', 1024),
  -- Two-handed. "A razor knuckler", held and heard as the vibroknuckler
  -- (client_melee_knuckler.cdf), which Novice Teras Kasi Artist teaches.
  ('object/weapon/melee/special/shared_blacksun_razor.iff', 1),
  -- Two-handed. Among the one-handed swords, the first two with their models; a player's
  -- loot list has "Nyax Sword (1hd Sword With DOT Effect)".
  ('object/weapon/melee/sword/shared_sword_nyax.iff', 2),
  ('object/weapon/melee/sword/shared_sword_curved_nyax.iff', 2),
  ('object/weapon/melee/sword/shared_bestine_quest_sword.iff', 2),
  -- A carbine. "This weapon requires Rifleman Counter-Sniping II to use"
  -- (string/en/weapon_detail.stf).
  ('object/weapon/ranged/rifle/shared_rifle_tenloss_dxr6_disruptor_loot.iff', 16),
  -- A rifle, the only heavy weapon that was.
  ('object/weapon/ranged/heavy/shared_heavy_particle_beam.iff', 512);

-- For new ones and those there are.
UPDATE item_family_attribute_defaults d
  JOIN attributes a ON a.id = d.attribute_id AND a.name = 'weapon_group'
  JOIN item_types t ON t.id = d.item_type_id
  JOIN right_groups g ON g.object_string = t.object_string
   SET d.attribute_value = g.weapon_group;
UPDATE item_attributes ia
  JOIN attributes a ON a.id = ia.attribute_id AND a.name = 'weapon_group'
  JOIN items i ON i.id = ia.item_id
  JOIN item_types t ON t.id = i.item_type
  JOIN right_groups g ON g.object_string = t.object_string
   SET ia.value = g.weapon_group;

COMMIT;

DROP TEMPORARY TABLE right_slots, worn_pieces, put_away, right_groups;
