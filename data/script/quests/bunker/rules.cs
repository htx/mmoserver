using System.Globalization;
using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// The mines' four water pumps: "when you trip one of the valves it causes the one or ones next to it on the circuit to flip as well". They stand in a row, so
/// that every state leads to every other.
/// </summary>
internal sealed class Valves
{
    public const int Number = 4;

    private readonly bool[] mOn = new bool[Number];

    public bool AreAllOn => mOn.All(v => v);
    public bool IsOn(int valve) => mOn[valve];

    /// <summary>What is on is off, and the other way round: this one and its neighbours.</summary>
    public void Turn(int valve)
    {
        for (int i = Math.Max(valve - 1, 0); i <= Math.Min(valve + 1, Number - 1); i++)
        {
            mOn[i] = !mOn[i];
        }
    }

    /// <summary>The circuit breakers have tripped: any state but the one in which all are on.</summary>
    public void Trip(Random dice)
    {
        do
        {
            for (int i = 0; i < Number; i++)
            {
                mOn[i] = dice.Next(2) == 0;
            }
        }
        while (AreAllOn);
    }
}

internal enum Order
{
    Go,
    Reset,
    Detonate
}

/// <summary>What the droid with the bomb understands: "simply state the direction (forward, backward, left, right) and the distance to travel (between 1 and 10)".</summary>
internal sealed record DroidOrder(Order What, Vector2 Way)
{
    // As one sees it from the terminal, looking into the hall: forward is east.
    private static readonly Dictionary<string, Vector2> mDirections = new() { ["forward"] = new(1, 0), ["backward"] = new(-1, 0), ["left"] = new(0, 1), ["right"] = new(0, -1) };

    /// <summary>Null: that was no order.</summary>
    public static DroidOrder? Hear(string said)
    {
        string[] words = said.ToLowerInvariant().Split([' ', ',', '.', '!', ';', '-'], StringSplitOptions.RemoveEmptyEntries);
        if (words.Contains("reset"))
        {
            return new DroidOrder(Order.Reset, default);
        }
        if (words.Contains("detonate"))
        {
            return new DroidOrder(Order.Detonate, default);
        }
        string? direction = words.FirstOrDefault(mDirections.ContainsKey);
        int metres = words.Select(w => int.TryParse(w, NumberStyles.None, CultureInfo.InvariantCulture, out int n) ? n : 0).FirstOrDefault(n => n is >= 1 and <= 10);
        return direction == null || metres == 0 ? null : new DroidOrder(Order.Go, mDirections[direction] * metres);
    }
}

/// <summary>The floor of the hall in which the droid drives: it stops at its walls.</summary>
internal static class DroidFloor
{
    public const float Height = -64;
    // x and z, from and to; what lies in the corners is left out.
    private static readonly (Vector2 From, Vector2 To)[] mFloor = [(new(66, -129), new(115, -113.5f)), (new(80, -150), new(115, -129))];
    public static readonly Vector2 Start = new(80, -121), Debris = new(114, -151.5f);
    /// <summary>So near it has to be when it blows up.</summary>
    public const float Blast = 5;

    public static bool Has(Vector2 place) => mFloor.Any(f => place.X >= f.From.X && place.X <= f.To.X && place.Y >= f.From.Y && place.Y <= f.To.Y);

    /// <summary>As far along the way as the floor goes.</summary>
    public static Vector2 Drive(Vector2 from, Vector2 way)
    {
        const float step = 0.5f;
        Vector2 at = from, by = Vector2.Normalize(way) * step;
        for (float gone = step; gone <= way.Length() + 0.01f && Has(at + by); gone += step)
        {
            at += by;
        }
        return at;
    }
}

/// <summary>What a station of the forges makes: the crafter's skill, and out of which piece which one becomes. A jetpack is made of parts only.</summary>
internal sealed record Craft(string Skill, string NotSkilled, string Wants, IReadOnlyDictionary<int, Craft.Piece> Pieces, IReadOnlyList<int> Parts)
{
    internal sealed record Piece(int Becomes, string Text);

    /// <summary>Of what somebody has put in: what is missing. <see cref="AnyPiece"/> stands for a piece of armor.</summary>
    public IReadOnlyList<int> Missing(IReadOnlyCollection<int> given) =>
        [.. Pieces.Count > 0 && !given.Any(Pieces.ContainsKey) ? new[] { AnyPiece } : [], .. Parts.Where(p => !given.Contains(p))];

    public const int AnyPiece = 0;

    /// <summary>Whether it takes this: null, or the message why not.</summary>
    public string? Refuses(IReadOnlyCollection<int> given, int type) =>
        !Pieces.ContainsKey(type) && !Parts.Contains(type) ? "" : given.Contains(type) ? "already_has_component" : Pieces.ContainsKey(type) && given.Any(Pieces.ContainsKey) ? "making_something_else" : null;
}

/// <summary>Bounty hunter's armor and what becomes of it (item_types), and who makes which.</summary>
internal static class Crafts
{
    private const string Texts = "@dungeon/death_watch:";
    private static readonly int[] mArmorParts = [Things.Alum, Things.BinaryLiquid, Things.Coating];

    public static readonly Craft Tailor = new("crafting_tailor_master", "not_enough_tailor_skill", "tailored_items", new Dictionary<int, Craft.Piece>
    {
        [968] = new(848, Texts + "bounty_hunter_leggings"), [900] = new(885, Texts + "bounty_hunter_gloves"), [927] = new(757, Texts + "bounty_hunter_belt")
    }, mArmorParts);

    public static readonly Craft Armorsmith = new("crafting_armorsmith_master", "not_enough_armorsmith_skill", "armorsmith_items", new Dictionary<int, Craft.Piece>
    {
        [733] = new(569, Texts + "bounty_hunter_chestplate"), [558] = new(898, Texts + "bounty_hunter_boots"), [1214] = new(889, Texts + "bounty_hunter_bicep_l"), [944] = new(1270, Texts + "bounty_hunter_bicep_r")
    }, mArmorParts);

    public static readonly Craft DroidEngineer = new("crafting_droidengineer_master", "not_enough_droidengineer_skill", "droid_engineer_items", new Dictionary<int, Craft.Piece>
    {
        [621] = new(644, Texts + "bounty_hunter_helmet"), [529] = new(1293, Texts + "bounty_hunter_bracer_l"), [798] = new(912, Texts + "bounty_hunter_bracer_r")
    }, mArmorParts);

    public static readonly Craft Jetpack = new("crafting_artisan_master", "master_artisan_required", "", new Dictionary<int, Craft.Piece>(),
        [Things.JetpackBase, Things.Stabilizer, Things.DuctedFan, Things.DispersionUnit, Things.InjectorTank, Things.Alum]);

    /// <summary>What a part is called when it is missing.</summary>
    public static string Named(int type) => type switch
    {
        Things.Alum => Texts + "alum_mineral",
        Things.BinaryLiquid => Texts + "binary_liquid",
        Things.Coating => Texts + "emulsifier",
        Things.JetpackBase => Texts + "jetpack_base",
        Things.Stabilizer => Texts + "stabilizer",
        Things.DuctedFan => Texts + "ducted_fan",
        Things.DispersionUnit => Texts + "dispersion",
        Things.InjectorTank => Texts + "fuel_injector",
        _ => ""
    };

    /// <summary>
    /// How well a protection of the new piece protects: nobody knows how much of the old one's was left in it. Here it is as much better or worse than others
    /// of its kind as the old one was. In percent.
    /// </summary>
    public static double Protection(double kind, double piece, double pieceKind) => Math.Round(Math.Clamp(pieceKind <= 0 || piece <= 0 ? kind : kind * piece / pieceKind, 1, 60), 1);
}
