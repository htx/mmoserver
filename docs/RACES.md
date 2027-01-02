# The swoop races

Six tracks that the Empire doesn't like to see used (Publish 9.1, July 2004). Where each begins stands a droid who keeps the time: whoever tells it "GO!!!" has to be at one checkpoint after the other, by whatever he rides or on
foot, and back at the droid, who registers his time when spoken to.

`data/script/races/races.cs` does the work; migration 405, written by `tools/reference/races_sql.py` (edit that, not the migration), has the tracks, what the droids say and the tables.

| Track | The droid | Checkpoints | Where they are from |
|---|---|---|---|
| Lok Marathon | Lok 630 5055 | 17 and the finish | the game's wiki, to the metre |
| Nashal River Race | Talus 4199 5286 | 16 | the swganh wiki, "Nashal (City)" |
| Narmle Memorial Rally | Rori -4975 -2227 | 15 | the swganh wiki, "Narmle (City)" |
| Keren Street Race | Naboo 1396 2686 | 10 | the game's own map of the track, laid over the city's buildings: some 8 m |
| Mos Espa Circuit | Tatooine 2380 5000 | 15 | the game's own map, laid over the planet's map: some 30 m |
| Agrilat Swamp Circuit | Corellia 1680 4700 | 13 | the same; the map has the start 200 m further east than every other source: here it is where those say |

What the droids say, the names of the checkpoints and all messages are the client's.

- After each leg one hears his time so far and gets a waypoint to the next.
- The droid keeps everybody's best time (`race_times`); one can have it erased. Then it greets him as somebody new.
- The best time of each day (`race_records`, by the database's date) brings the badge of the track. The first of a day has the record in any case.
- Who leaves the planet or the game on the way has given up; who stands at the droid for a start anew begins anew.

Our own choice: how near one has to come (12 to 35 m, `race_checkpoints.radius`; where the place isn't known to the metre, further), and that nobody races for more than two hours.

Not there: the race droids that players can rent for an event (`conversation/event_perk_racing`), with the other things for events.
