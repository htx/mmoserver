using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>
/// Japer Witter's trouble: the battery of the drill, with which Haldo has run away; the dirt on it; and the water that cools the drill. He pays with a crate of
/// the mineral of which Mandalorian armor is made, and has another one every three days.
/// </summary>
internal sealed class Foreman : Script
{
    // Steps of the quest.
    public const int Search = 1, Dirty = 2, Cleaned = 3, Water = 4, Paid = 5;
    // "return with the cure to Haldo within 1 hour"; for the water the guides know no time: ours.
    private static readonly TimeSpan mCure = TimeSpan.FromHours(1), mPumps = TimeSpan.FromMinutes(45), mTripsAgain = TimeSpan.FromMinutes(5);
    private const int Pumps = 26;

    private readonly Dictionary<ulong, TimeSpan> mCureUntil = [], mWaterUntil = [];
    private readonly Valves mValves = new();

    protected override async Task Run()
    {
        Converse(Talks.Foreman, new Witter(this));
        Converse(Talks.MedicalDroid, new Medic(this));
        Converse(Talks.Treadwell, new Cleaner());
        await Spawn(People.Foreman, new Place(TheBunker.Room(41), new Vector3(28.5f, -61.6f, -297.4f)) { Calm = true, Name = "Japer Witter", Facing = -MathF.PI / 2 });
        await Spawn(People.MedicalDroid, new Place(TheBunker.Room(15), new Vector3(-84, -20, -119)) { Calm = true, Name = "G12-4J" });
        if (await Spawn(People.Treadwell, new Place(TheBunker.Room(14), new Vector3(-116, -20, -95)) { Calm = true, Name = "WED15-I643", Facing = MathF.PI / 2 }) is { } treadwell)
        {
            OnPut(treadwell, (player, what) => _ = Clean(player, what.Type == Things.Battery));
        }
        Start(new Haldo(this));

        mValves.Trip(Random.Shared);
        for (int i = 0; i < Valves.Number; i++)
        {
            int valve = i;
            WorldObject terminal = Put("object/tangible/terminal/shared_terminal_water_pressure.iff", ("terminal_name", "terminal_water_pressure"), new Place(TheBunker.Room(Pumps), new Vector3(52, -34, -69 - (4 * i))));
            OnUse(terminal, player => Turn(player, terminal, valve));
        }
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(5));
            foreach (ulong player in mWaterUntil.Where(w => World.Time > w.Value).Select(w => w.Key).ToArray())
            {
                mWaterUntil.Remove(player);
                if (TheBunker.Foreman.StepOf(new Player(player)) == Water)
                {
                    new Player(player).Tell(TheBunker.Text("water_pressure_failed"));
                }
            }
            foreach (ulong player in mCureUntil.Where(w => World.Time > w.Value).Select(w => w.Key).ToArray())
            {
                mCureUntil.Remove(player);
                await Spoilt(new Player(player));
            }
        }
    }

    // Too late: he has to get another one.
    private static async Task Spoilt(Player player)
    {
        if (player.IsReady && (await Carried.Find(player, Things.Medicine)).FirstOrDefault() is { } medicine)
        {
            medicine.Vanish();
            player.Tell(TheBunker.Text("haldo_failed"));
        }
    }

    private static bool Has(Player player, int thing) => player.Has(TheBunker.Family, thing);

    //=========================
    // the water
    //=========================

    private bool MayTurn(Player player) => TheBunker.Party(player).Any(p => TheBunker.Foreman.StepOf(p) == Water && mWaterUntil.ContainsKey(p.Id));

    private void Turn(Player player, WorldObject terminal, int valve)
    {
        if (!TheBunker.IsAt(player, terminal))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (!MayTurn(player))
        {
            player.Tell(TheBunker.Text("access_denied"));
            return;
        }
        mValves.Turn(valve);
        player.Tell(TheBunker.Text(mValves.IsOn(valve) ? "valve_on" : "valve_off"));
        if (mValves.AreAllOn)
        {
            _ = Flows();
        }
    }

    private async Task Flows()
    {
        foreach (Player player in TheBunker.Inside.ToArray())
        {
            player.Tell(TheBunker.Text("restored_pressure"));
            if (TheBunker.Foreman.StepOf(player) == Water && mWaterUntil.Remove(player.Id))
            {
                await TheBunker.Foreman.Advance(player, Paid);
            }
        }
        await Delay(mTripsAgain);
        mValves.Trip(Random.Shared);
    }

    //=========================
    // the battery
    //=========================

    // The droid in the workshop: a dirty battery for a clean one.
    private static async Task Clean(Player player, bool wanted)
    {
        if (!wanted || (await Carried.Find(player, Things.Battery)).FirstOrDefault() is not { } battery)
        {
            player.Tell(TheBunker.Text("need_battery"));
        }
        else if (await player.Receive(TheBunker.Family, Things.CleanBattery) != null)
        {
            battery.Vanish();
            player.Tell(TheBunker.Text("battery_cleaned"));
        }
    }

    private sealed class Cleaner : IConversation
    {
        private const int Wash = 311;

        public int Greeting(Player player, Npc npc)
        {
            if (TheBunker.Foreman.StepOf(player) == 0)
            {
                player.Tell(TheBunker.Text("not_authorized"));
                return 0;
            }
            return 1;
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer == Wash)
            {
                _ = Clean(player, true);
            }
            return page;
        }
    }

    private sealed class Medic(Foreman foreman) : IConversation
    {
        private const int Medicine = 310;
        private readonly HashSet<ulong> mBusy = [];

        public int Greeting(Player player, Npc npc) => 1;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (answer != Medicine)
            {
                return page;
            }
            if (Has(player, Things.Medicine) || !mBusy.Add(player.Id))
            {
                return 3;
            }
            if (!player.HasRoomFor(1))
            {
                mBusy.Remove(player.Id);
                return 4;
            }
            _ = Issue(player);
            return page;
        }

        private async Task Issue(Player player)
        {
            await player.Receive(TheBunker.Family, Things.Medicine);
            foreman.mCureUntil[player.Id] = World.Time + mCure;
            mBusy.Remove(player.Id);
        }
    }

    private sealed class Witter(Foreman foreman) : IConversation
    {
        private const int Accept = 301, ToClean = 302, Battery = 303, Pumps = 304, Reward = 305, More = 306;
        private readonly HashSet<ulong> mKnown = [], mBusy = [];

        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player))
            {
                return 0;
            }
            if (TheBunker.Foreman.Of(player) is { TimesDone: > 0 })
            {
                return !TheBunker.Alum.CanStart(player) ? 83 : player.HasRoomFor(1) ? 80 : 82;
            }
            return TheBunker.Foreman.StepOf(player) switch
            {
                0 => mKnown.Add(player.Id) ? 1 : 16,
                Search when Has(player, Things.CleanBattery) => 50,
                Search when Has(player, Things.Battery) => foreman.mTakenOffHim.Contains(player.Id) ? 31 : 30,
                Search => 20,
                Dirty => Has(player, Things.CleanBattery) ? 50 : 40,
                Cleaned => 59,
                Water => foreman.mWaterUntil.ContainsKey(player.Id) ? 60 : 59,
                _ => player.HasRoomFor(1) ? 70 : 74
            };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (!mBusy.Add(player.Id))
            {
                return 0;
            }
            _ = Do(player, answer);
            return page;
        }

        private async Task Do(Player player, int answer)
        {
            try
            {
                int step = TheBunker.Foreman.StepOf(player);
                switch (answer)
                {
                    case Accept when step == 0:
                        await TheBunker.Foreman.Start(player);
                        break;
                    case ToClean when step == Search:
                        await TheBunker.Foreman.Advance(player, Dirty);
                        break;
                    case Battery when step is Search or Dirty && Has(player, Things.CleanBattery):
                        if (await TheBunker.Foreman.Advance(player, Cleaned))
                        {
                            await Carried.TakeOne(player, Things.CleanBattery);
                        }
                        break;
                    case Pumps when step is Cleaned or Water:
                        if (step == Water || await TheBunker.Foreman.Advance(player, Water))
                        {
                            foreman.mWaterUntil[player.Id] = World.Time + mPumps;
                        }
                        break;
                    case Reward when step == Paid && player.HasRoomFor(1):
                        // the next one is three days off
                        if (await TheBunker.Foreman.Finish(player) && await TheBunker.Alum.Start(player))
                        {
                            await TheBunker.Alum.Fail(player, TimeSpan.FromDays(3));
                        }
                        break;
                    case More when player.HasRoomFor(1) && await TheBunker.Alum.Start(player):
                        await TheBunker.Alum.Finish(player);
                        break;
                }
            }
            finally
            {
                mBusy.Remove(player.Id);
            }
        }
    }

    // Whose battery comes from Haldo's corpse: only the foreman's first words depend on it.
    private readonly HashSet<ulong> mTakenOffHim = [];

    //=========================
    // Haldo
    //=========================

    /// <summary>
    /// He wanders about the mines, out of his mind. A blow brings him back to it for a while: then one can speak to him, and cure him. If he is killed the
    /// battery is on his corpse.
    /// </summary>
    private sealed class Haldo(Foreman foreman) : Script, IConversation
    {
        private const int Rage = 307, Promise = 308, Cure = 309;
        private static readonly (int Room, Vector3 At)[] mPlaces = [(48, new(-45, -59.9f, -140)), (50, new(-148, -60.4f, -200)), (55, new(-178, -60.1f, -148))];
        // How long he keeps his mind, and how long he stays after the medicine: ours.
        private static readonly TimeSpan mClear = TimeSpan.FromMinutes(15), mRests = TimeSpan.FromMinutes(3), mBack = TimeSpan.FromMinutes(4);

        private readonly HashSet<ulong> mPromised = [], mBusy = [];
        private Npc? mHe;
        private TimeSpan mSaneUntil;
        private bool mSane, mCured;

        protected override async Task Run()
        {
            Converse(Talks.Haldo, this);
            while (true)
            {
                (int room, Vector3 at) = mPlaces[Random.Shared.Next(mPlaces.Length)];
                mSane = mCured = false;
                mHe = await Spawn(People.Haldo, new Place(TheBunker.Room(room), at) { Name = "Haldo" });
                if (mHe is { } he)
                {
                    he.CanBeHit();
                    OnTake(he.Carry(Things.Battery), TakeOff);
                    OnPut(he, (player, what) =>
                    {
                        if (what.Type == Things.Medicine && mSane && !mCured && Searches(player) && mBusy.Add(player.Id))
                        {
                            _ = Heal(player);
                        }
                    });
                    while (he is { IsDead: false, Exists: true } && !(mCured && World.Time > mSaneUntil))
                    {
                        await WaitEvent("creature_died", he.Id, TimeSpan.FromSeconds(1));
                        Look(he);
                    }
                    if (!he.IsDead)
                    {
                        he.Destroy();
                    }
                }
                await Delay(mBack);
            }
        }

        private void Look(Npc he)
        {
            if (!mSane && he.InCombat && !he.IsDead)
            {
                Player who = new(he.Target);
                mSane = true;
                mSaneUntil = World.Time + mClear;
                he.BeCalm();
                he.Say(TheBunker.Text("help_me"), who.IsReady ? who : null);
            }
            else if (mSane && !mCured && World.Time > mSaneUntil)
            {
                mSane = false;
                he.BeCalm(false);
            }
        }

        private static bool Searches(Player player) => TheBunker.Foreman.StepOf(player) == Search && !Has(player, Things.Battery) && !Has(player, Things.CleanBattery);

        private bool TakeOff(Player player)
        {
            if (!Searches(player))
            {
                player.Tell("@error_message:cmd_bad_target");
                return false;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
                return false;
            }
            foreman.mTakenOffHim.Add(player.Id);
            player.Give(TheBunker.Family, Things.Battery);
            player.Tell(TheBunker.Text("recovered_battery"));
            return true;
        }

        public int Greeting(Player player, Npc npc) => !mSane || !QuestBook.IsReady(player) ? 0 : mCured ? 6 : !Searches(player) ? 8 : mPromised.Contains(player.Id) || Has(player, Things.Medicine) ? 5 : 1;

        public bool Offers(Player player, Npc npc, int answer) => answer != Cure || Has(player, Things.Medicine);

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Promise:
                    mPromised.Add(player.Id);
                    break;
                case Rage:
                    mSane = false;
                    npc.BeCalm(false);
                    npc.Attack(player);
                    break;
                case Cure:
                    if (!Has(player, Things.Medicine) || mCured || !mBusy.Add(player.Id))
                    {
                        return 7;
                    }
                    _ = Heal(player);
                    break;
            }
            return page;
        }

        private async Task Heal(Player player)
        {
            try
            {
                // the battery takes the medicine's place
                if (await player.Receive(TheBunker.Family, Things.Battery) == null)
                {
                    return;
                }
                await Carried.TakeOne(player, Things.Medicine);
                foreman.mCureUntil.Remove(player.Id);
                foreman.mTakenOffHim.Remove(player.Id);
                mPromised.Remove(player.Id);
                mCured = true;
                mSaneUntil = World.Time + mRests;
            }
            finally
            {
                mBusy.Remove(player.Id);
            }
        }
    }
}
