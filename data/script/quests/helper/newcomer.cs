namespace Scripts.Quests.Helper;

/// <summary>
/// One player and his helper droid: when it comes, what it says and asks, his tasks, and what they bring. Tasks, pay and gifts are quests (docs/QUESTS.md): what is
/// done, counted, paid and owed is in the database at once, and nothing is given twice.
/// </summary>
internal sealed partial class Newcomer(Player player, HelperSettings settings) : PlayerScript(player)
{
    public const string Texts = "new_player";
    private const string Menu = "pet/pet_menu";

    // The planets with a ground to roll on: in space and in the worlds of the dungeons it doesn't come by itself.
    private const uint Planets = 10;
    private const int SaveEvery = 300;                           // seconds: so often what may be lost in a crash is written down
    private const int Hour = 3600;
    private static readonly TimeSpan Beat = TimeSpan.FromSeconds(2), Peace = TimeSpan.FromSeconds(10), Patience = TimeSpan.FromMinutes(5);

    private enum State { None, Here, Back, Gone }

    private State mState;
    private string mName = "";
    private bool mOlder, mGreeted, mOut, mLoaded;
    private int mPlayed;
    private long mRemindAt, mSeen;

    private readonly List<Profession> mLearned = [];
    private TimeSpan mFightOver;                                // since then there is peace; zero: he fights
    private TaskCompletionSource? mOpen;                        // the window that is open
    private Task mTalk = Task.CompletedTask;

    private static long Now => DateTimeOffset.UtcNow.ToUnixTimeSeconds();
    private static bool OnPlanet => World.PlanetId < Planets;
    private bool HasDroid => mState == State.Here;

    private IEnumerable<Profession> Mine => HelperRules.Professions.Where(p => Player.HasSkill(p.Novice));
    private IEnumerable<Profession> Unfinished => Mine.Where(p => p.Quest.Of(Player) is not { TimesDone: > 0 });

    //=========================
    // his line in the database
    //=========================

    protected override async Task Run()
    {
        while (!Player.IsReady || !QuestBook.IsReady(Player))
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        IReadOnlyList<Row> rows = await Db.Query($"SELECT name, state, older, greeted, played, seen_at, was_out, remind_at FROM {Droids} WHERE character_id = {Player.Id}");
        long seen = 0;
        bool isNew = rows.Count == 0;
        if (!isNew)
        {
            Row row = rows[0];
            (mName, mState, mOlder, mGreeted, mPlayed, seen, mOut, mRemindAt) = (row.Text(0), Enum.Parse<State>(row.Text(1), true), row.Int(2) != 0, row.Int(3) != 0, row.Int(4),
                (long)row.Id(5), row.Int(6) != 0, (long)row.Id(7));
        }
        else if (OnPlanet)
        {
            (mName, mState) = (NewName(), State.Here);
            await Db.Query($"INSERT IGNORE INTO {Droids} (character_id, name, state, seen_at) VALUES ({Player.Id}, {mName}, {"here"}, {Now})");
        }
        else
        {
            return;                                             // he hasn't arrived anywhere yet
        }
        mLoaded = true;
        bool login = isNew || Now - seen > settings["away_minutes"] * 60;
        mSeen = Now;
        SaveSeen();

        bool back = login && mState == State.Back;
        if (back)
        {
            Become(State.Here);
        }
        if (HasDroid)
        {
            GiveDevice(isNew || back);
        }
        if (OnPlanet)
        {
            foreach (Profession profession in Mine)
            {
                Look(profession);
            }
            if (HasDroid)
            {
                foreach (Profession profession in Mine)
                {
                    await Equip(profession, profession.Quest.StepOf(Player));       // the zone may have gone down just before
                }
                _ = GiveOwed(false);
            }
            if (HasDroid && login)
            {
                _ = Meet(isNew || back);
            }
        }
        if (!isNew && mLearned.Count > 0)
        {
            _ = Joins(mLearned[0]);
        }
        mLearned.Clear();

        TimeSpan saved = World.Time, looked = World.Time;
        while (true)
        {
            await Delay(Beat);
            if (World.Time - saved >= TimeSpan.FromSeconds(SaveEvery))
            {
                saved = World.Time;
                SaveSeen();
            }
            if (OnPlanet && mState != State.Gone && Player.IsConnected)
            {
                LookAround();
                if (World.Time - looked >= TimeSpan.FromMinutes(1))
                {
                    looked = World.Time;
                    foreach (Profession profession in Mine)
                    {
                        Look(profession);                       // the database has refused it before
                    }
                }
            }
        }
    }

    /// <summary>"R2-K9 (a helper R2 unit)": a letter and a digit by chance, and what the client calls them (mob/creature_names, nhelper_droid).</summary>
    private static string NewName()
    {
        string name = $"R2-{(char)('A' + Random.Shared.Next(26))}{Random.Shared.Next(10)}";
        return name == "R2-D2" ? NewName() : name + " (a helper R2 unit)";      // that one has another master
    }

    private void Become(State state)
    {
        mState = state;
        Db.Execute($"UPDATE {Droids} SET state = {state.ToString().ToLowerInvariant()}, name = {mName} WHERE character_id = {Player.Id}");
    }

    private static Db.Name Droids => Db.Table("helper_droids");

    private void SaveSeen()
    {
        if (!mLoaded)
        {
            return;
        }
        // how long he has played is asked for only once: when he sends it away
        int enough = settings["returns_hours"] * Hour, since = (int)Math.Clamp(Now - mSeen, 0, 2 * SaveEvery);
        mSeen = Now;
        mPlayed = Math.Min(enough, mPlayed + since);
        Db.Execute($"UPDATE {Droids} SET seen_at = {Now}, played = {mPlayed} WHERE character_id = {Player.Id}");
    }

    public void Leaves() => SaveSeen();

    //=========================
    // it comes and goes
    //=========================

    private void GiveDevice(bool tells)
    {
        if (!Player.GiveHelper(mName))
        {
            Log($"no room in the datapad of {Player.Id} for {mName}");
            return;
        }
        if (tells)
        {
            Player.Tell(new Message(Menu, "device_added"));
        }
    }

    /// <summary>It wants to be beside him from now on; false if it couldn't come in a while.</summary>
    private async Task<bool> Comes()
    {
        SetOut(true);
        TimeSpan until = World.Time + Patience;
        while (!Player.CallHelper())
        {
            if (World.Time > until || !mOut || !HasDroid)
            {
                return false;
            }
            await Delay(Beat);
        }
        return true;
    }

    private void SetOut(bool isOut)
    {
        if (mOut != isOut)
        {
            mOut = isOut;
            Db.Execute($"UPDATE {Droids} SET was_out = {(isOut ? 1 : 0)} WHERE character_id = {Player.Id}");
        }
    }

    public void Called() => SetOut(true);

    public void Stored(string why)
    {
        if (why == "hand")
        {
            SetOut(false);
        }
        else
        {
            mOpen?.TrySetResult();                              // his client has forgotten the window
        }
    }

    public void Destroyed()
    {
        SaveSeen();
        SetOut(false);
        mOpen?.TrySetResult();
        Become(mOlder || mPlayed >= settings["returns_hours"] * Hour ? State.Gone : State.Back);
    }

    // What nobody tells: he is out of a fight, in a cantina, somebody has watched him for a while, his droid can be beside him again, it is time to ask once more.
    private void LookAround()
    {
        mFightOver = Player.InCombat ? default : mFightOver == default ? World.Time : mFightOver;
        if (mFightOver != default && World.Time - mFightOver >= Peace)
        {
            foreach (string old in mUsed.Where(u => World.Time - u.Value.At >= Peace).Select(u => u.Key).ToArray())
            {
                mUsed.Remove(old);                              // it was for another fight
            }
        }
        if (HasDroid && mOut && Player.Helper == null)
        {
            Player.CallHelper();
        }
        foreach ((Profession profession, HelperTask task, QuestProgress on) in Open(Wants.Place, Wants.Entertain))
        {
            if (task.Wants == Wants.Entertain)
            {
                CountGuests(profession, on);
            }
            else if (task.What.Contains(Player.Place))
            {
                Count(profession);
            }
        }
        if (HasDroid && mRemindAt != 0 && Now >= mRemindAt && !Player.InCombat && !Player.IsMounted && !Player.HasWindow)
        {
            Remind(false);
            if (Unfinished.Any())
            {
                _ = InTurn(() => OfferList("droid_periodic_check_end"));
            }
        }
    }

    //=========================
    // what it says
    //=========================

    private static string Text(string key) => $"@{Texts}:{key}";

    // One after the other: two tasks can be over with the same blow.
    private async Task InTurn(Func<Task> talk)
    {
        Task before = mTalk;
        TaskCompletionSource over = new();
        mTalk = over.Task;
        try
        {
            await before;
            await talk();
        }
        finally
        {
            over.TrySetResult();
        }
    }

    /// <summary>
    /// A window with one to three buttons: the number of the one he has pressed, null if another took its place. Closing it is the last button if that is a "no" (it is the same for
    /// the client), else -1.
    /// </summary>
    private Task<int?> Ask(string text, params string[] buttons) => AskAs(mName, text, buttons);

    private async Task<int?> AskAs(string title, string text, string[] buttons)
    {
        mOpen?.TrySetResult();
        TaskCompletionSource replaced = mOpen = new();

        // the first answer is on the right, as in all the client's windows
        string[] parts = buttons switch { [_] => ["btnOk"], [_, "help_now_button"] => ["btnOk", "btnRevert"], [_, _] => ["btnOk", "btnCancel"], _ => ["btnOk", "btnRevert", "btnCancel"] };
        Window window = new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", title).Set("Prompt.lblPrompt", "Text", text).Set("", "Size", "480,320");
        foreach (string part in (string[])["btnCancel", "btnRevert", "btnOk"])
        {
            int button = Array.IndexOf(parts, part);
            window.Set(part, "Visible", button >= 0 ? "true" : "false");
            if (button >= 0)
            {
                window.Set(part, "Text", Text(buttons[button]));
            }
        }
        window.On("", Window.Ok).On("", Window.Cancelled).On("btnRevert", Window.Pressed);

        Task<WindowAnswer?> shown = Show(Player, window);
        if (await Task.WhenAny(shown, replaced.Task) != shown)
        {
            return null;
        }
        WindowAnswer? answer = await shown;
        if (mOpen == replaced)
        {
            mOpen = null;
        }
        return answer == null ? null : Array.IndexOf(parts, answer.Event switch { 0 => "btnOk", 1 => "btnCancel", _ => "btnRevert" });
    }

    private void Greet() => Player.Helper?.Say(new Message(Texts, $"general_greeting_prose_0{Random.Shared.Next(1, 4)}") { Other = Player.Name }, Player);

    private string Greeting(string end) => $"{Text($"droid_greeting_begin_0{Random.Shared.Next(1, 4)}")} {Player.Name}{(end == "droid_prompt_end" ? "" : ".")} {Text(end)}";

    /// <summary>He is there: for the first time, or again after a while.</summary>
    private async Task Meet(bool arrives)
    {
        bool first = !mGreeted;
        if (!arrives && !first && !Unfinished.Any() && !mOut)
        {
            return;                                             // it has nothing to say, and he has put it away
        }
        Remind(false);
        await Delay(TimeSpan.FromSeconds(settings["greets_after_seconds"]));
        if (!await Comes())
        {
            return;
        }
        Greet();
        if (!Unfinished.Any())
        {
            return;
        }
        if (!first)
        {
            await InTurn(() => OfferList("droid_prompt_end"));
            return;
        }
        HasMet();
        await InTurn(async () =>
        {
            switch (await Ask(Greeting("droid_greeting_end"), "yes_please_button", "not_now_button"))
            {
                case 0 when Unfinished.Skip(1).Any():
                    await OfferList("droid_prompt_end");
                    break;
                case 0 when Unfinished.FirstOrDefault() is { } only:
                    await Attend(only);
                    break;
                case 1:
                    await Later("delayed_accepting_quest");
                    break;
            }
        });
    }

    private void HasMet()
    {
        if (!mGreeted)
        {
            mGreeted = true;
            Db.Execute($"UPDATE {Droids} SET greeted = 1 WHERE character_id = {Player.Id}");
        }
    }

    /// <summary>A list; whether another window took its place, and the line that he has chosen.</summary>
    private async Task<(bool, int?)> ChooseFrom(string text, IEnumerable<string> lines, string chooseOne = "")
    {
        mOpen?.TrySetResult();
        TaskCompletionSource replaced = mOpen = new();
        Task<int?> choice = Choose(Player, mName, text, lines.Select(Text), Text("default_okay_button"), Text("default_cancel_button"), chooseOne);
        return await Task.WhenAny(choice, replaced.Task) != choice ? (true, null) : (false, await choice);
    }

    private async Task OfferList(string end)
    {
        bool again = end == "droid_periodic_check_end";
        if (!await Comes())
        {
            return;
        }
        Profession[] professions = [.. Unfinished];
        (bool replaced, int? chosen) = await ChooseFrom(Greeting(end), professions.Select(p => $"submenu_{p.Name}"), Text("listbox_no_selection"));
        if (replaced)
        {
            return;                                             // he has used the menu instead
        }
        if (chosen is { } line && line >= 0 && line < professions.Length)
        {
            await Attend(professions[line]);
        }
        else if (Player.Exists)
        {
            await Later("refused_quest_help", !again);
        }
    }

    // It asks once more after a while, but doesn't make a habit of it.
    private async Task Later(string text, bool reminds = true)
    {
        Remind(reminds);
        await Ask(Text(text), "thank_you_button");
    }

    private void Remind(bool reminds)
    {
        long at = reminds ? Now + settings["asks_again_minutes"] * 60 : 0;
        if (at != mRemindAt)
        {
            mRemindAt = at;
            Db.Execute($"UPDATE {Droids} SET remind_at = {at} WHERE character_id = {Player.Id}");
        }
    }

    /// <summary>A trainer has taught him a profession that it knows. Of several at once it speaks about the first, the others are in its menu.</summary>
    public void Learned(string skill)
    {
        if (HelperRules.ByNovice(skill) is not { } profession)
        {
            return;
        }
        mLearned.Add(profession);
        if (mLoaded && mLearned.Count == 1)
        {
            _ = Joins(profession);
        }
    }

    /// <summary>He has asked the test server's terminal for one.</summary>
    public void Wanted()
    {
        if (mLoaded && !HasDroid)
        {
            mName = mName == "" ? NewName() : mName;
            Become(State.Here);
            GiveDevice(true);
            _ = Meet(true);
        }
    }

    private async Task Joins(Profession profession)
    {
        bool arrives = !HasDroid;
        if (arrives)
        {
            mName = mName == "" ? NewName() : mName;
            Become(State.Here);
            GiveDevice(true);
            await Delay(TimeSpan.FromSeconds(settings["greets_after_seconds"]));
        }
        else
        {
            await Delay(TimeSpan.FromSeconds(1));
        }
        mLearned.Clear();
        if (!OnPlanet || !await Comes())
        {
            return;
        }
        if (arrives)
        {
            Greet();
        }
        if (profession.Quest.Of(Player) is { TimesDone: > 0 })
        {
            return;                                             // he has done all that before
        }
        HasMet();
        Remind(false);
        await InTurn(async () =>
        {
            switch (await Ask(Text(profession.Name + "_added"), "lets_start_button", "not_now_button"))
            {
                case 0:
                    await Takes(profession);
                    break;
                case 1:
                    await Later("delayed_accepting_quest");
                    break;
            }
        });
    }

    /// <summary>An entry of its menu.</summary>
    public void Asked(string what)
    {
        if (!mLoaded)
        {
            return;
        }
        if (HelperRules.Of(what) is { } profession)
        {
            _ = Attend(profession);
            return;
        }
        switch (what)
        {
            case "options":
                Player.Tell(new Message(Menu, "helper_default_reminder"));
                break;
            case "quests":
                Player.Tell(new Message(Texts, "profession_quest_menus"));
                break;
            default:
                Player.OpenHolocron();
                break;
        }
    }
}
