using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// The trials of a knight (docs/JEDI.md): fourteen of them, each told at another shrine, with a choice between light and dark on the way. Jedi/trials.cs has the shrines and
/// sends whoever is a padawan here. How far he is is the step of one quest; how many he has is counted with it.
/// </summary>
internal sealed class Knights(Councils councils) : Script
{
    private const string Texts = "jedi_trials", Discipline = "force_discipline_", Branches = "force_sensitive_";
    public const string Knight = "force_title_jedi_rank_03";
    private const ulong Killed = 1, Warned = 2;

    public static readonly Quest Way = new("knight_trials");
    private static readonly string[] mPlanets = ["corellia", "dantooine", "dathomir", "endor", "lok", "naboo", "rori", "talus", "tatooine", "yavin4"];
    private static readonly uint[] mShrines = [.. Shrines.All.Select(s => s.Planet)];

    private readonly Dictionary<ulong, TimeSpan> mLooked = [];
    private Dictionary<ulong, string> mKinds = [];

    protected override async Task Run()
    {
        string names = string.Join(',', KnightRules.Names);
        mKinds = (await Db.Query($"SELECT id, stf_variable_id FROM {Db.Table("non_persistent_npcs")} WHERE FIND_IN_SET(stf_variable_id, {names})")).ToDictionary(r => r.Id(0), r => r.Text(1));
        On("creature_died", Died);
        On("player_left_zone", e => mLooked.Remove(e.Subject));
        await Stand();
    }

    //=========================
    // how far he is
    //=========================

    private static KnightStep Of(Player player) => KnightStep.Of(Way.StepOf(player));

    /// <summary>"At least two level 4 boxes in Jedi skills", and "at least 230 points spent on Jedi skills (includes FS skills)" (players' guide, January 2005).</summary>
    private static bool IsEligible(Player player) => player.SkillsIn(Discipline, "_04") >= Force.Setting("knight_branches", 2)
        && player.SkillPointsIn(Discipline, Branches) >= Force.Setting("knight_points", 230);

    private static int ShrineOf(Player player, int number) => KnightRules.Shrine(player.Id, Way.Of(player)?.TimesTaken ?? 0, number, mShrines);
    private static string PlanetOf(int shrine) => mPlanets[mShrines[shrine]];

    private static Window Message(string title, params string[] texts) => new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Texts}:{title}")
        .Set("Prompt.lblPrompt", "Text", string.Join(' ', texts.Select(t => t.StartsWith('=') ? t[1..] : $"@{Texts}:{t}"))).Set("btnRevert", "Visible", "false").Set("", "Size", "480,320")
        .Set("btnOk", "Text", $"@{Texts}:button_okay").On("", Window.Ok).On("", Window.Cancelled);

    private void Tell(Player player, string title, params string[] texts) => _ = Show(player, Message(title, texts).Set("btnCancel", "Visible", "false"));

    /// <summary>Now and then for every padawan: he is asked as soon as he may, and warned when he may no longer.</summary>
    public async Task LookAfter(Player player)
    {
        if (player.HasSkill(Knight) && Council.Of(player) != 0 || mLooked.GetValueOrDefault(player.Id) > World.Time || player.InCombat || player.IsDead)
        {
            return;
        }
        mLooked[player.Id] = World.Time + TimeSpan.FromSeconds(20);
        bool may = IsEligible(player);
        QuestProgress? on = Way.Of(player);
        if (on is not { State: QuestState.Active })
        {
            if (may && Council.Of(player) == 0 && on == null && await Way.Start(player, KnightStep.Invited))
            {
                Tell(player, "knight_trials_title", "knight_trials_intro_shortened", PlanetOf(ShrineOf(player, 0)), "knight_trials_intro_msg_end");
            }
            return;
        }
        if (!may && Of(player).IsOn && Way.CountOnce(player, Warned))
        {
            Tell(player, "knight_trials_title", "knight_trials_no_longer_eligible");
        }
    }

    //=========================
    // the shrines
    //=========================

    /// <summary>A padawan kneels at this shrine and meditates. False: it has nothing to say to him about these trials.</summary>
    public async Task<bool> Meditate(Player player, int shrine)
    {
        if (Council.Of(player) != 0)
        {
            return false;
        }
        QuestProgress? on = Way.Of(player);
        if (on is not { State: QuestState.Active })
        {
            // He has left a council, or was sent away, and wants to begin anew.
            if (!IsEligible(player) || !await Way.Start(player, KnightStep.Invited))
            {
                return false;
            }
        }
        KnightStep now = Of(player);
        if (!now.Told)
        {
            int where = ShrineOf(player, now.Number);
            if (where != shrine)
            {
                if (mShrines[where] == World.PlanetId)
                {
                    Tell(player, "force_shrine_title", "knight_shrine_wrong");
                }
                else if (now.IsOn)
                {
                    Tell(player, "knight_trials_next_trial_title", "knight_trials_next_trial_msg", PlanetOf(where), "knight_trials_next_trial_msg_end");
                }
                else
                {
                    player.Tell(new Message(Texts, "knight_shrine_reminder") { OtherKey = (Texts, PlanetOf(where)) });
                }
                return true;
            }
            if (!now.IsOn)
            {
                if (!IsEligible(player))
                {
                    Tell(player, "knight_trials_title", "knight_trials_no_longer_eligible");
                    return true;
                }
                if (await Show(player, Message("force_shrine_title", "knight_trials_start_query").Set("btnOk", "Text", $"@{Texts}:button_yes").Set("btnCancel", "Text", $"@{Texts}:button_no")) is not { Event: 0 })
                {
                    return true;
                }
                now = new KnightStep(0, 1, false);
            }
            if (now.Number >= KnightRules.Choice && now.Side == 0)
            {
                if (await Choose(player) is not (> 0 and int side))
                {
                    return true;
                }
                now = now with { Side = side };
            }
            if (Way.StepOf(player) is var step && KnightStep.Of(step) is var still && (still.Told || !await Way.Advance(player, (now with { Told = true }).Step)))
            {
                return true;
            }
            now = Of(player);
        }
        Recall(player, now);
        return true;
    }

    private void Recall(Player player, KnightStep now)
    {
        if (KnightRules.At(now.Side, now.Number) is { } trial)
        {
            // Those with a number end so: "Rebel Commandos killed: "
            Tell(player, "force_shrine_title", trial.Count > 1 ? [trial.Key, $"={Way.Of(player)?.Counted(Killed) ?? 0}"] : [trial.Key]);
        }
    }

    /// <summary>"The Force has drawn you here and a choice must now be made." 0: he hasn't chosen, or can't choose that.</summary>
    private async Task<int> Choose(Player player)
    {
        WindowAnswer? answer = await Show(player, Message("force_shrine_title", "council_choice_msg").Set("btnOk", "Text", $"@{Texts}:button_lightside").Set("btnCancel", "Text", $"@{Texts}:button_cancel")
            .Set("btnRevert", "Visible", "true").Set("btnRevert", "Text", $"@{Texts}:button_darkside").On("btnRevert", Window.Pressed));
        int side = answer switch { { Event: 0 } => KnightRules.Light, { Event: 2 } => KnightRules.Dark, _ => 0 };
        if (side == 0)
        {
            player.Tell(Force.Say(Texts, "council_choice_delayed"));
        }
        else if (player.Side == Council.EnemyOf(side))
        {
            Tell(player, "force_shrine_title", side == KnightRules.Light ? "faction_wrong_choice_light" : "faction_wrong_choice_dark");
            return 0;
        }
        else
        {
            player.Tell(Force.Say(Texts, side == KnightRules.Light ? "council_chosen_light" : "council_chosen_dark"));
        }
        return side;
    }

    //=========================
    // the fights
    //=========================

    private void Died(ScriptEvent e)
    {
        if (!mKinds.TryGetValue((ulong)e.Number("template"), out string? kind))
        {
            return;
        }
        foreach (Player player in Band.HitBy(e))
        {
            if (!QuestBook.IsReady(player) || Of(player) is not { Told: true } now || KnightRules.At(now.Side, now.Number) is not { } trial || !trial.Names.Contains(kind))
            {
                continue;
            }
            if (now.Side != 0 && player.Side == Council.EnemyOf(now.Side))
            {
                Tell(player, "knight_trials_title", now.Side == KnightRules.Light ? "faction_wrong_light" : "faction_wrong_dark");
                continue;
            }
            int killed = Way.Count(player, Killed);
            if (killed < trial.Count)
            {
                player.Tell(Force.Say(Texts, "knight_trials_progress"));
            }
            else if (killed == trial.Count)
            {
                player.Tell(Force.Say(Texts, "knight_trials_current_trial_complete"));
                _ = Next(player, now);
            }
        }
    }

    private async Task Next(Player player, KnightStep now)
    {
        if (!IsEligible(player))
        {
            if (await Way.Fail(player))
            {
                Tell(player, "knight_trials_title", "knight_trials_being_removed");
            }
            return;
        }
        if (now.Number < KnightRules.Count)
        {
            if (await Way.Advance(player, new KnightStep(now.Side, now.Number + 1, false).Step))
            {
                Tell(player, "knight_trials_next_trial_title", "knight_trials_next_trial_msg", PlanetOf(ShrineOf(player, now.Number + 1)), "knight_trials_next_trial_msg_end");
            }
            return;
        }
        if (await Way.Finish(player))
        {
            if (!player.HasSkill(Knight))
            {
                player.Teach(Knight);
            }
            await councils.Welcome(player, now.Side);
            Tell(player, "knight_trials_title", now.Side == KnightRules.Light ? "knight_trials_completed_light" : "knight_trials_completed_dark");
            Raise(new ScriptEvent("became_knight", player.Id).With("side", now.Side == KnightRules.Light ? "light" : "dark"));
        }
    }

    //=========================
    // those who can't be met by chance
    //=========================

    private sealed record Post(ulong Kind, ulong Building, int Room, Vector3 At, float Spread, TimeSpan Again);

    // Between the walls of a base there is no clear ground: somewhere to where one can walk from its middle, not all in one place.
    private static Vector3 Near(Vector3 middle)
    {
        for (int i = 0; i < 20; i++)
        {
            float angle = Random.Shared.NextSingle() * MathF.Tau, away = 3 + Random.Shared.NextSingle() * 12;
            Vector3 at = middle + new Vector3(MathF.Sin(angle) * away, 0, MathF.Cos(angle) * away);
            if (World.FreeWay(middle, at))
            {
                return at;
            }
        }
        return middle;
    }

    private async Task Stand()
    {
        List<(Post Post, TimeSpan When)> due = [];
        foreach (Row row in await Db.Query($"SELECT npc_id, number, building_id, room, x, y, z, spread, seconds FROM {Db.Table("knight_foes")} WHERE planet_id = {World.PlanetId}"))
        {
            Post post = new(row.Id(0), row.Id(2), row.Int(3), new((float)row.Number(4), (float)row.Number(5), (float)row.Number(6)), (float)row.Number(7), TimeSpan.FromSeconds(row.Number(8)));
            due.AddRange(Enumerable.Repeat((post, World.Time), row.Int(1)));
        }
        Dictionary<ulong, Post> alive = [];
        On("creature_died", e =>
        {
            if (alive.Remove(e.Subject, out Post? post))
            {
                due.Add((post, World.Time + post.Again));
            }
        });
        while (due.Count > 0 || alive.Count > 0)
        {
            foreach (var one in due.Where(d => d.When <= World.Time).ToArray())
            {
                if (one.Post.Building != 0 && !new WorldObject(one.Post.Building).Exists)
                {
                    continue;                                           // the zone is still building its caves
                }
                due.Remove(one);
                Vector3 at = one.Post.At;
                if (one.Post.Building == 0)
                {
                    at = World.ClearGround(at, 0, one.Post.Spread, true) ?? Near(at);
                    at.Y = World.GroundHeight(at.X, at.Z);
                }
                if (await Spawn(one.Post.Kind, new Place(one.Post.Building == 0 ? 0 : one.Post.Building + (ulong)one.Post.Room, at) { Facing = Random.Shared.NextSingle() * MathF.Tau }) is { } npc)
                {
                    alive[npc.Id] = one.Post;
                }
                else
                {
                    due.Add((one.Post, World.Time + TimeSpan.FromMinutes(1)));
                }
            }
            await Delay(TimeSpan.FromSeconds(5));
        }
    }
}
