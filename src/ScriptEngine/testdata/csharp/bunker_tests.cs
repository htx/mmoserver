using System.Numerics;
using Scripts.Quests.Bunker;

namespace Scripts.Tests;

// What park_unittest.cc starts: the rules of the Death Watch bunker (data/script/quests/bunker/rules.cs).

[Script("test/bunker_rules")]
public sealed class BunkerRulesTest : Script
{
    protected override Task Run()
    {
        // from every state all valves can be turned on
        int solved = 0;
        for (int state = 0; state < 1 << Valves.Number; state++)
        {
            for (int turns = 0; turns < 1 << Valves.Number; turns++)
            {
                Valves valves = new();
                for (int i = 0; i < Valves.Number; i++)
                {
                    if ((state & 1 << i) != 0)
                    {
                        valves.Turn(i);
                    }
                }
                for (int i = 0; i < Valves.Number; i++)
                {
                    if ((turns & 1 << i) != 0)
                    {
                        valves.Turn(i);
                    }
                }
                if (valves.AreAllOn)
                {
                    solved++;
                    break;
                }
            }
        }
        Valves tripped = new();
        Random dice = new(3);
        int never = Enumerable.Range(0, 300).Count(_ => { tripped.Trip(dice); return tripped.AreAllOn; });
        Valves one = new();
        one.Turn(0);
        Raise(new ScriptEvent("valves", 1).With("solved", solved).With("all_at_once", never).With("neighbours", string.Concat(Enumerable.Range(0, Valves.Number).Select(i => one.IsOn(i) ? '1' : '0'))));

        string Hear(string said) => DroidOrder.Hear(said) is { } o ? $"{o.What}{(o.What == Order.Go ? $"{o.Way.X:0},{o.Way.Y:0}" : "")}" : "-";
        Raise(new ScriptEvent("orders", 1).With("heard", string.Join(' ', new[] { "forward 5", "Go LEFT, 10!", "right 3", "backward 1", "reset", "Detonate.", "forward", "forward 11", "forward 0", "five left", "hello" }.Select(Hear))));

        string At(Vector2 v) => $"{v.X:0.#},{v.Y:0.#}";
        Vector2 way = DroidFloor.Start;
        foreach (string order in new[] { "forward 10", "forward 10", "forward 10", "forward 10", "right 10", "right 10", "right 10", "right 10" })
        {
            way = DroidFloor.Drive(way, DroidOrder.Hear(order)!.Way);
        }
        Raise(new ScriptEvent("drive", 1).With("there", Vector2.Distance(way, DroidFloor.Debris) <= DroidFloor.Blast ? 1 : 0).With("wall", At(DroidFloor.Drive(DroidFloor.Start, new(0, 10))))
            .With("free", At(DroidFloor.Drive(DroidFloor.Start, new(5, 0)))).With("start", DroidFloor.Has(DroidFloor.Start) ? 1 : 0));

        const int helmet = 621, bracer = 529;
        Craft craft = Crafts.DroidEngineer;
        Raise(new ScriptEvent("craft", 1).With("empty", craft.Missing([]).Count).With("full", craft.Missing([helmet, Things.Alum, Things.BinaryLiquid, Things.Coating]).Count)
            .With("refused", string.Join('|', new[] { craft.Refuses([], helmet), craft.Refuses([helmet], bracer), craft.Refuses([Things.Alum], Things.Alum), craft.Refuses([], Things.JetpackBase) }.Select(r => r ?? "ok")))
            .With("jetpack", Crafts.Jetpack.Missing([Things.Alum]).Count).With("named", Crafts.Jetpack.Parts.Concat(craft.Parts).Count(p => Crafts.Named(p) == ""))
            .With("pieces", new[] { Crafts.Tailor, Crafts.Armorsmith, Crafts.DroidEngineer }.SelectMany(c => c.Pieces.Values.Select(p => p.Becomes)).Distinct().Count())
            .With("protection", string.Join(' ', new[] { Crafts.Protection(25, 20, 20), Crafts.Protection(25, 40, 20), Crafts.Protection(35, 60, 20), Crafts.Protection(25, 0, 0), Crafts.Protection(25, 0.1, 20) }.Select(v => v.ToString("0.0", System.Globalization.CultureInfo.InvariantCulture)))));
        return Task.CompletedTask;
    }
}
