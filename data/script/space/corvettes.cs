using System.Numerics;

namespace Scripts.Space;

/// <summary>
/// The two corvettes that cross the Kessel system (docs/SPACE.md, "Masters"), each with ten ships around it. They come out of hyperspace at the same
/// place, and leave at two others. What they are worth is in the kits (tools/reference/kessel_sql.py).
/// </summary>
[Script]
public sealed class Corvettes : Script
{
    // The place where they come, those where they leave, and three quarters of an hour between them: the SWG wiki. It says the next one comes after half an hour or
    // after two, depending on the page: the first is better for a server with few players. When the first ones come is our own choice.
    private static readonly Vector3 mStart = new(7000, 7000, 7000);
    private static readonly TimeSpan mPause = TimeSpan.FromMinutes(30), mCrossing = TimeSpan.FromMinutes(45), mStays = TimeSpan.FromMinutes(5);

    private sealed record Course(string Kit, Vector3 End, TimeSpan First, string[] Guards);

    private static readonly Course[] mCourses =
    [
        new("kessel_corvette_imperial", new(-6231, -259, -6059), TimeSpan.FromMinutes(2),
            ["kessel_imperial_gunboat", "kessel_tie_advanced", "kessel_tie_oppressor", "kessel_tie_interceptor", "kessel_tie_aggressor"]),
        new("kessel_corvette_rebel", new(-7260, 4873, 6341), TimeSpan.FromMinutes(17),
            ["kessel_rebel_gunboat", "kessel_awing", "kessel_bwing", "kessel_xwing", "kessel_ywing"])
    ];

    // Two of each kind, one on each side: the gunboats behind it, the others further out.
    private static readonly Vector3[] mPlaces = [new(90, 0, -260), new(220, 40, 160), new(260, -60, 0), new(200, 60, -120), new(300, 0, 80)];

    protected override Task Run()
    {
        foreach (Course course in mCourses)
        {
            _ = Patrol(course);
        }
        return Task.CompletedTask;
    }

    private async Task Patrol(Course course)
    {
        await Delay(course.First);
        while (true)
        {
            await Cross(course);
            await Delay(mPause);
        }
    }

    private async Task Cross(Course course)
    {
        Vector3 way = course.End - mStart, ahead = Vector3.Normalize(way), right = Vector3.Normalize(Vector3.Cross(Vector3.UnitY, ahead)), up = Vector3.Cross(ahead, right);
        Vector3 Beside(Vector3 place) => right * place.X + up * place.Y + ahead * place.Z;
        double speed = way.Length() / mCrossing.TotalSeconds;

        if (CallShip(null, course.Kit, mStart, course.End) is not { } corvette)
        {
            return;
        }
        corvette.Fly(speed / Speed, [course.End]);
        List<(SpaceShip Ship, Vector3 Place)> guards = [];
        for (int i = 0; i < course.Guards.Length * 2; i++)
        {
            Vector3 place = mPlaces[i / 2] with { X = mPlaces[i / 2].X * (i % 2 == 0 ? 1 : -1) };
            if (CallShip(null, course.Guards[i / 2], mStart + Beside(place), course.End + Beside(place)) is { } guard)
            {
                guards.Add((guard, place));
            }
        }
        Log($"{course.Kit} is there");

        // Nothing moves here while nobody is here to see it.
        Vector3 at = mStart;
        while (corvette.Exists && Vector3.Distance(at = Position(corvette, at), course.End) > 200)
        {
            foreach ((SpaceShip ship, Vector3 place) in guards.Where(g => g.Ship.Exists))
            {
                // to where they belong, a bit ahead: they are as fast as it when they are there
                Vector3 there = at + Beside(place);
                double behind = Vector3.Dot(there - Position(ship, there), ahead);
                ship.Fly(Math.Clamp((speed + behind / 10) / FighterSpeed, 0.05, 1), [there + ahead * 400]);
            }
            await Delay(TimeSpan.FromSeconds(3));
        }
        bool isDestroyed = !corvette.Exists;
        Log($"{course.Kit} is {(isDestroyed ? "destroyed" : "through")}");
        corvette.Destroy();
        await Delay(isDestroyed ? mStays : TimeSpan.Zero);
        guards.ForEach(g => g.Ship.Destroy());
    }

    // What the corvettes' engines do, and about what their guards' do (ship_kit_parts).
    private const double Speed = 15, FighterSpeed = 45;

    private static Vector3 Position(SpaceShip ship, Vector3 otherwise) => ship.Exists && ship.Position is var place && place != Vector3.Zero ? place : otherwise;
}
