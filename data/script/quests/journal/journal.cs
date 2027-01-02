using System.Numerics;

namespace Scripts.Quests.Journal;

/// <summary>
/// The quests on the ground that the client's own journal has (docs/JOURNAL_QUESTS.md): engine.cs keeps them going, syren.cs, defectors.cs, enough.cs, droid.cs and errands.cs
/// have what each is about.
/// </summary>
[Script]
internal sealed class JournalQuests : Script
{
    protected override Task Run()
    {
        Attackers attackers = new();
        Start(attackers);
        IStory[] stories = [new Syren(attackers), new Defectors(attackers), new Enough(attackers), new LostMaster(), new MiteSamples(), new SafetyMeasures()];
        foreach (Script story in stories.Cast<Script>())
        {
            Start(story);
        }
        Start(new Keeper([.. stories.SelectMany(s => s.Quests)]));
        return Task.CompletedTask;
    }
}

internal interface IStory
{
    JournalQuest[] Quests { get; }
}

/// <summary>What the stories have in common.</summary>
internal static class Journals
{
    /// <summary>Whether he can do what there is to do in space.</summary>
    public static bool Flies(Player player) => player.Ships.Any && player.SkillsIn("pilot_", "_novice") > 0;

    /// <summary>A mission in space is the client's own, and done by the script for pilots (data/script/space/missions.cs).</summary>
    public static async Task Fly(Player player, Quest mission)
    {
        if (mission.StepOf(player) == 0 && await mission.Start(player))
        {
            player.Tell(new Message("space/quest", "quest_received") { OtherKey = (mission.Name, "title") });
        }
    }
}
