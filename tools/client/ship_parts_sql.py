#!/usr/bin/env python3
"""Write what the client knows of ships' parts as things (migration 286_ship_parts.sql).

    python3 -I tools/client/ship_parts_sql.py <extracted folder> > mmoserverdb/migrations/286_ship_parts.sql

<extracted folder> has the client's datatables/space and object/tangible/ship,
taken out of your own Publish 14 client with `tools/client/tre.py extract`.
Nothing else is stored in the repository.
"""

import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import datatable  # noqa: E402

FIRST_TYPE = 8001
FAMILY = 26                                         # item_families: ship

# item_types.bazaar_category, as those that a shipwright makes have
CATEGORIES = {"reactor": 1073741825, "engine": 1073741826, "shield": 1073741827, "armor": 1073741828, "weapon": 1073741837, "capacitor": 1073741830,
              "booster": 1073741831, "droid_interface": 1073741832}

HEAD = """-- Ships' parts as things that can be carried (docs/SPACE.md, "Parts"): what each is called, and which certificate it needs. Written by
-- tools/client/ship_parts_sql.py from the Publish 14 client's templates: edit that, not this.
--
-- Needs migration 280. Safe to run twice.
USE swganh;

ALTER TABLE ship_components
  ADD COLUMN IF NOT EXISTS level TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 to 10: the certificate it needs (cert_ordnance_level...); 0: none';
"""


def text(value):
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


class Templates:
    """The client's object templates: names and certificates, with what they have from those they come from."""

    def __init__(self, folder):
        self.folder, self.read = folder, {}

    def get(self, path):
        if path in self.read:
            return self.read[path]
        try:
            with open(os.path.join(self.folder, path), "rb") as f:
                data = f.read()
        except FileNotFoundError:
            return self.read.setdefault(path, {})
        own = {}
        for base in re.findall(rb"XXXX\x00\x00\x00.(object/[\w/]+\.iff)\x00", data, re.S):
            if base.decode() != path:
                own = dict(self.get(base.decode()))
                break
        for name, key in ((b"objectName", "name"), (b"detailedDescription", "detail")):
            found = re.search(name + rb"\x00\x01\x01([\w/]+)\x00\x01([\w.]+)\x00", data)
            if found:
                own[key] = (found[1].decode(), found[2].decode())
        levels = re.findall(rb"cert_ordnance_level(\w+)", data)
        if levels:
            own["level"] = max(10 if v == b"ten" else int(v) for v in levels)
        return self.read.setdefault(path, own)


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    folder = sys.argv[1]
    templates = Templates(folder)
    columns, rows = datatable.read(os.path.join(folder, "datatables/space/ship_components.iff"))
    levels, types, seen = {}, [], set()
    for row in (dict(zip(columns, r)) for r in rows):
        name, model = row["name"], row["shared_object_template"] or ""
        if name in seen or not model:
            continue
        seen.add(name)
        t = templates.get(model)
        if t.get("level"):
            levels.setdefault(t["level"], []).append(name)
        if "name" in t and row["component_type"] in CATEGORIES:
            types.append((model, t["name"], t.get("detail", t["name"]), CATEGORIES[row["component_type"]]))
    print(HEAD)
    for level in sorted(levels):
        print("UPDATE ship_components SET level = %d WHERE name IN (\n  %s);" % (level, wrapped([text(n) for n in levels[level]])))
    print("""
-- those that the server had no kind of thing for: the ones that are found
DROP TEMPORARY TABLE IF EXISTS new_types;
CREATE TEMPORARY TABLE new_types (id INT UNSIGNED NOT NULL PRIMARY KEY, object_string VARCHAR(255) NOT NULL, stf_name VARCHAR(128) NOT NULL, stf_file VARCHAR(128) NOT NULL,
  detail VARCHAR(128) NOT NULL, detail_file VARCHAR(128) NOT NULL, category INT NOT NULL) DEFAULT CHARSET=utf8;
INSERT INTO new_types VALUES""")
    print(",\n".join("  (%d, %s, %s, %s, %s, %s, %d)" % (FIRST_TYPE + i, text(m), text(n[1]), text(n[0]), text(d[1]), text(d[0]), c) for i, (m, n, d, c) in enumerate(types)) + ";")
    print("""
INSERT IGNORE INTO item_types (id, object_string, stf_name, stf_file, stf_detail_name, stf_detail_file, bazaar_category, equipSlots, equipRestrictions, complete, b_isSitable, container)
  SELECT n.id, n.object_string, n.stf_name, n.stf_file, n.detail, n.detail_file, n.category, '0', 0, 'No', 0, 0 FROM new_types n
   WHERE NOT EXISTS (SELECT 1 FROM item_types t WHERE t.object_string = n.object_string);
INSERT INTO item_family_attribute_defaults (family_id, item_type_id, attribute_id, attribute_value, attribute_value_max, attribute_order, attribute_type)
  SELECT %d, t.id, a.id, IF(a.name = 'volume', '1', CONCAT('@', t.stf_file, ':', t.stf_name)), '', IF(a.name = 'volume', 2, 1), IF(a.name = 'volume', 0, 2)
    FROM new_types n INNER JOIN item_types t ON (t.object_string = n.object_string) INNER JOIN attributes a ON (a.name IN ('volume', 'original_name'))
   WHERE NOT EXISTS (SELECT 1 FROM item_family_attribute_defaults d WHERE d.item_type_id = t.id AND d.attribute_id = a.id);
DROP TEMPORARY TABLE new_types;
""" % FAMILY)


def wrapped(words, width=170):
    lines = [""]
    for word in words:
        if len(lines[-1]) + len(word) > width:
            lines.append("")
        lines[-1] += word + ", "
    return "\n  ".join(line.rstrip() for line in lines).rstrip(",")


if __name__ == "__main__":
    main()
