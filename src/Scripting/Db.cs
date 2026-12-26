using System.Globalization;
using System.Text;

namespace Mmo.Scripting;

/// <summary>A row of an answer; columns count from 0. NULL reads as 0 or "".</summary>
public sealed class Row(string?[] fields)
{
    public string Text(int column) => fields[column] ?? "";
    public int Int(int column) => (int)Number(column);
    public bool IsNull(int column) => fields[column] == null;
    public ulong Id(int column) => ulong.TryParse(fields[column], out ulong id) ? id : 0;
    public double Number(int column) =>
        double.TryParse(fields[column], NumberStyles.Float, CultureInfo.InvariantCulture, out double number) ? number : 0;
}

/// <summary>
/// The server's database. Write the values into the text, they are quoted:
/// <c>await Db.Query($"SELECT step FROM {Db.Table("progress")} WHERE character_id = {player.Id}")</c>
/// </summary>
public static class Db
{
    /// <summary>A name that goes into the text as it is.</summary>
    public readonly record struct Name(string Text);

    // One after the other: the zone has several connections, on which a later
    // one could overtake.
    private static readonly Queue<(string Sql, TaskCompletionSource<IReadOnlyList<Row>> Answer)> mQueries = [];
    private static ulong mAsked;

    /// <summary>A table of the galaxy's database.</summary>
    public static Name Table(string name) => new($"{Zone.Call("database").Text}.{name}");

    /// <summary>
    /// The rows of an answer; none if the database refused (the zone's log says
    /// why). Everything scripts ask and tell the database happens in its order.
    /// </summary>
    public static Task<IReadOnlyList<Row>> Query(FormattableString sql)
    {
        ScriptHost.CheckThread();
        TaskCompletionSource<IReadOnlyList<Row>> answer = new();
        mQueries.Enqueue((Sql(sql), answer));
        if (mQueries.Count == 1)
        {
            Next();
        }
        return answer.Task;
    }

    /// <summary>For what has no answer: INSERT, UPDATE, DELETE.</summary>
    public static void Execute(FormattableString sql) => _ = Query(sql);

    private static void Next()
    {
        if (mQueries.TryPeek(out var next))
        {
            Zone.Call("query", ++mAsked, next.Sql);
        }
    }

    internal static void Answered(ulong query, IReadOnlyList<Row> rows)
    {
        if (query == mAsked && mQueries.TryDequeue(out var answered))
        {
            Next();
            answered.Answer.TrySetResult(rows);
        }
    }

    internal static string Sql(FormattableString sql) =>
        string.Format(CultureInfo.InvariantCulture, sql.Format, [.. sql.GetArguments().Select(Quoted)]);

    private static object Quoted(object? value) => value switch
    {
        null => "NULL",
        Name name => name.Text,
        string text => Quote(text),
        bool yes => yes ? "1" : "0",
        Enum number => Convert.ToInt64(number).ToString(CultureInfo.InvariantCulture),
        IFormattable number and (int or uint or long or ulong or short or ushort or byte or sbyte or float or double or decimal)
            => number.ToString(null, CultureInfo.InvariantCulture),
        _ => throw new ArgumentException($"A {value.GetType().Name} cannot be written into a query")
    };

    private static string Quote(string text)
    {
        StringBuilder quoted = new("'");
        foreach (char c in text)
        {
            quoted.Append(c switch
            {
                '\0' => "\\0",
                '\n' => "\\n",
                '\r' => "\\r",
                '\x1a' => "\\Z",
                '\\' or '\'' or '"' => $"\\{c}",
                _ => c.ToString()
            });
        }
        return quoted.Append('\'').ToString();
    }
}
