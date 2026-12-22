# Scripts

C# scripts run by the zone servers. The C++ servers are the engine (network,
world, movement, the combat loop, persistence); scripts say what happens;
tables in the database hold the data (items, loot, trainers, spawn tables,
the pages of conversations). How to write and change them, and what is where:
`docs/SCRIPTING.md`.

`Scripts.csproj` opens in any C# editor. To build them, and have running zones
take them over:

    cmake --build build/linux-debug --target csharp_scripts

## Conventions

- File and folder names are lower case with underscores:
  `world/tatooine/mos_eisley_cantina.cs`. Classes are named as in C#.
- The database names a script by its path from here with `script/` before it:
  `script/world/common/weather.cs`. Moving or renaming one needs a migration
  (`mmoserverdb/migrations`) that updates the row, so existing servers follow.
  CI checks that every path in the database exists.
- Content comes from the client's own files and public material from the
  time, never from the leaked SOE server source.
