namespace Scripts.Jedi;

/// <summary>What the Village gives and how it works: the focused crystals, the stimulant, the plant that has to be looked after, and its fruit.</summary>
internal sealed class Keepsakes : Script
{
    protected override async Task Run()
    {
        // +2,000 health for two hours, once in three days, not with a doctor's; +900 mind for an hour and a half, once in four days, not with a dancer's (players' guides, December 2004).
        OnUse(Things.HealthCrystal, [$"@{Force.Utils}:use_special_effect"], (player, crystal) => _ = Shine(player, crystal, "attr_health", 2000, TimeSpan.FromHours(2), TimeSpan.FromDays(3), ["medic.attr_health"]));
        OnUse(Things.MindCrystal, [$"@{Force.Utils}:use_special_effect"], (player, crystal) => _ = Shine(player, crystal, "attr_mind", 900, TimeSpan.FromMinutes(90), TimeSpan.FromDays(4), ["performance.mind"]));
        OnUse(Things.Stimulant, (player, stimulant) => _ = Stimulate(player, stimulant));
        OnUse(Things.Melon, Eat);
        foreach (int plant in (int[])[Things.PlantSmall, Things.PlantMedium, Things.PlantLarge])
        {
            OnUse(plant, [$"@{Garden}:water", $">@{Garden}:add_water", $">@{Garden}:remove_water_menu", $"@{Garden}:nutrients", $">@{Garden}:add_nutrients", $">@{Garden}:remove_nutrients_menu",
                $"@{Garden}:pick_fruit_menu"], (player, item) => _ = Tend(player, item, Item.Entry));
        }
        await Task.CompletedTask;
    }

    private static long Now => DateTimeOffset.UtcNow.ToUnixTimeSeconds();

    private static async Task Shine(Player player, Item crystal, string what, int amount, TimeSpan time, TimeSpan again, string[] others)
    {
        long ready = long.TryParse(crystal.Value("ready_at"), out long at) ? at : 0;
        if (ready > Now)
        {
            player.Tell(Force.Say(Force.Utils, "timer_not_up"));
            TimeSpan left = TimeSpan.FromSeconds(ready - Now);
            player.Tell($"{(int)left.TotalHours} h {left.Minutes} min");
            return;
        }
        // It takes the place of a doctor's, or a dancer's, so that there are never both.
        if (others.Any(player.HasBuff) || !player.Buff(others[0], what, amount, time, what == "attr_mind" ? "performance_enhance_dance_mind" : "medical_enhance_health"))
        {
            player.Tell(Force.Say(Force.Utils, "have_buff"));
            return;
        }
        await crystal.SetValues(("ready_at", (Now + (long)again.TotalSeconds).ToString()), ("volume", "1"));
        player.Tell(Force.Say(Force.Utils, "buff_applied"));
        player.ShowEffect("clienteffect/pl_force_absorb_self.cef");
    }

    // +10 ranged defense for five minutes, five times
    private static async Task Stimulate(Player player, Item stimulant)
    {
        int left = int.TryParse(stimulant.Value("counter_uses_remaining"), out int uses) ? uses : 0;
        if (left <= 0 || !player.Buff("skill_buff.ranged_defense", "ranged_defense", 10, TimeSpan.FromMinutes(5), "skill_buff_ranged_defense"))
        {
            player.Tell(Force.Say(Force.Utils, "have_buff"));
            return;
        }
        if (left == 1)
        {
            stimulant.Use();
            return;
        }
        await stimulant.SetValues(("counter_uses_remaining", (left - 1).ToString()), ("volume", "1"));
    }

    // "Heals Health/Action/Mind +1000, 10 food filling, single use"
    private static void Eat(Player player, Item melon)
    {
        if (player.IsDead || player.IsIncapacitated || !player.Eat(10))
        {
            player.Tell(Force.Say("error_message", "full_food"));
            return;
        }
        player.Heal(1000, 1000, 1000);
        melon.Use();
    }

    //=========================
    // the plant
    //=========================

    private const string Garden = "plant_grow";

    /// <summary>
    /// An Aurilian plant, as its attribute keeps it: water and nutrients (0 to 21, two servings a level), what it likes of both, its health and growth, and when it was looked after last. Players of
    /// December 2004 to March 2005 found: each likes something else, and about once a day it takes some of both. All other numbers are ours. What has gone by is reckoned when somebody looks after it.
    /// </summary>
    internal sealed record Plant(int Water, int Food, int LikesWater, int LikesFood, int Health, int Growth, int Fruit, long At)
    {
        public const int Most = 21, Grown = 8;
        public static readonly TimeSpan Day = TimeSpan.FromHours(20);

        public static Plant New(long now) => new(10, 10, 3 + Random.Shared.Next(16), 3 + Random.Shared.Next(16), 6, 0, 0, now);

        public static Plant? Read(string text) =>
            text.Split(' ') is { Length: 8 } parts && parts.All(p => long.TryParse(p, out _)) ? new((int)long.Parse(parts[0]), int.Parse(parts[1]), int.Parse(parts[2]), int.Parse(parts[3]), int.Parse(parts[4]), int.Parse(parts[5]), int.Parse(parts[6]), long.Parse(parts[7])) : null;

        public override string ToString() => $"{Water} {Food} {LikesWater} {LikesFood} {Health} {Growth} {Fruit} {At}";

        /// <summary>How well it does with what it has: 2 grows fast, 1 grows, 0 nothing, less than 0 it wilts.</summary>
        public int Rate => (Math.Abs(Water - LikesWater) + Math.Abs(Food - LikesFood)) switch { <= 2 => 2, <= 6 => 1, <= 10 => 0, _ => -1 };
        public bool IsDead => Health <= 0;
        public int Size => Growth >= 2 * Grown ? 2 : Growth >= Grown ? 1 : 0;

        /// <summary>The days that have gone by, at most a week of them at once.</summary>
        public Plant Until(long now)
        {
            Plant plant = this;
            for (int i = 0; i < 7 && now - plant.At >= (long)Day.TotalSeconds && !plant.IsDead; i++)
            {
                int rate = plant.Rate;
                plant = plant with
                {
                    Growth = plant.Growth + Math.Max(0, rate), Health = Math.Clamp(plant.Health + (rate > 0 ? 1 : rate), 0, 10), Fruit = plant.Size == 2 && rate > 0 ? 1 : plant.Fruit,
                    Water = Math.Max(0, plant.Water - 1), Food = Math.Max(0, plant.Food - 1), At = plant.At + (long)Day.TotalSeconds
                };
            }
            return plant.At + (long)Day.TotalSeconds * 7 < now ? plant with { At = now } : plant;
        }
    }

    // The menu: 0 water with 1 more and 2 less, 3 nutrients with 4 more and 5 less, 6 the fruit.
    private async Task Tend(Player player, Item item, int entry)
    {
        if (item.Parent == player.Inventory.Id || player.Building == 0 || item.Building != player.Building)
        {
            player.Tell(Force.Say(Garden, "must_be_in_building"));
            return;
        }
        Plant plant = (Plant.Read(item.Value("plant_data")) ?? Plant.New(Now)).Until(Now);
        if (plant.IsDead)
        {
            await Become(player, item, Things.PlantDead, plant);
            return;
        }
        string says = "";
        switch (entry)
        {
            case 1 when plant.Water >= Plant.Most:
                says = "too_much_water";
                break;
            case 1:
                bool water = await player.TakeResource("water", 10);
                plant = water ? plant with { Water = plant.Water + 1 } : plant;
                says = water ? "apply_water" : "no_water";
                break;
            case 2:
                plant = plant with { Water = Math.Max(0, plant.Water - 1) };
                says = "remove_water";
                break;
            case 4 when plant.Food >= Plant.Most:
                says = "too_much_nutrients";
                break;
            case 4:
                // "ANY organic food. Organic foods range from creature meats to flora resources"
                bool food = await player.TakeResource("organic", 10);
                plant = food ? plant with { Food = plant.Food + 1 } : plant;
                says = food ? "apply_nutrients" : "no_nutrients";
                break;
            case 5:
                plant = plant with { Food = Math.Max(0, plant.Food - 1) };
                says = "remove_nutrients";
                break;
            case 6 when plant.Fruit > 0 && !player.HasRoomFor(1):
                says = "no_inventory";
                break;
            case 6 when plant.Fruit > 0:
                plant = plant with { Fruit = 0 };
                says = "pick_fruit";
                await player.Receive(Force.Family, Things.Melon);
                break;
        }
        await item.SetValues(("plant_data", plant.ToString()), ("plant_size", plant.Size.ToString()));
        if (says != "")
        {
            player.Tell(Force.Say(Garden, says));
        }
        int type = plant.Size switch { 0 => Things.PlantSmall, 1 => Things.PlantMedium, _ => Things.PlantLarge };
        if (item.Type != type)
        {
            await Become(player, item, type, plant);
        }
        await Choose(player, $"@{Garden}:plant_stage_{plant.Size + 1}", $"@{Garden}:health_{plant.Health}",
            [$"@{Garden}:water_level_{Math.Min(plant.Water / 2, 10)}", $"@{Garden}:nutrient_level_{Math.Min(plant.Food / 2, 10)}", $"@{Garden}:{(plant.Rate < 0 ? "growth_loss_1" : $"growth_rate_{plant.Rate * 3}")}",
                .. plant.Fruit > 0 ? new[] { $"@{Garden}:pick_fruit_menu" } : []]);
    }

    // Another shape of it is another thing: the old one goes when the new one is there.
    private static async Task Become(Player player, Item item, int type, Plant plant)
    {
        if (player.HasRoomFor(1) && await player.Receive(Force.Family, type, type == Things.PlantDead ? [] : [("plant_data", plant.ToString()), ("plant_size", plant.Size.ToString())]) != null)
        {
            item.Vanish();
        }
    }
}
