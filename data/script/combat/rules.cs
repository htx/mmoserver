using static Mmo.Scripting.CombatEffect;
using static Mmo.Scripting.WeaponGroup;

namespace Scripts.Combat;

/// <summary>
/// The combat rules: what an attack does. The zone asks these for every
/// attack, by players and by creatures. Communities can rebalance combat here
/// without rebuilding the server: the numbers are at the top, the formulas
/// below them. Zones take a new version over while they run.
/// </summary>
/// <remarks>
/// Sources (docs/SOURCES.md, docs/COMBAT.md): Prima's An Empire Divided
/// (2003), ch. 5 and the weapons appendix. The guide gives the rules in words
/// and the weapon and armour figures, but not the numbers behind accuracy.
/// Numbers marked "reconstructed" are ours, chosen to fit the rules, and are
/// the ones to tune.
///
/// combat_rules_unittest.cc checks them against the guide: a server that
/// changes them on purpose will see it fail.
/// </remarks>
public sealed class Rules : CombatRules
{
    // Accuracy -------------------------------------------------------------------

    // Chance to hit with an accuracy modifier of 0, in percent. The target
    // window shows the modifier; the guide: "the higher the number, the
    // better" (p. 73). Reconstructed.
    private const double BaseToHit = 50;
    // Each point of accuracy modifier adds this much to the chance. Reconstructed.
    private const double ToHitPerPoint = 1;
    // Bounds on the chance to hit. Reconstructed.
    private const double MinToHit = 5;
    private const double MaxToHit = 95;

    // Posture (p. 73): kneeling is a bonus to your accuracy, prone a
    // significant one; against a kneeling or prone target, ranged attackers
    // have a penalty, melee attackers a bonus. Sizes reconstructed.
    private static double PostureBonus(Posture attacker) => attacker switch
    {
        Posture.Kneeling => 10,
        Posture.Prone => 20,
        _ => 0
    };

    private static double PostureBonusAgainst(Posture defender, bool ranged) => defender switch
    {
        Posture.Kneeling => ranged ? -10 : 10,
        Posture.Prone => ranged ? -20 : 20,
        _ => 0
    };

    // Skill mods that add to accuracy, speed and defence, by weapon group. The
    // names are the ones in skills_skillmods (Novice Marksman: +10
    // pistol_accuracy, +5 pistol_speed; p. 145).
    private static readonly Dictionary<WeaponGroup, string[]> AccuracyMods = new()
    {
        [Pistol] = ["pistol_accuracy", "ranged_accuracy"],
        [Carbine] = ["carbine_accuracy", "ranged_accuracy"],
        [Rifle] = ["rifle_accuracy", "ranged_accuracy"],
        [Launcher] = ["ranged_accuracy"],
        [Flamethrower] = ["ranged_accuracy"],
        [Unarmed] = ["unarmed_accuracy", "melee_accuracy"],
        [OneHandMelee] = ["onehandmelee_accuracy", "melee_accuracy"],
        [TwoHandMelee] = ["twohandmelee_accuracy", "melee_accuracy"],
        [Polearm] = ["polearm_accuracy", "melee_accuracy"],
        [Saber] = ["melee_accuracy"]
    };

    private static readonly Dictionary<WeaponGroup, string[]> SpeedMods = new()
    {
        [Pistol] = ["pistol_speed", "ranged_speed"],
        [Carbine] = ["carbine_speed", "ranged_speed"],
        [Rifle] = ["rifle_speed", "ranged_speed"],
        [Launcher] = ["ranged_speed"],
        [Flamethrower] = ["ranged_speed"],
        [Unarmed] = ["unarmed_speed", "melee_speed"],
        [OneHandMelee] = ["onehandmelee_speed", "melee_speed"],
        [TwoHandMelee] = ["twohandmelee_speed", "melee_speed"],
        [Polearm] = ["polearm_speed", "melee_speed"],
        [Saber] = ["melee_speed"]
    };

    private const string RangedDefenseMod = "ranged_defense";
    private const string MeleeDefenseMod = "melee_defense";

    private static bool IsRanged(WeaponGroup group) => group is Pistol or Carbine or Rifle or Launcher or Flamethrower;

    // A weapon without range data (items made before the weapon data was
    // added) gets these, from the guide's typical weapon of the group
    // (pp. 390-393): the CDEF pistol, carbine and rifle, a melee weapon.
    private static (double Mid, double Max) DefaultRanges(WeaponGroup group) => group switch
    {
        Pistol => (15, 64),
        Carbine => (30, 64),
        Rifle => (50, 64),
        Launcher => (50, 64),
        Flamethrower => (10, 20),
        _ => (3, 5)
    };

    // Distances are measured between centres; the client measures about this
    // much less, for the bodies (target window, docs/COMBAT.md: the CDEF's
    // range curve shows 2 m further out, and the target stays in range 2 m
    // past the max range). Ranges and range modifiers use the same, so the
    // chance rolled matches the one shown.
    private const double RangeAllowance = 2;

    // Damage ---------------------------------------------------------------------

    // Armour rating (p. 388): a weapon rated above the armour does 25% more
    // damage per level, below it 50% less per level (100 becomes 156 for two
    // levels above, 25 for two below).
    private const double ArmorPierceBonus = 0.25;
    private const double ArmorPiercePenalty = 0.5;

    // Where a default attack lands. The guide shows damage on one pool or more
    // (p. 85) but not how often each; reconstructed.
    private static readonly (Pool Pool, double Weight)[] PoolWeights = [(Pool.Health, 50), (Pool.Action, 30), (Pool.Mind, 20)];

    // Specials -------------------------------------------------------------------

    // Each point of the defender's defence mod takes this much off the chance
    // of the matching effect (Knockdown Defense, Stun Defense...). Reconstructed.
    private const double EffectDefensePerPoint = 1;

    // The effects a hit can have, in the order they are tried in (the posture
    // changes first), and the defence against each.
    private static readonly (CombatEffect Effect, string Defense)[] EffectOrder =
    [
        (Knockdown, "knockdown_defense"),
        (PostureDown, "posture_change_down_defense"),
        (PostureUp, "posture_change_up_defense"),
        (Stun, "stun_defense"),
        (Dizzy, "dizzy_defense"),
        (Blind, "blind_defense"),
        (Intimidate, "intimidate_defense")
    ];

    // An effect the table gives no duration for lasts this long, in seconds:
    // the table's usual duration.
    private const double DefaultEffectDuration = 30;
    // A posture change the table gives no duration for: how long, in seconds,
    // a creature stays down before it gets up. Players get up themselves.
    // Reconstructed.
    private const double PostureEffectDuration = 5;

    // What a special costs with a weapon that has no attack costs: bare hands
    // (the server's default weapon has no attributes). The guide's only
    // unarmed weapon, the vibroknuckler (p. 390), stands in. Reconstructed.
    private static readonly Dictionary<WeaponGroup, (double Health, double Action, double Mind)> DefaultAttackCosts = new()
    {
        [Unarmed] = (15, 25, 15)
    };

    // Brawler moves: Intimidate, Warcry, Taunt -------------------------------------

    // An intimidated creature is easier to hit (p. 47 of the 2004 guide); how
    // much easier is reconstructed. Added to the attacker's to-hit.
    private static readonly Dictionary<string, double> DefenderStateMods = new() { ["intimidated"] = 10 };

    // Each move: what it does, its chance in percent (Intimidate's is the
    // command table's intimidate_chance, 25 and 40), the attacker's skill mod
    // that adds to it and the defender's that takes from it, and its reach:
    // range to the target, or radius around the attacker for Warcry, which
    // intimidates every enemy around. The guide describes none of the three
    // moves; Warcry's and Taunt's chances and reaches are reconstructed,
    // Intimidate's 15 m is the command table's.
    private sealed record MoveRule(MoveKind Kind, double Chance, string Mod, string? Defense = null, double Range = 0, double Radius = 0);

    private static readonly Dictionary<string, MoveRule> Moves = new()
    {
        ["intimidate1"] = new(MoveKind.Intimidate, 25, "intimidate", "intimidate_defense", Range: 15),
        ["intimidate2"] = new(MoveKind.Intimidate, 40, "intimidate", "intimidate_defense", Range: 15),
        ["warcry1"] = new(MoveKind.Intimidate, 25, "warcry", "intimidate_defense", Radius: 15),
        ["warcry2"] = new(MoveKind.Intimidate, 40, "warcry", "intimidate_defense", Radius: 20),
        ["taunt"] = new(MoveKind.Taunt, 50, "taunt", Range: 15)
    };

    // How long an intimidation lasts, in seconds (the effects' usual duration).
    private const double IntimidateDuration = 30;
    // No move is certain, nor hopeless. Reconstructed.
    private const double MinMoveChance = 5;
    private const double MaxMoveChance = 95;

    // Self buffs: Berserk and Center of Being -------------------------------------

    // Berserk: to hit, speed and damage up, defence down (p. 46 of the 2004
    // guide; states, p. 84). Its strength is the level's own plus the brawler's
    // berserk skill mod (Master Brawler +20); duration in seconds. The guide
    // gives no numbers: all reconstructed.
    private static readonly Dictionary<string, (double Strength, double Duration)> Berserk = new()
    {
        ["berserk1"] = (10, 20),
        ["berserk2"] = (20, 30)
    };
    // Per point of strength: to-hit gained, to-hit attackers gain against the
    // berserker, damage added (fraction) and attack time taken off (fraction).
    private const double BerserkToHit = 1;
    private const double BerserkDefensePenalty = 1;
    private const double BerserkDamage = 0.01;
    private const double BerserkSpeed = 0.01;

    // Center of Being: defence up while fighting bare-handed or with a melee
    // weapon. Its strength is the <group>_center_of_being_efficacy mod of the
    // weapon held, its duration the center_of_being_duration_<group> mod times
    // this many seconds. Not in the guide; the duration scale and the defence
    // per point are reconstructed.
    private static readonly Dictionary<WeaponGroup, string> CenterOfBeingGroups = new()
    {
        [Unarmed] = "unarmed",
        [OneHandMelee] = "onehandmelee",
        [TwoHandMelee] = "twohandmelee",
        [Polearm] = "polearm"
    };
    private const double CenterOfBeingSecondsPerPoint = 3;
    private const double CenterOfBeingDefense = 1;

    // Wounds and battle fatigue ----------------------------------------------------

    // A hit wounds with the weapon's wound chance (p. 389: "Wound%"); a wound
    // lowers the pool's maximum until healed (p. 86). The guide gives no wound
    // size: a tenth of the damage, at least 1. Reconstructed.
    private const double WoundFraction = 0.1;
    // The wound chance of a weapon without one, by group, in percent: bare
    // hands use the vibroknuckler's 8% (p. 390). Reconstructed.
    private static readonly Dictionary<WeaponGroup, double> DefaultWoundChance = new() { [Unarmed] = 8 };

    // Battle fatigue is gained through combat; it does not affect combat but
    // hampers the healing of wounds (p. 86). The guide gives no rate: each hit
    // taken adds FatiguePerHit (a quarter: four hits make 1, out of 1000)
    // times FatigueModifier. The server keeps the fractions. Reconstructed;
    // FatigueModifier is the knob for a server that wants it faster (2) or
    // slower (0.5), 0 turns it off.
    private const double FatiguePerHit = 0.25;
    private const double FatigueModifier = 1;

    // Every wound makes the wounded pool bleed ("All moves that cause Health,
    // Action, or Mind wounds also cause bleeding to the affected stat", p. 75).
    // Bleeding slowly drains the pool until it is cured or runs its course,
    // and can incapacitate (p. 85). The guide gives no amounts: every
    // BleedInterval seconds for BleedDuration seconds the pool loses
    // BleedFraction of the wound, at least 1. Reconstructed.
    private const double BleedFraction = 0.5;
    private const double BleedInterval = 5;
    private const double BleedDuration = 30;

    // Incapacitation ---------------------------------------------------------------

    // Three incaps within any 10 minutes (600 seconds) kill (p. 85).
    public override int IncapWindow => 600;
    private const int IncapDeath = 3;
    // How long each incap in the window lasts, in seconds; past the end of the
    // list the last entry repeats. The guide's picture of the incap timer
    // (p. 85) reads 52 s, so it is not a fixed 30 s; how it grows is
    // reconstructed: the first incap is short, the next one longer.
    private static readonly int[] IncapTimes = [30, 60];

    // Attack time ------------------------------------------------------------------

    // Each point of speed mod takes this fraction off the weapon's attack
    // time. Reconstructed.
    private const double SpeedPerPoint = 0.01;
    // No attack comes sooner than this, in seconds. Reconstructed.
    private const double MinDelay = 1.0;
    // Attack time for a weapon without one, in seconds.
    private const double DefaultSpeed = 2.0;

    // Scout harvesting ---------------------------------------------------------------

    // A corpse yields the creature table's quantity of the meat, hide or bone
    // picked (both guides' tables; mmoserverdb/reference/). Each point of the
    // scout's creature_harvesting skill mod adds HarvestPerPoint of it (Novice
    // Scout has 15); a harvest earns HarvestExperiencePerUnit scout XP per unit.
    // Neither is in the guides at hand: reconstructed.
    private const double HarvestPerPoint = 0.01;
    private const int HarvestExperiencePerUnit = 1;

    // Formulas -----------------------------------------------------------------------

    public override AttackResult Attack(CombatAttack attack)
    {
        double chance = HitChance(attack);
        double delay = Delay(attack);
        if (Roll() * 100 >= chance)
        {
            return new AttackResult { Chance = chance, Delay = delay };
        }
        int damage = Damage(attack, Roll());
        Pool pool = PoolHit(attack, Roll());
        var effects = Effects(attack);
        int wound = Wound(attack.Weapon, damage, Roll());
        return new AttackResult
        {
            Hit = true,
            Chance = chance,
            Delay = delay,
            Damage = damage,
            Pool = pool,
            Effects = effects,
            Wound = wound,
            Bleeding = wound <= 0 ? default : new Bleeding(Math.Max(1, (int)(wound * BleedFraction)), BleedInterval, BleedDuration),
            Fatigue = FatiguePerHit * FatigueModifier
        };
    }

    // The weapon's range data, with the group's defaults where it has none.
    public override (double Mid, double Max) Ranges(CombatWeapon weapon)
    {
        (double mid, double max) = DefaultRanges(weapon.Group);
        mid = weapon.MidRange > 0 ? weapon.MidRange : mid;
        max = weapon.MaxRange > 0 ? weapon.MaxRange : max;
        return (mid, Math.Max(mid, max));
    }

    public override bool InRange(CombatWeapon weapon, double distance) => distance <= Ranges(weapon).Max + RangeAllowance;

    // The weapon's accuracy modifier at a distance: from the point blank
    // modifier at 0 m to the ideal one at the ideal range, then to the max one
    // at the max range, in straight lines (p. 66). Beyond max range, the max
    // modifier.
    private double RangeMod(CombatWeapon weapon, double distance)
    {
        (double mid, double max) = Ranges(weapon);
        if (distance <= 0)
        {
            return weapon.ZeroMod;
        }
        if (distance <= mid)
        {
            return weapon.ZeroMod + (weapon.MidMod - weapon.ZeroMod) * distance / mid;
        }
        if (distance >= max || max <= mid)
        {
            return weapon.MaxMod;
        }
        return weapon.MidMod + (weapon.MaxMod - weapon.MidMod) * (distance - mid) / (max - mid);
    }

    // The attack's accuracy modifier: what the target window would show.
    private double Accuracy(CombatAttack attack)
    {
        (Combatant attacker, Combatant defender, CombatWeapon weapon) = (attack.Attacker, attack.Defender, attack.Weapon);
        bool ranged = IsRanged(weapon.Group);
        double total = RangeMod(weapon, Math.Max(attack.Distance - RangeAllowance, 0));
        total += attacker.SkillMod(AccuracyMods.GetValueOrDefault(weapon.Group, []));
        total += PostureBonus(attacker.Posture);
        total += PostureBonusAgainst(defender.Posture, ranged);
        total -= defender.SkillMod(ranged ? RangedDefenseMod : MeleeDefenseMod);
        // A special's to-hit modifier (the special moves table, pp. 76-83).
        total += attack.AccuracyBonus;
        total += defender.States.Sum(state => DefenderStateMods.GetValueOrDefault(state));
        total += attacker.Buff("berserk") * BerserkToHit;
        total += defender.Buff("berserk") * BerserkDefensePenalty;
        total -= defender.Buff("center_of_being") * CenterOfBeingDefense;
        return total;
    }

    // Chance to hit in percent. Lairs and debris do not dodge.
    private double HitChance(CombatAttack attack) => attack.Defender.Kind == CombatantKind.Object
        ? MaxToHit
        : Math.Clamp((attack.Attacker.ToHit ?? BaseToHit) + Accuracy(attack) * ToHitPerPoint, MinToHit, MaxToHit);

    // Damage multiplier from the weapon's and the armour's ratings (p. 388).
    private static double ArmorRatingFactor(int pierce, int armor) => pierce >= armor
        ? Math.Pow(1 + ArmorPierceBonus, pierce - armor)
        : Math.Pow(1 - ArmorPiercePenalty, armor - pierce);

    // The part of the damage the defender's armour lets through: its
    // effectiveness for the damage type, in percent (pp. 394-395).
    private static double ArmorPassThrough(Combatant defender, string damageType) =>
        1 - Math.Clamp(defender.Armor.GetValueOrDefault(damageType), 0, 100) / 100;

    // Damage of a hit; the roll picks it within the weapon's range.
    private static int Damage(CombatAttack attack, double roll)
    {
        CombatWeapon weapon = attack.Weapon;
        double damage = weapon.MinDamage + (Math.Max(weapon.MaxDamage, weapon.MinDamage) - weapon.MinDamage) * roll;
        damage *= attack.DamageMultiplier;
        damage *= 1 + attack.Attacker.Buff("berserk") * BerserkDamage;
        damage *= ArmorRatingFactor(weapon.ArmorPiercing, attack.Defender.ArmorRating);
        damage *= ArmorPassThrough(attack.Defender, weapon.DamageType);
        return Math.Max(1, (int)Math.Floor(damage + 0.5));
    }

    // The pool a hit lands on.
    private static Pool PoolHit(CombatAttack attack, double roll)
    {
        if (attack.Pool is { } named)
        {
            return named;
        }
        double pick = roll * PoolWeights.Sum(p => p.Weight);
        foreach ((Pool pool, double weight) in PoolWeights)
        {
            if (pick < weight)
            {
                return pool;
            }
            pick -= weight;
        }
        return PoolWeights[^1].Pool;
    }

    // Seconds until the attacker's next attack: the weapon's attack speed, less
    // its speed mods, times the command's delay multiplier.
    private static double Delay(CombatAttack attack)
    {
        CombatWeapon weapon = attack.Weapon;
        double speed = weapon.Speed > 0 ? weapon.Speed : DefaultSpeed;
        speed *= 1 - attack.Attacker.SkillMod(SpeedMods.GetValueOrDefault(weapon.Group, [])) * SpeedPerPoint;
        speed *= attack.DelayMultiplier;
        speed *= 1 - attack.Attacker.Buff("berserk") * BerserkSpeed;
        return Math.Max(speed, MinDelay);
    }

    // What the server tells the client about the weapon (WeaponRanges, object
    // controller 0x140), for the accuracy the target window shows. The wiki
    // gives the message as five INTs without names; worked out against the
    // target window (docs/COMBAT.md): the ideal and max range in metres
    // (floats), then the point blank, ideal and max modifiers (integers).
    public override IReadOnlyList<RangeField>? ClientRanges(CombatWeapon weapon)
    {
        (double mid, double max) = Ranges(weapon);
        return
        [
            RangeField.Float(mid), RangeField.Float(max),
            RangeField.Int(weapon.ZeroMod), RangeField.Int(weapon.MidMod), RangeField.Int(weapon.MaxMod)
        ];
    }

    // What a special costs: its cost modifiers x the weapon's attack costs
    // (p. 389). Default attacks cost nothing.
    public override (int Health, int Action, int Mind) Costs(CombatAttack attack)
    {
        if (!attack.Special)
        {
            return (0, 0, 0);
        }
        CombatWeapon weapon = attack.Weapon;
        (double health, double action, double mind) = (weapon.HealthCost, weapon.ActionCost, weapon.MindCost);
        if (health == 0 && action == 0 && mind == 0)
        {
            (health, action, mind) = DefaultAttackCosts.GetValueOrDefault(weapon.Group);
        }
        static int Cost(double cost, double multiplier) => (int)Math.Floor(cost * multiplier + 0.5);
        return (Cost(health, attack.HealthCostMultiplier), Cost(action, attack.ActionCostMultiplier), Cost(mind, attack.MindCostMultiplier));
    }

    // The effects a hit applies.
    private static List<(CombatEffect, double)> Effects(CombatAttack attack)
    {
        List<(CombatEffect, double)> landed = [];
        foreach ((CombatEffect effect, string defense) in EffectOrder)
        {
            if (!attack.Effects.TryGetValue(effect, out EffectChance chance) || chance.Chance <= 0)
            {
                continue;
            }
            if (Roll() * 100 < Math.Clamp(chance.Chance - attack.Defender.SkillMod(defense) * EffectDefensePerPoint, 0, 100))
            {
                double usual = effect is Knockdown or PostureDown or PostureUp ? PostureEffectDuration : DefaultEffectDuration;
                landed.Add((effect, chance.Duration > 0 ? chance.Duration : usual));
            }
        }
        return landed;
    }

    // The wound a hit for this much damage leaves.
    private static int Wound(CombatWeapon weapon, int damage, double roll)
    {
        double chance = weapon.WoundChance > 0 ? weapon.WoundChance : DefaultWoundChance.GetValueOrDefault(weapon.Group);
        return damage <= 0 || roll * 100 >= chance ? 0 : Math.Max(1, (int)(damage * WoundFraction));
    }

    public override MoveReach? ReachOf(string move) =>
        Moves.TryGetValue(move, out MoveRule? rule) ? new MoveReach(rule.Kind, rule.Range, rule.Radius) : null;

    // Whether a brawler move lands on the defender, its chance and how long its
    // state lasts. The command table's chance replaces the move's own.
    public override MoveResult Move(string move, CombatAttack attack, double baseChance)
    {
        double roll = Roll();
        if (!Moves.TryGetValue(move, out MoveRule? rule))
        {
            return default;
        }
        double chance = baseChance > 0 ? baseChance : rule.Chance;
        chance += attack.Attacker.SkillMod(rule.Mod);
        chance -= rule.Defense != null ? attack.Defender.SkillMod(rule.Defense) : 0;
        chance = Math.Clamp(chance, MinMoveChance, MaxMoveChance);
        return new MoveResult(roll * 100 < chance, chance, rule.Kind == MoveKind.Intimidate ? IntimidateDuration : 0);
    }

    // A self buff for the attacker holding the weapon, or why not: Center of
    // Being needs bare hands or a melee weapon ("melee"), and skill mods for
    // it ("skill").
    public override BuffResult SelfBuff(string name, CombatAttack attack)
    {
        Combatant attacker = attack.Attacker;
        if (Berserk.TryGetValue(name, out var berserk))
        {
            return new BuffResult("berserk", berserk.Strength + attacker.SkillMod("berserk"), berserk.Duration);
        }
        if (name != "centerofbeing")
        {
            return BuffResult.No("unknown");
        }
        if (!CenterOfBeingGroups.TryGetValue(attack.Weapon.Group, out string? group))
        {
            return BuffResult.No("melee");
        }
        double efficacy = attacker.SkillMod($"{group}_center_of_being_efficacy");
        double duration = attacker.SkillMod($"center_of_being_duration_{group}") * CenterOfBeingSecondsPerPoint;
        return efficacy <= 0 || duration <= 0
            ? BuffResult.No("skill")
            : new BuffResult("center_of_being", efficacy, duration);
    }

    public override (bool Dies, int Seconds) Incap(int count) => count >= IncapDeath
        ? (true, 0)
        : (false, IncapTimes[Math.Clamp(count, 1, IncapTimes.Length) - 1]);

    // How many units a harvest of a table quantity gives, and the scout XP.
    public override (int Amount, int Experience) Harvest(int quantity, int skill)
    {
        if (quantity <= 0)
        {
            return (0, 0);
        }
        int amount = Math.Max(1, (int)Math.Floor(quantity * (1 + skill * HarvestPerPoint)));
        return (amount, amount * HarvestExperiencePerUnit);
    }
}
