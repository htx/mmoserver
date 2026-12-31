namespace Scripts.Quests.Laboratory;

/// <summary>A security door: the room it leads into, the keypad in front of it, its code, and which key it takes.</summary>
internal sealed record DoorLock(int Room, string Code, int Key);

/// <summary>The laboratory's doors. The codes are in the client's texts; whoever can still speak in there knows them.</summary>
internal static class Locks
{
    // The engineer can only make a key for the first door of the inner rooms; nobody knows a code for that one. "A passkey used to open security doors": the others.
    private const int Passkey = Things.Passkey;

    public static readonly IReadOnlyList<DoorLock> All =
    [
        new(4, "32281", Passkey), new(6, "12872", Passkey), new(9, "51892", Passkey), new(24, "", Things.EngineersKey), new(21, "92126", Passkey), new(31, "86332", Passkey), new(34, "11380", Passkey),
        new(41, "52577", Passkey), new(43, "78660", Passkey)
    ];

    /// <summary>What somebody has typed: only the digits count.</summary>
    public static bool Fits(DoorLock door, string typed) => door.Code != "" && string.Concat(typed.Where(char.IsAsciiDigit)) == door.Code;

    /// <summary>How likely a smuggler is to get a keypad open: our own choice. <paramref name="slicing"/>: how many of the four slicing skills he has.</summary>
    public static double SliceChance(bool smuggler, int slicing, bool master) => !smuggler ? 0 : master ? 0.95 : 0.5 + (0.1 * Math.Clamp(slicing, 0, 4));
}

/// <summary>
/// What everybody has opened for himself, until he leaves the building or the planet: a door opens for whoever has the code, the key or the knack, not for those who
/// are with him.
/// </summary>
internal sealed class Visits
{
    private sealed class Visit
    {
        public HashSet<int> Open { get; } = [];
        public HashSet<int> Broken { get; } = [];
        public HashSet<int> Given { get; } = [];
    }

    private readonly Dictionary<ulong, Visit> mVisits = [];

    public IReadOnlyCollection<ulong> Players => mVisits.Keys;

    private Visit Of(ulong player) => mVisits.TryGetValue(player, out Visit? visit) ? visit : mVisits[player] = new Visit();

    public bool IsOpen(ulong player, int room) => mVisits.TryGetValue(player, out Visit? visit) && visit.Open.Contains(room);
    public void Open(ulong player, int room) => Of(player).Open.Add(room);

    /// <summary>A keypad that he has spoilt: nothing works on it before he has mended it.</summary>
    public bool IsBroken(ulong player, int room) => mVisits.TryGetValue(player, out Visit? visit) && visit.Broken.Contains(room);
    public void Break(ulong player, int room) => Of(player).Broken.Add(room);
    public void Mend(ulong player, int room) => Of(player).Broken.Remove(room);

    /// <summary>Something that one gets once for each visit: true the first time.</summary>
    public bool Give(ulong player, int what) => Of(player).Given.Add(what);
    public bool HasGot(ulong player, int what) => mVisits.TryGetValue(player, out Visit? visit) && visit.Given.Contains(what);
    public void TakeBack(ulong player, int what) => Of(player).Given.Remove(what);

    public void Leave(ulong player) => mVisits.Remove(player);
}

/// <summary>What can be searched again and again, but not at once: for each player and thing.</summary>
internal sealed class Searches(TimeSpan again)
{
    private readonly Dictionary<(ulong Player, ulong Thing), TimeSpan> mSearched = [];

    /// <summary>False, and nothing changes, if he has been at it a short time ago.</summary>
    public bool Begin(ulong player, ulong thing, TimeSpan now)
    {
        if (mSearched.TryGetValue((player, thing), out TimeSpan last) && now - last < again)
        {
            return false;
        }
        foreach ((ulong, ulong) old in mSearched.Where(s => now - s.Value >= again).Select(s => s.Key).ToArray())
        {
            mSearched.Remove(old);
        }
        mSearched[(player, thing)] = now;
        return true;
    }

    public void Forget(ulong player, ulong thing) => mSearched.Remove((player, thing));
}

internal enum Find
{
    Nothing,
    Shock,
    Thing
}

/// <summary>What lies in the trash and on the shelves: our own choice, but for what can be there.</summary>
internal static class Finds
{
    public static Find InTrash(double dice) => dice < 0.2 ? Find.Shock : dice < 0.55 ? Find.Thing : Find.Nothing;

    // "the only thing you'll find will be a rebreather, a ball, a little blue jar, or a passkey" (players' guide)
    private static readonly (int Type, double Part)[] mShelf = [(Hazards.Rebreather, 0.3), (Things.Ball, 0.2), (Things.Ampule, 0.3), (Things.Passkey, 0.2)];
    private static readonly int[] mTrash = [Things.DataDevice, Things.Carafe, Things.Rations, Things.Ball, Things.SpiceContainer, Things.TechKit];

    public static int OnShelf(double dice)
    {
        foreach ((int type, double part) in mShelf)
        {
            if (dice < part)
            {
                return type;
            }
            dice -= part;
        }
        return mShelf[^1].Type;
    }

    public static int Relic(double dice) => mTrash[Math.Clamp((int)(dice * mTrash.Length), 0, mTrash.Length - 1)];
}
