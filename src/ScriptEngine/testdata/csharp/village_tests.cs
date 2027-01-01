using System.Reflection;
using Scripts.Jedi;

namespace Scripts.Tests;

// What village_unittest.cc starts: the rules of the Village of Aurilia (data/script/jedi).

/// <summary>How much of the Force somebody feels, by his badges or by the secret professions; and the wait for the old man.</summary>
[Script("test/force_levels")]
public sealed class ForceLevelsTest : Script
{
    protected override Task Run()
    {
        Dictionary<string, int> needs = new() { ["master"] = 1, ["content"] = 5, ["exploration_jedi"] = 3, ["exploration_dangerous"] = 2, ["exploration_easy"] = 5 };
        int With(int master, int content, int jedi, int dangerous, int easy) => ForceRules.Level(new Dictionary<string, int>
        {
            ["master"] = master, ["content"] = content, ["exploration_jedi"] = jedi, ["exploration_dangerous"] = dangerous, ["exploration_easy"] = easy, ["another"] = 40
        }, needs);
        Raise(new ScriptEvent("levels", 1)
            .With("none", ForceRules.Level(new Dictionary<string, int>(), needs)).With("seven", With(1, 1, 0, 0, 5)).With("eight", With(1, 2, 0, 0, 5)).With("eleven", With(1, 5, 0, 0, 5))
            .With("content", With(1, 4, 3, 2, 5)).With("master", With(0, 5, 3, 2, 5)).With("all", With(1, 5, 3, 2, 5)).With("more", With(30, 1, 0, 0, 40))
            .With("mastered", string.Join(' ', Enumerable.Range(0, 7).Select(n => ForceRules.Level(n, 5)))).With("needs none", ForceRules.Level(0, 0))
            .With("soonest", ForceRules.Wait(TimeSpan.FromHours(1), TimeSpan.FromDays(3), 0).TotalHours).With("latest", ForceRules.Wait(TimeSpan.FromHours(1), TimeSpan.FromDays(3), 1).TotalHours)
            .With("upside down", ForceRules.Wait(TimeSpan.FromHours(5), TimeSpan.FromHours(1), 0.5).TotalHours)
            .With("phases", string.Join(' ', Enumerable.Range(0, 9).Select(n => ForceRules.PhaseOf((uint)n)))));
        return Task.CompletedTask;
    }
}

/// <summary>The branches, their boxes and what they cost.</summary>
[Script("test/force_boxes")]
public sealed class ForceBoxesTest : Script
{
    protected override Task Run()
    {
        Box[] boxes = [.. Box.All];
        Box Of(string skill) => boxes.Single(b => b.Skill == skill);
        // every box comes after those it needs
        bool order = boxes.Select((box, at) => box.Needs.All(n => Array.FindIndex(boxes, b => b.Skill == n) is >= 0 and var before && before < at)).All(yes => yes);
        Raise(new ScriptEvent("boxes", 1)
            .With("branches", Branch.All.Length).With("quests", Branch.All.Select(b => b.Quest).Distinct().Count())
            .With("a phase", string.Join(' ', Enumerable.Range(1, 4).Select(p => Branch.All.Count(b => b.Phase == p))))
            .With("trees", string.Join(' ', Branch.Trees.Select(t => Branch.All.Where(b => b.Tree == t).Select(b => b.Phase).Distinct().Count())))
            .With("all", boxes.Length).With("points", boxes.Sum(b => b.Points)).With("order", order ? 1 : 0)
            .With("novice", Of("force_sensitive_combat_prowess_novice").Cost).With("branch", Enumerable.Range(1, 4).Sum(n => Of($"force_sensitive_combat_prowess_melee_speed_0{n}").Cost))
            .With("master needs", string.Join(' ', Of("force_sensitive_heightened_senses_master").Needs.Order())));
        return Task.CompletedTask;
    }
}

/// <summary>Where the bases of the third phase are.</summary>
[Script("test/force_bases")]
public sealed class ForceBasesTest : Script
{
    protected override Task Run()
    {
        int whole = 0, found = 0;
        HashSet<string> first = [];
        for (uint phase = 2; phase < 402; phase += 4)
        {
            uint number = phase;
            string[] letters = [.. Enumerable.Range(0, Bases.Places.Length).Select(p => Bases.LetterAt(p, number))];
            whole += letters.Distinct().Count() == Bases.Places.Length && letters.All(Bases.Letters.Contains) ? 1 : 0;
            found += Enumerable.Range(0, letters.Length).All(p => Bases.PlaceOf(letters[p], number) == p) && Bases.Letters.Count(l => Bases.PlaceOf(l, number) < 0) == Bases.Letters.Length - letters.Length ? 1 : 0;
            first.Add(letters[0]);
        }
        Raise(new ScriptEvent("bases", 1).With("whole", whole).With("found", found).With("first", first.Count).With("unknown", Bases.PlaceOf("nothing", 2)));
        return Task.CompletedTask;
    }
}

/// <summary>The calibrator's games: each has a solution, and none is solved from the start.</summary>
[Script("test/force_puzzles")]
public sealed class ForcePuzzlesTest : Script
{
    protected override Task Run()
    {
        const int Games = 300;
        int triangles = 0, unsolved = 0, sliders = 0, kept = 0;
        for (int i = 0; i < Games; i++)
        {
            Triangles game = new();
            unsolved += game.IsSolved ? 0 : 1;
            // OK alone changes nothing
            game.Play(new WindowAnswer(6, []));
            kept += game.IsSolved ? 0 : 1;
            triangles += Solve(game, 6) ? 1 : 0;
            foreach (Sliders one in (Sliders[])[new Bars(), new Graph(), new Shades()])
            {
                int[] wanted = (int[])typeof(Sliders).GetField("mWanted", BindingFlags.NonPublic | BindingFlags.Instance)!.GetValue(one)!;
                one.Play(new WindowAnswer(0, [.. wanted.Select(w => w.ToString())]));
                sliders += one.IsSolved ? 1 : 0;
            }
        }
        Shades wild = new();
        wild.Play(new WindowAnswer(0, ["-5", "4000000000", "what"]));
        Raise(new ScriptEvent("puzzles", 1).With("games", Games).With("unsolved", unsolved).With("kept", kept).With("triangles", triangles).With("sliders", sliders));
        return Task.CompletedTask;
    }

    // Each triangle once or not at all: more makes no difference.
    private static bool Solve(Triangles game, int triangles)
    {
        for (int tried = 0, pressed = 0; tried < 1 << triangles; tried++)
        {
            for (int i = 0; i < triangles; i++)
            {
                if (((tried ^ pressed) >> i & 1) != 0)
                {
                    game.Play(new WindowAnswer(i, []));
                }
            }
            pressed = tried;
            if (game.IsSolved)
            {
                return true;
            }
        }
        return false;
    }
}

/// <summary>The core's wires, the plant and what a medicine is for.</summary>
[Script("test/force_things")]
public sealed class ForceThingsTest : Script
{
    protected override Task Run()
    {
        string Wires(string wires, string answer) => Errands.Test(wires, answer) is var (lit, flickering) ? $"{lit}/{flickering}" : "";
        long day = (long)Keepsakes.Plant.Day.TotalSeconds;
        Keepsakes.Plant well = new(10, 10, 9, 9, 6, 0, 0, 1000), badly = new(20, 0, 3, 18, 2, 0, 0, 1000), liked = new(13, 13, 10, 10, 9, 15, 0, 1000);
        Raise(new ScriptEvent("things", 1)
            .With("right", Wires("ryby", "ryby")).With("moved", Wires("ryby", "yryb")).With("none", Wires("rrrr", "bbbb")).With("once", Wires("rrbb", "rbrr"))
            .With("integrity", string.Join(' ', new[] { 0, 1, 6, 7, 12, 13, 40 }.Select(Errands.Integrity)))
            .With("symptoms", string.Join(' ', new[] { 0, 0.08, 0.09, 0.5, 0.99, 1, 7 }.Select(Jedi.Medicine.SymptomOf)))
            .With("a day", $"{well.Until(1000 + day)}").With("not yet", well.Until(999 + day) == well ? 1 : 0).With("wilts", badly.Until(1000 + 5 * day).IsDead ? 1 : 0)
            .With("fruit", liked.Until(1000 + 3 * day).Fruit).With("a year", liked.Until(1000 + 400 * day).At == 1000 + 400 * day ? 1 : 0)
            .With("again", Keepsakes.Plant.Read($"{well}") == well ? 1 : 0).With("nonsense", Keepsakes.Plant.Read("1 2 three") == null && Keepsakes.Plant.Read("") == null ? 1 : 0));
        return Task.CompletedTask;
    }
}

/// <summary>The order of the trials: all of them once, the lightsaber eighth, another one each time, and where somebody is as one number.</summary>
[Script("test/trials")]
public sealed class TrialsTest : Script
{
    protected override Task Run()
    {
        int[] Order(ulong player, int time) => [.. Enumerable.Range(1, TrialRules.All).Select(n => TrialRules.At(player, time, n))];
        int[] first = Order(8589934593, 1);
        Standing there = new(12, 2, Standing.Ready);
        Raise(new ScriptEvent("trials", 1)
            .With("all", first.Where(t => t >= 0).Distinct().Count()).With("saber", first[TrialRules.Saber - 1]).With("none", TrialRules.At(1, 1, 0) + TrialRules.At(1, 1, 17))
            .With("same", first.SequenceEqual(Order(8589934593, 1)) ? 1 : 0).With("another time", first.SequenceEqual(Order(8589934593, 2)) ? 1 : 0).With("another player", first.SequenceEqual(Order(8589934594, 1)) ? 1 : 0)
            .With("step", there.Step).With("back", Standing.Of(there.Step) == there ? 1 : 0).With("invited", Standing.Of(Standing.Invited).IsOn ? 1 : 0).With("over", Standing.Of(Standing.Rewards).IsOn ? 1 : 0)
            .With("trainers", Enumerable.Range(1, 1000).Select(p => TrialRules.Pick((ulong)p, 146)).Distinct().Count()).With("least", Enumerable.Range(1, 1000).Min(p => TrialRules.Pick((ulong)p, 146)))
            .With("trials", Trials.All.Length));
        return Task.CompletedTask;
    }
}

/// <summary>What crystals turn out to be, of each quality.</summary>
[Script("test/crystals")]
public sealed class CrystalsTest : Script
{
    protected override Task Run()
    {
        Random random = new(7);
        double Best(int quality, string name) => Enumerable.Range(0, 400).SelectMany(_ => CrystalRules.Roll(quality, random.NextDouble)).Where(v => v.Name == name)
            .Select(v => double.Parse(v.Value, System.Globalization.CultureInfo.InvariantCulture)).DefaultIfEmpty().MaxBy(Math.Abs);
        var many = Enumerable.Range(0, 500).Select(_ => CrystalRules.Roll(6, random.NextDouble)).ToList();
        Raise(new ScriptEvent("crystals", 1)
            .With("flawless", Best(6, "maxdamage")).With("poor", Best(0, "maxdamage")).With("speed", Best(6, "attackspeed")).With("force", Best(6, "forcecost"))
            .With("least", many.Min(c => c.Count)).With("twice", many.Count(c => c.Select(v => v.Name).Distinct().Count() != c.Count))
            .With("condition", many.Count(c => c[^1] is not ("condition", var both) || both.Split('/') is not [var left, var whole] || left != whole || int.Parse(whole) is < 700 or > 1400))
            .With("red", CrystalRules.NumberOf("@jedi_spam:saber_color_0")).With("none", CrystalRules.NumberOf("")).With("other", CrystalRules.NumberOf("@jedi_spam:crystal_untuned")));
        return Task.CompletedTask;
    }
}

/// <summary>The trials of a knight: their steps, their order on both sides, and where he hears of them.</summary>
[Script("test/knights")]
public sealed class KnightsTest : Script
{
    protected override Task Run()
    {
        KnightStep[] steps = [new(0, 1, false), new(0, 7, true), new(1, 8, false), new(2, 14, true)];
        uint[] planets = [0, 0, 1, 1, 2, 3, 4, 4, 5];
        int same = 0, other = 0, again = 0;
        for (ulong player = 1; player <= 60; player++)
        {
            for (int n = 1; n <= KnightRules.Count; n++)
            {
                int here = KnightRules.Shrine(player, 1, n, planets);
                same += planets[here] == planets[KnightRules.Shrine(player, 1, n - 1, planets)] ? 1 : 0;
                again += here == KnightRules.Shrine(player, 1, n, planets) ? 1 : 0;
                other += here != KnightRules.Shrine(player, 2, n, planets) ? 1 : 0;
            }
        }
        Raise(new ScriptEvent("knights", 1).With("steps", steps.Count(s => KnightStep.Of(s.Step) == s)).With("invited", KnightStep.Of(KnightStep.Invited).IsOn ? 1 : 0)
            .With("count", KnightRules.Count).With("undecided", KnightRules.At(0, KnightRules.Choice) == null && KnightRules.At(0, 7) != null ? 1 : 0)
            .With("light", KnightRules.At(1, 8)!.Key).With("dark", KnightRules.At(2, 8)!.Key).With("last", KnightRules.At(1, 14) is { Key: "giant_canyon_krayt" } && KnightRules.At(2, 14) is { Key: "giant_canyon_krayt" } && KnightRules.At(1, 15) == null ? 1 : 0)
            .With("same_planet", same).With("again", again).With("other_time", other));
        return Task.CompletedTask;
    }
}

/// <summary>The ranks of the councils: who votes, who wins, what a kill is worth.</summary>
[Script("test/ranks")]
public sealed class RanksTest : Script
{
    protected override Task Run()
    {
        Random random = new(5);
        int Seats(int tier) => Enumerable.Range(1, RankRules.Leader).Where(r => RankRules.Tier(r) == tier).Sum(RankRules.Seats);
        int Voters(int wanted) => Enumerable.Range(0, RankRules.Leader + 1).Count(r => RankRules.MayVote(r, wanted));
        var tie = Enumerable.Range(0, 200).Select(_ => RankRules.Winners([(1UL, 3), (2UL, 3), (3UL, 1)], 1, random.NextDouble)[0]).ToList();
        IReadOnlyList<ulong> two = RankRules.Winners([(1UL, 0), (2UL, 5), (3UL, 2)], 2, random.NextDouble);
        Raise(new ScriptEvent("ranks", 1)
            .With("seats", string.Join(' ', Enumerable.Range(1, 5).Select(Seats))).With("costs", Enumerable.Range(0, RankRules.Leader + 1).Sum(RankRules.Cost))
            .With("skills", string.Join(' ', RankRules.Skill(1, 0), RankRules.Skill(2, 3), RankRules.Skill(1, 10), RankRules.Skill(2, 11)))
            .With("voters_3", Voters(3)).With("voters_8", Voters(8)).With("voters_11", Voters(11)).With("lowest_votes", RankRules.MayVote(0, 1) ? 1 : 0)
            .With("double", RankRules.Weight(3, 3)).With("single", RankRules.Weight(2, 3))
            .With("tie", tie.Distinct().Count()).With("third", tie.Contains(3) ? 1 : 0).With("two", $"{two[0]} {two[1]}").With("waits", RankRules.Winners([(9UL, 0)], 0, random.NextDouble).Count)
            .With("passes", RankRules.Passes(2, 1) ? 1 : 0).With("fails", RankRules.Passes(3, 2) || RankRules.Passes(0, 0) ? 1 : 0)
            .With("kill_lowest", RankRules.KillWorth(0, 0, 750, 250, 5000)).With("kill_leader", RankRules.KillWorth(0, 11, 750, 250, 5000)).With("kill_lower", RankRules.KillWorth(11, 0, 750, 250, 5000))
            .With("kill_other", RankRules.KillWorth(-1, 2, 750, 250, 5000))
            .With("met", RankRules.Score(-5, 4, 2)).With("none", RankRules.Score(-5, 0, 0)).With("missed", RankRules.Score(-5, 3, 1))
            .With("robes", string.Join("", Enumerable.Range(0, 12).Select(RankRules.Robe))).With("clock", RankRules.Clock(TimeSpan.FromSeconds(90061))));
        return Task.CompletedTask;
    }
}
