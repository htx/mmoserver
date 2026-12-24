namespace Scripts.Medicine;

/// <summary>
/// The medicine rules: for now, what food and drink do. The zone asks these for
/// every bite. What a food gives, for how long and how much it fills are its own
/// attributes, from the crafting data; here is what they mean.
/// </summary>
/// <remarks>
/// Sources (docs/FOOD.md): the client's names and texts (obj_attr_n, combat_effects,
/// error_message, datatables/modifiers); "The New Chef Menu" (12 February 2004) and
/// the "Chef FAQ 3" by sciguyCO, his "Currently bugged chef items" (2004-2005) and
/// "Questions for Devs"; the swganh wiki's pages Food and Skill Buff Effects, Chef
/// Special Effect Foods and Regeneration. Numbers marked "reconstructed" are ours.
///
/// medicine_rules_unittest.cc checks them: a server that changes them on purpose
/// will see it fail.
/// </remarks>
public sealed class Rules : MedicineRules
{
    // What works for the next time only, or the next few, is gone after an hour if it
    // isn't used: "Triggered effect foods have a built-in timer of 60m" (Chef FAQ 3).
    private const double UnusedFor = 3600;

    private static readonly string[] Stats =
    [
        "attr_health", "attr_strength", "attr_constitution", "attr_action", "attr_quickness", "attr_stamina",
        "attr_mind", "attr_focus", "attr_willpower"
    ];

    // Food for a skill: the item has the name of the skill mod and what it adds. It adds it
    // for everybody ("a non-scout eating Travel Biscuits ... will travel faster when going
    // up hills"); a skill that needs a command only helps who has that.
    private static readonly HashSet<string> SkillMods =
    [
        "blind_defense", "block", "camouflage", "creature_harvesting", "creature_hit_bonus", "dizzy_defense",
        "healing_dance_wound", "healing_music_wound", "healing_wound_treatment", "intimidate_defense",
        "knockdown_defense", "mask_scent", "melee_defense", "ranged_defense", "slope_move", "stun_defense",
        "surveying", "tame_bonus", "trapping", "unarmed_damage"
    ];

    // What works as long as `duration` says.
    private static readonly string[] Timed =
    [
        "dodge_attack_eff",                 // attacks miss (combat rules)
        "bleed_resist_eff",                 // bleeding doesn't take hold (combat rules)
        "fire_resist_eff",                  // fire and heat do less (combat rules)
        "accelerate_entertainer_buff_eff"   // the eater's audience gathers its buffs faster
    ];

    // What works a number of times: as often as the item says, or once.
    private static readonly (string Effect, string Times, bool OutlivesDeath)[] Counted =
    [
        ("mitigate_damage_eff", "mitigate_damage_dur", false),  // attacks that hit do less (combat rules)
        ("heal_recovery_eff", "heal_recovery_dur", false),      // a healer waits less for his next heal
        ("xp_increase_eff", "xp_increase_dur", false),          // more experience, but not for crafting
        ("craft_bonus_eff", "", false),                         // assembles better
        ("experiment_bonus_eff", "", false),                    // experiments better, with no point more
        ("incap_recovery_eff", "", false),                      // gets up sooner
        ("reduce_spice_downtime_eff", "", false),               // the downer of the next spice is shorter
        ("reduce_clone_wounds_eff", "", true)                   // is cloned with fewer wounds: works after death
    ];

    // Percent of something that is taken away. Good additives would make it all: Burst Run for
    // nothing and without a rest, up again at once. Our own choice: a tenth always stays.
    // Except Flameout's, which could take all of three to six attacks without any additive
    // ("Flameout's 90-100% damage reduction": Chef FAQ 3; 70-100% in the Food Chart 1.1).
    // Crafting asks as well, so an item never says more than it does.
    private static readonly Dictionary<string, double> AtMost = new()
    {
        ["dodge_attack_eff"] = 90, ["bleed_resist_eff"] = 90, ["fire_resist_eff"] = 90, ["accelerate_entertainer_buff_eff"] = 90,
        ["heal_recovery_eff"] = 90, ["incap_recovery_eff"] = 90, ["reduce_clone_wounds_eff"] = 90, ["slow_dot_v1"] = 90,
        ["burst_run_v1"] = 90, ["burst_run_v2"] = 90, ["poison_disease_resist_eff"] = 90, ["reduce_spice_downtime_eff"] = 90,
        ["mitigate_damage_eff"] = 100
    };

    // There is nothing yet that these could work on: no poison and no disease. Nobody shall
    // waste them.
    private static readonly string[] NotYet = ["poison_disease_resist_eff"];

    // Spice (docs/SPICE.md): what it gives and how long are the item's attributes, from the
    // wiki's Using Spice. "Downers last for one-third of the active time", but for the two
    // that are extracts of creatures: 240 s after 240 s, and 180 after 60 (there, "Unconfirmed").
    private const double DownerOfActive = 1.0 / 3;
    private static readonly Dictionary<string, double> OtherDowners = new() { ["kliknik_boost"] = 1, ["kwi_boost"] = 3 };

    // "There is a 50 second interval between that and when the player begins to Puke. Once the
    // player pukes, they have then completely lost the spice bonus and are now on the negative
    // effects". The wiki's log of a Thruster Head, 133 s of downer, has 43 s: a third at most.
    private const double DownerFalls = 50;
    private const double DownerFallsAtMost = 1.0 / 3;

    // "Perhaps 1-4 over a random interval during the downer period", and in that log 42 and 45 s
    // apart. How likely another time is: reconstructed.
    private const double SickAgainChance = 0.75;
    private const double SickAgainLeast = 40;
    private const double SickAgainMost = 50;

    // "Dustcrepe can only have its affect applied once every 15 minutes" (wiki; the client's
    // slow_dot_wait).
    private const double SlowDotsWait = 900;

    // What /regeneration gives a Trandoshan, 175 constitution for 5 minutes (wiki,
    // Regeneration), which the food makes happen at once, and more of it ("an effect that is
    // immediate": wiki, Food and Skill Buff Effects).
    private const double Regeneration = 175;
    private const double RegenerationLasts = 300;

    // The Wookiees' roar intimidates (the client, cmd_d:wookieeroar), like the brawlers'
    // first Intimidate with 25% (command table). What the food adds to it: reconstructed.
    private const double RoarChance = 25;

    // By the client's numbers (obj_attr_n:species0...), as the attribute race_restriction has them.
    private static readonly string[] Species = ["human", "rodian", "trandoshan", "moncal", "wookiee", "bothan", "twilek", "zabrak"];

    public override double Most(string attribute) => AtMost.GetValueOrDefault(attribute, double.PositiveInfinity);

    public override Meal Eat(Food food, string species)
    {
        if (food.Attributes.TryGetValue("race_restriction", out string? only))
        {
            if (only.EndsWith("speciespet", StringComparison.Ordinal))
            {
                return Meal.No("error_message:pets_only");
            }
            if (!only.EndsWith($"species{Array.IndexOf(Species, species)}", StringComparison.Ordinal))
            {
                return Meal.No("error_message:race_restriction");
            }
        }
        if (NotYet.Any(food.Has))
        {
            return Meal.No("combat_effects:no_additional_effect");
        }
        if (SpiceName(food.Template) is { } spice)
        {
            return Spice(food, spice);
        }
        return Effects(food) with { Food = food.Number("stomach_food"), Drink = food.Number("stomach_drink") };
    }

    public override double SickAgain(double whether, double when) =>
        whether < SickAgainChance ? SickAgainLeast + when * (SickAgainMost - SickAgainLeast) : 0;

    // "muon_gold" of ".../food/spice/shared_spice_muon_gold.iff". The two extracts have a second
    // template, .../creature_bio_effects/shared_bio_kwi_adrenal_boost.iff.
    private static string? SpiceName(string template)
    {
        string file = template[(template.LastIndexOf('/') + 1)..].Replace(".iff", "", StringComparison.Ordinal);
        return file.StartsWith("shared_spice_", StringComparison.Ordinal) ? file["shared_spice_".Length..]
            : file == "shared_bio_kliknik_fortitude_boost" ? "kliknik_boost"
            : file == "shared_bio_kwi_adrenal_boost" ? "kwi_boost"
            : null;
    }

    // "Players may only have the effect of one spice at a time", and the downer is one. It
    // doesn't fill the stomach, and adds up with everything else.
    private static Meal Spice(Food food, string name)
    {
        Dictionary<string, int> stats = StatsOf(food);
        double lasts = food.Number("duration");
        if (stats.Count == 0 || lasts <= 0)
        {
            return Meal.No("combat_effects:no_additional_effect");
        }
        double downer = lasts * OtherDowners.GetValueOrDefault(name, DownerOfActive);
        return new Meal
        {
            Buff = new MealBuff
            {
                Family = "spice",
                InTheWay = "spice/spice:sys_already_spiced",
                Lasts = lasts,
                Amounts = stats,
                Icon = $"spice.{name}.up",
                Downer = new Downer
                {
                    Name = name,
                    Lasts = downer,
                    Falls = Math.Min(DownerFalls, downer * DownerFallsAtMost),
                    // so it is spelled in the client's table
                    Icon = name == "kwi_boost" ? "spice.kwo_boost.down" : $"spice.{name}.down"
                }
            },
            Says = $"spice/spice:{name}_consume",
            OwnWords = true
        };
    }

    private static Dictionary<string, int> StatsOf(Food food) =>
        Stats.Where(food.Has).ToDictionary(stat => stat, stat => Whole(food.Number(stat)));

    private Meal Effects(Food food)
    {
        double duration = food.Number("duration");

        // Several of these run beside each other, only the stomach sets a limit.
        Dictionary<string, int> stats = StatsOf(food);
        if (stats.Count > 0)
        {
            return new Meal { Buff = new MealBuff { Family = "food.stats", Same = SameBuff.Stacks, Lasts = duration, Amounts = stats } };
        }

        // Of everything else one of a kind at a time.
        foreach (string mod in SkillMods.Where(food.Has))
        {
            return new Meal
            {
                Buff = new MealBuff { Family = $"food.{mod}", Lasts = duration, Amounts = One(mod, food.Number(mod)) },
                Says = new GameText("combat_effects:skill_mod_buffed", $"stat_n:{mod}")
            };
        }
        if (food.Has("attack_accuracy_eff"))
        {
            int accuracy = Whole(food.Number("attack_accuracy_eff"));
            Dictionary<string, int> both = new() { ["ranged_accuracy"] = accuracy, ["melee_accuracy"] = accuracy };
            return new Meal { Buff = new MealBuff { Family = "food.attack_accuracy_eff", Lasts = duration, Amounts = both } };
        }
        foreach (string effect in Timed.Where(food.Has))
        {
            return new Meal { Buff = new MealBuff { Family = $"food.{effect}", Lasts = duration, Amounts = One(effect, Applied(food, effect)) } };
        }
        foreach ((string effect, string times, bool outlivesDeath) in Counted.Where(counted => food.Has(counted.Effect)))
        {
            return new Meal
            {
                Buff = new MealBuff
                {
                    Family = $"food.{effect}",
                    Lasts = UnusedFor,
                    Uses = times != "" ? Math.Max(1, Whole(food.Number(times))) : 1,
                    OutlivesDeath = outlivesDeath,
                    Amounts = One(effect, Applied(food, effect))
                }
            };
        }

        // At once.
        if (food.Has("mind_heal"))
        {
            return new Meal { Effect = MealEffect.HealMind, Amount = Whole(food.Number("mind_heal")) };
        }
        if (food.Has("food_reduce_v1"))
        {
            return new Meal { Effect = MealEffect.Digest, Amount = Whole(food.Number("food_reduce_v1")) };
        }
        if (food.Has("burst_run_v1"))
        {
            return new Meal { Effect = MealEffect.BurstRun, Amount = Whole(Applied(food, "burst_run_v1")), Second = Whole(Applied(food, "burst_run_v2")) };
        }
        if (food.Has("wookiee_roar_v1"))
        {
            return new Meal { Effect = MealEffect.Roar, Amount = RoarChance + Whole(food.Number("wookiee_roar_v1")) };
        }
        if (food.Has("enhanced_regen_v1"))
        {
            double constitution = Regeneration * (100 + Whole(food.Number("enhanced_regen_v1"))) / 100;
            return new Meal
            {
                Buff = new MealBuff { Family = "innate.regeneration", Lasts = RegenerationLasts, Amounts = One("attr_constitution", constitution) },
                Says = "innate:regen_active"
            };
        }
        if (food.Has("slow_dot_v1"))
        {
            // The buff is only the waiting time, also for who has died or left meanwhile.
            return new Meal
            {
                Effect = MealEffect.SlowDots,
                Amount = Whole(Applied(food, "slow_dot_v1")),
                Buff = new MealBuff
                {
                    Family = "food.slow_dot_wait",
                    InTheWay = "combat_effects:slow_dot_wait",
                    Lasts = SlowDotsWait,
                    OutlivesDeath = true,
                    Amounts = new Dictionary<string, int>()
                }
            };
        }

        // Bread, melons and whatever else is only for the taste, and the cooks' components.
        return new Meal();
    }

    private double Applied(Food food, string attribute) => Math.Min(food.Number(attribute), Most(attribute));

    private static int Whole(double value) => (int)Math.Floor(value + 0.5);

    private static Dictionary<string, int> One(string name, double amount) => new() { [name] = Whole(amount) };
}
