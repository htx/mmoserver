using System.Numerics;
using System.Threading.Tasks;

namespace Mmo.Scripting;

/// <summary>A space station (docs/SPACE.md), by the id of what is hailed.</summary>
public sealed class Station(ulong id)
{
    public ulong Id { get; } = id;

    /// <summary>Its number in the table space_stations; 0: that is no station.</summary>
    public int Number => Zone.Call("station_number", Id).Int;

    /// <summary>The planet it clears ships for.</summary>
    public int Planet => Zone.Call("station_planet", Id).Int;
}

/// <summary>Something that chassis dealers deal with: its name ("@file:key", or its own), and whether the player may use it.</summary>
public sealed record ShipGoods(Item Thing, int Price, bool CanUse, string Name);

/// <summary>
/// A ship in space. One that a script has called (<see cref="Script.CallShip"/>) takes orders, also before it is there; it raises ship_arrived
/// at the end of its way. Any that is destroyed raises ship_destroyed: "kit" is what it was, "by" has the ids of the players who hit it.
/// </summary>
public sealed class SpaceShip(ulong id) : WorldObject(id)
{
    /// <summary>Called, and neither destroyed nor sent away.</summary>
    public override bool Exists => Zone.Call("ship_called", Id).Yes;

    /// <summary>What is left of its hull: 1 is all of it.</summary>
    public double Hull => Zone.Call("ship_condition", Id, 0).Number;
    public double Shields => Zone.Call("ship_condition", Id, 1).Number;

    /// <summary>Whom it goes for: a player's ship, or one that was called. Null: nobody any more.</summary>
    public void Attack(WorldObject? target) => Zone.Call("ship_attack", Id, target?.Id ?? 0);

    /// <summary>Its pilot calls out to a player and who is with him, in the words of a text of the client.</summary>
    public void Taunt(Player player, string file, string key) => Zone.Call("ship_taunt", Id, player.Id, file, key);

    /// <summary>Along these places, with a share of the speed it can do.</summary>
    public void Fly(double share, IEnumerable<Vector3> places) =>
        Zone.Call("ship_route", [Id, share, .. places.SelectMany(p => new Value[] { p.X, p.Y, p.Z })]);

    /// <summary>Its engine or its reactor is broken: it can't fly any more.</summary>
    public bool IsCrippled => Zone.Call("ship_crippled", Id).Yes;

    /// <summary>From now on it flies with the player, or it doesn't (<see cref="Script.CallShip"/>), and a share of its damage is mended.</summary>
    public void Tend(bool ward, double mended = 0) => Zone.Call("ship_tend", Id, ward, mended);

    /// <summary>Into hyperspace.</summary>
    public override void Destroy() => Zone.Call("ship_dismiss", Id);
}

/// <summary>The ships of a player.</summary>
public sealed class Ships(Player owner)
{
    /// <summary>Whether there is one in the datapad.</summary>
    public bool Any => Zone.Call("ship_has", owner.Id).Yes;

    /// <summary>A new one (table ship_kits), at the starport nearest to the player.</summary>
    public void Give(string kit) => Zone.Call("ship_give", owner.Id, kit);

    public int Count => Zone.Call("ship_count", owner.Id).Int;

    /// <summary>The sets of blueprints in his inventory that a dealer builds a ship from; the price is what the dealer takes.</summary>
    public IReadOnlyList<ShipGoods> Blueprints => Goods(true);

    /// <summary>The parts from destroyed ships in his inventory; the price is what a dealer pays.</summary>
    public IReadOnlyList<ShipGoods> FoundParts => Goods(false);

    /// <summary>A ship from one of the <see cref="Blueprints"/>, at the starport nearest to the player; they are gone then. False: nothing has happened.</summary>
    public bool Build(ShipGoods blueprint) => Zone.Call("ship_build", owner.Id, blueprint.Thing.Id).Yes;

    private IReadOnlyList<ShipGoods> Goods(bool blueprints) =>
        [.. Zone.Call("ship_goods", owner.Id, blueprints).Text.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(line => line.Split('\t'))
            .Select(f => new ShipGoods(new Item(ulong.Parse(f[0])), int.Parse(f[1]), f[2] == "1", f[3]))];

    /// <summary>In space: the one he flies; null if he flies none.</summary>
    public SpaceShip? Flown => Zone.Call("ship_of", owner.Id).Integer is var ship and not 0 ? new SpaceShip(ship) : null;

    /// <summary>In space: whether pilots' missions go on in the one he flies (table ship_kits).</summary>
    public bool ForMissions => Zone.Call("ship_missions", owner.Id).Yes;

    /// <summary>In space: from his ship to something else, in metres.</summary>
    public double DistanceTo(ulong thing) => Zone.Call("ship_distance", owner.Id, thing).Number;

    /// <summary>In space: the points of damage to hull, armour and parts of the one he flies.</summary>
    public double Damage => Zone.Call("ship_damage", owner.Id).Number;

    /// <summary>In space: whether he has declared for his side, so that declared pilots of the other can attack him and he them. Null: the ship he is in isn't his.</summary>
    public bool? HasDeclared => Zone.Call("ship_declaration", owner.Id).Int switch { 0 => false, 1 => true, _ => null };

    /// <summary>In space: he declares, half a minute from now and until he lands. False: he can't, or has already.</summary>
    public bool Declare() => Zone.Call("ship_declare", owner.Id).Yes;

    /// <summary>Takes a share of the damage away: 1 is all of it.</summary>
    public void Mend(double share) => Zone.Call("ship_mend", owner.Id, share);

    /// <summary>In space: through hyperspace to a system that isn't on the galaxy map, also without a drive. False: he flies nothing that can.</summary>
    public bool Jump(string system, Vector3 place) => Zone.Call("ship_jump", owner.Id, system, place.X, place.Y, place.Z).Yes;

    /// <summary>Down to a starport of a planet.</summary>
    public void Land(int planet, string port) => Zone.Call("ship_land", owner.Id, planet, port);
}
