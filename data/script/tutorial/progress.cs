namespace Scripts.Tutorial;

/// <summary>
/// What the player has done in the tutorial, recorded from the moment it
/// starts, so that a step can see that the player did it before the script got
/// there instead of waiting for it again; and the prompts, which never talk
/// over each other.
/// </summary>
internal abstract class ProgressScript(Player player) : PlayerScript(player)
{
    // What the client reports when asked. Each request gets one report, so a
    // report is asked for again once it arrives.
    private static readonly string[] clientReports =
        ["zoomCamera", "closeHolocron", "openInventory", "closeInventory", "openCharacterSheet", "closeCharacterSheet", "openStatMigration"];

    private static readonly TimeSpan tick = TimeSpan.FromMilliseconds(250);

    private readonly HashSet<string> mReports = [], mPending = [];
    private readonly Dictionary<ulong, int> mTaken = [];
    private readonly HashSet<ulong> mOpened = [], mClosed = [], mTalking = [], mTalked = [], mDied = [], mUsed = [];
    private readonly List<string> mSaid = [];
    private TimeSpan mNow, mBusyUntil;          // the waiting done here; when the prompt that plays ends

    protected bool InventoryOpen { get; private set; }
    protected bool Chatted { get; private set; }
    protected bool FoodExamined { get; private set; }
    protected bool Ate { get; private set; }
    protected bool Cloned { get; private set; }
    protected bool HasInsured { get; private set; }

    protected bool Reported(string action) => mReports.Contains(action);
    /// <summary>To see the next one.</summary>
    protected void Forget(string action) => mReports.Remove(action);
    protected bool Opened(ulong container) => mOpened.Contains(container);
    protected bool Closed(ulong container) => mClosed.Contains(container);
    protected int TakenFrom(ulong container) => mTaken.GetValueOrDefault(container);
    /// <summary>A conversation was begun, and ended.</summary>
    protected bool Talking(WorldObject npc) => mTalking.Contains(npc.Id);
    protected bool Talked(WorldObject npc) => mTalked.Contains(npc.Id);
    protected bool Died(WorldObject creature) => mDied.Contains(creature.Id);
    protected bool Used(WorldObject terminal) => mUsed.Contains(terminal.Id);
    protected bool HasSaid(string words) => mSaid.Any(text => text.Contains(words, StringComparison.OrdinalIgnoreCase));
    protected void ForgetSaid() => mSaid.Clear();

    /// <summary>Whether the player is past the step this is at: its waits end, its prompts are skipped.</summary>
    protected virtual bool Skipped => false;

    /// <summary>Several times a second, whatever is waited for.</summary>
    protected virtual void Tick() { }

    protected void Record()
    {
        // events about the player, and those the player caused
        void About(string name, Action<ScriptEvent> handler) => On(name, handler, Player.Id);
        void By(string name, Action<ScriptEvent> handler) => On(name, e =>
        {
            if (e.Source == Player.Id)
            {
                handler(e);
            }
        });

        About("client_report", e =>
        {
            string action = e.Text("action");
            mReports.Add(action);
            mPending.Add(action);
            InventoryOpen = action switch { "openInventory" => true, "closeInventory" => false, _ => InventoryOpen };
        });
        About("player_chat", e =>
        {
            Chatted = true;
            mSaid.Add(e.Text("text"));
        });
        // The tutorial's creatures are the player's own, whoever ends them.
        On("creature_died", e => { mDied.Add(e.Subject); });
        By("object_used", e => mUsed.Add(e.Subject));
        By("container_opened", e => mOpened.Add(e.Subject));
        By("container_closed", e => mClosed.Add(e.Subject));
        By("item_transferred", e => mTaken[(ulong)e.Number("from_container")] = TakenFrom((ulong)e.Number("from_container")) + 1);
        By("conversation_started", e => mTalking.Add(e.Subject));
        By("conversation_ended", e => mTalked.Add(e.Subject));
        By("inventory_item_examined", e => FoodExamined |= e.Number("food") == 1);
        By("food_eaten", _ => Ate = true);
        By("clone_saved", _ => Cloned = true);
        By("items_insured", _ => HasInsured = true);
        foreach (string report in clientReports)
        {
            Player.AskFor(report);
        }
    }

    // Ask the client again for the reports that came in.
    private void AskAgain()
    {
        foreach (string report in mPending)
        {
            Player.AskFor(report);
        }
        mPending.Clear();
    }

    protected async Task Sleep(double seconds)
    {
        for (TimeSpan left = TimeSpan.FromSeconds(seconds); left > TimeSpan.Zero;)
        {
            TimeSpan step = left < tick ? left : tick;
            AskAgain();
            await Delay(step);
            mNow += step;
            left -= step;
            Tick();
        }
        AskAgain();
    }

    /// <summary>Until the prompt that plays has ended.</summary>
    protected async Task Quiet()
    {
        while (mNow < mBusyUntil)
        {
            await Sleep(tick.TotalSeconds);
        }
    }

    /// <summary>
    /// A text of newbie_tutorial/system_messages with its sound (0: none) and
    /// how many seconds that plays. Waits for the one before.
    /// </summary>
    protected async Task Say(string message, int sound = 0, double seconds = 0)
    {
        if (Skipped)
        {
            return;
        }
        await Quiet();
        Player.Tell($"@newbie_tutorial/system_messages:{message}");
        if (sound != 0)
        {
            Player.Play(sound);
        }
        mBusyUntil = mNow + TimeSpan.FromSeconds(seconds);
    }

    protected Task Until(Func<bool> done) => Until(done, null, 0, 0);

    /// <summary>
    /// Waits until something is so. The player is reminded after having had
    /// some seconds to do it once the prompt was over, and then every so many.
    /// </summary>
    protected async Task Until(Func<bool> done, Func<Task>? remind, double first, double every)
    {
        TimeSpan idle = TimeSpan.Zero, next = TimeSpan.FromSeconds(first);
        while (!done() && !Skipped)
        {
            await Sleep(tick.TotalSeconds);
            // only what was wholly after the prompt
            if (mNow - tick >= mBusyUntil)
            {
                idle += tick;
            }
            if (remind != null && idle >= next)
            {
                await remind();
                (idle, next) = (TimeSpan.Zero, TimeSpan.FromSeconds(every));
            }
        }
    }
}
