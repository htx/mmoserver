# Hero of Tatooine

A hermit at the bottom of the Squill Cave on Tatooine asks for four marks, of altruism, intellect, courage
and honor. Whoever has earned them gets the Mark of the Hero: a ring that brings its bearer back to life.
The quest was in the game from the start, was taken out in February 2004 and came back in another form on
29 June 2004; that second form is what is here, as it was in early 2005.

`data/script/quests/hero_of_tatooine.cs` and the files in `data/script/quests/hero` do the work. Migration 246 has the
people, their talks, the things, the two caves' inhabitants and the places, written by `tools/reference/hero_sql.py` and
`hero_caves.csv`: edit those, not the migration.

## What the sources say

- The client (Publish 14) has every line that anybody says, every message, the people's and things' own models, the badges, and
  that the ring works once in 23 hours.
- A quest database of the time (its pages last changed between August 2004 and January 2005), with players' dated comments: the order, the places,
  how strong the enemies are, what goes wrong.
- The swganh wiki: the squills', the pirate leader's and the ring's values, patch notes. A wiki's guide of November 2004.

## How it goes

| | Where | What to do | Fails |
|---|---|---|---|
| **The hermit** | Squill Cave, 10 -218 | agree with him about the Empire, fetch the skull from the squills' lair (-140 -269), hear his four hints | |
| **Altruism** | a moisture farmer who walks about in the desert, mostly south of Mos Taike | his wife and daughter are in the Sennex' cave (6556 -1308): explosives from the crate at the end of the beetles' cave, into the rock's crevice beside the wall in the last room, ten seconds; then lead the two out | they lose you (32 m: a burst run does it), or one dies. The 10,000 credits for the ransom bring nothing |
| **Intellect** | a bounty hunter in one of seven towns | ask her captain and the five smugglers, and point out the thief | the wrong one: she gives no second chance, the next group does |
| **Courage** | around the old race track north of Bestine | kill the wild bladeback boar and loot the mark. It comes back three times at the same place | |
| **Honor** | a pirate leader with two men, mostly around Mos Eisley | he gives up when he has lost 3,000 points and asks you to free his men from the rancher's house (4978 -4684). His wife is upstairs, the prisoners are behind the intercom downstairs: tell her what they are planning | you help them escape |

The marks can be earned in any order, also before one has ever seen the hermit. Each brings its badge and the mark, which stays with the
player. With all four the hermit gives the ring and the last badge.

**Full inventory:** the badge comes all the same, and the hermit hands the thing out later. The boar's mark stays on the corpse, the
explosives in the crate.

### The smugglers' puzzle

Their lines are the client's: the captain knows that two of the five lie, and each of the others accuses or excuses somebody or calls
him a liar. Filled in as in `hero/smugglers.cs`, exactly one of the five can be the thief; `hero_of_tatooine_unittest.cc` tries every
possibility for 2000 of them. Names, places and who says what are drawn anew for each group. As players of the time found out, the thief
is always the one who says that two others are liars.

### One at a time

Farmer, bounty hunter, boar and pirates are each at one place of the planet at a time, then somewhere else. `quest_wanderers` has how long they stay
(45 minutes, or up to 20 more while somebody is busy with them) and how long it takes until they are somewhere else (10 to 20 minutes, for a server with few players);
`quest_wanderer_places` where they can be: where players met them, and there the most even spot within 30 m, as many of them stood on a slope. The zone's log says where they are. Nothing of it outlasts the zone: after a start the first are there within a minute.

- **Farmer:** who first says that he'll help has him; he goes then, and so does his sign. Anybody can speak to him before.
- **Bounty hunter:** anybody can ask and answer; she goes 8 seconds after the right answer, and not while somebody who helps her is within 64 m (those 20 minutes at most).
- **Boar:** its corpse has one mark, for one of those who may loot it.
- **Pirates:** when he has given up, everybody can speak to him, for a minute after the first one has taken his side, or five if nobody does. Whoever refuses has to
  fight him again, and he gives up again.
- **The Sennex' cave:** crate, rock, wall and family are there as soon as somebody with the farmer's word goes further than the first
  room, and gone when everybody has left it (10 s), when nobody inside has his word any more (60 s), or when it is over; 15 s later they can be
  there anew. The crate is there again a minute after it was searched.
- **The rancher's house:** one player at a time, seven minutes. Who has gone away, is dead or has lost his connection for a minute loses his turn, not his quest.

What is kept is only the quest: `hero_altruism` and so on in `character_quests`. Who logs out, dies or loses the zone in the middle of the cave or the house begins there
again. Told the wife already, he has the mark at his next login.

### The ring

Worn on the finger when he dies: "Restore Life" in its menu, instead of cloning: a tenth of health, action and mind, no wounds from cloning, no wear. Once in 23 hours, 50
times; examined, it says how many are left. The uses and the time belong to the ring and are saved before it works. It can't be given away, doesn't wear out and
needs no insurance.

## Who fights there

- **Squill Cave:** the wiki's values (levels 10 to 50, health up to 11,300, armor). They are back three to ten minutes after their death.
- **Sennex' cave:** only "up to 9k HAM" is known and that they are back "in a matter of seconds" near the entrance. Up to 20 s there, up to two minutes in the last rooms.
- They notice who is within 16 m.

## Reconstructed, or our own choice

- Reconstructed: who stands where in the caves; the Sennex' levels (16 to 30), health (2,700 to 9,000) and damage; which room the wall
  shuts and where the crate is (a player: "at the end of that cave", past the beetles; "to the bottom and up"); the boar's damage; the prisoners' and their guards' walk.
- Our own: how long everybody stays and is away; 32 m for the family; 400 points at most from the bang, which kills nobody; the smugglers' names; a tenth of life from
  the ring; that a player who is cloned while he leads the family begins again without having failed; that the skull can be found again if it was thrown away; the places in
  the rancher's house; that he gives up a second time.
- Marks, skull, explosives and ring can't be traded, but kept in bags and houses, where nobody else can take them. Of the marks no source says whether they could; here everybody earns his own.

Contradictory in the sources: the pirate leader gives up after 3,000 points (two statements) or a third of his health (one); the ring's wait is 23 hours in the client and
24 on the wikis.

## Open

- Whether somebody who isn't on the hermit's quest could take the skull. Here he can't.
- Which people had the client's sign over their heads: only the pirate leader's is reported (`docs/QUESTS.md`).
