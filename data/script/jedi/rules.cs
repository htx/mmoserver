using System.Numerics;

namespace Scripts.Jedi;

/// <summary>What the Force makes of what somebody has seen and done: how much of it he feels (docs/VILLAGE.md).</summary>
internal static class ForceRules
{
    /// <summary>The badges that count, by their category in the client's badge_map, and what is asked of each.</summary>
    public static readonly string[] Categories = ["master", "content", "exploration_jedi", "exploration_dangerous", "exploration_easy"];

    /// <summary>
    /// 0 to 5, /checkForceStatus: nothing, and an inner glow when all is there. Players of 2004 saw the first change with 8 of 16 badges, the next with 11 or 12, the one after
    /// it with 15 when one of the content's was missing; "a strong sense" is for whoever lacks only one of the others (reconstructed).
    /// </summary>
    public static int Level(IReadOnlyDictionary<string, int> has, IReadOnlyDictionary<string, int> needs)
    {
        int all = needs.Values.Sum(), counted = needs.Sum(n => Math.Min(n.Value, has.GetValueOrDefault(n.Key)));
        if (counted >= all)
        {
            return 5;
        }
        if (counted == all - 1)
        {
            return has.GetValueOrDefault("content") >= needs.GetValueOrDefault("content") ? 4 : 3;
        }
        double part = (double)counted / all;
        return part >= 11.0 / 16 ? 2 : part >= 0.5 ? 1 : 0;
    }

    /// <summary>The other way: how many of the secret professions are mastered. The last one brings the glow.</summary>
    public static int Level(int mastered, int needed) => needed <= 0 || mastered >= needed ? 5 : (int)Math.Floor(5.0 * mastered / needed);

    /// <summary>A visit some time in between, a different one for everybody.</summary>
    public static TimeSpan Wait(TimeSpan least, TimeSpan most, double chance) => least + (most > least ? (most - least) * chance : TimeSpan.Zero);

    /// <summary>Which of the four phases a number is, from 1.</summary>
    public static int PhaseOf(uint number) => (int)(number % 4) + 1;
}

/// <summary>One of the sixteen: its four boxes, the quest that unlocks it, and the phase that has the quest.</summary>
internal sealed record Branch(string Name, string Tree, string Experience, int Phase, string Quest)
{
    private static readonly string[] mTrees = ["combat_prowess", "enhanced_reflexes", "crafting_mastery", "heightened_senses"];

    public static readonly Branch[] All =
    [
        new("ranged_accuracy", mTrees[0], "fs_combat", 1, "fs_patrol"), new("melee_speed", mTrees[0], "fs_combat", 2, "fs_raid"),
        new("melee_accuracy", mTrees[0], "fs_combat", 3, "fs_commander"), new("ranged_speed", mTrees[0], "fs_combat", 4, "fs_assault"),
        new("survival", mTrees[1], "fs_reflex", 1, "fs_rescue"), new("vehicle_control", mTrees[1], "fs_reflex", 2, "fs_supplies"),
        new("ranged_defense", mTrees[1], "fs_reflex", 3, "fs_raid_2"), new("melee_defense", mTrees[1], "fs_reflex", 4, "fs_assault_2"),
        new("assembly", mTrees[2], "fs_crafting", 1, "fs_array"), new("technique", mTrees[2], "fs_crafting", 2, "fs_defenses"),
        new("experimentation", mTrees[2], "fs_crafting", 3, "fs_shields"), new("repair", mTrees[2], "fs_crafting", 4, "fs_core"),
        new("persuasion", mTrees[3], "fs_senses", 1, "fs_medicine"), new("surveying", mTrees[3], "fs_senses", 2, "fs_survey"),
        new("luck", mTrees[3], "fs_senses", 3, "fs_survey_2"), new("healing", mTrees[3], "fs_senses", 4, "fs_support")
    ];

    public static IReadOnlyList<string> Trees => mTrees;

    /// <summary>"force_sensitive_combat_prowess_ranged_accuracy", as the client's texts and skills have it; with "_01" to "_04" its boxes.</summary>
    public string Skill => $"force_sensitive_{Tree}_{Name}";
    public string Box(int number) => $"{Skill}_0{number}";
    public string Novice => $"force_sensitive_{Tree}_novice";
    public string Master => $"force_sensitive_{Tree}_master";
}

/// <summary>What a box of the Force costs: experience, and a skill point for all but the first and the last of a tree (client, skills.iff; guides).</summary>
internal readonly record struct Box(string Skill, string Experience, int Cost, int Points, string[] Needs)
{
    private static readonly int[] mCosts = [175000, 250000, 350000, 450000];

    /// <summary>All of them, in the order one learns them.</summary>
    public static IEnumerable<Box> All => Branch.Trees.SelectMany(tree =>
    {
        Branch[] branches = [.. Branch.All.Where(b => b.Tree == tree)];
        return (IEnumerable<Box>)
        [
            new Box(branches[0].Novice, branches[0].Experience, 50000, 0, []),
            .. branches.SelectMany(b => Enumerable.Range(1, 4).Select(n => new Box(b.Box(n), b.Experience, mCosts[n - 1], 1, [n == 1 ? b.Novice : b.Box(n - 1)]))),
            new Box(branches[0].Master, branches[0].Experience, 0, 0, [.. branches.Select(b => b.Box(4))])
        ];
    });
}

/// <summary>Where the Shadows' bases can be (the third phase), and which one is where.</summary>
internal static class Bases
{
    /// <summary>As the client's texts call them: "name_rem_alpha", "name_mdroid_alpha".</summary>
    public static readonly string[] Letters =
    [
        "alpha", "beta", "chi", "delta", "epsilon", "eta", "gamma", "iota", "kappa", "lamda", "mu", "omega", "omikron", "phy", "pi", "psi", "rho", "sigma", "tau", "theta", "xi",
        "ypsylon", "zed", "zeta", "nu"
    ];

    // The places that players of October to December 2004 found.
    public static readonly Vector2[] Places =
    [
        new(-392, 6004), new(-410, 2506), new(-1000, 2300), new(-1680, 1703), new(-1977, 2234), new(-2850, 2366), new(-2932, 738), new(-3100, 1170),
        new(-53, -165), new(-390, -1966), new(-614, -5290), new(-1017, -2873), new(-1721, -4684), new(-3824, -3011),
        new(700, 750), new(1073, 1860), new(1311, 1219), new(2960, 45), new(3076, 2174), new(3041, 787),
        new(3456, -1258), new(4027, -1402), new(5315, -1145), new(5939, -2030)
    ];

    /// <summary>Another order every time the third phase comes: which letter stands at a place.</summary>
    public static string LetterAt(int place, uint phase) => Shuffled(phase)[place];

    public static int PlaceOf(string letter, uint phase) => Array.IndexOf(Shuffled(phase), letter) is >= 0 and var place && place < Places.Length ? place : -1;

    private static string[] Shuffled(uint phase)
    {
        string[] letters = [.. Letters];
        Random dice = new((int)(phase * 7919 + 17));
        for (int i = letters.Length - 1; i > 0; i--)
        {
            int other = dice.Next(i + 1);
            (letters[i], letters[other]) = (letters[other], letters[i]);
        }
        return letters;
    }
}
