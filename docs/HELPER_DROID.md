# The newcomer's helper droid

A green R2 that comes to everybody who begins, and to whoever learns another of the six starting professions: a few small tasks for each profession, what they bring, and gifts.
Since Jan 2027 (KNOWN_ISSUES #335 to #338, migrations 396 and 397). It is the droid of publish 8 ("Once the current tutorial has finished, new players will have novice profession quests",
notes of 27 April 2004).

What it says, the tasks, their order, how much of something they ask for, the buttons and the gifts are the client's (`string/en/new_player.stf`, `pet/pet_menu.stf`,
`base_player.stf`; the droid's look and green in `object/mobile/shared_nhelper_droid.iff` and its client data). Two players' chat logs and the pictures on the swganh wiki's page "New player - Droid
(Game Messages)" have what a task brings and the order of things; players' posts of 2004 the rest. *Reconstructed*: it follows from these without being said. *Ours*: nothing says anything.

## What the player sees

- **A newcomer** who arrives on his first planet, out of the tutorial or past it: "A control device has been added to your datapad", four seconds later the droid beside him. It
  greets him (only he sees the bubble) and asks whether he would like to begin.
- **Another starting profession** learned from a trainer: it comes at once and offers its tasks. Of several at the same moment it speaks about the first (ours).
- **Who was there before the droids** gets none by itself, only with the next starting profession he learns (reconstructed from a player: "Every time you train a new profession you'll get a helper droid"),
  or from the test terminal ("Currently testing", the last entry). Then all the starting professions he has are in its menu.
- **At each login** it comes, greets, and shows a list of the professions that aren't finished. Who has finished all and has stored it is left alone. Who was away for less than ten minutes has only
  travelled or lost his connection: no greeting and no window, and the droid is beside him again if it was before (ours).
- **Ten minutes after a "Not Now"** it asks once more, never in a fight, on a mount or with another window open.
- **Its menu:** Droid Options (Store), Profession Quests (those he has; the task again, with the count), General Help (opens the Holocron). In the datapad: Call, Store, Destroy.
- **Calling:** at once, anywhere but in a fight, for 30 seconds after one, on a mount, in somebody else's house and in space. It follows him, through doors as well, and is put beside him when it falls
  80 m behind. It can't be attacked, renamed or traded and needs no power. It is one of the five droids one can have, but is given to who has five already; another droid may be out with it.
- **Destroyed** by somebody who has played for less than eight hours it is back at the next login or finished task ("less than 8 game hours old", a player's guide of 2004); later it is gone, and his
  tasks wait, until he learns another starting profession.

## The tasks

| | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Brawler | choose a knife, a staff or an axe | a kill | one with Berserk | with a Lunge 1 | with Center of Being | 10 kills |
| Marksman | choose a pistol, a carbine or a rifle (CDEF) | a kill | with Point Blank Single | with Overcharge Shot | 10 kills | |
| Scout | advice | harvest something | 3 hides and 3 bones | craft a Lecepanine Dart | set up a camp | 90 hides |
| Artisan | survey for a mineral | sample 8 of one mineral | 19 of one metal | craft a Chemical Survey Device | 5 CDEF rifles, practice counts | |
| Entertainer | dance | play music | change your hair, lekku, horns ... | a flourish | go into a cantina or theater | entertain 3 players with one art (the client's text: 7) |
| Medic | advice | go into a medical center | diagnose somebody | tend somebody's wounds there | craft a stimpack | tend 2 players (the client's text: 5) |

- **Kills:** whoever gives the player experience; a share in a group's kill counts ("in groups", notes of 4 May 2004). A special counts if it was aimed at who dies, hit or miss; Berserk and Center of
  Being if they were used in the same fight, at most two minutes before (ours). One that was refused doesn't count.
- **Only what he does himself and from then on** counts (ours): no bought hides and ores, no deed from before the task was given. A place counts at once if he is in it already.
- **Listeners and patients** count once each, never himself. A listener has to stay for ten seconds (ours). Those who perform together share their listeners (notes of 28 April 2004).
- **Mon Calamari, Wookiees, Sullustans and Ithorians** have nothing to restyle: the client has a text for each that says so, and the task is skipped. It counts for the gifts (ours) but brings nothing.
- All professions can be worked at side by side. Whoever surrenders one keeps what he has done, and it goes on when he learns it again. Nothing is ever paid twice.

**What they bring:** 100 credits each, to the bank (six of six in the logs), and experience: 60 for the first paid task, 70 for the next ones, 50 for the camp (logs: a medic's 60 and 70, a scout's camp 50)
and 250 for the last (ours), of the kind the task is about; for a fight, of the weapon's. Advice and the choice of a weapon bring nothing. The last task of the first profession brings 100 credits and the vehicle, each
further one 1,500 credits instead: "After you finish your 1st quest, instead of items you gain about 1500 credits for completing each one" (a player's post, 2004).

**Gifts, once in a life:** for the first task of any profession a firework (one of five kinds, ours), for the second the release for one cloning, for the third a travel voucher, for the first finished profession
a vehicle rental. **Tools** at the beginning, if he has none (to whom: ours): an artisan a mineral survey device and a crafting tool, scouts and medics a crafting tool, an entertainer a slitherhorn; a scout a basic camp kit with his
fifth task, a medic the resources for one stimpack (8 organic, 8 inorganic).

**No room in the inventory:** credits and experience come, the thing stays owed until he picks the profession in the menu, finishes another task or logs in.

## The papers

They can't be given away, sold or put where others get at them (`no_trade`, ours).

- **Cloning:** the terminal asks first whether it is to be the release. "No" leads to the usual question with the fee. No insurance.
- **Ticket:** buying one opens a window with Use Voucher, Pay Fee and Cancel, without the money for it only the first and the last. Of a ticket there and back the voucher is for the way there (ours). Place, money and voucher are looked at again when he
  answers.
- **Vehicle:** "Call Rental Vehicle" in its menu puts a speederbike's device into the datapad and the bike beside him. It can be called five times; each storing ends a call. After the fifth the device is gone, also if he logs out on
  it. Where no vehicle can be called the paper isn't used up.

## For small servers

`helper_settings` has the numbers, each with its source: `listeners` 3 and `patients` 2 (ours, for small servers; the client's text says 7 and 5, and the droid adds the number that counts here), `kills`, `hides`, how long he may be away, when it asks again. They are read when a zone starts.

## How it is built

| | |
|---|---|
| `src/ZoneServer/HelperDroid.*` | the device and the droid: menus, following, calling and storing. It knows nothing of tasks and the database |
| `src/ZoneServer/NewcomerPapers.*` | the three papers |
| `data/script/quests/helper/helper.cs` | hears what happens in the zone and tells the player's own script |
| `.../newcomer.cs`, `deeds.cs` | one player: when his droid comes and what it asks; what he does for it and what that brings |
| `.../tasks.cs` | the professions, their tasks and the rules of counting (unit tests: `ParkTest`, `helper_tests.cs`) |
| `tools/reference/helper_droid_sql.py` | writes migration 396 |
| `mmoserverdb/tests/helper_test.py` | the database: rewards once, also with many connections at once; the rental |

- **Tasks are quests** (`docs/QUESTS.md`): one for each profession, a step for each task. Counts are in the database at once; a step is paid in the same transaction in which it ends. If a zone goes down between the last
  kill and the pay, it is paid at the next login.
- **Each gift is a quest of its own** with one step: taken, it is owed; done, he has it. What is owed follows from the tasks he has done, so it doesn't matter when something went wrong.
- **Two new kinds of rewards**, `bank` and `resource`.
- `helper_droids` has what isn't a quest: its name, whether he has it, how long he has played, when he was last seen, whether it was out.

## Other than first planned

- The weapon is chosen from a list. A picture of 2004 shows three buttons, Knife, Staff and Axe; but to the Publish 14 client the left one of them is the same as the cross in the corner (tried: no event of
  its own, and nothing that it changes comes along), and who only closes the window mustn't be given a knife.
- It follows as pets do: behind a speeder too it is put beside him every 80 m, not only when he slows down.
- The line with the experience comes before the droid's words, not after: it says only what the database has.
- Where it can't come (a fight, a mount, somebody else's house) pay and gifts come anyway; it comes with the next task's window as soon as it can, within five minutes, else the menu has it.
- Vehicles and pets still take 15 seconds outside towns (`docs/PETS.md`).

## Not done

The help for pilots that the client has since October 2004 ("Starship Pilot Help"). General Help opens the Holocron, not a page of it: the client has headings for it and no texts.
NPCs don't count as listeners and patients. The client's own Holocron isn't told which page to show.
