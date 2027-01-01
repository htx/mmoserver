namespace Scripts.Jedi;

/// <summary>Where somebody is in the trials of a knight: on which side (0: he hasn't chosen yet), at which of them, and whether he has been told what it is.</summary>
internal readonly record struct KnightStep(int Side, int Number, bool Told)
{
    /// <summary>The quest's step before the first one: he only knows that he may, and where.</summary>
    public const int Invited = 1;

    public int Step => Side * 1000 + Number * 10 + (Told ? 1 : 0);
    public static KnightStep Of(int step) => step <= Invited ? default : new(step / 1000, step / 10 % 100, step % 10 == 1);
    public bool IsOn => Number > 0;
}

/// <summary>One of the trials: the client's text, how many, and the names (creature_names) of whom they are about. Of the later ones there are two, one for each side.</summary>
internal sealed record KnightTrial(string Key, int Count, string[] Names, int Side = 0);

/// <summary>What of the trials of a knight can be reckoned without a world (docs/JEDI.md).</summary>
internal static class KnightRules
{
    public const int Light = 1, Dark = 2;

    /// <summary>
    /// The list of the players' guide of January 2005, in its order.
    /// </summary>
    private static readonly KnightTrial[] mTrials =
    [
        new("tusken_raider", 19, ["tusken_raider"]), new("ancient_bull_rancor", 8, ["ancient_bull_rancor"]), new("stintaril_prowler", 8, ["stintaril_prowler"]),
        new("blurrg_raptor", 3, ["blurrg_raptor"]), new("enraged_kimogila", 3, ["enraged_kimogila"]), new("peko_peko_albatross", 2, ["peko_peko_albatross"]),
        new("graul_marauder", 2, ["graul_marauder"]),
        new("enemy_soldier_light", 47, ["storm_commando"], Light), new("enemy_soldier_dark", 47, ["rebel_commando"], Dark),
        new("high_general_light", 22, ["imperial_general", "imperial_high_general", "imperial_surface_marshal"], Light),
        new("high_general_dark", 22, ["rebel_general", "rebel_high_general", "rebel_surface_marshal"], Dark),
        new("corvette_officer_light", 4, ["stormtrooper_novatrooper_elite_commander"], Light), new("corvette_officer_dark", 4, ["corvette_rebel_rear_admiral"], Dark),
        new("geonosian_bunker_acklay", 1, ["geonosian_acklay_bunker_boss"]), new("nightsister_elder", 1, ["nightsister_elder"]), new("kiin_dray", 1, ["gaping_spider_recluse_giant_kiin_dray"]),
        new("giant_canyon_krayt", 1, ["giant_canyon_krayt_dragon"])
    ];

    /// <summary>Before this one he has to choose.</summary>
    public const int Choice = 8;

    private static IReadOnlyList<KnightTrial> For(int side) => [.. mTrials.Where(t => t.Side == 0 || t.Side == side)];
    public static int Count => For(Light).Count;
    public static KnightTrial? At(int side, int number) => For(side == 0 ? Light : side) is var all && number >= 1 && number <= all.Count && (side != 0 || number < Choice) ? all[number - 1] : null;

    public static IEnumerable<string> Names => mTrials.SelectMany(t => t.Names).Distinct();

    /// <summary>
    /// The shrine at which he hears of this trial (0: of all of them), always the same one until he begins anew, and never on the planet of the one before:
    /// "journey to another part of the galaxy" (client).
    /// </summary>
    public static int Shrine(ulong player, int time, int number, IReadOnlyList<uint> planets)
    {
        int before = -1;
        for (int i = 0; ; i++)
        {
            int[] others = [.. Enumerable.Range(0, planets.Count).Where(s => before < 0 || planets[s] != planets[before])];
            before = others[TrialRules.Pick(player * 1000 + (ulong)(time % 10 * 100 + i), others.Length)];
            if (i == number)
            {
                return before;
            }
        }
    }
}
