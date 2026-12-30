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

/// <summary>What a healer does.</summary>
public enum Treatment
{
    /// <summary>/healDamage with a small stimpack.</summary>
    Stimpack,
    TendDamage,
    QuickHeal,
    /// <summary>/healWound with a wound pack.</summary>
    WoundPack,
    TendWound,
    FirstAid,
    /// <summary>/healDamage with a stimpack that is thrown.</summary>
    RangedStimpack,
    /// <summary>With one that heals everybody around the patient as well.</summary>
    AreaStimpack,
    HealMind,
    /// <summary>/extinguishFire with a fire blanket.</summary>
    FireBlanket,
    /// <summary>/curePoison and /cureDisease.</summary>
    Cure,
    /// <summary>With one that cures everybody around the healer.</summary>
    AreaCure,
    /// <summary>/healEnhance with a pack that makes resistant to poison or disease.</summary>
    ResistPack,
    /// <summary>/healEnhance with a pack that raises one of the six stats.</summary>
    EnhancePack,
    /// <summary>/healState.</summary>
    StatePack,
    /// <summary>/revivePlayer: what is in health, action or mind again. The power is the maximum.</summary>
    Revive,
    /// <summary>The wounds that go with it. The power is all there are of one stat.</summary>
    ReviveWounds,
    /// <summary>/applyPoison and /applyDisease: the points of a tick.</summary>
    ApplyPoison,
    ApplyDisease
}

/// <summary>What somebody has against one kind of damage over time.</summary>
/// <param name="Skill">Of his skills and what he wears.</param>
/// <param name="Medicine">Of a doctor's pack.</param>
/// <param name="Food">What he has eaten: so many percent less often.</param>
public readonly record struct Resistance(double Skill, double Medicine = 0, double Food = 0);

/// <summary>
/// How something that hurts over time goes on: the seconds between two ticks and how many there are; the
/// wounds and the battle fatigue each leaves, whose fractions add up; and how many percent more damage and
/// wounds there are for each point of battle fatigue the target has.
/// </summary>
public readonly record struct LastingTicks(double Interval, int Count, double Wound = 0, double Fatigue = 0,
    double DamageGrows = 0, double WoundsGrow = 0);

/// <summary>What a treatment asks of the healer.</summary>
/// <param name="Mind">Points of mind.</param>
/// <param name="Wounds">Wounds he gets, as many of focus as of willpower.</param>
/// <param name="Fatigue">Battle fatigue he gets.</param>
/// <param name="MindWounds">Wounds of mind.</param>
public sealed record HealingCost(int Mind, int Wounds = 0, int Fatigue = 0, int MindWounds = 0);

/// <summary>Everything that decides how much a treatment heals.</summary>
public sealed record Healing
{
    /// <summary>The medicine's; 0 if there is none.</summary>
    public double Power { get; init; }
    /// <summary>
    /// The healer's: injury treatment for damage and bleeding, wound treatment for wounds, fire, poison and
    /// disease, combat medic effectiveness for what is thrown and for mind.
    /// </summary>
    public double Skill { get; init; }
    /// <summary>How good the place is (<see cref="MedicineRules.PlaceRating"/>).</summary>
    public double Place { get; init; }
    /// <summary>The patient's battle fatigue.</summary>
    public double Fatigue { get; init; }
    /// <summary>A random number from 0 to 1.</summary>
    public double Roll { get; init; }
}

/// <summary>Where a healer stands.</summary>
public enum HealingSite
{
    Outdoors,
    /// <summary>A building of the world's own.</summary>
    Building,
    /// <summary>One that belongs to a player.</summary>
    PlayerBuilding,
    Camp
}

/// <summary>
/// The rules of food and of medicine: one script (data/script/medicine/rules.cs) has them.
/// Asked for every bite and every heal, and as the combat rules no waiting here, and nothing of
/// the zone.
/// </summary>
public abstract class MedicineRules
{
    /// <param name="food">What it is.</param>
    /// <param name="species">The eater's: "human", "trandoshan"...</param>
    public abstract Meal Eat(Food food, string species);

    /// <summary>
    /// The most this attribute of a food or a medicine can be. Crafting asks, so that the item says
    /// what it does.
    /// </summary>
    public virtual double Most(string attribute) => double.PositiveInfinity;

    /// <summary>
    /// The numbers that no treatment asks for: how long the dead can be revived ("revive_minutes"), how
    /// they feel then, how far somebody can be dragged...
    /// </summary>
    public virtual double Figure(string name) => 0;

    /// <summary>
    /// A spice's downer has just turned somebody's stomach: after how many seconds it does
    /// so again, 0 for never.
    /// </summary>
    /// <param name="whether">A random number from 0 to 1.</param>
    /// <param name="when">Another.</param>
    public virtual double SickAgain(double whether, double when) => 0;

    /// <summary>What a treatment costs the healer.</summary>
    /// <param name="fatigue">His battle fatigue.</param>
    public abstract HealingCost HealingCost(Treatment treatment, double fatigue);

    /// <summary>
    /// How much a treatment heals: points of health and of action each, wounds, what it takes
    /// off the ticks of bleeding, fire, poison or disease, or how resistant it makes. A whole number.
    /// </summary>
    public abstract double Heals(Treatment treatment, Healing healing);

    /// <summary>How many seconds a healer waits after a treatment, before the next of its kind.</summary>
    /// <param name="speed">His injury, wound or ranged injury treatment speed.</param>
    /// <param name="less">The percentage that food takes off.</param>
    public abstract double HealingWait(Treatment treatment, double speed, double less);

    /// <summary>How far a medicine can be thrown, in metres.</summary>
    /// <param name="range">The medicine's.</param>
    /// <param name="skill">The healer's healing range.</param>
    public abstract double HealingRange(double range, double skill);

    /// <summary>Medical experience for healing so much of somebody else.</summary>
    public abstract double HealingExperience(Treatment treatment, double healed);

    /// <summary>How good a place is for treating wounds: 1 a hospital, 0 none.</summary>
    /// <param name="template">The building's or the camp's.</param>
    public abstract double PlaceRating(HealingSite site, string template);

    /// <summary>
    /// What a weapon, a medicine or a creature leaves that hurts over time. What a combat move makes of its
    /// hit is in the combat rules.
    /// </summary>
    /// <param name="strength">The points of each tick.</param>
    /// <param name="seconds">How long it lasts.</param>
    /// <param name="interval">Seconds between two ticks if it has its own, 0: as is usual for the kind.</param>
    public abstract LastingTicks Lasting(LastingKind kind, double strength, double seconds, double interval);

    /// <summary>The chance that it takes hold, in percent.</summary>
    /// <param name="potency">Its own.</param>
    /// <param name="against">What the target has against it.</param>
    public abstract double LastingChance(double potency, Resistance against);
}
