# Scripting

The C++ servers provide the mechanics (networking, world, combat loop,
persistence); what happens in the game (the tutorial, quests, the combat
rules) lives in C# scripts in `data/script`, which can be changed while the
zones run. Everything stays GPL, as the code it builds on is; the split is
about who can change what, and how easily, not about closing the core.

The scripts were Lua until December 2026.

## Content sources

Content is recreated from what the client ships and from public
descriptions of the original game: the client's string files
(`newbie_tutorial/system_messages`, `newbie_tutorial/newbie_convo`, ...)
and sounds (`sound/tut_*.snd`), which the scripts already reference, plus
recordings and wiki write-ups of how things played. The leaked SOE server
source is not a source: it was never licensed, and porting or translating
it would put the project and everyone who hosts it at legal risk.

## What it needs

- To build: the .NET SDK, 10 or later (`dotnet-sdk-10.0` on Ubuntu).
- To run: the .NET runtime, 10 or later. The zone looks in `DOTNET_ROOT` and
  the usual places. Without it, or without the built scripts, a zone says so
  in its log and stops.

## Layout

| Folder | What goes there | Started by |
|---|---|---|
| `world/common/` | every planet: weather, login messages; `dungeons.cs`: the copies of dungeons (`docs/DUNGEONS.md`, `Dungeon` in `src/Scripting/Dungeons.cs`) | `config_zone_scripts` |
| `tutorial/` | the new-player tutorial: one `TutorialRun` for each player | `config_zone_scripts` |
| `quests/` | quests: the theater managers' (`docs/CROWD_PLEASER.md`), the jobs of the theme parks (`docs/JABBA.md`, `docs/FACTION_PARKS.md`), Hero of Tatooine (`docs/HERO_OF_TATOOINE.md`), the museum and the elections of Bestine (`docs/BESTINE.md`), those of the client's journal (`docs/JOURNAL_QUESTS.md`), Axkva Min's cave (`docs/NIGHTSISTER_CAVE.md`) | `config_zone_scripts` |
| `commands/` | what players' commands do besides (`command_used`) | `command_table.scripthook` |
| `combat/` | the combat rules | asked for every attack |
| `space/` | what space stations, the pilots' trainers, recruiters and chassis dealers answer, the missions in space and the corvettes of the Kessel system (`docs/SPACE.md`): `Ships`, `SpaceShip`, `Station` in `src/Scripting/Space.cs` | the talk, `Teach` and `FillTalk` |
| `medicine/` | the medicine rules: what food does, how healers heal | asked for every bite and heal |
| `dev/` | tests and tools, not for live servers: `event_logger` writes every event to the zone's log (`grep 'event:'`), `quest_tool` does quests by chat, `ship_tool` gives ships | `config_zone_scripts` |

Which zone starts what is in the database, by the path
(`script/world/common/weather.cs`): `config_zone_scripts` has the planet, the
file and a priority (the higher first). Adding a script there needs a
migration; CI checks that every path exists. `data/script/README.md` has the
conventions.

The split: **C++ is the engine** (network, object model, spatial grid,
database, movement, the combat loop, crafting mechanics), **C# is behaviour**,
and **the database is data** (loot tables, trainers, item stats, spawn tables,
the pages of conversations): content that only needs a table does not need a
script.

## Writing one

```csharp
[Script]
public sealed class RancorHunt : Script
{
    protected override async Task Run()
    {
        On("player_entered_zone", e => new Player(e.Subject).Tell("Mind the rancor."));

        while (true)
        {
            await Delay(TimeSpan.FromMinutes(10));
            if (await Spawn(rancorTemplate, new Place(0, new Vector3(100, 12, -4000))) is not { } rancor)
            {
                continue;
            }
            ScriptEvent? died = await WaitEvent("creature_died", rancor.Id, TimeSpan.FromMinutes(5));
            World.SystemMessage(died == null ? "The rancor got away." : "The rancor is dead!");
            rancor.Destroy();
        }
    }
}
```

`data/script/Scripts.csproj` opens in any C# editor. `[Script]` makes a class a
script; its name is its path under `data/script`.

**Waiting.** `Delay`, `WaitEvent` and every other `await` let the zone go on.
A script that loops without waiting stops the zone.

**Its own thread rules.** Scripts run on the zone's thread, one piece at a
time. `Task.Run` is for long calculations only: what it runs may not touch the
zone, and after the `await` the script is back on the zone's thread. Don't use
`ConfigureAwait(false)`.

**Mistakes.** An exception ends that script, or that one call of a handler,
and is in the log with file and line. Everything else goes on.

**Ids.** `Player`, `Npc`, `Creature`, `Item` and `WorldObject` are an id with
functions. What is gone by the next tick is nothing: asking it gives 0 or
false (`IsDead` true), telling it does nothing.

### What a script can do

| | |
|---|---|
| listen, wait | `On`, `WaitEvent`, `Raise` ([Events](#events)); `On(AnyEvent, ...)` |
| the zone | `World`: players, weather, system messages, the time |
| players | `Player`: tell, sounds, fly text, credits, items, experience, standing, the side they have joined, whether they have a skill, what they wear (`Wears`), badges, waypoints, teach a command or a schematic (`docs/SCHEMATICS.md`), move, the client's screen; who is in the group; which rooms the client lets him into; whether he kneels (`IsKneeling`), a man or a woman (`IsFemale`), a mail from the game (`Mail`), a payment from his cash and his bank in one (`Charge`), into his bank (`PayIntoBank`), things for another one or for credits (`Exchange`), a Jedi's Force (`FillForce`, `PayForce`); experience without a word (`ChangeExperience`), the points and number of his skills by their names (`SkillPointsIn`, `SkillsIn`), binding him to a side (`Bind`), a quarrel between two alone (`Feud`), his pets and droids away (`SendCompanionsAway`), the kind of building he is in (`Place`), whom he watches (`Attends`) and who performs with him (`Band`), the newcomer's droid (`GiveHelper`, `CallHelper`, `Helper`) |
| quests | `Quest`: take, bring on, count, wait, finish; rewards are paid once whatever happens (`docs/QUESTS.md`) |
| creatures | `Creature`: say, shout, animate, effects, points, target, harm, kill, attack somebody; bring a dead player back (`Player.Revive`) |
| NPCs | `Spawn` a template at a `Place` (a cell or the world, seated, with a name of its own, or for one player only); `Calm`: it fights nobody, can't be attacked and can be spoken to. `BeCalm` changes that at any time, also in the middle of a fight. `WalkTo` a place, `Face` somebody, `HasQuest`: the client's sign over the head (`docs/QUESTS.md`). What a script spawned goes when it stops |
| followers | `Npc.Follow(player, until)`, `Stay`, `ComeAlong`, `PartWays` ([Followers](#followers)) |
| places | `World.ClearGround` finds one where nothing stands (`besideTowns`: also in the open ground that belongs to a town), `GroundHeight`; `World.IsNight(day)` tells whether it is dark on a planet whose day is so long; `Build` puts up one of the client's buildings with its rooms, `Put` a thing in it or outside that can be used, opened (a container) or spoken to (an intercom); `FreeWay`: whether one can walk there straight |
| what lies in the way | `Barrier` (`quests/barrier.cs`): shot to pieces the way is clear for a time; `ForATime` keeps such a time |
| buildings of the world | `await Stands(building, rooms)`: goes on when the zone has put it up. Before that nothing can be put or spawned into its rooms |
| speaking to an NPC | `OnTalk` for one of its own; when its handler answers false, the conversation the NPC has anyway begins |
| space | `CallShip`: a ship of a kit, for a mission of a player or, without one, for everybody; `SpaceShip`: fly a way, attack, call out to somebody (`Taunt`), mend, go. `Player.Ships`: what he has and flies, `Jump` to a system that isn't on the galaxy map, `Land`. `Player.DropSkills` takes skills away |
| conversations | `Converse(number, IConversation)`, see below |
| using an item | `OnUse(item type, ...)`; with an entry of its own in the menu also for clothes and jewelry, and for a dead player; `Item.Show(attribute, value)` tells the zone what a database function has written into a thing |
| containers | `thing.Fill(level, number)` puts loot into one of the script's, `TakeOut` gives it; `OnOpen(thing, ...)`, `OnPut`, `OnTake`: what goes into a script's container and out of it; `OnPut(item type, ...)`: what is dropped onto an item of that type in the inventory; `OnPut` also for what is dropped on an NPC of the script's; `OnTake` also for something that lies on a corpse (`Npc.Carry`) |
| windows | `Choose(player, title, text, lines, ...)`: a list; gives the line he has chosen |
| any window of the client's | `Show(player, new Window("Script.messageBox").Set(part, property, value)....On(part, what, properties...))`: what its parts look like, what is heard of it, and what comes with it. The answer has the number of the `On` and the values. `null`: he left, didn't answer in ten minutes, or the script has taken it away (`Close`) |
| several entries in an item's menu | `OnUse(item type, ["@file:key", ">@file:key", ...], ...)`: those with ">" are under the one before; `Item.Entry` says which one it was. 10 at most |
| an entry in the menu of a creature or a thing | `Npc.SetMenu("@file:key")`; `Player.AskTicketDroids(...)`: in that of every ticket droid, for one player. The event is `object_used` with `menu_id` `Npc.OwnMenu` |
| the client's own things | `Put(..., known: number)`: what stands in the client's world file has a number there; with it the thing can be used. `SetMenu(player, text)`: what its menu says to one player only |
| what helps for a while | `Player.Buff(family, "attr_health" or a skill mod, amount, time, icon)`, `HasBuff`; `Eat`, `Heal`; `Npc.Mend` |
| resources | `Player.TakeResource("organic", 10)` |
| the client's console | `Player.Console("/ui action questJournal")` |
| what can be shot at but doesn't move | a template of family 7 and `Npc.CanBeHit()` |
| using one thing in the world | `OnUse(thing, ...)`: instead of what it does otherwise (the tutorial's travel terminals) |
| the database | `Db.Query($"... {value}")`, `Db.Execute`: values are quoted, everything happens in order |
| a player's own script | a `PlayerScript`, begun with `Start(new ...)`; stops when the player leaves the zone, or with `End` |

Texts are `"@file:key"` of the client's string files, or a `Message` where
they have gaps (`%TO`, `%DI`).

**Conversations.** The pages and answers are the database's
(`conversation_pages`, `conversation_options`). NPCs of family 13 (Scripted)
leave the rest to the script in charge of their conversation: `Greeting` gives
the first page, `Offers` says whether an answer with an event is shown,
`Answered` does what it does and gives the next page. A script's own NPC talks like
that with the attribute `base_conversation` in its template (`non_persistent_npc_attributes`).
`Player.FillTalk` fills in what the page leaves open (%TT, %TU, %TO).

### Followers

An NPC that follows a player: somebody he escorts, a droid, a pet. It walks where the
player has walked, so it gets through every door and round every rock that he got through and
round; it never goes ahead.

```csharp
Npc? guest = await Spawn(template, new Place(0, there) { Calm = true, Name = "Romo Vax" });
OnTalk(guest, player => guest.Follow(player, palace));      // until it is in that building, or near that NPC
On("follower_arrived", e => ..., guest.Id);
On("follower_lost", e => player.AddWaypoint("Romo Vax", guest.WorldPosition), guest.Id);
On("creature_died", e => ..., guest.Id);
```

- 3 to 6 m behind (`Follow` takes another distance, for several who walk behind each other), at his speed, up to 8 m/s (a player runs 5.75). It takes the straight way where that is free and shorter.
- Who rides or flies away from it (60 m; on foot 100 m) loses it: it stands still, `follower_lost`. It comes along again when he
  is within 20 m, on foot: `follower_found`.
- More than 60 m behind on foot, it is put on his trail nearer to him if nobody sees that. 5 s after an elevator it is beside him, too, and after 20 s
  where no way is known.
- In a fight of his it goes back 10 m and stays there. Enemies fight him; one in 12 of their attacks hits it. Players can't attack it.
- When he loses his connection or leaves the planet it waits for 10 minutes, then it follows nobody any more: `follower_gone`.
- `Stay` and `ComeAlong` are the script's. A zone that restarts, or takes over new scripts, has lost it: the script makes it anew.

How: `src/ZoneServer/Followers.h`, `src/Common/FollowTrail.h`.

### The combat rules

`data/script/combat/rules.cs` is not started but asked: a class derived from
`CombatRules` (`src/Scripting/Combat.cs`), figures in, figures out, for every
attack, in about 6 microseconds.

- Rebalancing works while the zones run: change a number, build
  `csharp_scripts`, and the next attack uses it.
- Every roll of the dice comes from `Roll()`.
- If the rules throw, that attack uses the old fixed ones, and the log has the
  error (once a minute, with a count).
- `combat_rules_unittest.cc` checks them against the guide and the wiki. A server that
  changes them on purpose will see it fail.

### The medicine rules

`data/script/medicine/rules.cs`, the same way: a class derived from `MedicineRules` (`src/Scripting/Medicine.cs`), asked what a
food does from its attributes and the eater's species (`docs/FOOD.md`). The answer is a refusal with a text of the client's, a buff,
something that happens at once, or nothing. Spice is asked for in the same way, and its downer (`docs/SPICE.md`). For healers (`docs/MEDICINE.md`):
how much a treatment heals, what it costs, how long the next one waits, how far medicine is thrown, the experience, how good a place is for
wounds, how poison, disease, fire and bleeding go on that no combat move has made, and how likely they take hold. Crafting asks how much an attribute of a food or a medicine can be at most. If the
rules throw, nobody can eat or heal, and nothing is lost.
`medicine_rules_unittest.cc` checks them.

## Changing one while the zones run

```
cmake --build build/linux-debug --target csharp_scripts
```

Every running zone sees the new `dotnet/scripts/Scripts.dll` within two
seconds, ends its scripts (their waits are cancelled, `finally` blocks run,
their NPCs go) and starts the new ones from the beginning. So a script reads
what it has to remember from the database, and looks at who is there already
(`World.Players`). A version that doesn't compile stays out, and the old one
goes on. The tutorial goes on at the step each player is at.

## Events

The zone raises an event where the C++ already knows something happened.
Events are queued and delivered with the next pass of the main loop, never in
the middle of the code that raised them.

An event has a `Name`, a `Subject` (what it is about), a `Source` (who caused
it, usually the player; 0 when unknown) and the fields below, numbers or
texts: `e.Number("players")`, `e.Text("planet")`.

| Event | subject | source | Fields |
|---|---|---|---|
| `player_entered_zone` | player | 0 | `player_name`, `planet`, `players` (count in the zone) |
| `player_left_zone` | player | 0 | `player_name`, `planet`, `players` |
| `creature_died` | the creature or player that died | the killer, for a death blow; otherwise 0 | `is_player` (1 or 0); `by`: the ids of all players who hurt an NPC, with spaces; `template`: the kind of NPC (`non_persistent_npcs.id`); of a player: `last`, the player who has hurt him last (also without a death blow), `shares`: "id:damage id:damage", and `duel` (1: it was one) |
| `player_incapacitated` | player | who hit him last, or 0 | |
| `creature_healed` | whom a medic has healed | the medic | |
| `item_crafted` | player | the thing, still in the crafting tool | `type`: its item type |
| `item_practiced` | player | 0 | `type`: what it would have been, in practice mode |
| `skill_learned`, `skill_dropped` | player | 0 | `skill` (its name), from whomever he has it |
| `creature_killed` | player | the NPC | once for everybody who has earned experience with it; `experience`: the kind he got most of. The special that killed is told after it (`special_used`) |
| `special_used` | player | whom it was aimed at, 0 for himself | `special` (`unarmedLunge1`): one that was carried out, hit or miss; not plain attacks |
| `resource_harvested` | player | the corpse | `kind` (`meat`, `hide`, `bone`), `amount` |
| `camp_placed` | player | the camp | `kit`: its item type |
| `player_diagnosed` | the medic | whom he has diagnosed | |
| `wound_healed` | the medic | the patient, a player | `amount`, `tended` (1: without a pack) |
| `image_designed` | the designer | his customer | `changed`: `hair` and what else has changed, with spaces |
| `ticket_voucher` | player | 0 | he buys a ticket and has a voucher: `price`, `money` (1: he could pay it); `Player.BuyTicket` answers |
| `helper_called`, `helper_stored`, `helper_destroyed`, `helper_asked`, `helper_wanted` | player | his helper droid | `why` (`hand`, `journey`, `alone`), `what` (the entry of its menu); `docs/HELPER_DROID.md` |
| `crystal_tuned` | player | the crystal | `color`: 0 to 30, -1 for one without; from `jedi/sabers.cs` (`docs/JEDI.md`) |
| `force_used` | the Jedi | whom he has used it on, or 0 | `power`: the command, e.g. `forceLightningSingle1` |
| `became_padawan` | player | 0 | he has passed the trials; from `jedi/trials.cs` |
| `became_knight` | player | 0 | `side`: `light` or `dark`; from `jedi/knights.cs` |
| `rank_given_up` | player | 0 | he wants to give up a rank of his council; `jedi/councils.cs` asks him |
| `jedi_seen` | the Jedi | 0 | `action`: `saber` (equipped), `fight` (begun with one), `power`; `viewers`: how many have seen it, `visibility` after it |
| `jedi_hunted` | the Jedi | his hunter | the hunter has killed him |
| `hunter_beaten` | the hunter | the Jedi | and the other way; `master`: 1, the hunter is a master |
| `resource_surveyed` | player | 0 | `kind` ("Rhodium Steel"), `resource` (its name), `here` (0 to 1): how much there is where he stands |
| `resource_sampled` | player | 0 | `kind`, `resource` as above, `amount` |
| `conversation_started` | NPC | player | `conversation` (its id) |
| `conversation_option_selected` | NPC | player | `option` (index chosen), `page` (page it was chosen on) |
| `conversation_ended` | NPC | player | |
| `region_entered` | region | player | `region_name`, `region_type` |
| `region_left` | region | player | `region_name`, `region_type` |
| `object_menu` | object | player | its radial menu is asked for |
| `object_used` | object | player | `menu_id` (the radial menu item) |
| `cell_entered` | the cell (room) entered | player | `building`, `previous_cell` (0 when coming in from outside) |
| `building_left` | the building | player | `previous_cell` |
| `player_chat` | player | 0 | `text` (non-ASCII characters as `?`) |
| `container_opened` | container | player | |
| `container_closed` | container | player | |
| `item_transferred` | item | player | `from_container`; `corpse` when looted |
| `inventory_item_examined` | item | player | `food` (1 for food) |
| `food_eaten` | food item | player | only if he could eat it |
| `clone_saved` | cloning terminal | player | |
| `items_insured` | insurance terminal | player | |
| `command_used` | player | 0 | `command`, `parameters`; only commands with a `command_table.scripthook` |
| `performance_started` | performer | 0 | `music` (1, or 0 for a dance), `performance`: begun, or changed to |
| `flourish` | performer | 0 | `number` |
| `performance_attended` | performer | who watches or listens from now on | `music` |
| `npc_ready` | NPC | 0 | an NPC a script asked for is in the world |
| `tutorial_started`, `tutorial_ended` | player | 0 | the login into the tutorial, the end of the connection |
| `quests_loaded` | player | 0 | his quests are there, after `player_entered_zone`; `active`: how many he is on |
| `quest_started`, `quest_advanced`, `quest_finished`, `quest_failed`, `quest_abandoned` | player | 0 | `quest` (its name), `from_step`, `step`: once it is saved |
| `quest_wait_over` | player | 0 | `quest`, `step`: what it waited for is over, now or while he was away |
| `ship_destroyed` | ship | player who has done most to it, or 0 | `kit`: what it was; `by`: the ids of all players who hit it, with spaces |
| `ship_arrived` | ship | 0 | at the end of the way that `SpaceShip.Fly` gave it |
| `ship_lost` | player | 0 | his ship is destroyed; a moment later he is at the station |
| `ship_ejected` | player | 0 | the escape pod brings him home |
| `ship_command` | player | the ship he targets, or 0 | `command`: `inspect`, `dock` or `undock` |
| `follower_arrived`, `follower_lost`, `follower_found`, `follower_gone` | NPC | whom it follows | near the goal of `Follow`; he was too fast; he is back; he was away for 10 minutes |
| `npc_arrived` | NPC | 0 | it is where `WalkTo` sent it |
| `window_answered` | player | 0 | `window`, `event` (which of its `On`), `values` (split by 0x1f), `closed`: a window of `Show` |
| `village_phase` | 0 | 0 | `number`: another phase of the Village has begun (`docs/VILLAGE.md`), from `jedi/path.cs` in every zone |
| `list_answered` | player | 0 | `window`, `line` (-1: none), `ok` (1: that button): a window of `Choose` |
| `client_report` | player | 0 | `action`: what the client reports, e.g. `zoomCamera`, `chatActive`, `openInventory`, `closeInventory`, `foodSelected`, `foodUsed`, `cloneDataSaved`, `insureItemsDone`, `closeHolocron`, `changeLookAtTarget`; `clientReady` at login |

Region and cell events are raised for players only. A player placed in a
cell without walking there (login, a warp) raises no `cell_entered`.

The client sends `client_report` for the actions the tutorial asks it to
watch; the list above is what the old tutorial code handles. Others may
exist: run the event logger in the tutorial to see every report.

Who waits for an event goes on before handlers are called. A handler may wait
too; the next event doesn't wait for it. `Raise` queues an event of a script's
own: use names that don't collide with the zone's.

## Giving scripts something new

**An event**, in the C++ where it happens:

```cpp
gScriptEngine->raiseEvent(ScriptEvent("item_looted", itemId, playerId)
    .set("count", 1.0)
    .set("template", std::string("object/tangible/...")));
```

and a line in the table above.

**A function**: an entry in `src/ZoneServer/ScriptFunctions.cpp`,

```cpp
{"player_name", [] (const Values& in, Answer& out) {
    PlayerObject* player = in.as<PlayerObject>(0);
    out = std::string(player ? player->getFirstName().getAnsi() : "");
}},
```

and a method for it in `src/Scripting` (`Objects.cs`, `World.cs`):

```csharp
public string Name => Zone.Call("player_name", Id).Text;
```

## How it works

`src/ScriptEngine/DotNetScripts.cpp` loads the .NET runtime into the zone;
the zone and the scripts give each other a table of functions, whose halves
are `DotNetScripts.h` and `src/Scripting/Exports.cs`, `CombatExports.cs`
(change both; a zone refuses a half of another size). `ScriptHost.cs` runs the
scripts. They are compiled when the server is built, not by the zones: each
zone is a process, and the compiler would cost every one of them its memory.

Tests (`src/ScriptEngine/*_unittest.cc`) run real scripts through the real
runtime: `dotnet_scripts` the machinery (`testdata/csharp/tests.cs`), `quests` the quest manager, `hero_of_tatooine` the smugglers' puzzle,
`combat_rules` the rules, `tutorial` whole tutorials in a station that isn't
there (`testdata/csharp/tutorial_tests.cs`; `Zone.Stand` takes the zone's
place).

## Still in C++

| Content | In C++ today | Moves to |
|---|---|---|
| Quest givers | `QuestGiver.cpp` checks NPC ids per conversation outcome | `quests/`, with `Converse` |
| NPC spawns and patrols | `NpcManager`, spawn regions | `spawns/`, `ai/` |
| Creature behaviour, lairs | `AttackableCreature`, `LairObject` (largely stripped) | `ai/`, with C++ keeping the primitives (move, attack, aggro events) |
| Theme parks | Jabba's palace, the Rebels' and the Emperor's are a script and tables (`docs/JABBA.md`, `docs/FACTION_PARKS.md`) | Nym's: rows for `quests/jobs.cs` |
| Mission targets | `MissionManager` | `missions/` templates; the terminal stays C++ |
| Badges by region | `BadgeRegion` | `world/` or an event hook |
| Trainers, loot | C++ and tables | stay data in the database |
