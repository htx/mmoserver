using System.Numerics;

namespace Scripts.Quests.Warren;

/// <summary>
/// The Warren, Colonel Teraud's research base on Dantooine (docs/WARREN.md): one place for all who are in there. What somebody opens is open to everybody
/// for a time. Here: its door, what lies in it and its terminals; machines.cs has the lifts and locks, people.cs who speaks.
/// </summary>
[Script]
internal sealed class TheWarren : Script
{
    public const ulong Building = 8575671;
    public const string Messages = "theme_park/warren/warren_system_messages", Items = "warren_item_n";
    public const int Family = 9, Rooms = 87;
    public static readonly Quest Compassion = new("warren_compassion"), Hero = new("warren_hero");
    public static readonly Vector3 Entrance = new(-551.6f, 1, -3833.1f);
    private const uint Dantooine = 1, Naboo = 5;
    private const float Reach = 6;

    private readonly HashSet<ulong> mBusy = [];

    public static ulong Room(int number) => Building + (ulong)number;
    public static string Text(string key) => $"@{Messages}:{key}";
    public static IEnumerable<Player> Inside => World.Players.Where(p => p.IsReady && p.Building == Building);

    protected override async Task Run()
    {
        if (World.PlanetId == Naboo)
        {
            Start(new Captain());
            return;
        }
        if (World.PlanetId != Dantooine)
        {
            return;
        }
        await Stands(Building, Rooms);
        Machines machines = new(this);
        Start(machines);
        ClosedRoom door = new(Room(1), Building, Entrance, true, new Place(0, Entrance), Text("access_denied"), p => p.Has(Family, Things.Passkey), [.. Enumerable.Range(2, Rooms - 1).Select(Room)]);
        Start(new ClosedRooms([door, .. machines.Doors]));
        On("cell_entered", e => _ = Entered(new Player(e.Source), (ulong)e.Number("previous_cell")), Room(1));
        Start(new Escapee());
        Start(new Inmates(machines));
        Start(new Stores());
        LiesThere(machines);
        Terminals();
    }

    // The pass key opens the door once.
    private async Task Entered(Player player, ulong from)
    {
        if (from == 0 && player.Has(Family, Things.Passkey))
        {
            player.Tell(Text("access_granted"));
            await Carried.TakeOne(player, Things.Passkey);
        }
    }

    //=========================
    // what lies there
    //=========================

    private void LiesThere(Machines machines)
    {
        const string Drum = "object/tangible/container/drum/";
        (string, string) corpse = ("container_name", "warren_skeleton"), rods = (Items, "core_rod_storage");
        // The barracks: the four pass keys and the letter.
        Holds(Drum + "shared_warren_drum_skeleton.iff", corpse, 13, new(-66.1f, -18, -96.6f), 8465549, Things.LiftKey1);
        Holds(Drum + "shared_warren_drum_skeleton.iff", corpse, 13, new(-65.7f, -17.9f, -114.3f), 8465550, Things.Letter);
        Holds(Drum + "shared_warren_drum_tech_armoire.iff", ("container_name", "warren_tech_armoire"), 13, new(-67.8f, -18, -106.3f), 8555709, Things.LiftKey2);
        Holds(Drum + "shared_warren_drum_loot.iff", ("container_name", "placable_loot_crate"), 13, new(-88.1f, -18, -101.1f), 8555710, Things.LiftKey3);
        Holds(Drum + "shared_warren_drum_tech_chest.iff", ("container_name", "warren_tech_chest"), 13, new(-77.2f, -18, -78.2f), 8555708, Things.LiftKey4);
        // "The only one who knew the passcode is dead by the elevator now."
        Holds(Drum + "shared_warren_drum_skeleton.iff", corpse, 14, new(-22.6f, -20, -95.9f), 8465551, Things.TurretDisk, () => machines.TurretCode);
        // The Inquisitor.
        Holds(Drum + "shared_warren_drum_skeleton.iff", corpse, 47, new(43.2f, -50, -148.2f), 8465580, Things.InquisitorsDisk);
        // "the spare reactor core rods from the basement"
        Holds(Drum + "shared_tatt_drum_1.iff", rods, 75, new(-2.1f, -84, -85.7f), 8465597, Things.Rod1);
        Holds(Drum + "shared_tatt_drum_1.iff", rods, 76, new(29.1f, -84, -85.8f), 8465598, Things.Rod2);

        // What a disk says.
        OnUse(Things.TurretDisk, (player, disk) => _ = Read(player, Text("turret_data_name"), disk.Value("warren_code")));
        OnUse(Things.Letter, (player, disk) => _ = Read(player, Text("letter_name"), Text("letter_text")));
        OnUse(Things.InquisitorsDisk, (player, disk) => _ = Read(player, Text("inq_letter_name"), Text("inq_letter_text")));
    }

    private void Holds(string template, (string, string) name, int room, Vector3 at, ulong known, int thing, Func<string>? code = null)
    {
        WorldObject container = Put(template, name, new Place(Room(room), at), "@ui_radial:item_open", known: known);
        OnUse(container, player => _ = Search(player, container, thing, code));
    }

    public static bool IsAt(Player player, WorldObject thing, float reach = Reach) =>
        !player.IsDead && !player.IsIncapacitated && player.Parent == thing.Parent && player.DistanceTo(thing) <= reach;

    // Everybody finds his own, but only one at a time. A disk with an old code is worth nothing: he gets a new one for it.
    private async Task Search(Player player, WorldObject container, int thing, Func<string>? code)
    {
        if (!IsAt(player, container))
        {
            player.Tell(Text("elev_range"));
            return;
        }
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            IReadOnlyList<Item> has = await Carried.Find(player, thing);
            if (has.Count > 0 && (code == null || has.Any(d => d.Value("warren_code") == code())))
            {
                player.Tell("@error_message:cmd_bad_target");
                return;
            }
            if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
                return;
            }
            Item? found = code == null ? await player.Receive(Family, thing) : await player.Receive(Family, thing, ("warren_code", code()));
            if (found == null)
            {
                return;
            }
            foreach (Item old in has)
            {
                old.Vanish();
            }
            player.Tell(new Message("loot_n", "solo_looted") { OtherKey = Named(thing) });
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    // What the client calls it.
    private static (string, string) Named(int thing) => thing switch
    {
        >= Things.LiftKey1 and <= Things.LiftKey4 => (Messages, $"passkey{thing - Things.LiftKey1 + 1}_name"),
        Things.TurretDisk => (Items, "turret_sequence"),
        Things.Letter => (Items, "farewell_letter"),
        Things.InquisitorsDisk => (Messages, "inq_letter_name"),
        Things.Rod1 => (Items, "core_control_rod_s01"),
        _ => (Items, "core_control_rod_s02")
    };

    //=========================
    // terminals
    //=========================

    private const string FreeTerminal = "object/tangible/furniture/all/shared_frn_all_data_terminal_free_s1.iff", OfTheWarren = "object/tangible/furniture/imperial/shared_warren_";

    private void Terminals()
    {
        (string, string) active = (Items, "terminal");
        Tells(FreeTerminal, active, 6, new(-11.7f, -20.3f, -6), 8575768, Text("welcome_terminal"));
        Tells(FreeTerminal, (Messages, "comm_terminal_name"), 7, new(-17.9f, -20, -50.7f), 8575769, Text("comm_terminal"));
        Tells(FreeTerminal, (Messages, "diary_terminal_name"), 13, new(-85.3f, -18, -71.3f), 8575770, Text("diary_terminal"));
        Tells(OfTheWarren + "warning_sign.iff", (Items, "warning_sign"), 21, new(6, -28, -76.5f), 2036114, "@warren_item_d:warning_sign");
        Tells(FreeTerminal, (Messages, "bio_terminal_name"), 38, new(-85.3f, -52, -86.8f), 8465581, Text("bio_terminal"));
        Tells(FreeTerminal, (Messages, "bio_terminal_name"), 38, new(-75.7f, -52, -86.8f), 8465582, Text("bio_terminal"));
        Tells(OfTheWarren + "computer_terminal.iff", active, 59, new(-92.3f, -52, 65), 8465586, "@warren_item_d:computer_terminal");
        Tells(OfTheWarren + "experiment_terminal.iff", active, 71, new(-12.5f, -84, 40.8f), 8465596, "@warren_item_d:experiment_terminal");

        // What proves that Teraud is a traitor; and the key, which nobody needs.
        Gives(active, 31, new(-94.5f, -20, -27.1f), 8465570, "@warren_item_d:evidence_terminal_s01", Things.Evidence1, "get_evidence");
        Gives(active, 56, new(-76.7f, -52, 28.2f), 8465584, "@warren_item_d:evidence_terminal_s02", Things.Evidence2, "get_evidence");
        Gives(active, 58, new(-74.3f, -52, 49), 8465585, "@warren_item_d:evidence_terminal_s03", Things.Evidence3, "get_evidence");
        Gives(active, 86, new(119.4f, -52, -5), 8465591, "@warren_item_d:evidence_terminal_s04", Things.Evidence4, "get_evidence");
        Gives((Messages, "dev_control_name"), 67, new(93.5f, -68, 49.2f), 8465590, Text("dev_control_terminal"), Things.EncryptionKey, "mnu_download");
    }

    private WorldObject Terminal(string template, (string, string) name, int room, Vector3 at, ulong known, Action<Player, WorldObject> used)
    {
        WorldObject terminal = Put(template, name, new Place(Room(room), at), "@ui_radial:item_use", known: known);
        OnUse(terminal, player =>
        {
            if (IsAt(player, terminal))
            {
                used(player, terminal);
            }
            else
            {
                player.Tell(Text("elev_range"));
            }
        });
        return terminal;
    }

    private void Tells(string template, (string File, string Key) name, int room, Vector3 at, ulong known, string text) =>
        Terminal(template, name, room, at, known, (player, terminal) => _ = Read(player, $"@{name.File}:{name.Key}", text));

    private Task<WindowAnswer?> Read(Player player, string title, string text) =>
        Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", title).Set("Prompt.lblPrompt", "Text", text).Set("btnCancel", "Visible", "false").On("", Window.Ok));

    private void Gives((string File, string Key) name, int room, Vector3 at, ulong known, string text, int thing, string entry) =>
        Terminal(FreeTerminal, name, room, at, known, (player, terminal) => _ = Download(player, terminal, $"@{name.File}:{name.Key}", text, thing, entry));

    private async Task Download(Player player, WorldObject terminal, string title, string text, int thing, string entry)
    {
        if (await Show(player, new Window("Script.messageBox").Set("bg.caption.lblTitle", "Text", title).Set("Prompt.lblPrompt", "Text", text).Set("btnOk", "Text", Text(entry))
                .Set("btnCancel", "Text", "@cancel").On("", Window.Ok).On("", Window.Cancelled)) is not { Event: 0 } || !IsAt(player, terminal) || !mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            if ((await Carried.Find(player, thing)).Count > 0)
            {
                player.Tell(Text("got_evidence"));
            }
            else if (!player.HasRoomFor(1))
            {
                player.Tell("@error_message:inv_full");
            }
            else if (await player.Receive(Family, thing) != null)
            {
                player.Tell(Text("download_complete"));
            }
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }

    /// <summary>One of the terminals that do something: machines.cs.</summary>
    internal WorldObject Machine(string template, (string, string) name, int room, Vector3 at, ulong known, Action<Player> used) => Terminal(template, name, room, at, known, (player, _) => used(player));
}
