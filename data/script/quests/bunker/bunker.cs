using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// The Death Watch bunker on Endor (docs/DEATH_WATCH.md): one place for all who are in there. Here: its doors and who gets them open. watch.cs has the alarms,
/// foreman.cs the foreman's battery and pumps, mines.cs the air of the mines, voice_droid.cs the way to the overlord, forges.cs the armor, people.cs the others.
/// </summary>
[Script]
internal sealed class TheBunker : Script
{
    public const ulong Building = 5996314;
    public const string Texts = "dungeon/death_watch";
    public const int Family = 9, Rooms = 65;
    public static readonly Quest Leave = new("watch_leave"), Foreman = new("watch_foreman"), Alum = new("watch_alum"), Blood = new("watch_blood"), Rescue = new("watch_rescue");
    // In front of the bunker: where the forges put people.
    public static readonly Vector2 Outside = new(-4684, 4334);
    private const uint Endor = 3, Tatooine = 8;

    // The rooms behind the four doors.
    private const int Halls = 2, SectionA = 12, SectionB = 24, Mines = 38;

    private readonly Visits mVisits = new();
    private ClosedRooms? mDoors;

    public static ulong Room(int number) => Building + (ulong)number;
    public static string Text(string key) => $"@{Texts}:{key}";
    public static IEnumerable<Player> Inside => World.Players.Where(p => p.IsReady && p.Building == Building);
    public static int RoomOf(WorldObject thing) => thing.Parent is var cell && cell > Building && cell <= Building + Rooms ? (int)(cell - Building) : 0;

    /// <summary>He and those of his group who are in here.</summary>
    public static IEnumerable<Player> Party(Player player) => player.Group.Append(player).Distinct().Where(p => p.IsReady && p.Building == Building);

    public static bool IsAt(Player player, WorldObject thing, float reach = 6) =>
        !player.IsDead && !player.IsIncapacitated && player.Parent == thing.Parent && player.DistanceTo(thing) <= reach;

    protected override async Task Run()
    {
        if (World.PlanetId == Tatooine)
        {
            Start(new Senders());
            return;
        }
        if (World.PlanetId != Endor)
        {
            return;
        }
        await Stands(Building, Rooms);
        Forges forges = new(this);
        VoiceDroid voice = new(this);
        mDoors = new ClosedRooms([.. Doors, .. forges.Doors, voice.Door]);
        Start(mDoors);
        Terminals();
        Start(forges);
        Start(voice);
        Start(new Mines());
        Start(new Foreman());
        Start(new Inmates());
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(2));
            // "If the group exits the bunker the security system will reset."
            foreach (ulong player in mVisits.Players.Except(Inside.Select(p => p.Id)).ToArray())
            {
                if (new Player(player) is not { Exists: true } one || one.IsReady)
                {
                    mVisits.Leave(player);
                }
            }
        }
    }

    public void ShowDoors(Player player) => mDoors?.Show(player);

    //=========================
    // doors
    //=========================

    private static ulong[] All(int first, int last) => [.. Enumerable.Range(first, last - first + 1).Select(Room)];

    private IEnumerable<ClosedRoom> Doors =>
    [
        Door(Halls, new(-18, -12, 0), 1, new(-18.8f, -12, -4), "entrance_denied", All(3, Rooms)),
        Door(SectionA, new(-83, -20, -52), 9, new(-86, -20, -50), "", All(13, Rooms)),
        Door(SectionB, new(21, -32, -102), 23, new(17, -32, -101), "", All(25, Rooms)),
        Door(Mines, new(7, -60, -176), 32, new(11, -60, -175), "", All(39, 63))
    ];

    private ClosedRoom Door(int room, Vector3 at, int before, Vector3 back, string warning, params ulong[] beyond) =>
        new(Room(room), Building, at, false, new Place(Room(before), back), warning != "" ? Text(warning) : "@dungeon/geonosian_madbio:door_locked", player => mVisits.IsOpen(player.Id, room), beyond);

    // One terminal for each door. Those who have no key bring somebody who has.
    private void Terminals()
    {
        WorldObject entrance = Terminal(1, new(-20.5f, -12, -2));
        Alarm airlock = new(entrance, new(-30, -12, -6), 1, [People.BattleDroid1, People.BattleDroid2, People.BattleDroid3], [], 0, "", 0, "airlock_backup");
        Start(airlock);
        OnUse(entrance, player => Enter(player, entrance, airlock));

        KeyedDoor(SectionA, Terminal(9, new(-84.8f, -20, -47)), new(-95, -20, -46), [People.Bloodguard], [People.Bloodguard, People.Ghost], People.RageonVart, "Rageon Vart", Things.KeyA);
        KeyedDoor(SectionB, Terminal(17, new(-9.2f, -32, -96)), new(-30, -32, -88), [People.Ghost], [People.Bloodguard, People.Ghost], People.KlinNif, "Klin Nif", Things.KeyB);
        // "Security will consist of 2 SBDs, 4 Death Watch Wraiths and Fenri Dalso"
        KeyedDoor(Mines, Terminal(33, new(65.2f, -64, -110.6f)), new(40, -62.5f, -140), [People.Wraith], [People.Wraith, People.Wraith, People.Wraith, People.SuperBattleDroid, People.SuperBattleDroid2], People.FenriDalso, "Fenri Dalso",
            Things.KeyMine);
    }

    private WorldObject Terminal(int room, Vector3 at) => Put("object/tangible/dungeon/death_watch_bunker/shared_door_control_terminal.iff", (Texts, "door_terminal"), new Place(Room(room), at));

    // "Boba Fett: only one member of the group needs to have spoken to him, and will have to punch the switch."
    private void Enter(Player player, WorldObject terminal, Alarm alarm)
    {
        if (!IsAt(player, terminal))
        {
            player.Tell("@system_msg:out_of_range");
        }
        else if (Leave.Of(player) is { TimesDone: > 0 })
        {
            Open(player, Halls, "unlock_door");
        }
        else
        {
            player.Tell(Text("entrance_denied"));
            alarm.Raise(player);
        }
    }

    private void KeyedDoor(int room, WorldObject terminal, Vector3 where, int[] scouts, int[] backup, int keeper, string name, int key)
    {
        Alarm alarm = new(terminal, where, RoomOf(terminal), scouts, backup, keeper, name, key, "call_back_up");
        Start(alarm);
        OnUse(terminal, player => _ = Unlock(player, terminal, room, key, alarm));
    }

    private async Task Unlock(Player player, WorldObject terminal, int room, int key, Alarm alarm)
    {
        if (!IsAt(player, terminal))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (mVisits.IsOpen(player.Id, room))
        {
            Open(player, room, "unlock_door");
            return;
        }
        if ((await Carried.Find(player, key)).FirstOrDefault() is { } card)
        {
            card.Vanish();
            player.Tell(Text("access_granted"));
            Open(player, room, "unlock_door");
            return;
        }
        player.Tell(Text(alarm.IsOn ? "terminal_locked" : "denied_access"));
        alarm.Raise(player);
    }

    private void Open(Player player, int room, string message)
    {
        foreach (Player one in Party(player))
        {
            mVisits.Open(one.Id, room);
            one.Tell(Text(message));
            mDoors?.Show(one);
        }
    }

    /// <summary>Out of the bunker, in front of its door.</summary>
    public static void PutOut(Player player) => player.Move(0, new Vector3(Outside.X, World.GroundHeight(Outside.X, Outside.Y), Outside.Y));
}
