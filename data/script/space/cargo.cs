namespace Scripts.Space;

/// <summary>What a mission has put into a ship (<see cref="Cargo.Load"/>), and what has become of it. Disposed: the ship has nothing special any more.</summary>
internal sealed class Hold(ulong ship, string what, bool canBeTaken) : IDisposable
{
    public string What { get; } = what;
    public bool CanBeTaken { get; } = canBeTaken;
    public bool WasInspected { get; set; }
    public bool IsTaken { get; set; }

    /// <summary>It waits for a pilot to dock with it (<see cref="Cargo.Meet"/>): it needn't be disabled, and what goes from one to the other is the mission's to say.</summary>
    public bool IsOpen { get; init; }

    /// <summary>He is at it, and he was, to the end.</summary>
    public bool IsDocking { get; set; }
    public bool WasDocked { get; set; }

    public void Dispose() => Cargo.Unload(ship);
}

/// <summary>
/// /inspect and /dock (docs/SPACE.md, "Inspecting and docking"): what a ship has aboard, and taking it. The ship has to be disabled for the second, and the
/// pilot near it all the time. What ships have that no mission is about is made up, and always the same for a ship.
/// </summary>
[Script]
public sealed class Cargo : Script
{
    private const string Texts = "space/cargo";
    private const double InspectFrom = 500, DockFrom = 300;
    private static readonly TimeSpan mInspects = TimeSpan.FromSeconds(4), mManeuvers = TimeSpan.FromSeconds(6), mTransfers = TimeSpan.FromSeconds(8);
    private static readonly string[] mOrdinary = ["nothing", "food", "clothing", "medical_supplies", "computer_parts", "trade_goods", "misc_supplies", "random_junk", "contraband", "mining_gear"];

    private static readonly Dictionary<ulong, Hold> mHolds = [];

    private readonly HashSet<ulong> mInspecting = [];
    private readonly Dictionary<ulong, ulong> mDocked = [];     // players, and with what

    internal static Hold Load(SpaceShip ship, string what, bool canBeTaken) => mHolds[ship.Id] = new Hold(ship.Id, what, canBeTaken);
    internal static Hold Meet(SpaceShip ship) => mHolds[ship.Id] = new Hold(ship.Id, "nothing", false) { IsOpen = true };
    internal static void Unload(ulong ship) => mHolds.Remove(ship);

    protected override Task Run()
    {
        On("ship_command", e => e.Text("command") switch
        {
            "inspect" => Inspect(new Player(e.Subject), e.Source),
            "dock" => Dock(new Player(e.Subject), e.Source),
            _ => Undock(new Player(e.Subject))
        });
        On("player_left_zone", e =>
        {
            mInspecting.Remove(e.Subject);
            mDocked.Remove(e.Subject);
        });
        return Task.CompletedTask;
    }

    private static void Tell(Player player, string key) => player.Tell(new Message(Texts, key));

    // Players' ships have a script's word for nothing yet, stations are no ships.
    private static SpaceShip? Target(ulong target) => target != 0 && new SpaceShip(target) is { Exists: true } ship ? ship : null;

    private async Task Inspect(Player player, ulong target)
    {
        if (!player.Ships.ForMissions && player.Ships.Flown != null)
        {
            Tell(player, "not_in_suub");
            return;
        }
        if (Target(target) is not { } ship)
        {
            Tell(player, "target_required");
            return;
        }
        if (player.Ships.DistanceTo(target) > InspectFrom)
        {
            Tell(player, "inspect_too_far");
            return;
        }
        if (!mInspecting.Add(player.Id))
        {
            Tell(player, "inspect_already");
            return;
        }
        Tell(player, "inspecting");
        await Delay(mInspects);
        mInspecting.Remove(player.Id);
        if (!ship.Exists || !player.IsReady)
        {
            return;
        }
        if (player.Ships.DistanceTo(target) > InspectFrom)
        {
            Tell(player, "inspect_too_far");
            return;
        }
        Hold? hold = mHolds.GetValueOrDefault(target);
        string what = hold == null ? mOrdinary[target % (ulong)mOrdinary.Length] : hold.IsTaken ? "nothing" : hold.What;
        player.Tell(new Message(Texts, "report_cargo") { OtherKey = (Texts, what) });
        if (hold != null)
        {
            hold.WasInspected = true;
        }
    }

    private async Task Dock(Player player, ulong target)
    {
        if (!player.Ships.ForMissions && player.Ships.Flown != null)
        {
            Tell(player, "not_in_suub");
            return;
        }
        Hold? open = mHolds.GetValueOrDefault(target) is { IsOpen: true } waiting ? waiting : null;
        string? why = Target(target) == null ? "target_required" : mDocked.ContainsKey(player.Id) ? "dock_already" : mDocked.ContainsValue(target) ? "dock_target_already"
            : player.Ships.DistanceTo(target) > DockFrom ? "dock_too_far" : open == null && !new SpaceShip(target).IsCrippled ? "transfer_not_disabled" : null;
        if (why != null)
        {
            Tell(player, why);
            return;
        }
        SpaceShip ship = new(target);
        mDocked[player.Id] = target;
        Tell(player, "dock_started");
        bool there = await Stays(player, ship, mManeuvers);
        if (there)
        {
            Tell(player, "dock_achieved");
            Tell(player, "transferring");
            if (open != null)
            {
                open.IsDocking = true;
            }
            there = await Stays(player, ship, mTransfers);
        }
        if (open != null)
        {
            open.IsDocking = false;
        }
        if (!there)
        {
            if (mDocked.GetValueOrDefault(player.Id) == target)
            {
                mDocked.Remove(player.Id);
            }
            Tell(player, "dock_abort");
            return;
        }
        mDocked.Remove(player.Id);
        if (open != null)
        {
            open.WasDocked = true;
        }
        else if (mHolds.GetValueOrDefault(target) is { CanBeTaken: true, IsTaken: false } hold)
        {
            hold.WasInspected = true;
            hold.IsTaken = true;
            player.Tell(new Message(Texts, "report_transfer") { OtherKey = (Texts, hold.What) });
        }
        else
        {
            Tell(player, "transfer_nothing");
        }
        Tell(player, "dock_complete");
    }

    // Beside it all the time, until he undocks.
    private async Task<bool> Stays(Player player, SpaceShip ship, TimeSpan time)
    {
        for (TimeSpan until = World.Time + time; World.Time < until;)
        {
            await Delay(TimeSpan.FromSeconds(0.5));
            if (!ship.Exists || !player.IsReady || mDocked.GetValueOrDefault(player.Id) != ship.Id || player.Ships.DistanceTo(ship.Id) > DockFrom)
            {
                return false;
            }
        }
        return true;
    }

    private Task Undock(Player player)
    {
        mDocked.Remove(player.Id);      // Dock notices it
        return Task.CompletedTask;
    }
}
