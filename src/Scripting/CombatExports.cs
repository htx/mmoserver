using System.Collections.Frozen;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Text;

namespace Mmo.Scripting;

// The combat rules' half of the tables in src/ScriptEngine/DotNetScripts.h:
// change both.

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct PairData
{
    public byte* Name;
    public double Value;
    public double Second;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ArmorPieceData
{
    public byte* Part;
    public PairData* Effectiveness;
    public int EffectivenessCount;
    public int Rating;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct SideData
{
    public byte* Kind;
    public byte* Posture;
    public byte* Weapon;
    public byte* WeaponSkill;
    public double ToHit;            // less than 0: none
    public double Speed;
    public double Strength;
    public double Quickness;
    public double Focus;
    public PairData* SkillMods;
    public PairData* Armor;
    public PairData* Buffs;
    public PairData* States;
    public ArmorPieceData* ArmorPieces;
    public int SkillModCount;
    public int ArmorCount;
    public int BuffCount;
    public int StateCount;
    public int ArmorPieceCount;
    public int ArmorRating;
    public int Level;
    public int MeleeMitigation;
    public int RangedMitigation;
    public int Humanoid;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct WeaponData
{
    public byte* Group;
    public byte* Skill;
    public byte* DamageType;
    public double MinDamage;
    public double MaxDamage;
    public double Speed;
    public double ZeroMod;
    public double MidMod;
    public double MaxMod;
    public double MidRange;
    public double MaxRange;
    public double HealthCost;
    public double ActionCost;
    public double MindCost;
    public double WoundChance;
    public int ArmorPiercing;
    public int Certified;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct AttackData
{
    public SideData Attacker;
    public SideData Defender;
    public WeaponData Weapon;
    public double Distance;
    public double DamageMultiplier;
    public double DelayMultiplier;
    public double AccuracyBonus;
    public double HealthCostMultiplier;
    public double ActionCostMultiplier;
    public double MindCostMultiplier;
    public double HealthCost;
    public double ActionCost;
    public double MindCost;
    public PairData* Pools;         // none: any
    public PairData* Effects;       // chance, duration
    public int PoolCount;
    public int EffectCount;
    public int Special;
    public int Parts;
    public double BleedPercent;
    public double BleedDuration;
    public double FirePercent;
    public double FireDuration;
    public int BleedParts;
}

[StructLayout(LayoutKind.Sequential)]
internal struct LastingData
{
    public double Interval;
    public double Wound;
    public double Fatigue;
    public double WoundsGrow;
    public int Kind;
    public int Pool;
    public int Damage;
    public int Ticks;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct OutcomeData
{
    public const int MaxEffects = 8;
    public const int MaxBodyHits = 3;
    public const int BodyHitFields = 5;     // part, health, action, mind, absorbed
    public const int MaxWounds = 4;
    public const int WoundFields = 2;       // pool, points
    public const int MaxLasting = 4;

    [InlineArray(MaxLasting)]
    public struct LastingList
    {
        private LastingData mFirst;
    }

    public double Chance;
    public double Delay;
    public double Fatigue;
    public LastingList Lasting;
    public fixed double EffectDurations[MaxEffects];
    public fixed int Effects[MaxEffects];
    public fixed int Resisted[MaxEffects];
    public fixed int BodyHits[MaxBodyHits * BodyHitFields];
    public fixed int Wounds[MaxWounds * WoundFields];
    public int EffectCount;
    public int ResistedCount;
    public int BodyHitCount;
    public int WoundCount;
    public int LastingCount;
    public int LastingResisted;
    public int Hit;
    public int Defense;
    public int Averted;
    public int Mitigated;
    public int Damage;
    public int Pool;
}

// The functions of the rules. 1: done; 0: the rules say no (an unknown move);
// -1: there are no rules, or they failed, and the zone does without.
[StructLayout(LayoutKind.Sequential)]
internal unsafe struct CombatApi
{
    public int AttackSize;
    public int OutcomeSize;
    public delegate* unmanaged<AttackData*, OutcomeData*, int> Attack;
    public delegate* unmanaged<AttackData*, int*, int> Costs;
    public delegate* unmanaged<WeaponData*, double*, int> Ranges;
    public delegate* unmanaged<WeaponData*, double, int*, int> InRange;
    public delegate* unmanaged<AttackData*, int*, int> TooClose;
    public delegate* unmanaged<WeaponData*, byte*, double*, int> ClientRanges;
    public delegate* unmanaged<int, double, int*, int*, int> Incap;
    public delegate* unmanaged<int*, int> IncapWindow;
    public delegate* unmanaged<int*, double*, int> DizzyFall;
    public delegate* unmanaged<double*, int> EffectRest;
    public delegate* unmanaged<byte*, int*, double*, int> MoveReach;
    public delegate* unmanaged<byte*, AttackData*, double, int*, double*, int> Move;
    public delegate* unmanaged<byte*, AttackData*, byte*, double*, int> SelfBuff;
    public delegate* unmanaged<int, int, int*, int> Harvest;
    public delegate* unmanaged<PairData*, int, PairData*, int, int*, double*, int> CreatureSpecial;
    public delegate* unmanaged<int, int, int, int*, double*, int> Clone;
    public delegate* unmanaged<double*, int, void> FixRolls;
}

internal static unsafe class CombatHost
{
    private const int TextSize = 32;        // of the texts given back

    private static readonly FrozenDictionary<string, WeaponGroup> mGroups = NamesOf<WeaponGroup>();
    private static readonly FrozenDictionary<string, Posture> mPostures = NamesOf<Posture>();
    private static readonly FrozenDictionary<string, CombatantKind> mKinds = NamesOf<CombatantKind>();
    private static readonly FrozenDictionary<string, Pool> mPools = NamesOf<Pool>();
    private static readonly FrozenDictionary<string, CombatEffect> mEffects = NamesOf<CombatEffect>();
    private static readonly FrozenDictionary<string, LastingKind> mLastingKinds = NamesOf<LastingKind>();
    private static readonly FrozenDictionary<string, BodyPart> mBodyParts = NamesOf<BodyPart>();

    private static double[] mRolls = [];
    private static int mRoll;

    private static long mFailures, mTellAt;

    // New ones: their failures are told from the start.
    internal static CombatRules? Rules
    {
        get => mRules;
        set => (mRules, mFailures, mTellAt) = (value, 0, 0);
    }

    private static CombatRules? mRules;

    internal static double Roll() => mRolls.Length == 0 ? Random.Shared.NextDouble() : mRolls[mRoll++ % mRolls.Length];

    internal static void Fill(CombatApi* api)
    {
        api->Attack = &Attack;
        api->Costs = &Costs;
        api->Ranges = &Ranges;
        api->InRange = &InRange;
        api->TooClose = &TooClose;
        api->ClientRanges = &ClientRanges;
        api->Incap = &Incap;
        api->IncapWindow = &IncapWindow;
        api->DizzyFall = &DizzyFall;
        api->EffectRest = &EffectRest;
        api->MoveReach = &MoveReach;
        api->Move = &Move;
        api->SelfBuff = &SelfBuff;
        api->Harvest = &Harvest;
        api->CreatureSpecial = &CreatureSpecial;
        api->Clone = &Clone;
        api->FixRolls = &FixRolls;
    }

    //=========================

    [UnmanagedCallersOnly]
    private static int Attack(AttackData* data, OutcomeData* outcome)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            AttackResult result = rules.Attack(AttackOf(data));
            outcome->Hit = result.Hit ? 1 : 0;
            outcome->Defense = (int)result.Defense;
            outcome->Averted = result.Averted;
            outcome->Mitigated = result.Mitigated;
            outcome->Chance = result.Chance;
            outcome->Damage = result.Damage;
            outcome->Pool = (int)result.Pool;
            outcome->Delay = result.Delay;
            outcome->Fatigue = result.Fatigue;
            outcome->WoundCount = Math.Min(result.Wounds.Count, OutcomeData.MaxWounds);
            for (int i = 0; i < outcome->WoundCount; i++)
            {
                int* fields = outcome->Wounds + i * OutcomeData.WoundFields;
                (fields[0], fields[1]) = ((int)result.Wounds[i].Pool, result.Wounds[i].Points);
            }
            outcome->LastingResisted = result.LastingResisted ? 1 : 0;
            outcome->LastingCount = Math.Min(result.Lasting.Count, OutcomeData.MaxLasting);
            for (int i = 0; i < outcome->LastingCount; i++)
            {
                LastingDamage lasting = result.Lasting[i];
                outcome->Lasting[i] = new LastingData
                {
                    Kind = (int)lasting.Kind,
                    Pool = (int)lasting.Pool,
                    Damage = lasting.Damage,
                    Interval = lasting.Interval,
                    Ticks = lasting.Ticks,
                    Wound = lasting.Wound,
                    Fatigue = lasting.Fatigue,
                    WoundsGrow = lasting.WoundsGrow
                };
            }
            outcome->EffectCount = Math.Min(result.Effects.Count, OutcomeData.MaxEffects);
            for (int i = 0; i < outcome->EffectCount; i++)
            {
                outcome->Effects[i] = (int)result.Effects[i].Effect;
                outcome->EffectDurations[i] = result.Effects[i].Duration;
            }
            outcome->ResistedCount = Math.Min(result.Resisted.Count, OutcomeData.MaxEffects);
            for (int i = 0; i < outcome->ResistedCount; i++)
            {
                outcome->Resisted[i] = (int)result.Resisted[i];
            }
            outcome->BodyHitCount = Math.Min(result.BodyHits.Count, OutcomeData.MaxBodyHits);
            for (int i = 0; i < outcome->BodyHitCount; i++)
            {
                BodyHit hit = result.BodyHits[i];
                int* fields = outcome->BodyHits + i * OutcomeData.BodyHitFields;
                (fields[0], fields[1], fields[2], fields[3], fields[4]) = ((int)hit.Part, hit.Health, hit.Action, hit.Mind, hit.Absorbed);
            }
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int Costs(AttackData* data, int* costs)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            (costs[0], costs[1], costs[2]) = rules.Costs(AttackOf(data));
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int Ranges(WeaponData* data, double* ranges)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            (ranges[0], ranges[1]) = rules.Ranges(WeaponOf(*data));
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int InRange(WeaponData* data, double distance, int* inRange)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            *inRange = rules.InRange(WeaponOf(*data), distance) ? 1 : 0;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int TooClose(AttackData* data, int* tooClose)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            *tooClose = rules.TooClose(AttackOf(data)) ? 1 : 0;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int ClientRanges(WeaponData* data, byte* layout, double* values)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            IReadOnlyList<RangeField>? fields = rules.ClientRanges(WeaponOf(*data));
            if (fields == null || fields.Count == 0)
            {
                return 0;
            }
            if (fields.Count > OutcomeData.MaxEffects || fields.Any(f => f.Type is not ('i' or 'f')))
            {
                throw new InvalidDataException("ClientRanges: at most eight fields, whole numbers (Int) and Float");
            }
            for (int i = 0; i < fields.Count; i++)
            {
                values[i] = fields[i].Value;
            }
            Write(string.Concat(fields.Select(f => f.Type)), layout);
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int Incap(int count, double recovery, int* dies, int* seconds)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            (bool kills, *seconds) = rules.Incap(count, recovery);
            *dies = kills ? 1 : 0;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    // whole: wounds, battle fatigue, 1 if insured things stay insured; wear: of the others, of insured ones
    [UnmanagedCallersOnly]
    private static int Clone(int cause, int stored, int free, int* whole, double* wear)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            CloneCost cost = rules.Clone((DeathCause)cause, stored != 0, free != 0);
            whole[0] = cost.Wounds;
            whole[1] = cost.BattleFatigue;
            whole[2] = cost.StaysInsured ? 1 : 0;
            wear[0] = cost.Wear;
            wear[1] = cost.InsuredWear;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int IncapWindow(int* seconds)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            *seconds = rules.IncapWindow;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int DizzyFall(int* falls, double* seconds)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            (bool down, *seconds) = rules.DizzyFall();
            *falls = down ? 1 : 0;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int EffectRest(double* seconds)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            *seconds = rules.EffectRest;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int MoveReach(byte* name, int* kind, double* reach)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            if (rules.ReachOf(TextOf(name)) is not { } move)
            {
                return 0;
            }
            *kind = (int)move.Kind;
            reach[0] = move.Range;
            reach[1] = move.Radius;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int Move(byte* name, AttackData* data, double baseChance, int* landed, double* result)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            MoveResult move = rules.Move(TextOf(name), AttackOf(data), baseChance);
            *landed = move.Landed ? 1 : 0;
            result[0] = move.Chance;
            result[1] = move.Duration;
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    // The text is the buff's name, or with 0 the reason there is none.
    [UnmanagedCallersOnly]
    private static int SelfBuff(byte* name, AttackData* data, byte* text, double* result)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            BuffResult buff = rules.SelfBuff(TextOf(name), AttackOf(data));
            Write(buff.Refused ?? buff.Name, text);
            result[0] = buff.Strength;
            result[1] = buff.Duration;
            result[2] = buff.Delay;
            return buff.Refused == null ? 1 : 0;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    [UnmanagedCallersOnly]
    private static int Harvest(int quantity, int skill, int* result)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            (result[0], result[1]) = rules.Harvest(quantity, skill);
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    // 1: a special; its number and effect, its chance and seconds; if it is a poison or disease no effect
    // (-1), but the kind, its pool (-1: the one it hits) and whether it adds up, its strength, seconds,
    // interval and potency.
    // 0: a plain attack.
    [UnmanagedCallersOnly]
    private static int CreatureSpecial(PairData* names, int nameCount, PairData* futile, int futileCount, int* special, double* chance)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            string[] own = new string[nameCount];
            for (int i = 0; i < nameCount; i++)
            {
                own[i] = TextOf(names[i].Name);
            }
            List<CombatEffect> useless = new(futileCount);
            List<LastingKind> immune = [];
            for (int i = 0; i < futileCount; i++)
            {
                string name = TextOf(futile[i].Name);
                if (mEffects.TryGetValue(name, out CombatEffect effect))
                {
                    useless.Add(effect);
                }
                else if (mLastingKinds.TryGetValue(name, out LastingKind kind))
                {
                    immune.Add(kind);
                }
            }
            if (rules.SpecialOf(own, useless, immune, nameCount > 0 && names[0].Second != 0) is not { } chosen)
            {
                return 0;
            }
            special[0] = chosen.Which;
            if (chosen.Lasting is { } lasting)
            {
                (special[1], special[2], special[3], special[4]) = (-1, (int)lasting.Kind, (int?)lasting.Pool ?? -1, lasting.AddsUp ? 1 : 0);
                (chance[0], chance[1], chance[2], chance[3]) = (lasting.Strength, lasting.Seconds, lasting.Interval, lasting.Potency);
                return 1;
            }
            special[1] = (int)chosen.Effect;
            (chance[0], chance[1]) = (chosen.Chance.Chance, chosen.Chance.Duration);
            return 1;
        }
        catch (Exception e)
        {
            return Failed(e);
        }
    }

    // For the tests: these rolls, over and over; none: random ones again.
    [UnmanagedCallersOnly]
    private static void FixRolls(double* rolls, int count)
    {
        mRolls = new ReadOnlySpan<double>(rolls, count).ToArray();
        mRoll = 0;
    }

    //=========================

    // A mistake in the rules fails with every attack in the zone: the first is
    // told, then one a minute.
    private static int Failed(Exception e)
    {
        mFailures++;
        long now = Environment.TickCount64;
        if (now >= mTellAt)
        {
            mTellAt = now + 60_000;
            ScriptHost.Log(LogLevel.Error, $"The combat rules failed ({mFailures} so far), attacks use the old fixed ones: {e}");
        }
        return -1;
    }

    private static CombatAttack AttackOf(AttackData* data)
    {
        Dictionary<CombatEffect, EffectChance> effects = new(data->EffectCount);
        for (int i = 0; i < data->EffectCount; i++)
        {
            PairData effect = data->Effects[i];
            if (mEffects.TryGetValue(TextOf(effect.Name), out CombatEffect which))
            {
                effects[which] = new EffectChance(effect.Value, effect.Second);
            }
        }
        List<Pool> pools = new(data->PoolCount);
        for (int i = 0; i < data->PoolCount; i++)
        {
            if (mPools.TryGetValue(TextOf(data->Pools[i].Name), out Pool pool))
            {
                pools.Add(pool);
            }
        }
        return new CombatAttack
        {
            Attacker = SideOf(data->Attacker),
            Defender = SideOf(data->Defender),
            Weapon = WeaponOf(data->Weapon),
            Distance = data->Distance,
            Special = data->Special != 0,
            DamageMultiplier = data->DamageMultiplier,
            DelayMultiplier = data->DelayMultiplier,
            AccuracyBonus = data->AccuracyBonus,
            HealthCostMultiplier = data->HealthCostMultiplier,
            ActionCostMultiplier = data->ActionCostMultiplier,
            MindCostMultiplier = data->MindCostMultiplier,
            HealthCost = data->HealthCost,
            ActionCost = data->ActionCost,
            MindCost = data->MindCost,
            Pools = pools,
            Parts = data->Parts,
            Effects = effects,
            Bleeding = new LastingShare(data->BleedPercent, data->BleedDuration, data->BleedParts),
            Fire = new LastingShare(data->FirePercent, data->FireDuration)
        };
    }

    private static Combatant SideOf(in SideData data) => new()
    {
        Kind = mKinds.GetValueOrDefault(TextOf(data.Kind), CombatantKind.Creature),
        Posture = mPostures.GetValueOrDefault(TextOf(data.Posture), Posture.Other),
        Humanoid = data.Humanoid != 0,
        Level = data.Level,
        Speed = data.Speed,
        Weapon = mGroups.GetValueOrDefault(TextOf(data.Weapon), WeaponGroup.Other),
        WeaponSkill = TextOf(data.WeaponSkill),
        Strength = data.Strength,
        Quickness = data.Quickness,
        Focus = data.Focus,
        MeleeMitigation = data.MeleeMitigation,
        RangedMitigation = data.RangedMitigation,
        ToHit = data.ToHit >= 0 ? data.ToHit : null,
        ArmorRating = data.ArmorRating,
        SkillMods = PairsOf(data.SkillMods, data.SkillModCount),
        Armor = PairsOf(data.Armor, data.ArmorCount),
        ArmorPieces = PiecesOf(data.ArmorPieces, data.ArmorPieceCount),
        Buffs = PairsOf(data.Buffs, data.BuffCount),
        States = PairsOf(data.States, data.StateCount).Keys
    };

    private static CombatWeapon WeaponOf(in WeaponData data) => new()
    {
        Group = mGroups.GetValueOrDefault(TextOf(data.Group), WeaponGroup.Other),
        Skill = TextOf(data.Skill),
        DamageType = TextOf(data.DamageType),
        MinDamage = data.MinDamage,
        MaxDamage = data.MaxDamage,
        Speed = data.Speed,
        ZeroMod = data.ZeroMod,
        MidMod = data.MidMod,
        MaxMod = data.MaxMod,
        MidRange = data.MidRange,
        MaxRange = data.MaxRange,
        ArmorPiercing = data.ArmorPiercing,
        HealthCost = data.HealthCost,
        ActionCost = data.ActionCost,
        MindCost = data.MindCost,
        WoundChance = data.WoundChance,
        Certified = data.Certified != 0
    };

    private static Dictionary<BodyPart, ArmorPiece> PiecesOf(ArmorPieceData* pieces, int count)
    {
        Dictionary<BodyPart, ArmorPiece> worn = new(count);
        for (int i = 0; i < count; i++)
        {
            if (mBodyParts.TryGetValue(TextOf(pieces[i].Part), out BodyPart part))
            {
                worn[part] = new ArmorPiece(pieces[i].Rating, PairsOf(pieces[i].Effectiveness, pieces[i].EffectivenessCount));
            }
        }
        return worn;
    }

    private static Dictionary<string, double> PairsOf(PairData* pairs, int count)
    {
        Dictionary<string, double> values = new(count);
        for (int i = 0; i < count; i++)
        {
            values[TextOf(pairs[i].Name)] = pairs[i].Value;
        }
        return values;
    }

    // The zone's names: "onehandmelee", "posture_down".
    private static FrozenDictionary<string, T> NamesOf<T>() where T : struct, Enum
    {
        Dictionary<string, T> names = [];
        foreach (T value in Enum.GetValues<T>())
        {
            string name = value.ToString();
            names[name.ToLowerInvariant()] = value;
            names[string.Concat(name.Select((c, i) => i > 0 && char.IsUpper(c) ? $"_{char.ToLowerInvariant(c)}" : $"{char.ToLowerInvariant(c)}"))] = value;
        }
        return names.ToFrozenDictionary();
    }

    private static string TextOf(byte* text) => Marshal.PtrToStringUTF8((nint)text) ?? "";

    private static void Write(string text, byte* to)
    {
        int length = Encoding.UTF8.GetBytes(text, new Span<byte>(to, TextSize - 1));
        to[length] = 0;
    }
}
