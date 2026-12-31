using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// The air of the mines, and what one can do about it: a rebreather with a better filter in it, or the ventilation, which a technician's droid can repair if
/// somebody keeps it alive.
/// </summary>
internal sealed class Mines : Script, IConversation
{
    private const int FirstRoom = 38, LastRoom = 63, BeforeMines = 32, Laboratory = 64, Rebreather = 628, Goggles = 7;
    private const string Engineering = "crafting_artisan_engineering_02";
    // The forges have air of their own.
    private static readonly int[] mClean = [54, 56, 57, 60];
    private static readonly TimeSpan mBreath = TimeSpan.FromSeconds(15), mNewDroid = TimeSpan.FromMinutes(5);
    private const int Vent = 312, NewDroid = 316;                              // tools/reference/bunker_talks.py

    private readonly ForATime mAired = new(TimeSpan.FromHours(1)), mNoDroid = new(mNewDroid);
    private readonly HashSet<ulong> mHelped = [], mFailed = [], mBusy = [];
    private ulong mEscort;

    protected override async Task Run()
    {
        WorldObject dispenser = Put("object/tangible/dungeon/death_watch_bunker/shared_filter_dispenser.iff", (TheBunker.Texts, "filter_dispenser"), new Place(TheBunker.Room(Laboratory), new Vector3(-12, -52, -149)), TheBunker.Text("mnu_issue_filter"));
        OnUse(dispenser, player => Near(player, dispenser, () => Issue(player)));
        WorldObject bench = Put("object/tangible/dungeon/death_watch_bunker/shared_workbench.iff", (TheBunker.Texts, "workbench"), new Place(TheBunker.Room(Laboratory), new Vector3(-16, -52, -149)), TheBunker.Text("mnu_workbench"));
        OnUse(bench, player => Near(player, bench, () => Augment(player)));
        OnUse(Things.Filter, TheBunker.Text("mnu_filter"), (player, filter) => _ = Alone(player, () => Combine(player, filter)));
        On("cell_entered", e => Warn(new Player(e.Source)), TheBunker.Room(BeforeMines));

        Converse(Talks.Technician, this);
        await Spawn(People.Technician, new Place(TheBunker.Room(27), new Vector3(47, -32, -54)) { Calm = true });
        while (true)
        {
            await Delay(mBreath);
            if (!mAired.IsOn(World.Time))
            {
                foreach (Player player in TheBunker.Inside.Where(p => TheBunker.RoomOf(p) is >= FirstRoom and <= LastRoom and var room && !mClean.Contains(room) && !p.IsDead && !p.IsIncapacitated && !p.Wears(Things.MineRebreather)))
                {
                    Breathe(player);
                }
            }
        }
    }

    // It hurts, but it brings nobody down ("you cannot get incapped by it").
    private static void Breathe(Player player)
    {
        const int harm = 50, least = 150;
        player.Tell(TheBunker.Text("bad_air"));
        int Of(Pool pool) => player.PointsOf(pool) > least ? harm : 0;
        player.Harm(Of(Pool.Health), Of(Pool.Action), Of(Pool.Mind));
    }

    private void Warn(Player player)
    {
        if (!mAired.IsOn(World.Time) && !player.Wears(Things.MineRebreather))
        {
            player.Tell(TheBunker.Text("allum_warning"));
        }
    }

    //=========================
    // the rebreather
    //=========================

    private void Near(Player player, WorldObject thing, Func<Task> does)
    {
        if (TheBunker.IsAt(player, thing))
        {
            _ = Alone(player, does);
        }
        else
        {
            player.Tell("@system_msg:out_of_range");
        }
    }

    private async Task Alone(Player player, Func<Task> does)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            await does();
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    private static async Task Issue(Player player)
    {
        if ((await Carried.Find(player, Things.Filter)).Count > 0)
        {
            player.Tell(TheBunker.Text("already_has_filter"));
        }
        else if (!player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
        }
        else if (await player.Receive(TheBunker.Family, Things.Filter) != null)
        {
            player.Tell(TheBunker.Text("issue_filter"));
        }
    }

    private static async Task Combine(Player player, Item filter)
    {
        if ((await Carried.Find(player, Things.GelPacket)).FirstOrDefault() is not { } gel)
        {
            player.Tell(TheBunker.Text("missing_component2"));
        }
        else if (await player.Receive(TheBunker.Family, Things.EnhancedFilter) != null)
        {
            gel.Vanish();
            filter.Vanish();
            player.Tell(TheBunker.Text("agumented_filter"));
        }
    }

    private static async Task Augment(Player player)
    {
        if (!player.HasSkill(Engineering))
        {
            player.Tell(TheBunker.Text("not_skilled"));
            return;
        }
        Item? filter = (await Carried.Find(player, Things.EnhancedFilter)).FirstOrDefault(), mask = (await Carried.Find(player, Rebreather)).FirstOrDefault();
        if (filter == null || mask == null)
        {
            player.Tell(TheBunker.Text("missing_component"));
        }
        else if (await player.Receive(Goggles, Things.MineRebreather) != null)
        {
            filter.Vanish();
            mask.Vanish();
            player.Tell(TheBunker.Text("agumented_rebreather"));
        }
    }

    //=========================
    // the ventilation
    //=========================

    public int Greeting(Player player, Npc npc) =>
        mEscort != 0 ? (player.Group.Any(p => p.Id == mEscort) || player.Id == mEscort ? 12 : 11)
        : mAired.IsOn(World.Time) ? 17
        : mNoDroid.IsOn(World.Time) ? 14
        : mFailed.Contains(player.Id) ? 13
        : mHelped.Contains(player.Id) ? 16 : 1;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer is not (Vent or NewDroid) || mEscort != 0 || mAired.IsOn(World.Time) || mNoDroid.IsOn(World.Time))
        {
            return 0;
        }
        mEscort = player.Id;
        _ = Repair(player);
        return page;
    }

    private async Task Repair(Player player)
    {
        try
        {
            bool repaired = await Drive(player);
            Tell(player, repaired ? "ventilation_repair" : "repair_failed");
            (repaired ? mHelped : mFailed).Add(player.Id);
            (repaired ? mFailed : mHelped).Remove(player.Id);
            (repaired ? mAired : mNoDroid).Begin(World.Time);
        }
        finally
        {
            mEscort = 0;
        }
    }

    // From the technician over the tool chest to the exhaust and no further. Twice the Death Watch comes to shoot at it.
    private async Task<bool> Drive(Player player)
    {
        if (await Spawn(People.RepairDroid, new Place(TheBunker.Room(27), new Vector3(45, -32, -51)) { Name = "WED15-A7" }) is not { } droid)
        {
            return false;
        }
        List<Npc> enemies = [];
        try
        {
            Tell(player, "protect_tools");
            if (!await Go(droid, 29, new(88.5f, -32, -62)))
            {
                return false;
            }
            await Raid(enemies, droid, 28, new(95, -32, -82), People.InnerGuard, People.InnerAssassin, People.InnerHenchman);
            if (!await Lasts(droid, TimeSpan.FromSeconds(30)))
            {
                return false;
            }
            Tell(player, "protect_fix");
            if (!await Go(droid, 30, new(114, -32, -71)))
            {
                return false;
            }
            await Raid(enemies, droid, 30, new(111, -32, -90), People.Bloodguard, People.InnerAssassin, People.InnerGuard);
            return await Lasts(droid, TimeSpan.FromSeconds(60));
        }
        finally
        {
            foreach (Npc npc in enemies.Append(droid).Where(n => n.Exists && !n.IsDead && !(n != droid && n.InCombat)))
            {
                npc.Destroy();
            }
        }
    }

    private static void Tell(Player player, string key)
    {
        foreach (Player one in TheBunker.Party(player))
        {
            one.Tell(TheBunker.Text(key));
        }
    }

    private async Task<bool> Go(Npc droid, int room, Vector3 to)
    {
        droid.WalkTo(new Place(TheBunker.Room(room), to), 2.5);
        for (int i = 0; i < 180 && !droid.IsDead && droid.Exists; i++)
        {
            if (await WaitEvent("npc_arrived", droid.Id, TimeSpan.FromSeconds(1)) != null || (droid.Parent == TheBunker.Room(room) && Vector3.Distance(droid.Position, to) < 1.5f))
            {
                return true;
            }
        }
        return false;
    }

    private async Task Raid(List<Npc> enemies, Npc droid, int room, Vector3 at, params int[] who)
    {
        foreach ((int one, int i) in who.Select((w, i) => (w, i)))
        {
            if (await Spawn((ulong)one, new Place(TheBunker.Room(room), at + new Vector3(1.8f * (i - 1), 0, 0))) is { } enemy)
            {
                enemies.Add(enemy);
                enemy.Attack(droid);
            }
        }
    }

    private async Task<bool> Lasts(Npc droid, TimeSpan time)
    {
        for (TimeSpan end = World.Time + time; World.Time < end;)
        {
            if (droid.IsDead || !droid.Exists)
            {
                return false;
            }
            await Delay(TimeSpan.FromSeconds(1));
        }
        return !droid.IsDead;
    }
}
