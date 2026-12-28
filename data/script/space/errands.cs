namespace Scripts.Space;

/// <summary>
/// Whom a pilot's trainer sends one to before a mission (pilot_errands). To everybody else he says what is on page 1. When the pilot has heard him
/// out, he goes back to his trainer (trainers.cs).
/// </summary>
[Script]
public sealed class Errands : Script, IConversation
{
    private const int NotNow = 1;
    private const int HeardOut = 179;

    private MissionBook mBook = new();

    protected override async Task Run()
    {
        mBook = await MissionBook.Read();
        foreach (int conversation in mBook.Assignments.Where(a => a.Errand != null).Select(a => a.Errand!.Conversation).Distinct())
        {
            Converse(conversation, this);
        }
    }

    public int Greeting(Player player, Npc npc)
    {
        player.FillTalk(you: player.Name);
        return Sent(player, npc)?.Errand?.Page ?? NotNow;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == HeardOut && Sent(player, npc) is { } assignment)
        {
            _ = assignment.Quest.Advance(player, assignment.StepOf(Stage.Told));
            player.RemoveWaypoint(assignment.Errand!.Name);
        }
        return page;
    }

    private Assignment? Sent(Player player, Npc npc) =>
        mBook.Assignments.FirstOrDefault(a => a.Errand?.Npc == npc.Id && a.StageOf(player) == Stage.ToSomebody);
}
