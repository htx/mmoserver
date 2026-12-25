using System.Runtime.InteropServices;
using System.Text;

namespace Mmo.Scripting;

// The two tables of functions the zone and the scripts give each other. Their
// other half is src/ScriptEngine/DotNetScripts.h: change both.

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct EventField
{
    public byte* Key;
    public byte* Text;          // null: a number
    public double Number;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct EventData
{
    public byte* Name;
    public ulong Subject;
    public ulong Source;
    public EventField* Fields;
    public int Count;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ValueData
{
    public int Kind;                // ValueKind
    public int Unused;
    public ulong Integer;
    public double Number;
    public byte* Text;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct NativeApi
{
    public int Size;
    public uint PlanetId;
    public byte* Planet;
    public delegate* unmanaged<int, byte*, void> Log;
    public delegate* unmanaged<EventData*, void> RaiseEvent;
    public delegate* unmanaged<byte*, int> Find;
    public delegate* unmanaged<int, ValueData*, int, ValueData*, int> Call;
}

[StructLayout(LayoutKind.Sequential)]
internal unsafe struct ManagedApi
{
    public int Size;
    public delegate* unmanaged<byte*, int> Run;
    public delegate* unmanaged<EventData*, void> Event;
    public delegate* unmanaged<ulong, void> Tick;
    public delegate* unmanaged<void> Stop;
    public delegate* unmanaged<int, ulong*, int, long*, int> Ask;
    public delegate* unmanaged<ulong, int, int, byte**, void> Rows;
    public CombatApi Combat;
    public MedicineApi Medicine;
}

/// <summary>What the zone calls. No exception may leave these.</summary>
public static unsafe class Exports
{
    // 0: ready. 1: the zone's half is of another version.
    [UnmanagedCallersOnly]
    internal static int Start(byte* directory, NativeApi* zone, ManagedApi* scripts)
    {
        if (zone->Size != sizeof(NativeApi) || scripts->Size != sizeof(ManagedApi)
            || scripts->Combat.AttackSize != sizeof(AttackData) || scripts->Combat.OutcomeSize != sizeof(OutcomeData)
            || scripts->Medicine.MealSize != sizeof(MealData) || scripts->Medicine.HealingSize != sizeof(HealingData))
        {
            return 1;
        }
        ScriptHost.Zone = *zone;
        World.PlanetId = zone->PlanetId;
        World.Planet = TextOf(zone->Planet);
        scripts->Run = &Run;
        scripts->Event = &Event;
        scripts->Tick = &Tick;
        scripts->Stop = &Stop;
        scripts->Ask = &Ask;
        scripts->Rows = &Rows;
        CombatHost.Fill(&scripts->Combat);
        MedicineHost.Fill(&scripts->Medicine);
        string from = TextOf(directory);
        ScriptHost.Enter(() => ScriptHost.Start(from));
        return 0;
    }

    [UnmanagedCallersOnly]
    private static int Run(byte* path)
    {
        string script = TextOf(path);
        bool found = false;
        ScriptHost.Enter(() => found = ScriptHost.Run(script));
        return found ? 1 : 0;
    }

    [UnmanagedCallersOnly]
    private static void Event(EventData* data)
    {
        ScriptEvent e = new(TextOf(data->Name), data->Subject, data->Source);
        for (int i = 0; i < data->Count; i++)
        {
            EventField field = data->Fields[i];
            if (field.Text != null)
            {
                e.With(TextOf(field.Key), TextOf(field.Text));
            }
            else
            {
                e.With(TextOf(field.Key), field.Number);
            }
        }
        ScriptHost.Enter(() => ScriptHost.Event(e));
    }

    [UnmanagedCallersOnly]
    private static void Tick(ulong now) => ScriptHost.Enter(() => ScriptHost.Tick(now));

    [UnmanagedCallersOnly]
    private static void Stop() => ScriptHost.Enter(ScriptHost.Stop);

    [UnmanagedCallersOnly]
    private static int Ask(int question, ulong* values, int count, long* answer)
    {
        ulong[] asked = new ReadOnlySpan<ulong>(values, count).ToArray();
        long? given = null;
        ScriptHost.Enter(() => given = ScriptHost.Ask((Question)question, asked));
        *answer = given ?? 0;
        return given.HasValue ? 1 : 0;
    }

    [UnmanagedCallersOnly]
    private static void Rows(ulong query, int columns, int rows, byte** cells)
    {
        Row[] all = new Row[rows];
        for (int row = 0; row < rows; row++)
        {
            string?[] fields = new string?[columns];
            for (int column = 0; column < columns; column++)
            {
                fields[column] = Marshal.PtrToStringUTF8((nint)cells[row * columns + column]);
            }
            all[row] = new Row(fields);
        }
        ScriptHost.Enter(() => Db.Answered(query, all));
    }

    internal static int Find(string name)
    {
        fixed (byte* bytes = BytesOf(name))
        {
            return ScriptHost.Zone.Find(bytes);
        }
    }

    internal static Value Call(int function, ReadOnlySpan<Value> values)
    {
        ValueData* data = stackalloc ValueData[values.Length];
        Span<GCHandle> pinned = stackalloc GCHandle[values.Length];
        int texts = 0;
        try
        {
            for (int i = 0; i < values.Length; i++)
            {
                data[i] = new ValueData { Kind = (int)values[i].Kind, Integer = values[i].Integer, Number = values[i].Number };
                if (values[i].Kind == ValueKind.Text)
                {
                    pinned[texts] = GCHandle.Alloc(BytesOf(values[i].Text), GCHandleType.Pinned);
                    data[i].Text = (byte*)pinned[texts++].AddrOfPinnedObject();
                }
            }
            ValueData answer = default;
            bool done = ScriptHost.Zone.Call(function, data, values.Length, &answer) != 0;
            Value given = (ValueKind)answer.Kind switch
            {
                ValueKind.Integer => answer.Integer,
                ValueKind.Number => answer.Number,
                ValueKind.Text => TextOf(answer.Text),
                _ => default
            };
            return done ? given : throw new InvalidOperationException(given.Text);
        }
        finally
        {
            for (int i = 0; i < texts; i++)
            {
                pinned[i].Free();
            }
        }
    }

    // From any thread: the zone's log and its queue of events are locked.
    internal static void Log(LogLevel level, string text)
    {
        fixed (byte* bytes = BytesOf(text))
        {
            ScriptHost.Zone.Log((int)level, bytes);
        }
    }

    internal static void Raise(ScriptEvent e)
    {
        List<GCHandle> pinned = [];
        byte* Pin(string text)
        {
            GCHandle handle = GCHandle.Alloc(BytesOf(text), GCHandleType.Pinned);
            pinned.Add(handle);
            return (byte*)handle.AddrOfPinnedObject();
        }
        try
        {
            EventField[] fields = new EventField[e.Fields.Count];
            int count = 0;
            foreach ((string key, object value) in e.Fields)
            {
                fields[count++] = new EventField
                {
                    Key = Pin(key),
                    Text = value is string text ? Pin(text) : null,
                    Number = value is double number ? number : 0
                };
            }
            fixed (EventField* first = fields)
            {
                EventData data = new() { Name = Pin(e.Name), Subject = e.Subject, Source = e.Source, Fields = first, Count = count };
                ScriptHost.Zone.RaiseEvent(&data);
            }
        }
        finally
        {
            pinned.ForEach(handle => handle.Free());
        }
    }

    private static string TextOf(byte* text) => Marshal.PtrToStringUTF8((nint)text) ?? "";

    private static byte[] BytesOf(string text) => Encoding.UTF8.GetBytes(text + '\0');
}
