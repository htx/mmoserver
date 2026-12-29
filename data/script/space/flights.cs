using System.Numerics;

namespace Scripts.Space;

/// <summary>What the missions of the later trainers have besides those in missions.cs: carrying something from ship to ship.</summary>
internal sealed class DeliveryFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const float InSight = 1500, From = 1000, Gone = 5000;
    private static readonly TimeSpan mWaits = TimeSpan.FromMinutes(20);

    private readonly List<SpaceShip> mWave = [];
    private int mWaves;
    private bool mAttacked;
    private TimeSpan mNext;

    private bool Picks => Mission.Kind == MissionKind.Delivery;
    private int Last => Mission.Ships.Where(s => s.Role == "attacker").Select(s => s.Wave).DefaultIfEmpty(0).Max();

    protected override async Task<bool> Fly()
    {
        int step = Mission.Quest.StepOf(Player);
        if (Picks && step < Mission.Delivers)
        {
            if (!await Meet(1, Mission.Points[0], "quest_rendezvous1_t", "found_loc_p", "arrived_at_pickup", "hello_p", "docking_started_pickup", "docking_complete_pickup", 3))
            {
                return false;
            }
            await Mission.Quest.Advance(Player, Mission.Delivers);
            if (Mission.ToZone != "")
            {
                Say("found_loc_d");
                Update("patrol_new_waypoint");
                while (true)
                {
                    await Delay(TimeSpan.FromMinutes(1));   // he has to go to the other system, where it goes on
                }
            }
        }
        // somebody doesn't want it to arrive
        mNext = World.Time + TimeSpan.FromSeconds(20);
        bool there = await Meet(2, Mission.Points[^1], "quest_rendezvous2_t", "found_loc_d", "arrived_at_delivery", "hello_d", "docking_started_delivery", "docking_complete_delivery",
            Picks ? Mission.Delivers + 1 : 3, true);
        mWave.ForEach(s => s.Destroy());
        return there;
    }

    // To a ship that waits somewhere, and beside it until all is done.
    private async Task<bool> Meet(int which, Vector3 place, string name, string found, string arrived, string hello, string started, string complete, int docks, bool followed = false)
    {
        Say(found);
        Mark(name, place);
        Update("escort_new_waypoint");
        while (To(place) > InSight)
        {
            await Delay(Second);
            Follow(followed);
        }
        Say(arrived);
        if (Call(Mission.Ships.Where(s => s.Role == "ward" && s.Wave == which), place, place, true) is not [SpaceShip ship, ..])
        {
            LogError($"{Mission.Name} has nobody to dock with");
            return false;
        }
        using Hold hold = Cargo.Meet(ship);
        await Delay(TimeSpan.FromSeconds(4));
        Say(hello);
        await Mission.Quest.Advance(Player, docks);
        bool begun = false;
        for (TimeSpan until = World.Time + mWaits; !hold.WasDocked;)
        {
            await Delay(Second);
            Follow(followed);
            if (!ship.Exists)
            {
                Say("failed_destroyed");
                return false;
            }
            if (hold.IsDocking && !begun)
            {
                begun = true;
                Say(started);
            }
            if (To(place) > Gone && World.Time > until)
            {
                ship.Destroy();
                return false;
            }
        }
        Unmark(name);
        Say(complete);
        _ = Leaves(ship);
        await Delay(TimeSpan.FromSeconds(4));
        return true;
    }

    private async Task Leaves(SpaceShip ship)
    {
        await Delay(TimeSpan.FromSeconds(15));
        ship.Destroy();
    }

    private void Follow(bool followed)
    {
        mWave.RemoveAll(s => !s.Exists);
        if (mWave.Count == 0 && mAttacked)
        {
            mAttacked = false;
            mNext = World.Time + Mission.Pause;
            Say("attack_stopped");
        }
        if (followed && !mAttacked && mWaves < Last && mNext <= World.Time)
        {
            mWaves++;
            mAttacked = true;
            mWave.AddRange(Call(Mission.Ships.Where(s => s.Role == "attacker" && s.Wave == mWaves), Here + Somewhere() * From, Here));
            mWave.ForEach(s => s.Attack(Player));
            Say("attack_notify");
        }
    }
}

/// <summary>A ship that needs something before it can go on: he docks with it and flies with it.</summary>
internal class RescueFlight(Player player, Mission mission, Missions missions) : WardFlight(player, mission, missions)
{
    private const int Escorting = 3;
    private const float InSight = 2500, Near = 1000, Gone = 5000;
    private static readonly TimeSpan mWaits = TimeSpan.FromMinutes(20);

    protected override Task<bool> Fly() => Rescue(Mission.Points, Mission.Ships.Where(s => s.Role == "guard"), MissionWaves);

    protected async Task<bool> Rescue(IReadOnlyList<Vector3> way, IEnumerable<MissionShip> guard, IReadOnlyList<MissionShip[]> comes)
    {
        Vector3 place = way[0];
        Say("arrival_phase_1");
        await Delay(TimeSpan.FromSeconds(6));
        Say("arrival_phase_2");
        Mark("quest_dock_t", place);
        Update("escort_new_waypoint");
        await Reach(place, InSight);
        if (Call(Mission.Ships.Where(s => s.Role == "ward"), place, place, true) is not [SpaceShip ward, ..])
        {
            LogError($"{Mission.Name} has nobody to rescue");
            return false;
        }
        // those who have done it are still there
        List<SpaceShip> guards = Call(guard, place + new Vector3(0, 200, 0), place);
        guards.ForEach(g => g.Attack(Player));
        using Hold hold = Cargo.Meet(ward);
        await Reach(place, Near);
        Speak(OneOf("thanks"));
        bool begun = false;
        for (TimeSpan until = World.Time + mWaits; !hold.WasDocked;)
        {
            await Delay(Second);
            if (!ward.Exists)
            {
                Say("failed_destroy");
                return false;
            }
            if (hold.IsDocking && !begun)
            {
                begun = true;
                Say("docking_started");
            }
            if (To(place) > Gone && World.Time > until)
            {
                Say("rescue_abandoned");
                return false;
            }
        }
        Unmark("quest_dock_t");
        Say("docking_complete");
        await Delay(TimeSpan.FromSeconds(3));
        Speak(Mission.Has("rescue_phase_1_1") ? OneOf("rescue_phase_1") : "rescue_phase_1");
        await Mission.Quest.Advance(Player, Escorting);
        await Delay(TimeSpan.FromSeconds(4));
        Speak(Mission.Has("rescue_phase_2_1") ? OneOf("rescue_phase_2") : "rescue_phase_2");
        if (!await Accompany(ward, way, comes))
        {
            ward.Destroy();
            guards.ForEach(g => g.Destroy());
            return false;
        }
        guards.ForEach(g => g.Destroy());
        Say("complete");
        await Delay(TimeSpan.FromSeconds(3));
        Say("recovery_success");
        return true;
    }
}

/// <summary>His side against the other. It is won when those are gone, and lost with the last of his friends.</summary>
internal sealed class BattleFlight(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const int Helping = 3;
    private const float Near = 700, Apart = 1100, Gone = 4500;

    protected override async Task<bool> Fly()
    {
        Vector3 place = Mission.Points[0];
        Say("found_loc");
        Mark("quest_findbattle_t", place);
        await Reach(place, Near * 3);
        Vector3 from = Vector3.Normalize(Mission.Points[1] - place);
        List<SpaceShip> friends = Call(Mission.Ships.Where(s => s.Role == "ward"), place, place, true);
        await Reach(place, Near);
        Unmark("quest_findbattle_t");
        Say("allies_arrived");
        await Delay(TimeSpan.FromSeconds(6));
        List<SpaceShip> enemies = Call(Mission.Ships.Where(s => s.Role == "attacker"), place + from * Apart, place);
        Say("enemies_arrived");
        await Mission.Quest.Advance(Player, Helping);
        await Delay(TimeSpan.FromSeconds(2));
        Say("battle_started");

        // whom each goes for: the pilot is one of his side, as good a target as any other of them
        Dictionary<ulong, SpaceShip?> prey = [];
        int ours = friends.Count, theirs = enemies.Count, away = 0;
        for (int seconds = 0; ; seconds++)
        {
            friends.RemoveAll(s => !s.Exists);
            enemies.RemoveAll(s => !s.Exists);
            if (enemies.Count == 0)
            {
                Say("allies_win");
                await Delay(TimeSpan.FromSeconds(10));
                friends.ForEach(s => s.Destroy());
                return true;
            }
            if (friends.Count == 0)
            {
                Say("enemies_win");
                enemies.ForEach(s => s.Destroy());
                return false;
            }
            if (enemies.Count < theirs)
            {
                Say("enemies_remain", enemies.Count);
            }
            if (friends.Count < ours)
            {
                Say("allies_remain", friends.Count);
            }
            (ours, theirs) = (friends.Count, enemies.Count);
            foreach (SpaceShip friend in friends.Where(f => !Fights(prey, f)))
            {
                friend.Attack(prey[friend.Id] = enemies[Random.Shared.Next(enemies.Count)]);
            }
            for (int i = 0; i < enemies.Count; i++)
            {
                if (Fights(prey, enemies[i]))
                {
                    continue;
                }
                int whom = Random.Shared.Next(friends.Count + 1);
                prey[enemies[i].Id] = whom < friends.Count ? friends[whom] : null;
                enemies[i].Attack(whom < friends.Count ? friends[whom] : Player);
            }
            away = To(place) > Gone ? away + 1 : 0;
            if (away == 30)
            {
                Say("battle_abandoned");
                friends.Concat(enemies).ToList().ForEach(s => s.Destroy());
                return false;
            }
            await Delay(Second);
        }
    }

    // Null is the pilot: he is there as long as the mission goes on.
    private static bool Fights(Dictionary<ulong, SpaceShip?> prey, SpaceShip ship) => prey.TryGetValue(ship.Id, out SpaceShip? whom) && (whom == null || whom.Exists);
}
