#!/usr/bin/env python3
"""Writes migration 376, the councils of the Jedi, their enclaves and ranks (docs/JEDI.md), and the copies of its functions that a new installation takes:

    python3 tools/reference/councils_sql.py > mmoserverdb/migrations/376_councils.sql
    python3 tools/reference/councils_sql.py --functions        # mmoserverdb/swganh/functions/sf_Council*.sql
    python3 tools/reference/councils_sql.py --names > data/script/jedi/council_names.cs

The sentinels are as the swganh wiki has them ("A Dark Jedi Sentinel NPC", "A Light Jedi Sentinel NPC").
"""
import os
import sys

from knights_sql import KINDS, NAMES
from village_sql import SABER, insert, names, people, person, q

HERE = os.path.dirname(os.path.abspath(__file__))
FIRST = 25171

HEAD = """-- The councils of the Jedi (docs/JEDI.md, "The enclaves", "The ranks"), written by tools/reference/councils_sql.py: edit that, not this. Who belongs to them and with which
-- rank, votes and challenges, the robes, and who stands in the enclaves. data/script/jedi/councils.cs and enclaves.cs do the rest.
--
-- Needs migrations 253, 256, 367, 369 and 375. Safe to run twice; without it there are no councils, and the trials of a knight end with a title.
USE swganh;

CREATE TABLE IF NOT EXISTS council_members (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  side TINYINT UNSIGNED NOT NULL COMMENT '1 light, 2 dark',
  `rank` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 to 11; his skills follow it',
  joined_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'seconds since 1970, as all times here',
  duty_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when his rank costs experience again',
  demoted_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when he has demoted somebody last',
  challenged_at BIGINT(20) NOT NULL DEFAULT 0 COMMENT 'when he has called for a vote of no confidence last',
  PRIMARY KEY (character_id), KEY seats (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='The knights of both councils';

CREATE TABLE IF NOT EXISTS council_dues (
  id BIGINT(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  character_id BIGINT(20) UNSIGNED NOT NULL,
  experience INT NOT NULL DEFAULT 0 COMMENT 'of the ranks, that he gets or loses',
  subject VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'of a mail, "file:key"; empty: none',
  body VARCHAR(80) NOT NULL DEFAULT '' COMMENT '"file:key"',
  target VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its %TT',
  you VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its %TU',
  other VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'its %TO: a text, or "@file:key"',
  number INT NOT NULL DEFAULT 0 COMMENT 'its %DI',
  created_at BIGINT(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY who (character_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='What a knight gets as soon as he is in the game';

CREATE TABLE IF NOT EXISTS council_votes (
  side TINYINT UNSIGNED NOT NULL,
  `rank` TINYINT UNSIGNED NOT NULL,
  phase TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 petitions, 2 voting, 3 those who have won can accept',
  ends_at BIGINT(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='What is going on for the places of a rank; no row: nothing';

CREATE TABLE IF NOT EXISTS council_petitions (
  character_id BIGINT(20) UNSIGNED NOT NULL,
  side TINYINT UNSIGNED NOT NULL,
  `rank` TINYINT UNSIGNED NOT NULL,
  votes INT NOT NULL DEFAULT 0,
  won TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1: he can accept, 2: he can as soon as there is a place',
  PRIMARY KEY (character_id), KEY vote (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Who wants to have the next rank';

CREATE TABLE IF NOT EXISTS council_ballots (
  vote INT UNSIGNED NOT NULL COMMENT 'side x 100 + rank; or 1000 + a challenge',
  voter_id BIGINT(20) UNSIGNED NOT NULL,
  PRIMARY KEY (vote, voter_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Who has voted already';

CREATE TABLE IF NOT EXISTS council_challenges (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  side TINYINT UNSIGNED NOT NULL COMMENT '1: a vote of no confidence, 2: in the arena',
  `rank` TINYINT UNSIGNED NOT NULL COMMENT 'the one that is challenged',
  challenger_id BIGINT(20) UNSIGNED NOT NULL,
  target_id BIGINT(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'the member it is about; in the arena: who has accepted',
  ends_at BIGINT(20) NOT NULL,
  votes_for INT NOT NULL DEFAULT 0,
  votes_against INT NOT NULL DEFAULT 0,
  PRIMARY KEY (id), KEY open (side, `rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Challenges that aren''t decided yet';

CREATE TABLE IF NOT EXISTS council_scores (
  `rank` TINYINT UNSIGNED NOT NULL,
  score INT NOT NULL DEFAULT 0 COMMENT '0, or less for each period without enough of an answer',
  issued INT NOT NULL DEFAULT 0 COMMENT 'challenges in this period',
  answered INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`rank`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='How the ranks of the dark council meet their challenges';

CREATE TABLE IF NOT EXISTS council_kills (
  killer_id BIGINT(20) UNSIGNED NOT NULL,
  victim_id BIGINT(20) UNSIGNED NOT NULL,
  killed_at BIGINT(20) NOT NULL,
  PRIMARY KEY (killer_id, victim_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='Whom somebody has had rank experience for already';
"""

FUNCTIONS = {
    "sf_CouncilTake": """CREATE FUNCTION `sf_CouncilTake`(who BIGINT(20) UNSIGNED, wanted INT, places INT) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Takes the place in the next rank that he has won. 1: it is his now; 0: he hasn't won it, has another rank meanwhile, or there is no place, and nothing has changed.
--

  DECLARE his_side INT DEFAULT NULL;
  DECLARE taken INT DEFAULT 0;

  SELECT m.side INTO his_side FROM council_members m INNER JOIN council_petitions p ON (p.character_id = m.character_id AND p.side = m.side)
   WHERE m.character_id = who AND m.`rank` = wanted - 1 AND p.`rank` = wanted AND p.won > 0 FOR UPDATE;
  IF his_side IS NULL THEN
    RETURN 0;
  END IF;
  SELECT COUNT(*) INTO taken FROM council_members m WHERE m.side = his_side AND m.`rank` = wanted FOR UPDATE;
  IF taken >= places THEN
    RETURN 0;
  END IF;
  UPDATE council_members SET `rank` = wanted, duty_at = UNIX_TIMESTAMP() + 86400 WHERE character_id = who;
  DELETE FROM council_petitions WHERE character_id = who;

  RETURN 1;

END $$""",
    "sf_CouncilFall": """CREATE FUNCTION `sf_CouncilFall`(who BIGINT(20) UNSIGNED, was INT, falls_to INT) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Another rank than he has, without asking for a place: demoted, or by the arena. 1: done; 0: he hasn't got that rank any more. What he had asked for or won is over,
-- and so is a vote against him.
--

  UPDATE council_members SET `rank` = falls_to WHERE character_id = who AND `rank` = was;
  IF ROW_COUNT() < 1 THEN
    RETURN 0;
  END IF;
  DELETE FROM council_petitions WHERE character_id = who;

  RETURN 1;

END $$""",
    "sf_CouncilDue": """CREATE FUNCTION `sf_CouncilDue`(due BIGINT(20) UNSIGNED) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- Takes one of council_dues away. 1: it was there, and is to be given now, by who has asked; 0: somebody else has given it.
--

  DELETE FROM council_dues WHERE id = due;

  RETURN ROW_COUNT() > 0;

END $$""",
    "sf_CouncilVote": """CREATE FUNCTION `sf_CouncilVote`(ballot INT UNSIGNED, voter BIGINT(20) UNSIGNED) RETURNS tinyint(1) SQL SECURITY INVOKER
BEGIN

--
-- One vote for each: 1, he hadn't voted there yet; 0, he had.
--

  INSERT IGNORE INTO council_ballots (vote, voter_id) VALUES (ballot, voter);

  RETURN ROW_COUNT() > 0;

END $$""",
}


def function(name):
    return f"DROP FUNCTION IF EXISTS `{name}`;\n\nDELIMITER $$\n\n{FUNCTIONS[name]}\n\nDELIMITER ;\n"


def sentinel(model, name, faction):
    values = {"creature_damage_min": 2645, "creature_damage_max": 5000, "creature_tohit": 100, "creature_xp": 45, "creature_weapon": SABER, "creature_humanoid": 1, "killer": 1,
              "creature_group_assist": 1, "creature_damage_max_range": 5, "armor_rating": "Heavy"}
    # vulnerable to lightsabers only
    values.update({"cat_armor_vulnerability.armor_eff_restraint" if kind == "lightsaber" else f"cat_armor_special_protection.armor_eff_{NAMES.get(kind, kind)}": "-" if kind == "lightsaber" else 95
                   for kind in KINDS})
    return dict(model="dressed_" + model, name=name, talk="", level=300, ham=(1106000, 1352000), more=values, side=faction)


PEOPLE = {
    "LightTrainer": person("jedi_trainer_old_human_male_01", "commoner"),
    "DarkTrainer": person("jedi_trainer_nikto_male_01", "commoner"),
    "LightSentinel": sentinel("jedi_trainer_twilek_female_01", "light_jedi_sentinel", 2),
    "DarkSentinel": sentinel("dark_jedi_human_male_01", "dark_jedi_sentinel", 3),
}
NPC = {key: FIRST + n for n, key in enumerate(PEOPLE)}
ROBES = {1: "light", 2: "dark"}
# the ranks that have a title have a robe: "Dark Jedi Robe (Rank Member)", "Jedi Robe (Arbiter)" (swganh wiki); which is whose: by their numbers
RANKS = {"s01": "novice", "s02": "rank_01", "s03": "rank_05", "s04": "rank_08", "s05": "rank_10"}

SETTINGS = [
    ("council_petition_seconds", 86400, "from the first petition for a place until it is voted on: \"after 1 day of open petitioning\", players' guide, January 2005"),
    ("council_vote_seconds", 86400, "voting: \"have 1 day to vote\", the same"),
    ("council_accept_seconds", 86400, "\"given 1 day to accept the promotion\", the same"),
    ("council_petitions", 20, "who can petition for one rank at the same time; our own choice"),
    ("council_duty_seconds", 86400, "how often a rank costs experience: each day (client, force_rank)"),
    ("council_duty", 100, "experience for each rank then: \"FRS Maintenance Cost = rank x 100\", the same guide"),
    ("council_missed_vote", 100, "for each rank of the vote, of whoever hasn't voted; our own choice"),
    ("council_demote_seconds", 86400, "between two whom one demotes; our own choice"),
    ("council_demote_cost", 1000, "for each rank of the demoted; our own choice"),
    ("council_confidence_seconds", 86400, "a vote of no confidence is open; our own choice"),
    ("council_confidence_again_seconds", 604800, "\"a player can only issue one challenge a week\", the same guide"),
    ("council_confidence_cost", 1000, "for each rank: client, force_rank (the guide has 2,000 in all)"),
    ("council_confidence_most", 10, "such votes at the same time in a council; our own choice"),
    ("council_answer_seconds", 3600, "\"the rank you are challenging has 60 minutes to answer\": client, pvp_rating"),
    ("council_period_seconds", 108000, "\"a challenge period (which occurs once every 30 hours)\": the same"),
    ("council_closed_seconds", 21600, "at its end, in which the arena is closed; our own choice"),
    ("council_score", 8, "at so many points less than nothing a rank is demoted: the same"),
    ("council_lost_challenge", 1000, "for each rank, what a challenger loses who is beaten or not there; our own choice"),
    ("council_kill", 750, "rank experience of a kill among the lowest: \"around 750 Rank XP\", February 2005"),
    ("council_kill_rank", 250, "more for each rank of the dead; our own choice"),
    ("council_kill_most", 5000, "\"the cap of 5,000 per kill\", the same"),
    ("council_kill_again_seconds", 259200, "until the same one counts again, if nobody else did meanwhile: \"3 days\", the same guide"),
    ("council_kill_list", 20, "or so many others: \"bumping\"; the number is our own choice"),
]


def main():
    if "--names" in sys.argv:
        names("councils_sql.py", (("CouncilPeople", "Who stands in the enclaves (non_persistent_npcs).", NPC),))
        return
    if "--functions" in sys.argv:
        folder = os.path.join(HERE, "..", "..", "mmoserverdb", "swganh", "functions")
        frame = open(os.path.join(folder, "sf_CrystalTune.sql"), encoding="utf-8").read()
        start, end = frame.index("--\n-- Definition"), frame.index("DELIMITER ;\n") + len("DELIMITER ;\n")
        for name in FUNCTIONS:
            open(os.path.join(folder, name + ".sql"), "w", encoding="utf-8").write(frame[:start] + f"--\n-- Definition of function `{name}`\n--\n\n" + function(name) + frame[end:])
        return
    print(HEAD)
    for name in FUNCTIONS:
        print(function(name))
    people(PEOPLE, NPC, {})
    sides = {who.get("side"): NPC[key] for key, who in PEOPLE.items() if who.get("side")}
    print("-- the sentinels fight for their council's side")
    print("\n".join(f"UPDATE non_persistent_npcs SET faction = {side} WHERE id = {npc};" for side, npc in sides.items()) + "\n")
    print("-- The robes: who may wear them, \"+10 regen bonus from Jedi Robes\", and none of them wears out or can be given away.")
    for side in ROBES.values():
        for robe, rank in RANKS.items():
            print(f"""INSERT IGNORE INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT 7, t.id, a.id, CASE a.name WHEN 'skill_required' THEN '@skl_n:force_rank_{side}_{rank}' WHEN 'jedi_robe_regen' THEN '10' ELSE '1' END, '', 7, 0 FROM item_types t
    INNER JOIN attributes a ON (a.name IN ('skill_required', 'jedi_robe_regen', 'no_wear', 'no_trade')) WHERE t.object_string = 'object/tangible/wearables/robe/shared_robe_jedi_{side}_{robe}.iff';""")
    print("""
-- The padawan's says so in the same way now ("Required Skill"), also those that somebody has.
UPDATE item_family_attribute_defaults f INNER JOIN attributes a ON (a.id = f.attribute_id AND a.name = 'skill_required') SET f.attribute_value = '@skl_n:force_title_jedi_rank_02' WHERE f.attribute_value = 'force_title_jedi_rank_02';
UPDATE item_attributes v INNER JOIN attributes a ON (a.id = v.attribute_id AND a.name = 'skill_required') SET v.value = '@skl_n:force_title_jedi_rank_02' WHERE v.value = 'force_title_jedi_rank_02';
""")
    insert("jedi_settings", "name, value, source", [(q(n), v, q(why)) for n, v, why in SETTINGS])
    print("-- /showCouncilRank tells the scripts of the Jedi, which /checkForceStatus starts in every zone (migration 367).")
    print("UPDATE command_table SET scripthook = 'script/jedi/path.cs' WHERE commandname = 'showCouncilRank';")


if __name__ == "__main__":
    main()
