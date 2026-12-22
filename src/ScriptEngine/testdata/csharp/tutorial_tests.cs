using Scripts.Tutorial;

namespace Scripts.Tests;

/// <summary>
/// A tutorial station that isn't there (tutorial_unittest.cc): stands in for
/// the zone's functions, and holds its people's talks (station.cs) in one go.
/// </summary>
internal sealed class Station
{
    public const ulong Player = 8589960593;
    public const ulong Officer1 = 47513079097, BankOfficer = 47513079099, Bank = 4294968324, Bazaar = 4294968325, Droid = 47513085659,
        Cloning = 4294968326, Insurance = 4294968327, Coward = 47513085665, TrainerOfficer = 47513085681, MissionOfficer = 47513085683,
        Quartermaster = 47513085685, Drum = 2533274790395904, Food = 281474976710858;

    private readonly Action<ScriptEvent> mRaise;
    private ulong mNext = 900000;

    public int Step = 1, Room = 1, DrumItems = 2;
    public ulong Target;
    public bool HolocronOpen, Trained;
    public int Pistols;
    public readonly Dictionary<ulong, ulong> Spawned = [];      // by the template
    public readonly HashSet<ulong> Dead = [];
    public readonly List<string> Heard = [];                    // the texts' keys
    public readonly List<string> Log = [];

    public Station(Action<ScriptEvent> raise)
    {
        mRaise = raise;
        Zone.Stand = Call;
    }

    public ulong Trainer => Spawned.FirstOrDefault(s => s.Key is >= 10 and < 28).Value;

    private Value Call(string function, Value[] values)
    {
        switch (function)
        {
            case "object_exists" or "player_ready" or "player_connected" or "tutorial_state":
                return true;
            case "object_place":            // the player at 0, everything else 5 m away
                return values[0].Integer != Player && values[1].Int == 0 ? 5.0 : 0.0;
            case "creature_dead":
                return Dead.Contains(values[0].Integer);
            case "creature_kill":
                Dead.Add(values[0].Integer);
                return default;
            case "creature_points":
                return 1000;
            case "creature_target":
                return Target;
            case "container_count":
                return DrumItems;
            case "player_holocron":
                HolocronOpen = true;
                return default;
            case "player_skill_points":
                return Trained ? 235 : 250;
            case "player_tell":
                Heard.Add(values[1].Text[(values[1].Text.LastIndexOf(':') + 1)..]);
                Log.Add($"say:{Heard[^1]}");
                return default;
            case "player_sound":
                Log.Add($"sound:{values[1].Int}");
                return default;
            case "player_ask_report":
                Log.Add($"ask:{values[1].Text}");
                return default;
            case "creature_say":
                Heard.Add(values[2].Text[(values[2].Text.LastIndexOf(':') + 1)..]);
                return default;
            case "npc_create":
                Spawned[values[0].Integer] = ++mNext;
                mRaise(new ScriptEvent("npc_ready", mNext));
                return mNext;
            case "player_give":
                Pistols++;
                return default;
            case "player_has":
                return Pistols > 0;
            case "tutorial_step":
                return Step;
            case "tutorial_set_step":
                Step = values[1].Int;
                return default;
            case "tutorial_room":
                return Room;
            case "tutorial_profession":
                return "combat_brawler";
            default:
                return default;
        }
    }

    /// <summary>Talks to the end; the page it began with.</summary>
    public int Talk(ulong npc)
    {
        IConversation? talk = npc switch
        {
            Coward => new SoldierTalk(),
            MissionOfficer => new MissionOfficerTalk(),
            Quartermaster => new QuartermasterTalk(),
            _ => null
        };
        (Player player, Npc with) = (new(Player), new(npc));
        int page = talk?.Greeting(player, with) ?? 0;
        // the answer with the event is on the first page of each
        if (page == 1)
        {
            talk!.Answered(player, with, 4, 5);
        }
        return page;
    }
}

/// <summary>
/// A player going through the station. A slow one waits for the prompt before
/// each action, the others race ahead.
/// </summary>
internal sealed class Visitor(Station station, bool slow, bool skipping) : Script
{
    // Talks in which the NPC didn't do his part.
    public int Refusals { get; private set; }
    public bool Done { get; private set; }

    private Task Wait(double seconds = 0.25) => Delay(TimeSpan.FromSeconds(seconds));

    private async Task After(string prompt)
    {
        if (slow)
        {
            await Until(() => station.Heard.Contains(prompt));
            await Wait(2);
        }
    }

    private async Task Until(Func<bool> done)
    {
        while (!done())
        {
            await Wait();
        }
    }

    private async Task Does(string what, ulong subject, ulong source = Station.Player, Action<ScriptEvent>? fields = null)
    {
        ScriptEvent e = new(what, subject, source);
        fields?.Invoke(e);
        Raise(e);
        await Wait();
    }

    private Task Reports(string action) => Does("client_report", Station.Player, 0, e => e.With("action", action));

    private async Task LooksAt(ulong thing, double seconds = 0.25)
    {
        station.Target = thing;
        await Wait(seconds);
    }

    private async Task Talks(ulong npc)
    {
        await Does("conversation_started", npc);
        await Wait(0.75);
        station.Talk(npc);
        await Does("conversation_ended", npc);
    }

    private async Task TalksUntil(ulong npc, int step)
    {
        await Talks(npc);
        while (station.Step < step)
        {
            Refusals++;
            await Wait(1);
            await Talks(npc);
        }
    }

    private Task Enters(int room)
    {
        station.Room = room;
        return Does("cell_entered", 2203318222959 + (ulong)room);
    }

    private async Task Kills(ulong template)
    {
        await Until(() => station.Spawned.ContainsKey(template));
        await Wait(1);
        station.Dead.Add(station.Spawned[template]);
        await Does("creature_died", station.Spawned[template]);
    }

    protected override async Task Run()
    {
        // Part 1
        await After("mousewheel"); await Reports("zoomCamera");
        await After("chatprompt"); await Does("player_chat", Station.Player, 0, e => e.With("text", "hello"));
        await Until(() => station.HolocronOpen);
        await After("holocube"); await Reports("closeHolocron");
        await After("move_to_item_room"); await Enters(2);
        // Part 2
        await After("tut_08"); await LooksAt(Station.Officer1);
        await After("tut_11"); await Talks(Station.Officer1);
        await After("prompt_open_box"); await LooksAt(Station.Drum);
        await After("prompt_choose_open"); await Does("container_opened", Station.Drum);
        await After("prompt_take_items");
        for (ulong item = 501; item <= 502; item++)
        {
            station.DrumItems--;
            await Does("item_transferred", item, Station.Player, e => e.With("from_container", Station.Drum));
        }
        station.Target = 0;
        await After("explain_inventory"); await Reports("openInventory");
        await After("prompt_find_food"); await Does("inventory_item_examined", Station.Food, Station.Player, e => e.With("food", 1));
        await After("prompt_use_item"); await Does("food_eaten", Station.Food);
        await After("close_inventory"); await Reports("closeInventory");
        await After("visit_commerce_room"); await Enters(3);
        // Part 3
        await After("tut_28"); await Talks(Station.BankOfficer);
        await LooksAt(Station.Bank, 1);
        await After("bank_info_4"); await LooksAt(Station.Bazaar, 1);
        await After("bazaar_info_3"); station.Target = 0;
        // Part 4
        await Enters(4); await Enters(5);
        if (!skipping)
        {
            await After("clone_greeting"); await Talks(Station.Droid);
            await After("tut_37"); await Does("clone_saved", Station.Cloning);
            await After("tut_38"); await Does("items_insured", Station.Insurance);
        }
        await Enters(6);
        // Part 5
        await Enters(7);
        await After("tut_40"); await TalksUntil(Station.Coward, 17);
        await Enters(14); await Kills(4);
        // Part 6
        await Enters(8); await Kills(5);
        // Part 7
        await After("loot_pirate"); await Enters(9);
        if (!skipping)
        {
            await After("tut_40"); await Talks(Station.TrainerOfficer);
            station.Trained = true;
            await Talks(station.Trainer);
        }
        // Part 8
        await Enters(10); await TalksUntil(Station.MissionOfficer, 23);
        // Part 9
        await Enters(11); await TalksUntil(Station.Quartermaster, 26);
        await Until(() => station.Heard.Contains("make_promise"));
        await Wait(0.5);
        await Does("player_chat", Station.Player, 0, e => e.With("text", "I promise"));
        Done = true;
    }
}

/// <summary>Plays it, and tells how it went when both are done.</summary>
public abstract class PlayTest(bool slow, bool skipping) : Script
{
    protected override async Task Run()
    {
        Station station = new(Raise);
        Visitor visitor = new(station, slow, skipping);
        Start(new TutorialRun(new Player(Station.Player)));
        Start(visitor);
        for (TimeSpan began = World.Time; World.Time - began < TimeSpan.FromMinutes(30); await Delay(TimeSpan.FromMilliseconds(250)))
        {
            if (visitor.Done && station.Step == 27 && station.Heard.Contains("tut_60"))
            {
                break;
            }
        }
        Raise(new ScriptEvent("played", 1).With("done", visitor.Done ? 1 : 0).With("step", station.Step).With("room", station.Room)
            .With("refusals", visitor.Refusals).With("heard", $" {string.Join(' ', station.Heard)} "));
        End(this);                              // while the station still stands
        Zone.Stand = null;
    }
}

[Script("test/tutorial_racing")]
public sealed class RacingTest() : PlayTest(false, false);

[Script("test/tutorial_skipping")]
public sealed class SkippingTest() : PlayTest(false, true);

[Script("test/tutorial_slow")]
public sealed class SlowTest() : PlayTest(true, false);

/// <summary>What the three with a part in it say at each step: the pages, and the pistols handed out.</summary>
[Script("test/tutorial_talks")]
public sealed class TalksTest : Script
{
    protected override Task Run()
    {
        Station station = new(Raise);
        string Pages(ulong npc, params int[] steps) => string.Join(' ', steps.Select(step =>
        {
            station.Step = step;
            return $"{step}:{station.Talk(npc)}>{station.Step}";
        }));
        string soldier = Pages(Station.Coward, 1, 16, 17, 18, 19);
        int pistols = station.Pistols;
        station.Pistols = 0;                    // lost it
        soldier += " " + Pages(Station.Coward, 18);
        Raise(new ScriptEvent("played", 1).With("soldier", soldier).With("pistols", pistols)
            .With("officer", Pages(Station.MissionOfficer, 21, 22, 23, 27)).With("quartermaster", Pages(Station.Quartermaster, 22, 23, 25, 26, 27))
            .With("heard", $" {string.Join(' ', station.Heard)} "));
        Zone.Stand = null;
        return Task.CompletedTask;
    }
}

//=========================
// what a step can rely on
//=========================

/// <summary>Does something with the prompts and says what the zone was told.</summary>
internal sealed class Probe(Station station, Func<Probe, Task> what) : ProgressScript(new Player(Station.Player))
{
    public int Reminders;

    protected override async Task Run()
    {
        Record();
        await what(this);
        Raise(new ScriptEvent("probe_done", 1).With("reminders", Reminders));
    }

    public new Task Sleep(double seconds) => base.Sleep(seconds);
    public new Task Say(string message, int sound, double seconds) => base.Say(message, sound, seconds);
    public Task UntilChatted() => Until(() => Chatted);
    public Task UntilEaten(double first, double every) => Until(() => Ate, () => { Reminders++; return Task.CompletedTask; }, first, every);

    public void Tell(string when) => Raise(new ScriptEvent(when, 1).With("log", string.Join(' ', station.Log)).With("reminders", Reminders)
        .With("chatted", Chatted ? 1 : 0).With("ate", Ate ? 1 : 0).With("opened", Opened(Station.Drum) ? 1 : 0).With("inventory", InventoryOpen ? 1 : 0));
}

/// <summary>Tells the probe's state for every "tell" event.</summary>
public abstract class ProbeTest : Script
{
    private protected Station Station { get; private set; } = null!;
    private protected abstract Task What(Probe probe);

    protected override Task Run()
    {
        Station = new Station(Raise);
        Probe probe = new(Station, What);
        Start(probe);
        On("tell", _ => probe.Tell("told"));
        On("clear", _ => Station.Log.Clear());
        return Task.CompletedTask;
    }
}

[Script("test/probe_remember")]
public sealed class RememberTest : ProbeTest
{
    private protected override async Task What(Probe probe)
    {
        await probe.Sleep(1);
        await probe.UntilChatted();
    }
}

[Script("test/probe_sleep")]
public sealed class SleepTest : ProbeTest
{
    private protected override Task What(Probe probe) => probe.Sleep(5);
}

[Script("test/probe_prompts")]
public sealed class PromptsTest : ProbeTest
{
    private protected override async Task What(Probe probe)
    {
        Station.Log.Clear();
        await probe.Say("first", 100, 2);
        await probe.Say("second", 0, 0);
    }
}

[Script("test/probe_reminders")]
public sealed class RemindersTest : ProbeTest
{
    private protected override async Task What(Probe probe)
    {
        await probe.Say("prompt", 0, 1);
        await probe.UntilEaten(2, 3);
    }
}
