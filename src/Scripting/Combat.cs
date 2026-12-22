namespace Mmo.Scripting;

public enum CombatantKind
{
    Player,
    Creature,
    /// <summary>Lairs, debris.</summary>
    Object
}

public enum Posture
{
    Standing,
    Kneeling,
    Prone,
    Other
}

public enum WeaponGroup
{
    Unarmed,
    OneHandMelee,
    TwoHandMelee,
    Polearm,
    Saber,
    Pistol,
    Carbine,
    Rifle,
    Launcher,
    Flamethrower,
    Other
}

public enum Pool
{
    Health,
    Action,
    Mind
}

/// <summary>What a special can do to who it hits.</summary>
public enum CombatEffect
{
    Knockdown,
    PostureDown,
    PostureUp,
    Stun,
    Dizzy,
    Blind,
    Intimidate
}

public enum MoveKind
{
    Intimidate,
    Taunt
}

public sealed class Combatant
{
    private static readonly IReadOnlyDictionary<string, double> none = new Dictionary<string, double>();

    public CombatantKind Kind { get; init; } = CombatantKind.Creature;
    public Posture Posture { get; init; }

    /// <summary>A creature's own chance to hit in percent, if it has one.</summary>
    public double? ToHit { get; init; }

    /// <summary>0 none, 1 light, 2 medium, 3 heavy.</summary>
    public int ArmorRating { get; init; }

    /// <summary>Skill mods by name ("pistol_accuracy"), as in skills_skillmods.</summary>
    public IReadOnlyDictionary<string, double> SkillMods { get; init; } = none;

    /// <summary>The armour's effectiveness in percent, by damage type ("energy").</summary>
    public IReadOnlyDictionary<string, double> Armor { get; init; } = none;

    /// <summary>Self buffs and their strength: "berserk", "center_of_being".</summary>
    public IReadOnlyDictionary<string, double> Buffs { get; init; } = none;

    /// <summary>"intimidated", "stunned"...</summary>
    public IReadOnlyCollection<string> States { get; init; } = [];

    public double SkillMod(string name) => SkillMods.GetValueOrDefault(name);
    public double SkillMod(IEnumerable<string> names) => names.Sum(SkillMod);
    public double Buff(string name) => Buffs.GetValueOrDefault(name);
}

/// <summary>A weapon's own figures; 0 where it has none.</summary>
public sealed record CombatWeapon
{
    public WeaponGroup Group { get; init; }
    public string DamageType { get; init; } = "kinetic";
    public double MinDamage { get; init; } = 1;
    public double MaxDamage { get; init; } = 1;

    /// <summary>Seconds for each attack.</summary>
    public double Speed { get; init; }

    /// <summary>Accuracy at point blank, at the ideal and at the longest range.</summary>
    public double ZeroMod { get; init; }
    public double MidMod { get; init; }
    public double MaxMod { get; init; }

    /// <summary>The ideal and the longest range in metres.</summary>
    public double MidRange { get; init; }
    public double MaxRange { get; init; }

    /// <summary>0-3, against the armour's rating.</summary>
    public int ArmorPiercing { get; init; }

    public double HealthCost { get; init; }
    public double ActionCost { get; init; }
    public double MindCost { get; init; }

    /// <summary>In percent.</summary>
    public double WoundChance { get; init; }
}

/// <summary>An effect of a special: its chance in percent, and its seconds (0: the usual).</summary>
public readonly record struct EffectChance(double Chance, double Duration);

public sealed record CombatAttack
{
    private static readonly IReadOnlyDictionary<CombatEffect, EffectChance> none = new Dictionary<CombatEffect, EffectChance>();

    public Combatant Attacker { get; init; } = new();
    public Combatant Defender { get; init; } = new();
    public CombatWeapon Weapon { get; init; } = new();

    /// <summary>Metres between the two.</summary>
    public double Distance { get; init; }

    /// <summary>A special move, not the default attack. The figures below are the special's.</summary>
    public bool Special { get; init; }

    public double DamageMultiplier { get; init; } = 1;
    public double DelayMultiplier { get; init; } = 1;
    public double AccuracyBonus { get; init; }

    /// <summary>Times the weapon's costs.</summary>
    public double HealthCostMultiplier { get; init; }
    public double ActionCostMultiplier { get; init; }
    public double MindCostMultiplier { get; init; }

    /// <summary>Where it lands, if the special says so.</summary>
    public Pool? Pool { get; init; }

    public IReadOnlyDictionary<CombatEffect, EffectChance> Effects { get; init; } = none;
}

/// <summary>The bleeding a wound causes: points for each tick, seconds between ticks and in all.</summary>
public readonly record struct Bleeding(int Amount, double Interval, double Duration);

public sealed record AttackResult
{
    public bool Hit { get; init; }

    /// <summary>The chance it had, in percent.</summary>
    public double Chance { get; init; }

    public int Damage { get; init; }
    public Pool Pool { get; init; }

    /// <summary>Seconds until the next attack.</summary>
    public double Delay { get; init; }

    /// <summary>A wound to the pool it hit.</summary>
    public int Wound { get; init; }
    public Bleeding Bleeding { get; init; }

    /// <summary>Battle fatigue the defender gains; fractions add up.</summary>
    public double Fatigue { get; init; }

    /// <summary>The effects that landed, and their seconds. At most eight.</summary>
    public IReadOnlyList<(CombatEffect Effect, double Duration)> Effects { get; init; } = [];
}

/// <summary>A brawler move's range to its target, and its radius around who makes it, in metres.</summary>
public readonly record struct MoveReach(MoveKind Kind, double Range, double Radius);

/// <summary>Whether a brawler move landed, its chance in percent and its state's seconds.</summary>
public readonly record struct MoveResult(bool Landed, double Chance, double Duration);

/// <summary>
/// A self buff's name ("berserk", "center_of_being"), strength and seconds;
/// or in Refused why there is none ("melee", "skill", "unknown").
/// </summary>
public readonly record struct BuffResult(string Name, double Strength, double Duration, string? Refused = null)
{
    public static BuffResult No(string reason) => new("", 0, 0, reason);
}

/// <summary>A field of the WeaponRanges message.</summary>
public readonly record struct RangeField(char Type, double Value)
{
    public static RangeField Int(double value) => new('i', value);
    public static RangeField Float(double value) => new('f', value);
}

/// <summary>
/// The combat rules: the zone asks these for every attack. One script
/// (data/script/combat/rules.cs) has them. No waiting here, and nothing of
/// the zone: figures in, figures out.
/// </summary>
public abstract class CombatRules
{
    /// <summary>A random number, 0 or more and less than 1. Every roll comes from here.</summary>
    protected static double Roll() => CombatHost.Roll();

    public abstract AttackResult Attack(CombatAttack attack);

    /// <summary>What an attack costs who makes it.</summary>
    public abstract (int Health, int Action, int Mind) Costs(CombatAttack attack);

    /// <summary>The weapon's ideal and longest range, in metres.</summary>
    public abstract (double Mid, double Max) Ranges(CombatWeapon weapon);

    public abstract bool InRange(CombatWeapon weapon, double distance);

    /// <summary>What the client is told about the weapon, at most eight fields; null: nothing.</summary>
    public abstract IReadOnlyList<RangeField>? ClientRanges(CombatWeapon weapon);

    /// <summary>The count-th incapacitation in the window: whether it kills, else its seconds.</summary>
    public abstract (bool Dies, int Seconds) Incap(int count);

    /// <summary>For how many seconds incapacitations are counted.</summary>
    public abstract int IncapWindow { get; }

    /// <summary>Null for a move that doesn't exist.</summary>
    public abstract MoveReach? ReachOf(string move);

    /// <param name="move">The move's name.</param>
    /// <param name="attack">Who makes it, and against whom.</param>
    /// <param name="baseChance">The command's own chance in percent; 0: the move's.</param>
    public abstract MoveResult Move(string move, CombatAttack attack, double baseChance);

    public abstract BuffResult SelfBuff(string name, CombatAttack attack);

    /// <summary>What a harvest of a creature's quantity gives a scout: units and experience.</summary>
    public abstract (int Amount, int Experience) Harvest(int quantity, int skill);
}
