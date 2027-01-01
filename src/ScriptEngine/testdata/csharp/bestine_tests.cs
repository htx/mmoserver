using Scripts.Quests.Bestine;

namespace Scripts.Tests;

// What park_unittest.cc starts: the rules of the museum's contests (data/script/quests/bestine/rules.cs).

[Script("test/museum_rules")]
public sealed class MuseumRulesTest : Script
{
    protected override Task Run()
    {
        Random dice = new(7);
        int[][] draws = [.. Enumerable.Range(0, 300).Select(_ => ContestRules.Draw(dice))];
        Raise(new ScriptEvent("draws", 1).With("good", draws.Count(d => d.Length == 3 && d.Distinct().Count() == 3 && d.All(a => a is >= 1 and <= 6) && d.SequenceEqual(d.Order())))
            .With("kinds", draws.Select(d => string.Concat(d)).Distinct().Count()));

        int[] three = [2, 4, 5];
        string Winners(params int[] votes) => string.Concat(Enumerable.Range(0, 200).Select(_ => ContestRules.Winner(three, votes, dice)).Distinct().Order());
        Raise(new ScriptEvent("winners", 1).With("who", string.Join(' ', Winners(4), Winners(2, 2, 5), Winners(2, 5, 2, 5, 4), Winners(), Winners(1, 1, 1, 5))));

        Painting[] his = [new("a", 1, 0), new("b", 1, 0), new("c", 1, 0)];
        string Pictures(params string[] shown) => string.Concat(Enumerable.Range(0, 200).Select(_ => ContestRules.Picture(his, shown, dice)).Distinct().Order());
        Raise(new ScriptEvent("pictures", 1).With("which", string.Join(' ', Pictures(), Pictures("a"), Pictures("b", "a", "x"), Pictures("c", "a", "b"), Pictures("a", "b", "c", "a"))));

        DateTimeOffset start = DateTimeOffset.UnixEpoch;
        TimeSpan half = TimeSpan.FromDays(15);
        string Next(double day) => (ContestRules.Next(new Contest(1, start, three), half, half, start.AddDays(day)) - start).TotalDays.ToString(System.Globalization.CultureInfo.InvariantCulture);
        Raise(new ScriptEvent("clock", 1).With("next", string.Join(' ', Next(10), Next(20), Next(31), Next(44.5), Next(45), Next(400)))
            .With("pages", string.Join(' ', new[] { 15, 7.5, 6, 3, 1.5, .5, .1, .01, -1 }.Select(d => ContestRules.TimePage(TimeSpan.FromDays(d))))));
        return Task.CompletedTask;
    }
}
