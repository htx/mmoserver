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

// 1: done; 0: refused; -1: there are no rules, or they failed.
[StructLayout(LayoutKind.Sequential)]
internal unsafe struct MedicineApi
{
    public int MealSize;
    public delegate* unmanaged<TextPairData*, int, byte*, MealData*, int> Eat;
    public delegate* unmanaged<byte*, double> Most;
    public delegate* unmanaged<double, double, double> SickAgain;
}

internal static unsafe class MedicineHost
{
    internal static MedicineRules? Rules { get; set; }

    internal static void Fill(MedicineApi* api)
    {
        api->Eat = &Eat;
        api->Most = &Most;
        api->SickAgain = &SickAgain;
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

    private static string TextOf(byte* text) => Marshal.PtrToStringUTF8((nint)text) ?? "";

    private static void Write(string text, byte* to)
    {
        int length = Encoding.UTF8.GetBytes(text, new Span<byte>(to, MealData.TextSize - 1));
        to[length] = 0;
    }
}
