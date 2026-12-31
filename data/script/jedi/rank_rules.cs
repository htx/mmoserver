namespace Scripts.Jedi;

/// <summary>What of the ranks of the councils can be reckoned without a world (docs/JEDI.md, "The ranks"). Seats and costs are those of the client's skills.</summary>
internal static class RankRules
{
    public const int Light = KnightRules.Light, Dark = KnightRules.Dark, TheCouncil = 10, Leader = 11, Guardian = 5, Master = 8;

    private static readonly int[] mSeats = [int.MaxValue, 10, 10, 10, 10, 9, 9, 9, 8, 8, 11, 1];
    private static readonly int[] mCosts = [0, 10000, 20000, 30000, 40000, 60000, 80000, 100000, 150000, 200000, 300000, 500000];

    public static int Seats(int rank) => mSeats[rank];

    /// <summary>The experience that is gone when the rank is taken.</summary>
    public static int Cost(int rank) => mCosts[rank];

    /// <summary>"The first Tier (Ranks I, II, III, and IV)" (players' guide, January 2005); the light enclave has a room for each, with as many seats as its ranks have.</summary>
    public static int Tier(int rank) => rank switch { <= 0 => 0, <= 4 => 1, <= 7 => 2, <= 9 => 3, TheCouncil => 4, _ => 5 };

    public static string SideName(int side) => side == Light ? "light" : "dark";

    /// <summary>The skill of a rank, "force_rank_light_rank_03".</summary>
    public static string Skill(int side, int rank) => $"force_rank_{SideName(side)}_" + rank switch { 0 => "novice", Leader => "master", _ => $"rank_{rank:00}" };

    /// <summary>"Every existing member within the Tier that is granting the advancement" votes; for the leader, whose tier has nobody else, the council.</summary>
    public static bool MayVote(int rank, int wanted) => Tier(rank) == Tier(wanted) || (wanted == Leader && rank == TheCouncil);

    /// <summary>"Votes within the rank of advancement count double."</summary>
    public static int Weight(int rank, int wanted) => rank == wanted ? 2 : 1;

    /// <summary>
    /// Who has won: those with the most votes, one for each place ("in the advent of ties, the winner is randomly selected"); without a place the first one all the same, who waits for it.
    /// </summary>
    public static IReadOnlyList<ulong> Winners(IEnumerable<(ulong Who, int Votes)> petitions, int places, Func<double> die) =>
        [.. petitions.Select(p => (p.Who, p.Votes, Lot: die())).OrderByDescending(p => p.Votes).ThenBy(p => p.Lot).Take(Math.Max(places, 1)).Select(p => p.Who)];

    /// <summary>"For a vote to succeed, two-thirds or more must be for it" (client).</summary>
    public static bool Passes(int votesFor, int votesAgainst) => votesFor > 0 && votesFor * 3 >= (votesFor + votesAgainst) * 2;

    /// <summary>
    /// What a kill is worth: so much among the lowest, more for each rank of the dead, a tenth more or less for each rank between the two, and never more than the most. killer: -1, one
    /// of no council. How it grows is our own choice.
    /// </summary>
    public static int KillWorth(int killer, int victim, int among, int perRank, int most)
    {
        double apart = killer < 0 ? 0 : (victim - killer) * 0.1;
        return (int)Math.Min(most, (among + perRank * Math.Max(victim, 0)) * Math.Clamp(1 + apart, 0.1, 2));
    }

    /// <summary>
    /// How a rank of the dark council stands after a period: "if challenges were issued, the rank must answer at least 50% of the challenges for the score to return to zero, else
    /// the rank will incur a -1 score penalty" (client).
    /// </summary>
    public static int Score(int score, int issued, int answered) => answered * 2 >= issued ? 0 : score - 1;

    /// <summary>The robe (item_types' s01 to s05) that a rank brings, 0: none of its own.</summary>
    public static int Robe(int rank) => rank switch { 0 => 1, 1 => 2, Guardian => 3, Master => 4, TheCouncil => 5, _ => 0 };

    /// <summary>"12:05:09", without words.</summary>
    public static string Clock(TimeSpan time) => time <= TimeSpan.Zero ? "0:00:00" : $"{(int)time.TotalHours}:{time.Minutes:00}:{time.Seconds:00}";
}
