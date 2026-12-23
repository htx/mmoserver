# Reference data: players' tests of the specials, 2003 to 2005

The damage and delay multipliers of the special moves in the last patches before
the Combat Upgrade (April 2005), as players measured or listed them from October
2003 to March 2005. The launch guide's (`../prima_ed/specials.csv`) are those of
June 2003; the game changed many of them since, most without a word in the notes.

`specials.csv`: 179 moves.

- `command`: the name in `command_table`.
- `damage`: x the weapon's damage, without the x 1.5 every player's attack has
  (`PlayerDamage` in `data/script/combat/rules.cs`). The carbineers' table prints
  it with the 1.5 inside; it is divided out here and rounded to one decimal.
- `delay`: x the weapon's attack speed. Empty: nobody gives it.
- `confidence`: `one source`; `two sources`: a second one of its own agrees;
  `disputed`: the note says what against what.
- `source`: the short names below. After "repeated in", "reposted as" or "same in"
  stands a copy, not a second test.
- `date`, `note`.

Used by: migration 144 (`tools/reference/specials_2004_sql.py`), all but the
one-handed moves.

## Sources

Read in December 2026 in the Jedi Archives, a copy of the official forums and of
players' sites: the addresses start with `https://www.swglostera.com/jedi-archives/`,
and FORUM is `star-wars-galaxies-forums/`. The calculator is read from
web.archive.org. Dates are those printed on the posts.

| Short name | Title, author, date | Address |
|---|---|---|
| REM-CALC | "Rem's SWG Weapon Damage Calculator", Rem Koolhaas (Lowca). Read as kept on 4 March and 5 June 2004 (pistol; the later page adds Body Shot 1 and Health Shot 1 and 2), 17 August 2004 (rifle), 9 November 2004 (carbine), 9 March 2005 (fencer) and in 2005 (swordsman). Prints one decimal | `killyourpc.org/swg/swg_dps.php?class=Pistol` and so on, web.archive.org |
| PISTOL-LIST | "delay and damage mods for all pistol specials", djswift2k, 21 September 2004 | FORUM`pre-cu-archive/professions/pistoleer/delay-and-damage-mods-for-all-pistol-specials.html` |
| PISTOLEER-FAQ | "Pistoleer FAQ - v2.1 (Jan 3rd 2004)", Neutral, 3 January 2004, and the replies | FORUM`pre-cu-archive/professions/pistoleer/pistoleer-faq-v21-(jan-3rd-2004).html` |
| PISTOLEER-STATUS | "Status of Pistoleer Specials", Randonb, 4 March 2004 | FORUM`pre-cu-archive/professions/pistoleer/status-of-pistoleer-specials.html` |
| WEAPON-COMPARISON | "Re: In-depth Weapon Comparison", the reply of insecure with a list of 16 specials, 20 October 2003; "bear in mind some may be wrong" | FORUM`pre-cu-archive/professions/commando/re/in-depth-weapon-comparison-(new-improved-now-with-87-fewer-flawed-assumptions).html` |
| SMUGGLER-FAQ | "The Smuggler FAQ - v1.47 (July 2, 2004)", Smuggler_Caylin, 2 July 2004 | FORUM`professions/smuggler/the-smuggler-faq-v147-(july-2-2004).html` |
| TRIPLE-THREAT | "Triple Threat: PvP Guide 1.3", EnderUK, 12 February 2005 | FORUM`professions/smuggler/triple-threat/pvp-guide-13.html` |
| BH-LIST | "All non master BH specials, Damage mods/Delay mods, as well as descriptions.", Taewyn, 19 November 2003; sets of 100 shots or more | FORUM`pre-cu-archive/professions/bounty-hunter/all-non-master-bh-specials-damage-modsdelay-mods-as-well-as-descriptions.html` |
| CARBINE-TABLE | "Carbineer Specials Info", TAfirehawk from Novamarine's tests, 23 September 2004 | FORUM`pre-cu-archive/professions/carbineer/carbineer-specials-info.html` |
| SPEED-SLICES | "The Truth About Speed Slices", Mor-Dan, 5 January 2005, and the replies | FORUM`galaxies/sunrunner/sunrunner/the-truth-about-speed-slices.html` |
| RIFLEMAN-FAQ | "Rifleman FAQ v1.93", Waste93, 7 July 2004, edited 14 August 2004 | FORUM`professions/rifleman/rifleman-faq-v193.html` |
| NOFUTURE | "Rifleman profession guide", NOFUTURE.org.uk, no date | `20070209173615/index.html` |
| COMMANDO-SPECIALS | "All you want to know about Commando specials.", Zhorx, 18 August 2004, edited 11 November 2004 | FORUM`pre-cu-archive/professions/commando/re/speed-and-damage-modifiers-for-commando-specials.html` |
| COMMANDO-TOP5 | "Commando Assignment #5: Current Commando Top5 (8/24/04) for Review", garvin, 24 August 2004, and the replies | FORUM`pre-cu-archive/professions/commando/commando-assignment-5/current-commando-top5-(82404)-for-review.html` |
| COMMANDO-GUIDE | "COMMANDO GUIDE - version 2.0 - I LOVE THE SMELL OF NAPALM", Ivoni, 7 September 2003 | FORUM`pre-cu-archive/professions/commando/commando-guide-version-20-i-love-the-smell-of-napalm.html` |
| MADDOGS | "flame singel and acid singel specails and modifers", maddogs, 16 April 2004 | FORUM`pre-cu-archive/professions/commando/flame-singel-and-acid-singel-specails-and-modifers.html` |
| SWORDSMAN-TEST | "Test results: Damage & time factors on Swordsman specials", raider7734, 22 April 2004; five highest hits and three runs of 100 attacks for each move | FORUM`professions/swordsman/test-results/damage-time-factors-on-swordsman-specials.html` |
| PIKEMAN-TEST | "Pikeman special attack damage and delay modifiers - 6/26/04", annelid0, 26 June 2004, edited 16 February 2005; the highest hit, and 100 attacks timed | FORUM`pre-cu-archive/professions/pikeman/pikeman-special-attack-damage-and-delay-modifiers-62604.html` |
| PIKEMAN-CALC | "Pikeman Special Attack DPS Calculator", version 0.9, annelid0, 25 January 2005 | `20070210153831/polearmcalculator.html` |
| PIKEMAN-ISSUES | "Current Pikeman Issues", Gunman21, 5 April 2004, and the replies | FORUM`professions/pikeman/current-pikeman-issues.html` |
| TKA-FAQ | "Teräs Käsi Artist FAQ 1.2", Forgie (Intrepid), 27 November 2003 | `20070130173013/teraskasifaq.html` |
| PADAWAN-GUIDE | "Padawan Guide", SonGouki (Kauri), no date | `20080108210714/jedi_padawan.html` |
| JEDI-FAQ | "Jedi Revamp FAQ v5.3", SonGouki, 24 July 2004, edited 15 January 2005 | FORUM`professions/jedi/jedi-revamp-faq-v53.html` |
| JEDI-PUB9 | "Publish 9 - Congratulations, Major Issues, Bugs, Exploits, and General Issues", ArjunThakur, 1 June 2004 | FORUM`pre-cu-archive/professions/jedi/publish-9-congratulations-major-issues-bugs-exploits-and-general-issues.html` |

The Fencer FAQ named in the notes is "FAQ: Is getting Master Brawler worth the
Extra Points required?", Raphayl, 18 December 2003, at
FORUM`pre-cu-archive/professions/fencer/faq/is-getting-master-brawler-worth-the-extra-points-required.html`.
What the publishes changed is from their notes on the swganh wiki (Publish 1,
13 August 2003; Publish 3, 8 October 2003; Publish 6, 11 February 2004).

## How the values were checked

Every value in migration 144 was compared with the page it is from.

An attack takes `speed x delay x (100 - speed mod) / 100` seconds, at least one.
Players' guides say at which speed mod a weapon reaches that one second. Those are
mostly their own sums with these same delays, so they are no second measurement;
they do show that players planned by these numbers and by the formula the server has:

- Strafe Shot 2, 3.5: the Rifleman FAQ has the cap at weapons of 2.9 s with +90, 5.7 s
  with +95 and 9.52 s with +97, "a mediocre speed T21"; "The Truth About Speed
  Slices" has 2.86 s with +90. A T-21 of 9 s takes 3.15 s, 1.58 s and 1 s. With the
  launch guide's 2 it would be capped at +95 already.
- Two-Hand Hit 3, 3.25: swordsmen went for +95, for a hammer of 6.1 s ("SPEED CAP FAQ",
  Rawauh, 23 October 2004, FORUM`professions/swordsman/`); that gives 0.99 s.
- Two-Hand Head Hit 3, 2.5: +94 caps a hammer of up to 6.6 s and +95 one of 8.0 s
  ("**Guide**: What does my 2h speed have to be to cap...", KaylBreinhar, 13 March
  2005, FORUM`pre-cu-archive/professions/swordsman/guide/`): 6.67 s and 8 s here.
- Eye Shot, 2: 1.72 s with a pistol of 4.3 s and +80 (a reply in "The Truth About
  Speed Slices", 6 January 2005): the same here.

They cover four delays. The others, and all damages, rest on the tests and lists alone.

The damages are relative to a plain attack, so the 1.5 above doesn't change them.
SWORDSMAN-TEST measured 1.86 x the weapon's damage for a plain attack, not 1.5, and
PIKEMAN-TEST reckons with the same; the server has 1.5 for all weapons.

## Disputed

| Move | Taken | Against it |
|---|---|---|
| Stopping Shot | damage 5 (calculator, Pistoleer FAQ, status thread) | 4.7 (list of October 2003, a reply of January 2005); the Pistoleer FAQ calls its own older number wrong |
| Overcharge Shot 1, 2 | damage 3.3 and 3.5 (the carbineers' tests) | 2.5 for both (calculator, pistol list, two replies in the commandos' thread). Publish 3 raised the second's. One value serves all ranged weapons here; with 3.5 this marksman's move does more damage a second than any of a rifleman's until about +95 rifle speed with a T-21 |
| Torso Shot | delay 2.3 (measured) | 2.0 (a reply without a test) |
| Crippling Shot | delay 2.5 (three later sources) | 4 (list of October 2003) |
| Strafe Shot 2 | delay 3.5 (every source of 2004 and 2005, the speed caps) | 2.5 (list of October 2003) |
| Flame Single 2 | 8 and 4 (measured) | 5.8 and 3 (maddogs, rough) |
| Acid Single 2 | 4.8 and 4; the delay only as "same" as the flamethrower's | 5.5 and 3.5 (maddogs, rough) |
| One-Hand Flurry 2 (lightsaber) | damage 4.5 | 2.5 against creatures after Publish 9 (a player's test, reported as a bug of all the lightsabers' multipliers; no numbers for the others) |
| All one-handed moves | nothing: migration 144 leaves them out | Only the calculator has them, and its table is the launch guide's but for Health Hit 1 and 2. Its longest delay is 2.5 where the Fencer FAQ says 2.75, and Publish 1 raised their damage. For Health Hit 1 and 2 (2.4 and 3, delays 2 and 2.5) it may be right: they bleed, and Publish 6 raised the damage of such moves |

## Weak

- Unarmed: the FAQ's author did not measure them and says some may be old. Publish 1
  changed the unarmed damages. All but one are the launch guide's.
- Lightsabers: the FAQ calls its list old.
- Bleeding Shot: the delay is "1.5 or less"; so is Underhand Shot's in the bounty
  hunters' list, but the carbineers have 1.5 for it.
- Bleeding Shot and Torso Shot: their damages were measured in November 2003, and
  Publish 6 raised the first hit of moves that bleed or burn. The later lists
  only repeat them. They may be too low.
- Two-Hand Lunge 2 with the damage and delay of Lunge 1 surprised the players too,
  but the hits behind it are listed.

## Missing

- Every delay of the lightsabers.
- Leg Shot 1, Full Auto Single 1, Point Blank Single 1 and Area 1, Multi-Target Shot,
  Warning, Threaten and Sniper Shot; Acid Single 1 and Cone 1 and 2, Lightning Cone 2
  (only a reply's guess, 5 and 2, under BH-LIST).
- What a special does besides: costs, to-hit, states. Those stay the launch guide's.
