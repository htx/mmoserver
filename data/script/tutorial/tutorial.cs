using System.Numerics;
using static Scripts.Tutorial.Station;

namespace Scripts.Tutorial;

/// <summary>
/// The new-player tutorial: one <see cref="TutorialRun"/> for each player in it,
/// and what the station's people and terminals do for all of them.
/// </summary>
[Script]
public sealed class Tutorial : Script
{
    private readonly Dictionary<ulong, Script> mRuns = [];

    protected override Task Run()
    {
        On("tutorial_started", e => Begin(new Player(e.Subject)));
        On("tutorial_ended", e =>
        {
            if (mRuns.Remove(e.Subject, out Script? run))
            {
                End(run);
            }
        });
        Converse(SoldierTalk.Conversation, new SoldierTalk());
        Converse(MissionOfficerTalk.Conversation, new MissionOfficerTalk());
        Converse(QuartermasterTalk.Conversation, new QuartermasterTalk());
        OnUse(Travel, UseTravelTerminal);
        OnUse(TravelForSkippers, player => new TutorialState(player).ShowDestinations());
        On("object_menu", e => LookAtMissions(new Player(e.Source)), Missions.Id);
        // a new version of the scripts: where they are goes on
        foreach (Player player in World.Players.Where(p => new TutorialState(p).Exists))
        {
            Begin(player);
        }
        return Task.CompletedTask;
    }

    private static void UseTravelTerminal(Player player)
    {
        if (player.IsDead || player.InCombat)
        {
            return;
        }
        TutorialState tutorial = new(player);
        switch (tutorial.Step)
        {
            case < Steps.Delivered:
                // "Wait a minute there!..."
                Quartermaster.Says("quarter_wait", player);
                break;
            case < Steps.Sworn:
                // "You cannot become a citizen of Star Wars Galaxies until you promise..."
                player.Tell("@newbie_tutorial/system_messages:swear_reminder");
                break;
            default:
                tutorial.ShowDestinations();
                break;
        }
    }

    // The mission terminal has no missions here. While the officer waits, the
    // player's own script explains it (TutorialRun.ReleaseDocuments).
    private static void LookAtMissions(Player player)
    {
        switch (new TutorialState(player).Step)
        {
            case Steps.DocumentsOffered - 1 or Steps.DocumentsOffered:
                break;
            case >= Steps.HasDocuments and < Steps.Delivered:
                // "Stop messing around with that terminal and deliver your papers..."
                MissionOfficer.Says("mission_repeat", player);
                break;
            default:
                // "You cannot take a mission from this terminal..."
                player.Tell("@newbie_tutorial/system_messages:mission_terminal");
                player.Play(3397);                      // sound/tut_00_mission_terminal.snd
                break;
        }
    }

    private void Begin(Player player)
    {
        if (mRuns.Remove(player.Id, out Script? before))
        {
            End(before);
        }
        Start(mRuns[player.Id] = new TutorialRun(player));
    }
}

/// <summary>
/// One player's way through the station, in steps (TutorialState.Step, saved:
/// a reconnect goes on at the step it left). Each step first checks whether the
/// player has already done it, so who is ahead gets no prompt for it, and who
/// is slow gets reminders.
/// </summary>
internal sealed class TutorialRun(Player player) : ProgressScript(player)
{
    // NPC templates, and where the player's own ones stand.
    private const ulong Debris = 4, Bandit = 5;
    private const ulong DebrisCell = 2203318222973, BanditCell = 2203318222967, TrainerCell = 2203318222968;
    private Place DebrisPlace => new(DebrisCell, new Vector3(76.9f, -4.0f, -94.3f)) { For = Player };
    private Place BanditPlace => new(BanditCell, new Vector3(38.1f, -5.9f, -113.4f)) { For = Player, Facing = MathF.PI / 2 };
    private Place TrainerPlace => new(TrainerCell, new Vector3(7.1f, -4.2f, -128.2f)) { For = Player, Facing = -0.444f };

    // Three trainers for each starting profession.
    private static readonly Dictionary<string, ulong> trainers = new()
    {
        ["science_medic"] = 10, ["crafting_artisan"] = 13, ["combat_brawler"] = 16,
        ["social_entertainer"] = 19, ["combat_marksman"] = 22, ["outdoors_scout"] = 25
    };

    // To be reminded as soon as the prompt before is over.
    private const double AtOnce = 0.001;

    private const int CloseRoom = 16;       // nothing of the tutorial there

    private readonly TutorialState mState = new(player);
    private int? mStep;                     // being run
    private Npc? mDebris, mTrainer;

    // When the step moves past the one being run (a gate, or the zone), its
    // waits end and its prompts are skipped.
    protected override bool Skipped => mStep.HasValue && mState.Step > mStep;

    protected override async Task Run()
    {
        while (!Player.IsReady)
        {
            await Delay(TimeSpan.FromSeconds(0.5));
        }
        // What the player does is recorded from here on, before anything else
        // is set up: a player may act within the first second.
        Record();
        Player.Hud("all", false);
        Player.Hud("buttonbar");
        await Delay(TimeSpan.FromSeconds(1));

        if (mState.Room == CloseRoom)
        {
            // No funny business.
            Player.Hud("all");
            await Say("welcome", 1267, 5);              // sound/tut_01_welcome.snd
            await Say("stat_migration", 1838);
            return;
        }

        if (mState.Step < 18)
        {
            mDebris = await Spawn(Debris, DebrisPlace);
        }
        if (mState.Step > 19 && !await Trainer())
        {
            return;
        }
        if (mState.Step <= 9)
        {
            await PartsOneAndTwo();
        }
        await PartsThreeToNine();
        await Quiet();
    }

    // Moves the tutorial to a step unless the zone or the player already went
    // further (it never goes back). True when it still has to be done.
    private bool At(int step)
    {
        int current = mState.Step;
        if (current < step)
        {
            mState.Step = current = step;
        }
        if (current != step)
        {
            return false;
        }
        mStep = step;
        return true;
    }

    private int Room => mState.Room;
    private bool Near(WorldObject thing, float metres) => !thing.Exists || Player.DistanceTo(thing) <= metres;
    private bool LooksAt(WorldObject thing) => Player.Target == thing.Id;
    private void Says(Npc npc, string key) => npc.Says(key, Player);
    private void Shouts(Npc npc, string key) => npc.Shouts(key, Player);
    private void Flies(WorldObject over, string key, int display = 0) => over.FlyText(Player, "newbie_tutorial/system_messages", key, 0, 255, 0, display);

    private void Hud(params ReadOnlySpan<string> elements)
    {
        foreach (string element in elements)
        {
            Player.Hud(element);
        }
    }

    //=========================
    // parts one and two: steps 1 to 9
    //=========================

    private async Task PartsOneAndTwo()
    {
        if (At(1))
        {
            await Sleep(3);
            // "PART ONE OF NINE (movement and chat)", "Welcome to Star Wars Galaxies."
            await Say("part_1", 0, 1);
            await Say("welcome", 1267, 5);              // sound/tut_01_welcome.snd
        }

        if (At(2))
        {
            if (Room < 2)
            {
                // "Use the arrow keys to move." / mouse / look around
                await Say("movement_keyboard", 3426);   // sound/tut_02_movement.snd
                await Say("movement_mouse");
                await Say("lookaround", 0, 15);
            }
            if (!Reported("zoomCamera"))
            {
                // "Using the mouse-wheel, scroll forward to zoom into your character..."
                await Say("mousewheel", 1174, 25);      // sound/tut_00_camera.snd
                await Until(() => Reported("zoomCamera"), () => Say("mousewheel_repeat", 141, 5), 30, 30);  // sound/tut_03_scroll_out.snd
            }
        }

        if (At(3))
        {
            Hud("chatbox");
            if (!Chatted)
            {
                // "This is your chat window..." / "Go ahead and try it..."
                await Say("chatwindow", 3379);          // sound/tut_04_chat.snd
                await Say("chatprompt", 0, 10);
                await Until(() => Chatted, () => Say("repeatchatprompt", 1294, 5), 25, 30);     // sound/tut_05_remind_chat.snd
            }
        }

        if (At(4))
        {
            Hud("chatbox");
            await Quiet();
            Forget("closeHolocron");
            Player.OpenHolocron();
            // "This is your Holocron..."
            await Say("holocube", 1385, 17);            // sound/tut_00_holocron.snd
            await Until(() => Reported("closeHolocron"));
        }

        if (At(5))
        {
            Hud("chatbox");
            if (Room < 2)
            {
                // "Excellent!  Come through the door and down the hallway there."
                await Say("move_to_item_room", 1691, 5);        // sound/tut_06_excellent.snd
                await Until(() => Room >= 2, () => Say("repeat_item_room_prompt", 1363, 5), 30, 30);    // sound/tut_07_comeon.snd
            }
            // The officer calls the player over, unless already there.
            foreach ((float metres, string bark) in ((float, string)[])[(20, "greeter1_bark1"), (16, "greeter1_bark2"), (12, "greeter1_bark3")])
            {
                if (Talking(ItemOfficer) || Near(ItemOfficer, 12))
                {
                    break;
                }
                Says(ItemOfficer, bark);
                await Until(() => Talking(ItemOfficer) || Near(ItemOfficer, metres));
            }
        }

        if (At(6))
        {
            Hud("chatbox");
            // "PART TWO OF NINE (conversing with npcs and inventory)"
            await Say("part_2", 0, 1);
            if (!Talking(ItemOfficer))
            {
                // "Move forward and click-and-hold your mouse on the Imperial Officer..."
                await Say("tut_08", 1550, 8);           // sound/tut_08_imperialofficer.snd
                if (!Near(ItemOfficer, 10))
                {
                    Says(ItemOfficer, "greeting");
                }
                await Until(() => Talking(ItemOfficer) || LooksAt(ItemOfficer), () => Does(() => Says(ItemOfficer, "explain_lookat")), 15, 15);
            }
            if (!Talking(ItemOfficer))
            {
                // look-at target, radial menu, converse
                await Say("tut_09", 1330, 5);           // sound/tut_09_lookat.snd
                await Say("tut_10", 2726, 5);           // sound/tut_10_radialmenu.snd
                await Say("tut_11", 3436, 10);          // sound/tut_11_converse.snd
                await Until(() => Talking(ItemOfficer));
            }
            if (!Talked(ItemOfficer))
            {
                // "Now you're in a conversation..." / "...select the STOP CONVERSING option."
                await Say("tut_12", 716, 12);           // sound/tut_12_conversation.snd
                await Say("tut_13", 3009, 14);          // sound/tut_13_justtype.snd
                await Until(() => Talked(ItemOfficer));
            }
        }

        if (At(7))
        {
            Hud("chatbox");
            await TheDrum();
        }

        if (At(8))
        {
            Hud("chatbox");
            await FoodAndToolbar();
        }

        if (At(9))
        {
            Hud("chatbox", "toolbar");
            if (Room < 3)
            {
                await Proceed(() => Room >= 3, 2202, 8);        // sound/tut_27_proceed.snd
            }
        }
        await Quiet();
        At(10);
    }

    private static Task Does(Action what)
    {
        what();
        return Task.CompletedTask;
    }

    // "Proceed to the next room.", until there.
    private async Task Proceed(Func<bool> there, int sound, double seconds)
    {
        await Say("visit_commerce_room", sound, seconds);
        await Until(there, () => Say("visit_commerce_room", sound, seconds), 30, 30);
    }

    private async Task TheDrum()
    {
        // The zone knows what is in it once the player has opened it: nothing
        // left means nothing before something was taken.
        bool Emptied() => Closed(Drum.Id) || TakenFrom(Drum.Id) > 0 && Drum.CountOf(Player) == 0;
        bool IsOpen() => Opened(Drum.Id) || TakenFrom(Drum.Id) > 0 || Emptied();
        if (!IsOpen())
        {
            Flies(Drum, "open_me");
            // "To open the box just click and hold until you see the radial menu appear."
            await Say("prompt_open_box", 2008, 5);      // sound/tut_14_openbox.snd
            await Until(() => IsOpen() || LooksAt(Drum), () =>
            {
                Flies(Drum, "open_me", 1);
                // "You might find something in the box you need..."
                return Say("repeat_open_box", 1799, 10);        // sound/tut_16_intheboxyouneed.snd
            }, 30, 30);
        }
        if (!IsOpen())
        {
            // "Great!  Now select the Open option to access the contents of the container."
            await Say("prompt_choose_open", 1332, 8);   // sound/tut_15_opencontainer.snd
            await Until(IsOpen);
        }
        if (Emptied())
        {
            return;
        }
        if (TakenFrom(Drum.Id) == 0)
        {
            // "You can take these items..." / "Now choose the Pick Up option..."
            await Say("prompt_take_items", 778, 15);    // sound/tut_16_a_youcantake.snd
            if (!Emptied() && TakenFrom(Drum.Id) == 0)
            {
                await Say("prompt_select_pickup", 3041, 4);     // sound/tut_17_pickup.snd
            }
            await Until(() => Emptied() || TakenFrom(Drum.Id) > 0);
        }
        // "You've put the item in your inventory."
        await Say("pickup_complete", 58, 2);            // sound/tut_18_inventory.snd
        await Until(Emptied);
    }

    private async Task FoodAndToolbar()
    {
        if (!Ate)
        {
            // free mouse, ALT, CTRL-I
            await Say("explain_freemouse", 3416);       // sound/tut_19_inventory.snd
            await Say("explain_freemouse_toggle");
            await Say("explain_inventory", 0, 15);
        }
        // Open the inventory, find the food, use it: each prompt only while needed.
        await Until(() => Ate, () => !InventoryOpen
            // "Press CTRL-I to open your inventory, and select one of the food items..."
            ? Say("repeat_open_inventory", 1664, 8)     // sound/tut_25_openinventory.snd
            : !FoodExamined
                // "Scroll through your inventory until you locate one of the food items..."
                ? Say("prompt_find_food", 2910, 8)      // sound/tut_20_selectfooditem.snd
                // "Select the Use option to use this item."
                : Say("prompt_use_item", 934, 5),       // sound/tut_21_usefood.snd
            AtOnce, 20);
        Hud("hambar");                                  // where they are to be seen
        // "You used the item on yourself.  Food will help increase your attributes..."
        await Say("explain_item_used", 2571, 10);       // sound/tut_22_attributes.snd
        await CharacterSheet();

        Hud("toolbar");
        if (Room < 3)
        {
            // "This is your toolbar..." / "You can drag items into your toolbar..."
            await Say("show_toolbar", 2439, 8);         // sound/tut_23_toolbar.snd
            await Say("tut_00_toolbardrag", 1092, 16);  // sound/tut_00_toolbardrag.snd
        }
        if (InventoryOpen && Room < 3)
        {
            // "Press CTRL-I again to close your inventory window."
            await Say("close_inventory", 1603, 2);      // sound/tut_26_closeinventory.snd
            await Until(() => !InventoryOpen || Room >= 3);
        }
    }

    // Where the original asks for it isn't known; after the food its "Good job"
    // and the attributes fit. Who doesn't care for it may go on.
    private async Task CharacterSheet()
    {
        if (Reported("openCharacterSheet") || Room >= 3)
        {
            return;
        }
        // "Good job.  Now I want you to look at your character status screen.  Press CTRL-C."
        await Say("open_status_prompt", 0, 6);
        TimeSpan until = World.Time + TimeSpan.FromSeconds(40);
        await Until(() => Reported("openCharacterSheet") || Room >= 3 || World.Time >= until);
        if (Reported("openCharacterSheet") && !Reported("closeCharacterSheet") && Room < 3)
        {
            // "Press CTRL-C again to toggle your character status screen off."
            await Say("close_status_prompt", 0, 4);
            until = World.Time + TimeSpan.FromSeconds(40);
            await Until(() => Reported("closeCharacterSheet") || Room >= 3 || World.Time >= until);
        }
    }

    //=========================
    // parts three to nine: steps 10 to 27
    //=========================

    // The steps the station's people look at (Steps) are set as soon as the player reaches the place
    // they matter in, never held back by prompts:
    //   16: the soldier hands over the weapon (17),
    //   22: the mission officer gives the release documents (23),
    //   25: the Quartermaster takes them (26),
    //   27: the oath is sworn; the travel terminal works from here.

    // How far the player has walked: the rooms in their order. The debris
    // corridor, room 14, lies between rooms 7 and 8.
    private static readonly int[] way = [1, 2, 3, 4, 5, 6, 7, 14, 8, 9, 10, 11];
    private int Stage => Array.IndexOf(way, Room) + 1;

    private static readonly (int Stage, int Step, int Needs)[] gates =
        [(7, Steps.WeaponOffered, 0), (11, Steps.DocumentsOffered, 0), (12, Steps.AtQuartermaster, Steps.HasDocuments)];

    private bool mScolded, mStats;

    protected override void Tick()
    {
        (int step, int stage) = (mState.Step, Stage);
        // Back among the refugees with a pistol: "Shouldn't you be taking care
        // of that crazy pirate or SOMETHING?!"
        if (!mScolded && stage is 5 or 6 && step is Steps.Armed or Steps.Armed + 1)
        {
            mScolded = true;
            Shouts(Panicked, "shout_panic4");
        }
        // "...in this Tutorial, you may migrate your stats..."
        if (!mStats && Reported("openStatMigration"))
        {
            mStats = true;
            Player.Tell("@newbie_tutorial/system_messages:stat_open");
            Player.Play(3880);                          // sound/tut_00_stat_open.snd
        }
        foreach (var gate in gates)
        {
            if (stage == gate.Stage && step < gate.Step && step >= gate.Needs)
            {
                mState.Step = gate.Step;
                return;
            }
        }
    }

    private Vector3 Position => Player.Position;

    private bool IsDead(Npc? npc) => npc == null || Died(npc) || npc.IsDead;

    private async Task PartsThreeToNine()
    {
        if (At(10)) await Shopping();
        if (At(11)) await DownTheRamp();
        if (At(12)) await CloningAndInsurance();
        if (At(13)) await Radar();
        if (At(14)) await Panic();
        if (At(15)) await NervousRefugee();
        if (At(16)) await TheSoldier();
        if (At(17)) await BlockedHallway();
        if (At(18)) await Fight();
        if (At(19) && !await Training())
        {
            return;
        }
        if (At(20)) await ToTheMissions();
        At(21);
        if (At(22)) await ReleaseDocuments();
        if (At(23)) await ToTheQuartermaster();
        At(24);
        if (At(25)) await TheQuartermaster();
        if (At(26)) await Oath();
        if (At(27)) Hud("all");                         // the travel terminal shows the destinations
    }

    // Part 3: banking and shopping (room 3).
    private async Task Shopping()
    {
        Hud("chatbox", "hambar", "toolbar");
        // "PART THREE OF NINE (banking and shopping)"
        await Say("part_3", 0, 1);

        bool Left() => Stage > 3 || (Room == 3 && Position.Z < -19);
        if (!Talking(BankOfficer) && !Left())
        {
            Says(BankOfficer, "banker_greeting");
            // "Converse with the Imperial Officer"
            await Say("tut_28", 3149, 5);               // sound/tut_28_converse.snd
            await Until(() => Talking(BankOfficer) || Left() || LooksAt(BankOfficer), () => Say("tut_28", 3149, 5), 30, 30);
            if (!Talking(BankOfficer) && !Left())
            {
                // "Do you see the option to converse?..."
                await Say("tut_11", 3436, 10);          // sound/tut_11_converse.snd
                await Until(() => Talking(BankOfficer) || Left(), () => Say("tut_28", 3149, 5), 30, 30);
            }
        }
        await Until(() => Talked(BankOfficer) || Left());

        // The bank and the bazaar: each explained when the player looks at or uses it.
        bool banked = false, shopped = false;
        double sinceFlyText = 0;
        while (!(banked && shopped) && !Left())
        {
            if (!banked && (LooksAt(Bank) || Used(Bank)))
            {
                banked = true;
                // "Banks let you deposit and withdraw cash on hand..." and the rest.
                await Say("bank_info_1", 421, 6);       // sound/tut_32_bank.snd
                await Say("bank_info_2", 0, 7);
                await Say("bank_info_3", 0, 7);
                await Say("bank_info_4", 0, 5);
            }
            else if (!shopped && (LooksAt(Bazaar) || Used(Bazaar)))
            {
                shopped = true;
                // "This is an item dispenser..." / galactic bazaar / everything...
                await Say("bazaar_info_1", 936, 5.5);   // sound/tut_29_itemdispenser.snd
                await Say("bazaar_info_2", 98, 7);      // sound/tut_00_bazaar_tease.snd
                await Say("bazaar_info_3", 0, 8.5);
            }
            if (sinceFlyText <= 0)
            {
                if (!banked) Flies(Bank, "bank_flytext");               // "*Access the bank here!*"
                if (!shopped) Flies(Bazaar, "bazaar_flytext");          // "*Shop!*"
                sinceFlyText = 5;
            }
            await Sleep(0.25);
            sinceFlyText -= 0.25;
        }
    }

    // Part 4: down the ramp past the insured commoners (room 4).
    private async Task DownTheRamp()
    {
        Hud("chatbox", "hambar", "toolbar");
        // "PART FOUR OF NINE (cloning and Insurance)"
        await Say("part_4", 0, 1);
        if (Stage < 5)
        {
            // "Move down the ramp toward the cloning and insurance terminals."
            await Say("tut_36", 2297, 3);               // sound/tut_36_movedownhall.snd
            Func<bool>[] reached = [() => Position.Y <= -6.9, () => Position.Z <= -47, () => Position.Z <= -54 || Position.X <= 45];
            await Until(() => Stage >= 4);
            for (int i = 0; i < Insured.Length; i++)
            {
                Func<bool> there = reached[i];
                await Until(() => Stage >= 5 || (Stage == 4 && there()));
                if (Stage >= 5)
                {
                    break;
                }
                Says(Insured[i], $"ins_user_bark_{i + 1}");
            }
        }
        await Until(() => Stage >= 5, () => Say("tut_36", 2297, 3), 30, 30);
    }

    // Part 4: cloning and insurance (room 5).
    private async Task CloningAndInsurance()
    {
        Hud("chatbox", "hambar", "toolbar");
        bool MovedOn() => Stage > 5;

        if (!(Cloned || Talking(Droid) || MovedOn()))
        {
            Says(Droid, "clone_greeting");
            await Until(() => Talking(Droid) || Cloned || MovedOn(), () => Does(() => Says(Droid, "clone_prompt_convo")), 10, 30);
        }
        await Until(() => Talked(Droid) || Cloned || MovedOn());

        if (!(Cloned || MovedOn()))
        {
            Flies(Cloning, "clone_here");               // "*Clone!*"
            // "Use the cloning terminal..."
            await Say("tut_37", 3245, 5);               // sound/tut_37_cloning.snd
            await Until(() => Cloned || MovedOn(), () => Does(() => Flies(Cloning, "clone_here")), 5, 5);
        }
        if (Cloned)
        {
            // "Your clone data has been saved!"
            await Say("declare_cloned", 0, 1);
        }

        if (!(HasInsured || MovedOn()))
        {
            Says(Droid, "convo_3_explain_terminal_1");
            await Sleep(5);
            Says(Droid, "convo_3_explain_terminal_2");
            Flies(Insurance, "insure_here");            // "*Insurance!*"
            // "Use the insurance terminal."
            await Say("tut_38", 2678, 3);               // sound/tut_38_insurance.snd
            await Until(() => HasInsured || MovedOn(), () => Does(() => Flies(Insurance, "insure_here")), 5, 5);
        }
        if (HasInsured)
        {
            // "All of your items have been insured!"
            await Say("declare_insured", 0, 3);
        }

        if (!MovedOn())
        {
            // "Proceed to the next room."
            await Say("visit_commerce_room", 2202, 3);  // sound/tut_27_proceed.snd
        }
        await Until(() => Position.Z <= -64 || Stage >= 6);
        if (Stage <= 6)
        {
            Shouts(Panicked, "shout_panic1");
        }
    }

    // Part 4: the radar.
    private async Task Radar()
    {
        Hud("chatbox", "hambar", "toolbar");
        await Until(() => Position.Z <= -73 || Stage >= 6);
        // "If you're going down that hallway, you might want advanced warning... This is your radar."
        await Say("radar", 2975, 2);                    // sound/tut_41_advancewarning.snd
        Hud("radar");
    }

    // Part 4: the panic in the corridor (room 6).
    private async Task Panic()
    {
        Hud("chatbox", "hambar", "toolbar", "radar");
        await Until(() => Stage >= 6);
        if (Stage == 6)
        {
            Shouts(Panicked, "shout_panic2");
            Shouts(Panicked, "shout_panic3");
        }
    }

    // Part 5: combat moves and radar; the nervous refugee.
    private async Task NervousRefugee()
    {
        Hud("chatbox", "hambar", "toolbar", "radar");
        // "PART FIVE OF NINE (combat moves and radar)"
        await Say("part_5", 0, 1);
        Func<bool>[] reached = [() => Position.X >= 12, () => Position.Z >= -86 && Position.X >= 12, () => Position.Z >= -82 && Position.X >= 12];
        for (int i = 0; i < reached.Length; i++)
        {
            Func<bool> there = reached[i];
            await Until(() => Stage >= 7 || there());
            if (Stage >= 7)
            {
                break;
            }
            Says(Nervous, $"nervous_guy{i + 1}");
        }
        // "I wish I could go home...", to who stays with him
        TimeSpan until = World.Time + TimeSpan.FromSeconds(12);
        await Until(() => Stage >= 7 || World.Time >= until);
        if (Stage == 6)
        {
            Says(Nervous, "nervous_guy5");
        }
    }

    // Part 5: the soldier who hands over a weapon (room 7).
    private async Task TheSoldier()
    {
        Hud("chatbox", "hambar", "toolbar", "radar");
        bool Armed() => mState.Step >= Steps.Armed;
        if (Stage < 7)
        {
            // "The red dots show potentially aggressive entities..." / zoom the map
            await Say("radar_more", 1259, 18);          // sound/tut_42_map.snd
            await Say("tut_43", 2327, 5);               // sound/tut_43_zoommap.snd
            await Until(() => Stage >= 7 || Armed());
        }
        if (!Armed())
        {
            // "Converse with the Soldier."
            await Say("tut_40", 957, 3);                // sound/tut_40_converse.snd
            await Until(Armed, () => Say("tut_40", 957, 3), 30, 30);
        }
    }

    // Part 5: the debris that blocks the hallway.
    private async Task BlockedHallway()
    {
        mDebris ??= await Spawn(Debris, DebrisPlace);
        mDebris?.MakeAttackable(Player);
        Hud("chatbox", "hambar", "toolbar", "radar", "hambar");

        if (Stage <= 7 && !IsDead(mDebris))
        {
            await Until(() => Position.X >= 45 || Stage > 7 || IsDead(mDebris));
            if (Stage <= 7)
            {
                Shouts(Nervous, "nervous_guy4");
            }
        }
        if (!IsDead(mDebris))
        {
            await Until(() => (Position.Z <= -80 && Position.X >= 72) || Stage > 7 || IsDead(mDebris));
        }
        if (!IsDead(mDebris))
        {
            // "The hallway is blocked by debris.  Attack it to destroy it..."
            await Say("tut_45", 3183, 8);               // sound/tut_45_proceed.snd
            await Until(() => IsDead(mDebris));
        }
        mDebris?.Effect("clienteffect/combat_explosion_lair_large.cef", Player);
        mDebris = null;
    }

    // Part 6: combat with the bandit (room 8).
    private async Task Fight()
    {
        Hud("all");
        Npc? bandit = await Spawn(Bandit, BanditPlace);
        bandit?.Carry(89, Player);                      // a melon
        bandit?.Carry(35, Player);                      // blue milk

        // Special attacks, the default attack, "PART SIX OF NINE (combat)", attacking.
        await Say("explain_combat_1", 179, 5);          // sound/tut_47_defaultattack.snd
        await Say("explain_combat_2", 0, 10);
        await Say("part_6", 0, 3);
        await Say("tut_44_attacking", 1553, 5);         // sound/tut_44_attacking.snd

        // Up to five minutes of fighting; when either side runs low, or time is
        // up, the bandit throws his grenade, which is defective.
        const double longest = 300;
        double left = longest;
        bool warned = false, fighting = false;
        while (!IsDead(bandit))
        {
            if (!warned && Near(bandit!, 15))
            {
                warned = true;
                Says(bandit!, "pirate_taunt1");         // "Come any closer and I'll shoot!"
            }
            if (!fighting && bandit!.InCombat)
            {
                fighting = true;
                Says(bandit, "pirate_taunt2");          // "You'll never take me alive!"
            }
            if (IsLow(bandit!) || IsLow(Player))
            {
                left = 0;
            }
            if (bandit!.InCombat && Player.InCombat)
            {
                left -= 0.25;
                if (left <= 0)
                {
                    Says(bandit, "pirate_taunt3");      // "...A GRENADE!"
                    await Sleep(2);
                    if (IsDead(bandit))                 // shot in the meantime
                    {
                        break;
                    }
                    Says(bandit, "pirate_taunt4");      // "...This grenade is defective!  Oh no!"
                    await Sleep(0.25);
                    bandit.Effect("clienteffect/combat_grenade_proton.cef", Player);
                    bandit.Kill();
                }
            }
            else
            {
                left = longest;
            }
            // Not over the bridge.
            if (Position is { X: < 17, Z: < -106 } at)
            {
                Player.Move(BanditCell, new Vector3(19, at.Y, -112));
            }
            await Sleep(0.25);
        }
        await Sleep(3);
        // "Congratulations!  The pirate has been destroyed.  Now you can loot his corpse..."
        await Say("loot_pirate", 3705, 2.5);            // sound/tut_00_congratulations.snd

        static bool IsLow(Creature creature) => Enum.GetValues<Pool>().Any(pool => creature.PointsOf(pool) < 200);
    }

    // The trainer of the profession chosen, and who keeps talking around there.
    private async Task<bool> Trainer()
    {
        if (mTrainer != null)
        {
            return true;
        }
        if (!trainers.TryGetValue(mState.Profession, out ulong first)
            || (mTrainer = await Spawn(first + (ulong)Random.Shared.Next(3), TrainerPlace)) == null)
        {
            LogError($"no skill trainer for {mState.Profession}");
            return false;
        }
        _ = Chatter(Celebrities, "celeb_guy", 90);
        _ = Chatter(Refugees, "refugee", 120);
        _ = Chatter([MissionCommoner], "trapped_guy", 60);
        return true;
    }

    // Each of them says one of five lines after up to twice this many seconds,
    // again and again.
    private Task Chatter(Npc[] npcs, string lines, double seconds) => Task.WhenAll(npcs.Select(async npc =>
    {
        while (!Stopping.IsCancellationRequested)
        {
            await Delay(TimeSpan.FromSeconds(seconds * (1 + Random.Shared.NextDouble())));
            Says(npc, $"{lines}{Random.Shared.Next(1, 6)}");
        }
    }));

    // Part 7: skill training (room 9).
    private async Task<bool> Training()
    {
        Hud("all");
        if (!await Trainer())
        {
            return false;
        }
        if (Stage < 10)
        {
            await Proceed(() => Stage >= 10, 685, 3);   // sound/tut_52_walkdown.snd
        }

        bool Trained() => Player.SkillPointsLeft < 250;
        bool MovedOn() => Stage > 10;
        // "PART SEVEN OF NINE (skill training)"
        await Say("part_7", 0, 2);
        if (!(Talking(TrainingOfficer) || Trained() || MovedOn()))
        {
            Says(TrainingOfficer, "off_1_greeting");
            // "Converse with the Soldier."
            await Say("tut_40", 957, 3);                // sound/tut_40_converse.snd
            await Until(() => Talking(TrainingOfficer) || Trained() || MovedOn(), () => Say("tut_40", 957, 3), 30, 30);
        }
        await Until(() => Talked(TrainingOfficer) || Trained() || MovedOn());

        if (!Trained())
        {
            Says(mTrainer!, "trainer_grunt");
            // "The Imperial Officer has directed you to a Skill Trainer..."
            await Say("tut_49", 3821, 3);               // sound/tut_49_skilltrainer.snd
            await Until(Trained, () => Say("tut_49", 3821, 3), 60, 60);
            await Until(() => Talked(mTrainer!) || MovedOn());
        }
        if (!MovedOn())
        {
            // skills window (CTRL-S); character sheet (CTRL-C)
            await Say("tut_50", 883, 25);               // sound/tut_50_skillbrowser.snd
            await Say("tut_51", 3773, 12);              // sound/tut_51_charactersheet.snd
        }
        return true;
    }

    // Part 7: on to the mission room.
    private async Task ToTheMissions()
    {
        Hud("all");
        if (Stage < 11)
        {
            await Proceed(() => Stage >= 11, 685, 3);   // sound/tut_52_walkdown.snd
        }
    }

    // Part 8: missions and waypoints (room 10); the release documents.
    private async Task ReleaseDocuments()
    {
        Hud("all");
        bool Documents() => mState.Step >= Steps.HasDocuments;
        // "PART EIGHT OF NINE (missions and waypoints)"
        await Say("part_8", 0, 3);
        if (!(Talking(MissionOfficer) || Documents()))
        {
            // mission terminals, waypoints, NPCs with tasks
            await Say("tut_53", 3591, 10);              // sound/tut_53_missions.snd
            await Say("tut_55_waypoints", 2887, 10);    // sound/tut_55_waypoints.snd
            await Say("tut_54", 131, 2);                // sound/tut_54_npcmission.snd
            MissionCommoner.Gesture(7, Player, MissionOfficer);
        }

        Func<Task> hail = () => Does(() =>
        {
            if (!Talking(MissionOfficer) || Talked(MissionOfficer))
            {
                Says(MissionOfficer, "mission_hail");
            }
        });
        double first = AtOnce;
        while (!Documents())
        {
            await Until(() => Documents() || LooksAt(Missions), hail, first, 30);
            first = 30;
            if (!Documents() && LooksAt(Missions))
            {
                // "You cannot take a mission from this terminal..."
                await Say("mission_terminal", 3397, 5); // sound/tut_00_mission_terminal.snd
                await Until(() => Documents() || !LooksAt(Missions), hail, 30, 30);
            }
        }
    }

    // Part 8: on to the Quartermaster.
    private async Task ToTheQuartermaster()
    {
        Hud("all");
        if (Stage < 12)
        {
            // "Move to the next room to deliver your release documents to the Quartermaster."
            await Say("tut_56", 1731, 3);               // sound/tut_56_quartermaster.snd
            await Until(() => Stage >= 12, () => Say("tut_56", 1731, 3), 30, 30);
        }
    }

    // Part 9: the Quartermaster (room 11).
    private async Task TheQuartermaster()
    {
        Hud("all");
        bool Delivered() => mState.Step >= Steps.Delivered;
        // "PART NINE OF NINE (bye!)"
        await Say("part_9", 0, 1);
        if (!(Talking(Quartermaster) || Delivered()))
        {
            Says(Quartermaster, "quarter_greeting");
            // "Converse with the Quartermaster."
            await Say("tut_57", 1893, 3);               // sound/tut_57_quartermaster.snd
        }
        await Until(Delivered, () => Say("tut_57", 1893, 3), 30, 30);
    }

    // Part 9: the oath, before the travel terminal works.
    private async Task Oath()
    {
        Hud("all");
        // "You are required to promise to obey the code of conduct..."
        await Say("oath_explain", 1047, 6);             // sound/tut_00_code_of_conduct.snd
        // "I promise to treat my fellow players and citizens with respect..."
        await Say("the_oath", 1424, 6);                 // sound/tut_58_pledge.snd
        // "To swear your oath, please type the words I PROMISE into your chat window..."
        await Say("make_promise", 2730, 5);             // sound/tut_00_swear.snd
        // Only what is typed from here counts.
        ForgetSaid();
        await Until(() => HasSaid("i promise"), () => Say("swear_reminder", 3175, 6), 30, 30);  // sound/tut_00_swear_reminder.snd
        // "Thank you.  You are now a citizen of Star Wars Galaxies."
        await Say("tut_60", 686, 4);                    // sound/tut_60_thankyou.snd
        mState.Step = Steps.Sworn;
    }
}
