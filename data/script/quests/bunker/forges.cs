using System.Globalization;
using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// The three forges in the mines, where bounty hunter's armor becomes Mandalorian armor, and parts a jetpack. A master of the right craft opens the door, if he has
/// one of the minerals and a piece of the armor with him; then he and his group have five minutes before all of them are put out of the bunker.
/// </summary>
internal sealed class Forges(TheBunker bunker) : Script
{
    // "once the door is unlocked, you have 5 minutes inside the room"
    private static readonly TimeSpan mTime = TimeSpan.FromMinutes(5);

    private sealed record Forge(int Room, int Before, Vector3 Door, Vector3 Back, Vector3 Terminal, Craft Craft, params int[] Beyond)
    {
        public HashSet<ulong> Party { get; } = [];
        public TimeSpan? Until { get; set; }
        public bool Holds(Player player) => TheBunker.RoomOf(player) is var room && (room == Room || Beyond.Contains(room));
    }

    private readonly Forge[] mForges =
    [
        new(54, 51, new(-152, -60, -98), new(-154, -60, -103), new(-152.8f, -60, -101), Crafts.Tailor),
        new(60, 59, new(-233, -60, -222), new(-228, -60, -221), new(-230, -60, -220), Crafts.Armorsmith),
        new(56, 53, new(-231, -60, -126), new(-226, -60, -125), new(-228, -60, -124), Crafts.DroidEngineer, 57)
    ];

    public IEnumerable<ClosedRoom> Doors => mForges.Select(f => new ClosedRoom(TheBunker.Room(f.Room), TheBunker.Building, f.Door, false, new Place(TheBunker.Room(f.Before), f.Back), "@dungeon/geonosian_madbio:door_locked",
        player => f.Party.Contains(player.Id), [.. f.Beyond.Select(TheBunker.Room)]));

    protected override async Task Run()
    {
        foreach (Forge forge in mForges)
        {
            WorldObject terminal = Put("object/tangible/dungeon/death_watch_bunker/shared_door_control_terminal.iff", (TheBunker.Texts, "door_terminal"), new Place(TheBunker.Room(forge.Before), forge.Terminal), TheBunker.Text("mnu_open_door"));
            OnUse(terminal, player => _ = Unlock(player, terminal, forge));
        }
        // On which floor which is, say the guides: the jetpack's on the first, that of the helmet and the bracers above it.
        Start(new Station(54, new(-152, -60, -80), new(-148, -60, -80), new(-152, -60, -88), Crafts.Tailor, People.ArmorDroid, "Mandalorian Crafting Droid", this));
        Start(new Station(60, new(-250, -60, -230), new(-250, -60, -234), new(-243, -60, -232), Crafts.Armorsmith, People.ArmorDroid, "Mandalorian Crafting Droid", this));
        Start(new Station(56, new(-255, -40, -88), new(-259, -40, -88), new(-247, -40, -88), Crafts.DroidEngineer, People.ArmorDroid, "Mandalorian Crafting Droid", this));
        Start(new Station(56, new(-255, -50, -88), new(-259, -50, -88), new(-247, -50, -88), Crafts.Jetpack, People.JetpackDroid, "Jetpack Crafting Droid", this));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            foreach (Forge forge in mForges)
            {
                if (forge.Until is { } until && World.Time > until)
                {
                    Clear(forge);
                }
            }
        }
    }

    private static string? Lacks(IEnumerable<int> has, Craft craft) => has.Contains(Things.Alum) && has.Any(craft.Pieces.ContainsKey) ? null : "not_enough_ingredients";

    private async Task Unlock(Player player, WorldObject terminal, Forge forge)
    {
        if (!TheBunker.IsAt(player, terminal))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (forge.Until != null && !forge.Party.Contains(player.Id))
        {
            player.Tell(TheBunker.Text("room_in_use"));
            return;
        }
        if (forge.Until == null)
        {
            if (!player.HasSkill(forge.Craft.Skill))
            {
                player.Tell(TheBunker.Text(forge.Craft.NotSkilled));
                return;
            }
            List<int> has = [];
            foreach (int type in forge.Craft.Pieces.Keys.Append(Things.Alum))
            {
                if ((await Carried.Find(player, type)).Count > 0)
                {
                    has.Add(type);
                }
            }
            if (Lacks(has, forge.Craft) is { } lacks)
            {
                player.Tell(TheBunker.Text(lacks));
                return;
            }
            if (forge.Until != null)
            {
                return;
            }
            forge.Until = World.Time + mTime;
            foreach (Player one in TheBunker.Party(player))
            {
                forge.Party.Add(one.Id);
            }
        }
        foreach (Player one in TheBunker.Inside.Where(p => forge.Party.Contains(p.Id)))
        {
            one.Tell(TheBunker.Text("unlock_door"));
            bunker.ShowDoors(one);
        }
    }

    private void Clear(Forge forge)
    {
        forge.Until = null;
        forge.Party.Clear();
        foreach (Player player in TheBunker.Inside.ToArray())
        {
            if (forge.Holds(player))
            {
                TheBunker.PutOut(player);
            }
            else
            {
                bunker.ShowDoors(player);
            }
        }
    }

    /// <summary>It went wrong ("you and your entire group will be evacuated"), or a jetpack is made: all are out.</summary>
    public void Evacuate(int room)
    {
        if (mForges.FirstOrDefault(f => f.Room == room) is { } forge)
        {
            Clear(forge);
        }
    }

    public bool IsOpen(int room) => mForges.Any(f => f.Room == room && f.Until != null);
}

/// <summary>
/// One droid that takes the parts and the terminal beside it. The parts stay the crafter's until the piece is there; when the hardening has begun and
/// something goes wrong they are gone.
/// </summary>
internal sealed class Station(int room, Vector3 droidsPlace, Vector3 terminalsPlace, Vector3 guards, Craft craft, int droid, string name, Forges forges) : Script
{
    private static readonly TimeSpan mAnswer = TimeSpan.FromSeconds(30), mWork = TimeSpan.FromSeconds(8), mIdle = TimeSpan.FromMinutes(5);

    private enum Stage
    {
        Takes,
        Hardening,                      // may begin
        Aerating
    }

    private readonly List<(int Type, Item Item)> mGiven = [];
    private readonly List<Npc> mGuards = [];
    private WorldObject? mTerminal;
    private Player? mCrafter;
    private TimeSpan mSince;
    private Stage mStage;
    private bool mReady, mBusy;

    protected override async Task Run()
    {
        mTerminal = Put("object/tangible/dungeon/shared_terminal_free_s1.iff", ("terminal_name", "terminal_free_s1"), new Place(TheBunker.Room(room), terminalsPlace));
        OnUse(mTerminal, player => _ = Use(player));
        if (await Spawn((ulong)droid, new Place(TheBunker.Room(room), droidsPlace) { Calm = true, Name = name }) is { } npc)
        {
            OnPut(npc, (player, item) => _ = Take(player, item, npc));
        }
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            if (mCrafter is not { } crafter)
            {
                continue;
            }
            if (!forges.IsOpen(room) || !crafter.Exists)
            {
                Reset(false);
            }
            else if (crafter.IsDead)
            {
                await Fail(crafter, "died_during_crafting");
            }
            else if (mReady && World.Time - mSince > mAnswer)
            {
                await Fail(crafter, "took_too_long");
            }
            else if (!mReady && !mBusy && World.Time - mSince > mIdle)
            {
                Reset(false);
            }
        }
    }

    private void Tell(Player player, string key) => player.Tell(TheBunker.Text(key));

    //=========================
    // the parts
    //=========================

    private async Task Take(Player player, Item item, Npc npc)
    {
        if (!TheBunker.IsAt(player, npc, 8))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (!player.HasSkill(craft.Skill))
        {
            Tell(player, craft == Crafts.Jetpack ? craft.NotSkilled : craft == Crafts.Tailor ? "master_tailor_required" : craft == Crafts.Armorsmith ? "master_armorsmith_required" : "master_droidengineer_required");
            return;
        }
        if (mCrafter != null && mCrafter.Id != player.Id)
        {
            Tell(player, "same_user_only");
            return;
        }
        if (mReady || mBusy)
        {
            return;
        }
        int type = item.Type;
        int[] given = [.. mGiven.Select(g => g.Type)];
        if (craft.Refuses(given, type) is { } no)
        {
            if (no == "")
            {
                Asks(player);
            }
            else
            {
                Tell(player, no);
            }
            return;
        }
        bool first = mCrafter == null;
        mCrafter = player;
        mSince = World.Time;
        mGiven.Add((type, item));
        if (first)
        {
            _ = CallGuards(player);
        }
        if (craft.Missing([.. mGiven.Select(g => g.Type)]).Count > 0)
        {
            Asks(player);
            return;
        }
        Tell(player, "starting_to_craft");
        mStage = Stage.Hardening;
        Ready(player);
    }

    private void Asks(Player player)
    {
        Tell(player, "items_still_needed");
        foreach (int type in craft.Missing([.. mGiven.Select(g => g.Type)]))
        {
            player.Tell(type == Craft.AnyPiece ? TheBunker.Text(craft.Wants) : Crafts.Named(type));
        }
    }

    // "As soon as he drops in the first item into the droid, mobs will spawn."
    private async Task CallGuards(Player player)
    {
        int[] who = [People.Bloodguard, People.Ghost, People.InnerGuard, People.InnerAssassin];
        for (int i = 0; i < who.Length; i++)
        {
            if (await Spawn((ulong)who[i], new Place(TheBunker.Room(room), guards + new Vector3(0, 0, 1.8f * (i - 1.5f)))) is { } guard)
            {
                mGuards.Add(guard);
                guard.Attack(player);
            }
        }
    }

    //=========================
    // the process
    //=========================

    private void Ready(Player player)
    {
        mReady = true;
        mSince = World.Time;
        Tell(player, "use_terminal");
    }

    private async Task Use(Player player)
    {
        if (!TheBunker.IsAt(player, mTerminal!, 10))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (mCrafter != null && mCrafter.Id != player.Id)
        {
            Tell(player, "same_user_only");
            return;
        }
        if (!mReady)
        {
            Tell(player, "crafting_not_yet");
            return;
        }
        Stage stage = mStage;
        bool hardens = stage == Stage.Hardening;
        // "Note you cannot select Cancel in these popups."
        WindowAnswer? answer = await Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", "@terminal_name:terminal_free_s1").Set("Prompt.lblPrompt", "Text", TheBunker.Text(hardens ? "continue_manufacturing" : "finish_manufacturing"))
            .Set("btnOk", "Text", TheBunker.Text(hardens ? "continue_button" : "finish_button")).Set("btnCancel", "Visible", "false").On("", Window.Ok));
        if (answer == null || !mReady || mStage != stage || mCrafter?.Id != player.Id)
        {
            return;
        }
        mReady = false;
        mBusy = true;
        mSince = World.Time;
        try
        {
            Tell(player, hardens ? "alum_process_begun" : "aeration_process_begun");
            mStage = Stage.Aerating;
            await Delay(mWork);
            if (mCrafter?.Id != player.Id || player.IsDead)
            {
                return;                                                     // Run says that it has failed
            }
            if (hardens)
            {
                Ready(player);
            }
            else
            {
                await Finish(player);
            }
        }
        finally
        {
            mBusy = false;
        }
    }

    private async Task<bool> HasAll(Player player)
    {
        foreach ((int type, Item item) in mGiven)
        {
            if (!(await Carried.Find(player, type)).Contains(item))
            {
                return false;
            }
        }
        return true;
    }

    private async Task Finish(Player player)
    {
        if (!await HasAll(player) || !await Make(player))
        {
            await Fail(player, "fail");
            return;
        }
        foreach ((_, Item item) in mGiven)
        {
            item.Vanish();
        }
        Tell(player, "crafting_finished");
        Reset(true);
        if (craft == Crafts.Jetpack)
        {
            forges.Evacuate(room);                                          // "the entire group will be booted outside the bunker"
        }
        else
        {
            TheBunker.PutOut(player);                                       // "only the crafter"
        }
    }

    private const int Clothes = 7, Deeds = 15;
    private static readonly string[] mKinds = ["kinetic", "energy", "blast", "stun", "elemental_heat", "elemental_cold", "elemental_acid", "elemental_electrical"];
    private static readonly string[] mLines = ["cat_armor_effectiveness.armor_eff_", "cat_armor_special_protection.armor_eff_"];

    private async Task<bool> Make(Player player)
    {
        if (craft == Crafts.Jetpack)
        {
            return await player.Receive(Deeds, Things.JetpackDeed) != null;
        }
        (int type, Item old) = mGiven.First(g => craft.Pieces.ContainsKey(g.Type));
        int becomes = craft.Pieces[type].Becomes;
        Dictionary<string, string> kind = await Values(becomes), oldKind = await Values(type);
        List<(string, string)> with = [];
        // How much better than others of its kind the old piece is, by what it protects from most.
        (double piece, double usual) = mLines.SelectMany(l => mKinds.Select(k => l + k)).Select(l => (Of(old.Value(l)), Of(oldKind.GetValueOrDefault(l, "")))).Where(v => v.Item1 > 0 && v.Item2 > 0).DefaultIfEmpty((0, 0)).MaxBy(v => v.Item1);
        foreach (string line in mLines.SelectMany(l => mKinds.Select(k => l + k)))
        {
            if (Of(kind.GetValueOrDefault(line, "")) is > 0 and double own)
            {
                with.Add((line, Crafts.Protection(own, piece, usual).ToString("0.0", CultureInfo.InvariantCulture) + "%"));
            }
        }
        foreach (string line in new[] { "condition", "cat_armor_encumbrance.armor_health_encumbrance", "cat_armor_encumbrance.armor_action_encumbrance", "cat_armor_encumbrance.armor_mind_encumbrance" })
        {
            if (old.Value(line) is { Length: > 0 } value)
            {
                with.Add((line, value));
            }
        }
        with.Add(("crafter", player.Name));
        return await player.Receive(Clothes, becomes, [.. with]) != null;
    }

    private static double Of(string percent) => double.TryParse(percent.TrimEnd('%'), NumberStyles.Float, CultureInfo.InvariantCulture, out double value) ? value : 0;

    private static async Task<Dictionary<string, string>> Values(int type) =>
        (await Db.Query($"SELECT a.name, d.attribute_value FROM {Db.Table("item_family_attribute_defaults")} d INNER JOIN {Db.Table("attributes")} a ON (a.id = d.attribute_id) WHERE d.item_type_id = {type} AND d.family_id = {Clothes}"))
        .ToDictionary(r => r.Text(0), r => r.Text(1));

    //=========================
    // the end
    //=========================

    // Before the hardening nothing is lost.
    private async Task Fail(Player player, string message)
    {
        Tell(player, message);
        if (mStage == Stage.Aerating)
        {
            foreach ((int type, Item item) in mGiven)
            {
                if ((await Carried.Find(player, type)).Contains(item))
                {
                    item.Vanish();
                }
            }
        }
        Reset(true);
        forges.Evacuate(room);
    }

    private void Reset(bool sendAway)
    {
        mCrafter = null;
        mGiven.Clear();
        mReady = false;
        mStage = Stage.Takes;
        foreach (Npc guard in mGuards.Where(g => g.Exists && !g.IsDead && (sendAway || !g.InCombat)))
        {
            guard.Destroy();
        }
        mGuards.Clear();
    }
}
