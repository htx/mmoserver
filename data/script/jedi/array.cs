using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// The sensor array (crafting: assembly). Its four components are broken: taken out at its terminal, taken apart in the chief engineer's analyzer for a draft of a new one, made, calibrated, which is a
/// puzzle of its own for each, and put back.
/// </summary>
internal sealed class SensorArray : Script, IConversation
{
    private const string Texts = "quest/force_sensitive/fs_crafting", Names = "quest_item_n";
    private const int Accept = 301;
    private const int Look = 1, Tools = 2, Mend = 3;
    private static readonly Quest mQuest = new("fs_array");

    /// <summary>What the client's own world has there already, by its numbers in it: the terminal, three analyzers and the calibrator.</summary>
    private static readonly (string Kind, ulong Known, Vector3 At)[] mDevices =
    [
        ("terminal", 4725540, new(5420.1f, 78.5f, -4120.6f)), ("analyzer", 1290277, new(5376.7f, 78.5f, -4117.1f)), ("analyzer", 1290278, new(5377.2f, 78.5f, -4117.5f)),
        ("analyzer", 1290310, new(5376.8f, 78.5f, -4114.7f)), ("calibrator", 1290311, new(5378.4f, 78.5f, -4114.3f))
    ];

    private sealed record Component(int Number, string Name, int Broken, int Made, string Draft);

    private static readonly Component[] mParts =
    [
        new(0, "fs_craft_puzzle_config_processor", Things.BrokenProcessor, Things.Processor, "item/quest_item/fs_craft_puzzle_config_processor"),
        new(1, "fs_craft_puzzle_gyro_receiver", Things.BrokenGyro, Things.Gyro, "item/quest_item/fs_craft_puzzle_gyro_receiver"),
        new(2, "fs_craft_puzzle_signal_amp", Things.BrokenAmplifier, Things.Amplifier, "item/quest_item/fs_craft_puzzle_signal_amp"),
        new(3, "fs_craft_puzzle_solid_state_array", Things.BrokenArray, Things.Array, "item/quest_item/fs_craft_puzzle_solid_state_array")
    ];

    // Counted: a component is out of its socket, a new one is in, its draft is in the analyzer; and calibrated ones by their ids.
    private const ulong Out = 10, In = 20, Known = 30;

    private readonly HashSet<ulong> mBusy = [];

    protected override async Task Run()
    {
        Converse(Talks.Quharek, this);
        foreach ((string kind, ulong known, Vector3 at) in mDevices)
        {
            WorldObject device = Put($"object/tangible/item/quest/force_sensitive/shared_fs_craft_puzzle_{kind}.iff", (Names, $"fs_craft_puzzle_{kind}"), new Place(0, at),
                $"@{Texts}:menu_{(kind == "terminal" ? "access_terminal" : kind == "analyzer" ? "use_analyzer" : "use_calibrator")}", known: known);
            OnUse(device, player => _ = Use(player, kind));
        }
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(3));
            foreach (Player player in World.Players)
            {
                int step = mQuest.StepOf(player);
                if (step == Look && Work.IsNear(player, mDevices[0].At, 12))
                {
                    await mQuest.Advance(player, Tools);
                }
                else if (step == Tools && Work.IsNear(player, mDevices[1].At, 10))
                {
                    await Move(player);
                }
            }
        }
    }

    // On to the last step with what is counted already.
    private static async Task Move(Player player)
    {
        ulong[] before = [.. mQuest.Of(player)!.Counts.Where(c => c.Value > 0).Select(c => c.Key)];
        if (await mQuest.Advance(player, Mend))
        {
            foreach (ulong what in before)
            {
                mQuest.CountOnce(player, what);
            }
        }
    }

    private static Message Say(string key) => new(Texts, key);
    private static string Text(string key) => $"@{Texts}:{key}";

    private async Task Use(Player player, string kind)
    {
        if (mQuest.StepOf(player) < Look || Force.Phase != 1 || !Work.IsNear(player, mDevices.First(d => d.Kind == kind).At, 12))
        {
            return;
        }
        if (!mBusy.Add(player.Id))
        {
            player.Tell(Say("phase1_msg_cant_open_sui"));
            return;
        }
        try
        {
            if (mQuest.StepOf(player) == Look)
            {
                await mQuest.Advance(player, Tools);
            }
            await (kind switch { "terminal" => Terminal(player), "analyzer" => Analyzer(player), _ => Calibrator(player) });
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    //=========================
    // the terminal
    //=========================

    private static bool Is(Player player, ulong what, Component part) => mQuest.Of(player)?.Counted(what + (ulong)part.Number) > 0;

    private async Task Terminal(Player player)
    {
        string[] states = ["component operational", "component not found", "COMPONENT DAMAGED"];
        // a line has one text of the client: the name, with how it is before it
        string Line(Component part) => $"{(Is(player, In, part) ? "(+) " : Is(player, Out, part) ? "[ ] " : "<!> ")}{mTitles[part.Number]}: {states[Is(player, In, part) ? 0 : Is(player, Out, part) ? 1 : 2]}";
        if (await Choose(player, Text("sui_access_terminal_title"), Text(mParts.All(p => Is(player, In, p)) ? "sui_access_terminal_online" : "sui_access_terminal_offline"), mParts.Select(Line),
            Text("menu_access_terminal"), "@cancel") is not { } chosen || mQuest.StepOf(player) == 0)
        {
            return;
        }
        Component part = mParts[chosen];
        if (Is(player, In, part))
        {
            return;
        }
        if (!Is(player, Out, part))
        {
            if (!player.HasRoomFor(1))
            {
                player.Tell(Say("phase1_msg_inventory_full"));
                return;
            }
            mQuest.CountOnce(player, Out + (ulong)part.Number);
            await player.Receive(Force.Family, part.Broken);
            player.Tell(Say("phase1_msg_component_retrieved"));
            return;
        }
        // The broken one is gone before it was analyzed: there is another one (our own choice, the client has no text for it).
        if (!Is(player, Known, part) && (await Force.Find(player, part.Broken)).Count == 0)
        {
            if (player.HasRoomFor(1))
            {
                await player.Receive(Force.Family, part.Broken);
                player.Tell(Say("phase1_msg_component_retrieved"));
            }
            return;
        }
        // The socket is empty: a calibrated one goes in, if he has it.
        if ((await Force.Find(player, part.Made)).FirstOrDefault(i => mQuest.Of(player)!.Counted(i.Id) > 0) is not { } made)
        {
            player.Tell(Say("phase1_msg_comp_not_installed"));
            return;
        }
        mQuest.CountOnce(player, In + (ulong)part.Number);
        made.Vanish();
        player.Tell(Say("phase1_msg_component_replaced"));
        if (mParts.All(p => Is(player, In, p)))
        {
            player.Tell(Say("sui_access_terminal_online"));
            player.AddWaypoint("Quharek", new Vector3(5373, 78.5f, -4181), World.Planet);
        }
    }

    private static readonly string[] mTitles = ["Configuration Processor", "Gyroscopic Receiver", "Signal Amplifier", "Solid State Array"];

    //=========================
    // the analyzer
    //=========================

    private async Task Analyzer(Player player)
    {
        if (await Choose(player, Text("sui_analyzer_title"), Text("sui_analyzer_prompt0"), [Text("sui_analyzer_analyze_component"), Text("sui_analyzer_get_schematic")]) is not { } what)
        {
            return;
        }
        if (what == 0)
        {
            Component[] here = [.. mParts.Where(p => player.Has(Force.Family, p.Broken))];
            if (here.Length == 0)
            {
                player.Tell(Say("sui_analyzer_no_comp"));
                return;
            }
            if (await Choose(player, Text("sui_analyzer_title"), Text("sui_analyzer_prompt1"), here.Select(p => $"@{Names}:{p.Name}")) is not { } broken || (await Force.Find(player, here[broken].Broken)) is not [var item, ..])
            {
                return;
            }
            item.Vanish();
            mQuest.CountOnce(player, Known + (ulong)here[broken].Number);
            player.LearnSchematic(here[broken].Draft);
            player.Tell(Say("phase1_msg_component_analyzed"));
            return;
        }
        Component[] known = [.. mParts.Where(p => Is(player, Known, p))];
        if (known.Length == 0)
        {
            player.Tell(Say("sui_analyzer_no_schematic"));
            return;
        }
        if (await Choose(player, Text("sui_analyzer_title"), Text("sui_analyzer_prompt2"), known.Select(p => $"@{Names}:{p.Name}")) is { } draft && player.SchematicUses(known[draft].Draft) == 0
            && player.LearnSchematic(known[draft].Draft))
        {
            player.Tell(Say("phase1_msg_schematic_loaded"));
        }
    }

    //=========================
    // the calibrator
    //=========================

    private async Task Calibrator(Player player)
    {
        List<(Component Part, Item Item)> here = [];
        foreach (Component part in mParts)
        {
            here.AddRange((await Force.Find(player, part.Made)).Where(i => mQuest.Of(player)?.Counted(i.Id) == 0).Select(i => (part, i)));
        }
        if (here.Count == 0)
        {
            player.Tell(Say("sui_calibrator_no_comp"));
            return;
        }
        if (await Choose(player, Text("sui_calibrator_title"), Text("sui_calibrator_prompt"), here.Select(h => $"@{Names}:{h.Part.Name}")) is not { } chosen)
        {
            return;
        }
        (Component what, Item item) = here[chosen];
        Puzzle puzzle = what.Number switch { 0 => new Triangles(), 1 => new Shades(), 2 => new Graph(), _ => new Bars() };
        for (int integrity = 100; ;)
        {
            WindowAnswer? answer = await Show(player, puzzle.Window(integrity));
            if (answer == null || puzzle.IsCancelled(answer) || !player.Exists || !item.Exists || mQuest.StepOf(player) == 0)
            {
                integrity = 0;                                      // "or if the calibration process is interrupted before completion"
            }
            else
            {
                puzzle.Play(answer);
                if (puzzle.IsSolved)
                {
                    mQuest.CountOnce(player, item.Id);
                    player.Tell(Say("sui_calibration_success"));
                    return;
                }
                integrity -= puzzle.Costs;
            }
            if (integrity <= 0)
            {
                // it is of no use any more, but can be taken apart again
                item.Vanish();
                await player.Receive(Force.Family, what.Broken);
                player.Tell(Say("sui_calibration_failure"));
                return;
            }
        }
    }

    //=========================
    // Quharek
    //=========================

    private readonly HashSet<ulong> mSaid = [];

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 16;
        }
        if (mQuest.StepOf(player) > 0)
        {
            if (!mParts.All(p => Is(player, In, p)))
            {
                return 10;
            }
            _ = End(player);
            return 11;
        }
        return Force.IsDone(player, mQuest.Name) ? 13 : Work.IsBusy(player) ? 12 : 1;
    }

    private static async Task End(Player player)
    {
        if (await mQuest.Finish(player))
        {
            player.RemoveWaypoint("Quharek");
            player.Tell(Say("phase1_msg_quest_finished"));
        }
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == Accept && Work.IsFree(player, mQuest.Name))
        {
            _ = Work.Take(player, mQuest.Name);
        }
        return page;
    }
}

/// <summary>One of the calibrator's four games: the client's own windows (Script.calibration.game1 to 4).</summary>
internal abstract class Puzzle
{
    protected const string Texts = "quest/force_sensitive/fs_crafting";

    /// <summary>What a try takes of the 100 % a component has: reconstructed.</summary>
    public virtual int Costs => 10;
    public abstract bool IsSolved { get; }
    public abstract Window Window(int integrity);
    public abstract void Play(WindowAnswer answer);
    public virtual bool IsCancelled(WindowAnswer answer) => answer.Event != 0;

    protected static Window Begin(int game, string name, string attempts, string title, string description, int integrity) => new Window($"Script.calibration.game{game}")
        .Set(title, "Text", $"@{Texts}:sui_{name}_title").Set(description, "Text", $"@{Texts}:sui_{name}_description").Set(attempts, "Text", $"{integrity}%");
}

/// <summary>
/// Those with sliders. Each slider moves the things it has to move, and what has to come out is where one place of each slider would bring them; what they do is seen only after OK.
/// </summary>
internal abstract class Sliders(int sliders, int things) : Puzzle
{
    private readonly int[] mAt = [.. Enumerable.Range(0, sliders).Select(_ => Random.Shared.Next(101))];
    private readonly int[] mWanted = [.. Enumerable.Range(0, sliders).Select(_ => 10 + Random.Shared.Next(81))];
    // How much of a thing a slider moves.
    private readonly double[,] mPull = Pulls(sliders, things);

    // Near enough that the eye sees no difference.
    private const double Close = 3;

    protected abstract string SliderPath(int slider);
    public override bool IsSolved => Enumerable.Range(0, things).All(i => Math.Abs(Shown(i, false) - Shown(i, true)) <= Close);

    /// <summary>Where a thing is, or should be, 0 to 100.</summary>
    protected double Shown(int thing, bool wanted)
    {
        double sum = 0;
        for (int i = 0; i < sliders; i++)
        {
            sum += mPull[i, thing] * (wanted ? mWanted : mAt)[i];
        }
        return Math.Clamp(sum, 0, 100);
    }

    private static double[,] Pulls(int sliders, int things)
    {
        double[,] pull = new double[sliders, things];
        for (int thing = 0; thing < things; thing++)
        {
            double all = 0;
            for (int i = 0; i < sliders; i++)
            {
                // each thing has a slider of its own that moves it most
                all += pull[i, thing] = i == thing % sliders ? 1 : Random.Shared.NextDouble() * 0.35;
            }
            for (int i = 0; i < sliders; i++)
            {
                pull[i, thing] /= all;
            }
        }
        return pull;
    }

    protected Window With(Window window)
    {
        // OK is a button like others here: it doesn't close the window as that of a message does
        window.On("btnOk", Mmo.Scripting.Window.Pressed, [.. Enumerable.Range(0, sliders).Select(i => (SliderPath(i), "Value"))]).On("", Mmo.Scripting.Window.Cancelled);
        for (int i = 0; i < sliders; i++)
        {
            window.Set(SliderPath(i), "Value", mAt[i]);
        }
        return window;
    }

    public override void Play(WindowAnswer answer)
    {
        for (int i = 0; i < sliders; i++)
        {
            mAt[i] = Math.Clamp(answer.Int(i), 0, 100);
        }
    }
}

/// <summary>The solid state array: five bars, whose gaps have to stand over the line.</summary>
internal sealed class Bars() : Sliders(5, 5)
{
    private const int Width = 235, Gap = 13, Line = 93;             // of a bar, in the client's window: the line is 7 wide and begins at 96

    protected override string SliderPath(int slider) => $"comp.sliders.{slider + 1}.slider";

    public override Window Window(int integrity)
    {
        Window window = With(Begin(1, "ssa", "description.attempts", "bg.caption.lblTitle", "description.desc", integrity));
        for (int bar = 0; bar < 5; bar++)
        {
            int left = Math.Clamp((int)(Line + (Shown(bar, false) - Shown(bar, true)) * 1.6), 4, Width - Gap - 4);
            window.Set($"comp.bars.bar{bar + 1}.left", "Size", $"{left},38").Set($"comp.bars.bar{bar + 1}.right", "Location", $"{left + Gap},0").Set($"comp.bars.bar{bar + 1}.right", "Size", $"{Width - left - Gap},38")
                .Set($"comp.sliders.{bar + 1}.title", "Text", $"@{Texts}:sui_ssa_slider{bar + 1}");
        }
        return window;
    }
}

/// <summary>The signal amplifier: seven bars above, which have to be as high as those below.</summary>
internal sealed class Graph() : Sliders(3, 7)
{
    private const int Height = 134;

    protected override string SliderPath(int slider) => $"top.sliders.{slider + 1}.slider";

    public override Window Window(int integrity)
    {
        Window window = With(Begin(2, "amp", "description.attempts", "bg.caption.lblTitle", "description.desc", integrity));
        for (int bar = 0; bar < 7; bar++)
        {
            foreach ((string row, bool wanted) in new[] { ("yours", false), ("servers", true) })
            {
                int high = Math.Clamp((int)(Shown(bar, wanted) * Height / 100), 2, Height);
                window.Set($"top.bars.{row}.{bar + 1}", "Location", $"{4 + bar * 38},{Height - high}").Set($"top.bars.{row}.{bar + 1}", "Size", $"30,{high}");
            }
        }
        for (int i = 1; i <= 3; i++)
        {
            window.Set($"top.sliders.{i}.title", "Text", $"@{Texts}:sui_amp_slider{i}");
        }
        return window;
    }
}

/// <summary>The gyroscopic receiver: three fields whose shade has to be that of the ones below.</summary>
internal sealed class Shades() : Sliders(3, 3)
{
    protected override string SliderPath(int slider) => $"top.sliders.{slider + 1}.slider";

    public override Window Window(int integrity)
    {
        Window window = With(Begin(3, "gyro", "description.attempts", "bg.caption.lbltitle", "description.desc", integrity));
        for (int field = 0; field < 3; field++)
        {
            foreach ((string row, bool wanted) in new[] { ("player", false), ("server", true) })
            {
                int shade = (int)(Shown(field, wanted) * 2.55);
                window.Set($"top.bars.{row}.{field + 1}", "Color", $"#{shade:X2}{shade:X2}{shade:X2}");
            }
            window.Set($"top.sliders.{field + 1}.title", "Text", $"@{Texts}:sui_gyro_slider{field + 1}");
        }
        return window;
    }
}

/// <summary>The configuration processor: six triangles; one that is pressed changes, and two others with it.</summary>
internal sealed class Triangles : Puzzle
{
    // Which two go with each.
    private readonly (int First, int Second)[] mOthers = [.. Enumerable.Range(0, 6).Select(_ => (1 + Random.Shared.Next(2), 3 + Random.Shared.Next(3)))];
    private readonly bool[] mIs = new bool[6], mWanted = new bool[6];

    public override int Costs => 5;
    public override bool IsSolved => mIs.SequenceEqual(mWanted);

    public Triangles()
    {
        for (int i = 0; i < 6; i++)
        {
            mIs[i] = mWanted[i] = Random.Shared.Next(2) == 0;
        }
        // from the end back: so there is a way
        while (IsSolved)
        {
            for (int i = 0; i < 4; i++)
            {
                Press(Random.Shared.Next(6));
            }
        }
    }

    /// <summary>What a press changes: itself and two more.</summary>
    public IEnumerable<int> Changes(int pressed) => [pressed, (pressed + mOthers[pressed].First) % 6, (pressed + mOthers[pressed].Second) % 6];

    private void Press(int which)
    {
        foreach (int changes in Changes(which))
        {
            mIs[changes] = !mIs[changes];
        }
    }

    private static string Path(string row, int which) => $"top.triangles.{row}.{(which < 3 ? "left" : "right")}.{which % 3 + 1}";

    public override Window Window(int integrity)
    {
        Window window = Begin(4, "config", "top.description.attempts", "bg.caption.lbltitle", "top.description.desc", integrity);
        for (int i = 0; i < 6; i++)
        {
            window.On(Path("player", i), Mmo.Scripting.Window.Pressed);
        }
        window.On("", Mmo.Scripting.Window.Ok).On("", Mmo.Scripting.Window.Cancelled);
        for (int i = 0; i < 6; i++)
        {
            window.Set(Path("player", i), "Color", mIs[i] ? "#FFCC00" : "#404040").Set(Path("server", i), "Color", mWanted[i] ? "#FFCC00" : "#404040");
        }
        return window;
    }

    public override bool IsCancelled(WindowAnswer answer) => answer.Event > 6;

    // OK alone changes nothing, but is a try.
    public override void Play(WindowAnswer answer)
    {
        if (answer.Event is >= 0 and < 6)
        {
            Press(answer.Event);
        }
    }
}
