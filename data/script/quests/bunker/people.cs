using System.Numerics;

namespace Scripts.Quests.Bunker;

/// <summary>Those in the bunker who don't fight, and what lies about there: the scientist who knows the armor, whom the Rebels miss, the tame droids; the coal bins.</summary>
internal sealed class Inmates : Script
{
    // A droid comes at once, but not one for each hand; what is in a bin it has for each player: ours.
    private readonly Searches mFinds = new(TimeSpan.FromMinutes(30));
    private readonly Dictionary<ulong, ForATime> mGuards = [];
    private const double Lucky = 0.1;

    protected override async Task Run()
    {
        Converse(Talks.Scientist, new Plain());
        Converse(Talks.Prisoner, new Prisoner());
        await Spawn(People.Scientist, new Place(TheBunker.Room(18), new Vector3(20, -20, -66)) { Calm = true, Facing = -MathF.PI / 2 });
        await Spawn(People.Prisoner, new Place(TheBunker.Room(35), new Vector3(114, -64, -95)) { Calm = true, Facing = MathF.PI });
        // "they're completely harmless and really quite lovable"
        foreach ((float x, float z) in new[] { (-100f, -40f), (-104f, -36f), (-97f, -35f) })
        {
            await Spawn(People.TameDroid, new Place(TheBunker.Room(9), new Vector3(x, -22, z)) { Calm = true });
        }
        foreach ((float x, float z) in new[] { (25f, -299f), (22f, -296f) })
        {
            await Spawn(People.Miner, new Place(TheBunker.Room(41), new Vector3(x, -61.6f, z)) { Calm = true });
        }
        Bin("object/tangible/container/loot/shared_placable_loot_crate.iff", ("container_name", "placable_loot_crate"), 7, new(-78, -20, 5), new(-74, -20, 0));
        foreach ((int room, Vector3 at, Vector3 guard) in new[] { (23, new Vector3(-4, -32, -98), new Vector3(3, -32, -94)), (21, new Vector3(8, -32, -28), new Vector3(3, -32, -36)), (38, new Vector3(-30, -60, -190), new Vector3(-24, -60, -184)) })
        {
            Bin("object/tangible/dungeon/shared_coal_bin_container.iff", ("obj_n", "coal_bin"), room, at, guard);
        }
    }

    private void Bin(string template, (string, string) name, int room, Vector3 at, Vector3 guard)
    {
        WorldObject bin = Put(template, name, new Place(TheBunker.Room(room), at), "@ui_radial:item_open");
        mGuards[bin.Id] = new ForATime(TimeSpan.FromMinutes(4));
        OnUse(bin, player => _ = Touch(player, bin, new Place(TheBunker.Room(room), guard)));
    }

    // "just touching it will spawn a super battle droid. But you may be lucky and loot a jetpack component"
    private async Task Touch(Player player, WorldObject bin, Place guard)
    {
        if (!TheBunker.IsAt(player, bin))
        {
            player.Tell("@system_msg:out_of_range");
            return;
        }
        if (mFinds.Begin(player.Id, bin.Id, World.Time) && Random.Shared.NextDouble() < Lucky && player.HasRoomFor(1))
        {
            int[] parts = [Things.DuctedFan, Things.DispersionUnit, Things.InjectorTank];
            int part = parts[Random.Shared.Next(parts.Length)];
            if (await player.Receive(TheBunker.Family, part) != null)
            {
                player.Tell(new Message("space/space_loot", "looted_item_you") { OtherKey = ("item_n", part == Things.DuctedFan ? "jetpack_ducted_fan" : part == Things.DispersionUnit ? "jetpack_fuel_dispersion_unit" : "jetpack_injector_tank") });
            }
        }
        else
        {
            player.Tell("@dungeon/geonosian_madbio:trash_empty");
        }
        if (mGuards[bin.Id].Begin(World.Time) && await Spawn(People.SuperBattleDroid, guard) is { } droid)
        {
            droid.Attack(player);
            await Delay(TimeSpan.FromMinutes(4));
            if (droid.Exists && !droid.IsDead && !droid.InCombat)
            {
                droid.Destroy();
            }
        }
    }

    private sealed class Plain : IConversation
    {
        public int Greeting(Player player, Npc npc) => 1;
    }

    /// <summary>For the Rebels' errand. He finds his way out by himself.</summary>
    private sealed class Prisoner : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player))
            {
                return 0;
            }
            switch (TheBunker.Rescue.StepOf(player))
            {
                case 1 when !player.HasRoomFor(1):
                    player.Tell("@error_message:inv_full");
                    return 0;
                case 1:
                    _ = TheBunker.Rescue.Advance(player, 2);                    // and pays for the first step: what he gives him
                    return 1;
                case 2:
                    return 3;
                default:
                    return 2;
            }
        }
    }
}

/// <summary>Who sends people to the bunker, on Tatooine: Boba Fett, without whose word the door stays shut; the Empire's commander in Bestine; the Rebels' man in Anchorhead.</summary>
internal sealed class Senders : Script
{
    private const ulong Commander = 47513075873;
    private const string JabbasBadge = "bdg_thm_park_jabba_badge";
    private static readonly Vector2 mAnchorhead = new(74, -5346);

    protected override async Task Run()
    {
        Converse(Talks.BobaFett, new BobaFett());
        Errand blood = new("imperial", TheBunker.Blood, player => player.Has(TheBunker.Family, Things.BloodVial), player => Carried.TakeOne(player, Things.BloodVial));
        Converse(Talks.ImperialHerald, blood);
        OnPut(new WorldObject(Commander), (player, what) =>
        {
            if (what.Type == Things.BloodVial && TheBunker.Blood.StepOf(player) > 0)
            {
                blood.Bring(player);
            }
        });
        Converse(Talks.RebelHerald, new Errand("rebel", TheBunker.Rescue, player => TheBunker.Rescue.StepOf(player) == 2, _ => Task.CompletedTask));
        await Delay(TimeSpan.FromSeconds(5));
        await Spawn(People.RebelHerald, new Place(0, new Vector3(mAnchorhead.X, World.GroundHeight(mAnchorhead.X, mAnchorhead.Y), mAnchorhead.Y)) { Calm = true, Facing = MathF.PI });
    }

    /// <summary>
    /// He speaks to those who have done all that Jabba wanted ("Another of Jabba's little toys"; Gair's guide), and from then on the bunker's first door opens for them.
    /// </summary>
    private sealed class BobaFett : IConversation
    {
        public int Greeting(Player player, Npc npc)
        {
            if (!QuestBook.IsReady(player))
            {
                return 0;
            }
            if (TheBunker.Leave.Of(player) is { TimesDone: > 0 })
            {
                return 20;
            }
            if (!player.HasBadge(JabbasBadge))
            {
                return 30;
            }
            _ = Allow(player);
            return 1;
        }

        private static async Task Allow(Player player)
        {
            if (TheBunker.Leave.StepOf(player) == 1 || await TheBunker.Leave.Start(player))
            {
                await TheBunker.Leave.Finish(player);
            }
        }
    }

    /// <summary>The two errands are alike: once for each, for those of his side.</summary>
    private sealed class Errand(string side, Quest quest, Func<Player, bool> isDone, Func<Player, Task> takes) : IConversation
    {
        private const int Take = 313, Deliver = 314, Quit = 315;

        public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0 : quest.StepOf(player) > 0 ? 10 : quest.Of(player) is { TimesDone: > 0 } ? 20 : player.Side == side ? 1 : 30;

        public bool Offers(Player player, Npc npc, int answer) => answer != Deliver || isDone(player);

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Take:
                    _ = quest.Start(player);
                    break;
                case Quit:
                    _ = quest.Abandon(player);
                    break;
                case Deliver:
                    if (!isDone(player))
                    {
                        return 12;
                    }
                    Bring(player);
                    break;
            }
            return page;
        }

        public void Bring(Player player) => _ = Finish(player);

        private async Task Finish(Player player)
        {
            if (await quest.Finish(player))
            {
                await takes(player);
            }
        }
    }
}
