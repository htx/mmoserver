using System.Numerics;

namespace Scripts.Jedi;

/// <summary>One of the fifteen that somebody asks him for: who and where, and what is to be done. The key is the one of the client's texts.</summary>
internal sealed record Trial(string Key, uint Planet, string Town, string Name, int Giver, int Talk, Vector3 At)
{
    /// <summary>Somebody who waits out there and talks (<see cref="Meeting"/>), and his name.</summary>
    public (int Who, int Talk, string Name)? Meets { get; init; }

    /// <summary>Whom he can fight there: when they are dead he has what he needs, or has done what he shouldn't.</summary>
    public int[] Hunts { get; init; } = [];

    /// <summary>What lives on this planet is to be killed: so its name begins or ends.</summary>
    public string Kind { get; init; } = "";

    /// <summary>What he looks for is at a place, not with somebody.</summary>
    public bool Searches { get; init; }

    /// <summary>He is sent to somebody who is always at the same place: the first and the second.</summary>
    public (string Waypoint, string Planet, Vector3 At)[] SentTo { get; init; } = [];

    public string Waypoint { get; init; } = "";
    public bool HasPlace => Meets != null || Hunts.Length > 0 || Searches;

    /// <summary>Killing the one he meets is what the trial is about; otherwise it is the wrong way.</summary>
    public bool MayKill { get; init; }
}

/// <summary>
/// The trials of a padawan (docs/JEDI.md), on every planet: the shrines, those who give the trials and those they send him to. How far he is keeps the quest
/// "padawan_trials" (<see cref="Standing"/>). jedi/path.cs starts it.
/// </summary>
internal sealed class Trials(Knights knights) : Script
{
    public static readonly Quest Way = new("padawan_trials");
    public const string Texts = "jedi_trials", Sensitive = "force_title_jedi_novice", Initiate = "force_title_jedi_rank_01", Padawan = "force_title_jedi_rank_02", ShrineWaypoint = "Force shrine";

    // What the answers do (tools/reference/trial_talks.py).
    private const int Takes = 301, Wont = 302, Right = 303, Wrong = 304, Learns = 305, Gets = 306, Fights = 307;

    private const ulong Shown = 1, Warned = 2;
    private const int Kills = 20;
    private const float InSight = 110, Forgotten = 300;

    /// <summary>
    /// What is to be done, and which answer is right: the client's texts and the players' guide of 2 December 2004. Nobody wrote down which towns it were: except for Aurilia, Mos Eisley and
    /// Lok, which the texts name, and the planets of the three hunts, they are our own choice. Each stands near somebody of whom it is known that one can walk to him.
    /// </summary>
    public static readonly Trial[] All =
    [
        new("architect", 5, "Moenia", "Kant Graf", TrialPeople.Architect, TrialTalks.Architect, new(4806.7f, 4.2f, -4674.1f))
            { Meets = (TrialPeople.Gungan, TrialTalks.Gungan, ""), Waypoint = "Land of Kant Graf" },
        new("artist", 5, "Theed", "Sathme Forr", TrialPeople.Artist, TrialTalks.Artist, new(-4892.2f, 6, 4083))
            { Meets = (TrialPeople.Assistant, TrialTalks.Assistant, ""), Waypoint = "Sathme Forr's assistant" },
        new("bad_cat", 0, "Coronet", "Yvana Bailer", TrialPeople.Actor, TrialTalks.Actor, new(-169.9f, 28, -4712.5f)) { Hunts = [TrialPeople.Cat], Waypoint = "Yvana Bailer's cat" },
        new("chef", 0, "Tyrena", "Seevi Nyed", TrialPeople.Chef, TrialTalks.Chef, new(-5106.5f, 21.3f, -2367.3f))
            { Meets = (TrialPeople.PieThief, TrialTalks.PieThief, ""), Waypoint = "Seevi Nyed's thief" },
        new("kill_baz_nitch", 2, "Trade Outpost", "Menchi", TrialPeople.BazNitches, TrialTalks.BazNitches, new(590.2f, 6, 3058.4f)) { Kind = "baz_nitch" },
        new("kill_falumpaset", 5, "Keren", "Braganta", TrialPeople.Falumpasets, TrialTalks.Falumpasets, new(1687.6f, 12, 2670)) { Kind = "falumpaset" },
        new("kill_sludge_panther", 7, "Dearic", "Luha Kellaro", TrialPeople.SludgePanthers, TrialTalks.SludgePanthers, new(398, 6, -2971.1f)) { Kind = "sludge_panther" },
        new("old_musician", 0, "Kor Vella", "Grizzlo", TrialPeople.Musician, TrialTalks.Musician, new(-3444.8f, 86, 3143.8f))
            { SentTo = [("Marco Vahn", "tatooine", new(3468, 5, -4852)), ("Vixur Webb", "lok", new(484.5f, 11.9f, 5090.6f))] },
        new("pannaqa", 2, "Aurilia", "Pannaqa", TrialPeople.Pannaqa, TrialTalks.Pannaqa, new(5330, 78.5f, -4122))
            { SentTo = [("Shendo's place", "dathomir", new(-66, 18, -1611)), ("Shendo", "dathomir", new(616.7f, 6, 3056.9f))] },
        new("peoples_soldier", 6, "Narmle", "Torin Gundo", TrialPeople.Soldier, TrialTalks.Soldier, new(-5188, 80, -2224.4f))
            { Hunts = [TrialPeople.Thug1, TrialPeople.Thug2, TrialPeople.Thug3, TrialPeople.Thug2], Waypoint = "Thugs with the data disk" },
        new("politician", 6, "Restuss", "Kaul Dysen", TrialPeople.Politician, TrialTalks.Politician, new(5357.1f, 80, 5645.5f)) { Hunts = [TrialPeople.Mite], Waypoint = "Bloodseeker mite" },
        new("sob_story", 7, "Nashal", "Erim Thelcar", TrialPeople.Sister, TrialTalks.Sister, new(4337.8f, 2, 5214.8f)) { Searches = true, Waypoint = "Josef Thelcar's camp" },
        new("spice_mom", 8, "Mos Espa", "Sola Nosconda", TrialPeople.Mother, TrialTalks.Mother, new(-2915.9f, 5, 2138)) { SentTo = [("Evif Sulp", "tatooine", new(1325, 7, 3148))] },
        new("surveyor", 0, "Doaba Guerfel", "Par Doiae", TrialPeople.Surveyor, TrialTalks.Surveyor, new(3311, 300, 5386)) { Hunts = [TrialPeople.Bull], Waypoint = "Sharnaff bull" },
        new("the_ring", 8, "Bestine", "Keicho", TrialPeople.Racer, TrialTalks.Racer, new(-1194.6f, 12, -3633.6f))
            { Meets = (TrialPeople.Chump, TrialTalks.Chump, ""), MayKill = true, Waypoint = "Keicho's ring" }
    ];

    // Whom they send him to and who is always there: who, name, planet, room or 0, place, the trial, and whether he is the second of it.
    private static readonly (int Who, int Talk, string Name, uint Planet, ulong Room, Vector3 At, string Trial, bool Second)[] mOthers =
    [
        (TrialPeople.Agent, TrialTalks.Agent, "Marco Vahn", 8, 1082877, new(10, -0.89f, -10), "old_musician", false),
        (TrialPeople.Friend, TrialTalks.Friend, "Vixur Webb", 4, 8145378, new(17, -0.89f, -9), "old_musician", true),
        (TrialPeople.Trader, TrialTalks.Trader, "", 2, 0, new(-66, 18, -1611), "pannaqa", false),
        (TrialPeople.Shendo, TrialTalks.Shendo, "Shendo", 2, 0, new(616.7f, 6, 3056.9f), "pannaqa", true),
        (TrialPeople.Dealer, TrialTalks.Dealer, "Evif Sulp", 8, 0, new(1325, 7, 3148), "spice_mom", true)
    ];

    private static readonly string[] mPlanets = ["corellia", "dantooine", "dathomir", "endor", "lok", "naboo", "rori", "talus", "tatooine", "yavin4"];

    // Where each of them stands, by the trial's place in All; and the scenes that are up, by the player.
    private readonly Dictionary<int, Vector3> mGivers = [];
    private readonly Dictionary<ulong, Scene> mScenes = [];
    private readonly HashSet<ulong> mBusy = [], mHere = [];
    private Dictionary<ulong, string> mKinds = [];

    protected override async Task Run()
    {
        if (World.PlanetId >= mPlanets.Length)
        {
            return;
        }
        foreach ((uint planet, ulong id, Vector3 at) in Shrines.All.Where(s => s.Planet == World.PlanetId))
        {
            WorldObject shrine = Put("object/tangible/jedi/shared_force_shrine_stone.iff", (Texts, "force_shrine_n"), new Place(0, at), $"@{Texts}:meditate", known: id);
            int number = Array.FindIndex(Shrines.All, s => s.Id == id);
            OnUse(shrine, player => _ = Once(player, () => Meditate(player, at, number)));
        }
        for (int i = 0; i < All.Length; i++)
        {
            Converse(All[i].Talk, new GiversTalk(this, All[i]));
            if (All[i].Meets is { } met)
            {
                Converse(met.Talk, new MetTalk(this, All[i]));
            }
        }
        foreach (var other in mOthers)
        {
            Converse(other.Talk, new OthersTalk(this, All.First(t => t.Key == other.Trial), other.Second));
        }
        foreach ((Trial trial, int i) in All.Select((t, i) => (t, i)).Where(t => t.t.Planet == World.PlanetId))
        {
            Vector3 at = Beside(trial.At);
            mGivers[i] = at;
            await Spawn((ulong)trial.Giver, new Place(0, at) { Calm = true, Name = trial.Name, Facing = MathF.Atan2(trial.At.X - at.X, trial.At.Z - at.Z) });
        }
        foreach (var other in mOthers.Where(o => o.Planet == World.PlanetId))
        {
            for (int i = 0; i < 60 && other.Room != 0 && !new WorldObject(new WorldObject(other.Room).Parent).Exists; i++)
            {
                await Delay(TimeSpan.FromSeconds(2));                   // the zone is still building its towns
            }
            Vector3 at = other.Room != 0 ? other.At : Beside(other.At);
            await Spawn((ulong)other.Who, new Place(other.Room, at) { Calm = true, Name = other.Name, Facing = other.Room != 0 ? 1 : MathF.Atan2(other.At.X - at.X, other.At.Z - at.Z) });
        }
        if (All.Any(t => t.Kind != "" && t.Planet == World.PlanetId))
        {
            mKinds = (await Db.Query($"SELECT id, stf_variable_id FROM {Db.Table("non_persistent_npcs")} WHERE stf_variable_id LIKE '%baz\\_nitch%' OR stf_variable_id LIKE '%falumpaset%' OR stf_variable_id LIKE '%sludge\\_panther%'"))
                .ToDictionary(r => r.Id(0), r => r.Text(1));
        }
        On("player_left_zone", e =>
        {
            mHere.Remove(e.Subject);
            Leave(e.Subject);
        });
        On("creature_died", Killed);
        On("item_crafted", e => { if ((int)e.Number("type") == Sabers.Training) { _ = SaberMade(new Player(e.Subject)); } });
        On("crystal_tuned", e => _ = CrystalTuned(new Player(e.Subject), (int)e.Number("color")));
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(3));
            foreach (Player player in World.Players.Where(p => QuestBook.IsReady(p) && p.IsReady))
            {
                if (!mHere.Add(player.Id))                              // a moment after he has come: his windows and waypoints need him to be in the world
                {
                    await LookAfter(player);
                }
            }
        }
    }

    // Three metres from somebody to whom one can walk: the same place every time.
    private static Vector3 Beside(Vector3 known)
    {
        for (int i = 0; i < 24; i++)
        {
            float angle = i * MathF.Tau / 8, away = 3 + i / 8 * 1.5f;
            Vector3 at = known + new Vector3(MathF.Sin(angle) * away, 0, MathF.Cos(angle) * away);
            if (World.FreeWay(known, at) && World.FreeWay(at, known))
            {
                return at with { Y = World.GroundHeight(at.X, at.Z) };
            }
        }
        return known;
    }

    // Two answers at once, or a window that is still open: only one thing at a time is done for him.
    private async Task Once(Player player, Func<Task> what)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            await what();
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    //=========================
    // how far he is
    //=========================

    public static Standing Of(Player player) => Standing.Of(Way.StepOf(player));
    private static Trial? TrialOf(Player player, Standing now) => Way.Of(player) is { } on && TrialRules.At(player.Id, on.TimesTaken, now.Number) is >= 0 and var trial ? All[trial] : null;
    public static bool IsPadawan(Player player) => Way.Of(player) is { TimesDone: > 0 };
    private static bool IsEligible(Player player) => Force.MayBeginTrials(player) && Force.BranchesOf(player) >= Force.Setting("exit_branches", 6);

    private static bool Is(Player player, Trial trial, out Standing now)
    {
        now = Of(player);
        return now.IsOn && TrialOf(player, now) == trial;
    }

    private void Tell(Player player, string key, params string[] more) => _ = Show(player, Message(string.Join(' ', [$"@{Texts}:{key}", .. more])).Set("btnCancel", "Visible", "false").Set("btnOk", "Text", $"@{Texts}:button_close"));

    // The text can be several of the client's, "@file:key", with spaces between them.
    private static Window Message(string text) => new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Texts}:padawan_trials_title").Set("Prompt.lblPrompt", "Text", text)
        .Set("btnRevert", "Visible", "false").Set("", "Size", "480,320").On("", Window.Ok).On("", Window.Cancelled);

    private async Task<bool> Ask(Player player, string key) =>
        await Show(player, Message($"@{Texts}:{key}").Set("btnOk", "Text", $"@{Texts}:button_yes").Set("btnCancel", "Text", $"@{Texts}:button_no")) is { Event: 0 };

    private static void GuideToShrine(Player player)
    {
        if (Shrines.All.Where(s => s.Planet == World.PlanetId).OrderBy(s => Vector3.DistanceSquared(s.At, player.WorldPosition)).Select(s => (Vector3?)s.At).FirstOrDefault() is { } shrine)
        {
            player.AddWaypoint(ShrineWaypoint, shrine);
        }
    }

    // On to another part of the same trial. Where it was stays known.
    private static async Task<bool> GoOn(Player player, Standing now, int part)
    {
        Vector3? place = Spot.Of(Way, player);
        if (!await Way.Advance(player, (now with { Part = part }).Step))
        {
            return false;
        }
        if (place is { } at)
        {
            Spot.Keep(Way, player, at);
        }
        Way.CountOnce(player, Shown);
        return true;
    }

    private async Task Succeed(Player player, Standing now)
    {
        if (!IsEligible(player))
        {
            await Expel(player, player.HasSkill(Initiate) ? "padawan_trials_being_removed_revoked" : "padawan_trials_being_removed");
            return;
        }
        Forget(player);
        if (now.Number < TrialRules.All)
        {
            if (await Way.Advance(player, new Standing(now.Number + 1, now.Failed, Standing.Shrine).Step))
            {
                Tell(player, "padawan_trials_next_trial");
            }
            return;
        }
        if (await Way.Advance(player, Standing.Rewards))
        {
            await Become(player);
        }
    }

    private async Task Fail(Player player, Standing now)
    {
        Forget(player);
        if (now.Failed + 1 >= TrialRules.Failures)
        {
            await Expel(player, "padawan_trials_trial_failed_final");
        }
        else if (await Way.Advance(player, new Standing(now.Number, now.Failed + 1, Standing.Shrine).Step))
        {
            Tell(player, now.Failed == 0 ? "padawan_trials_trial_failed_first" : "padawan_trials_trial_failed_second");
        }
    }

    // Out of the trials: whoever begins again begins with nothing, also not as an initiate.
    private async Task Expel(Player player, string why)
    {
        Forget(player);
        if (await Way.Fail(player))
        {
            player.DropSkills(Initiate);
            Tell(player, why);
        }
    }

    // The last trial is done. The robe has to find room; until then he isn't one.
    private async Task Become(Player player)
    {
        if (!player.HasRoomFor(1))
        {
            player.Tell(Force.Say("jedi_spam", "inventory_full_jedi_robe"));
            return;
        }
        if (await Way.Finish(player))
        {
            player.Teach(Padawan);
            player.Mail(Force.Say("jedi_spam", "welcome_subject"), Force.Say("jedi_spam", "welcome_body"));
            Tell(player, "padawan_trials_completed");
            Raise(new ScriptEvent("became_padawan", player.Id));
        }
    }

    private void Forget(Player player)
    {
        Leave(player.Id);
        player.RemoveWaypoint(ShrineWaypoint);
        if (TrialOf(player, Of(player)) is { } trial)
        {
            player.RemoveWaypoint(trial.Name);
            player.RemoveWaypoint(trial.Waypoint);
            foreach ((string waypoint, _, _) in trial.SentTo)
            {
                player.RemoveWaypoint(waypoint);
            }
        }
    }

    //=========================
    // the shrines
    //=========================

    private async Task Meditate(Player player, Vector3 shrine, int number)
    {
        if (!QuestBook.IsReady(player) || Vector3.Distance(player.WorldPosition, shrine) > 10)
        {
            return;
        }
        if (!player.IsKneeling)
        {
            player.Tell(Force.Say(Texts, "show_respect"));
            return;
        }
        if (player.HasSkill(Padawan) && await knights.Meditate(player, number))
        {
            return;
        }
        if (IsPadawan(player) || !Force.MayBeginTrials(player))
        {
            player.Tell(Force.Say(Texts, $"force_shrine_wisdom_{Random.Shared.Next(15) + 1}"));
            return;
        }
        int step = Way.StepOf(player);
        if (step == Standing.Rewards)
        {
            await Become(player);
            return;
        }
        Standing now = Standing.Of(step);
        if (!IsEligible(player))
        {
            Tell(player, now.IsOn ? "padawan_trials_no_longer_eligible" : "padawan_trials_started_not_eligible");
            return;
        }
        if (!now.IsOn)
        {
            if (!await Ask(player, "padawan_trials_start_query") || Standing.Of(Way.StepOf(player)).IsOn)
            {
                return;
            }
            Standing first = new(1, 0, Standing.Shrine);
            if (step > 0 ? !await Way.Advance(player, first.Step) : !await Way.Start(player, first.Step))
            {
                return;
            }
            now = first;
        }
        if (now.Part == Standing.Shrine)
        {
            await Begin(player, now);
            return;
        }
        await Remind(player, now);
    }

    private async Task Begin(Player player, Standing now)
    {
        if (now.Number == TrialRules.Saber && !player.HasSkill(Initiate) && !player.Teach(Initiate))
        {
            LogError($"player {player.Id} can't become an initiate");
            return;
        }
        if (!await Way.Advance(player, (now with { Part = Standing.Told }).Step))
        {
            return;
        }
        player.RemoveWaypoint(ShrineWaypoint);
        if (TrialOf(player, now) is not { } trial)
        {
            Tell(player, "craft_lightsaber_01");
            return;
        }
        Tell(player, $"{trial.Key}_01", $"@planet_n:{mPlanets[trial.Planet]}", $"@{Texts}:{trial.Key}_02", $"{trial.Town}.");
        ShowWay(player, trial);
    }

    // Once he is on the planet he learns where.
    private void ShowWay(Player player, Trial trial)
    {
        if (trial.Planet == World.PlanetId && mGivers.TryGetValue(Array.IndexOf(All, trial), out Vector3 giver) && Way.CountOnce(player, Shown))
        {
            player.AddWaypoint(trial.Name, giver);
        }
    }

    // What he is doing, with the choice to begin this trial again or to give all of them up.
    private async Task Remind(Player player, Standing now)
    {
        Trial? trial = TrialOf(player, now);
        string text = trial == null ? $"@{Texts}:craft_lightsaber_0{(now.Part == Standing.Told ? 1 : 2)}"
            : now.Part == Standing.Told ? $"@{Texts}:{trial.Key}_01 @planet_n:{mPlanets[trial.Planet]} @{Texts}:{trial.Key}_02 {trial.Town}."
            : $"@{Texts}:{trial.Key}_03{(trial.Kind != "" ? $" {Way.Of(player)!.Counted(Killing)}" : "")}";
        WindowAnswer? answer = await Show(player, Message(text).Set("btnOk", "Text", $"@{Texts}:button_close").Set("btnCancel", "Text", $"@{Texts}:button_abort_padawan")
            .Set("btnRevert", "Visible", "true").Set("btnRevert", "Text", $"@{Texts}:button_restart").On("btnRevert", Window.Pressed));
        if (answer is not { Event: 1 or 2 } || Of(player) != now)
        {
            return;
        }
        if (answer.Event == 2)
        {
            if (await Ask(player, "padawan_trials_restart_confirmation") && Of(player) == now)
            {
                Forget(player);
                if (await Way.Advance(player, (now with { Part = Standing.Shrine }).Step))
                {
                    Tell(player, "padawan_trials_trial_restarted");
                }
            }
        }
        else if (await Ask(player, "padawan_trials_abort_confirmation") && Of(player) == now)
        {
            Forget(player);
            if (await Way.Abandon(player))
            {
                player.DropSkills(Initiate);
                Tell(player, "padawan_trials_aborted");
            }
        }
    }

    //=========================
    // what is seen after now and then
    //=========================

    private async Task LookAfter(Player player)
    {
        if (player.HasSkill(Padawan))
        {
            await knights.LookAfter(player);
            return;
        }
        if (!Force.MayBeginTrials(player))
        {
            return;
        }
        int step = Way.StepOf(player);
        if (!player.HasSkill(Sensitive))
        {
            player.Teach(Sensitive);                    // "Force Sensitive", the title that the others stand on
        }
        if (Way.Of(player) == null && IsEligible(player) && !player.InCombat && !player.IsDead && await Way.Start(player, Standing.Invited))
        {
            GuideToShrine(player);
            Tell(player, "padawan_trials_intro_msg");
            return;
        }
        if (IsPadawan(player) && !player.HasSkill(Padawan) && IsEligible(player))
        {
            player.Teach(Padawan);                      // the zone went down between the two
        }
        Standing now = Standing.Of(step);
        if (now.IsOn && !IsEligible(player) && Way.CountOnce(player, Warned))
        {
            Tell(player, "padawan_trials_no_longer_eligible");
        }
        if (!now.IsOn || TrialOf(player, now) is not { } trial)
        {
            Leave(player.Id);
            return;
        }
        if (now.Part == Standing.Told)
        {
            ShowWay(player, trial);
        }
        if (now.Part <= Standing.Told || !trial.HasPlace)
        {
            Leave(player.Id);
            return;
        }
        bool up = mScenes.TryGetValue(player.Id, out Scene? scene);
        if (Spot.Of(Way, player) is not { } place)
        {
            if (up)
            {
                Leave(player.Id);
            }
            return;
        }
        float away = Vector3.Distance(player.WorldPosition, place);
        if (up && !scene!.IsFighting && (away > Forgotten || player.IsDead || scene.IsEmpty))
        {
            Leave(player.Id);
        }
        else if (!up && away < InSight && !player.IsDead && now.Part is Standing.Works or Standing.Knows)
        {
            mScenes[player.Id] = scene = new Scene(this, player, trial, place);
            Start(scene);
        }
    }

    private void Leave(ulong player)
    {
        if (mScenes.Remove(player, out Scene? scene))
        {
            End(scene);
        }
    }

    //=========================
    // what they ask for
    //=========================

    private const ulong Killing = 3;

    private async Task Take(Player player, Trial trial)
    {
        if (!Is(player, trial, out Standing now) || now.Part != Standing.Told)
        {
            return;
        }
        Vector3? place = null;
        if (trial.HasPlace)
        {
            place = World.ClearGround(player.WorldPosition, 500, 1100, true) ?? World.ClearGround(player.WorldPosition, 1000, 3000, true);
            if (place == null)
            {
                LogError($"no place for {trial.Key} near {player.WorldPosition}");
                return;
            }
        }
        if (!await Way.Advance(player, (now with { Part = Standing.Works }).Step))
        {
            return;
        }
        Way.CountOnce(player, Shown);
        if (place is { } at)
        {
            Spot.Keep(Way, player, at);
            player.AddWaypoint(trial.Waypoint, at);
        }
        else if (trial.SentTo is [var first, ..])
        {
            player.AddWaypoint(first.Waypoint, first.At, first.Planet);
        }
    }

    // He knows more, or has what he was sent for: back to who has sent him, or on to the next.
    internal async Task Reach(Player player, Trial trial, int part, string says = "")
    {
        if (!Is(player, trial, out Standing now) || now.Part is < Standing.Works or >= Standing.Ready || now.Part >= part || !await GoOn(player, now, part))
        {
            return;
        }
        if (part == Standing.Knows && trial.SentTo is [var before, var next, ..])
        {
            player.RemoveWaypoint(before.Waypoint);
            player.AddWaypoint(next.Waypoint, next.At, next.Planet);
            return;
        }
        if (says != "")
        {
            player.Tell(Force.Say(Texts, says));
        }
        player.RemoveWaypoint(trial.Waypoint);
        foreach ((string waypoint, _, _) in trial.SentTo)
        {
            player.RemoveWaypoint(waypoint);
        }
        player.Tell(Force.Say(Texts, "padawan_trials_return_to_npc"));
    }

    private void Killed(ScriptEvent e)
    {
        if (!mKinds.TryGetValue((ulong)e.Number("template"), out string? kind))
        {
            return;
        }
        foreach (Player player in Band.HitBy(e))
        {
            if (!QuestBook.IsReady(player) || Of(player) is not { Part: Standing.Works } now || TrialOf(player, now) is not { Kind: not "" } trial || !kind.Contains(trial.Kind))
            {
                continue;
            }
            int killed = Way.Count(player, Killing);
            if (killed < Kills)
            {
                player.Tell(Force.Say(Texts, "padawan_trials_progress"));
            }
            else if (killed == Kills)
            {
                _ = Reach(player, trial, Standing.Ready, "padawan_trials_progress");
            }
        }
    }

    //=========================
    // the lightsaber
    //=========================

    // "Craft it, and only when told so tune a crystal": the eighth trial.
    private async Task SaberMade(Player player)
    {
        if (Of(player) is { Number: TrialRules.Saber, Part: Standing.Told } now && await GoOn(player, now, Standing.Works))
        {
            Tell(player, "craft_lightsaber_02");
        }
    }

    private async Task CrystalTuned(Player player, int color)
    {
        if (color >= 0 && Of(player) is { Number: TrialRules.Saber, Part: Standing.Works } now)
        {
            await Succeed(player, now);
        }
    }

    //=========================
    // talks
    //=========================

    // The giver. The pages: 1 the task, 20 how far he is, 28 and 30 with news, 50 for everybody else.
    private sealed class GiversTalk(Trials trials, Trial trial) : IConversation
    {
        private static readonly HashSet<string> mSilent = ["peoples_soldier"];

        public int Greeting(Player player, Npc npc)
        {
            if (!Is(player, trial, out Standing now) || now.Part == Standing.Shrine)
            {
                return mSilent.Contains(trial.Key) ? 0 : 50;
            }
            if (now.Part == Standing.Told)
            {
                return 1;
            }
            if (trial.Kind != "")
            {
                if (now.Part != Standing.Ready)
                {
                    return 20;
                }
                _ = trials.Succeed(player, now);
                return 30;
            }
            return (trial.Key, now.Part) switch
            {
                ("architect", Standing.Works) => 50,
                ("old_musician", Standing.Knows) => 28,
                ("old_musician" or "spice_mom", Standing.Ready) => 30,
                _ => 20
            };
        }

        public bool Offers(Player player, Npc npc, int answer)
        {
            int part = Of(player).Part;
            return (trial.Key, answer) switch
            {
                (_, Right) when part is Standing.Told => trial.Key == "chef",
                (_, Right) when part is Standing.Killed => false,
                ("architect" or "chef", Right) => part == Standing.Knows,
                ("architect" or "chef", Wrong) => part == Standing.Killed,
                (_, Right or Learns) => part == Standing.Ready,
                _ => true
            };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (!Is(player, trial, out Standing now))
            {
                return page;
            }
            switch (answer)
            {
                case Takes:
                    _ = trials.Take(player, trial);
                    break;
                case Wont or Wrong:
                    _ = trials.Fail(player, now);
                    break;
                case Right when Offers(player, npc, answer):
                    _ = trials.Succeed(player, now);
                    break;
            }
            return page;
        }
    }

    // Whoever waits at a place of his own: the Gungan, the assistant, the thief, the chump with the ring.
    private sealed class MetTalk(Trials trials, Trial trial) : IConversation
    {
        private Scene? SceneOf(Player player, Npc npc) => trials.mScenes.GetValueOrDefault(player.Id) is { } scene && scene.Has(npc) ? scene : null;

        public int Greeting(Player player, Npc npc)
        {
            bool mine = SceneOf(player, npc) != null && Is(player, trial, out _);
            return !mine ? trial.Key == "artist" ? 0 : 50 : Of(player).Part switch { Standing.Works => 1, Standing.Knows when trial.Key == "architect" => 10, Standing.Knows => 50, _ => 0 };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (SceneOf(player, npc) is { } scene && Is(player, trial, out _))
            {
                switch (answer)
                {
                    case Learns:
                        _ = trials.Reach(player, trial, Standing.Knows);
                        break;
                    case Gets:
                        _ = trials.Reach(player, trial, Standing.Ready);
                        break;
                    case Fights:
                        _ = scene.Fight(npc);
                        break;
                }
            }
            return page;
        }
    }

    // Whoever is always there.
    private sealed class OthersTalk(Trials trials, Trial trial, bool second) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            bool mine = Is(player, trial, out Standing now);
            int turn = trial.Key == "spice_mom" || !second ? Standing.Works : Standing.Knows;
            return mine && now.Part == turn ? 1 : mine && trial.Key == "old_musician" && !second && now.Part == Standing.Knows ? 10 : 50;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer is Learns or Gets)
            {
                _ = trials.Reach(player, trial, answer == Learns ? Standing.Knows : Standing.Ready);
            }
            return page;
        }
    }

    //=========================
    // what is at a place
    //=========================

    /// <summary>What he finds where he was sent to. It is his: it goes when he has left it for good, and is there again when he comes back.</summary>
    private sealed class Scene(Trials trials, Player player, Trial trial, Vector3 place) : PlayerScript(player)
    {
        private readonly List<Npc> mAlive = [];
        private bool mComplete, mFound;

        public bool Has(Npc npc) => mAlive.Contains(npc);
        public bool IsFighting => mAlive.Any(n => n.InCombat);
        public bool IsEmpty => mComplete && mAlive.Count == 0 && !trial.Searches && mOver < World.Time;
        private TimeSpan mOver = TimeSpan.MaxValue;

        protected override async Task Run()
        {
            On("creature_died", e =>
            {
                if (mAlive.FirstOrDefault(n => n.Id == e.Subject) is not { } dead)
                {
                    return;
                }
                mAlive.Remove(dead);
                if (mAlive.Count > 0)
                {
                    return;
                }
                mOver = World.Time + TimeSpan.FromMinutes(3);                   // their corpses
                _ = trials.Reach(Player, trial, trial.Meets != null && !trial.MayKill ? Killed : Standing.Ready,
                    trial.Key == "the_ring" ? "padawan_trials_received_the_ring" : trial.Meets == null ? "padawan_trials_progress" : "");
            });
            if (trial.Searches)
            {
                Vector3 camp = place + new Vector3(9, 0, 7);
                Build("object/building/poi/shared_anywhere_fs_intro_camp.iff", camp with { Y = World.GroundHeight(camp.X, camp.Z) });
                WorldObject bones = Put("object/tangible/jedi/shared_padawan_trials_skeleton.iff", ("frn_n", "skeleton_human"), new Place(0, place), "@quest/hero_of_tatooine/system_messages:menu_search");
                OnUse(bones, user =>
                {
                    if (!user.Equals(Player) || Vector3.Distance(user.WorldPosition, place) > 8)
                    {
                        return;
                    }
                    bool first = !mFound && Is(user, trial, out Standing now) && now.Part == Standing.Works;
                    mFound = true;
                    if (first)
                    {
                        _ = trials.Reach(user, trial, Standing.Ready, "successful_search_msg");
                    }
                    else
                    {
                        user.Tell(Force.Say(Texts, "already_searched"));
                    }
                });
            }
            if (trial.Meets is { } met)
            {
                await Appear(met.Who, place, true);
            }
            for (int i = 0; i < trial.Hunts.Length; i++)
            {
                float angle = i * MathF.Tau / trial.Hunts.Length, away = trial.Hunts.Length > 1 ? 6 : 0;
                await Appear(trial.Hunts[i], place + new Vector3(MathF.Sin(angle) * away, 0, MathF.Cos(angle) * away), false);
            }
            mComplete = true;
            if (mAlive.Count == 0 && !trial.Searches)
            {
                mOver = World.Time;                                             // nobody could come: tried again
            }
        }

        private const int Killed = Standing.Killed;

        private async Task Appear(int who, Vector3 at, bool calm)
        {
            if (await Spawn((ulong)who, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }) { Calm = calm, Facing = Random.Shared.NextSingle() * MathF.Tau }) is { } npc)
            {
                mAlive.Add(npc);
            }
        }

        /// <summary>He has asked for it.</summary>
        public async Task Fight(Npc npc)
        {
            await Delay(TimeSpan.FromSeconds(2));
            if (Has(npc) && Player.Exists && !Player.IsDead)
            {
                npc.BeCalm(false);
                npc.MakeAttackable(Player);
                npc.Attack(Player);
            }
        }
    }
}

/// <summary>The Force shrines of the galaxy, as the client's own world has them: planet, its number for it, and where.</summary>
internal static class Shrines
{
    public static readonly (uint Planet, ulong Id, Vector3 At)[] All =
    [
        (0, 7345533, new(-6907.3f, 448f, 4524.3f)), (0, 7345540, new(-7391.6f, 234.8f, -3941.3f)), (0, 7345554, new(6092.9f, 342f, -5581.4f)), (0, 7345561, new(6301f, 351.9f, 6684.9f)), (0, 7345568, new(-2384.4f, 219f, 6390f)),
        (1, 6045480, new(-6173.2f, 34.1f, 4117.1f)), (1, 6045494, new(2163.6f, 160f, 7545.1f)), (1, 6045501, new(2640.8f, 11.2f, -1539.8f)), (1, 6045508, new(-1814.2f, 8.8f, -6205.1f)), (1, 6045522, new(-6999.4f, 11.3f, -5272.8f)),
        (2, 7325403, new(-4961.5f, 130f, -3496.4f)), (2, 7325410, new(-4148.2f, 118.3f, 5923.2f)), (2, 7325417, new(3087.5f, 124.2f, 4884.1f)), (2, 7325424, new(5570.6f, 99.9f, -1517.4f)), (2, 7325438, new(1654.9f, 102.6f, -5768.2f)),
        (3, 7255422, new(-3870.9f, 0f, -4470.5f)), (3, 7255429, new(5116.9f, 17.3f, 1921f)), (3, 7255436, new(670.4f, 205f, 5545.4f)), (3, 7255443, new(-5627.5f, 399.4f, 4810.6f)), (3, 7255457, new(-5055.8f, 200.5f, -1706.4f)),
        (4, 6625591, new(-3641.1f, 16.6f, -6033.8f)), (4, 6625598, new(-5806.7f, 33.5f, 1974.3f)), (4, 6625605, new(-2132.8f, 105.3f, 5935.7f)), (4, 6625619, new(5455.1f, 16.8f, 3802.5f)), (4, 6625626, new(4978.8f, 114.7f, -5677.5f)),
        (5, 7525395, new(7182.3f, 329.6f, -238f)), (5, 7525440, new(-6859.1f, 474.7f, -1940.5f)), (5, 7525447, new(2378f, 292.5f, -477f)), (5, 7525454, new(-2582.7f, 3.5f, -6187.6f)),
        (6, 6885431, new(307f, 80.4f, -981.6f)), (6, 6885438, new(-6375.6f, 75.2f, 6400.8f)), (6, 6885445, new(6854.2f, 84.7f, -1225f)), (6, 6885452, new(-4496.6f, 179.8f, -7535f)), (6, 6885459, new(-926.1f, 83.8f, 6043.2f)),
        (7, 6535834, new(-5785.9f, 225.3f, 4475.1f)), (7, 6535841, new(-5494.2f, 105.4f, -3242.8f)), (7, 6535869, new(318.1f, 13.7f, 5839.8f)), (7, 7835391, new(5760.1f, 654.8f, -5211.1f)),
        (8, 5996497, new(-6505.9f, 73.4f, -3670.6f)), (8, 5996504, new(5264.4f, 187.2f, 110.3f)), (8, 5996539, new(-3622.9f, 247.1f, 5278f)), (8, 5996546, new(5633f, 193.7f, 6012.3f)), (8, 5996560, new(5958.1f, 154.6f, -5687.2f)),
        (9, 6845418, new(-4585.3f, 587.8f, -3764.3f)), (9, 6845425, new(2389.6f, 79.7f, -4937.8f)), (9, 7665623, new(6455.2f, 17.9f, 6420.3f)), (9, 7665630, new(-3362.3f, 234.8f, 6911.8f))
    ];
}
