# The way to the Jedi: the Village of Aurilia

How a character begins to feel the Force, finds the Village on Dathomir, learns the Force-sensitive skills there and is sent against Mellichae (Publish 10, "The Jedi Trials", 31 August 2004). Since
December 2026 (KNOWN_ISSUES #303 to #305). What comes after it, the padawan trials, Jedi skills, Force powers and lightsabers, is in `docs/JEDI.md`.

Scripts: `data/script/jedi`. Data: migrations 367 (written by `tools/reference/village_sql.py`, the conversations by `village_talks.py`) and 368 (`village_schematics_sql.py`). Numbers are in `jedi_settings`, each with
its source; the zones read them once a minute, so they can be changed while everything runs. *Reconstructed* ones are ours.

## Who is asked

Two ways, one setting:

| `hologrind` | What it takes |
|---|---|
| 0 | badges: one mastered profession, three of the Jedi places, two of the dangerous ones, five of the easy ones, and "content" (theme parks, the Warren, the Corvette). Guides of 2004 say five of those, out of fourteen; here a character can earn five (Jabba's, Nym's, his side's, two in the Warren), so `badges_content` is 4 until the Corvette is there. It was 2 before migration 379; who had enough then has kept it |
| 1 | no badges: each character has a secret list of five professions (`character_force_professions`), drawn once and never changed. Mastering all of them does it. A holocron names the first of the first four that isn't mastered yet and is used up; then holocrons are quiet, and the fifth stays unknown |

Without the hologrind, and for whoever has the crystal already, a holocron has no effect. Holocrons are on Force sensitives, crystal hunters, drifters and dark Jedi; how often is ours.

**`/checkForceStatus`** has the client's six texts. 0: less than half; 1: from half on; 2: from 11 of 16; 3 and 4: one is missing, 3 if it is content; 5: "an inner glow". Only the first changes are known from players, the rest is reconstructed.
With the hologrind it is a fifth for each profession.

It holds for new and old characters: whoever has it all is noticed within a minute of being in a zone.

## The way there

| Step of `fs_intro` | |
|---|---|
| the old man | within one hour (ours) to three days: outdoors, away from the planet's towns, on foot, alive and in no fight. In a building, a ship, the tutorial or a town he waits for another time. He walks up and asks. "No", or no answer within three minutes: he comes again |
| 2 | the crystal. Its menu opens the quest journal. Two Sith Shadows come within the same time, attack, and have a disk. If they kill him the crystal is theirs, the quest has failed and the old man begins again. Whoever runs further than 150 m is found again later |
| 3, 4 | the disk shows a camp within 1,024 m, with four of them and a datapad |
| 6 | the datapad: a village on Dathomir. At the science outpost a woman comes and gives the waypoint again |
| done | speaking to the elder. He has another crystal for whoever has lost his |

Everything is the quest's (`character_quests`), so it goes on after a logout, on another planet and after a restart. Who comes, and what they put up, is there for one player only as long as he is.

**The mist:** within 290 m of the Village's middle, whoever hasn't been sent, or brings a fight along, is put back ("A wall of mist blocks your path").

## The clock

A phase lasts three weeks (`phase_seconds`, at least 10). `village_phase` has the number of the phase and when it began; `sf_VillagePhase` lets it go on. Every zone asks every ten seconds, so it goes on whichever zones run, and catches up after a
time without any. To begin another phase at once:

    UPDATE village_phase SET number = number + 1, begun_at = UNIX_TIMESTAMP();

(`number` modulo 4: 0 is the first phase.) People, scenery and words are those of the phase. **One quest a phase**, whatever became of it; at the end of the phase it has failed, and a quest that is done can't be done again.

| Phase | Who | Quest | Unlocks | Brings |
|---|---|---|---|---|
| 1 | Captain Sarguillo | ten patrols of eight points, 550 to 1,000 m away. One to three Shadows at a point: all of them have to die. More: leave them alone. Death, or leaving a point's Shadows alive, and the patrol begins anew | ranged accuracy | ten more, up to 2,000 m: a banner |
| 1 | Whip | five prisoners in the Shadows' camps: kill the guards, bring them home. Two attack on the way. Falling, or logging out, loses this one only | survival | sculpture 3 of 4 |
| 1 | Sivarra | five patients with seven of twelve symptoms; for master medics. The droid says what they have and gives the medicine | persuasion | five more: a pendant (+5 combat medicine experimentation); five more: a plant |
| 1 | Quharek | the sensor array: four components, each taken out, analyzed, made anew, calibrated in a game of its own, put in | assembly | sculpture 4 of 4 |
| 2 | Dageerin | eight camps, three a day; most are found with the radiation sensor only | melee speed | a lathe powerup, which has no use yet |
| 2 | Whip | five crates from wrecks on Endor | vehicle control | a crystal: +2,000 health for 2 hours, every 3 days |
| 2 | Eozlin | eight resources, each where it is at least 50% (any planet) | surveying | looted ores, an inorganic survey tool |
| 2 | Quharek, QT-QC | ten parts for the defenses, made by oneself | technique | |
| 3 | Captain Sarguillo | a base's commander, alive; alone or in a group | melee accuracy | a coloured crystal, another colour each time; with a partner also +900 mind for 90 minutes, every 4 days |
| 3 | Dageerin | eight camps | ranged defense | a stimulant: +10 ranged defense for five minutes, five times |
| 3 | Eozlin | eight resources | luck | ores, a survey tool |
| 3 | Quharek, QT-QC | twenty parts for the shields | experimentation | |
| 4 | Captain Sarguillo | 50 outlaws and 25 pirates in the raids; speed or defense | ranged speed or melee defense | sculpture 1 of 4 (speed) |
| 4 | Sivarra | helping fighters of one's group 50 times: heal them, and they kill one of the raiders within 90 seconds | healing | 50 more: a bacta tank |
| 4 | the chief engineer | a computer core out of a fallen satellite: a kit with six looted and four crafted parts, the rights at a starport's ticket droid (1,100 credits), its four wires. Kit, device or core lost: from the specialist, or the droid, again | repair | sculpture 2 of 4 |

**The raids** of the last phase: an hour of them, half an hour of peace. 8 and 4 for each player who is there, 40 at most. They come through three gates into the middle.

**The bases** (third phase) stand at 24 places that players of 2004 found; which letter is where changes with every third phase. Around each walk eight or nine: some have disks with a base's frequency or the way to one. The captain makes a remote of the first and a
waypoint of the second. The remote of the right letter takes the shield down, five thugs come, then the commander. He has less than an hour to live. If his guard falls, somebody of the group can take him again within five minutes.
The client's journal calls this quest one of two: who has a partner gets both crystals.

**Whoever is brought home** follows on foot and stays behind in a fight. Too far away he waits, with a waypoint.

**The projects:** what is given counts in `village_contributions` by number and by quality. When the phase is over, the best of all and of each part, by number and by quality, get an adjustment tool from Quharek (20 and 5 uses). It waits until they come. Its use, on
lightsabers, comes with them. A part made with an older one of its kind has what that one had besides; the turret what its hardware and its electronics have.

**The core:** four wires in three colours, each test says how many are right and how many are at the wrong contact. After six tests each costs 15% (reconstructed), and what is left is the chance that it survives. A ruined one means the rights to another
satellite.

## Experience and skills

**Paemos** turns experience of professions into that of the Force (`force_experience`: 1:1 for bounties, 3:1 combat, 30:1 weapons, 90:1 squad leaders...; players' guide of 2 December 2004), as much as one likes, in the client's own window. Both sides change in one
transaction (`sf_ForceConvert`), only whole ones, never more than there is, up to 5,100,000.

**Noldan** teaches what is unlocked: 50,000 for the first box, 175,000, 250,000, 350,000 and 450,000 for those of a branch, and nothing for the last. A skill point each but for the first and the last. Other players can't teach them.

| Modifiers | What they do here |
|---|---|
| `ranged_accuracy`, `ranged_speed`, `ranged_defense`, `melee_*` | in every shot and blow, as those of the professions |
| `force_vehicle_speed`, `force_vehicle_control` | a vehicle is so many percent faster and turns so much more. How much is ours |
| `camp`, `mask_scent`, `trapping`, `foraging`, `creature_harvesting`, `creature_knowledge`, `slope_move` | in what scouts do. Foraging and the others still need the scout's command |
| `force_assembly`, `force_experimentation` | added to the profession's in every session |
| `force_failure_reduction` | a point less in a hundred to fail critically |
| `force_repair_bonus` | droid repair kits. Repairing weapons, armor and clothes isn't there at all yet |
| `surveying` | samples, as an artisan's |
| `force_persuade` | trainers ask 1% less for each point (ours), a smuggler is found out less often |
| `force_luck` | corpses have 5% more credits and a second chance of 1% for more things for each point (ours) |
| `healing_*` | what medics and entertainers do |

## The end

Whoever has completed six branches (`exit_branches`) is visited by the old man again. He sends him to Mellichae's camp, within 1,024 m. Four crystals around it mend Mellichae and Daktar Bloodmoon; only the green one can be hurt, and another turns green when it is gone. After
the last, six more Shadows come. He has to be alive when Mellichae dies, then the quest `fs_exit` is done: the arm, "you may begin the padawan trials". If he dies the camp is lost and the old man comes again, as often as it takes. Others may help.

## Where the Jedi begin

- `Force.MayBeginTrials(player)` (`data/script/jedi/force.cs`): the exit is done.
- `Force.BranchesOf`, `Force.IsUnlocked`: what he has learned and may learn. A branch is unlocked by its quest being done, nothing else is kept.
- `docs/JEDI.md` goes on from here: the toolkit makes lightsabers, and the coloured crystals go into them. The power shrine still has no use.
- Bounties on players: `docs/BOUNTY_HUNTER.md`.

## For tests

- `UPDATE jedi_settings SET value = 5 WHERE name IN ('visit_least_seconds', 'visit_most_seconds');`: everybody comes at once.
- `UPDATE jedi_settings SET value = 1 WHERE name = 'hologrind';`: the other way.
- `INSERT INTO character_quests (character_id, quest_id, state, step, times_done) SELECT <id>, quest_id, 'done', 6, 1 FROM quest_definitions WHERE name = 'fs_intro';` (logged off): welcome in the Village.
- `mmoserverdb/tests/village_test.py` tests the database, `village_unittest.cc` the rules.

## Not here

- Gates, walls that open and shoot, and turrets at the bases and in the Village; the Village's own fighters.
- What factions' people do for whoever has persuasion.
- A mail with the project's results: the client has no text for it.
- What the lathe powerup does: the server has no powerups at all.
- Repairing items, for `force_repair_bonus`.
- The "content" badges of the Corvette.

## Sources

The client: `datatables/player/quests` (steps, distances, counts, texts), `skills`, `badge_map`, the string files of `quest/force_sensitive`, `conversation`, `jedi_spam`, `fs_quest_village`, the templates and windows (`Script.transfer`, `Script.calibration.game1` to `4`).
Players' guides of 31 August to December 2004: Aurilian quests, the revamp of the Jedi path, artisans in the Village, the glowing, the third phase's bases, and a journal of a plant (December 2004 to March 2005). The swganh wiki: holocrons.
Where they disagree the newer one of December 2004 counts: rescues and crates are five (one guide says six), the raids' pause half an hour (another: every two hours).
