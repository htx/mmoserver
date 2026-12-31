using System.Numerics;

namespace Scripts.Jedi;

/// <summary>
/// Captain Sarguillo's commanders (melee accuracy). Two dozen bases stand about Dathomir, each with a letter and behind a shield; around them the Shadows carry disks with the frequency of one or the way
/// to one. The captain makes a remote control of the first and a waypoint of the second. Whoever takes a shield down has to kill five of the thugs that come; then their commander is there. Whoever captures him has less
/// than an hour to bring him to the Village, and others will try to free him. Two who share that both have done it.
/// </summary>
internal sealed class Commanders : Script, IConversation
{
    private const string Waypoint = "Sith Shadow base", Texts = Force.Bases;
    private const int Accept = 301, Codes = 302, Way = 303;
    private const int Prepares = 1, Fights = 2, Waits = 3, Brings = 4;
    private const float Sight = 300, Shield = 38, Reach = 75;
    private const int Thugs = 5;

    private static readonly Quest mQuest = new("fs_commander"), mTeam = new("fs_commander_team");
    private static readonly Vector3 mCaptain = new(5313, 78.5f, -4161);

    private readonly Dictionary<int, Base> mBases = [];

    protected override async Task Run()
    {
        Converse(Talks.Commanders, this);
        OnUse(Things.Remote, [$"@{Texts}:fs_cs_remote_use"], (player, remote) => UseRemote(player, remote));
        On("village_phase", _ =>
        {
            foreach (Base old in mBases.Values)
            {
                End(old);
            }
            mBases.Clear();
        });
        // Whoever comes back without his prisoner begins again.
        On("quests_loaded", e => { if (mQuest.StepOf(new Player(e.Subject)) > Prepares && !mBases.Values.Any(b => b.IsOf(new Player(e.Subject)))) { _ = Again(new Player(e.Subject), "quest_logout"); } });
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            if (Force.Phase != 3)
            {
                continue;
            }
            for (int i = 0; i < Bases.Places.Length; i++)
            {
                Vector3 at = new(Bases.Places[i].X, 0, Bases.Places[i].Y);
                bool near = World.Players.Any(p => Work.IsNear(p, at, Sight));
                if (near && !mBases.ContainsKey(i))
                {
                    Base camp = mBases[i] = new Base(at with { Y = World.GroundHeight(at.X, at.Z) }, Bases.LetterAt(i, Force.Number));
                    Start(camp);
                }
                else if (mBases.TryGetValue(i, out Base? old))
                {
                    old.Seen = near ? World.Time : old.Seen;
                    if (old.IsIdle && World.Time > old.Seen + TimeSpan.FromMinutes(3))
                    {
                        End(old);
                        mBases.Remove(i);
                    }
                }
            }
        }
    }

    internal const string Waiting = "The commander";

    internal static async Task Again(Player player, string why)
    {
        if (mQuest.StepOf(player) > Prepares)
        {
            player.Tell(Force.Say(Texts, why));
            player.RemoveWaypoint("Captain Sarguillo");
            player.RemoveWaypoint(Waiting);
            await mQuest.Advance(player, Prepares);
        }
    }

    private void UseRemote(Player player, Item remote)
    {
        if (mQuest.StepOf(player) == 0)
        {
            player.Tell(Force.Say(Texts, "shield_remote_cant_use"));
            return;
        }
        if (mBases.Values.Where(b => Work.IsNear(player, b.Place, Reach)).MinBy(b => Vector3.Distance(b.Place, player.WorldPosition)) is not { } camp)
        {
            player.Tell(Force.Say(Texts, "remote_nothing_happens"));
            return;
        }
        if (LetterOf(remote) != camp.Letter)
        {
            player.Tell(Force.Say(Texts, "shield_remote_wrong_camp"));
            player.Tell(Force.Say(Texts, $"name_rem_{LetterOf(remote)}"));
            return;
        }
        if (camp.Leader is { } first)
        {
            player.Tell(new Message(Texts, "remote_shield_down_by_player") { Target = first.Name });
            return;
        }
        if (mQuest.StepOf(player) == Prepares)
        {
            remote.Use();
            player.Tell(Force.Say(Texts, "remote_powering_down"));
            player.Tell(Force.Say(Texts, "remote_break"));
            camp.PowerDown(player);
        }
    }

    private static string LetterOf(Item disk) => int.TryParse(disk.Value("camp_letter"), out int letter) && letter >= 0 && letter < Bases.Letters.Length ? Bases.Letters[letter] : Bases.Letters[0];

    /// <summary>A base, while somebody is near it or on his way with its commander.</summary>
    private sealed class Base(Vector3 place, string letter) : Script
    {
        public Vector3 Place => place;
        public string Letter => letter;
        public Player? Leader { get; private set; }
        private Player? mGuard;                                     // who has the commander
        private Npc? mCommander;
        private Band? mPatrol, mThugs;
        private Band? mRescuers;
        private int mKilled;
        private bool mComing;
        private TimeSpan mDownUntil, mDies, mNextRescue, mFree;

        public TimeSpan Seen { get; set; } = World.Time;
        public bool IsIdle => Leader == null && mCommander == null;
        public bool IsOf(Player player) => player.Equals(Leader) || player.Equals(mGuard);

        protected override async Task Run()
        {
            Build("object/building/poi/shared_anywhere_fs_intro_camp.iff", place);
            WorldObject generator = Put("object/static/structure/general/shared_ins_shield_generator.iff", ("", ""), new Place(0, On(place, 10, 8)));
            _ = generator;
            for (int i = 0; i < 2; i++)
            {
                await Spawn(People.MouseDroid, new Place(0, On(place, 44 - 88 * i, 12)) { Calm = true, Name = $"{("aeiou".Contains(letter[0]) ? "an" : "a")} '{letter}' surveillance droid" });
            }
            Muster();
            On("creature_died", e =>
            {
                if (Leader is { } leader && e.Subject == leader.Id && mGuard == null)
                {
                    leader.Tell(Force.Say(Texts, "fs_cs_last_chance_sum"));
                    _ = Commanders.Again(leader, "fs_cs_last_chance_detail");
                    _ = Emerge();                                   // whoever is left may still take him
                }
                if (mGuard is { } guard && e.Subject == guard.Id)
                {
                    Release();
                }
                if (mCommander is { } commander && e.Subject == commander.Id)
                {
                    Over("commander_died_toxins");
                }
            });
            // too far away: he waits, and is found by the waypoint
            On("follower_lost", e => { if (e.Subject == mCommander?.Id) { mGuard?.AddWaypoint(Waiting, mCommander.WorldPosition); } });
            On("follower_found", e => { if (e.Subject == mCommander?.Id) { mGuard?.RemoveWaypoint(Waiting); } });
            On("player_incapacitated", e => { if (e.Subject == mGuard?.Id) { Release(); } });
            On("player_left_zone", e => { if (e.Subject == mGuard?.Id) { Release(); } });
            while (true)
            {
                await Delay(TimeSpan.FromSeconds(1));
                Guard();
                if (mPatrol is { IsCleared: true } && Leader == null)
                {
                    Band old = mPatrol;
                    mPatrol = null;
                    _ = Later(old);
                }
                if (Leader != null && mCommander == null && World.Time > mDownUntil)
                {
                    Over("mission_time_failed");
                }
                if (mGuard is { } guard && mCommander is { } prisoner)
                {
                    Escort(guard, prisoner);
                }
                else if (mCommander != null && mFree != TimeSpan.Zero && World.Time > mFree)
                {
                    Over("fs_primary_escort_fail");
                }
            }
        }

        private static Vector3 On(Vector3 middle, float x, float z) => new(middle.X + x, World.GroundHeight(middle.X + x, middle.Z + z), middle.Z + z);

        // Eight or nine around it, one or two of them thugs; outlaws and pirates have the disks.
        private void Muster()
        {
            float angle = Random.Shared.NextSingle() * MathF.Tau, away = 130 + Random.Shared.NextSingle() * 90;
            Vector3 at = On(place, MathF.Sin(angle) * away, MathF.Cos(angle) * away);
            mPatrol = new Band(at, "", [new Troop(Shadows.StrongPirates, 4), new Troop(Shadows.StrongOutlaws, 3), new Troop(Shadows.StrongThugs, 1 + Random.Shared.Next(2))], 14)
            {
                Came = npc =>
                {
                    int what = Random.Shared.Next(10);
                    if (what < 5)
                    {
                        Disk(npc, what < 3);
                    }
                }
            };
            Start(mPatrol);
        }

        private async Task Later(Band old)
        {
            await Delay(TimeSpan.FromMinutes(5));
            End(old);
            if (mPatrol == null)
            {
                Muster();
            }
        }

        // Somebody's frequency, more often than not this base's; or the way to another.
        private void Disk(Npc npc, bool frequency)
        {
            int type = frequency ? Things.FrequencyDisk : Things.BaseDisk;
            string which = frequency && Random.Shared.Next(3) != 0 ? letter : Bases.LetterAt(Random.Shared.Next(Bases.Places.Length), Force.Number);
            Item disk = npc.Carry(type);
            bool taken = false;
            OnTake(disk, player =>
            {
                if (!player.HasRoomFor(1))
                {
                    player.Tell(Force.Say("error_message", "inv_full"));
                    return false;
                }
                if (!taken)
                {
                    taken = true;
                    _ = player.Receive(Force.Family, type, ("camp_letter", Array.IndexOf(Bases.Letters, which).ToString()));
                }
                return true;
            });
        }

        // "You are pushed back by an invisible force!"
        private void Guard()
        {
            if (Leader != null || mCommander != null)
            {
                return;
            }
            foreach (Player player in World.Players.Where(p => Work.IsNear(p, place, Shield)))
            {
                Vector3 out_ = (player.WorldPosition - place) with { Y = 0 };
                out_ = (out_.Length() < 1 ? Vector3.UnitX : Vector3.Normalize(out_)) * (Shield + 6);
                player.Move(0, On(place, out_.X, out_.Z));
                player.Tell(Force.Say(Texts, "expel_shield"));
            }
        }

        public void PowerDown(Player player)
        {
            Leader = player;
            mKilled = 0;
            mDownUntil = World.Time + Force.Time("shield_seconds", 3600);
            _ = mQuest.Advance(player, Fights);
            player.Tell(Force.Say(Texts, "fs_cs_step_intro_complete"));
            Reinforce();
        }

        private void Reinforce()
        {
            if (mThugs is { } old)
            {
                End(old);
            }
            mThugs = new Band(On(place, 30, 30), "", [new Troop(Shadows.StrongThugs, Thugs)], 12)
            {
                Came = npc => npc.Shout($"@{Texts}:camp_defender_{Random.Shared.Next(10) + 1}"),
                Died = (_, _) =>
                {
                    if (++mKilled >= Thugs && mCommander == null)
                    {
                        _ = Emerge();
                    }
                }
            };
            Start(mThugs);
        }

        // "The base commander has emerged inside of the camp and may be captured."
        private async Task Emerge()
        {
            if (mCommander != null || mComing || Leader is not { } leader)
            {
                return;
            }
            mComing = true;
            if (await Spawn(People.Commander, new Place(0, On(place, 2, -2)) { Calm = true }) is { } commander)
            {
                mCommander = commander;
                mFree = World.Time + Force.Time("shield_seconds", 3600);
                commander.SetMenu($"@{Texts}:camp_commander_capture");
                On("object_used", e => { if (e.Number("menu_id") == Npc.OwnMenu) { Capture(new Player(e.Source)); } }, commander.Id);
                if (mQuest.StepOf(leader) == Fights)
                {
                    await mQuest.Advance(leader, Waits);
                }
                foreach (Player member in leader.Group)
                {
                    member.Tell(Force.Say(Texts, "groupmate_powered_down"));
                }
            }
            mComing = false;
        }

        private void Capture(Player player)
        {
            if (mCommander is not { } commander || Vector3.Distance(player.WorldPosition, commander.WorldPosition) > 12)
            {
                player.Tell(Force.Say(Texts, "commander_too_far"));
                return;
            }
            if (mGuard != null)
            {
                player.Tell(Force.Say(Texts, "commander_already_capd"));
                return;
            }
            bool together = Leader is { } leader && (leader.Equals(player) || leader.GroupId != 0 && leader.GroupId == player.GroupId);
            if (mQuest.StepOf(player) == 0 || !together)
            {
                player.Tell(Force.Say(Texts, "camp_commander_no_auth"));
                return;
            }
            bool again = mDies != TimeSpan.Zero;
            mGuard = player;
            mFree = TimeSpan.Zero;
            mDies = again ? mDies : World.Time + Force.Time("commander_seconds", 3600);
            mNextRescue = World.Time + TimeSpan.FromSeconds(60);
            commander.SetMenu("");
            commander.Follow(player);
            player.Tell(Force.Say(Texts, player.Equals(Leader) ? "fs_cs_capd_commander" : "fs_cs_capd_commander_via_group"));
            player.AddWaypoint("Captain Sarguillo", mCaptain, World.Planet);
            _ = mQuest.Advance(player, Brings);
            if (Leader is { } other && !other.Equals(player) && mQuest.StepOf(other) >= Fights)
            {
                other.Tell(Force.Say(Texts, "fs_cs_escort_commander_sec"));
                _ = mQuest.Advance(other, Brings);
            }
        }

        private void Escort(Player guard, Npc prisoner)
        {
            if (World.Time > mDies)
            {
                prisoner.Say($"@{Texts}:commander_pain3");
                prisoner.Kill();
                return;
            }
            if (Vector3.Distance(prisoner.WorldPosition with { Y = 0 }, mCaptain with { Y = 0 }) < 45 && Work.IsNear(guard, mCaptain, 60))
            {
                Arrive(guard, prisoner);
                return;
            }
            if (World.Time > mNextRescue && !guard.IsDead)
            {
                mNextRescue = World.Time + TimeSpan.FromSeconds(100 + Random.Shared.Next(80));
                prisoner.Say($"@{Texts}:commander_pain{(Random.Shared.Next(2) == 0 ? "" : "2")}");
                if (mRescuers is { } old)
                {
                    End(old);
                }
                float angle = Random.Shared.NextSingle() * MathF.Tau;
                Band rescuers = mRescuers = new Band(guard.WorldPosition + new Vector3(MathF.Sin(angle) * 55, 0, MathF.Cos(angle) * 55), "", [new Troop(Shadows.Pirates, 2 + Random.Shared.Next(2))], 5)
                {
                    Came = npc => { npc.Shout($"@{Texts}:rescue{Random.Shared.Next(10) + 1}"); npc.Attack(guard); }
                };
                Start(rescuers);
            }
        }

        // His guard is down or gone: somebody of the group has some minutes to take him again.
        private void Release()
        {
            if (mGuard is not { } guard || mCommander is not { } commander)
            {
                return;
            }
            guard.RemoveWaypoint(Waiting);
            mGuard = null;
            mFree = World.Time + TimeSpan.FromMinutes(5);
            commander.PartWays();
            commander.SetMenu($"@{Texts}:fs_cs_recapture");
            foreach (Player member in (Leader ?? guard).Group.Append(guard))
            {
                member.Tell(Force.Say(Texts, "commander_is_free"));
            }
            _ = Commanders.Again(guard, "fs_primary_escort_fail");
        }

        private void Arrive(Player guard, Npc prisoner)
        {
            guard.RemoveWaypoint(Waiting);
            mGuard = null;
            mCommander = null;
            prisoner.PartWays();
            bool together = Leader is { } leader && !leader.Equals(guard) && mQuest.StepOf(leader) >= Waits;
            _ = Reward(guard, together);
            if (together)
            {
                _ = Reward(Leader!, true);
            }
            _ = Vanish(prisoner);
            Reset();
        }

        private async Task Vanish(Npc prisoner)
        {
            prisoner.WalkTo(new Place(0, mCaptain));
            await Delay(TimeSpan.FromSeconds(10));
            prisoner.Destroy();
        }

        private static async Task Reward(Player player, bool together)
        {
            // Another colour each time the phase comes, the same for all (players, December 2004): nineteen of them.
            Reward[] colors = [.. mQuest.Rewards(Brings).Where(r => r.Chosen)];
            if (colors.Length == 0 || !await mQuest.Finish(player, colors[(int)(Force.Number / 4) % colors.Length]))
            {
                return;
            }
            player.RemoveWaypoint("Captain Sarguillo");
            player.Tell(Force.Say(Texts, "quest_complete"));
            if (together && await mTeam.Start(player) && await mTeam.Finish(player))
            {
                player.Tell(Force.Say(Texts, "teamwork_bonus"));
            }
        }

        private void Over(string why)
        {
            foreach (Player player in new[] { Leader, mGuard }.OfType<Player>().Distinct())
            {
                player.RemoveWaypoint(Waiting);
                _ = Commanders.Again(player, why);
            }
            mCommander?.Destroy();
            mCommander = null;
            mGuard = null;
            Reset();
        }

        private void Reset()
        {
            Leader = null;
            mDies = mFree = TimeSpan.Zero;
            foreach (Band band in new[] { mThugs, mRescuers }.OfType<Band>())
            {
                End(band);
            }
            mThugs = mRescuers = null;
        }
    }

    //=========================
    // the captain
    //=========================

    public int Greeting(Player player, Npc npc)
    {
        if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
        {
            return 17;
        }
        return mQuest.StepOf(player) > 0 ? 10 : Force.IsDone(player, mQuest.Name) ? 15 : Work.IsBusy(player) ? 16 : 1;
    }

    public bool Offers(Player player, Npc npc, int answer) => answer switch
    {
        Codes => player.Has(Force.Family, Things.FrequencyDisk),
        Way => player.Has(Force.Family, Things.BaseDisk),
        _ => true
    };

    public int Answered(Player player, Npc npc, int answer, int page)
    {
        switch (answer)
        {
            case Accept when Work.IsFree(player, mQuest.Name):
                _ = Take(player);
                return page;
            case Codes:
                _ = Remote(player);
                return page;
            case Way:
                _ = Decrypt(player);
                return page;
            default:
                return page;
        }
    }

    private static async Task Take(Player player)
    {
        if (await Work.Take(player, mQuest.Name))
        {
            player.Tell(Force.Say(Texts, "fs_cs_accepted"));
        }
    }

    private static async Task Remote(Player player)
    {
        if (await Force.Find(player, Things.FrequencyDisk) is not [var disk, ..])
        {
            player.Tell(Force.Say(Texts, "fs_remote_dont_have"));
            return;
        }
        string letter = LetterOf(disk);
        disk.Vanish();
        await player.Receive(Force.Family, Things.Remote, ("camp_letter", Array.IndexOf(Bases.Letters, letter).ToString()));
        player.Tell(Force.Say(Texts, $"name_rem_{letter}"));
    }

    private static async Task Decrypt(Player player)
    {
        if (await Force.Find(player, Things.BaseDisk) is not [var disk, ..])
        {
            player.Tell(Force.Say(Texts, "fs_remote_dont_have"));
            return;
        }
        string letter = LetterOf(disk);
        disk.Vanish();
        if (Bases.PlaceOf(letter, Force.Number) is >= 0 and var place)
        {
            player.AddWaypoint($"{Waypoint} '{letter}'", new Vector3(Bases.Places[place].X, 0, Bases.Places[place].Y), World.Planet);
        }
    }
}
