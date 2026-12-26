namespace Scripts.Quests.Hero;

/// <summary>What the players' answers do (conversation_event_types).</summary>
internal enum Choice
{
    Task = 101,
    Skull,
    Hero,
    Owed,
    Pay,
    TooPoor,
    Rescue,
    CaveAgain,
    GiveUp,
    Follow,
    Wait,
    Help,
    NoHelp,
    KnowsIt,
    Equipment,
    Others,
    Bye,
    Pirates,
    Fight,
    Watch,
    Tell,
    Distract,
    PrisonersYes,
    PrisonersNo
}

/// <summary>
/// A mark: its badge is paid when it is earned, the thing with the next step. Whoever has no room for
/// the thing stays at that step, and the hermit gives it to him later. The hermit's own quest ends
/// the same way, with the ring.
/// </summary>
internal sealed class Mark
{
    private const string Messages = "quest/hero_of_tatooine/system_messages";
    // What is counted at the last step: he knows that the thing waits for him.
    private const ulong Told = 1;

    public static readonly Mark Hero = new("hermit", "hero_inv_full", 3);
    public static readonly Mark Altruism = new("altruism", "altruism_inv_full", 2);
    public static readonly Mark Intellect = new("intellect", "intellect_inv_full", 2);
    public static readonly Mark Courage = new("courage", "", 2);
    public static readonly Mark Honor = new("honor", "honor_inv_full", 3);

    /// <summary>The four that the hermit asks for.</summary>
    public static readonly Mark[] Four = [Courage, Honor, Intellect, Altruism];

    public Quest Quest { get; }
    private readonly string mFull;
    private readonly int mOwed;

    private Mark(string name, string full, int owed) => (Quest, mFull, mOwed) = (new Quest("hero_" + name), full, owed);

    /// <summary>Step 1 of a quest somebody has been given.</summary>
    public bool IsAtWork(Player player) => Quest.StepOf(player) == 1;

    /// <summary>He has the badge; the thing may still wait for him.</summary>
    public bool IsEarned(Player player) => IsOwed(player) || Quest.Of(player) is { TimesDone: > 0 };
    public bool IsOwed(Player player) => Quest.StepOf(player) >= mOwed;

    public static Message Say(string key) => new(Messages, key);
    public static string Text(string key) => $"@{Messages}:{key}";

    /// <summary>He has earned it: the badge, and the thing if he has room for it. Never twice, whatever happens in between.</summary>
    public async Task Earn(Player player)
    {
        if (IsEarned(player) || (Quest.StepOf(player) == 0 && !await Quest.Start(player)))
        {
            return;
        }
        if (Quest.StepOf(player) >= mOwed || await Quest.Advance(player, mOwed))
        {
            await Hand(player);
        }
    }

    /// <summary>The thing that is owed to him; false if he has no room.</summary>
    public async Task<bool> Hand(Player player)
    {
        if (!IsOwed(player))
        {
            return true;
        }
        if (player.HasRoomFor(1))
        {
            return await Quest.Finish(player);
        }
        if (Quest.CountOnce(player, Told) && mFull != "")
        {
            player.Tell(Say(mFull));
        }
        return false;
    }

    /// <summary>
    /// He comes into the zone, or these scripts do: what he had earned when he left, or the zone went
    /// down, and what nobody told him is waiting.
    /// </summary>
    public static async Task Back(Player player)
    {
        foreach (Mark mark in Four.Append(Hero))
        {
            int step = mark.Quest.StepOf(player);
            // Nobody is given the quests of these two: they begin when the mark is earned.
            bool earned = step > 0 && (mark == Intellect || mark == Courage || (mark == Honor && step == RanchHouse.Told));
            if (earned && step < mark.mOwed)
            {
                await mark.Earn(player);
            }
            else if (mark.IsOwed(player) && mark.Quest.Of(player)!.Counted(Told) == 0)
            {
                await mark.Hand(player);
            }
        }
    }

    public override string ToString() => Quest.Name;
}

/// <summary>Who takes part (non_persistent_npcs).</summary>
internal static class People
{
    public const int Farmer = 13001, FarmersWife = 13002, FarmersChild = 13003, BountyHunter = 13004, Smuggler = 13005, OtherSmuggler = 13006, Captain = 13007,
        Boar = 13008, PirateLeader = 13009, Pirate = 13010, RanchersWife = 13011, Rancher = 13012, Trooper = 13013, Prisoner = 13014;
}

/// <summary>Their talks (conversations).</summary>
internal static class Talks
{
    public const int Hermit = 201, Farmer = 202, Mother = 203, BountyHunter = 204, Smugglers = 205, PirateLeader = 206, Wife = 207, Intercom = 208;
}

/// <summary>The quest's things (item_types).</summary>
internal static class Things
{
    public const int Family = 9, Skull = 5001, Explosives = 5002, Courage = 5004;

    /// <summary>Those he has been given for a step: they are counted by their ids.</summary>
    public static IEnumerable<Item> Of(Player player, Quest quest) =>
        quest.Of(player)?.Counts.Keys.Where(k => k > uint.MaxValue).Select(k => new Item(k)) ?? [];

    /// <summary>One for the step he is at; null if it could not be made.</summary>
    public static async Task<Item?> Give(Player player, Quest quest, int type)
    {
        Item? thing = await player.Receive(Family, type);
        if (thing != null)
        {
            quest.Count(player, thing.Id);
        }
        return thing;
    }
}
