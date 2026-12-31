using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// What happens when somebody without a key is at a terminal: one comes to see who it is; when he is attacked he calls others, and after them comes the man who
/// has the key (Gair's guide, 2004). Until he is dead, or nobody is left, the terminal is locked. Where nobody has a key only the guards come.
/// </summary>
internal sealed class Alarm(WorldObject terminal, Vector3 where, int room, int[] scouts, int[] backup, int keeper, string name, int key, string call) : Script
{
    private static readonly TimeSpan mSecond = TimeSpan.FromSeconds(1), mBackup = TimeSpan.FromSeconds(6), mKeeper = TimeSpan.FromSeconds(20), mGiveUp = TimeSpan.FromMinutes(4), mAfter = TimeSpan.FromMinutes(1);

    private readonly List<Npc> mCame = [];
    private Player? mWho;

    public bool IsOn { get; private set; }

    public void Raise(Player player)
    {
        if (!IsOn)
        {
            IsOn = true;
            mWho = player;
        }
    }

    protected override async Task Run()
    {
        while (true)
        {
            await Delay(mSecond);
            if (!IsOn || mWho is not { } who)
            {
                continue;
            }
            foreach (int scout in scouts)
            {
                await Come(scout, who);
            }
            if (scouts.Length == 0 || await Until(() => mCame.Any(n => n.InCombat || n.IsDead)))
            {
                mCame.FirstOrDefault(n => !n.IsDead)?.Shout(TheBunker.Text(call));
                await Delay(mBackup);
                foreach (int one in backup)
                {
                    await Come(one, who);
                }
                if (keeper != 0)
                {
                    await Delay(mKeeper);
                    if (await Come(keeper, who, name) is { } last)
                    {
                        Holds(last);
                        await Until(() => last.IsDead);
                    }
                }
                else
                {
                    mCame.FirstOrDefault()?.Shout(TheBunker.Text(call));
                    await Until(() => mCame.All(n => n.IsDead));
                }
            }
            await Delay(mAfter);
            foreach (Npc npc in mCame.Where(n => n.Exists && !n.IsDead && !n.InCombat))
            {
                npc.Destroy();
            }
            mCame.Clear();
            mWho = null;
            IsOn = false;
        }
    }

    // False when nobody is there to see it.
    private async Task<bool> Until(Func<bool> done)
    {
        TimeSpan alone = World.Time;
        while (!done())
        {
            if (TheBunker.Inside.Any(p => !p.IsDead && Vector3.Distance(p.WorldPosition, terminal.WorldPosition) < 60))
            {
                alone = World.Time;
            }
            else if (World.Time - alone > mGiveUp)
            {
                return false;
            }
            await Delay(mSecond);
        }
        return true;
    }

    private async Task<Npc?> Come(int what, Player who, string called = "")
    {
        float turn = mCame.Count * 1.3f, away = mCame.Count == 0 ? 0 : 2.2f;
        if (await Spawn((ulong)what, new Place(TheBunker.Room(room), where + new Vector3(away * MathF.Sin(turn), 0, away * MathF.Cos(turn))) { Name = called }) is not { } npc)
        {
            return null;
        }
        mCame.Add(npc);
        if (Target(who) is { } target)
        {
            npc.Attack(target);
        }
        return npc;
    }

    // Whoever has set off the alarm, or somebody else who is near.
    private Player? Target(Player who) => TheBunker.Inside.Where(p => !p.IsDead && !p.IsIncapacitated && Vector3.Distance(p.WorldPosition, terminal.WorldPosition) < 45)
        .OrderBy(p => p.Id == who.Id ? 0 : 1).ThenBy(p => Vector3.Distance(p.WorldPosition, terminal.WorldPosition)).FirstOrDefault();

    // One key; it is in his pocket until somebody takes it.
    private void Holds(Npc npc)
    {
        bool taken = false;
        OnTake(npc.Carry(key), player =>
        {
            if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
                return false;
            }
            if (!taken)
            {
                taken = true;
                player.Give(TheBunker.Family, key);
            }
            return true;
        });
    }
}
