# Heightmaps

Every zone except the tutorial needs its planet's heightmap:
`data/heightmaps/<planet>.swhf`. The zone reads the ground height and the
water from it (NPC and creature placement, line of sight, lairs kept out of
water, structure placement). It is linked next to the servers as
`heightmaps/`, so `server.sh` skips a zone whose file is missing.

The files are baked from the planet's `terrain/<planet>.trn` in your own
client install, by the same terrain generator the mmoclient uses. That
generator is a port of the original engine's, so the server's ground matches
the client's.

## Baking

You need the [mmoclient](https://github.com/htx/mmoclient) repository,
the .NET 8 SDK or newer, and an original SWG install. Use an untouched SOE
install: community repacks may use their own archive formats.

From the mmoclient directory:

```sh
dotnet run --project Tools/TerrainBaker -c Release -- \
    --install /path/to/StarWarsGalaxies \
    --searchlist Assets/StreamingAssets/searchlists/precu.cfg \
    --out /path/to/mmoserver/data/heightmaps
```

This bakes the ten planets the server knows: corellia, dantooine, dathomir,
endor, lok, naboo, rori, talus, tatooine and yavin4. To bake only some, name
them at the end of the command. Each planet takes about 10 seconds on a
16-thread machine and gives a 50–90 MB file.

`--searchlist precu.cfg` reads the install the way the PreCU client did. Use
it even with a later install (CU or NGE), whose terrain differs. Leave it out
only if the install is the PreCU client itself.

The terrain changes only when the client data changes, so a bake lasts until
then. A new server build doesn't need one.

## The format

`.swhf` is a little-endian height field. The full description is in the
mmoclient's `Assets/Scripts/SwgClient/Terrain/Baked/HeightFieldFile.cs`. In
short:

- poles every 2 m over the whole 16 km map (8193 x 8193), from -8192,-8192;
- tiles of 256 x 256 poles, each one compressed with zlib;
- per pole, a height in 16-bit steps between the tile's lowest and highest
  point (under 1 cm per step), and one bit for "under water". Water means the
  sea and the lakes and streams of the planet's water tables.

The zone reads a tile the first time something on it is asked for
(`src/ZoneServer/Heightmap.cpp`). It interpolates heights between poles and
takes water from the nearest pole.

## Looking at a spot

```sh
python3 tools/heightmaps/water_map.py data/heightmaps/naboo.swhf 4929 -6214
```

prints the height and water at a position, and a 60 m map around it.

## Before: `.hmpw`

Until December 2026 the zones read `.hmpw` files: 15361 x 15361 heights at
1 m and 0.1 m steps, downloaded from the v0.6.0 release, about 470 MB each.
They covered only ±7680 m, so the outer 512 m of each planet was missing.
They also had smeared patches and marked water with a guess that every planet
except Tatooine has a sea. Over the area it covers, Tatooine's file agrees
with the new bake within 10 cm at 97.8% of points. The server no longer reads
`.hmpw`, and old files in `data/heightmaps` can be deleted.
