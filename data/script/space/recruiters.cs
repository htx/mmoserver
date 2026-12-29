using System.Numerics;

namespace Scripts.Space;

/// <summary>
/// The pilots' recruiters (docs/SPACE.md, "Joining and retiring"): they say where one learns to fly, and take the papers of a pilot back who wants to fly no
/// more. What they say is the database's (tools/reference/pilot_recruiters_sql.py).
/// </summary>
[Script]
public sealed class Recruiters : Script, IConversation
{
    private const int New = 1, Pilot = 11, Other = 17, Done = 16, Stays = 14;       // pages
    private const int Place = 184, Retire = 187;                                    // conversation_event_types

    private sealed record Teacher(string Name, string Planet, Vector3 At);
    private sealed record Side(string Name, string Skill, Teacher[] Teachers);

    private static readonly Dictionary<int, Side> mSides = new()
    {
        [2773] = new("rebel", "pilot_rebel_navy_novice", [new("Commander Da'la Socuna", "tatooine", new(-3002, 5, 2202)), new("Captain Kreezo", "corellia", new(-5177, 21, -2281)), new("V3-FX", "naboo", new(4764, 4, -4795))]),
        [2774] = new("imperial", "pilot_imperial_navy_novice", [new("Lt. Akal Colzet", "tatooine", new(-1110, 12, -3514)), new("Hakasha Sireen", "talus", new(-2183, 20, 2259)), new("Lt. Barn Sinkko", "naboo", new(5205, -192, 6727))]),
        [2775] = new("neutral", "pilot_neutral_novice", [new("Dravis", "tatooine", new(3429, 5, -4788)), new("Sergeant Rhea", "corellia", new(-275, 28, -4730)), new("Captain Dinge", "naboo", new(-5497, 6, 4575))])
    };
    private static readonly string[] mPilots = [.. mSides.Values.Select(s => s.Skill)];

    private readonly Dictionary<ulong, int> mTalks = [];

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT v.npc_id, v.value FROM {Db.Table("persistent_npc_attributes")} v JOIN {Db.Table("attributes")} a ON a.id = v.attribute_id WHERE a.name = 'base_conversation' AND v.value IN ('2773', '2774', '2775')"))
        {
            mTalks[row.Id(0)] = row.Int(1);
        }
        foreach (int talk in mSides.Keys)
        {
            Converse(talk, this);
        }
    }

    public int Greeting(Player player, Npc npc)
    {
        if (!mTalks.TryGetValue(npc.Id, out int talk))
        {
            return 0;
        }
        Side side = mSides[talk];
        return player.HasSkill(side.Skill) ? Pilot
            : mPilots.Any(player.HasSkill) || (side.Name != "neutral" && player.Side != "neutral" && player.Side != side.Name) ? Other : New;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (!mTalks.TryGetValue(npc.Id, out int talk))
        {
            return 0;
        }
        Side side = mSides[talk];
        switch (answer)
        {
            case >= Place and < Place + 3:
                Teacher teacher = side.Teachers[answer - Place];
                player.AddWaypoint(teacher.Name, teacher.At, teacher.Planet);
                return page;

            case Retire:
                if (!player.HasSkill(side.Skill) || !QuestBook.IsReady(player))
                {
                    return Stays;
                }
                _ = Discharge(player);
                return Done;

            default:
                return page;
        }
    }

    // The skills and all that is written down about his missions. His ships are his.
    private async Task Discharge(Player player)
    {
        int skills = player.DropSkills("pilot_");
        QuestProgress[] missions = [.. QuestBook.Of(player).Where(q => q.Quest.Name.StartsWith("pilot/") || q.Quest.Name.StartsWith("spacequest/"))];
        foreach (QuestProgress mission in missions)
        {
            if (mission.State == QuestState.Active)
            {
                await mission.Quest.Abandon(player);
            }
            await mission.Quest.Forget(player);
        }
        Log($"Player {player.Id} is no pilot any more: {skills} skills, {missions.Length} missions");
    }
}
