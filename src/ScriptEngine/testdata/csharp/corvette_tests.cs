using Scripts.Quests.Corvette;

namespace Scripts.Tests;

// What park_unittest.cc starts: the rules of the Corellian Corvette (data/script/quests/corvette/rules.cs).

[Script("test/corvette_rules")]
public sealed class CorvetteRulesTest : Script
{
    protected override Task Run()
    {
        int[] papers = [1, 2, 3];
        // at each place each paper; for the same player another time another one
        Raise(new ScriptEvent("papers", 1)
            .With("all", Enumerable.Range(0, 6).Count(n => Enumerable.Range(0, 3).Select(place => Papers.At(papers, place, 17, n)).Distinct().Count() == 3))
            .With("right_first", Enumerable.Range(0, 6).Count(n => Papers.At(papers, 0, 17, n) == 1))
            .With("orders", Enumerable.Range(0, 6).Select(n => string.Concat(Enumerable.Range(0, 3).Select(place => Papers.At(papers, place, 17, n)))).Distinct().Count())
            .With("missions", Mission.All.Count).With("places", Mission.All.SelectMany(m => m.Places).Select(p => p.Thing).Distinct().Count())
            .With("badges", Mission.All.Select(m => m.Badge).Distinct().Count())
            .With("found", Mission.All.Count(m => Mission.Find(m.Quest.Name) == m)));

        static string Runs(Work work, params (Setting, int)[] steps)
        {
            ShipState ship = new(work, new Random(1));
            return string.Concat(steps.Select(s => ship.Set(s.Item1, s.Item2) ? '1' : '0')) + (ship.IsDone ? "+" : "-") + ship.SettingOf(Setting.Engine);
        }
        Raise(new ScriptEvent("engines", 1).With("how", string.Join(' ',
            Runs(Work.Destroy, (Setting.Fuel, 80), (Setting.Hyperdrive, 20), (Setting.Engine, 25)),
            Runs(Work.Destroy, (Setting.Engine, 25)),
            Runs(Work.Destroy, (Setting.Fuel, 80), (Setting.Engine, 25), (Setting.Hyperdrive, 20), (Setting.Engine, 25)),
            Runs(Work.Destroy, (Setting.Fuel, 80), (Setting.Hyperdrive, 20), (Setting.Engine, 75)),
            Runs(Work.Rescue, (Setting.Fuel, 80), (Setting.Hyperdrive, 20), (Setting.Engine, 25)))));

        ShipState rescue = new(Work.Rescue, new Random(2)), hunt = new(Work.Assassin, new Random(2));
        string freed = string.Concat(new ulong[] { 7, 7, 8, 9, 9 }.Select(p => rescue.Free(p, 3) ? '1' : '0'));
        string code = rescue.CodeOf(ShipState.Bridge);
        Raise(new ScriptEvent("doors", 1).With("freed", freed + (rescue.IsDone ? "+" : "-")).With("officer", $"{rescue.OfficerDied()} {hunt.OfficerDied()} {hunt.OfficerDied()}")
            .With("codes", string.Join(' ', rescue.Fits(ShipState.Bridge, code), rescue.Fits(ShipState.Bridge, $" {code}#"), rescue.Fits(ShipState.Bridge, ""), rescue.Fits(ShipState.Port, code), rescue.Fits(ShipState.MeetingRoom, code), code.Length))
            .With("open", $"{rescue.IsOpen(ShipState.Bridge)} {rescue.Open(ShipState.Bridge)} {rescue.Open(ShipState.Bridge)} {rescue.IsOpen(ShipState.Bridge)}")
            .With("taken", $"{rescue.Take(1)} {rescue.Take(1)} {rescue.Take(2)}"));

        List<string> said = [];
        for (int left = 3600; left > 0; left--)
        {
            if (Clock.Says(TimeSpan.FromSeconds(left), TimeSpan.FromSeconds(left - 1)) is { } words)
            {
                said.Add(words["timer_".Length..]);
            }
        }
        Raise(new ScriptEvent("clock", 1).With("said", string.Join(' ', said)).With("late", Clock.Says(TimeSpan.FromSeconds(70), TimeSpan.FromSeconds(8)) ?? "-"));

        Random dice = new(4);
        int plants = Enumerable.Range(0, 100000).Count(_ => Loot.Pick(dice.NextDouble()).Type == Things.PowerPlant);
        Raise(new ScriptEvent("loot", 1).With("sum", Loot.Sum).With("plants", Math.Round(plants / 1000.0)).With("first", Loot.Pick(0).Type == Things.PowerPlant ? 1 : 0).With("last", Loot.Pick(0.99999).Family));
        return Task.CompletedTask;
    }
}
