namespace Scripts.Dev;

/// <summary>
/// Quests by chat, to test them and what the client's journal shows:
/// "quest start NAME", "quest step NAME 2", "quest count NAME", "quest once NAME 7",
/// "quest wait NAME 60", "quest finish NAME" ("... 2": with the second of the rewards one can choose from), "quest fail NAME 60", "quest abandon NAME"
/// and "quest list". Whoever says it does it, so not for live servers.
/// </summary>
[Script]
public sealed class QuestTool : Script
{
    protected override Task Run()
    {
        On("player_chat", e => e.Text("text").Split(' ', StringSplitOptions.RemoveEmptyEntries) is ["quest", .. string[] words]
            ? Do(new Player(e.Subject), words) : Task.CompletedTask);
        On("quests_loaded", e => Log($"player {e.Subject}: {e.Number("active")} active"));
        foreach (string name in (string[])["quest_started", "quest_advanced", "quest_finished", "quest_failed", "quest_abandoned", "quest_wait_over"])
        {
            On(name, e => new Player(e.Subject).Tell($"{name}: {e.Text("quest")}, step {e.Number("from_step")} to {e.Number("step")}"));
        }
        return Task.CompletedTask;
    }

    private static async Task Do(Player player, string[] words)
    {
        Quest quest = new(words.ElementAtOrDefault(1) ?? "");
        int number = int.TryParse(words.ElementAtOrDefault(2), out int given) ? given : 0;
        bool? done = null;
        switch (words.FirstOrDefault())
        {
            case "start":
                done = await quest.Start(player, Math.Max(1, number));
                break;
            case "step":
                done = await quest.Advance(player, number);
                break;
            case "finish":
                done = await quest.Finish(player, [.. quest.Rewards(quest.StepOf(player)).Where(r => r.Chosen).Skip(number - 1).Take(number > 0 ? 1 : 0)]);
                break;
            case "fail":
                done = await quest.Fail(player, TimeSpan.FromSeconds(number));
                break;
            case "abandon":
                done = await quest.Abandon(player);
                break;
            case "wait":
                quest.Wait(player, TimeSpan.FromSeconds(number));
                break;
            case "count":
                quest.Count(player, (ulong)number);
                break;
            case "once":
                done = quest.CountOnce(player, (ulong)number);
                break;
        }
        if (done != null)
        {
            player.Tell($"{string.Join(' ', words)}: {(done.Value ? "yes" : "no")}");
        }
        foreach (QuestProgress mine in QuestBook.Of(player).Where(q => words[0] == "list" || q.Quest.Name == quest.Name))
        {
            player.Tell($"{mine.Quest}: {mine.State}, step {mine.Step}, counted {string.Join(' ', mine.Counts.Select(c => $"{c.Key}x{c.Value}"))}, taken {mine.TimesTaken}, done {mine.TimesDone}{(mine.Waiting ? $", waiting until {mine.WaitUntil:u}" : "")}");
        }
    }
}
