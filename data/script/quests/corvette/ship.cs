using System.Numerics;

namespace Scripts.Quests.Corvette;

/// <summary>
/// One corvette and the group that has it (rooms and ways: the guides of April and July 2004). Here: its people, doors, computers and machines, the prisoners and the
/// officer, the cupboards, the escape pods and the time; engine_room.cs has the two droids and the surge.
/// </summary>
internal sealed class Ship(DungeonVisit visit, Mission mission, TimeSpan time) : Script
{
    public const int Rooms = 66;
    private const int ComputerRoom = 24, DiskRoom = 21, LogRoom = 22, Navigation = 45, Radar = 46, Hyperdrive = 47, Closet = 49, LowerTurret = 60, FuelRoom = 27;
    private const string Keypad = "object/tangible/dungeon/shared_keypad_terminal.iff", Desktop = "object/tangible/dungeon/shared_computer_desktop.iff", Console = "object/tangible/dungeon/shared_computer_mainframe.iff",
        Chest = "object/tangible/dungeon/corellian_corvette/shared_corvette_search_neutral_destroy_01.iff";
    // How a console stands that looks that way, by the building's measure: its screen is on its left side.
    public const float East = MathF.PI, South = -MathF.PI / 2, West = 0;
    private static readonly TimeSpan mPrinting = TimeSpan.FromSeconds(2);

    private readonly HashSet<ulong> mBusy = [], mPrisoners = [];
    private ClosedRooms? mDoors;
    private ulong mOfficer;

    public ShipState State { get; } = new(mission.Work, Random.Shared);

    public IEnumerable<Player> Inside => World.Players.Where(p => p.IsReady && p.Building == visit.Building);
    public ulong Room(int number) => visit.Room(number);

    public void TellAll(string text)
    {
        foreach (Player player in Inside)
        {
            player.Tell(text);
        }
    }

    protected override async Task Run()
    {
        TimeSpan ends = World.Time + time;
        await Stands(visit.Building, Rooms);
        mDoors = new ClosedRooms([.. Doors]);
        Start(mDoors);
        Keypads();
        Computers();
        Machines();
        Cupboards();
        Pods();
        Start(new EngineRoom(this));
        _ = People();
        TimeSpan left = ends - World.Time;
        while (left > TimeSpan.Zero)
        {
            await Delay(TimeSpan.FromSeconds(1));
            TimeSpan before = left;
            left = ends - World.Time;
            if (Clock.Says(before, left) is { } words)
            {
                TellAll(TheCorvette.Text(words));
            }
        }
    }

    //=========================
    // who is aboard
    //=========================

    private async Task People()
    {
        if (mission.Work == Work.Rescue)
        {
            (int, string)[] prisoners = mission.Side switch
            {
                "rebel" => [(Corvette.People.Ian, "Ian"), (Corvette.People.RebelPrisoner, ""), (Corvette.People.RebelPrisoner2, "")],
                "imperial" => [(Corvette.People.Bledsoe, "Dr. Bledsoe"), (Corvette.People.ImperialPrisoner, ""), (Corvette.People.ImperialPrisoner2, "")],
                _ => [(Corvette.People.Vledmo, "Vledmo"), (Corvette.People.NeutralPrisoner, ""), (Corvette.People.NeutralPrisoner2, "")]
            };
            Vector3[] spots = [new(18, 0, 122), new(15, 0, 125), new(21, 0, 125)];
            foreach (((int who, string name), Vector3 at) in prisoners.Zip(spots))
            {
                if (await Spawn((ulong)who, new Place(Room(ShipState.Prison), at) { Calm = true, Name = name, Facing = MathF.PI }) is { } prisoner)
                {
                    mPrisoners.Add(prisoner.Id);
                }
            }
        }
        foreach (Row row in await Db.Query($"SELECT npc_id, room, x, y, z, part FROM {Db.Table("dungeon_people")} WHERE dungeon = {visit.Dungeon} ORDER BY place"))
        {
            int room = row.Int(1);
            if (await Spawn(row.Id(0), new Place(Room(room), new Vector3((float)row.Number(2), (float)row.Number(3), (float)row.Number(4))) { Facing = Random.Shared.NextSingle() * MathF.Tau }) is { } npc
                && row.Text(5) == "officer" && room == ShipState.Port)
            {
                mOfficer = npc.Id;
                On("creature_died", _ =>
                {
                    if (State.OfficerDied())
                    {
                        Accomplished();
                    }
                }, npc.Id);
            }
        }
    }

    /// <summary>A prisoner has been spoken to: the page he begins with. He is gone as soon as he has said what he has to say.</summary>
    public int Spoken(Npc prisoner)
    {
        if (!mPrisoners.Contains(prisoner.Id))
        {
            return 0;
        }
        if (State.IsFree(prisoner.Id))
        {
            return 9;
        }
        if (State.Free(prisoner.Id, mPrisoners.Count))
        {
            Accomplished();
        }
        _ = Leaves(prisoner);
        return 1;
    }

    private async Task Leaves(Npc prisoner)
    {
        await Delay(TimeSpan.FromMinutes(1));
        prisoner.Destroy();
    }

    private void Accomplished()
    {
        Log($"{mission.Quest}: done aboard {visit.Building}");
        TellAll(TheCorvette.Text("escape_pods"));
    }

    //=========================
    // doors
    //=========================

    private IEnumerable<ClosedRoom> Doors =>
    [
        Door(ShipState.MeetingRoom, new(-13, -12, 8), 37, new(-14.5f, -12, 8), "meeting_room_locked"),
        Door(ShipState.Elevator, new(-18, -12, 116), 53, new(-17.5f, -12, 113), "elevator_locked", Enumerable.Range(61, 6).Select(Room).ToArray()),
        Door(ShipState.Armory, new(-8, -12, 129), 54, new(-8, -12, 126.5f), "lock"),
        Door(ShipState.Prison, new(18, 0, 116), 61, new(17.5f, 0, 113.5f), "lock"),
        Door(ShipState.Starboard, new(2, 0, 128), 62, new(0, 0, 127.5f), "lock"),
        Door(ShipState.Port, new(-2, 0, 128), 62, new(0, 0, 127.5f), "lock"),
        Door(ShipState.Bridge, new(0, 0, 143), 62, new(0, 0, 140.5f), "lock")
    ];

    private ClosedRoom Door(int room, Vector3 at, int before, Vector3 back, string warning, params ulong[] beyond) =>
        new(Room(room), visit.Building, at, false, new Place(Room(before), back), TheCorvette.Text(warning), _ => State.IsOpen(room), beyond);

    /// <summary>For all: the doors of the ship don't ask who stands before them.</summary>
    public bool Opens(int room)
    {
        bool first = State.Open(room);
        foreach (Player player in Inside)
        {
            mDoors?.Show(player);
        }
        return first;
    }

    private void Keypads()
    {
        // The one of the meeting room is dead until somebody has been at the security console.
        Terminal(Keypad, ("terminal_name", "keypad"), 37, new(-14, -10.8f, 6.4f), player => player.Tell(TheCorvette.Text(State.IsOpen(ShipState.MeetingRoom) ? "already_open" : "meeting_room_locked")));
        foreach ((int door, int before, Vector3 at) in new[]
        {
            (ShipState.Armory, 54, new Vector3(-6.4f, -10.8f, 128.4f)), (ShipState.Prison, 61, new(16.2f, 1.2f, 115.2f)), (ShipState.Starboard, 62, new(1.6f, 1.2f, 126.4f)),
            (ShipState.Port, 62, new(-1.6f, 1.2f, 126.4f)), (ShipState.Bridge, 62, new(1.6f, 1.2f, 142.2f))
        })
        {
            WorldObject? keypad = null;
            keypad = Terminal(Keypad, ("terminal_name", "keypad"), before, at, player => _ = Type(player, keypad!, door));
        }
        Terminal(Console, ("terminal_name", "terminal_elevator"), ShipState.MeetingRoom, new(-3, -12, 15.5f), player => player.Tell(TheCorvette.Text(Opens(ShipState.Elevator) ? "unlock_elevator" : "already_open")), South);
    }

    private async Task Type(Player player, WorldObject keypad, int door)
    {
        if (State.IsOpen(door))
        {
            player.Tell(TheCorvette.Text("already_open"));
            return;
        }
        // The client's keypad closes itself, whichever button it was, and tells which. Of a key card no source of the time knows more than the word.
        WindowAnswer? answer = await Show(player, new Window("Script.keyPad").Set("buttonKeyCard", "Enabled", "false").Set("buttonSlice", "Visible", "false")
            .On("", Window.Ok, ("result.numberBox", "LocalText"), ("buttonEnter", "ButtonPressed")).On("", Window.Cancelled));
        if (answer is { Event: 0 } && TheCorvette.IsAt(player, keypad))
        {
            bool fits = State.Fits(door, answer.Values.FirstOrDefault() ?? "");
            player.Tell(TheCorvette.Text(!fits ? "lock" : Opens(door) ? "open" : "already_open"));
        }
    }

    //=========================
    // computers and machines
    //=========================

    private WorldObject Terminal(string template, (string, string) name, int room, Vector3 at, Action<Player> used, float facing = 0, string menu = "")
    {
        WorldObject terminal = Put(template, name, new Place(Room(room), at) { Facing = facing }, menu);
        OnUse(terminal, player =>
        {
            if (TheCorvette.IsAt(player, terminal))
            {
                used(player);
            }
            else
            {
                player.Tell("@system_msg:out_of_range");
            }
        });
        return terminal;
    }

    private void Computers()
    {
        (string, string) name = ("obj_n", "computer_desktop");
        // On the gallery above the engines, two on each side: the one that has to be started again, and the armory's. Then what the others show.
        Terminal(Desktop, name, ComputerRoom, new(-9, 0.8f, -41), player => _ = Alone(player, () => Boot(player)), MathF.PI / 2);
        Terminal(Desktop, name, ComputerRoom, new(9, 0.8f, -41), player => _ = Alone(player, () => Print(player, "armory_code", ShipState.Armory)), -MathF.PI / 2);
        Terminal(Desktop, name, ComputerRoom, new(9, 0.8f, -36.4f), player => player.Tell(TheCorvette.Text("computer_one")), -MathF.PI / 2);
        Terminal(Desktop, name, ComputerRoom, new(-9, 0.8f, -36.8f), player => player.Tell(TheCorvette.Text("computer_two")), MathF.PI / 2);
        // "the upper left most hall, make a right": the port side quarters; on the other side the other quarters, reconstructed
        Terminal(Console, name, Radar, new(-25.5f, -12, 64), player => _ = Alone(player, () => Print(player, "officer_port", ShipState.Port)), East);
        Terminal(Console, name, Navigation, new(25.5f, -12, 64), player => _ = Alone(player, () => Print(player, "officer_starboard", ShipState.Starboard)), West);
        Terminal(Console, name, LowerTurret, new(-4, -27, 78), player => _ = Alone(player, () => Print(player, "prison_code", ShipState.Prison)), East);
        // where the client has a desk each: reconstructed
        Terminal(Desktop, name, DiskRoom, new(3.2f, 12.8f, -2.3f), player => Read(player, "journal"));
        Terminal(Desktop, name, LogRoom, new(3.2f, 12.5f, 4.8f), player => Read(player, mission.Side == "neutral" ? "computer_three" : $"droid_explanation_{mission.Side}"));
        Terminal(Chest, ("frn_n", "frn_chest"), DiskRoom, new(0.2f, 12, -9), player => _ = Alone(player, () => Give(player, Things.OperationsDisk, "corvette_bootdisk_4")), 0, "@ui_radial:item_open");
    }

    // One thing at a time for each player. Not while a window waits for his answer: he may walk away from it.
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

    private void Read(Player player, string key) =>
        _ = Show(player, new Window("Script.messageBox").Set("btnRevert", "Visible", "false").Set("bg.caption.lblTitle", "Text", "@obj_n:computer_desktop").Set("Prompt.lblPrompt", "Text", TheCorvette.Text(key)).Set("btnCancel", "Visible", "false").On("", Window.Ok));

    private async Task Print(Player player, string key, int room)
    {
        player.Tell(TheCorvette.Text("loading"));
        await Delay(mPrinting);
        player.Tell(TheCorvette.Text(key));
        player.Tell(State.CodeOf(room));
    }

    private async Task Boot(Player player)
    {
        if (!State.HasBooted)
        {
            if ((await Carried.Find(player, Things.OperationsDisk)).FirstOrDefault() is { } disk)
            {
                disk.Vanish();
                State.HasBooted = true;
                player.Tell(TheCorvette.Text("insert_disk"));
            }
            else if (player.HasSkill("combat_smuggler_slicing_01"))
            {
                State.HasBooted = true;
                player.Tell(TheCorvette.Text("sliced"));
            }
            else
            {
                player.Tell(TheCorvette.Text("reboot"));
            }
            return;
        }
        await Print(player, "bridge_code", ShipState.Bridge);
    }

    // As many as want one, but nobody needs two.
    public async Task Give(Player player, int thing, string name)
    {
        if (player.Has(Loot.Odds, thing))
        {
            player.Tell("@dungeon/geonosian_madbio:trash_empty");
        }
        else if (!player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
        }
        else if (await player.Receive(Loot.Odds, thing) != null)
        {
            player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = ("obj_n", name) });
        }
    }

    private void Machines()
    {
        Terminal(Console, (TheCorvette.Texts, "fuel_name"), FuelRoom, new(-7.8f, -6.7f, -38.5f), player => _ = Adjust(player, Setting.Fuel), East);
        Terminal(Console, (TheCorvette.Texts, "hyper_name"), Hyperdrive, new(5, -12, 71), player => _ = Adjust(player, Setting.Hyperdrive), West);
        Terminal(Console, (TheCorvette.Texts, "engine_name"), ShipState.Bridge, new(-6, 0, 148.5f), player =>
        {
            // only who is here for that knows what to do with them
            if (mission.Work == Work.Destroy && !State.IsDone)
            {
                _ = Adjust(player, Setting.Engine);
            }
            else
            {
                player.Tell(TheCorvette.Text("does_nothing"));
            }
        }, East);
    }

    private async Task Adjust(Player player, Setting one)
    {
        (string title, string prompt, string set) = one switch
        {
            Setting.Fuel => ("fuel_title", "fuel_settings", "fuel"),
            Setting.Hyperdrive => ("hyperdrive_title", "hyperdrive_settings", "hypr"),
            _ => ("engine_title", "engine_settings", "engine")
        };
        ulong parent = player.Parent;
        IReadOnlyList<int> choices = ShipState.Choices(one);
        // "Exiting without making a selection will force it to its default setting": the middle one
        int percent = choices[await Choose(player, TheCorvette.Text(title), TheCorvette.Text(prompt), choices.Select(c => $"{c}%")) is { } line && line < choices.Count ? line : 1];
        if (player.Parent != parent || player.IsDead || State.IsDone)
        {
            return;
        }
        bool blows = State.Set(one, percent);
        if (one != Setting.Engine)
        {
            player.Tell(TheCorvette.Text($"{set}_{percent}"));
            return;
        }
        player.Tell(TheCorvette.Text("engine_set"));
        player.Tell($"{percent}%");
        if (blows)
        {
            TellAll(TheCorvette.Text("blew_up"));
            Accomplished();
        }
        else if (percent == choices[0])
        {
            player.Tell(TheCorvette.Text("calculations"));
            player.Tell(TheCorvette.Text("engine_reset"));
        }
        else
        {
            player.Tell(TheCorvette.Text("engine_result"));
        }
    }

    //=========================
    // what one takes along, and the way out
    //=========================

    private void Cupboards()
    {
        const string Armoire = "object/tangible/container/general/shared_tech_armoire.iff";
        foreach ((string template, string name, int room, Vector3 at, float facing) in new[]
        {
            (Armoire, "tech_armoire", LogRoom, new Vector3(5.4f, 12, 14.6f), MathF.PI), (Armoire, "tech_armoire", Closet, new(22.4f, -12, 50.8f), -MathF.PI / 2),
            ("object/tangible/container/loot/shared_astromech_container.iff", "astromech", Closet, new(19.7f, -12, 53.2f), 0), (Armoire, "tech_armoire", ShipState.Armory, new(4.5f, -12, 135.6f), MathF.PI)
        })
        {
            WorldObject? place = null;
            place = Terminal(template, ("container_name", name), room, at, player => _ = Alone(player, () => Find(player, place!)), facing, "@ui_radial:item_open");
        }
    }

    private async Task Find(Player player, WorldObject place)
    {
        if (!player.HasRoomFor(1))
        {
            player.Tell("@error_message:inv_full");
            return;
        }
        if (!State.Take(place.Id))
        {
            player.Tell("@dungeon/geonosian_madbio:trash_empty");
            return;
        }
        (int family, int type, string name) = Loot.Pick(Random.Shared.NextDouble());
        if (await player.Receive(family, type) != null)
        {
            player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = (name.Split(':')[0], name.Split(':')[1]) });
        }
    }

    // "the big yellow buttons found at the ends of the long dark corridors located along the edges of the ship"
    private void Pods()
    {
        foreach ((int room, Vector3 at) in new[] { (34, new Vector3(16.2f, -12, -17.5f)), (34, new(25, -12, 36)), (39, new(-13.8f, -12, -17.5f)), (39, new(-25, -12, 36)) })
        {
            WorldObject? button = null;
            button = Terminal("object/tangible/dungeon/shared_wall_terminal_s3.iff", ("cmd_ui_n", "cmd_escapepod"), room, at, player => _ = Escape(player, button!));
        }
    }

    private async Task Escape(Player player, WorldObject button)
    {
        if (await Show(player, new Window("Script.messageBox").Set("btnRevert", "Visible", "false").Set("bg.caption.lblTitle", "Text", "@cmd_ui_n:cmd_escapepod").Set("Prompt.lblPrompt", "Text", TheCorvette.Text("escape_pod_message"))
                .On("", Window.Ok).On("", Window.Cancelled)) is not { Event: 0 } || !TheCorvette.IsAt(player, button))
        {
            return;
        }
        await Alone(player, async () =>
        {
            if (State.IsDone)
            {
                await Rewarded(player);
            }
            await Dungeon.Leave(visit, player);
        });
    }

    // "All members of your party who ejected after the mission was complete and before the time limit": also those who hadn't taken the job.
    private async Task Rewarded(Player player)
    {
        player.GiveBadge(mission.Badge);
        bool may = mission.Quest.StepOf(player) switch
        {
            0 => await mission.Quest.Start(player, Mission.Accomplished),
            Mission.Accomplished => true,
            _ => await mission.Quest.Advance(player, Mission.Accomplished)
        };
        if (may)
        {
            foreach (Item form in await Carried.Find(player, Things.Authorization))
            {
                form.Vanish();
            }
            player.Tell(TheCorvette.Text("reward"));
        }
    }
}

/// <summary>The prisoners, on whichever ship they are.</summary>
internal sealed class Prisoners(Func<Npc, Ship?> shipOf) : IConversation
{
    public static IReadOnlyList<int> Talks =>
    [
        Corvette.Talks.Ian, Corvette.Talks.Bledsoe, Corvette.Talks.Vledmo, Corvette.Talks.RebelPrisoner, Corvette.Talks.RebelPrisoner2, Corvette.Talks.ImperialPrisoner, Corvette.Talks.ImperialPrisoner2,
        Corvette.Talks.NeutralPrisoner, Corvette.Talks.NeutralPrisoner2
    ];

    public int Greeting(Player player, Npc npc) => shipOf(npc)?.Spoken(npc) ?? 0;
}
