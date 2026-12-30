#!/usr/bin/env python3
"""Generate migration 361_wild_armor.sql: armour, resistances and poisons of the wild creatures.

    python3 -I tools/reference/wild_armor_sql.py npcs.tsv dna.tsv > mmoserverdb/migrations/361_wild_armor.sql

npcs.tsv and dna.tsv as for wild_creatures_sql.py, from a database at migration 360. wild_armor.csv has what the swganh wiki's pages of the species
say: "*30" is a special protection of 30 percent, "30" the plain one of its hide, "-" vulnerable. attack_1 and attack_2 are filled where the wiki has
another poison or disease than we had. The rating isn't on those pages. Players wrote it down in 2004 and 2005: none up to level 45, light from 46,
medium from 94 and heavy for the largest, with hardly an exception. The DNA's resistances and attacks are the creature's own now; before they were
made up from averages (dna_creatures_sql.py).
"""
import csv
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dna_creatures_sql as dna     # noqa: E402

LINES = {"*": "cat_armor_special_protection", "-": "cat_armor_vulnerability", "": "cat_armor_effectiveness"}


def quoted(value):
    return "'%s'" % value.replace("'", "''")


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    npcs = {}
    for line in open(sys.argv[1]):
        kind, name, level, _, _, text = line.rstrip("\n").split("\t")
        npcs[kind] = (name, int(level), dict(p.split("=", 1) for p in text.split(";") if "=" in p))
    samples = {l.split("\t")[0]: l.rstrip("\n").split("\t") for l in open(sys.argv[2])}
    kinds, lines, attacks, changed = [], [], [], []
    for row in csv.DictReader(open(os.path.join(HERE, "wild_armor.csv"), encoding="utf-8")):
        kind = row["id"]
        name, level, now = npcs[kind]
        assert name == row["name"], kind
        kinds.append(kind)
        lines.append((kind, "armor_rating", row["rating"]))
        resists, specials, plain = [], 0, 0
        for i, resist in enumerate(dna.RESISTS):
            cell = row[resist]
            if not cell:
                resists.append(0)
                continue
            how = cell[0] if cell[0] in "*-" else ""
            lines.append((kind, "%s.armor_eff_%s" % (LINES[how], resist), "-" if how == "-" else cell.lstrip("*")))
            percent = -99 if how == "-" else min(int(cell.lstrip("*")), 60 if i < 2 else 100)
            resists.append(percent)
            specials |= (how == "*") << i
            plain = max(plain, percent if how == "" else 0)
        mine = {}
        for which in "12":
            mine[which] = row["attack_" + which] or now.get("spec_atk_" + which, "")
            if row["attack_" + which]:
                attacks.append((kind, "spec_atk_" + which, row["attack_" + which]))
        if kind in samples:
            old = samples[kind]
            armored = row["rating"] != "None"
            values = list(old[1:])
            values[1] = "500" if armored else str(max(10 * plain, 1))
            values[10:20] = [str(r) for r in resists] + [str(specials), "1" if armored else "0"]
            values[21:23] = ["" if a in ("", "None") else dna.ATTACKS.get(a, a) for a in (mine["1"], mine["2"])]
            if values != old[1:]:
                changed.append("(%s,%s,%s,%s,%s)" % (kind, values[1], ",".join(values[10:20]), quoted(values[21]), quoted(values[22])))

    def put(rows, size=6):
        out = ["(%s,%s,%s)" % (k, quoted(n), quoted(v)) for k, n, v in rows]
        return ",\n".join("  " + ",".join(out[i:i + size]) for i in range(0, len(out), size))

    print("""-- Armour, resistances and poisons of the wild creatures (KNOWN_ISSUES #300, docs/SPAWNS.md "How strong they are").
-- Written by tools/reference/wild_armor_sql.py and wild_armor.csv: change those, not this.
--
-- Nearly none had any. Those of quests and theme parks stay as they are. Data only: it works with an older ZoneServer as well (which doesn't show in
-- the examine window what a creature is vulnerable to); restart the zones after it. Safe to run twice.
USE swganh;

CREATE TEMPORARY TABLE wild_lines (npc_id BIGINT UNSIGNED NOT NULL, name VARCHAR(64) NOT NULL, value VARCHAR(32) NOT NULL, PRIMARY KEY (npc_id, name)) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO wild_lines VALUES
%s;
DELETE v FROM non_persistent_npc_attributes v JOIN attributes a ON a.id = v.attribute_id JOIN (SELECT DISTINCT npc_id FROM wild_lines) w ON w.npc_id = v.npc_id
  WHERE a.name = 'armor_rating' OR a.name LIKE 'cat\\_armor\\_%%';
INSERT INTO wild_lines VALUES
%s;
INSERT INTO non_persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT w.npc_id, a.id, w.value, 0 FROM wild_lines w JOIN attributes a ON a.name = w.name ON DUPLICATE KEY UPDATE value = VALUES(value);
DROP TEMPORARY TABLE wild_lines;

-- What DNA they have: the resistances, whether it is armoured, and the attacks are those of the creature itself.
CREATE TEMPORARY TABLE wild_dna (
  kind BIGINT UNSIGNED NOT NULL PRIMARY KEY, fortitude FLOAT, kinetic INT, energy INT, blast INT, stun INT, heat INT, cold INT, acid INT, electrical INT, specials INT, armored INT,
  attack_1 VARCHAR(32), attack_2 VARCHAR(32)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO wild_dna VALUES
%s;
UPDATE dna_creatures c JOIN wild_dna w ON w.kind = c.kind
  SET c.fortitude = w.fortitude, c.kinetic = w.kinetic, c.energy = w.energy, c.blast = w.blast, c.stun = w.stun, c.elemental_heat = w.heat, c.elemental_cold = w.cold,
    c.elemental_acid = w.acid, c.elemental_electrical = w.electrical, c.specials = w.specials, c.armored = w.armored, c.attack_1 = w.attack_1, c.attack_2 = w.attack_2;
DROP TEMPORARY TABLE wild_dna;""" % (put(lines, 4), put(attacks, 4), ",\n".join("  " + c for c in changed)))


if __name__ == "__main__":
    main()
