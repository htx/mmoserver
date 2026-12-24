using System.Globalization;

namespace Mmo.Scripting;

/// <summary>What is about to be eaten or drunk: its attributes, as examining shows them.</summary>
public sealed class Food(IReadOnlyDictionary<string, string> attributes)
{
    public IReadOnlyDictionary<string, string> Attributes => attributes;

    /// <summary>What it is: "object/tangible/food/crafted/shared_dish_ahrisa.iff".</summary>
    public string Template => attributes.GetValueOrDefault("template", "");

    public bool Has(string name) => attributes.ContainsKey(name);

    /// <summary>0 if it hasn't got it.</summary>
    public double Number(string name) =>
        double.TryParse(attributes.GetValueOrDefault(name), NumberStyles.Float, CultureInfo.InvariantCulture, out double value) ? value : 0;
}

/// <summary>A text of the client's, "combat_effects:already_affected".</summary>
/// <param name="Key">The table and the entry.</param>
/// <param name="About">Another entry that is named in it.</param>
public sealed record GameText(string Key, string About = "")
{
    public static implicit operator GameText(string key) => new(key);
}

/// <summary>What becomes of a buff if one of its family is running (src/Common/BuffRules.h).</summary>
public enum SameBuff
{
    Stacks,
    StrongerWins,
    Refused
}

/// <summary>What comes after a spice: the opposite of what it gave, and back to nothing.</summary>
public sealed record Downer
{
    /// <summary>For the client's texts, spice/spice:muon_gold_downer and _done.</summary>
    public required string Name { get; init; }
    /// <summary>In seconds, after the buff's.</summary>
    public required double Lasts { get; init; }
    /// <summary>In seconds, how much of that it takes until all is reversed. Then it turns the stomach.</summary>
    public required double Falls { get; init; }
    /// <summary>As the client's datatables/modifiers has it.</summary>
    public required string Icon { get; init; }
}

/// <summary>Something that works for a while.</summary>
public sealed record MealBuff
{
    /// <summary>Which others are in its way.</summary>
    public required string Family { get; init; }
    public SameBuff Same { get; init; } = SameBuff.Refused;
    /// <summary>What is said if one of them is.</summary>
    public string InTheWay { get; init; } = "combat_effects:already_affected";
    /// <summary>In seconds.</summary>
    public required double Lasts { get; init; }
    /// <summary>How often it works; 0: always, until its time is up.</summary>
    public int Uses { get; init; }
    public bool OutlivesDeath { get; init; }
    /// <summary>
    /// Whole numbers by name: "attr_health" and the other stats, skill mods, and what the zone
    /// or the combat rules ask for ("dodge_attack_eff"). Eight at most.
    /// </summary>
    public required IReadOnlyDictionary<string, int> Amounts { get; init; }
    /// <summary>As the client's datatables/modifiers has it; empty: the item's own.</summary>
    public string Icon { get; init; } = "";
    public Downer? Downer { get; init; }
}

/// <summary>Something that happens at once. The zone refuses the meal if it can't.</summary>
public enum MealEffect
{
    None,
    /// <summary>Mind is healed by Amount.</summary>
    HealMind,
    /// <summary>Amount points of food leave the stomach.</summary>
    Digest,
    /// <summary>Bleeding, fire and the like end sooner, by Amount percent of the time they have left.</summary>
    SlowDots,
    /// <summary>Burst Run, for Amount percent less, and Second percent less rest.</summary>
    BurstRun,
    /// <summary>The Wookiees' roar, with a chance of Amount percent.</summary>
    Roar
}

/// <summary>What a meal does; or Refused, and nothing is eaten.</summary>
public sealed record Meal
{
    public string? Refused { get; init; }
    /// <summary>What it puts into the stomach.</summary>
    public double Food { get; init; }
    public double Drink { get; init; }
    public MealBuff? Buff { get; init; }
    public MealEffect Effect { get; init; }
    public double Amount { get; init; }
    public double Second { get; init; }
    /// <summary>What the eater reads.</summary>
    public GameText? Says { get; init; }
    /// <summary>He reads that instead of "You consume ...".</summary>
    public bool OwnWords { get; init; }

    public static Meal No(string reason) => new() { Refused = reason };
}

/// <summary>
/// The rules of food (and of medicine, as they come): one script
/// (data/script/medicine/rules.cs) has them. Asked for every bite, and as the combat rules no
/// waiting here, and nothing of the zone.
/// </summary>
public abstract class MedicineRules
{
    /// <param name="food">What it is.</param>
    /// <param name="species">The eater's: "human", "trandoshan"...</param>
    public abstract Meal Eat(Food food, string species);

    /// <summary>
    /// The most this attribute of a food can be. Crafting asks, so that the item says what it does.
    /// </summary>
    public virtual double Most(string attribute) => double.PositiveInfinity;

    /// <summary>
    /// A spice's downer has just turned somebody's stomach: after how many seconds it does
    /// so again, 0 for never.
    /// </summary>
    /// <param name="whether">A random number from 0 to 1.</param>
    /// <param name="when">Another.</param>
    public virtual double SickAgain(double whether, double when) => 0;
}
