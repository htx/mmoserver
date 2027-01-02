# Jobs from people in the towns

Businessmen, nobles, criminals and scientists stand in every town of the ten planets, 319 of them. Each has a job, every time another one, and pays with a thing: something for the wall, or for a junk dealer. None of them has to be found in any
order, and whoever has done a job can have the next at once.

Migration 407, written by `tools/reference/street_jobs_sql.py` (edit that, not the migration), has who they are, what they say and the 36 jobs; the script of all givers does the work (`data/script/quests/jobs.cs`, `docs/GIVERS.md`):
a series with `quest_series.street` has many givers with the same jobs.

| | Bring something back | Take something somewhere | Bring somebody | Kill | What they pay |
|---|---|---|---|---|---|
| a noble | the heirloom glass, the ledger, the hyperdrive part, the bowl | a camera, a briefcase, a hyperdrive part, a bowl | a friend, a relative, a drunk, somebody who is still hiding | | an elegant woven basket, a proclamation, a picture, a recording rod, a dud firework |
| a criminal | two medallions, a camera, a key | the same | a friend, two partners, somebody new | | a decorative shisha, a broken decryptor, holocron splinters, a loudspeaker |
| a businessman | the briefcase, the trophy | the same | two partners | | engraved ink pens, a used ticket |
| a scientist | the artifact, the cage | | two colleagues | the assassin, the assistant who has gone mad | preserved rare insects, a picture |

- Nobody works for two of them at a time. Who goes back to his giver without having done it can let it be.
- Where it is: 300 to 800 m from the giver, outside of the town. If there is no such place just now, he says so; that is in his texts.
- Whoever waits there speaks when one comes near. Thieves fight; the others want to be spoken to.
- If the one who is to be brought dies, the job is over.

Sources: every word, what is to be done and what is paid for it is the client's (`string/en/random_quest`). A list of these jobs by a player on the official forum ("New NPC quests and goodies", 2003) has the same things, and that the
assassin has some 4,000 health. The people themselves stand where they stood in the live game.

Our own choice or reconstructed: how far off it is; who waits there and how strong (level 7 to 9, a Black Sun pirate and the assassin 16); that there is no sign over their heads.

Different from the live game, where the client's texts say otherwise: after bringing a friend to a noble the player of 2003 got the thing of another job (a hyperdrive part for the drunk's picture). Here everybody pays what he says.

Not there: the older sets of the same texts (`npc_mission/static_*`), which say nothing else, and the people who give the missions of the terminals in a talk (`npc_mission/npc_mission_01` to `05`).
