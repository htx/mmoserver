namespace Scripts.Quests.Corvette;

/// <summary>Where which papers are.</summary>
internal static class Papers
{
    private static readonly int[][] mOrders = [[0, 1, 2], [1, 0, 2], [1, 2, 0], [0, 2, 1], [2, 0, 1], [2, 1, 0]];

    /// <summary>The papers at one of the three places: an order of its own for each player, and another one each time.</summary>
    public static int At(int[] papers, int place, ulong player, int timesTaken) => papers[mOrders[(int)((player + (ulong)Math.Max(timesTaken, 0)) % 6)][place]];
}

internal enum Setting
{
    Fuel,
    Hyperdrive,
    Engine
}

/// <summary>What one group has done aboard: what is open and mended, what the computers have said, how the machines are set, and whether the job is done.</summary>
internal sealed class ShipState(Work work, Random dice)
{
    // Rooms with a lock.
    public const int MeetingRoom = 38, Armory = 55, Elevator = 57, Prison = 63, Starboard = 64, Port = 65, Bridge = 66;

    private readonly HashSet<int> mOpen = [];
    private readonly Dictionary<int, string> mCodes = new[] { Armory, Prison, Starboard, Port, Bridge }.ToDictionary(r => r, _ => dice.Next(10000, 100000).ToString(System.Globalization.CultureInfo.InvariantCulture));
    private readonly Dictionary<Setting, int> mSettings = new() { [Setting.Fuel] = 50, [Setting.Hyperdrive] = 40, [Setting.Engine] = 50 };
    private readonly HashSet<ulong> mFreed = [], mTaken = [];

    /// <summary>What each machine can be set to, in percent: the client's texts; for the engine ours.</summary>
    public static IReadOnlyList<int> Choices(Setting one) => one switch { Setting.Fuel => [30, 50, 80], Setting.Hyperdrive => [20, 40, 60], _ => [25, 50, 75] };

    public Work Work => work;
    public bool IsDone { get; private set; }
    /// <summary>The computer that knows the bridge's code.</summary>
    public bool HasBooted { get; set; }
    /// <summary>As long as it isn't off, nobody crosses the room with the security console unharmed.</summary>
    public bool SurgeIsOff { get; set; }
    public int SettingOf(Setting one) => mSettings[one];

    public bool IsOpen(int room) => mOpen.Contains(room);
    /// <summary>False if it was already.</summary>
    public bool Open(int room) => mOpen.Add(room);
    public string CodeOf(int room) => mCodes[room];
    /// <summary>What somebody has typed: only the digits count.</summary>
    public bool Fits(int room, string typed) => mCodes.TryGetValue(room, out string? code) && string.Concat(typed.Where(char.IsAsciiDigit)) == code;

    /// <summary>
    /// The guides: the fuel to the highest, the hyperdrive to the lowest, then the engines to the lowest. True if they blow up. With the engines at the lowest and something
    /// else wrong nothing happens, and they go back to where they were.
    /// </summary>
    public bool Set(Setting one, int percent)
    {
        mSettings[one] = percent;
        if (one != Setting.Engine || percent != Choices(Setting.Engine)[0] || work != Work.Destroy || IsDone)
        {
            return false;
        }
        if (mSettings[Setting.Fuel] == Choices(Setting.Fuel)[^1] && mSettings[Setting.Hyperdrive] == Choices(Setting.Hyperdrive)[0])
        {
            return IsDone = true;
        }
        mSettings[Setting.Engine] = Choices(Setting.Engine)[1];
        return false;
    }

    /// <summary>A prisoner has been spoken to. True if that was the last one, and what they are there for.</summary>
    public bool Free(ulong prisoner, int prisoners) => mFreed.Add(prisoner) && mFreed.Count == prisoners && work == Work.Rescue && Accomplish();
    public bool IsFree(ulong prisoner) => mFreed.Contains(prisoner);

    /// <summary>The officer in the port side quarters is dead.</summary>
    public bool OfficerDied() => work == Work.Assassin && Accomplish();

    private bool Accomplish() => !IsDone && (IsDone = true);

    /// <summary>What is in a cupboard is for whoever opens it first. True for him.</summary>
    public bool Take(ulong place) => mTaken.Add(place);
}

/// <summary>What the ship says about the time.</summary>
internal static class Clock
{
    private static readonly (int Seconds, string Key)[] mSays =
    [
        .. new[] { 55, 50, 45, 40, 35, 30, 25, 20, 15, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1 }.Select(m => (m * 60, $"timer_{m}")), (90, "timer_90s"), (30, "timer_30s"), (10, "timer_10s")
    ];

    /// <summary>What it says when so much time is left and a moment ago it was so much; null: nothing.</summary>
    public static string? Says(TimeSpan before, TimeSpan left) =>
        mSays.Where(s => before.TotalSeconds > s.Seconds && left.TotalSeconds <= s.Seconds).OrderBy(s => s.Seconds).Select(s => s.Key).FirstOrDefault();
}

/// <summary>
/// The four cupboards. What was in them: the guides of 2004; how often: "1 in every 10 trips" the power plant, a little more often the stabilizer, more often than these the
/// schematic, all else reconstructed.
/// </summary>
internal static class Loot
{
    public const int Food = 6, Worn = 7, Odds = 9, Weapon = 10, Component = 13;

    // in a thousand
    private static readonly (int Chance, int Family, int Type, string Name)[] mThings =
    [
        (26, Component, Things.PowerPlant, "craft_item_ingredients_n:power_plant_av21"), (34, Component, 3573, "craft_weapon_ingredients_n:corvette_rifle_barrel"),
        (60, Odds, 3555, "craft_item_ingredients_n:rifle_berserker_schematic"),
        (160, Food, 78, "food_name:crash_n_burn"), (160, Food, 92, "food_name:giggledust"), (110, Weapon, 2332, "weapon_name:pistol_fwg5"), (110, Weapon, 2303, "weapon_name:sword_blade_ryyk"),
        (90, Weapon, 2279, "weapon_name:baton_stun"), (40, Weapon, 2351, "weapon_name:rifle_lightning"), (70, Weapon, 2347, "weapon_name:rifle_e11"), (70, Weapon, 2311, "weapon_name:carbine_e11"),
        (40, Weapon, 2754, "weapon_name:pistol_cdef_corsec"), (30, Worn, 1148, "wearables_name:armor_marine_chest_plate_rebel")
    ];

    public static int Sum => mThings.Sum(t => t.Chance);

    /// <summary><paramref name="roll"/>: from 0 up to, but without, 1.</summary>
    public static (int Family, int Type, string Name) Pick(double roll)
    {
        int at = (int)(roll * Sum);
        foreach ((int chance, int family, int type, string name) in mThings)
        {
            if (at < chance)
            {
                return (family, type, name);
            }
            at -= chance;
        }
        return (Food, 78, "food_name:crash_n_burn");
    }
}
