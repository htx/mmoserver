namespace Scripts.Space;

/// <summary>
/// The trainers of the pilots (table pilot_trainers, docs/SPACE.md). The first ones, three for each side, take somebody in, teach the first
/// skill and give a ship to start with; then come their missions, one after the other (table pilot_missions, missions.cs), and the first
/// skills of a pilot. The next ones take on whom these have sent, and have a skill before each of their missions. Whoever has lost his ship
/// gets another one. What they say is the database's (tools/reference/space_talks_sql.py, pilot_missions_sql.py and pilot_second_sql.py).
/// </summary>
[Script]
public sealed class Trainers : Script, IConversation
{
    private const int New = 1, Welcome = 2, Joined = 3, Refused = 6, Own = 7;

    // Of each mission: the offer, the briefing, an answer, the report, the thanks, and those to whom the clothes don't fit.
    private const int Busy = 8, Assigned = 9, FirstMission = 10, PagesOfOne = 6, ToReport = 3, Thanks = 4;
    private const int FirstSkill = 34, NextSkill = 35, Idle = 44, Transfer = 45, Away = 47;

    // Of each of the first four that begins with an errand: what he says when one is back, still there?, and back.
    private const int FirstErrand = 50, PagesOfErrand = 3, StillThere = 1, BackFromThere = 2;
    private const int FifthMission = 62, SendsOn = 62;

    // Duties (duties.cs): which would you like, and what he says to each
    private const int Duties = 76, FirstDuty = 77, MostDuties = 4;

    private const int Meet = 170, Sign = 171, WhereIsTheShip = 172, Accept = 173, Report = 174, Learn = 175, Fly = 183, AskDuty = 189, TakeDuty = 190;

    // What a skill costs, by the trainer's tier. The third ones teach one for each mission and want nothing for it.
    private static readonly int[] mCosts = [0, 7500, 60000, 0, 1000000];
    private const string Experience = "space_combat_general";

    private static readonly string[] mFirstSkills = ["pilot_rebel_navy_novice", "pilot_imperial_navy_novice", "pilot_neutral_novice"];
    private static readonly string[] mBranches = ["starships", "weapons", "procedures", "droid"];

    private sealed record Trainer(string Side, string Skill, string Kit, int Tier, ulong After, int Teaches, ulong ComesFrom)
    {
        public int Cost => mCosts[Tier];

        // "pilot_rebel_navy_novice": "pilot_rebel_navy_starships_01"
        public string SkillOf(int branch) => $"{Skill[..^"novice".Length]}{mBranches[branch]}_0{Tier}";
        public int Learned(Player player) => Enumerable.Range(0, mBranches.Length).Count(i => player.HasSkill(SkillOf(i)));
    }

    private readonly Dictionary<ulong, Trainer> mTrainers = [];
    private readonly Dictionary<(ulong Trainer, int Number), string> mDuties = [];
    private MissionBook mBook = new();

    protected override async Task Run()
    {
        mBook = await MissionBook.Read();
        foreach (Row row in await Db.Query($"SELECT npc, conversation, side, skill, kit, tier, after, teaches, sends_on FROM {Db.Table("pilot_trainers")}"))
        {
            mTrainers[row.Id(0)] = new Trainer(row.Text(2), row.Text(3), row.Text(4), row.Int(5), row.Id(6), row.Int(7), row.Id(8));
            Converse(row.Int(1), this);
        }
        foreach (Row row in await Db.Query($"SELECT trainer, number, mission FROM {Db.Table("pilot_duties")}"))
        {
            mDuties[(row.Id(0), row.Int(1))] = row.Text(2);
        }
        On("quests_loaded", e => mBook.EndDuties(new Player(e.Subject)));   // whoever has landed
    }

    public int Greeting(Player player, Npc npc) => Greeting(player, npc, false);

    private int Greeting(Player player, Npc npc, bool met)
    {
        if (!mTrainers.TryGetValue(npc.Id, out Trainer? trainer))
        {
            return 0;
        }
        player.FillTalk(you: player.Name);
        if (!player.HasSkill(trainer.Skill))
        {
            return trainer.After == 0 && MayJoin(player, trainer) ? New : Refused;
        }
        if (!player.Ships.Any)
        {
            return Own;
        }
        if (!QuestBook.IsReady(player))
        {
            return Busy;
        }
        // one of the others of his side has him under his wing, or he isn't so far
        if (mBook.Assignments.Any(a => mTrainers.TryGetValue(a.Trainer, out Trainer? other) && other.Side == trainer.Side && other.Tier == trainer.Tier && HasBegun(player, a)
                                       && FirstOf(a.Trainer) != FirstOf(npc.Id))
            || (trainer.After != 0 && !IsThrough(player, trainer.After)))
        {
            return Refused;
        }

        int learned = trainer.Learned(player);
        Assignment? assignment = Current(player, npc);
        // he presents himself until his first mission is taken
        if (!met && trainer.After != 0 && assignment is { Number: 1 } && !HasBegun(player, assignment))
        {
            return New;
        }
        if (IsToLearn(player, trainer, assignment))
        {
            return player.Experience(Experience) >= CostOf(player, trainer) ? learned == 0 ? FirstSkill : NextSkill : learned == 0 && trainer.After != 0 ? Welcome : Idle;
        }
        if (assignment != null)
        {
            int page = PageOf(assignment);
            switch (assignment.StageOf(player))
            {
                case Stage.AtWork:
                    return Busy;
                case Stage.ToSomebody:
                    return ErrandPageOf(assignment) + StillThere;
                case Stage.Told:
                    return ErrandPageOf(assignment) + BackFromThere;
                case Stage.Back when assignment.Report == "asks":
                    return page + ToReport;
                case Stage.Back:
                    return Pay(player, npc, assignment);
                default:
                    return page;
            }
        }

        // his pilots come back from another trainer, and he knows where they go now
        if (trainer.ComesFrom != 0 && IsThrough(player, trainer.ComesFrom))
        {
            return SendsOn;
        }
        return mBook.Assignments.Any(a => mTrainers.TryGetValue(a.Trainer, out Trainer? next) && next.After == npc.Id && HasBegun(player, a)) ? Away : Transfer;
    }

    // What a pilot who has retired (recruiters.cs) had done before doesn't count.
    private static bool HasBegun(Player player, Assignment assignment) => assignment.Quest.Of(player) is { State: not QuestState.Abandoned };

    // Before a mission one has some of the tier's skills, after the last all that this trainer teaches.
    private static bool IsToLearn(Player player, Trainer trainer, Assignment? assignment) =>
        (assignment == null || assignment.Quest.StepOf(player) == 0) && trainer.Learned(player) < (assignment?.Skills ?? trainer.Teaches);

    // Of the first trainers' four one is for the missions, the others cost experience.
    private static int CostOf(Player player, Trainer trainer) => trainer.Tier == 1 && trainer.Learned(player) == 0 ? 0 : trainer.Cost;

    // Whether he has done all of a trainer's missions and learned what one learns there.
    private bool IsThrough(Player player, ulong trainer) =>
        mTrainers.TryGetValue(trainer, out Trainer? his) && !mBook.Assignments.Any(a => a.Trainer == trainer && a.Quest.Of(player)?.TimesDone is null or 0) && !IsToLearn(player, his, null);

    // The one with whom his line of trainers begins.
    private ulong FirstOf(ulong trainer) => mTrainers.TryGetValue(trainer, out Trainer? his) && his.After != 0 ? FirstOf(his.After) : trainer;

    public bool Offers(Player player, Npc npc, int answer) => answer switch
    {
        AskDuty => mDuties.ContainsKey((npc.Id, 1)),
        >= TakeDuty and < TakeDuty + MostDuties => mDuties.ContainsKey((npc.Id, answer - TakeDuty + 1)),
        _ => Teaches(player, npc, answer)
    };

    private bool Teaches(Player player, Npc npc, int answer) =>
        answer is < Learn or >= Learn + 4 || !mTrainers.TryGetValue(npc.Id, out Trainer? trainer) || !player.HasSkill(trainer.SkillOf(answer - Learn));

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (!mTrainers.TryGetValue(npc.Id, out Trainer? trainer))
        {
            return 0;
        }
        player.FillTalk(you: player.Name);
        switch (answer)
        {
            case Meet when trainer.After != 0:
                return Greeting(player, npc, true);

            case Sign:
                if (trainer.After != 0 || !MayJoin(player, trainer) || !player.Teach(trainer.Skill))
                {
                    return Refused;
                }
                GiveShip(player, trainer);
                return Joined;

            case WhereIsTheShip:
                GiveShip(player, trainer);
                return page;

            case Accept:
                if (Current(player, npc) is not { } assignment || assignment.Quest.StepOf(player) != 0 || !player.HasSkill(trainer.Skill)
                    || IsToLearn(player, trainer, assignment) || (trainer.After != 0 && !IsThrough(player, trainer.After)))
                {
                    return 0;
                }
                mBook.EndDuties(player, true);
                _ = Begin(player, assignment);
                return page;

            case >= TakeDuty and < TakeDuty + MostDuties:
                return Take(player, npc, trainer, answer - TakeDuty + 1) ? page : 0;

            case Fly:
                if (Current(player, npc) is not { } told || told.StageOf(player) != Stage.Told)
                {
                    return 0;
                }
                _ = Send(player, told);
                return page;

            case Report:
                return Current(player, npc) is { } done && done.StageOf(player) == Stage.Back ? Pay(player, npc, done) : 0;

            case >= Learn and < Learn + 4:
                return Teach(player, npc, trainer, answer - Learn) ? page : Idle;

            default:
                return page;
        }
    }

    private bool Take(Player player, Npc npc, Trainer trainer, int number) =>
        player.HasSkill(trainer.Skill) && mDuties.TryGetValue((npc.Id, number), out string? name) && mBook.TakeDuty(player, name);

    // The first of his missions that isn't done.
    private Assignment? Current(Player player, Npc npc) =>
        mBook.Assignments.Where(a => a.Trainer == npc.Id).FirstOrDefault(a => a.Quest.Of(player)?.TimesDone is null or 0);

    private static int ErrandPageOf(Assignment assignment) => FirstErrand + (assignment.Number - 1) * PagesOfErrand;
    private static int PageOf(Assignment assignment) =>
        assignment.Number > 4 ? FifthMission + (assignment.Number - 5) * PagesOfOne : FirstMission + (assignment.Number - 1) * PagesOfOne;

    private async Task Begin(Player player, Assignment assignment)
    {
        if (assignment.Errand is { } errand)
        {
            if (await assignment.Quest.Start(player, assignment.StepOf(Stage.ToSomebody)))
            {
                player.AddWaypoint(errand.Name, errand.Place, errand.Planet);
            }
        }
        else if (await assignment.Quest.Start(player))
        {
            await Send(player, assignment);
        }
    }

    // In space the first of its missions begins by itself where this one is lost (missions.cs).
    private async Task Send(Player player, Assignment assignment)
    {
        if (assignment.StageOf(player) == Stage.Told && !await assignment.Quest.Advance(player, assignment.StepOf(Stage.AtWork)))
        {
            return;
        }
        if (mBook.Missions.TryGetValue(assignment.First, out Mission? first))
        {
            await first.Quest.Start(player);
            player.Tell(new Message("space/quest", "quest_received") { OtherKey = (first.Name, "title") });
            player.Play("sound/music_mission_accepted.snd");
        }
    }

    // What it brings, and what he says to it. Whoever has no room comes back later.
    private int Pay(Player player, Npc npc, Assignment assignment)
    {
        IReadOnlyList<Reward> rewards = assignment.Quest.Rewards(assignment.StepOf(Stage.Back));
        if (assignment.Quest.MostThings(assignment.StepOf(Stage.Back)) is > 0 and int things && !player.HasRoomFor(things))
        {
            player.Tell(new Message("error_message", "inv_full"));
            return 0;
        }
        // the clothes: the first are for most, the second for Wookiees, the third for Ithorians
        Reward[] clothes = [.. rewards.Where(r => r.Chosen)];
        int fitting = player.Species switch { Species.Wookiee => 1, Species.Ithorian => 2, _ => 0 };
        _ = clothes.Length > fitting ? assignment.Quest.Finish(player, clothes[fitting]) : assignment.Quest.Finish(player);
        return assignment.Report == "goes_on" ? Greeting(player, npc) : PageOf(assignment) + Thanks + (fitting > 0 ? 1 : 0);
    }

    private bool Teach(Player player, Npc npc, Trainer trainer, int branch)
    {
        int cost = CostOf(player, trainer);
        return player.HasSkill(trainer.Skill) && IsToLearn(player, trainer, Current(player, npc)) && (trainer.After == 0 || IsThrough(player, trainer.After))
            && player.Experience(Experience) >= cost && player.Teach(trainer.SkillOf(branch), cost > 0);
    }

    // A pilot flies for one side; a soldier of the other side isn't wanted.
    private static bool MayJoin(Player player, Trainer trainer) =>
        !mFirstSkills.Any(player.HasSkill) && (trainer.Side == "neutral" || player.Side == "neutral" || player.Side == trainer.Side);

    // One to begin with: another only when there is none left.
    private static void GiveShip(Player player, Trainer trainer)
    {
        if (player.HasSkill(trainer.Skill) && !player.Ships.Any)
        {
            player.Ships.Give(trainer.Kit);
        }
    }
}
