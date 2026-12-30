# Protected enemies: direction for the next milestone

Status: **direction agreed with the maintainer on 2026-12-27. The feature
is not on main.** The direction changed on 2026-12-28: the mod does not
clear Protected at all. Instead the player gets a power, Oathkeeper's
Mercy, that finishes a downed protected enemy, and the mod takes back the
one kill count that adds (decisions P13 to P15 below). It is built on the
branch `feature/oathkeepers-mercy`. The sections below on clearing
Protected, and the tests 1a and 1b, are kept as the record of how that
was reached. This replaces "the Alduin patch" as the next milestone.

## PC experiment (2026-12-27)

Maintainer's PC, Skyrim Special Edition 1.7.104.0.8, the committed
`PacifistMode.esp`, vanilla `MQ305` scripts. A test build of the
controller only, on the branch `experiment/bleedout-finish`, **not for
merge**. Each build compiled in the Creation Kit without source changes.
Results are from the test build's on-screen boxes, read from the
maintainer's screenshots, unless marked as the maintainer's report.

The maintainer chose to run this on Alduin ahead of the isolated tests 1a
and 1b below, as an experiment to answer the kill-credit question, not as
the milestone's acceptance test. 1a and 1b are still required.

Save: the Skuldafn portal save from the first session (a character with
earlier kills and boosted Health and Stamina). Oath sworn at the portal.
Counters at swearing, from General Stats: People 1, Animals 6, Creatures
2, Undead 27, Daedra 0, Automatons 0.

| Commit | What the build did | Result |
| --- | --- | --- |
| `3bb0068` | Watched one hostile actor; one `Kill()` when it was in bleedout or at zero health and not Essential. | **Tsun duel:** Tsun was noticed and reported Unique; he never entered bleedout and ended the duel himself at about half health, so nothing was done to him (maintainer's report). **Alduin: no result.** The single watch slot stayed on Tsun. Alduin reached bleedout from the heroes and stalled as in vanilla. The maintainer swung at him once. |
| `b38badc` | Same, but lets go of an actor that stops being hostile; the power shows a status box. | Alduin (`0004E9BD`, base `0004E9BC`) was found: hostile, **Protected yes, Unique no, Essential no**, Health 2671. When the heroes downed him the game reported **bleedout yes, Health -30**, still hostile. **A plain `Kill()` did not kill him.** No counter changed. He stayed stalled. |
| `19baa9b` | At bleedout: `SetProtected(false)` on the base, wait 5 seconds, `Kill()` only if still alive, then `SetProtected(true)` unless the base is Essential or already Protected. | **Alduin died within the 5 seconds with no `Kill()` call.** Protected was set back. All six counters unchanged at that moment and again after the return to Skyrim. The maintainer dealt no damage, saw no judgement box, was returned to Skyrim, and the oath still held (maintainer's report). |

What this establishes, for this one enemy on this build:

- `Game.FindRandomActorFromRef`, `IsHostileToActor` and `IsBleedingOut`
  find a boss and see its bleedout, a dragon's included. Health is below
  zero in that state.
- A script `Kill()` does not kill a Protected actor in bleedout. The
  "finish on bleedout" fallback in the options table does not work as
  written.
- `SetProtected(false)` from the controller takes effect on an actor
  whose protection a quest script switched on. With it cleared during
  bleedout the actor dies without the mod calling a kill, and no counter
  rises.
- Alduin's base is **not flagged Unique**. A rule that changes only
  Unique bases would skip him.

What it does not establish:

- Who or what delivers the death once protection lifts (a hero's next
  blow, or the engine because Health is already below zero), and how
  soon. The 5-second wait hides both.
- Anything about a person-shaped enemy, several enemies at once, a
  zero-kill save, protection ticked on a quest alias, or an enemy that
  recovers from bleedout.
- Restoration beyond "the script called `SetProtected(true)` and reported
  it": the flags were not read back independently.

Papyrus logging was switched on in `Skyrim.ini` for these runs. The game
created the `Logs` folder but wrote no log file. Cause unknown.

## Survey of the game's data (2026-12-28)

A read-only scan of the maintainer's installed plugin files: `Skyrim.esm`,
`Update.esm`, the three DLC files and all 75 Creations listed in
`Skyrim.ccc` (80 files). It reads actor records, quest aliases and placed
actor references. It is a count of what the data says, not a test of game
behaviour. Where a base takes its flags from a template ("Use Base
Data"), the scan follows the template; the game may not, and for Alduin
it did not: the scan reads `MQ304Alduin` as Unique through its template
`AlduinBase`, while the game reported that base as not Unique. The scan
found one placed reference of `MQ304Alduin`. Checked against known cases: Lydia's base reads Protected and
Unique; `MQ304Alduin` reads not Protected (his is switched on by script);
Kematu, Madanach and the Ebony Warrior read Protected on their aliases.

| | Count |
| --- | --- |
| Actor bases | 7115 |
| Bases with Protected | 161 (118 Unique, 43 not) |
| Bases with Essential | 403 |
| Quest reference aliases | 16346, in 2522 quests |
| Aliases with Protected ticked | 214, in 67 quests |
| Aliases with Essential ticked | 272 |

Findings that bear on the rule:

- **Most bases with Protected are friendly:** housecarls, hirelings,
  Raven Rock guards, quest givers. Few are enemies (the Ebony Warrior,
  the Vaermina dream devotees, the Pelagius atronachs and a handful
  more).
- **Enemies a quest wants kept alive are mostly protected on a quest
  alias, not on the base.** Examples: Kematu (`MS08`), Boethiah's
  champion (`DA02`), the Ebony Warrior (alias as well as base), the
  Hendraheim warrior (`ccEEJSSE004_Quest`, alias `Warrior`; his base is
  Unique and **not** Protected), and the camp bandits, rieklings and
  Forsworn of several Creations. The maintainer named Hendraheim as a
  quest that blocked a no-kill character.
- Of the 84 Protected aliases that point at a known base, only 5 have a
  base that is also Protected.
- Only 8 Protected bases are both not Unique and shared (several placed
  references, or used as a template).
- Scripts that switch Protected **on** at run time, from the vanilla
  sources: Alduin (`MQ305`), and otherwise friendly characters (the
  Helgen torturer, Verulus, the three College students, Gulum-Ei,
  Sinding, Valdr, Ralis, some Creation guards).

What it means: the bleedout rule (P1) reaches Alduin and enemies whose
base is Protected. It is **not expected to reach alias-protected
enemies**, which the data suggests are the larger group of blocking
enemies, Hendraheim included. That expectation is untested: no
alias-protected enemy has been tried on the PC.

The scan script and its full output are on the maintainer's PC in
`Skyrim Pacifist Mod\ProtectedSurvey`. They are not in the repository.

## Open decisions for the maintainer

- **Built, 2026-12-28.** Oathkeeper's Mercy is written on branch
  `feature/oathkeepers-mercy`; design, Creation Kit steps and test
  checklist are in [MERCY.md](MERCY.md). The current controller,
  `be5bb1c`, passed on a quest-protected wolf, a vampire and Alduin, with
  a kill in the same moment and with a save written mid-kill. Not tested
  on any version: an ordinary living person as the target, and quests that
  need the player to be the killer. On the open point in P15, the maintainer chose **both** corner notes
  (on success and on refusal). The maintainer's "both" did not clearly
  answer P16's order; the power was built first as the recommended
  default, with its text as Message records.
- [x] **P17, decided 2026-12-29: (a), accept.** The maintainer's main aim
  is that the kill statistics in the journal stay at 0; the spirit of the
  oath comes second. The first case below keeps the journal clean, so it
  is fine. In the second the journal shows a kill, but the judgement box
  comes up, and the player can accept it and go back to an earlier save.
  Following the same priority, two choices in the controller stay as they
  are, though the review of `97f5831` asked for stricter ones:
  - **A target with none of the ActorType keywords the mod reads** is not
    refused. The one counter that goes up is taken back. If the mercy's own
    count is missing or late, a real kill of **any** kind in that moment
    could be taken back instead. A scan of the game, its expansions and the
    Creations (2026-12-29) found one such enemy among the protected ones it
    could identify: the mounted riekling boss of the Netch Leather Creation
    (`ccBGSSSE041_Quest`, alias `RieklingH03`). Refusing him could leave
    that quest stuck. 130 of the 214 protected aliases have no actor the
    scan could resolve, so others are possible. No mounted riekling has
    been tried in the game.
  - **A target expected to raise two counters** has what was seen taken
    back even if only one went up. The pairs measured are a vampire and a
    dremora; for others, such as Karstaag (undead and daedra), the second
    counter is an assumption, and insisting on it could leave a kill on the
    journal.

  The original entry follows.
- **P17 as first written. Accept what the correction cannot prove?** Vanilla Papyrus
  does not say which death raised a counter. The mod takes a count back
  only when its target died, the player is named as the killer, and the
  counter is one that the target's own kind raises. Two cases are left,
  and neither has been seen:
  - **The game counts nothing for the mercy kill**, and a real kill of the
    same kind lands within about a second. That count would be taken back, and the player not
    judged. Every mercy measured so far was counted.
  - **The game counts the mercy more than about a second late.** Its count
    then stays, and the player is judged, even without a real kill.

  `GetKiller()` does not settle it: it is documented as naming the player
  for followers' kills too. Kills in the same moment were measured on
  `3474742` and handled correctly; see M6 in [MERCY.md](MERCY.md).
  One kill can also raise two counters (a vampire, a dremora). The mod
  takes back both, reading P13's "exactly the kill count its own script
  kill just added" as all of what that one kill added.
  (a) Accept these as documented, theoretical limits; (b) do not accept
  them, which means giving up taking the count back, and with it the
  power. Recommendation: (a). Blocks: merging the power.
- [x] **P16. Translation support for the mod's text.** (Done 2026-12-30: all
  player-facing text is in Message records, see [OATHS.md](OATHS.md).) Decided by the
  maintainer on 2026-12-28: the mod should definitely support
  translation. That means player-facing text lives in Message records
  in the plugin, not in strings built in script. Still to agree is the
  order of work. Proposed: (a) the new power's text is made as Message
  records from the start; the existing oath text in the controller
  (menus, judgement boxes, notes, some of which insert numbers) is
  converted afterwards in its own pull request, since it is separate
  work on the same script and needs its own Creation Kit steps and
  re-test; (b) convert everything first, then build the power.
  Recommendation: (a). Blocks: nothing in the power's design.
- [x] **P15, decided 2026-12-28.** Name: **Oathkeeper's Mercy**. Shape
  as proposed below, with these additions agreed in the same
  conversation: the bolt and the glow on the target are existing game
  effects chosen in the Creation Kit; the death is the game's ordinary
  one and the body stays in place, so loot and quest markers are
  untouched; a short top-left line tells the player when the power
  cannot act on its target. Whether a line also shows on success is
  not settled.
- **P15 as first written.** Name and shape of the power. The maintainer wants the
  power to be a flavourful part of the mod: a spell that fires out to
  hit foes, usable only by those sworn to the oath, named something
  like "Divines' Mercy" or "Oathkeeper's Mercy". Proposed, not agreed:
  name **Oathkeeper's Mercy** (it ties the power to the oath and suits
  a character of any faith); a lesser power, no cost, an aimed bolt;
  given when the oath is sworn and taken away when it is broken or
  forsaken; its effect is not flagged hostile, so striking a friend is
  no assault and does nothing; it acts only on a target that is hostile
  to the player, in bleedout, and not Essential, and otherwise says in
  a short line that mercy is not needed. Blocks: the build.
- [x] **P14, decided 2026-12-28: (a), a power the player casts.**
- **P14 as first written.** Who chooses the enemy to finish: the mod, or the player
  with a power? With P13 the rule no longer needs to know why an
  enemy is protected: a hostile, non-Essential enemy that is in
  bleedout and does not die is protected by something, and
  `Kill(player)` finishes it whatever set the protection (measured for
  an alias; expected, not measured, for a base flag or a script). So
  one rule can cover the whole game with no patch and no table.
  Options: (a) **a power the player casts** at a downed enemy; the mod
  finishes that one enemy and takes the count back. Nothing dies that
  the player did not pick, so a housecarl or follower who turned
  hostile by accident, or an enemy a quest means to yield, is safe
  unless the player chooses otherwise. Needs a spell and a magic effect
  made once in the Creation Kit. (b) **automatic**: the mod finishes
  any hostile enemy stuck in bleedout for a few seconds. No button to
  press, but the mod must judge who is truly an enemy, and a wrong
  judgement kills someone the game meant to keep. (c) both.
  Recommendation: (a), the maintainer's own first idea. Blocks: the
  design.
- **Note, 2026-12-28.** The maintainer does not want the separate
  bandit run: the game's own rule (a villager's death raises People
  Killed and Murders together; a hostile enemy's raises only the kill
  counter) is taken as covering it. Test build `e781a99` was prepared
  and placed but not compiled or run. Murders and bounty are to be
  checked in the real feature's own test instead.
- [x] **P13, decided 2026-12-28: yes, change the rules.** After the
  measurement below, the maintainer agreed to reword two rules: "nothing
  the mod does may raise an in-game kill counter" becomes "nothing the
  mod does may leave an in-game kill counter raised", and "never reset
  stats" becomes "never change a statistic, except to take back a count
  the mod itself just caused". Next: run the same test on a hostile
  person before any design, to see Murders, bounty and People Killed;
  then design the feature (which enemies, automatic or a power, how the
  controller ignores its own momentary rise). P1 to P6 need restating
  against this direction. The original entry follows.
- **P13 as first written.** Finish with `Kill(player)` and take the count back? The
  maintainer's idea (2026-12-28): since a script kill naming the player
  does finish an alias-protected enemy, have the script lower the kill
  counter again straight afterwards. Vanilla has
  `Game.IncrementStat(name, amount)`; whether it accepts a negative
  amount is not known, and no vanilla script uses one. This **changes
  two of the rules that do not bend**: "nothing the mod does may raise
  an in-game kill counter" (it would raise one for a moment) and "never
  reset stats" (it would write to a statistic). Only the maintainer can
  change those. Other things to weigh: the game would still treat the
  player as the killer in every way other than the counter (a quest
  that asks who killed, a bounty when the target is a person, an
  achievement tied to a kill), and the oath controller must not judge
  the player in the moment between the kill and the correction.
  Options: (a) measure it on the wolf rig first (test build `2eaa825`
  on `experiment/bleedout-finish`, in an unsaved game), then decide on
  the rules with the result in hand; (b) not. Recommendation: (a).
  Blocks: the design.
  **Measured 2026-12-28 on `2eaa825`** (compiled by the maintainer, no
  source changes; Riverwood save, no oath, counters 0; the game was not
  to be saved afterwards). A wolf protected only by the test alias
  (reference id 635100), down at health -1. From the result box
  (ScreenShot14): `Kill(player)` killed it and Animals Killed went 0 to
  1; `Game.IncrementStat("Animals Killed", -1)` was then called; read
  one second later and again five seconds later, none of the nine
  statistics read differed from the start. The game's own General
  Stats page afterwards (ScreenShot15) shows all six kill counters at
  0. So `IncrementStat` accepts a negative amount and the count can be
  taken back. Not established: the same on a person (Murders, bounty,
  witnesses); statistics the test does not read; whether anything else
  in the game remembers the player as the killer; behaviour with the
  oath controller running. **The decision on the two rules is still
  the maintainer's and is not made.**
- [x] **P12, decided 2026-12-28: not pursued.** The maintainer does not
  want to go through the quests ticking boxes. Entry kept for the
  record.
- **P12 as first written.** A data patch that the mod makes follow the oath? P9
  rejected a data patch because it would apply whether or not the oath
  holds. This variant answers that objection. A separate patch plugin
  unticks Protected on the quest aliases of hostile enemies and, in the
  same alias, adds a marker faction belonging to the mod. The mod then
  keeps those enemies protected itself whenever the oath does **not**
  hold, by putting any nearby marked actor into a Protected alias of
  its own, and lets them go while the oath holds. No list in script and
  no touching another quest's stages: the quest's own death script
  still fires, because the enemy never leaves its quest alias. What is
  already measured: an actor placed in the mod's own Protected alias is
  protected (the wolf, 79991ad). Untested: the rest. Costs: the patch
  is per-quest data work and overrides each patched quest record, so it
  conflicts with other mods that edit those quests; it needs the
  Creations it patches as masters, hence a separate plugin; the mod can
  re-protect only a fixed number of marked enemies at once (as many
  aliases as it is given); there is a moment after such an enemy loads
  before the mod re-protects it; and anyone who installs the patch
  without the core mod gets it always on. Options: (a) pursue it,
  starting with one quest (Hendraheim) as the test; (b) not, which
  leaves P11 (b) or (c). Recommendation: (a). Blocks: the design.
- [x] **P11, decided 2026-12-28: (a) rejected.** The maintainer does not
  want the mod setting other quests' stages or keeping a tracking
  table. Entry kept below for the record.
- **P11 as first written.** How to reach alias-protected enemies, given P10. The
  maintainer has rejected a limit (P7) and an always-on data patch
  (P9), and P10 found no uncredited finishing call. What is left:
  (a) **take the enemy out of its quest alias from script while the
  oath holds.** A vanilla script can call `Clear()` on another quest's
  alias, and can find that quest without making its plugin a master
  (`Game.GetFormFromFile`). Out of the alias the enemy is no longer
  Protected and an ally can kill it; no counter is involved and it
  follows the oath. Costs: the script cannot discover which alias holds
  an enemy, so it needs a built-in list of quest and alias per enemy
  (the survey supplies the candidates), which is per-quest work in
  another form; and a quest that learns of the death through that alias
  may not notice it, so each quest must be read and tested, and some
  may need the script to put the body back or advance the quest.
  Untested. (b) the player finishes such enemies and the oath forgives
  it: counters rise, so the record is no longer clean. (c) revisit P7
  or P9. Recommendation: (a), starting by reading how the Hendraheim
  quest detects the warrior's death, which needs nothing from the
  maintainer. Blocks: the design.
  **Hendraheim read on 2026-12-28** (read-only, from
  `cceejsse004-hall.esl` and the scripts in its archive; data, not game
  behaviour). Quest `ccEEJSSE004_Quest`, local id `C4F`. Alias 0,
  `Warrior`, is Protected and holds Eydvina Shield-Hearth. The quest
  does need her dead: the vanilla `defaultAliasOnDeathScript` on that
  alias sets stage 80 ("search her body for a key") when she dies, and
  it does not look at who killed her. Nothing else sets stage 80. The
  fight starts at stage 70, set when the player takes her gear or by
  the scene. So for this quest, (a) would be: at bleedout under the
  oath, clear alias 0; once an ally has killed her, put her back in
  alias 0 and, because the alias script was not attached when she
  died, set stage 80 from the mod. That makes the list entry per enemy
  "plugin, quest, alias, stage to set on death", and means the mod
  advances another quest's stage. Whether the quest then runs cleanly
  to its end is untested. It also needs someone other than the player
  to fight her at her house.
- [x] **P10 (run; closed 2026-12-28, see the conclusion at its end).**
  Measure whether a script can finish an alias-protected
  enemy without a counter rising. The maintainer's idea (2026-12-28):
  a power, cast like a spell, that finishes an enemy in bleedout without
  the kill being attributed to the player; or a power that removes
  Protected from the actor it touches. The second meets the same wall as
  the automatic rule: a script can clear the base flag but not an alias
  flag, so it would work on Alduin and not on Hendraheim (its one gain
  is that the player picks the target). The first is the right shape if
  the engine allows it. Known: only the player can kill a Protected
  actor, and `Kill()` with no killer did not kill Alduin. Unknown, and
  measurable: whether `Kill(player)` from a script, a deferred kill
  (`StartDeferredKill` / `EndDeferredKill`), or script damage kills an
  alias-protected actor in bleedout, and whether the six counters then
  move. Proposal: a throwaway test plugin with one quest and one alias
  marked Protected; the test script forces a wolf near Riverwood into
  the alias, villagers down it, and the script tries each call in turn
  and reports the counters. Options: (a) run it; (b) not. Recommendation:
  (a). It is the one remaining way to reach Hendraheim under the oath,
  and the rig is what isolated tests 1a and 1b need anyway. If a call
  kills with no counter change, note that the game may still treat the
  player as the killer in other ways (a quest's own check, a bounty);
  those would need their own look. Blocks: the design.
  **Agreed and run on 2026-12-28** (test script on branch
  `experiment/bleedout-finish`, throwaway plugin `PacifistAliasTest.esp`
  with one alias, Optional and Protected; Riverwood save, no oath sworn,
  all counters 0; both commits compiled by the maintainer in the
  Creation Kit with no source changes):
  - `732681f`: **no result.** The script put a hare into the alias
    (`EncHare`, reference `0006E279`), because `IsHostileToActor` is
    true for it. Two wolves, never protected, were killed by a villager
    in the ordinary way.
  - `79991ad`: **result.** A wolf (reference id 635099) attacking the
    player was put into the alias. Others brought it to bleedout at
    health -13 and it did not die, so alias protection held as
    expected. Then, from the result box (ScreenShot12) and the script
    log: script damage of 100000 did not kill it, no statistic changed;
    a deferred kill around the same damage did not kill it, no statistic
    changed; `Kill(player)` **killed it and Animals Killed went from 0 to
    1**. Murders, Assaults and Total Lifetime Bounty did not change.
  - What this establishes: a script kill that names the player does
    finish an alias-protected actor, and the game counts it as the
    player's kill, so it is ruled out by "nothing the mod does may raise
    an in-game kill counter". Script damage and a deferred kill do not
    finish one.
  - `22f3cf4` (compiled by the maintainer, no source changes; same save;
    result box in ScreenShot13): the same wolf, down at health -1.
    `Kill` naming a bystander (reference id 218420) did not kill it;
    `Kill` naming the wolf itself did not kill it; no statistic changed.
    The maintainer confirms the wolf did not die. This build never
    names the player.
  - **Conclusion for P10:** of the five calls tried, only `Kill(player)`
    finishes an alias-protected actor, and it is counted as the player's
    kill. No vanilla call found finishes one uncredited. The finishing
    power is ruled out in that form. See P11.
  - The game session in which this ran now has Animals Killed 1. It
    must not be saved over the zero-kill saves.
- [x] **P9, decided 2026-12-28: not accepted.** The maintainer does not
  want a change that applies whether or not the oath holds. That rules
  out P8 (a) and (b): no data patches. Entries kept below for the
  record.
- **P8 as first written (closed by P9).** Raised by the
  maintainer on 2026-12-28: for every quest in the Anniversary Edition
  content that keeps a hostile enemy Protected, make sure Protected is
  not set, as the first Alduin experiment did by editing one call. A
  plugin can untick Protected on a quest alias; a script cannot. This
  **reverses decision 1** ("one general rule, not a patch per quest")
  for the alias cases, which is the maintainer's to reverse. Options:
  (a) both: keep the bleedout rule for protection set on a base or by a
  script (Alduin), and add a patch plugin that unticks Protected on the
  aliases of hostile enemies; (b) patches only, including an edited
  `MQ305` script; (c) no patches, and alias-protected enemies stay out
  of reach. Recommendation: (a). The patch is the only known way to
  reach Hendraheim, and the bleedout rule already covers Alduin without
  replacing a vanilla script. Costs: each patched quest record overrides
  the whole quest, so it conflicts with any other mod that edits that
  quest; the patch needs the Creations as masters, so it should be a
  separate plugin from the core; and each patched quest needs its own
  check that an enemy dying early does not break a scene. Blocks: the
  design.
- **P9 as first written.** A data patch cannot follow the oath. An alias flag is fixed
  in the plugin; no vanilla script can switch it. A patch therefore
  applies whether or not the oath holds, which **bends the rule** "the
  protection change applies only while the oath holds". Options: (a)
  accept that for the patch plugin only: anyone who installs it has
  those enemies killable by allies at all times; the runtime rule still
  follows the oath; (b) do not accept it, which rules out P8 (a) and
  (b). Recommendation: (a), with the patch as a separate, optional
  plugin that says so plainly. Blocks: P8.
- [x] **P7. Alias-protected enemies: accept as a limit?** **Decided
  2026-12-28: not accepted.** The maintainer plays for a clear quest
  log; a mod under which Hendraheim cannot be completed does not meet
  the goal. The proposed Hendraheim run was withdrawn (no save near it,
  and it would most likely only confirm that the base-flag rule does
  nothing there). Superseded by P8 and P9. The original entry follows.
- **P7 as first written.** The survey suggests most blocking
  enemies are protected on a quest alias, which clearing the base flag
  is not expected to lift, and a plain `Kill()` did not kill Alduin.
  Options: (a) accept them as a limit of this milestone and build P1 for
  the rest; (b) before building, run the existing test build against one
  alias-protected enemy (the Hendraheim warrior or Kematu) to measure
  what the game reports and whether anything a vanilla script can do
  finishes them without a counter rising. Recommendation: (b). One run
  decides whether the design needs a second mechanism, and Hendraheim is
  the maintainer's own example. Blocks: the shape of the real feature.

- **P1 to P6 are superseded, 2026-12-28.** They all concern a rule that
  clears Protected automatically, which P13 and P14 replaced with the
  power. The maintainer did not answer them one by one. Kept for the
  record.
- **P1 (superseded). Adopt "clear Protected at bleedout" as the rule?** While the
  oath holds, the mod acts on an actor only if all of these are true at
  that moment: it is in bleedout, hostile to the player, not a teammate,
  not Essential (actor or base), **and its base is Protected**. The mod
  then records that base and clears Protected on it.
  - An actor whose base is not Protected is never changed, so the mod
    can never give an actor protection it did not have.
  - The mod restores only bases it recorded, and only if the flag is
    still as the mod left it and the base is not Essential. Essential is
    never set or cleared.
  - A recorded base is restored when its actor is dead, recovers from
    bleedout, stops being hostile, becomes a teammate, or is no longer
    loaded or tracked; and all are restored whenever the oath stops
    holding (forsaking, judgement, a reload into another state).

  Options: adopt it, or not. The earlier sketch (clear for the whole
  fight, Unique bases only) is not a live alternative: the maintainer
  judged the Unique check fragile and Alduin's base is not Unique.
  Recommendation: adopt, as far as it reaches. It worked on Alduin and
  makes no kill call. **Adopting P1 does not settle P2**, and P7 limits
  what it reaches. Blocks: writing the real feature.
- **P2 (superseded). Relax the shared-base safety boundary?** The prerequisites
  below and test 1a forbid any change to a base that another actor
  shares, and that stays the default. How long the flag is off cannot
  make a shared base safe: one moment without protection can let a
  different friendly or quest-owned actor on that base die, and that
  cannot be undone. The Alduin run showed that he died; it did not show
  that his base was safe to change. Dropping the Unique check does not
  establish that a base belongs to one actor.
  The difficulty: the only test a vanilla script has for "one actor per
  base" is the Unique flag, and Alduin's base fails it although the data
  shows a single placed reference. So the options are:
  (a) keep the boundary: change Unique bases only. Alduin is then **not**
  covered by this rule.
  (b) relax it: change any Protected base while its actor is in
  bleedout, accepting that another actor on the same base is unprotected
  for that window. Requires its own collateral-effect test before use.
  (c) keep the boundary but allow named exceptions verified one by one
  (Alduin's base first). That is a list in the plugin, not a patch per
  quest, but it is no longer one rule for everything.
  Default until decided: (a). The author's view is that (a) defeats the
  milestone's first case and (c) is the narrowest way to cover Alduin
  without relaxing the boundary; the reviewer asked that (a) stay the
  default. The survey found 8 Protected bases in the installed game that
  are both not Unique and shared. Blocks: whether Alduin is covered, and
  test 1a's pass condition.
- **P3 (superseded). How enemies are found.** (a) Random sampling in the script,
  no new records, may miss an enemy for a few seconds in a crowd; (b) a
  small finder quest with aliases in the plugin, several enemies at once,
  needs new records. Recommendation: (b) for the real feature. Blocks:
  the build.
- **P4 (superseded). Tell the player?** Whether anything is shown when protection
  is lifted, and the wording. Recommendation: nothing in normal play.
- **P5 (superseded). Followers.** Lifting protection lets a follower finish an
  enemy they could previously only down. If that kill is credited to the
  player (reported, never measured here), the player is judged. Accept
  for now and measure in test 3? Recommendation: yes.
- **P6 (superseded). More oaths (O2 in the [plan](PLAN.md)).** Is this rule tied
  to the Oath to Take No Life alone? It does not change the structure of
  this milestone if so. Recommendation: yes, tied to this oath.

## The problem

A Protected actor can be killed only by the player. Anyone else brings
them to bleedout and they recover. A character under the Oath to Take No
Life therefore cannot get past any quest that needs a Protected enemy
dead: allies cannot finish them, and the player must not.

The maintainer's view: this, not Alduin alone, is the important piece of
the mod, and handling each quest individually is the wrong approach.

## Decisions

Made by the maintainer in the authoring session on 2026-12-27. **Updated
2026-12-28 by P13 to P15:** items 1 to 3 and 5 still hold, item 2 in its
changed form. Item 4 is superseded: the mod does not remove Protected.

1. **One general rule, not a patch per quest.**
2. **Nothing the mod does may raise an in-game kill counter.** Any
   approach that does is not an option. **Changed by the maintainer on
   2026-12-28 (decision P13):** nothing the mod does may *leave* an
   in-game kill counter raised. The mod may finish a downed protected
   enemy with a script kill that names the player, provided it takes
   back, straight away, exactly the count that kill added.
3. **It applies only while the oath holds.**
4. *(Superseded by P14.)* **Direction: while the oath holds, Protected is removed** from enemies,
   so the game lets others kill them by its own rules.
5. **Build it into the existing `PacifistMode.esp`** and controller, not
   as a separate plugin.

Attribution, as far as it is known:

- The rule the controller already applies is the only one relied on: **a
  kill the game credits to the player fails the oath**, whoever struck
  the blow. The controller judges observed changes in the six counters
  and nothing else.
- The maintainer reports that a follower's kill counts in the player's
  counters. This is a report, not a result of this project: checklist item
  C3 in [CONTROLLER-TEST.md](CONTROLLER-TEST.md) was never run. It should
  not be read as "every follower or ally behaves the same".
- Hired followers, summons and temporary quest allies must each be
  tested separately once the protection rule exists. The only measured
  case is the Sovngarde heroes, whose kill of Alduin moved no counter.
- That the mod itself calls no `Kill()` is not proof that no counter
  rises. The no-counter requirement must be measured with the rule
  active, including when the mod has only changed a flag.

## Evidence so far

The Alduin experiment in
[FIRST-PC-SESSION.md](FIRST-PC-SESSION.md#pc-gameplay-results-2026-12-17)
is one worked case of this direction:

- Alduin's protection is switched on at runtime by the `MQ305` stage 120
  fragment calling `SetProtected(true)`. Neither quest alias has Protected
  ticked, and his actor record has it unticked.
- With that one call changed to `SetProtected(false)`, the Sovngarde
  heroes killed him with no bleedout and no attack from the player. No
  kill counter moved, the outro played and Tsun returned the player.
- In the vanilla run, the player's finishing blow raised Creatures Killed
  by one.

What it does not show: clearing the flag from a separate script after the
quest has set it; protection ticked on a quest alias; a zero-kill run
(that save already had kills and boosted Health and Stamina).

## Options considered

The outcomes below are as judged on 2026-12-27. **Superseded 2026-12-28:**
the mercy power listed as dropped is the chosen direction (P13 to P15),
with the credited kill taken back; removing or clearing Protected is not
pursued.

| Option | Outcome |
| --- | --- |
| Remove the protection while the oath holds | Chosen on 2026-12-27, since superseded. The mod calls no kill itself; that no counter rises must still be measured. |
| Finish on bleedout: script-kill a Protected enemy that a non-team attacker has downed | Fallback only, for protection a script cannot clear. Allowed only if testing shows the scripted kill raises no counter. **Measured 2026-12-27: a plain `Kill()` did not kill Alduin in bleedout**, so it does not work as written. |
| Clear Protected only while the enemy is in bleedout | Proposed as P1, since superseded. Worked on Alduin with no kill call and no counter change. |
| A mercy power the player uses on a downed enemy | Dropped on 2026-12-27 because it is the most likely to credit a kill. **Chosen on 2026-12-28** after the rule change in P13. |
| An oath exception for killing Protected enemies | Rejected. It raises the counters. |

## Earlier implementation sketch (superseded by P13 to P15)

Kept for its prerequisites, which still apply to any rule that changes a
base flag. The trigger it describes (hostile and Protected, for as long
as the oath holds) is what decision P1 proposes to replace with "in
bleedout". The maintainer also judged a Unique-only restriction too
fragile, and Alduin's base turned out not to be Unique.

A sketch for the next session to confirm with the maintainer before
building. It is attractive because it needs no new records in the plugin:
only the controller script changes. **As sketched it is not a safe
per-enemy implementation**; the prerequisites below must be met first.

The sketch:

- In the controller's existing polling loop, while the state is Active,
  sample a few nearby actors each tick with the vanilla
  `Game.FindRandomActorFromRef(player, radius)`.
- For each one that is not the player, not dead, hostile to the player
  (`IsHostileToActor`) and whose actor base reports `IsProtected()`, call
  `SetProtected(false)` on that base. Polling also covers a quest that
  sets the flag again later, as `MQ305` does at stage 120.

Why that is not enough, from the vanilla documentation (not tested here):

- `SetProtected` changes an **ActorBase**, not the one reference that was
  sampled. Several references can share a base, so clearing it for one
  hostile actor can strip protection from others, including friendly ones.
- [`GetActorBase()`](https://papyrus.bellcube.dev/skyrimse/script/actor/function/getactorbase/)
  on a leveled actor returns the editor base, not the generated one.
- [`SetProtected(true)`](https://papyrus.bellcube.dev/skyrimse/script/actorbase/function/setprotected/)
  also clears Essential. Restoring protection blindly, after a quest has
  since made that actor Essential, would remove the Essential flag.

Prerequisites before any broad scanning or the Alduin test:

1. **Restoration is required, not optional.** "Only while the oath holds"
   means every change the mod made is undone when the oath stops holding.
2. **Changes are ownership-aware.** The mod records which bases it
   changed and restores only those, and only if the flag is still as the
   mod left it. A flag a quest has changed since belongs to the quest.
3. **Essential is always preserved.** The mod never sets or clears
   Essential, directly or as a side effect. If a base is Essential when
   restoration is due, the mod leaves it alone.
4. **Every way the oath stops holding is covered:** forsaking, judgement,
   a reload into another state, and an actor that stops being hostile.
5. **If vanilla calls cannot tell a shared or quest-owned base from a safe
   one, leave it unchanged** and record that as a limit, even if it means
   some Protected enemies stay out of reach.

Open: whether to tell the player when protection is removed (a
notification), and with what wording.

If base-level changes cannot be made safe, the known alternatives are an
invisible cloak ability on the player that attaches a script to nearby
actors, or a second quest whose aliases find nearby actors. Both need new
records in the plugin, and both still change the same base flag unless a
per-reference way is found.

## Unknowns to settle on the PC (for the superseded rule)

- ~~Does `SetProtected(false)` from the controller take effect on an actor
  whose protection a quest script switched on (Alduin)?~~ Yes, on
  `19baa9b`; see the PC experiment.
- Once protection is lifted from an actor in bleedout, what delivers the
  death, and how soon?
- Can a script clear protection that is ticked on a **quest alias**? If
  not, those enemies need the fallback or stay out of reach.
- Do `FindRandomActorFromRef` and the checks find a boss reliably within a
  few seconds of the fight starting?
- Do a summon's kills and a temporary quest ally's kills count in the
  player's counters? The Sovngarde heroes' kill did not.
- Does anything in the game rely on a hostile actor staying Protected in a
  way that breaks a quest when it is cleared?

## PC tests for the superseded rule

**Do not run these for the current feature.** They test a rule that
changes the Protected flag, which the mod no longer does. The current
checklist is in `docs/MERCY.md`, on the branch
`feature/oathkeepers-mercy` until that is merged. It keeps the same order:
isolated tests first, Alduin only after them. Kept for the record:

Run the isolated tests 1a and 1b first. Do not start with Alduin.

**Proposed changes to 1a and 1b if P1 is adopted (not agreed).** As
written below, both tests only swear the oath and wait. Under P1 nothing
happens until the hostile actor is in bleedout, so 1a would pass without
testing anything and 1b would look for a removal before its trigger. If
P1 is adopted, both must instead:

1. Have a non-team attacker drive the hostile actor into bleedout.
2. Read the Protected and Essential flags of every reference involved
   **during** the bleedout window, not only afterwards. In 1a that
   includes the friendly reference on the shared base.
3. Verify restoration separately for each way out: the actor dies; it
   recovers from bleedout; it stops being hostile or becomes a teammate;
   the player leaves so it is no longer loaded; the oath is forsaken; a
   kill is judged; a save from before the oath is loaded.
4. Read the flags back independently of the mod's own report.

1a's pass condition is unchanged unless P2 relaxes it: the friendly
reference must never lose protection.

### 1a. Shared base: must be left alone (negative test)

Fixture: a hostile Protected actor and a friendly reference that share
one base (a test plugin can provide this if the game has no handy case).

1. Record the Protected and Essential flags of both references.
2. Swear the oath near the hostile actor and wait.
3. Pass, either way:
   - **both references are still Protected** and nothing else about them
     changed (the mod recognised the shared base and skipped it); or
   - protection was removed from the hostile reference **only**, with the
     friendly reference provably untouched, by a mechanism that is
     genuinely per-reference.
4. Fail: the friendly reference lost its protection. A change to the
   shared base to make the hostile actor killable is not acceptable, even
   if it is restored later.

### 1b. Independent base: remove, measure, restore (positive test)

Fixture: one ordinary hostile Protected actor whose base is verified to be
used by that reference alone and not owned by a quest.

1. Record its Protected and Essential flags and the six kill counters.
2. Swear the oath near it. Confirm its protection is removed.
3. Let a non-team attacker kill a second such actor. All six counters
   must be unchanged.
4. Forsake the oath. Confirm the flags are exactly as recorded in step 1.
5. Repeat, but make the actor Essential (console) while the oath holds,
   then forsake. Essential must still be set afterwards.
6. Repeat step 4 for judgement, and for reloading a save made before the
   oath was sworn.

### 2. Alduin

Only after 1a and 1b pass:

1. Use the Skuldafn portal save from the first session, with the
   **vanilla, unedited** `MQ305` script. The experiment's edited files
   stay out of `Data`.
2. Swear the oath. Record the six kill counters.
3. Enter Sovngarde and start the Alduin fight. Use Dragonrend but do not
   attack him.
4. Pass: the heroes kill Alduin without a bleedout stall, all six counters
   are unchanged, the outro plays, and Tsun returns the player with the
   oath still holding.

### 3. Attribution

With the rule active, record the six counters before and after a kill by
each of: a hired follower, a summon, a temporary quest ally, a guard.

## Known limits

- A quest that requires the **player** to be the killer was listed here as
  impossible under the oath. That is no longer established: the mercy
  power kills in the player's name and takes the count back (P13). Whether
  such a quest accepts it is **not verified**, and neither is anything
  else that depends on who the killer was.
- Enemies kept **Essential** by a quest until a scripted moment are not
  covered.
