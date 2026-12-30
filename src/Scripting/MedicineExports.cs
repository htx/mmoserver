using System.Runtime.InteropServices;
using System.Text;

namespace Mmo.Scripting;

// The medicine rules' half of the tables in src/ScriptEngine/DotNetScripts.h: change both.

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct TextPairData
{
    public byte* Name;
    public byte* Text;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct MealData
{
    public const int MaxAmounts = 8;
    public const int TextSize = 64;

    public double Food;
    public double Drink;
    public double Lasts;
    public double Amount;
    public double Second;
    public double DownerLasts;
    public double DownerFalls;
    public int Same;
    public int Uses;
    public int OutlivesDeath;
    public int Effect;
    public int OwnWords;
    public int AmountCount;
    public fixed int Amounts[MaxAmounts];
    public fixed byte Names[MaxAmounts * TextSize];
    public fixed byte Family[TextSize];         // empty: no buff
    public fixed byte InTheWay[TextSize];
    public fixed byte Refused[TextSize];
    public fixed byte Says[TextSize];
    public fixed byte About[TextSize];
    public fixed byte Icon[TextSize];
    public fixed byte Downer[TextSize];         // empty: none
    public fixed byte DownerIcon[TextSize];
}

// In the order of Healing.
[StructLayout(LayoutKind.Sequential)]
internal struct HealingData
{
    public double Power;
    public double Skill;
    public double Place;
    public double Fatigue;
    public double Roll;
}

// 1: done; 0: refused; -1: there are no rules, or they failed. Amounts: below 0 if so.
[StructLayout(LayoutKind.Sequential)]
internal unsafe struct MedicineApi
{
    public int MealSize;
    public delegate* unmanaged<TextPairData*, int, byte*, MealData*, int> Eat;
    public delegate* unmanaged<byte*, double> Most;
    public delegate* unmanaged<double, double, double> SickAgain;
    public int HealingSize;
    public delegate* unmanaged<int, double, int*, int> HealingCost;     // mind, wounds, fatigue, wounds of mind
    public delegate* unmanaged<int, HealingData*, double> Heals;
    public delegate* unmanaged<int, double, double, double> HealingWait;
    public delegate* unmanaged<double, double, double> HealingRange;
    public delegate* unmanaged<int, double, double> HealingExperience;
    public delegate* unmanaged<int, byte*, double> PlaceRating;
    // interval, wound, fatigue, how much damage and wounds grow; returns the number of ticks
    public delegate* unmanaged<int, double, double, double, double*, int> Lasting;
    // potency; the target's resistance by skill, by medicine and by food
    public delegate* unmanaged<double, double, double, double, double> LastingChance;
    public delegate* unmanaged<byte*, double> Figure;
}

internal static unsafe class MedicineHost
{
    internal static MedicineRules? Rules { get; set; }

    internal static void Fill(MedicineApi* api)
    {
        api->Eat = &Eat;
        api->Most = &Most;
        api->SickAgain = &SickAgain;
        api->HealingCost = &HealingCost;
        api->Heals = &Heals;
        api->HealingWait = &HealingWait;
        api->HealingRange = &HealingRange;
        api->HealingExperience = &HealingExperience;
        api->PlaceRating = &PlaceRating;
        api->Lasting = &Lasting;
        api->LastingChance = &LastingChance;
        api->Figure = &Figure;
    }

    [UnmanagedCallersOnly]
    private static int Eat(TextPairData* attributes, int count, byte* species, MealData* data)
    {
        if (Rules is not { } rules)
        {
            return -1;
        }
        try
        {
            Dictionary<string, string> values = new(count);
            for (int i = 0; i < count; i++)
            {
                values[TextOf(attributes[i].Name)] = TextOf(attributes[i].Text);
            }
            Meal meal = rules.Eat(new Food(values), TextOf(species));
            if (meal.Refused != null)
            {
                Write(meal.Refused, data->Refused);
                return 0;
            }
            (data->Food, data->Drink) = (meal.Food, meal.Drink);
            (data->Effect, data->Amount, data->Second) = ((int)meal.Effect, meal.Amount, meal.Second);
            Write(meal.Says?.Key ?? "", data->Says);
            Write(meal.Says?.About ?? "", data->About);
            data->OwnWords = meal.OwnWords ? 1 : 0;
            if (meal.Buff is { } buff)
            {
                if (buff.Amounts.Count > MealData.MaxAmounts)
                {
                    throw new InvalidOperationException($"{buff.Family} gives more than {MealData.MaxAmounts} things");
                }
                Write(buff.Family, data->Family);
                Write(buff.InTheWay, data->InTheWay);
                (data->Same, data->Uses, data->Lasts) = ((int)buff.Same, buff.Uses, buff.Lasts);
                data->OutlivesDeath = buff.OutlivesDeath ? 1 : 0;
                Write(buff.Icon, data->Icon);
                if (buff.Downer is { } downer)
                {
                    Write(downer.Name, data->Downer);
                    Write(downer.Icon, data->DownerIcon);
                    (data->DownerLasts, data->DownerFalls) = (downer.Lasts, downer.Falls);
                }
                foreach ((string name, int amount) in buff.Amounts)
                {
                    Write(name, data->Names + data->AmountCount * MealData.TextSize);
                    data->Amounts[data->AmountCount++] = amount;
                }
            }
            return 1;
        }
        catch (Exception e)
        {
            ScriptHost.Log(LogLevel.Error, $"The medicine rules failed: {e}");
            return -1;
        }
    }

    [UnmanagedCallersOnly]
    private static double Most(byte* attribute)
    {
        try
        {
            return Rules?.Most(TextOf(attribute)) ?? double.PositiveInfinity;
        }
        catch (Exception e)
        {
            ScriptHost.Log(LogLevel.Error, $"The medicine rules failed: {e}");
            return double.PositiveInfinity;
        }
    }

    [UnmanagedCallersOnly]
    private static double Figure(byte* name)
    {
        string asked = TextOf(name);
        return Ask(rules => rules.Figure(asked));
    }

    [UnmanagedCallersOnly]
    private static double SickAgain(double whether, double when)
    {
        try
        {
            return Rules?.SickAgain(whether, when) ?? 0;
        }
        catch (Exception e)
        {
            ScriptHost.Log(LogLevel.Error, $"The medicine rules failed: {e}");
            return 0;
        }
    }

    [UnmanagedCallersOnly]
    private static int HealingCost(int treatment, double fatigue, int* cost)
    {
        HealingCost? asked = null;
        Ask(rules =>
        {
            asked = rules.HealingCost((Treatment)treatment, fatigue);
            return 1;
        });
        if (asked == null)
        {
            return -1;
        }
        (cost[0], cost[1], cost[2], cost[3]) = asked;
        return 1;
    }

    [UnmanagedCallersOnly]
    private static double Heals(int treatment, HealingData* data)
    {
        Healing healing = new() { Power = data->Power, Skill = data->Skill, Place = data->Place, Fatigue = data->Fatigue, Roll = data->Roll };
        return Ask(rules => rules.Heals((Treatment)treatment, healing));
    }

    [UnmanagedCallersOnly]
    private static double HealingWait(int treatment, double speed, double less) =>
        Ask(rules => rules.HealingWait((Treatment)treatment, speed, less));

    [UnmanagedCallersOnly]
    private static double HealingRange(double range, double skill) =>
        Ask(rules => rules.HealingRange(range, skill));

    [UnmanagedCallersOnly]
    private static double HealingExperience(int treatment, double healed) =>
        Ask(rules => rules.HealingExperience((Treatment)treatment, healed));

    [UnmanagedCallersOnly]
    private static double PlaceRating(int site, byte* template)
    {
        string name = TextOf(template);
        return Ask(rules => rules.PlaceRating((HealingSite)site, name));
    }

    [UnmanagedCallersOnly]
    private static int Lasting(int kind, double strength, double seconds, double interval, double* data)
    {
        LastingTicks ticks = default;
        if (Ask(rules =>
            {
                ticks = rules.Lasting((LastingKind)kind, strength, seconds, interval);
                return 1;
            }) < 0)
        {
            return -1;
        }
        (data[0], data[1], data[2], data[3], data[4]) = (ticks.Interval, ticks.Wound, ticks.Fatigue, ticks.DamageGrows, ticks.WoundsGrow);
        return ticks.Count;
    }

    [UnmanagedCallersOnly]
    private static double LastingChance(double potency, double skill, double medicine, double food) =>
        Ask(rules => rules.LastingChance(potency, new Resistance(skill, medicine, food)));

    // Below 0: there are no rules, or they failed.
    private static double Ask(Func<MedicineRules, double> question)
    {
        try
        {
            return Rules is { } rules ? question(rules) : -1;
        }
        catch (Exception e)
        {
            ScriptHost.Log(LogLevel.Error, $"The medicine rules failed: {e}");
            return -1;
        }
    }

    private static string TextOf(byte* text) => Marshal.PtrToStringUTF8((nint)text) ?? "";

    private static void Write(string text, byte* to)
    {
        int length = Encoding.UTF8.GetBytes(text, new Span<byte>(to, MealData.TextSize - 1));
        to[length] = 0;
    }
}
