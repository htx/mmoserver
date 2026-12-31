using System.Numerics;

namespace Scripts.Quests.Laboratory;

/// <summary>
/// The Geonosian laboratory on Yavin IV (docs/GEONOSIAN_LAB.md). Here: its doors with their keypads, the shelves and the trash; hazards.cs has the gas, the
/// electricity and what lies in the way, people.cs who speaks, there and elsewhere.
/// </summary>
[Script]
internal sealed class TheLaboratory : Script
{
    public const ulong Building = 1627780;
    public const string Texts = "dungeon/geonosian_madbio";
    public const int Family = 9, Rooms = 44;
    public static readonly Quest Plans = new("laboratory_plans"), Cave = new("laboratory_cave");
    public static readonly Vector3 Entrance = new(-6449, 0, -400);
    private const uint Corellia = 0, Naboo = 5, Yavin = 9;
    private const float Reach = 6;
    private const int GoggleFamily = 7;
    private static readonly TimeSpan mRepair = TimeSpan.FromSeconds(10);

    private readonly HashSet<ulong> mBusy = [];
    // Shelves and trash fill again: our own choice.
    private readonly Searches mSearches = new(TimeSpan.FromMinutes(30));
    private readonly Visits mVisits = new();
    private ClosedRooms? mDoors;

    public static ulong Room(int number) => Building + (ulong)number;
    public static string Text(string key) => $"@{Texts}:{key}";
    public static IEnumerable<Player> Inside => World.Players.Where(p => p.IsReady && p.Building == Building);

    protected override async Task Run()
    {
        switch (World.PlanetId)
        {
            case Corellia:
            case Naboo:
                Start(new Herald());
                return;
            case Yavin:
                break;
            default:
                return;
        }
        Start(new OutpostMiner());
        await Stands(Building, Rooms);
        Hazards hazards = new();
        Start(hazards);
        mDoors = new ClosedRooms([.. SecurityDoors, .. hazards.Blocked]);
        Start(mDoors);
        Keypads();
        ShelvesAndTrash();
        Start(new Survivors(mVisits));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(2));
            // Whoever is out begins anew: the doors have closed behind him.
            foreach (ulong player in mVisits.Players.Except(Inside.Select(p => p.Id)).ToArray())
            {
                if (new Player(player) is not { Exists: true } one || one.IsReady)
                {
                    mVisits.Leave(player);
                }
            }
        }
    }

    public static bool IsAt(Player player, WorldObject thing, float reach = Reach) =>
        !player.IsDead && !player.IsIncapacitated && player.Parent == thing.Parent && player.DistanceTo(thing) <= reach;

    //=========================
    // doors
    //=========================

    private static ulong[] After(int first, params int[] more) => [.. Enumerable.Range(first, 44 - first).Concat(more).Select(Room)];

    private IEnumerable<ClosedRoom> SecurityDoors =>
    [
        Door(4, new(6, -18, -27), 44, new(9, -17, -26.4f), After(5)),
        Door(6, new(-48, -18, -57), 5, new(-45.5f, -18, -53), After(7)),
        Door(9, new(-82, -18, -68), 7, new(-78, -17.8f, -68), Room(10)),
        Door(24, new(-54, -22, -136), 20, new(-50, -21.8f, -136), After(25)),
        Door(21, new(-42, -22, -136), 20, new(-46, -21.8f, -136), Room(22)),
        Door(31, new(-70, -34, -244), 30, new(-70, -33.8f, -240), Room(32)),
        Door(34, new(-130, -34, -220), 33, new(-130, -33.8f, -224), Room(35)),
        Door(41, new(-24, -34, -414), 40, new(-28, -34, -414), Room(42), Room(43)),
        Door(43, new(39, -34, -334), 42, new(35.5f, -34, -336))
    ];

    private ClosedRoom Door(int room, Vector3 at, int before, Vector3 back, params ulong[] beyond) =>
        new(Room(room), Building, at, false, new Place(Room(before), back), Text("door_locked"), player => mVisits.IsOpen(player.Id, room), beyond);

    private void Keypads()
    {
        // where one stands in front of the door; a few feet above the ground
        Keypad(4, 44, new(7.6f, -17, -26.4f));
        Keypad(6, 5, new(-45.5f, -18, -55.2f));
        Keypad(9, 7, new(-80.8f, -17.8f, -67.4f));
        Keypad(24, 20, new(-51.2f, -21.8f, -136.6f));
        Keypad(21, 20, new(-44.8f, -21.8f, -135.3f));
        Keypad(31, 30, new(-70.5f, -33.8f, -242));
        Keypad(34, 33, new(-129.4f, -33.8f, -222.2f));
        Keypad(41, 40, new(-27, -34.2f, -411.5f));
        Keypad(43, 42, new(36.8f, -34, -337.5f));
    }

    private void Keypad(int room, int before, Vector3 at)
    {
        DoorLock door = Locks.All.First(l => l.Room == room);
        WorldObject keypad = Put("object/tangible/dungeon/shared_keypad_terminal.iff", ("terminal_name", "terminal_geo_bunker"), new Place(Room(before), at));
        OnUse(keypad, player => _ = Use(player, keypad, door));
    }

    private async Task Use(Player player, WorldObject keypad, DoorLock door)
    {
        if (!IsAt(player, keypad))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (mVisits.IsOpen(player.Id, door.Room))
        {
            Opens(player, door, "right_code");
            return;
        }
        if (mVisits.IsBroken(player.Id, door.Room))
        {
            await Alone(player, () => Mend(player, keypad, door));
            return;
        }
        bool key = (await Carried.Find(player, door.Key)).Count > 0, smuggler = player.HasSkill("combat_smuggler_novice");
        // The client's keypad closes itself, whichever button it was, and tells which.
        WindowAnswer? answer = await Show(player, new Window("Script.keyPad").Set("buttonKeyCard", "Enabled", key ? "true" : "false").Set("buttonSlice", "Visible", smuggler ? "true" : "false")
            .On("", Window.Ok, ("result.numberBox", "LocalText"), ("buttonEnter", "ButtonPressed")).On("", Window.Cancelled));
        if (answer is { Event: 0 } && IsAt(player, keypad) && !mVisits.IsOpen(player.Id, door.Room) && !mVisits.IsBroken(player.Id, door.Room))
        {
            await Alone(player, () => Try(player, door, answer.Values.FirstOrDefault() ?? "", answer.Values.ElementAtOrDefault(1)?.ToLowerInvariant() ?? ""));
        }
    }

    // One thing at a time for each player.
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

    private async Task Try(Player player, DoorLock door, string typed, string button)
    {
        switch (button)
        {
            case "keycard":
                Item? card = (await Carried.Find(player, door.Key)).FirstOrDefault();
                card?.Vanish();                                                     // it is good for one door: our own choice
                Opens(player, door, card != null ? "keycard_success" : "");
                break;
            case "slice":
                if (player.HasSkill("combat_smuggler_novice"))
                {
                    Slice(player, door);
                }
                break;
            default:
                Opens(player, door, Locks.Fits(door, typed) ? "right_code" : "");
                break;
        }
    }

    private void Opens(Player player, DoorLock door, string how)
    {
        player.Tell(Text(how != "" ? how : "bad_code"));
        if (how != "")
        {
            mVisits.Open(player.Id, door.Room);
            mDoors?.Show(player);
        }
    }

    private void Slice(Player player, DoorLock door)
    {
        int skills = Enumerable.Range(1, 4).Count(n => player.HasSkill($"combat_smuggler_slicing_0{n}"));
        if (Random.Shared.NextDouble() < Locks.SliceChance(true, skills, player.HasSkill("combat_smuggler_master")))
        {
            Opens(player, door, "hack_success");
            return;
        }
        mVisits.Break(player.Id, door.Room);
        player.Tell(Text("hack_fail"));
    }

    // "the only way to reset it is to carefully repair what damage you have done"
    private async Task Mend(Player player, WorldObject keypad, DoorLock door)
    {
        player.Animate("manipulate_medium");
        await Delay(mRepair);
        if (IsAt(player, keypad))
        {
            mVisits.Mend(player.Id, door.Room);
            player.Tell(Text("relock"));
        }
    }

    //=========================
    // shelves and trash
    //=========================

    private void ShelvesAndTrash()
    {
        (int Room, Vector3 At, float Facing)[] shelves = [(5, new(-57, -18, -37), 0), (5, new(-52, -18, -47.5f), 0), (5, new(-57, -18, -52), 0), (25, new(-83, -22, -160), 0), (35, new(-144, -34, -192), 0)];
        foreach ((int room, Vector3 at, float facing) in shelves)
        {
            WorldObject shelf = Put("object/tangible/container/drum/shared_warren_drum_tech_armoire.iff", ("container_name", "warren_tech_armoire"), new Place(Room(room), at) { Facing = facing }, "@ui_radial:item_open");
            OnUse(shelf, player => _ = Search(player, shelf, true));
        }
        (int Room, Vector3 At)[] heaps = [(8, new(-81, -18.6f, -42)), (12, new(-72, -22.4f, -110)), (13, new(-107, -22.1f, -97)), (16, new(-17, -30.2f, -114)), (25, new(-74, -22, -162))];
        foreach ((int room, Vector3 at) in heaps)
        {
            WorldObject heap = Put("object/tangible/dungeon/shared_trash_container.iff", ("obj_n", "trash_container"), new Place(Room(room), at), "@ui_radial:item_open");
            OnUse(heap, player => _ = Search(player, heap, false));
        }
    }

    private async Task Search(Player player, WorldObject place, bool shelf)
    {
        if (!IsAt(player, place))
        {
            player.Tell("@system_msg:out_of_range");
        }
        else if (!player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
        }
        else
        {
            await Alone(player, () => shelf ? OnShelf(player, place) : InTrash(player, place));
        }
    }

    private async Task OnShelf(Player player, WorldObject shelf)
    {
        if (!mSearches.Begin(player.Id, shelf.Id, World.Time))
        {
            player.Tell("@error_message:cmd_bad_target");
            return;
        }
        await Found(player, shelf, Finds.OnShelf(Random.Shared.NextDouble()));
    }

    private async Task InTrash(Player player, WorldObject heap)
    {
        Find find = mSearches.Begin(player.Id, heap.Id, World.Time) ? Finds.InTrash(Random.Shared.NextDouble()) : Find.Nothing;
        switch (find)
        {
            case Find.Nothing:
                player.Tell(Text("trash_empty"));
                break;
            case Find.Shock:
                Hazards.Shock(player, "electric_trash");
                break;
            default:
                player.Tell(Text("trash_full"));
                await Found(player, heap, Finds.Relic(Random.Shared.NextDouble()));
                break;
        }
    }

    private async Task Found(Player player, WorldObject place, int type)
    {
        if (await player.Receive(type == Hazards.Rebreather ? GoggleFamily : Family, type) == null)
        {
            mSearches.Forget(player.Id, place.Id);
            return;
        }
        player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = Named(type) });
    }

    // What the client calls it.
    public static (string, string) Named(int type) => type switch
    {
        Hazards.Rebreather => ("wearables_name", "rebreather"),
        Things.Passkey => ("item_n", "biogenic_passkey"),
        Things.Datapad => ("item_n", "biogenic_engineering_datapad"),
        Things.EngineersKey => ("item_n", "biogenic_engineering_key"),
        Things.Ampule => ("item_n", "relic_gbb_chemical_tab"),
        Things.DataDevice => ("item_n", "relic_gbb_data_tab"),
        Things.Carafe => ("item_n", "relic_gbb_honey_carafe"),
        Things.Rations => ("item_n", "relic_gbb_ration_kit"),
        Things.Ball => ("item_n", "relic_gbb_small_ball"),
        Things.SpiceContainer => ("item_n", "relic_gbb_spice_container"),
        _ => ("item_n", "relic_gbb_tech_kit")
    };
}
