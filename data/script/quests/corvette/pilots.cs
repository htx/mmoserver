using System.Numerics;

namespace Scripts.Quests.Corvette;

/// <summary>The three who fly to the corvette, each for one side: Lt. Lance at the Rebels' hideout, an Imperial pilot by the Emperor's shuttle, Klaatu behind Jabba's palace.</summary>
internal sealed class Pilots : Script, IConversation
{
    private sealed record Pilot(uint Planet, string Side, int Who, int Talk, string Name, ulong Cell, Vector3 At, float Facing);

    private static readonly Pilot[] mPilots =
    [
        new(0, "rebel", People.RebelPilot, Talks.RebelPilot, "Lt. Lance", 8555472, new(-5, 1, 9), MathF.PI),
        new(5, "imperial", People.ImperialPilot, Talks.ImperialPilot, "Imperial Pilot", 0, new(2421, 0, -3903), 0),
        new(8, "neutral", People.NeutralPilot, Talks.NeutralPilot, "", 0, new(-6178, 0, -6381), MathF.PI)
    ];

    // "At that point the rest of the group is asked if they want to go": who stands near enough to hear it, and for so long. Ours.
    private const float Near = 60;
    private static readonly TimeSpan mAsks = TimeSpan.FromMinutes(2);
    // "Please stand by...": long enough to read what he says
    private static readonly TimeSpan mValidates = TimeSpan.FromSeconds(4);

    private const int First = 1, Form = 9, MostGuests = TheCorvette.MostGuests;
    private const int Tell = 308, Fly = 307;
    // The pages that follow: all well; too many; some who aren't of his side; both. The second time, when they want to go, he says it in another way.
    private static readonly int[] mBefore = [4, 5, 6, 7], mNow = [Form, 11, 12, 13];

    private readonly HashSet<ulong> mFlying = [];
    private Pilot? mHere;
    private Npc? mStands;

    protected override async Task Run()
    {
        mHere = mPilots.FirstOrDefault(p => p.Planet == World.PlanetId);
        // whoever looks at the form elsewhere is told where to go
        OnUse(Things.Authorization, $"@{TheCorvette.Travel}:request_travel", (player, _) => Present(player));
        if (mHere is not { } pilot)
        {
            return;
        }
        Converse(pilot.Talk, this);
        // nobody runs the ships' world: then he isn't a guest there either
        On("player_stays", e =>
        {
            if (e.Number("planet") == TheCorvette.ShipsWorld)
            {
                Db.Execute($"UPDATE {Db.Table("dungeon_guests")} SET gone = 1 WHERE character_id = {e.Subject} AND gone = 0");
                new Player(e.Subject).Tell($"@{TheCorvette.Travel}:corellian_corvette_travel_fail");
            }
        });
        await Delay(TimeSpan.FromSeconds(5));
        while (pilot.Cell != 0 && !new WorldObject(pilot.Cell).Exists)
        {
            await Delay(TimeSpan.FromSeconds(2));
        }
        Vector3 at = pilot.Cell != 0 ? pilot.At : pilot.At with { Y = World.GroundHeight(pilot.At.X, pilot.At.Z) };
        mStands = await Spawn((ulong)pilot.Who, new Place(pilot.Cell, at) { Calm = true, Name = pilot.Name, Facing = pilot.Facing });
    }

    private static Mission? Authorized(Player player) => Mission.All.FirstOrDefault(m => m.Quest.StepOf(player) == Mission.Authorized);

    private void Present(Player player)
    {
        if (Authorized(player) is not { } mission)
        {
            player.Tell($"@{TheCorvette.Travel}:illegal_ticket");
        }
        else if (mHere?.Side == mission.Side && mStands is { } pilot && pilot.Parent == player.Parent && player.DistanceTo(pilot) <= 10)
        {
            if (Check(player) == 0)
            {
                _ = Depart(player);
            }
            else
            {
                player.Tell($"@{TheCorvette.Travel}:not_authorized");
            }
        }
        else
        {
            player.Tell($"@{TheCorvette.Travel}:corvette_{mission.Side}_pilot");
        }
    }

    public int Greeting(Player player, Npc npc) => QuestBook.IsReady(player) ? First : 0;

    private static Player[] GroupOf(Player player) => [.. player.Group.Append(player).DistinctBy(p => p.Id)];

    // 0: all well; 1: too many; 2: some who aren't of his side; 3: both
    private int Check(Player player)
    {
        Player[] group = GroupOf(player);
        string side = mHere?.Side ?? "";
        return (group.Length > MostGuests ? 1 : 0) + (side != "neutral" && group.Any(p => p.Side != side) ? 2 : 0);
    }

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Tell:
                return mBefore[Check(player)];
            case Fly when Check(player) is var wrong and not 0:
                return mNow[wrong];
            case Fly:
                _ = Depart(player);
                return Form;
            default:
                return page;
        }
    }

    private async Task Depart(Player leader)
    {
        string side = mHere?.Side ?? "";
        if (Mission.Of(side).FirstOrDefault(m => m.Quest.StepOf(leader) == Mission.Authorized) is not { } mission || !leader.Has(Loot.Odds, Things.Authorization))
        {
            leader.Tell(new Message(TheCorvette.Travel, "no_ticket") { OtherKey = (TheCorvette.Travel, $"corvette_{side}") });
            return;
        }
        if (!mFlying.Add(leader.Id))
        {
            leader.Tell($"@{TheCorvette.Travel}:request_travel_outstanding");
            return;
        }
        try
        {
            leader.Tell($"@{TheCorvette.Travel}:validating_ticket");
            await Delay(mValidates);
            if (!leader.IsReady || leader.IsDead)
            {
                return;
            }
            if (await Dungeon.Take(mission.Dungeon, mission.Quest.Name["corvette_".Length..], leader, TheCorvette.Time) is not { } visit)
            {
                leader.Tell($"@{TheCorvette.Travel}:unable_to_find_dungeon");
                return;
            }
            Vector3 from = leader.WorldPosition;
            Player[] others = [.. GroupOf(leader).Where(p => p != leader && p.IsReady && !p.IsDead && Vector3.Distance(p.WorldPosition, from) <= Near)];
            if (!await Go(visit, leader))
            {
                await Dungeon.GiveBack(visit);
                leader.Tell($"@{TheCorvette.Travel}:corellian_corvette_travel_fail");
                return;
            }
            foreach (Player other in others)
            {
                _ = Ask(visit, mission, other, from);
            }
            // he goes, or nobody runs the ships' world
            if (await WaitEvent("player_stays", leader.Id, TimeSpan.FromSeconds(15)) != null)
            {
                await Dungeon.GiveBack(visit);
            }
        }
        finally
        {
            mFlying.Remove(leader.Id);
        }
    }

    // Each at a place of his own in the room behind the airlock.
    private static async Task<bool> Go(DungeonVisit visit, Player guest)
    {
        guest.SendCompanionsAway();
        return await Dungeon.Board(visit, guest, MostGuests, 1, new Vector3(-43.5f + (Random.Shared.NextSingle() * 2), 0, (Random.Shared.NextSingle() * 2) - 1), MathF.PI / 2);
    }

    private async Task Ask(DungeonVisit visit, Mission mission, Player guest, Vector3 from)
    {
        TimeSpan until = World.Time + mAsks;
        WindowAnswer? answer = await Show(guest, new Window("Script.messageBox").Set("btnRevert", "Visible", "false").Set("bg.caption.lblTitle", "Text", $"@{TheCorvette.Travel}:request_travel")
            .Set("Prompt.lblPrompt", "Text", $"@{TheCorvette.Travel}:corvette_{mission.Side}").On("", Window.Ok).On("", Window.Cancelled));
        if (answer is not { Event: 0 })
        {
            return;
        }
        if (World.Time > until || !guest.IsReady || guest.IsDead || !mission.IsFor(guest) || Vector3.Distance(guest.WorldPosition, from) > Near || !await Go(visit, guest))
        {
            guest.Tell($"@{TheCorvette.Travel}:corellian_corvette_travel_fail");
        }
    }
}
