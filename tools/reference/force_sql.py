#!/usr/bin/env python3
"""Writes migration 370, what the powers of the Force do (docs/JEDI.md):

    python3 tools/reference/force_sql.py > mmoserverdb/migrations/370_force_powers.sql

What a power costs, its icon, animation and effect are the client's or the base data's; what it does is the players' guide's of January
2005 (FAQ) and the swganh wiki's (wiki). "ours": no source has a number.
The icons' names were wrong in 370 and are put right by 373; here they are as they should be.
"""
from village_sql import insert, q

HEAD = """-- What the powers of the Force do (docs/JEDI.md), written by tools/reference/force_sql.py: edit that, not this. The server reads it when a zone
-- starts (ForceManager). What a power costs is in command_table (forcecost).
--
-- Safe to run twice; without it the powers do nothing.
USE swganh;

CREATE TABLE IF NOT EXISTS force_powers (
  command VARCHAR(40) NOT NULL PRIMARY KEY,
  kind VARCHAR(16) NOT NULL COMMENT 'attack, choke, weaken, buff, heal, wounds, fatigue, states, cure, total, channel, transfer, drain, meditate, calm, scare, enrage, trick, regain',
  target VARCHAR(8) NOT NULL COMMENT 'enemy, self, other, animal',
  shape VARCHAR(8) NOT NULL DEFAULT 'single' COMMENT 'single, cone (from him to his target) or area (around him)',
  reach FLOAT NOT NULL DEFAULT 32 COMMENT 'metres',
  width FLOAT NOT NULL DEFAULT 0 COMMENT 'of a cone at its end, metres',
  accuracy VARCHAR(40) NOT NULL DEFAULT '' COMMENT 'the skill modifier; none: it always lands',
  low INT NOT NULL DEFAULT 0 COMMENT 'damage or healing, least',
  high INT NOT NULL DEFAULT 0 COMMENT 'and most',
  pools VARCHAR(8) NOT NULL DEFAULT '' COMMENT 'H, A and M; none: of an attack a random one',
  effects VARCHAR(80) NOT NULL DEFAULT '' COMMENT 'name:chance:seconds, with spaces',
  seconds INT NOT NULL DEFAULT 0 COMMENT 'how long it lasts, or ticks',
  gives VARCHAR(120) NOT NULL DEFAULT '' COMMENT 'name=amount, with spaces: what a buff gives',
  family VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'of these only one, the stronger',
  strength TINYINT NOT NULL DEFAULT 1,
  icon VARCHAR(40) NOT NULL DEFAULT '',
  animation VARCHAR(60) NOT NULL DEFAULT '' COMMENT 'of the client\\'s combat_manager',
  effect VARCHAR(60) NOT NULL DEFAULT '' COMMENT 'the client\\'s, on himself',
  delay INT NOT NULL DEFAULT 4000 COMMENT 'ms until the next move',
  source VARCHAR(200) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
"""

COLUMNS = ("command", "kind", "target", "shape", "reach", "width", "accuracy", "low", "high", "pools", "effects", "seconds", "gives", "family", "strength", "icon",
           "animation", "effect", "delay", "source")
DEFAULTS = dict(shape="single", reach=32, width=0, accuracy="", low=0, high=0, pools="", effects="", seconds=0, gives="", family="", strength=1, icon="", animation="",
                effect="", delay=4000)
CONE = dict(shape="cone", width=32)                                     # "32 m cone": how wide is ours
MINUTE = 60

POWERS = {}


def power(name, kind, target, source, **more):
    POWERS[name] = dict(DEFAULTS, command=name, kind=kind, target=target, source=source, **more)


# ---- attacks
LIGHTNING = dict(accuracy="forcelightning_accuracy")
HALF = "damage: wiki, reconstructed as half of the second's; range: wiki"
power("forceLightningSingle1", "attack", "enemy", HALF, low=1200, high=2400, animation="force_lightning_1_particle_level_1_light", **LIGHTNING)
power("forceLightningSingle2", "attack", "enemy", "wiki; how often it stuns, and how long: ours", low=2400, high=4800, effects="stun:50:30", animation="force_lightning_1_particle_level_5_medium", **LIGHTNING)
power("forceLightningCone1", "attack", "enemy", HALF, low=1200, high=2400, animation="force_lightning_1_arc_particle_level_1_light", **CONE, **LIGHTNING)
power("forceLightningCone2", "attack", "enemy", "wiki; how often it dizzies, and how long: ours", low=2400, high=4800, effects="dizzy:50:30", animation="force_lightning_1_arc_particle_level_5_medium", **CONE, **LIGHTNING)
MIND = dict(accuracy="mindblast_accuracy", low=600, high=1200, pools="M", effects="stun:100:30 dizzy:100:30")
power("mindBlast1", "attack", "enemy", "wiki; the seconds: ours", animation="force_mind_blast_1_particle_level_1_light", **MIND)
power("mindBlast2", "attack", "enemy", "wiki; the seconds: ours", animation="force_mind_blast_1_arc_particle_level_1_medium", **CONE, **MIND)
THROW = dict(accuracy="forcethrow_accuracy", low=600, high=1200, effects="stun:100:30")
power("forceThrow1", "attack", "enemy", "wiki, reconstructed as Mind Blast''s; the seconds: ours", animation="force_throw_1_particle_level_1_light", **THROW)
power("forceThrow2", "attack", "enemy", "wiki, reconstructed as Mind Blast''s; the seconds: ours", animation="force_throw_1_arc_particle_level_1_medium", **CONE, **THROW)
DOWN = dict(accuracy="forceknockdown_accuracy", effects="knockdown:100:5")
power("forceKnockdown1", "attack", "enemy", "wiki", animation="force_knockdown_1_particle_level_1", **DOWN)
power("forceKnockdown2", "attack", "enemy", "wiki", animation="force_knockdown_1_arc_particle_level_1", **CONE, **DOWN)
power("forceKnockdown3", "attack", "enemy", "wiki", shape="area", animation="force_knockdown_1_arc_particle_level_1", **DOWN)
FEAR = dict(accuracy="forceintimidate_accuracy")
power("forceIntimidate1", "attack", "enemy", "wiki", effects=f"intimidate:100:{MINUTE}", animation="force_intimidate_chain", **CONE, **FEAR)
power("forceIntimidate2", "attack", "enemy", "wiki", shape="area", reach=16, effects="intimidate:100:90", animation="force_intimidate_chain", **FEAR)
power("forceWeaken1", "weaken", "enemy", "wiki", accuracy="forceweaken_accuracy", high=500, seconds=90, family="force.weaken", animation="force_weaken_1_particle_level_1_light")
power("forceWeaken2", "weaken", "enemy", "wiki", accuracy="forceweaken_accuracy", high=600, seconds=120, family="force.weaken", strength=2, animation="force_weaken_1_particle_level_1_medium")
power("forceChoke", "choke", "enemy", "wiki: five ticks, one every five seconds", low=200, high=390, pools="H", seconds=5, animation="force_choke_1_particle_level_1_medium")
power("drainForce", "drain", "enemy", "wiki, FAQ", low=100, high=100, animation="force_drain_1")
# ---- on himself
SELF = dict(delay=1500)
for n, (part, minutes) in enumerate(((25, 15), (45, 30)), 1):
    power(f"forceArmor{n}", "buff", "self", "FAQ", seconds=minutes * MINUTE, gives=f"force_armor={part} force_armor_cost={(50, 30)[n - 1]}", family="force.armor", strength=n, icon=f"jedi.force_armor.{n}",
          effect="clienteffect/pl_force_armor_self.cef", **SELF)
    power(f"forceShield{n}", "buff", "self", "FAQ", seconds=minutes * MINUTE, gives=f"force_shield={part} force_shield_cost={(50, 30)[n - 1]}", family="force.shield", strength=n, icon=f"jedi.force_shield.{n}",
          effect="clienteffect/pl_force_shield_self.cef", **SELF)
for n, (back, off, seconds) in enumerate(((65, 15, 30), (95, 25, 60)), 1):
    power(f"forceFeedback{n}", "buff", "self", "FAQ", seconds=seconds, gives=f"force_feedback={back}", family="force.feedback", strength=n, icon=f"jedi.force_feedback.{n}",
          effect="clienteffect/pl_force_feedback_self.cef", **SELF)
    power(f"forceAbsorb{n}", "buff", "self", "wiki", seconds=seconds, gives=f"force_absorb={off}", family="force.absorb", strength=n, icon=f"jedi.force_absorb.{n}",
          effect="clienteffect/pl_force_absorb_self.cef", **SELF)
for n, (haste, minutes) in enumerate(((15, 3), (25, 6)), 1):
    power(f"forceSpeed{n}", "buff", "self", "FAQ", seconds=minutes * MINUTE, gives=f"combat_haste={haste}", family="force.speed", strength=n, icon=f"jedi.force_speed.{n}",
          effect="clienteffect/pl_force_speed_self.cef", **SELF)
for n in (1, 2, 3):
    power(f"forceRun{n}", "buff", "self", "FAQ, wiki; how fast: ours", seconds=2 * MINUTE, gives=f"force_run={n * 50} slope_move={n * 33}" + (" force_run_loss=95" if n > 1 else ""), family="force.run", strength=n,
          icon=f"jedi.force_run.{n}", effect="clienteffect/pl_force_run_self.cef", **SELF)
for kind in ("bleeding", "disease", "poison"):
    power(f"forceResist{kind.capitalize()}", "buff", "self", "FAQ", seconds=15 * MINUTE, gives=f"resistance_{kind}=25 absorption_{kind}=25", family=f"force.resist_{kind}", icon=f"jedi.resist_{kind}",
          effect=f"clienteffect/pl_force_resist_{kind}_self.cef", **SELF)
power("forceResistStates", "buff", "self", "FAQ", seconds=15 * MINUTE, gives="resistance_states=25", family="force.resist_states", icon="jedi.resist_states", effect="clienteffect/pl_force_resist_states_self.cef", **SELF)
power("avoidIncapacitation", "buff", "self", "FAQ, wiki", seconds=30, gives="avoid_incapacitation=1", family="force.avoid_incapacitation", icon="jedi.avoid_incapacitation", effect="clienteffect/pl_force_avoid_incap_self.cef", **SELF)
power("regainConsciousness", "regain", "self", "FAQ", seconds=MINUTE, effect="clienteffect/pl_force_regain_consciousness_self.cef", **SELF)
power("forceMeditate", "meditate", "self", "FAQ", effect="clienteffect/pl_force_meditate_self.cef", **SELF)
power("channelForce", "channel", "self", "wiki", low=200, high=300, effect="clienteffect/pl_force_channel_self.cef", **SELF)
# ---- healing
HEALS = dict(effect="clienteffect/pl_force_heal_self.cef")
for n in (1, 2):
    for pool in ("Health", "Action", "Mind"):
        power(f"heal{pool}Self{n}", "heal", "self", "wiki", low=(500, 1500)[n - 1], pools=pool[0], **HEALS)
        power(f"heal{pool}WoundSelf{n}", "wounds", "self", "wiki", low=(250, 500)[n - 1], pools=pool[0], **HEALS)
        power(f"heal{pool}WoundOther{n}", "wounds", "other", "wiki", low=(100, 200)[n - 1], pools=pool[0], animation="force_healing_1")
    power(f"healAllSelf{n}", "heal", "self", "wiki", low=(500, 1500)[n - 1], pools="HAM", **HEALS)
    power(f"healAllOther{n}", "heal", "other", "wiki", low=(250, 750)[n - 1], pools="HAM", animation="force_healing_1")
    power(f"healBattleFatigueSelf{n}", "fatigue", "self", "wiki", low=(150, 300)[n - 1], **HEALS)
    power(f"healBattleFatigueOther{n}", "fatigue", "other", "wiki", low=(60, 120)[n - 1], animation="force_healing_1")
power("healStatesSelf", "states", "self", "wiki: so much for each state", **HEALS)
power("healStatesOther", "states", "other", "wiki: so much for each state", animation="force_healing_1")
CURES = dict(animation="force_healing_1", low=200)
for command, what in (("forceCurePoison", "poison"), ("forceCureDisease", "disease"), ("stopBleeding", "bleeding")):
    power(command, "cure", "other", "wiki; how much of it: ours", gives=what + "=1", **CURES)
power("totalHealSelf", "total", "self", "wiki: everything", low=100000, **HEALS)
power("totalHealOther", "total", "other", "wiki: 1,000 of each pool, 250 wounds, 200 battle fatigue, the states", low=1000, gives="wounds=250 fatigue=200", animation="force_healing_1")
power("transferForce", "transfer", "other", "FAQ", low=200, animation="force_transfer_1")
# ---- animals and those who are led by others
power("animalCalm", "calm", "animal", "wiki; how often: ours", animation="mind_trick_1")
power("animalScare", "scare", "animal", "wiki; how often: ours", seconds=20, reach=32, animation="mind_trick_1")
power("animalAttack", "enrage", "animal", "wiki; how often: ours", animation="mind_trick_1")
power("jediMindTrick", "trick", "enemy", "FAQ; how often: ours", animation="mind_trick_1")


SETTINGS = """-- A holocron fills up a Jedi's Force, and then none does for 23 hours (players' guide, January 2005).
ALTER TABLE character_force_path ADD COLUMN IF NOT EXISTS holocron_at BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'from then on a holocron fills his Force again';
INSERT IGNORE INTO jedi_settings (name, value, source) VALUES ('holocron_seconds', 82800, 'after 23 hours another holocron works: players'' guide, January 2005');
"""


def main():
    print(HEAD)
    print(SETTINGS)
    insert("force_powers", ", ".join(COLUMNS), [[v if isinstance(v, (int, float)) else q(v).replace("''''", "''") for v in (row[c] for c in COLUMNS)] for row in POWERS.values()])
    print("UPDATE command_table c INNER JOIN force_powers p ON (p.command = CONVERT(c.commandname USING utf8) COLLATE utf8_general_ci) SET c.defaulttime = p.delay, c.commandgroup = 0, c.requiredWeaponGroup = 0;")
    print("-- /findMyTrainer tells the scripts of the Jedi, which /checkForceStatus starts in every zone (migration 367).")
    print("UPDATE command_table SET scripthook = 'script/jedi/path.cs' WHERE commandname = 'findMyTrainer';")


if __name__ == "__main__":
    main()
