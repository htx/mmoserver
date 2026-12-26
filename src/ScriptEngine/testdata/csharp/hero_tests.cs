using Scripts.Quests.Hero;

namespace Scripts.Tests;

// What hero_of_tatooine_unittest.cc starts.

/// <summary>Many of the smugglers' puzzles: each has to have one answer, and that is the thief.</summary>
[Script("test/liars")]
public sealed class LiarsTest : Script
{
    protected override Task Run()
    {
        const int Puzzles = 2000;
        int solved = 0, named = 0;
        HashSet<string> places = [], first = [];
        for (int seed = 0; seed < Puzzles; seed++)
        {
            Random dice = new(seed);
            string[] names = Liars.NewNames(5, dice);
            Liars liars = new(names, dice);
            named += names.Distinct().Count() == 5 && names.Order().SequenceEqual(liars.Names.Order()) ? 1 : 0;

            Liars.Statement[] says = [.. liars.Names.Select(liars.Of)];
            // each kind of statement once, and nobody speaks of himself
            bool whole = says.Select(s => s.Text).Order().SequenceEqual([1, 2, 3, 4, 5])
                && liars.Names.Zip(says).All(p => p.Second.Target != p.First && p.Second.Other != p.First && p.Second.You != p.First);
            string[] thieves = [.. liars.Names.Where(liars.IsThief)];
            solved += whole && thieves.Length == 1 && liars.Suspects() is [string only] && only == thieves[0] ? 1 : 0;
            places.Add($"{liars.Names.ToList().IndexOf(thieves[0])}");
            first.Add($"{says[0].Text}");
        }
        Raise(new ScriptEvent("liars", 1).With("puzzles", Puzzles).With("solved", solved).With("named", named)
            .With("places", places.Count).With("first", first.Count).With("stranger", new Liars(Liars.NewNames(5, new Random(1)), new Random(1)).Of("nobody").Text));
        return Task.CompletedTask;
    }
}

/// <summary>How long the ring waits, in words.</summary>
[Script("test/ring_time")]
public sealed class RingTimeTest : Script
{
    protected override Task Run()
    {
        Raise(new ScriptEvent("ring_time", 1)
            .With("day", Ring.Time(TimeSpan.FromHours(23)))
            .With("both", Ring.Time(TimeSpan.FromMinutes(61.5)))
            .With("one", Ring.Time(TimeSpan.FromMinutes(61)))
            .With("minutes", Ring.Time(TimeSpan.FromMinutes(12)))
            .With("seconds", Ring.Time(TimeSpan.FromSeconds(3))));
        return Task.CompletedTask;
    }
}
