# The theater managers' quest

A concert series for a dancer or a musician: an audition, three shows with
promotion before each, and a scroll at the end. The managers stand backstage
in the eight guild theaters (Corellia, Naboo, Talus, Tatooine, Rori).

The script is `data/script/quests/crowd_pleaser.cs` (docs/SCRIPTING.md), which
the planets with theaters start. The data is migration 128, written by
`tools/reference/crowd_pleaser_sql.py` (edit that, not the migration). In each art it is a
quest of the quest manager (`docs/QUESTS.md`, migration 230): `crowd_pleaser_dance` and
`crowd_pleaser_music`.

## What the sources say

- The client (Publish 14) has every line: the manager's conversation
  (`conversation/quest_crowd_pleaser_manager`), the messages
  (`quest/crowd_pleaser/system_messages`) and the audience's talk
  (`quest/crowd_pleaser/audience`). They give the course of the quest, the
  people to entertain, the time before each show and the 24 hours' wait.
- The swganh wiki, "Theater Manager Quest Rewards (Game Mechanics)": the
  scrolls, Theatrical dances and Western music.
- The client's interior layouts: the hall's 56 seats.

## How it goes

1. **The offer**, to somebody who knows at least four dances or four songs.
   Who knows enough of both picks one.
2. **The audition**, before three judges: a dance (or song), two flourishes,
   another one, two more flourishes. 30 seconds for each; a wrong one fails.
3. **Promotion**: 10, 20, then 30 different players have to watch or listen,
   anywhere.
4. **The show**: 180, 150, then 120 seconds to get ready. The audience sits
   in the hall already and can be talked to: some say which dance and which
   flourishes they like, or are tired of. On stage at the start, and
   until the end.
5. After the third show the manager gives the scroll. A second series in the
   other art is open then.

A failure costs 24 hours, not the progress. One performer has the stage at a
time. Logging out loses a show that is going on, not the step.

## The audience's mood

From -8 to 8, starting at 0; a show takes 3 at its end:

| | |
|---|---|
| a dance or song not shown yet | +1 |
| the one they like / are tired of | +3 / -3 |
| a flourish they like (not one of the last two) | +1 |
| a flourish they are tired of | -2 |
| 20 seconds of nothing new | -1 |
| 20 seconds without performing, or a mood of -7 | the show is over |

## The scrolls

Used from the inventory: Theatrical and Theatrical2 (healing_dance_ability
50), or Western (healing_music_ability 40), the client's own requirements.
What was learned this way is in `character_learned_commands`, beside the
skills, and stays when a skill is given up. No skill grants these three, so
migration 128 adds them to `skillcommands`; ids there must have no gaps,
the server finds a command by its place.

## Tables

- `crowd_pleaser_shows`: people, waits, lengths and audience. The
  manager's lines name the people and the waits; change both or neither.
- `quest_rewards`: the pay and the scrolls, for the steps `Passed` and `Played`
  (`CrowdPleaser.Step`).
- `character_quests`, `character_quest_counts`: each character's step and whom they have
  entertained. `crowd_pleaser_progress` and `crowd_pleaser_audience` kept that before
  migration 230; nothing reads them any more.
- `crowd_pleaser_npcs`, `crowd_pleaser_seats`, `performance_scrolls`.

## Reconstructed, to tune

- The pay: 500 for the audition, then 1000, 2000 and 5000.
- How long the shows last (120, 150, 180 seconds) and the 30 seconds for each
  step of the audition.
- The audience's size (10, 14, 18), looks and judgement; the four dances or
  songs it takes to be offered the quest.
- Which of the manager's lines follows which.
