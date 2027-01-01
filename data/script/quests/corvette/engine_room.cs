using System.Numerics;

namespace Scripts.Quests.Corvette;

/// <summary>
/// The room below the engines: behind a surge of electricity stands the security console that gives the meeting room free. An astromech would cross it and shut the surge
/// off, but his maintenance module is missing; there is one in a broken droid in a closet of the barracks. Who is hardy enough can also run.
/// </summary>
internal sealed class EngineRoom(Ship ship) : Script
{
    private const int Number = 28, PartsRoom = 8;
    // The surge: everything on this side of the droids.
    private const float Edge = 5.4f;
    private const string Sparks = "clienteffect/droid_effect_electric_floor.cef";
    // "may result in death or incap": how much in a second is reconstructed
    private const int Harm = 1000;
    private static readonly Vector3 mConsole = new(-3.5f, -14, -35.5f);

    private readonly Dictionary<ulong, TimeSpan> mTold = [];
    private bool mMending;

    protected override async Task Run()
    {
        WorldObject wreck = Put("object/tangible/container/loot/shared_astromech_container.iff", ("container_name", "astromech"), new Place(ship.Room(PartsRoom), new Vector3(-14.5f, 0, 54)), "@ui_radial:item_open");
        OnUse(wreck, player => Near(player, wreck, () => _ = ship.Give(player, Things.DroidModule, "corvette_droid_maint_module")));
        WorldObject console = Put("object/tangible/dungeon/shared_computer_mainframe.iff", ("terminal_name", "door_security_terminal"), new Place(ship.Room(Number), mConsole) { Facing = Ship.East });
        OnUse(console, player => Near(player, console, () => player.Tell(TheCorvette.Text(ship.Opens(ShipState.MeetingRoom) ? "unlock_meeting" : "already_open"))));

        Npc? repair = await Spawn(People.RepairDroid, new Place(ship.Room(Number), new Vector3(7, -14, -39.5f)) { Calm = true, Facing = -MathF.PI / 2 });
        Npc? protocol = await Spawn(People.ProtocolDroid, new Place(ship.Room(Number), new Vector3(8.2f, -14, -37.5f)) { Calm = true, Facing = MathF.PI });
        if (repair != null)
        {
            OnPut(repair, (player, what) =>
            {
                if (what.Type == Things.DroidModule)
                {
                    _ = Mend(player, repair, protocol);
                }
                else
                {
                    player.Tell(TheCorvette.Text("wont_fit"));
                }
            });
            // who speaks to him with the module in his bag gives it to him too
            OnTalk(repair, player =>
            {
                if (player.Has(Loot.Odds, Things.DroidModule))
                {
                    _ = Mend(player, repair, protocol);
                }
                else
                {
                    Explain(player, protocol);
                }
            });
        }
        if (protocol != null)
        {
            OnTalk(protocol, player => Explain(player, protocol));
        }
        while (true)
        {
            await Delay(TimeSpan.FromSeconds(1));
            foreach (Player player in ship.Inside.Where(p => !p.IsDead && p.Parent == ship.Room(Number)))
            {
                if (!ship.State.SurgeIsOff && player.Position.X < Edge)
                {
                    player.Effect(Sparks, player);
                    player.Tell("@quest/corvetter_trap:shocked");
                    player.Harm(Harm, 0, 0);
                }
                else if (!mTold.TryGetValue(player.Id, out TimeSpan last) || World.Time - last > TimeSpan.FromMinutes(2))
                {
                    Explain(player, protocol);
                }
            }
        }
    }

    private static void Near(Player player, WorldObject thing, Action does)
    {
        if (TheCorvette.IsAt(player, thing))
        {
            does();
        }
        else
        {
            player.Tell("@system_msg:out_of_range");
        }
    }

    private void Explain(Player player, Npc? protocol)
    {
        mTold[player.Id] = World.Time;
        protocol?.Face(player);
        protocol?.Say(TheCorvette.Text(ship.State.SurgeIsOff ? "pdroid_excellent" : "pdroid_instructions"), player);
    }

    private async Task Mend(Player player, Npc repair, Npc? protocol)
    {
        if (mMending)
        {
            player.Tell(TheCorvette.Text("wont_fit"));
            return;
        }
        if (player.InCombat)
        {
            player.Tell(TheCorvette.Text("not_in_combat"));
            return;
        }
        mMending = true;
        if ((await Carried.Find(player, Things.DroidModule)).FirstOrDefault() is not { } module)
        {
            mMending = false;
            return;
        }
        module.Vanish();
        repair.WalkTo(new Place(ship.Room(Number), mConsole with { X = mConsole.X + 1.5f }), 2);
        await WaitEvent("npc_arrived", repair.Id, TimeSpan.FromSeconds(25));
        ship.State.SurgeIsOff = true;
        protocol?.Say(TheCorvette.Text("pdroid_congrats"));
        await Delay(TimeSpan.FromSeconds(4));
        protocol?.Say(TheCorvette.Text("pdroid_excellent"));
    }
}
