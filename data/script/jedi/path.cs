using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// The way to the Village and the way out of it, on every planet (docs/VILLAGE.md): who is asked by the old man, what comes after the crystal, the camp, and at the end
/// Mellichae. It also keeps the time of the Village and what goes on away from it. command_table.scripthook of /checkForceStatus starts it in every zone.
/// </summary>
[Script]
public sealed class Path : Script
{
    // The planets that have a ground to stand on: the tutorial, dungeons and space have no visits.
    private const uint Planets = 10;
    private static readonly TimeSpan Look = TimeSpan.FromSeconds(3), Again = TimeSpan.FromMinutes(1);
    private const float InSight = 120, Forgotten = 350;

    private sealed class Follower
    {
        public long EligibleAt, VisitAt;
        public int[] Secret = [];                               // badges of the hologrind
        public bool Known;
        public Script? Visit;                                   // somebody is with him, or after him
        public bool IsBusy => Visit != null;
    }

    private readonly Dictionary<ulong, Follower> mFollowers = [];
    private readonly Dictionary<ulong, (Quest Quest, int Step, Band Band)> mCamps = [];
    private readonly OldManTalk mTalk = new();

    protected override async Task Run()
    {
        On("command_used", async e =>
        {
            if (e.Text("command").Equals("checkforcestatus", StringComparison.OrdinalIgnoreCase))
            {
                Player player = new(e.Subject);
                player.Tell(Force.Say("jedi_spam", $"fs_progress_{await LevelOf(player)}"));
            }
        });
        await Force.ReadSettings();
        await Force.ReadClock();
        if (World.PlanetId >= Planets || !Force.IsReady)
        {
            return;
        }

        Converse(Talks.OldMan, mTalk);
        OnUse(Things.Crystal, [$"@{Force.Intro}:crystal_journal"], (player, _) => player.Console("/ui action questJournal"));
        OnUse(Things.WaypointDisk, (player, disk) => _ = ReadFirst(player, disk));
        OnUse(Things.CampDisk, (player, disk) => _ = ReadSecond(player, disk));
        OnUse(Things.Holocron, (player, holocron) => _ = Ask(player, holocron, false));
        OnUse(Things.SithHolocron, (player, holocron) => _ = Ask(player, holocron, true));
        Start(new Keepsakes());
        Start(new Errands());
        Councils councils = new();
        Knights knights = new(councils);
        Start(councils);
        Start(knights);
        Start(new Trials(knights));
        Start(new Sabers());
        Masters masters = new();
        Start(masters);
        if (World.Planet == "yavin4")
        {
            Start(new Enclaves(councils, masters));
        }

        On("quests_loaded", e => Know(new Player(e.Subject)));
        On("player_left_zone", e => mFollowers.Remove(e.Subject));
        foreach (Player player in World.Players.Where(QuestBook.IsReady))
        {
            await Know(player);
        }
        TimeSpan settings = World.Time, clock = World.Time;
        while (true)
        {
            await Delay(Look);
            if (World.Time >= settings)
            {
                settings = World.Time + Again;
                await Force.ReadSettings();
                foreach (Player player in World.Players.Where(QuestBook.IsReady))
                {
                    await LookWhetherReady(player);
                }
            }
            if (World.Time >= clock)
            {
                clock = World.Time + TimeSpan.FromSeconds(10);
                if (await Force.ReadClock())
                {
                    Raise(new ScriptEvent("village_phase", 0).With("number", Force.Number));
                    Log($"phase {Force.Phase} (number {Force.Number}) has begun");
                }
                foreach (Player player in World.Players.Where(QuestBook.IsReady))
                {
                    await TooLate(player);
                }
            }
            foreach (Player player in World.Players.Where(QuestBook.IsReady))
            {
                if (mFollowers.TryGetValue(player.Id, out Follower? follower) && follower.Known)
                {
                    await LookAfter(player, follower);
                }
            }
        }
    }

    //=========================
    // who is asked
    //=========================

    private async Task Know(Player player)
    {
        Follower follower = mFollowers[player.Id] = new Follower();
        if (await Db.Query($"SELECT eligible_at, visit_at FROM {Db.Table("character_force_path")} WHERE character_id = {player.Id}") is [Row row, ..])
        {
            follower.EligibleAt = (long)row.Number(0);
            follower.VisitAt = (long)row.Number(1);
        }
        follower.Known = true;
        await LookWhetherReady(player);
        await TooLate(player);
    }

    // 0 to 5; 5: he has all that it takes.
    private async Task<int> LevelOf(Player player)
    {
        if (Force.Way.Of(player) != null || (mFollowers.GetValueOrDefault(player.Id)?.EligibleAt ?? 0) > 0 || Force.IsWelcome(player))
        {
            return 5;
        }
        if (Force.Setting("hologrind") != 0)
        {
            int[] secret = await SecretOf(player);
            return ForceRules.Level(await Mastered(player, secret), secret.Length);
        }
        Dictionary<string, int> has = [];
        foreach (Row row in await Db.Query($"""
            SELECT c.name, COUNT(*) FROM {Db.Table("character_badges")} h INNER JOIN {Db.Table("badges")} b ON (b.Id = h.badge_id)
             INNER JOIN {Db.Table("badge_categories")} c ON (c.Id = b.category) WHERE h.character_id = {player.Id} GROUP BY c.name
            """))
        {
            has[row.Text(0)] = row.Int(1);
        }
        return ForceRules.Level(has, ForceRules.Categories.ToDictionary(c => c, c => (int)Force.Setting($"badges_{c}")));
    }

    private async Task LookWhetherReady(Player player)
    {
        if (mFollowers.GetValueOrDefault(player.Id) is not { Known: true, EligibleAt: 0 } follower || Force.Way.Of(player) != null || await LevelOf(player) < 5)
        {
            return;
        }
        follower.EligibleAt = Now;
        await SetVisit(player, follower);
        Log($"player {player.Id} feels the Force: the old man comes after {DateTimeOffset.FromUnixTimeSeconds(follower.VisitAt):u}");
        player.Tell(Force.Say("jedi_spam", "fs_progress_5"));
    }

    private static long Now => DateTimeOffset.UtcNow.ToUnixTimeSeconds();

    private static async Task SetVisit(Player player, Follower follower, double part = 1)
    {
        TimeSpan wait = ForceRules.Wait(Force.Time("visit_least_seconds", 3600), Force.Time("visit_most_seconds", 259200), Random.Shared.NextDouble()) * part;
        follower.VisitAt = Now + (long)wait.TotalSeconds;
        await Db.Query($"""
            INSERT INTO {Db.Table("character_force_path")} (character_id, eligible_at, visit_at) VALUES ({player.Id}, {follower.EligibleAt}, {follower.VisitAt})
              ON DUPLICATE KEY UPDATE eligible_at = VALUES(eligible_at), visit_at = VALUES(visit_at)
            """);
    }

    //=========================
    // the hologrind
    //=========================

    // The secret list: drawn once, and never told but by holocrons.
    private async Task<int[]> SecretOf(Player player)
    {
        if (mFollowers.GetValueOrDefault(player.Id) is { Secret.Length: > 0 } known)
        {
            return known.Secret;
        }
        async Task<int[]> Read() => [.. (await Db.Query($"SELECT badge_id FROM {Db.Table("character_force_professions")} WHERE character_id = {player.Id} ORDER BY place")).Select(r => r.Int(0))];
        int[] secret = await Read();
        if (secret.Length == 0)
        {
            int[] masters = [.. (await Db.Query($"""
                SELECT b.Id FROM {Db.Table("badges")} b INNER JOIN {Db.Table("badge_categories")} c ON (c.Id = b.category)
                 WHERE c.name = 'master' AND b.name LIKE '%\_master' AND b.name != 'social_politician_master' ORDER BY b.Id
                """)).Select(r => r.Int(0))];
            Random.Shared.Shuffle(masters);
            foreach ((int badge, int place) in masters.Take((int)Math.Clamp(Force.Setting("professions", 5), 1, 30)).Select((b, i) => (b, i + 1)))
            {
                await Db.Query($"INSERT IGNORE INTO {Db.Table("character_force_professions")} (character_id, place, badge_id) VALUES ({player.Id}, {place}, {badge})");
            }
            secret = await Read();
        }
        if (mFollowers.TryGetValue(player.Id, out Follower? follower))
        {
            follower.Secret = secret;
        }
        return secret;
    }

    private static async Task<int> Mastered(Player player, int[] badges)
    {
        HashSet<int> has = [.. (await Db.Query($"SELECT badge_id FROM {Db.Table("character_badges")} WHERE character_id = {player.Id}")).Select(r => r.Int(0))];
        return badges.Count(has.Contains);
    }

    // A holocron names the next of the secret professions but the last; then it is quiet. Without the hologrind it only hums, as after Publish 9.
    private async Task Ask(Player player, Item holocron, bool dark)
    {
        if (player.HasSkill(Trials.Padawan))
        {
            await Replenish(player, holocron);
            return;
        }
        if (Force.Setting("hologrind") == 0 || Force.Way.Of(player) != null)
        {
            player.Tell(Force.Say("jedi_spam", "holocron_no_effect"));
            return;
        }
        int[] secret = await SecretOf(player);
        HashSet<int> has = [.. (await Db.Query($"SELECT badge_id FROM {Db.Table("character_badges")} WHERE character_id = {player.Id}")).Select(r => r.Int(0))];
        int next = secret.Take(secret.Length - 1).FirstOrDefault(b => !has.Contains(b));
        if (next == 0 || await Db.Query($"SELECT name FROM {Db.Table("badges")} WHERE Id = {next}") is not [Row row, ..])
        {
            player.Tell(Force.Say("jedi_spam", "holocron_quiet"));
            return;
        }
        // "combat_brawler_master": the text files name the profession without the master
        player.Tell(new Message("jedi_spam", dark ? "holocron_dark_information" : "holocron_light_information") { OtherKey = ("skl_n", row.Text(0)[..row.Text(0).LastIndexOf('_')]) });
        holocron.Use();
    }

    // "Jedi can now use Holocrons to completely refill their Force power! ... you can't use another one for 23 hours" (players' guide, January 2005).
    private static async Task Replenish(Player player, Item holocron)
    {
        if (holocron.Parent != player.Inventory.Id)
        {
            return;
        }
        long again = Now + (long)Force.Time("holocron_seconds", 82800).TotalSeconds;
        await Db.Query($"INSERT IGNORE INTO {Db.Table("character_force_path")} (character_id) VALUES ({player.Id})");
        if (await Db.Query($"SELECT holocron_at FROM {Db.Table("character_force_path")} WHERE character_id = {player.Id}") is not [Row row, ..] || (long)row.Number(0) > Now)
        {
            player.Tell(Force.Say("jedi_spam", "holocron_quiet"));
            return;
        }
        if (!player.FillForce())
        {
            player.Tell(Force.Say("jedi_spam", "holocron_force_max"));
            return;
        }
        Db.Execute($"UPDATE {Db.Table("character_force_path")} SET holocron_at = {again} WHERE character_id = {player.Id}");
        player.Tell(Force.Say("jedi_spam", "holocron_force_replenish"));
        holocron.Use();
    }

    //=========================
    // what happens to him
    //=========================

    // In the open, away from the planet's towns, on foot and at peace: there the old man finds him, and others too.
    private static bool CanBeFound(Player player) =>
        player.IsReady && player.Parent == 0 && !player.InCombat && !player.IsDead && !player.IsIncapacitated && !player.IsMounted && !player.IsInTown(20);

    private async Task LookAfter(Player player, Follower follower)
    {
        // The end: with enough branches complete the old man comes again.
        if (Force.Way.Of(player) is { TimesDone: > 0 } && Force.Last.Of(player) == null && Force.BranchesOf(player) >= Force.Setting("exit_branches", 6) && Force.Last.CanStart(player))
        {
            if (await Force.Last.Start(player, Force.Waits))
            {
                await SetVisit(player, follower);
            }
            return;
        }

        int way = Force.Way.StepOf(player), last = Force.Last.StepOf(player);
        if (!follower.IsBusy && Now >= follower.VisitAt && CanBeFound(player))
        {
            Script? visit = null;
            if (follower.EligibleAt > 0 && (Force.Way.Of(player) is null or { State: QuestState.Failed or QuestState.Abandoned, TimesDone: 0 }))
            {
                visit = new OldMansVisit(player, mTalk, false);
            }
            else if (way == Force.Hunted)
            {
                visit = new Ambush(player);
            }
            else if (last == Force.Waits)
            {
                visit = new OldMansVisit(player, mTalk, true);
            }
            if (visit != null)
            {
                follower.Visit = visit;
                Start(visit);
                _ = AfterVisit(player, follower, visit);
            }
        }

        // The ones who had the disk are gone with it: others will come.
        if (way == Force.Ambush && !follower.IsBusy && (await Force.Find(player, Things.WaypointDisk)).Count == 0 && await Force.Way.Advance(player, Force.Hunted))
        {
            await SetVisit(player, follower, 0.2);
        }

        await LookAtCamp(player, way, last);
    }

    private async Task AfterVisit(Player player, Follower follower, Script visit)
    {
        while (visit is Visit { IsOver: false } && player.Exists)
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        End(visit);
        // Whoever has got what he came for is awaited by nobody for a while; the others come again.
        await SetVisit(player, follower, visit is Visit { WasSoon: true } ? 0.1 : 1);
        follower.Visit = null;
    }

    //=========================
    // the disks and the camps
    //=========================

    private const string IntroCamp = "object/building/poi/shared_anywhere_fs_intro_camp.iff";
    private const string CampWaypoint = "Sith Shadow camp";

    // "The disk contains information about the location of a camp where the soldiers were to report to"
    private async Task ReadFirst(Player player, Item disk)
    {
        int step = Force.Way.StepOf(player);
        if (step != Force.Ambush && step != Force.Camp)
        {
            player.Tell(Force.Say(Force.Intro, step == 0 || step > Force.Camp ? "read_disk_error" : "loot_disk1"));
            return;
        }
        if (World.ClearGround(player.WorldPosition, 400, 1024, true) is not { } place)
        {
            player.Tell(Force.Say(Force.Intro, "theater_retry"));
            return;
        }
        if (step == Force.Ambush && await Force.Way.Advance(player, Force.Camp))
        {
            disk.Use();
            Spot.Keep(Force.Way, player, place);
            player.AddWaypoint(CampWaypoint, place);
            player.Tell(Force.Say(Force.Intro, "read_disk1"));
        }
    }

    // "Orders to investigate this planet, specifically, a village south east of the science outpost"
    private async Task ReadSecond(Player player, Item disk)
    {
        if (Force.Way.StepOf(player) is not (Force.Camp or Force.Orders))
        {
            player.Tell(Force.Say(Force.Intro, "read_disk_error"));
            return;
        }
        if (await Force.Way.Advance(player, Force.Travels))
        {
            disk.Use();
            player.RemoveWaypoint(CampWaypoint);
            player.AddWaypoint(Force.VillageWaypoint, Force.Village, "dathomir");
            player.Tell(Force.Say(Force.Intro, "read_disk2"));
        }
    }

    // Whoever is near his camp finds somebody there; whoever leaves it for good finds them all again.
    private async Task LookAtCamp(Player player, int way, int last)
    {
        Quest? quest = way is Force.Camp or Force.Orders ? Force.Way : last == Force.Hunts ? Force.Last : null;
        bool up = mCamps.TryGetValue(player.Id, out var camp);
        if (quest == null)
        {
            if (mFinal.TryGetValue(player.Id, out Mellichae? done) && done.IsOver)
            {
                End(done);
                mFinal.Remove(player.Id);
            }
            if (up && camp.Band.Alive.All(n => !n.InCombat))
            {
                Leave(player);
            }
            return;
        }
        if (Spot.Of(quest, player) is not { } place)
        {
            // He has flown to another planet: they are looked for here.
            if (last == Force.Hunts && Spot.IsElsewhere(quest, player) && player.Parent == 0 && World.ClearGround(player.WorldPosition, 500, 1024, true) is { } other && await Force.Last.Advance(player, Force.Hunts))
            {
                Spot.Keep(quest, player, other);
                player.AddWaypoint(Mellichae.Waypoint, other);
            }
            return;
        }
        float distance = Vector3.Distance(player.WorldPosition, place);
        if (last == Force.Hunts)
        {
            if (!mFinal.ContainsKey(player.Id) && distance < 200 && !player.IsDead)
            {
                Mellichae final = mFinal[player.Id] = new Mellichae(player, place);
                Start(final);
            }
            else if (mFinal.TryGetValue(player.Id, out Mellichae? running) && (running.IsOver || distance > Forgotten && !running.IsFighting))
            {
                End(running);
                mFinal.Remove(player.Id);
                if (running.HasFailed && await Force.Last.Advance(player, Force.Waits) && mFollowers.TryGetValue(player.Id, out Follower? follower))
                {
                    player.RemoveWaypoint(Mellichae.Waypoint);
                    await SetVisit(player, follower);
                }
            }
            return;
        }
        if (up && (camp.Step == Force.Camp && way == Force.Camp && distance > Forgotten && !camp.Band.IsFighting || way == Force.Orders && camp.Band.IsCleared && World.Time > mCleared.GetValueOrDefault(player.Id) + TimeSpan.FromMinutes(6)))
        {
            Leave(player);
            if (way == Force.Orders && (await Force.Find(player, Things.CampDisk)).Count == 0 && await Force.Way.Advance(player, Force.Camp))
            {
                Spot.Keep(Force.Way, player, place);            // nobody has taken it off them: there are others by now
            }
            return;
        }
        if (!up && distance < InSight)
        {
            if (way == Force.Orders)
            {
                if ((await Force.Find(player, Things.CampDisk)).Count > 0 || !await Force.Way.Advance(player, Force.Camp))
                {
                    return;
                }
                Spot.Keep(Force.Way, player, place);
            }
            Band band = null!;
            band = new Band(place, IntroCamp, [new Troop(Shadows.Punks, 4)])
            {
                Came = npc => CarryDisk(npc, player, Things.CampDisk),
                Died = (_, _) =>
                {
                    if (band.IsCleared && Force.Way.StepOf(player) == Force.Camp)
                    {
                        mCleared[player.Id] = World.Time;
                        _ = Cleared(player, place);
                    }
                }
            };
            mCamps[player.Id] = (Force.Way, Force.Camp, band);
            Start(band);
        }
    }

    private readonly Dictionary<ulong, TimeSpan> mCleared = [];
    private readonly Dictionary<ulong, Mellichae> mFinal = [];

    private static async Task Cleared(Player player, Vector3 place)
    {
        if (await Force.Way.Advance(player, Force.Orders))
        {
            Spot.Keep(Force.Way, player, place);
        }
    }

    // The corpse has it for him alone. He gets it once, whoever of them he takes it from.
    private void CarryDisk(Npc npc, Player player, int type)
    {
        Item disk = npc.Carry(type, player);
        OnTake(disk, taker =>
        {
            if (!taker.Equals(player) || !player.HasRoomFor(1))
            {
                player.Tell(Force.Say("error_message", "inv_full"));
                return false;
            }
            if (!player.Has(Force.Family, type) && mTaking.Add((player.Id, type)))
            {
                _ = Receive(player, type);
            }
            return true;
        });
    }

    private readonly HashSet<(ulong, int)> mTaking = [];

    private async Task Receive(Player player, int type)
    {
        await player.Receive(Force.Family, type);
        await Delay(TimeSpan.FromSeconds(5));
        mTaking.Remove((player.Id, type));
    }

    private void Leave(Player player)
    {
        if (mCamps.Remove(player.Id, out var camp))
        {
            End(camp.Band);
        }
    }

    //=========================
    // too late
    //=========================

    // A phase has ended: what he had begun in it is failed.
    private static async Task TooLate(Player player)
    {
        if (!Force.IsReady)
        {
            return;
        }
        foreach ((Quest quest, _, _) in Force.Works)
        {
            if (quest.Of(player) is { State: QuestState.Active } on && on.TakenAt < Force.BegunAt && await quest.Fail(player))
            {
                Message? says = quest.Name switch
                {
                    "fs_rescue" => new("quest/force_sensitive/fs_reflex", "msg_phase_01_quest_fail_phase_done"),
                    "fs_supplies" => new("quest/force_sensitive/fs_reflex", "msg_phase_02_quest_fail_phase_done"),
                    "fs_array" => new("quest/force_sensitive/fs_crafting", "phase1_msg_quest_fail_phase_done"),
                    "fs_raid" => new("quest/quest_journal/fs_quests_sad", "wrong_phase"),
                    "fs_raid_2" => new("quest/quest_journal/fs_quests_sad2", "wrong_phase"),
                    _ => new(Force.Bases, "combat_quest_failed_timeout")
                };
                player.Tell(says);
                await Errands.Over(player, quest);
            }
        }
    }
}
