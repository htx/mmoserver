using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// Dageerin's camps (melee speed in the second phase, ranged defense in the third): eight of them, about a kilometre off. To some he has a waypoint, to the others leads a sensor. Three a day.
/// Odd steps: a camp; even ones: back to him.
/// </summary>
internal sealed class Raids : Script, IConversation
{
    private const int Accept = 301, Next = 302;
    private const string Camp = "object/building/poi/shared_anywhere_fs_intro_camp.iff", Waypoint = "Sith Shadow camp";
    private static readonly Vector3 mDageerin = new(5238, 78.5f, -4189);
    private static readonly Quest mFirst = new("fs_raid"), mSecond = new("fs_raid_2");

    // How far each camp is; less than 0: only the sensor finds it (the client's journal table).
    private static readonly int[] mAway1 = [-1000, 1000, 1000, -1000, 1200, -1000, -1000, 1000], mAway2 = [-1000, 1000, -1000, -1000, -1000, 1000, 1100, -1000];

    private readonly Dictionary<ulong, Band> mCamps = [];
    private readonly Dictionary<ulong, (float Distance, TimeSpan Until)> mSensors = [];

    protected override async Task Run()
    {
        Converse(Talks.Dageerin, this);
        Converse(Talks.Dageerin2, this);
        OnUse(Things.RadiationSensor, (player, sensor) => { _ = Sense(player); });
        for (int tick = 0; ; tick++)
        {
            await Delay(TimeSpan.FromSeconds(2));
            foreach (Player player in World.Players.Where(QuestBook.IsReady))
            {
                if (On(player) is { } at && at.Step % 2 == 1)
                {
                    Look(player, at.Quest, at.Step);
                    if (tick % 2 == 0)
                    {
                        Read(player, at.Quest);
                    }
                }
            }
            foreach (ulong gone in mCamps.Where(c => !new Player(c.Key).Exists || On(new Player(c.Key)) is not { } at || (at.Step % 2 == 0 && !c.Value.IsFighting
                && Vector3.Distance(new Player(c.Key).WorldPosition, c.Value.Place) > 150)).Select(c => c.Key).ToArray())
            {
                if (mCamps.Remove(gone, out Band? band))
                {
                    End(band);
                }
            }
        }
    }

    private static (Quest Quest, int Step)? On(Player player) =>
        mFirst.StepOf(player) is > 0 and var first ? (mFirst, first) : mSecond.StepOf(player) is > 0 and var second ? (mSecond, second) : null;

    private static int NumberOf(int step) => (step + 1) / 2;                // 1 to 8

    // Outlaws and pirates; the seventh has a taskmaster, the last has two (players' guide, December 2004). How many of the others: reconstructed.
    private static Troop[] TroopsOf(int number) => number switch
    {
        8 => [new Troop(Shadows.Taskmasters, 2), new Troop(Shadows.Pirates, 3)],
        7 => [new Troop(Shadows.Taskmasters, 1), new Troop(Shadows.Pirates, 4)],
        >= 4 => [new Troop(Shadows.Pirates, 3), new Troop(Shadows.Outlaws, 2)],
        _ => [new Troop(Shadows.Pirates, 1), new Troop(Shadows.Outlaws, 3)]
    };

    private void Look(Player player, Quest quest, int step)
    {
        if (mCamps.ContainsKey(player.Id) || Spot.Of(quest, player) is not { } place || !Work.IsNear(player, place, 70))
        {
            return;
        }
        player.Tell("The sensor's needle is at its end: the camp is within 64 meters.");
        Band band = null!;
        band = new Band(place, Camp, TroopsOf(NumberOf(step)))
        {
            Died = (_, _) =>
            {
                if (band.IsCleared && quest.StepOf(player) == step)
                {
                    _ = Done(player, quest, step);
                }
            }
        };
        mCamps[player.Id] = band;
        Start(band);
    }

    private static async Task Done(Player player, Quest quest, int step)
    {
        if (await quest.Advance(player, step + 1))
        {
            player.RemoveWaypoint(Waypoint);
            player.AddWaypoint("Dageerin", mDageerin, World.Planet);
        }
    }

    // The sensor: for three minutes it says every few seconds how strong it is, and whether that is more than before.
    private async Task Sense(Player player)
    {
        if (On(player) is not { } at || at.Step % 2 == 0 || Spot.Of(at.Quest, player) is not { } place)
        {
            return;
        }
        mSensors[player.Id] = (Vector3.Distance(player.WorldPosition, place), World.Time + TimeSpan.FromMinutes(3));
        await Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", "@quest/quest_journal/fs_quests_sad:instructions_title")
            .Set("Prompt.lblPrompt", "Text", "@quest/quest_journal/fs_quests_sad:instructions_text").On("", Window.Ok).On("", Window.Cancelled));
    }

    private void Read(Player player, Quest quest)
    {
        if (!mSensors.TryGetValue(player.Id, out var sensor) || Spot.Of(quest, player) is not { } place)
        {
            return;
        }
        if (World.Time > sensor.Until)
        {
            mSensors.Remove(player.Id);
            return;
        }
        float distance = Vector3.Distance(player.WorldPosition with { Y = 0 }, place with { Y = 0 });
        if (MathF.Abs(distance - sensor.Distance) < 1)
        {
            return;                                                 // it only moves when he does
        }
        int level = (int)Math.Clamp(100 - distance / 20, 0, 100), more = (int)MathF.Round(sensor.Distance - distance);
        mSensors[player.Id] = (distance, sensor.Until);
        player.Tell($"Radiation: {level} ({(more >= 0 ? "+" : "")}{more})");
    }

    //=========================
    // Dageerin
    //=========================

    private readonly HashSet<ulong> mSaid = [];

    private static Quest Mine => Force.Phase == 2 ? mFirst : mSecond;

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 15;
        }
        Quest quest = Mine;
        if (quest.StepOf(player) is > 0 and var step)
        {
            if (step == 16)
            {
                if (!player.HasRoomFor(1))
                {
                    return 12;
                }
                _ = Finish(player, quest);
                return 9;
            }
            if (step % 2 == 0)
            {
                // "check back tommorrow", after the third and the sixth
                int number = NumberOf(step), day = (int)Math.Max(1, Force.Setting("camps_a_day", 3));
                if (number % day == 0)
                {
                    if (quest.Of(player)!.WaitUntil == DateTimeOffset.UnixEpoch)
                    {
                        quest.Wait(player, Force.Time("day_seconds", 86400));
                    }
                    if (quest.Of(player)!.Waiting)
                    {
                        return 8;
                    }
                }
                return 20 + number + 1;
            }
            if (Spot.Of(quest, player) == null)
            {
                Send(player, quest, step);
            }
            if (!player.Has(Force.Family, Things.RadiationSensor))
            {
                GiveSensor(player);
                return 7;
            }
            return 6;
        }
        if (Force.IsDone(player, quest.Name))
        {
            return mSaid.Add(player.Id) ? 11 : 10;
        }
        return Work.IsBusy(player) ? 13 : 1;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        Quest quest = Mine;
        if (answer == Accept && Work.IsFree(player, quest.Name))
        {
            _ = Take(player, quest);
        }
        else if (answer == Next && quest.StepOf(player) is > 0 and var step && step % 2 == 0 && step < 16 && !quest.Of(player)!.Waiting)
        {
            _ = Onward(player, quest, step + 1);
        }
        return page;
    }

    private static void GiveSensor(Player player)
    {
        if (player.HasRoomFor(1) && !player.Has(Force.Family, Things.RadiationSensor))
        {
            _ = player.Receive(Force.Family, Things.RadiationSensor);
        }
    }

    private static async Task Take(Player player, Quest quest)
    {
        if (await Work.Take(player, quest.Name))
        {
            GiveSensor(player);
            Send(player, quest, 1);
        }
    }

    private static async Task Onward(Player player, Quest quest, int step)
    {
        if (await quest.Advance(player, step))
        {
            player.RemoveWaypoint("Dageerin");
            Send(player, quest, step);
        }
    }

    private static void Send(Player player, Quest quest, int step)
    {
        int away = (quest == mFirst ? mAway1 : mAway2)[NumberOf(step) - 1];
        if (World.ClearGround(mDageerin, Math.Abs(away) - 150, Math.Abs(away) + 100, true) is { } place)
        {
            Spot.Keep(quest, player, place);
            if (away > 0)
            {
                player.AddWaypoint(Waypoint, place);
            }
        }
    }

    private static async Task Finish(Player player, Quest quest)
    {
        if (await quest.Finish(player))
        {
            player.RemoveWaypoint("Dageerin");
            await Force.Take(player, Things.RadiationSensor);
        }
    }
}

/// <summary>Eozlin's resources (surveying in the second phase, luck in the third). What is found is counted wherever that is: <see cref="Errands"/>.</summary>
internal sealed class Surveys : Script, IConversation
{
    private const int Accept = 301;
    private static readonly int[] mPages1 = [7, 9, 10, 11, 12, 13, 8, 14], mPages2 = [8, 14, 10, 7, 11, 9, 13, 12];
    private readonly HashSet<ulong> mSaid = [];

    protected override Task Run()
    {
        Converse(Talks.Eozlin, this);
        return Task.CompletedTask;
    }

    private static Quest Mine => new(Force.Phase == 2 ? "fs_survey" : "fs_survey_2");

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 16;
        }
        if (Mine.StepOf(player) is > 0 and var step)
        {
            return (Force.Phase == 2 ? mPages1 : mPages2)[step - 1];
        }
        if (Force.IsDone(player, Mine.Name))
        {
            return mSaid.Add(player.Id) ? 15 : 16;
        }
        return Work.IsBusy(player) ? 17 : !player.HasSkill("crafting_artisan_novice") ? 18 : 1;
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (page == 5 && Force.Phase == 3)
        {
            return 6;
        }
        if (answer == Accept && Work.IsFree(player, Mine.Name))
        {
            _ = Work.Take(player, Mine.Name);
            return Force.Phase == 2 ? 7 : 8;
        }
        return page;
    }
}

/// <summary>
/// What the crafters build together (technique: the defenses; experimentation: the shields): Quharek asks for so many parts, his droid QT-QC has the drafts and takes them. When the phase is
/// over, the best of all of it and of each part, by number and by quality, get a tool.
/// </summary>
internal sealed class Project : Script
{
    private const string Texts = "crafting";

    public sealed record Part(string Name, int Type, string Draft);

    private static readonly Part[] mDefenses =
    [
        new("refined_endrine", Things.RefinedEndrine, "community_crafting/component/refined_endrine"), new("refined_rudic", Things.RefinedRudic, "community_crafting/component/refined_rudic"),
        new("refined_ardanium_ii", Things.RefinedArdanium, "community_crafting/component/refined_ardanium_ii"), new("reinforced_wall_module", Things.WallModule, "community_crafting/component/reinforced_wall_module"),
        new("lightweight_turret", Things.Turret, "community_crafting/component/lightweight_turret")
    ];
    private static readonly string[] mDefenseDrafts = ["community_crafting/component/lightweight_turret_electronics", "community_crafting/component/lightweight_turret_hardware"];
    private static readonly Part[] mShields =
    [
        new("endrost", Things.Endrost, "community_crafting/component/endrost"), new("shield_housing", Things.ShieldHousing, "community_crafting/component/shield_housing"),
        new("power_supply", Things.PowerSupply, "community_crafting/component/power_supply"), new("unit_computer", Things.UnitComputer, "community_crafting/component/unit_computer"),
        new("regulator", Things.Regulator, "community_crafting/component/regulator"), new("connections", Things.Connections, "community_crafting/component/connections"),
        new("primary_computer", Things.PrimaryComputer, "community_crafting/component/primary_computer")
    ];

    private static bool First => Force.Phase == 2;
    private static Part[] Parts => First ? mDefenses : mShields;
    private static Quest Mine => new(First ? "fs_defenses" : "fs_shields");
    private static int Wanted => First ? 10 : 20;

    protected override async Task Run()
    {
        Converse(Talks.Foreman2, new Foreman(this));
        Converse(Talks.Foreman3, new Foreman(this));
        Converse(Talks.Lifter2, new Lifter(this));
        Converse(Talks.Lifter3, new Lifter(this));
        On("village_phase", _ => Reckon());
        await Reckon();
        await Count();
        while (true)
        {
            await Delay(TimeSpan.FromMinutes(1));
            await Count();
        }
    }

    private int mWorkers;

    private async Task Count() =>
        mWorkers = await Db.Query($"SELECT COUNT(*) FROM {Db.Table("character_quests")} c INNER JOIN {Db.Table("quest_definitions")} d ON (d.quest_id = c.quest_id) WHERE d.name IN ('fs_defenses', 'fs_shields') AND c.taken_at >= {Force.BegunAt.ToUnixTimeSeconds()}")
            is [Row row, ..] ? row.Int(0) : 0;

    // A phase that is over: who was best. 20 uses for the whole, 5 for a part; and a mail to all who took part. Once for each, whichever zone is first.
    private static async Task Reckon()
    {
        foreach (Row row in await Db.Query($"SELECT DISTINCT phase FROM {Db.Table("village_contributions")} c WHERE phase < {Force.Number} AND NOT EXISTS (SELECT 1 FROM {Db.Table("village_prizes")} p WHERE p.phase = c.phase)"))
        {
            uint phase = (uint)row.Id(0);
            await Db.Query($"""
                INSERT IGNORE INTO {Db.Table("village_prizes")} (phase, character_id, uses)
                SELECT {phase}, r.character_id, MAX(r.uses) FROM (
                  SELECT character_id, IF(part = '', 20, 5) AS uses, ROW_NUMBER() OVER (PARTITION BY part ORDER BY number DESC, first_id) AS most, ROW_NUMBER() OVER (PARTITION BY part ORDER BY good DESC, first_id) AS best FROM (
                    SELECT character_id, part, COUNT(*) AS number, AVG(quality) AS good, MIN(id) AS first_id FROM {Db.Table("village_contributions")} WHERE phase = {phase} GROUP BY character_id, part
                    UNION ALL SELECT character_id, '', COUNT(*), AVG(quality), MIN(id) FROM {Db.Table("village_contributions")} WHERE phase = {phase} GROUP BY character_id
                  ) t
                ) r WHERE r.most = 1 OR r.best = 1 GROUP BY r.character_id
                """);
        }
    }

    // "How is it": the attributes of the whole as a percentage, or who has given most or best of something (its first letters show whom to beat).
    private async Task Tell(Player player, int answer)
    {
        int what = answer - 300;
        if (what == 5)
        {
            List<string> lines = [];
            foreach (Row row in await Db.Query($"SELECT part, AVG(quality) FROM {Db.Table("village_contributions")} WHERE phase = {Force.Number} GROUP BY part ORDER BY part"))
            {
                lines.Add($"{Title(row.Text(0))}: {row.Number(1) * 100:0.0}%");
            }
            await Choose(player, $"@{Texts}:project_attributes", $"@{Texts}:attributes_prompt", lines.Count > 0 ? lines : ["-"]);
            return;
        }
        bool amount = what >= 20;
        int number = what - (amount ? 20 : 10);
        string part = number == 0 ? "" : Parts[Math.Min(number, Parts.Length) - 1].Name;
        List<string> best = [];
        IReadOnlyList<Row> rows = part == ""
            ? await Db.Query($"SELECT p.firstname, COUNT(*), AVG(c.quality), c.character_id FROM {Db.Table("village_contributions")} c INNER JOIN {Db.Table("characters")} p ON (p.id = c.character_id) WHERE c.phase = {Force.Number} GROUP BY c.character_id")
            : await Db.Query($"SELECT p.firstname, COUNT(*), AVG(c.quality), c.character_id FROM {Db.Table("village_contributions")} c INNER JOIN {Db.Table("characters")} p ON (p.id = c.character_id) WHERE c.phase = {Force.Number} AND c.part = {part} GROUP BY c.character_id");
        foreach (Row row in rows.OrderByDescending(r => r.Number(amount ? 1 : 2)).Take(20))
        {
            best.Add(amount ? $"{row.Text(0)}: {row.Int(1)}" : $"{row.Text(0)}: {row.Number(2) * 100:0.0}%");
        }
        await Choose(player, $"@{Texts}:project_attributes", part == "" ? $"@community_crafting_n:{(First ? "village_defenses" : "village_shields")}" : $"@community_crafting_n:{part}", best.Count > 0 ? best : ["-"]);
    }

    private static string Title(string part) => string.Join(' ', part.Split('_').Select(w => char.ToUpperInvariant(w[0]) + w[1..]));

    /// <summary>What somebody has won waits until he is met.</summary>
    private static async Task Award(Player player)
    {
        foreach (Row row in await Db.Query($"SELECT phase, uses FROM {Db.Table("village_prizes")} WHERE character_id = {player.Id} AND given = 0"))
        {
            if (!player.HasRoomFor(1))
            {
                player.Tell(Force.Say(Texts, "cc_prize_inventory_full"));
                return;
            }
            await Db.Query($"UPDATE {Db.Table("village_prizes")} SET given = 1 WHERE character_id = {player.Id} AND phase = {row.Id(0)}");
            await player.Receive(3, 16, [("counter_uses_remaining", row.Text(1))]);      // a lightsaber toolkit that makes so many amazingly well
        }
    }

    private async Task Give(Player player)
    {
        while (Mine.StepOf(player) > 0 || Force.IsDone(player, Mine.Name))
        {
            List<(Item Item, Part Part, double Good)> mine = [];
            foreach (Part part in Parts)
            {
                // the turret's accuracy is that of its two parts together
                foreach (Row row in await Db.Query($"""
                    SELECT i.id, AVG(IF(a.name IN ('accuracy', 'speed', 'kineticeffectiveness', 'armor_effectiveness', 'system_redundancy', 'energy_resistance', 'power_efficiency', 'grid_stability',
                           'system_response') OR a.name LIKE 'res\_%', IF(i.item_type = {Things.Turret} AND a.name = 'accuracy', v.value / 2, v.value), NULL)) FROM {Db.Table("items")} i INNER JOIN {Db.Table("item_attributes")} v ON (v.item_id = i.id)
                     INNER JOIN {Db.Table("attributes")} a ON (a.id = v.attribute_id) WHERE i.parent_id = {player.Inventory.Id} AND i.item_type = {part.Type} GROUP BY i.id ORDER BY 2 DESC LIMIT 25
                    """))
                {
                    mine.Add((new Item(row.Id(0)), part, Math.Clamp(row.Number(1) / 1000, 0, 1)));
                }
            }
            if (mine.Count == 0)
            {
                return;
            }
            if (await Choose(player, $"@{Texts}:project_attributes", $"@conversation/qtqc_phase_{Force.Phase}:{(First ? "s_ebcb651f" : "s_5f230d28")}", mine.Select(m => $"{Title(m.Part.Name)} ({m.Good * 100:0}%)")) is not { } chosen)
            {
                return;
            }
            (Item item, Part what, double good) = mine[chosen];
            string crafter = item.Value("crafter");
            if (crafter != "" && !player.Name.StartsWith(crafter, StringComparison.OrdinalIgnoreCase))
            {
                player.Tell(Force.Say(Texts, "cc_not_item_crafter"));
                continue;
            }
            if (await Db.Query($"SELECT {Db.Table("sf_VillageContribute")}({player.Id}, {Force.Number}, {what.Name}, {item.Id}, {good})") is not [Row row2, ..] || row2.Int(0) < 1)
            {
                player.Tell(Force.Say(Texts, "cc_not_valid_item"));
                continue;
            }
            item.Vanish();
            int left = Wanted - row2.Int(0);
            if (left <= 0 && Mine.StepOf(player) > 0)
            {
                await Mine.Finish(player);
            }
            player.Tell(left <= 0 ? new Message(Texts, "cc_thank_you_done") : left == 1 ? new Message(Texts, "cc_thank_you_one") : new Message(Texts, "cc_thank_you_with_counts") { Number = left });
        }
    }

    private static async Task<int> GivenBy(Player player) =>
        await Db.Query($"SELECT COUNT(*) FROM {Db.Table("village_contributions")} WHERE phase = {Force.Number} AND character_id = {player.Id}") is [Row row, ..] ? row.Int(0) : 0;

    /// <summary>Quharek.</summary>
    private sealed class Foreman(Project project) : IConversation
    {
        private const int Asks = 301, Accept = 302;

        public int Greeting(Player player, Npc npc)
        {
            if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
            {
                return 5;
            }
            _ = Award(player);
            return Mine.StepOf(player) > 0 ? 9 : Force.IsDone(player, Mine.Name) ? 8 : 1;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Asks)
            {
                player.FillTalk(Wanted);
                return !player.HasSkill("crafting_artisan_novice") ? 7 : !Work.IsFree(player, Mine.Name) || project.mWorkers >= Force.Setting("crafters", 100) ? 6 : page;
            }
            if (answer == Accept)
            {
                if (Work.IsFree(player, Mine.Name))
                {
                    project.mWorkers++;
                    _ = Work.Take(player, Mine.Name);
                }
                return page;
            }
            _ = project.Tell(player, answer);
            return page;
        }
    }

    /// <summary>QT-QC.</summary>
    private sealed class Lifter(Project project) : IConversation
    {
        private const int Drafts = 301, Adds = 302, HowMany = 303;

        public int Greeting(Player player, Npc npc)
        {
            _ = Know(player);
            return Force.IsWelcome(player) && QuestBook.IsReady(player) ? 1 : 33;
        }

        public bool Offers(Player player, Npc npc, int answer) => answer is not (Drafts or Adds or HowMany) || Mine.StepOf(player) > 0 || (answer == Adds && Force.TakenNow(player)?.Name == Mine.Name);

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Drafts:
                    foreach (string draft in Parts.Select(p => p.Draft).Concat(First ? mDefenseDrafts : []))
                    {
                        player.LearnSchematic(draft);
                    }
                    _ = Begin(player);
                    return page;
                case Adds:
                    _ = project.Give(player);
                    return page;
                case HowMany:
                    int left = Wanted - mGiven.GetValueOrDefault(player.Id);
                    _ = Know(player);
                    player.FillTalk(left);
                    return left <= 0 ? 6 : left == 1 ? 5 : 4;
                default:
                    _ = project.Tell(player, answer);
                    return page;
            }
        }

        private readonly Dictionary<ulong, int> mGiven = [];

        private async Task Know(Player player) => mGiven[player.Id] = await GivenBy(player);

        private async Task Begin(Player player)
        {
            await Know(player);
            if (Mine.StepOf(player) == 1)
            {
                await Mine.Advance(player, 2);
            }
        }
    }
}
