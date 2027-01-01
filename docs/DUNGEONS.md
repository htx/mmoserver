# Dungeons that every group has for itself

Several groups at once must each have a place of their own: the Corellian Corvette (`docs/CORVETTE.md`) is the first, and whatever comes later can use the same.

## Where they are

The client has a world for them, `terrain/dungeon1.trn`, with nothing but ships: 48 corvettes, sixteen copies of each of three kinds, in pairs 150 m apart and rows 400 m apart, 66 rooms each (`snapshot/dungeon1.ws`). The server has the same
buildings and rooms with the client's numbers, on planet 31. **The zone is `dungeon1`** (`data/config/dungeon1.cfg`, `./server.sh start dungeon1`); it needs no heightmap and about 200 MB. Without it nobody gets into a dungeon and is told so;
everything else is as before.

## Who has which

Migration 392.

| Table | |
|---|---|
| `dungeon_copies` | the buildings; all with the same `dungeon` are alike |
| `dungeon_runs` | who has which, what for, from when until when. `holds` is the building as long as it is theirs; the key on it makes sure that nobody else gets it |
| `dungeon_guests` | who is in there or on his way, and where he comes home to |

- **A copy is taken** in one statement that picks one that nobody has (`sf_DungeonTake`). Of two groups who ask for the last one at the same moment one gets it. If all are taken the answer is no: nobody waits in a queue.
- **Guests** are those who have said yes at the beginning, as many as the place allows. Whoever joins the group later can't follow, and who leaves it stays where he is: the group isn't asked again. Somebody can only be a guest in one place.
- **Nobody hears of the others.** In the world the next ship is so near that its people would be on one's radar. In the zone's grid, where it looks up what is near, each copy has a cell of its own, far from the next (`Common/CopyGrid.h`).
- **Who dies** in there wakes up in there, in the same copy, at the places in `spawn_clone`, and has lost what cloning costs anywhere. Only that one is in his list.
- **Who logs out or loses the connection** is still a guest: until the time is over he is where he was when he comes back, after that he is at home. So is everybody when nobody runs that world (`sf_LoginZone`, asked by the connection server).
- **When the time is over**, or the last guest has left, everybody in there is brought home to where he came from: the dead alive again, and without the costs of cloning. Then the place is emptied and somebody else can have it. If nobody has come five
  minutes after it was taken it is free again.
- **When the zone is restarted** all of it is over: nothing of what was going on is known any more. Who was in there is at home when he logs in.
- Who is in that world without being a guest, by a bug or a command, is brought home after a few seconds; if nobody runs that planet, to Mos Eisley.

## For scripts

`src/Scripting/Dungeons.cs`. Where somebody gives the way:

```csharp
DungeonVisit? visit = await Dungeon.Take("corvette_rebel", "rebel_destroy", leader, TimeSpan.FromHours(1));     // null: all are taken
bool comes = await Dungeon.Board(visit, player, most: 10, room: 1, at: new Vector3(-43, 0, 0));                  // he goes; home is where he stands now
await Dungeon.GiveBack(visit);                                                                                   // nobody got there
```

If nobody runs the zone he stays, and the event `player_stays` comes. In the zone `data/script/world/common/dungeons.cs` keeps the order of it, and says to the place's own script:

| Event | Subject | |
|---|---|---|
| `dungeon_begins` | the building | `run`, `dungeon`, `purpose`, `leader`, `seconds` |
| `dungeon_ends` | the building | `run`, `in_time` |

What a script puts and spawns there goes when it is stopped; `Dungeon.Leave(visit, player)` lets somebody out for good. `Player.Send(planet, place)` brings a player to any place of any planet, rooms too.

**A new place** needs rows in `dungeon_copies` and three in `spawn_clone` for each copy, with `building_types.family` 11, and a script that listens to the two events.

## Tests

`copy_grid_unittest.cc` (the grid), `mmoserverdb/tests/dungeon_test.py` (who gets which, guests, the login).
