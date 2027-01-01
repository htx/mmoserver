using Scripts.Quests.Helper;

namespace Scripts.Tests;

// What park_unittest.cc starts: the rules of the newcomer's helper droid (data/script/quests/helper/tasks.cs).

[Script("test/helper_rules")]
public sealed class HelperRulesTest : Script
{
    protected override Task Run()
    {
        static Profession Of(string name) => HelperRules.Of(name)!;
        Raise(new ScriptEvent("professions", 1)
            .With("tasks", string.Join(' ', HelperRules.Professions.Select(p => p.Last)))
            .With("paid", string.Join(' ', HelperRules.Professions.Select(p => p.Paid(1, true))))
            .With("by_step", string.Join(' ', Enumerable.Range(1, 6).Select(step => Of("medic").Paid(step, false))))
            .With("novice", string.Join(' ', HelperRules.ByNovice("science_medic_novice")?.Title, HelperRules.ByNovice("science_medic_master")?.Title ?? "-"))
            .With("bald", string.Join(' ', Enum.GetValues<Species>().Where(HelperRules.CantBeStyled))));

        static int Counted(string profession, int step, params (ulong, int)[] counts) => HelperRules.Counted(Of(profession).At(step)!, counts.ToDictionary(c => c.Item1, c => c.Item2));
        ulong ore = HelperRules.Resource("Kaibe"), copper = HelperRules.Resource("Ubese");
        const ulong Guest = 8589934593, Other = 8589934601;
        Raise(new ScriptEvent("counted", 1)
            .With("bones", Counted("scout", 3, (HelperRules.Hide, 40), (HelperRules.Bone, 2)))
            .With("hides", Counted("scout", 6, (HelperRules.Hide, 89), (HelperRules.Bone, 200)))
            .With("two_ores", Counted("artisan", 2, (ore, 4), (copper, 5)))
            .With("nothing", Counted("artisan", 2))
            .With("arts", Counted("entertainer", 6, (HelperRules.Guest(Guest, true), 1), (HelperRules.Guest(Guest, false), 1), (HelperRules.Guest(Other, true), 1)))
            .With("art", HelperRules.ArtOf(new Dictionary<ulong, int> { [HelperRules.Guest(Guest, true)] = 1, [HelperRules.Guest(Guest, false)] = 1, [HelperRules.Guest(Other, true)] = 1 }))
            .With("patients", Counted("medic", 6, (Guest, 3), (Other, 1)))
            .With("kills", Counted("brawler", 6, (HelperRules.Done, 7), (HelperRules.KindOf("combat_general"), 7)))
            .With("shown", string.Join(' ', HelperRules.Shown(new Dictionary<ulong, int> { [HelperRules.Done] = 9, [HelperRules.KindOf("combat_rangedspecialize_rifle")] = 5, [HelperRules.KindOf("combat_meleespecialize_unarmed")] = 4 }),
                HelperRules.Shown(new Dictionary<ulong, int> { [HelperRules.KindOf("trapping")] = 1 }), HelperRules.Shown(new Dictionary<ulong, int>()) + "-")));

        Dictionary<string, (ulong, TimeSpan)> used = new() { ["berserk1"] = (0, TimeSpan.FromSeconds(100)), ["polearmlunge1"] = (5, TimeSpan.FromSeconds(100)) };
        static TimeSpan At(int seconds) => TimeSpan.FromSeconds(seconds);
        bool Helps(string profession, int step, ulong creature, int now) => HelperRules.Helps(Of(profession).At(step)!, used, creature, At(now), At(120));
        Raise(new ScriptEvent("specials", 1).With("how", string.Join(' ', Helps("brawler", 2, 5, 110), Helps("brawler", 3, 5, 110), Helps("brawler", 3, 5, 221), Helps("brawler", 4, 5, 110), Helps("brawler", 4, 6, 110),
            Helps("brawler", 5, 5, 110), Helps("marksman", 3, 5, 110))));
        return Task.CompletedTask;
    }
}
