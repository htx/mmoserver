using System.Numerics;

namespace Scripts.Jedi;

/// <summary>What the Village asks for on other planets: resources to be found, crates out of wrecks on Endor, the core of a fallen satellite.</summary>
internal sealed class Errands : Script
{
    private static readonly Quest mCrates = new("fs_supplies"), mCore = new("fs_core");

    //=========================
    // resources
    //=========================

    // What a kind of resource has in its name, in the order they are asked for (the client's journal).
    private static readonly string[] mWall = ["Aluminum", "Gemstone", "Energy", "Ore", "Copper", "Steel", "Iron", "Gas"], mShield = ["Iron", "Gas", "Energy", "Aluminum", "Ore", "Gemstone", "Steel", "Copper"];
    private const double Dense = 0.5;

    // "Simply survey for the required resource type at a specific spot where the concentration is greater than or equal": where he stands.
    private static async Task Surveyed(Player player, string kind, double here)
    {
        foreach ((string name, string[] wants) in new[] { ("fs_survey", mWall), ("fs_survey_2", mShield) })
        {
            Quest quest = new(name);
            int step = quest.StepOf(player);
            if (step == 0 || here < Dense || !kind.Contains(wants[step - 1], StringComparison.OrdinalIgnoreCase))
            {
                continue;
            }
            if (step < wants.Length ? await quest.Advance(player, step + 1) : await quest.Finish(player))
            {
                player.Tell(step < wants.Length ? Force.Say("quest/force_sensitive/fs_survey", $"type_{(name == "fs_survey" ? "one" : "three")}_{(name == "fs_survey" ? step + 1 : Other(wants[step]))}") : Force.Say("quest/force_sensitive/fs_survey", "thanks"));
            }
        }
    }

    // The client's lines for the third phase are in another order than its journal: "Your next task is to find a deposit of ..." by what it is.
    private static int Other(string wants) => wants switch { "Iron" => 7, "Gas" => 8, "Energy" => 3, "Aluminum" => 1, "Ore" => 4, "Gemstone" => 2, "Steel" => 6, _ => 5 };

    //=========================
    // crates
    //=========================

    private const string Texts = "quest/force_sensitive/fs_reflex", Beacon = "Emergency beacon";
    public const ulong Sent = 5;
    private const ulong Failed = 1, Found = 2;
    private const uint Endor = 3;
    private static readonly Vector3 mWhip = new(5283, 78.5f, -4226);
    private readonly Dictionary<ulong, Band> mWrecks = [];

    public static void SendForCrate(Player player)
    {
        mCrates.CountOnce(player, Sent);
        player.AddWaypoint(Beacon, new Vector3(-950, 0, 1553), "endor");        // the outpost: once he is there it says more
    }

    public static async Task TakeCrates(Player player)
    {
        if (await Work.Take(player, mCrates.Name))
        {
            SendForCrate(player);
        }
    }

    public static async Task AnotherBeacon(Player player)
    {
        if (await mCrates.Advance(player, mCrates.StepOf(player)))
        {
            SendForCrate(player);
        }
    }

    private static int PartOf(int step) => (step - 1) % 3;

    private async Task LookForCrate(Player player)
    {
        int step = mCrates.StepOf(player);
        if (step == 0)
        {
            return;
        }
        QuestProgress on = mCrates.Of(player)!;
        if (World.PlanetId == Endor && PartOf(step) == 0 && on.Counted(Sent) > 0)
        {
            if (Spot.Of(mCrates, player) is not { } place)
            {
                if (player.Parent == 0 && World.ClearGround(player.WorldPosition, 2500, 3072, true) is { } wreck)
                {
                    Spot.Keep(mCrates, player, wreck);
                    player.AddWaypoint(Beacon, wreck, "endor");
                }
                return;
            }
            if (!mWrecks.ContainsKey(player.Id) && Work.IsNear(player, place, 60))
            {
                if (mCrates.CountOnce(player, Found))
                {
                    player.Tell(Force.Say(Texts, "msg_phase_02_find_theater_waypoint"));
                }
                Vector3 at = World.ClearGround(place, 60, 200, true) ?? place;
                Band band = new(at, "", [new Troop(Shadows.Pirates, 5), new Troop(Shadows.Outlaws, 2)], 18);
                mWrecks[player.Id] = band;
                Start(band);
                mShips[player.Id] = Put("object/static/structure/general/shared_transport_debris_01.iff", ("", ""), new Place(0, at));
            }
            else if (mWrecks.TryGetValue(player.Id, out Band? band) && Work.IsNear(player, band.Place, 14))
            {
                if (await mCrates.Advance(player, step + 2))
                {
                    await player.Receive(Force.Family, Things.SupplyCrate);
                    player.RemoveWaypoint(Beacon);
                    player.AddWaypoint("Whip", mWhip, "dathomir");
                    player.Tell(Force.Say(Texts, "msg_phase_02_got_crate"));
                }
            }
        }
        else if (World.PlanetId == 2 && PartOf(step) == 2 && Work.IsNear(player, mWhip, 24))
        {
            int brought = (step - 1) / 3 + 1;
            await Force.Take(player, Things.SupplyCrate);
            player.RemoveWaypoint("Whip");
            if (brought < 5 ? await mCrates.Advance(player, step + 1) : await mCrates.Finish(player))
            {
                player.Tell(brought < 5 ? new Message(Texts, "msg_phase_02_quest_continue") { Number = 5 - brought } : new Message(Texts, "msg_phase_02_quest_finished"));
            }
        }
        if (mWrecks.TryGetValue(player.Id, out Band? old) && !old.IsFighting && Vector3.Distance(player.WorldPosition, old.Place) > 300)
        {
            LeaveWreck(player.Id);
        }
    }

    private readonly Dictionary<ulong, WorldObject> mShips = [];

    private void LeaveWreck(ulong player)
    {
        if (mWrecks.Remove(player, out Band? band))
        {
            End(band);
        }
        if (mShips.Remove(player, out WorldObject? ship))
        {
            ship.Destroy();
        }
    }

    // "You have been incapacitated. The crate of supplies you were carrying has been destroyed."
    private static async Task DropCrate(Player player)
    {
        if (mCrates.StepOf(player) is > 0 and var step && PartOf(step) == 2)
        {
            await Force.Take(player, Things.SupplyCrate);
            player.RemoveWaypoint("Whip");
            player.Tell(Force.Say(Texts, "msg_phase_02_quest_fail_incap"));
            if (await mCrates.Advance(player, step - 2))
            {
                mCrates.Count(player, Failed);
            }
        }
    }

    //=========================
    // the core of a satellite
    //=========================

    private const string Core = "quest/force_sensitive/fs_crafting";
    // The steps are the client's: the specialist, the kit, the rights, the core, its interface, back to the engineer, his thanks.
    private const int Specialist = 1, Kit = 2, Rights = 3, Satellite = 4, Interface = 5, Return = 6, Thanks = 7;
    private const int KitCosts = 530, RightsCost = 1100;
    private static readonly string[] mPlanets = ["corellia", "dantooine", "dathomir", "endor", "lok", "naboo", "rori", "talus", "tatooine", "yavin4"];
    // Where a specialist is: planet, room or 0, place. The guides name the towns only; the places are ours.
    private static readonly (uint Planet, string Town, Vector3 At)[] mSpecialists =
        [(0, "Coronet", new(-155, 28, -4715)), (5, "Keren", new(1985, 12, 2704)), (8, "Mos Entha", new(1275, 7, 3050))];

    private const ulong Planet = 7;
    private readonly Dictionary<ulong, WorldObject> mSatellites = [];

    private async Task Specialists()
    {
        Converse(Talks.Gadgets, new Gadgets());
        Converse(Talks.Engineer, new Engineer());
        foreach ((uint planet, _, Vector3 at) in mSpecialists.Where(s => s.Planet == World.PlanetId))
        {
            await Spawn(People.GadgetMan, new Place(0, at with { Y = World.GroundHeight(at.X, at.Z) }) { Calm = true, Facing = 1 });
        }
    }

    private void LookForCore(Player player)
    {
        int step = mCore.StepOf(player);
        player.AskTicketDroids(step == Rights ? $"@{Core}:tracking_data_menu_obtain_data" : "");
        if (step == Kit && player.Has(Force.Family, Things.TrackingDevice))
        {
            _ = mCore.Advance(player, Rights);
        }
        bool here = step == Satellite && Spot.Of(mCore, player) is { } place && Vector3.Distance(place, player.WorldPosition) < 150;
        if (here && !mSatellites.ContainsKey(player.Id))
        {
            Vector3 at = Spot.Of(mCore, player)!.Value;
            WorldObject satellite = mSatellites[player.Id] = Put("object/tangible/item/quest/force_sensitive/shared_fs_crafting4_downed_satellite.iff", ("quest_item_n", "fs_crafting4_downed_satellite"),
                new Place(0, at), $"@{Core}:crafting4_menu_retrieve_core");
            OnUse(satellite, user => { if (user.Equals(player) && Work.IsNear(player, at, 12)) { _ = TakeCore(player); } });
        }
        else if (!here && mSatellites.Remove(player.Id, out WorldObject? old))
        {
            old.Destroy();
        }
    }

    // What he had for it is gone, destroyed or given away: the client says where to get another. Only when it is missing twice, 20 seconds apart.
    private readonly Dictionary<ulong, (int Step, TimeSpan Next, bool Missed)> mLost = [];

    private async Task LookForLost(Player player)
    {
        int step = mCore.StepOf(player);
        int[] wanted = step switch { Kit => [Things.TrackingKit, Things.TrackingDevice], Rights or Satellite => [Things.TrackingDevice], Interface or Return => [Things.ComputerCore], _ => [] };
        if (!mLost.TryGetValue(player.Id, out var lost) || lost.Step != step)
        {
            mLost[player.Id] = (step, World.Time + TimeSpan.FromSeconds(20), false);
            return;
        }
        if (wanted.Length == 0 || World.Time < lost.Next)
        {
            return;
        }
        mLost[player.Id] = (step, World.Time + TimeSpan.FromSeconds(20), false);
        foreach (int thing in wanted)
        {
            if ((await Force.Find(player, thing)).Count > 0)
            {
                return;
            }
        }
        if (mCore.StepOf(player) != step)
        {
            return;
        }
        if (!lost.Missed)
        {
            mLost[player.Id] = (step, World.Time + TimeSpan.FromSeconds(20), true);
            return;
        }
        player.Tell(Force.Say(Core, step == Kit ? "crafting4_kit_destroyed" : step <= Satellite ? "crafting4_tracking_device_destroyed" : "crafting4_core_destroyed"));
        if (step <= Satellite)
        {
            player.RemoveWaypoint("Fallen satellite");
            await mCore.Advance(player, Specialist);
        }
        else if (await mCore.Advance(player, Rights))
        {
            await player.Receive(Force.Family, Things.TrackingDevice);
        }
    }

    // "For 1100 credits I can access the CSD": the ticket droid at any starport.
    private async Task BuyRights(Player player)
    {
        if (mCore.StepOf(player) != Rights)
        {
            return;
        }
        if (!player.Has(Force.Family, Things.TrackingDevice))
        {
            player.Tell(Force.Say(Core, "tracking_device_needs_data"));
            return;
        }
        if (await Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{Core}:tracking_data_title").Set("Prompt.lblPrompt", "Text", $"@{Core}:tracking_data_msg")
            .Set("btnOk", "Text", $"@{Core}:tracking_data_purchase_data").Set("btnCancel", "Text", $"@{Core}:tracking_data_cancel_button").On("", Window.Ok).On("", Window.Cancelled)) is not { Event: 0 })
        {
            return;
        }
        if (!player.Pay(-RightsCost))
        {
            player.Tell(Force.Say(Core, "tracking_data_no_money"));
            return;
        }
        for (int i = 1; i <= 3; i++)
        {
            player.Tell(Force.Say(Core, $"tracking_data_purchase_msg_0{i}"));
            await Delay(TimeSpan.FromSeconds(2));
        }
        if (await mCore.Advance(player, Satellite))
        {
            mCore.Count(player, Planet, Random.Shared.Next(mPlanets.Length) + 1);
        }
    }

    private static void Track(Player player)
    {
        int planet = mCore.Of(player)?.Counted(Planet) ?? 0;
        if (mCore.StepOf(player) != Satellite || planet == 0)
        {
            player.Tell(Force.Say(Core, "tracking_device_needs_data"));
            return;
        }
        if (planet - 1 != World.PlanetId)
        {
            player.Tell(new Message(Core, "tracking_device_wrong_planet") { OtherKey = ("planet_n", mPlanets[planet - 1]) });
            return;
        }
        if (Spot.Of(mCore, player) is { } known)
        {
            player.AddWaypoint("Fallen satellite", known, World.Planet);
            player.Tell(Force.Say(Core, "tracking_device_target_relocated"));
            return;
        }
        if (player.Parent != 0 || World.ClearGround(player.WorldPosition, 700, 2000, true) is not { } place)
        {
            player.Tell(Force.Say(Core, "tracking_device_no_loc"));
            return;
        }
        Spot.Keep(mCore, player, place);
        player.AddWaypoint("Fallen satellite", place, World.Planet);
        player.Tell(Force.Say(Core, "tracking_device_target_located"));
    }

    private static async Task TakeCore(Player player)
    {
        if (mCore.StepOf(player) != Satellite)
        {
            return;
        }
        if (!player.HasRoomFor(1))
        {
            player.Tell(Force.Say(Core, "inventory_full"));
            return;
        }
        if (await mCore.Advance(player, Interface))
        {
            string answer = string.Concat(Enumerable.Range(0, 4).Select(_ => "ryb"[Random.Shared.Next(3)]));
            await player.Receive(Force.Family, Things.ComputerCore, ("core_answer", answer), ("core_wires", "----"), ("core_tested", "0"));
            await Force.Take(player, Things.TrackingDevice);
            player.RemoveWaypoint("Fallen satellite");
            player.Tell(Force.Say(Core, "crafting4_menu_core_received"));
        }
    }

    private static readonly string[] mConnections = ["one", "two", "three", "four"];

    /// <summary>How many wires are right, and how many of the right colour are at the wrong contact.</summary>
    public static (int Lit, int Flickering) Test(string wires, string answer)
    {
        int lit = wires.Zip(answer).Count(p => p.First == p.Second), colors = "ryb".Sum(c => Math.Min(wires.Count(w => w == c), answer.Count(a => a == c)));
        return (lit, colors - lit);
    }

    /// <summary>"On average, a core can survive 6 - 7 attempts without significant damage": what is left of it after so many tests.</summary>
    public static int Integrity(int tests) => tests <= 6 ? 100 - tests * 2 : Math.Max(0, 88 - (tests - 6) * 15);

    // The menu of the core: 0 "Reconfigure Interface" with the four connections, the status and the test under it.
    private async Task Rewire(Player player, Item core, int entry)
    {
        string wires = core.Value("core_wires"), answer = core.Value("core_answer");
        int tests = int.TryParse(core.Value("core_tested"), out int done) ? done : 0;
        if (mCore.StepOf(player) is not (Interface or Return) || wires.Length != 4 || answer.Length != 4)
        {
            return;
        }
        if (mCore.StepOf(player) == Return)
        {
            player.Tell(Force.Say(Core, "crafting4_core_completed_status"));
            return;
        }
        if (entry is >= 1 and <= 4)
        {
            if (await Choose(player, $"@{Core}:crafting4_core_msgbox_title", $"@{Core}:crafting4_core_set_connection_{mConnections[entry - 1]}",
                [$"@{Core}:crafting4_core_a_red_wire", $"@{Core}:crafting4_core_a_yellow_wire", $"@{Core}:crafting4_core_a_blue_wire"]) is not { } color)
            {
                player.Tell(Force.Say(Core, "crafting4_core_no_selection_made"));
                return;
            }
            char[] now = [.. wires];
            now[entry - 1] = "ryb"[color];
            await core.SetValues(("core_wires", new string(now)), ("core_tested", tests.ToString()));
            player.Tell(new Message(Core, $"crafting4_core_connection_{mConnections[entry - 1]}_set") { OtherKey = (Core, $"crafting4_core_a_{(color == 0 ? "red" : color == 1 ? "yellow" : "blue")}_wire") });
            return;
        }
        bool test = entry == 6;
        if (test)
        {
            tests++;
            await core.SetValues(("core_wires", wires), ("core_tested", tests.ToString()));
        }
        (int lit, int flickering) = Test(wires, answer);
        int integrity = Integrity(tests);
        if (test && lit == 4)
        {
            await mCore.Advance(player, Return);
            player.Tell(Force.Say(Core, "crafting4_core_completed"));
            player.AddWaypoint("Chief engineer of Aurilia", new Vector3(5389, 78.5f, -4122), "dathomir");
            return;
        }
        if (test && Random.Shared.Next(100) >= integrity)
        {
            // It is gone; the journal goes back to the rights to another satellite.
            player.Tell(Force.Say(Core, "crafting4_core_ruined"));
            core.Vanish();
            if (await mCore.Advance(player, Rights) && !player.Has(Force.Family, Things.TrackingDevice))
            {
                await player.Receive(Force.Family, Things.TrackingDevice);
            }
            return;
        }
        static string Wire(char wire) => wire switch { 'r' => "red", 'y' => "yellow", 'b' => "blue", _ => "-" };
        await Choose(player, $"@{Core}:crafting4_core_msgbox_title", $"@{Core}:{(test ? "crafting4_core_current_result" : "crafting4_core_menu_status")}",
            [.. wires.Select((w, i) => $"Connection {i + 1}: {Wire(w)}"), .. test ? new[] { $"Number of Indicators Lit: {lit}", $"Number of Indicators Flickering: {flickering}" } : [], $"Circuit Integrity: {integrity}%"]);
    }

    /// <summary>The specialist, who sells the kit.</summary>
    private sealed class Gadgets : IConversation
    {
        public int Greeting(Player player, Npc npc) => mCore.StepOf(player) switch { Specialist => player.HasRoomFor(1) ? 1 : 15, > Specialist => 16, _ => 12 };

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            if (mCore.StepOf(player) != Specialist)
            {
                return page;
            }
            if (!player.HasRoomFor(1))
            {
                return 15;
            }
            if (!player.Pay(-KitCosts))
            {
                return 14;
            }
            _ = Sell(player);
            return page;
        }

        private static async Task Sell(Player player)
        {
            if (await mCore.Advance(player, Kit))
            {
                await player.Receive(Force.Family, Things.TrackingKit);
                player.RemoveWaypoint("Gadget specialist");
            }
            else
            {
                player.Pay(KitCosts);
            }
        }
    }

    /// <summary>The chief engineer.</summary>
    private sealed class Engineer : IConversation
    {
        private const int Accept = 301, Ready = 306, Pays = 307;

        public int Greeting(Player player, Npc npc)
        {
            if (!Force.IsWelcome(player) || !QuestBook.IsReady(player))
            {
                return 25;
            }
            return mCore.StepOf(player) switch
            {
                Thanks => player.HasRoomFor(1) ? 21 : 20,
                > 0 => 8,
                _ => Force.IsDone(player, mCore.Name) ? 22 : Work.IsBusy(player) ? 23 : mCore.Of(player) != null ? 24 : 1
            };
        }

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Accept when Work.IsFree(player, mCore.Name):
                    _ = Work.Take(player, mCore.Name);
                    return page;
                case 302 or 303 or 304:
                    (uint planet, _, Vector3 at) = mSpecialists[answer == 302 ? 1 : answer == 303 ? 2 : 0];
                    player.AddWaypoint("Gadget specialist", at, mPlanets[planet]);
                    return page;
                case 305:
                    return player.Has(Force.Family, Things.ComputerCore) ? 10 : 11;
                case Ready:
                    if (mCore.StepOf(player) != Return || !player.Has(Force.Family, Things.ComputerCore))
                    {
                        return 18;
                    }
                    _ = Hand(player);
                    return page;
                case Pays:
                    if (!player.HasRoomFor(1))
                    {
                        return 20;
                    }
                    _ = Last(player);
                    return page;
                default:
                    return page;
            }
        }

        private static async Task Hand(Player player)
        {
            if (await mCore.Advance(player, Thanks))
            {
                await Force.Take(player, Things.ComputerCore);
                player.RemoveWaypoint("Chief engineer of Aurilia");
            }
        }

        private static async Task Last(Player player)
        {
            // the step to his thanks may still be on its way
            if (mCore.StepOf(player) == Return)
            {
                await mCore.Advance(player, Thanks);
            }
            if (mCore.StepOf(player) == Thanks)
            {
                await mCore.Finish(player);
            }
        }
    }

    //=========================

    protected override async Task Run()
    {
        On("resource_surveyed", e => _ = Surveyed(new Player(e.Subject), e.Text("kind"), e.Number("here")));
        On("player_incapacitated", e => _ = DropCrate(new Player(e.Subject)));
        On("creature_died", e => _ = DropCrate(new Player(e.Subject)));
        On("object_used", e => { if ((int)e.Number("menu_id") == Npc.OwnMenu && mCore.StepOf(new Player(e.Source)) == Rights && Asked.Add(e.Source)) { _ = Buy(new Player(e.Source)); } });
        OnUse(Things.TrackingDevice, [$"@{Core}:tracking_device_menu_use"], (player, _) => Track(player));
        OnUse(Things.ComputerCore, [$"@{Core}:crafting4_core_menu_configure", $">@{Core}:crafting4_core_menu_one_nothing", $">@{Core}:crafting4_core_menu_two_nothing", $">@{Core}:crafting4_core_menu_three_nothing",
            $">@{Core}:crafting4_core_menu_four_nothing", $">@{Core}:crafting4_core_menu_status", $">@{Core}:crafting4_core_menu_test"], (player, core) => _ = Rewire(player, core, Item.Entry));
        On("player_left_zone", e => { mLost.Remove(e.Subject); LeaveWreck(e.Subject); if (mSatellites.Remove(e.Subject, out WorldObject? satellite)) { satellite.Destroy(); } });
        await Specialists();
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(3));
            foreach (Player player in World.Players.Where(p => p.IsReady && QuestBook.IsReady(p)))
            {
                await LookForCrate(player);
                if (mCore.Of(player) != null)
                {
                    LookForCore(player);
                    await LookForLost(player);
                }
            }
        }
    }

    private static readonly HashSet<ulong> Asked = [];

    private async Task Buy(Player player)
    {
        await BuyRights(player);
        Asked.Remove(player.Id);
    }

    /// <summary>A quest that is over leaves nothing behind.</summary>
    public static async Task Over(Player player, Quest quest)
    {
        switch (quest.Name)
        {
            case "fs_supplies":
                player.RemoveWaypoint(Beacon);
                player.RemoveWaypoint("Whip");
                await Force.Take(player, Things.SupplyCrate);
                break;
            case "fs_patrol" or "fs_patrol_more":
                Patrols.HidePoints(player);
                break;
            case "fs_rescue":
                player.RemoveWaypoint("Sith Shadow tracks");
                player.RemoveWaypoint(Rescue.Waits);
                break;
            case "fs_raid" or "fs_raid_2":
                player.RemoveWaypoint("Sith Shadow camp");
                player.RemoveWaypoint("Dageerin");
                await Force.Take(player, Things.RadiationSensor);
                break;
            case "fs_array":
                await Force.Take(player, Things.BrokenProcessor, Things.BrokenGyro, Things.BrokenAmplifier, Things.BrokenArray);
                break;
            case "fs_commander":
                player.RemoveWaypoint("Captain Sarguillo");
                player.RemoveWaypoint(Commanders.Waiting);
                await Force.Take(player, Things.FrequencyDisk, Things.BaseDisk, Things.Remote);
                break;
            case "fs_core":
                // the engineer lets one go on where one left off another time: what he has of it he keeps no longer
                player.RemoveWaypoint("Fallen satellite");
                player.AskTicketDroids("");
                await Force.Take(player, Things.ComputerCore, Things.TrackingDevice);
                break;
        }
    }
}
