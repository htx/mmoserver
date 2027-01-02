using System.Numerics;

namespace Scripts.Quests.Journal;

/// <summary>Risha Sinan in Restuss wants samples of the mutant bark mites in the cave of Rori.</summary>
internal sealed class MiteSamples : Script, IStory, IConversation
{
    private static readonly Spot mHome = new("rori", 5207, 5706);
    private static readonly Spot mCave = new("rori", 3572, 5424, 10);

    private readonly JournalQuest mSamples = new("lf_deadmite",
        new Step([0], []) { Way = mCave, Goes = true },
        new Step([6], [0])
        {
            Hunts =
            [
                new(1, 1, "mutant_bark_mite_queen", 1, true, "lf_deadmite_queen"), new(2, 1, "mutant_bark_mite_soldier", 1, true, "lf_deadmite_soldier"), new(3, 3, "mutant_bark_mite_giant", 1, true, "lf_deadmite_giant"),
                new(4, 3, "mutant_bark_mite_worker", 1, true, "lf_deadmite_worker"), new(5, 5, "mutant_bark_mite_hatchling", 1, true, "lf_deadmite_hatchling")
            ]
        },
        new Step([6], [0, 1, 2, 3, 4, 5]) { Way = mHome });

    public JournalQuest[] Quests => [mSamples];

    protected override async Task Run()
    {
        Converse(Talks.Risha, this);
        if (World.Planet == mHome.Planet && await Spawn(People.Risha, new Place(0, mHome.Ground) { Calm = true, Name = "Risha Sinan", Facing = MathF.PI / 2 }) is { } risha)
        {
            risha.HasQuest = true;
        }
    }

    public int Greeting(Player player, Npc npc) => mSamples.Quest.StepOf(player) switch { 1 or 2 => 188, 3 => 2188, _ => mSamples.Quest.CanStart(player) ? 159 : 217 };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Say.Takes:
                _ = mSamples.Quest.Start(player);
                break;
            case Say.Way:
                player.AddWaypoint(mSamples.TaskName(0), mCave.Ground, mCave.Planet);
                break;
            case Say.Science:
            case Say.Hunting:
                Reward[] offered = [.. mSamples.Quest.Rewards(3).Where(r => r.Chosen)];
                _ = mSamples.Quest.Finish(player, offered[answer == Say.Science ? 0 : 1]);
                break;
        }
        return page;
    }
}

/// <summary>Gerak Vurtimis in Bestine, whose son wants to visit him: worrts, rills, and the brigands on the way, in five parts.</summary>
internal sealed class SafetyMeasures : Script, IStory, IConversation
{
    private static readonly Spot mHome = new("tatooine", -1254, -3617);

    private readonly JournalQuest[] mParts =
    [
        Part(1, new(0, 10, "worrt"), null), Part(2, new(0, 10, "rill"), null), Part(3, new(0, 12, "brigand", 1, true), new("tatooine", 1145, -3920)),
        Part(4, new(0, 1, "brigand", .2, true), new("tatooine", 1620, -4240)), Part(5, new(0, 1, "brigand_leader"), new("tatooine", 2090, -3650))
    ];

    // What he says: to offer a part, while it isn't done, and when it is.
    private static readonly (int Offers, int On, int Done)[] mPages = [(109, 162, 2162), (182, 202, 2202), (222, 268, 2268), (292, 342, 2342), (356, 366, 2366)];

    public JournalQuest[] Quests => mParts;

    private static JournalQuest Part(int number, Hunt hunt, Spot? where) =>
        new($"lf_safety{number}", new Step([0], []) { Hunts = [hunt], Way = where }, new Step([1], [0]) { Way = mHome });

    protected override Task Run()
    {
        Converse(Talks.Gerak, this);
        return Task.CompletedTask;
    }

    // The one he is on, or the next.
    private int Now(Player player)
    {
        int on = Array.FindIndex(mParts, p => p.Quest.StepOf(player) > 0);
        return on >= 0 ? on : Array.FindIndex(mParts, p => p.Quest.CanStart(player));
    }

    public int Greeting(Player player, Npc npc) => Now(player) is >= 0 and int part
        ? mParts[part].Quest.StepOf(player) switch { 1 => mPages[part].On, 2 => mPages[part].Done, _ => mPages[part].Offers }
        : 396;

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (Now(player) is not (>= 0 and int part))
        {
            return page;
        }
        switch (answer)
        {
            case Say.Takes:
                _ = mParts[part].Quest.Start(player);
                break;
            case Say.Way:
                Keeper.ShowWays(player, mParts[part]);
                break;
            case Say.Done:
                _ = mParts[part].Quest.Finish(player);
                break;
        }
        return page;
    }
}
