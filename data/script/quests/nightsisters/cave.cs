using System.Numerics;

namespace Scripts.Quests.Nightsisters;

/// <summary>
/// The Nightsisters' rancor cave on Dathomir (docs/NIGHTSISTER_CAVE.md): in its last room Axkva Min, who calls her sisters when she is attacked, and the two great
/// crystals, whose power hurts who comes near and heals her until somebody lays hands on them. Who else is in the cave: lairs of the database.
/// </summary>
[Script]
internal sealed class AxkvasCave : Script
{
    private const ulong Building = 4115618;
    private const int Rooms = 11, Last = 11;
    private const uint Dathomir = 2;
    private const string Texts = "dungeon/nightsister_rancor_cave", Sparks = "clienteffect/droid_effect_electric_floor.cef";
    // How near to a crystal one is struck, and from where its power can be taken: our own choice, as all the numbers here.
    private const float Strikes = 4, Reach = 6;
    private const int Blow = 150, Healing = 1500;
    private static readonly TimeSpan mTurn = TimeSpan.FromSeconds(3), mBack = TimeSpan.FromHours(3), mSistersStay = TimeSpan.FromMinutes(3);

    private sealed record Crystal(WorldObject Thing)
    {
        public ForATime Drained { get; } = new(TimeSpan.FromMinutes(10));
    }

    private readonly List<Npc> mSisters = [];
    private Crystal[] mCrystals = [];

    private static ulong Room(int number) => Building + (ulong)number;
    private static string Text(string key) => $"@{Texts}:{key}";
    private static IEnumerable<Player> There => World.Players.Where(p => p.IsReady && !p.IsDead && p.Parent == Room(Last));

    protected override async Task Run()
    {
        if (World.PlanetId != Dathomir)
        {
            return;
        }
        await Stands(Building, Rooms);
        // At the foot of the two that the client has standing there.
        mCrystals = [.. new[] { new Vector3(-95.6f, -101.4f, -104), new Vector3(-86.5f, -101.3f, -104.5f) }.Select(at => new Crystal(
            Put("object/tangible/loot/misc/shared_force_crystal.iff", ("got_n", "misc_force_crystal"), new Place(Room(Last), at))))];
        foreach (Crystal crystal in mCrystals)
        {
            OnUse(crystal.Thing, player => Touch(player, crystal));
        }
        _ = Glow();
        while (true)
        {
            Npc? axkva = await Spawn(People.Axkva, new Place(Room(Last), new Vector3(-91, -101.6f, -108)));
            if (axkva != null)
            {
                await Reign(axkva);
            }
            await Delay(axkva == null ? TimeSpan.FromMinutes(1) : mBack);
        }
    }

    private void Touch(Player player, Crystal crystal)
    {
        if (player.Parent != crystal.Thing.Parent || player.DistanceTo(crystal.Thing) > Reach)
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        player.Tell(Text(crystal.Drained.Begin(World.Time) ? "power_off" : "power_already_off"));
    }

    // What the crystals do to those who come near.
    private async Task Glow()
    {
        while (true)
        {
            await Delay(mTurn);
            foreach (Crystal crystal in mCrystals.Where(c => !c.Drained.IsOn(World.Time)))
            {
                foreach (Player player in There.Where(p => p.DistanceTo(crystal.Thing) < Strikes))
                {
                    player.Effect(Sparks, player);
                    player.Tell(Text("shock"));
                    player.Harm(Blow, 0, 0);
                }
            }
        }
    }

    // As long as she lives. Her sisters come once for a fight, and go some time after it.
    private async Task Reign(Npc axkva)
    {
        TimeSpan? over = null;
        while (axkva.Exists && !axkva.IsDead)
        {
            await WaitEvent("creature_died", axkva.Id, mTurn);
            if (!axkva.Exists || axkva.IsDead)
            {
                break;
            }
            if (axkva.InCombat)
            {
                over = null;
                axkva.Mend(Healing * mCrystals.Count(c => !c.Drained.IsOn(World.Time)));
                if (mSisters.Count == 0)
                {
                    await CallSisters(axkva);
                }
            }
            else if (mSisters.Count > 0 && World.Time > (over ??= World.Time + mSistersStay))
            {
                SendSistersAway();
            }
        }
        // They stay as long after her death.
        await Delay(mSistersStay);
        SendSistersAway();
    }

    private async Task CallSisters(Npc axkva)
    {
        axkva.Shout(Text("protect"));
        Vector3 middle = axkva.Position;
        int number = Random.Shared.Next(4, 7);
        List<Task<Npc?>> coming = [];
        for (int i = 0; i < number; i++)
        {
            // on the side away from the wall, in a half circle
            double angle = Math.PI * (i + .5) / number;
            coming.Add(Spawn(People.Protector, new Place(Room(Last), middle with { X = middle.X + 3.5f * (float)Math.Cos(angle), Z = middle.Z - 3.5f * (float)Math.Sin(angle) })));
        }
        foreach (Task<Npc?> one in coming)
        {
            if (await one is not { } sister)
            {
                continue;
            }
            mSisters.Add(sister);
            if (axkva.Target is not 0 and var target)
            {
                sister.Attack(new Creature(target));
            }
        }
    }

    private void SendSistersAway()
    {
        foreach (Npc sister in mSisters.Where(s => s.Exists && !s.IsDead))
        {
            sister.Destroy();
        }
        mSisters.Clear();
    }
}
