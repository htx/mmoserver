using System.Numerics;

namespace Scripts.Quests.Corvette;

internal enum Work
{
    Rescue,
    Destroy,
    Assassin
}

/// <summary>A place where one of a mission's papers can be: what the client's own world has there, under its own number.</summary>
internal sealed record Hiding(uint Planet, ulong Thing, string Template, string Name, ulong Cell, Vector3 At);

/// <summary>One of the nine jobs aboard the corvette: for whom, what, who gives it, and where its papers are looked for.</summary>
internal sealed record Mission(string Side, Work Work, int Talk, int Intel, int Filler1, int Filler2, string Badge, params Hiding[] Places)
{
    /// <summary>The steps of its quest.</summary>
    public const int Searching = 1, Authorized = 2, Accomplished = 3;

    public Quest Quest { get; } = new($"corvette_{Side}_{Work.ToString().ToLowerInvariant()}");
    public string Dungeon => $"corvette_{Side}";
    public bool IsFor(Player player) => Side == "neutral" || player.Side == Side;
    public static IEnumerable<Mission> Of(string side) => All.Where(m => m.Side == side);
    public static Mission? Find(string quest) => All.FirstOrDefault(m => m.Quest.Name == quest);

    /// <summary>The papers in the order of the places. Which place has the right ones is another one for everybody, and each time he takes the job: reconstructed.</summary>
    public int PaperAt(int place, ulong player, int timesTaken) => Papers.At([Intel, Filler1, Filler2], place, player, timesTaken);

    private const uint Corellia = 0, Dantooine = 1, Dathomir = 2, Endor = 3, Lok = 4, Naboo = 5, Rori = 6, Talus = 7, Tatooine = 8, Yavin = 9;

    private static Hiding At(uint planet, ulong thing, string search, string name, ulong cell, float x, float y, float z) =>
        new(planet, thing, $"object/tangible/dungeon/corellian_corvette/shared_corvette_search_{search}.iff", name, cell, new Vector3(x, y, z));

    // Places and things are those of the client's world. Which belongs to whom: what the givers say, and the players' guides of 2004; the names of some things say another mission.
    // In the order in which the givers name them.
    public static readonly IReadOnlyList<Mission> All =
    [
        new("rebel", Work.Rescue, Talks.Tallon, Things.RebelRescueIntel, Things.RebelRescueFiller1, Things.RebelRescueFiller2, "bdg_corvette_reb_rescue",
            At(Lok, 4105801, "rebel_rescue_03", "frn_chest", 568758, 2.4f, 0.1f, 3.7f),
            At(Dantooine, 4465363, "rebel_rescue_01", "frn_table", 8575689, 11.3f, -28, -29.8f),
            At(Dathomir, 4355510, "rebel_rescue_02", "frn_crate", 5335810, 2.4f, 0.1f, -0.1f)),
        new("rebel", Work.Destroy, Talks.Crowley, Things.RebelDestroyIntel, Things.RebelDestroyFiller1, Things.RebelDestroyFiller2, "bdg_corvette_reb_destroy",
            At(Lok, 4105791, "rebel_destroy_01", "frn_metal_crate", 0, -1891.3f, 12, -3033.8f),
            At(Rori, 4395565, "neutral_rescue_02", "frn_bookcase", 6055635, 6, -13.8f, 10.1f),
            At(Dathomir, 4355509, "rebel_destroy_03", "frn_storage_drums", 5335775, 2.4f, 0.1f, 0)),
        new("rebel", Work.Assassin, Talks.Pashna, Things.RebelAssassinIntel, Things.RebelAssassinFiller1, Things.RebelAssassinFiller2, "bdg_corvette_reb_assassin",
            At(Tatooine, 4015451, "rebel_assassination_01", "frn_metal_crate", 1189183, 11.6f, 22.7f, -20.7f),
            At(Yavin, 4245460, "rebel_assassination_03", "frn_desk", 1627790, -124.9f, -18, -61.3f),
            At(Dantooine, 4465384, "imperial_rescue_02", "frn_dented_drum", 0, -7064.6f, 1.8f, -3326.1f)),
        new("imperial", Work.Assassin, Talks.Sabol, Things.ImperialAssassinIntel, Things.ImperialAssassinFiller1, Things.ImperialAssassinFiller2, "bdg_corvette_imp_assassin",
            At(Dantooine, 4465395, "imperial_assassination_03", "frn_metal_crate", 3035995, 3, 0.1f, -0.4f),
            At(Corellia, 4305488, "imperial_destroy_02", "frn_metal_crate", 6035629, -21.7f, -80.5f, -154.5f),
            At(Dathomir, 4355520, "imperial_assassination_01", "frn_dented_drum", 0, 5694.3f, 122, 1935.5f)),
        new("imperial", Work.Rescue, Talks.Darkstone, Things.ImperialRescueIntel, Things.ImperialRescueFiller1, Things.ImperialRescueFiller2, "bdg_corvette_imp_rescue",
            At(Yavin, 4245471, "imperial_rescue_01", "frn_storage_drums", 3705359, -75.5f, 2, 25.7f),
            At(Corellia, 4305433, "rebel_destroy_02", "frn_crate", 1855729, -1.4f, -20.7f, 11.8f),
            At(Lok, 4105811, "imperial_rescue_03", "frn_crate", 568983, 50.3f, -65.7f, -83.3f)),
        new("imperial", Work.Destroy, Talks.Velso, Things.ImperialDestroyIntel, Things.ImperialDestroyFiller1, Things.ImperialDestroyFiller2, "bdg_corvette_imp_destroy",
            At(Tatooine, 4015461, "imperial_assassination_02", "frn_crate", 1213349, -2, -4, -6.9f),
            At(Dantooine, 4465373, "imperial_destroy_03", "frn_dented_drum", 529331, -10.4f, -69, -90.6f),
            At(Talus, 3795407, "imperial_destroy_01", "frn_table", 9815430, -3.7f, -6.8f, -18.1f)),
        new("neutral", Work.Assassin, Talks.Bronell, Things.NeutralAssassinIntel, Things.NeutralAssassinFiller1, Things.NeutralAssassinFiller2, "bdg_corvette_neutral_assassin",
            At(Talus, 3795397, "neutral_assassination_01", "frn_desk", 6075879, 13, -13.8f, 14.3f),
            At(Naboo, 3915469, "neutral_assassination_02", "frn_dented_drum", 5535567, 9.5f, -12, 36.2f),
            At(Lok, 4105781, "neutral_assassination_03", "frn_crate", 0, -3893, 12, -3801.2f)),
        new("neutral", Work.Destroy, Talks.McBrain, Things.NeutralDestroyIntel, Things.NeutralDestroyFiller1, Things.NeutralDestroyFiller2, "bdg_corvette_neutral_destroy",
            At(Naboo, 3815388, "neutral_destroy_01", "frn_chest", 1696447, -6.9f, 0.7f, 1.9f),
            At(Corellia, 4305432, "neutral_destroy_02", "frn_desk", 1855729, -1.8f, -20.7f, 9.8f),
            At(Dathomir, 4355495, "neutral_destroy_03", "frn_dented_drum", 8575576, 51.9f, -67.8f, -48)),
        new("neutral", Work.Rescue, Talks.Yondalla, Things.NeutralRescueIntel, Things.NeutralRescueFiller1, Things.NeutralRescueFiller2, "bdg_corvette_neutral_rescue",
            At(Corellia, 4305478, "rebel_assassination_02", "frn_bookcase", 6036002, -6, -13.8f, 15.1f),
            At(Endor, 4005742, "neutral_rescue_03", "frn_dented_drum", 733370, 87.9f, -46.1f, -149.1f),
            At(Talus, 3795387, "neutral_rescue_01", "frn_dented_drum", 4795365, -8.2f, -13.8f, -0.3f))
    ];
}
