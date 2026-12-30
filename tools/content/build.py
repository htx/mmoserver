#!/usr/bin/env python3
"""Build a server's own content into archives that every client can load.

    python3 -I tools/content/build.py check <pack> --client <client folder> [--cfg FILE]
    python3 -I tools/content/build.py build <pack> --client <client folder> --out <folder> [--cfg FILE] [--on-top-of FOLDER] [--full]

<pack> is a folder (docs/CONTENT.md explains it, tools/content/example is one):

    pack.json   {"name": "myserver", "title": "My Server", "base": "precu"}
    files/      whole files, at the paths the client knows them by
    tables/     rows to add to or change in the client's datatables, as .csv
    strings/    texts to add to or change in the client's string files, as .csv
    objects.csv new objects made from ones there are: another look, another name
    sql/        what the server's database needs for it

<client folder> is the client the pack is made for; its tables are read to
merge the pack's rows in. --cfg names the .cfg with its searchTree lines if
there are several. Nothing of it is changed.

--out is the folder to put on the web server. The first build writes one
archive with everything, each later one only an archive with what changed
since, so players load little. --full starts over with a single archive.
--on-top-of names the built folder of another pack this one goes on top of; its
archives are copied and listed too, so players need only this folder.
"""
import argparse
import csv
import hashlib
import json
import os
import re
import shutil
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import client as clients    # noqa: E402
import formats              # noqa: E402
import tre                  # noqa: E402

LIST = "content.json"
FORMAT = 1
BASES = ("precu", "cu", "nge")
NAMES = "misc/object_template_crc_string_table.iff"
MAX_ARCHIVE = 1 << 30       # an archive's places are 32 bit numbers; leave room
# a pack holds what the client shows, never what a computer runs
FORBIDDEN = {".exe", ".dll", ".so", ".dylib", ".bat", ".cmd", ".com", ".ps1", ".sh", ".py", ".js", ".vbs", ".lnk", ".msi", ".scr", ".jar", ".lua", ".cs", ".cfg"}
IGNORED = {".ds_store", "thumbs.db", "desktop.ini", ".gitkeep"}


class Mistake(Exception):
    """Something in the pack its author has to correct."""


def walk(folder):
    """(path inside the folder with /, path on disk) of every file."""
    for where, folders, names in os.walk(folder):
        folders.sort()
        for name in sorted(names):
            if name.lower() not in IGNORED:
                path = os.path.join(where, name)
                yield os.path.relpath(path, folder).replace(os.sep, "/"), path


def read_pack(folder):
    path = os.path.join(folder, "pack.json")
    try:
        with open(path, encoding="utf-8") as f:
            pack = json.load(f)
    except FileNotFoundError:
        raise Mistake("%s is missing" % path) from None
    except ValueError as error:
        raise Mistake("%s: %s" % (path, error)) from None
    if not re.match(r"^[a-z][a-z0-9_]{1,30}$", str(pack.get("name", ""))):
        raise Mistake("pack.json: 'name' has to be 2 to 31 small letters, digits or _, beginning with a letter")
    if pack.get("base") not in BASES:
        raise Mistake("pack.json: 'base' has to be one of %s" % ", ".join(BASES))
    unknown = set(pack) - {"name", "title", "base"}
    if unknown:
        raise Mistake("pack.json: unknown %s" % ", ".join(sorted(unknown)))
    pack.setdefault("title", pack["name"])
    return pack


def read_csv(path):
    with open(path, encoding="utf-8-sig", newline="") as f:
        rows = [row for row in csv.reader(f) if row and not row[0].startswith("#")]
    if not rows:
        raise Mistake("%s is empty" % path)
    return rows[0], rows[1:]


def collect(folder, client, say=print):
    """Every file of the pack as the client is to see it: {name: bytes or path}."""
    files = {}
    for name, path in walk(os.path.join(folder, "files")):
        name = name.lower()
        if not re.match(r"^[a-z0-9_\-+./ ]+$", name):
            raise Mistake("files/%s: names can only have letters, digits and _ - + ." % name)
        if os.path.splitext(name)[1] in FORBIDDEN:
            raise Mistake("files/%s: programs, scripts and settings can't be part of a pack" % name)
        if name in files:
            raise Mistake("files/%s is there twice, with different capitals" % name)
        with open(path, "rb") as f:
            start = f.read(4)
            if start == b"FORM" and not formats.check_iff(start + f.read()):
                raise Mistake("files/%s is damaged: its sizes don't add up" % name)
        if os.path.getsize(path) == 0:
            raise Mistake("files/%s is empty" % name)
        files[name] = path

    def current(name):
        return formats.content(files[name]) if name in files else client.read(name)

    for inside, path in walk(os.path.join(folder, "tables")):
        name = os.path.splitext(inside.lower())[0] + ".iff"
        data = current(name)
        if data is None:
            raise Mistake("tables/%s: the client has no %s; put a new table into files/ as a whole" % (inside, name))
        columns, rows = read_csv(path)
        keys = [c[1:] for c in columns if c.startswith("*")] or [columns[0]]
        try:
            table = formats.Table(data)
            changed, added = table.merge([c.lstrip("*") for c in columns], rows, keys)
        except ValueError as error:
            raise Mistake("tables/%s: %s" % (inside, error)) from None
        files[name] = table.bytes()
        say("%s: %d rows added, %d changed" % (name, added, changed))

    for inside, path in walk(os.path.join(folder, "strings")):
        name = "string/" + os.path.splitext(inside.lower())[0] + ".stf"
        strings = formats.Strings(current(name))
        columns, rows = read_csv(path)
        if columns != ["name", "text"]:
            raise Mistake("strings/%s: the first line has to be name,text" % inside)
        for row in rows:
            if len(row) != 2:
                raise Mistake("strings/%s: not a name and a text: %s" % (inside, ",".join(row)))
            try:
                strings.set(*row)
            except ValueError as error:
                raise Mistake("strings/%s: %s" % (inside, error)) from None
        files[name] = strings.bytes()
        say("%s: %d texts" % (name, len(rows)))

    objects = os.path.join(folder, "objects.csv")
    if os.path.exists(objects):
        columns, rows = read_csv(objects)
        known = formats.TEXT_PARAMETERS | formats.FILE_PARAMETERS
        if columns[:2] != ["template", "parent"] or not set(columns[2:]) <= known:
            raise Mistake("objects.csv: the columns are template, parent and any of %s" % ", ".join(sorted(known)))
        for row in rows:
            name, parent = row[0].lower(), row[1].lower() if len(row) > 1 else ""
            if len(row) != len(columns):
                raise Mistake("objects.csv: %s has %d cells instead of %d" % (name, len(row), len(columns)))
            if not re.match(r"^object/([a-z0-9_]+/)+shared_[a-z0-9_]+\.iff$", name):
                raise Mistake("objects.csv: '%s' has to look like object/tangible/.../shared_name.iff" % name)
            values = {column: text for column, text in zip(columns[2:], row[2:]) if text}
            for column, text in values.items():
                if column in formats.TEXT_PARAMETERS:
                    file, _, key = text.partition(":")
                    texts = current("string/en/%s.stf" % file)
                    if texts is None or key not in formats.Strings(texts).names:
                        raise Mistake("objects.csv: %s: there is no text %s (file:name)" % (name, text))
                elif current(text.lower()) is None:
                    raise Mistake("objects.csv: %s: there is no file %s" % (name, text))
            data = current(parent)
            if data is None:
                raise Mistake("objects.csv: %s: the client has no %s" % (name, parent))
            try:
                files[name] = formats.derived_template(parent, data, values)
            except ValueError as error:
                raise Mistake("objects.csv: %s" % error) from None
        say("objects.csv: %d objects" % len(rows))

    # an object's template is found by the checksum of its name, so the client has to know the names of new ones
    templates = {name for name in files if name.startswith("object/") and name.endswith(".iff")}
    if templates and NAMES not in files:
        data = client.read(NAMES)
        if data is None:
            raise Mistake("the client has no %s" % NAMES)
        names = formats.Names(data)
        new = templates - names.names
        known = {formats.crc(n): n for n in names.names}
        for name in sorted(new):
            other = known.setdefault(formats.crc(name), name)
            if other != name:
                raise Mistake("files/%s has the same checksum as %s; give it another name" % (name, other))
        if new:
            names.names |= new
            files[NAMES] = names.bytes()
            say("%d new object templates" % len(new))
    if not files:
        raise Mistake("the pack has no files")
    for name, _ in walk(os.path.join(folder, "sql")):
        if not re.match(r"^[0-9]{3}_[a-z0-9_]+\.sql$", name):
            raise Mistake("sql/%s has to be named like 001_what_it_does.sql" % name)
    return files


def sha256(value):
    return hashlib.sha256(formats.content(value)).digest()


def file_sums(path):
    sums = hashlib.sha256(), hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            for s in sums:
                s.update(block)
    return [s.hexdigest() for s in sums]


def read_list(folder):
    path = os.path.join(folder, LIST)
    if not os.path.exists(path):
        return None
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def changes(files, client, archives):
    """What is different from what the archives built so far show."""
    shown = {}
    for archive in archives:
        for name in archive.entries:
            shown[name] = archive
    out = {}
    for name in files:
        if name not in shown or sha256(shown[name].read(name)) != sha256(files[name]):
            out[name] = files[name]
    for name in shown:
        if name not in files:                   # taken out of the pack: what the client had shows again
            original = client.read(name)
            if sha256(shown[name].read(name)) != sha256(original):
                out[name] = original
    return out


def split(files):
    """The files in lots that fit into an archive each."""
    lot, size = {}, 0
    for name in sorted(files):
        value = files[name]
        length = os.path.getsize(value) if isinstance(value, str) else len(value or b"")
        if lot and size + length > MAX_ARCHIVE:
            yield lot
            lot, size = {}, 0
        lot[name] = value
        size += length
    if lot:
        yield lot


def search_cfg(client, below, archives):
    """The client's own search list with the pack's archives on top."""
    names = below + archives
    lines = ["\tsearchTree_00_%d=%s" % (client.highest + 1 + i, name) for i, name in enumerate(names)][::-1]
    out, placed = [], False
    for line in client.cfg_text.splitlines():
        if re.match(r"^\s*maxSearchPriority\s*=", line, re.I):
            line = "\tmaxSearchPriority=%d" % (client.highest + len(names) + 1)
        elif not placed and clients.SEARCH.match(line):
            out += lines
            placed = True
        out.append(line)
    return "\r\n".join(out) + "\r\n"


def build(args, say=print):
    pack = read_pack(args.pack)
    under = read_list(args.on_top_of) if args.on_top_of else None
    if args.on_top_of and under is None:
        raise Mistake("%s has no %s: build that pack first" % (args.on_top_of, LIST))
    if under and under["base"] != pack["base"]:
        raise Mistake("%s is made for %s, this pack for %s" % (under["name"], under["base"], pack["base"]))
    below = [a["file"] for a in under["archives"]] if under else []
    client = clients.Client(args.client, args.cfg, [os.path.join(args.on_top_of, name) for name in below])
    files = collect(args.pack, client, say)
    if args.command == "check":
        say("%s is fine: %d files" % (pack["name"], len(files)))
        return 0

    os.makedirs(args.out, exist_ok=True)
    before = read_list(args.out)
    if before and before["name"] != pack["name"]:
        raise Mistake("%s holds another pack, %s" % (args.out, before["name"]))
    # the ones of the pack below come first, as they are now
    under_archives = [dict(a, of=under["name"]) for a in under["archives"]] if under else []
    old = [a for a in before["archives"] if "of" not in a] if before else []
    old_under = [a for a in before["archives"] if "of" in a] if before else []
    full = args.full or old_under != under_archives         # what was merged into the other one's tables is old, too
    if before and not full:
        for a in before["archives"]:
            if file_sums(os.path.join(args.out, a["file"]))[0] != a["sha256"]:
                raise Mistake("%s was changed since it was built; build with --full" % a["file"])
    kept = [] if full else old
    changed = files if full else changes(files, client, [tre.Archive(os.path.join(args.out, a["file"])) for a in kept])

    archives, version = list(kept), before["version"] if before else 0
    if changed:
        version += 1
        for part, lot in enumerate(split(changed)):
            # never a name used before: a patcher or a browser would keep the old file
            name = "%s_%04d%s.tre" % (pack["name"], version, "_%d" % (part + 1) if part else "")
            path = os.path.join(args.out, name)
            formats.write_tre(path + ".part", lot)
            os.replace(path + ".part", path)
            sums = file_sums(path)
            archives.append({"file": name, "size": os.path.getsize(path), "sha256": sums[0], "md5": sums[1]})
            say("%s: %d files, %.1f MB" % (name, len(lot), os.path.getsize(path) / 1e6))
    else:
        say("nothing changed since version %d" % version)

    for a in under_archives:
        target = os.path.join(args.out, a["file"])
        if not os.path.exists(target) or file_sums(target)[0] != a["sha256"]:
            shutil.copyfile(os.path.join(args.on_top_of, a["file"]), target + ".part")
            os.replace(target + ".part", target)
    listed = {"format": FORMAT, "name": pack["name"], "title": pack["title"], "version": version, "base": pack["base"],
              "onTopOf": under["name"] if under else "", "archives": under_archives + archives}
    with open(os.path.join(args.out, pack["name"] + "_live.cfg"), "w", encoding="latin-1", newline="") as f:
        f.write(search_cfg(client, below, [a["file"] for a in archives]))
    # last: whoever reads the list finds everything it names
    with open(os.path.join(args.out, LIST + ".part"), "w", encoding="utf-8") as f:
        json.dump(listed, f, indent=1, ensure_ascii=False)
        f.write("\n")
    os.replace(os.path.join(args.out, LIST + ".part"), os.path.join(args.out, LIST))
    archives = listed["archives"]
    unused = [a["file"] for a in old_under + old if a not in archives]
    if unused:
        say("no longer needed, delete them once nobody is loading: %s" % ", ".join(unused))
    say("version %d of %s, %.1f MB in %d archives" % (version, pack["title"], sum(a["size"] for a in archives) / 1e6, len(archives)))
    return 0


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=("check", "build"))
    parser.add_argument("pack")
    parser.add_argument("--client", required=True)
    parser.add_argument("--cfg")
    parser.add_argument("--out")
    parser.add_argument("--on-top-of")
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args(argv)
    if args.command == "build" and not args.out:
        parser.error("build needs --out")
    try:
        return build(args)
    except Mistake as error:
        print("error: %s" % error, file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
