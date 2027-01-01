namespace Scripts.Quests.Helper;

/// <summary>What he does for his droid, and what that brings.</summary>
internal sealed partial class Newcomer
{
    private readonly HashSet<Profession> mFinishing = [];       // over, and not yet paid
    private readonly Dictionary<string, (ulong Target, TimeSpan At)> mUsed = [];      // specials
    private readonly Dictionary<ulong, TimeSpan> mGuests = [];  // who watches or listens, and since when
    private bool mGiving;

    //=========================
    // tasks
    //=========================

    /// <summary>A profession, as far as he has come with it.</summary>
    private async Task Attend(Profession profession)
    {
        Remind(false);
        if (!await GiveOwed())
        {
            return;
        }
        switch (profession.Quest.Of(Player))
        {
            case { TimesDone: > 0 }:
                await Ask(Text(profession.Name + "_quest_complete"), "thank_you_button");
                break;
            case { State: QuestState.Active }:
                await ShowTask(profession, true);
                break;
            default:
                switch (await Ask(Text(profession.Name + "_quest_00"), "lets_start_button", "not_now_button"))
                {
                    case 0:
                        await Takes(profession);
                        break;
                    case 1:
                        await Later("delayed_accepting_quest");
                        break;
                }
                break;
        }
    }

    private async Task Takes(Profession profession)
    {
        if (profession.Quest.StepOf(Player) == 0)
        {
            await Equip(profession, 1);
            if (!await profession.Quest.Start(Player))
            {
                return;
            }
        }
        await GiveOwed();
        await ShowTask(profession, false);
    }

    private async Task ShowTask(Profession profession, bool again)
    {
        int step = profession.Quest.StepOf(Player);
        if (profession.At(step) is not { } task || profession.Quest.Of(Player) is not { } on)
        {
            return;
        }
        string key = $"{profession.Name}_quest_0{step}";
        int goal = settings.Goal(task);
        switch (task.Wants)
        {
            case Wants.Advice:
                if (await Ask(Text(key), "continue_button") is 0 && await profession.Quest.Advance(Player, step + 1))
                {
                    await ShowTask(profession, false);
                }
                return;
            case Wants.Choice:
                await ChooseWeapon(profession, step, key);
                return;
            case Wants.Restyle when HelperRules.CantBeStyled(Player.Species):
                if (await Ask(Text(StyleText(key)), "continue_button") is 0)
                {
                    await Finish(profession, step);
                }
                return;
            case Wants.Restyle:
                key = StyleText(key);
                break;
        }
        // only the last tasks have a text for it: "Creatures Killed: "
        bool counts = again && goal > 1 && step == profession.Last;
        string text = counts ? $"{Text(key)} {Text(key + "_b")} {HelperRules.Counted(task, on.Counts)} {Text("counter_not_update")}" : Text(key);
        if (goal != task.Said)
        {
            text += $"\n\n(On this server: {goal}.)";          // the client's text has another number
        }
        if (task.Help == "")
        {
            await Ask(text, "thank_you_button");
        }
        else if (await Ask(text, "thank_you_button", "help_now_button") is 1)
        {
            await Ask(Text(task.Help), "thank_you_button");
        }
    }

    private string StyleText(string key) => $"{key}_{Player.Species.ToString().ToLowerInvariant()}";

    private async Task ChooseWeapon(Profession profession, int step, string key)
    {
        // A list, not three buttons: to the client its left button is the same as closing the window, and who closes it has chosen nothing.
        string[] weapon = profession.Name == "brawler" ? ["survival_knife_button", "wooden_staff_button", "heavy_axe_button"]
            : ["cdef_pistol_button", "cdef_carbine_button", "cdef_rifle_button"];
        if (await ChooseFrom(Text(key), weapon) is not (false, >= 0 and int chosen))
        {
            return;                                             // the menu has it again
        }
        IReadOnlyList<Reward> weapons = profession.Quest.Rewards(step);
        if (!Player.HasRoomFor(1) || chosen >= weapons.Count)
        {
            await Ask(Text("inventory_full"), "thank_you_button");
            return;
        }
        if (await profession.Quest.Advance(Player, step + 1, weapons[chosen]))
        {
            await ShowTask(profession, false);
        }
    }

    // The tasks he is at now that want to see one of these.
    private IReadOnlyList<(Profession, HelperTask, QuestProgress)> Open(params Wants[] wants)
    {
        if (!mLoaded || mState is State.Gone or State.None)
        {
            return [];
        }
        List<(Profession, HelperTask, QuestProgress)> open = [];
        foreach (Profession profession in HelperRules.Professions)
        {
            if (profession.Quest.Of(Player) is { State: QuestState.Active } on && profession.At(on.Step) is { } task && wants.Contains(task.Wants) && !mFinishing.Contains(profession)
                && Player.HasSkill(profession.Novice))
            {
                open.Add((profession, task, on));
            }
        }
        return open;
    }

    private void Count(Profession profession, ulong what = HelperRules.Done, int by = 1)
    {
        profession.Quest.Count(Player, what, by);
        Look(profession);
    }

    private void CountOnce(Profession profession, ulong what)
    {
        profession.Quest.CountOnce(Player, what);
        Look(profession);
    }

    /// <summary>Whether it is enough. Asked again when he comes into the zone: it has been counted, but the zone may have gone down before it was paid.</summary>
    private void Look(Profession profession)
    {
        if (profession.Quest.Of(Player) is { State: QuestState.Active } on && profession.At(on.Step) is { IsPaid: true } task && HelperRules.Counted(task, on.Counts) >= settings.Goal(task)
            && !mFinishing.Contains(profession) && Player.HasSkill(profession.Novice))
        {
            _ = Finish(profession, on.Step);
        }
    }

    public void Simply(Wants wants)
    {
        foreach ((Profession profession, _, _) in Open(wants))
        {
            Count(profession);
        }
    }

    public void Used(string special, ulong target) => mUsed[special.ToLowerInvariant()] = (target, World.Time);

    /// <summary>He had a share in it. The special that has killed is told after the kill itself: it is known with the next tick.</summary>
    public async Task Killed(ulong creature, string experience)
    {
        if (Open(Wants.Kill).Count == 0)
        {
            return;
        }
        await Delay(TimeSpan.Zero);
        foreach ((Profession profession, HelperTask task, _) in Open(Wants.Kill))
        {
            if (HelperRules.Helps(task, mUsed, creature, World.Time, TimeSpan.FromSeconds(settings["special_seconds"])))
            {
                profession.Quest.Count(Player, HelperRules.KindOf(experience));
                Count(profession);
            }
        }
    }

    public void Harvested(string kind, int amount)
    {
        Simply(Wants.Harvest);
        if (amount > 0 && kind is "hide" or "bone")
        {
            foreach ((Profession profession, HelperTask task, _) in Open(Wants.HideAndBone, Wants.Hides))
            {
                Count(profession, kind == "hide" ? HelperRules.Hide : HelperRules.Bone, amount);
            }
        }
    }

    public void Crafted(int type, bool practice)
    {
        foreach ((Profession profession, HelperTask task, _) in Open(Wants.Craft))
        {
            if (task.Items.Contains(type) && (!practice || task.Practice))
            {
                Count(profession);
            }
        }
    }

    public void Surveyed(ResourceKinds resources, string kind)
    {
        foreach ((Profession profession, HelperTask task, _) in Open(Wants.Survey))
        {
            if (resources.Is(kind, task.What[0]))
            {
                Count(profession);
            }
        }
    }

    public void Sampled(ResourceKinds resources, string kind, string resource, int amount)
    {
        foreach ((Profession profession, HelperTask task, _) in Open(Wants.Sample))
        {
            if (amount > 0 && resources.Is(kind, task.What[0]))
            {
                Count(profession, HelperRules.Resource(resource), amount);
            }
        }
    }

    public void Flourished()
    {
        foreach ((Profession profession, _, _) in Open(Wants.Flourish))
        {
            profession.Quest.Count(Player, HelperRules.KindOf(Player.Performing is { Music: true } ? "music" : "dance"));
            Count(profession);
        }
    }

    /// <summary>His own head: hair, or what his kind has instead.</summary>
    public void Restyled(ulong customer, string changed)
    {
        if (customer == Player.Id && changed.Split(' ').Any(c => c is "hair" or "hair_style"))
        {
            Simply(Wants.Restyle);
        }
    }

    public void Diagnosed(ulong patient)
    {
        if (patient != Player.Id)
        {
            Simply(Wants.Diagnose);
        }
    }

    public void Tended(ulong patient, bool tended)
    {
        if (!tended || patient == Player.Id)
        {
            return;
        }
        foreach ((Profession profession, HelperTask task, _) in Open(Wants.Tend, Wants.TendMany))
        {
            if (task.Wants == Wants.TendMany)
            {
                CountOnce(profession, patient);
            }
            else if (task.What.Contains(Player.Place))
            {
                Count(profession);
            }
        }
    }

    // Who has watched or listened for a while, to him or to somebody he performs with. Each once.
    private void CountGuests(Profession profession, QuestProgress on)
    {
        if (Player.Performing is not { } performance)
        {
            mGuests.Clear();
            return;
        }
        HashSet<ulong> band = [Player.Id, .. Player.Band.Where(m => m.Performing is { } other && other.Music == performance.Music).Select(m => m.Id)];
        HashSet<ulong> there = [.. World.Players.Where(p => !band.Contains(p.Id) && band.Contains(p.Attends(performance.Music))).Select(p => p.Id)];
        foreach (ulong gone in mGuests.Keys.Except(there).ToArray())
        {
            mGuests.Remove(gone);
        }
        foreach (ulong guest in there)
        {
            if (!mGuests.TryAdd(guest, World.Time) && World.Time - mGuests[guest] >= TimeSpan.FromSeconds(settings["listen_seconds"]) && on.Counted(HelperRules.Guest(guest, performance.Music)) == 0)
            {
                CountOnce(profession, HelperRules.Guest(guest, performance.Music));
            }
        }
    }

    //=========================
    // what they bring
    //=========================

    private async Task Finish(Profession profession, int step)
    {
        if (!mFinishing.Add(profession))
        {
            return;
        }
        try
        {
            while (Player.InCombat || Player.IsDead || Player.IsIncapacitated)
            {
                await Delay(Beat);
            }
            if (profession.Quest.Of(Player) is not { State: QuestState.Active } on || on.Step != step || profession.At(step) is not { } task || mState is State.Gone or State.None)
            {
                return;
            }
            bool skipped = task.Wants == Wants.Restyle && HelperRules.CantBeStyled(Player.Species), last = step == profession.Last;
            // in each profession but the first more credits in place of the vehicle
            bool further = last && HelperRules.Professions.Any(p => p != profession && p.Quest.Of(Player) is { TimesDone: > 0 });
            string shown = task.Wants == Wants.Entertain ? HelperRules.ArtOf(on.Counts) : HelperRules.Shown(on.Counts);
            IReadOnlyList<Reward> rewards = profession.Quest.Rewards(step);
            Reward? credits = rewards.Where(r => r.Kind == RewardKind.Bank).OrderBy(r => r.Amount).ElementAtOrDefault(skipped ? 0 : last && !further ? 0 : rewards.Count(r => r.Kind == RewardKind.Bank) - 1);
            Reward[] chosen = [.. rewards.Where(r => r.Chosen && (r == credits || r.Kind == RewardKind.Experience && r.What == shown))];
            if (!await (last ? profession.Quest.Finish(Player, chosen) : profession.Quest.Advance(Player, step + 1, chosen)))
            {
                return;
            }

            bool paid = credits is { Amount: > 0 };
            Player.Tell(new Message(Texts, $"task_complete_{(paid ? "reward" : "no_reward")}_0{Random.Shared.Next(1, 6)}") { You = mName, Target = profession.Title, Number = credits?.Amount ?? 0 });
            if (!last)
            {
                await Equip(profession, step + 1);
            }
            await Owe();
            bool given = await GiveOwed(false);
            if (paid)
            {
                Player.Tell(new Message("base_player", "bank_success"));
            }
            if (mState == State.Back)
            {
                Become(State.Here);
                GiveDevice(true);
            }
            _ = InTurn(() => TellNext(profession, last, given));
        }
        finally
        {
            mFinishing.Remove(profession);
        }
    }

    private async Task TellNext(Profession profession, bool last, bool given)
    {
        if (!await Comes())
        {
            return;                                             // its menu has all that
        }
        if (!given && await Ask(Text("inventory_full"), "thank_you_button") == null)
        {
            return;
        }
        if (last)
        {
            await Ask(Text(profession.Name + "_quest_complete"), "thank_you_button");
        }
        else
        {
            await ShowTask(profession, false);
        }
    }

    // Each gift is a quest with one step: taken, it is owed; done, he has it. The same call twice owes nothing twice.
    private sealed record Gift(string Quest, params string[] Says)
    {
        public Quest Owed { get; } = new("helper_" + Quest);
    }

    private static readonly Gift Fireworks = new("fireworks", "completed_first_task", "given_fireworks"), Cloning = new("cloning", "completed_second_task", "given_cloning_coupon"),
        Travel = new("travel", "completed_third_task", "given_travel_coupon"), Vehicle = new("vehicle", "completed_first_profession", "given_vehicle_coupon");

    // What one needs for a task, if he has none (items by family and type).
    private static readonly (string Profession, int Step, int Family, int Type, Gift Gift)[] Tools =
    [
        ("artisan", 1, 1, 7, new("artisan_survey", "given_survey_device")),
        ("artisan", 1, 3, 12, new("artisan_crafting", "given_crafting_tool")),
        ("scout", 1, 3, 12, new("scout_crafting", "given_crafting_tool")),
        ("medic", 1, 3, 12, new("medic_crafting", "given_crafting_tool")),
        ("entertainer", 1, 11, 1313, new("entertainer_horn", "given_slitherhorn")),
        ("scout", 5, 25, 1970, new("scout_camp")),
        ("medic", 5, 0, 0, new("medic_resources"))
    ];

    private static readonly Gift[] Gifts = [Fireworks, Cloning, Travel, Vehicle, .. Tools.Select(t => t.Gift)];

    private async Task Equip(Profession profession, int step)
    {
        foreach ((string name, int at, int family, int type, Gift gift) in Tools)
        {
            if (name == profession.Name && at == step && (family == 0 || !Player.Has(family, type)))
            {
                await gift.Owed.Start(Player);
            }
        }
    }

    private async Task Owe()
    {
        int tasks = HelperRules.Professions.Sum(p => p.Quest.Of(Player) is { } on ? p.Paid(on.Step, on.TimesDone > 0) : 0);
        foreach ((Gift gift, bool due) in ((Gift, bool)[])[(Fireworks, tasks >= 1), (Cloning, tasks >= 2), (Travel, tasks >= 3),
            (Vehicle, HelperRules.Professions.Any(p => p.Quest.Of(Player) is { TimesDone: > 0 }))])
        {
            if (due && gift.Owed.CanStart(Player))
            {
                await gift.Owed.Start(Player);
            }
        }
    }

    /// <summary>What he still has to get. False, and it stays owed, if his inventory is full; <paramref name="says"/>: the droid tells him so.</summary>
    private async Task<bool> GiveOwed(bool says = true)
    {
        bool given = await Give();
        if (!given && says)
        {
            await Ask(Text("inventory_full"), "thank_you_button");
        }
        return given;
    }

    private async Task<bool> Give()
    {
        if (mGiving)
        {
            return true;                                        // it is at it
        }
        mGiving = true;
        try
        {
            await Owe();
            bool first = true;
            foreach (Gift gift in Gifts.Where(g => g.Owed.StepOf(Player) != 0))
            {
                if (!first)
                {
                    await Delay(TimeSpan.FromSeconds(1));       // the one before is still on its way into the inventory, and takes room
                }
                first = false;
                if (!Player.HasRoomFor(gift.Owed.MostThings(1)))
                {
                    return false;
                }
                if (await gift.Owed.Finish(Player))
                {
                    foreach (string text in gift.Says)
                    {
                        Player.Tell(new Message(Texts, text));
                    }
                }
            }
            return true;
        }
        finally
        {
            mGiving = false;
        }
    }

    //=========================
    // the voucher for a ticket
    //=========================

    public async Task BuyTicket(int price, bool money)
    {
        int? pressed = await AskAs(Text("travel_coupon"), money ? $"{Text("travel_coupon_use_text_option")} {price}" : Text("travel_coupon_use_text_no_money"),
            money ? ["travel_coupon_use_coupon_button", "travel_coupon_pay_credits_button", "travel_coupon_cancel_button"] : ["travel_coupon_use_coupon_button", "travel_coupon_cancel_button"]);
        Player.BuyTicket(pressed switch { 0 => TicketFor.Voucher, 1 when money => TicketFor.Credits, _ => TicketFor.Nothing });
    }
}
