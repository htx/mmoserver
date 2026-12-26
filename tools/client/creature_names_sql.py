#!/usr/bin/env python3
"""Writes the names of creatures whose key isn't their name (as 204_creature_names.sql).

    creature_names_sql.py <string/en/mob/creature_names.stf> <keys.tsv>

keys.tsv: the creatures' names the server uses, one in a line:
    SELECT DISTINCT stf_variable_id FROM non_persistent_npcs WHERE stf_file_id = 'mob/creature_names'
The zone makes "a flesh eating chuba" of "flesh_eating_chuba" itself (src/Common/ScoutRules.h, NameFromKey);
only the others are written: "womprat" is "a womp rat".
"""
import os
import subprocess
import sys


def from_key(key):
    words = key.replace('_', ' ')
    return ('an ' if words[:1] in 'aeiou' else 'a ') + words


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    reader = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'stf.py')
    lines = subprocess.run([sys.executable, reader, sys.argv[1]], check=True, capture_output=True, text=True).stdout.splitlines()
    names = dict(line.split('\t', 1) for line in lines if '\t' in line)
    with open(sys.argv[2]) as file:
        keys = sorted({line.strip() for line in file if line.strip()})
    rows = ["  ('%s', '%s')" % (key, names[key].replace("'", "''")) for key in keys if key in names and names[key] != from_key(key)]
    print("""-- What a ranger's /areatrack calls the creatures whose key isn't their name (docs/SCOUT.md). From the client's
-- string/en/mob/creature_names.stf, written by tools/client/creature_names_sql.py. Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS creature_names (
  stf_name VARCHAR(64) NOT NULL,
  name VARCHAR(128) NOT NULL,
  PRIMARY KEY (stf_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

INSERT IGNORE INTO creature_names (stf_name, name) VALUES""")
    print(',\n'.join(rows) + ';')


if __name__ == '__main__':
    main()
