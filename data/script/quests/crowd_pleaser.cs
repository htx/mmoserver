using System.Numerics;

namespace Scripts.Quests;

/// <summary>
/// The theater managers' quest (docs/CROWD_PLEASER.md, migration 128): an
/// audition, then three times promotion among the players and a show in the
/// guild theater, as a dancer or as a musician, and a scroll with a dance or a
/// song at the end. In each art it is a quest of its own.
/// </summary>
[Script]
public sealed class CrowdPleaser : Script, IConversation
{
    private const int Conversation = 130;
    private const string Messages = "quest/crowd_pleaser/system_messages";

    // "Skilled enough to perform": this many dances or songs (reconstructed;
    // an audition takes two, a show with some variety more).
    private const int Repertoire = 4;

    // A failure's wait, as the manager says.
    private static readonly TimeSpan FailureWait = TimeSpan.FromHours(24);

    /// <summary>The manager's pages (migration 128).</summary>
    private enum Page
    {
        NotAnEntertainer = 1,
        NotSkilled = 2,
        Offer = 3,
        Audition = 12,
        AuditionBusy = 15,
        AuditionFailed = 16,
        AuditionPassed = 17,
        ShowBusy = 36,
        ShowFailed = 38,
        Another = 70,
        AnotherMusic = 71,          // their dances are done
        AnotherDance = 72,
        AllDone = 76,
        NoTime = 77,
        BookedUp = 79
    }

    // For each show: promotion offered, going on, done, ready, played.
    private static readonly int[][] ShowPages = [[], [20, 25, 26, 29, 37], [40, 47, 48, 49, 51], [55, 60, 61, 62, 66]];

    /// <summary>What the manager's answers do (conversation_event_types).</summary>
    private enum Choice
    {
        Music = 40,
        Dance = 41,
        Audition = 42,
        Promote = 43,
        Show = 44,
        Another = 45,
        OtherArt = 46
    }

    internal enum Art
    {
        Dance = 0,
        Music = 1
    }

    /// <summary>
    /// The quest's steps. Offer to Played come again for each of the three
    /// shows: show * 10 + the step. Leaving Passed and Played pays (quest_rewards).
    /// </summary>
    private static class Step
    {
        public const int Audition = 1, Passed = 2;
        public const int Offer = 0, Promoting = 1, Buzz = 2, Ready = 3, Played = 4;
    }

    private static readonly Quest mDancer = new("crowd_pleaser_dance"), mMusician = new("crowd_pleaser_music");
    private static Quest Of(Art art) => art == Art.Music ? mMusician : mDancer;

    /// <summary>The art of the series they are in.</summary>
    private static Art? ActiveOf(Player player) =>
        mDancer.StepOf(player) > 0 ? Art.Dance : mMusician.StepOf(player) > 0 ? Art.Music : null;

    private static bool IsDone(Player player, Art art) => Of(art).Of(player) is { State: QuestState.Done };

    /// <summary>
    /// A show (0: the audition, whose length is each step's): the people to
    /// entertain before it, the seconds until it begins and it lasts.
    /// </summary>
    internal readonly record struct ShowData(int People, int Wait, int Length, int Audience);

    internal readonly record struct Chair(Vector3 Place, float Facing);

    private readonly Dictionary<ulong, Stage> mStages = [];         // by the theater's building
    private readonly Dictionary<int, List<(string Command, int Skill)>> mScrolls = [];

    internal ShowData[] Shows { get; } = new ShowData[4];
    internal List<ulong> Judges { get; } = [];                      // NPC templates
    internal List<ulong> Crowd { get; } = [];
    internal List<Chair> Chairs { get; private set; } = [];         // the nearest to the stage first

    protected override async Task Run()
    {
        foreach (Row row in await Db.Query($"SELECT show_number, people, wait_seconds, show_seconds, audience FROM {Db.Table("crowd_pleaser_shows")}"))
        {
            if (row.Int(0) < Shows.Length)
            {
                Shows[row.Int(0)] = new ShowData(row.Int(1), row.Int(2), row.Int(3), row.Int(4));
            }
        }
        foreach (Row row in await Db.Query($"SELECT npc_template, judge FROM {Db.Table("crowd_pleaser_npcs")}"))
        {
            (row.Int(1) != 0 ? Judges : Crowd).Add(row.Id(0));
        }
        Vector3 stage = new(0, 2.1f, 52);
        Chairs = [.. (await Db.Query($"SELECT x, y, z, facing FROM {Db.Table("crowd_pleaser_seats")}"))
            .Select(row => new Chair(new Vector3((float)row.Number(0), (float)row.Number(1), (float)row.Number(2)), (float)row.Number(3)))
            .OrderBy(chair => Vector3.Distance(chair.Place, stage))];
        foreach (Row row in await Db.Query($"SELECT item_type_id, command, minimum FROM {Db.Table("performance_scrolls")}"))
        {
            if (mScrolls.TryAdd(row.Int(0), []))
            {
                OnUse(row.Int(0), UseScroll);
            }
            mScrolls[row.Int(0)].Add((row.Text(1), row.Int(2)));
        }

        Converse(Conversation, this);
        On("performance_started", e => mStages.Values.FirstOrDefault(s => s.IsBy(e.Subject))?.Performing(ArtOf(e), e.Text("performance").ToLowerInvariant()));
        On("flourish", e => mStages.Values.FirstOrDefault(s => s.IsBy(e.Subject))?.Flourished((int)e.Number("number")));
        On("performance_attended", Attended);
    }

    private static Art ArtOf(ScriptEvent e) => e.Number("music") != 0 ? Art.Music : Art.Dance;

    //=========================

    internal static string[] RepertoireOf(Player player, Art art)
    {
        string prefix = Prefix(art);
        return [.. player.Commands.Select(c => c.ToLowerInvariant()).Where(c => c.StartsWith(prefix) && c.Length > prefix.Length).Select(c => c[prefix.Length..])];
    }

    private static string Prefix(Art art) => art == Art.Music ? "startmusic+" : "startdance+";
    private static bool Knows(Player player, Art art) => RepertoireOf(player, art).Length >= Repertoire;
    private static Art Other(Art art) => art == Art.Dance ? Art.Music : Art.Dance;

    /// <summary>As it is written in a sentence.</summary>
    internal static string Title(string name) => name.Length > 0 ? char.ToUpperInvariant(name[0]) + name[1..] : name;

    internal static void Tell(Player player, string message, int number = 0) => player.Tell(new Message(Messages, message) { Number = number });

    // Leaves a step that pays.
    private async Task Paid(Player player, Art art, int show)
    {
        Quest quest = Of(art);
        int payment = quest.Rewards(quest.StepOf(player)).Where(r => r.Kind == RewardKind.Credits).Sum(r => r.Amount);
        if (await (show == 3 ? quest.Finish(player) : quest.Advance(player, (show + 1) * 10 + Step.Offer)))
        {
            if (payment > 0)
            {
                Tell(player, "payout", payment);
            }
            Log($"player {player.Id} paid for show {show} ({art})");
        }
    }

    //=========================
    // the manager
    //=========================

    int IConversation.Greeting(Player player, Npc manager) => (int)Greet(player, manager);

    private Page Greet(Player player, Npc manager)
    {
        if (!QuestBook.IsReady(player))
        {
            return Page.NoTime;
        }
        if (RepertoireOf(player, Art.Dance).Length == 0 && RepertoireOf(player, Art.Music).Length == 0)
        {
            return Page.NotAnEntertainer;
        }
        bool busy = mStages.TryGetValue(manager.Building, out Stage? stage) && !stage.Over;
        if (busy && stage!.Player.Equals(player))
        {
            return Page.NoTime;
        }

        if (ActiveOf(player) is not { } art)
        {
            bool danced = IsDone(player, Art.Dance), played = IsDone(player, Art.Music);
            return danced && played ? Page.AllDone
                : danced || played ? Page.Another
                : !Knows(player, Art.Dance) && !Knows(player, Art.Music) ? Page.NotSkilled
                : busy ? Page.BookedUp : Page.Offer;
        }

        QuestProgress track = Of(art).Of(player)!;
        if (track.Waiting)
        {
            return track.Step == Step.Audition ? Page.AuditionFailed : Page.ShowFailed;
        }
        if (track.Step == Step.Audition)
        {
            return Page.Audition;
        }
        if (track.Step == Step.Passed)
        {
            _ = Paid(player, art, 0);
            return Page.AuditionPassed;
        }

        int show = Math.Clamp(track.Step / 10, 1, 3), step = Math.Min(Step.Played, track.Step % 10);
        if (step == Step.Buzz)
        {
            _ = Of(art).Advance(player, show * 10 + Step.Ready);
        }
        else if (step == Step.Played)
        {
            _ = Paid(player, art, show);
            if (Of(art).Of(player) == track)
            {
                return Page.NoTime;         // no place for the scroll
            }
        }
        return (Page)ShowPages[show][step];
    }

    bool IConversation.Offers(Player player, Npc manager, int answer) => (Choice)answer switch
    {
        Choice.Music => Knows(player, Art.Music),
        Choice.Dance => Knows(player, Art.Dance),
        _ => true
    };

    int IConversation.Answered(Player player, Npc manager, int answer, int page)
    {
        if (!QuestBook.IsReady(player))
        {
            return (int)Page.NoTime;
        }
        Art? active = ActiveOf(player);
        int step = active is { } on ? Of(on).StepOf(player) : 0;
        switch ((Choice)answer)
        {
            case Choice.Music:
                Begin(player, Art.Music);
                break;
            case Choice.Dance:
                Begin(player, Art.Dance);
                break;
            case Choice.OtherArt:
                Begin(player, Other(DoneOf(player)));
                break;
            case Choice.Another:
                return (int)(!Knows(player, Other(DoneOf(player))) ? Page.NotSkilled
                    : DoneOf(player) == Art.Dance ? Page.AnotherMusic : Page.AnotherDance);
            case Choice.Promote:
                Promote(player);
                break;
            case Choice.Audition when active is { } art && step == Step.Audition:
                return OnStage(player, manager, art, 0, (Page)page, Page.AuditionBusy);
            case Choice.Show when active is { } art && step >= 10 && step % 10 == Step.Ready:
                return OnStage(player, manager, art, step / 10, (Page)page, Page.ShowBusy);
            case Choice.Audition or Choice.Show:
                return (int)Page.NoTime;
        }
        return page;
    }

    private static Art DoneOf(Player player) => IsDone(player, Art.Dance) ? Art.Dance : Art.Music;

    private static void Begin(Player player, Art art)
    {
        if (ActiveOf(player) == null && Knows(player, art))
        {
            _ = Of(art).Start(player, Step.Audition);
        }
    }

    private int OnStage(Player player, Npc manager, Art art, int show, Page page, Page busy)
    {
        ulong theater = manager.Building;
        if (!Knows(player, art))
        {
            return (int)Page.NotSkilled;
        }
        if (mStages.ContainsKey(theater))
        {
            return (int)busy;
        }
        Stage stage = show == 0 ? new Audition(this, player, art, theater) : new Show(this, player, art, theater, show);
        mStages[theater] = stage;
        Start(stage);
        return (int)page;
    }

    //=========================
    // promotion
    //=========================

    private void Promote(Player player)
    {
        if (ActiveOf(player) is not { } art || Of(art).StepOf(player) is not (>= 10 and var step) || step % 10 != Step.Offer)
        {
            return;
        }
        int show = step / 10;
        _ = Of(art).Advance(player, step + Step.Promoting);
        Tell(player, "popularity_starting_message", Shows[show].People);
    }

    // Somebody watches or listens from now on.
    private void Attended(ScriptEvent e)
    {
        Player player = new(e.Subject);
        if (ActiveOf(player) is not { } art || art != ArtOf(e) || e.Subject == e.Source)
        {
            return;
        }
        Quest quest = Of(art);
        int step = quest.StepOf(player), show = step / 10;
        if (step < 10 || step % 10 != Step.Promoting || !quest.CountOnce(player, e.Source))
        {
            return;
        }
        int entertained = quest.Of(player)!.Counts.Count;
        if (entertained < Shows[show].People)
        {
            player.Tell(new Message(Messages, $"popularity_{show}_remaining")
            {
                Number = Shows[show].People - entertained,
                Other = new Player(e.Source).Name
            });
            return;
        }
        _ = quest.Advance(player, show * 10 + Step.Buzz);
        Tell(player, $"popularity_{show}_complete");
    }

    //=========================
    // the stages' ends
    //=========================

    internal static void Failed(Stage stage) => Of(stage.Art).Wait(stage.Player, FailureWait);

    internal static void Succeeded(Stage stage, int show) =>
        _ = Of(stage.Art).Advance(stage.Player, show > 0 ? show * 10 + Step.Played : Step.Passed);

    internal void Left(Stage stage) => mStages.Remove(stage.Theater);

    //=========================
    // the scrolls
    //=========================

    private void UseScroll(Player player, Item scroll)
    {
        var teaches = mScrolls[scroll.Type];
        bool music = teaches[0].Command.StartsWith(Prefix(Art.Music));
        int skill = player.SkillMod(music ? "healing_music_ability" : "healing_dance_ability");
        if (teaches.Any(t => skill < t.Skill))
        {
            player.Tell($"You are not experienced enough as a {(music ? "musician" : "dancer")} to learn this.");
            return;
        }
        string[] learned = [.. teaches.Select(t => t.Command).Where(player.Learn)];
        if (learned.Length == 0)
        {
            player.Tell("You already know this.");
            return;
        }
        foreach (string command in learned)
        {
            player.Tell($"You have learned {Title(command[(command.IndexOf('+') + 1)..])}.");
        }
        Log($"player {player.Id} learned {learned.Length} performance(s) from scroll {scroll.Id}");
        scroll.Use();
    }
}

/// <summary>
/// An audition or a show in one of the theaters: the audience takes its seats,
/// the performer has time to get on stage, it goes on until it is over, and
/// all leave.
/// </summary>
internal abstract class Stage : Script
{
    // The guild theaters (the same plan on every planet): the hall and stage
    // are the building's sixth cell, the stage its far end, a step up.
    private const ulong HallCell = 6;
    private const float StageFrom = 49;

    private readonly List<Npc> mSeated = [];

    private protected Stage(CrowdPleaser quest, Player player, CrowdPleaser.Art art, ulong theater, int show)
    {
        (Quest, Player, Art, Theater, Number) = (quest, player, art, theater, show);
        Data = quest.Shows[show];
    }

    internal Player Player { get; }
    internal CrowdPleaser.Art Art { get; }
    internal ulong Theater { get; }
    internal bool Over { get; private set; }
    private protected CrowdPleaser Quest { get; }
    private protected CrowdPleaser.ShowData Data { get; }
    private int Number { get; }

    /// <summary>What they are at in this show's art, null for nothing.</summary>
    private protected string? Going => Player.Performing is { } going && going.Music == (Art == CrowdPleaser.Art.Music) ? going.Name.ToLowerInvariant() : null;

    private protected bool OnStage => Player.Parent == Theater + HallCell && Player.Position.Z >= StageFrom;
    internal bool IsBy(ulong player) => Player.Id == player && Running && !Over;
    private protected bool Running { get; private set; }

    protected override async Task Run()
    {
        TimeSpan begins = World.Time + TimeSpan.FromSeconds(Data.Wait);
        Log($"player {Player.Id} {(Number > 0 ? $"show {Number}" : "audition")} ({Art}) in theater {Theater}, in {Data.Wait} s");
        try
        {
            _ = SeatAll();
            while (World.Time < begins)
            {
                await Delay(TimeSpan.FromSeconds(1));
                if (!Player.IsConnected)
                {
                    return;                                 // nothing happened yet
                }
                Waiting(Math.Max(0, (int)Math.Ceiling((begins - World.Time).TotalSeconds)));
            }
            if (!OnStage)
            {
                await Fail(Number > 0 ? "fail_not_in_area" : "fail_not_in_audition_area");
                return;
            }
            Running = true;
            Begin();
            while (!Over)
            {
                await Delay(TimeSpan.FromSeconds(1));
                if (Over)
                {
                    break;
                }
                if (!Player.IsConnected)
                {
                    CrowdPleaser.Failed(this);
                    return;
                }
                if (!OnStage)
                {
                    Finish(Number > 0 ? "fail_left_performance_area" : "fail_left_audition_area");
                    break;
                }
                Second();
            }
            await Delay(TimeSpan.FromSeconds(mSucceeded ? 15 : 10));
        }
        finally
        {
            // stopping takes the audience away
            Over = true;
            Quest.Left(this);
        }
        End(this);
    }

    private bool mSucceeded;

    private Task Fail(string why)
    {
        Finish(why);
        return Delay(TimeSpan.FromSeconds(10));
    }

    /// <summary>It is over: a failure with its reason, a success without.</summary>
    private protected void Finish(string? failure = null)
    {
        if (Over)
        {
            return;
        }
        Over = true;
        mSucceeded = failure == null;
        if (failure != null)
        {
            CrowdPleaser.Tell(Player, failure);
            CrowdPleaser.Failed(this);
            Log($"player {Player.Id} failed ({failure})");
            return;
        }
        CrowdPleaser.Tell(Player, Number > 0 ? "succeed_performance" : "succeed_audition");
        CrowdPleaser.Succeeded(this, Number);
        mSeated.ForEach(npc => npc.Animate(Applause));
        Log($"player {Player.Id} succeeded");
    }

    private async Task SeatAll()
    {
        List<ulong> templates = Number > 0 ? Quest.Crowd : Quest.Judges;
        int count = templates.Count > 0 ? Math.Min(Data.Audience, Quest.Chairs.Count) : 0;
        // The judges take the seats nearest to the stage; the audience spreads
        // over the front of the hall.
        CrowdPleaser.Chair[] chairs = [.. Quest.Chairs.Take(Number > 0 ? count + count / 2 : count)];
        if (Number > 0)
        {
            Random.Shared.Shuffle(chairs);
        }
        Action<Npc, Player>[] talk = Talk(count);
        await Task.WhenAll(Enumerable.Range(0, count).Select(async i =>
        {
            if (await Spawn(templates[Random.Shared.Next(templates.Count)],
                new Place(Theater + HallCell, chairs[i].Place) { Facing = chairs[i].Facing, Seated = true }) is { } npc)
            {
                mSeated.Add(npc);
                OnTalk(npc, player => talk[i](npc, player));
            }
        }));
    }

    private protected Npc? AnyOf(int number) => mSeated.Count > 0 ? mSeated[number % mSeated.Count] : null;

    private protected virtual string Applause => "applause_polite";

    /// <summary>What each of the audience does when spoken to.</summary>
    private protected abstract Action<Npc, Player>[] Talk(int count);
    private protected virtual void Waiting(int secondsLeft) { }
    private protected abstract void Begin();

    /// <summary>Every second while it goes on.</summary>
    private protected abstract void Second();

    /// <summary>A dance or song begun or changed to.</summary>
    internal abstract void Performing(CrowdPleaser.Art art, string name);
    internal abstract void Flourished(int flourish);
}

/// <summary>
/// The audition: six instructions of the judges, a piece, two flourishes,
/// another piece and two more, each to be followed within half a minute.
/// </summary>
internal sealed class Audition : Stage
{
    private const int Last = 6;

    private readonly string[] mPieces;
    private readonly int[] mFlourishes = [.. Enumerable.Range(0, 4).Select(_ => Random.Shared.Next(1, 9))];
    private int mInstruction = 1;           // the one they are at, or that comes next
    private bool mGiven;
    private TimeSpan mUntil;                // the instruction's end, or when the next is given

    internal Audition(CrowdPleaser quest, Player player, CrowdPleaser.Art art, ulong theater) : base(quest, player, art, theater, 0)
    {
        string[] known = CrowdPleaser.RepertoireOf(player, art);
        Random.Shared.Shuffle(known);
        mPieces = known[..2];
        CrowdPleaser.Tell(player, "audition_time_remaining");
    }

    private bool IsPiece => mInstruction is 1 or 4;
    private string Piece => mPieces[mInstruction >= 4 ? 1 : 0];
    private int Flourish => mFlourishes[mInstruction < 4 ? mInstruction - 2 : mInstruction - 3];

    // the judges keep silent
    private protected override Action<Npc, Player>[] Talk(int count) => [.. Enumerable.Repeat<Action<Npc, Player>>((_, _) => { }, count)];

    private protected override void Begin()
    {
        CrowdPleaser.Tell(Player, "audition_begin");
        mUntil = World.Time + TimeSpan.FromSeconds(3);
    }

    private protected override void Second()
    {
        if (World.Time < mUntil)
        {
            return;
        }
        if (mGiven)
        {
            Finish("fail_audition");
            return;
        }
        mGiven = true;
        mUntil = World.Time + TimeSpan.FromSeconds(Data.Length);
        Message instruction = new("quest/crowd_pleaser/system_messages", $"audition_step_{mInstruction}")
        {
            Other = IsPiece ? CrowdPleaser.Title(Piece) : "",
            Number = IsPiece ? 0 : Flourish
        };
        if (AnyOf(mInstruction) is { } judge)
        {
            judge.Say(instruction);
        }
        else
        {
            Player.Tell(instruction);
        }
        // at it already
        if (IsPiece && Going == Piece)
        {
            Followed();
        }
    }

    internal override void Performing(CrowdPleaser.Art art, string name)
    {
        if (art != Art || !mGiven)
        {
            return;
        }
        // while flourishes are asked for, the piece they are at
        if (name != Piece)
        {
            Finish("fail_audition");
        }
        else if (IsPiece)
        {
            Followed();
        }
    }

    internal override void Flourished(int flourish)
    {
        if (!mGiven || IsPiece)
        {
            return;
        }
        if (flourish == Flourish)
        {
            Followed();
        }
        else
        {
            Finish("fail_audition");
        }
    }

    private void Followed()
    {
        if (mInstruction == Last)
        {
            Finish();
            return;
        }
        mInstruction++;
        mGiven = false;
        mUntil = World.Time + TimeSpan.FromSeconds(5);
    }
}

/// <summary>
/// A show: the audience has a mood, which something new lifts, more so what it
/// hopes for, and the same again and again or what it is tired of lowers. Who
/// talks to it before knows. All of that is reconstructed.
/// </summary>
internal sealed class Show : Stage
{
    private const int MoodLimit = 8;            // from -8, angry, to 8
    private const int Satisfied = 3;            // what a show takes
    private static readonly TimeSpan BoredAfter = TimeSpan.FromSeconds(20);     // of the same
    private static readonly TimeSpan SilentFor = TimeSpan.FromSeconds(20);      // without performing at all: over
    private static readonly TimeSpan MoodEvery = TimeSpan.FromSeconds(20);

    private readonly string mLiked, mDisliked;
    private readonly int[] mFlourishes = [1, 2, 3, 4, 5, 6, 7, 8];              // two they like, two they don't
    private readonly HashSet<string> mShown = [];
    private readonly Queue<int> mLastFlourishes = new();
    private int mMood, mTold;
    private TimeSpan mEnds, mLastPerformed, mLastNews, mMoodToldAt;

    internal Show(CrowdPleaser quest, Player player, CrowdPleaser.Art art, ulong theater, int show) : base(quest, player, art, theater, show)
    {
        string[] known = CrowdPleaser.RepertoireOf(player, art);
        Random.Shared.Shuffle(known);
        (mLiked, mDisliked) = (known[0], known[1]);
        Random.Shared.Shuffle(mFlourishes);
        mTold = Data.Wait;
        CrowdPleaser.Tell(player, "time_remaining", Data.Wait);
    }

    // Some of it says what it likes, the others make conversation.
    private protected override Action<Npc, Player>[] Talk(int count)
    {
        string piece = Art == CrowdPleaser.Art.Music ? "m" : "d";
        List<Message> lines =
        [
            Line("positive", piece, CrowdPleaser.Title(mLiked)), Line("negative", piece, CrowdPleaser.Title(mDisliked)),
            Line("positive", "f", $"{mFlourishes[0]}"), Line("negative", "f", $"{mFlourishes[2]}"),
            Line("positive", "f", $"{mFlourishes[1]}"), Line("negative", "f", $"{mFlourishes[3]}")
        ];
        while (lines.Count < count)
        {
            lines.Add(new Message("quest/crowd_pleaser/audience", $"neutral_{Random.Shared.Next(41)}"));
        }
        Message[] all = [.. lines];
        Random.Shared.Shuffle(all);
        return [.. all.Select(line => new Action<Npc, Player>((npc, player) => npc.Say(line, player)))];

        static Message Line(string kind, string about, string what) =>
            new("quest/crowd_pleaser/audience", $"{kind}_{Random.Shared.Next(6)}_{about}") { Other = what };
    }

    private protected override void Waiting(int secondsLeft)
    {
        foreach (int mark in (int[])[60, 30, 10])
        {
            if (secondsLeft <= mark && mTold > mark)
            {
                mTold = mark;
                CrowdPleaser.Tell(Player, "time_remaining", mark);
                break;
            }
        }
    }

    private protected override void Begin()
    {
        mLastPerformed = mLastNews = mMoodToldAt = World.Time;
        mEnds = World.Time + TimeSpan.FromSeconds(Data.Length);
        CrowdPleaser.Tell(Player, "performance_begin", Data.Length);
        // what they are at already counts
        if (Going is { } going)
        {
            Performing(Art, going);
        }
    }

    private protected override void Second()
    {
        TimeSpan now = World.Time;
        if (Going != null)
        {
            mLastPerformed = now;
            if (now - mLastNews >= BoredAfter)
            {
                mLastNews = now;
                Please(-1);
            }
        }
        else if (now - mLastPerformed >= SilentFor)
        {
            Finish("fail_not_playing");
            return;
        }
        if (mMood <= 1 - MoodLimit || (now >= mEnds && mMood < Satisfied))
        {
            Finish("fail_not_satisfied");
        }
        else if (now >= mEnds)
        {
            Finish();
        }
        else if (now - mMoodToldAt >= MoodEvery)
        {
            Please(0);
        }
    }

    internal override void Performing(CrowdPleaser.Art art, string name)
    {
        if (art != Art)
        {
            return;
        }
        mLastPerformed = World.Time;
        // Something new; what they have shown before is no news.
        if (mShown.Add(name))
        {
            mLastNews = World.Time;
            Please(name == mLiked ? 3 : name == mDisliked ? -3 : 1);
        }
    }

    internal override void Flourished(int flourish)
    {
        bool repeated = mLastFlourishes.Contains(flourish);
        mLastFlourishes.Enqueue(flourish);
        if (mLastFlourishes.Count > 2)
        {
            mLastFlourishes.Dequeue();
        }
        if (flourish == mFlourishes[2] || flourish == mFlourishes[3])
        {
            Please(-2);
        }
        else if (!repeated)
        {
            mLastNews = World.Time;
            if (flourish == mFlourishes[0] || flourish == mFlourishes[1])
            {
                Please(1);
            }
        }
    }

    private protected override string Applause => mMood >= 6 ? "applause_excited" : base.Applause;

    // The mood changes, or stays (0), and is told.
    private void Please(int change)
    {
        mMood = Math.Clamp(mMood + change, -MoodLimit, MoodLimit);
        mMoodToldAt = World.Time;
        const string messages = "quest/crowd_pleaser/system_messages";
        Player.Tell(new Message(messages, "audience_reaction") { OtherKey = (messages, Reaction(mMood)) });
    }

    private static string Reaction(int mood) => mood switch
    {
        >= 6 => "reaction_1",
        >= Satisfied => "reaction_2",
        >= 0 => "reaction_3",
        >= -2 => "reaction_3_5",
        >= -4 => "reaction_4",
        >= -6 => "reaction_5",
        _ => "reaction_6"
    };
}
