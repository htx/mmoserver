#!/usr/bin/env python3
"""Writes migration 406, the gambling machines of the hotels and casinos (docs/GAMBLING.md):

    python3 tools/reference/gambling_sql.py > mmoserverdb/migrations/406_gambling.sql

Where they stand, and in which room: the client's own worlds (gambling_places.csv, a line for each tangible/gambling/slot and tangible/gambling/wheel of a planet's objects). How the games go is in data/script/games/gambling.cs.
"""
import csv
import os

from village_sql import insert, q

PLANETS = {"corellia": 0, "lok": 4, "naboo": 5, "rori": 6, "talus": 7, "tatooine": 8}

HEAD = """-- Gambling: the Lugjack machines and Jubilee Wheels of the hotels and casinos can be used (docs/GAMBLING.md), written by tools/reference/gambling_sql.py:
-- edit that, not this. Where they stand, their commands, and how a player pays.
--
-- Safe to run twice; without it there are no games.
USE swganh;

CREATE TABLE IF NOT EXISTS gambling_machines (
  id BIGINT(20) UNSIGNED NOT NULL PRIMARY KEY COMMENT 'its number in the client''s world',
  planet_id INT(10) UNSIGNED NOT NULL,
  cell_id BIGINT(20) UNSIGNED NOT NULL,
  game ENUM('lugjack', 'wheel') NOT NULL,
  x FLOAT NOT NULL,
  y FLOAT NOT NULL,
  z FLOAT NOT NULL,
  KEY planet_id (planet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='gambling: where the machines stand';

-- The client's three commands for them; they also start the script, in every zone.
UPDATE command_table SET scripthook = 'script/games/gambling.cs' WHERE id IN (40, 359, 370) AND commandname IN ('bet', 'joinGame', 'leaveGame');
"""


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    print(HEAD)
    with open(os.path.join(here, "gambling_places.csv"), encoding="utf-8") as file:
        rows = [(int(r["id"]), PLANETS[r["planet"]], int(r["cell"]), q(r["game"]), float(r["x"]), float(r["y"]), float(r["z"])) for r in csv.DictReader(file)]
    print("DELETE FROM gambling_machines;")
    insert("gambling_machines", "id, planet_id, cell_id, game, x, y, z", rows)
    with open(os.path.join(here, "../../mmoserverdb/swganh/functions/sf_PlayerCharge.sql"), encoding="utf-8") as file:
        text = file.read()
    print(text[text.index("DROP FUNCTION"):text.index("DELIMITER ;")] + "DELIMITER ;\n")


if __name__ == "__main__":
    main()
