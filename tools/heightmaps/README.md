# Heightmaps

Every zone except the tutorial needs its planet's heightmap:
`data/heightmaps/<planet>.swhf`. The zone reads the ground height and the
water from it (NPC and creature placement, line of sight, lairs kept out of
water, structure placement). It is linked next to the servers as
`heightmaps/`, so `server.sh` skips a zone whose file is missing.

## Download

```sh
tools/heightmaps/download.sh tatooine naboo     # no arguments: all ten planets
```

On Windows: `tools\heightmaps\download.ps1 tatooine naboo`. Or with the build:
`./build_server.sh --heightmaps tatooine`. Restart the zones afterwards.

The files are assets of the
[0.7.0 release](https://github.com/htx/mmoserver/releases/tag/0.7.0),
50-90 MB each, 680 MB in all, and are checked against `SHA256SUMS`. There is
nothing to unpack: they can also be put in `data/heightmaps` by hand. A file
that is there already is kept, also one of your own bake; `-f` (`-Force`)
replaces it if it isn't the release's. A new server build doesn't need new
ones.

For a new version: a release with the ten files, its tag in
`download.sh` and `download.ps1`, and new `SHA256SUMS`
(`cd data/heightmaps && sha256sum *.swhf`).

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
