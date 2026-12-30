using System.Globalization;

namespace Scripts.Medicine;

/// <summary>
/// The medicine rules: what food and drink do, and how healers heal. The zone asks these
/// for every bite and every heal. What a food gives, for how long and how much it fills, and
/// what a medicine heals, are its own attributes; here is what they mean.
/// </summary>
/// <remarks>
/// Sources (docs/FOOD.md): the client's names and texts (obj_attr_n, combat_effects,
/// error_message, datatables/modifiers); "The New Chef Menu" (12 February 2004) and
/// the "Chef FAQ 3" by sciguyCO, his "Currently bugged chef items" (2004-2005) and
/// "Questions for Devs"; the swganh wiki's pages Food and Skill Buff Effects, Chef
/// Special Effect Foods and Regeneration.
/// For healing (docs/MEDICINE.md): the wiki's pages Injury Treatment, Wound Treatment, their
/// Speed, Medical Rating and those of the commands; the doctors' "docfaq" (2004); the notes of
/// the publishes. Numbers marked "reconstructed" are ours.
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
        "poison_disease_resist_eff",        // poison and disease don't take hold (LastingChance)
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
        ["mitigate_damage_eff"] = 100,
        // "The maximum experimental range for ranged healing and DoT medicines has been capped at
        // 48m" (notes, 16 December 2003)
        ["examine_heal_range"] = 48
    };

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

    // A looted stim (docs/FOOD.md, "Stims"): "it acts as drink, and each click fills half your drink bar" (a
    // player at Allakhazam, on the swganh wiki). The client has a name, an icon and texts for each skill mod.
    private const string StimFolder = "object/tangible/skill_buff/";
    private const double StimDrink = 50;

    // By the client's numbers (obj_attr_n:species0...), as the attribute race_restriction has them.
    private static readonly string[] Species = ["human", "rodian", "trandoshan", "moncal", "wookiee", "bothan", "twilek", "zabrak"];

    public override double Most(string attribute) => AtMost.GetValueOrDefault(attribute, double.PositiveInfinity);

    public override Meal Eat(Food food, string species)
    {
        if (food.Attributes.TryGetValue("race_restriction", out string? only))
        {
            if (only.EndsWith("speciespet", StringComparison.Ordinal))
            {
                if (species != "pet")
                {
                    return Meal.No("error_message:pets_only");
                }
            }
            else if (!only.EndsWith($"species{Array.IndexOf(Species, species)}", StringComparison.Ordinal))
            {
                return Meal.No("error_message:race_restriction");
            }
        }
        if (SpiceName(food.Template) is { } spice)
        {
            return Spice(food, spice);
        }
        if (food.Template.StartsWith(StimFolder, StringComparison.Ordinal))
        {
            return Stim(food);
        }
        return Effects(food) with { Food = food.Number("stomach_food"), Drink = food.Number("stomach_drink") };
    }

    // What the rest of the medics' work goes by.
    private static readonly Dictionary<string, double> Figures = new()
    {
        // "There is also a death timer of about 10 minutes in which the player must be revived within else they
        // will have to clone" (wiki, Revive Player): the time after which one is cloned anyway.
        ["revive_minutes"] = 10,
        // "There is a grogginess effect that lasts for 60 seconds. This effect causes the player to lose 100
        // points to all their attributes" (the same page; its -100 is an estimate), and another revival adds as much time.
        ["groggy_seconds"] = 60,
        ["groggy_stats"] = 100,
        // "The distance that the medic can be from the target to initiate a drag is 20 meters" (wiki, Drag
        // Incapacitated Player). How far above or below "too far" is: reconstructed.
        ["drag_range"] = 20,
        ["drag_height"] = 8,
        // Poison and disease from one pack bring their experience once, however many they hold on; 1: for each. Reconstructed.
        ["dot_experience_each"] = 0
    };

    public override double Figure(string name) => Figures.GetValueOrDefault(name, 0);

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

    // Which skill mod, how much and how long is what the item shows: "@stat_n:pistol_speed", "10", "5 minutes.".
    // Of the family of the food for the same skill mod, so that only one of them works at a time.
    private static Meal Stim(Food food)
    {
        string mod = food.Attributes.GetValueOrDefault("skill_modifier_name", "").Replace("@stat_n:", "", StringComparison.Ordinal);
        int bonus = Whole(food.Number("skill_modifier_amount"));
        _ = double.TryParse(food.Attributes.GetValueOrDefault("skill_modifier_length", "").Split(' ')[0], NumberStyles.Float,
            CultureInfo.InvariantCulture, out double minutes);
        if (mod == "" || bonus == 0 || minutes <= 0)
        {
            return Meal.No("combat_effects:no_additional_effect");
        }
        return new Meal
        {
            Drink = StimDrink,
            Buff = new MealBuff
            {
                Family = $"food.{mod}",
                InTheWay = "skill_buff_n:already_have",
                Lasts = minutes * 60,
                Amounts = One(mod, bonus),
                Icon = $"skill_buff_{mod}"
            },
            Says = "skill_buff_d:consume",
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

    // What the commands cost: "Mind Cost 140", "500", "1000"; "Causes 5 stat wounds each to your
    // focus and willpower, plus 2 battle fatigue", Quick Heal "10 wounds each" (wiki, their pages).
    // The fire blanket: "It costs approximately 200 mind points" (wiki, Extinguish Fire).
    // Heal Mind: "Mind Cost 430", "a base wound amount of 40 to mind, focus and willpower and a
    // base battle fatigue amount of 9", "wounds = base wounds * ((100 + BF) / 100)" (wiki, Heal
    // Mind and Mind Heal Wound Calculation).
    public override HealingCost HealingCost(Treatment treatment, double fatigue) => treatment switch
    {
        Treatment.HealMind => new(430, Whole(MindWounds * (100 + fatigue) / 100), 9, Whole(MindWounds * (100 + fatigue) / 100)),
        Treatment.TendDamage or Treatment.TendWound => new(500, 5, 2),
        Treatment.QuickHeal => new(1000, 10, 2),
        Treatment.FireBlanket => new(200),
        _ => new(140)
    };

    private const double MindWounds = 40;

    public override double Heals(Treatment treatment, Healing healing)
    {
        // "It now reduces bleeding at a rate of 3 times the medic's injury treatment" (notes, 13
        // November 2003).
        if (treatment == Treatment.FirstAid)
        {
            return 3 * Math.Max(healing.Skill, 1);
        }
        // "Cure Amount = [cure effectiveness] x (1 + (wound treatment mod / 100))" off the ticks (wiki,
        // Cure Poison Effectiveness; Extinguish Fire Effectiveness has taken it over); place and battle
        // fatigue aren't in it.
        if (treatment is Treatment.Cure or Treatment.FireBlanket)
        {
            return Whole(healing.Power * (100 + healing.Skill) / 100);
        }
        // "Area Cures heal a dot tick at the rate of: ... dot tick damage - Cure effectiveness" (the same
        // page). What makes resistant is as good as it was made: of the enhancements only the "stat
        // enhancement buffs are affected by the Wound Treatment modifiers" (wiki, Heal Enhance).
        if (treatment is Treatment.AreaCure or Treatment.ResistPack)
        {
            return Whole(healing.Power);
        }
        // "Real tick damage = ((disease effectiveness) * (1 + (CM effectiveness) / 100))", and the same for poison (the combat
        // medics' FAQ; wiki, Apply Poison Formulas). What the target's battle fatigue adds comes with each tick.
        if (treatment is Treatment.ApplyPoison or Treatment.ApplyDisease)
        {
            return Whole(healing.Power * (100 + healing.Skill) / 100);
        }
        // "I would recommend that the resuscitation packs give a random amount of ham between 1-50% of the player's max
        // health and also the same with the chance to cure the player's current wounds" (wiki, Revive Player): nobody
        // knew the numbers, only that there is some health and that wounds go.
        if (treatment is Treatment.Revive or Treatment.ReviveWounds)
        {
            return healing.Power <= 0 ? 0 : Math.Max(Whole(healing.Power * (1 + healing.Roll * 49) / 100), 1);
        }
        // "base heal amount x (1 + ((100 + CM_Effectiveness_Mod) / 100))", with a base of 400: the wiki's
        // estimate from two reports of 1000 and more. Whether part of it was chance isn't known: it
        // is always all of it, our own choice. "Unaffected by battle fatigue".
        if (treatment == Treatment.HealMind)
        {
            return Whole(400 * (200 + healing.Skill) / 100);
        }
        double power = treatment switch
        {
            // "said that the amount healed is on par to Stim A's", which are 75 to 100 (wiki)
            Treatment.TendDamage => Between(75, 100, healing.Roll),
            Treatment.QuickHeal => Between(400, 1000, healing.Roll),
            Treatment.TendWound => Between(1, 20, healing.Roll),
            _ => healing.Power
        };

        // "Heal Power x Environment x [(100 + Injury Treatment Skill ...) / 100]" and the same for
        // wounds and for what raises a stat. Damage can be healed everywhere, and no place makes less of it: our own choice.
        // Thrown ones know no place: "((stimpack power) * (1 + (CM effectiveness) / 100))".
        double place = treatment switch
        {
            Treatment.WoundPack or Treatment.TendWound or Treatment.EnhancePack => healing.Place,
            Treatment.RangedStimpack or Treatment.AreaStimpack => 1,
            _ => Math.Max(healing.Place, 1)
        };
        double healed = power * place * (100 + healing.Skill) / 100;

        // "Heal - [Heal x (Battle Fatigue-250) / 1000]"; Quick Heal "bypasses effects from battle
        // fatigue".
        if (treatment != Treatment.QuickHeal && healing.Fatigue > 250)
        {
            healed -= healed * (Math.Min(healing.Fatigue, 1000) - 250) / 1000;
        }
        // never for nothing, if there is any power at all: our own choice
        return power > 0 ? Math.Max(Whole(healed), 1) : 0;
    }

    // "( ( 100-foodbuff)/100 ) x ( ( 100 - InjuryTreatmentSpeed ) /100 ) x base healing speed", 10
    // seconds, and "4 seconds is the absolute minimum for injury healing actions". Wounds: "10
    // seconds at Novice medic and decreases to about 6 seconds at master doctor" (who has 100),
    // "1 second is the absolute minimum", and the enhancements with them. Thrown medicine and Heal Mind as injuries, by the ranged
    // injury treatment speed.
    public override double HealingWait(Treatment treatment, double speed, double less)
    {
        bool wounds = treatment is Treatment.WoundPack or Treatment.TendWound or Treatment.ResistPack or Treatment.EnhancePack;
        double seconds = 10 * (100 - Math.Min(speed, 100) * (wounds ? 0.4 : 1)) / 100;
        return Math.Max(seconds * (100 - Math.Min(less, 100)) / 100, wounds ? 1 : 4);
    }

    // "The maximum distance any item can be used at is 64 meters", "Total Range = range Stat from pack *
    // (1 + (healingrangemod / 100))" (wiki, Medpack Range).
    public override double HealingRange(double range, double skill) => Math.Min(range * (100 + skill) / 100, 64);

    // "Total Damage Healed / 4", "2.5 * wound amount healed", and "You do not gain experience for
    // using this" for what needs no medicine. A cure as much as it takes off the ticks: reconstructed, after
    // the combat medics' "the xp equivalent to the rated effectiveness of the poison pack". Whether what makes
    // resistant brings any "is currently unknown" (wiki, Heal Enhance): none. What raises a stat: "1 point of
    // experience for every 2 points increased" (there). Poison and disease: "((poison pack effectiveness) * (1 + (CM
    // effectiveness) / 100))" (wiki, Apply Poison).
    public override double HealingExperience(Treatment treatment, double healed) => treatment switch
    {
        Treatment.Stimpack or Treatment.RangedStimpack or Treatment.AreaStimpack => Math.Floor(healed / 4),
        Treatment.WoundPack => Math.Floor(healed * 2.5),
        Treatment.FireBlanket or Treatment.Cure or Treatment.AreaCure => healed,
        Treatment.EnhancePack => Math.Floor(healed / 2),
        Treatment.Revive => ReviveExperience + Math.Floor(healed / 4),
        Treatment.ReviveWounds => Math.Floor(healed * 2.5),
        Treatment.ApplyPoison or Treatment.ApplyDisease => healed,
        _ => 0
    };

    // "Revive player offers a base experience of about 700", and more for "amount of health healed" and "amount of wounds
    // healed" (wiki, Revive Player); "anywhere from 670 to 1K per revive" (a doctor, there). By the rates of the other packs:
    // reconstructed.
    private const double ReviveExperience = 700;

    // "All player structures ... have a 1.0 rating, as do NPC med centers", "a basic camp has a
    // rating of .65" (wiki, Medical Rating); the others: Camp Healing Rates, oldid 60713, and the
    // posts it quotes ("I am in a Improved Camp at the moment, and I get .75", "My field bases give
    // a .95"). The same rating is how much faster damage regenerates in the camp (CampRegion).
    private static readonly (string Template, double Rating)[] Camps =
    [
        ("scout_camp_s0", 0.65),    // basic
        ("scout_camp_s1", 0.65),    // multiperson
        ("scout_camp_s2", 0.75),    // improved
        ("scout_camp_s3", 0.85),    // high quality
        ("scout_camp_s4", 0.95),    // field base
        ("scout_camp_s5", 1.00)     // high tech field base
    ];

    public override double PlaceRating(HealingSite site, string template) => site switch
    {
        HealingSite.PlayerBuilding => 1,
        HealingSite.Building => template.Contains("hospital", StringComparison.Ordinal) ? 1 : 0,
        HealingSite.Camp => Camps.Where(camp => template.Contains(camp.Template, StringComparison.Ordinal))
            .Select(camp => camp.Rating).DefaultIfEmpty(Camps[0].Rating).First(),
        _ => 0
    };

    // Poison ticks every 10 s, a disease every 40 (wiki, Poison and Diseases).
    private const double PoisonInterval = 10;
    private const double DiseaseInterval = 40;

    // "Real tick damage = ((disease effectiveness) * (1 + (CM effectiveness) / 100)) * (1 + (target battle
    // fatigue / 100))", "Battle fatigue incurred = base tick damage * .075" (the combat medics' FAQ,
    // February 2005): of what it is without the battle fatigue that is there. As many wounds as
    // damage (wiki, Diseases).
    private const double DiseaseGrows = 1;
    private const double DiseaseFatigue = 0.075;

    // Bleeding and fire as from combat moves (combat/rules.cs, with the sources). A weapon's fire: "Fire
    // Dot Strength * 0.02 * (100 + BF) / 100" wounds (wiki, Fire Dots).
    public override LastingTicks Lasting(LastingKind kind, double strength, double seconds, double interval)
    {
        double between = interval > 0 ? interval : kind switch
        {
            LastingKind.Bleeding => Combat.Rules.BleedInterval,
            LastingKind.Fire => Combat.Rules.FireInterval,
            LastingKind.Poison => PoisonInterval,
            _ => DiseaseInterval
        };
        int count = Math.Max(1, (int)Math.Floor(seconds / between + 1e-6));
        return kind switch
        {
            LastingKind.Bleeding => new(between, count, Math.Max(1, strength * Combat.Rules.BleedWounds / count)),
            LastingKind.Fire => new(between, count, strength * Combat.Rules.FireWounds, strength * Combat.Rules.FireFatigue,
                WoundsGrow: Combat.Rules.FireWoundsGrow),
            LastingKind.Poison => new(between, count),
            _ => new(between, count, strength, strength * DiseaseFatigue, DiseaseGrows, DiseaseGrows)
        };
    }

    // "Dot application success and resist rate is always at least 5%" (wiki, Dot Application Chance). Its
    // formula, 100 x (1 - resistance / potency / 1.75), gives 43% where both are equal, though it is only
    // known to be 50 there: so 2 instead of 1.75, reconstructed. "Each source of resistance that a
    // defending target has makes its own separate roll". Cho-Nor-Hoola "will reduce the chance of a poison and
    // disease effect being applied to the player by the given percentage", and Blood Chowder that of a
    // bleeding (wiki, Food and Skill Buff Effects).
    private const double LeastChance = 5;
    private const double EqualResistance = 2;

    public override double LastingChance(double potency, Resistance against)
    {
        double TakesHold(double resistance) => resistance <= 0 ? 1
            : Math.Clamp(1 - resistance / Math.Max(potency, 1) / EqualResistance, LeastChance / 100, 1 - LeastChance / 100);
        double chance = TakesHold(against.Skill) * TakesHold(against.Medicine) * (1 - Math.Clamp(against.Food, 0, 100) / 100);
        return Math.Clamp(100 * chance, LeastChance, 100 - LeastChance);
    }

    // A whole number, both ends as likely as the rest.
    private static double Between(int least, int most, double roll) =>
        least + Math.Min(Math.Floor(roll * (most - least + 1)), most - least);

    private double Applied(Food food, string attribute) => Math.Min(food.Number(attribute), Most(attribute));

    private static int Whole(double value) => (int)Math.Floor(value + 0.5);

    private static Dictionary<string, int> One(string name, double amount) => new() { [name] = Whole(amount) };
}
