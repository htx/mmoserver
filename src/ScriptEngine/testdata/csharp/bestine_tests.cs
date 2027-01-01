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
        string Next(double day) => (ContestRules.Next(start, half, half, start.AddDays(day)) - start).TotalDays.ToString(System.Globalization.CultureInfo.InvariantCulture);
        Raise(new ScriptEvent("clock", 1).With("next", string.Join(' ', Next(10), Next(20), Next(31), Next(44.5), Next(45), Next(400)))
            .With("pages", string.Join(' ', new[] { 15, 7.5, 6, 3, 1.5, .5, .1, .01, -1 }.Select(d => ContestRules.TimePage(TimeSpan.FromDays(d))))));

        string Elected(params Side[] votes) => string.Join('/', Enumerable.Range(0, 100).Select(_ => ElectionRules.Winner(votes, dice)).Distinct().Order());
        Raise(new ScriptEvent("elected", 1).With("who", string.Join(' ', Elected(Side.Visalis), Elected(Side.Trenwell, Side.Visalis, Side.Trenwell), Elected(Side.Trenwell, Side.Visalis), Elected()))
            .With("other", $"{ElectionRules.Other(Side.Visalis)} {ElectionRules.Other(Side.Trenwell)} {ElectionRules.Other(Side.None)}")
            .With("pages", string.Join(' ', new[] { 16, 10, 5, 3, 1.5, .5, .1, .01, -1 }.Select(d => ElectionRules.TimePage(TimeSpan.FromDays(d))))));
        int[] things = new int[3];
        for (int i = 0; i < 10000; i++)
        {
            things[ElectionRules.Pick([(0, 75), (1, 24), (2, 1)], dice)]++;
        }
        Raise(new ScriptEvent("rewards", 1).With("common", things[0]).With("rare", things[1]).With("rarest", things[2]));
        int Hello(bool open, Side office, Voter voter, bool owed = false) => ElectionRules.Greeting(Side.Visalis, open, office, voter, owed);
        Raise(new ScriptEvent("greetings", 1).With("pages", string.Join(' ', Hello(false, Side.Trenwell, new()), Hello(false, Side.Visalis, new(Side.Trenwell)), Hello(true, Side.Visalis, new()), Hello(true, Side.None, new(Side.Trenwell)),
            Hello(true, Side.None, new(Side.Trenwell, Side.Visalis)), Hello(true, Side.None, new(Side.Visalis)), Hello(true, Side.None, new(Side.Visalis, Vote: Side.Visalis)), Hello(true, Side.None, new(Side.Visalis, Vote: Side.Trenwell)),
            Hello(true, Side.None, new(), true), Hello(true, Side.None, new(Side.Visalis, Vote: Side.Visalis), true))));
        Search[] all = Enum.GetValues<Search>();
        Raise(new ScriptEvent("errands", 1).With("found", string.Concat(all.Select(a => ErrandRules.MayFind(a) ? 1 : 0))).With("work", string.Join(' ', Enum.GetValues<Hunt>().Select(ErrandRules.HowItGoes)))
            .With("historian", string.Concat(all.Select(a => ErrandRules.Historian(true, a, false, false))) + " " + ErrandRules.Historian(true, Search.On, true, false) + ErrandRules.Historian(true, Search.On, false, true) + ErrandRules.Historian(false, Search.On, true, true))
            .With("contact", string.Concat(all.Select(a => ErrandRules.Contact(true, a, true))) + " " + ErrandRules.Contact(false, Search.Shown, true) + ErrandRules.Contact(true, Search.Shown, false) + ErrandRules.Contact(false, Search.None, false))
            .With("informant", string.Concat(all.Select(a => ErrandRules.Informant(a, true))) + " " + ErrandRules.Informant(Search.Shown, false)));
        return Task.CompletedTask;
    }
}
