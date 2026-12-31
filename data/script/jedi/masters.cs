using System.Numerics;

namespace Scripts.Jedi;

/// <summary>A box of the five disciplines, as the client's skills have it: experience (jedi_general), skill points, and the boxes before it.</summary>
internal sealed record Discipline(string Skill, int Cost, int Points, string[] Needs);

/// <summary>
/// Who teaches a Jedi (docs/JEDI.md): each has one of his own, any of the galaxy's trainers of the six basic professions, and /findMyTrainer shows him the way. To him the trainer
/// speaks as a Jedi's; to everybody else, and to him about anything else, as always.
/// </summary>
internal sealed class Masters : Script
{
    private const string Texts = "jedi_trainer", Spam = "jedi_spam", Waypoint = "Jedi Skill Trainer";
    private static readonly string[] mPlanets = ["corellia", "dantooine", "dathomir", "endor", "lok", "naboo", "rori", "talus", "tatooine", "yavin4"];

    private readonly HashSet<ulong> mBusy = [];
    private List<(ulong Id, uint Planet, Vector3 At)> mTrainers = [];
    private Discipline[] mBoxes = [];

    protected override async Task Run()
    {
        // In the open only: somebody who hides one doesn't put him in a house of a guild. Those of the players' cities aren't among them either.
        mTrainers = [.. (await Db.Query($"""
            SELECT id, planet_id, x, y, z FROM {Db.Table("persistent_npcs")} WHERE parentId = 0 AND planet_id < {mPlanets.Length}
               AND stf_variable_id IN ('trainer_artisan', 'trainer_brawler', 'trainer_entertainer', 'trainer_marksman', 'trainer_medic', 'trainer_scout') ORDER BY id
            """)).Select(r => (r.Id(0), (uint)r.Int(1), new Vector3((float)r.Number(2), (float)r.Number(3), (float)r.Number(4))))];
        mBoxes = [.. (await Db.Query($"""
            SELECT s.skill_name, s.skill_xp_cost, s.skill_points_required, GROUP_CONCAT(n.skill_name SEPARATOR ' ') FROM {Db.Table("skills")} s
              LEFT JOIN {Db.Table("skills_skill_skillsrequired")} r ON (r.skill_id = s.skill_id) LEFT JOIN {Db.Table("skills")} n ON (n.skill_id = r.required_skill)
             WHERE s.skill_name REGEXP '^force_discipline_.*_(novice|0[1-4]|master)$' GROUP BY s.skill_id ORDER BY s.skill_id
            """)).Select(r => new Discipline(r.Text(0), r.Int(1), r.Int(2), r.Text(3).Split(' ', StringSplitOptions.RemoveEmptyEntries)))];
        On("command_used", e =>
        {
            if (e.Text("command").Equals("findmytrainer", StringComparison.OrdinalIgnoreCase))
            {
                Find(new Player(e.Subject));
            }
        });
        foreach ((ulong id, _, _) in mTrainers.Where(t => t.Planet == World.PlanetId))
        {
            OnTalk(new Npc(id), player =>
            {
                if (!IsJedi(player) || TrainerOf(player) is not { } mine || mine.Id != id)
                {
                    return false;
                }
                _ = Teach(player, new Npc(id));
                return true;
            });
        }
    }

    private static bool IsJedi(Player player) => player.HasSkill(Trials.Padawan);

    private (ulong Id, uint Planet, Vector3 At)? TrainerOf(Player player) => mTrainers.Count > 0 ? mTrainers[TrialRules.Pick(player.Id, mTrainers.Count)] : null;

    private void Find(Player player)
    {
        if (!IsJedi(player) || TrainerOf(player) is not { } trainer)
        {
            player.Tell(Force.Say(Spam, "unable_to_locate_trainer"));
            return;
        }
        player.AddWaypoint(Waypoint, trainer.At, mPlanets[trainer.Planet]);
        player.Tell(Force.Say(Spam, "waypoint_created_to_trainer"));
    }

    private bool MayLearn(Player player, Discipline box) => !player.HasSkill(box.Skill) && box.Needs.All(player.HasSkill);

    /// <summary>What he can learn now of the disciplines, in this trainer's words (the client's jedi_trainer and those of the two enclaves).</summary>
    public async Task Teach(Player player, Npc trainer, string texts = Texts)
    {
        if (!mBusy.Add(player.Id))
        {
            return;
        }
        try
        {
            trainer.Face(player);
            trainer.Say(new Message(texts, "greeting"), player);
            Discipline[] next = [.. mBoxes.Where(b => MayLearn(player, b))], now = [.. next.Where(b => player.Experience("jedi_general") >= b.Cost)];
            if (next.Length == 0)
            {
                trainer.Say(new Message(texts, "topped_out"), player);
                return;
            }
            int? chosen = await Choose(player, $"@{Spam}:trainer_waypoint_name", $"@{texts}:{(now.Length > 0 ? "msg2_1" : "msg2_2")}", (now.Length > 0 ? now : next).Select(b => $"@skl_n:{b.Skill}"));
            if (chosen is not { } number || now.Length == 0)
            {
                return;
            }
            Discipline box = now[number];
            if (!MayLearn(player, box) || player.Experience("jedi_general") < box.Cost || Vector3.Distance(player.WorldPosition, trainer.WorldPosition) > 12)
            {
                return;
            }
            if (player.SkillPointsLeft < box.Points)
            {
                player.Tell(new Message(texts, "nsf_skill_pts") { Number = box.Points - Math.Max(player.SkillPointsLeft, 0), OtherKey = ("skl_n", box.Skill) });
                return;
            }
            if (!player.Teach(box.Skill, true))
            {
                player.Tell(new Message(texts, "prose_train_failed") { OtherKey = ("skl_n", box.Skill) });
            }
        }
        finally
        {
            mBusy.Remove(player.Id);
        }
    }
}
