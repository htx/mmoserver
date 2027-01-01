namespace Scripts.Quests.Helper;

/// <summary>What a server may want otherwise (helper_settings).</summary>
internal sealed class HelperSettings
{
    private readonly Dictionary<string, double> mValues = [];

    public static async Task<HelperSettings?> Read()
    {
        HelperSettings settings = new();
        foreach (Row row in await Db.Query($"SELECT name, value FROM {Db.Table("helper_settings")}"))
        {
            settings.mValues[row.Text(0)] = row.Number(1);
        }
        return settings.mValues.Count > 0 ? settings : null;
    }

    public int this[string name] => (int)mValues.GetValueOrDefault(name);
    public int Goal(HelperTask task) => task.Goal == "" ? 1 : Math.Max(1, this[task.Goal]);
}

/// <summary>Which kinds of resource belong to which category: an ore is a mineral, a copper a metal and a mineral.</summary>
internal sealed class ResourceKinds
{
    private readonly Dictionary<string, HashSet<string>> mNames = [];

    public async Task Read(params string[] categories)
    {
        foreach (string category in categories)
        {
            mNames[category] = [.. (await Db.Query($"""
                WITH RECURSIVE under (id) AS (SELECT id FROM {Db.Table("resource_categories")} WHERE typename = {category}
                  UNION SELECT c.id FROM {Db.Table("resource_categories")} c INNER JOIN under u ON (c.parent_id = u.id))
                SELECT t.type_name FROM {Db.Table("resource_template")} t WHERE t.category_id IN (SELECT id FROM under)
                """)).Select(row => row.Text(0))];
        }
    }

    public bool Is(string kind, string category) => mNames.GetValueOrDefault(category)?.Contains(kind) ?? false;
}

/// <summary>
/// The droid that shows a newcomer the professions (docs/HELPER_DROID.md): there is one of these for each player in the zone, this hears what happens and tells them.
/// </summary>
[Script]
public sealed class Helper : Script
{
    private readonly Dictionary<ulong, Newcomer> mNewcomers = [];

    protected override async Task Run()
    {
        if (await HelperSettings.Read() is not { } settings)
        {
            LogError("There are no helper_settings (migration 396): no droid comes");
            return;
        }
        ResourceKinds resources = new();
        await resources.Read("mineral", "metal");

        On("player_entered_zone", e => Begin(e.Subject));
        On("player_left_zone", e =>
        {
            if (mNewcomers.Remove(e.Subject, out Newcomer? newcomer))
            {
                newcomer.Leaves();
            }
        });

        About("helper_called", (n, _) => n.Called());
        About("helper_stored", (n, e) => n.Stored(e.Text("why")));
        About("helper_destroyed", (n, _) => n.Destroyed());
        About("helper_asked", (n, e) => n.Asked(e.Text("what")));
        About("helper_wanted", (n, _) => n.Wanted());
        About("skill_learned", (n, e) => n.Learned(e.Text("skill")));

        About("special_used", (n, e) => n.Used(e.Text("special"), e.Source));
        About("creature_killed", (n, e) => _ = n.Killed(e.Source, e.Text("experience")));
        About("resource_harvested", (n, e) => n.Harvested(e.Text("kind"), (int)e.Number("amount")));
        About("camp_placed", (n, _) => n.Simply(Wants.Camp));
        About("item_crafted", (n, e) => n.Crafted((int)e.Number("type"), false));
        About("item_practiced", (n, e) => n.Crafted((int)e.Number("type"), true));
        About("resource_surveyed", (n, e) => n.Surveyed(resources, e.Text("kind")));
        About("resource_sampled", (n, e) => n.Sampled(resources, e.Text("kind"), e.Text("resource"), (int)e.Number("amount")));
        About("performance_started", (n, e) => n.Simply(e.Number("music") != 0 ? Wants.Music : Wants.Dance));
        About("flourish", (n, _) => n.Flourished());
        About("image_designed", (n, e) => n.Restyled(e.Source, e.Text("changed")));
        About("player_diagnosed", (n, e) => n.Diagnosed(e.Source));
        About("wound_healed", (n, e) => n.Tended(e.Source, e.Number("tended") != 0));

        OnUse(Papers.Vehicle, $"@{Newcomer.Texts}:vehicle_coupon_menu_call", (player, paper) => player.Rent(paper));
        About("ticket_voucher", (n, e) => _ = n.BuyTicket((int)e.Number("price"), e.Number("money") != 0));

        foreach (Player player in World.Players)
        {
            Begin(player.Id);
        }

        void Begin(ulong player)
        {
            Newcomer newcomer = new(new Player(player), settings);
            mNewcomers[player] = newcomer;
            Start(newcomer);
        }

        void About(string name, Action<Newcomer, ScriptEvent> handler) => On(name, e =>
        {
            if (mNewcomers.TryGetValue(e.Subject, out Newcomer? newcomer))
            {
                handler(newcomer, e);
            }
        });
    }
}
