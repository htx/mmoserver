using System.Numerics;

namespace Scripts.Quests.Laboratory;

/// <summary>
/// What is dangerous in the laboratory but doesn't live: two clouds of gas, a passage with loose cables, and what has come down from the ceiling. Somebody can
/// put an end to each of them, for all and for a time; how long, and how much it hurts, is our own choice.
/// </summary>
internal sealed class Hazards : Script
{
    /// <summary>The goggles that filter the gas (item_types).</summary>
    public const int Rebreather = 628;

    private const string Poisoned = "clienteffect/dot_apply_poison.cef", Sparks = "clienteffect/droid_effect_electric_floor.cef";
    private const int Hall = 3, SwitchRoom = 33, BehindTheSwitch = 36, Cages = 42, LastCave = 43, BeforeDebris = 29, BeforeBoulder = 37;
    // From here on the cables lie about, up to the next room.
    private const float Cables = -244;
    private static readonly TimeSpan mBreath = TimeSpan.FromSeconds(3), mReminder = TimeSpan.FromMinutes(1);

    private sealed record Cloud(Vector3 Center, float Radius, int Harm, params int[] Rooms)
    {
        public ForATime Off { get; } = new(TimeSpan.FromMinutes(10));
        public WorldObject? Seen { get; set; }

        public bool Holds(Player player) => Rooms.Any(r => player.Parent == TheLaboratory.Room(r)) && Vector3.Distance(player.Position, Center) < Radius;
    }

    private readonly Cloud mLeak = new(new(26, 5, -31), 8, 60, Hall), mLast = new(new(39, -34, -334), 7, 150, Cages, LastCave);
    private readonly ForATime mPowerOff = new(TimeSpan.FromMinutes(10)), mDebrisGone = new(TimeSpan.FromMinutes(10)), mBoulderGone = new(TimeSpan.FromMinutes(10));
    private readonly Dictionary<ulong, TimeSpan> mReminded = [];

    /// <summary>The two rooms behind what lies in the way.</summary>
    public IEnumerable<ClosedRoom> Blocked =>
    [
        Behind(SwitchRoom, new(-124, -34, -228), BeforeDebris, new(-119, -33.8f, -228), mDebrisGone),
        Behind(38, new(-136, -34, -344), BeforeBoulder, new(-136, -33.8f, -339), mBoulderGone)
    ];

    private static ClosedRoom Behind(int room, Vector3 at, int before, Vector3 back, ForATime gone) =>
        new(TheLaboratory.Room(room), TheLaboratory.Building, at, false, new Place(TheLaboratory.Room(before), back), "@container_name:newbie_tutorial_debris", _ => gone.IsOn(World.Time),
            [.. Enumerable.Range(room + 1, TheLaboratory.Rooms - 1 - room).Select(TheLaboratory.Room)]);

    protected override async Task Run()
    {
        Start(new Barrier(People.Debris, new Place(TheLaboratory.Room(BeforeDebris), new Vector3(-122, -33.8f, -228)) { Facing = MathF.PI / 2 }, mDebrisGone,
            () => TheLaboratory.Inside.Any(p => p.Parent == TheLaboratory.Room(SwitchRoom))));
        Start(new Barrier(People.Boulder, new Place(TheLaboratory.Room(BeforeBoulder), new Vector3(-136, -33.8f, -342)), mBoulderGone,
            () => TheLaboratory.Inside.Any(p => p.Parent == TheLaboratory.Room(38))));

        Switch("terminal_gas_valve", 2, new(28, 9.7f, -9.5f), 0, player => Off(player, mLeak.Off, "gas_off", "gas_already_off"));
        Switch("terminal_power_switch", SwitchRoom, new(-129.4f, -33.8f, -238.8f), 0, PowerOff);
        Switch("terminal_power_switch", BehindTheSwitch, new(-126, -34, -262), 0, PowerOff);
        Stabilizer();
        while (true)
        {
            await Delay(mBreath);
            Breathe(mLeak);
            Breathe(mLast);
            if (!mPowerOff.IsOn(World.Time))
            {
                foreach (Player player in TheLaboratory.Inside.Where(p => !p.IsDead && p.Parent == TheLaboratory.Room(SwitchRoom) && p.Position.Z < Cables))
                {
                    Shock(player, "shock");
                }
            }
        }
    }

    public static void Shock(Player player, string message)
    {
        player.Effect(Sparks, player);
        player.Tell(TheLaboratory.Text(message));
        player.Harm(150, 0, 0);
    }

    //=========================
    // gas
    //=========================

    private void Breathe(Cloud cloud)
    {
        if (cloud.Off.IsOn(World.Time))
        {
            cloud.Seen?.Destroy();
            cloud.Seen = null;
            return;
        }
        cloud.Seen ??= Put("object/tangible/dungeon/shared_poison_gas_cloud.iff", ("obj_n", "poison_gas_cloud"), new Place(TheLaboratory.Room(cloud.Rooms[0]), cloud.Center));
        foreach (Player player in TheLaboratory.Inside.Where(p => !p.IsDead && cloud.Holds(p)))
        {
            if (player.Wears(Rebreather))
            {
                if (World.Time >= mReminded.GetValueOrDefault(player.Id))
                {
                    mReminded[player.Id] = World.Time + mReminder;
                    player.Tell(TheLaboratory.Text("gasmask"));
                }
                continue;
            }
            player.Effect(Poisoned, player);
            player.Tell(TheLaboratory.Text("toxic_fumes"));
            player.Harm(cloud.Harm, 0, 0);
        }
    }

    // "The stabilizer mixes with the chemicals, removing the poison": it takes one of the ampules.
    private void Stabilizer()
    {
        bool busy = false;
        WorldObject stabilizer = Put("object/tangible/dungeon/shared_poison_stabilizer.iff", ("obj_n", "poison_stabilizer"), new Place(TheLaboratory.Room(Cages), new Vector3(36, -34, -341)));
        OnUse(stabilizer, player => _ = Pour(player));

        async Task Pour(Player player)
        {
            if (busy)
            {
                return;
            }
            busy = true;
            try
            {
                Item? ampule = (await Carried.Find(player, Things.Ampule)).FirstOrDefault();
                if (!TheLaboratory.IsAt(player, stabilizer))
                {
                    player.Tell("@system_msg:out_of_range");
                }
                else if (mLast.Off.IsOn(World.Time))
                {
                    player.Tell(TheLaboratory.Text("clean"));
                }
                else if (ampule == null)
                {
                    player.Tell(TheLaboratory.Text("wrong_chem"));
                }
                else
                {
                    ampule.Vanish();
                    mLast.Off.Begin(World.Time);
                    player.Tell(TheLaboratory.Text("stabilizer"));
                }
            }
            finally
            {
                busy = false;
            }
        }
    }

    //=========================
    // switches
    //=========================

    private void Switch(string name, int room, Vector3 at, float facing, Action<Player> used)
    {
        WorldObject terminal = Put("object/tangible/dungeon/shared_wall_terminal_s1.iff", ("terminal_name", name), new Place(TheLaboratory.Room(room), at) { Facing = facing });
        OnUse(terminal, player =>
        {
            if (TheLaboratory.IsAt(player, terminal))
            {
                used(player);
            }
            else
            {
                player.Tell("@system_msg:out_of_range");
            }
        });
    }

    private void PowerOff(Player player) => Off(player, mPowerOff, "power_off", "power_already_off");

    private static void Off(Player player, ForATime one, string message, string already) => player.Tell(TheLaboratory.Text(one.Begin(World.Time) ? message : already));
}
