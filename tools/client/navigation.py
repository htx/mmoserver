#!/usr/bin/env python3
"""Fill data/navigation from a client: what walls, floors and scenery are where.

    python3 -I tools/client/navigation.py                    when something is missing or outdated
    python3 -I tools/client/navigation.py <client folder>    from this client, remembered for later

The build scripts call it (build_server.sh --client, build_server.ps1 -Client).
Without a folder it takes the client it was given last, else the one in
data/client: put the client's .tre files there, nothing else of it is read.
Nothing it reads or writes belongs in the repository; git ignores both folders.

What it writes and what the zone servers do with it: data/navigation/README.md.
"""

import os
import sys
import time

TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import building_layouts  # noqa: E402
import scenery  # noqa: E402
import tre  # noqa: E402

DATA = os.path.join(os.path.dirname(os.path.dirname(TOOLS)), "data")
OUT = os.path.join(DATA, "navigation")
OWN_CLIENT = os.path.join(DATA, "client")
REMEMBERED = os.path.join(OUT, "client_folder.txt")
COMPLETE = os.path.join(OUT, "complete.txt")
ARCHIVES = os.path.join(TOOLS, "publish14_archives.txt")
SOURCES = ["navigation.py", "tre.py", "building_layouts.py", "scenery.py", "see_through.txt", "publish14_archives.txt"]
FILES = ["*.pob", "appearance/collision/*.flr"]

NO_CLIENT = """note: without a client's files buildings hide nobody, only hills do. Copy the .tre files
      of a pre-CU client to data/client and build again (data/navigation/README.md)."""


def has_archives(folder):
    return os.path.isdir(folder) and any(name.lower().endswith(".tre") for name in os.listdir(folder))


def is_current():
    """Whether everything was written, by the tools as they are now."""
    if not os.path.isfile(COMPLETE):
        return False
    written = os.path.getmtime(COMPLETE)
    return all(os.path.getmtime(os.path.join(TOOLS, name)) <= written for name in SOURCES)


def known_client():
    """The client given last, else the one in data/client, else None."""
    if os.path.isfile(REMEMBERED):
        with open(REMEMBERED, encoding="utf-8") as f:
            folder = f.read().strip()
        if has_archives(folder):
            return folder
    return OWN_CLIENT if has_archives(OWN_CLIENT) else None


def fill(folder):
    archives = tre.read_list(ARCHIVES)
    client = tre.Client(folder, archives)
    print("Reading the buildings' shapes from %s" % folder)
    if os.path.isfile(COMPLETE):
        os.remove(COMPLETE)
    count = 0
    for pattern in FILES:
        for name in client.names(pattern):
            target = os.path.abspath(os.path.join(OUT, name))
            if not target.startswith(OUT + os.sep):
                continue  # a name that would leave the folder
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(target, "wb") as f:
                f.write(client.read(name))
            count += 1
    print("%d layouts and floors -> %s" % (count, OUT))
    options = [folder, "--archives", ARCHIVES, "--out"]
    failed = building_layouts.main(options + [os.path.join(OUT, "building_layouts.txt")]) or scenery.main(options + [OUT])
    if failed:
        return failed
    if os.path.abspath(folder) != OWN_CLIENT:
        with open(REMEMBERED, "w", encoding="utf-8") as f:
            f.write(os.path.abspath(folder) + "\n")
    elif os.path.isfile(REMEMBERED):
        os.remove(REMEMBERED)
    with open(COMPLETE, "w") as f:
        f.write(time.strftime("%Y-%m-%d %H:%M:%S\n"))
    return 0


def main(argv):
    if len(argv) > 1 or (argv and argv[0].startswith("-")):
        print(__doc__)
        return 2
    if argv:
        if not has_archives(argv[0]):
            raise SystemExit("error: no .tre files in %s" % argv[0])
        return fill(argv[0])
    if is_current():
        return 0
    folder = known_client()
    if folder:
        return fill(folder)
    # files made by hand are used as they are
    if not os.path.isfile(os.path.join(OUT, "building_layouts.txt")):
        print(NO_CLIENT)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
