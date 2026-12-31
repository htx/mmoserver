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
