# Navigation data (from your own client)

The zone servers read the buildings' collision from here, so that nobody
can shoot through walls (KNOWN_ISSUES #66, #94), and the floors of buildings,
caves and dungeons so that NPCs can find their way through them. These are the client's own files: they are
not in the repository and must not be committed.

Copy your client's `.tre` files to `data/client`, or name its folder once:

    ./build_server.sh --client <client folder>

Every build then sees to it that they are here, and reads them again when the
tools have changed (`tools/client/navigation.py`, 3 seconds, 75 MB). It needs
the archives of a Publish 14 client (`tools/client/publish14_archives.txt`).
What it does, to do by hand for a client with others:

    python3 -I tools/client/tre.py extract <client folder> '*.pob' data/navigation --archives <list>
    python3 -I tools/client/tre.py extract <client folder> 'appearance/collision/*.flr' data/navigation --archives <list>
    python3 -I tools/client/building_layouts.py <client folder> --archives <list>
    python3 -I tools/client/scenery.py <client folder> --archives <list>

The third lists which layout each building template uses (the servers read
this file, `building_layouts.txt`, from here). The last is the scenery: the
walls, pillars, archways and the like the client places itself from its world
snapshot, which the servers have no objects for. It reads each planet's
snapshot, the objects' templates and their appearances' collision, and writes
`scenery_<planet>.txt` (the zone reads its own).

A file made before Dec 2026 still works, but fences, bridges and the like then
hide people: make it again for the ones `see_through.txt` lists to be marked.

The build links this folder next to the servers as `navigation/`.
Without `building_layouts.txt`, buildings don't block line of sight; without
a planet's `scenery_<planet>.txt`, its scenery doesn't.

`tre.py` keeps the paths inside the archives, so this folder ends up with
`appearance/*.pob` and `appearance/collision/*.flr`. With a tool such as
SIE instead, keep the same paths.

What the files are:

- `.pob` (portal object, one per building or cave): its cells (rooms),
  the portals (doorways) between them, each cell's collision mesh and the
  building's path graph between its doorways. Each cell names its floor.
- `.flr` (floor, one per cell): the floor's triangles and the cell's own
  path graph.

The open world needs nothing from here: the heightmaps
(`data/heightmaps`) give the ground and the water.
