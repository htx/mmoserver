# Quests

The quest manager keeps which quests a character has taken, how far he is and
what he has been paid. A quest is a row in `quest_definitions`, its rewards are
rows in `quest_rewards`, and what happens in it is a C# script (`docs/SCRIPTING.md`).

## A quest in a script

```sql
INSERT IGNORE INTO quest_definitions (quest_id, name, repeatable, wait_seconds) VALUES (20, 'womp_rats', 1, 86400);
INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount) VALUES
  (20, 1, 0, 'credits', '', 0, 0, 100),
  (20, 2, 0, 'credits', '', 0, 0, 400),
  (20, 2, 1, 'experience', 'combat_general', 0, 0, 250),
  (20, 2, 2, 'item', '', 9, 3401, 1);
```

```csharp
[Script]
public sealed class WompRats : Script, IConversation
{
    private const int Hunting = 1, Return = 2;
    private readonly Quest mQuest = new("womp_rats");

    protected override Task Run()
    {
        Converse(200, this);
        On("creature_died", async e =>
        {
            Player player = new(e.Source);
            if (mQuest.StepOf(player) == Hunting && mQuest.Count(player) >= 10
                && await mQuest.Advance(player, Return))        // pays the 100
            {
                player.AddWaypoint("The farmer", new(120, 0, -4000), "tatooine");
            }
        });
        On("quest_finished", e =>                               // any script hears of it
        {
            if (e.Text("quest") == mQuest.Name)
            {
                new Player(e.Subject).RemoveWaypoint("The farmer");
            }
        });
        return Task.CompletedTask;
    }

    int IConversation.Greeting(Player player, Npc npc) => mQuest.StepOf(player) switch
    {
        Hunting => 3,                                           // "still at it?"
        Return => 4,                                            // "well done": its answer is event 61
        _ => mQuest.CanStart(player) ? 1 : 2
    };

    int IConversation.Answered(Player player, Npc npc, int answer, int page)
    {
        _ = answer == 60 ? mQuest.Start(player) : mQuest.Finish(player);        // pays the rest
        return page;
    }
}
```

| | |
|---|---|
| `Start` | takes it, at step 1 or another one; false if he is on it, has done it for good or has to wait (`CanStart`) |
| `Advance` | to another step; a later one pays for the step he leaves |
| `Finish` | done; pays for the last step |
| `Fail`, `Abandon` | over without pay; it can be taken again, after `Fail` when a time has passed |
| `Forget` | as if he had never done it: it can be taken and pays once more |
| `Wait` | the step waits for a time: `Of(player).Waiting`, and the event `quest_wait_over` |
| `Count`, `CountOnce` | counts something for this step; `what` is the script's own number for it: a kind of creature, or somebody's id, so that each counts once |
| `Of` | state, step, counters, when it was taken and finished, how often it was done; null if he never took it |
| `StepOf` | the step, 0 if he isn't on it |
| `Rewards` | what leaving a step can bring |
| `QuestBook.Of`, `QuestBook.IsReady` | all quests of a player; whether they are loaded |

Steps are the script's own numbers, from 1. Every step begins with nothing counted
and nothing to wait for.

What a script changes, it and all others see at once. Whoever needs to know that it is
saved waits (`await`): the answer is false if it could not be, and then the state is
again what the database has. A step that brings things isn't left while the inventory is
full; the player reads that, and the step stays.

The events `quest_started`, `quest_advanced`, `quest_finished`, `quest_failed`,
`quest_abandoned` (once it is saved), `quest_wait_over` and `quests_loaded` are for all
scripts: subject the player, fields `quest`, `from_step`, `step`. Waypoints stay in the
datapad, NPCs that a script has made don't: it makes them anew at `quests_loaded`, and in its
`Run` for who is there already (`World.Players`), as new scripts can be taken over at any time.

## Paid once

`sf_QuestStep` changes the step and pays in one transaction, and only if the character is at
the step the script thinks he is at. So a server that is killed has either done both or
nothing, the same call a second time does nothing, and a planet he has just left can't
bring him further behind the back of the next one.

- The zone gives him the credits and things only after the database has said yes. If he is
  gone by then, they are there at his next login; the same if the answer was lost (the zone's
  log says so).
- Who gives up and takes it again isn't paid again for the steps he has been paid for
  (`paid_step`), until he has done it to the end.
- Experience and standing stop at the player's limit.
- `credits` go into the inventory, and who can't carry them stays at his step; `bank` credits that don't fit are lost.

## One of several

Rewards of a step with the same `one_of` (not 0) are a group, of which one is given (migration 240):

```sql
INSERT IGNORE INTO quest_rewards (quest_id, step, place, kind, what, item_family, item_type, amount, one_of, chosen) VALUES
  (20, 2, 3, 'item', '', 9, 3402, 1, 1, 0),        -- chance: one of these two
  (20, 2, 4, 'item', '', 9, 3403, 2, 1, 0),
  (20, 2, 5, 'credits', '', 0, 0, 1000, 2, 1),     -- the player: one of these two
  (20, 2, 6, 'faction', 'jabba', 0, 0, 50, 2, 1);
```

Chance gives each of a group as often as the others. It is drawn from the character, the quest, how often he has taken it and the
step: whoever had no room, or whose zone went down, gets the same one at the next try.

**Things that belong together** have the same `bundle` (not 0) and count as one (migration 250): a helmet with its suit, or the other two.

Where the player chooses, the script asks him and says it: `Finish(player, chosen)`, `Advance(player, step, chosen)`. Without a
choice he stays at his step.

```csharp
Reward[] offered = [.. mQuest.Rewards(Return).Where(r => r.Chosen)];
await mQuest.Finish(player, offered[1]);
```

## Kinds of rewards

`credits`; `item` (`item_family` and `item_type`, `amount` of them); `experience` (`what` is
`xp_types.xp_type`); `faction` (`faction.name`, less than 0 takes away); `badge` (`badges.name`);
`command` (`startdance+western`, as from a scroll); `bank`, credits that go there; `resource`, `amount` units of something that
is to be found on his planet now, of a category (`what`: `organic`, `resource_categories.typename`) (both migration 396). With a reward that doesn't exist a quest
can't be taken, and the zone's log has the name.

Changed definitions and rewards are read when a zone starts, or when it takes over new scripts.

## The client's journal

The original client (April 2005) shows two kinds of quests, and only those in its own files. Others have
messages, waypoints and mails, as the theater managers' had.

- `journal_row`: a row of `datatables/player/quests` (188, nearly all of them the Force-sensitive village's).
- `quest_journal_rows` (migration 367): several of those rows for one quest: with step 0 as long as he is on it, with a step's number at that step; once it is behind him, or the
  quest is done, the row is completed. A row that is on again (the third camp of eight) is only on.
- `journal_list`: a quest of `datatables/questlist` (`quest/lf_safety1`), with its tasks from
  `datatables/questtask`: step 1 is the first task, step 2 the second, up to 16. Where more than one is on at a time, or the steps are others, the script says which:
  `quest.Tasks((player, progress) => (on, done))`, a bit for each task, and `quest.ShowTasks(player)` when that changes within a step.
- `quest.ShowCount(player, task, "@quest/groundquests:destroy_counter", 2, 10)` shows "Killed: 2/10" below a task, `ShowTime` the time that is left; the client forgets both at a login, so a script sends them again once `player.IsReady`.

What stands below a task, to the player's own object (object controller messages): **0x440**, a counter: the quest's name (ASCII), int32 task, what is counted (Unicode, may be "@file:key"), int32 count, int32 of how many;
**0x441**, a clock: the same up to what, then int32 how many seconds he will have *played* when the time is up. The client compares it with the played time of his player object
(package 3), which it counts on from the moment it gets it, and shows "Time Remaining 9m 50s"; once that is past it shows nothing. Tried in the original client. The server says 6360
seconds at every login, and `ShowTime` takes the time that is left and adds what he has played.

Player object, package 8, after the maximum of the force, as the original client reads it:

| Field | | |
|---|---|---|
| 4 | rows that are **completed** | int32 bytes, int32 bits, the bytes; the lowest bit of a byte first |
| 5 | rows that are **on** | the same |
| 6 | quests of the lists | int32 how many, int32 changes, for each: a byte 0, uint32 crc of the name, int64 (0), uint16 tasks that are on, uint16 tasks that are completed (a bit each), a byte 1 when it is done, int32 a number that rises with each quest |

A delta has the whole field, also of 6: a quest that isn't in it is gone from the journal.

## The sign over people with a quest

The client shows a blue sign over an NPC whose options (creature object, package 3, field 6) have the bit 0x800. All players see the same, whether they can take the quest
or have done it. The sign was there from August 2003 on (patch notes); a player of 2004 tells of it over the pirate leader of `docs/HERO_OF_TATOOINE.md`. Who else had it
isn't known: nothing in the client says it.

- In the tables: the attribute `quest_sign` in `persistent_npc_attributes` or `non_persistent_npc_attributes`. A theme park's givers get it like the seven of
  Jabba's palace (migration 245) and those of the two sides (252, 253), with their `base_conversation`.
- In a script: `npc.HasQuest = true`, and false when there is nothing to be had any more. Who sees him is told at once.

Who has it: the theater managers, the 159 of `docs/GIVERS.md`, the givers in Jabba's palace (not 8-LOM, who only lets somebody begin anew), in the Rebels' and the Emperor's theme parks, the hermit, the moisture farmer until somebody helps him, the
bounty hunter, the pirate leader when he has given up, the farmer's wife in the cave and the rancher's wife while she is free.

## Trying things out

`script/dev/quest_tool.cs` (`config_zone_scripts`, not for live servers) does by chat what scripts do: "quest start NAME",
"quest step NAME 2", "quest finish NAME", "quest list"; the file has all of them.

Tests: `quests_unittest.cc` (the manager), `mmoserverdb/tests/quest_test.py` (the database, on one of its own).

## Tables

- `quest_definitions`, `quest_rewards`.
- `character_quests`, `character_quest_counts`: what is kept for each character. Nothing else writes them.
- `quests` is an old list of names, which nothing reads.
