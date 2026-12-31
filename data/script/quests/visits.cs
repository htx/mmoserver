namespace Scripts.Quests;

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
