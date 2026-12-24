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
    KnockedDown,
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
    Thrown,
    Other
}

public enum Pool
{
    Health,
    Action,
    Mind
}

/// <summary>Where a hit lands, and what a piece of armour covers.</summary>
public enum BodyPart
{
    Head,
    Chest,
    LeftBicep,
    RightBicep,
    LeftBracer,
    RightBracer,
    Hands,
    Legs,
    Feet
}

/// <summary>What the defender made of an attack that found its mark.</summary>
public enum Defense
{
    None,
    Block,
    Dodge,
    Counterattack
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
    Intimidate,
    /// <summary>Holds up whatever the target wants to do next; it can still walk.</summary>
    Delay,
    /// <summary>Drives a target out of its cover, and holds it up.</summary>
    Strafe
}

public enum MoveKind
{
    Intimidate,
    Taunt,
    /// <summary>As <see cref="CombatEffect.Delay"/>, until the target takes damage.</summary>
    Delay
}

/// <summary>
/// A worn piece of armour, or a creature's own: its rating (0-3) and its effectiveness in percent,
/// by damage type. A type it is vulnerable to is not there: neither counts then.
/// </summary>
public sealed record ArmorPiece(int Rating, IReadOnlyDictionary<string, double> Effectiveness);

public sealed class Combatant
{
    private static readonly IReadOnlyDictionary<string, double> none = new Dictionary<string, double>();
    private static readonly IReadOnlyDictionary<BodyPart, ArmorPiece> naked = new Dictionary<BodyPart, ArmorPiece>();

    public CombatantKind Kind { get; init; } = CombatantKind.Creature;
    public Posture Posture { get; init; }
    public int Level { get; init; }

    /// <summary>How fast it moves, in metres a second. Creatures: always 0.</summary>
    public double Speed { get; init; }

    /// <summary>What it holds, and <see cref="CombatWeapon.Skill"/> of that.</summary>
    public WeaponGroup Weapon { get; init; } = WeaponGroup.Other;
    public string WeaponSkill { get; init; } = "";

    public double Strength { get; init; }
    public double Quickness { get; init; }
    public double Focus { get; init; }

    /// <summary>The level of damage mitigation it has learned, 0-3.</summary>
    public int MeleeMitigation { get; init; }
    public int RangedMitigation { get; init; }

    /// <summary>A creature's own chance to hit in percent, if it has one.</summary>
    public double? ToHit { get; init; }

    /// <summary>0 none, 1 light, 2 medium, 3 heavy.</summary>
    public int ArmorRating { get; init; }

    /// <summary>Skill mods by name ("pistol_accuracy"), as in skills_skillmods.</summary>
    public IReadOnlyDictionary<string, double> SkillMods { get; init; } = none;

    /// <summary>The armour's effectiveness in percent, by damage type ("energy").</summary>
    public IReadOnlyDictionary<string, double> Armor { get; init; } = none;

    /// <summary>The armour it wears, players only; its own is in <see cref="Armor"/>.</summary>
    public IReadOnlyDictionary<BodyPart, ArmorPiece> ArmorPieces { get; init; } = naked;

    /// <summary>
    /// Self buffs and their strength: "berserk", "center_of_being", "tumbling";
    /// "aiming": how many times it has aimed; "dodge_food": what it has eaten to be missed more.
    /// </summary>
    public IReadOnlyDictionary<string, double> Buffs { get; init; } = none;

    /// <summary>"intimidated", "stunned", "blinded", "dizzy", "berserk", "aiming", "cover", "tumbling".</summary>
    public IReadOnlyCollection<string> States { get; init; } = [];

    public double SkillMod(string name) => SkillMods.GetValueOrDefault(name);
    public double SkillMod(IEnumerable<string> names) => names.Sum(SkillMod);
    public double Buff(string name) => Buffs.GetValueOrDefault(name);
}

/// <summary>A weapon's own figures; 0 where it has none.</summary>
public sealed record CombatWeapon
{
    public WeaponGroup Group { get; init; }

    /// <summary>
    /// The name its skill mods begin with ("heavy_acid_beam", "onehandlightsaber"), where
    /// a weapon has a skill of its own; empty: its group's.
    /// </summary>
    public string Skill { get; init; } = "";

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

    /// <summary>Metres between the two, less what bodies larger than a person's reach.</summary>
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

    /// <summary>What the move costs by itself, whatever the weapon.</summary>
    public double HealthCost { get; init; }
    public double ActionCost { get; init; }
    public double MindCost { get; init; }

    /// <summary>Where it lands, if the special says so.</summary>
    public IReadOnlyList<Pool> Pools { get; init; } = [];

    /// <summary>Over how many parts of the body the damage is split (Scatter Shot).</summary>
    public int Parts { get; init; } = 1;

    public IReadOnlyDictionary<CombatEffect, EffectChance> Effects { get; init; } = none;
}

/// <summary>The bleeding a wound causes: points for each tick, seconds between ticks and in all.</summary>
public readonly record struct Bleeding(int Amount, double Interval, double Duration);

/// <summary>
/// What one body part took: the damage to each pool, and what the armour there kept out (less than
/// 0 if the weapon is rated above it and does more).
/// </summary>
public readonly record struct BodyHit(BodyPart Part, int Health, int Action, int Mind, int Absorbed);

public sealed record AttackResult
{
    public bool Hit { get; init; }

    /// <summary>
    /// Of a hit: blocked, which <see cref="Damage"/> has in it already, or dodged or countered,
    /// which leaves no damage and no wound. <see cref="Effects"/> and <see cref="Bleeding"/> land all the same.
    /// </summary>
    public Defense Defense { get; init; }

    /// <summary>What a dodged or countered hit would have done, before the armour; for the combat log.</summary>
    public int Averted { get; init; }

    /// <summary>The chance it had, in percent.</summary>
    public double Chance { get; init; }

    /// <summary>After the armour.</summary>
    public int Damage { get; init; }

    /// <summary>The pool that takes the most.</summary>
    public Pool Pool { get; init; }

    /// <summary>The same damage by body parts, at most three; none: all of it to the one pool.</summary>
    public IReadOnlyList<BodyHit> BodyHits { get; init; } = [];

    /// <summary>Seconds until the next attack.</summary>
    public double Delay { get; init; }

    /// <summary>A wound to <see cref="Pool"/>.</summary>
    public int Wound { get; init; }
    public Bleeding Bleeding { get; init; }

    /// <summary>Battle fatigue the defender gains; fractions add up.</summary>
    public double Fatigue { get; init; }

    /// <summary>The effects that landed, and their seconds. At most eight.</summary>
    public IReadOnlyList<(CombatEffect Effect, double Duration)> Effects { get; init; } = [];

    /// <summary>The effects that were resisted, at most eight.</summary>
    public IReadOnlyList<CombatEffect> Resisted { get; init; } = [];
}

/// <summary>A brawler move's range to its target, and its radius around who makes it, in metres.</summary>
public readonly record struct MoveReach(MoveKind Kind, double Range, double Radius);

/// <summary>Whether a brawler move landed, its chance in percent and its state's seconds.</summary>
public readonly record struct MoveResult(bool Landed, double Chance, double Duration);

/// <summary>
/// A self buff's name ("berserk", "center_of_being"), strength and seconds;
/// or in Refused why there is none ("melee", "ranged", "skill", "failed",
/// "unknown"). Delay: the seconds until the next combat command, 0 for the
/// command's own time.
/// </summary>
public readonly record struct BuffResult(string Name, double Strength, double Duration, string? Refused = null, double Delay = 0)
{
    public static BuffResult No(string reason) => new("", 0, 0, reason);
}

/// <summary>
/// A creature's special attack: which of its own, from 0, and the effect it
/// tries, with its chance and seconds.
/// </summary>
public readonly record struct CreatureSpecial(int Which, CombatEffect Effect, EffectChance Chance);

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

    /// <summary>Whether the attacker can't use this weapon at this distance in its posture.</summary>
    public abstract bool TooClose(CombatAttack attack);

    /// <summary>What the client is told about the weapon, at most eight fields; null: nothing.</summary>
    public abstract IReadOnlyList<RangeField>? ClientRanges(CombatWeapon weapon);

    /// <summary>The count-th incapacitation in the window: whether it kills, else its seconds.</summary>
    public abstract (bool Dies, int Seconds) Incap(int count);

    /// <summary>For how many seconds incapacitations are counted.</summary>
    public abstract int IncapWindow { get; }

    /// <summary>
    /// Someone dizzy changes posture: whether it falls, and after how many
    /// seconds on the ground a creature tries again.
    /// </summary>
    public abstract (bool Falls, double Seconds) DizzyFall();

    /// <summary>
    /// For how many seconds after a knockdown there is no other, and the same for
    /// posture changes and for delays, each by itself.
    /// </summary>
    public abstract double EffectRest { get; }

    /// <summary>Null for a move that doesn't exist.</summary>
    public abstract MoveReach? ReachOf(string move);

    /// <param name="move">The move's name.</param>
    /// <param name="attack">Who makes it, and against whom.</param>
    /// <param name="baseChance">The command's own chance in percent; 0: the move's.</param>
    public abstract MoveResult Move(string move, CombatAttack attack, double baseChance);

    /// <param name="name">"berserk1", "centerofbeing", "aim", "takecover", "tumble".</param>
    /// <param name="attack">Who, and the weapon it holds.</param>
    public abstract BuffResult SelfBuff(string name, CombatAttack attack);

    /// <summary>A creature attacks: with which of its special attacks, or null for a plain one.</summary>
    /// <param name="names">Its special attacks as the creature data calls them ("Stun Attack").</param>
    /// <param name="futile">The effects the target is under already, or can't take just now.</param>
    public abstract CreatureSpecial? SpecialOf(IReadOnlyList<string> names, IReadOnlyCollection<CombatEffect> futile);

    /// <summary>What a harvest of a creature's quantity gives a scout: units and experience.</summary>
    public abstract (int Amount, int Experience) Harvest(int quantity, int skill);
}
