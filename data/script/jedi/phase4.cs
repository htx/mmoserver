using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// The assault on the Village: for an hour the Shadows come at both gates and in its middle, then there is half an hour of peace, as long as the phase lasts. Captain Sarguillo asks for fifty outlaws and
/// twenty-five pirates (ranged speed or melee defense, as one likes); whoever has hurt one has a part in his death. Sivarra asks healers to help those who fight (healing).
/// </summary>
internal sealed class Assault : Script, IConversation
{
    private const int Speed = 301, Defense = 302, Accept = 303, Support = 301, More = 302;
    private const int Outlaws = 50, Pirates = 25;
    private const ulong Outlaw = 1, Pirate = 2, Helped = 1;
    private static readonly Quest mSpeed = new("fs_assault"), mDefense = new("fs_assault_2"), mSupport = new("fs_support"), mSupport2 = new("fs_support_2");
    private static readonly Vector3[] mGates = [new(5270, 78.5f, -4262), new(5336, 78.5f, -3990), new(5300, 78.5f, -4165)];

    private readonly List<(Npc Npc, int Kind)> mRaiders = [];
    private readonly Dictionary<ulong, string> mWish = [];
    private readonly Dictionary<(ulong Patient, ulong Healer), TimeSpan> mHealed = [];

    protected override async Task Run()
    {
        Converse(Talks.Assault, this);
        Converse(Talks.Support, new Doctor());
        On("creature_died", Died);
        On("creature_healed", e => mHealed[(e.Subject, e.Source)] = World.Time);
        On("village_phase", _ => Withdraw());
        bool raid = false;
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(8));
            bool now = Force.Phase == 4 && IsRaid(DateTimeOffset.UtcNow);
            if (raid && !now)
            {
                Withdraw();
            }
            raid = now;
            foreach (var old in mHealed.Where(h => World.Time > h.Value + TimeSpan.FromMinutes(2)).Select(h => h.Key).ToArray())
            {
                mHealed.Remove(old);
            }
            int defenders = World.Players.Count(p => Vector3.Distance(p.WorldPosition, Force.Village) < 320);
            if (!raid || defenders == 0)
            {
                continue;
            }
            // the more who defend it, the more come
            int most = Math.Min(8 + 4 * defenders, 40);
            while (mRaiders.Count < most)
            {
                if (!await Send())
                {
                    break;
                }
            }
        }
    }

    /// <summary>Whether they are coming: an hour on, half an hour off, from the beginning of the phase.</summary>
    public static bool IsRaid(DateTimeOffset time)
    {
        double raid = Force.Setting("raid_seconds", 3600), pause = Force.Setting("raid_pause_seconds", 1800);
        return (time - Force.BegunAt).TotalSeconds % Math.Max(1, raid + pause) < raid;
    }

    // Four of ten are outlaws, as many pirates, the others thugs, whom nobody counts. Our own shares.
    private async Task<bool> Send()
    {
        int dice = Random.Shared.Next(10), kind = dice < 4 ? (int)Outlaw : dice < 8 ? (int)Pirate : 0;
        int[] bodies = kind == (int)Outlaw ? Shadows.StrongOutlaws : kind == (int)Pirate ? Shadows.StrongPirates : Shadows.StrongThugs;
        Vector3 gate = mGates[Random.Shared.Next(mGates.Length)] + new Vector3(Random.Shared.Next(-14, 15), 0, Random.Shared.Next(-14, 15));
        if (await Spawn((ulong)bodies[Random.Shared.Next(bodies.Length)], new Place(0, gate with { Y = World.GroundHeight(gate.X, gate.Z) })) is not { } npc)
        {
            return false;
        }
        mRaiders.Add((npc, kind));
        Vector3 into = Force.Village + new Vector3(Random.Shared.Next(-60, 61), 0, Random.Shared.Next(-60, 61));
        npc.WalkTo(new Place(0, into), 4);
        return true;
    }

    private void Withdraw()
    {
        foreach ((Npc npc, _) in mRaiders.ToArray())
        {
            if (!npc.InCombat)
            {
                npc.Destroy();
            }
        }
        mRaiders.RemoveAll(r => !r.Npc.InCombat);
    }

    private void Died(ScriptEvent e)
    {
        if (mRaiders.FirstOrDefault(r => r.Npc.Id == e.Subject) is not { Npc: not null } dead)
        {
            return;
        }
        mRaiders.Remove(dead);
        if (dead.Kind == 0)
        {
            return;
        }
        foreach (Player player in Band.HitBy(e))
        {
            if (Mine(player) is { } quest && quest.Of(player)!.Counted((ulong)dead.Kind) is var before && before < Wanted(dead.Kind))
            {
                quest.Count(player, (ulong)dead.Kind);
                player.Tell($"{(dead.Kind == (int)Outlaw ? "Outlaws" : "Pirates")}: {before + 1} / {Wanted(dead.Kind)}");
                if (IsDone(player, quest))
                {
                    player.AddWaypoint("Captain Sarguillo", new Vector3(5313, 78.5f, -4161), World.Planet);
                }
            }
            // whoever has helped him in this fight, and is in his group, has done it for the Village
            foreach (((ulong patient, ulong healer), _) in mHealed.Where(h => h.Key.Patient == player.Id && World.Time < h.Value + TimeSpan.FromSeconds(90)).ToArray())
            {
                Player doctor = new(healer);
                if (patient != healer && player.GroupId != 0 && doctor.GroupId == player.GroupId && Healing(doctor) is { } helps)
                {
                    helps.Count(doctor, Helped);
                    doctor.FlyText(doctor, "quest/quest_journal/fs_medic", "combat_healing_n_1", 0, 255, 0);
                }
            }
        }
    }

    private static int Wanted(int kind) => kind == (int)Outlaw ? Outlaws : Pirates;
    private static Quest? Mine(Player player) => mSpeed.StepOf(player) > 0 ? mSpeed : mDefense.StepOf(player) > 0 ? mDefense : null;
    private static Quest? Healing(Player player) => mSupport.StepOf(player) > 0 ? mSupport : mSupport2.StepOf(player) > 0 ? mSupport2 : null;
    private static bool IsDone(Player player, Quest quest) => quest.Of(player)!.Counted(Outlaw) >= Outlaws && quest.Of(player)!.Counted(Pirate) >= Pirates;

    /// <summary>In all: the second fifty begin where the first ended.</summary>
    public static int HelpedBy(Player player) => mSupport.StepOf(player) > 0 ? mSupport.Of(player)!.Counted(Helped) : mSupport2.StepOf(player) > 0 ? 50 + mSupport2.Of(player)!.Counted(Helped) : 0;

    //=========================
    // the captain
    //=========================

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 9;
        }
        if (Mine(player) is { } quest)
        {
            if (!IsDone(player, quest))
            {
                return quest.Of(player)!.Counted(Outlaw) + quest.Of(player)!.Counted(Pirate) > 55 ? 8 : 7;
            }
            _ = End(player, quest);
            return 11;
        }
        bool speed = Force.IsDone(player, mSpeed.Name), defense = Force.IsDone(player, mDefense.Name);
        return speed && defense || (speed || defense) && Work.IsBusy(player) ? 11 : Work.IsBusy(player) ? 10 : 1;
    }

    private static async Task End(Player player, Quest quest)
    {
        if (await quest.Finish(player))
        {
            player.RemoveWaypoint("Captain Sarguillo");
        }
    }

    public bool Offers(Player player, Npc npc, int answer) => answer switch
    {
        Speed => mSpeed.CanStart(player),
        Defense => mDefense.CanStart(player),
        _ => true
    };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        if (answer is Speed or Defense)
        {
            mWish[player.Id] = answer == Speed ? mSpeed.Name : mDefense.Name;
        }
        else if (answer == Accept && mWish.Remove(player.Id, out string? wish) && Work.IsFree(player, wish))
        {
            _ = Work.Take(player, wish);
        }
        return page;
    }

    /// <summary>Sivarra, in the last phase.</summary>
    private sealed class Doctor : IConversation
    {
        private const int Wanted = 50;

        public int Greeting(Player player, Npc npc)
        {
            if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
            {
                return 16;
            }
            if (Healing(player) is { } quest)
            {
                int helped = quest.Of(player)!.Counted(Helped);
                if (helped < Wanted)
                {
                    int all = HelpedBy(player);
                    player.FillTalk(other: all == 0 ? "you just got started, get out there!" : $"you have helped out {all} times, keep up the good work.");
                    return 6;
                }
                if (!player.HasRoomFor(1))
                {
                    return 17;
                }
                _ = quest.Finish(player);
                return quest == mSupport ? 8 : 12;
            }
            if (Force.IsDone(player, mSupport2.Name))
            {
                return 13;
            }
            if (Force.IsDone(player, mSupport.Name))
            {
                return Force.TakenNow(player)?.Name == mSupport.Name ? 9 : 13;
            }
            return Work.IsBusy(player) ? 15 : !player.HasSkill("science_medic_novice") ? 14 : 1;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Support && Work.IsFree(player, mSupport.Name))
            {
                _ = Work.Take(player, mSupport.Name);
            }
            else if (answer == More && mSupport2.CanStart(player))
            {
                _ = Work.Take(player, mSupport2.Name, 2);
            }
            return page;
        }
    }
}
