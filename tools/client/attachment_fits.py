#!/usr/bin/env python3
"""Which attachment fits on what, from the client's templates, as the rows of `attachment_fits` (migration 199; docs/LOOT.md).

    python3 -I tools/client/tre.py extract <client folder> 'object/tangible/*' <out folder>
    python3 -I tools/client/tre.py extract <client folder> 'object/object/*' <out folder>
    mariadb -N swganh -e "SELECT DISTINCT t.id, t.object_string FROM item_types t JOIN item_family_attribute_defaults d
        ON d.item_type_id = t.id AND d.family_id = 7 ORDER BY t.id" > items.tsv
    python3 -I tools/client/attachment_fits.py <out folder> items.tsv

The two attachments (object/tangible/gem/shared_armor.iff and shared_clothing.iff) name the kinds of things they go into
(`socketDestinations`), and each piece of clothes says of which kind it is (`gameObjectType`), itself or the template it is made
from: skirts, jewelry and backpacks aren't among them. Only what somebody can wear is asked for (family 7).
"""
import os
import struct
import sys

ATTACHMENTS = {3470: "object/tangible/gem/shared_armor.iff", 3471: "object/tangible/gem/shared_clothing.iff"}


def template(root, path):
    """The template a file is made from, and its own values by their names."""
    data = open(os.path.join(root, path), "rb").read()
    base, values = None, {}

    def walk(at, end):
        nonlocal base
        while at + 8 <= end:
            tag, size = data[at:at + 4], struct.unpack_from(">I", data, at + 4)[0]
            at += 8
            if tag == b"FORM" and data[at:at + 4] == b"DERV":
                # one chunk with its path
                base = base or data[at + 12:at + size].split(b"\0")[0].decode()
            elif tag == b"FORM":
                walk(at + 4, at + size)
            elif tag == b"XXXX":
                name, _, value = data[at:at + size].partition(b"\0")
                values[name.decode("latin-1")] = value
            at += size

    walk(0, len(data))
    return base, values


def kind(root, path):
    """gameObjectType, from the first template that has one: 1 (a single value), its sign, the number."""
    while path and os.path.exists(os.path.join(root, path)):
        path, values = template(root, path)
        value = values.get("gameObjectType", b"\0")
        if value[0] == 1:
            return struct.unpack_from("<I", value, 2)[0]
    return None


def destinations(root, path):
    """socketDestinations: whether it adds to the base's, how many, and each like a single value."""
    value = template(root, path)[1]["socketDestinations"]
    count = struct.unpack_from("<I", value, 1)[0]
    return {struct.unpack_from("<I", value, 7 + 6 * i)[0] for i in range(count)}


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    root = sys.argv[1]
    fits = {attachment: destinations(root, path) for attachment, path in ATTACHMENTS.items()}
    rows = {attachment: [] for attachment in fits}
    for line in open(sys.argv[2]):
        item, path = line.rstrip("\n").split("\t")
        its = kind(root, path)
        for attachment in fits:
            if its in fits[attachment]:
                rows[attachment].append(int(item))
    for attachment, items in rows.items():
        print(f"-- {ATTACHMENTS[attachment]}: {len(items)}, of the kinds {', '.join(hex(k) for k in sorted(fits[attachment]))}")
        for i in range(0, len(items), 14):
            print("  " + ", ".join(f"({item}, {attachment})" for item in items[i:i + 14]) + ",")


if __name__ == "__main__":
    main()
