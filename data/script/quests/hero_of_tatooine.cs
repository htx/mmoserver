using System.Numerics;
using Scripts.Quests.Hero;

namespace Scripts.Quests;

/// <summary>
/// The quest "Hero of Tatooine" (docs/HERO_OF_TATOOINE.md): a hermit in the Squill Cave asks for four
/// marks, of altruism, intellect, courage and honor. The files in quests/hero have a part each; what
/// people say, who is where and what is paid are the database's (migration 246).
/// </summary>
[Script]
public sealed class HeroOfTatooine : Script
{
    protected override async Task Run()
    {
        // Who is met somewhere on the planet: how long they stay, and when they are somewhere else.
        Dictionary<string, List<Vector3>> places = [];
        foreach (Row row in await Db.Query($"SELECT name, x, z FROM {Db.Table("quest_wanderer_places")}"))
        {
            Vector3 place = new((float)row.Number(1), 0, (float)row.Number(2));
            places.TryAdd(row.Text(0), []);
            places[row.Text(0)].Add(place with { Y = World.GroundHeight(place.X, place.Z) });
        }
        foreach (Row row in await Db.Query($"SELECT name, stays_seconds, next_from_seconds, next_to_seconds FROM {Db.Table("quest_wanderers")} WHERE planet_id = {World.PlanetId}"))
        {
            Func<Vector3, Visit>? visit = row.Text(0) switch
            {
                "hero_farmer" => place => new FarmerVisit(place),
                "hero_smugglers" => place => new SmugglersVisit(place),
                "hero_boar" => place => new BoarVisit(place),
                "hero_pirates" => place => new PiratesVisit(place),
                _ => null
            };
            if (visit != null && places.TryGetValue(row.Text(0), out List<Vector3>? known))
            {
                Start(new Wanderer(row.Text(0), known, TimeSpan.FromSeconds(row.Int(1)), TimeSpan.FromSeconds(row.Int(2)), TimeSpan.FromSeconds(row.Int(3)), visit));
            }
        }

        Start(new Hermit());
        Start(new SennexCave());
        Start(new RanchHouse());
        Start(new Ring());

        On("quests_loaded", e => Mark.Back(new Player(e.Subject)));
        foreach (Player player in World.Players.Where(QuestBook.IsReady))
        {
            await Mark.Back(player);
        }
    }
}
