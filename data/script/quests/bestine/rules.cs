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
    public static DateTimeOffset Next(DateTimeOffset last, TimeSpan runs, TimeSpan pause, DateTimeOffset now) => last + runs + pause is var due && due + runs > now ? due : now;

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

    public static IEnumerable<T> Shuffled<T>(this Random dice, IEnumerable<T> what)
    {
        T[] all = [.. what];
        dice.Shuffle(all);
        return all;
    }
}

/// <summary>The two who want to work with the governor.</summary>
internal enum Side
{
    None,
    Visalis,
    Trenwell
}

/// <summary>An election: when it began and, once it is over, who has won.</summary>
internal sealed record Election(int Id, DateTimeOffset Begins, Side Winner = Side.None);

/// <summary>What somebody has done in an election: whose campaign he has joined, whom he looks for something against the other one for, whom he has voted for, and whether he has had his reward.</summary>
internal sealed record Voter(Side Joined = Side.None, Side Seeks = Side.None, Side Vote = Side.None, bool Rewarded = false);

/// <summary>How the elections go (docs/BESTINE.md).</summary>
internal static class ElectionRules
{
    public static Side Other(Side side) => side == Side.None ? Side.None : Side.Visalis + (int)Side.Trenwell - (int)side;

    /// <summary>Whoever has more votes; with as many, or none at all, chance decides.</summary>
    public static Side Winner(IEnumerable<Side> votes, Random dice)
    {
        int ahead = votes.Sum(v => v switch { Side.Visalis => 1, Side.Trenwell => -1, _ => 0 });
        return ahead > 0 || ahead == 0 && dice.Next(2) == 0 ? Side.Visalis : Side.Trenwell;
    }

    /// <summary>One of several things, each with its weight.</summary>
    public static T Pick<T>(IReadOnlyList<(T What, int Weight)> things, Random dice)
    {
        int at = dice.Next(things.Sum(t => t.Weight));
        return things.First(t => (at -= t.Weight) < 0).What;
    }

    /// <summary>The governor's answer to how long it is until the next one: a page of her talk.</summary>
    public static int TimePage(TimeSpan left) => left switch
    {
        { TotalDays: > 14 } => 50,
        { TotalDays: > 7 } => 51,
        { TotalDays: > 4 } => 52,
        { TotalDays: > 2 } => 53,
        { TotalDays: > 1 } => 54,
        { TotalHours: > 6 } => 55,
        { TotalHours: > 1 } => 56,
        _ => 57
    };

    /// <summary>
    /// How a candidate greets somebody. While there is an election, by what he has done in it; <paramref name="owed"/>: he had no room for the disk the last time.
    /// </summary>
    public static int Greeting(Side side, bool open, Side inOffice, Voter voter, bool owed) => (open, voter) switch
    {
        (false, _) => inOffice == side ? 2 : 1,
        (_, { Vote: not Side.None }) => voter.Vote == side ? 7 : 8,
        _ when owed => 9,
        (_, { Joined: var joined }) when joined == side => 6,
        (_, { Seeks: var seeks }) when seeks == side => 5,
        _ => voter.Joined == Side.None ? 3 : 4
    };
}

/// <summary>What somebody does for Visalis: the hunt for the Tuskens' Executioner.</summary>
internal enum Hunt
{
    None,
    On,
    Rewarded
}

/// <summary>What somebody does for Trenwell: the disk in the wreck of the Red-Sin Valon.</summary>
internal enum Search
{
    None,
    On,
    Screened,                                                   // his historian has seen it
    Shown,                                                      // he has seen it: it has to go
    Destroyed,
    Rewarded,
    Sold                                                        // to the Hutts
}

/// <summary>How far somebody is. SoldIn: after which election Trenwell was in office when he sold the disk.</summary>
internal sealed record Errand(Hunt Hunt = Hunt.None, Search Search = Search.None, int SoldIn = 0);

/// <summary>The pages with which those begin who have to do with it (docs/BESTINE.md, "What the winner changes").</summary>
internal static class ErrandRules
{
    /// <summary>Whether the disk in the wreck is for him, as long as he hasn't got it: whoever has lost it finds it again.</summary>
    public static bool MayFind(Search search) => search is Search.On or Search.Screened or Search.Shown;

    public static int HowItGoes(Hunt hunt) => hunt switch { Hunt.None => 60, Hunt.On => 68, _ => 74 };

    public static int Historian(bool inOffice, Search search, bool hasDisk, bool met) => !inOffice ? 1 : search is not (Search.On or Search.Screened) ? 2 : hasDisk || met ? 8 : 3;

    public static int Contact(bool inOffice, Search search, bool hasDisk) => search == Search.Shown && hasDisk ? 3 : inOffice && search == Search.None ? 2 : 1;

    public static int Informant(Search search, bool hasDisk) => search == Search.Shown && hasDisk ? 2 : 1;
}
