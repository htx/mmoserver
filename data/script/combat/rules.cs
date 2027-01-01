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
/// (2003), ch. 5 and the weapons appendix, has the rules in words and the
/// weapon and armour figures. The numbers behind them are from the swganh
/// wiki, by page and revision (oldid): Accuracy 51666, Unarmed Toughness 16839
/// (the order of the damage steps), Unarmed Damage 16735, Hit Locations 51902,
/// Attack Speed 53400, Stats 74805, Kneel 51148, Knockdown 51630, State
/// Defenses 51629, Stun 51599, Blind 51601, Dizzy 78568, Intimidate 1 51176 and
/// 2 51037, Delayed 51597, Secondary Defenses 51663, Center of Being 79146; Aim,
/// Take Cover, Prone and Ranged Defense, read 23 December 2026; Bleeds, Fire Dots, Wounds,
/// Battle Fatigue and Incapacitation, read 24 December 2026. Players collected
/// them from the live game; few say for which publish. Numbers marked
/// "reconstructed" are ours, chosen to fit the rules, and are the ones to tune.
///
/// combat_rules_unittest.cc checks them against the guide: a server that
/// changes them on purpose will see it fail.
/// </remarks>
public sealed class Rules : CombatRules
{
    // Accuracy -------------------------------------------------------------------

    // The chance to hit, in percent (wiki, Accuracy):
    //   66 + (skill + aiming + weapon at this range - defence - target's posture
    //      - its cover) / 2 + attacker's posture + the special's bonus + states
    // A creature's own to-hit takes the place of the 66 (reconstructed).
    private const double BaseToHit = 66;
    private const double ToHitPerPoint = 0.5;
    // Bounds on the chance to hit. Reconstructed.
    private const double MinToHit = 5;
    private const double MaxToHit = 95;
    // Skills give at most this much ranged or melee defence (wiki, Accuracy).
    private const double MaxDefense = 125;

    // Postures (p. 73; sizes: wiki, Accuracy). The attacker's counts in full,
    // the target's half, as a defence: against a kneeling or prone target
    // ranged attackers have a penalty, melee attackers a bonus. On the ground
    // after a knockdown is as prone (wiki, Knockdown: "probably").
    private const double RunningPenalty = 25;
    private const double RunningDefense = 25;

    private static double PostureBonus(Combatant attacker) => attacker.Posture switch
    {
        _ when Runs(attacker) => -RunningPenalty,
        Posture.Kneeling => 15,
        Posture.Prone => 30,
        _ => 0
    };

    private static double PostureDefense(Combatant defender, bool ranged) => defender.Posture switch
    {
        _ when Runs(defender) => RunningDefense,
        Posture.Kneeling => ranged ? 5 : -5,
        Posture.Prone or Posture.KnockedDown => ranged ? 25 : -25,
        _ => 0
    };

    // Faster than this is running, in metres a second: people walk at 1.5 and
    // run at 5.4 on level ground (the client's creature templates), slower
    // uphill. Reconstructed.
    private const double RunningSpeed = 2.5;

    // Only who stands can run: the speed is the last the client told, which may
    // be from before it knelt or fell.
    private static bool Runs(Combatant who) => who.Posture == Posture.Standing && who.Speed > RunningSpeed;

    // Against ranged attacks on someone in cover (wiki, Accuracy: -58 "to chance
    // to be hit by ranged"); halved as the postures are, where the formula with
    // the cover in it has it (wiki, Ranged Defense).
    private const double CoverDefense = 58;

    // A prone attacker can't shoot at point blank range (p. 73), counted from
    // body to body in metres. Reconstructed.
    private const double PointBlank = 3;

    // The skill mods for accuracy, speed, damage and toughness begin with the
    // weapon's kind, as in skills_skillmods (Novice Marksman: +10
    // pistol_accuracy, +5 pistol_speed; p. 145). Heavy weapons and lightsabers
    // have a skill for each kind (CombatWeapon.Skill).
    private static readonly Dictionary<WeaponGroup, string> GroupSkills = new()
    {
        [Pistol] = "pistol",
        [Carbine] = "carbine",
        [Rifle] = "rifle",
        [Flamethrower] = "heavy_flame_thrower",
        [Thrown] = "thrown",
        [Unarmed] = "unarmed",
        [OneHandMelee] = "onehandmelee",
        [TwoHandMelee] = "twohandmelee",
        [Polearm] = "polearm"
    };

    private static string SkillOf(WeaponGroup group, string skill) => skill != "" ? skill : GroupSkills.GetValueOrDefault(group, "");

    private static bool IsRanged(WeaponGroup group) => group is Pistol or Carbine or Rifle or Launcher or Flamethrower or Thrown;

    // A weapon without range data (items made before the weapon data was
    // added) gets these, from the guide's typical weapon of the group
    // (pp. 390-393): the CDEF pistol, carbine and rifle, a grenade, a melee weapon.
    private static (double Mid, double Max) DefaultRanges(WeaponGroup group) => group switch
    {
        Pistol => (15, 64),
        Carbine => (30, 64),
        Rifle => (50, 64),
        Launcher => (50, 64),
        Flamethrower => (10, 20),
        Thrown => (20, 32),
        _ => (3, 5)
    };

    // Distances are measured between centres; the client measures about this
    // much less, for the bodies (target window, docs/COMBAT.md: the CDEF's
    // range curve shows 2 m further out, and the target stays in range 2 m
    // past the max range). Ranges and range modifiers use the same, so the
    // chance rolled matches the one shown.
    private const double RangeAllowance = 2;

    // Block, dodge and counterattack -----------------------------------------------

    // An attack that hits may still be blocked, dodged or countered, which of them is
    // up to the weapon the defender holds (wiki, Secondary Defenses). Bare hands have a
    // skill of their own, Defensive Acuity, for any of the three.
    private const string BareHandsDefense = "unarmed_passive_defense";
    private static readonly Dictionary<WeaponGroup, (Defense Defense, string Mod)> Defenses = new()
    {
        [Pistol] = (Defense.Dodge, "dodge"),
        [OneHandMelee] = (Defense.Dodge, "dodge"),
        [Rifle] = (Defense.Block, "block"),
        [Polearm] = (Defense.Block, "block"),
        [Carbine] = (Defense.Counterattack, "counterattack"),
        [TwoHandMelee] = (Defense.Counterattack, "counterattack"),
        [Unarmed] = (Defense.None, BareHandsDefense)
    };
    // One as often as the other: reconstructed.
    private static readonly Defense[] BareHandsDefenses = [Defense.Block, Defense.Dodge, Defense.Counterattack];

    // Percent for each point of the skill, and of Center of Being on top: a Master
    // Fencer's 105 dodge 22%, with its 115 of Center of Being 46% (wiki, Center of
    // Being). The skill counts up to this (wiki, Secondary Defenses).
    private const double DefensePerPoint = 0.21;
    private const double MaxSecondaryDefense = 125;
    // A block keeps this much of the damage out; a dodge and a counterattack keep out
    // all ("PvP guide" in the wiki's Secondary Defenses 1 (Source), 51388), and none of
    // them the states or the bleeding (wiki, Secondary Defenses).
    private const double BlockedDamage = 0.5;

    // Damage ---------------------------------------------------------------------

    // In this order (wiki, Unarmed Toughness): the weapon's range and the
    // unarmed damage mod; mitigation brings the top of the range down; the roll
    // times the factors; the defender's toughness; the armour.

    // The damage of a weapon without any: bare hands 10-20 (wiki, Unarmed
    // Damage); others (items without weapon data) reconstructed.
    private static (double Min, double Max) DefaultDamage(WeaponGroup group) => group == Unarmed ? (10, 20) : (50, 100);

    // Every player's attack does this much more, no creature's: the wiki's
    // "hidden modifier for the profession", the same for the three professions
    // in its examples. For all of them: reconstructed.
    private const double PlayerDamage = 1.5;
    // What is left with a weapon the player hasn't learned to use: "a massive damage
    // penalty (probably 99%)" (wiki, Weapon Certifications).
    private const double UncertifiedDamage = 0.01;
    // Between players: "constant, currently 75%" less.
    private const double PlayerVersusPlayer = 0.25;
    // Melee attacks on a kneeling target, or one on the ground (wiki, Kneel
    // and Knockdown).
    private const double KneelingDamage = 1.25;
    private const double DownDamage = 1.5;
    // Each level of damage mitigation takes this off the range between the
    // weapon's least and most damage.
    private const double MitigationPerLevel = 0.2;

    // Armour rating (p. 388): a weapon rated above the armour does 25% more
    // damage per level, below it 50% less per level (100 becomes 156 for two
    // levels above, 25 for two below). The ratings only count against armour
    // that protects from the damage type (wiki, Unarmed Toughness), and worn
    // armour only on the part of the body it covers.
    private const double ArmorPierceBonus = 0.25;
    private const double ArmorPiercePenalty = 0.5;

    // Where an attack lands, in percent, and the pool that part of the body
    // belongs to (wiki, Hit Locations): 55.3% health, 32.1% action, 12.6% mind.
    private static readonly (BodyPart Part, Pool Pool, double Weight)[] HitLocations =
    [
        (BodyPart.Chest, Pool.Health, 19.0),
        (BodyPart.LeftBicep, Pool.Health, 3.8),
        (BodyPart.RightBicep, Pool.Health, 4.7),
        (BodyPart.LeftBracer, Pool.Health, 8.5),
        (BodyPart.RightBracer, Pool.Health, 8.7),
        (BodyPart.Hands, Pool.Health, 10.6),
        (BodyPart.Feet, Pool.Action, 16.1),
        (BodyPart.Legs, Pool.Action, 16.0),
        (BodyPart.Head, Pool.Mind, 12.6)
    ];

    // A special aimed at a pool always lands here: "headhits always hit's the head,
    // body hit's the chest and leg hits some reason hit's the boots" ("Swordman PvP
    // guide", Noc-turnal, 8 July 2004).
    private static BodyPart AimedPart(Pool pool) => pool switch
    {
        Pool.Health => BodyPart.Chest,
        Pool.Action => BodyPart.Feet,
        _ => BodyPart.Head
    };

    // Its pool takes most of the damage, and each of the other two this share of it
    // (wiki, Hit Locations: 80, 10 and 10%).
    private const double OtherPoolsShare = 0.1;

    // The most parts of the body one attack can hit.
    private const int MaxParts = 3;

    // States ---------------------------------------------------------------------

    // The blinded miss more, the stunned are hit more; in full, not halved like
    // the skills. The wiki has both as unconfirmed (Accuracy, Blind).
    private const double BlindedToHit = 50;
    private const double StunnedToBeHit = 50;
    // What the stunned and the intimidated do less in damage (wiki, Stun and
    // Intimidate 1).
    private const double StunnedDamageLoss = 0.1;
    private const double IntimidatedDamageLoss = 2.0 / 3;
    // What is left of an intimidated defender's melee, ranged and state defences
    // (wiki, Intimidate 1).
    private const double IntimidatedDefense = 0.5;

    // Whether someone dizzy who changes posture falls, in percent. No source has
    // the chance. Reconstructed.
    private const double DizzyFallChance = 60;

    // "Added 30 second posture change/knockdown timer" (the notes of 4 September
    // 2003); delays have one too (wiki, Delayed).
    public override double EffectRest => 30;

    private static bool Is(Combatant who, string state) => who.States.Contains(state);

    private static double DefenseLeft(Combatant defender) => Is(defender, "intimidated") ? IntimidatedDefense : 1;

    // Specials -------------------------------------------------------------------

    // A state has to get past the defence against it first, 1% a point and at
    // most this much, and then to take hold, by the attack's own chance (wiki,
    // State Defenses). Higher levels resist more, but nobody says how much: not
    // done.
    private const double MaxStateDefense = 95;

    // The effects a hit can have, in the order they are tried in (the posture
    // changes first), and the defence against each; there is none against delays
    // (wiki, Delayed).
    private static readonly (CombatEffect Effect, string Defense)[] EffectOrder =
    [
        (Knockdown, "knockdown_defense"),
        (PostureDown, "posture_change_down_defense"),
        (PostureUp, "posture_change_up_defense"),
        (Stun, "stun_defense"),
        (Dizzy, "dizzy_defense"),
        (Blind, "blind_defense"),
        (Intimidate, "intimidate_defense"),
        (Strafe, ""),
        (CombatEffect.Delay, "")
    ];

    // An effect the table gives no duration for lasts this long, in seconds:
    // the table's usual duration.
    private const double DefaultEffectDuration = 30;
    // How long a knockdown holds up the attacks and specials of a player, and
    // keeps a creature on the ground, in seconds (wiki, Knockdown; the notes of
    // 4 September 2003). Players get up themselves. The same for a creature brought
    // down a posture: reconstructed.
    private const double PostureEffectDuration = 5;
    // Panic Shot's and Strafe Shot's delay (wiki, Delayed).
    private const double DelayDuration = 10;

    // What a special costs with a weapon that has no attack costs: bare hands
    // (the server's default weapon has no attributes). The guide's only
    // unarmed weapon, the vibroknuckler (p. 390), stands in. Reconstructed.
    private static readonly Dictionary<WeaponGroup, (double Health, double Action, double Mind)> DefaultAttackCosts = new()
    {
        [Unarmed] = (15, 25, 15)
    };

    // Strength, Quickness and Focus make the health, action and mind costs
    // smaller: by the stat's share of this (wiki, Stats).
    private const double FreeSpecialsStat = 1400;

    // Brawler moves: Intimidate, Warcry, Taunt -------------------------------------

    // Each move: what it does, its chance in percent (Intimidate's is the
    // command table's intimidate_chance, 25 and 40), the attacker's skill mod
    // that adds to it and the defence against it, its reach (range to the target,
    // or radius around the attacker for Warcry, which holds up every enemy
    // around) and how many seconds it lasts. The guide describes none of the
    // three moves. The durations are the wiki's (Intimidate 1 and 2, Delayed),
    // Intimidate's 15 m the command table's; Warcry's and Taunt's chances and
    // reaches are reconstructed.
    private sealed record MoveRule(MoveKind Kind, double Chance, string Mod, string Defense = "", double Range = 0, double Radius = 0, double Duration = 0);

    private static readonly Dictionary<string, MoveRule> Moves = new()
    {
        ["intimidate1"] = new(MoveKind.Intimidate, 25, "intimidate", "intimidate_defense", Range: 15, Duration: 30),
        ["intimidate2"] = new(MoveKind.Intimidate, 40, "intimidate", "intimidate_defense", Range: 15, Duration: 120),
        ["warcry1"] = new(MoveKind.Delay, 25, "warcry", Radius: 15, Duration: 10),
        ["warcry2"] = new(MoveKind.Delay, 40, "warcry", Radius: 20, Duration: 20),
        ["taunt"] = new(MoveKind.Taunt, 50, "taunt", Range: 15),
        // A ranger's Rescue: 15 and his skill, 10 to 50 (the wiki's proposal: Rescue, oldid 61217).
        // As far as he might be from a friend he covers with a rifle: reconstructed.
        ["rescue"] = new(MoveKind.Taunt, 15, "rescue", Range: 32),
        // The Wookiees' roar, for now only from what they drink for it (docs/FOOD.md): all
        // around instead of "a cone (frontal area)" (the client), 15 m as Intimidate, whose
        // time it has. Reconstructed.
        ["wookieeroar"] = new(MoveKind.Intimidate, 25, "", "intimidate_defense", Radius: 15, Duration: 30)
    };

    // No move is certain, nor hopeless. Reconstructed.
    private const double MinMoveChance = 5;
    private const double MaxMoveChance = 95;

    // Creatures' special attacks ---------------------------------------------------

    // This share of a creature's attacks, in percent, is one of its special attacks
    // (up to two, spec_atk_1 and spec_atk_2 in the creature data, from both
    // guides' creature tables). It hits and hurts as its plain attack does; if it
    // hits, the effect has to get past the defence and then takes hold with this
    // chance. The guides name the attacks and the client has their texts ("Stunning
    // Strike"), nobody how often they come nor their chance and time. Reconstructed.
    private const double SpecialShare = 20;
    private const double SpecialChance = 50;
    private const double SpecialDuration = 30;

    // The names in the creature data and what they do. A creature doesn't use an attack
    // that isn't in here, nor in CreaturePoisons.
    private static readonly Dictionary<string, CombatEffect> CreatureSpecials = new(StringComparer.OrdinalIgnoreCase)
    {
        ["Stun Attack"] = Stun,
        ["Dizzy Attack"] = Dizzy,
        ["Blind Attack"] = Blind,
        ["Intimidation Attack"] = Intimidate,
        ["Knockdown Attack"] = Knockdown,
        ["Posture Down Attack"] = PostureDown
    };

    // Creatures' poisons and diseases: "60 damage per 20 second tick over a 2 minute period", 90
    // and 110 (wiki, Mild, Medium and Strong Poison), "1 damage per 40 second tick", 2 and 3 (Mild, Medium
    // and Strong Disease). Poison goes at the health, "All creature Poison with the exception of poison
    // spray target the health ham pool only" (wiki, Poison; the pages of the attacks say any of the
    // three), a disease where the attack hits ("the same HAM pool targeting frequency mechanics that
    // combat uses": Diseases). Whether it takes hold is only a matter of the potency (medicine rules, LastingChance).
    // The potencies and the one, two and three hours are the wiki's own proposals.
    // Several creatures' poisons add up, one from each (wiki, Poison; Common/LastingRules.h). It says so of the
    // diseases, too; but one from every creature killed in an hour would leave a beginner no health:
    // our own choice.
    private static readonly LastingAttack MildPoison = new(LastingKind.Poison, Pool.Health, 60, 120, 20, 50, AddsUp: true);
    private static readonly LastingAttack MediumPoison = new(LastingKind.Poison, Pool.Health, 90, 120, 20, 100, AddsUp: true);
    private static readonly LastingAttack StrongPoison = new(LastingKind.Poison, Pool.Health, 110, 120, 20, 150, AddsUp: true);
    private static readonly LastingAttack MildDisease = new(LastingKind.Disease, null, 1, 3600, 40, 50, AddsUp: false);
    private static readonly LastingAttack MediumDisease = new(LastingKind.Disease, null, 2, 7200, 40, 100, AddsUp: false);
    private static readonly LastingAttack StrongDisease = new(LastingKind.Disease, null, 3, 10800, 40, 150, AddsUp: false);

    private static readonly Dictionary<string, LastingAttack> CreaturePoisons = new(StringComparer.OrdinalIgnoreCase)
    {
        ["Mild Poison Attack"] = MildPoison,
        ["Mild Poison"] = MildPoison,
        ["Medium Poison"] = MediumPoison,
        ["Strong Poison"] = StrongPoison,
        ["Mild Disease Attack"] = MildDisease,
        ["Mild Disease"] = MildDisease,
        // no creature here has these two
        ["Medium Disease"] = MediumDisease,
        ["Strong Disease"] = StrongDisease
    };

    // Self buffs: Berserk and Center of Being -------------------------------------

    // Berserk: to hit, speed and damage up, defence down (p. 46 of the 2004
    // guide; states, p. 84). Its strength is the level's own plus the brawler's
    // berserk skill mod (Master Brawler +20); duration in seconds. The guide
    // gives no numbers: all reconstructed but the damage.
    private static readonly Dictionary<string, (double Strength, double Duration)> Berserk = new()
    {
        ["berserk1"] = (10, 20),
        ["berserk2"] = (20, 30)
    };
    // Per point of strength: to-hit gained, to-hit attackers gain against the
    // berserker, and attack time taken off (fraction).
    private const double BerserkToHit = 1;
    private const double BerserkDefensePenalty = 1;
    private const double BerserkSpeed = 0.01;
    // Added to the least and the most of a melee weapon, or of bare hands, whatever the strength: "Changed berserk to be a 75 point
    // damage increase instead of double base damage" (patch notes, 13 August 2003; what it counts for: wiki, Berserk 1, Unarmed Damage).
    private const double BerserkDamage = 75;

    // Center of Being: more blocks, dodges and counterattacks while fighting
    // bare-handed or with a melee weapon (wiki, Center of Being). Its strength is the
    // <group>_center_of_being_efficacy mod of the weapon held, its duration the
    // center_of_being_duration_<group> mod times this many seconds.
    private static readonly Dictionary<WeaponGroup, string> CenterOfBeingGroups = new()
    {
        [Unarmed] = "unarmed",
        [OneHandMelee] = "onehandmelee",
        [TwoHandMelee] = "twohandmelee",
        [Polearm] = "polearm"
    };
    private const double CenterOfBeingSecondsPerPoint = 1;

    // Marksman moves: Aim, Take Cover, tumbles --------------------------------------

    // Aiming takes the time of an attack with the weapon held, and adds the general
    // aiming mod and the weapon's own to the next ranged attack, up to three times
    // over (wiki, Aim and Accuracy). How long an aim that isn't used lasts, in
    // seconds: reconstructed.
    private const int MaxAims = 3;
    private const double AimDuration = 30;

    // Taking cover, in percent: "about 98% of the time at master" (a reader of the
    // "Rifleman FAQ v1.93", 8 July 2004), whose take_cover mod is 80. The chance
    // without the mod and what a point adds: reconstructed.
    private const double CoverChance = 50;
    private const double CoverChancePerPoint = 0.6;
    private const double MaxCoverChance = 98;

    // Who tumbles is harder to hit for a moment, by blows too ("Increases defense
    // modifiers": a developer's answer, wiki, Aim 2 (Source)). Counts half, as all
    // defence. The size and the seconds (the zone looks once a second, so it can be
    // one more): reconstructed.
    private const double TumblingDefense = 50;
    private const double TumblingDuration = 2;

    // Wounds and battle fatigue ----------------------------------------------------

    // A hit wounds with the weapon's wound chance (p. 389: "Wound%"), any with at least
    // 5% ("one guess": wiki, Wounds), and a wound lowers the pool's maximum until it is
    // healed (p. 86). It nearly always leaves three of a single point, each in any of the
    // three pools and each with a point of battle fatigue, as in the combat logs of the
    // wiki's pages Wounds and Battle Fatigue. They have a few larger ones too (3 and 4
    // points), which nobody could explain: not done.
    private const double MinWoundChance = 5;
    private const int WoundsPerHit = 3;
    private const int WoundPoints = 1;
    // The wound chance of a weapon without one, by group, in percent: bare
    // hands use the vibroknuckler's 8% (p. 390). Reconstructed.
    private static readonly Dictionary<WeaponGroup, double> DefaultWoundChance = new() { [Unarmed] = 8 };

    // Battle fatigue doesn't affect the fight but hampers the healing of wounds (p. 86).
    // FatigueModifier is the knob for a server that wants it faster (2) or slower (0.5),
    // 0 turns it off.
    private const double FatiguePerWound = 1;
    private const double FatigueModifier = 1;

    // Bleeding and fire --------------------------------------------------------------

    // What a special makes of its hit is in the command table: how much of it each tick
    // does and for how long (migration 157, with the sources). Bleeding ticks every 20
    // seconds, fire every 10 (wiki, Bleeds and Fire Dots; "Mindshots 101" by
    // WayneInAustin, for Bounty Hunters' fire "Bounty Hunter 9 (Source)"). The medicine rules
    // have the same for what bleeds and burns by itself.
    internal const double BleedInterval = 20;
    internal const double FireInterval = 10;

    // "Players have at least a 5% chance to resist any dot no matter what" (wiki, Dot
    // Application Chance). Clothes and food have rolls of their own (Lasting, Resists).
    private const double LastingChance = 95;

    // Any other hit now and then starts a bleeding of one point a tick, more often with a
    // weapon that wounds easily: "thought to be around 5%", "a wound chance mod of 100%
    // would make the base chance at 10%", "probably lasts 120 seconds" (wiki, Bleeds).
    // Players knew it of Head Shot 3 and Conceal Shot. The wiki has it for players'
    // attacks; creatures' as well: reconstructed.
    private const double OrdinaryBleedChance = 5;
    private const int OrdinaryBleed = 1;
    private const double OrdinaryBleedDuration = 120;

    // Bleeding also wounds one of the pool's other two stats with every tick (wiki, Bleeds
    // and Wounds; the client: "can wreak havoc with a target's Health pool drain and
    // regeneration rates"). How much is the wiki's own proposal: all of them together a
    // fifth of one tick, and at least 1 each time.
    internal const double BleedWounds = 0.2;

    // Fire wounds its pool: each tick 2% of the hit, and 1% more of that for each point of
    // battle fatigue the target has ("All you want to know about Commando specials",
    // Zhorx, August 2004; the second part is "my guess" there). The battle fatigue it leaves,
    // 7.5% of the tick, the wiki took over from the diseases (Fire Dots).
    internal const double FireWounds = 0.02;
    internal const double FireWoundsGrow = 1;
    internal const double FireFatigue = 0.075;

    // Incapacitation ---------------------------------------------------------------

    // Three incaps within any 10 minutes (600 seconds) kill (p. 85).
    public override int IncapWindow => 600;
    private const int IncapDeath = 3;
    // It lasts as long as the pool needs to regenerate from what the hit took too much back
    // to 1 ("appears to be": wiki, Incapacitation), but "no incap goes over 99 or so
    // seconds" (TheNymon, "Padawan survival guide", 2004), and half of that since the notes
    // of 10 February 2005 ("Decreased Incapacitation Time by 50%"). That the halving came
    // after the limit, and the least there is: reconstructed ("you get up with a couple of
    // seconds", wiki, Incapacitation 4 (Source)). Pools regenerate faster here than the wiki
    // says (Stats: six tenths of it, standing); the time on the ground goes by the wiki's.
    private const double LongestRecovery = 99;
    private const double IncapShare = 0.5;
    private const int ShortestIncap = 5;
    private const double WikisRegeneration = 0.6;

    // Cloning ----------------------------------------------------------------------

    // Without stored clone data 100 wounds of health, action and mind each and 100 battle
    // fatigue (wiki, Cloning).
    private const int CloneWounds = 100;
    private const int CloneFatigue = 100;
    // Things lose 5% of their whole condition, insured ones 1%, and none if insured in a
    // "faction death" (the client's kb_begin_d:insurance; notes of 13 November 2003), which
    // leaves them insured, too (kb_combat_d:insurance; notes of 11 February 2004).
    private const double CloneWear = 5;
    private const double InsuredWear = 1;

    // Attack time ------------------------------------------------------------------

    // Each point of speed mod takes this fraction off the weapon's attack
    // time, and no attack comes sooner than MinDelay seconds (wiki, Attack
    // Speed).
    private const double SpeedPerPoint = 0.01;
    private const double MinDelay = 1.0;
    // Attack time for a weapon without one, in seconds: bare hands 4 (wiki,
    // Unarmed Damage), others reconstructed.
    private static double DefaultSpeed(WeaponGroup group) => group == Unarmed ? 4.0 : 2.0;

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
        double before = Damage(attack, Roll());
        bool deflected = Deflects(attack);
        Defense defense = deflected ? Defense.Block : DefenseOf(attack.Defender);
        before *= defense == Defense.Block ? 1 - BlockedDamage : 1;
        double mitigated = before * Percent(attack.Defender.Buff("mitigate_damage_eff"));
        before -= mitigated;
        (int damage, List<BodyHit> bodyHits, Pool pool) = BodyHits(attack, before);
        var (effects, resisted) = Effects(attack);
        // "Weapon DoT effects now only work if you are certified to use the weapon" (the
        // notes of 11 February 2004); wounds as well: reconstructed.
        List<(Pool, int)> wounds = attack.Weapon.Certified ? Wounds(attack.Weapon) : [];
        var (lasting, lastingResisted) = attack.Weapon.Certified ? Lasting(attack, damage, before, pool) : ([], false);
        AttackResult result = new()
        {
            Hit = true,
            Defense = defense,
            Chance = chance,
            Delay = delay,
            Damage = damage,
            Mitigated = Rounded(mitigated),
            Pool = pool,
            BodyHits = bodyHits,
            Effects = effects,
            Resisted = resisted,
            Wounds = wounds,
            Fatigue = FatiguePerWound * FatigueModifier,
            Lasting = lasting,
            LastingResisted = lastingResisted
        };
        // Neither damage nor wounds, but the effects, the bleeding and the fire.
        return deflected || defense is Defense.Dodge or Defense.Counterattack
            ? result with { Averted = Math.Max(1, Rounded(before)), Damage = 0, Mitigated = 0, BodyHits = [], Wounds = [] }
            : result;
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

    public override bool TooClose(CombatAttack attack) =>
        attack.Attacker.Posture == Posture.Prone && IsRanged(attack.Weapon.Group) && attack.Distance - RangeAllowance < PointBlank;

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

    // What the attacker's skill adds with this weapon, the mods for running, for
    // standing still (Pistoleer, Carbineer, Rifleman) and for aiming included.
    private static double AccuracySkill(Combatant attacker, CombatWeapon weapon)
    {
        string skill = SkillOf(weapon.Group, weapon.Skill);
        double total = attacker.SkillMod($"{skill}_accuracy");
        total += attacker.SkillMod(IsRanged(weapon.Group) ? "ranged_accuracy" : "melee_accuracy");
        if (Runs(attacker))
        {
            total += attacker.SkillMod($"{skill}_hit_while_moving");
        }
        else if (attacker.Speed <= 0 && attacker.Posture == Posture.Standing)
        {
            total += attacker.SkillMod($"{skill}_accuracy_while_standing");
        }
        if (IsRanged(weapon.Group))
        {
            total += Math.Clamp(attacker.Buff("aiming"), 0, MaxAims) * (attacker.SkillMod("aim") + attacker.SkillMod($"{skill}_aim"));
        }
        return total;
    }

    // A skill mod counts up to a limit, but what somebody has eaten for it goes beyond.
    private static double Capped(Combatant who, string mod, double most) =>
        Math.Min(who.SkillMod(mod) - who.Buff(mod), most) + who.Buff(mod);

    private static double Percent(double percent) => Math.Clamp(percent, 0, 100) / 100;

    // Chance to hit in percent. Lairs and debris do not dodge.
    private double HitChance(CombatAttack attack)
    {
        (Combatant attacker, Combatant defender, CombatWeapon weapon) = (attack.Attacker, attack.Defender, attack.Weapon);
        if (defender.Kind == CombatantKind.Object)
        {
            return MaxToHit;
        }
        bool ranged = IsRanged(weapon.Group);
        double accuracy = AccuracySkill(attacker, weapon) + RangeMod(weapon, Math.Max(attack.Distance - RangeAllowance, 0));
        double skill = Capped(defender, ranged ? "ranged_defense" : "melee_defense", MaxDefense) + defender.Buff("dodge_attack_eff");
        double defense = skill * DefenseLeft(defender)
            + PostureDefense(defender, ranged)
            + (ranged && Is(defender, "cover") ? CoverDefense : 0)
            + defender.Buff("tumbling");

        double chance = (attacker.ToHit ?? BaseToHit) + (accuracy - defense) * ToHitPerPoint;
        chance += PostureBonus(attacker);
        // A special's to-hit modifier (the special moves table, pp. 76-83).
        chance += attack.AccuracyBonus;
        if (ranged && !attack.Special && defender.Kind == CombatantKind.Creature && !defender.Humanoid)
        {
            chance += attacker.SkillMod("creature_hit_bonus");
        }
        chance -= Is(attacker, "blinded") ? BlindedToHit : 0;
        chance += Is(defender, "stunned") ? StunnedToBeHit : 0;
        chance += attacker.Buff("berserk") * BerserkToHit;
        chance += defender.Buff("berserk") * BerserkDefensePenalty;
        return Math.Clamp(chance, MinToHit, MaxToHit);
    }

    // What the defender makes of a hit. Lightsabers and heavy weapons have none of
    // these defences, the intimidated none left (wiki, Intimidate 1).
    private static Defense DefenseOf(Combatant defender)
    {
        if (defender.WeaponSkill != "" || Is(defender, "intimidated") || !Defenses.TryGetValue(defender.Weapon, out var own))
        {
            return Defense.None;
        }
        double points = Capped(defender, own.Mod, MaxSecondaryDefense);
        points += CenterOfBeingGroups.ContainsKey(defender.Weapon) ? defender.Buff("center_of_being") : 0;
        if (points <= 0 || Roll() * 100 >= points * DefensePerPoint)
        {
            return Defense.None;
        }
        return own.Defense != Defense.None ? own.Defense : BareHandsDefenses[(int)(Roll() * BareHandsDefenses.Length)];
    }

    // A lightsaber keeps shots off, whole ones: "if your Lightsaber Block was 60 you would essentially have a 60% chance of
    // blocking a ranged attack" (players' guide, January 2005). Who is intimidated or stunned has half of it: "rumored" there,
    // how much is ours.
    private static bool Deflects(CombatAttack attack) =>
        attack.Defender.Weapon == Saber && IsRanged(attack.Weapon.Group)
        && Roll() * 100 < Math.Clamp(attack.Defender.SkillMod("saber_block"), 0, MaxSaberBlock) * (Is(attack.Defender, "intimidated") || Is(attack.Defender, "stunned") ? 0.5 : 1);
    private const double MaxSaberBlock = 90;

    // The part of the damage that gets through armour: the weapon's and the
    // armour's ratings (p. 388), then its effectiveness for the damage type, in
    // percent (pp. 394-395).
    private static double ThroughArmor(ArmorPiece armor, CombatWeapon weapon)
    {
        double effectiveness = Math.Clamp(armor.Effectiveness.GetValueOrDefault(weapon.DamageType), 0, 100);
        if (effectiveness <= 0)
        {
            return 1;
        }
        int above = weapon.ArmorPiercing - armor.Rating;
        return (above >= 0 ? Math.Pow(1 + ArmorPierceBonus, above) : Math.Pow(1 - ArmorPiercePenalty, -above)) * (1 - effectiveness / 100);
    }

    // The part of the damage the defender's toughness lets through. That of the
    // weapon held works against melee attacks, a Jedi's own against all but
    // lightsabers; they multiply (wiki, Jedi Toughness, oldid 17116).
    private static double ThroughToughness(Combatant defender, CombatWeapon weapon)
    {
        static double Through(double toughness) => 1 - Math.Clamp(toughness, 0, 100) / 100;
        double part = 1;
        if (!IsRanged(weapon.Group))
        {
            part *= Through(defender.SkillMod($"{SkillOf(defender.Weapon, defender.WeaponSkill)}_toughness"));
            part *= defender.Weapon == Saber ? Through(defender.SkillMod("lightsaber_toughness")) : 1;
        }
        // Force Armor holds off all but the Force itself, and multiplies as well (the same guide).
        part *= Through(defender.Buff("force_armor"));
        return weapon.Group == Saber ? part : part * Through(defender.SkillMod("jedi_toughness"));
    }

    // Damage of a hit before the armour; the roll picks it within the weapon's range.
    private static double Damage(CombatAttack attack, double roll)
    {
        (Combatant attacker, Combatant defender, CombatWeapon weapon) = (attack.Attacker, attack.Defender, attack.Weapon);
        bool ranged = IsRanged(weapon.Group);

        (double min, double max) = weapon.MaxDamage > 0 ? (weapon.MinDamage, weapon.MaxDamage) : DefaultDamage(weapon.Group);
        double range = Math.Max(max - min, 0) * (1 - Math.Clamp(ranged ? defender.RangedMitigation : defender.MeleeMitigation, 0, 3) * MitigationPerLevel);
        min += weapon.Group == Unarmed ? attacker.SkillMod("unarmed_damage") : 0;
        min += !ranged && attacker.Buff("berserk") > 0 ? BerserkDamage : 0;

        double damage = min + range * roll;
        damage *= attack.DamageMultiplier;
        if (attacker.Kind == CombatantKind.Player)
        {
            damage *= PlayerDamage;
            damage *= defender.Kind == CombatantKind.Player ? PlayerVersusPlayer : 1;
        }
        if (!ranged)
        {
            damage *= defender.Posture switch
            {
                Posture.Kneeling => KneelingDamage,
                Posture.Prone or Posture.KnockedDown => DownDamage,
                _ => 1
            };
        }
        if (attack.Fire.Percent > 0 || weapon.DamageType == "elemental_heat")
        {
            damage *= 1 - Percent(defender.Buff("fire_resist_eff"));
        }
        damage *= weapon.Certified ? 1 : UncertifiedDamage;
        // Force Run 2 and 3: "currently normal weapons are not reduced though" (players' guide, January 2005).
        damage *= weapon.Group == Saber ? 1 - Percent(attacker.Buff("force_run_loss")) : 1;
        damage *= Is(attacker, "stunned") ? 1 - StunnedDamageLoss : 1;
        damage *= Is(attacker, "intimidated") ? 1 - IntimidatedDamageLoss : 1;
        return damage * ThroughToughness(defender, weapon);
    }

    private static int Rounded(double damage) => (int)Math.Floor(damage + 0.5);

    // The part of the body a hit lands on, and its pool; a special that names
    // several pools picks one of them.
    private static (BodyPart Part, Pool Pool) HitLocation(CombatAttack attack, double roll)
    {
        if (attack.Pools.Count > 0)
        {
            Pool aimed = attack.Pools[(int)(roll * attack.Pools.Count)];
            return (AimedPart(aimed), aimed);
        }
        double pick = roll * HitLocations.Sum(l => l.Weight);
        foreach ((BodyPart part, Pool pool, double weight) in HitLocations)
        {
            if (pick < weight)
            {
                return (part, pool);
            }
            pick -= weight;
        }
        return (HitLocations[^1].Part, HitLocations[^1].Pool);
    }

    // What gets through the armour, in all and by body parts, and the pool that
    // takes the most. A scatter attack splits the damage evenly, and each bit finds
    // its own part, maybe the same one again (wiki, Hit Locations), and the armour
    // there. Lairs and debris have one pool and no body.
    private static (int Damage, List<BodyHit> Hits, Pool Most) BodyHits(CombatAttack attack, double damage)
    {
        damage = Math.Max(damage, 1);
        // Creatures' armour is all over.
        ArmorPiece own = new(attack.Defender.ArmorRating, attack.Defender.Armor);
        if (attack.Defender.Kind == CombatantKind.Object)
        {
            return (Math.Max(1, Rounded(damage * ThroughArmor(own, attack.Weapon))), [], Pool.Health);
        }
        List<BodyHit> hits = [];
        List<Pool> landed = [];
        int[] pools = new int[3];
        int parts = Math.Clamp(attack.Parts, 1, MaxParts);
        double dealt = 0;
        int taken = 0;
        for (int i = 0; i < parts; i++)
        {
            (BodyPart part, Pool pool) = HitLocation(attack, Roll());
            // Of the sum, so that nothing is lost by rounding.
            int share = -Rounded(dealt);
            dealt += damage / parts;
            share += Rounded(dealt);
            double through = ThroughArmor(attack.Defender.ArmorPieces.GetValueOrDefault(part, own), attack.Weapon);
            int bit = through == 1 ? share : Rounded(damage / parts * through);
            // A hit does 1 at least.
            if (i == parts - 1 && taken + bit == 0)
            {
                bit = 1;
            }
            taken += bit;
            int absorbed = share - bit;
            int other = Rounded(bit * OtherPoolsShare);
            int Of(Pool each) => each == pool ? bit - 2 * other : other;
            BodyHit hit = new(part, Of(Pool.Health), Of(Pool.Action), Of(Pool.Mind), absorbed);
            hits.Add(hit);
            landed.Add(pool);
            pools[(int)Pool.Health] += hit.Health;
            pools[(int)Pool.Action] += hit.Action;
            pools[(int)Pool.Mind] += hit.Mind;
        }
        return (pools.Sum(), hits, landed.MaxBy(pool => pools[(int)pool]));
    }

    // Seconds until the attacker's next attack: the weapon's attack speed, less
    // its speed mods, times the command's delay multiplier.
    private static double Delay(CombatAttack attack)
    {
        CombatWeapon weapon = attack.Weapon;
        double speed = weapon.Speed > 0 ? weapon.Speed : DefaultSpeed(weapon.Group);
        double skill = attack.Attacker.SkillMod($"{SkillOf(weapon.Group, weapon.Skill)}_speed")
            + attack.Attacker.SkillMod(IsRanged(weapon.Group) ? "ranged_speed" : "melee_speed");
        speed *= 1 - skill * SpeedPerPoint;
        speed *= attack.DelayMultiplier;
        speed *= 1 - attack.Attacker.Buff("berserk") * BerserkSpeed;
        speed *= 1 - Percent(attack.Attacker.Buff("combat_haste"));     // Force Speed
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

    // What a move costs: its own costs (Intimidate, Berserk...), and for a
    // special its cost modifiers x the weapon's attack costs (p. 389); less for
    // a high Strength, Quickness and Focus. Default attacks cost nothing.
    public override (int Health, int Action, int Mind) Costs(CombatAttack attack)
    {
        (double health, double action, double mind) = (attack.HealthCost, attack.ActionCost, attack.MindCost);
        if (attack.Special)
        {
            CombatWeapon weapon = attack.Weapon;
            var costs = (Health: weapon.HealthCost, Action: weapon.ActionCost, Mind: weapon.MindCost);
            if (costs == (0, 0, 0))
            {
                costs = DefaultAttackCosts.GetValueOrDefault(weapon.Group);
            }
            health += costs.Health * attack.HealthCostMultiplier;
            action += costs.Action * attack.ActionCostMultiplier;
            mind += costs.Mind * attack.MindCostMultiplier;
        }
        static int Cost(double cost, double stat) =>
            (int)Math.Floor(cost * (1 - Math.Clamp(stat / FreeSpecialsStat, 0, 1)) + 0.5);
        Combatant attacker = attack.Attacker;
        return (Cost(health, attacker.Strength), Cost(action, attacker.Quickness), Cost(mind, attacker.Focus));
    }

    // The part of the attacks with a state that the defence against it stops, in
    // percent. A trap (Stink Bomb) can bring it below 0: they land that much more often.
    // Reconstructed.
    private static double StateDefense(Combatant defender, string defense) =>
        Math.Clamp(defender.SkillMod(defense) * DefenseLeft(defender), -MaxStateDefense, MaxStateDefense);

    private static bool Lands(double defense, double chance) =>
        Roll() * 100 >= defense && Roll() * 100 < chance * (1 + Math.Max(-defense, 0) / 100);

    // A Jedi's own: each "equates to a separate roll", against these four only (players' guide, January 2005).
    private static bool WithstandsState(Combatant defender, CombatEffect effect) =>
        effect is Stun or Dizzy or Blind or Intimidate
        && (Roll() * 100 < defender.SkillMod("jedi_state_defense") || Roll() * 100 < defender.Buff("resistance_states"));

    public override (bool Falls, double Seconds) DizzyFall() => (Roll() * 100 < DizzyFallChance, PostureEffectDuration);

    // The effects a hit applies, and those that were resisted.
    private static (List<(CombatEffect, double)> Landed, List<CombatEffect> Resisted) Effects(CombatAttack attack)
    {
        List<(CombatEffect, double)> landed = [];
        List<CombatEffect> resisted = [];
        foreach ((CombatEffect effect, string defense) in EffectOrder)
        {
            if (!attack.Effects.TryGetValue(effect, out EffectChance chance) || chance.Chance <= 0)
            {
                continue;
            }
            // Only who is in cover can be driven out of it.
            if (effect == Strafe && !Is(attack.Defender, "cover"))
            {
                continue;
            }
            if (!Lands(StateDefense(attack.Defender, defense), chance.Chance) || WithstandsState(attack.Defender, effect))
            {
                resisted.Add(effect);
                continue;
            }
            double usual = effect switch
            {
                Knockdown or PostureDown or PostureUp => PostureEffectDuration,
                Strafe or CombatEffect.Delay => DelayDuration,
                _ => DefaultEffectDuration
            };
            landed.Add((effect, chance.Duration > 0 ? chance.Duration : usual));
        }
        return (landed, resisted);
    }

    // The wounds a hit leaves.
    private static List<(Pool, int)> Wounds(CombatWeapon weapon)
    {
        List<(Pool, int)> wounds = [];
        double chance = weapon.WoundChance > 0 ? weapon.WoundChance : DefaultWoundChance.GetValueOrDefault(weapon.Group);
        if (Roll() * 100 < Math.Max(chance, MinWoundChance))
        {
            for (int i = 0; i < WoundsPerHit; i++)
            {
                wounds.Add(((Pool)(int)(Roll() * 3), WoundPoints));
            }
        }
        return wounds;
    }

    // The bleeding and fire a hit starts: a special's own, or now and then a little of its
    // own accord. The armour has taken its share of the bleeding ("armor and resists are
    // taken into account on the initial hit, then the bleeds are some percentage of" it:
    // wiki, Mind Shot II 3 (Source), 16 June 2004), and none of a flamethrower's fire ("10%
    // of the initial damage before armor and resists": Flame Single 1). Torso Shot's
    // is of the "damage dealt" (wiki, Torso Shot).
    private static (List<LastingDamage> Started, bool Resisted) Lasting(CombatAttack attack, int damage, double before, Pool pool)
    {
        List<LastingDamage> started = [];
        if (attack.Defender.Kind == CombatantKind.Object)
        {
            return (started, false);
        }
        (LastingShare bleeding, LastingShare fire) = (attack.Bleeding, attack.Fire);
        // "This will reduce the chance of a bleed effect being applied to the player by the
        // given percentage" (wiki, Food and Skill Buff Effects, Blood Chowder).
        double food = Percent(attack.Defender.Buff("bleed_resist_eff"));
        bool bleedingResisted = (food > 0 && Roll() < food) || Resists(attack.Defender, "bleeding");
        if (bleeding.Percent <= 0 && fire.Percent <= 0)
        {
            if (Roll() * 100 < OrdinaryBleedChance * (1 + attack.Weapon.WoundChance / 100) && !bleedingResisted)
            {
                started.Add(Bleeds(pool, OrdinaryBleed, OrdinaryBleedDuration));
            }
            return (started, false);
        }
        if (Roll() * 100 >= LastingChance)
        {
            return (started, true);
        }
        if (bleeding.Percent > 0 && !bleedingResisted)
        {
            int[] shares = new int[3];
            int parts = Math.Clamp(bleeding.Parts, 1, MaxParts);
            // One in the pool that was hit; several find their pools as scatter attacks do.
            for (int i = 0; i < parts; i++)
            {
                shares[(int)(parts == 1 ? pool : HitLocation(attack, Roll()).Pool)]++;
            }
            for (int i = 0; i < shares.Length; i++)
            {
                if (shares[i] > 0)
                {
                    started.Add(Bleeds((Pool)i, damage * bleeding.Percent / 100 * shares[i] / parts, bleeding.Duration));
                }
            }
        }
        bool fireResisted = fire.Percent > 0 && Resists(attack.Defender, "fire");
        if (fire.Percent > 0 && !fireResisted)
        {
            double hit = attack.Weapon.Group == Flamethrower ? before : damage;
            int tick = Math.Max(1, Rounded(hit * fire.Percent / 100));
            started.Add(new LastingDamage(LastingKind.Fire, pool, tick, FireInterval, TicksIn(fire.Duration, FireInterval),
                hit * FireWounds, tick * FireFatigue * FatigueModifier, FireWoundsGrow));
        }
        return (started, (bleeding.Percent > 0 && bleedingResisted) || fireResisted);
    }

    // The client's skill mods resistance_bleeding and resistance_fire, which only clothes, armor and weapons give. As the medicine
    // rules for poison and disease (half take hold where resistance and potency are equal), with a potency of 100: a move's own
    // isn't known. Reconstructed.
    private static bool Resists(Combatant defender, string kind)
    {
        double resistance = defender.SkillMod($"resistance_{kind}");
        return resistance > 0 && Roll() * 100 < Math.Min(resistance / 2, LastingChance);
    }

    private static int TicksIn(double duration, double interval) => Math.Max(1, Rounded(duration / interval));

    private static LastingDamage Bleeds(Pool pool, double damage, double duration)
    {
        int tick = Math.Max(1, Rounded(damage));
        int ticks = TicksIn(duration, BleedInterval);
        return new LastingDamage(LastingKind.Bleeding, pool, tick, BleedInterval, ticks, Math.Max(1, tick * BleedWounds / ticks));
    }

    public override MoveReach? ReachOf(string move) =>
        Moves.TryGetValue(move, out MoveRule? rule) ? new MoveReach(rule.Kind, rule.Range, rule.Radius) : null;

    // Whether a brawler move lands on the defender, its chance and how long its
    // state lasts. The command table's chance replaces the move's own.
    public override MoveResult Move(string move, CombatAttack attack, double baseChance)
    {
        if (!Moves.TryGetValue(move, out MoveRule? rule))
        {
            return default;
        }
        double chance = baseChance > 0 ? baseChance : rule.Chance;
        chance = Math.Clamp(chance + attack.Attacker.SkillMod(rule.Mod), MinMoveChance, MaxMoveChance);
        double defense = StateDefense(attack.Defender, rule.Defense);
        return new MoveResult(Lands(defense, chance), chance * (1 - defense / 100), rule.Duration);
    }

    // Now and then one of the special attacks that can do something to this target;
    // of two, either.
    public override CreatureSpecial? SpecialOf(IReadOnlyList<string> names, IReadOnlyCollection<CombatEffect> futile,
        IReadOnlyCollection<LastingKind> immune, bool ordered)
    {
        if (!ordered && Roll() * 100 >= SpecialShare)
        {
            return null;
        }
        List<CreatureSpecial> useful = [];
        for (int i = 0; i < names.Count; i++)
        {
            if (CreatureSpecials.TryGetValue(names[i], out CombatEffect effect) && !futile.Contains(effect))
            {
                double duration = effect is Knockdown or PostureDown ? PostureEffectDuration : SpecialDuration;
                useful.Add(new CreatureSpecial(i, effect, new EffectChance(SpecialChance, duration)));
            }
            else if (CreaturePoisons.TryGetValue(names[i], out LastingAttack? lasting) && !immune.Contains(lasting.Kind))
            {
                useful.Add(new CreatureSpecial(i, default, default, lasting));
            }
        }
        return useful.Count == 0 ? null : useful[(int)(Roll() * useful.Count)];
    }

    // A self buff for the attacker holding the weapon, or why not: Center of
    // Being needs bare hands or a melee weapon ("melee"), and skill mods for
    // it ("skill"); Aim a ranged one ("ranged"). Taking cover may fail ("failed").
    public override BuffResult SelfBuff(string name, CombatAttack attack)
    {
        Combatant attacker = attack.Attacker;
        if (Berserk.TryGetValue(name, out var berserk))
        {
            return new BuffResult("berserk", berserk.Strength + attacker.SkillMod("berserk"), berserk.Duration);
        }
        switch (name)
        {
            case "aim":
                return IsRanged(attack.Weapon.Group)
                    ? new BuffResult("aiming", Math.Min(attacker.Buff("aiming") + 1, MaxAims), AimDuration, Delay: Delay(attack))
                    : BuffResult.No("ranged");
            case "takecover":
                double chance = Math.Min(CoverChance + attacker.SkillMod("take_cover") * CoverChancePerPoint, MaxCoverChance);
                return Roll() * 100 < chance ? new BuffResult("cover", 0, 0) : BuffResult.No("failed");
            case "tumble":
                return new BuffResult("tumbling", TumblingDefense, TumblingDuration);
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

    public override (bool Dies, int Seconds) Incap(int count, double recovery) => count >= IncapDeath
        ? (true, 0)
        : (false, Math.Max(ShortestIncap, (int)Math.Ceiling(Math.Min(recovery / WikisRegeneration, LongestRecovery) * IncapShare)));

    // A duel costs no wear at all: ours, the original had none only for insured things.
    public override CloneCost Clone(DeathCause cause, bool stored, bool free)
    {
        if (free)
        {
            return new CloneCost(0, 0, 0, 0, StaysInsured: true);
        }
        int wounds = stored ? 0 : CloneWounds;
        int fatigue = stored ? 0 : CloneFatigue;
        return cause switch
        {
            DeathCause.Duel => new CloneCost(wounds, fatigue, 0, 0, StaysInsured: true),
            DeathCause.Faction => new CloneCost(wounds, fatigue, CloneWear, 0, StaysInsured: true),
            _ => new CloneCost(wounds, fatigue, CloneWear, InsuredWear, StaysInsured: false),
        };
    }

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
