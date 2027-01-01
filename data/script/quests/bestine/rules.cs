namespace Scripts.Quests.Bestine;

/// <summary>One of the artists' pictures: whose it is, and the thing that teaches how to make it (item_types).</summary>
internal sealed record Painting(string Name, int Artist, int Schematic);

/// <summary>A contest of the museum: when it began, who takes part, and, once it is over, who has won and with which picture.</summary>
internal sealed record Contest(int Id, DateTimeOffset Begins, int[] Artists, int Winner = 0, string Painting = "");

/// <summary>How the museum's contests go (docs/BESTINE.md).</summary>
internal static class ContestRules
{
    public const int Artists = 6, InOneContest = 3;

    /// <summary>Who takes part in the next one: chance decides.</summary>
    public static int[] Draw(Random dice) => [.. dice.Shuffled(Enumerable.Range(1, Artists)).Take(InOneContest).Order()];

    /// <summary>Whoever has most votes; of several with as many, and when nobody has voted, chance decides.</summary>
    public static int Winner(int[] artists, IEnumerable<int> votes, Random dice)
    {
        ILookup<int, int> counted = votes.ToLookup(v => v);
        int most = artists.Max(a => counted[a].Count());
        return dice.Shuffled(artists.Where(a => counted[a].Count() == most)).First();
    }

    /// <summary>Which of his pictures: one that hasn't been shown yet, otherwise the one whose turn is longest ago. <paramref name="shown"/>: the oldest first.</summary>
    public static string Picture(IEnumerable<Painting> his, IReadOnlyList<string> shown, Random dice) =>
        dice.Shuffled(his).MinBy(p => shown.ToList().LastIndexOf(p.Name))!.Name;

    /// <summary>When the next one begins: in step with the last, but never in the past.</summary>
    public static DateTimeOffset Next(Contest last, TimeSpan runs, TimeSpan pause, DateTimeOffset now) =>
        last.Begins + runs + pause is var due && due + runs > now ? due : now;

    /// <summary>The curator's answer to how long that is: a page of his talk.</summary>
    public static int TimePage(TimeSpan left) => left switch
    {
        { TotalDays: > 7 } => 60,
        { TotalDays: > 4 } => 61,
        { TotalDays: > 2 } => 62,
        { TotalDays: > 1 } => 63,
        { TotalHours: > 6 } => 64,
        { TotalHours: > 1 } => 65,
        _ => 66
    };

    private static IEnumerable<T> Shuffled<T>(this Random dice, IEnumerable<T> what)
    {
        T[] all = [.. what];
        dice.Shuffle(all);
        return all;
    }
}
