using Scripts.Quests;
using Scripts.Quests.Laboratory;
using Scripts.Quests.Nym;
using Scripts.Quests.Warren;
using LabThings = Scripts.Quests.Laboratory.Things;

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

/// <summary>The rules of the laboratory's doors, shelves and trash (data/script/quests/laboratory/rules.cs).</summary>
[Script("test/laboratory_rules")]
public sealed class LaboratoryRulesTest : Script
{
    protected override Task Run()
    {
        DoorLock Door(int room) => Locks.All.First(l => l.Room == room);
        Raise(new ScriptEvent("locks", 1)
            .With("right", string.Join(' ', new[] { (4, "32281"), (6, "12872"), (9, "51892"), (31, "86332"), (34, "11380"), (41, "52577"), (43, "78660"), (21, "92126") }.Count(c => Locks.Fits(Door(c.Item1), c.Item2))))
            .With("spaced", Locks.Fits(Door(4), " 322 81\n") ? 1 : 0).With("other", Locks.Fits(Door(6), "32281") ? 1 : 0).With("nothing", Locks.Fits(Door(4), "") ? 1 : 0)
            .With("no_code", Locks.Fits(Door(24), "") || Locks.Fits(Door(24), "12753") ? 1 : 0)
            .With("keys", string.Join(' ', Locks.All.Where(l => l.Key != LabThings.Passkey).Select(l => l.Room)))
            .With("slicing", string.Join(' ', new[] { Locks.SliceChance(false, 4, false), Locks.SliceChance(true, 0, false), Locks.SliceChance(true, 2, false), Locks.SliceChance(true, 4, true) }
                .Select(c => Math.Round(c * 100)))));

        Visits visits = new();
        List<bool> how = [visits.IsOpen(1, 4)];
        visits.Open(1, 4);
        how.AddRange([visits.IsOpen(1, 4), visits.IsOpen(2, 4), visits.IsOpen(1, 6)]);          // only for him, only that one
        visits.Break(1, 6);
        how.Add(visits.IsBroken(1, 6));
        visits.Mend(1, 6);
        how.AddRange([visits.IsBroken(1, 6), visits.Give(1, 1), visits.Give(1, 1), visits.HasGot(1, 1)]);
        visits.Leave(1);
        how.AddRange([visits.IsOpen(1, 4), visits.Give(1, 1)]);
        Raise(new ScriptEvent("visits", 1).With("how", string.Concat(how.Select(h => h ? '1' : '0'))));

        TimeSpan At(int minutes) => TimeSpan.FromMinutes(minutes);
        Searches searches = new(At(30));
        List<bool> found = [searches.Begin(1, 7, At(0)), searches.Begin(1, 7, At(29)), searches.Begin(2, 7, At(29)), searches.Begin(1, 8, At(29)), searches.Begin(1, 7, At(30)), searches.Begin(1, 7, At(31))];
        searches.Forget(1, 7);
        found.Add(searches.Begin(1, 7, At(32)));
        double[] dice = [.. Enumerable.Range(0, 1000).Select(n => n / 1000.0)];
        Raise(new ScriptEvent("finds", 1).With("again", string.Concat(found.Select(f => f ? '1' : '0')))
            .With("trash", string.Join(' ', Enum.GetValues<Find>().Select(f => dice.Count(d => Finds.InTrash(d) == f))))
            .With("shelf", string.Join(' ', dice.GroupBy(Finds.OnShelf).OrderBy(g => g.Key).Select(g => $"{g.Key}:{g.Count()}")))
            .With("relics", dice.Select(Finds.Relic).Distinct().Count()).With("keys", dice.Count(d => Finds.Relic(d) is LabThings.Passkey or LabThings.Datapad or LabThings.EngineersKey)));
        return Task.CompletedTask;
    }
}
