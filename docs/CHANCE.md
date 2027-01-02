# Chance meetings

The client has texts for many things that can happen to somebody who walks through the wild (`string/en/poi`: a family feud, a prison break, two liars in a smugglers' camp, a wounded man, a rabid beast, nineteen who have to be brought away from
somebody). They are what is left of the "dynamic POIs". The game's lead designer wrote about them in 2010 and 2015 (raphkoster.com, "Dynamic POIs" and "SWG's Dynamic World"): they "didn't ever make it to launch", because of what they cost and
because other spawns walked into them. So they aren't here either.

One is known from the live game, by the same articles: on the way from Mos Eisley to Anchorhead a player met a Twi'lek who gave him a disk; "then some stormies spawned and killed her then came after me".

`data/script/quests/chance/disk.cs`; migration 409, written by `tools/reference/chance_sql.py` (edit that, not the migration). The table `chance_meetings` says on which planet and how often: Tatooine, one traveller every 45 minutes, by half
as much sooner or later; 0 turns it off.

- It happens to somebody in the open, 150 m and more from a town, who isn't fighting. She stands 50 to 100 m from him and calls for help for up to three minutes.
- Whoever speaks to her gets an Encrypted Datadisk. Nobody of the time found out what it is good for: it is a thing to keep.
- Three stormtroopers come, kill her and look for the disk. If who has it is still within 80 m they attack him.

Her words, the troopers' and the disk's name are the client's (`poi/mysteriousdisk/basic`). Our own choice: how often, where exactly, how strong the troopers are (level 12), how long all of it takes.
