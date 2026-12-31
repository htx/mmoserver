using System.Numerics;

namespace Scripts.Jedi;

/// <summary>What all who give work ask first.</summary>
internal static class Work
{
    /// <summary>He has taken something in this phase, from whomever.</summary>
    public static bool IsBusy(Player player) => Force.TakenNow(player) != null;

    /// <summary>He may have this one now: never done, and nothing else taken in this phase.</summary>
    public static bool IsFree(Player player, params string[] quests) => !IsBusy(player) && quests.All(q => new Quest(q).CanStart(player));

    /// <summary>"You are only able to accept one Force-sensitive quest per village stage."</summary>
    public static async Task<bool> Take(Player player, string quest, int step = 1)
    {
        if (!await new Quest(quest).Start(player, step))
        {
            return false;
        }
        player.Tell(Force.Say(Force.Utils, "quest_accepted"));
        return true;
    }

    public static bool IsNear(Player player, Vector3 place, float within) => player.Parent == 0 && Vector2.Distance(new(player.WorldPosition.X, player.WorldPosition.Z), new(place.X, place.Z)) < within;
}

/// <summary>
/// Captain Sarguillo's patrols (ranged accuracy): ten times eight points, further and further out. One to three Shadows at a point have to die before the next point; a raiding party, which is
/// more than three, has to be left alone. Ten more bring a banner.
/// </summary>
internal sealed class Patrols : Script, IConversation
{
    private const int Accept = 301, Restart = 302, Report = 303, More = 304;
    private const int Points = 8;
    private const string Texts = "quest/force_sensitive/fs_patrol";
    private static readonly Quest mFirst = new("fs_patrol"), mSecond = new("fs_patrol_more");
    // How far the points of a patrol are: the client's journal table.
    private static readonly int[] mRadius = [550, 600, 650, 700, 750, 800, 850, 900, 950, 1000, 1100, 1150, 1200, 1250, 1300, 1400, 1500, 1600, 1800, 2000];

    // What is counted for a patrol: the number its points are drawn by, that it has failed, each point, and the one with Shadows that he is at.
    private const ulong Seed = 1, Failed = 2, Point = 100, Met = 200;

    private readonly Dictionary<ulong, (int Point, bool Raiders, Band Band)> mBands = [];

    protected override async Task Run()
    {
        Converse(Talks.Patrol, this);
        On("creature_died", e =>
        {
            if (On(new Player(e.Subject)) is not null)
            {
                Fail(new Player(e.Subject), "failed_death");
            }
        });
        On("quests_loaded", e => { if (On(new Player(e.Subject)) is not null) { ShowPoints(new Player(e.Subject)); } });
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(2));
            foreach (Player player in World.Players.Where(QuestBook.IsReady))
            {
                if (On(player) is { } at)
                {
                    Look(player, at.Quest, at.Number);
                }
            }
            foreach (ulong gone in mBands.Where(b => !new Player(b.Key).Exists || On(new Player(b.Key)) is null).Select(b => b.Key).ToArray())
            {
                Leave(gone);
            }
        }
    }

    // The patrol he is on, 0 to 19.
    private static (Quest Quest, int Number)? On(Player player) =>
        mFirst.StepOf(player) is > 0 and var first ? (mFirst, first - 1) : mSecond.StepOf(player) is > 0 and var second ? (mSecond, second + 9) : null;

    private static Vector3 PlaceOf(int seed, int number, int point)
    {
        Random dice = new(seed * 31 + point);
        float angle = MathF.Tau * (point + (float)dice.NextDouble() * 0.6f) / Points, away = mRadius[number] * (0.75f + 0.25f * (float)dice.NextDouble());
        float x = Math.Clamp(Force.Village.X + MathF.Sin(angle) * away, -7900, 7900), z = Math.Clamp(Force.Village.Z + MathF.Cos(angle) * away, -7900, 7900);
        return new Vector3(x, World.GroundHeight(x, z), z);
    }

    // Who is at a point: nobody, one to three, or a raiding party of five to eight.
    private static int StrengthAt(int seed, int point) => (new Random(seed * 53 + point).Next(8)) switch { 0 or 1 => 0, 2 => 1, 3 => 2, 4 or 5 => 3, _ => 5 + new Random(seed * 97 + point).Next(4) };

    private static void ShowPoints(Player player)
    {
        if (On(player) is not var (quest, number) || quest.Of(player) is not { } on || on.Counted(Seed) == 0)
        {
            return;
        }
        int seed = on.Counted(Seed);
        for (int i = 0; i < Points; i++)
        {
            if (on.Counted(Point + (ulong)i) == 0 && on.Counted(Failed) == 0)
            {
                player.AddWaypoint($"Patrol Point {i + 1}", PlaceOf(seed, number, i));
            }
            else
            {
                player.RemoveWaypoint($"Patrol Point {i + 1}");
            }
        }
    }

    public static void HidePoints(Player player)
    {
        for (int i = 1; i <= Points; i++)
        {
            player.RemoveWaypoint($"Patrol Point {i}");
        }
    }

    // A patrol begins, or begins anew.
    private static void Begin(Player player, Quest quest)
    {
        quest.Count(player, Seed, 1 + Random.Shared.Next(1000000));
        ShowPoints(player);
    }

    private void Look(Player player, Quest quest, int number)
    {
        QuestProgress on = quest.Of(player)!;
        int seed = on.Counted(Seed);
        if (seed == 0 || on.Counted(Failed) > 0)
        {
            return;
        }
        for (int i = 0; i < Points; i++)
        {
            if (on.Counted(Point + (ulong)i) > 0 || on.Counted(Met + (ulong)i) > 0 || !Work.IsNear(player, PlaceOf(seed, number, i), 64))
            {
                continue;
            }
            if (mBands.TryGetValue(player.Id, out var before))
            {
                if (!before.Raiders && !before.Band.IsCleared)
                {
                    Fail(player, "failed_previous_point");
                    return;
                }
                Leave(player.Id);
            }
            int strength = StrengthAt(seed, i), point = i;
            player.Tell(Force.Say(Texts, strength switch { 0 => "no_objective", <= 3 => $"small_group{strength}", _ => $"large_group{strength}" }));
            if (strength == 0)
            {
                Reached(player, quest, point);
                return;
            }
            bool raiders = strength > 3;
            quest.CountOnce(player, Met + (ulong)point);
            Vector3 place = PlaceOf(seed, number, i);
            Vector3 away = Vector3.Normalize((place - player.WorldPosition) with { Y = 0 } + new Vector3(0.1f, 0, 0)) * (raiders ? 45 : 25);
            Band band = null!;
            band = new Band(player.WorldPosition + away, "", [new Troop(Shadows.Outlaws, Math.Max(1, strength - strength / 3)), .. strength >= 3 ? new[] { new Troop(Shadows.Pirates, strength / 3) } : []], raiders ? 8 : 4)
            {
                Died = (_, by) =>
                {
                    if (raiders && by.Contains(player))
                    {
                        Fail(player, "failed_killed_dont_kill_npc");
                    }
                    else if (!raiders && band.IsCleared)
                    {
                        Reached(player, quest, point);
                    }
                }
            };
            mBands[player.Id] = (point, raiders, band);
            Start(band);
            if (raiders)
            {
                Reached(player, quest, point);
            }
            return;
        }
    }

    private static void Reached(Player player, Quest quest, int point)
    {
        quest.CountOnce(player, Point + (ulong)point);
        player.RemoveWaypoint($"Patrol Point {point + 1}");
        player.FlyText(player, Texts, "patrol_point", 0, 255, 0);
    }

    private void Fail(Player player, string why)
    {
        if (On(player) is var (quest, _) && quest.CountOnce(player, Failed))
        {
            player.Tell(Force.Say(Texts, why));
            HidePoints(player);
        }
        Leave(player.Id);
    }

    private void Leave(ulong player)
    {
        if (mBands.Remove(player, out var band))
        {
            End(band.Band);
        }
    }

    private static bool IsComplete(QuestProgress on) => Enumerable.Range(0, Points).All(i => on.Counted(Point + (ulong)i) > 0);

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 21;
        }
        if (On(player) is var (quest, _))
        {
            QuestProgress on = quest.Of(player)!;
            return on.Counted(Failed) > 0 ? 14 : IsComplete(on) ? 10 : 6;
        }
        if (Force.IsDone(player, "fs_patrol_more"))
        {
            return 18;
        }
        if (Force.IsDone(player, "fs_patrol"))
        {
            return Force.TakenNow(player) is { } taken && taken.Name == "fs_patrol" ? 15 : 20;
        }
        return Work.IsBusy(player) ? 19 : 1;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Accept when Work.IsFree(player, "fs_patrol"):
                _ = Take(player, "fs_patrol");
                return page;
            case More when mSecond.CanStart(player):
                _ = Take(player, "fs_patrol_more");
                return page;
            case Restart when On(player) is var (quest, _):
                _ = Again(player, quest);
                return page;
            case Report when On(player) is var (quest, _) && IsComplete(quest.Of(player)!):
                int step = quest.StepOf(player);
                if (step < 10)
                {
                    _ = Next(player, quest, step + 1);
                    return page + step % 3;
                }
                _ = quest.Finish(player);
                return quest == mSecond ? 17 : 15;
            default:
                return page;
        }
    }

    private static async Task Take(Player player, string quest)
    {
        if (await Work.Take(player, quest))
        {
            Begin(player, quest == mFirst.Name ? mFirst : mSecond);
        }
    }

    // The same patrol with other points: the step again, with nothing counted.
    private async Task Again(Player player, Quest quest)
    {
        Leave(player.Id);
        if (await quest.Advance(player, quest.StepOf(player)))
        {
            Begin(player, quest);
        }
    }

    private static async Task Next(Player player, Quest quest, int step)
    {
        if (await quest.Advance(player, step))
        {
            Begin(player, quest);
        }
    }
}

/// <summary>
/// Whip's villagers (survival): five times a camp of the Shadows with a prisoner, who has to come home alive. Steps 1 to 15: for each the camp, the prisoner, the way home.
/// </summary>
internal sealed class Rescue : Script, IConversation
{
    private const string Texts = "quest/force_sensitive/fs_reflex", Tracks = "Sith Shadow tracks";
    private const string Camp = "object/building/poi/shared_anywhere_fs_intro_camp.iff";
    private const ulong Failed = 1, Found = 2, Beset = 3;
    private const int Accept = 301, Fetch = 301, NewBeacon = 302;
    private static readonly Vector3 mWhip = new(5283, 78.5f, -4226);
    private static readonly Quest mQuest = new("fs_rescue"), mCrates = new("fs_supplies");

    private readonly Dictionary<ulong, (Band Band, Npc Prisoner)> mCamps = [];
    private readonly Dictionary<ulong, Band> mAmbushes = [];
    private readonly HashSet<ulong> mBuilding = [];
    private readonly HashSet<ulong> mSaid = [];

    protected override async Task Run()
    {
        Converse(Talks.Whip, this);
        Converse(Talks.Prisoner, new Prisoner(this));
        On("player_incapacitated", e => Lose(new Player(e.Subject), "msg_phase_01_quest_fail_incap"));
        On("creature_died", e =>
        {
            Lose(new Player(e.Subject), "msg_phase_01_quest_fail_incap");
            if (mCamps.FirstOrDefault(c => c.Value.Prisoner.Id == e.Subject) is { Key: not 0 } camp)
            {
                Lose(new Player(camp.Key), "msg_phase_01_quest_failed");
            }
        });
        On("follower_gone", e => { if (mCamps.FirstOrDefault(c => c.Value.Prisoner.Id == e.Subject) is { Key: not 0 } camp) { Lose(new Player(camp.Key), "msg_phase_01_quest_failed"); } });
        // too far away: he waits, and is found by the waypoint
        On("follower_lost", e => { if (OwnerOf(e.Subject) is { } player) { player.AddWaypoint(Waits, mCamps[player.Id].Prisoner.WorldPosition); } });
        On("follower_found", e => OwnerOf(e.Subject)?.RemoveWaypoint(Waits));
        // the crowd is gone with the connection: "You have logged out and aborted your attempt"
        On("quests_loaded", e => Lose(new Player(e.Subject), "msg_phase_01_quest_fail_logout"));
        foreach (Player player in World.Players.Where(QuestBook.IsReady))
        {
            Lose(player, "msg_phase_01_quest_fail_logout");
        }
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(2));
            foreach (Player player in World.Players.Where(p => mQuest.StepOf(p) > 0))
            {
                Look(player);
            }
            foreach (ulong gone in mCamps.Where(c => !new Player(c.Key).Exists || mQuest.StepOf(new Player(c.Key)) == 0).Select(c => c.Key).ToArray())
            {
                Leave(gone);
            }
        }
    }

    internal const string Waits = "The villager";
    private Player? OwnerOf(ulong prisoner) => mCamps.FirstOrDefault(c => c.Value.Prisoner.Id == prisoner) is { Key: not 0 } camp ? new Player(camp.Key) : null;

    private static int PartOf(int step) => (step - 1) % 3;                  // 0 the camp, 1 the prisoner, 2 the way home
    private static int RescuedBy(int step) => (step - 1) / 3;

    private void Look(Player player)
    {
        int step = mQuest.StepOf(player);
        if (PartOf(step) == 0 && Spot.Of(mQuest, player) is { } tracks && !mBuilding.Contains(player.Id))
        {
            if (mQuest.Of(player)!.Counted(Found) > 0)
            {
                mBuilding.Add(player.Id);                           // he was gone while they pitched it
                _ = Again(player, step);
            }
            else if (Work.IsNear(player, tracks, 48))
            {
                mQuest.CountOnce(player, Found);
                _ = Pitch(player, tracks);
            }
            return;
        }
        if (PartOf(step) != 2 || !mCamps.TryGetValue(player.Id, out var camp))
        {
            return;
        }
        float home = Vector3.Distance(camp.Prisoner.WorldPosition with { Y = 0 }, mWhip with { Y = 0 });
        if (home < 45 && Work.IsNear(player, mWhip, 60))
        {
            _ = Home(player, step, camp.Prisoner);
        }
        else if (home is > 250 and < 600 && mQuest.CountOnce(player, Beset))
        {
            // "Be aware that Sith Shadows may attack you and the villager on the way back"
            Vector3 at = player.WorldPosition + Vector3.Normalize((mWhip - player.WorldPosition) with { Y = 0 }) * 45;
            Band ambush = new(at, "", [new Troop(Shadows.Pirates, 2)], 4) { Came = npc => npc.Attack(player) };
            if (mAmbushes.Remove(player.Id, out Band? old))
            {
                End(old);
            }
            mAmbushes[player.Id] = ambush;
            Start(ambush);
        }
    }

    // "The tracks you are following end here": their camp is within 250 metres.
    private async Task Pitch(Player player, Vector3 tracks)
    {
        mBuilding.Add(player.Id);
        player.Tell(Force.Say(Texts, "msg_phase_01_find_theater_waypoint"));
        player.RemoveWaypoint(Tracks);
        Vector3 place = World.ClearGround(tracks, 90, 240, true) ?? tracks;
        Band band = new(place, Camp, [new Troop(Shadows.Pirates, 3), new Troop(Shadows.Outlaws, 1)], 14);
        Start(band);
        if (await Spawn((ulong)(Random.Shared.Next(2) == 0 ? People.Prisoner1 : People.Prisoner2), new Place(0, place with { X = place.X + 2, Y = World.GroundHeight(place.X + 2, place.Z) }) { Calm = true }) is { } prisoner
            && await mQuest.Advance(player, mQuest.StepOf(player) + 1))
        {
            mCamps[player.Id] = (band, prisoner);
        }
        else
        {
            End(band);
            Lose(player, "msg_phase_01_quest_error_theater_fail");
        }
        mBuilding.Remove(player.Id);
    }

    private async Task Home(Player player, int step, Npc prisoner)
    {
        if (!mCamps.Remove(player.Id, out var camp))
        {
            return;
        }
        prisoner.PartWays();
        player.RemoveWaypoint(Waits);
        prisoner.Say($"@conversation/fs_reflex1_prisoner:s_1150de7c");
        int rescued = RescuedBy(step) + 1;
        if (rescued < 5 ? await mQuest.Advance(player, step + 1) : await mQuest.Finish(player))
        {
            player.Tell(rescued < 5 ? new Message(Texts, "msg_phase_01_quest_continue") { Number = 5 - rescued } : new Message(Texts, "msg_phase_01_quest_finished"));
        }
        End(camp.Band);
        prisoner.WalkTo(new Place(0, new Vector3(5300, 78.5f, -4200)));
        await Delay(TimeSpan.FromSeconds(12));
        prisoner.Destroy();
    }

    // This one is lost: Whip has another, but none of those already home is.
    private void Lose(Player player, string why)
    {
        int step = mQuest.StepOf(player);
        if (step == 0 || PartOf(step) == 0)
        {
            return;
        }
        player.Tell(Force.Say(Texts, why));
        player.RemoveWaypoint(Waits);
        Leave(player.Id);
        _ = Back(player, RescuedBy(step) * 3 + 1);
    }

    private async Task Again(Player player, int step)
    {
        await Back(player, step);
        mBuilding.Remove(player.Id);
    }

    private static async Task Back(Player player, int step)
    {
        if (await mQuest.Advance(player, step))
        {
            mQuest.Count(player, Failed);
        }
    }

    private void Leave(ulong player)
    {
        if (mCamps.Remove(player, out var camp))
        {
            new Player(player).RemoveWaypoint(Waits);
            End(camp.Band);
            camp.Prisoner.Destroy();
        }
        if (mAmbushes.Remove(player, out Band? ambush))
        {
            End(ambush);
        }
    }

    // The next tracks.
    private static void Send(Player player)
    {
        if (World.ClearGround(Force.Village, 600, 1024, true) is { } place)
        {
            Spot.Keep(mQuest, player, place);
            player.AddWaypoint(Tracks, place);
        }
    }

    private static async Task Take(Player player)
    {
        if (await Work.Take(player, mQuest.Name))
        {
            Send(player);
        }
    }

    private sealed class Prisoner(Rescue rescue) : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (!rescue.mCamps.TryGetValue(player.Id, out var mine) || !mine.Prisoner.Equals(npc))
            {
                return 4;
            }
            if (mine.Band.Alive.Count > 0)
            {
                return 3;
            }
            if (PartOf(mQuest.StepOf(player)) == 1)
            {
                _ = Free(player, npc);
                return 1;
            }
            return 2;
        }

        private static async Task Free(Player player, Npc npc)
        {
            if (await mQuest.Advance(player, mQuest.StepOf(player) + 1))
            {
                npc.Follow(player);
                player.AddWaypoint(Force.VillageWaypoint, mWhip, World.Planet);
            }
        }
    }

    //=========================
    // what Whip says, also of the crates (phase2.cs)
    //=========================

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return Force.Phase == 1 ? 22 : 19;
        }
        switch (Force.Phase)
        {
            case 1:
                return Rescues(player);
            case 2:
                return Crates(player);
            default:
                return 20;
        }
    }

    private int Rescues(Player player)
    {
        if (mQuest.StepOf(player) is > 0 and var step)
        {
            if (PartOf(step) != 0)
            {
                return 12;
            }
            QuestProgress on = mQuest.Of(player)!;
            if (Spot.Of(mQuest, player) != null)
            {
                return 12;
            }
            bool failed = on.Counted(Failed) > 0;
            Send(player);
            player.FillTalk(5 - RescuedBy(step));
            return Spot.Of(mQuest, player) == null ? 16 : failed ? 14 : 13;
        }
        if (Force.IsDone(player, mQuest.Name))
        {
            return mSaid.Add(player.Id) && Force.TakenNow(player)?.Name == mQuest.Name ? 15 : 18;
        }
        return Work.IsBusy(player) ? 17 : 1;
    }

    private int Crates(Player player)
    {
        if (mCrates.StepOf(player) is > 0 and var step)
        {
            if (PartOf(step) != 0 || mCrates.Of(player)!.Counted(Errands.Sent) > 0)
            {
                return 48;
            }
            bool failed = mCrates.Of(player)!.Counted(Failed) > 0;
            Errands.SendForCrate(player);
            player.FillTalk(5 - RescuedBy(step));
            return failed ? 51 : 49;
        }
        if (Force.IsDone(player, mCrates.Name))
        {
            return mSaid.Add(player.Id) && Force.TakenNow(player)?.Name == mCrates.Name ? 52 : 18;
        }
        return Work.IsBusy(player) ? 17 : 40;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer == NewBeacon && PartOf(Math.Max(mCrates.StepOf(player), 1)) == 0 && mCrates.StepOf(player) > 0)
        {
            _ = Errands.AnotherBeacon(player);
            return page;
        }
        if (answer == Accept && Force.Phase == 1 && Work.IsFree(player, mQuest.Name))
        {
            _ = Take(player);
            return page;
        }
        if (answer == Fetch && Force.Phase == 2 && Work.IsFree(player, mCrates.Name))
        {
            _ = Errands.TakeCrates(player);
            return page;
        }
        return answer == 0 ? page : 0;
    }
}
