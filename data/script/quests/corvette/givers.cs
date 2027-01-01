using System.Numerics;

namespace Scripts.Quests.Corvette;

/// <summary>The twenty-seven places where the papers are, in the client's world; each player finds what there is for him.</summary>
internal sealed class Searching : Script
{
    private readonly HashSet<ulong> mBusy = [];

    protected override async Task Run()
    {
        // The buildings come up after the zone has started.
        await Delay(TimeSpan.FromSeconds(5));
        foreach (Mission mission in Mission.All)
        {
            for (int i = 0; i < mission.Places.Length; i++)
            {
                if (mission.Places[i].Planet == World.PlanetId)
                {
                    _ = PutUp(mission, i);
                }
            }
        }
    }

    private async Task PutUp(Mission mission, int place)
    {
        Hiding hiding = mission.Places[place];
        while (hiding.Cell != 0 && !new WorldObject(hiding.Cell).Exists)
        {
            await Delay(TimeSpan.FromSeconds(2));
        }
        WorldObject thing = Put(hiding.Template, ("frn_n", hiding.Name), new Place(hiding.Cell, hiding.At), "@ui_radial:item_open", known: hiding.Thing);
        OnUse(thing, player => _ = Search(player, thing, mission, place));
    }

    private async Task Search(Player player, WorldObject thing, Mission mission, int place)
    {
        if (player.Parent != thing.Parent || player.DistanceTo(thing) > 8 || player.IsDead || player.IsIncapacitated)
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (!QuestBook.IsReady(player))
        {
            return;                                                                 // he has only just come
        }
        if (mission.Quest.Of(player) is not { State: QuestState.Active, Step: Mission.Searching } quest || !mBusy.Add(player.Id))
        {
            player.Tell("@dungeon/geonosian_madbio:trash_empty");
            return;
        }
        try
        {
            int paper = mission.PaperAt(place, player.Id, quest.TimesTaken);
            if (quest.Counted((ulong)paper) > 0 || (await Carried.Find(player, paper)).Count > 0)
            {
                player.Tell("@dungeon/geonosian_madbio:trash_empty");
            }
            else if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
            }
            else if (await player.Receive(Loot.Odds, paper) != null)
            {
                player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = ("item_n", $"{mission.Side}_{mission.Work.ToString().ToLowerInvariant()}_{(paper == mission.Intel ? "intel" : paper == mission.Filler1 ? "filler01" : "filler02")}") });
            }
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }
}

/// <summary>Those who give the jobs. Seven stand there already; the two at the Emperor's retreat and in the oasis come from here.</summary>
internal sealed class Givers : Script
{
    protected override async Task Run()
    {
        foreach (Mission mission in Mission.All)
        {
            Converse(mission.Talk, new Giver(mission));
        }
        await Delay(TimeSpan.FromSeconds(5));
        // where: the game's wiki
        switch (World.PlanetId)
        {
            case 5:
                await Stand(People.Velso, "Lt. Velso", 2405, -3967, MathF.PI / 2);
                break;
            case 8:
                await Stand(People.Darkstone, "Colonel Darkstone", -5313, 2663, 0);
                break;
        }
    }

    private async Task Stand(int who, string name, float x, float z, float facing) =>
        await Spawn((ulong)who, new Place(0, new Vector3(x, World.GroundHeight(x, z), z)) { Calm = true, Name = name, Facing = facing });
}

/// <summary>One of the nine; what they say is alike (corvette_talks.py).</summary>
internal sealed class Giver(Mission mission) : IConversation
{
    // Where a talk begins.
    private const int First = 1, OnSearch = 20, Ready = 40, Done = 60, NoRoom = 65, Busy = 70, Stranger = 80, Nobody = 81;
    private const int Take = 301, Quit = 302, Right = 303, Wrong1 = 304, Wrong2 = 305, Reward = 306;

    private readonly HashSet<ulong> mBusy = [];

    public int Greeting(Player player, Npc npc)
    {
        if (!QuestBook.IsReady(player))
        {
            return 0;
        }
        if (!mission.IsFor(player))
        {
            return player.Side is "rebel" or "imperial" ? Stranger : Nobody;
        }
        switch (mission.Quest.StepOf(player))
        {
            case Mission.Accomplished:
                return player.HasRoomFor(1) ? Done : NoRoom;
            case Mission.Authorized:
                // should he have lost it
                if (!Has(player, Things.Authorization) && player.HasRoomFor(1))
                {
                    player.Give(Loot.Odds, Things.Authorization);
                }
                return Ready;
            case Mission.Searching:
                return OnSearch;
            default:
                return Mission.All.Any(m => m.Quest.StepOf(player) is Mission.Searching or Mission.Authorized) ? Busy : First;
        }
    }

    private static bool Has(Player player, int thing) => player.Has(Loot.Odds, thing);

    private int PaperOf(int answer) => answer switch { Right => mission.Intel, Wrong1 => mission.Filler1, Wrong2 => mission.Filler2, _ => 0 };

    public bool Offers(Player player, Npc npc, int answer) => PaperOf(answer) is not (not 0 and var paper) || Has(player, paper);

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        int step = mission.Quest.StepOf(player);
        bool can = answer switch
        {
            Take => step == 0 && Greeting(player, npc) == First,
            Quit => step is Mission.Searching or Mission.Authorized,
            Right => step == Mission.Searching && Has(player, mission.Intel),
            Wrong1 or Wrong2 => step is Mission.Searching or Mission.Authorized && Has(player, PaperOf(answer)),
            Reward => step == Mission.Accomplished,
            _ => true
        };
        if (!can || !mBusy.Add(player.Id))
        {
            return 0;
        }
        if (answer == Reward && !player.HasRoomFor(1))
        {
            mBusy.Remove(player.Id);
            return NoRoom;
        }
        _ = Do(player, answer);
        return page;
    }

    private async Task Do(Player player, int answer)
    {
        try
        {
            switch (answer)
            {
                case Take:
                    await TakeBack(player);                                         // whatever he may still have of another time
                    await mission.Quest.Start(player);
                    break;
                case Quit:
                    if (await mission.Quest.Abandon(player))
                    {
                        await TakeBack(player);
                    }
                    break;
                case Right:
                    if (await mission.Quest.Advance(player, Mission.Authorized))
                    {
                        await Carried.TakeOne(player, mission.Intel);
                        await player.Receive(Loot.Odds, Things.Authorization);
                    }
                    break;
                case Wrong1:
                case Wrong2:
                    // "come back and get some faction"; Jabba's people give credits. Once for each paper of a job.
                    await Carried.TakeOne(player, PaperOf(answer));
                    Quest pay = new($"corvette_papers_{mission.Side}");
                    if (mission.Quest.Count(player, (ulong)PaperOf(answer)) == 1 && await pay.Start(player))
                    {
                        await pay.Finish(player);
                    }
                    break;
                case Reward:
                    if (await mission.Quest.Finish(player))
                    {
                        await TakeBack(player);
                    }
                    break;
            }
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    private async Task TakeBack(Player player)
    {
        foreach (int thing in new[] { mission.Intel, mission.Filler1, mission.Filler2, Things.Authorization })
        {
            foreach (Item one in await Carried.Find(player, thing))
            {
                one.Vanish();
            }
        }
    }
}
