using System.Collections.Frozen;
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
internal unsafe struct SideData
{
    public byte* Kind;
    public byte* Posture;
    public double ToHit;            // less than 0: none
    public PairData* SkillMods;
    public PairData* Armor;
    public PairData* Buffs;
    public PairData* States;
    public int SkillModCount;
    public int ArmorCount;
    public int BuffCount;
    public int StateCount;
    public int ArmorRating;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct WeaponData
{
    public byte* Group;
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
    public byte* Pool;              // null: any
    public PairData* Effects;       // chance, duration
    public int EffectCount;
    public int Special;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct OutcomeData
{
    public const int MaxEffects = 8;

    public double Chance;
    public double Delay;
    public double Fatigue;
    public double BleedInterval;
    public double BleedDuration;
    public fixed double EffectDurations[MaxEffects];
    public fixed int Effects[MaxEffects];
    public int EffectCount;
    public int Hit;
    public int Damage;
    public int Pool;
    public int Wound;
    public int Bleed;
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
    public delegate* unmanaged<WeaponData*, byte*, double*, int> ClientRanges;
    public delegate* unmanaged<int, int*, int*, int> Incap;
    public delegate* unmanaged<int*, int> IncapWindow;
    public delegate* unmanaged<byte*, int*, double*, int> MoveReach;
    public delegate* unmanaged<byte*, AttackData*, double, int*, double*, int> Move;
    public delegate* unmanaged<byte*, AttackData*, byte*, double*, int> SelfBuff;
    public delegate* unmanaged<int, int, int*, int> Harvest;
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
        api->ClientRanges = &ClientRanges;
        api->Incap = &Incap;
        api->IncapWindow = &IncapWindow;
        api->MoveReach = &MoveReach;
        api->Move = &Move;
        api->SelfBuff = &SelfBuff;
        api->Harvest = &Harvest;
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
            outcome->Chance = result.Chance;
            outcome->Damage = result.Damage;
            outcome->Pool = (int)result.Pool;
            outcome->Delay = result.Delay;
            outcome->Wound = result.Wound;
            outcome->Bleed = result.Bleeding.Amount;
            outcome->BleedInterval = result.Bleeding.Interval;
            outcome->BleedDuration = result.Bleeding.Duration;
            outcome->Fatigue = result.Fatigue;
            outcome->EffectCount = Math.Min(result.Effects.Count, OutcomeData.MaxEffects);
            for (int i = 0; i < outcome->EffectCount; i++)
            {
                outcome->Effects[i] = (int)result.Effects[i].Effect;
                outcome->EffectDurations[i] = result.Effects[i].Duration;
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
    private static int Incap(int count, int* dies, int* seconds)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            (bool kills, *seconds) = rules.Incap(count);
            *dies = kills ? 1 : 0;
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
            Pool = data->Pool != null && mPools.TryGetValue(TextOf(data->Pool), out Pool pool) ? pool : null,
            Effects = effects
        };
    }

    private static Combatant SideOf(in SideData data) => new()
    {
        Kind = mKinds.GetValueOrDefault(TextOf(data.Kind), CombatantKind.Creature),
        Posture = mPostures.GetValueOrDefault(TextOf(data.Posture), Posture.Other),
        ToHit = data.ToHit >= 0 ? data.ToHit : null,
        ArmorRating = data.ArmorRating,
        SkillMods = PairsOf(data.SkillMods, data.SkillModCount),
        Armor = PairsOf(data.Armor, data.ArmorCount),
        Buffs = PairsOf(data.Buffs, data.BuffCount),
        States = PairsOf(data.States, data.StateCount).Keys
    };

    private static CombatWeapon WeaponOf(in WeaponData data) => new()
    {
        Group = mGroups.GetValueOrDefault(TextOf(data.Group), WeaponGroup.Other),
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
        WoundChance = data.WoundChance
    };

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
