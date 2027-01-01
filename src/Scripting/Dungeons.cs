namespace Mmo.Scripting;

/// <summary>A copy of a dungeon that somebody has for a time. <paramref name="Purpose"/>: what they are there for, the script's own word.</summary>
public sealed record DungeonVisit(uint Id, string Dungeon, ulong Building, string Purpose, ulong Leader)
{
    public ulong Room(int number) => Building + (ulong)number;
}

/// <summary>
/// Dungeons that every group has for itself (docs/DUNGEONS.md): the client's world of them has several copies of each (table dungeon_copies). Somebody takes one for a
/// time and brings guests into it, from any planet; world/common/dungeons.cs, in the zone where the copies are, tells the place's own script with the events
/// "dungeon_begins" and "dungeon_ends", lets nobody else in, and sends them home when the time is over.
/// </summary>
public static class Dungeon
{
    /// <summary>A copy that nobody has. Null if all are taken.</summary>
    public static async Task<DungeonVisit?> Take(string dungeon, string purpose, Player leader, TimeSpan time)
    {
        IReadOnlyList<Row> taken = await Db.Query($"SELECT {Db.Table("sf_DungeonTake")}({dungeon}, {purpose}, {leader.Id}, {(int)time.TotalSeconds})");
        uint run = taken.Count > 0 ? (uint)taken[0].Id(0) : 0;
        IReadOnlyList<Row> found = run == 0 ? [] : await Db.Query($"SELECT building FROM {Db.Table("dungeon_runs")} WHERE id = {run}");
        return found.Count > 0 ? new DungeonVisit(run, dungeon, found[0].Id(0), purpose, leader.Id) : null;
    }

    /// <summary>
    /// He goes in, at this place in one of its rooms, and comes home to where he stands now. False if it is over, if <paramref name="most"/> are in it already, or if he
    /// has been. Should nobody run that zone he stays, and the event "player_stays" tells it.
    /// </summary>
    public static async Task<bool> Board(DungeonVisit visit, Player guest, int most, int room, System.Numerics.Vector3 at, float facing = 0)
    {
        System.Numerics.Vector3 here = guest.Position;
        IReadOnlyList<Row> comes = await Db.Query($"""
            SELECT {Db.Table("sf_DungeonGuest")}({visit.Id}, {guest.Id}, {most}, {World.PlanetId}, {guest.Parent}, {here.X}, {here.Y}, {here.Z}), planet_id
              FROM {Db.Table("dungeon_copies")} WHERE building = {visit.Building}
            """);
        if (comes.Count == 0 || comes[0].Int(0) == 0 || !guest.IsReady)
        {
            return false;
        }
        guest.Send((uint)comes[0].Int(1), new Place(visit.Room(room), at) { Facing = facing });
        return true;
    }

    /// <summary>He has left it for good. Home he comes by himself (world/common/dungeons.cs).</summary>
    public static Task Leave(DungeonVisit visit, Player guest) =>
        Db.Query($"UPDATE {Db.Table("dungeon_guests")} SET gone = 1 WHERE run_id = {visit.Id} AND character_id = {guest.Id}");

    /// <summary>Before anybody has got there: somebody else may have it.</summary>
    public static Task GiveBack(DungeonVisit visit) => Db.Query($"CALL {Db.Table("sp_DungeonOver")}({visit.Id})");
}
