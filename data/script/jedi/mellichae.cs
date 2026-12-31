using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// The end (docs/VILLAGE.md): Mellichae's camp. Four crystals around it mend him and Daktar Bloodmoon as long as they stand; only one of them, the green one, can be destroyed at a time. When the last is gone
/// more of the Shadows come. Whoever he was sent for has to be alive when Mellichae dies.
/// </summary>
internal sealed class Mellichae(Player player, Vector3 place) : PlayerScript(player)
{
    public const string Waypoint = "Mellichae's camp";
    private const string Camp = "object/building/poi/shared_anywhere_fs_intro_camp.iff";
    private const float Around = 34;

    private readonly List<(Vector3 At, Npc? Npc, bool Gone)> mCrystals = [];
    private readonly List<Npc> mEnemies = [];
    private Npc? mMellichae, mDaktar;
    private int mGreen = -1;
    private bool mLast;

    public bool IsOver { get; private set; }
    public bool HasFailed { get; private set; }
    public bool IsFighting => mEnemies.Any(n => n.InCombat) || mMellichae is { InCombat: true } || mDaktar is { InCombat: true };

    protected override async Task Run()
    {
        Build(Camp, place);
        On("creature_died", Died);
        mMellichae = await Appear(People.Mellichae, new Vector3(1, 0, 1));
        mDaktar = await Appear(People.Daktar, new Vector3(-3, 0, 0));
        foreach ((int[] bodies, int count, float away) in new[] { (Shadows.Mercenaries, 3, 12f), (Shadows.StrongThugs, 2, 18f) })
        {
            for (int i = 0; i < count; i++)
            {
                float angle = MathF.Tau * (i + away / 20) / count;
                await Appear(bodies[i % bodies.Length], new Vector3(MathF.Sin(angle) * away, 0, MathF.Cos(angle) * away));
            }
        }
        for (int i = 0; i < 4; i++)
        {
            float angle = MathF.Tau * i / 4;
            mCrystals.Add((place + new Vector3(MathF.Sin(angle) * Around, 0, MathF.Cos(angle) * Around), null, false));
        }
        await Turn();
        if (mMellichae == null)
        {
            IsOver = true;
            return;
        }
        bool threatened = false;
        while (!IsOver)
        {
            await Delay(TimeSpan.FromSeconds(4));
            if (!threatened && IsFighting)
            {
                threatened = true;
                mMellichae.Say(new Message(Force.Exit, "taunt1") { Target = Player.Name });
            }
            // "These constantly heal Mellichae and Daktar"
            if (mCrystals.Any(c => !c.Gone))
            {
                foreach (Npc npc in new[] { mMellichae, mDaktar }.OfType<Npc>().Where(n => !n.IsDead && n.InCombat && n.PointsLost > 0))
                {
                    npc.Mend(2000);
                    npc.ShowEffect("clienteffect/healing_healdamage.cef");
                }
            }
        }
    }

    private async Task<Npc?> Appear(int who, Vector3 off)
    {
        Vector3 at = place + off;
        Npc? npc = await Spawn((ulong)who, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }) { Facing = MathF.Atan2(off.X, off.Z) });
        if (npc != null)
        {
            mEnemies.Add(npc);
        }
        return npc;
    }

    // One of those that are left is green, and can be hit; the others are red, only to be seen, and out of reach.
    private async Task Turn()
    {
        int[] left = [.. Enumerable.Range(0, mCrystals.Count).Where(i => !mCrystals[i].Gone)];
        mGreen = left.Length == 0 ? -1 : left[Random.Shared.Next(left.Length)];
        foreach (int i in left)
        {
            (Vector3 at, Npc? old, _) = mCrystals[i];
            old?.Destroy();
            Npc? crystal = await Spawn((ulong)(i == mGreen ? People.Crystal : People.CrystalRed), new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }));
            mCrystals[i] = (at, crystal, false);
            if (crystal != null && i == mGreen)
            {
                crystal.CanBeHit();
            }
        }
    }

    private void Died(ScriptEvent e)
    {
        if (e.Subject == Player.Id)
        {
            _ = Lost();
            return;
        }
        int crystal = mCrystals.FindIndex(c => c.Npc?.Id == e.Subject);
        if (crystal >= 0)
        {
            mCrystals[crystal] = mCrystals[crystal] with { Gone = true };
            _ = Broken();
        }
        else if (e.Subject == mMellichae?.Id)
        {
            _ = Won();
        }
        mEnemies.RemoveAll(n => n.Id == e.Subject);
    }

    private async Task Broken()
    {
        if (mCrystals.Any(c => !c.Gone))
        {
            mMellichae?.Say($"@{Force.Exit}:taunt2");
            await Delay(TimeSpan.FromSeconds(3));
            await Turn();
            return;
        }
        if (mLast)
        {
            return;
        }
        mLast = true;
        mMellichae?.Say(new Message(Force.Exit, "taunt3") { Target = Player.Name });
        for (int i = 0; i < 6; i++)
        {
            float angle = MathF.Tau * i / 6;
            Npc? npc = await Appear(i < 2 ? Shadows.StrongThugs[i] : Shadows.StrongOutlaws[i - 2], new Vector3(MathF.Sin(angle) * 22, 0, MathF.Cos(angle) * 22));
            if (npc != null && !Player.IsDead)
            {
                npc.Attack(Player);
            }
        }
    }

    // "You must be alive when Mel dies"
    private async Task Won()
    {
        if (IsOver || HasFailed)
        {
            return;
        }
        if (Player.IsDead || !Player.Exists)
        {
            await Lost();
            return;
        }
        if (await Force.Last.Finish(Player))
        {
            await Player.Receive(Force.Family, Things.CyborgArm);
            Player.RemoveWaypoint(Waypoint);
            Player.Tell(Force.Say(Force.Exit, "final_complete"));
            Log($"player {Player.Id} may begin the trials");
        }
        await Delay(TimeSpan.FromMinutes(2));
        IsOver = true;
    }

    private async Task Lost()
    {
        if (HasFailed || IsOver)
        {
            return;
        }
        HasFailed = true;
        Player.Tell(Force.Say(Force.Exit, "final_fail"));
        await Delay(TimeSpan.FromSeconds(20));
        IsOver = true;
    }
}
