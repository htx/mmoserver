#!/usr/bin/env python3
"""Print the heightmap's ground height and water around a spot.

The zone's heightmaps (data/heightmaps/<planet>.swhf, tools/heightmaps/README.md)
are height fields baked from the client's terrain: poles every 2 m in
zlib-compressed tiles, each pole a height and an under-water bit. This shows
what the server believes about a place, e.g. a lair or creature seen in water:

    python3 tools/heightmaps/water_map.py data/heightmaps/naboo.swhf 4929 -6214

prints the spot's height and water, then a map 60 m across (north up,
2 m a character): '~' water, '.' land, '@' the spot.
"""
import struct
import sys
import zlib

HEADER_SIZE = 128
ENTRY_SIZE = 24


class HeightField:
    # Reads the format the zone's Heightmap reads (mmoclient HeightFieldFile.cs).
    def __init__(self, path):
        self.f = open(path, "rb")
        header = self.f.read(HEADER_SIZE)
        if header[:4] != b"SWHF":
            sys.exit(f"{path}: not a baked height field (.swhf)")
        version, = struct.unpack_from("<i", header, 4)
        if version != 1:
            sys.exit(f"{path}: format version {version} is not supported")
        (self.poles, self.spacing, self.origin_x, self.origin_z,
         self.tile_size, self.tiles_per_side) = struct.unpack_from("<ifffii", header, 20)
        self.min_height, self.max_height = struct.unpack_from("<ff", header, 44)
        self.source = header[60:124].split(b"\0", 1)[0].decode("ascii")
        count = self.tiles_per_side * self.tiles_per_side
        directory = self.f.read(count * ENTRY_SIZE)
        self.entries = [struct.unpack_from("<qiffi", directory, i * ENTRY_SIZE) for i in range(count)]
        self.tiles = {}

    def tile(self, tx, tz):
        key = (tx, tz)
        if key not in self.tiles:
            offset, size, lo, hi, _flags = self.entries[tz * self.tiles_per_side + tx]
            w = min(self.tile_size, self.poles - tx * self.tile_size)
            h = min(self.tile_size, self.poles - tz * self.tile_size)
            n = w * h
            self.f.seek(offset)
            raw = zlib.decompress(self.f.read(size))
            # differences to the predicted height, low bytes then high bytes
            q = [0] * n
            for i in range(n):
                if i == 0:
                    p = 0
                elif i < w:
                    p = q[i - 1]
                elif i % w == 0:
                    p = q[i - w]
                else:
                    p = q[i - 1] + q[i - w] - q[i - w - 1]
                q[i] = (p + (raw[i] | (raw[n + i] << 8))) & 0xFFFF
            step = (hi - lo) / 65535.0
            heights = [lo + v * step for v in q]
            self.tiles[key] = (w, heights, raw[2 * n:])
        return self.tiles[key]

    def pole(self, i, j):
        i = max(0, min(i, self.poles - 1))
        j = max(0, min(j, self.poles - 1))
        w, heights, water = self.tile(i // self.tile_size, j // self.tile_size)
        k = (j % self.tile_size) * w + (i % self.tile_size)
        return heights[k], bool(water[k >> 3] & (1 << (k & 7)))

    def height(self, x, z):
        # As the zone's Heightmap::getHeight: bilinear between the poles.
        fx = (x - self.origin_x) / self.spacing
        fz = (z - self.origin_z) / self.spacing
        i, j = int(fx // 1), int(fz // 1)
        tx, tz = fx - i, fz - j
        h00, h10 = self.pole(i, j)[0], self.pole(i + 1, j)[0]
        h01, h11 = self.pole(i, j + 1)[0], self.pole(i + 1, j + 1)[0]
        a = h00 + (h10 - h00) * tx
        b = h01 + (h11 - h01) * tx
        return a + (b - a) * tz

    def water(self, x, z):
        # As Heightmap::isWater: the nearest pole (halves away from zero, like lround).
        def nearest(v):
            return int(v + 0.5) if v >= 0 else -int(-v + 0.5)
        i = nearest((x - self.origin_x) / self.spacing)
        j = nearest((z - self.origin_z) / self.spacing)
        return self.pole(i, j)[1]


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    hf = HeightField(sys.argv[1])
    x, z = float(sys.argv[2]), float(sys.argv[3])

    print(f"{hf.source}: {hf.poles} x {hf.poles} poles every {hf.spacing:g} m, "
          f"heights {hf.min_height:.1f} .. {hf.max_height:.1f}")
    print(f"({x:g}, {z:g}): height {hf.height(x, z):.2f} m, "
          f"{'water' if hf.water(x, z) else 'land'}")

    radius = 30
    for dz in range(radius, -radius - 1, -2):
        row = []
        for dx in range(-radius, radius + 1, 2):
            if dx == 0 and dz == 0:
                row.append("@")
            else:
                row.append("~" if hf.water(x + dx, z + dz) else ".")
        print("".join(row))


if __name__ == "__main__":
    main()
