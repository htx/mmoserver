namespace Scripts.Space;

/// <summary>
/// The two admirals to whom the last trainers send their pilots (table pilot_masters, docs/SPACE.md, "Masters"). Each has two missions in the Kessel
/// system, and after them a pilot becomes a master. To soldiers of his side, smugglers and security forces he speaks in different ways: each of them has
/// pages of his own in the conversation (tools/reference/pilot_masters_sql.py).
/// </summary>
[Script]
public sealed class Masters : Script, IConversation
{
    // for those he has nothing to say to
    private const int NoPilot = 1, NotYet = 2, OtherSide = 3, StrangerNotYet = 4, WrongLine = 5;

    // of the pages for one kind of pilots
    private const int Greets = 0, Busy = 8, ToReport = 9, Second = 11, SecondReport = 16, Teaches = 19, Master = 20, NotEnough = 21;

    private const int Accept = 173, Report = 174, Learn = 175;      // conversation_event_types

    // What the client's table of skills wants for it.
    private const int Cost = 7500000;
    private const string Experience = "space_combat_general";

    private static readonly Dictionary<string, string> mPilots = new() { ["rebel"] = "pilot_rebel_navy", ["imperial"] = "pilot_imperial_navy", ["neutral"] = "pilot_neutral" };

    /// <summary>One who sends his pilots here: their pages, and which of the admiral's assignments are theirs.</summary>
    private sealed record Way(ulong Npc, ulong From, string Side, int Pages, int First)
    {
        public string Skill => mPilots[Side] + "_master";
    }

    private readonly List<Way> mWays = [];
    private readonly Dictionary<ulong, string> mSides = [];     // the admirals'
    private MissionBook mBook = new();

    protected override async Task Run()
    {
        mBook = await MissionBook.Read();
        foreach (Row row in await Db.Query($"SELECT m.npc, m.after, t.side, m.pages, m.first, m.side, m.conversation FROM {Db.Table("pilot_masters")} m JOIN {Db.Table("pilot_trainers")} t ON t.npc = m.after"))
        {
            mWays.Add(new Way(row.Id(0), row.Id(1), row.Text(2), row.Int(3), row.Int(4)));
            if (mSides.TryAdd(row.Id(0), row.Text(5)))
            {
                Converse(row.Int(6), this);
            }
        }
    }

    public int Greeting(Player player, Npc npc)
    {
        if (!mSides.TryGetValue(npc.Id, out string? side))
        {
            return 0;
        }
        player.FillTalk(you: player.Name);
        if (mPilots.Keys.FirstOrDefault(s => player.HasSkill(mPilots[s] + "_novice")) is not { } flies)
        {
            return side != player.Side && player.Side != "neutral" ? OtherSide : NoPilot;
        }
        if (flies != side && flies != "neutral")
        {
            return OtherSide;
        }
        if (WayOf(player, npc) is not { } way)
        {
            return flies == side ? NotYet : !mWays.Any(w => w.Side == flies && IsThrough(player, w)) || mWays.Any(w => w.Npc == npc.Id && w.Side == flies && IsThrough(player, w))
                ? StrangerNotYet : WrongLine;
        }
        if (player.HasSkill(way.Skill))
        {
            return way.Pages + Master;
        }
        if (!QuestBook.IsReady(player))
        {
            return way.Pages + Busy;
        }
        if (Current(player, way) is not { } assignment)
        {
            return way.Pages + (player.Experience(Experience) >= Cost ? Teaches : NotEnough);
        }
        bool isSecond = assignment.Number > way.First;
        return assignment.StageOf(player) switch
        {
            Stage.AtWork => way.Pages + Busy,
            Stage.Back => way.Pages + (isSecond ? SecondReport : ToReport),
            _ => way.Pages + (isSecond ? Second : Greets)
        };
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        player.FillTalk(you: player.Name);
        if (answer is not (Accept or Report or Learn))
        {
            return page;
        }
        if (WayOf(player, npc) is not { } way || player.HasSkill(way.Skill))
        {
            return 0;
        }
        Assignment? assignment = Current(player, way);
        switch (answer)
        {
            case Accept when assignment != null && assignment.Quest.StepOf(player) == 0:
                _ = Begin(player, assignment);
                return page;

            case Report when assignment?.StageOf(player) == Stage.Back:
            {
                int step = assignment.StepOf(Stage.Back);
                if (assignment.Quest.MostThings(step) is > 0 and int things && !player.HasRoomFor(things))
                {
                    player.Tell(new Message("error_message", "inv_full"));
                    return 0;
                }
                _ = assignment.Quest.Finish(player);
                return page;
            }

            case Learn when assignment == null && player.Experience(Experience) >= Cost && player.Teach(way.Skill, true):
                return page;

            default:
                return 0;
        }
    }

    private async Task Begin(Player player, Assignment assignment)
    {
        if (await assignment.Quest.Start(player) && mBook.Missions.TryGetValue(assignment.First, out Mission? mission))
        {
            await mission.Quest.Start(player);
            player.Tell(new Message("space/quest", "quest_received") { OtherKey = (mission.Name, "title") });
            player.Play("sound/music_mission_accepted.snd");
        }
    }

    // Who may choose between the two stays with the one whose mission he has taken.
    private Way? WayOf(Player player, Npc npc) => mWays.Any(w => w.Npc != npc.Id && Assignments(w).Any(a => HasBegun(player, a))) ? null
        : mWays.FirstOrDefault(w => w.Npc == npc.Id && player.HasSkill(mPilots[w.Side] + "_novice") && IsThrough(player, w));

    private IEnumerable<Assignment> Assignments(Way way) => mBook.Assignments.Where(a => a.Trainer == way.Npc && a.Number >= way.First && a.Number < way.First + 2);
    private Assignment? Current(Player player, Way way) => Assignments(way).FirstOrDefault(a => a.Quest.Of(player)?.TimesDone is null or 0);

    // He has done all for his last trainer, and learned all there is to learn.
    private bool IsThrough(Player player, Way way) => mBook.Assignments.Where(a => a.Trainer == way.From).All(a => a.Quest.Of(player)?.TimesDone is > 0)
        && new[] { "starships", "weapons", "procedures", "droid" }.All(b => player.HasSkill($"{mPilots[way.Side]}_{b}_04"));

    private static bool HasBegun(Player player, Assignment assignment) => assignment.Quest.Of(player) is { State: not QuestState.Abandoned };
}
