using System.Globalization;
using System.Numerics;

namespace Scripts.Games;

/// <summary>What the wheel of a Jubilee Wheel has on it, and what the bets on it pay.</summary>
internal static class Jubilee
{
    public const int OnANumber = 37, OnHalf = 2;

    // In the order in which they stand on the wheel. Red and black take turns.
    private static readonly string[] mWheel =
    [
        "0", "28", "9", "26", "30", "11", "7", "20", "32", "17", "5", "22", "34", "15", "3", "24", "36", "13", "1", "00", "27", "10", "25", "29", "12", "8", "19", "31", "18", "6", "21", "33", "16", "4", "23", "35", "14", "2"
    ];

    private static readonly string[] mHalves = ["red", "black", "even", "odd", "low", "high"];

    public static string Spin() => mWheel[Random.Shared.Next(mWheel.Length)];

    /// <summary>One of those beside it, or itself: where the selector seems to stop before it does.</summary>
    public static string Near(string number) => mWheel[(Array.IndexOf(mWheel, number) + Random.Shared.Next(-2, 3) + mWheel.Length) % mWheel.Length];

    public static string ColorOf(string number) => number is "0" or "00" ? "green" : Array.IndexOf(mWheel, number) % 2 == 0 ? "red" : "black";

    /// <summary>What can be bet on, as it is written here: null if it is nothing.</summary>
    public static string? Read(string what) =>
        what == "00" ? what : mHalves.Contains(what.ToLowerInvariant()) ? what.ToLowerInvariant()
        : int.TryParse(what, NumberStyles.None, CultureInfo.InvariantCulture, out int number) && number <= 36 ? number.ToString(CultureInfo.InvariantCulture) : null;

    /// <summary>How many times the bet comes back. Neither 0 nor 00 is one of the halves.</summary>
    public static int Pays(string bet, string number)
    {
        int value = int.Parse(number, CultureInfo.InvariantCulture);
        return bet switch
        {
            _ when bet == number => OnANumber,
            _ when value == 0 => 0,
            "red" or "black" => bet == ColorOf(number) ? OnHalf : 0,
            "even" => value % 2 == 0 ? OnHalf : 0,
            "odd" => value % 2 == 1 ? OnHalf : 0,
            "low" => value <= 18 ? OnHalf : 0,
            "high" => value > 18 ? OnHalf : 0,
            _ => 0
        };
    }
}

/// <summary>
/// The Lugjack machines and the Jubilee Wheels (docs/GAMBLING.md). A player joins one by its menu or with /joinGame, bets in its window or with /bet, and wins into his bank.
/// </summary>
[Script]
internal sealed class Gambling : Script
{
    private const string Texts = "gambling/default_interface", Lost = "Sorry, you did not win this round. Please try again.";
    private const int ItemUse = 20, ServerMenu = 68;
    // How far /bet reaches (command_table), and who goes further away has left.
    private const float Reach = 15;
    private const int MostReels = 3, MostOnOne = 10000;

    // What three equal numbers pay for one, two and three credits.
    private static readonly int[][] mPays = [[4, 8, 12], [50, 100, 150], [75, 150, 225], [100, 200, 300], [250, 500, 750], [500, 1000, 1500], [1000, 2000, 3000], [1500, 3000, 5000]];
    private static readonly TimeSpan mReel = TimeSpan.FromSeconds(4);
    // The seconds before a game at which the wheel says so; at the last of them no more bets are taken.
    private static readonly int[] mSays = [120, 89, 58, 27, 21, 15, 9, 3];
    private static readonly TimeSpan mSpins = TimeSpan.FromSeconds(10), mSlows = TimeSpan.FromSeconds(7), mStops = TimeSpan.FromSeconds(10), mAgain = TimeSpan.FromSeconds(10);

    private sealed class Machine(WorldObject thing, bool wheel)
    {
        public WorldObject Thing => thing;
        public bool IsWheel => wheel;
        public (string File, string Key) Name => ("gambling/game_n", wheel ? "roulette" : "slot_standard");
        public List<Guest> Guests { get; } = [];
        public bool Runs { get; set; }
        /// <summary>When the wheel starts to turn; null: it turns, and takes no bets.</summary>
        public TimeSpan? Starts { get; set; }
    }

    private sealed class Guest(Player player, Machine machine)
    {
        public Player Player => player;
        public Machine Machine => machine;
        /// <summary>At a wheel: what he has paid for, and what the database hasn't taken yet; only the first can win.</summary>
        public Dictionary<string, int> Bets { get; } = [];
        public Dictionary<string, int> Asked { get; } = [];
        /// <summary>How many rounds have been paid out since he came.</summary>
        public int Round { get; set; }
        public int Bet { get; set; }
        public bool Spins { get; set; }
        public bool Pays { get; set; }
        /// <summary>He was there when the wheel began to take bets, or before it stopped: he has to bet, or he goes.</summary>
        public bool CouldBet { get; set; }
        public Window? Table { get; set; }
    }

    private readonly Dictionary<ulong, Machine> mMachines = [];
    private readonly Dictionary<ulong, Guest> mGuests = [];

    private static Message Text(string key, Machine? machine = null) => machine == null ? new(Texts, key) : new(Texts, key) { OtherKey = machine.Name };

    protected override async Task Run()
    {
        List<(ulong Id, ulong Cell, bool Wheel, Vector3 At)> missing = [.. (await Db.Query($"SELECT id, cell_id, game, x, y, z FROM {Db.Table("gambling_machines")} WHERE planet_id = {World.PlanetId}"))
            .Select(r => (r.Id(0), r.Id(1), r.Text(2) == "wheel", new Vector3((float)r.Number(3), (float)r.Number(4), (float)r.Number(5))))];
        if (missing.Count == 0)
        {
            return;
        }
        On("object_used", e =>
        {
            if (mMachines.TryGetValue(e.Subject, out Machine? machine) && (int)e.Number("menu_id") is ItemUse or ServerMenu)
            {
                bool joined = mGuests.GetValueOrDefault(e.Source)?.Machine == machine;
                if (!joined)
                {
                    Join(new Player(e.Source), machine!);
                }
                else if ((int)e.Number("menu_id") == ServerMenu)
                {
                    Leave(mGuests[e.Source]);
                }
                else
                {
                    Table(mGuests[e.Source]);
                }
            }
        });
        On("command_used", e =>
        {
            Player player = new(e.Subject);
            switch (e.Text("command").ToLowerInvariant())
            {
                case "joingame":
                    if (!mGuests.ContainsKey(player.Id) && mMachines.Values.Where(m => IsAt(player, m)).MinBy(m => player.DistanceTo(m.Thing)) is { } nearest)
                    {
                        Join(player, nearest);
                    }
                    break;
                case "leavegame" when mGuests.TryGetValue(player.Id, out Guest? leaving):
                    Leave(leaving);
                    break;
                case "bet" when mGuests.TryGetValue(player.Id, out Guest? betting):
                    _ = Hear(betting, e.Text("parameters"));
                    break;
            }
        });
        On("player_left_zone", e =>
        {
            if (mGuests.TryGetValue(e.Subject, out Guest? gone))
            {
                Leave(gone);
            }
        });
        TimeSpan until = World.Time + TimeSpan.FromMinutes(15);
        while (true)
        {
            // Rooms come with their buildings, some time after the zone's start.
            if (missing.Count > 0 && World.Time < until)
            {
                foreach (var one in missing.Where(m => new WorldObject(m.Cell).Exists).ToArray())
                {
                    missing.Remove(one);
                    WorldObject thing = Put($"object/tangible/gambling/{(one.Wheel ? "wheel/shared_roulette" : "slot/shared_standard")}.iff", ("gambling/game_n", one.Wheel ? "roulette" : "slot_standard"),
                        new Place(one.Cell, one.At), $"@{Texts}:mnu_join", known: one.Id);
                    mMachines[thing.Id] = new Machine(thing, one.Wheel);
                }
            }
            await Delay(TimeSpan.FromSeconds(2));
            foreach (Guest guest in mGuests.Values.Where(g => !IsAt(g.Player, g.Machine)).ToArray())
            {
                Leave(guest);
            }
        }
    }

    private static bool IsAt(Player player, Machine machine) => player.Parent == machine.Thing.Parent && player.DistanceTo(machine.Thing) <= Reach;

    private void Join(Player player, Machine machine)
    {
        if (player.IsDead || !IsAt(player, machine))
        {
            return;
        }
        // One at a Lugjack at a time: our own choice. At a wheel there is room for everybody.
        if (!machine.IsWheel && machine.Guests.Count > 0)
        {
            player.Tell(new Message(Texts, "prose_station_full") { TargetKey = machine.Name });
            return;
        }
        if (mGuests.TryGetValue(player.Id, out Guest? elsewhere))
        {
            Leave(elsewhere);
        }
        Guest guest = new(player, machine);
        foreach (Guest other in machine.Guests)
        {
            other.Player.Tell(Text("prose_player_join_other") with { Target = player.Name });
        }
        machine.Guests.Add(guest);
        mGuests[player.Id] = guest;
        machine.Thing.SetMenu(player, $"@{Texts}:mnu_leave");
        player.Tell(Text("prose_player_join", machine));
        if (!machine.IsWheel)
        {
            _ = Choose(player, "Lugjack Payout Schedule", "Three equal numbers pay, for a bet of 1 / 2 / 3 credits:", mPays.Select((pays, number) => $"{number} {number} {number}:   {string.Join(" / ", pays)}"));
        }
        else if (!machine.Runs)
        {
            _ = Turn(machine);
            return;
        }
        else if (machine.Starts != null)
        {
            guest.CouldBet = true;
            player.Tell(Text("place_bets"));
        }
        Table(guest);
    }

    // What he has bet is lost.
    private void Leave(Guest guest)
    {
        if (!guest.Machine.Guests.Remove(guest))
        {
            return;
        }
        mGuests.Remove(guest.Player.Id);
        guest.Machine.Thing.SetMenu(guest.Player, "");
        if (guest.Table != null)
        {
            Close(guest.Player, guest.Table);
        }
        guest.Player.Tell(Text("prose_player_leave", guest.Machine));
        string name = guest.Player.Name;
        foreach (Guest other in guest.Machine.Guests)
        {
            other.Player.Tell(Text("prose_player_leave_other") with { Target = name });
        }
    }

    /// <summary>The window he bets in, always with what is so now.</summary>
    private async void Table(Guest guest)
    {
        Player player = guest.Player;
        if (guest.Table != null)
        {
            Close(player, guest.Table);
            guest.Table = null;
        }
        if (guest.Spins || (guest.Machine.IsWheel && guest.Machine.Starts == null))
        {
            return;
        }
        (string text, string middle, string right) = guest.Machine.IsWheel
            ? (Layout(guest, guest.Machine.Starts!.Value - World.Time), "", "@ui:refresh")
            : ($"Bet up to {MostReels} credits and spin the reels. Three equal numbers win.\n\nYour bet: {guest.Bet} of {MostReels}\nYour credits: {player.Cash}", "@ui:bet_one", guest.Bet == 0 ? "@ui:bet_max" : "@ui:spin");
        Window window = new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", $"@{guest.Machine.Name.File}:{guest.Machine.Name.Key}").Set("Prompt.lblPrompt", "Text", text)
            .Set("btnCancel", "Text", "@ui:quit").Set("btnOk", "Text", right).Set("btnRevert", "Visible", middle != "" ? "true" : "false");
        if (middle != "")
        {
            window.Set("btnRevert", "Text", middle);
        }
        window.On("", Window.Ok).On("", Window.Cancelled).On("btnRevert", Window.Pressed);
        guest.Table = window;
        WindowAnswer? answer = await Show(player, window);
        if (guest.Table != window)
        {
            return;
        }
        guest.Table = null;
        if (!mGuests.ContainsValue(guest) || answer == null)
        {
            return;
        }
        switch (answer.Event)
        {
            case 1:
                Leave(guest);
                break;
            case 0 when guest.Machine.IsWheel:
                Table(guest);
                break;
            case 0 when guest.Bet > 0:
                _ = Reels(guest);
                break;
            default:
                await BetReels(guest, answer.Event == 2 ? 1 : MostReels);
                break;
        }
    }

    private static string Layout(Guest guest, TimeSpan left) =>
        $"The next game begins in {Math.Max(0, (int)left.TotalSeconds)} seconds.\n\nYour bets: {(guest.Bets.Count == 0 ? "none" : string.Join(", ", guest.Bets.Select(b => $"{b.Value} on {b.Key}")))}\n\n"
        + $"/bet <credits> <what>, e.g. /bet 100 red or /bet 50 17, up to {MostOnOne} credits on each.\n\n0, 00 and 1 to 36 pay {Jubilee.OnANumber} to 1; red, black, even, odd, low (1 to 18) and high (19 to 36) pay {Jubilee.OnHalf} to 1.";

    private async Task Hear(Guest guest, string words)
    {
        string[] parts = words.Split(' ', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        if (!guest.Machine.IsWheel)
        {
            if (parts is not [string number] || !int.TryParse(number, NumberStyles.None, CultureInfo.InvariantCulture, out int credits) || credits < 1)
            {
                guest.Player.Tell(Text("bet_failed_amt"));
            }
            else if (guest.Bet + credits > MostReels)
            {
                guest.Player.Tell($"The Maximum bet for this station is {MostReels} credits.");
            }
            else
            {
                await BetReels(guest, credits);
            }
            return;
        }
        // "100 red", and "red 100" as well
        if (parts.Length == 2 && !int.TryParse(parts[0], out _))
        {
            Array.Reverse(parts);
        }
        if (parts.Length != 2 || !int.TryParse(parts[0], NumberStyles.None, CultureInfo.InvariantCulture, out int amount) || amount < 1 || Jubilee.Read(parts[1]) is not { } what)
        {
            guest.Player.Tell(Text("bet_failed_amt"));
        }
        else if (guest.Machine.Starts == null)
        {
            guest.Player.Tell(Text("bet_failed"));
        }
        else if (guest.Bets.GetValueOrDefault(what) + guest.Asked.GetValueOrDefault(what) + amount > MostOnOne)
        {
            guest.Player.Tell(new Message(Texts, "bet_above_max") { Number = MostOnOne });
        }
        else
        {
            int round = guest.Round;
            guest.Asked[what] = guest.Asked.GetValueOrDefault(what) + amount;
            bool paid = await Charge(guest, amount);
            if ((guest.Asked[what] -= amount) == 0)
            {
                guest.Asked.Remove(what);
            }
            if (paid && guest.Round == round)
            {
                guest.Bets[what] = guest.Bets.GetValueOrDefault(what) + amount;
            }
            else if (paid)
            {
                // The number was there before the money: that was no bet.
                await guest.Player.PayIntoBank(amount);
                guest.Player.Tell(Text("bet_failed"));
            }
            if (mGuests.ContainsValue(guest))
            {
                Table(guest);
            }
        }
    }

    private static async Task<bool> Charge(Guest guest, int credits)
    {
        guest.Pays = true;
        bool paid = await guest.Player.Charge(credits);
        guest.Pays = false;
        guest.Player.Tell(paid ? new Message("base_player", "prose_pay_success") { Number = credits, TargetKey = guest.Machine.Name } : Text("player_broke"));
        return paid;
    }

    private async Task BetReels(Guest guest, int credits)
    {
        credits = Math.Min(credits, MostReels - guest.Bet);
        if (guest.Spins || guest.Pays || credits < 1)
        {
            return;
        }
        if (await Charge(guest, credits))
        {
            guest.Bet += credits;
        }
        if (!mGuests.ContainsValue(guest))
        {
            return;
        }
        if (guest.Bet == MostReels)
        {
            await Reels(guest);
        }
        else
        {
            Table(guest);
        }
    }

    private async Task Reels(Guest guest)
    {
        if (guest.Spins)
        {
            return;
        }
        guest.Spins = true;
        Table(guest);       // it goes
        guest.Player.Tell("You activate the machine and the reels start spinning...");
        string[] line = ["Rolling...", "Rolling...", "Rolling..."];
        int[] numbers = [Random.Shared.Next(8), Random.Shared.Next(8), Random.Shared.Next(8)];
        for (int reel = 0; reel < numbers.Length; ++reel)
        {
            await Delay(mReel);
            line[reel] = $" {numbers[reel]} ";
            guest.Player.Tell($"Slot Machine Pay Line -- |{string.Join("| |", line)}| --");
        }
        // Who has left meanwhile has lost it.
        if (!mGuests.ContainsValue(guest))
        {
            return;
        }
        int won = numbers.Distinct().Count() == 1 ? mPays[numbers[0]][guest.Bet - 1] : 0;
        guest.Bet = 0;
        await Pay(guest, won);
        guest.Spins = false;
        if (mGuests.ContainsValue(guest))
        {
            Table(guest);
        }
    }

    private static async Task Pay(Guest guest, int won)
    {
        if (won == 0)
        {
            guest.Player.Tell(Lost);
            return;
        }
        await guest.Player.PayIntoBank(won);
        guest.Player.FlyText(guest.Player, Texts, "fly_winner", 255, 200, 0);
        guest.Player.Tell(new Message(Texts, "prose_payout") { Number = won });
    }

    // From the first who joins until nobody is left.
    private async Task Turn(Machine wheel)
    {
        void Say(Message text)
        {
            foreach (Guest guest in wheel.Guests)
            {
                guest.Player.Tell(text);
            }
        }

        wheel.Runs = true;
        try
        {
            while (wheel.Guests.Count > 0)
            {
                wheel.Starts = World.Time + TimeSpan.FromSeconds(mSays[0] - mSays[^1]);
                Say(Text("place_bets"));
                foreach (Guest guest in wheel.Guests.ToArray())
                {
                    guest.CouldBet = true;
                    Table(guest);
                }
                for (int say = 0; say < mSays.Length && wheel.Guests.Count > 0; ++say)
                {
                    Say(new Message(Texts, "prose_starting_in") { Number = mSays[say] });
                    if (say + 1 < mSays.Length)
                    {
                        await Delay(TimeSpan.FromSeconds(mSays[say] - mSays[say + 1]));
                    }
                }
                wheel.Starts = null;
                // A round without a bet, and he is no longer one of them.
                foreach (Guest guest in wheel.Guests.ToArray())
                {
                    Table(guest);       // it goes
                    if (guest is { CouldBet: true, Bets.Count: 0, Asked.Count: 0 })
                    {
                        Leave(guest);
                    }
                }
                if (wheel.Guests.Count == 0)
                {
                    break;
                }
                Say(Text("wheel_spin"));
                await Delay(mSpins);
                Say(Text("wheel_begin_slow"));
                await Delay(mSlows);
                string number = Jubilee.Spin(), near = Jubilee.Near(number);
                Say(new Message(Texts, "prose_wheel_slow") { Target = near, Other = Jubilee.ColorOf(near) });
                await Delay(mStops);
                Say(new Message(Texts, near == number ? "prose_result_same" : "prose_result_change") { Target = number, Other = Jubilee.ColorOf(number) });
                // All are settled at once; what comes in while the first are paid isn't of this round.
                (Guest Guest, int Won)[] players = [.. wheel.Guests.Where(g => g.Bets.Count > 0).Select(g => (g, g.Bets.Sum(b => b.Value * Jubilee.Pays(b.Key, number))))];
                foreach (Guest guest in wheel.Guests)
                {
                    guest.Bets.Clear();
                    ++guest.Round;
                }
                foreach ((Guest guest, int won) in players)
                {
                    await Pay(guest, won);
                }
                await Delay(mAgain);
            }
        }
        finally
        {
            wheel.Runs = false;
            wheel.Starts = null;
        }
    }
}
