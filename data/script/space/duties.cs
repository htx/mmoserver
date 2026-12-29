using System.Numerics;

namespace Scripts.Space;

/// <summary>
/// Duties (docs/SPACE.md, "Duties"): what a pilot can do for his trainer or a station as often as he likes. At a place come some waves, at the next one as many again, and then
/// a commander and his wing; after that there are more of them. That it goes like this, and the credits for it, are as the SWG wiki has it for the fourth trainer Warvog Arkon.
/// </summary>
internal sealed class DestroyDuty(Player player, Mission mission, Missions missions) : Flight(player, mission, missions)
{
    private const int Rounds = 2;

    // The commander's wing is worth three ships, however many they are; the end of it all as much as eighty.
    private const int Wing = 3, Whole = 80;
    private const float Near = 700, From = 1000, Away = 3500;
    private static readonly TimeSpan mBetween = TimeSpan.FromSeconds(5), mRest = TimeSpan.FromSeconds(15);

    private int mPlace;

    protected override async Task<bool> Fly()
    {
        mPlace = Random.Shared.Next(Mission.Points.Count);
        Say("found_loc");
        for (int level = 1; level <= Mission.Goal; level++)
        {
            for (int round = 0; round < Rounds; round++)
            {
                await ToNextPlace();
                int ships = 0;
                for (int wave = 0; wave < Mission.Waves; wave++)
                {
                    await Defeat(Attackers(level + wave, round + wave));
                    ships += level + wave;
                    await Delay(mRest);
                }
                Reward("destroy_duty_round_reward", ships * Mission.Pay);
            }

            Player.Tell(new Message(File, "level_boss") { OtherKey = (File, $"boss_title_{level}") });
            await Delay(mBetween);
            await ToNextPlace();
            await Defeat([.. Mission.Ships.Where(s => s.Role == "target").Select(s => s with { Count = level })], "destroy_duty_boss_detected", "destroy_duty_boss_dead");
            Reward("destroy_duty_boss_reward", Wing * Mission.Pay);
            Say("level_boss_dead");
            if (level < Mission.Goal)
            {
                await Delay(mBetween);
                Say("level_increase");
            }
        }
        Reward("destroy_duty_complete_reward", Whole * Mission.Pay);
        Say("complete");
        return true;
    }

    private void Reward(string key, int credits)
    {
        Player.Pay(credits);
        Player.Tell(new Message(Frames, key) { Number = credits });
    }

    private async Task ToNextPlace()
    {
        Vector3 place = Mission.Points[mPlace++ % Mission.Points.Count];
        Mark("quest_destroy_t", place);
        Player.Tell(new Message(Frames, "destroy_duty_target_located"));
        await Reach(place, Near);
        Unmark("quest_destroy_t");
    }

    // So many, of the kinds there are by turns.
    private MissionShip[] Attackers(int count, int turn)
    {
        MissionShip[] kinds = [.. Mission.Ships.Where(s => s.Role == "attacker")];
        return [.. Enumerable.Range(0, count).GroupBy(i => (turn + i / 2) % kinds.Length).Select(g => kinds[g.Key] with { Count = g.Count() })];
    }

    // They come at him, and again if he has run away from them.
    private async Task Defeat(MissionShip[] who, string detected = "", string dead = "destroy_duty_targets_dead")
    {
        while (true)
        {
            Vector3 before = Here;
            await Delay(Second);
            Vector3 way = Somewhere(), flies = Here - before;
            List<SpaceShip> ships = Call(who, Here + way * From, Here);
            if (detected != "")
            {
                Player.Tell(new Message(Frames, detected));
                Threaten(ships, "dd_boss_taunt");
            }
            else
            {
                Say(flies.Length() > 5 && Vector3.Dot(flies, way) < 0 ? "targets_behind" : "targets_detected");
                Threaten(ships);
            }
            ships.ForEach(s => s.Attack(Player));
            for (int left = ships.Count, away = 0; away < 15;)
            {
                await Delay(Second);
                ships.RemoveAll(s => !s.Exists);
                if (ships.Count == 0)
                {
                    Player.Tell(new Message(Frames, dead));
                    return;
                }
                if (ships.Count < left)
                {
                    left = ships.Count;
                    Player.Tell(new Message(Frames, "destroy_duty_targets_remaining") { Number = left });
                }
                away = ships.All(s => To(s.Position) > Away) ? away + 1 : 0;
            }
            Update("destroy_surprise_abandoned");
            ships.ForEach(s => s.Destroy());
            await Delay(TimeSpan.FromSeconds(20));
        }
    }
}

/// <summary>What duties with a ship to be brought home have in common: one after the other, each time by another way, and after every second that has come home one ship more in every wave.</summary>
internal static class Runs
{
    // With more waves the way is longer.
    private static int Stretch(Mission mission) => 2 * mission.Waves - 1;

    /// <summary>The next begins about where this one ends; the first somewhere, so that several pilots don't all fly the same way.</summary>
    public static IReadOnlyList<Vector3> Way(Mission mission, int begins, int run) => [.. Enumerable.Range(0, Stretch(mission)).Select(i => mission.Points[(begins + run * Stretch(mission) + i) % mission.Points.Count])];

    public static int Somewhere(Mission mission) => Random.Shared.Next(mission.Points.Count);

    // The mission says how many come at first, and how many at most.
    public static IReadOnlyList<MissionShip[]> Waves(Mission mission, int home)
    {
        MissionShip[] kinds = [.. mission.Ships.Where(s => s.Role == "attacker")];
        return [.. Enumerable.Range(0, mission.Waves).Select(n => kinds[(home + n) % kinds.Length]).Select(kind => new[] { kind with { Count = Math.Min(kind.Count + home / 2, mission.Goal) } })];
    }

    public static void Reward(Player player, Mission mission, string key)
    {
        player.Pay(mission.Pay);
        player.Tell(new Message("space/quest", key) { Number = mission.Pay });
    }
}

internal sealed class EscortDuty(Player player, Mission mission, Missions missions) : EscortFlight(player, mission, missions)
{
    protected override async Task<bool> Fly()
    {
        int begins = Runs.Somewhere(Mission);
        for (int run = 0, home = 0; ; run++)
        {
            if (await Escort(Runs.Way(Mission, begins, run), Runs.Waves(Mission, home)))
            {
                home++;
                Runs.Reward(Player, Mission, "escort_reward");
            }
            SendAway();
            await Delay(TimeSpan.FromSeconds(12));
            await Mission.Quest.Advance(Player, Mission.Work);
        }
    }
}

internal sealed class RecoveryDuty(Player player, Mission mission, Missions missions) : RecoveryFlight(player, mission, missions)
{
    protected override async Task<bool> Fly()
    {
        int begins = Runs.Somewhere(Mission);
        for (int run = 0, home = 0; ; run++)
        {
            if (await Capture(Runs.Way(Mission, begins, run), Mission.Ships.Where(s => s.Role == "guard"), Runs.Waves(Mission, home)))
            {
                home++;
                Runs.Reward(Player, Mission, "recovery_reward");
            }
            SendAway();
            await Delay(TimeSpan.FromSeconds(12));
            await Mission.Quest.Advance(Player, Mission.Work);
        }
    }
}

internal sealed class RescueDuty(Player player, Mission mission, Missions missions) : RescueFlight(player, mission, missions)
{
    protected override async Task<bool> Fly()
    {
        int begins = Runs.Somewhere(Mission);
        for (int run = 0, home = 0; ; run++)
        {
            if (await Rescue(Runs.Way(Mission, begins, run), Mission.Ships.Where(s => s.Role == "guard"), Runs.Waves(Mission, home)))
            {
                home++;
                Runs.Reward(Player, Mission, "rescue_reward");
            }
            SendAway();
            await Delay(TimeSpan.FromSeconds(12));
            await Mission.Quest.Advance(Player, Mission.Work);
        }
    }
}
