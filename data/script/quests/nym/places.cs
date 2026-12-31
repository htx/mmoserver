using System.Numerics;

namespace Scripts.Quests.Nym;

/// <summary>
/// The four things that Nym's people want, each in its container: the droid in the pirates' cave, the filter at the bottom of the mine, a computer and a
/// crate in the laboratory. The rooms are those of the players' guides.
/// </summary>
internal sealed class Containers : Script
{
    private const string Open = "@ui_radial:item_open", Texts = "@theme_park_nym/messages:";
    private const int Family = 9;
    private const ulong DroidsRoom = PiratesCave.DroidsRoom, FiltersRoom = 5645595, ComputersRoom = 5126277, CratesRoom = 5126291;
    private const float Reach = 8;

    // He whose hands are in it; and the one who watches the crate.
    private readonly HashSet<ulong> mBusy = [];
    private Npc? mWatchman;

    protected override async Task Run()
    {
        Container("astromech", "loot/shared_astromech_container", new Place(DroidsRoom, new Vector3(-65, -65.9f, -176)) { Facing = .4f }, Things.MemoryChip, "cant_get_module", "acquired_memory");
        Container("gas_filter", "loot/shared_gas_filter_container", new Place(FiltersRoom, new Vector3(-86.5f, -99.4f, -89)), Things.FilteredGas, "cant_get_filter", "acquired_gas", "inventory_full_gas");
        Container("computer", "loot/shared_computer_container", new Place(ComputersRoom, new Vector3(-59.2f, -20, 46.6f)) { Facing = MathF.PI / 2 }, Things.HardDrive, "", "acquired_hard_drive", "inventory_full_hd");
        Container("placable_loot_crate", "loot/shared_placable_loot_crate", new Place(CratesRoom, new Vector3(-6.4f, -20, 77.6f)), Things.GrenadeCasing, "", "acquired_imggcu", "inventory_fiull_imggcu");
        while (!new WorldObject(CratesRoom).Exists)
        {
            await Delay(TimeSpan.FromSeconds(2));
        }
        while (true)
        {
            mWatchman = await Spawn(People.Watchman, new Place(CratesRoom, new Vector3(1.5f, -20, 74)) { Facing = -MathF.PI / 2 });
            if (mWatchman != null)
            {
                while (await WaitEvent("creature_died", mWatchman.Id, TimeSpan.FromMinutes(10)) == null && mWatchman.Exists)
                {
                }
            }
            await Delay(TimeSpan.FromMinutes(5));
        }
    }

    private void Container(string name, string template, Place at, int thing, string refused, string got, string full = "")
    {
        WorldObject container = Put($"object/tangible/container/{template}.iff", ("container_name", name), at, Open);
        OnUse(container, player => _ = Take(player, container, thing, refused, got, full));
    }

    // Everybody can take one of each, whether he has been sent or not, until those who want it have it from him.
    private async Task Take(Player player, WorldObject container, int thing, string refused, string got, string full)
    {
        if (player.IsDead || player.Parent != container.Parent || player.DistanceTo(container) > Reach || !QuestBook.IsReady(player) || !mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            if (thing == Things.GrenadeCasing && mWatchman is { IsDead: false } watchman && watchman.Exists)
            {
                watchman.Attack(player);
            }
            if (NymsPark.IsDone(player, thing) || (await Carried.Find(player, thing)).Count > 0)
            {
                player.Tell(refused != "" ? Texts + refused : "@error_message:cmd_bad_target");
                return;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell(full != "" ? Texts + full : "@error_message:inv_full");
                return;
            }
            if (await player.Receive(Family, thing) == null)
            {
                return;
            }
            bool both = thing is Things.HardDrive or Things.GrenadeCasing
                && (thing == Things.HardDrive ? Things.GrenadeCasing : Things.HardDrive) is var other && (NymsPark.Has(player, other) || NymsPark.IsDone(player, other));
            player.Tell(Texts + (both ? "all_nym_needed" : got));
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }
}

/// <summary>
/// The door in the pirates' cave: it asks three questions, and the slicer who has opened the way to them can't answer one. Who answers them all gets in, with
/// those of his group who are in the cave, until he leaves it.
/// </summary>
internal sealed class PiratesCave : Script, IConversation
{
    public const ulong Building = 5126308, DroidsRoom = Building + 28;
    private const ulong LastRoom = Building + 29, FaulksRoom = Building + 25;
    private static readonly Vector3 mDoor = new(-65, -66, -143.5f), mBefore = new(-62, -66, -138), mTerminal = new(-61.2f, -65.8f, -142), mFaulk = new(-58.8f, -66, -140.5f);

    [Flags]
    private enum Lock
    {
        Network = 1,
        Access = 2,
        Chip = 4,
        All = 7
    }

    private readonly Dictionary<ulong, Lock> mSolved = [], mAsked = [];
    private readonly HashSet<ulong> mOpen = [];
    private ClosedRooms? mRooms;

    protected override async Task Run()
    {
        Converse(Talks.Faulk, this);
        ClosedRoom Closed(ulong room) => new(room, Building, mDoor, false, new Place(FaulksRoom, mBefore), "@theme_park_nym/messages:hack_computer", p => mOpen.Contains(p.Id));
        Start(mRooms = new ClosedRooms(Closed(DroidsRoom), Closed(LastRoom)));
        On("building_left", e => Forget(e.Source), Building);
        On("player_left_zone", e => Forget(e.Subject));
        while (!new WorldObject(FaulksRoom).Exists)
        {
            await Delay(TimeSpan.FromSeconds(2));
        }
        WorldObject terminal = Put("object/tangible/terminal/shared_terminal_nym_cave.iff", ("terminal_name", "door_security_terminal"), new Place(FaulksRoom, mTerminal), "@ui_radial:item_use");
        OnUse(terminal, player =>
        {
            if (!mOpen.Contains(player.Id))
            {
                player.Tell("@theme_park_nym/messages:hack_computer");
            }
        });
        await Spawn(People.Faulk, new Place(FaulksRoom, mFaulk) { Calm = true, Name = "Faulk", Facing = -2 });
        foreach (Vector3 at in (Vector3[])[new(-172.8f, -52.7f, -110.6f), new(-171, -52.6f, -108.5f), new(-173.5f, -52.6f, -107)])
        {
            await Spawn(People.Prisoner, new Place(Building + 12, at) { Calm = true });
        }
    }

    private void Forget(ulong player)
    {
        mOpen.Remove(player);
        mSolved.Remove(player);
        mAsked.Remove(player);
    }

    public int Greeting(Player player, Npc npc) => mOpen.Contains(player.Id) ? 21 : 1;

    public bool Offers(Player player, Npc npc, int answer) => TaskOf(answer) is not { } task || (mSolved.GetValueOrDefault(player.Id) & task) == 0;

    private static Lock? TaskOf(int answer) => answer switch { Say.Network => Lock.Network, Say.Access => Lock.Access, Say.Chip => Lock.Chip, _ => null };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (TaskOf(answer) is { } task)
        {
            mAsked[player.Id] = task;
            return page;
        }
        if (!mAsked.Remove(player.Id, out Lock asked) || answer != Say.Right)
        {
            return answer == Say.Wrong ? page : 0;
        }
        if ((mSolved[player.Id] = mSolved.GetValueOrDefault(player.Id) | asked) != Lock.All)
        {
            return page;
        }
        foreach (Player one in player.Group.Append(player).Where(p => p.Id == player.Id || p.Building == Building))
        {
            mOpen.Add(one.Id);
            mRooms?.Show(one);
        }
        return 20;
    }
}
