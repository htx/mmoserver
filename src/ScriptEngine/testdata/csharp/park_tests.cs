using Scripts.Quests.Nym;
using Scripts.Quests.Warren;

namespace Scripts.Tests;

// What park_unittest.cc starts: the rules of Nym's cards and of the Warren's doors (data/script/quests/nym, warren).

[Script("test/park_rules")]
public sealed class ParkRulesTest : Script
{
    protected override Task Run()
    {
        Card[] cards = Enum.GetValues<Card>();
        Raise(new ScriptEvent("cards", 1)
            .With("all", string.Join(' ', cards.SelectMany(mine => cards.Select(his => DesertDraw.Result(mine, his)))))
            .With("sum", cards.Sum(mine => cards.Sum(his => DesertDraw.Result(mine, his)))));

        Random dice = new(7);
        string[] codes = [.. Enumerable.Range(0, 500).Select(_ => Codes.New(dice))];
        string code = codes[0];
        Raise(new ScriptEvent("codes", 1)
            .With("whole", codes.Count(c => c.Split(' ').Distinct().Count() == 3)).With("different", codes.Distinct().Count())
            .With("said", Codes.IsIn(code, code) ? 1 : 0).With("loudly", Codes.IsIn($"It is: {code.ToUpperInvariant().Replace(" ", ", ")}!", code) ? 1 : 0)
            .With("half", Codes.IsIn(code[..(code.Length / 2)], code) ? 1 : 0).With("none", Codes.IsIn("anything", "") ? 1 : 0)
            .With("other", codes.Count(c => Codes.New(dice, c) == c)));

        TimeSpan At(int minutes) => TimeSpan.FromMinutes(minutes);
        ForATime open = new(At(30));
        List<bool> how = [open.IsOn(At(0)), open.HasEnded(At(0)), open.Begin(At(1)), open.IsOn(At(1)), open.Begin(At(10)), open.IsOn(At(30)), open.HasEnded(At(30)), open.IsOn(At(31)), open.HasEnded(At(31)), open.HasEnded(At(32)), open.Begin(At(40)), open.IsOn(At(69))];
        Raise(new ScriptEvent("open", 1).With("how", string.Concat(how.Select(h => h ? '1' : '0'))));
        return Task.CompletedTask;
    }
}
