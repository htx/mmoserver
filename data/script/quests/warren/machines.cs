using System.Numerics;

namespace Scripts.Quests.Warren;

/// <summary>
/// What is shut in the Warren and how it opens, for all who are there and for a time: the turret before the control room, the four locks of the lift that
/// goes down, the debris, the Inquisitor's cell, the reactor. After that it is all as before, with other codes.
/// </summary>
internal sealed class Machines(TheWarren warren) : Script
{
    // The lift: "approximately a 1 hour period of time", the way to Teraud: "about 30 minutes" (players' guide, 2004).
    private static readonly TimeSpan mHour = TimeSpan.FromHours(1), mHalfAnHour = TimeSpan.FromMinutes(30), mShot = TimeSpan.FromSeconds(2);
    private const string WallTerminal = "object/tangible/furniture/all/shared_frn_all_data_terminal_wall_s2.iff", FreeTerminal = "object/tangible/furniture/all/shared_frn_all_data_terminal_free_s1.iff",
        Lift = "object/tangible/terminal/shared_terminal_elevator.iff", Boom = "clienteffect/combat_explosion_lair_large.cef";
    private const int TurretsRoom = 24, BeforeTurret = 23, TurretControl = 20, CellTerminal = 46, Cell = 47, CoreRoom = 44, Debris = 53, ControlCenter = 77;

    private readonly ForATime[] mLocks = [new(mHour), new(mHour), new(mHour), new(mHour)];
    private readonly ForATime mTurretOff = new(mHalfAnHour), mCellOpen = new(mHalfAnHour), mSwitchOne = new(mHalfAnHour), mSwitchTwo = new(mHalfAnHour), mReactorOff = new(mHalfAnHour), mWayClear = new(mHalfAnHour);

    /// <summary>What switches the turret off, on the disk of the dead man at the lift.</summary>
    public string TurretCode { get; private set; } = Codes.New(Random.Shared);

    /// <summary>What opens the Inquisitor's cell: Mirla knows it.</summary>
    public string CellCode { get; private set; } = Codes.New(Random.Shared);

    public bool IsCellOpen => mCellOpen.IsOn(World.Time);
    public bool IsReactorOff => mReactorOff.IsOn(World.Time);

    /// <summary>Somebody has said the word: he, for the guard.</summary>
    public Action<Player> CellOpened { get; set; } = _ => { };

    private static ulong Room(int number) => TheWarren.Room(number);

    public IEnumerable<ClosedRoom> Doors =>
    [
        Door(Debris, new(-54, -68, 1), 52, new(-54, -68, 7), "@container_name:newbie_tutorial_debris", () => mWayClear.IsOn(World.Time), 54),
        Door(Cell, new(29, -50, -149), CellTerminal, new(25, -50, -149), TheWarren.Text("cell_locked"), () => IsCellOpen),
        Door(CoreRoom, new(51, -54, -125), 43, new(47, -54, -125), "@dungeon/geonosian_madbio:door_locked", () => mSwitchOne.IsOn(World.Time) && mSwitchTwo.IsOn(World.Time)),
        Door(ControlCenter, new(43, -52, -63), 69, new(39, -52, -63), TheWarren.Text("core_warning"), () => IsReactorOff, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87)
    ];

    private static ClosedRoom Door(int room, Vector3 at, int before, Vector3 back, string warning, Func<bool> open, params int[] beyond) =>
        new(Room(room), TheWarren.Building, at, false, new Place(Room(before), back), warning, _ => open(), [.. beyond.Select(Room)]);

    protected override async Task Run()
    {
        Lifts();
        Terminals();
        Put("object/static/item/shared_item_comp_turret_base.iff", ("", ""), new Place(Room(TurretsRoom), new Vector3(24, -20, -71)));
        On("cell_entered", e => _ = Shoot(new Player(e.Source), (ulong)e.Number("previous_cell")), Room(TurretsRoom));
        On("player_chat", e => Said(new Player(e.Subject), e.Text("text")));
        Start(new Hallway(() => mWayClear.Begin(World.Time), () => mWayClear.IsOn(World.Time)));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            if (mTurretOff.HasEnded(World.Time))
            {
                TurretCode = Codes.New(Random.Shared, TurretCode);
            }
            if (mCellOpen.HasEnded(World.Time))
            {
                CellCode = Codes.New(Random.Shared, CellCode);
            }
            if (mReactorOff.HasEnded(World.Time))
            {
                Announce("core_warning");
            }
        }
    }

    private static void Announce(string key)
    {
        foreach (Player player in TheWarren.Inside)
        {
            player.Tell(TheWarren.Text(key));
        }
    }

    //=========================
    // lifts
    //=========================

    private void Lifts()
    {
        // room, the terminals above and below (number in the client's world, place), and where one stands then
        OneLift(15, 8575772, new(-16.5f, -20, -95), 8465563, new(-16.5f, -28, -95), new(-18.5f, 0, -95), () => mLocks.All(l => l.IsOn(World.Time)));
        OneLift(22, 8465553, new(3.5f, -20, -81), 8465552, new(3.5f, -28, -81), new(3.5f, 0, -79.3f));
        OneLift(35, 8465568, new(-62.5f, -28, -125), 8465575, new(-62.5f, -52, -125), new(-62.5f, 0, -123.3f));
        OneLift(36, 8465573, new(-54.5f, -28, -3), 8465574, new(-54.5f, -52, -3), new(-56.3f, 0, -3));
        OneLift(61, 8465594, new(5.5f, -60, 45), 8465595, new(5.5f, -84, 45), new(5.5f, 0, 43.3f));
        OneLift(79, 8465592, new(95.5f, -60, -87), 8465593, new(95.5f, -84, -87), new(95.5f, 0, -85.3f));
    }

    private void OneLift(int room, ulong above, Vector3 top, ulong below, Vector3 bottom, Vector3 stand, Func<bool>? opensDown = null)
    {
        LiftTerminal(room, above, top, "@elevator_text:down", player =>
        {
            if (opensDown?.Invoke() == false)
            {
                player.Tell(TheWarren.Text("elev_one_secure"));
                return;
            }
            Ride(player, room, stand with { Y = bottom.Y }, "clienteffect/elevator_descend.cef");
        });
        LiftTerminal(room, below, bottom, "@elevator_text:up", player => Ride(player, room, stand with { Y = top.Y }, "clienteffect/elevator_rise.cef"));
    }

    private void LiftTerminal(int room, ulong known, Vector3 at, string menu, Action<Player> used)
    {
        WorldObject terminal = Put(Lift, ("terminal_name", "terminal_elevator"), new Place(Room(room), at), menu, known: known);
        OnUse(terminal, player =>
        {
            if (TheWarren.IsAt(player, terminal, 5))
            {
                used(player);
            }
            else
            {
                player.Tell("@elevator_text:too_far");
            }
        });
    }

    private static void Ride(Player player, int room, Vector3 to, string effect)
    {
        player.Move(Room(room), to);
        player.Effect(effect, player);
    }

    //=========================
    // terminals
    //=========================

    private void Terminals()
    {
        // The master control room, one lock in each of its four rooms.
        (ulong, Vector3)[] locks = [(8465559, new(19.5f, -20, -121.7f)), (8465560, new(35.5f, -20, -121.7f)), (8465561, new(52.2f, -20, -105)), (8465562, new(52.2f, -20, -89))];
        foreach (((ulong known, Vector3 at), int i) in locks.Select((l, i) => (l, i)))
        {
            warren.Machine(WallTerminal, (TheWarren.Messages, "mcr_term_name_on"), 25, at, known, player => _ = Unlock(player, i));
        }
        warren.Machine(FreeTerminal, (TheWarren.Messages, "turret_term_on"), TurretControl, new(-46.5f, -28, -26.4f), 8575773,
            player => player.Tell(TheWarren.Text(mTurretOff.IsOn(World.Time) ? "turret_pass_inactive" : "turret_pass_active")));
        warren.Machine(WallTerminal, (TheWarren.Items, "terminal"), CellTerminal, new(29.4f, -50, -146), 8465579, player => player.Tell(TheWarren.Text(IsCellOpen ? "cell_open" : "cell_locked")));
        warren.Machine(WallTerminal, (TheWarren.Messages, "switch_name_1"), 40, new(-104.4f, -52, -47), 8465583, player => Switch(player, mSwitchOne, "switch_one"));
        warren.Machine(WallTerminal, (TheWarren.Messages, "switch_name_2"), 45, new(-36.4f, -54, -139.6f), 8465578, player => Switch(player, mSwitchTwo, "switch_two"));
        warren.Machine("object/tangible/container/drum/shared_warren_reactor_core.iff", (TheWarren.Items, "reactor_core"), CoreRoom, new(68.7f, -54, -125), 6525464, player => _ = ShutDown(player));
    }

    // Each terminal takes one of the four pass keys: whoever has all of them opens the lift alone, others can bring one each.
    private async Task Unlock(Player player, int number)
    {
        int key = Things.LiftKey1 + number;
        if (mLocks[number].IsOn(World.Time))
        {
            player.Tell(TheWarren.Text("mcr_term_deactivated"));
            return;
        }
        if ((await Carried.Find(player, key)).FirstOrDefault() is not { } card)
        {
            player.Tell(TheWarren.Text("mcr_term_active"));
            return;
        }
        if (mLocks[number].Begin(World.Time))
        {
            card.Vanish();
        }
        player.Tell(TheWarren.Text("mcr_term_deactivated"));
    }

    private void Switch(Player player, ForATime one, string message)
    {
        bool begun = one.Begin(World.Time);
        player.Tell(TheWarren.Text(message));
        if (begun && mSwitchOne.IsOn(World.Time) && mSwitchTwo.IsOn(World.Time))
        {
            Announce("switch_done");
        }
    }

    private async Task ShutDown(Player player)
    {
        if (IsReactorOff)
        {
            player.Tell(TheWarren.Text("core_name_off"));
            return;
        }
        Item? one = (await Carried.Find(player, Things.Rod1)).FirstOrDefault(), other = (await Carried.Find(player, Things.Rod2)).FirstOrDefault();
        if (one == null || other == null)
        {
            player.Tell(TheWarren.Text("core_name_on"));
            return;
        }
        if (mReactorOff.Begin(World.Time))
        {
            one.Vanish();
            other.Vanish();
            player.Tell(TheWarren.Text("insert_rod"));
            Announce("deactivate_core");
        }
    }

    //=========================
    // what is said
    //=========================

    private void Said(Player player, string text)
    {
        ulong room = player.Parent;
        if (room == Room(TurretControl) && Codes.IsIn(text, TurretCode) && mTurretOff.Begin(World.Time))
        {
            TellRoom(room, "turret_pass_deactivated");
        }
        else if (room == Room(CellTerminal) && Codes.IsIn(text, CellCode) && mCellOpen.Begin(World.Time))
        {
            TellRoom(room, "cell_open");
            CellOpened(player);
        }
    }

    private static void TellRoom(ulong room, string key)
    {
        foreach (Player player in TheWarren.Inside.Where(p => p.Parent == room))
        {
            player.Tell(TheWarren.Text(key));
        }
    }

    // "an automatic turret secures the exit to this elevator": one shot is enough.
    private async Task Shoot(Player player, ulong from)
    {
        if (from != Room(BeforeTurret) || mTurretOff.IsOn(World.Time))
        {
            return;
        }
        await Delay(mShot);
        if (mTurretOff.IsOn(World.Time) || player.IsDead || (player.Parent != Room(TurretsRoom) && player.Parent != Room(25)))
        {
            return;
        }
        player.Effect(Boom, player);
        player.Kill();
    }
}

/// <summary>The debris in the round room, in front of the way down to Mirla. It lies there again when the time is over and nobody is behind it.</summary>
internal sealed class Hallway(Action cleared, Func<bool> isClear) : Script
{
    private static readonly Vector3 mPlace = new(-54.5f, -68, 2);

    protected override async Task Run()
    {
        while (true)
        {
            if (!isClear() && !TheWarren.Inside.Any(p => p.Parent == TheWarren.Room(53)))
            {
                if (await Spawn(People.Debris, new Place(TheWarren.Room(52), mPlace)) is { } debris)
                {
                    debris.CanBeHit();
                    while (!debris.IsDead && debris.Exists)
                    {
                        await WaitEvent("creature_died", debris.Id, TimeSpan.FromSeconds(1));
                    }
                    foreach (Player player in TheWarren.Inside.Where(p => p.Parent == TheWarren.Room(52)))
                    {
                        debris.Effect("clienteffect/combat_explosion_lair_large.cef", player);
                    }
                    cleared();
                }
            }
            await Delay(TimeSpan.FromSeconds(5));
        }
    }
}
