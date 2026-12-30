-- /consent (docs/MEDICINE.md, "Consent"): whom a player allows to revive him, to drag him and to paint his droids.
--
-- Run it together with the new ZoneServer. An older one doesn't notice; with a new one without the table consent only lasts
-- until the player leaves the zone. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS character_consent (
  character_id BIGINT UNSIGNED NOT NULL,
  consented_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (character_id, consented_id),
  KEY consented_id (consented_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
