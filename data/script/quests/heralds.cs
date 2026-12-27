using System.Numerics;

namespace Scripts.Quests;

/// <summary>
/// People who tell of a place (table heralds, docs/GIVERS.md): whoever wants to go there gets a waypoint. Within 80 m of the place it is done, and
/// the waypoint gone. It pays nothing, and can be taken again.
/// </summary>
[Script]
public sealed class Heralds : Script
{
    private const float Reach = 80;
    private static readonly TimeSpan mLook = TimeSpan.FromSeconds(5);

    private const int Take = 47, GiveUp = 48;                               // conversation_event_types
    private const int Offer = 1, StillLooking = 5;                          // conversation_pages

    private sealed class Herald(Quest quest, Vector2 place, string waypoint) : IConversation
    {
        public int Greeting(Player player, Npc npc) => !QuestBook.IsReady(player) ? 0 : quest.StepOf(player) > 0 ? StillLooking : Offer;

        public int Answered(Player player, Npc npc, int answer, int page)
        {
            switch (answer)
            {
                case Take:
                    _ = Begin(player);
                    break;

                case GiveUp:
                    player.RemoveWaypoint(waypoint);
                    _ = quest.Abandon(player);
                    break;
            }
            return page;
        }

        private async Task Begin(Player player)
        {
            if (await quest.Start(player))
            {
                player.AddWaypoint(waypoint, new Vector3(place.X, World.GroundHeight(place.X, place.Y), place.Y), World.Planet);
            }
        }

        public void Look(Player player)
        {
            if (quest.StepOf(player) == 0 || Vector2.Distance(new Vector2(player.WorldPosition.X, player.WorldPosition.Z), place) > Reach)
            {
                return;
            }
            player.RemoveWaypoint(waypoint);
            _ = quest.Finish(player);
        }
    }

    protected override async Task Run()
    {
        List<Herald> heralds = [];
        foreach (Row row in await Db.Query($"SELECT conversation, quest, text_file, x, z FROM {Db.Table("heralds")} WHERE planet_id = {World.PlanetId}"))
        {
            Herald herald = new(new Quest(row.Text(1)), new Vector2((float)row.Number(3), (float)row.Number(4)), $"@{row.Text(2)}:waypoint_name_1");
            heralds.Add(herald);
            Converse(row.Int(0), herald);
        }
        while (heralds.Count > 0)
        {
            await Delay(mLook);
            foreach (Player player in World.Players.Where(QuestBook.IsReady))
            {
                foreach (Herald herald in heralds)
                {
                    herald.Look(player);
                }
            }
        }
    }
}
