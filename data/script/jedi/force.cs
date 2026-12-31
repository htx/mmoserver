using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// What all scripts of the Village and the way to it know (docs/VILLAGE.md): the settings, the clock of the phases, and how far somebody is.
/// The database keeps it; jedi/path.cs reads it again now and then, in every zone.
/// </summary>
internal static class Force
{
    public const int Family = 9;
    public const string Utils = "quest/force_sensitive/utils", Intro = "quest/force_sensitive/intro", Exit = "quest/force_sensitive/exit", Bases = "fs_quest_village";
    public const string VillageWaypoint = "The village of Aurilia";
    public static readonly Vector3 Village = new(5306, 78.5f, -4145);

    private static Dictionary<string, long> mSettings = [];

    public static bool IsReady { get; private set; }

    /// <summary>Counts on for ever; which of the four it is says <see cref="Phase"/>.</summary>
    public static uint Number { get; private set; }
    public static int Phase => ForceRules.PhaseOf(Number);
    public static DateTimeOffset BegunAt { get; private set; }
    public static DateTimeOffset EndsAt { get; private set; }

    public static long Setting(string name, long otherwise = 0) => mSettings.GetValueOrDefault(name, otherwise);
    public static TimeSpan Time(string setting, long otherwise) => TimeSpan.FromSeconds(Setting(setting, otherwise));

    public static async Task ReadSettings()
    {
        Dictionary<string, long> read = [];
        foreach (Row row in await Db.Query($"SELECT name, value FROM {Db.Table("jedi_settings")}"))
        {
            read[row.Text(0)] = (long)row.Number(1);
        }
        mSettings = read.Count > 0 ? read : mSettings;
    }

    /// <summary>True: another phase has begun since it was looked last.</summary>
    public static async Task<bool> ReadClock()
    {
        if (await Db.Query($"SELECT {Db.Table("sf_VillagePhase")}()") is not [Row row, ..] || row.Text(0).Split(' ') is not [var number, var begun, var length])
        {
            return false;
        }
        bool other = IsReady && Number != uint.Parse(number);
        Number = uint.Parse(number);
        BegunAt = DateTimeOffset.FromUnixTimeSeconds(long.Parse(begun));
        EndsAt = BegunAt + TimeSpan.FromSeconds(long.Parse(length));
        IsReady = true;
        return other;
    }

    //=========================
    // how far somebody is
    //=========================

    public static readonly Quest Way = new("fs_intro"), Last = new("fs_exit");

    /// <summary>Steps of the way to the Village: he has the crystal; those after it are dead; he looks for their camp; it is empty; he looks for the Village.</summary>
    public const int Hunted = 2, Ambush = 3, Camp = 4, Orders = 5, Travels = 6;

    /// <summary>Steps of the end: the old man has something to say; Mellichae.</summary>
    public const int Waits = 1, Hunts = 2;

    /// <summary>All quests that somebody in the Village gives, by the phase they are there in; those that go on where another has ended come with it.</summary>
    public static readonly (Quest Quest, int Phase, bool More)[] Works =
    [
        (new("fs_patrol"), 1, false), (new("fs_patrol_more"), 1, true), (new("fs_rescue"), 1, false), (new("fs_medicine"), 1, false), (new("fs_medicine_2"), 1, true),
        (new("fs_medicine_3"), 1, true), (new("fs_array"), 1, false),
        (new("fs_raid"), 2, false), (new("fs_supplies"), 2, false), (new("fs_survey"), 2, false), (new("fs_defenses"), 2, false),
        (new("fs_commander"), 3, false), (new("fs_raid_2"), 3, false), (new("fs_survey_2"), 3, false), (new("fs_shields"), 3, false),
        (new("fs_assault"), 4, false), (new("fs_assault_2"), 4, false), (new("fs_support"), 4, false), (new("fs_support_2"), 4, true), (new("fs_core"), 4, false)
    ];

    public static bool IsDone(Player player, string quest) => new Quest(quest).Of(player) is { TimesDone: > 0 };
    public static bool IsOn(Player player, string quest) => new Quest(quest).StepOf(player) > 0;

    /// <summary>He has helped with what it takes, once and for all.</summary>
    public static bool IsUnlocked(Player player, Branch branch) => IsDone(player, branch.Quest);

    /// <summary>Whether the mist lets him through: he knows the way, or has been here.</summary>
    public static bool IsWelcome(Player player) => Way.StepOf(player) == Travels || Way.Of(player) is { TimesDone: > 0 } || Branch.Trees.Any(t => player.HasSkill($"force_sensitive_{t}_novice"));

    /// <summary>"You are only able to accept one Force-sensitive quest per village stage": the one he has taken since this phase began, finished or not.</summary>
    public static Quest? TakenNow(Player player) => Works.Where(w => w.Quest.Of(player) is { TimesTaken: > 0 } q && q.TakenAt >= BegunAt).Select(w => w.Quest).FirstOrDefault();

    public static int BranchesOf(Player player) => Branch.All.Count(b => player.HasSkill(b.Box(4)));

    /// <summary>Everything is done that is asked before the trials of a padawan: the place where those go on.</summary>
    public static bool MayBeginTrials(Player player) => Last.Of(player) is { TimesDone: > 0 };

    //=========================
    // things
    //=========================

    /// <summary>Those of this type in his inventory, bags and all; as the database has it.</summary>
    public static async Task<IReadOnlyList<Item>> Find(Player player, int type) =>
        [.. (await Db.Query($"""
            SELECT i.id FROM {Db.Table("items")} i LEFT JOIN {Db.Table("items")} b ON (b.id = i.parent_id)
             WHERE i.item_type = {type} AND (i.parent_id = {player.Inventory.Id} OR b.parent_id = {player.Inventory.Id}) ORDER BY i.id
            """)).Select(row => new Item(row.Id(0)))];

    public static async Task Take(Player player, params int[] types)
    {
        foreach (int type in types)
        {
            foreach (Item item in await Find(player, type))
            {
                item.Vanish();
            }
        }
    }

    public static Message Say(string file, string key) => new(file, key);
}

/// <summary>Where a quest goes on, kept with what is counted for its step: a place on a planet.</summary>
internal static class Spot
{
    private const ulong X = 9001, Z = 9002, Planet = 9003;
    private const int Offset = 10000;

    public static void Keep(Quest quest, Player player, Vector3 place)
    {
        quest.Count(player, X, (int)MathF.Round(place.X) + Offset);
        quest.Count(player, Z, (int)MathF.Round(place.Z) + Offset);
        quest.Count(player, Planet, (int)World.PlanetId + 1);
    }

    /// <summary>Null: there is none, or it is on another planet.</summary>
    public static Vector3? Of(Quest quest, Player player)
    {
        if (quest.Of(player) is not { State: QuestState.Active } on || on.Counted(Planet) != World.PlanetId + 1)
        {
            return null;
        }
        float x = on.Counted(X) - Offset, z = on.Counted(Z) - Offset;
        return new Vector3(x, World.GroundHeight(x, z), z);
    }

    public static bool IsElsewhere(Quest quest, Player player) => quest.Of(player) is { State: QuestState.Active } on && on.Counted(Planet) is not 0 and var planet && planet != World.PlanetId + 1;
}

/// <summary>So many of a kind, each with one of these bodies.</summary>
internal sealed record Troop(int[] Bodies, int Count);

/// <summary>Who the Shadows send.</summary>
internal static class Shadows
{
    public static readonly int[] Punks = [People.Punk1, People.Punk2, People.Punk3, People.Punk4], Outlaws = [People.Outlaw1, People.Outlaw2, People.Outlaw3, People.Outlaw4],
        Pirates = [People.Pirate1, People.Pirate2, People.Pirate3, People.Pirate4], Taskmasters = [People.Taskmaster1, People.Taskmaster2, People.Taskmaster3],
        StrongOutlaws = [People.StrongOutlaw1, People.StrongOutlaw2, People.StrongOutlaw3, People.StrongOutlaw4],
        StrongPirates = [People.StrongPirate1, People.StrongPirate2, People.StrongPirate3, People.StrongPirate4],
        StrongThugs = [People.StrongThug1, People.StrongThug2, People.StrongThug3, People.StrongThug4], Mercenaries = [People.Mercenary1, People.Mercenary2];
}

/// <summary>Some Shadows at a place, with a camp or without. It goes with the script, who is alive and who is not.</summary>
internal sealed class Band(Vector3 place, string camp, IReadOnlyList<Troop> troops, float spread = 12) : Script
{
    private readonly List<Npc> mAlive = [];

    public Vector3 Place => place;
    public IReadOnlyList<Npc> Alive => mAlive;
    public bool IsComplete { get; private set; }
    public bool IsCleared => IsComplete && mAlive.Count == 0;

    /// <summary>One of them has died: who, and who has hurt him.</summary>
    public Action<Npc, IReadOnlyList<Player>>? Died { get; init; }
    public Action<Npc>? Came { get; init; }

    protected override async Task Run()
    {
        if (camp != "")
        {
            Build(camp, place, Random.Shared.NextSingle() * MathF.Tau);
        }
        On("creature_died", e =>
        {
            if (mAlive.FirstOrDefault(n => n.Id == e.Subject) is { } dead)
            {
                mAlive.Remove(dead);
                Died?.Invoke(dead, HitBy(e));
            }
        });
        int all = troops.Sum(t => t.Count), number = 0;
        foreach (Troop troop in troops)
        {
            for (int i = 0; i < troop.Count; i++, number++)
            {
                float angle = MathF.Tau * number / all, away = all == 1 ? 0 : spread * (0.6f + 0.4f * Random.Shared.NextSingle());
                Vector3 at = place + new Vector3(MathF.Sin(angle) * away, 0, MathF.Cos(angle) * away);
                if (await Spawn((ulong)troop.Bodies[Random.Shared.Next(troop.Bodies.Length)], new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }) { Facing = angle }) is { } npc)
                {
                    mAlive.Add(npc);
                    Came?.Invoke(npc);
                }
            }
        }
        IsComplete = true;
    }

    /// <summary>All players who have hurt whom creature_died is about, and the one with the last blow.</summary>
    public static IReadOnlyList<Player> HitBy(ScriptEvent died) =>
        [.. died.Text("by").Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(ulong.Parse).Append(died.Source).Where(id => id != 0).Distinct().Select(id => new Player(id))];

    public bool IsFighting => mAlive.Any(n => n.InCombat);
}
